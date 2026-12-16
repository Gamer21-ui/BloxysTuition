--!strict
-- Moving decorations on the tycoon plots, on each player's own screen (nothing sent over the network): models
-- tagged "Spin" turn slowly (attribute Spin, degrees a second: the Giant Globe) and parts tagged "Blink" blink
-- (attribute Blink, seconds on / off: the antenna tip, the server racks' LEDs). TycoonService tags them. Only the
-- ones within NEAR studs of the camera move: far away nobody sees it.
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

local Decor = {}

local NEAR = 400

type Spinner = { base: CFrame, speed: number }
local spinners: { [Model]: Spinner } = {}

local function addSpin(m: Instance)
	if m:IsA("Model") and not spinners[m] then
		spinners[m] = { base = m:GetPivot(), speed = math.rad(tonumber(m:GetAttribute("Spin")) or 0) }
	end
end

function Decor.start()
	for _, m in CollectionService:GetTagged("Spin") do
		addSpin(m)
	end
	CollectionService:GetInstanceAddedSignal("Spin"):Connect(function(m)
		task.wait() -- let the whole model arrive
		addSpin(m)
	end)
	CollectionService:GetInstanceRemovedSignal("Spin"):Connect(function(m)
		spinners[m :: Model] = nil
	end)
	RunService.Heartbeat:Connect(function()
		local cam = workspace.CurrentCamera
		if not cam or next(spinners) == nil then
			return
		end
		local eye = cam.CFrame.Position
		local t = os.clock()
		for m, s in spinners do
			if not m.Parent then
				spinners[m] = nil
			elseif (s.base.Position - eye).Magnitude < NEAR then
				m:PivotTo(s.base * CFrame.Angles(0, t * s.speed, 0))
			end
		end
	end)
	-- blinking: checked 4 times a second, changed only when it flips
	task.spawn(function()
		while true do
			task.wait(0.25)
			local cam = workspace.CurrentCamera
			local eye = if cam then cam.CFrame.Position else Vector3.zero
			local tick = math.floor(workspace:GetServerTimeNow())
			for _, part in CollectionService:GetTagged("Blink") do
				if part:IsA("BasePart") and (part.Position - eye).Magnitude < NEAR then
					local every = tonumber(part:GetAttribute("Blink")) or 1
					local want = if (tick // every) % 2 == 0 then 0 else 0.7
					if part.Transparency ~= want then
						part.Transparency = want
					end
				end
			end
		end
	end)
end

return Decor
