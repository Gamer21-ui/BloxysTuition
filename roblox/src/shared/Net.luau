--!strict
-- Names of every remote. The server creates them (Server/Services/Remotes); the client waits for them.
-- Clients can only *ask*; every answer and every number comes from the server.
local Net = {}

Net.Functions = {
	"GetState", -- -> full state for this player
	"Link", -- (code) -> { ok, message }
	"Build", -- (upgradeId) -> { ok, message }
	"Convert", -- (tokens) -> { ok, message }
	"QueueJoin", -- (gameId, mode) -> { ok, message } (MiniGameCatalog)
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
	"Vote", -- (itemId) -> { ok, message } this month's vote
	"ClaimVoted", -- () -> { ok, message } claim last month's winning item
	"Equip", -- (kind "title" | "trail", id or "none") -> { ok, message }
	"QuizAnswer", -- (questionId, choice 0-based) -> { ok } Quiz Battle: the answer is checked when the round ends
	"Ride", -- (on: boolean?) -> { ok, message } get on / off your pet (nil = switch)
	"SetVolume", -- (kind "music" | "effects", 0..1) -> { ok }
	"PadJoin", -- (scope: Scope, see Shared/Scope) -> { ok, message } wait on the 1v1 pad for an overlapping opponent
	"PadLeave", -- () -> { ok }
	"IntroLook", -- ("plot" | "pad" | gameId) -> { ok, focus: CFrame, size } where the tutorial camera looks; ("tour") -> the cinematic's fly-past spots
	"IntroDone", -- () -> { ok } the first-join cinematic and tutorial were seen (or skipped): not shown again
	"HomeBuy", -- (itemId: HomeCatalog) -> { ok, message } furniture for your study flat
	"GoHome", -- () -> { ok, message } to your study flat
	"StudyInfo", -- () -> { ok, linked, subjects, notes, homework = { live, list }, wait } (seated at a study desk)
	"StudyStart", -- (subject key or nil = all) -> { ok, message } a round of questions at your study desk
}

-- Refused while the player is in a mini-game (the menus are locked until it ends).
Net.LockedInMatch = {
	Link = true, Build = true, Convert = true, GoToPlot = true, BuyPet = true, EquipPet = true,
	SetTheme = true, SpeedupQuestions = true, SpeedupAnswer = true, TestBuildAll = true,
	Vote = true, ClaimVoted = true, Equip = true, Ride = true,
	HomeBuy = true, GoHome = true, StudyStart = true,
} :: { [string]: boolean }

Net.Events = {
	"State", -- server -> client: full state (after any change)
	"Toast", -- server -> client: (text, kind)
	"Open", -- server -> client: (panelName) when a world prompt is used
	"Match", -- server -> client: (kind, data) match lifecycle
	"Book", -- server -> client: (message, notes = { string }) the book flips to a page with this message
	"Celebrate", -- server -> client: (milestoneId) a real win: confetti
	"Sfx", -- server -> client: (name) a sound for this player only (Config.Sounds.Effects[name], e.g. "Buy")
}

Net.FolderName = "Remotes"

return Net
