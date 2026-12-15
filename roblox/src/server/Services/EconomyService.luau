--!strict
-- Balance refresh and tokens -> coins conversion. Coins and tokens live on the website only;
-- every change is a website call with a request id, so a retry or double click counts once.
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Api = require(script.Parent.Api)
local Profiles = require(script.Parent.Profiles)
local Remotes = require(script.Parent.Remotes)
local State = require(script.Parent.State)

local EconomyService = {}

function EconomyService.requestId(prefix: string): string
	return prefix .. "-" .. string.gsub(HttpService:GenerateGUID(false), "-", "")
end

function EconomyService.start()
	State.provide("account", function(player)
		local s = Profiles.get(player)
		local b = s.balance
		return {
			loaded = s.loaded,
			linked = b.linked,
			name = b.name, -- the website name: this state goes to this player only (never to others, a board or overhead)
			coins = b.coins,
			tokens = b.tokens,
			tier = b.tier,
			level = b.level,
			prestige = b.prestige,
			daysEnrolled = b.daysEnrolled,
			track = if b.track then { name = b.track.name, costPercent = b.track.costPercent, gateDivisor = b.track.gateDivisor } else nil,
			convertStep = b.convertStep or Config.Convert.StepTokens,
			convertRate = b.convertRate or Config.Convert.CoinsPerToken,
			convertMax = b.convertMax,
			siteTheme = b.theme, -- the client turns it into colours (Theme.resolve)
			mock = Api.isMock(),
			configured = Api.isConfigured(),
		}
	end)
	Profiles.onChanged(State.push)

	Remotes.handle("GetState", 30, function(player)
		return State.snapshot(player)
	end)

	Remotes.handle("Refresh", 6, function(player)
		local ok, err = Profiles.refresh(player, 3)
		return { ok = ok, message = err }
	end)

	-- the converter screen opened: read this week's limits (wallet.convert: step, rate, max) so the amount
	-- the student can type is already kept within the weekly coin cap
	Remotes.handle("ConvertInfo", 10, function(player)
		local b = Profiles.get(player).balance
		if not b.linked then
			return { ok = false }
		end
		local r = Api.wallet(player.UserId)
		local c = r.ok and type(r.data) == "table" and r.data.convert
		if type(c) == "table" then
			b.convertStep = tonumber(c.step) or b.convertStep
			b.convertRate = tonumber(c.rate) or b.convertRate
			b.convertMax = tonumber(c.max) or b.convertMax
			if type(r.data.tokens) == "number" then
				b.tokens = r.data.tokens
			end
			if type(r.data.coins) == "number" then
				b.coins = r.data.coins
			end
			Profiles.changed(player)
		end
		return { ok = r.ok }
	end)

	Remotes.handle("Convert", 10, function(player, raw: any)
		local s = Profiles.get(player)
		local b = s.balance
		if not b.linked then
			return { ok = false, message = "Link your account first." }
		end
		local step = b.convertStep or Config.Convert.StepTokens
		if type(raw) ~= "number" or raw ~= raw or raw % 1 ~= 0 or raw < step or raw > 100000 then
			return { ok = false, message = string.format("Convert tokens in steps of %d.", step) }
		end
		local tokens = raw :: number
		if tokens % step ~= 0 then
			return { ok = false, message = string.format("Convert tokens in steps of %d.", step) }
		end
		if tokens > b.tokens then
			return { ok = false, message = "You don't have that many tokens." }
		end
		if b.convertMax and tokens > b.convertMax then
			return { ok = false, message = string.format("You can convert up to %d tokens this week.", b.convertMax) }
		end
		local result: { [string]: any } = { ok = false, message = "Please wait..." }
		Profiles.withLock(player, "convert", function()
			local r, balance, converted = Api.convert(player.UserId, tokens, EconomyService.requestId("cv"))
			if r.ok and balance then
				local gained = converted or (balance.coins - b.coins)
				Profiles.setBalance(player, balance)
				result = { ok = true, message = string.format("Converted %d tokens into %d coins.", tokens, math.max(0, gained)) }
			else
				result = { ok = false, message = r.error }
			end
		end)
		return result
	end)
end

return EconomyService
