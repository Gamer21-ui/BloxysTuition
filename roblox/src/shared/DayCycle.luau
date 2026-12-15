--!strict
-- Day and night maths (pure, tested). The clock comes from the shared server time, so every player sees the same
-- time of day without the server sending anything.
local DayCycle = {}

-- time of day (0-24) at server time `t` (seconds) for a day of `cycleMinutes`; starts at 06:00 when t = 0
function DayCycle.clockAt(t: number, cycleMinutes: number): number
	local length = math.max(1, cycleMinutes) * 60
	return ((t % length) / length * 24 + 6) % 24
end

-- how dark it is: 0 in full day (07:00-17:00), 1 at night (19:00-05:00), smooth at dawn and dusk
function DayCycle.night(clock: number): number
	local function smooth(x: number): number
		x = math.clamp(x, 0, 1)
		return x * x * (3 - 2 * x)
	end
	if clock >= 7 and clock <= 17 then
		return 0
	elseif clock > 17 and clock < 19 then
		return smooth((clock - 17) / 2)
	elseif clock > 5 and clock < 7 then
		return 1 - smooth((clock - 5) / 2)
	end
	return 1
end

-- brightness factor for a light: `dayLevel` by day (0 = off), 1 at night
function DayCycle.level(night: number, dayLevel: number): number
	return dayLevel + (1 - dayLevel) * night
end

return DayCycle
