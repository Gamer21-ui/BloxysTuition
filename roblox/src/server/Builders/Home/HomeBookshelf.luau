--!strict
-- A tall bookshelf for the flat: five shelves of books and folders in subject colours. Wall behind at +z.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("HomeBookshelf")
	local w, d, h = 6, 1.4, 7.5
	Kit.block(m, Vector3.new(w, h, 0.2), Kit.at(origin, 0, h / 2, d / 2 - 0.1), C.Wood)
	for _, x in { -w / 2 + 0.15, w / 2 - 0.15 } do
		Kit.block(m, Vector3.new(0.3, h, d), Kit.at(origin, x, h / 2, 0), C.Wood)
	end
	local colors = { C.Sky, C.Gold, C.Token, C.Good, C.Danger, C.Glow, C.Royal }
	local rng = Random.new(7)
	for s = 0, 4 do
		local y = 0.2 + s * 1.5
		Kit.block(m, Vector3.new(w - 0.3, 0.2, d - 0.2), Kit.at(origin, 0, y, 0), C.WoodLight, Enum.Material.Wood)
		if s < 4 then
			local x = -w / 2 + 0.5
			while x < w / 2 - 0.7 do
				local thick = rng:NextNumber(0.25, 0.45)
				local tall = rng:NextNumber(0.85, 1.2)
				Kit.block(m, Vector3.new(thick, tall, 0.9), Kit.at(origin, x + thick / 2, y + 0.1 + tall / 2, -0.05), colors[rng:NextInteger(1, #colors)])
				x += thick + 0.04
				if rng:NextNumber() < 0.12 then
					x += 0.5 -- a gap now and then
				end
			end
		end
	end
	Kit.block(m, Vector3.new(w, 0.2, d), Kit.at(origin, 0, h - 0.1, 0), C.Wood)
	return Kit.anchor(m, origin)
end
