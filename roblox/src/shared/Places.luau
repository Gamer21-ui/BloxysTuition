--!strict
-- Walk-in places: every campus building that players can go inside, and the spot inside it where that
-- building's own interaction will live. The prompt appears when the building is built; what it does is up to the
-- handler module of the same id in ServerScriptService/Server/Places/<id>.luau (one file per place, so each
-- interaction can be crafted on its own without touching the others).
--
-- `building` is the catalog upgrade that puts the building up; the builder for that upgrade marks the spot with
-- Kit.place(model, id, cf). `action` is the prompt text; `spot` says where the marker stands (for whoever writes
-- the interaction).

export type Place = {
	id: string,
	name: string,
	building: string,
	action: string,
	spot: string,
}

local Places = {}

Places.List = {
	{ id = "classroom", name = "Classroom", building = "classroom_walls", action = "Take the lesson", spot = "front of the room, by the smart board" },
	{ id = "library", name = "Library", building = "library_hall", action = "Browse the shelves", spot = "back of the hall, by the tall shelves and ladder" },
	{ id = "science", name = "Science Lab", building = "lab_building", action = "Run an experiment", spot = "the front lab bench" },
	{ id = "greenhouse", name = "Greenhouse", building = "greenhouse", action = "Tend the plants", spot = "the aisle between the planters" },
	{ id = "tech", name = "Tech Block", building = "tech_block", action = "Log in", spot = "in front of the server racks" },
	{ id = "great_hall", name = "Great Hall", building = "great_hall", action = "Take the stage", spot = "the far end of the hall, facing the door" },
	{ id = "clock_tower", name = "Clock Tower", building = "clock_tower", action = "Wind the clock", spot = "the middle of the tower room" },
	{ id = "observatory", name = "Observatory", building = "observatory", action = "Look at the stars", spot = "under the dome, below the telescope" },
} :: { Place }

Places.ById = {} :: { [string]: Place }
Places.ByBuilding = {} :: { [string]: Place }
for _, p in Places.List do
	assert(Places.ById[p.id] == nil, "duplicate place " .. p.id)
	Places.ById[p.id] = p
	Places.ByBuilding[p.building] = p
end

-- how close a player must be to use a place's prompt (studs), and how often one player may use it (seconds)
Places.PromptDistance = 10
Places.Cooldown = 1.5

return Places
