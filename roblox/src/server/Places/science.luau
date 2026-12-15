--!strict
-- ScienceLab: the interaction inside this building. Not made yet: for now it only says so.
-- Idea: Mix something at the bench: a quick experiment with a fizz, colour change or puff of smoke.
-- ctx.owner is the player whose school this is (nil if they left); ctx.isOwner is true when it is their own school;
-- ctx.spot is the marker part the prompt sits on. Never give currency from here without the server checks in
-- EconomyService (the client is never trusted).
local Types = require(script.Parent.Types)

local function use(player: Player, ctx: Types.Context)
	ctx.say(player, ctx.place.name .. ": coming soon.")
end

local Place: Types.Handler = { use = use }
return Place
