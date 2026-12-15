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

Theme.Font = {
	Title = Enum.Font.GothamBlack,
	Body = Enum.Font.GothamMedium,
	Bold = Enum.Font.GothamBold,
}

return Theme
