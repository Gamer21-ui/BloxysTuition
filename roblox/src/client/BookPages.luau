--!strict
-- The Book of Knowledge and Comeback's turning page, on this player's screen only.
-- * Player within NEAR studs: pages flip slowly, showing study notes (or doodles when there are none).
-- * Touching the light: the server sends a message and notes; the book flips quickly through PageCount pages of
--   notes, then lands on a page with the message (the left page shows the book's title) and stays there a while.
-- How a flip looks right: the turning page carries the right-hand page's text on its front and the next left-hand
-- text on its back. While it turns, the right-hand page underneath already shows the next text. When it lands, the
-- left-hand page takes its back text and it jumps back to rest on the right, unseen, with the new right text.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Motivation = require(ReplicatedStorage.Shared.Motivation)
local ClientState = require(script.Parent.ClientState)

local BookPages = {}

local NEAR = 30
local REST_R, REST_L = math.rad(11), math.rad(169)
local SLOW, FAST, FINAL, PAUSE = 1.1, 0.28, 0.7, 1.3 -- seconds
local SHOW_FOR = 10 -- seconds the message stays open

type Parts = { model: Model, hinge: BasePart, flip: BasePart, front: TextLabel, back: TextLabel, left: TextLabel, right: TextLabel }

local parts: Parts? = nil
local angle = REST_R
local flipping = false
local flipT, flipDur = 0, SLOW
local mode = "rest" -- rest | fast | show
local queue: { string } = {}
local finalMessage: string? = nil
local showUntil = 0
local nextIdle = 0
local notes: { string } = {}

local function label(part: Instance?, gui: string): TextLabel?
	local g = part and part:FindFirstChild(gui)
	local t = g and g:FindFirstChild("Text")
	return if t and t:IsA("TextLabel") then t else nil
end

local function find(): Parts?
	local hub = workspace:FindFirstChild("Hub")
	local model = hub and hub:FindFirstChild("Book")
	if not model or not model:IsA("Model") then
		return nil
	end
	if parts and parts.model == model then
		return parts
	end
	local hinge, flip = model:FindFirstChild("Hinge"), model:FindFirstChild("FlipPage")
	local front, back = label(flip, "PageTop"), label(flip, "PageBottom")
	local left, right = label(model:FindFirstChild("LeftPage"), "PageTop"), label(model:FindFirstChild("RightPage"), "PageTop")
	if not (hinge and hinge:IsA("BasePart") and flip and flip:IsA("BasePart") and front and back and left and right) then
		return nil
	end
	parts = { model = model, hinge = hinge, flip = flip, front = front, back = back, left = left, right = right }
	angle, flipping = REST_R, false
	return parts
end

local function randomNote(): string
	local list = if #notes > 0 then notes else Motivation.Doodles
	return list[math.random(1, #list)]
end

local function startFlip(p: Parts, duration: number, backText: string, nextRight: string)
	p.back.Text = backText
	p.right.Text = nextRight
	flipping, flipT, flipDur = true, 0, duration
end

local function land(p: Parts)
	p.left.Text = p.back.Text
	p.front.Text = p.right.Text
	flipping, angle = false, REST_R
end

local function near(): boolean
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local book = parts and parts.model
	local centre = book and book:GetAttribute("Centre")
	if not (root and root:IsA("BasePart") and typeof(centre) == "Vector3") then
		return false
	end
	return (root.Position - centre).Magnitude <= NEAR
end

local function step(dt: number)
	local p = find()
	if not p then
		return
	end
	local now = os.clock()
	if flipping then
		flipT += dt
		local a = math.clamp(flipT / flipDur, 0, 1)
		angle = REST_R + (REST_L - REST_R) * (a * a * (3 - 2 * a))
		if a >= 1 then
			land(p)
		end
	elseif mode == "fast" then
		if #queue > 0 then
			startFlip(p, FAST, randomNote(), table.remove(queue, 1) :: string)
		else
			startFlip(p, FINAL, Motivation.Title, finalMessage or "")
			finalMessage = nil
			mode = "show"
			showUntil = now + FINAL + SHOW_FOR
		end
	elseif mode == "show" then
		if now >= showUntil then
			mode = "rest"
			nextIdle = now
		end
	elseif near() and now >= nextIdle then
		startFlip(p, SLOW, randomNote(), randomNote())
		nextIdle = now + SLOW + PAUSE
	end
	p.flip.CFrame = p.hinge.CFrame * CFrame.Angles(0, 0, angle) * CFrame.new(2.6, 0.03, 0)
end

function BookPages.start()
	ClientState.event("Book").OnClientEvent:Connect(function(message: any, list: any)
		if type(list) == "table" then
			local clean = {}
			for _, n in list do
				if type(n) == "string" and n ~= "" then
					table.insert(clean, string.sub(n, 1, Motivation.NoteMax))
				end
			end
			notes = clean
		end
		queue = {}
		for _ = 1, Motivation.PageCount do
			table.insert(queue, randomNote())
		end
		finalMessage = if type(message) == "string" then message else ""
		mode = "fast"
	end)
	RunService:BindToRenderStep("BookPages", 301, step)
end

return BookPages
