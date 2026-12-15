--!strict
-- Dark blue low-poly look shared by every model and the UI.
local Theme = {}

Theme.Color = {
	Night = Color3.fromRGB(10, 16, 36), -- deepest background
	Navy = Color3.fromRGB(16, 27, 61),
	Deep = Color3.fromRGB(27, 46, 94),
	Royal = Color3.fromRGB(42, 75, 141),
	Steel = Color3.fromRGB(70, 104, 168),
	Sky = Color3.fromRGB(79, 139, 255), -- accent
	Glow = Color3.fromRGB(111, 211, 255), -- lights, screens, water
	Ice = Color3.fromRGB(201, 214, 236), -- pale stone, text
	White = Color3.fromRGB(236, 242, 255),
	Gold = Color3.fromRGB(242, 193, 78), -- trim, coins
	Wood = Color3.fromRGB(74, 58, 92), -- dark purple-brown wood
	WoodLight = Color3.fromRGB(110, 88, 128),
	Leaf = Color3.fromRGB(46, 110, 120), -- blue-green plants
	LeafDark = Color3.fromRGB(30, 78, 92),
	Grass = Color3.fromRGB(24, 44, 70),
	Stone = Color3.fromRGB(58, 70, 98),
	Danger = Color3.fromRGB(235, 87, 87),
	Good = Color3.fromRGB(88, 214, 141),
	Token = Color3.fromRGB(167, 139, 250), -- tokens are purple
	TeamA = Color3.fromRGB(79, 139, 255),
	TeamB = Color3.fromRGB(242, 193, 78),
}

-- ---------------------------------------------------------------- GUI themes
-- Only these palette keys follow the GUI theme; the rest (gold coins, purple tokens, red/green, team colours)
-- always mean the same thing. The client re-colours the open GUI when the theme changes (UI.applyTheme).
Theme.UiKeys = { "Night", "Navy", "Deep", "Royal", "Steel", "Sky", "Glow", "Ice", "White" }

export type Palette = { [string]: Color3 }

local function hex(s: string): Color3
	return Color3.fromRGB(tonumber(string.sub(s, 2, 3), 16) :: number, tonumber(string.sub(s, 4, 5), 16) :: number, tonumber(string.sub(s, 6, 7), 16) :: number)
end

-- "#RRGGBB" (or "RRGGBB") -> Color3, nil if it isn't one
function Theme.parseHex(s: any): Color3?
	if type(s) ~= "string" then
		return nil
	end
	local h = string.match(s, "^#?(%x%x%x%x%x%x)$")
	return if h then hex("#" .. h) else nil
end

-- A whole GUI palette from four colours: background, surface (panels), accent, text.
function Theme.derive(background: Color3, surface: Color3, accent: Color3, text: Color3): Palette
	return {
		Night = background,
		Navy = surface,
		Deep = surface:Lerp(accent, 0.18),
		Royal = surface:Lerp(accent, 0.55),
		Steel = surface:Lerp(text, 0.4),
		Sky = accent,
		Glow = accent:Lerp(Color3.new(1, 1, 1), 0.35),
		Ice = text:Lerp(surface, 0.12),
		White = text,
	}
end

-- In-game choices. "site" = follow the theme picked on the website (falls back to Midnight).
Theme.PresetOrder = { "site", "midnight", "ocean", "forest", "sunset", "grape", "mono" }
Theme.PresetNames = {
	site = "My website theme", midnight = "Midnight", ocean = "Ocean", forest = "Forest",
	sunset = "Sunset", grape = "Grape", mono = "Mono",
} :: { [string]: string }
local function preset(bg: string, surface: string, accent: string, text: string): Palette
	return Theme.derive(hex(bg), hex(surface), hex(accent), hex(text))
end
Theme.Presets = {
	midnight = (function()
		local p: Palette = {}
		for _, k in Theme.UiKeys do
			p[k] = Theme.Color[k]
		end
		return p
	end)(),
	ocean = preset("#04161F", "#0B2A3A", "#2EC4D6", "#E2F7FA"),
	forest = preset("#0B1A12", "#15301F", "#5BD68A", "#E6F5EA"),
	sunset = preset("#1C0D14", "#341825", "#FF8A5C", "#FFEDE4"),
	grape = preset("#150C24", "#2A1A44", "#B58CFF", "#F1E9FF"),
	mono = preset("#101114", "#1E2026", "#C9CED8", "#F4F5F7"),
} :: { [string]: Palette }

-- The website's theme (API profile.theme: { name, background, surface, accent, text } as "#RRGGBB"), or nil.
function Theme.fromSite(t: any): Palette?
	if type(t) ~= "table" then
		return nil
	end
	local bg, surface, accent, text = Theme.parseHex(t.background), Theme.parseHex(t.surface), Theme.parseHex(t.accent), Theme.parseHex(t.text)
	if not (bg and surface and accent and text) then
		return nil
	end
	return Theme.derive(bg, surface, accent, text)
end

-- What the GUI should use for this choice.
function Theme.resolve(choice: string?, site: any): Palette
	if choice == nil or choice == "site" then
		return Theme.fromSite(site) or Theme.Presets.midnight
	end
	return Theme.Presets[choice] or Theme.Presets.midnight
end

Theme.Font = {
	Title = Enum.Font.GothamBlack,
	Body = Enum.Font.GothamMedium,
	Bold = Enum.Font.GothamBold,
}

return Theme
