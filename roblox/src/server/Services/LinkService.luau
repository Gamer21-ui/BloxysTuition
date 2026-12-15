--!strict
-- Phase 4: the student types the 6-character code from their profile; the website checks it
-- (10 minutes, single use) and ties that student to this Roblox account (Player.UserId, which
-- only the server knows for sure).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local LinkCode = require(ReplicatedStorage.Shared.LinkCode)
local Api = require(script.Parent.Api)
local Profiles = require(script.Parent.Profiles)
local Remotes = require(script.Parent.Remotes)

local LinkService = {}

function LinkService.start()
	Remotes.handle("Link", Config.Link.TriesPerMinute, function(player: Player, raw: any)
		if Profiles.get(player).balance.linked then
			return { ok = true, message = "You're already linked." }
		end
		local code, problem = LinkCode.check(if type(raw) == "string" then raw else nil)
		if not code then
			return { ok = false, message = problem }
		end
		local result: { [string]: any } = { ok = false, message = "Please wait..." }
		local ran = Profiles.withLock(player, "link", function()
			local r, balance = Api.link(player.UserId, code)
			if r.ok and balance then
				balance.linked = true
				Profiles.setBalance(player, balance)
				-- the link answer may be short; get the full balance too
				Profiles.get(player).lastRefresh = 0
				Profiles.refresh(player)
				result = { ok = true, message = "Linked! Welcome, " .. (balance.name or player.DisplayName) .. "." }
			else
				result = { ok = false, message = r.error or "That code didn't work." }
			end
		end)
		if not ran then
			return { ok = false, message = "Already checking a code..." }
		end
		return result
	end)
end

return LinkService
