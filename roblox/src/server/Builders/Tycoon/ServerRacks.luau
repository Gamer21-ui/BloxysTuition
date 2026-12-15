--!strict
-- Server racks along the tech block's back wall with blinking status lights.
local Kit = require(script.Parent.Parent.Kit)
local C = Kit.C

return function(origin: CFrame): Model
	local m = Kit.model("ServerRacks")
	local y = 1.2
	for i = 0, 4 do
		local cf = Kit.at(origin, -8 + i * 4, y, 7.8)
		Kit.block(m, Vector3.new(3.2, 8, 2.4), cf * CFrame.new(0, 4, 0), C.Night)
		for row = 0, 6 do
			Kit.block(m, Vector3.new(2.8, 0.8, 0.1), cf * CFrame.new(0, 0.9 + row * 1, -1.21), C.Navy)
			local led = Kit.glow(Kit.block(m, Vector3.new(0.25, 0.25, 0.1), cf * CFrame.new(1, 0.9 + row * 1, -1.27), if (row + i) % 3 == 0 then C.Good else C.Glow))
			led:SetAttribute("Blink", (row + i) % 4 + 1)
		end
	end
	-- cable tray along the top
	Kit.block(m, Vector3.new(20, 0.4, 1), Kit.at(origin, 0, y + 9, 7.8), C.Steel)
	return Kit.anchor(m, origin)
end
