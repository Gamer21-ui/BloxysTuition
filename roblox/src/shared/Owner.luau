--!strict
-- The owner (FunnyBlox, the tutor): a look in the game nobody else can get, like the website's owner exclusives
-- (the shining gold name, the gold "OWNER" tag, the rainbow frame and the owner crown).
-- Only the server decides who the owner is (Owner.check) and marks them with the player attribute "Owner"; the
-- client only reads that attribute to draw the card and the chat tag.
local Config = require(script.Parent.Config)

local Owner = {}

-- pure, tested. userId: the player's Roblox UserId; role: the website's role for the linked account ("tutor" is the
-- owner on the website); creatorId / creatorIsUser: game.CreatorId, and whether the place belongs to a user (not a group)
function Owner.check(userId: number, role: string?, creatorId: number?, creatorIsUser: boolean?): boolean
	if userId <= 0 then
		return false -- Studio test players (Player1, Player2) are never the owner
	end
	for _, id in Config.Owner.UserIds do
		if id == userId then
			return true
		end
	end
	if creatorIsUser and creatorId == userId then
		return true -- the place is published on the owner's own account
	end
	return role == "tutor"
end

-- the overhead / card name colours: the website's .fb-owner-name gradient (#92400e, #d97706, #facc15)
function Owner.nameGradient(): ColorSequence
	local g = Config.Owner.Gold
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, g[1]),
		ColorSequenceKeypoint.new(0.25, g[2]),
		ColorSequenceKeypoint.new(0.5, g[3]),
		ColorSequenceKeypoint.new(0.75, g[2]),
		ColorSequenceKeypoint.new(1, g[1]),
	})
end

-- the website's .fb-owner-frame conic gradient
function Owner.rainbow(): ColorSequence
	local r = Config.Owner.Rainbow
	local keys = {}
	for i, c in r do
		table.insert(keys, ColorSequenceKeypoint.new((i - 1) / (#r - 1), c))
	end
	return ColorSequence.new(keys)
end

return Owner
