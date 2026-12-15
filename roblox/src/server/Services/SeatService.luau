--!strict
-- Sitting: every sit spot (Kit.seat) in a placed building gets a "Sit" prompt. The seats never grab anyone who
-- walks into them (CanTouch is off), so sitting is always a choice; jump to get up. The prompt hides while the
-- seat is taken, and nobody can sit during a mini-game.
local SeatService = {}

SeatService.PromptDistance = 7

-- stand a player up (before a teleport: a seated character is welded to the seat)
function SeatService.standUp(player: Player)
	local c = player.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if not h then
		return
	end
	local seat = h.SeatPart
	if seat then
		local weld = seat:FindFirstChild("SeatWeld")
		if weld then
			weld:Destroy()
		end
		h.Sit = false
	end
end

local function sit(player: Player, seat: Seat)
	if player:GetAttribute("InMatch") or seat.Occupant ~= nil then
		return
	end
	local c = player.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if not h or h.Health <= 0 or h.SeatPart ~= nil then
		return
	end
	seat:Sit(h) -- (riding a pet ends by itself: PetService gets off when its rider sits down)
end

function SeatService.attach(model: Instance)
	for _, d in model:GetDescendants() do
		local label = d:GetAttribute("Sit")
		if not d:IsA("Seat") or type(label) ~= "string" or d:FindFirstChild("SitPrompt") then
			continue
		end
		local seat = d :: Seat
		local prompt = Instance.new("ProximityPrompt")
		prompt.Name = "SitPrompt"
		prompt.ActionText = "Sit"
		prompt.ObjectText = label
		prompt.KeyboardKeyCode = Enum.KeyCode.E
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = SeatService.PromptDistance
		prompt.RequiresLineOfSight = false
		prompt.Parent = seat
		prompt.Triggered:Connect(function(player: Player)
			sit(player, seat)
		end)
		seat:GetPropertyChangedSignal("Occupant"):Connect(function()
			prompt.Enabled = seat.Occupant == nil
		end)
	end
end

return SeatService
