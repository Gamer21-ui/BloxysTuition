--!strict
-- Playing the sounds in Config.Sounds, on the server or a client, plus the small rules behind them (tested).
-- Two SoundGroups in SoundService carry every sound: "Music" and "Effects". The server makes them; each player's
-- client sets their volume on its own copy (a client-side change is heard only by that player), so the volumes in
-- the Theme menu also apply to sounds the server plays, like a hit.
local Config = require(script.Parent.Config)

local SoundKit = {}

export type Entry = Config.SoundEntry

-- ---------------------------------------------------------------- rules (no Roblox services: run in the tests)

-- which music to play: "MiniGame" in a match, otherwise "Day" or "Night" by the day cycle (night 0..1)
function SoundKit.musicFor(night: number, inMatch: boolean): string
	if inMatch then
		return "MiniGame"
	end
	return if night >= Config.Sounds.NightFrom then "Night" else "Day"
end

-- the click for a theme choice: its own (ClickByTheme) if one is set, else the one calm Click.
-- siteKey: the website theme (bloxy, gamer, retro) when the choice is "site".
function SoundKit.clickFor(choice: string?, siteKey: string?): Entry
	local key = if choice == nil or choice == "site" then siteKey else choice
	local own = key and Config.Sounds.ClickByTheme[key]
	return if own and SoundKit.audible(own) then own else Config.Sounds.Click
end

-- a hit's sound: share = damage / the biggest hit possible (0..1). Kept subtle: a big hit is only a little lower
-- (speed 1.0 .. 0.9) and louder (60% .. 100% of the entry's volume) than a small one.
function SoundKit.hitTone(share: number): (number, number)
	local s = math.clamp(share, 0, 1)
	return 1 - 0.1 * s, 0.6 + 0.4 * s
end

-- what a change in the balance sounds like: { "Coins" } / { "Tokens" } / both / none (spending makes no sound
-- here: a purchase plays "Buy" itself)
function SoundKit.moneySounds(before: { coins: number?, tokens: number? }?, after: { coins: number?, tokens: number? }): { string }
	local out = {}
	if not before then
		return out -- the first balance after joining isn't a gain
	end
	if (after.coins or 0) > (before.coins or 0) then
		table.insert(out, "Coins")
	end
	if (after.tokens or 0) > (before.tokens or 0) then
		table.insert(out, "Tokens")
	end
	return out
end

-- the sound a match event makes on this player's screen (client/Audio), or nil. kind / data as the "Match"
-- remote sends them: a question's result, being out, the match's end (only with other players), or a named
-- effect the game asks for ("sfx": Countdown, Go, Orb, GateOpen...).
function SoundKit.matchSound(kind: string, data: any): string?
	if kind == "quiz" and type(data) == "table" and data.again == true then
		return "MistakeBack" -- a question they got wrong before is back
	elseif kind == "quizResult" and type(data) == "table" then
		return if data.right == true then "Correct" else "Wrong"
	elseif kind == "out" then
		return "Knockout"
	elseif kind == "end" and type(data) == "table" and (tonumber(data.players) or 0) > 1 then
		return if data.place == 1 then "Victory" else "Defeat"
	elseif kind == "sfx" and type(data) == "table" and type(data.name) == "string" and Config.Sounds.Effects[data.name] then
		return data.name
	end
	return nil
end

-- Duel Arena: who won or lost a round. strikes = MiniGameRules.duelStrikes (from / to = userIds). A player who struck and
-- wasn't struck won it; struck without striking back lost it; both or neither: no sound.
function SoundKit.duelRound(strikes: { { from: number, to: number, power: number } }, a: number, b: number): { [number]: string }
	local struck, hitBy = {}, {}
	for _, s in strikes do
		struck[s.from] = true
		hitBy[s.to] = true
	end
	local out: { [number]: string } = {}
	for _, id in { a, b } do
		if struck[id] and not hitBy[id] then
			out[id] = "RoundWin"
		elseif hitBy[id] and not struck[id] then
			out[id] = "RoundLose"
		end
	end
	return out
end

-- does this entry make a sound at all?
function SoundKit.audible(e: Entry?): boolean
	return e ~= nil and type(e.id) == "string" and e.id ~= "" and (e.volume or 0) > 0
end

-- ---------------------------------------------------------------- playing (Roblox only)

local groupsCache: { [string]: SoundGroup } = {}

-- the "Music" or "Effects" group (made on the server at start; a client waits a moment for it)
function SoundKit.group(name: "Music" | "Effects"): SoundGroup
	local cached = groupsCache[name]
	if cached and cached.Parent then
		return cached
	end
	local SoundService = game:GetService("SoundService")
	local RunService = game:GetService("RunService")
	local g = SoundService:FindFirstChild(name)
	if not g and RunService:IsClient() then
		g = SoundService:WaitForChild(name, 5)
	end
	if not (g and g:IsA("SoundGroup")) then
		local made = Instance.new("SoundGroup")
		made.Name = name
		made.Volume = if name == "Music" then Config.Sounds.DefaultVolume.Music else Config.Sounds.DefaultVolume.Effects
		made.Parent = SoundService
		g = made
	end
	groupsCache[name] = g :: SoundGroup
	return g :: SoundGroup
end

-- a Sound for this entry (not playing yet), or nil if the entry is silent or the Sound couldn't be made.
-- An id that fails to load (deleted, private, moderated, not allowed in this experience) only gives Roblox's own
-- "Failed to load sound" line in Output: the Sound stays silent and nothing else is affected.
function SoundKit.make(e: Entry?, parent: Instance, group: "Music" | "Effects"): Sound?
	if not e or not SoundKit.audible(e) then
		return nil
	end
	local entry = e :: Entry
	local ok, made = pcall(function(): Sound
		local s = Instance.new("Sound")
		s.SoundId = entry.id
		s.Volume = entry.volume
		s.PlaybackSpeed = entry.speed or 1
		s.SoundGroup = SoundKit.group(group)
		s.RollOffMaxDistance = entry.range or 90
		s.Parent = parent
		return s
	end)
	return if ok then made else nil
end

-- Play an entry once (its notes one after another, if it has them). parent: a part or attachment for a sound in
-- the world (heard nearby), or nil for a sound only this player hears flat (SoundService; on a client only).
-- speedMul / volumeMul scale the entry for this one play (a hit's strength, a step's small variation).
function SoundKit.play(e: Entry?, parent: Instance?, speedMul: number?, volumeMul: number?)
	if not e or not SoundKit.audible(e) then
		return
	end
	local where: Instance = parent or game:GetService("SoundService")
	local notes = e.notes or { e.speed or 1 }
	task.spawn(function()
		for i, speed in notes do
			if i > 1 then
				task.wait(e.gap or 0.08)
			end
			if not where.Parent and where ~= game:GetService("SoundService") then
				return
			end
			local s = SoundKit.make(e, where, "Effects")
			if s then
				game:GetService("Debris"):AddItem(s, 8) -- cleaned up even if it never loads or ends
				pcall(function()
					s.PlaybackSpeed = speed * (speedMul or 1)
					s.Volume = e.volume * (volumeMul or 1)
					s.Ended:Once(function()
						s:Destroy()
					end)
					s:Play()
				end)
			end
		end
	end)
end

-- Config.Sounds.Effects[name], once: in the world at `parent` (a part or attachment: heard nearby; on the server,
-- by everyone near it) or flat for this player (parent nil; client only)
function SoundKit.effect(name: string, parent: Instance?, speedMul: number?, volumeMul: number?)
	SoundKit.play(Config.Sounds.Effects[name], parent, speedMul, volumeMul)
end

-- Config.Sounds.Effects[name] at a point in the world, once (server: everyone near it hears it)
function SoundKit.effectAt(name: string, at: Vector3)
	local e = Config.Sounds.Effects[name]
	if not SoundKit.audible(e) then
		return
	end
	local spot = Instance.new("Attachment")
	spot.WorldPosition = at
	spot.Parent = workspace.Terrain
	SoundKit.play(e, spot)
	game:GetService("Debris"):AddItem(spot, 8)
end

-- Config.Sounds.Effects[name] looping on `parent` until the Sound (returned) or its parent is destroyed; nil when
-- the entry is silent. A building site's construction sound.
function SoundKit.loop(name: string, parent: Instance): Sound?
	local s = SoundKit.make(Config.Sounds.Effects[name], parent, "Effects")
	if s then
		pcall(function()
			s.Name = name
			s.Looped = true
			s:Play()
		end)
	end
	return s
end

-- Server: the sound of a hit on `target` (a character), heard by everyone near it. damage / maxDamage sets the tone.
function SoundKit.hit(target: Model?, damage: number, maxDamage: number)
	local root = target and target:FindFirstChild("HumanoidRootPart")
	if not root or damage <= 0 then
		return
	end
	local speed, volume = SoundKit.hitTone(damage / math.max(1, maxDamage))
	SoundKit.play(Config.Sounds.Effects.Hit, root, speed, volume)
end

return SoundKit
