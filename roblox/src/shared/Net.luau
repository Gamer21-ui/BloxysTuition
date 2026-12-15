--!strict
-- Names of every remote. The server creates them (Server/Services/Remotes); the client waits for them.
-- Clients can only *ask*; every answer and every number comes from the server.
local Net = {}

Net.Functions = {
	"GetState", -- -> full state for this player
	"Link", -- (code) -> { ok, message }
	"Build", -- (upgradeId) -> { ok, message }
	"Convert", -- (tokens) -> { ok, message }
	"QueueJoin", -- (mode) -> { ok, message }
	"QueueLeave", -- () -> { ok }
	"GoToPlot", -- () -> { ok }
	"Refresh", -- () -> { ok, message }
	"BuyPet", -- (petId) -> { ok, message }
	"EquipPet", -- (petId or nil) -> { ok, message }
}

Net.Events = {
	"State", -- server -> client: full state (after any change)
	"Toast", -- server -> client: (text, kind)
	"Open", -- server -> client: (panelName) when a world prompt is used
	"Match", -- server -> client: (kind, data) match lifecycle
}

Net.FolderName = "Remotes"

return Net
