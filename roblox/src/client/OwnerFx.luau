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
	RunService.RenderStepped:Connect(function()
		local t = os.clock()
		local shine = (t / Config.Owner.ShineSeconds) % 1
		for _, g in CollectionService:GetTagged("OwnerShine") do
			if g:IsA("UIGradient") then
				g.Offset = Vector2.new(shine * 2 - 1, 0)
			end
		end
		local spin = (t / Config.Owner.SpinSeconds) % 1 * 360
		for _, g in CollectionService:GetTagged("OwnerSpin") do
			if g:IsA("UIGradient") then
				g.Rotation = spin
			end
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
