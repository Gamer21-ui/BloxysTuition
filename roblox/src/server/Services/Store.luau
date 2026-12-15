--!strict
-- Small DataStore wrapper: retries, and a memory fallback when DataStores aren't available
-- (an unpublished place, or Studio without "Enable Studio Access to API Services").
local DataStoreService = game:GetService("DataStoreService")

local Store = {}

local memory: { [string]: { [string]: any } } = {}
local warned = false

local function storeFor(name: string): DataStore?
	local ok, ds = pcall(function()
		return DataStoreService:GetDataStore(name)
	end)
	if ok then
		return ds
	end
	if not warned then
		warned = true
		warn("[Store] DataStores unavailable (" .. tostring(ds) .. "). Progress is kept only until the server closes.")
	end
	return nil
end

local function retry<T>(fn: () -> T): (boolean, T | string)
	local lastErr: any
	for attempt = 1, 3 do
		local ok, result = pcall(fn)
		if ok then
			return true, result
		end
		lastErr = result
		task.wait(attempt)
	end
	return false, tostring(lastErr)
end

-- Read a value. Returns ok, value (nil if never saved).
function Store.get(name: string, key: string): (boolean, any)
	local ds = storeFor(name)
	if not ds then
		memory[name] = memory[name] or {}
		return true, memory[name][key]
	end
	local ok, value = retry(function()
		return (ds :: DataStore):GetAsync(key)
	end)
	if not ok then
		warn("[Store] get " .. name .. "/" .. key .. " failed: " .. tostring(value))
		return false, nil
	end
	return true, value
end

-- Change a value with UpdateAsync. transform(old) returns the new value (or nil to leave it).
function Store.update(name: string, key: string, transform: (any) -> any): (boolean, any)
	local ds = storeFor(name)
	if not ds then
		memory[name] = memory[name] or {}
		local new = transform(memory[name][key])
		if new ~= nil then
			memory[name][key] = new
		end
		return true, new
	end
	local ok, value = retry(function()
		return (ds :: DataStore):UpdateAsync(key, function(old)
			return transform(old)
		end)
	end)
	if not ok then
		warn("[Store] update " .. name .. "/" .. key .. " failed: " .. tostring(value))
	end
	return ok, value
end

-- ---------------------------------------------------------------- ordered stores (leaderboards)

local orderedMemory: { [string]: { [string]: number } } = {}

local function orderedFor(name: string): OrderedDataStore?
	local ok, ds = pcall(function()
		return DataStoreService:GetOrderedDataStore(name)
	end)
	if ok then
		return ds
	end
	return nil
end

-- Set a whole-number score. Returns ok.
function Store.setScore(name: string, key: string, value: number): boolean
	local v = math.max(0, math.floor(value))
	local ds = orderedFor(name)
	if not ds then
		orderedMemory[name] = orderedMemory[name] or {}
		orderedMemory[name][key] = v
		return true
	end
	local ok, err = retry(function(): any
		return (ds :: OrderedDataStore):SetAsync(key, v)
	end)
	if not ok then
		warn("[Store] setScore " .. name .. "/" .. key .. " failed: " .. tostring(err))
	end
	return ok
end

function Store.removeScore(name: string, key: string)
	local ds = orderedFor(name)
	if not ds then
		if orderedMemory[name] then
			orderedMemory[name][key] = nil
		end
		return
	end
	retry(function(): any
		return (ds :: OrderedDataStore):RemoveAsync(key)
	end)
end

export type Score = { key: string, value: number }

-- The best n scores, highest first. Returns ok, list.
function Store.top(name: string, n: number): (boolean, { Score })
	local ds = orderedFor(name)
	if not ds then
		local list: { Score } = {}
		for k: string, v: number in orderedMemory[name] or {} do
			table.insert(list, { key = k, value = v })
		end
		table.sort(list, function(a: Score, b: Score): boolean
			return a.value > b.value
		end)
		while #list > n do
			table.remove(list)
		end
		return true, list
	end
	local ok, pages = retry(function()
		return (ds :: OrderedDataStore):GetSortedAsync(false, math.clamp(n, 1, 100))
	end)
	if not ok then
		warn("[Store] top " .. name .. " failed: " .. tostring(pages))
		return false, {}
	end
	local list: { Score } = {}
	for _, entry in (pages :: DataStorePages):GetCurrentPage() do
		table.insert(list, { key = tostring(entry.key), value = tonumber(entry.value) or 0 })
	end
	return true, list
end

return Store
