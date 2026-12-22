--!strict
-- Home: your study flat's own shop (Shared/HomeCatalog). The flat and its study desk are free for everyone; the
-- furniture is bought with coins, once each. "Go to my flat" takes you there; sit at the desk to study.
-- The server decides everything (HomeService): prices, what you own, and whether you can buy.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Format = require(ReplicatedStorage.Shared.Format)
local HomeCatalog = require(ReplicatedStorage.Shared.HomeCatalog)
local UI = require(script.Parent.Kit)
local Confirm = require(script.Parent.Confirm)
local ClientState = require(script.Parent.Parent.ClientState)

local HomePanel = {}

local panel: Frame
local intro: TextLabel
local rows: { [string]: { status: TextLabel, button: TextButton } } = {}
local state: { [string]: any } = {}
local busy = false

local function redraw()
	if not panel then
		return
	end
	local home = state.home or {}
	local owned = home.owned or {}
	local prices = home.prices or {}
	local coins = (state.account or {}).coins or 0
	if home.loaded == nil then
		intro.Text = "Loading your flat..."
	elseif home.hasPlot == false then
		intro.Text = "Your flat comes with a school plot, and every plot on this server is taken. Your furniture is kept for your next visit."
	else
		intro.Text = "Your flat is just outside your school's gate. Sit at the study desk (or the PC) to open your study screen: notes, questions and homework. Free for everyone."
	end
	for _, item in HomeCatalog.List do
		local row = rows[item.id]
		local price = prices[item.id] or item.cost
		if owned[item.id] then
			row.status.Text = if item.starter then "Free, yours from the start. " .. item.blurb else "In your flat. " .. item.blurb
			row.button.Text = "Owned"
			row.button.BackgroundColor3 = UI.C.Royal
			row.button.AutoButtonColor = false
		else
			row.status.Text = string.format("%s coins%s. %s", Format.number(price), if coins < price then " (not enough yet)" else "", item.blurb)
			row.button.Text = "Buy"
			row.button.BackgroundColor3 = if coins >= price then UI.C.Gold else UI.C.Deep
		end
	end
end

function HomePanel.mount(gui: ScreenGui, close: () -> (), toast: (string, string?) -> ())
	local body
	panel, body = UI.panel(gui, "My Home", UDim2.fromOffset(560, 560), close)
	intro = UI.text({ Parent = body, Text = "", TextColor3 = UI.C.Glow, TextSize = 15, Size = UDim2.new(1, 0, 0, 52) })
	UI.button("Go to my flat", UI.C.Sky, function()
		close()
		local r = ClientState.invoke("GoHome")
		if not r.ok and r.message then
			toast(tostring(r.message), "warn")
		end
	end, { Parent = body, Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 0, 38) })
	local list = UI.new("ScrollingFrame", {
		Parent = body,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 106),
		Size = UDim2.new(1, 0, 1, -106),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 6,
	}, { UI.list(Enum.FillDirection.Vertical, 6) })
	for i, item in HomeCatalog.List do
		local row = UI.new("Frame", {
			Parent = list,
			LayoutOrder = i,
			BackgroundColor3 = UI.C.Deep,
			Size = UDim2.new(1, -10, 0, 52),
		}, { UI.corner(8), UI.pad(6) })
		UI.text({ Parent = row, Text = item.name, Font = UI.F.Bold, Size = UDim2.new(1, -110, 0, 20) })
		local status = UI.text({ Parent = row, Text = item.blurb, TextSize = 14, TextColor3 = UI.C.Ice, Position = UDim2.fromOffset(0, 20), Size = UDim2.new(1, -110, 0, 18) })
		local button = UI.button("Buy", UI.C.Gold, function()
			local home = state.home or {}
			if busy or (home.owned or {})[item.id] then
				return
			end
			local price = (home.prices or {})[item.id] or item.cost
			Confirm.ask(item.name, Format.number(price) .. " coins", function()
				busy = true
				local r = ClientState.invoke("HomeBuy", item.id)
				busy = false
				toast(r.message or "", if r.ok then "good" else "warn")
			end)
		end, { Parent = row, Position = UDim2.new(1, -100, 0, 2), Size = UDim2.fromOffset(100, 34) })
		rows[item.id] = { status = status, button = button }
	end
	redraw()
end

function HomePanel.open()
	redraw()
	UI.pop(panel)
end

function HomePanel.close()
	UI.hide(panel)
end

function HomePanel.update(s: { [string]: any })
	state = s
	redraw()
end

return HomePanel
