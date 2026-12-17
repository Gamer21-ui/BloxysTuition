--!strict
-- The question card: shows each question of the question round before every mini-game, sends the pick to the server
-- (which checks it), then shows right or wrong, and the edge earned before the fight. Only looks.
local TweenService = game:GetService("TweenService")

local UI = require(script.Parent.Kit)
local ClientState = require(script.Parent.Parent.ClientState)

local QuizPanel = {}

local card: Frame
local header: TextLabel
local prompt: TextLabel
local feedback: TextLabel
local timerFill: Frame
local stroke: UIStroke
local buttons: { TextButton } = {}
local current: { [string]: any }? = nil
local picked: number? = nil
local hideToken = 0

local function hideSoon(seconds: number)
	hideToken += 1
	local mine = hideToken
	task.delay(seconds, function()
		if hideToken == mine then
			card.Visible = false
		end
	end)
end

local function setButtons(options: { string })
	for i, b in buttons do
		local text = options[i]
		b.Visible = text ~= nil
		b.Text = text or ""
		b.BackgroundColor3 = UI.C.Royal
		b.Active = true
		b.AutoButtonColor = false
	end
end

function QuizPanel.mount(gui: ScreenGui, toast: (string, string?) -> ())
	stroke = UI.stroke(UI.C.Gold, 2)
	card = UI.new("Frame", {
		Parent = gui,
		Name = "QuizCard",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -24),
		Size = UDim2.fromOffset(620, 290),
		BackgroundColor3 = UI.C.Night,
		BackgroundTransparency = 0.05,
		Visible = false,
		ZIndex = 5,
	}, { UI.corner(14), stroke, UI.pad(14) })
	header = UI.text({ Parent = card, Text = "", Font = UI.F.Bold, TextSize = 14, TextColor3 = UI.C.Gold, Size = UDim2.new(1, 0, 0, 18) })
	prompt = UI.text({ Parent = card, Text = "", Font = UI.F.Title, TextSize = 20, TextColor3 = UI.C.White, Position = UDim2.fromOffset(0, 22), Size = UDim2.new(1, 0, 0, 70), TextYAlignment = Enum.TextYAlignment.Top })
	local grid = UI.new("Frame", { Parent = card, BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 98), Size = UDim2.new(1, 0, 0, 112) }, {
		UI.new("UIGridLayout", { CellSize = UDim2.new(0.5, -5, 0, 50), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	for i = 1, 4 do
		local b = UI.button("", UI.C.Royal, function()
			if not current or picked ~= nil then
				return
			end
			picked = i - 1
			for j, other in buttons do
				other.BackgroundColor3 = if j == i then UI.C.Sky else UI.C.Deep
			end
			feedback.Text = "Locked in. Waiting for the others..."
			local r = ClientState.invoke("QuizAnswer", current.id, i - 1)
			if not r.ok and r.message then
				toast(tostring(r.message), "warn")
			end
		end, { Parent = grid, LayoutOrder = i, TextSize = 16, TextWrapped = true })
		table.insert(buttons, b)
	end
	feedback = UI.text({ Parent = card, Text = "", Font = UI.F.Bold, TextSize = 15, TextColor3 = UI.C.Glow, Position = UDim2.fromOffset(0, 214), Size = UDim2.new(1, 0, 0, 38) })
	local bar = UI.new("Frame", { Parent = card, BackgroundColor3 = UI.C.Deep, Position = UDim2.new(0, 0, 1, -8), Size = UDim2.new(1, 0, 0, 8) }, { UI.corner(4) })
	timerFill = UI.new("Frame", { Parent = bar, BackgroundColor3 = UI.C.Gold, Size = UDim2.fromScale(1, 1) }, { UI.corner(4) })

	ClientState.event("Match").OnClientEvent:Connect(function(kind: string, data: any)
		data = data or {}
		if kind == "quiz" then
			hideToken += 1
			current = data
			picked = nil
			header.Text = string.format("%sQUESTION %d OF %d%s", if data.game then string.upper(tostring(data.game)) .. ":  " else "", data.index, data.of,
				if data.again then "  -  BACK FROM A PAST MISTAKE" elseif data.topic then "  -  " .. tostring(data.topic) else "")
			stroke.Color = if data.again then UI.C.Sky else UI.C.Gold
			prompt.Text = tostring(data.prompt)
			feedback.Text = if data.again then "You missed this one a few days ago. Get it right and it's done."
				elseif type(data.hint) == "string" then data.hint
				else "Most right answers, fastest, get the best gear!"
			setButtons(data.options or {})
			card.Visible = true
			timerFill.Size = UDim2.fromScale(1, 1)
			TweenService:Create(timerFill, TweenInfo.new(data.seconds or 12, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) }):Play()
		elseif kind == "quizResult" then
			if not current or data.id ~= current.id then
				return
			end
			for i, b in buttons do
				if i - 1 == data.correct then
					b.BackgroundColor3 = UI.C.Good
				elseif i - 1 == picked then
					b.BackgroundColor3 = UI.C.Danger
				end
			end
			local verdict = if data.right then "Right!" elseif picked == nil then "Out of time." else "Not quite."
			feedback.Text = verdict .. (if data.explanation then "  " .. tostring(data.explanation) else "")
			current = nil
			hideSoon(3) -- (the next question, or the gear card, cancels this)
		elseif kind == "edge" then
			-- the gear the question round gave: [3] overpowered, [2] better, [1] normal
			hideToken += 1
			current = nil
			header.Text = tostring(data.headline or "YOUR GEAR")
			prompt.Text = string.format("[%d] %s", data.tier or 1, tostring(data.gear or ""))
			for _, b in buttons do
				b.Visible = false
			end
			feedback.Text = string.format("%d of %d right.  %s", data.right or 0, data.of or 1, tostring(data.text or ""))
			stroke.Color = if data.tier == 3 then UI.C.Gold elseif data.tier == 2 then UI.C.Sky else UI.C.Deep
			card.Visible = true
			hideSoon(4)
		elseif kind == "end" or kind == "out" or kind == "left" then
			current = nil
			card.Visible = false
		end
	end)
end

return QuizPanel
