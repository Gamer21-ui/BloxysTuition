--!strict
-- Quiz Battle rules that don't need Roblox: the edge each right answer gives, and the final ranking.
local Config = require(script.Parent.Config)

local Rules = {}

export type Edge = { right: number, health: number, damage: number }

function Rules.edge(right: number): Edge
	local q = Config.QuizBattle
	local r = math.clamp(math.floor(right), 0, q.Questions)
	return { right = r, health = q.BaseHealth + q.HealthPerRight * r, damage = 1 + q.DamagePerRight * r }
end

export type Fighter = { id: number, outAt: number?, healthShare: number, team: number? }

-- Ranking from best to worst (groups are ties). Still standing beats knocked out; among those standing, more of
-- their health left (as a share of their maximum) is better; among those out, the later one is better.
-- Teams: the team with a bigger share of its players standing wins (so 2v1 is fair: the solo player standing
-- counts as their whole team); then the higher average health share; equal is a draw.
function Rules.rank(fighters: { Fighter }, teams: boolean): { { number } }
	if teams then
		local standing, share = { 0, 0 }, { 0, 0 }
		local members: { { number } } = { {}, {} }
		for _, f in fighters do
			local t = if f.team == 2 then 2 else 1
			table.insert(members[t], f.id)
			if not f.outAt then
				standing[t] += 1
				share[t] += f.healthShare
			end
		end
		local function part(n: number, t: number): number
			return if #members[t] > 0 then n / #members[t] else 0
		end
		local function better(a: number, b: number): boolean
			local sa, sb = part(standing[a], a), part(standing[b], b)
			if math.abs(sa - sb) > 1e-6 then
				return sa > sb
			end
			return part(share[a], a) > part(share[b], b) + 1e-6
		end
		if better(1, 2) then
			return { members[1], members[2] }
		elseif better(2, 1) then
			return { members[2], members[1] }
		end
		local all = table.clone(members[1])
		for _, id in members[2] do
			table.insert(all, id)
		end
		return { all }
	end
	local list = table.clone(fighters)
	local function key(f: Fighter): number
		-- standing: 1e6 + share; out: the time they went out (later = higher)
		return if f.outAt then f.outAt else 1e6 + f.healthShare
	end
	table.sort(list, function(a, b)
		return key(a) > key(b)
	end)
	local ranking: { { number } } = {}
	local last: number? = nil
	for _, f in list do
		local k = key(f)
		if last and math.abs(k - last) < 1e-6 then
			table.insert(ranking[#ranking], f.id)
		else
			table.insert(ranking, { f.id })
		end
		last = k
	end
	return ranking
end

return Rules
