--!strict
-- The first-join cinematic and tutorial (the client plays them: client/Intro.luau). The server only builds the
-- arena gallery, tells the client where to look ("IntroLook": the player's plot, an arena, the 1v1 pad) and asks
-- Roblox to stream that place in first. Whether a player has seen it is saved by SettingsService ("IntroDone").
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Shared.MiniGameCatalog)
local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(script.Parent.Remotes)
local Plots = require(script.Parent.Parent.World.Plots)
local Hub = require(script.Parent.Parent.World.Hub)
local ArenaGallery = require(script.Parent.Parent.World.ArenaGallery)

local IntroService = {}

function IntroService.start()
	local gallery = ArenaGallery.build(workspace)

	-- the arena row, in the order it was built (along +X from the gallery's origin)
	local rowFrom: Vector3? = nil
	local rowTo: Vector3? = nil
	local rowSize = 0
	for _, g in Catalog.List do
		local m = gallery[g.id]
		if m then
			local cf, s = m:GetBoundingBox()
			local at = Vector3.new(cf.Position.X, ArenaGallery.Origin.Position.Y, ArenaGallery.Origin.Position.Z)
			rowFrom = rowFrom or at
			rowTo = at
			rowSize = math.max(rowSize, math.min(s.X, s.Z))
		end
	end

	-- where: "plot" | "pad" | a mini-game id -> { ok, focus = CFrame (what to look at), size = number (how big) }
	-- where: "tour" -> { ok, plot, arenas, pad }: the cinematic's fly-past (12-34 s), all at once. plot = the
	-- player's own, or plot 1 as a sample when they have none (sample = true); arenas = the gallery row's first and
	-- last arena; each { from, to (Vector3), size }
	Remotes.handle("IntroLook", 40, function(player, where: any)
		if where == "tour" then
			local p = Plots.of(player)
			local plotAt = (if p then p.origin else Hub.plotCFrame(1)).Position
			local a = math.rad(Config.DuelPad.Angle)
			local padAt = Vector3.new(math.sin(a), 0, math.cos(a)) * Config.DuelPad.Distance
			task.spawn(pcall, function()
				player:RequestStreamAroundAsync(plotAt, 4) -- in the background: the answer shouldn't wait for it
			end)
			return {
				ok = true,
				plot = { from = plotAt, to = plotAt, size = Hub.PlotSize, sample = p == nil },
				arenas = if rowFrom and rowTo then { from = rowFrom, to = rowTo, size = rowSize } else nil,
				pad = { from = padAt, to = padAt, size = 18 },
			}
		end
		local focus: CFrame? = nil
		local size = 60
		if where == "plot" then
			local p = Plots.of(player)
			focus = if p then p.origin else nil
			size = Hub.PlotSize
		elseif where == "pad" then
			local a = math.rad(Config.DuelPad.Angle)
			focus = CFrame.new(Vector3.new(math.sin(a), 0, math.cos(a)) * Config.DuelPad.Distance)
			size = 18
		elseif type(where) == "string" and gallery[where] then
			local cf, s = gallery[where]:GetBoundingBox()
			focus, size = cf, math.max(s.X, s.Z)
		end
		if not focus then
			return { ok = false }
		end
		local at = (focus :: CFrame).Position
		pcall(function()
			player:RequestStreamAroundAsync(at, 4)
		end)
		return { ok = true, focus = focus, size = size }
	end)
end

return IntroService
