--!strict
-- The study screen: opens when you sit at your flat's study desk or study PC, closes when you stand up
-- (StudyService). Three tabs: Notes (your notes and your tutor's, by subject), Questions (start a practice round
-- on one subject or all of them) and Homework (what you still have to hand in). The server sends everything.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Shared.Theme)
local UI = require(script.Parent.Kit)
local ClientState = require(script.Parent.Parent.ClientState)

local StudyPanel = {}

local panel: Frame
local toastFn: (string, string?) -> () = function() end
local tabs: { [string]: { button: TextButton, page: Frame } } = {}
local current = "Notes"
local info: { [string]: any }? = nil
local loading = false
local noteFilter = "all"

local chips: Frame
local noteList: ScrollingFrame
local questionIntro: TextLabel
local questionGrid: Frame
local homeworkList: ScrollingFrame

local function clear(frame: Instance)
	for _, c in frame:GetChildren() do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
end

local function card(parent: Instance, order: number, lines: { { text: string, color: Color3?, bold: boolean?, size: number? } }, stripe: Color3?)
	local f = UI.new("Frame", {
		Parent = parent,
		LayoutOrder = order,
		BackgroundColor3 = UI.C.Deep,
		Size = UDim2.new(1, -10, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, { UI.corner(8), UI.pad(8), UI.list(Enum.FillDirection.Vertical, 2) })
	if stripe then
		UI.new("Frame", { Parent = f, BackgroundColor3 = stripe, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 3), LayoutOrder = 0 })
	end
	for i, l in lines do
		UI.text({
			Parent = f,
			LayoutOrder = i,
			Text = l.text,
			TextColor3 = l.color or UI.C.Ice,
			Font = if l.bold then UI.F.Bold else UI.F.Body,
			TextSize = l.size or 15,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
		})
	end
	return f
end

local function message(parent: Instance, text: string)
	card(parent, 1, { { text = text, color = UI.C.Glow } })
end

local function subjectName(key: string?): string
	local now = info
	local list: { any } = if now and type(now.subjects) == "table" then now.subjects :: any else {}
	for _, s in list do
		if s.key == key then
			return s.name
		end
	end
	return "Other notes"
end

local function drawNotes()
	clear(chips)
	clear(noteList)
	if not info then
		message(noteList, "Loading your notes...")
		return
	end
	local notes = info.notes or {}
	-- chips: All, each subject that has notes (or all subjects), and Other when some notes have no subject
	local function chip(key: string, label: string, order: number)
		UI.button(label, if noteFilter == key then UI.C.Gold else UI.C.Royal, function()
			noteFilter = key
			drawNotes()
		end, { Parent = chips, LayoutOrder = order, Size = UDim2.fromOffset(math.max(70, #label * 8 + 24), 28), TextSize = 14 })
	end
	chip("all", "All", 0)
	local hasOther = false
	for _, n in notes do
		if not n.subject then
			hasOther = true
		end
	end
	for i, s in info.subjects or {} do
		chip(s.key, s.name, i)
	end
	if hasOther then
		chip("other", "Other", 99)
	end
	if not info.linked then
		message(noteList, "Link your account to see your own notes and your tutor's here.")
		return
	end
	local shown = 0
	for i, n in notes do
		local key = n.subject or "other"
		if noteFilter == "all" or noteFilter == key then
			shown += 1
			local head = if n.subject then subjectName(n.subject) else "Other notes"
			if n.topic and n.topic ~= head then
				head ..= "  -  " .. n.topic
			end
			card(noteList, i, {
				{ text = head .. (if n.fromTutor then "   (from your tutor)" else ""), color = if n.fromTutor then UI.C.Gold else UI.C.Glow, bold = true, size = 14 },
				{ text = n.text, color = UI.C.White, size = 16 },
			}, if n.fromTutor then UI.C.Gold else nil)
		end
	end
	if shown == 0 then
		message(noteList, if noteFilter == "all" then "No notes yet. Write some on your Me page, and your tutor's notes show up here too."
			else "No notes for " .. (if noteFilter == "other" then "this group" else subjectName(noteFilter)) .. " yet.")
	end
end

local function startRound(subject: string?)
	local r = ClientState.invoke("StudyStart", subject)
	toastFn(r.message or "", if r.ok then "good" else "warn")
	if r.ok then
		UI.hide(panel) -- the question card takes over; the screen comes back after the round
	end
end

local function drawQuestions()
	clear(questionGrid)
	if not info then
		questionIntro.Text = "Loading..."
		return
	end
	local n = info.questions or 5
	local status = if info.studying then "You're answering a round right now."
		elseif (info.wait or 0) > 0 then string.format("Short break: the next round opens in %d seconds.", info.wait)
		else "Pick a subject to start."
	questionIntro.Text = string.format(
		"A calm round of %d questions, no timer pressure from other players. Right answers count for XP, and any you miss come back in a later round so you can fix them.\n%s",
		n, status)
	UI.button("All my subjects", UI.C.Gold, function()
		startRound(nil)
	end, { Parent = questionGrid, LayoutOrder = 0, TextColor3 = UI.C.Night })
	for i, s in info.subjects or {} do
		UI.button(s.name, UI.C.Sky, function()
			startRound(s.key)
		end, { Parent = questionGrid, LayoutOrder = i })
	end
end

local TONE = { good = Theme.Color.Good, warn = Theme.Color.Gold, late = Theme.Color.Danger }

local function drawHomework()
	clear(homeworkList)
	if not info then
		message(homeworkList, "Loading your homework...")
		return
	end
	local hw = info.homework or {}
	if not hw.live then
		message(homeworkList, "Your homework list isn't connected to the game yet. It will show here soon.")
		return
	elseif hw.problem then
		message(homeworkList, hw.problem)
		return
	elseif hw.linked == false or not info.linked then
		message(homeworkList, "Link your account to see your homework here.")
		return
	end
	local list = hw.list or {}
	if #list == 0 then
		message(homeworkList, "Nothing waiting. All handed in. Nice work!")
		return
	end
	for i, h in list do
		local kind = string.upper(string.sub(h.kind or "homework", 1, 1)) .. string.sub(h.kind or "homework", 2)
		card(homeworkList, i, {
			{ text = string.format("%s%s", if h.subject then h.subject .. "  -  " else "", kind), color = UI.C.Glow, bold = true, size = 13 },
			{ text = h.title, color = UI.C.White, bold = true, size = 16 },
			{ text = string.format("%s%s", h.due, if (h.xp or 0) > 0 then string.format("   |   %d XP", h.xp) else ""), color = TONE[h.tone] or UI.C.Ice, size = 14 },
		}, TONE[h.tone])
	end
end

local function redraw()
	for name, t in tabs do
		local on = name == current
		t.page.Visible = on
		t.button.BackgroundColor3 = if on then UI.C.Gold else UI.C.Royal
		t.button.TextColor3 = if on then UI.C.Night else UI.C.White
	end
	if current == "Notes" then
		drawNotes()
	elseif current == "Questions" then
		drawQuestions()
	else
		drawHomework()
	end
end

local function load()
	if loading then
		return
	end
	loading = true
	task.spawn(function()
		local r = ClientState.invoke("StudyInfo")
		loading = false
		if r.ok then
			info = r
		end
		if panel.Visible then
			redraw()
		end
	end)
end

function StudyPanel.mount(gui: ScreenGui, close: () -> (), toast: (string, string?) -> ())
	toastFn = toast
	local body
	panel, body = UI.panel(gui, "Study Desk", UDim2.fromOffset(640, 500), close)
	local tabRow = UI.new("Frame", { Parent = body, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 36) }, { UI.list(Enum.FillDirection.Horizontal, 8, Enum.HorizontalAlignment.Left) })
	local function page(): Frame
		return UI.new("Frame", { Parent = body, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 46), Size = UDim2.new(1, 0, 1, -46), Visible = false })
	end
	for i, name in { "Notes", "Questions", "Homework" } do
		local b = UI.button(name, UI.C.Royal, function()
			current = name
			redraw()
		end, { Parent = tabRow, LayoutOrder = i, Size = UDim2.fromOffset(140, 34) })
		tabs[name] = { button = b, page = page() }
	end
	-- Notes: subject chips over a scrolling list
	local notesPage = tabs.Notes.page
	chips = UI.new("ScrollingFrame", {
		Parent = notesPage, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 36),
		CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollBarThickness = 3,
		ScrollingDirection = Enum.ScrollingDirection.X,
	}, { UI.list(Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Left) })
	local function scroller(parent: Instance, top: number): ScrollingFrame
		return UI.new("ScrollingFrame", {
			Parent = parent, BackgroundTransparency = 1, BorderSizePixel = 0,
			Position = UDim2.fromOffset(0, top), Size = UDim2.new(1, 0, 1, -top),
			CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 6,
		}, { UI.list(Enum.FillDirection.Vertical, 6) })
	end
	noteList = scroller(notesPage, 44)
	-- Questions: what a round is, then a grid of subject buttons
	local qPage = tabs.Questions.page
	questionIntro = UI.text({ Parent = qPage, Text = "", TextSize = 15, Size = UDim2.new(1, 0, 0, 84) })
	questionGrid = UI.new("Frame", { Parent = qPage, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 92), Size = UDim2.new(1, 0, 1, -92) }, {
		UI.new("UIGridLayout", { CellSize = UDim2.fromOffset(180, 44), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	-- Homework: a scrolling list
	homeworkList = scroller(tabs.Homework.page, 0)
	redraw()
end

function StudyPanel.open()
	redraw() -- what was shown last stays while the new answer comes
	UI.pop(panel)
	load()
end

function StudyPanel.close()
	UI.hide(panel)
end

function StudyPanel.update(_s: { [string]: any }) end

return StudyPanel
