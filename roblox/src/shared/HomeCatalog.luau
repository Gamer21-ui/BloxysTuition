--!strict
-- The study apartment: a small flat of your own just outside your school's gate, furnished from its own shop
-- (the Home menu), bought with coins through the website like tycoon upgrades and pets. Sitting at the study desk
-- or the study PC opens the study screen (notes for each subject, questions to start, homework waiting).
-- Comeback rule: the flat and its study desk are free for everyone from the first visit (no week gates, no
-- coins needed), so nobody is ever locked out of studying; the rest is furniture to make it yours.
--
-- Each item has one builder module in ServerScriptService/Server/Builders/Home/<builder>.luau, built in real studs
-- (no scaling). `at` is where it stands in the flat: x right (the door is on the +x wall, facing the hub road),
-- z towards the back wall (+z, the side facing the school), rot in degrees; y = 0 is the top of the floor.
-- Every furniture builder has its wall behind it at its own +z and its open side (where you sit) at -z, so rot
-- turns it to face into the room.

export type Item = {
	id: string,
	name: string,
	blurb: string,
	cost: number, -- coins (before the A Level fast-track price cut); 0 = free for everyone
	builder: string,
	at: { x: number, z: number, rot: number },
	starter: boolean?, -- everyone has it from the start (never bought)
	study: boolean?, -- has a seat that opens the study screen
}

local Catalog = {}

-- the flat's lot, in plot units (like TycoonCatalog: x right, z away from the hub; the plot's front curb is at
-- z = -150 and the gate avenue runs along x = 0). Left of the hub road, between the road and the next plot.
Catalog.Lot = { x = -62, z = -190, w = 34, d = 26 }
Catalog.FloorTop = 0.6 -- the floor's top above the plot's ground (y = 0 at the plot's origin)
Catalog.Below = 1.6 -- the hub's grass outside the plots is this far under the floor's top (the hub ground's top is
-- at y = -1, a stud under the plot lawns): the foundation and the path reach down to it
Catalog.Inside = { w = 32, d = 24, h = 12 } -- the room inside the walls
Catalog.RoadEdge = 55 -- flat units (x) where the hub road starts: the garden path runs from the door to it

Catalog.List = {
	{ id = "flat", name = "Your Flat", blurb = "A room of your own, just outside your school's gate.", cost = 0,
		builder = "Flat", at = { x = 0, z = 0, rot = 0 }, starter = true },
	{ id = "desk", name = "Study Desk", blurb = "A desk and chair. Sit down to open your study screen.", cost = 0,
		builder = "HomeDesk", at = { x = -9, z = 9.5, rot = 0 }, starter = true, study = true },
	{ id = "desk_lamp", name = "Desk Lamp", blurb = "A warm lamp on your desk for late-night revision.", cost = 40,
		builder = "DeskLamp", at = { x = -9, z = 9.5, rot = 0 } },
	{ id = "books", name = "Bookshelf", blurb = "A tall shelf of books and folders.", cost = 80,
		builder = "HomeBookshelf", at = { x = -15, z = -1, rot = -90 } },
	{ id = "revision_wall", name = "Revision Wall", blurb = "A pin board with a timetable and sticky notes.", cost = 60,
		builder = "RevisionWall", at = { x = -3.5, z = 11.5, rot = 0 } },
	{ id = "pc", name = "Study PC", blurb = "A computer desk: a second place to sit and study.", cost = 150,
		builder = "StudyPC", at = { x = 3, z = 9.5, rot = 0 }, study = true },
	{ id = "rug", name = "Rug", blurb = "A soft rug in the middle of the room.", cost = 30,
		builder = "Rug", at = { x = -2, z = 0, rot = 0 } },
	{ id = "plant", name = "House Plant", blurb = "A big leafy plant for the corner.", cost = 30,
		builder = "HousePlant", at = { x = 13.5, z = 9.5, rot = 0 } },
	{ id = "sofa", name = "Sofa", blurb = "A comfy sofa for breaks between topics.", cost = 100,
		builder = "Sofa", at = { x = 8, z = -9.5, rot = 180 } },
	{ id = "bed", name = "Bed", blurb = "Sleep is revision too.", cost = 120,
		builder = "Bed", at = { x = -10, z = -7, rot = 180 } },
} :: { Item }

Catalog.ById = {} :: { [string]: Item }
for _, item in Catalog.List do
	assert(Catalog.ById[item.id] == nil, "duplicate home item " .. item.id)
	Catalog.ById[item.id] = item
end

-- every coin price added up (the free ones are 0)
function Catalog.totalCost(): number
	local total = 0
	for _, item in Catalog.List do
		total += item.cost
	end
	return total
end

return Catalog
