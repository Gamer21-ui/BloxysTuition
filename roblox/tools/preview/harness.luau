-- Runs the game's builders outside Roblox (Lune) and dumps every part to JSON for a preview render.
local roblox = require("@lune/roblox")
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local serde = require("@lune/serde")
local process = require("@lune/process")

local game = roblox.deserializePlace(fs.readFile(process.args[1]))
local workspace = game:GetService("Workspace")

-- minimal Random shim
local Random = {}
Random.__index = Random
function Random.new(seed)
	local s = seed or 1
	return setmetatable({ s = s }, Random)
end
function Random:_next()
	self.s = (self.s * 1103515245 + 12345) % 2147483648
	return self.s / 2147483648
end
function Random:NextNumber(a, b)
	a = a or 0; b = b or 1
	return a + (b - a) * self:_next()
end
function Random:NextInteger(a, b)
	return math.floor(a + (b - a + 1) * self:_next())
end

-- Roblox semantics for CFrame.lookAt (LookVector points at the target); Lune 0.9 flips it
local RCFrame = setmetatable({
	lookAt = function(pos, target, up)
		up = up or roblox.Vector3.new(0, 1, 0)
		local look = (target - pos).Unit
		local right = look:Cross(up).Unit
		local up2 = right:Cross(look)
		return roblox.CFrame.fromMatrix(pos, right, up2, -look)
	end,
}, { __index = roblox.CFrame })
local loaded = {}
local env
local function req(module)
	if loaded[module] then return loaded[module] end
	local fn = luau.load(module.Source, { debugName = module:GetFullName(), environment = setmetatable({ script = module, require = req }, { __index = env }), injectGlobals = false })
	local result = fn()
	loaded[module] = result
	return result
end
env = {
	game = game, workspace = workspace, require = req, Random = Random,
	Instance = roblox.Instance, Vector3 = roblox.Vector3, CFrame = RCFrame, Color3 = roblox.Color3,
	Enum = roblox.Enum, UDim2 = roblox.UDim2, UDim = roblox.UDim, Vector2 = roblox.Vector2,
	NumberSequence = roblox.NumberSequence, NumberSequenceKeypoint = roblox.NumberSequenceKeypoint,
	ColorSequence = roblox.ColorSequence, NumberRange = roblox.NumberRange,
	print = print, warn = function(...) print("WARN", ...) end, typeof = roblox.typeof or typeof,
	math = math, table = table, string = string, pairs = pairs, ipairs = ipairs, type = type, tostring = tostring,
	tonumber = tonumber, pcall = pcall, error = error, assert = assert, select = select, setmetatable = setmetatable,
	next = next, os = os, task = task, rawget = rawget, rawset = rawset, unpack = table.unpack, bit32 = bit32, utf8 = utf8,
}

local SSS = game:GetService("ServerScriptService")
local Builders = SSS.Server.Builders
local which = process.args[2]
local out = {}
local seats = {} -- sit spots (Kit.seat), written to <out>.seats.json
local places = {} -- walk-in place markers (Kit.place), written to <out>.places.json
local function dump(root)
	for _, d in root:GetDescendants() do
		if d:IsA("BasePart") and d:GetAttribute("Place") then
			local pos = d.CFrame.Position
			table.insert(places, { id = d:GetAttribute("Place"), p = { pos.X, pos.Y, pos.Z } })
		end
		if d:IsA("BasePart") and d:GetAttribute("Sit") then
			local cf = d.CFrame
			local lv, uv = cf.LookVector, cf.UpVector
			table.insert(seats, { label = d:GetAttribute("Sit"), p = { cf.Position.X, cf.Position.Y, cf.Position.Z }, look = { lv.X, lv.Y, lv.Z }, up = { uv.X, uv.Y, uv.Z }, s = { d.Size.X, d.Size.Y, d.Size.Z }, c = d.ClassName, touch = d.CanTouch })
		end
		if d:IsA("BasePart") and d.Transparency < 1 then
			local cf = d.CFrame
			local x, y, z, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cf:GetComponents()
			table.insert(out, {
				c = d.ClassName, s = { d.Size.X, d.Size.Y, d.Size.Z }, p = { x, y, z },
				r = { r00, r01, r02, r10, r11, r12, r20, r21, r22 },
				col = { d.Color.R, d.Color.G, d.Color.B },
				sh = if d:IsA("Part") then d.Shape.Name else "Block",
				m = d.Material.Name, t = d.Transparency, cc = d.CanCollide,
			})
		end
	end
end

local errors = 0
if which == "tycoon" then
	-- full campus on one plot using the catalog positions
	local Catalog = req(game.ReplicatedStorage.Shared.TycoonCatalog)
	local origin = roblox.CFrame.new(0, 0, 0)
	local holder = roblox.Instance.new("Folder")
	for _, stage in Catalog.Stages do
		for _, u in stage.upgrades do
			local mod = Builders.Tycoon:FindFirstChild(u.builder)
			local ok, model = pcall(function()
				return req(Builders.Campus).build(mod, origin, u)
			end)
			if ok then model.Parent = holder else errors += 1; print("[!] " .. u.builder .. ": " .. tostring(model)) end
		end
	end
	-- plot ground
	local g = roblox.Instance.new("Part"); g.Size = roblox.Vector3.new(Catalog.PlotSize, 1, Catalog.PlotSize); g.CFrame = roblox.CFrame.new(0, -0.5, 0)
	g.Color = roblox.Color3.fromRGB(24, 44, 70); g.Parent = holder
	dump(holder)
elseif which == "one" then
	local mod = Builders.Tycoon:FindFirstChild(process.args[3])
	local m = req(mod)(roblox.CFrame.new(0, 0, 0)); dump(m)
elseif which == "scaffold" then
	dump(req(Builders.Scaffold)(roblox.CFrame.new(), 24, 20, 12))
elseif which == "arenas" then
	local h = roblox.Instance.new("Folder")
	local m = req(Builders.Arena.TileFloor)(roblox.CFrame.new(0, 0, 0), 9, 9, 8); m.Parent = h
	local o = req(Builders.Arena.OrbField)(roblox.CFrame.new(120, 0, 0), 90); o.Parent = h
	local q = req(Builders.Arena.QuizStage)(roblox.CFrame.new(240, 0, 0), 70); q.Parent = h
	local ob = req(Builders.Arena.ObbyCourse)(roblox.CFrame.new(360, 0, -60), 4); ob.Parent = h
	local du = req(Builders.Arena.DuelRing)(roblox.CFrame.new(480, 0, 0)); du.Parent = h
	dump(h)
elseif which == "pets" then
	local h = roblox.Instance.new("Folder")
	for i, name in { "Bookworm", "Owl", "RoboCat", "Phoenix", "Dragon" } do
		local ok, m = pcall(function()
			return req(Builders.Pets:FindFirstChild(name))(roblox.CFrame.new((i - 3) * 7, 0, 0))
		end)
		if ok then m.Parent = h else errors += 1; print("[!] " .. name .. ": " .. tostring(m)) end
	end
	-- the owner crown (worn on the head; here on its own beside the pets)
	local ok, crown = pcall(function()
		return req(Builders.Owner.Crown)(roblox.CFrame.new(21, 1, 0), 1.2)
	end)
	if ok then crown.Parent = h else errors += 1; print("[!] OwnerCrown: " .. tostring(crown)) end
	dump(h)
elseif which == "campus" then
	-- the hub, the plots with their walkways, and a fully built school on plot 1
	local Hub = req(SSS.Server.World.Hub)
	local Plots = req(SSS.Server.World.Plots)
	local Catalog = req(game.ReplicatedStorage.Shared.TycoonCatalog)
	Hub.build(); Plots.build(workspace)
	local origin = Hub.plotCFrame(1)
	for _, stage in Catalog.Stages do
		for _, u in stage.upgrades do
			local ok, model = pcall(function()
				return req(Builders.Campus).build(Builders.Tycoon:FindFirstChild(u.builder), origin, u)
			end)
			if ok then model.Parent = workspace else errors += 1; print("[!] " .. u.builder .. ": " .. tostring(model)) end
		end
	end
	dump(workspace)
elseif which == "gallery" then
	-- the still arenas the first-join tutorial looks at
	local G = req(SSS.Server.World.ArenaGallery)
	local built = G.build(workspace)
	local n = 0
	for _ in built do n += 1 end
	if n ~= 5 then errors += 1; print("[!] gallery built " .. n .. " of 5") end
	dump(workspace)
elseif which == "hub" then
	local Hub = req(SSS.Server.World.Hub)
	local Plots = req(SSS.Server.World.Plots)
	Hub.build(); Plots.build(workspace)
	dump(workspace)
end
fs.writeFile(process.args[4] or "out.json", serde.encode("json", out))
fs.writeFile((process.args[4] or "out.json") .. ".places.json", serde.encode("json", places))
fs.writeFile((process.args[4] or "out.json") .. ".seats.json", serde.encode("json", seats))
print(which, #out, "parts", errors, "errors")
