--!strict
-- Tall shelves along the side and back walls, each filled with books in subject colours.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

local BOOK_COLORS = { C.Sky, C.Gold, C.Token, C.Glow, C.Danger, C.Good, C.White }

local function shelf(m: Instance, cf: CFrame, length: number, seed: number)
	local h = 8
	Kit.block(m, Vector3.new(length + 0.4, h, 0.3), cf * CFrame.new(0, h / 2, 0.75), C.Wood) -- past the uprights: no shared end faces
	Kit.block(m, Vector3.new(0.3, h, 1.6), cf * CFrame.new(-length / 2, h / 2, 0), C.Wood)
	Kit.block(m, Vector3.new(0.3, h, 1.6), cf * CFrame.new(length / 2, h / 2, 0), C.Wood)
	local rng = Random.new(seed)
	for level = 0, 3 do
		local y = 0.3 + level * 2
		Kit.block(m, Vector3.new(length, 0.25, 1.5), cf * CFrame.new(0, y, 0), C.WoodLight) -- a hair shallower than the uprights
		local x = -length / 2 + 0.4
		while x < length / 2 - 0.6 do
			local bw = rng:NextNumber(0.35, 0.7)
			local bh = rng:NextNumber(1.1, 1.6)
			Kit.block(m, Vector3.new(bw, bh, 1.1), cf * CFrame.new(x + bw / 2, y + 0.125 + bh / 2, 0), BOOK_COLORS[rng:NextInteger(1, #BOOK_COLORS)])
			x += bw + 0.05
		end
	end
end

return function(origin: CFrame): Model
	local m = Kit.model("Bookshelves")
	local y = 1.2
	shelf(m, Kit.at(origin, 0, y, 8.2), 14, 1)
	shelf(m, Kit.at(origin, -10.2, y, 1, 90), 10, 2)
	shelf(m, Kit.at(origin, 10.2, y, 1, -90), 10, 3)
	-- a rolling ladder
	Kit.block(m, Vector3.new(0.3, 9, 0.3), Kit.at(origin, 5.5, y + 4.5, 7) * CFrame.Angles(math.rad(-12), 0, 0), C.Gold)
	Kit.block(m, Vector3.new(0.3, 9, 0.3), Kit.at(origin, 6.7, y + 4.5, 7) * CFrame.Angles(math.rad(-12), 0, 0), C.Gold)
	for i = 1, 6 do
		Kit.block(m, Vector3.new(1.2, 0.2, 0.2), Kit.at(origin, 6.1, y + i * 1.3, 7.4 - i * 0.27), C.Gold)
	end
	return Kit.anchor(m, origin)
end
