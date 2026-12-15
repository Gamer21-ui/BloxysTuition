-- Loads the pure modules in src/shared outside Roblox, faking `script.Parent.X` requires.
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local cache = {}
local function load(name: string)
	if cache[name] then
		return cache[name]
	end
	local source = fs.readFile("src/shared/" .. name .. ".luau")
	local parent = setmetatable({}, {
		__index = function(_, key)
			return { __module = key }
		end,
	})
	local fn = luau.load(source, {
		debugName = name,
		environment = {
			script = { Parent = parent, Name = name },
			Color3 = roblox.Color3,
			Enum = roblox.Enum,
			require = function(m)
				return load(m.__module)
			end,
		},
	})
	cache[name] = fn()
	return cache[name]
end

return load
