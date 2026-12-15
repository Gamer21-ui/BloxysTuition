--!strict
-- The 1v1 pad's menu (opens when you step on the pad). Choose what you want to be asked:
--   nothing ticked        all your subjects
--   one or more subjects  those subjects (every chapter)
--   chapters too          only those chapters of that subject (e.g. Computer Science ch 1, 2, 5, 9)
-- then wait on the pad for someone whose choice overlaps. The server checks and matches; this only asks.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Scope = require(ReplicatedStorage.Shared.Scope)
local UI = require(script.Parent.Kit)
local ClientState = require(script.Parent.Parent.ClientState)

local DuelPanel = {}

local panel: Frame
local subjectRow: Frame
local chapterList: ScrollingFrame
local summary: TextLabel
local statusLabel: TextLabel
local findButton: TextButton
local stopButton: TextButton
local toastFn: (string, string?) -> () = function() end
local pad: { [string]: any } = {}
-- what's ticked: subject -> chapter numbers ticked (empty = every chapter)
local picked: { [string]: { [string]: boolean } } = {}
local order: { string } = {}
local lastSubjects = ""

local function scope(): Scope.Scope
	local out: Scope.Scope = {}
	for k, chapters in picked do
		local list = {}
		for c in chapters do
			table.insert(list, c)
		end
		out[k] = if #list > 0 then list else true
	end
	return Scope.normalize(out)
end

local function clear(frame: Instance)
	for _, c in frame:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
end

local redraw: () -> ()

local function toggle(label: string, on: boolean, color: Color3, size: UDim2, order_: number, parent: Instance, fn: () -> ()): TextButton
	local b = UI.button(label, if on then color else UI.C.Navy, function()
		fn()
		redraw()
	end, { Parent = parent, Size = size, LayoutOrder = order_, TextSize = 14 })
	if on then
		b.TextColor3 = UI.C.Night
	end
	UI.stroke(color, 1).Parent = b
	return b
end

redraw = function()
	if not panel then
		return
	end
	-- subjects
	clear(subjectRow)
	toggle("All my subjects", next(picked) == nil, UI.C.Glow, UDim2.fromOffset(150, 32), 0, subjectRow, function()
		table.clear(picked)
	end)
	for i, k in order do
		toggle(Scope.name(k), picked[k] ~= nil, UI.C.Gold, UDim2.fromOffset(150, 32), i, subjectRow, function()
			picked[k] = if picked[k] then nil else {}
		end)
	end
	-- chapters of each ticked subject
	clear(chapterList)
	local n = 0
	for _, k in order do
		local chapters = picked[k]
		if chapters then
			n += 1
			local block = UI.new("Frame", { Parent = chapterList, BackgroundTransparency = 1, LayoutOrder = n, Size = UDim2.new(1, -10, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, { UI.list(Enum.FillDirection.Vertical, 4) })
			UI.text({ Parent = block, Text = Scope.name(k) .. ": tick chapters, or leave them all off for every chapter", Font = UI.F.Bold, TextSize = 14, Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 0 })
			local grid = UI.new("Frame", { Parent = block, BackgroundTransparency = 1, LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, {
				UI.new("UIGridLayout", { CellSize = UDim2.fromOffset(38, 28), CellPadding = UDim2.fromOffset(4, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
			})
			toggle("All", next(chapters) == nil, UI.C.Glow, UDim2.fromOffset(38, 28), 0, grid, function()
				table.clear(chapters)
			end)
			for c = 1, Config.DuelPad.Chapters do
				local key = tostring(c)
				toggle(key, chapters[key] == true, UI.C.Sky, UDim2.fromOffset(38, 28), c, grid, function()
					chapters[key] = if chapters[key] then nil else true
				end)
			end
		end
	end
	if n == 0 then
		UI.text({ Parent = chapterList, Text = "Tick a subject above to choose its chapters.", TextSize = 14, TextColor3 = UI.C.Glow, Size = UDim2.new(1, 0, 0, 24) })
	end
	summary.Text = "You'll be asked about: " .. Scope.label(scope())
	-- waiting or not
	local others = pad.others or {}
	if pad.waiting then
		statusLabel.Text = "Waiting for an opponent whose choice overlaps yours. Stay on the pad."
	elseif not pad.onPad then
		statusLabel.Text = "Stand on the 1v1 pad in the plaza to find a duel."
	else
		statusLabel.Text = if #others > 0 then "Waiting now: " .. table.concat(others, " | ") else "Nobody is waiting yet: you'll be first."
	end
	findButton.Visible = not pad.waiting
	stopButton.Visible = pad.waiting == true
end

function DuelPanel.mount(gui: ScreenGui, close: () -> (), toast: (string, string?) -> ())
	toastFn = toast
	local body
	panel, body = UI.panel(gui, "1v1 Duel: what do you want to be asked?", UDim2.fromOffset(600, 520), close)
	UI.text({ Parent = body, Text = "Pick your subjects, or chapters. You're matched with someone whose choice overlaps yours, and you're both asked only about what you share.", TextSize = 14, Size = UDim2.new(1, 0, 0, 38) })
	subjectRow = UI.new("Frame", { Parent = body, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 44), Size = UDim2.new(1, 0, 0, 72) }, {
		UI.new("UIGridLayout", { CellSize = UDim2.fromOffset(136, 32), CellPadding = UDim2.fromOffset(6, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	chapterList = UI.new("ScrollingFrame", {
		Parent = body,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, 124),
		Size = UDim2.new(1, 0, 1, -250),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 6,
		BorderSizePixel = 0,
	}, { UI.list(Enum.FillDirection.Vertical, 10) })
	summary = UI.text({ Parent = body, Text = "", Font = UI.F.Bold, TextColor3 = UI.C.Gold, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -94), Size = UDim2.new(1, 0, 0, 22) })
	statusLabel = UI.text({ Parent = body, Text = "", TextSize = 14, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -50), Size = UDim2.new(1, 0, 0, 40) })
	findButton = UI.button("Find an opponent", UI.C.Gold, function()
		local r = ClientState.invoke("PadJoin", scope())
		toastFn(r.message or "", if r.ok then "good" else "warn")
	end, { Parent = body, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 42) })
	findButton.TextColor3 = UI.C.Night
	stopButton = UI.button("Stop waiting", UI.C.Danger, function()
		ClientState.invoke("PadLeave")
	end, { Parent = body, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 42), Visible = false })
	redraw()
end

function DuelPanel.open()
	redraw()
	UI.pop(panel)
end

function DuelPanel.close()
	if panel and panel.Visible then
		UI.hide(panel)
	end
end

function DuelPanel.update(state: { [string]: any })
	pad = state.duelPad or {}
	local subjects = if type(pad.subjects) == "table" then pad.subjects else Config.DuelPad.DefaultSubjects
	local key = table.concat(subjects, ",")
	if key ~= lastSubjects then
		lastSubjects = key
		order = table.clone(subjects)
		table.sort(order)
		for k in picked do
			if not table.find(order, k) then
				picked[k] = nil
			end
		end
	end
	if panel and panel.Visible then
		redraw()
	end
end

return DuelPanel
