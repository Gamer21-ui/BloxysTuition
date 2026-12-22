--!strict
-- The study screen (client/UI/StudyPanel): sitting at your flat's study desk or study PC (seats with the attribute
-- Study, Builders/Home) opens it; standing up closes it. Three tabs:
--   * Notes: the student's own notes and their tutor's (the website's "notes"), sorted by subject (StudyRules).
--     Notes are typed by people, so every topic and text goes through Roblox's text filter first.
--   * Questions: a calm practice round of Config.Study.Questions questions from one subject or all of them
--     (the same questions as the mini-games, mistakes coming back included). The answers go to the website like
--     any question round (quiz_answers, game "study_desk": XP for right ones within the daily cap, wrong ones on the
--     Mistakes page). A short rest between rounds.
--   * Homework: what the student still has to hand in (API v8 "homework", asked for in docs/website-requests);
--     until the website has it, the tab says so.
-- Nothing here gives coins or tokens. Not linked: notes and homework stay empty, the questions still work (general
-- ones), so nobody is locked out.
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage.Shared.Config)
local Scope = require(ReplicatedStorage.Shared.Scope)
local StudyRules = require(ReplicatedStorage.Shared.StudyRules)
local Api = require(script.Parent.Api)
local BookService = require(script.Parent.BookService)
local Profiles = require(script.Parent.Profiles)
local Remotes = require(script.Parent.Remotes)
local Questions = require(ServerScriptService.Server.MiniGames.Questions)

local StudyService = {}

local seatedAt: { [Player]: Seat } = {}
local running: { [Player]: boolean } = {}
local restUntil: { [Player]: number } = {}
type NoteOut = { subject: string?, topic: string?, text: string, fromTutor: boolean }
local notesCache: { [Player]: { at: number, list: { NoteOut } } } = {}
local homeworkCache: { [Player]: { at: number, data: { [string]: any } } } = {}

-- the text filter for what this player may see (test mode keeps its own made-up text if Studio can't reach it)
local function filter(player: Player, text: string?): string?
	if not text then
		return nil
	end
	local out = BookService.filter(player, text)
	if not out and Api.isMock() then
		return text
	end
	return out
end

local function subjectsOf(player: Player): { StudyRules.Subject }
	return StudyRules.subjects(Profiles.get(player).balance.subjects)
end

local function keysOf(subjects: { StudyRules.Subject }): { string }
	local keys = {}
	for _, s in subjects do
		table.insert(keys, s.key)
	end
	return keys
end

-- is this player sitting at a study seat right now?
function StudyService.seated(player: Player): boolean
	local seat = seatedAt[player]
	local occupant = seat and seat.Parent and seat.Occupant
	return occupant ~= nil and occupant.Parent ~= nil and occupant.Parent == player.Character
end

-- watch the study seats in a newly placed model (HomeService): sitting opens the screen, standing closes it
function StudyService.attach(model: Instance)
	for _, d in model:GetDescendants() do
		if d:IsA("Seat") and d:GetAttribute("Study") == true then
			local seat = d
			local last: Player? = nil
			seat:GetPropertyChangedSignal("Occupant"):Connect(function()
				if last and seatedAt[last] == seat then
					seatedAt[last] = nil
					Remotes.fire(last, "Open", "StudyClose")
				end
				last = nil
				local h = seat.Occupant
				local p = h and Players:GetPlayerFromCharacter(h.Parent :: Model)
				if p then
					seatedAt[p] = seat
					last = p
					Remotes.fire(p, "Open", "Study")
				end
			end)
		end
	end
end

local function notes(player: Player, keys: { string }): { NoteOut }
	local c = notesCache[player]
	if c and os.clock() - c.at < Config.Study.NotesKeepSeconds then
		return c.list
	end
	local list: { NoteOut } = {}
	if Api.canUse("notes") then
		local ok, r, raw = pcall(Api.notes, player.UserId, Config.Study.Notes, nil)
		if ok and r.ok and raw then
			for _, n in raw do
				local text = filter(player, n.text)
				if text then
					local topic = filter(player, n.topic)
					table.insert(list, { subject = StudyRules.noteSubject(n.topic, keys, n.subject), topic = topic, text = text, fromTutor = n.fromTutor })
				end
			end
		end
	end
	notesCache[player] = { at = os.clock(), list = list }
	return list
end

local function homework(player: Player): { [string]: any }
	if not Api.canUse("homework") then
		return { live = false, list = {} }
	end
	local c = homeworkCache[player]
	if c and os.clock() - c.at < Config.Study.HomeworkKeepSeconds then
		return c.data
	end
	local ok, r = pcall(Api.homework, player.UserId)
	local data: { [string]: any }
	if not ok or not r.ok or type(r.data) ~= "table" then
		data = { live = true, list = {}, problem = "Couldn't load your homework just now. Try again in a moment." }
	elseif r.data.linked == false then
		data = { live = true, linked = false, list = {} }
	else
		local now = os.time()
		local list = {}
		for _, h in StudyRules.parseHomework(r.data) do
			local title = filter(player, h.title)
			if title then
				local due, tone = StudyRules.dueText(h.dueAt, now)
				table.insert(list, { title = title, subject = if h.subject then Scope.name(h.subject) else nil, kind = h.kind, due = due, tone = tone, xp = h.xp })
			end
		end
		data = { live = true, list = list }
	end
	homeworkCache[player] = { at = os.clock(), data = data }
	return data
end

local function info(player: Player): { [string]: any }
	local subjects = subjectsOf(player)
	local b = Profiles.get(player).balance
	return {
		ok = true,
		linked = b.linked,
		subjects = subjects,
		notes = notes(player, keysOf(subjects)),
		homework = homework(player),
		studying = running[player] == true,
		wait = math.max(0, math.ceil((restUntil[player] or 0) - os.clock())),
		questions = Config.Study.Questions,
	}
end

local function send(p: Player, kind: string, data: any)
	Remotes.fire(p, "Match", kind, data)
end

local function round(player: Player, subject: string?)
	running[player] = true
	player:SetAttribute("Studying", true)
	local ok, err = pcall(function()
		local scope: Scope.Scope? = if subject then { [subject] = true } else nil
		local qs = Questions.forPlayers({ player }, Config.Study.Questions, scope)[player] or {}
		local answers = {}
		local right = 0
		for i, q in qs do
			if player.Parent == nil or not StudyService.seated(player) then
				break
			end
			local a = Questions.ask(send, player, q, Config.Study.AnswerSeconds, "Study", i, #qs,
				"Practice: right answers count, and wrong ones come back later so you can fix them.")
			if a then
				table.insert(answers, a)
				if a.choice == q.correct then
					right += 1
				end
			end
		end
		if #answers > 0 then
			local matchId = string.format("study_%d_%d_%s", player.UserId, os.time(), string.sub(HttpService:GenerateGUID(false), 1, 8))
			Questions.report(matchId, { [player] = answers }, "study_desk")
		end
		if player.Parent then
			if #answers == 0 then
				Remotes.toast(player, "Round stopped. Sit down again whenever you're ready.", "warn")
			else
				Remotes.toast(player, string.format("%d of %d right.%s", right, #answers,
					if right < #answers then " The ones you missed come back in a later round." else " Brilliant!"), "good")
			end
		end
	end)
	if not ok then
		warn("[Study] round failed: " .. tostring(err))
	end
	running[player] = nil
	restUntil[player] = os.clock() + Config.Study.RestSeconds
	if player.Parent then
		player:SetAttribute("Studying", nil)
		if StudyService.seated(player) then
			task.wait(3) -- the last answer stays on screen a moment
			if StudyService.seated(player) then
				Remotes.fire(player, "Open", "Study")
			end
		end
	end
end

local function start(player: Player, subject: any): (boolean, string)
	if not StudyService.seated(player) then
		return false, "Sit at your study desk first."
	end
	if running[player] then
		return false, "You're already answering questions."
	end
	if player:GetAttribute("InMatch") or player:GetAttribute("InLiveQuiz") then
		return false, "Finish your game first."
	end
	local left = (restUntil[player] or 0) - os.clock()
	if left > 0 then
		return false, string.format("Take a short break: the next round in %d seconds.", math.ceil(left))
	end
	local key: string? = nil
	if subject ~= nil then
		if type(subject) ~= "string" or not table.find(keysOf(subjectsOf(player)), subject) then
			return false, "Pick one of your subjects."
		end
		key = subject
	end
	task.spawn(round, player, key)
	return true, string.format("%d questions%s. Good luck!", Config.Study.Questions, if key then " on " .. Scope.name(key) else " from your subjects")
end

function StudyService.start()
	Remotes.handle("StudyInfo", 20, function(player)
		return info(player)
	end)
	Remotes.handle("StudyStart", 10, function(player, subject: any)
		local ok, message = start(player, subject)
		return { ok = ok, message = message }
	end)
	Players.PlayerRemoving:Connect(function(player)
		seatedAt[player] = nil
		running[player] = nil
		restUntil[player] = nil
		notesCache[player] = nil
		homeworkCache[player] = nil
	end)
end

return StudyService
