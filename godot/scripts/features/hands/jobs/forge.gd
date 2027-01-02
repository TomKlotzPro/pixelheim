extends HandJob
## areas: town quest screen
## A hand lent at the forge: the second hammer, leaning by Hilda's anvil. One iron from the fire
## to the trough, seen from close by (ForgeScreen), by Forging's rules. What it made hangs on
## her wall, and the best of the week stands in her window (ForgeMade).

var screen: ForgeScreen


static func spot(map_id: String) -> Vector2i:
	return ForgeMade.HAMMER if map_id == "town_smith" else NOWHERE


static func lies() -> Array:
	return ["hands_forge", "ready"]


static func today() -> String:
	return Forging.piece_of(Gathering.day_of(GameState.world.steps), GameState.settlement.town_tier)


static func order(row: Dictionary) -> String:
	return row["orders"][today()]


func _begin() -> void:
	# She says it herself, at the fire.
	world.messages.withdraw(row["how"])
	var day := Gathering.day_of(GameState.world.steps)
	screen = ForgeScreen.new()
	screen.piece = today()
	screen.row = row
	screen.bot = bot
	screen.on_done = func(grade: int) -> void:
		if grade != Afternoons.MISSED:
			Forging.keep(screen.piece, grade, day, GameState.settlement.hands)
			ForgeMade.hang(world.view)
		end(grade)
	world.add_child(screen)
