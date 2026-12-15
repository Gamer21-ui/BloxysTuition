--!strict
-- Sprinting: hold Shift (or L3 on a gamepad); on touch screens the Sprint button switches it on and off.
-- Off during mini-games (the InMatch attribute), so matches stay fair. Speeds are in Config.Sprint.
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local Sprint = {}

local player = Players.LocalPlayer
local wanted = false

local function humanoid(): Humanoid?
	local c = player.Character
	return c and c:FindFirstChildOfClass("Humanoid")
end

local function apply()
	local h = humanoid()
	if not h then
		return
	end
	local S = Config.Sprint
	local allowed = wanted and player:GetAttribute("InMatch") ~= true
	-- only switch between the two normal speeds: never undo a freeze or a speed a game has set
	if allowed and h.WalkSpeed == S.WalkSpeed then
		h.WalkSpeed = S.SprintSpeed
	elseif not allowed and h.WalkSpeed == S.SprintSpeed then
		h.WalkSpeed = S.WalkSpeed
	end
end

function Sprint.start()
	if not Config.Sprint.Enabled then
		return
	end
	ContextActionService:BindAction("Sprint", function(_, state, input)
		if input.UserInputType == Enum.UserInputType.Touch then
			if state == Enum.UserInputState.Begin then
				wanted = not wanted -- touch: a switch
			end
		elseif state == Enum.UserInputState.Begin then
			wanted = true
		elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
			wanted = false
		end
		apply()
		return Enum.ContextActionResult.Pass
	end, true, Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift, Enum.KeyCode.ButtonL3)
	ContextActionService:SetTitle("Sprint", "Sprint")
	ContextActionService:SetPosition("Sprint", UDim2.new(1, -170, 1, -150))
	player:GetAttributeChangedSignal("InMatch"):Connect(function()
		if player:GetAttribute("InMatch") then
			wanted = false
		end
		apply()
	end)
	player.CharacterAdded:Connect(function()
		wanted = false
	end)
end

return Sprint
