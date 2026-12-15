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
	"SetTheme", -- (choice: Theme.PresetOrder entry) -> { ok }
	"ConvertInfo", -- () -> { ok } (refreshes this week's conversion limits into the state)
	"EquipPet", -- (petId or nil) -> { ok, message }
	"SpeedupQuestions", -- () -> { ok, message, build, questions = { { id, prompt, options, topic, fromTutor } }, cut, maxCut }
	"SpeedupAnswer", -- (questionId, choice 0-based or nil) -> { ok, message, right, correct, explanation, cut, maxCut }
	"TestBuildAll", -- () -> { ok, message } TEST MODE ONLY (fake website in Studio): finishes the whole school
}

-- Refused while the player is in a mini-game (the menus are locked until it ends).
Net.LockedInMatch = {
	Link = true, Build = true, Convert = true, GoToPlot = true, BuyPet = true, EquipPet = true,
	SetTheme = true, SpeedupQuestions = true, SpeedupAnswer = true, TestBuildAll = true,
} :: { [string]: boolean }

Net.Events = {
	"State", -- server -> client: full state (after any change)
	"Toast", -- server -> client: (text, kind)
	"Open", -- server -> client: (panelName) when a world prompt is used
	"Match", -- server -> client: (kind, data) match lifecycle
	"Book", -- server -> client: (message, notes = { string }) the book flips to a page with this message
}

Net.FolderName = "Remotes"

return Net
