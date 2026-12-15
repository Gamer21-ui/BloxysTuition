--!strict
-- Theme and sound: the GUI colours (follow the theme chosen on the website, one of the website's themes, or one of
-- the game's own; all in the student's light/dark mode from the website) and the Music / Effects volumes.
-- Only looks and sound.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Shared.Theme)
local UI = require(script.Parent.Kit)
local ClientState = require(script.Parent.Parent.ClientState)

local ThemePanel = {}

local panel: Frame
local cards: { [string]: { frame: TextButton, check: TextLabel, swatches: { Frame }, sub: TextLabel? } } = {}
local state: { [string]: any } = {}
local modeLabel: TextLabel
local volumeLabels: { [string]: TextLabel } = {}
local pending: { [string]: number } = {} -- a volume just changed here, until the server's state agrees

local SWATCH_KEYS = { "Night", "Navy", "Sky", "White" }
local STEP = 0.1

local function volumeOf(kind: string): number
	local v = pending[kind] or ((state.settings or {}) :: any)[kind]
	return if type(v) == "number" then v else 0.5
end

local function redraw()
	if not panel then
		return
	end
	local current = ((state.settings or {}).theme) or "site"
	local site = (state.account or {}).siteTheme
	local mode = Theme.siteMode(site)
	for name, c in cards do
		local pal = Theme.resolve(name, site)
		for i, sw in c.swatches do
			sw.BackgroundColor3 = pal[SWATCH_KEYS[i]]
		end
		c.check.Text = if name == current then "[x] in use" else ""
		if c.sub then
			c.sub.Text = if Theme.fromSite(site) then (tostring(site.name or "From the website")) else "None picked on the website yet: Midnight"
		end
	end
	modeLabel.Text = if Theme.fromSite(site)
		then string.format("Light or dark follows your study site: %s mode now. Switch it on your profile page there.", mode)
		else "Light or dark follows your study site once you've linked your account."
	for kind, label in volumeLabels do
		label.Text = string.format("%d%%", math.floor(volumeOf(kind) * 100 + 0.5))
	end
end

local function setVolume(kind: string, delta: number, toast: (string, string?) -> ())
	local v = math.clamp(math.floor((volumeOf(kind) + delta) * 10 + 0.5) / 10, 0, 1)
	pending[kind] = v
	-- heard straight away; the server keeps it for next time
	local sound = game:GetService("SoundService"):FindFirstChild(if kind == "music" then "Music" else "Effects")
	if sound and sound:IsA("SoundGroup") then
		sound.Volume = v
	end
	redraw()
	task.spawn(function()
		local r = ClientState.invoke("SetVolume", kind, v)
		if not r.ok then
			toast(r.message or "Couldn't save the volume.", "warn")
		end
		pending[kind] = nil
		redraw()
	end)
end

function ThemePanel.mount(gui: ScreenGui, close: () -> (), toast: (string, string?) -> ())
	local body
	panel, body = UI.panel(gui, "Theme and sound", UDim2.fromOffset(580, 560), close)
	-- volumes
	local y = 0
	for i, kind in { "music", "effects" } do
		local row = UI.new("Frame", { Parent = body, BackgroundTransparency = 1, Position = UDim2.fromOffset(if i == 1 then 0 else 280, y), Size = UDim2.fromOffset(270, 32) })
		UI.text({ Parent = row, Text = if kind == "music" then "Music" else "Effects", Font = UI.F.Bold, TextColor3 = UI.C.White, Position = UDim2.fromOffset(0, 6), Size = UDim2.fromOffset(80, 20) })
		UI.button("-", UI.C.Deep, function()
			setVolume(kind, -STEP, toast)
		end, { Parent = row, Position = UDim2.fromOffset(84, 0), Size = UDim2.fromOffset(36, 30) })
		volumeLabels[kind] = UI.text({ Parent = row, Text = "", Font = UI.F.Bold, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.fromOffset(124, 6), Size = UDim2.fromOffset(56, 20) })
		UI.button("+", UI.C.Deep, function()
			setVolume(kind, STEP, toast)
		end, { Parent = row, Position = UDim2.fromOffset(184, 0), Size = UDim2.fromOffset(36, 30) })
	end
	y += 40
	UI.text({ Parent = body, Text = "Choose your colours. 'My website theme' follows the theme you picked on your study site.", TextSize = 14, Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 20) })
	y += 22
	modeLabel = UI.text({ Parent = body, Text = "", TextSize = 13, TextColor3 = UI.C.Glow, Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 18) })
	y += 26
	local grid = UI.new("ScrollingFrame", {
		Parent = body, BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 1, -y),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 6, ScrollBarImageColor3 = UI.C.Steel,
	}, {
		UI.new("UIGridLayout", { CellSize = UDim2.new(0.5, -10, 0, 62), CellPadding = UDim2.fromOffset(12, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	for i, name in Theme.PresetOrder do
		local card = UI.button("", UI.C.Deep, function()
			local r = ClientState.invoke("SetTheme", name)
			if not r.ok then
				toast(r.message or "Couldn't change the theme.", "warn")
			end
		end, { Parent = grid, LayoutOrder = i })
		UI.text({ Parent = card, Text = Theme.PresetNames[name], Font = UI.F.Bold, TextColor3 = UI.C.White, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 20) })
		local check = UI.text({ Parent = card, Text = "", TextSize = 12, TextColor3 = UI.C.Good, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 20) })
		local sub = if name == "site" then UI.text({ Parent = card, Text = "", TextSize = 12, Position = UDim2.fromOffset(110, 36), Size = UDim2.new(1, -120, 0, 18) }) else nil
		local swatches = {}
		for j = 1, #SWATCH_KEYS do
			local sw = UI.new("Frame", { Parent = card, Position = UDim2.fromOffset(10 + (j - 1) * 24, 34), Size = UDim2.fromOffset(20, 20) }, { UI.corner(10), UI.stroke(Color3.new(0.5, 0.5, 0.5), 1) })
			sw:SetAttribute("NoTheme", true)
			table.insert(swatches, sw)
		end
		cards[name] = { frame = card, check = check, swatches = swatches, sub = sub }
	end
end

function ThemePanel.open()
	redraw()
	UI.pop(panel)
end

function ThemePanel.close()
	UI.hide(panel)
end

function ThemePanel.update(s: { [string]: any })
	state = s
	redraw()
end

return ThemePanel
