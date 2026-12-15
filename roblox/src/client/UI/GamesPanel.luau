--!strict
-- Mini-games: pick a game and a mode and queue, plus the match bar and the results card.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local MiniGameCatalog = require(ReplicatedStorage.Shared.MiniGameCatalog)
local UI = require(script.Parent.Kit)
local ClientState = require(script.Parent.Parent.ClientState)

local GamesPanel = {}

local panel: Frame
local queueLabel: TextLabel
local leaveButton: TextButton
local matchBar: Frame
local matchTitle: TextLabel
local matchStatus: TextLabel
local scoreLabel: TextLabel
local results: Frame
local resultsBody: TextLabel
local toastFn: (string, string?) -> ()

local function placeText(n: number?): string
	if not n then
		return "-"
	end
	local suffix = "th"
	if n % 100 < 11 or n % 100 > 13 then
		suffix = ({ "st", "nd", "rd" } :: { string })[n % 10] or "th"
	end
	return tostring(n) .. suffix
end

-- the game picker: one tab per game, its blurb and gear, then a Join card per mode
local selected = MiniGameCatalog.List[1].id
local gameTabs: { [string]: TextButton } = {}
local gameInfo: TextLabel
local modeCards: { [string]: { card: Frame, waiting: TextLabel } } = {}
local waitingByKey: { [string]: number } = {}

local function redrawPicker()
	local g = MiniGameCatalog.ById[selected]
	for id, b in gameTabs do
		b.BackgroundColor3 = if id == selected then UI.C.Gold else UI.C.Royal
	end
	gameInfo.Text = string.format(
		"%s  (%d question%s first)\n[3] %s\n[2] %s\n[1] %s",
		g.blurb, g.questions, if g.questions == 1 then "" else "s", g.edgeText[3], g.edgeText[2], g.edgeText[1]
	)
	for mode, c in modeCards do
		c.card.Visible = g.modes[mode] == true
		local n = waitingByKey[MiniGameCatalog.key(selected, mode)] or 0
		c.waiting.Text = if n > 0 then n .. " waiting" else ""
	end
end

function GamesPanel.mount(gui: ScreenGui, close: () -> (), toast: (string, string?) -> ())
	toastFn = toast
	local body
	panel, body = UI.panel(gui, "Mini-games", UDim2.fromOffset(600, 540), close)
	UI.text({
		Parent = body,
		Text = string.format(
			"Pick a game and a mode. Before every game, a question round from your own subjects: the fastest right answer gets overpowered gear [3], right but slower gets better gear [2], wrong gets normal gear [1]. Entry: %d tokens; the winners share the pot. Most you can win: %d a day; in one game 1v1 %d, Team %d, Free-for-all %d. Gear never gives tokens.",
			Config.MiniGames.EntryTokens, Config.MiniGames.DailyTokenCap,
			Config.MiniGames.Modes["1v1"].GameTokenCap, Config.MiniGames.Modes.team.GameTokenCap, Config.MiniGames.Modes.ffa.GameTokenCap
		),
		TextSize = 13,
		Size = UDim2.new(1, 0, 0, 66),
	})
	local tabs = UI.new("Frame", { Parent = body, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 70), Size = UDim2.new(1, 0, 0, 36) }, { UI.list(Enum.FillDirection.Horizontal, 6) })
	for i, g in MiniGameCatalog.List do
		gameTabs[g.id] = UI.button(g.label, UI.C.Royal, function()
			selected = g.id
			redrawPicker()
		end, { Parent = tabs, LayoutOrder = i, TextSize = 13, TextWrapped = true, Size = UDim2.new(1 / #MiniGameCatalog.List, -6, 1, 0) })
	end
	gameInfo = UI.text({ Parent = body, Text = "", TextSize = 13, TextColor3 = UI.C.Glow, Position = UDim2.fromOffset(0, 112), Size = UDim2.new(1, 0, 0, 84), TextYAlignment = Enum.TextYAlignment.Top })
	local cards = UI.new("Frame", { Parent = body, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 202), Size = UDim2.new(1, 0, 0, 150) }, { UI.list(Enum.FillDirection.Horizontal, 10) })
	for i, mode in Config.MiniGames.ModeOrder do
		local cfg = Config.MiniGames.Modes[mode]
		local card = UI.new("Frame", { Parent = cards, LayoutOrder = i, BackgroundColor3 = UI.C.Navy, Size = UDim2.new(1 / 3, -7, 1, 0) }, { UI.corner(10), UI.pad(10) })
		UI.text({ Parent = card, Text = cfg.Label, Font = UI.F.Title, TextSize = 20, TextColor3 = UI.C.White, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, 0, 0, 26) })
		local players = if cfg.MinPlayers == cfg.MaxPlayers then tostring(cfg.MinPlayers) else cfg.MinPlayers .. "-" .. cfg.MaxPlayers
		UI.text({ Parent = card, Text = players .. " players\nwin up to " .. cfg.GameTokenCap .. " tokens", TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 0, 36) })
		local waitingLabel = UI.text({ Parent = card, Text = "", TextSize = 13, Font = UI.F.Bold, TextColor3 = UI.C.Gold, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(0, 68), Size = UDim2.new(1, 0, 0, 18) })
		UI.button("Join", UI.C.Sky, function()
			local r = ClientState.invoke("QueueJoin", selected, mode)
			if not r.ok then
				toastFn(r.message or "", "warn")
			end
		end, { Parent = card, Position = UDim2.new(0, 0, 1, -40), Size = UDim2.new(1, 0, 0, 40) }):SetAttribute("Grow", "up")
		modeCards[mode] = { card = card, waiting = waitingLabel }
	end
	redrawPicker()
	queueLabel = UI.text({ Parent = body, Text = "", Font = UI.F.Bold, TextColor3 = UI.C.Glow, Position = UDim2.fromOffset(0, 360), Size = UDim2.new(1, -130, 0, 40) })
	leaveButton = UI.button("Leave queue", UI.C.Deep, function()
		ClientState.invoke("QueueLeave")
	end, { Parent = body, Position = UDim2.new(1, -124, 0, 362), Size = UDim2.fromOffset(124, 36), Visible = false })

	-- match bar (top centre)
	matchBar = UI.new("Frame", {
		Parent = gui,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 16),
		Size = UDim2.fromOffset(460, 96),
		BackgroundColor3 = UI.C.Night,
		BackgroundTransparency = 0.1,
		Visible = false,
	}, { UI.corner(12), UI.stroke(UI.C.Sky, 2), UI.pad(8) })
	matchTitle = UI.text({ Parent = matchBar, Text = "", Font = UI.F.Title, TextSize = 18, TextColor3 = UI.C.White, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.new(1, 0, 0, 22) })
	matchStatus = UI.text({ Parent = matchBar, Text = "", Font = UI.F.Bold, TextSize = 16, TextColor3 = UI.C.Glow, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, 0, 0, 22) })
	scoreLabel = UI.text({ Parent = matchBar, Text = "", TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(0, 48), Size = UDim2.new(1, 0, 0, 32) })

	-- results card
	local resultsBodyFrame
	results, resultsBodyFrame = UI.panel(gui, "Match results", UDim2.fromOffset(420, 320), function()
		results.Visible = false
	end)
	resultsBody = UI.text({ Parent = resultsBodyFrame, Text = "", TextSize = 16, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.fromScale(1, 1) })

	ClientState.event("Match").OnClientEvent:Connect(function(kind: string, data: any)
		data = data or {}
		if kind == "waiting" then
			waitingByKey = data
			redrawPicker()
		elseif kind == "queue" then
			local text = string.format("In the %s queue: %d/%d players", data.label, data.count, data.needed)
			if data.countdown then
				text ..= string.format(" - starting in %ds", data.countdown)
			end
			queueLabel.Text = text
		elseif kind == "left" then
			queueLabel.Text = ""
		elseif kind == "start" then
			panel.Visible = false
			results.Visible = false
			queueLabel.Text = ""
			matchBar.Visible = true
			matchTitle.Text = data.game .. " (" .. data.modeLabel .. ")"
			if data.paid then
				matchStatus.Text = string.format("Playing for tokens: pot %d", data.pot)
			else
				matchStatus.Text = "Just for fun"
				if data.reason then
					toastFn(data.reason, "info")
				end
			end
			scoreLabel.Text = data.blurb .. (if data.team then (if data.team == 1 then "\nYou're on Blue" else "\nYou're on Gold") else "")
		elseif kind == "status" then
			matchBar.Visible = true
			matchStatus.Text = data.text or ""
		elseif kind == "score" then
			local parts = {}
			for _, s in data do
				table.insert(parts, s.name .. " " .. s.score)
			end
			scoreLabel.Text = table.concat(parts, "   ")
		elseif kind == "out" then
			matchStatus.Text = "You're out! Results soon..."
		elseif kind == "end" then
			matchBar.Visible = false
			local lines = { string.format("%s: you came %s of %d.", data.game, placeText(data.place), data.players) }
			if data.tokens and data.tokens > 0 then
				table.insert(lines, string.format("You won %d tokens!", data.tokens))
			elseif data.refund and data.refund > 0 then
				table.insert(lines, string.format("Draw: your %d tokens were given back.", data.refund))
			elseif data.paid then
				table.insert(lines, "No tokens this time. Study a bit and try again.")
			else
				table.insert(lines, "This one was just for fun.")
			end
			table.insert(lines, "")
			for i, row in data.ranking or {} do
				table.insert(lines, string.format("%s  %s", placeText(i), table.concat(row, ", ")))
			end
			resultsBody.Text = table.concat(lines, "\n")
			UI.pop(results)
		end
	end)
end

function GamesPanel.open()
	UI.pop(panel)
end

function GamesPanel.close()
	UI.hide(panel)
end

function GamesPanel.update(state: { [string]: any })
	local m = state.minigames or {}
	if type(m.waiting) == "table" then
		waitingByKey = m.waiting
		redrawPicker()
	end
	leaveButton.Visible = m.queue ~= nil
	if m.queue == nil then
		queueLabel.Text = ""
	end
end

return GamesPanel
