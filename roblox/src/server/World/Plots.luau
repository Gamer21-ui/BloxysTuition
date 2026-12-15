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
	sign: TextLabel,
	owner: Player?,
}

local plots: { Plot } = {}

local function makePlot(index: number, parent: Instance): Plot
	local origin = Hub.plotCFrame(index)
	local m = Kit.model("Plot" .. index, parent)
	Kit.block(m, Vector3.new(100, 1, 100), origin * CFrame.new(0, -0.5, 0), C.Navy)
	-- curb with a gap at the front for the gate
	local curb = C.Royal
	Kit.block(m, Vector3.new(100, 1, 1), origin * CFrame.new(0, 0.5, 49.5), curb)
	Kit.block(m, Vector3.new(1, 1, 100), origin * CFrame.new(-49.5, 0.5, 0), curb)
	Kit.block(m, Vector3.new(1, 1, 100), origin * CFrame.new(49.5, 0.5, 0), curb)
	Kit.block(m, Vector3.new(44, 1, 1), origin * CFrame.new(-28, 0.5, -49.5), curb)
	Kit.block(m, Vector3.new(44, 1, 1), origin * CFrame.new(28, 0.5, -49.5), curb)
	for _, x in { -49.5, 49.5 } do
		for _, z in { -49.5, 49.5 } do
			Kit.glow(Kit.block(m, Vector3.new(1.6, 2, 1.6), origin * CFrame.new(x, 1, z), C.Glow), C.Glow, 10)
		end
	end
	-- owner sign by the gate
	local signCf = origin * CFrame.new(-12, 0, -52)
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
	return { index = index, origin = origin, model = m, built = built, sites = sites, sign = label, owner = nil }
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
		end
	end
end

-- where to stand to look at your school
function Plots.entrance(p: Plot): CFrame
	return p.origin * CFrame.new(0, 4, -58) * CFrame.Angles(0, math.rad(180), 0)
end

return Plots
