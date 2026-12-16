--!strict
-- The owner's look on this screen: animates the shining gold names (UIGradient tag "OwnerShine", like the website's
-- fb-shine) and the rainbow edges (tag "OwnerSpin", like fb-spin), and puts a gold [OWNER] before the owner's chat
-- messages. Who the owner is comes only from the server (player attribute "Owner").
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")

local Config = require(ReplicatedStorage.Shared.Config)

local OwnerFx = {}

function OwnerFx.start()
	-- the tagged gradients are kept in two lists (updated as they come and go) instead of asking for them every frame,
	-- and nothing runs while there are none (the owner is not on this server)
	local function watch(tag: string): { UIGradient }
		local list: { UIGradient } = {}
		local function add(g: Instance)
			if g:IsA("UIGradient") and not table.find(list, g) then
				table.insert(list, g)
			end
		end
		for _, g in CollectionService:GetTagged(tag) do
			add(g)
		end
		CollectionService:GetInstanceAddedSignal(tag):Connect(add)
		CollectionService:GetInstanceRemovedSignal(tag):Connect(function(g)
			local i = table.find(list, g :: any)
			if i then
				table.remove(list, i)
			end
		end)
		return list
	end
	local shines = watch("OwnerShine")
	local spins = watch("OwnerSpin")
	RunService.RenderStepped:Connect(function()
		if #shines == 0 and #spins == 0 then
			return
		end
		local t = os.clock()
		local shine = Vector2.new((t / Config.Owner.ShineSeconds) % 1 * 2 - 1, 0)
		for _, g in shines do
			g.Offset = shine
		end
		local spin = (t / Config.Owner.SpinSeconds) % 1 * 360
		for _, g in spins do
			g.Rotation = spin
		end
	end)
	local hex = Config.Owner.TagColor:ToHex()
	TextChatService.OnIncomingMessage = function(message: TextChatMessage): TextChatMessageProperties?
		local source = message.TextSource
		local who = source and Players:GetPlayerByUserId(source.UserId)
		if who and who:GetAttribute("Owner") == true then
			local props = Instance.new("TextChatMessageProperties")
			props.PrefixText = string.format('<font color="#%s"><b>[%s]</b></font> %s', hex, Config.Owner.Tag, message.PrefixText)
			return props
		end
		return nil
	end
end

return OwnerFx
