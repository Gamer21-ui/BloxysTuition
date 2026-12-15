--!strict
-- Phase 5 build menu: every stage and upgrade, with price, build time and what's stopping you.
-- The numbers come from the shared rules; the server checks them again when you press Build.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Shared.TycoonCatalog)
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Rules = require(ReplicatedStorage.Shared.TycoonRules)
local UI = require(script.Parent.Kit)
local Confirm = require(script.Parent.Confirm)
local ClientState = require(script.Parent.Parent.ClientState)

local BuildPanel = {}
BuildPanel.onSpeedup = nil :: (() -> ())? -- set by Main: opens the revision screen

local panel: Frame
local header: TextLabel
local progressFill: Frame
local progressText: TextLabel
local speedupButton: TextButton
local list: ScrollingFrame
local toastFn: (string, string?) -> ()
local lastState: { [string]: any } = {}
local busy = false

local function rules(): (Rules.State, Rules.Student)
	local t = lastState.tycoon or {}
	local a = lastState.account or {}
	local state: Rules.State = { built = t.built or {}, building = t.building or {}, freeUsed = t.freeUsed == true }
	local student: Rules.Student = {
		linked = a.linked == true,
		tier = a.tier,
		daysEnrolled = a.daysEnrolled or 0,
		coins = a.coins or 0,
		pricing = Rules.pricing(a.tier, a.track), -- the website's track numbers (the server decides; this is the menu)
	}
	return state, student
end

local function row(parent: Instance, order: number, u: Catalog.Upgrade, state: Rules.State, student: Rules.Student)
	local f = UI.new("Frame", {
		Parent = parent,
		LayoutOrder = order,
		BackgroundColor3 = UI.C.Navy,
		Size = UDim2.new(1, -8, 0, 62),
	}, { UI.corner(10) })
	UI.text({ Parent = f, Text = u.name, Font = UI.F.Bold, TextColor3 = UI.C.White, Position = UDim2.fromOffset(12, 8), Size = UDim2.new(1, -190, 0, 20) })
	UI.text({ Parent = f, Text = u.blurb, TextSize = 13, TextColor3 = UI.C.Ice, Position = UDim2.fromOffset(12, 30), Size = UDim2.new(1, -190, 0, 24) })
	local price = Rules.priceFor(state, u.id, student.pricing)
	local secs = Rules.buildSeconds(u.id, student.pricing)
	local priceText = if price == 0 then "FREE" else Format.number(price) .. " coins"
	UI.text({
		Parent = f,
		Text = priceText .. "\n" .. Format.duration(secs),
		TextSize = 13,
		TextColor3 = UI.C.Gold,
		TextXAlignment = Enum.TextXAlignment.Right,
		Position = UDim2.new(1, -184, 0, 10),
		Size = UDim2.fromOffset(70, 40),
	})
	local right = UDim2.new(1, -106, 0, 13)
	if state.built[u.id] then
		UI.text({ Parent = f, Text = "[x] Built", Font = UI.F.Bold, TextColor3 = UI.C.Good, Position = right, Size = UDim2.fromOffset(96, 36) })
		return
	end
	local b = Rules.isBuilding(state, u.id)
	if b then
		UI.text({ Parent = f, Name = "Countdown", Text = "Building", Font = UI.F.Bold, TextColor3 = UI.C.Glow, Position = right, Size = UDim2.fromOffset(96, 36) })
		return
	end
	local ok, why = Rules.canBuild(state, u.id, student)
	if ok then
		UI.button("Build", UI.C.Gold, function()
			if busy then
				return
			end
			Confirm.ask(u.name, priceText, function()
				busy = true
				local r = ClientState.invoke("Build", u.id)
				busy = false
				toastFn(r.message or "", if r.ok then "good" else "warn")
			end)
		end, { Parent = f, Position = right, Size = UDim2.fromOffset(96, 36), TextColor3 = UI.C.Night })
	else
		UI.text({ Parent = f, Text = why or "Locked", TextSize = 12, TextColor3 = UI.C.Steel, Position = right, Size = UDim2.fromOffset(96, 36) })
	end
end

local function rebuild()
	if not panel or not panel.Visible then
		return
	end
	for _, c in list:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
	local state, student = rules()
	local fast = Rules.isFastTrack(student.pricing)
	local pricing = student.pricing or Rules.Normal
	if not student.linked then
		header.Text = "Link your account to build. Coins come from studying."
	elseif fast then
		header.Text = string.format("A Level fast track: prices about %d%%, stages open %sx sooner.", math.floor(pricing.costPercent + 0.5), tostring(pricing.gateDivisor))
	else
		header.Text = string.format("Whole campus: %s coins. New stages open as your weeks of study go by.", Format.number(Rules.totalCost(student.pricing)))
	end
	local order = 0
	for i, stage in Catalog.Stages do
		order += 1
		local open, why = Rules.stageOpen(state, i, student)
		local title = string.format("Stage %d: %s", i, stage.name)
		if Rules.stageComplete(state, i) then
			title ..= "   [x] complete"
		elseif not open then
			title ..= "   (" .. (why or "locked") .. ")"
		end
		UI.text({ Parent = list, LayoutOrder = order, Text = title, Font = UI.F.Title, TextSize = 16, TextColor3 = if open then UI.C.Sky else UI.C.Steel, Size = UDim2.new(1, -8, 0, 26) })
		for _, u in stage.upgrades do
			order += 1
			row(list, order, u, state, student)
		end
	end
end

local function tick()
	local state = rules()
	local b = state.building[1]
	speedupButton.Visible = b ~= nil and b.cut < math.floor(b.duration * Config.Tycoon.MaxTimerCut)
	if not b then
		progressText.Text = "Builders are free. Pick something to build."
		progressFill.Size = UDim2.fromScale(0, 1)
		return
	end
	local left = math.max(0, b.finishAt - ClientState.serverNow())
	local full = math.max(1, b.finishAt - b.startedAt)
	progressFill.Size = UDim2.fromScale(math.clamp(1 - left / full, 0, 1), 1)
	progressText.Text = string.format("Building %s: %s left", Catalog.ById[b.id].name, Format.duration(left))
end

function BuildPanel.mount(gui: ScreenGui, close: () -> (), toast: (string, string?) -> ())
	toastFn = toast
	local body
	panel, body = UI.panel(gui, "Build your school", UDim2.new(0.6, 0, 0.78, 0), close)
	header = UI.text({ Parent = body, Text = "", TextSize = 14, Size = UDim2.new(1, 0, 0, 20) })
	local bar = UI.new("Frame", { Parent = body, BackgroundColor3 = UI.C.Navy, Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, -170, 0, 30) }, { UI.corner(8) })
	speedupButton = UI.button("Revise: build faster", UI.C.Glow, function()
		if BuildPanel.onSpeedup then
			BuildPanel.onSpeedup()
		end
	end, { Parent = body, Position = UDim2.new(1, -162, 0, 26), Size = UDim2.fromOffset(162, 30), Visible = false })
	speedupButton.TextColor3 = UI.C.Night
	progressFill = UI.new("Frame", { Parent = bar, BackgroundColor3 = UI.C.Royal, Size = UDim2.fromScale(0, 1) }, { UI.corner(8) })
	progressText = UI.text({ Parent = bar, Text = "", Font = UI.F.Bold, TextSize = 14, TextColor3 = UI.C.White, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), ZIndex = 2 })
	list = UI.new("ScrollingFrame", {
		Parent = body,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 64),
		Size = UDim2.new(1, 0, 1, -64),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = UI.C.Royal,
	}, { UI.list(Enum.FillDirection.Vertical, 6) })
	task.spawn(function()
		while true do
			if panel.Visible then
				tick()
			end
			task.wait(1)
		end
	end)
end

function BuildPanel.open()
	UI.pop(panel)
	rebuild()
	tick()
end

function BuildPanel.close()
	UI.hide(panel)
end

function BuildPanel.update(state: { [string]: any })
	lastState = state
	rebuild()
end

return BuildPanel
