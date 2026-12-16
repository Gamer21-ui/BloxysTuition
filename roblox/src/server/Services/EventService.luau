--!strict
-- Tutor events (Shared/EventRules, Config.Events). The tutor switches them on in the website's Tutor HQ; the game
-- asks the website every PollSeconds (ping's `events` field; any other answer that carries `events` counts too).
-- Missing or broken = off.
--   * exam week double XP: shown on every HUD (the website pays it: the game never pays XP itself)
--   * live quiz: at live_quiz_at, LiveQuizService runs a quiz for everyone in the hub, with warnings before it
-- Test mode (Studio, no API key): Workspace attributes TestDoubleXp and TestLiveQuizIn (see MockBackend).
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
local lastCarried = 0 -- os.clock() when an answer last carried `events`
local ran: { [number]: boolean } = {} -- live quizzes this server has run (by start time)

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
			Remotes.toast(p, "Exam week: double XP is on! Everything you earn on the website counts twice.", "good")
			Remotes.fire(p, "Match", "sfx", { name = "DoubleXp" })
		end
		print("[Events] Exam week double XP: on")
	elseif was.doubleXp and not next.doubleXp then
		print("[Events] Exam week double XP: off")
	end
	if next.liveQuizAt ~= was.liveQuizAt then
		print("[Events] Live quiz: " .. (if next.liveQuizAt then "at " .. os.date("!%Y-%m-%d %H:%M UTC", next.liveQuizAt) else "none"))
	end
	if next.doubleXp ~= was.doubleXp or next.liveQuizAt ~= was.liveQuizAt then
		pushAll()
	end
end

-- an answer from the website that carried `events`
local function seen(raw: any)
	lastCarried = os.clock()
	apply(EventRules.parse(raw))
end

local function poll()
	local ok, raw = Api.events()
	if not ok then
		return -- the website didn't answer: keep what we had
	end
	if raw == nil and os.clock() - lastCarried < Config.Events.PollSeconds * 3 then
		return -- the ping doesn't carry it, but another answer did lately: that one counts
	end
	apply(EventRules.parse(raw)) -- (missing = off)
end

function EventService.start()
	Api.onEvents = function(raw: any)
		seen(raw)
	end
	State.provide("events", function(_player: Player)
		return { doubleXp = current.doubleXp, liveQuizAt = current.liveQuizAt, overCap = Config.Events.DoubleXpOverCap, live = LiveQuizService.running() }
	end)
	task.spawn(function()
		while true do
			pcall(poll)
			task.wait(Config.Events.PollSeconds)
		end
	end)
	-- the live quiz: warnings before it, then the quiz itself (once per start time)
	task.spawn(function()
		local last = os.time()
		while true do
			task.wait(1)
			local now = os.time()
			local at = current.liveQuizAt
			if at and not ran[at] then
				for _, s in EventRules.warnings(at, last, now) do
					local text = if s >= 60 then string.format("Live quiz in the hub in %d minute%s!", s // 60, if s >= 120 then "s" else "")
						else string.format("Live quiz in the hub in %d seconds!", s)
					for _, p in Players:GetPlayers() do
						Remotes.toast(p, text, "info")
					end
				end
				if EventRules.phase(now, at) == "now" and not LiveQuizService.running() then
					ran[at] = true
					task.spawn(LiveQuizService.run, at)
				end
			end
			last = now
		end
	end)
end

return EventService
