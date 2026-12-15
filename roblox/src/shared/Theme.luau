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

-- In-game choices. "site" = follow the theme picked on the website (falls back to Midnight). Bloxy, Dark Gamer and
-- Retro are the website's own themes; they and the game's presets all follow the student's light/dark mode from
-- the website (Theme.siteMode), except Dark Gamer, which is always dark (as on the website).
Theme.PresetOrder = { "site", "bloxy", "gamer", "retro", "midnight", "ocean", "forest", "sunset", "grape", "mono" }
Theme.PresetNames = {
	site = "My website theme", bloxy = "Bloxy", gamer = "Dark Gamer", retro = "Retro", midnight = "Midnight",
	ocean = "Ocean", forest = "Forest", sunset = "Sunset", grape = "Grape", mono = "Mono",
} :: { [string]: string }
local function preset(bg: string, surface: string, accent: string, text: string): Palette
	return Theme.derive(hex(bg), hex(surface), hex(accent), hex(text))
end
-- a light version of a dark preset: pale background, white panels, a deeper accent and the dark colour as text
local function lightOf(bg: string, accent: string): Palette
	local a = hex(accent)
	return Theme.derive(a:Lerp(Color3.new(1, 1, 1), 0.9), Color3.new(1, 1, 1), a:Lerp(Color3.new(0, 0, 0), 0.25), hex(bg))
end
local function midnight(): Palette
	local p: Palette = {}
	for _, k in Theme.UiKeys do
		p[k] = Theme.Color[k]
	end
	return p
end
-- dark palettes (the game's own look)
Theme.Presets = {
	-- the website's themes, dark mode (same colours as the website's game theme answer)
	bloxy = preset("#131F24", "#202F36", "#58CC02", "#F1F7FA"),
	gamer = preset("#090911", "#11111F", "#FF4655", "#E9EBFF"),
	retro = preset("#1E1E22", "#303036", "#348ED6", "#EBEBEB"),
	midnight = midnight(),
	ocean = preset("#04161F", "#0B2A3A", "#2EC4D6", "#E2F7FA"),
	forest = preset("#0B1A12", "#15301F", "#5BD68A", "#E6F5EA"),
	sunset = preset("#1C0D14", "#341825", "#FF8A5C", "#FFEDE4"),
	grape = preset("#150C24", "#2A1A44", "#B58CFF", "#F1E9FF"),
	mono = preset("#101114", "#1E2026", "#C9CED8", "#F4F5F7"),
} :: { [string]: Palette }
-- light palettes, used when the student picked light mode on the website
Theme.LightPresets = {
	bloxy = preset("#EFF7FF", "#FFFFFF", "#58CC02", "#1E293B"),
	gamer = Theme.Presets.gamer, -- Dark Gamer is always dark
	retro = preset("#D8D8D8", "#FFFFFF", "#0D69AC", "#141414"),
	midnight = lightOf("#101B3D", "#4F8BFF"),
	ocean = lightOf("#04161F", "#2EC4D6"),
	forest = lightOf("#0B1A12", "#5BD68A"),
	sunset = lightOf("#1C0D14", "#FF8A5C"),
	grape = lightOf("#150C24", "#B58CFF"),
	mono = preset("#F4F5F7", "#FFFFFF", "#4A505C", "#101114"),
} :: { [string]: Palette }

-- The website's theme (API profile.theme: { name, background, surface, accent, text } as "#RRGGBB"), or nil.
-- The website already sends the colours of the student's light or dark mode.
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

local function luminance(c: Color3): number
	return 0.2126 * c.R + 0.7152 * c.G + 0.0722 * c.B
end

-- is this palette light (dark text on pale panels)?
function Theme.isLight(p: Palette): boolean
	return p.Night ~= nil and luminance(p.Night) > 0.5
end

-- the student's light/dark mode on the website, read from the theme it sends ("Bloxy (dark)", or a dark
-- background). No website theme: "dark" (the game's own look).
function Theme.siteMode(site: any): "light" | "dark"
	local p = Theme.fromSite(site)
	if not p then
		return "dark"
	end
	if type(site.name) == "string" and string.find(string.lower(site.name), "(dark)", 1, true) then
		return "dark"
	end
	return if Theme.isLight(p) then "light" else "dark"
end

-- which website theme a site answer is (bloxy, gamer, retro), from its name; nil if unknown
function Theme.siteKey(site: any): string?
	local name = if type(site) == "table" and type(site.name) == "string" then string.lower(site.name) else ""
	if string.find(name, "gamer", 1, true) then
		return "gamer"
	elseif string.find(name, "retro", 1, true) then
		return "retro"
	elseif string.find(name, "bloxy", 1, true) then
		return "bloxy"
	end
	return nil
end

-- What the GUI should use for this choice, in the student's light/dark mode.
function Theme.resolve(choice: string?, site: any): Palette
	if choice == nil or choice == "site" then
		return Theme.fromSite(site) or Theme.Presets.midnight
	end
	local set = if Theme.siteMode(site) == "light" then Theme.LightPresets else Theme.Presets
	return set[choice] or Theme.Presets[choice] or Theme.Presets.midnight
end

-- Colours that always mean the same thing (gold coins, green good, red danger, purple tokens) are too bright to read
-- as text on a light palette: there they are shown darker. Backgrounds keep the bright colour.
Theme.FixedTextKeys = { "Gold", "Good", "Danger", "Token" }
function Theme.textTone(key: string, light: boolean): Color3
	local c = Theme.Color[key]
	return if light then c:Lerp(Color3.new(0, 0, 0), 0.42) else c
end

Theme.Font = {
	Title = Enum.Font.GothamBlack,
	Body = Enum.Font.GothamMedium,
	Bold = Enum.Font.GothamBold,
}

return Theme
