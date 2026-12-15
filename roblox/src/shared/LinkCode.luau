--!strict
-- Link codes from the website: 6 characters, shown on the student's profile, valid 10 minutes, used once.
-- Students may type them in lower case, with spaces or a dash; we tidy that up before sending.
local Config = require(script.Parent.Config)

local LinkCode = {}

function LinkCode.normalize(raw: string): string
	local s = string.upper(raw)
	s = string.gsub(s, "[%s%-_]", "")
	return s
end

-- Returns the tidy code, or nil and a message for the student.
function LinkCode.check(raw: string?): (string?, string?)
	if type(raw) ~= "string" then
		return nil, "Type the code from your profile"
	end
	if #raw > 32 then
		return nil, "That code is too long"
	end
	local code = LinkCode.normalize(raw)
	if #code ~= Config.Link.CodeLength then
		return nil, string.format("The code has %d characters", Config.Link.CodeLength)
	end
	for i = 1, #code do
		local ch = string.sub(code, i, i)
		if not string.find(Config.Link.CodeAlphabet, ch, 1, true) then
			-- the website never uses 0, O, 1, I or L, so a typo is caught here without using up a try
			return nil, "That isn't a valid code. Check it on your profile"
		end
	end
	return code, nil
end

return LinkCode
