--!strict
-- Pure rules for the study apartment's shop (Shared/HomeCatalog): prices, what a player owns, whether they may buy.
-- No Roblox services, so the server, the Home menu and the tests all agree. The server's answer is the one that
-- counts: it charges through the website (Api.spend) and keeps what is owned in a DataStore.
local Config = require(script.Parent.Config)
local Catalog = require(script.Parent.HomeCatalog)

local HomeRules = {}

export type Owned = { [string]: number } -- item id -> when it was bought (os.time)
export type Pricing = { costPercent: number }

local function roundTo(n: number, step: number): number
	return math.max(step, math.floor(n / step + 0.5) * step)
end

-- the price for this student: the A Level fast track pays the same share as for tycoon upgrades
-- (TycoonRules.pricing gives the pricing); free items stay free
function HomeRules.cost(itemId: string, pricing: Pricing?): number
	local item = Catalog.ById[itemId]
	assert(item, "unknown home item " .. itemId)
	if item.cost <= 0 then
		return 0
	end
	if pricing and pricing.costPercent < 100 then
		return roundTo(item.cost * pricing.costPercent / 100, Config.Tycoon.PriceStep)
	end
	return item.cost
end

-- every item's price, for the menu
function HomeRules.prices(pricing: Pricing?): { [string]: number }
	local out = {}
	for _, item in Catalog.List do
		out[item.id] = HomeRules.cost(item.id, pricing)
	end
	return out
end

function HomeRules.owns(owned: Owned, itemId: string): boolean
	local item = Catalog.ById[itemId]
	return item ~= nil and (item.starter == true or owned[itemId] ~= nil)
end

-- what was saved, cleaned: known items only, starters never stored (everyone has them anyway)
function HomeRules.sanitize(raw: any): Owned
	local out: Owned = {}
	if type(raw) == "table" and type(raw.owned) == "table" then
		for id, t in raw.owned do
			local item = type(id) == "string" and Catalog.ById[id] or nil
			if item and not item.starter and type(t) == "number" then
				out[id] = t
			end
		end
	end
	return out
end

function HomeRules.canBuy(owned: Owned, itemId: any, linked: boolean, coins: number, pricing: Pricing?): (boolean, string?)
	local item = type(itemId) == "string" and Catalog.ById[itemId] or nil
	if not item then
		return false, "Unknown item."
	end
	if HomeRules.owns(owned, item.id) then
		return false, if item.starter then item.name .. " is already yours." else "You already have " .. item.name .. "."
	end
	if not linked then
		return false, "Link your account first."
	end
	local price = HomeRules.cost(item.id, pricing)
	if coins < price then
		return false, string.format("Needs %d coins.", price)
	end
	return true, nil
end

-- the request id for buying an item: one per student and item, so the website charges it once ever
function HomeRules.requestId(userId: number, itemId: string): string
	return "home-" .. userId .. "-" .. itemId
end

return HomeRules
