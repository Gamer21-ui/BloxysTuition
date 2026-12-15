--!strict
-- Shared types for the place handlers (one module per place, named after its id in Shared/Places).
local Places = require(game:GetService("ReplicatedStorage").Shared.Places)

export type Context = {
	place: Places.Place,
	owner: Player?, -- whose school this building belongs to
	isOwner: boolean, -- the player using it owns this school
	spot: BasePart, -- the marker inside the building (the prompt hangs on it)
	building: Model,
	say: (player: Player, text: string) -> (), -- a toast on that player's screen
}

export type Handler = {
	use: (player: Player, ctx: Context) -> (),
}

return {}
