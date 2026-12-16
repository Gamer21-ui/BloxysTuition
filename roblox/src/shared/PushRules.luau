--!strict
-- The push glove's rules, with no Roblox objects in them (tested in tests/run.luau). The server's Push module
-- (server/MiniGames/Push.luau) moves the characters; everything it decides comes from here and Config.Push.
--   strength  the glove's Power from the question round's tier (Config.Edges.push): fast right 1.8, right 1.35,
--             wrong / no answer 1
--   chains    a pushed player who bumps into another pushes them with ChainShare of their own push, at most
--             ChainDepth bumps after the first push
--   caps      MaxSpeed for every push, a short force (Seconds), Immune seconds between two pushes on the same
--             player, FloatSeconds in the air and FloatCooldown between two floats
local Config = require(script.Parent.Config)

local PushRules = {}

export type Spot = { id: number, x: number, z: number }

-- the glove for a gear tier (1 normal, 2 better, 3 the best)
function PushRules.glove(tier: number?): { [string]: any }
	local list = Config.Edges.push
	return list[math.clamp(math.floor(tier or 1), 1, #list)]
end

-- sideways speed and upward speed of a push with this power, `depth` bumps down a chain (0 = the push itself)
function PushRules.speed(power: number, depth: number): (number, number)
	local P = Config.Push
	local share = P.ChainShare ^ math.max(0, depth)
	local side = math.min(P.Speed * math.max(0, power) * share, P.MaxSpeed)
	local up = math.min(P.Lift * share, P.MaxSpeed)
	-- the whole velocity stays under the cap too
	local total = math.sqrt(side * side + up * up)
	if total > P.MaxSpeed then
		local k = P.MaxSpeed / total
		side, up = side * k, up * k
	end
	return side, up
end

-- may this player push again? (their glove's cooldown since their last push)
function PushRules.ready(now: number, lastPush: number?, cooldown: number): boolean
	return lastPush == nil or now - lastPush >= cooldown
end

-- can this player be pushed now? (not within Immune seconds of the last push on them)
function PushRules.open(now: number, pushedAt: number?): boolean
	return pushedAt == nil or now - pushedAt >= Config.Push.Immune
end

-- does this push make the target sit in the air? roll: math.random() (0..1). Only a direct push, and not twice
-- within FloatCooldown for the same player.
function PushRules.floats(roll: number, depth: number, now: number, lastFloat: number?): boolean
	local P = Config.Push
	if depth > 0 or roll >= P.FloatChance then
		return false
	end
	return lastFloat == nil or now - lastFloat >= P.FloatCooldown
end

-- does a pushed player moving this fast (sideways) still bump someone, `depth` bumps down the chain?
function PushRules.chains(depth: number, speed: number): boolean
	local P = Config.Push
	return depth < P.ChainDepth and speed >= P.ChainMinSpeed
end

-- who the push hits: the nearest player within reach in front of `me` (look = the way they face, flat).
-- others: everyone who may be pushed (the caller leaves out the pusher, team mates and players who are out).
function PushRules.pick(me: { x: number, z: number, lx: number, lz: number }, others: { Spot }, reach: number): number?
	local cone = Config.Push.Cone
	local lookLen = math.sqrt(me.lx * me.lx + me.lz * me.lz)
	local lx, lz = if lookLen > 1e-6 then me.lx / lookLen else 0, if lookLen > 1e-6 then me.lz / lookLen else 1
	local best: number? = nil
	local bestDist = reach
	for _, o in others do
		local dx, dz = o.x - me.x, o.z - me.z
		local dist = math.sqrt(dx * dx + dz * dz)
		if dist <= bestDist then
			-- right on top of each other counts whichever way you face
			local inFront = dist < 1.5 or (dx * lx + dz * lz) / dist >= cone
			if inFront then
				best, bestDist = o.id, dist
			end
		end
	end
	return best
end

-- the way a push sends the target: from the pusher to the target, flat; when they stand on the same spot, the
-- way the pusher faces
function PushRules.direction(fromX: number, fromZ: number, toX: number, toZ: number, lookX: number, lookZ: number): (number, number)
	local dx, dz = toX - fromX, toZ - fromZ
	local len = math.sqrt(dx * dx + dz * dz)
	if len < 0.05 then
		dx, dz = lookX, lookZ
		len = math.sqrt(dx * dx + dz * dz)
		if len < 1e-6 then
			return 0, 1
		end
	end
	return dx / len, dz / len
end

-- a velocity cut down to the cap (the server checks every pushed player with this until they land)
function PushRules.clamp(vx: number, vy: number, vz: number, max: number?): (number, number, number)
	local cap = max or Config.Push.MaxSpeed
	local len = math.sqrt(vx * vx + vy * vy + vz * vz)
	if len <= cap or len < 1e-6 then
		return vx, vy, vz
	end
	local k = cap / len
	return vx * k, vy * k, vz * k
end

return PushRules
