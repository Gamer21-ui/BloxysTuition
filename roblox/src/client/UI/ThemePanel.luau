--!strict
-- Pick the GUI colours: follow the theme chosen on the website, or one of the game's own. Only looks.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Shared.Theme)
local UI = require(script.Parent.Kit)
local ClientState = require(script.Parent.Parent.ClientState)

local ThemePanel = {}

local panel: Frame
local cards: { [string]: { frame: TextButton, check: TextLabel, swatches: { Frame }, sub: TextLabel? } } = {}
local state: { [string]: any } = {}

local SWATCH_KEYS = { "Night", "Navy", "Sky", "Glow" }

local function redraw()
	if not panel then
		return
	end
	local current = ((state.settings or {}).theme) or "site"
	local site = (state.account or {}).siteTheme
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
end

function ThemePanel.mount(gui: ScreenGui, close: () -> (), toast: (string, string?) -> ())
	local body
	panel, body = UI.panel(gui, "Theme", UDim2.fromOffset(560, 420), close)
	UI.text({ Parent = body, Text = "Choose your colours. 'My website theme' follows the theme you picked on your study site.", TextSize = 14, Size = UDim2.new(1, 0, 0, 36) })
	local grid = UI.new("Frame", { Parent = body, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 42), Size = UDim2.new(1, 0, 1, -42) }, {
		UI.new("UIGridLayout", { CellSize = UDim2.new(0.5, -6, 0, 62), CellPadding = UDim2.fromOffset(12, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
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
			local sw = UI.new("Frame", { Parent = card, Position = UDim2.fromOffset(10 + (j - 1) * 24, 34), Size = UDim2.fromOffset(20, 20) }, { UI.corner(10), UI.stroke(Color3.new(1, 1, 1), 1) })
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
