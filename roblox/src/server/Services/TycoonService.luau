--!strict
-- Phase 5: each player's school. Coins are spent through the website (Api.spend); the game keeps
-- which upgrades are built and the build timers in a DataStore.
--
-- Buying an upgrade uses the request id "ty-<userId>-<upgradeId>", so the website charges each
-- upgrade once ever: if the game crashes after paying but before saving, buying it again is free.
--
-- Phase 8: revision answers (SpeedupService, API "speedup") cut the running build's timer. The website keeps the
-- total cut per build (id = the purchase id); TycoonService.applyCut sets it, never more than half the timer.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Catalog = require(ReplicatedStorage.Shared.TycoonCatalog)
local Config = require(ReplicatedStorage.Shared.Config)
local Format = require(ReplicatedStorage.Shared.Format)
local Rules = require(ReplicatedStorage.Shared.TycoonRules)
local SoundKit = require(ReplicatedStorage.Shared.SoundKit)
local Theme = require(ReplicatedStorage.Shared.Theme)
local Api = require(script.Parent.Api)
local Boosts = require(script.Parent.Boosts)
local Profiles = require(script.Parent.Profiles)
local Remotes = require(script.Parent.Remotes)
local State = require(script.Parent.State)
local Store = require(script.Parent.Store)
local Plots = require(ServerScriptService.Server.World.Plots)
local Scaffold = require(ServerScriptService.Server.Builders.Scaffold)
local Campus = require(ServerScriptService.Server.Builders.Campus)
local PlaceService = require(script.Parent.PlaceService)
local SeatService = require(script.Parent.SeatService)

local BuildersFolder = ServerScriptService.Server.Builders.Tycoon

local STORE = "Tycoon_v1"

local TycoonService = {}

type Session = {
	state: Rules.State,
	loaded: boolean,
	dirty: boolean,
	signs: { [string]: TextLabel }, -- construction site countdown labels
	testOnly: boolean?, -- TEST MODE build-all was used: never save this session
}

local sessions: { [Player]: Session } = {}

local function key(player: Player): string
	return "u_" .. player.UserId
end

local function sanitize(raw: any): Rules.State
	local s = Rules.newState()
	if type(raw) ~= "table" then
		return s
	end
	if type(raw.built) == "table" then
		for id, t in raw.built do
			if Catalog.ById[id] and type(t) == "number" then
				s.built[id] = t
			end
		end
	end
	s.freeUsed = raw.freeUsed == true or nil
	if type(raw.building) == "table" then
		for _, b in raw.building do
			if type(b) == "table" and Catalog.ById[b.id] and not s.built[b.id]
				and type(b.startedAt) == "number" and type(b.finishAt) == "number"
				and type(b.duration) == "number" and type(b.cut) == "number" then
				table.insert(s.building, { id = b.id, startedAt = b.startedAt, finishAt = b.finishAt, duration = b.duration, cut = b.cut })
			end
		end
	end
	return s
end

local function student(player: Player): Rules.Student
	local b = Profiles.get(player).balance
	return { linked = b.linked, tier = b.tier, daysEnrolled = b.daysEnrolled, coins = b.coins, pricing = Rules.pricing(b.tier, b.track) }
end

-- ---------------------------------------------------------------- moving parts (globe spin, blinking lights)

local spinning: { [Model]: number } = {}
local blinking: { BasePart } = {}

local function collectMovers(model: Instance)
	for _, d in model:GetDescendants() do
		if d:IsA("Model") and type(d:GetAttribute("Spin")) == "number" then
			spinning[d] = d:GetAttribute("Spin") :: number
		elseif d:IsA("BasePart") and d:GetAttribute("Blink") then
			table.insert(blinking, d)
		end
	end
end

local function animate(dt: number)
	for model, speed in spinning do
		if model.Parent then
			model:PivotTo(model:GetPivot() * CFrame.Angles(0, math.rad(speed * dt), 0))
		else
			spinning[model] = nil
		end
	end
end

local function blink(tick: number)
	local keep = {}
	for _, part in blinking do
		if part.Parent then
			local every = part:GetAttribute("Blink") :: number
			part.Transparency = if (tick // every) % 2 == 0 then 0 else 0.7
			table.insert(keep, part)
		end
	end
	blinking = keep
end

-- ---------------------------------------------------------------- models on the plot

local function originFor(plot: Plots.Plot, u: Catalog.Upgrade): CFrame
	return Campus.origin(plot.origin, u)
end

local function placeBuilt(player: Player, id: string)
	local plot = Plots.of(player)
	local u = Catalog.ById[id]
	if not plot or not u or plot.built:FindFirstChild(id) then
		return
	end
	local module = BuildersFolder:FindFirstChild(u.builder)
	if not module then
		warn("[Tycoon] no builder module " .. u.builder)
		return
	end
	local ok, model = pcall(Campus.build, module :: ModuleScript, plot.origin, u)
	if not ok or typeof(model) ~= "Instance" then
		warn("[Tycoon] builder " .. u.builder .. " failed: " .. tostring(model))
		return
	end
	model.Name = id
	model.Parent = plot.built
	collectMovers(model)
	PlaceService.attach(model, player)
	SeatService.attach(model)
end

local function placeSite(player: Player, b: Rules.Building)
	local plot = Plots.of(player)
	local u = Catalog.ById[b.id]
	local sess = sessions[player]
	if not plot or not u or not sess or plot.sites:FindFirstChild(b.id) then
		return
	end
	local f = Catalog.BuildScale
	local site = Scaffold(originFor(plot, u), u.size.w * f, u.size.d * f, u.size.h * f)
	site.Name = b.id
	site.Parent = plot.sites
	local sign = site:FindFirstChild("Sign") :: BasePart?
	-- the construction sound, looping quietly at the site until it is finished (it goes with the site)
	local middle = Instance.new("Attachment")
	middle.Name = "BuildingSound"
	middle.Parent = workspace.Terrain
	middle.WorldPosition = originFor(plot, u).Position + Vector3.new(0, 4, 0)
	site.Destroying:Once(function()
		middle:Destroy()
	end)
	SoundKit.loop("Building", middle)
	if sign then
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 50
		gui.LightInfluence = 0
		gui.Parent = sign
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Size = UDim2.fromScale(1, 1)
		label.Font = Theme.Font.Bold
		label.TextScaled = true
		label.TextColor3 = Theme.Color.Gold
		label.Text = u.name
		label.Parent = gui
		sess.signs[b.id] = label
	end
end

local function removeSite(player: Player, id: string)
	local plot = Plots.of(player)
	if plot then
		local site = plot.sites:FindFirstChild(id)
		if site then
			site:Destroy()
		end
	end
	local sess = sessions[player]
	if sess then
		sess.signs[id] = nil
	end
end

local function renderAll(player: Player)
	local sess = sessions[player]
	if not sess then
		return
	end
	for id in sess.state.built do
		placeBuilt(player, id)
	end
	for _, b in sess.state.building do
		placeSite(player, b)
	end
end

-- ---------------------------------------------------------------- saving

local function save(player: Player)
	local sess = sessions[player]
	if not sess or not sess.loaded or not sess.dirty or sess.testOnly then
		return
	end
	sess.dirty = false
	local mine = sess.state
	local ok = Store.update(STORE, key(player), function(old)
		local merged = Rules.merge(sanitize(old), mine)
		return { v = 1, built = merged.built, building = merged.building, freeUsed = merged.freeUsed }
	end)
	if not ok then
		sess.dirty = true -- try again on the next autosave
	end
end

-- ---------------------------------------------------------------- building

local function startBuild(player: Player, upgradeId: string): (boolean, string)
	local sess = sessions[player]
	if not sess or not sess.loaded then
		return false, "Your school is still loading."
	end
	if type(upgradeId) ~= "string" or not Catalog.ById[upgradeId] then
		return false, "Unknown upgrade."
	end
	-- fresh numbers from the website before deciding anything
	Profiles.refresh(player, 2)
	local who = student(player)
	local ok, why = Rules.canBuild(sess.state, upgradeId, who)
	if not ok then
		return false, why or "You can't build that yet."
	end
	-- the free first build: decided here on the server, nothing is sent to the website
	local free = Rules.firstFree(sess.state)
	if free then
		sess.state.freeUsed = true
	else
		local price = Rules.cost(upgradeId, who.pricing)
		local requestId = "ty-" .. player.UserId .. "-" .. upgradeId
		local r, balance = Api.spend(player.UserId, "coins", price, "tycoon:" .. upgradeId, requestId)
		if not r.ok then
			return false, r.error or "The website said no."
		end
		if balance then
			Profiles.setBalance(player, balance)
		end
	end
	-- the state may have changed while we waited for the website
	if sess.state.built[upgradeId] or Rules.isBuilding(sess.state, upgradeId) then
		return true, "Already on its way."
	end
	local now = os.time()
	local duration = Rules.buildSeconds(upgradeId, who.pricing)
	local b: Rules.Building = { id = upgradeId, startedAt = now, finishAt = now + duration, duration = duration, cut = 0 }
	table.insert(sess.state.building, b)
	Remotes.fire(player, "Sfx", "Buy")
	sess.dirty = true
	placeSite(player, b)
	task.spawn(save, player)
	State.push(player)
	return true, string.format("%s%s: ready in %s. Answer revision questions to finish it sooner.",
		if free then "Your first build is free! Building " else "Building ", Catalog.ById[upgradeId].name, Format.duration(duration))
end

-- listeners for the number of finished stages (boosts, awards)
local stageListeners: { (Player, number) -> () } = {}
local lastStages: { [Player]: number } = {}
local function stagesChanged(player: Player, stages: number)
	lastStages[player] = stages
	Boosts.setStages(player, stages)
	for _, fn in stageListeners do
		task.spawn(fn, player, stages)
	end
end

function TycoonService.onStages(fn: (Player, number) -> ())
	table.insert(stageListeners, fn)
end

-- finished stages, or nil while the school is still loading
function TycoonService.stagesOf(player: Player): number?
	return lastStages[player]
end

local function finishBuilds(player: Player, now: number)
	local sess = sessions[player]
	if not sess or not sess.loaded then
		return
	end
	local done = Rules.finished(sess.state, now)
	if #done == 0 then
		return
	end
	for _, b in done do
		sess.state.built[b.id] = b.finishAt
		local keep = {}
		for _, other in sess.state.building do
			if other.id ~= b.id then
				table.insert(keep, other)
			end
		end
		sess.state.building = keep
		removeSite(player, b.id)
		placeBuilt(player, b.id)
		Remotes.toast(player, Catalog.ById[b.id].name .. " is finished!", "good")
		-- the "done" sound where it stands (everyone near hears it), and for the owner wherever they are
		local plot = Plots.of(player)
		local u = Catalog.ById[b.id]
		if plot and u then
			local at = originFor(plot, u).Position + Vector3.new(0, 4, 0)
			SoundKit.effectAt("BuildDone", at)
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
			if not root or (root.Position - at).Magnitude > (Config.Sounds.Effects.BuildDone.range or 90) * 0.6 then
				Remotes.fire(player, "Sfx", "BuildDone")
			end
		end
	end
	sess.dirty = true
	task.spawn(save, player)
	stagesChanged(player, Rules.stagesComplete(sess.state))
	State.push(player)
end

-- the build running now, its website id ("ty-<userId>-<upgradeId>") and full time, or nil
function TycoonService.runningBuild(player: Player): (Rules.Building?, string?)
	local sess = sessions[player]
	local b = sess and sess.loaded and sess.state.building[1] or nil
	if not b then
		return nil, nil
	end
	return b, "ty-" .. player.UserId .. "-" .. b.id
end

-- Phase 8: the website's TOTAL cut for this build (seconds). Returns the seconds newly taken off.
function TycoonService.applyCut(player: Player, upgradeId: string, totalCut: number): number
	local sess = sessions[player]
	if not sess or not sess.loaded or type(totalCut) ~= "number" then
		return 0
	end
	for _, b in sess.state.building do
		if b.id == upgradeId then
			local applied = Rules.setCut(b, totalCut, os.time())
			if applied > 0 then
				sess.dirty = true
				task.spawn(save, player)
				State.push(player)
				finishBuilds(player, os.time())
			end
			return applied
		end
	end
	return 0
end

-- on join: the cut may have grown on another server
local function syncCut(player: Player)
	local b, buildId = TycoonService.runningBuild(player)
	if b and buildId and Profiles.get(player).balance.linked then
		local r, total = Api.speedup(player.UserId, buildId, b.duration, {})
		if r.ok and total then
			TycoonService.applyCut(player, b.id, total)
		end
	end
end

-- ---------------------------------------------------------------- players

local function onJoin(player: Player)
	local sess: Session = { state = Rules.newState(), loaded = false, dirty = false, signs = {} }
	sessions[player] = sess
	local plot = Plots.claim(player)
	if not plot then
		Remotes.toast(player, "All plots are taken on this server. You can still play mini-games.", "warn")
	end
	local ok, raw = Store.get(STORE, key(player))
	if sessions[player] ~= sess then
		return -- left while loading
	end
	if not ok then
		Remotes.toast(player, "Couldn't load your school. Rejoin to try again.", "bad")
		return
	end
	sess.state = sanitize(raw)
	sess.loaded = true
	renderAll(player)
	finishBuilds(player, os.time())
	stagesChanged(player, Rules.stagesComplete(sess.state))
	State.push(player)
	task.delay(5, syncCut, player) -- after the profile has loaded
end

local function onLeave(player: Player)
	lastStages[player] = nil
	save(player)
	Plots.release(player)
	sessions[player] = nil
end

function TycoonService.start()
	State.provide("tycoon", function(player)
		local sess = sessions[player]
		local plot = Plots.of(player)
		if not sess then
			return nil
		end
		return {
			loaded = sess.loaded,
			hasPlot = plot ~= nil,
			built = sess.state.built,
			building = sess.state.building,
			freeUsed = sess.state.freeUsed == true,
		}
	end)

	Remotes.handle("Build", 12, function(player, upgradeId: any)
		local result: { [string]: any } = { ok = false, message = "Already building..." }
		Profiles.withLock(player, "build", function()
			local ok, message = startBuild(player, upgradeId)
			result = { ok = ok, message = message }
		end)
		return result
	end)

	-- TEST MODE ONLY: finish every stage at once to see the whole school. Refused unless the game is using the
	-- fake website (Studio with no API key), and the result is never saved.
	Remotes.handle("TestBuildAll", 4, function(player)
		local sess = sessions[player]
		if not Api.isMock() then
			return { ok = false, message = "Only in test mode." }
		end
		if not sess or not sess.loaded then
			return { ok = false, message = "Your school is still loading." }
		end
		sess.testOnly = true
		local now = os.time()
		for _, b in sess.state.building do
			removeSite(player, b.id)
		end
		sess.state.building = {}
		for id in Catalog.ById do
			if not sess.state.built[id] then
				sess.state.built[id] = now
				placeBuilt(player, id)
			end
		end
		stagesChanged(player, Rules.stagesComplete(sess.state))
		State.push(player)
		return { ok = true, message = "Test mode: whole school built (not saved)." }
	end)

	Remotes.handle("GoToPlot", 10, function(player)
		if player:GetAttribute("InMatch") then
			return { ok = false, message = "Finish your match first." }
		end
		local plot = Plots.of(player)
		local character = player.Character
		if plot and character then
			SeatService.standUp(player)
			character:PivotTo(Plots.entrance(plot))
			return { ok = true }
		end
		return { ok = false, message = "You don't have a plot on this server." }
	end)

	game:GetService("Players").PlayerAdded:Connect(onJoin)
	game:GetService("Players").PlayerRemoving:Connect(onLeave)
	for _, p in game:GetService("Players"):GetPlayers() do
		task.spawn(onJoin, p)
	end

	-- timers: finish builds and update the countdown signs once a second
	task.spawn(function()
		while true do
			task.wait(1)
			local now = os.time()
			blink(now)
			for player, sess in sessions do
				finishBuilds(player, now)
				for _, b in sess.state.building do
					local label = sess.signs[b.id]
					if label then
						label.Text = Catalog.ById[b.id].name .. "\n" .. Format.duration(b.finishAt - now)
					end
				end
			end
		end
	end)

	-- autosave
	task.spawn(function()
		while true do
			task.wait(60)
			for player in sessions do
				task.spawn(save, player)
			end
		end
	end)

	game:BindToClose(function()
		local waiting = 0
		for player in sessions do
			waiting += 1
			task.spawn(function()
				save(player)
				waiting -= 1
			end)
		end
		local t = os.clock()
		while waiting > 0 and os.clock() - t < 25 do
			task.wait(0.2)
		end
	end)

	RunService.Heartbeat:Connect(animate)
end

return TycoonService
