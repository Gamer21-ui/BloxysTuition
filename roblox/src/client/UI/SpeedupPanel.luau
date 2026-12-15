--!strict
-- Phase 8: answer revision questions to cut the running build's timer. The server has the right answers;
-- this screen only shows the question and, after you answer, whether you were right and why.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Format = require(ReplicatedStorage.Shared.Format)
local UI = require(script.Parent.Kit)
local ClientState = require(script.Parent.Parent.ClientState)

local SpeedupPanel = {}

local panel: Frame
local info: TextLabel
local prompt: TextLabel
local feedback: TextLabel
local optionsFrame: Frame
local nextButton: TextButton
local toastFn: (string, string?) -> ()

local questions: { { [string]: any } } = {}
local index = 0
local busy = false

local function setInfo(cut: number?, maxCut: number?, build: string?)
	if cut and maxCut then
		info.Text = string.format("%sEach right answer takes 10%% off. Cut so far: %s of %s at most.",
			if build then build .. ": " else "", Format.duration(cut), Format.duration(maxCut))
	end
end

local function clearOptions()
	for _, c in optionsFrame:GetChildren() do
		if c:IsA("TextButton") then
			c:Destroy()
		end
	end
end

local function finish(text: string)
	clearOptions()
	prompt.Text = text
	feedback.Text = ""
	nextButton.Text = "More questions"
	nextButton.Visible = true
	index = #questions + 1
end

local function show()
	local q = questions[index]
	clearOptions()
	feedback.Text = ""
	nextButton.Visible = false
	if not q then
		finish("All done! Come back for more while the next build runs.")
		return
	end
	prompt.Text = string.format("%s%s\n\n%s", if q.fromTutor then "[From your tutor] " else "", q.topic or "", q.prompt)
	local buttons: { TextButton } = {}
	for i, text in q.options do
		local choice = i - 1
		local button = UI.button(text, UI.C.Deep, function()
			if busy or nextButton.Visible then
				return
			end
			busy = true
			local r = ClientState.invoke("SpeedupAnswer", q.id, choice)
			busy = false
			if not r.ok then
				toastFn(r.message or "Try again.", "warn")
				if r.message == "That build has finished." or r.message == "That question has expired. Open revision again." then
					finish(r.message)
				end
				return
			end
			for j, b in buttons do
				if j - 1 == r.correct then
					b.BackgroundColor3 = UI.C.Good
				elseif j - 1 == choice then
					b.BackgroundColor3 = UI.C.Danger
				end
			end
			feedback.Text = (if r.right then "Right! " else "Not quite. ") .. (r.explanation or "")
			feedback.TextColor3 = if r.right then UI.C.Good else UI.C.Gold
			setInfo(r.cut, r.maxCut, nil)
			nextButton.Text = if index < #questions then "Next question" else "Finish"
			nextButton.Visible = true
		end, { Parent = optionsFrame, LayoutOrder = i, Size = UDim2.new(1, 0, 0, 36) })
		button.TextWrapped = true
		table.insert(buttons, button)
	end
end

local function load()
	if busy then
		return
	end
	busy = true
	prompt.Text = "Getting your questions..."
	clearOptions()
	feedback.Text = ""
	nextButton.Visible = false
	local r = ClientState.invoke("SpeedupQuestions")
	busy = false
	if not r.ok then
		finish(r.message or "No questions right now.")
		nextButton.Visible = false
		return
	end
	questions = r.questions or {}
	index = 1
	setInfo(r.cut, r.maxCut, r.build)
	show()
end

function SpeedupPanel.mount(gui: ScreenGui, close: () -> (), toast: (string, string?) -> ())
	toastFn = toast
	local body
	panel, body = UI.panel(gui, "Revise to build faster", UDim2.fromOffset(560, 470), close)
	info = UI.text({ Parent = body, Text = "", TextSize = 14, TextColor3 = UI.C.Glow, Size = UDim2.new(1, 0, 0, 36) })
	prompt = UI.text({ Parent = body, Text = "", Font = UI.F.Bold, TextSize = 17, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.fromOffset(0, 42), Size = UDim2.new(1, 0, 0, 96) })
	optionsFrame = UI.new("Frame", { Parent = body, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 142), Size = UDim2.new(1, 0, 0, 200) }, { UI.list(Enum.FillDirection.Vertical, 6) })
	feedback = UI.text({ Parent = body, Text = "", TextSize = 14, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Position = UDim2.new(0, 0, 1, -96), Size = UDim2.new(1, 0, 0, 46) })
	nextButton = UI.button("Next question", UI.C.Royal, function()
		if index > #questions then
			load()
		else
			index += 1
			show()
		end
	end, { Parent = body, Position = UDim2.new(0, 0, 1, -42), Size = UDim2.new(1, 0, 0, 40), Visible = false })
end

function SpeedupPanel.open()
	UI.pop(panel)
	load()
end

function SpeedupPanel.close()
	panel.Visible = false
end

function SpeedupPanel.update(_state: { [string]: any }) end

return SpeedupPanel
