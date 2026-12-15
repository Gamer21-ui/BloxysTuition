--!strict
-- Places one tycoon upgrade on a plot: runs its builder (Builders/Tycoon/<name>) at the catalog position and scales
-- it up by Catalog.BuildScale. Used by TycoonService and the preview harness, so both build the same campus.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Shared.TycoonCatalog)
local Kit = require(script.Parent.Kit)

local Campus = {}

function Campus.origin(plotOrigin: CFrame, u: Catalog.Upgrade): CFrame
	return plotOrigin * CFrame.new(u.at.x, 0, u.at.z) * CFrame.Angles(0, math.rad(u.at.rot), 0)
end

function Campus.build(builder: ModuleScript, plotOrigin: CFrame, u: Catalog.Upgrade): Model
	local origin = Campus.origin(plotOrigin, u)
	local model = (require :: any)(builder)(origin) :: Model
	Kit.scale(model, origin, Catalog.BuildScale)
	return model
end

return Campus
