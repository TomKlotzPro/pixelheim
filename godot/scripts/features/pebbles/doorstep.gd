class_name Doorstep
extends MapLayer
## areas: town story
## What somebody left on the hero's step in the night (Pebbles): a present, by those who
## love them, or an envelope, by those who fear them. Now and then, never two days
## running, and gone again by the next: nobody counts. By the door, on the other side of
## it from the purse (PurseThings).

const GameStateScript := preload("res://scripts/state/game_state.gd")
const NAME := "doorstep_left"
## From the middle of the mat, in pixels.
const ASIDE := Vector2(-13, -5)
## The day somebody last picked something up there, in the house's own record.
const TAKEN := "doorstep"
## One day in so many, and which of them: never nearer than three days.
const EVERY := 4


func build(view: MapView, slices: Slicer) -> void:
	slices.add(NAME, func() -> void: lay(view))


## What lies there today: a row of `step` in pebbles.json, {} for nothing.
static func waits(state: GameStateScript) -> Dictionary:
	var side := Pebbles.side(state)
	var day := Gathering.day_of(state.world.steps)
	if absi(side) < 2 or not state.household.owns_house() or int(state.settlement.house.get(TAKEN, -1)) == day or day % EVERY != 1 + posmod(hash(day / EVERY), 2):
		return {}
	var step: Dictionary = Pebbles.data()["step"]
	return step["envelope"] if side < 0 else step["presents"][day / EVERY % step["presents"].size()]


## Put there, or taken away, as it is now.
static func lay(view: MapView) -> void:
	if view == null or view.actors == null:
		return
	var there := view.actors.get_node_or_null(NAME)
	var left := waits(GameState) if view.data.id == "town" else {}
	if (there != null) == not left.is_empty():
		return
	if there != null:
		there.name = NAME + "_gone"
		there.queue_free()
		return
	var sprite := WorldArt.sprite("things" if left.has("gold") else JarLayer.FAMILY, left["art"])
	sprite.name = NAME
	sprite.position = spot()
	sprite.add_to_group("decor")
	view.actors.add_child(sprite)
	Relief.dress(sprite)


static func spot() -> Vector2:
	return MapView.center(PurseThings.mat()) + ASIDE


## Picked up: into the bag, or it does them good; what it was, in a line.
static func take(state: GameStateScript) -> Dictionary:
	var left := waits(state)
	if left.is_empty():
		return {}
	state.settlement.house[TAKEN] = Gathering.day_of(state.world.steps)
	left = left.duplicate()
	if left.has("gold"):
		left["gold"] = int(left["gold"]) + int(left["level"]) * state.hero.level
		state.pack.gold += left["gold"]
	elif left.has("item"):
		state.pack.add_item(left["item"])
	else:
		# As good as a night at Sela's.
		state.upkeep.heal_hero(int(state.hero.stats["maxHp"]))
		state.settlement.house["rested"] = maxi(int(state.settlement.house.get("rested", 0)), int(Town.rested_terms("innFights")))
	state.pack_changed()
	return left
