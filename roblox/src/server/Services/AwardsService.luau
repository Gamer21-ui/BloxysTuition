--!strict
-- Phase 9 awards: milestones (tycoon completion, the AS one-year mark), the monthly vote, and the titles and trails
-- they unlock. Only looks in the game; any XP or coins for a milestone are decided and paid by the WEBSITE
-- (API v6 "milestone"), once per student, for good.
--   * tycoon_complete: the game says so when the last stage is built (the website trusts it).
--   * as_one_year: AS students at 365 days enrolled (profile.track.as_year_at). The website checks the date itself:
--     not_yet = ask again on a later visit, not_eligible = never ask again. Its daily job may give it first; then
--     profile.milestones lists it and the game's title follows without asking.
--
-- Saved per player in the "Awards" DataStore ("AwardsTest" in test mode) and kept for good, even if the school
-- itself were ever reset:
--   owned      { [itemId] = true }               titles and trails they have
--   milestones { [id] = { at, paid, refused } }   paid = the website confirmed it (retried each visit until then);
--                                                 refused = it answered not_eligible (never asked again)
--   votes      { ["YYYY-MM"] = itemId }           one vote a month
--   claimed    { ["YYYY-MM"] = true }             claimed that month's winner
--   equipped   { title = id | "site" | "none" | nil (nil = the website title, if any), trail = id? }
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Catalog = require(ReplicatedStorage.Shared.TycoonCatalog)
local Titles = require(ReplicatedStorage.Shared.Titles)
local Tracks = require(ReplicatedStorage.Shared.Tracks)
local VoteCatalog = require(ReplicatedStorage.Shared.VoteCatalog)
local Api = require(script.Parent.Api)
local Profiles = require(script.Parent.Profiles)
local Remotes = require(script.Parent.Remotes)
local State = require(script.Parent.State)
local Store = require(script.Parent.Store)
local TycoonService = require(script.Parent.TycoonService)

type Data = {
	owned: { [string]: boolean },
	milestones: { [string]: { at: number, paid: boolean, refused: boolean? } },
	votes: { [string]: string },
	claimed: { [string]: boolean },
	equipped: { title: string?, trail: string? },
}
type Session = { data: Data, loaded: boolean, dirty: boolean, paying: boolean }

local AwardsService = {}

local sessions: { [Player]: Session } = {}
local winners: { [string]: { id: string?, at: number } } = {} -- month -> winner, cached for 10 minutes

local function storeName(): string
	return if Api.isMock() then "AwardsTest" else "Awards"
end
local function votesName(): string
	return if Api.isMock() then "VotesTest" else "Votes"
end

local function blank(): Data
	return { owned = {}, milestones = {}, votes = {}, claimed = {}, equipped = {} }
end

local function sanitize(raw: any): Data
	local d = blank()
	if type(raw) ~= "table" then
		return d
	end
	for id, v in (if type(raw.owned) == "table" then raw.owned else {}) do
		if v == true and Titles.ById[id] then
			d.owned[id] = true
		end
	end
	for id, m in (if type(raw.milestones) == "table" then raw.milestones else {}) do
		if type(id) == "string" and type(m) == "table" then
			d.milestones[id] = { at = tonumber(m.at) or 0, paid = m.paid == true, refused = if m.refused == true then true else nil }
		end
	end
	for k, v in (if type(raw.votes) == "table" then raw.votes else {}) do
		if type(k) == "string" and type(v) == "string" then
			d.votes[k] = v
		end
	end
	for k, v in (if type(raw.claimed) == "table" then raw.claimed else {}) do
		if type(k) == "string" and v == true then
			d.claimed[k] = true
		end
	end
	local e = if type(raw.equipped) == "table" then raw.equipped else {}
	d.equipped.title = if type(e.title) == "string" then e.title else nil
	d.equipped.trail = if type(e.trail) == "string" then e.trail else nil
	return d
end

-- merge two saves of the same player (another server may have saved too): keep everything either has
local function merge(old: Data, mine: Data): Data
	local out = sanitize(old)
	for id in mine.owned do
		out.owned[id] = true
	end
	for id, m in mine.milestones do
		local o = out.milestones[id]
		local refused = m.refused == true or (o ~= nil and o.refused == true)
		out.milestones[id] = { at = if o then math.min(o.at, m.at) else m.at, paid = m.paid or (o ~= nil and o.paid), refused = if refused then true else nil }
	end
	for k, v in mine.votes do
		out.votes[k] = out.votes[k] or v
	end
	for k in mine.claimed do
		out.claimed[k] = true
	end
	out.equipped = mine.equipped
	return out
end

local function save(player: Player)
	local s = sessions[player]
	if not s or not s.loaded or not s.dirty then
		return
	end
	s.dirty = false
	local ok = Store.update(storeName(), tostring(player.UserId), function(old)
		return merge(old, s.data)
	end)
	if not ok then
		s.dirty = true
	end
end

local function changed(player: Player)
	local s = sessions[player]
	if s then
		s.dirty = true
		task.delay(3, save, player)
	end
	State.push(player)
end

-- ---------------------------------------------------------------- looks on the character

local function titleText(player: Player, d: Data): (string?, Color3?)
	local e = d.equipped.title
	local site = Profiles.get(player).balance.siteTitle
	if e == "none" then
		return nil, nil
	elseif e == nil or e == Titles.SiteId then
		if site then
			return site, Titles.SiteColor
		end
		return nil, nil
	end
	local it = Titles.ById[e]
	if it and it.kind == "title" and d.owned[e] then
		return it.text or it.name, it.color
	end
	return nil, nil
end

local function applyLooks(player: Player)
	local s = sessions[player]
	local c = player.Character
	if not s or not c then
		return
	end
	local head = c:FindFirstChild("Head") :: BasePart?
	local root = c:FindFirstChild("HumanoidRootPart") :: BasePart?
	-- title over the head
	local old = head and head:FindFirstChild("TitleTag")
	if old then
		old:Destroy()
	end
	local text, color = titleText(player, s.data)
	if head and text then
		local bb = Instance.new("BillboardGui")
		bb.Name = "TitleTag"
		bb.Size = UDim2.fromOffset(200, 26)
		bb.StudsOffset = Vector3.new(0, 2.9, 0)
		bb.MaxDistance = 80
		bb.AlwaysOnTop = false
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1
		t.Size = UDim2.fromScale(1, 1)
		t.Text = text
		t.TextScaled = true
		t.Font = Enum.Font.GothamBold
		t.TextColor3 = color or Titles.SiteColor
		t.TextStrokeTransparency = 0.4
		t.Parent = bb
		bb.Parent = head
	end
	-- trail
	if root then
		for _, name in { "AwardTrail", "AwardTrailA", "AwardTrailB" } do
			local x = root:FindFirstChild(name)
			if x then
				x:Destroy()
			end
		end
		local id = s.data.equipped.trail
		local it = id and Titles.ById[id]
		if it and it.kind == "trail" and s.data.owned[id :: string] then
			local a0 = Instance.new("Attachment")
			a0.Name = "AwardTrailA"
			a0.Position = Vector3.new(0, 0.8, 0)
			a0.Parent = root
			local a1 = Instance.new("Attachment")
			a1.Name = "AwardTrailB"
			a1.Position = Vector3.new(0, -0.8, 0)
			a1.Parent = root
			local trail = Instance.new("Trail")
			trail.Name = "AwardTrail"
			trail.Attachment0 = a0
			trail.Attachment1 = a1
			trail.Lifetime = 0.6
			trail.LightEmission = 0.6
			trail.Color = ColorSequence.new(it.color, it.color2 or it.color)
			trail.Transparency = NumberSequence.new(0.2, 1)
			trail.Parent = root
		end
	end
end

-- ---------------------------------------------------------------- milestones

local function grantItem(player: Player, id: string): boolean
	local s = sessions[player]
	if not s or s.data.owned[id] or not Titles.ById[id] then
		return false
	end
	s.data.owned[id] = true
	-- first title or trail: wear it straight away
	local it = Titles.ById[id]
	if it.kind == "title" and (s.data.equipped.title == nil or s.data.equipped.title == "none") then
		s.data.equipped.title = id
	elseif it.kind == "trail" and s.data.equipped.trail == nil then
		s.data.equipped.trail = id
	end
	return true
end

-- the website's one-off reward for each milestone not yet paid. A reward is toasted only the first time
-- (duplicate = false): a retry, or one the website's daily job already gave, says nothing more.
local function payMilestones(player: Player)
	local s = sessions[player]
	if not s or s.paying or not Api.canUse("milestone") or not Profiles.get(player).balance.linked then
		return
	end
	s.paying = true
	for id, m in s.data.milestones do
		if not m.paid and not m.refused then
			local r, reward = Api.milestone(player.UserId, id)
			if r.ok and reward then
				m.paid = true
				changed(player)
				if not reward.duplicate and (reward.xp > 0 or reward.coins > 0) then
					Remotes.toast(player, string.format("Milestone reward: +%d XP, +%d coins on your study site.", reward.xp, reward.coins), "good")
					Profiles.refresh(player, 0)
				end
			elseif r.code == "not_eligible" then
				m.refused = true -- not on AS, or a tutor: never ask again
				changed(player)
			end
			-- not_yet (before the website's date), not_linked or a network error: ask again on a later visit
		end
	end
	s.paying = false
end

-- paid = the website already has it (profile.milestones), so there is nothing to ask for
function AwardsService.milestone(player: Player, m: Tracks.Milestone, paid: boolean?)
	local s = sessions[player]
	if not s or not s.loaded then
		return
	end
	local had = s.data.milestones[m.id]
	if had then
		if paid and not had.paid then
			had.paid = true
			changed(player)
		end
		return
	end
	s.data.milestones[m.id] = { at = os.time(), paid = paid == true }
	grantItem(player, m.title)
	if m.id == Tracks.Complete.id then
		grantItem(player, "headmaster_trail")
	end
	local it = Titles.ById[m.title]
	Remotes.toast(player, m.label .. (if it then " New title: " .. it.name .. "." else ""), "good")
	Remotes.fire(player, "Celebrate", m.id)
	changed(player)
	applyLooks(player)
	task.spawn(payMilestones, player)
end

local function checkTrack(player: Player)
	local b = Profiles.get(player).balance
	if not b.linked then
		return
	end
	-- milestones the website has given for good (its daily job, or another server): the game's titles follow
	for key in b.milestones or {} do
		local m = Tracks.byId(key)
		if m then
			AwardsService.milestone(player, m, true)
		end
	end
	for _, m in Tracks.reached(b.tier, b.daysEnrolled, b.track and b.track.asYearAt, os.time()) do
		AwardsService.milestone(player, m)
	end
end

-- the number of finished stages changed (TycoonService.onStages)
function AwardsService.setStages(player: Player, stages: number)
	if stages >= #Catalog.Stages then
		AwardsService.milestone(player, Tracks.Complete)
	end
end

-- ---------------------------------------------------------------- the monthly vote

local function tallyKey(month: string): string
	return "tally-" .. month
end

local function winnerOf(month: string): string?
	local cached = winners[month]
	if cached and os.clock() - cached.at < 600 then
		return cached.id
	end
	local ok, tally = Store.get(votesName(), tallyKey(month))
	local id = VoteCatalog.winner(month, if ok and type(tally) == "table" then tally else nil)
	winners[month] = { id = id, at = os.clock() }
	return id
end

local function vote(player: Player, itemId: any): (boolean, string)
	local s = sessions[player]
	if not s or not s.loaded then
		return false, "Still loading..."
	end
	if VoteCatalog.LinkedOnly and not Profiles.get(player).balance.linked then
		return false, "Link your account to vote."
	end
	local month = VoteCatalog.monthKey(os.time())
	if type(itemId) ~= "string" or not VoteCatalog.onBallot(month, itemId) then
		return false, "That item isn't on this month's vote."
	end
	if s.data.votes[month] then
		return false, "You've already voted this month."
	end
	s.data.votes[month] = itemId
	local ok = Store.update(votesName(), tallyKey(month), function(old)
		local t = if type(old) == "table" then old else {}
		t[itemId] = (tonumber(t[itemId]) or 0) + 1
		return t
	end)
	if not ok then
		s.data.votes[month] = nil
		return false, "Couldn't save your vote. Try again in a moment."
	end
	changed(player)
	local it = Titles.ById[itemId]
	return true, "Vote saved: " .. (if it then it.name else itemId) .. ". The winner can be claimed next month."
end

local function claim(player: Player): (boolean, string)
	local s = sessions[player]
	if not s or not s.loaded then
		return false, "Still loading..."
	end
	local last = VoteCatalog.prevMonth(VoteCatalog.monthKey(os.time()))
	local id = winnerOf(last)
	if not id then
		return false, "Nobody voted last month, so there's nothing to claim."
	end
	if s.data.owned[id] then
		s.data.claimed[last] = true
		return false, "You already have it."
	end
	grantItem(player, id)
	s.data.claimed[last] = true
	changed(player)
	applyLooks(player)
	return true, "Claimed: " .. Titles.ById[id].name .. "!"
end

local function equip(player: Player, kind: any, id: any): (boolean, string?)
	local s = sessions[player]
	if not s or not s.loaded then
		return false, "Still loading..."
	end
	if kind == "title" then
		if id == nil or id == "none" then
			s.data.equipped.title = "none"
		elseif id == Titles.SiteId then
			if not Profiles.get(player).balance.siteTitle then
				return false, "Pick a title on your study site first."
			end
			s.data.equipped.title = Titles.SiteId
		elseif type(id) == "string" and s.data.owned[id] and Titles.ById[id].kind == "title" then
			s.data.equipped.title = id
		else
			return false, "You don't have that title yet."
		end
	elseif kind == "trail" then
		if id == nil or id == "none" then
			s.data.equipped.trail = nil
		elseif type(id) == "string" and s.data.owned[id] and Titles.ById[id].kind == "trail" then
			s.data.equipped.trail = id
		else
			return false, "You don't have that trail yet."
		end
	else
		return false, "Unknown."
	end
	changed(player)
	applyLooks(player)
	return true, nil
end

-- ---------------------------------------------------------------- state for the Awards menu

local function itemInfo(id: string): { [string]: any }?
	local it = Titles.ById[id]
	if not it then
		return nil
	end
	return { id = id, kind = it.kind, name = it.name, blurb = it.blurb, color = it.color, color2 = it.color2 }
end

local function snapshot(player: Player): { [string]: any }?
	local s = sessions[player]
	if not s then
		return nil
	end
	local month = VoteCatalog.monthKey(os.time())
	local last = VoteCatalog.prevMonth(month)
	local ballot = {}
	for _, id in VoteCatalog.ballot(month) do
		table.insert(ballot, itemInfo(id))
	end
	local owned = {}
	for _, it in Titles.Items do
		if s.data.owned[it.id] then
			table.insert(owned, itemInfo(it.id))
		end
	end
	local lastId = winners[last] and winners[last].id
	local b = Profiles.get(player).balance
	return {
		loaded = s.loaded,
		month = month,
		ballot = ballot,
		voted = s.data.votes[month],
		canVote = not VoteCatalog.LinkedOnly or b.linked,
		last = if lastId then itemInfo(lastId) else nil,
		lastClaimed = s.data.claimed[last] == true or (lastId ~= nil and s.data.owned[lastId] == true),
		owned = owned,
		equipped = { title = s.data.equipped.title, trail = s.data.equipped.trail },
		siteTitle = b.siteTitle,
		track = Tracks.of(b.tier).label,
		ranked = Tracks.ranked(b.linked, b.tier, b.track and b.track.onLeaderboards),
		level = b.level,
		alltimeXp = b.alltimeXp, -- every XP ever earned (the all-time board's score)
		weekXp = b.weekXp, -- since Monday 00:00 Mauritius time (the weekly board's score)
	}
end

-- ---------------------------------------------------------------- start

local function onJoin(player: Player)
	local s: Session = { data = blank(), loaded = false, dirty = false, paying = false }
	sessions[player] = s
	local ok, raw = Store.get(storeName(), tostring(player.UserId))
	if sessions[player] ~= s then
		return
	end
	s.data = sanitize(if ok then raw else nil)
	s.loaded = true
	player.CharacterAppearanceLoaded:Connect(function()
		applyLooks(player)
	end)
	if player.Character then
		applyLooks(player)
	end
	task.spawn(winnerOf, VoteCatalog.prevMonth(VoteCatalog.monthKey(os.time())))
	checkTrack(player)
	local stages = TycoonService.stagesOf(player)
	if stages then
		AwardsService.setStages(player, stages)
	end
	task.spawn(payMilestones, player)
	State.push(player)
end

function AwardsService.start()
	State.provide("awards", snapshot)
	TycoonService.onStages(AwardsService.setStages)
	Profiles.onChanged(function(player)
		local s = sessions[player]
		if s and s.loaded then
			checkTrack(player)
			applyLooks(player) -- the website title may have changed
		end
	end)
	Remotes.handle("Vote", 6, function(player, itemId: any)
		local ok, message = vote(player, itemId)
		return { ok = ok, message = message }
	end)
	Remotes.handle("ClaimVoted", 6, function(player)
		local ok, message = claim(player)
		return { ok = ok, message = message }
	end)
	Remotes.handle("Equip", 12, function(player, kind: any, id: any)
		local ok, message = equip(player, kind, id)
		return { ok = ok, message = message }
	end)
	Players.PlayerAdded:Connect(onJoin)
	for _, p in Players:GetPlayers() do
		task.spawn(onJoin, p)
	end
	Players.PlayerRemoving:Connect(function(player)
		save(player)
		sessions[player] = nil
	end)
	game:BindToClose(function()
		for _, p in Players:GetPlayers() do
			task.spawn(save, p)
		end
		task.wait(2)
	end)
end

return AwardsService
