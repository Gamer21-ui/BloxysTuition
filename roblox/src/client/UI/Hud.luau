--!strict
-- Always-on HUD: the stats card (who you are, coins, tokens, level and prestige, boost; the owner's card has the
-- shining gold name and the OWNER tag; opens and closes with the small button
-- beside it) and the menu buttons. Token changes show on the counter as "-5" / "+3" that floats off the count.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Owner = require(ReplicatedStorage.Shared.Owner)
local EventRules = require(ReplicatedStorage.Shared.EventRules)
local UI = require(script.Parent.Kit)
local ClientState = require(script.Parent.Parent.ClientState)

local Hud = {}

export type Actions = { open: (string) -> (), goToPlot: () -> (), toast: ((string, string?) -> ())? }

local nameLabel: TextLabel
local coinsLabel: TextLabel
local tokensLabel: TextLabel
local boostLabel: TextLabel
local levelLabel: TextLabel
local ownerTag: TextLabel
local eventPill: TextLabel
local events: { [string]: any } = {}
local ownerLook = false
local linkButton: TextButton
local testBadge: TextLabel
local stats: Frame
local menu: Frame
local toggle: TextButton
local lastTokens: number? = nil
local lastLinked: boolean? = nil
-- during a mini-game the menu buttons are hidden (the server refuses them too)
function Hud.setLocked(locked: boolean)
	if menu then
		menu.Visible = not locked
	end
end

local function pill(parent: Instance, color: Color3, order: number): TextLabel
	local f = UI.new("Frame", {
		Parent = parent,
		LayoutOrder = order,
		BackgroundColor3 = UI.C.Navy,
		Size = UDim2.fromOffset(120, 32),
	}, { UI.corner(16), UI.stroke(color, 2) })
	UI.new("Frame", { Parent = f, BackgroundColor3 = color, Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(8, 7) }, { UI.corner(9) })
	return UI.text({ Parent = f, Text = "0", Font = UI.F.Bold, TextSize = 18, TextColor3 = UI.C.White, Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -38, 1, 0) })
end

-- "-5" (or "+3") that floats up off the token counter and fades
local function tokenDelta(delta: number)
	local pillFrame = tokensLabel.Parent :: Frame
	local up = delta > 0
	local pop = UI.text({
		Parent = pillFrame,
		Text = (if up then "+" else "-") .. Format.number(math.abs(delta)),
		Font = UI.F.Bold,
		TextSize = 20,
		TextColor3 = if up then UI.C.Good else UI.C.Danger,
		TextXAlignment = Enum.TextXAlignment.Right,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.fromOffset(60, 22),
		ZIndex = 5,
	})
	pop:SetAttribute("NoTheme", true)
	UI.stroke(UI.C.Night, 2).Parent = pop
	local s = pillFrame:FindFirstChildOfClass("UIScale") or UI.new("UIScale", { Parent = pillFrame })
	s.Scale = 1.12
	TweenService:Create(s, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	local info = TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.2)
	TweenService:Create(pop, info, { Position = UDim2.new(1, -8, 0.5, if up then -26 else 26), TextTransparency = 1 }):Play()
	local stroke = pop:FindFirstChildOfClass("UIStroke")
	if stroke then
		TweenService:Create(stroke, info, { Transparency = 1 }):Play()
	end
	task.delay(1.4, function()
		pop:Destroy()
	end)
end

local function setOpen(open: boolean)
	toggle.Text = if open then "<" else ">"
	if open then
		UI.pop(stats)
	else
		UI.hide(stats)
	end
end

function Hud.mount(gui: ScreenGui, actions: Actions)
	-- the stats card opens and closes like the panels (UIScale + fading "Card" group)
	toggle = UI.button("<", UI.C.Royal, function()
		setOpen(not stats.Visible or stats:GetAttribute("Closing") == true)
	end, { Parent = gui, Position = UDim2.fromOffset(16, 16), Size = UDim2.fromOffset(32, 32) })
	stats = UI.new("Frame", {
		Name = "Stats",
		Parent = gui,
		Position = UDim2.fromOffset(56, 16),
		Size = UDim2.fromOffset(280, 168),
		BackgroundTransparency = 1,
	}, { UI.new("UIScale", {}) })
	local group = UI.new("CanvasGroup", { Name = "Card", Parent = stats, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) })
	local top = UI.new("Frame", {
		Parent = group,
		Size = UDim2.fromOffset(280, 130),
		BackgroundColor3 = UI.C.Night,
		BackgroundTransparency = 0.1,
	}, { UI.corner(12), UI.stroke(UI.C.Royal, 2), UI.pad(10) })
	nameLabel = UI.text({ Parent = top, Text = "Loading...", Font = UI.F.Title, TextSize = 18, TextColor3 = UI.C.White, Size = UDim2.new(1, 0, 0, 22) })
	local row = UI.new("Frame", { Parent = top, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 0, 34) }, { UI.list(Enum.FillDirection.Horizontal, 8) })
	coinsLabel = pill(row, UI.C.Gold, 1)
	tokensLabel = pill(row, UI.C.Token, 2)
	levelLabel = UI.text({ Parent = top, Text = "", Font = UI.F.Bold, TextSize = 15, TextColor3 = UI.C.White, Position = UDim2.fromOffset(0, 68), Size = UDim2.new(1, 0, 0, 18) })
	boostLabel = UI.text({ Parent = top, Text = "", TextSize = 14, TextColor3 = UI.C.Glow, Position = UDim2.fromOffset(0, 88), Size = UDim2.new(1, 0, 0, 18) })
	-- the owner's gold OWNER pill, like the website's (hidden for everyone else)
	ownerTag = UI.text({
		Parent = top,
		Text = Config.Owner.Tag,
		Font = UI.F.Title,
		TextSize = 12,
		TextColor3 = Config.Owner.TagText,
		BackgroundColor3 = Config.Owner.TagColor,
		BackgroundTransparency = 0,
		TextXAlignment = Enum.TextXAlignment.Center,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 2),
		Size = UDim2.fromOffset(64, 18),
		Visible = false,
	})
	ownerTag:SetAttribute("NoTheme", true)
	UI.corner(9).Parent = ownerTag
	local edge = UI.stroke(Color3.new(1, 1, 1), 2)
	edge:SetAttribute("NoTheme", true)
	edge.Parent = ownerTag
	local spin = UI.new("UIGradient", { Parent = edge, Color = Owner.rainbow() })
	spin:AddTag("OwnerSpin")

	testBadge = UI.text({
		Parent = group,
		Text = "  TEST MODE (Studio only)",
		Font = UI.F.Bold,
		TextSize = 14,
		TextColor3 = UI.C.Night,
		BackgroundColor3 = UI.C.Gold,
		BackgroundTransparency = 0,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(0, 136),
		Size = UDim2.fromOffset(280, 28),
		Visible = false,
	})
	UI.corner(6).Parent = testBadge
	-- test mode only (the server refuses it otherwise): finish the whole school to see it
	UI.button("Build all", UI.C.Night, function()
		local r = ClientState.invoke("TestBuildAll")
		if r.message and actions.toast then
			actions.toast(r.message, if r.ok then "good" else "warn")
		end
	end, { Parent = testBadge, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -3, 0.5, 0), Size = UDim2.fromOffset(86, 22), TextSize = 13 })

	-- the tutor's events (EventService): exam week double XP, and the countdown to a live quiz
	eventPill = UI.text({
		Parent = gui,
		Text = "",
		Font = UI.F.Bold,
		TextSize = 15,
		TextColor3 = UI.C.Night,
		BackgroundColor3 = UI.C.Gold,
		BackgroundTransparency = 0,
		TextXAlignment = Enum.TextXAlignment.Center,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 12),
		Size = UDim2.fromOffset(360, 28),
		Visible = false,
	})
	UI.corner(14).Parent = eventPill
	task.spawn(function()
		while eventPill.Parent do
			local parts = {}
			if events.doubleXp then
				table.insert(parts, "EXAM WEEK: DOUBLE XP")
			end
			if events.live then
				table.insert(parts, "LIVE QUIZ NOW")
			elseif type(events.liveQuizAt) == "number" then
				local left = events.liveQuizAt - workspace:GetServerTimeNow()
				if left > 0 and left < 24 * 3600 then
					table.insert(parts, "LIVE QUIZ IN " .. EventRules.clock(left))
				end
			end
			eventPill.Text = table.concat(parts, "   |   ")
			eventPill.Visible = #parts > 0
			task.wait(1)
		end
	end)

	menu = UI.new("Frame", {
		Parent = gui,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -16, 0.5, 0),
		Size = UDim2.fromOffset(140, 410),
		BackgroundTransparency = 1,
	}, { UI.list(Enum.FillDirection.Vertical, 8, Enum.HorizontalAlignment.Right) })
	local function item(text: string, color: Color3, order: number, fn: () -> ()): TextButton
		return UI.button(text, color, fn, { Parent = menu, LayoutOrder = order, Size = UDim2.fromOffset(140, 40) })
	end
	linkButton = item("Link account", UI.C.Glow, 0, function()
		actions.open("Link")
	end)
	linkButton.TextColor3 = UI.C.Night
	item("Build", UI.C.Gold, 1, function()
		actions.open("Build")
	end).TextColor3 = UI.C.Night
	item("My School", UI.C.Royal, 2, actions.goToPlot)
	item("Mini-games", UI.C.Sky, 3, function()
		actions.open("Games")
	end)
	item("Convert", UI.C.Token, 4, function()
		actions.open("Convert")
	end)
	item("Pets", UI.C.Steel, 5, function()
		actions.open("Pets")
	end)
	item("Awards", UI.C.Gold, 6, function()
		actions.open("Awards")
	end).TextColor3 = UI.C.Night
	item("Theme", UI.C.Deep, 7, function()
		actions.open("Theme")
	end)
end

function Hud.update(state: { [string]: any })
	local a = state.account
	if not a then
		return
	end
	if not a.loaded then
		nameLabel.Text = "Loading..."
	elseif a.linked then
		nameLabel.Text = a.name or "Linked"
	else
		nameLabel.Text = "Not linked yet"
	end
	coinsLabel.Text = Format.number(a.coins or 0)
	tokensLabel.Text = Format.number(a.tokens or 0)
	-- token transactions (mini-game entry, winnings, conversions) show on the counter
	if a.loaded then
		local now = a.tokens or 0
		if lastTokens and now ~= lastTokens and lastLinked == (a.linked == true) then
			tokenDelta(now - lastTokens)
		end
		lastTokens, lastLinked = now, a.linked == true
	end
	linkButton.Visible = not a.linked
	testBadge.Visible = a.mock == true
	-- level and prestige from the website
	if a.linked and a.level then
		local p = tonumber(a.prestige) or 0
		levelLabel.Text = "Level " .. tostring(a.level) .. (if p > 0 then "   Prestige " .. tostring(p) else "   No prestige yet")
	else
		levelLabel.Text = if a.linked then "" else "Link to see your level"
	end
	-- the owner's look: the server alone sets the Owner attribute
	local owner = Players.LocalPlayer:GetAttribute("Owner") == true
	if owner ~= ownerLook then
		ownerLook = owner
		ownerTag.Visible = owner
		nameLabel.Size = UDim2.new(1, if owner then -70 else 0, 0, 22)
		local shine = nameLabel:FindFirstChild("OwnerShine")
		if owner and not shine then
			nameLabel:SetAttribute("NoTheme", true)
			nameLabel.TextColor3 = Color3.new(1, 1, 1)
			local g = UI.new("UIGradient", { Name = "OwnerShine", Parent = nameLabel, Color = Owner.nameGradient() })
			g:AddTag("OwnerShine")
		elseif not owner and shine then
			shine:Destroy()
			nameLabel:SetAttribute("NoTheme", nil)
			nameLabel.TextColor3 = UI.C.White
		end
	end
	events = if type(state.events) == "table" then state.events :: any else {}
	local b = state.boost
	if a.linked and b and events.doubleXp then
		-- exam week: the website doubles the XP on top of the boost (Config.Events.DoubleXpOverCap)
		boostLabel.Text = string.format("Boost: %.2fx XP x2 = %.2fx, %.2fx coins", b.xp or 1, EventRules.xpShown(b.xp or 1, true), b.coins or 1)
	else
		boostLabel.Text = if a.linked and b then string.format("Boost: %.2fx XP, %.2fx coins", b.xp or 1, b.coins or 1) else ""
	end
end

return Hud
