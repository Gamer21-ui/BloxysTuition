--!strict
-- Phase 4: type the 6-character code from your profile to link this Roblox account.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local LinkCode = require(ReplicatedStorage.Shared.LinkCode)
local UI = require(script.Parent.Kit)
local ClientState = require(script.Parent.Parent.ClientState)

local LinkPanel = {}

local panel: Frame
local box: TextBox
local status: TextLabel
local linkedNote: TextLabel
local form: Frame

function LinkPanel.mount(gui: ScreenGui, close: () -> (), toast: (string, string?) -> ())
	local body
	panel, body = UI.panel(gui, "Link your account", UDim2.fromOffset(440, 330), close)
	UI.list(Enum.FillDirection.Vertical, 10).Parent = body
	linkedNote = UI.text({ Parent = body, LayoutOrder = 0, Text = "", TextColor3 = UI.C.Good, Font = UI.F.Bold, Visible = false, Size = UDim2.new(1, 0, 0, 40) })
	form = UI.new("Frame", { Parent = body, LayoutOrder = 1, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 230) }, { UI.list(Enum.FillDirection.Vertical, 10) })
	UI.text({
		Parent = form,
		LayoutOrder = 1,
		Text = "1. On the study site, open your Profile and press \"Get a link code\" in the Roblox game box.\n2. Type the 6-character code here. It works once and lasts 10 minutes.",
		Size = UDim2.new(1, 0, 0, 64),
	})
	box = UI.new("TextBox", {
		Parent = form,
		LayoutOrder = 2,
		PlaceholderText = "ABC234",
		Text = "",
		ClearTextOnFocus = false,
		Font = UI.F.Title,
		TextSize = 30,
		TextColor3 = UI.C.White,
		PlaceholderColor3 = UI.C.Steel,
		BackgroundColor3 = UI.C.Navy,
		Size = UDim2.new(1, 0, 0, 54),
	}, { UI.corner(10), UI.stroke(UI.C.Sky, 2) })
	box:GetPropertyChangedSignal("Text"):Connect(function()
		local tidy = string.sub(LinkCode.normalize(box.Text), 1, Config.Link.CodeLength)
		if tidy ~= box.Text then
			box.Text = tidy
		end
	end)
	status = UI.text({ Parent = form, LayoutOrder = 3, Text = "", TextColor3 = UI.C.Gold, Size = UDim2.new(1, 0, 0, 36) })
	local busy = false
	UI.button("Link", UI.C.Sky, function()
		if busy then
			return
		end
		local code, problem = LinkCode.check(box.Text)
		if not code then
			status.Text = problem or ""
			return
		end
		busy = true
		status.Text = "Checking..."
		local r = ClientState.invoke("Link", code)
		busy = false
		status.Text = r.message or ""
		if r.ok then
			toast(r.message or "Linked!", "good")
			box.Text = ""
			close()
		end
	end, { Parent = form, LayoutOrder = 4, Size = UDim2.new(1, 0, 0, 42) })
end

function LinkPanel.open()
	status.Text = ""
	UI.pop(panel)
end

function LinkPanel.close()
	panel.Visible = false
end

function LinkPanel.update(state: { [string]: any })
	local a = state.account or {}
	form.Visible = not a.linked
	linkedNote.Visible = a.linked == true
	linkedNote.Text = "Linked as " .. tostring(a.name or "you") .. ". Your coins and tokens come from your study account."
end

return LinkPanel
