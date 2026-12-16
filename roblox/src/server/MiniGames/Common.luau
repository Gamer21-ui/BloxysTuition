--!strict
-- Helpers the mini-games share: finding a player's character, freezing during the countdown,
-- teleporting, team outlines, and the context type every game receives.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Shared.Theme)
local Config = require(ReplicatedStorage.Shared.Config)
local SeatService = require(script.Parent.Parent.Services.SeatService)

local Common = {}

export type Context = {
	matchId: string,
	mode: string,
	origin: CFrame, -- centre of this match's arena slot
	players: { Player },
	teams: { [number]: number }?, -- userId -> 1 or 2 (team mode only)
	handicap: { [number]: number }, -- userId -> 1, or more for the smaller side of uneven teams (2v1: the solo player 2)
	status: (text: string) -> (), -- message on everyone's match bar
	send: (kind: string, data: any) -> (), -- raw match event to everyone in the match
	sendTo: (player: Player, kind: string, data: any) -> (), -- raw match event to one player
	out: (player: Player) -> (), -- tell a player they're out and send them back to the hub
	toast: (player: Player, text: string) -> (), -- a short message on one player's screen
	tiers: { [number]: number }, -- userId -> gear tier from the question round: 1 normal, 2 better, 3 overpowered
	scope: { [string]: any }?, -- the 1v1 pad's subjects / chapters (Shared/Scope); nil = each student's own subjects
}

-- A game module returns { name, run = function(ctx) -> ranking }; its label, modes and gear tiers are in
-- Shared/MiniGameCatalog. ranking: groups of user ids from best to worst (ties in one group).
export type Game = {
	name: string,
	run: (Context) -> { { number } },
}

-- a sound from Config.Sounds.Effects on the screens of everyone in the match (to = one player only)
function Common.sfx(ctx: Context, name: string, to: Player?)
	if to then
		ctx.sendTo(to, "sfx", { name = name })
	else
		ctx.send("sfx", { name = name })
	end
end

-- the "3, 2, 1" before a game starts, a tick each, then the start sound
function Common.countdown(ctx: Context)
	for n = 3, 1, -1 do
		ctx.status(tostring(n))
		Common.sfx(ctx, "Countdown")
		task.wait(1)
	end
	Common.sfx(ctx, "Go")
end

-- the gear a player earned in the question round, from Config.Edges[kind] (tier 1 if they have none)
function Common.edge(ctx: Context, kind: string, player: Player): { [string]: any }
	local list = Config.Edges[kind]
	return list[ctx.tiers[player.UserId] or 1] or list[1]
end

-- movement gear (speed, jump) for this game; again after a respawn
function Common.applyMove(player: Player, speed: number?, jump: number?)
	local h = Common.humanoid(player)
	if not h then
		return
	end
	h.UseJumpPower = false
	if speed then
		h.WalkSpeed = speed
	end
	if jump then
		h.JumpHeight = jump
	end
end

function Common.root(player: Player): BasePart?
	local c = player.Character
	if not c then
		return nil
	end
	return c:FindFirstChild("HumanoidRootPart") :: BasePart?
end

function Common.humanoid(player: Player): Humanoid?
	local c = player.Character
	return c and c:FindFirstChildOfClass("Humanoid")
end

function Common.present(player: Player): boolean
	return player.Parent == Players
end

-- still in the game: in the server, has a living character
function Common.alive(player: Player): boolean
	local h = Common.humanoid(player)
	return Common.present(player) and h ~= nil and h.Health > 0 and Common.root(player) ~= nil
end

function Common.teleport(player: Player, cf: CFrame)
	local c = player.Character
	if c then
		SeatService.standUp(player) -- a seated character is welded to its chair
		c:PivotTo(cf + Vector3.new(0, 3, 0))
	end
end

function Common.freeze(player: Player, frozen: boolean)
	local h = Common.humanoid(player)
	if not h then
		return
	end
	if frozen then
		h.WalkSpeed = 0
		h.JumpHeight = 0
		h.UseJumpPower = false
	else
		h.WalkSpeed = 16
		h.JumpHeight = 7.2
	end
end

function Common.outline(player: Player, team: number?)
	local c = player.Character
	if not c then
		return
	end
	local old = c:FindFirstChild("TeamOutline")
	if old then
		old:Destroy()
	end
	if team then
		local hl = Instance.new("Highlight")
		hl.Name = "TeamOutline"
		hl.FillColor = if team == 1 then Theme.Color.TeamA else Theme.Color.TeamB
		hl.OutlineColor = hl.FillColor
		hl.FillTransparency = 0.65
		hl.Parent = c
	end
end

-- how many sides are still standing: players (or teams, in team mode) with someone in `alive`
function Common.sidesLeft(ctx: Context, alive: { [Player]: boolean }): number
	local seen: { [number]: boolean } = {}
	local n = 0
	for p in alive do
		local side = if ctx.teams then ctx.teams[p.UserId] or 0 else p.UserId
		if not seen[side] then
			seen[side] = true
			n += 1
		end
	end
	return n
end

-- the ranking of a last-one-standing game: survivors first (team mode: the whole team still standing wins, more
-- than one team left = a draw), then the ones who went out, last out first. outOrder: groups, first out first.
function Common.lastStanding(ctx: Context, alive: { [Player]: boolean }, outOrder: { { number } }): { { number } }
	local ranking: { { number } } = {}
	if ctx.teams then
		local winTeam: number? = nil
		for p in alive do
			winTeam = ctx.teams[p.UserId]
		end
		if winTeam and Common.sidesLeft(ctx, alive) == 1 then
			local winners, losers = {}, {}
			for _, p in ctx.players do
				table.insert(if ctx.teams[p.UserId] == winTeam then winners else losers, p.UserId)
			end
			return { winners, losers }
		end
		local all = {}
		for _, p in ctx.players do
			table.insert(all, p.UserId)
		end
		return { all } -- draw
	end
	local survivors = {}
	for p in alive do
		table.insert(survivors, p.UserId)
	end
	if #survivors > 0 then
		table.insert(ranking, survivors)
	end
	for i = #outOrder, 1, -1 do
		table.insert(ranking, outOrder[i])
	end
	return ranking
end

-- Spread n spawn points in a circle of radius r round the centre, facing in.
function Common.ring(center: CFrame, n: number, r: number): { CFrame }
	local list = {}
	for i = 1, n do
		local a = (i - 1) / n * math.pi * 2
		local pos = (center * CFrame.new(math.sin(a) * r, 0, math.cos(a) * r)).Position
		table.insert(list, CFrame.lookAt(pos, center.Position))
	end
	return list
end

-- Team spawns: team 1 on the -z side, team 2 on the +z side.
function Common.teamSpawns(center: CFrame, players: { Player }, teams: { [number]: number }, depth: number): { [Player]: CFrame }
	local out: { [Player]: CFrame } = {}
	local count = { 0, 0 }
	for _, p in players do
		local t = teams[p.UserId] or 1
		count[t] += 1
		local x = (count[t] - 1) * 5 - 7.5
		local z = if t == 1 then -depth else depth
		local pos = (center * CFrame.new(x, 0, z)).Position
		out[p] = CFrame.lookAt(pos, center.Position)
	end
	return out
end

return Common
