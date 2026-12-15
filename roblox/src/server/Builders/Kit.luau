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
		light.Parent = part
	end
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
	return m
end

return Kit
