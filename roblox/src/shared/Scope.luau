--!strict
-- What a match's questions may cover (pure, tested). A scope maps a subject key (the website's, e.g.
-- "computer-science", "business") to `true` (all its chapters) or a list of chapter numbers ("1", "12", "4.2").
--   {}                                              all subjects (the student's own)
--   { business = true, ["computer-science"] = true }  a set of subjects, or one
--   { ["computer-science"] = { "1", "2", "5", "9" } } chosen chapters
-- The website's questions carry `course` ("O Level Computer Science") and `number` (the chapter), so the game can
-- check a question against a scope itself (Scope.matches) while the website can't filter yet.
local Scope = {}

export type Scope = { [string]: true | { string } }

Scope.MaxSubjects = 8
Scope.MaxChapters = 40

-- the website's SUBJECT_NAMES (src/lib/subjects.ts); anything else is title-cased from its key
local NAMES: { [string]: string } = {
	accounting = "Accounting",
	business = "Business",
	economics = "Economics",
	["computer-science"] = "Computer Science",
	["microsoft-office"] = "Microsoft Office",
	biology = "Biology",
}

function Scope.name(key: string): string
	if NAMES[key] then
		return NAMES[key]
	end
	local s = string.gsub(key, "-", " ")
	return (string.gsub(s, "(%a)(%w*)", function(a: any, b: any): string
		return string.upper(a) .. b
	end :: any))
end

-- "O Level Computer Science" / "AS Level Economics" -> "computer-science" / "economics"
function Scope.subjectOf(course: string?): string?
	if type(course) ~= "string" or course == "" then
		return nil
	end
	local rest = string.match(course, "^%a+ Level (.+)$") or course
	local key = string.gsub(string.lower(rest), "[^%w]+", "-")
	key = string.gsub(key, "^%-+", "")
	key = string.gsub(key, "%-+$", "")
	return if key ~= "" then key else nil
end

local function validKey(k: any): boolean
	return type(k) == "string" and #k >= 2 and #k <= 40 and string.match(k, "^[a-z][a-z0-9%-]*$") ~= nil
end

local function validChapter(c: any): boolean
	return type(c) == "string" and #c >= 1 and #c <= 8 and string.match(c, "^[%w%.]+$") ~= nil
end

-- clean a scope sent by a client (never trusted): known shape, sizes capped, chapters deduplicated and sorted.
-- own: the player's subjects from the website; when they have some, other subjects are dropped.
function Scope.normalize(raw: any, own: { string }?): Scope
	local out: Scope = {}
	if type(raw) ~= "table" then
		return out
	end
	local allowed: { [string]: boolean }? = nil
	if own and #own > 0 then
		allowed = {}
		for _, k in own do
			(allowed :: any)[k] = true
		end
	end
	local n = 0
	for k, v in raw do
		if n >= Scope.MaxSubjects then
			break
		end
		if validKey(k) and (allowed == nil or (allowed :: any)[k]) then
			if v == true then
				out[k] = true
				n += 1
			elseif type(v) == "table" then
				local seen: { [string]: boolean } = {}
				local list: { string } = {}
				for _, c in v do
					local cs = if type(c) == "number" then tostring(c) else c
					if validChapter(cs) and not seen[cs] and #list < Scope.MaxChapters then
						seen[cs] = true
						table.insert(list, cs)
					end
				end
				if #list > 0 then
					table.sort(list, function(a: string, b: string)
						local na, nb = tonumber(a), tonumber(b)
						if na and nb then
							return na < nb
						end
						return a < b
					end)
					out[k] = list
					n += 1
				end
			end
		end
	end
	return out
end

function Scope.isAll(s: Scope): boolean
	return next(s) == nil
end

-- "all subjects" made concrete: the player's own subjects (or still all, if the website hasn't said)
function Scope.expand(s: Scope, own: { string }?): Scope
	if not Scope.isAll(s) or not own or #own == 0 then
		return s
	end
	local out: Scope = {}
	for _, k in own do
		out[k] = true
	end
	return out
end

local function intersect(a: { string }, b: { string }): { string }
	local set: { [string]: boolean } = {}
	for _, c in b do
		set[c] = true
	end
	local out = {}
	for _, c in a do
		if set[c] then
			table.insert(out, c)
		end
	end
	return out
end

-- what two players' choices have in common (each already expanded), or nil when nothing: the match's scope
function Scope.overlap(a: Scope, b: Scope): Scope?
	if Scope.isAll(a) then
		return b
	elseif Scope.isAll(b) then
		return a
	end
	local out: Scope = {}
	for k, va in a do
		local vb = b[k]
		if vb ~= nil then
			if va == true then
				out[k] = vb
			elseif vb == true then
				out[k] = va
			else
				local both = intersect(va :: { string }, vb :: { string })
				if #both > 0 then
					out[k] = both
				end
			end
		end
	end
	return if next(out) then out else nil
end

-- does a question (its course title and chapter number) fall in the scope? A question without a chapter number
-- only fits a whole subject.
function Scope.matches(s: Scope, course: string?, number: string?): boolean
	if Scope.isAll(s) then
		return true
	end
	local key = Scope.subjectOf(course)
	local v = key and s[key]
	if v == nil then
		return false
	elseif v == true then
		return true
	end
	if number == nil then
		return false
	end
	for _, c in v :: { string } do
		if c == number then
			return true
		end
	end
	return false
end

-- for the player: "All my subjects", "Computer Science + Business", "Computer Science ch 1, 2, 5, 9"
function Scope.label(s: Scope): string
	if Scope.isAll(s) then
		return "All my subjects"
	end
	local keys = {}
	for k in s do
		table.insert(keys, k)
	end
	table.sort(keys)
	local parts = {}
	for _, k in keys do
		local v = s[k]
		if v == true then
			table.insert(parts, Scope.name(k))
		else
			table.insert(parts, Scope.name(k) .. " ch " .. table.concat(v :: { string }, ", "))
		end
	end
	return table.concat(parts, " + ")
end

-- the shape the website's questions call takes once it can filter (API v7, see docs/website-requests)
function Scope.toApi(s: Scope): { subjects: { string }, chapters: { { subject: string, number: string } } }
	local subjects, chapters = {}, {}
	for k, v in s do
		if v == true then
			table.insert(subjects, k)
		else
			for _, c in v :: { string } do
				table.insert(chapters, { subject = k, number = c })
			end
		end
	end
	table.sort(subjects)
	return { subjects = subjects, chapters = chapters }
end

return Scope
