--!strict
-- Small helpers every model builder uses: blocks, wedges, cylinders, balls, lights, labels and
-- (where it helps) unions. Everything is anchored, smooth and low-poly in the dark blue theme.
--
-- Positions are given relative to an origin CFrame: Kit.at(origin, x, y, z) is x right, y up, z back.
-- y = 0 is the top of the plot's ground.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Shared.Theme)

local Kit = {}
Kit.C = Theme.Color

function Kit.model(name: string, parent: Instance?): Model
	local m = Instance.new("Model")
	m.Name = name
	if parent then
		m.Parent = parent
	end
	return m
end

function Kit.at(origin: CFrame, x: number, y: number, z: number, rotY: number?): CFrame
	local cf = origin * CFrame.new(x, y, z)
	if rotY and rotY ~= 0 then
		cf *= CFrame.Angles(0, math.rad(rotY), 0)
	end
	return cf
end

local function finish(p: BasePart, parent: Instance, color: Color3, material: Enum.Material?)
	p.Anchored = true
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
end

-- A box. size is (width x, height y, depth z), cf is the centre.
function Kit.block(parent: Instance, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Size = size
	p.CFrame = cf
	finish(p, parent, color, material)
	return p
end

-- A ramp: full height at the back (+z), sloping down to the front (-z), like Roblox WedgeParts.
function Kit.wedge(parent: Instance, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?): WedgePart
	local p = Instance.new("WedgePart")
	p.Size = size
	p.CFrame = cf
	finish(p, parent, color, material)
	return p
end

-- An upright cylinder (Roblox cylinders lie along X, so this turns it to stand up).
function Kit.cylinder(parent: Instance, height: number, diameter: number, cf: CFrame, color: Color3, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(height, diameter, diameter)
	p.CFrame = cf * CFrame.Angles(0, 0, math.rad(90))
	finish(p, parent, color, material)
	return p
end

-- A cylinder lying along the local X axis (for rails, logs, pipes).
function Kit.rod(parent: Instance, length: number, diameter: number, cf: CFrame, color: Color3, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(length, diameter, diameter)
	p.CFrame = cf
	finish(p, parent, color, material)
	return p
end

function Kit.ball(parent: Instance, diameter: number, cf: CFrame, color: Color3, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Shape = Enum.PartType.Ball
	p.Size = Vector3.new(diameter, diameter, diameter)
	p.CFrame = cf
	finish(p, parent, color, material)
	return p
end

-- Glowing part (screens, lamps, water) with an optional light inside.
function Kit.glow(part: BasePart, color: Color3?, range: number?, brightness: number?): BasePart
	part.Material = Enum.Material.Neon
	if color then
		part.Color = color
	end
	if range and range > 0 then
		local light = Instance.new("PointLight")
		light.Color = color or part.Color
		light.Range = range
		light.Brightness = brightness or 1.2
		light.Shadows = false
		light:SetAttribute("Base", light.Brightness)
		light:AddTag("NightLight") -- dims by day (client/DayNight.luau)
		light.Parent = part
	end
	return part
end

-- Marks a glowing part as a lamp: by day it's switched off (plain, no light), at night it glows. With dayLevel > 0
-- it stays lit by day at that fraction of its night brightness (the book's light of knowledge).
function Kit.lamp(part: BasePart, dayLevel: number?): BasePart
	part:SetAttribute("DayLevel", dayLevel or 0)
	part:AddTag("Lamp")
	return part
end

-- Glass panel.
function Kit.glass(parent: Instance, size: Vector3, cf: CFrame, tint: Color3?): Part
	local p = Kit.block(parent, size, cf, tint or Kit.C.Glow, Enum.Material.Glass)
	p.Transparency = 0.55
	p.CastShadow = false
	return p
end

-- A roof made of two wedges meeting at a ridge along local X. width = x span, depth = z span.
function Kit.gableRoof(parent: Instance, width: number, depth: number, rise: number, cf: CFrame, color: Color3): Model
	local m = Kit.model("Roof", parent)
	local half = depth / 2
	-- front slope: high edge at the ridge (z = 0), low edge at the front (z = +half)
	Kit.wedge(m, Vector3.new(width, rise, half), cf * CFrame.new(0, rise / 2, half / 2) * CFrame.Angles(0, math.rad(180), 0), color)
	Kit.wedge(m, Vector3.new(width, rise, half), cf * CFrame.new(0, rise / 2, -half / 2), color)
	return m
end

-- Text on one face of a part.
function Kit.label(part: BasePart, text: string, face: Enum.NormalId?, color: Color3?, font: Enum.Font?): TextLabel
	local gui = Instance.new("SurfaceGui")
	gui.Face = face or Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0
	gui.Parent = part
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Text = text
	t.TextScaled = true
	t.Font = font or Theme.Font.Title
	t.TextColor3 = color or Kit.C.White
	t.Parent = gui
	return t
end

-- Solid modelling where it helps (arches, a dome slot). Server-side CSG can fail or be slow;
-- if it does, the plain part is kept so the model still looks right, just without the cut.
function Kit.subtract(base: BasePart, cutters: { BasePart }): BasePart
	local ok, union = pcall(function()
		return base:SubtractAsync(cutters, Enum.CollisionFidelity.PreciseConvexDecomposition)
	end)
	for _, c in cutters do
		c:Destroy()
	end
	if ok and union then
		union.Anchored = true
		union.UsePartColor = true
		union.Color = base.Color
		union.Material = base.Material
		union.Parent = base.Parent
		base:Destroy()
		return union
	end
	return base
end

function Kit.union(parts: { BasePart }): BasePart
	local first = parts[1]
	local rest = table.move(parts, 2, #parts, 1, {})
	local ok, union = pcall(function()
		return first:UnionAsync(rest, Enum.CollisionFidelity.PreciseConvexDecomposition)
	end)
	if ok and union then
		union.Anchored = true
		union.UsePartColor = true
		union.Color = first.Color
		union.Material = first.Material
		union.Parent = first.Parent
		for _, p in parts do
			p:Destroy()
		end
		return union
	end
	return first
end

-- A cutter for Kit.subtract (not parented to anything visible).
function Kit.cutter(size: Vector3, cf: CFrame, shape: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Size = size
	p.CFrame = cf
	p.Anchored = true
	if shape then
		p.Shape = shape
	end
	return p
end

-- Simple low-poly tree: a trunk and two stacked blocks turned 45 degrees to each other.
function Kit.tree(parent: Instance, cf: CFrame, scale: number?): Model
	local s = scale or 1
	local m = Kit.model("Tree", parent)
	Kit.cylinder(m, 6 * s, 1.4 * s, cf * CFrame.new(0, 3 * s, 0), Kit.C.Wood)
	Kit.block(m, Vector3.new(6, 4, 6) * s, cf * CFrame.new(0, 7 * s, 0) * CFrame.Angles(0, math.rad(45), 0), Kit.C.Leaf)
	Kit.block(m, Vector3.new(4.2, 3.2, 4.2) * s, cf * CFrame.new(0, 10 * s, 0), Kit.C.LeafDark)
	return m
end

-- Put the model's PrimaryPart on a small invisible anchor at the origin, so it can be moved later.
-- Anti-flicker pass: two flat top faces of different colours less than MIN apart (a detail laid 0.03 above a
-- floor, a trim flush with a wall top) z-fight as the camera moves. Lifts the smaller part so its top sits MIN
-- above the bigger one's. Only parts with a real flat top (blocks and cylinders standing upright) are touched.
local MIN = 0.1
type Top = { part: BasePart, y: number, x0: number, x1: number, z0: number, z1: number, area: number }
local function flatTop(p: BasePart): Top?
	if not (p:IsA("Part") and (p.Shape == Enum.PartType.Block or p.Shape == Enum.PartType.Cylinder)) then
		return nil
	end
	local cf, size = p.CFrame, p.Size
	local axes = { cf.RightVector, cf.UpVector, -cf.LookVector }
	local dims = { size.X, size.Y, size.Z }
	local upAxis = nil
	for i, v in axes do
		if math.abs(v.Y) > 0.999 then
			upAxis = i
		end
	end
	if not upAxis or (p.Shape == Enum.PartType.Cylinder and upAxis ~= 1) then
		return nil -- tilted, or a cylinder lying down (round top)
	end
	local ex, ez = 0, 0
	for i, v in axes do
		ex += math.abs(v.X) * dims[i] / 2
		ez += math.abs(v.Z) * dims[i] / 2
	end
	local pos = cf.Position
	return { part = p, y = pos.Y + dims[upAxis] / 2, x0 = pos.X - ex, x1 = pos.X + ex, z0 = pos.Z - ez, z1 = pos.Z + ez, area = 4 * ex * ez }
end

function Kit.unfight(root: Instance): number
	local tops: { Top } = {}
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") and d.Transparency < 1 then
			local t = flatTop(d)
			if t then
				table.insert(tops, t)
			end
		end
	end
	table.sort(tops, function(a: Top, b: Top): boolean
		return a.area > b.area
	end)
	local moved = 0
	for i, big in tops do
		for j = i + 1, #tops do
			local small = tops[j]
			local dy = small.y - big.y
			if math.abs(dy) < MIN - 0.001 and small.part.Color ~= big.part.Color
				and math.min(small.x1, big.x1) - math.max(small.x0, big.x0) > 0.01
				and math.min(small.z1, big.z1) - math.max(small.z0, big.z0) > 0.01 then
				local lift = MIN - dy
				small.part.CFrame += Vector3.new(0, lift, 0)
				small.y += lift
				moved += 1
			end
		end
	end
	return moved
end

-- Grows everything under `root` by `f` about `origin` (sizes, positions, light ranges, model pivots), keeping
-- rotations. Builders work in their own units; the campus scales them up (Catalog.BuildScale).
local function scaleAbout(origin: CFrame, cf: CFrame, f: number): CFrame
	local rel = origin:ToObjectSpace(cf)
	return origin * (CFrame.new(rel.Position * f) * (rel - rel.Position))
end
function Kit.scale(root: Instance, origin: CFrame, f: number)
	if f == 1 then
		return
	end
	local all = root:GetDescendants()
	table.insert(all, root)
	for _, d in all do
		if d:IsA("BasePart") then
			d.Size *= f
			d.CFrame = scaleAbout(origin, d.CFrame, f)
		elseif d:IsA("PointLight") or d:IsA("SpotLight") then
			d.Range = math.min(60, d.Range * f)
		end
	end
	for _, d in all do
		if d:IsA("Model") and not d.PrimaryPart then
			-- (pcall: the preview harness has no default pivot; Roblox always does)
			local ok, pivot = pcall(function()
				return d.WorldPivot
			end)
			if ok then
				d.WorldPivot = scaleAbout(origin, pivot, f)
			end
		end
	end
end

-- Marks the spot inside a walk-in building where its interaction lives (see Shared/Places). An invisible,
-- non-colliding part; PlaceService puts the prompt on it once the building is placed.
function Kit.place(parent: Instance, id: string, cf: CFrame): Part
	local p = Instance.new("Part")
	p.Name = "PlaceSpot"
	p.Size = Vector3.new(2, 2, 2)
	p.CFrame = cf
	p.Transparency = 1
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Anchored = true
	p:SetAttribute("Place", id)
	p.Parent = parent
	return p
end

-- A place to sit on a chair, stool or bench: an invisible Seat lying on the seat's top surface. cf = the centre of
-- that surface, facing the way the sitter looks. It never seats anyone by walking into it (CanTouch is off);
-- SeatService puts a "Sit" prompt on it once the model is placed. label names it on the prompt (Chair, Stool...).
function Kit.seat(parent: Instance, cf: CFrame, width: number, depth: number, label: string): Seat
	local s = Instance.new("Seat")
	s.Name = "SitSpot"
	s.Size = Vector3.new(width, 0.2, depth)
	s.CFrame = cf * CFrame.new(0, 0.1, 0)
	s.Transparency = 1
	s.CanCollide = false
	s.CanTouch = false
	s.CanQuery = false
	s.Anchored = true
	s:SetAttribute("Sit", label)
	s.Parent = parent
	return s
end

function Kit.anchor(m: Model, origin: CFrame): Model
	local root = Instance.new("Part")
	root.Name = "Root"
	root.Size = Vector3.new(1, 1, 1)
	root.CFrame = origin
	root.Transparency = 1
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.Anchored = true
	root.Parent = m
	m.PrimaryPart = root
	Kit.unfight(m)
	return m
end

return Kit
