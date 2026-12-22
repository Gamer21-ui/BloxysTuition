--!strict
-- The Book of Knowledge and Comeback at the hub: touching its light (prompt or click) makes the book flip through
-- pages of study notes on that player's screen and stop on a page with a random motivational message from
-- Shared/Motivation. A short cooldown per player stops spam. It gives nothing: no coins, no tokens.
-- Notes: the student's own and their tutor's, from the website's "notes" action (API v6; test mode: fake notes).
-- Notes are typed by people, so each topic and text goes through Roblox's text filter for this player before it is
-- shown; anything the filter can't check is left out. A topic can be missing (null): then only the text shows.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local Motivation = require(ReplicatedStorage.Shared.Motivation)
local Remotes = require(script.Parent.Remotes)
local Api = require(script.Parent.Api)

local BookService = {}

local NEAR = 30 -- closer than this the player sees the page; further away they also get a toast
local NOTES_FOR = 300 -- seconds a player's notes are kept before asking again

local lastAt: { [Player]: number } = {}
local lastIndex: { [Player]: number } = {}
local notesCache: { [Player]: { at: number, list: { string } } } = {}
local rng = Random.new()
local centre = Vector3.zero

-- Roblox's text filter for what this player may see; nil if it can't be checked (then it isn't shown)
local function filtered(player: Player, text: string): string?
	local ok, result = pcall(function()
		local f = TextService:FilterStringAsync(text, player.UserId)
		return f:GetNonChatStringForUserAsync(player.UserId)
	end)
	if ok and type(result) == "string" and result ~= "" then
		return result
	end
	return nil
end

BookService.filter = filtered -- also used by the study screen (StudyService)

local function notesFor(player: Player): { string }
	if not Api.canUse("notes") then
		return {}
	end
	local c = notesCache[player]
	if c and os.clock() - c.at < NOTES_FOR then
		return c.list
	end
	local list = {}
	local ok, r, notes = pcall(Api.notes, player.UserId, 12, nil)
	if ok and r.ok and notes then
		for _, n in notes do
			local raw = string.sub(n.text, 1, Motivation.NoteMax)
			local text = filtered(player, raw)
			local topic = if n.topic then filtered(player, n.topic) else nil
			if Api.isMock() then -- test mode's own made-up notes, in case Studio can't reach the filter
				text = text or raw
				topic = topic or n.topic
			end
			if text then
				table.insert(list, if topic then topic .. "\n" .. text else text)
			end
		end
	end
	notesCache[player] = { at = os.clock(), list = list }
	return list
end

function BookService.read(player: Player)
	local now = os.clock()
	local at = lastAt[player]
	if at and now - at < Motivation.Cooldown then
		return -- quietly ignore: the book is still showing the last message
	end
	lastAt[player] = now
	local i = Motivation.pick(lastIndex[player], rng)
	lastIndex[player] = i
	local message = Motivation.Messages[i]
	Remotes.fire(player, "Book", message, notesFor(player))
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not (root and root:IsA("BasePart") and (root.Position - centre).Magnitude <= NEAR) then
		Remotes.toast(player, message, "good") -- clicked from afar: the page is too far to read
	end
end

function BookService.start(prompt: ProximityPrompt, click: ClickDetector, bookCentre: Vector3)
	centre = bookCentre
	prompt.Triggered:Connect(BookService.read)
	click.MouseClick:Connect(BookService.read)
	Players.PlayerRemoving:Connect(function(player)
		lastAt[player] = nil
		lastIndex[player] = nil
		notesCache[player] = nil
	end)
end

return BookService
