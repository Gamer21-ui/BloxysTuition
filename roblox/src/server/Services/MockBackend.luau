--!strict
-- A fake website, used only in Studio when no API key is set, so the whole game can be tried
-- before the real API is live. It forgets everything when the test session stops.
--
-- Link codes it accepts:  ABC234 (O Level student)   FAST22 (A Level student: fast track)
-- Change the starting numbers below to try other situations.

local BoostRules = require(game:GetService("ReplicatedStorage").Shared.BoostRules)

local MockBackend = {}

local START = {
	coins = 9000, -- enough to try every upgrade
	tokens = 60,
	daysEnrolled = 400, -- every stage open; set to 0 to see the week-gates
}

local CODES = {
	ABC234 = "O",
	FAST22 = "A",
}

type Account = { coins: number, tokens: number, tier: string, days: number, name: string }
local accounts: { [number]: Account } = {}
local seenRequests: { [string]: { [string]: any } } = {}

local function profile(id: number): { [string]: any }
	local a = accounts[id]
	if not a then
		return { linked = false }
	end
	return {
		linked = true,
		name = a.name,
		coins = a.coins,
		tokens = a.tokens,
		tier = a.tier,
		days_enrolled = a.days,
		convert_step = 2,
		convert_rate = 2.5,
		convert_max = a.tokens - a.tokens % 2,
	}
end

local function once(requestId: any, fn: () -> (boolean, number, { [string]: any })): (boolean, number, { [string]: any })
	if type(requestId) ~= "string" then
		return false, 400, { error = "Bad request" }
	end
	local prev = seenRequests[requestId]
	if prev then
		local copy = table.clone(prev)
		copy.duplicate = true
		return true, 200, copy
	end
	local ok, status, data = fn()
	if ok then
		seenRequests[requestId] = data
	end
	return ok, status, data
end

function MockBackend.handle(route: string, body: { [string]: any }): (boolean, number, { [string]: any })
	task.wait(0.2) -- feel like a real network call
	local id = body.roblox_id
	if type(id) ~= "number" then
		return false, 400, { error = "Bad request" }
	end

	if route == "balance" then
		return true, 200, profile(id)
	elseif route == "link" then
		local tier = CODES[body.code]
		if not tier then
			return false, 200, { ok = false, error = "That code is wrong or has expired. Make a new one on your profile." }
		end
		accounts[id] = accounts[id]
			or { coins = START.coins, tokens = START.tokens, tier = tier, days = START.daysEnrolled, name = "Test student" }
		local p = profile(id)
		p.ok = true
		return true, 200, p
	end

	local a = accounts[id]
	if not a then
		return false, 200, { ok = false, error = "Link your account first" }
	end

	if route == "convert" then
		return once(body.request_id, function()
			local t = body.tokens
			if type(t) ~= "number" or t < 2 or t % 2 ~= 0 then
				return false, 200, { ok = false, error = "Convert tokens in steps of 2" }
			end
			if a.tokens < t then
				return false, 200, { ok = false, error = "Not enough tokens" }
			end
			a.tokens -= t
			a.coins += math.floor(t * 2.5)
			local p = profile(id)
			p.ok = true
			return true, 200, p
		end)
	elseif route == "spend" then
		return once(body.request_id, function()
			local amount = body.amount
			if type(amount) ~= "number" or amount <= 0 then
				return false, 400, { error = "Bad request" }
			end
			local field = if body.currency == "tokens" then "tokens" else "coins"
			if (a :: any)[field] < amount then
				return false, 200, { ok = false, error = "Not enough " .. field }
			end
			(a :: any)[field] -= amount
			local p = profile(id)
			p.ok = true
			return true, 200, p
		end)
	elseif route == "minigame" then
		return once(body.request_id, function()
			local won = math.max(0, tonumber(body.tokens) or 0)
			local refund = math.max(0, tonumber(body.refund) or 0)
			a.tokens += won + refund
			local p = profile(id)
			p.ok = true
			p.tokens_won = won
			return true, 200, p
		end)
	end
	if route == "boost" then
		local xp, coins = BoostRules.compute(tonumber(body.stages) or 0, if type(body.pet) == "string" then { [body.pet] = true } else {})
		return true, 200, { ok = true, xp_mult = xp, coin_mult = coins }
	end
	return false, 404, { error = "Unknown route" }
end

return MockBackend
