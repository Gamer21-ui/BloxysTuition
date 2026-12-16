--!strict
-- Tutor events (Shared/EventRules, Config.Events). The tutor switches them on in the website's Tutor HQ; every
-- server asks the website's `events` action every PollSeconds. Missing, broken, or the call failing (a website
-- without it answers 400 / 503 sql_update_needed) = off, quietly.
--   * exam week double XP: a banner on every screen. The website doubles the XP it pays and answers with the
--     doubled numbers; the game never doubles anything itself.
--   * live quiz: live_quiz_at is when the tutor pressed Start (it stays set for 10 minutes). Each server runs it
--     once per press, LeadInSeconds after it first sees it (LiveQuizService).
-- Test mode (Studio, no API key): Workspace attributes TestDoubleXp and TestLiveQuiz (see MockBackend).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local EventRules = require(ReplicatedStorage.Shared.EventRules)
local Api = require(script.Parent.Api)
local Remotes = require(script.Parent.Remotes)
local State = require(script.Parent.State)
local LiveQuizService = require(script.Parent.LiveQuizService)

local EventService = {}

local current: EventRules.Events = { doubleXp = false, liveQuizAt = nil }
local offset = 0 -- the website's clock minus this server's (from the `time` in each answer)
local lastRun: number? = nil -- the last live quiz press this server ran (one press = one quiz)
local startsAt: number? = nil -- this server's live quiz begins at this os.time() (the lead-in)

function EventService.get(): EventRules.Events
	return current
end

local function pushAll()
	for _, p in Players:GetPlayers() do
		State.push(p)
	end
end

local function apply(next: EventRules.Events)
	local was = current
	current = next
	if next.doubleXp and not was.doubleXp then
		for _, p in Players:GetPlayers() do
			Remotes.toast(p, "Exam week: double XP is on! The XP you earn counts twice.", "good")
			Remotes.fire(p, "Match", "sfx", { name = "DoubleXp" })
		end
		print("[Events] Exam week double XP: on")
	elseif was.doubleXp and not next.doubleXp then
		print("[Events] Exam week double XP: off")
	end
	if next.liveQuizAt ~= was.liveQuizAt then
		print("[Events] Live quiz: " .. (if next.liveQuizAt then "pressed at " .. os.date("!%H:%M:%S UTC", next.liveQuizAt) else "none"))
	end
	if next.doubleXp ~= was.doubleXp or next.liveQuizAt ~= was.liveQuizAt then
		pushAll()
	end
end

local function poll()
	local raw, siteTime = Api.events()
	if siteTime then
		offset = siteTime - os.time()
	end
	apply(EventRules.parse(raw)) -- nil (no answer, an old website) = all off
end

-- start this server's quiz for the press at `at`: a lead-in message, then the questions
local function startQuiz(at: number)
	lastRun = at
	local lead = Config.Events.LiveQuiz.LeadInSeconds
	startsAt = os.time() + lead
	pushAll()
	for _, p in Players:GetPlayers() do
		Remotes.toast(p, string.format("Live quiz in the hub in %d seconds! Stay out of the queues to join.", lead), "info")
	end
	task.delay(lead, function()
		startsAt = nil
		LiveQuizService.run(at) -- (pushes the state itself while it runs)
		pushAll()
	end)
end

function EventService.start()
	State.provide("events", function(_player: Player)
		return { doubleXp = current.doubleXp, live = LiveQuizService.running(), startsAt = startsAt }
	end)
	task.spawn(function()
		while true do
			if #Players:GetPlayers() > 0 then -- (an empty server asks nothing)
				pcall(poll)
			end
			local at = current.liveQuizAt
			if at and at ~= lastRun and not LiveQuizService.running() and not startsAt
				and EventRules.phase(os.time() + offset, at) == "now" then
				startQuiz(at)
			end
			task.wait(Config.Events.PollSeconds)
		end
	end)
end

return EventService
