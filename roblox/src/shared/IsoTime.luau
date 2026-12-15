--!strict
-- Reads the website's dates into unix seconds, without DateTime (so it also runs in the tests):
--   "2026-12-20T20:00:00+00:00", "2026-12-15T05:30:00.000Z"  a moment, with its UTC offset
--   "2027-03-02"                                              a date: midnight Mauritius time (UTC+4), the school's
--                                                             time zone (the website counts days in Mauritius dates)
local IsoTime = {}

IsoTime.SchoolOffset = 4 * 3600 -- Mauritius, UTC+4, no daylight saving

-- days since 1970-01-01 for a proleptic Gregorian date (Howard Hinnant's days_from_civil)
local function daysFromCivil(y: number, m: number, d: number): number
	if m <= 2 then
		y -= 1
	end
	local era = (if y >= 0 then y else y - 399) // 400
	local yoe = y - era * 400
	local mp = (m + 9) % 12
	local doy = (153 * mp + 2) // 5 + d - 1
	local doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
	return era * 146097 + doe - 719468
end

function IsoTime.parse(s: any): number?
	if type(s) ~= "string" then
		return nil
	end
	local y, mo, d = string.match(s, "^(%d%d%d%d)%-(%d%d)%-(%d%d)")
	if not y then
		return nil
	end
	local day = daysFromCivil(tonumber(y) :: number, tonumber(mo) :: number, tonumber(d) :: number) * 86400
	local rest = string.sub(s, 11)
	if rest == "" then
		return day - IsoTime.SchoolOffset
	end
	local h, mi, sec, tail = string.match(rest, "^[T ](%d%d):(%d%d):?(%d*)[%.%d]*(.*)$")
	if not h then
		return nil
	end
	local t = day + (tonumber(h) :: number) * 3600 + (tonumber(mi) :: number) * 60 + (tonumber(sec) or 0)
	if tail == "" or tail == "Z" or tail == "z" then
		return t
	end
	local sign, oh, om = string.match(tail :: string, "^([%+%-])(%d%d):?(%d%d)$")
	if not sign then
		return nil
	end
	local offset = (tonumber(oh) :: number) * 3600 + (tonumber(om) :: number) * 60
	return if sign == "+" then t - offset else t + offset
end

return IsoTime
