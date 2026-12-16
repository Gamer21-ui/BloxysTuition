--!strict
-- Pets follow their owners on each player's own screen (the server only places them, PetService): every pet in
-- workspace.Pets with an Owner attribute (UserId) floats beside its owner, the same way the server used to move it,
-- but smoothly and with nothing sent over the network. A ridden pet is welded to its rider instead (its parts are
-- not anchored then), so it's left alone. Each pet's last place is kept here, so the server's occasional nudge
-- (when a pet is far from its owner) never makes it jump.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local PetFollow = {}

local placed: { [Model]: CFrame } = {}

local function step(dt: number)
	local folder = workspace:FindFirstChild("Pets")
	if not folder then
		return
	end
	local t = os.clock()
	local alpha = math.clamp(dt * 8, 0, 1)
	local seen: { [Model]: boolean } = {}
	for _, m in folder:GetChildren() do
		if not m:IsA("Model") then
			continue
		end
		local primary = m.PrimaryPart
		local owner = Players:GetPlayerByUserId(tonumber(m:GetAttribute("Owner")) or 0)
		local root = owner and owner.Character and owner.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not primary or not primary.Anchored or not root then
			placed[m] = nil -- ridden (welded), or no owner in sight: leave it where it is
			continue
		end
		seen[m] = true
		local hover = if m:GetAttribute("Hover") then 2.5 else 0
		local base = root.CFrame * CFrame.new(3, -2.6 + hover + math.sin(t * 3) * 0.25, 3)
		local look = root.CFrame.LookVector
		local goal = CFrame.lookAt(base.Position, base.Position + Vector3.new(look.X, 0, look.Z))
		local from = placed[m] or m:GetPivot()
		if (from.Position - goal.Position).Magnitude > 60 then
			from = goal -- a teleport: there at once
		end
		local now = from:Lerp(goal, alpha)
		placed[m] = now
		m:PivotTo(now)
	end
	for m in placed do
		if not seen[m] then
			placed[m] = nil
		end
	end
end

function PetFollow.start()
	RunService:BindToRenderStep("PetFollow", Enum.RenderPriority.Character.Value + 1, step)
end

return PetFollow
