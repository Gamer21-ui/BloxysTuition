--!strict
-- Titles shown over a player's head, and trails behind them. Only looks: nothing here changes any number.
-- Where they come from:
--   * "site"        the title the student picked on the website (its text comes from the profile)
--   * milestones    tycoon completion ("Academy Architect" title and trail) and the AS one-year milestone ("AS Graduate"),
--                   permanent (Tracks.luau). Their ids (headmaster, headmaster_trail, as_year) stay as they were so
--                   saved awards keep working; only the names shown changed (website API v6 names).
--   * monthly votes the winning item of each month's vote (VoteCatalog.luau)
local Theme = require(script.Parent.Theme)

export type Item = {
	id: string,
	kind: "title" | "trail",
	name: string, -- shown in the Awards menu
	text: string?, -- titles: the text over the head
	color: Color3,
	color2: Color3?, -- trails: the colour at the tail end
	blurb: string,
}

local C = Theme.Color

local Titles = {}

Titles.Items = {
	-- milestones (permanent once earned)
	{ id = "headmaster", kind = "title", name = "Academy Architect", text = "Academy Architect", color = C.Gold, blurb = "Finish your whole school." },
	{ id = "headmaster_trail", kind = "trail", name = "Academy Architect trail", color = C.Gold, color2 = C.Token, blurb = "Finish your whole school." },
	{ id = "as_year", kind = "title", name = "AS Graduate", text = "AS Graduate", color = C.Sky, blurb = "A full year (365 days) of AS study." },
	-- monthly vote items (see VoteCatalog)
	{ id = "night_owl", kind = "title", name = "Night Owl", text = "Night Owl", color = C.Glow, blurb = "For the late-night revisers." },
	{ id = "bookworm", kind = "title", name = "Bookworm", text = "Bookworm", color = C.Good, blurb = "Never without a book." },
	{ id = "quiz_whiz", kind = "title", name = "Quiz Whiz", text = "Quiz Whiz", color = C.Token, blurb = "Fast fingers, right answers." },
	{ id = "comeback_kid", kind = "title", name = "Comeback Kid", text = "Comeback Kid", color = C.Sky, blurb = "Never gives up." },
	{ id = "aurora_trail", kind = "trail", name = "Aurora trail", color = C.Glow, color2 = C.Good, blurb = "Northern lights behind you." },
	{ id = "ember_trail", kind = "trail", name = "Ember trail", color = C.Gold, color2 = C.Danger, blurb = "Glowing sparks." },
	{ id = "starlight_trail", kind = "trail", name = "Starlight trail", color = C.White, color2 = C.Sky, blurb = "A streak of starlight." },
	{ id = "ink_trail", kind = "trail", name = "Ink trail", color = C.Royal, color2 = C.Night, blurb = "Fresh from the fountain pen." },
} :: { Item }

Titles.ById = {} :: { [string]: Item }
for _, it in Titles.Items do
	assert(Titles.ById[it.id] == nil, "duplicate title item " .. it.id)
	Titles.ById[it.id] = it
end

-- the website title is not an item: its text changes with the profile
Titles.SiteId = "site"
Titles.SiteColor = C.White

return Titles
