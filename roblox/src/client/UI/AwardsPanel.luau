--!strict
-- Awards: this month's vote, last month's winner to claim, and the titles and trails you have (only looks).
local Format = require(game:GetService("ReplicatedStorage").Shared.Format)
local UI = require(script.Parent.Kit)
local ClientState = require(script.Parent.Parent.ClientState)

local AwardsPanel = {}

local panel: Frame
local trackLabel: TextLabel
local voteRow: Frame
local claimLabel: TextLabel
local claimButton: TextButton
local list: ScrollingFrame
local toastFn: (string, string?) -> ()
local lastKey = ""

local function call(name: string, ...: any)
	local r = ClientState.invoke(name, ...)
	if r.message then
		toastFn(tostring(r.message), if r.ok then "good" else "warn")
	end
end

local function clear(frame: Instance)
	for _, c in frame:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
end

local function swatch(parent: Instance, item: { [string]: any }, x: number, y: number)
	local sw = UI.new("Frame", { Parent = parent, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = item.color }, { UI.corner(9) })
	sw:SetAttribute("NoTheme", true)
	if item.color2 then
		UI.new("UIGradient", { Parent = sw, Color = ColorSequence.new(item.color, item.color2) })
	end
end

local function redraw(a: { [string]: any })
	-- vote cards
	clear(voteRow)
	for i, item in a.ballot or {} do
		local card = UI.new("Frame", { Parent = voteRow, LayoutOrder = i, BackgroundColor3 = UI.C.Navy, Size = UDim2.new(1 / 3, -7, 1, 0) }, { UI.corner(10), UI.pad(8) })
		swatch(card, item, 0, 2)
		UI.text({ Parent = card, Text = item.name, Font = UI.F.Bold, TextColor3 = UI.C.White, Position = UDim2.fromOffset(24, 0), Size = UDim2.new(1, -24, 0, 22) })
		UI.text({ Parent = card, Text = (if item.kind == "trail" then "Trail. " else "Title. ") .. item.blurb, TextSize = 12, Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, 0, 0, 34) })
		if a.voted == item.id then
			UI.text({ Parent = card, Text = "[x] your vote", Font = UI.F.Bold, TextColor3 = UI.C.Good, TextXAlignment = Enum.TextXAlignment.Center, Position = UDim2.new(0, 0, 1, -30), Size = UDim2.new(1, 0, 0, 30) })
		elseif not a.voted then
			UI.button(if a.canVote then "Vote" else "Link to vote", UI.C.Sky, function()
				call("Vote", item.id)
			end, { Parent = card, Position = UDim2.new(0, 0, 1, -32), Size = UDim2.new(1, 0, 0, 32) }):SetAttribute("Grow", "up")
		end
	end
	-- last month
	if a.last then
		claimLabel.Text = "Last month's winner: " .. a.last.name .. (if a.lastClaimed then "  [x] yours" else "  - free to claim this month")
		claimButton.Visible = not a.lastClaimed
	else
		claimLabel.Text = "Last month's winner: none yet. Vote this month and claim the winner next month!"
		claimButton.Visible = false
	end
	-- titles and trails
	clear(list)
	local rows: { { [string]: any } } = {}
	local site: string? = a.siteTitle
	table.insert(rows, { kind = "title", id = "site", name = if site then "Website title: " .. site else "Website title (pick one on your study site)", disabled = site == nil } :: { [string]: any })
	for _, it in a.owned or {} do
		table.insert(rows, it)
	end
	local eq = a.equipped or {}
	for i, it in rows do
		local row = UI.new("Frame", { Parent = list, LayoutOrder = i, BackgroundColor3 = UI.C.Deep, Size = UDim2.new(1, -8, 0, 40) }, { UI.corner(8), UI.pad(8) })
		if it.color then
			swatch(row, it, 0, 3)
		end
		UI.text({ Parent = row, Text = it.name .. (if it.kind == "trail" then "  (trail)" else ""), Font = UI.F.Bold, TextColor3 = UI.C.White, Position = UDim2.fromOffset(26, 0), Size = UDim2.new(1, -150, 1, 0) })
		local wearing = if it.kind == "title" then (eq.title == it.id or (it.id == "site" and eq.title == nil and a.siteTitle ~= nil)) else eq.trail == it.id
		if wearing then
			UI.button("Take off", UI.C.Navy, function()
				call("Equip", it.kind, "none")
			end, { Parent = row, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(110, 28), TextSize = 14 })
		elseif not it.disabled then
			UI.button("Wear", UI.C.Sky, function()
				call("Equip", it.kind, it.id)
			end, { Parent = row, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(110, 28), TextSize = 14 })
		end
	end
	if #(a.owned or {}) == 0 then
		UI.text({ Parent = list, LayoutOrder = 999, Text = "Earn more: finish your school (Academy Architect), reach milestones, and claim the monthly winners.", TextSize = 13, Size = UDim2.new(1, -8, 0, 36) })
	end
	local scores = if a.ranked and a.alltimeXp then string.format(" All-time %s XP, this week %s XP.", Format.number(tonumber(a.alltimeXp) or 0), Format.number(tonumber(a.weekXp) or 0)) else ""
	trackLabel.Text = string.format("Your track: %s.%s%s", a.track or "-", if a.ranked then " On the leaderboards." else " Not shown on the leaderboards.", scores)
end

function AwardsPanel.mount(gui: ScreenGui, close: () -> (), toast: (string, string?) -> ())
	toastFn = toast
	local body
	panel, body = UI.panel(gui, "Awards", UDim2.fromOffset(600, 470), close)
	trackLabel = UI.text({ Parent = body, Text = "", TextSize = 13, TextColor3 = UI.C.Glow, Size = UDim2.new(1, 0, 0, 18) })
	UI.text({ Parent = body, Text = "THIS MONTH'S VOTE", Font = UI.F.Bold, TextSize = 14, TextColor3 = UI.C.Gold, Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, 0, 0, 18) })
	voteRow = UI.new("Frame", { Parent = body, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 46), Size = UDim2.new(1, 0, 0, 110) }, { UI.list(Enum.FillDirection.Horizontal, 10) })
	claimLabel = UI.text({ Parent = body, Text = "", TextSize = 14, Position = UDim2.fromOffset(0, 164), Size = UDim2.new(1, -130, 0, 32) })
	claimButton = UI.button("Claim", UI.C.Gold, function()
		call("ClaimVoted")
	end, { Parent = body, Position = UDim2.new(1, -120, 0, 162), Size = UDim2.fromOffset(120, 34), TextColor3 = UI.C.Night, Visible = false })
	UI.text({ Parent = body, Text = "YOUR TITLES AND TRAILS", Font = UI.F.Bold, TextSize = 14, TextColor3 = UI.C.Gold, Position = UDim2.fromOffset(0, 204), Size = UDim2.new(1, 0, 0, 18) })
	list = UI.new("ScrollingFrame", {
		Parent = body,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, 226),
		Size = UDim2.new(1, 0, 1, -226),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 6,
	}, { UI.list(Enum.FillDirection.Vertical, 6) })
end

function AwardsPanel.open()
	UI.pop(panel)
end

function AwardsPanel.close()
	UI.hide(panel)
end

function AwardsPanel.update(state: { [string]: any })
	local a = state.awards
	if not a or not panel then
		return
	end
	-- rebuild only when something shown changed
	local key = table.concat({
		tostring(a.month), tostring(a.voted), tostring(a.canVote), tostring(a.last and a.last.id), tostring(a.lastClaimed),
		tostring(#(a.owned or {})), tostring((a.equipped or {}).title), tostring((a.equipped or {}).trail), tostring(a.siteTitle),
		tostring(a.track), tostring(a.ranked),
	}, "|")
	if key ~= lastKey then
		lastKey = key
		redraw(a)
	end
end

return AwardsPanel
