--!strict
-- Moving about: sprinting and riding your pet.
--   Sprint: hold Shift (or L3 on a gamepad); on touch screens the Sprint button switches it on and off.
--   Ride: press R (or Y on a gamepad, or the Ride button): the server puts you on your pet (the Riding attribute).
-- Speeds (Config.moveSpeed): walk 16, sprint 28, ride 30, ride + sprint 38. Both are off during mini-games
-- (the InMatch attribute), so matches stay fair.
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local ClientState = require(script.Parent.ClientState)

local Sprint = {}

local player = Players.LocalPlayer
local wanted = false
local sitTrack: AnimationTrack? = nil
local toast: (string, string?) -> () = function() end

local NORMAL = {
	[Config.moveSpeed(false, false)] = true,
	[Config.moveSpeed(false, true)] = true,
	[Config.moveSpeed(true, false)] = true,
	[Config.moveSpeed(true, true)] = true,
}

local function humanoid(): Humanoid?
	local c = player.Character
	return c and c:FindFirstChildOfClass("Humanoid")
end

local function riding(): boolean
	return player:GetAttribute("Riding") ~= nil and player:GetAttribute("InMatch") ~= true
end

local function apply()
	local h = humanoid()
	if not h then
		return
	end
	local sprinting = Config.Sprint.Enabled and wanted and player:GetAttribute("InMatch") ~= true
	-- only switch between the normal speeds: never undo a freeze or a speed a game has set
	if NORMAL[h.WalkSpeed] then
		h.WalkSpeed = Config.moveSpeed(riding(), sprinting)
	end
end

-- the sitting pose while riding (the character's own sit animation, from its Animate script)
local function pose()
	local h = humanoid()
	local want = riding()
	if sitTrack and (not want or not h) then
		sitTrack:Stop(0.2)
		sitTrack = nil
	end
	if want and h and not sitTrack then
		local animator = h:FindFirstChildOfClass("Animator")
		local animate = player.Character and player.Character:FindFirstChild("Animate")
		local sit = animate and animate:FindFirstChild("sit")
		local anim = sit and sit:FindFirstChildOfClass("Animation")
		if animator and anim then
			local track = animator:LoadAnimation(anim)
			track.Priority = Enum.AnimationPriority.Action
			track.Looped = true
			track:Play(0.2)
			sitTrack = track
		end
	end
end

local function ride()
	if player:GetAttribute("InMatch") then
		toast("No riding in mini-games.", "warn")
		return
	end
	local r = ClientState.invoke("Ride")
	if r.message then
		toast(tostring(r.message), if r.ok then "good" else "warn")
	end
end

function Sprint.start(showToast: ((string, string?) -> ())?)
	if showToast then
		toast = showToast
	end
	if Config.Sprint.Enabled then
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
	end
	if Config.Ride.Enabled then
		ContextActionService:BindAction("Ride", function(_, state)
			if state == Enum.UserInputState.Begin then
				ride()
			end
			return Enum.ContextActionResult.Sink
		end, true, Enum.KeyCode.R, Enum.KeyCode.ButtonY)
		ContextActionService:SetTitle("Ride", "Ride")
		ContextActionService:SetPosition("Ride", UDim2.new(1, -240, 1, -150))
	end
	player:GetAttributeChangedSignal("InMatch"):Connect(function()
		if player:GetAttribute("InMatch") then
			wanted = false
		end
		apply()
		pose()
	end)
	player:GetAttributeChangedSignal("Riding"):Connect(function()
		apply()
		pose()
	end)
	player.CharacterAdded:Connect(function()
		wanted = false
		sitTrack = nil
	end)
end

-- the Pets menu's Ride button
Sprint.ride = ride

return Sprint
