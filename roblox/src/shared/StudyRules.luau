--!strict
-- Pure rules for the study screen (sitting at your flat's desk or PC): which subjects it shows, which subject a
-- note belongs to, the homework list from the website and how its due dates read. No Roblox services (tested).
local IsoTime = require(script.Parent.IsoTime)
local Scope = require(script.Parent.Scope)

local StudyRules = {}

-- the website's subjects (src/lib/subjects.ts), shown when a student hasn't chosen theirs
StudyRules.AllSubjects = { "accounting", "biology", "business", "computer-science", "economics", "microsoft-office" }
StudyRules.MaxHomework = 20

export type Subject = { key: string, name: string }
export type Homework = {
	id: string,
	title: string,
	subject: string?, -- subject key ("computer-science"), when known
	course: string?, -- "O Level Computer Science"
	kind: string, -- homework, worksheet, mock, paper
	dueAt: number?, -- unix time, with any extension; nil = no deadline
	xp: number,
}

-- the subjects to show: the student's own (website keys), or all of them when they haven't chosen
function StudyRules.subjects(own: { string }?): { Subject }
	local keys = if own and #own > 0 then own else StudyRules.AllSubjects
	local out = {}
	local seen: { [string]: boolean } = {}
	for _, k in keys do
		if type(k) == "string" and k ~= "" and not seen[k] then
			seen[k] = true
			table.insert(out, { key = k, name = Scope.name(k) })
		end
	end
	return out
end

local function norm(s: string): string
	return (string.gsub(string.lower(s), "[^%w]+", ""))
end

-- which of these subjects a note is about: the website's own `subject` when it sends one (API v8), else its
-- topic when that names a subject ("Computer Science", "O Level Business"); nil = a note of its own ("Other")
function StudyRules.noteSubject(topic: string?, keys: { string }, given: string?): string?
	if type(given) == "string" and table.find(keys, given) then
		return given
	end
	if type(topic) ~= "string" or topic == "" then
		return nil
	end
	local key = Scope.subjectOf(topic)
	if key and table.find(keys, key) then
		return key
	end
	local t = norm(topic)
	for _, k in keys do
		if norm(Scope.name(k)) == t then
			return k
		end
	end
	return nil
end

local function text(v: any, max: number): string?
	if type(v) ~= "string" or v == "" then
		return nil
	end
	return string.sub(v, 1, max)
end

-- the website's homework answer (API v8, "homework") made safe: known fields only, at most MaxHomework, the
-- soonest due first and the ones with no deadline last
function StudyRules.parseHomework(data: any): { Homework }
	local out: { Homework } = {}
	local raw = if type(data) == "table" and type(data.homework) == "table" then data.homework else {}
	for _, h in raw do
		if type(h) ~= "table" then
			continue
		end
		local id, title = text(h.id, 60), text(h.title, 120)
		if id and title then
			local course = text(h.course, 80)
			table.insert(out, {
				id = id,
				title = title,
				subject = text(h.subject, 40) or Scope.subjectOf(course),
				course = course,
				kind = text(h.kind, 20) or "homework",
				dueAt = if type(h.due_at) == "string" then IsoTime.parse(h.due_at) else nil,
				xp = if type(h.xp) == "number" then math.max(0, math.floor(h.xp)) else 0,
			})
		end
		if #out >= StudyRules.MaxHomework then
			break
		end
	end
	table.sort(out, function(a: Homework, b: Homework): boolean
		if a.dueAt and b.dueAt then
			return a.dueAt < b.dueAt
		end
		if (a.dueAt ~= nil) ~= (b.dueAt ~= nil) then
			return a.dueAt ~= nil
		end
		return a.title < b.title
	end)
	return out
end

-- how a due date reads, and its tone ("good" = plenty of time, "warn" = soon, "late" = past it). Late is never
-- the end: the comeback rule says hand it in when you can.
function StudyRules.dueText(dueAt: number?, now: number): (string, string)
	if not dueAt then
		return "No deadline", "good"
	end
	local left = dueAt - now
	if left < 0 then
		local days = math.max(1, math.ceil(-left / 86400))
		return string.format("%d day%s late: hand it in when you can", days, if days == 1 then "" else "s"), "late"
	elseif left < 86400 then
		local hours = math.max(1, math.ceil(left / 3600))
		return string.format("Due in %d hour%s", hours, if hours == 1 then "" else "s"), "warn"
	end
	local days = math.ceil(left / 86400)
	return string.format("Due in %d day%s", days, if days == 1 then "" else "s"), if days <= 3 then "warn" else "good"
end

return StudyRules
