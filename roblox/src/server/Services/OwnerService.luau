--!strict
-- The owner's look (FunnyBlox, the tutor), decided here on the server only: the player attribute "Owner", the
-- owner crown on the head (Builders/Owner/Crown) and the owner name tag over it (a shining gold name and a gold
-- "OWNER" pill with a rainbow edge, like the website). Roblox's own name over the owner's head is hidden so the gold
-- one replaces it. The client animates the shine and the rainbow (tags "OwnerShine" / "OwnerSpin", client/OwnerFx).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Owner = require(ReplicatedStorage.Shared.Owner)
local Profiles = require(script.Parent.Profiles)
local Crown = require(script.Parent.Parent.Builders.Owner.Crown)

local OwnerService = {}

local function isOwner(player: Player): boolean
	local b = Profiles.get(player).balance
	local role = if b.linked then b.role else nil
	return Owner.check(player.UserId, role, game.CreatorId, game.CreatorType == Enum.CreatorType.User)
end

local function wearCrown(head: BasePart)
	local old = head:FindFirstChild("OwnerCrown")
	if old then
		old:Destroy()
	end
	local m = Crown(head.CFrame * CFrame.new(0, head.Size.Y / 2 - 0.05, 0), math.max(head.Size.X, head.Size.Z) * 0.95)
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = false
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.Massless = true
			local w = Instance.new("WeldConstraint")
			w.Part0 = head
			w.Part1 = d
			w.Parent = d
		end
	end
	m.Parent = head
end

local function nameTag(player: Player, head: BasePart)
	local old = head:FindFirstChild("OwnerTag")
	if old then
		old:Destroy()
	end
	local bb = Instance.new("BillboardGui")
	bb.Name = "OwnerTag"
	bb.Size = UDim2.fromOffset(220, 52)
	bb.StudsOffset = Vector3.new(0, 4.1, 0) -- over the crown and the title
	bb.MaxDistance = 120
	local name = Instance.new("TextLabel")
	name.BackgroundTransparency = 1
	name.Size = UDim2.new(1, 0, 0, 28)
	name.Text = player.DisplayName
	name.TextScaled = true
	name.Font = Enum.Font.GothamBlack
	name.TextColor3 = Color3.new(1, 1, 1)
	name.TextStrokeTransparency = 0.5
	name.TextStrokeColor3 = Color3.fromRGB(66, 32, 6)
	name.Parent = bb
	local shine = Instance.new("UIGradient")
	shine.Color = Owner.nameGradient()
	shine:AddTag("OwnerShine")
	shine.Parent = name
	local pill = Instance.new("TextLabel")
	pill.AnchorPoint = Vector2.new(0.5, 0)
	pill.Position = UDim2.new(0.5, 0, 0, 30)
	pill.Size = UDim2.fromOffset(84, 20)
	pill.BackgroundColor3 = Config.Owner.TagColor
	pill.Text = Config.Owner.Tag
	pill.TextColor3 = Config.Owner.TagText
	pill.Font = Enum.Font.GothamBlack
	pill.TextSize = 13
	pill.Parent = bb
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = pill
	local edge = Instance.new("UIStroke")
	edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	edge.Thickness = 2
	edge.Color = Color3.new(1, 1, 1)
	edge.Parent = pill
	local spin = Instance.new("UIGradient")
	spin.Color = Owner.rainbow()
	spin:AddTag("OwnerSpin")
	spin.Parent = edge
	bb.Parent = head
end

local function apply(player: Player)
	local owner = isOwner(player)
	if player:GetAttribute("Owner") ~= owner then
		player:SetAttribute("Owner", owner)
	end
	local c = player.Character
	local head = c and c:FindFirstChild("Head") :: BasePart?
	local hum = c and c:FindFirstChildOfClass("Humanoid")
	if not head or not hum then
		return
	end
	if owner then
		hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		if not head:FindFirstChild("OwnerCrown") then
			wearCrown(head)
		end
		if not head:FindFirstChild("OwnerTag") then
			nameTag(player, head)
		end
	else
		for _, n in { "OwnerCrown", "OwnerTag" } do
			local x = head:FindFirstChild(n)
			if x then
				x:Destroy()
			end
		end
	end
end

function OwnerService.start()
	local function join(player: Player)
		player.CharacterAppearanceLoaded:Connect(function()
			apply(player)
		end)
		apply(player)
	end
	Players.PlayerAdded:Connect(join)
	for _, p in Players:GetPlayers() do
		task.spawn(join, p)
	end
	Profiles.onChanged(apply) -- linking the tutor account turns it on
end

return OwnerService
