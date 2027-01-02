extends HandJob
## areas: town quest screen
## A hand lent at the bakery, once "One Night Off" is told: the dough of the morning's second bake
## rises in its trough before the shop, and what was learnt that night is done again by daylight,
## shorter (OvenScreen, by BakeryNight's rules). Whoever ordered has a word for theirs all day.

const TROUGH := Vector2i(90, 30)


static func spot(map_id: String) -> Vector2i:
	return TROUGH if map_id == "town" else NOWHERE


static func lies() -> Array:
	return ["hands_street", "trough"]


func _begin() -> void:
	# The board and the dough say the rest.
	world.messages.withdraw(row["how"])
	var day := Gathering.day_of(GameState.world.steps)
	var ovens := OvenScreen.new()
	ovens.by_day = true
	ovens.batches = BakeryNight.MORNING
	ovens.night = day + 1
	ovens.bot = bot
	ovens.on_done = func(loaves: Array, light: Array) -> void:
		Tales.keep(BakeryNight.TALE, "said", BakeryNight.verdicts(loaves, light), GameState)
		Tales.keep(BakeryNight.TALE, "said_day", day, GameState)
		end(BakeryNight.grade(loaves, light))
	# Left before the last loaf: nothing of it is kept.
	ovens.tree_exiting.connect(end.bind(Afternoons.MISSED))
	world.add_child(ovens)
