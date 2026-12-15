--!strict
-- The tycoon: a school campus built stage by stage with coins from the website.
-- Normal track total: 8,690 coins. A Level fast track: about 40% of that (see Config.Tycoon.FastTrack).
--
-- Each upgrade has one builder module in ServerScriptService/Server/Builders/Tycoon/<builder>.luau.
-- `at` is the position on the 300 x 300 stud plot (Catalog.PlotSize): x right, z away from the hub (front edge
-- z = -150), rot in degrees. Builders work in their own units and every model is scaled up by Catalog.BuildScale
-- round its `at` point (Builders/Campus.luau); `size` (the scaffolding footprint) is in builder units too.
-- Open ground is left between the buildings for walking round them (and, later, for each player's decorations).

export type Upgrade = {
	id: string,
	name: string,
	blurb: string,
	cost: number,
	buildSeconds: number,
	builder: string,
	at: { x: number, z: number, rot: number },
	size: { w: number, d: number, h: number },
}

export type Stage = {
	id: string,
	name: string,
	weekGate: number, -- weeks enrolled on the website before this stage opens
	upgrades: { Upgrade },
}

local M = 60
local H = 60 * M
local D = 24 * H

local function up(
	id: string,
	name: string,
	blurb: string,
	cost: number,
	buildSeconds: number,
	builder: string,
	x: number,
	z: number,
	rot: number,
	w: number,
	d: number,
	h: number
): Upgrade
	return {
		id = id,
		name = name,
		blurb = blurb,
		cost = cost,
		buildSeconds = buildSeconds,
		builder = builder,
		at = { x = x, z = z, rot = rot },
		size = { w = w, d = d, h = h },
	}
end

local Catalog = {}

Catalog.PlotSize = 300
Catalog.BuildScale = 1.5

-- For later (player decorations, not used yet): open spots on the plot kept clear of every building, where a
-- player could place their own decorations so no two schools look the same. Plot units, like `at`; r = radius.
Catalog.DecorSlots = {
	{ x = -40, z = -50, r = 12 }, { x = 40, z = -50, r = 12 }, -- either side of the front path
	{ x = -130, z = -130, r = 14 }, { x = 130, z = -130, r = 14 }, -- front corners
	{ x = -50, z = 60, r = 12 }, { x = 50, z = 60, r = 12 }, -- beside the Great Hall approach
	{ x = -130, z = -10, r = 14 }, { x = 130, z = -10, r = 14 }, -- between the front and back buildings
	{ x = -60, z = 135, r = 12 }, { x = 60, z = 135, r = 12 }, -- back garden
}

Catalog.Stages = {
	{
		id = "groundworks",
		name = "Groundworks",
		weekGate = 0,
		upgrades = {
			up("front_path", "Front Path", "A stone path from the gate to the courtyard.", 40, 1 * M, "FrontPath", 0, -95, 0, 8, 72, 2),
			up("study_desk", "Study Desk", "Where it all starts: one desk, one lamp.", 60, 5 * M, "StudyDesk", -36, -96, 0, 6, 4, 6),
			up("lamp_posts", "Lamp Posts", "Lights along the path for late-night revision.", 80, 15 * M, "LampPosts", 0, -95, 0, 16, 72, 12),
			up("notice_board", "Notice Board", "Pin up timetables and results.", 120, 1 * H, "NoticeBoard", 39, -120, -20, 8, 3, 9),
		},
	},
	{
		id = "classroom",
		name = "Classroom",
		weekGate = 2,
		upgrades = {
			up("classroom_floor", "Classroom Floor", "Foundations and a polished floor.", 150, 2 * H, "ClassroomFloor", -84, -60, 0, 24, 20, 2),
			up("classroom_walls", "Classroom Walls", "Walls, windows and a door.", 200, 6 * H, "ClassroomWalls", -84, -60, 0, 24, 20, 12),
			up("classroom_roof", "Classroom Roof", "A pitched roof to keep the rain off.", 220, 12 * H, "ClassroomRoof", -84, -60, 0, 26, 22, 20),
			up("smart_board", "Smart Board", "A glowing board and rows of desks.", 130, 1 * H, "SmartBoard", -84, -60, 0, 20, 16, 8),
		},
	},
	{
		id = "library",
		name = "Library",
		weekGate = 5,
		upgrades = {
			up("library_hall", "Library Hall", "A tall hall with arched windows.", 450, 1 * D, "LibraryHall", 84, -60, 0, 24, 20, 18),
			up("bookshelves", "Bookshelves", "Shelves of every subject.", 250, 6 * H, "Bookshelves", 84, -60, 0, 20, 16, 10),
			up("reading_tables", "Reading Tables", "Quiet tables with green lamps.", 200, 4 * H, "ReadingTables", 84, -60, 0, 16, 10, 5),
			up("giant_globe", "Giant Globe", "A spinning globe outside the library.", 200, 8 * H, "GiantGlobe", 78, -126, 0, 8, 8, 12),
		},
	},
	{
		id = "science",
		name = "Science Lab",
		weekGate = 9,
		upgrades = {
			up("lab_building", "Lab Building", "A science block with a flat roof.", 600, 1 * D, "LabBuilding", -84, 45, 0, 24, 20, 14),
			up("lab_benches", "Lab Benches", "Benches, sinks and glassware.", 300, 8 * H, "LabBenches", -84, 45, 0, 20, 14, 6),
			up("specimen_tanks", "Specimen Tanks", "Glowing tanks along the back wall.", 200, 6 * H, "SpecimenTanks", -84, 45, 0, 20, 4, 8),
			up("greenhouse", "Greenhouse", "Glass house for the biology garden.", 400, 1 * D, "Greenhouse", -114, 120, 0, 16, 14, 12),
		},
	},
	{
		id = "computing",
		name = "Computer Lab",
		weekGate = 14,
		upgrades = {
			up("tech_block", "Tech Block", "A modern block with a glass front.", 700, 2 * D, "TechBlock", 84, 45, 0, 24, 20, 14),
			up("computer_desks", "Computer Desks", "Rows of screens for coding.", 300, 8 * H, "ComputerDesks", 84, 45, 0, 20, 12, 6),
			up("server_racks", "Server Racks", "Blinking racks along the back wall.", 350, 12 * H, "ServerRacks", 84, 45, 0, 20, 4, 9),
			up("antenna", "Roof Antenna", "A dish and mast on the tech block roof.", 250, 12 * H, "Antenna", 84, 45, 0, 10, 10, 30),
		},
	},
	{
		id = "great_hall",
		name = "Great Hall",
		weekGate = 20,
		upgrades = {
			up("great_hall", "Great Hall", "The heart of the school, with columns.", 900, 2 * D, "GreatHall", 0, 90, 0, 28, 18, 22),
			up("fountain", "Courtyard Fountain", "A fountain in the middle of the campus.", 350, 12 * H, "Fountain", 0, 6, 0, 14, 14, 9),
			up("garden", "Courtyard Garden", "Hedges, trees and benches round the fountain.", 290, 8 * H, "Garden", 0, 6, 0, 30, 30, 12),
			up("banners", "House Banners", "Banners on poles along the courtyard.", 250, 6 * H, "Banners", 0, 6, 0, 40, 30, 16),
		},
	},
	{
		id = "observatory",
		name = "Towers",
		weekGate = 28,
		upgrades = {
			up("clock_tower", "Clock Tower", "A tall tower behind the Great Hall.", 800, 3 * D, "ClockTower", 0, 132, 0, 12, 12, 50),
			up("observatory", "Observatory", "A domed telescope for star-gazing.", 900, 3 * D, "Observatory", 114, 120, 0, 18, 18, 22),
		},
	},
} :: { Stage }

-- quick lookups
Catalog.ById = {} :: { [string]: Upgrade }
Catalog.StageOf = {} :: { [string]: number }
for stageIndex, stage in Catalog.Stages do
	for _, u in stage.upgrades do
		assert(Catalog.ById[u.id] == nil, "duplicate upgrade id " .. u.id)
		Catalog.ById[u.id] = u
		Catalog.StageOf[u.id] = stageIndex
	end
end

function Catalog.totalCost(): number
	local total = 0
	for _, stage in Catalog.Stages do
		for _, u in stage.upgrades do
			total += u.cost
		end
	end
	return total
end

return Catalog
