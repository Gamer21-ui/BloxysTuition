--!strict
-- The push glove, used in Push Off, Falling Tiles and Duel Arena. All on the server: the client only clicks (the
-- Tool's Activated); who gets pushed, how hard and how far is decided here with Shared/PushRules and Config.Push.
--   * the push: a lunge, a small shock ring, and the nearest player in front within reach is pushed away for a
--     moment (a LinearVelocity for Config.Push.Seconds, never faster than MaxSpeed)
--   * strength: the glove of the player's question-round tier (Config.Edges.push): fast right = the strongest
--   * floats: now and then (FloatChance) the target sits in the air for FloatSeconds, then falls
--   * chains: a pushed player who bumps into another pushes them too, with ChainShare of the force, at most
--     ChainDepth bumps; a pushed player can't be pushed again for Immune seconds
--   * team mode: no pushing your own team mates (a chain bump can still knock anyone)
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local Theme = require(ReplicatedStorage.Shared.Theme)
local PushRules = require(ReplicatedStorage.Shared.PushRules)
local SoundKit = require(ReplicatedStorage.Shared.SoundKit)
local Common = require(script.Parent.Common)

local Push = {}

Push.ToolName = "Push Glove"

export type Options = {
	players: { Player },
	tiers: { [number]: number }, -- userId -> question-round tier (1..3)
	teams: { [number]: number }?, -- userId -> team (team mode)
	isIn: (Player) -> boolean, -- still in the game: may push and be pushed
	onPushed: ((target: Player, by: Player) -> ())?, -- e.g. who pushed whom last, for messages
	inHand: boolean?, -- false: the glove waits in the hotbar (Duel Arena: the answers are the main weapon)
}

export type Handle = {
	stop: () -> (),
	equip: (Player) -> (), -- hand the glove back (after a respawn or a teleport)
	lastPusher: (Player) -> Player?,
}

-- the glove: a boxing glove on the right hand (a rounded fist pushed forward, a thumb, a white cuff with a stripe),
-- red, or the team colour in team games; the best one is gold and glows. In a tool, -Z points where the fist
-- punches and +Z back up the arm.
local GLOVE_RED = Color3.fromRGB(205, 45, 45)

local function makeGlove(tier: number, color: Color3, name: string): Tool
	local tool = Instance.new("Tool")
	tool.Name = Push.ToolName
	tool.ToolTip = name .. ": click to push"
	tool.CanBeDropped = false
	tool.RequiresHandle = true
	local g = if tier == 3 then 1.3 elseif tier == 2 then 1.15 else 1
	tool.GripPos = Vector3.new(0, 0, 0.2 * g)
	local main = if tier == 3 then Theme.Color.Gold else color
	local look = if tier == 3 then Enum.Material.Neon else Enum.Material.SmoothPlastic
	local function piece(name: string, shape: Enum.PartType, size: Vector3, at: CFrame, c: Color3, m: Enum.Material): Part
		local part = Instance.new("Part")
		part.Name = name
		part.Shape = shape
		part.Size = size * g
		part.CFrame = at
		part.Color = c
		part.Material = m
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.Massless = true
		part.Parent = tool
		return part
	end
	local h = piece("Handle", Enum.PartType.Ball, Vector3.new(1.6, 1.6, 1.6), CFrame.new(), main, look)
	local turn = CFrame.Angles(0, math.rad(90), 0) -- a cylinder's length is its X: turn it along the arm
	local parts = {
		piece("Knuckles", Enum.PartType.Ball, Vector3.new(1.35, 1.35, 1.35), CFrame.new(0, 0.1 * g, -0.5 * g), main, look),
		piece("Thumb", Enum.PartType.Ball, Vector3.new(0.7, 0.7, 0.7), CFrame.new(-0.62 * g, 0.3 * g, -0.1 * g), main, look),
		piece("Cuff", Enum.PartType.Cylinder, Vector3.new(0.75, 1.25, 1.25), CFrame.new(0, 0, 0.95 * g) * turn, Theme.Color.White, Enum.Material.SmoothPlastic),
		piece("Stripe", Enum.PartType.Cylinder, Vector3.new(0.18, 1.3, 1.3), CFrame.new(0, 0, 0.75 * g) * turn, main, look),
	}
	for _, part in parts do
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = h
		weld.Part1 = part
		weld.Parent = h
	end
	if tier == 3 then
		local light = Instance.new("PointLight")
		light.Color = Theme.Color.Gold
		light.Range = 8
		light.Brightness = 1.5
		light.Parent = h
	end
	return tool
end

-- a quick ring of air in front of the pusher (one part, gone in a quarter of a second)
local function shockRing(root: BasePart, strong: boolean)
	local ring = Instance.new("Part")
	ring.Shape = Enum.PartType.Cylinder
	ring.Anchored = true
	ring.CanCollide = false
	ring.CanQuery = false
	ring.CanTouch = false
	ring.CastShadow = false
	ring.Material = Enum.Material.Neon
	ring.Color = if strong then Theme.Color.Gold else Theme.Color.Sky
	ring.Transparency = 0.35
	ring.Size = Vector3.new(0.2, 1.5, 1.5)
	-- a cylinder's round faces point along its X axis: turn it to face where the pusher looks
	ring.CFrame = CFrame.lookAt(root.Position + root.CFrame.LookVector * 2.5, root.Position + root.CFrame.LookVector * 5) * CFrame.Angles(0, math.rad(90), 0)
	ring.Parent = workspace
	local grow = if strong then 6 else 4.5
	TweenService:Create(ring, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = Vector3.new(0.2, grow, grow),
		Transparency = 1,
		CFrame = ring.CFrame * CFrame.new(-2, 0, 0),
	}):Play()
	Debris:AddItem(ring, 0.3)
end

-- push the character away: a short LinearVelocity on its root (the force goes, then it's just falling)
local function shove(root: BasePart, vx: number, vy: number, vz: number)
	local att = Instance.new("Attachment")
	att.Name = "PushAttachment"
	att.Parent = root
	local lv = Instance.new("LinearVelocity")
	lv.Name = "Push"
	lv.Attachment0 = att
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.MaxForce = 1e5
	lv.VectorVelocity = Vector3.new(PushRules.clamp(vx, vy, vz))
	lv.Parent = root
	Debris:AddItem(lv, Config.Push.Seconds)
	Debris:AddItem(att, Config.Push.Seconds)
end

function Push.arm(o: Options): Handle
	local P = Config.Push
	local tools: { [Player]: Tool } = {}
	local lastPush: { [Player]: number } = {}
	local pushedAt: { [Player]: number } = {}
	local lastFloat: { [Player]: number } = {}
	local floating: { [Player]: BasePart } = {}
	local pusherOf: { [Player]: Player } = {}
	-- pushed players who can still bump others: depth down the chain, until when, power, who started it
	type Moving = { depth: number, untilAt: number, power: number, by: Player }
	local moving: { [Player]: Moving } = {}
	local conns: { RBXScriptConnection } = {}
	local stopped = false

	local function sameTeam(a: Player, b: Player): boolean
		local t = o.teams
		return t ~= nil and t[a.UserId] ~= nil and t[a.UserId] == t[b.UserId]
	end

	local function canBePushed(p: Player, now: number): boolean
		return o.isIn(p) and Common.alive(p) and floating[p] == nil and PushRules.open(now, pushedAt[p])
	end

	local function land(p: Player)
		local root = floating[p]
		floating[p] = nil
		if root and root.Parent then
			root.Anchored = false
		end
		local h = Common.humanoid(p)
		if h then
			h.Sit = false
		end
	end

	-- push `target` along (dx, dz) with this power, `depth` bumps down a chain started by `by`
	local function apply(target: Player, dx: number, dz: number, power: number, depth: number, by: Player)
		local root = Common.root(target)
		if not root or stopped then
			return
		end
		local now = os.clock()
		pushedAt[target] = now
		pusherOf[target] = by
		local side, up = PushRules.speed(power, depth)
		if PushRules.floats(math.random(), depth, now, lastFloat[target]) then
			-- the funny one: up a little, sitting in the air, then down with a softer push
			lastFloat[target] = now
			floating[target] = root
			root.Anchored = true
			local h = Common.humanoid(target)
			if h then
				h.Sit = true
			end
			SoundKit.effect("PushFloat", root)
			TweenService:Create(root, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				CFrame = root.CFrame + Vector3.new(dx * 1.5, P.FloatHeight, dz * 1.5),
			}):Play()
			task.delay(P.FloatSeconds, function()
				if floating[target] ~= root then
					return -- already let go (the game ended, or they left)
				end
				land(target)
				if root.Parent and o.isIn(target) then
					shove(root, dx * side * 0.5, 0, dz * side * 0.5)
				end
			end)
		else
			shove(root, dx * side, up, dz * side)
			if PushRules.chains(depth, side) then
				moving[target] = { depth = depth, untilAt = now + P.Seconds + 0.6, power = power, by = by }
			end
			SoundKit.effect(if depth == 0 then "PushHit" else "PushChain", root)
		end
		if o.onPushed then
			task.spawn(o.onPushed, target, by)
		end
	end

	local function tryPush(p: Player)
		if stopped or not o.isIn(p) or not Common.alive(p) or floating[p] then
			return
		end
		local glove = PushRules.glove(o.tiers[p.UserId])
		local now = os.clock()
		if not PushRules.ready(now, lastPush[p], glove.Cooldown) then
			return
		end
		lastPush[p] = now
		local me = Common.root(p)
		if not me then
			return
		end
		local tool = tools[p]
		if tool then
			local anim = Instance.new("StringValue")
			anim.Name = "toolanim"
			anim.Value = "Lunge" -- the default Animate script's lunge
			anim.Parent = tool
			Debris:AddItem(anim, 0.5)
		end
		shockRing(me, glove.Power >= Config.Edges.push[3].Power)
		SoundKit.effect("Push", me)
		local others: { PushRules.Spot } = {}
		local byId: { [number]: Player } = {}
		for _, other in o.players do
			local r = Common.root(other)
			if other ~= p and r and not sameTeam(p, other) and canBePushed(other, now) then
				table.insert(others, { id = other.UserId, x = r.Position.X, z = r.Position.Z })
				byId[other.UserId] = other
			end
		end
		local look = me.CFrame.LookVector
		local hit = PushRules.pick({ x = me.Position.X, z = me.Position.Z, lx = look.X, lz = look.Z }, others, glove.Reach)
		local target = hit and byId[hit]
		local tr = target and Common.root(target)
		if target and tr then
			local dx, dz = PushRules.direction(me.Position.X, me.Position.Z, tr.Position.X, tr.Position.Z, look.X, look.Z)
			apply(target, dx, dz, glove.Power, 0, p)
		end
	end

	local function equip(p: Player)
		if stopped or not o.isIn(p) then
			return
		end
		local tool = tools[p]
		if not tool or not tool.Parent then
			local tier = math.clamp(o.tiers[p.UserId] or 1, 1, 3)
			local team = o.teams and o.teams[p.UserId]
			local color = if team == 2 then Theme.Color.TeamB elseif team == 1 then Theme.Color.TeamA else GLOVE_RED
			tool = makeGlove(tier, color, PushRules.glove(tier).Name)
			tools[p] = tool;
			(tool :: Tool).Activated:Connect(function()
				tryPush(p)
			end)
		end
		local backpack = p:FindFirstChildOfClass("Backpack")
		local h = Common.humanoid(p)
		if (tool :: Tool).Parent ~= p.Character and backpack then
			(tool :: Tool).Parent = backpack
		end
		if h and h.Health > 0 and o.inHand ~= false then
			h:EquipTool(tool :: Tool)
		end
	end

	-- chain bumps and clean-up, checked every frame (only a handful of players are ever moving)
	local nextTidy = 0
	table.insert(conns, RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if next(moving) == nil and now < nextTidy then
			return -- nobody pushed is moving: nothing to do this frame
		end
		for p, m in moving do
			local root = Common.root(p)
			if now > m.untilAt or not root or not o.isIn(p) then
				moving[p] = nil
				continue
			end
			local v = root.AssemblyLinearVelocity
			local speed = math.sqrt(v.X * v.X + v.Z * v.Z)
			if not PushRules.chains(m.depth, speed) then
				continue
			end
			for _, other in o.players do
				local r = Common.root(other)
				if other ~= p and other ~= m.by and r and canBePushed(other, now) then
					local offset = r.Position - root.Position
					if offset.Magnitude <= P.ChainRadius then
						local dx, dz = PushRules.direction(root.Position.X, root.Position.Z, r.Position.X, r.Position.Z, v.X, v.Z)
						apply(other, dx, dz, m.power, m.depth + 1, m.by)
						moving[p] = nil -- one bump each: the force passes on
						break
					end
				end
			end
		end
		-- whoever is out loses the glove, and nobody stays floating once they're out (5 times a second is plenty)
		if now < nextTidy then
			return
		end
		nextTidy = now + 0.2
		for p, tool in tools do
			if not o.isIn(p) then
				tool:Destroy()
				tools[p] = nil
				if floating[p] then
					land(p)
				end
			end
		end
	end))

	for _, p in o.players do
		equip(p)
	end

	local handle: Handle = {
		stop = function()
			stopped = true
			for _, c in conns do
				c:Disconnect()
			end
			for p in floating do
				land(p)
			end
			for _, tool in tools do
				tool:Destroy()
			end
			table.clear(tools)
			table.clear(moving)
		end,
		equip = equip,
		lastPusher = function(p: Player): Player?
			local at = pushedAt[p]
			if at and os.clock() - at < 6 then
				return pusherOf[p]
			end
			return nil
		end,
	}
	return handle
end

return Push
