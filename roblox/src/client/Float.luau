--!strict
-- Gentle motion for floating hub models, on the client only (smooth, and nothing to send over the network).
-- A model opts in with attributes set by the server: Float (bob height in studs), Spin (degrees a second, optional),
-- Phase (offset in seconds, optional) and Centre (Vector3 it floats around).
local RunService = game:GetService("RunService")

local Float = {}

type Item = { model: Model, centre: Vector3, rel: CFrame, amp: number, spin: number, phase: number }

function Float.start()
	task.spawn(function()
		local hub = workspace:WaitForChild("Hub", 60)
		if not hub then
			return
		end
		local items: { Item } = {}
		local function add(m: Instance)
			if not m:IsA("Model") or not m:GetAttribute("Float") then
				return
			end
			local centre = m:GetAttribute("Centre")
			if typeof(centre) ~= "Vector3" then
				return
			end
			for _, it in items do
				if it.model == m then
					return
				end
			end
			table.insert(items, {
				model = m,
				centre = centre,
				rel = CFrame.new(centre):Inverse() * m:GetPivot(),
				amp = tonumber(m:GetAttribute("Float")) or 0.5,
				spin = math.rad(tonumber(m:GetAttribute("Spin")) or 0),
				phase = tonumber(m:GetAttribute("Phase")) or 0,
			})
		end
		for _, c in hub:GetChildren() do
			add(c)
		end
		hub.ChildAdded:Connect(function(c)
			task.wait() -- let the whole (atomic) model arrive
			add(c)
		end)
		-- runs just before client/BookPages.luau (priority 301), which places the turning page on the moved book
		RunService:BindToRenderStep("HubFloat", 300, function()
			local t = os.clock()
			for i = #items, 1, -1 do
				local it = items[i]
				if not it.model.Parent then
					table.remove(items, i) -- streamed out; added again when it comes back
				else
					local y = math.sin((t + it.phase) * 1.4) * it.amp
					it.model:PivotTo(CFrame.new(it.centre + Vector3.new(0, y, 0)) * CFrame.Angles(0, t * it.spin, 0) * it.rel)
				end
			end
		end)
	end)
end

return Float
