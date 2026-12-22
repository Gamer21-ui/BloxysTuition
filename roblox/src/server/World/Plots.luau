--!strict
-- The 8 school plots round the hub. Each player gets one while they are in the server.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Shared.Theme)
local Kit = require(script.Parent.Parent.Builders.Kit)
local Hub = require(script.Parent.Hub)
local C = Kit.C

local Plots = {}

export type Plot = {
	index: number,
	origin: CFrame, -- ground centre; -z faces the hub
	model: Model,
	built: Folder, -- finished upgrades go here
	sites: Folder, -- construction sites go here
	home: Folder, -- the owner's study flat and its furniture (HomeService), outside the gate
	sign: TextLabel,
	owner: Player?,
}

local plots: { Plot } = {}

local function makePlot(index: number, parent: Instance): Plot
	local origin = Hub.plotCFrame(index)
	local m = Kit.model("Plot" .. index, parent)
	local S = Hub.PlotSize
	local e = S / 2 - 0.5 -- curb line
	Kit.block(m, Vector3.new(S, 1, S), origin * CFrame.new(0, -0.5, 0), C.LeafDark) -- the school's lawn
	-- curb with a gap at the front for the gate (20 wide)
	local curb = C.Royal
	local piece = (S - 20) / 2
	Kit.block(m, Vector3.new(S, 1, 1), origin * CFrame.new(0, 0.5, e), curb)
	Kit.block(m, Vector3.new(1, 1, S), origin * CFrame.new(-e, 0.5, 0), curb)
	Kit.block(m, Vector3.new(1, 1, S), origin * CFrame.new(e, 0.5, 0), curb)
	Kit.block(m, Vector3.new(piece, 1, 1), origin * CFrame.new(-(10 + piece / 2), 0.5, -e), curb)
	Kit.block(m, Vector3.new(piece, 1, 1), origin * CFrame.new(10 + piece / 2, 0.5, -e), curb)
	for _, x in { -e, e } do
		for _, z in { -e, e } do
			Kit.glow(Kit.block(m, Vector3.new(1.6, 2, 1.6), origin * CFrame.new(x, 1, z), C.Glow), C.Glow, 10)
		end
	end
	-- Campus walkways, laid out like a real school: one connected network, so every building's door joins it.
	-- The hub road comes in at the gate and runs up the avenue to a ring round the courtyard (fountain and
	-- garden), cross paths pass the front-row and back-row doors, side lanes lead to the greenhouse and the
	-- observatory, and a lane behind the Great Hall reaches the clock tower. Plot units (x right, z away from
	-- the hub), top at 0.3; the upgrades (front path, buildings, steps) sit on top. Lawn is left open between
	-- them for walking round, and for players' own decorations later (Catalog.DecorSlots).
	local function walk(x1: number, z1: number, x2: number, z2: number)
		Kit.block(m, Vector3.new(x2 - x1, 0.3, z2 - z1), origin * CFrame.new((x1 + x2) / 2, 0.15, (z1 + z2) / 2), C.Stone)
	end
	walk(-7, -150, 7, -24) -- gate avenue (the Front Path upgrade is laid over it)
	walk(-118, -92, 118, -80) -- front cross path
	walk(-89.5, -80, -78.5, -76) -- classroom steps (narrower than the steps: no shared side faces)
	walk(78.5, -80, 89.5, -76) -- library steps
	walk(35, -114, 43, -92) -- notice board
	walk(74, -118, 82, -92) -- giant globe
	-- courtyard ring round the garden, with ways in at the front and back openings
	walk(-30, -30, 30, -24)
	walk(-30, -24, -24, 116)
	walk(24, -24, 30, 116)
	walk(-30, 30, 30, 36)
	walk(-5, -24, 5, -6)
	walk(-5, 17, 5, 30)
	-- back cross path past the science and tech doors
	walk(-118, 12, -30, 24)
	walk(30, 12, 118, 24)
	walk(-89.5, 24, -78.5, 27) -- science steps
	walk(78.5, 24, 89.5, 27) -- tech steps
	walk(-7, 36, 7, 72) -- up to the Great Hall
	-- side lanes to the back corners, and the lane behind the hall to the clock tower
	walk(-118, 24, -110, 108) -- greenhouse
	walk(110, 24, 118, 105) -- observatory
	walk(-30, 110, 30, 116)
	walk(-5, 116, 5, 124)

	-- owner sign by the gate
	local signCf = origin * CFrame.new(-18, 0, -S / 2 - 2)
	Kit.block(m, Vector3.new(0.6, 6, 0.6), signCf * CFrame.new(-4, 3, 0), C.Navy)
	Kit.block(m, Vector3.new(0.6, 6, 0.6), signCf * CFrame.new(4, 3, 0), C.Navy)
	local board = Kit.block(m, Vector3.new(10, 3, 0.5), signCf * CFrame.new(0, 6, 0), C.Deep)
	Kit.block(m, Vector3.new(10.6, 0.4, 0.7), signCf * CFrame.new(0, 7.6, 0), C.Gold)
	local label = Kit.label(board, "Free plot", Enum.NormalId.Front, C.White, Theme.Font.Bold)

	local built = Instance.new("Folder")
	built.Name = "Built"
	built.Parent = m
	local sites = Instance.new("Folder")
	sites.Name = "Sites"
	sites.Parent = m
	local home = Instance.new("Folder")
	home.Name = "Home"
	home.Parent = m
	return { index = index, origin = origin, model = m, built = built, sites = sites, home = home, sign = label, owner = nil }
end

function Plots.build(parent: Instance)
	for i = 1, Hub.PlotCount do
		plots[i] = makePlot(i, parent)
	end
end

function Plots.claim(player: Player): Plot?
	for _, p in plots do
		if p.owner == player then
			return p
		end
	end
	for _, p in plots do
		if p.owner == nil then
			p.owner = player
			p.sign.Text = player.DisplayName .. "'s School"
			p.model:SetAttribute("OwnerId", player.UserId)
			return p
		end
	end
	return nil
end

function Plots.of(player: Player): Plot?
	for _, p in plots do
		if p.owner == player then
			return p
		end
	end
	return nil
end

function Plots.release(player: Player)
	for _, p in plots do
		if p.owner == player then
			p.owner = nil
			p.sign.Text = "Free plot"
			p.model:SetAttribute("OwnerId", nil)
			p.built:ClearAllChildren()
			p.sites:ClearAllChildren()
			p.home:ClearAllChildren()
		end
	end
end

-- where to stand to look at your school
function Plots.entrance(p: Plot): CFrame
	return p.origin * CFrame.new(0, 4, -Hub.PlotSize / 2 - 8) * CFrame.Angles(0, math.rad(180), 0)
end

return Plots
