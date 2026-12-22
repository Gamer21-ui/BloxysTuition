--!strict
-- Client start-up: builds the screens and keeps them in step with what the server sends.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local ClientState = require(script.Parent.ClientState)
local Hud = require(script.Parent.UI.Hud)
local Toasts = require(script.Parent.UI.Toasts)
local LinkPanel = require(script.Parent.UI.LinkPanel)
local BuildPanel = require(script.Parent.UI.BuildPanel)
local ConvertPanel = require(script.Parent.UI.ConvertPanel)
local GamesPanel = require(script.Parent.UI.GamesPanel)
local PetsPanel = require(script.Parent.UI.PetsPanel)
local HomePanel = require(script.Parent.UI.HomePanel)
local StudyPanel = require(script.Parent.UI.StudyPanel)
local SpeedupPanel = require(script.Parent.UI.SpeedupPanel)
local ThemePanel = require(script.Parent.UI.ThemePanel)
local AwardsPanel = require(script.Parent.UI.AwardsPanel)
local DuelPanel = require(script.Parent.UI.DuelPanel)
local QuizPanel = require(script.Parent.UI.QuizPanel)
local Celebrate = require(script.Parent.UI.Celebrate)
local Sprint = require(script.Parent.Sprint)
local Confirm = require(script.Parent.UI.Confirm)
local UI = require(script.Parent.UI.Kit)
local Theme = require(game:GetService("ReplicatedStorage").Shared.Theme)
local Float = require(script.Parent.Float)
local PetFollow = require(script.Parent.PetFollow)
local Decor = require(script.Parent.Decor)
local BookPages = require(script.Parent.BookPages)
local DayNight = require(script.Parent.DayNight)
local Audio = require(script.Parent.Audio)
local OwnerFx = require(script.Parent.OwnerFx)
local Intro = require(script.Parent.Intro)

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "Academy"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

type Panel = { open: () -> (), close: () -> (), update: ({ [string]: any }) -> () }
local panels: { [string]: Panel } = {
	Link = LinkPanel :: any,
	Build = BuildPanel :: any,
	Convert = ConvertPanel :: any,
	Games = GamesPanel :: any,
	Pets = PetsPanel :: any,
	Home = HomePanel :: any,
	Study = StudyPanel :: any,
	Speedup = SpeedupPanel :: any,
	Theme = ThemePanel :: any,
	Awards = AwardsPanel :: any,
	Duel = DuelPanel :: any,
	Confirm = Confirm :: any,
}

-- menus are locked during a mini-game (the server sets the InMatch attribute and refuses them too)
local function inMatch(): boolean
	return player:GetAttribute("InMatch") == true
end

local function closeAll()
	for _, p in panels do
		p.close()
	end
end

local function open(name: string)
	local p = panels[name]
	if not p then
		return
	end
	if inMatch() then
		Toasts.show("Finish your game first.", "warn")
		return
	end
	closeAll()
	p.open()
end

Toasts.mount(gui)
LinkPanel.mount(gui, closeAll, Toasts.show)
BuildPanel.mount(gui, closeAll, Toasts.show)
ConvertPanel.mount(gui, closeAll, Toasts.show)
GamesPanel.mount(gui, closeAll, Toasts.show)
PetsPanel.mount(gui, closeAll, Toasts.show)
HomePanel.mount(gui, closeAll, Toasts.show)
StudyPanel.mount(gui, closeAll, Toasts.show)
SpeedupPanel.mount(gui, closeAll, Toasts.show)
ThemePanel.mount(gui, closeAll, Toasts.show)
AwardsPanel.mount(gui, closeAll, Toasts.show)
DuelPanel.mount(gui, closeAll, Toasts.show)
QuizPanel.mount(gui, Toasts.show)
Celebrate.mount(gui)
Confirm.mount(gui)
BuildPanel.onSpeedup = function()
	open("Speedup")
end
Hud.mount(gui, {
	open = open,
	toast = Toasts.show,
	goToPlot = function()
		closeAll()
		local r = ClientState.invoke("GoToPlot")
		if not r.ok and r.message then
			Toasts.show(tostring(r.message), "warn")
		end
	end,
})

-- GUI colours: the student's choice, or the theme from the website ("site")
local appliedTheme = ""
local function applyTheme(state: { [string]: any })
	local choice = (state.settings or {}).theme or "site"
	local site = (state.account or {}).siteTheme
	local key = choice
	if choice == "site" and type(site) == "table" then
		key ..= ":" .. tostring(site.background) .. tostring(site.surface) .. tostring(site.accent) .. tostring(site.text)
	end
	if key ~= appliedTheme then
		appliedTheme = key
		UI.applyTheme(gui, Theme.resolve(choice, site))
	end
end

ClientState.onChange(function(state)
	applyTheme(state)
	Audio.update(state)
	Hud.update(state)
	for _, p in panels do
		p.update(state)
	end
end)

-- Escape (or the gamepad B button) closes any open panel. Roblox may also open its own menu on Escape;
-- every panel has an X button too.
UserInputService.InputBegan:Connect(function(input, _gameProcessed)
	if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB then
		closeAll()
	end
end)

player:GetAttributeChangedSignal("InMatch"):Connect(function()
	if inMatch() then
		closeAll()
	end
	Hud.setLocked(inMatch())
end)
Hud.setLocked(inMatch())
player:GetAttributeChangedSignal("Owner"):Connect(function()
	Hud.update(ClientState.data) -- the owner look on the card
end)

ClientState.event("State").OnClientEvent:Connect(ClientState.set)
ClientState.event("Toast").OnClientEvent:Connect(function(text: string, kind: string?)
	Toasts.show(text, kind)
end)
ClientState.event("Open").OnClientEvent:Connect(function(name: string)
	if name == "DuelClose" then
		DuelPanel.close() -- stepped off the 1v1 pad
		return
	elseif name == "StudyClose" then
		StudyPanel.close() -- stood up from the study desk
		return
	end
	open(name)
end)
ClientState.event("Celebrate").OnClientEvent:Connect(function()
	Celebrate.burst()
end)

Float.start() -- the hub's floating book and its light
PetFollow.start() -- every pet follows its owner, moved here rather than by the server
Decor.start() -- the plots' spinning globe and blinking lights, moved here rather than by the server
BookPages.start() -- its turning pages and the message page
DayNight.start() -- day and night, lamps on at night
Sprint.start(Toasts.show) -- hold Shift to run, R to ride your pet (the campus is big)
OwnerFx.start() -- the owner's shining name, rainbow tag and chat tag
Audio.start() -- music, footsteps, pets, money, wins and losses, clicks (Config.Sounds)
Intro.start() -- first join only: the cinematic and the tutorial

ClientState.set(ClientState.invoke("GetState"))

-- first visit and not linked: show the link screen once the account check is back
task.delay(3, function()
	local a = ClientState.data.account
	if a and a.loaded and not a.linked and a.configured then
		open("Link")
	end
end)
