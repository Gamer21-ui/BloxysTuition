--!strict
-- The client's copy of what the server last sent. Display only: the server decides everything.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)

local ClientState = {}

local folder = ReplicatedStorage:WaitForChild(Net.FolderName)
ClientState.data = {} :: { [string]: any }
ClientState.offset = 0 -- server clock minus our clock
local listeners: { ({ [string]: any }) -> () } = {}

function ClientState.serverNow(): number
	return os.time() + ClientState.offset
end

function ClientState.set(data: { [string]: any })
	ClientState.data = data
	if type(data.serverTime) == "number" then
		ClientState.offset = data.serverTime - os.time()
	end
	for _, fn in listeners do
		task.spawn(fn, data)
	end
end

function ClientState.onChange(fn: ({ [string]: any }) -> ())
	table.insert(listeners, fn)
end

function ClientState.invoke(name: string, ...: any): { [string]: any }
	local rf = folder:WaitForChild(name) :: RemoteFunction
	local ok, result = pcall(rf.InvokeServer, rf, ...)
	if ok and type(result) == "table" then
		return result
	end
	return { ok = false, message = "No answer from the server. Try again." }
end

function ClientState.event(name: string): RemoteEvent
	return folder:WaitForChild(name) :: RemoteEvent
end

return ClientState
