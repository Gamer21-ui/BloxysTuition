--!strict
-- The first-join cinematic and tutorial (the client plays them: client/Intro.luau). The server only builds the
-- arena gallery, tells the client where to look ("IntroLook": the player's plot, an arena, the 1v1 pad) and asks
-- Roblox to stream that place in first. Whether a player has seen it is saved by SettingsService ("IntroDone").
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(script.Parent.Remotes)
local Plots = require(script.Parent.Parent.World.Plots)
local Hub = require(script.Parent.Parent.World.Hub)
local ArenaGallery = require(script.Parent.Parent.World.ArenaGallery)

local IntroService = {}

function IntroService.start()
	local gallery = ArenaGallery.build(workspace)

	-- where: "plot" | "pad" | a mini-game id -> { ok, focus = CFrame (what to look at), size = number (how big) }
	Remotes.handle("IntroLook", 40, function(player, where: any)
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
