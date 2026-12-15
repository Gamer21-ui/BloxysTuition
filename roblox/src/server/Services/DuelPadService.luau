--!strict
-- The 1v1 pad in the hub (Rivals-style). Step on it and the Duel menu opens: choose all your subjects, some, one,
-- or chapters (Shared/Scope). You wait on the pad until someone whose choice overlaps yours waits too; the two of
-- you then play a Duel Arena 1v1 asked only about what you both chose (the overlap). Stepping off stops waiting.
-- The client only sends its choice; the server cleans it (Scope.normalize, the player's own subjects from the
-- website) and does all the matching.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Scope = require(ReplicatedStorage.Shared.Scope)
local Profiles = require(script.Parent.Profiles)
local Remotes = require(script.Parent.Remotes)
local State = require(script.Parent.State)
local MiniGameService = require(script.Parent.MiniGameService)

local DuelPadService = {}

type Waiting = { player: Player, scope: Scope.Scope, label: string }
local waiting: { Waiting } = {}
local onPad: { [Player]: boolean } = {}
local center: Vector3 = Vector3.zero
local boardText: TextLabel? = nil

local function own(player: Player): { string }?
	local b = Profiles.get(player).balance
	return if b.linked and b.subjects and #b.subjects > 0 then b.subjects else nil
end

local function find(player: Player): number?
	for i, w in waiting do
		if w.player == player then
			return i
		end
	end
	return nil
end

local function refresh()
	if boardText then
		local lines = { if #waiting == 0 then "Stand here to find a duel" else #waiting .. " waiting" }
		for i, w in waiting do
			if i > 4 then
				break
			end
			table.insert(lines, w.label)
		end
		boardText.Text = table.concat(lines, "\n")
	end
	for p in onPad do
		State.push(p)
	end
	for _, w in waiting do
		State.push(w.player)
	end
end

function DuelPadService.leave(player: Player)
	local i = find(player)
	if i then
		table.remove(waiting, i)
		refresh()
	end
end

function DuelPadService.join(player: Player, raw: any): (boolean, string)
	if not onPad[player] then
		return false, "Stand on the 1v1 pad first."
	end
	if MiniGameService.inMatch(player) then
		return false, "You're already in a match."
	end
	local mine = own(player)
	local chosen = Scope.normalize(raw, mine)
	local scope = Scope.expand(chosen, mine)
	DuelPadService.leave(player)
	-- the longest-waiting player whose choice overlaps
	for i, w in waiting do
		local other = w.player
		if other ~= player and other.Parent ~= nil and onPad[other] and not MiniGameService.inMatch(other) then
			local both = Scope.overlap(w.scope, scope)
			if both then
				table.remove(waiting, i)
				refresh()
				local label = Scope.label(both)
				Remotes.toast(other, "Matched with " .. player.DisplayName .. ": " .. label, "good")
				task.spawn(MiniGameService.runMatch, "duel", "1v1", { other, player }, both)
				return true, "Matched with " .. other.DisplayName .. ": " .. label
			end
		end
	end
	table.insert(waiting, { player = player, scope = scope, label = player.DisplayName .. ": " .. Scope.label(chosen) })
	refresh()
	return true, "Waiting for someone whose choice overlaps yours. Stay on the pad."
end

function DuelPadService.start(pad: BasePart, board: TextLabel?)
	center = pad.Position
	boardText = board
	refresh()
	MiniGameService.onPad = function(player: Player): boolean
		return find(player) ~= nil
	end

	State.provide("duelPad", function(player)
		local i = find(player)
		local others = {}
		for _, w in waiting do
			if w.player ~= player then
				table.insert(others, w.label)
			end
		end
		return {
			onPad = onPad[player] == true,
			waiting = i ~= nil,
			label = if i then waiting[i].label else nil,
			subjects = own(player) or Config.DuelPad.DefaultSubjects,
			others = others,
		}
	end)

	Remotes.handle("PadJoin", 10, function(player, raw: any)
		local ok, message = DuelPadService.join(player, raw)
		State.push(player)
		return { ok = ok, message = message }
	end)
	Remotes.handle("PadLeave", 10, function(player)
		DuelPadService.leave(player)
		State.push(player)
		return { ok = true }
	end)

	-- who is standing on the pad (checked a few times a second)
	task.spawn(function()
		while true do
			for _, p in Players:GetPlayers() do
				local c = p.Character
				local root = c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
				local now = false
				if root and not MiniGameService.inMatch(p) then
					local d = root.Position - center
					now = Vector3.new(d.X, 0, d.Z).Magnitude <= Config.DuelPad.Radius and d.Y > -2 and d.Y < 8
				end
				if now and not onPad[p] then
					onPad[p] = true
					Remotes.fire(p, "Open", "Duel")
					State.push(p)
				elseif not now and onPad[p] then
					onPad[p] = nil
					if find(p) then
						DuelPadService.leave(p)
						if not MiniGameService.inMatch(p) then
							Remotes.toast(p, "You stepped off the pad, so you're no longer waiting.", "info")
						end
					end
					Remotes.fire(p, "Open", "DuelClose")
					State.push(p)
				end
			end
			task.wait(0.3)
		end
	end)

	Players.PlayerRemoving:Connect(function(p)
		onPad[p] = nil
		DuelPadService.leave(p)
	end)
end

return DuelPadService
