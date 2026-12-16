--!strict
-- A still copy of every mini-game arena, far off in the sky where nobody can walk, for the first-join tutorial's
-- "a look at its arena" shots (IntroService / client Intro). Built once, always streamed to every player.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Config = require(ReplicatedStorage.Shared.Config)
local Arena = ServerScriptService.Server.Builders.Arena

local ArenaGallery = {}

ArenaGallery.Origin = CFrame.new(-4000, 400, 0)
ArenaGallery.Spacing = 260

-- game id -> how to build its arena at a spot (the same sizes the games use)
local BUILD: { { id: string, make: (CFrame) -> Model } } = {
	{ id = "falling_tiles", make = function(cf)
		return (require(Arena.TileFloor) :: any)(cf, 9, 9, 8)
	end },
	{ id = "orb_rush", make = function(cf)
		return (require(Arena.OrbField) :: any)(cf, 90)
	end },
	{ id = "quiz_battle", make = function(cf)
		return (require(Arena.QuizStage) :: any)(cf, Config.QuizBattle.ArenaSize)
	end },
	{ id = "obby", make = function(cf)
		return (require(Arena.ObbyCourse) :: any)(cf, Config.Obby.Gates)
	end },
	{ id = "push_off", make = function(cf)
		local m = (require(Arena.PushPlatform) :: any)(cf)
		return m
	end },
	{ id = "duel", make = function(cf)
		return (require(Arena.DuelRing) :: any)(cf)
	end },
}

function ArenaGallery.build(parent: Instance): { [string]: Model }
	local folder = Instance.new("Folder")
	folder.Name = "ArenaGallery"
	local out: { [string]: Model } = {}
	for i, b in BUILD do
		local ok, m = pcall(b.make, ArenaGallery.Origin * CFrame.new((i - 1) * ArenaGallery.Spacing, 0, 0))
		if ok and m then
			m.Name = b.id
			m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
			for _, d in m:GetDescendants() do
				if d:IsA("BasePart") then
					d.Anchored = true
					d.CanTouch = false -- a picture, not a game: no kill floors or orbs
				end
			end
			m.Parent = folder
			out[b.id] = m
		else
			warn("[ArenaGallery] " .. b.id .. ": " .. tostring(m))
		end
	end
	folder.Parent = parent
	return out
end

return ArenaGallery
