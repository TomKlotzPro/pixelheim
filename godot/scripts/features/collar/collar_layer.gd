class_name CollarLayer
extends MapLayer
## areas: story night town
## Fafnyr on his chain, while the old kings' collar is kept on him (Leash): before their
## old tower, by the ring that was always in its wall; asleep by night. And the village's
## own tune with the top of it gone, as long as one is in the village (SitMusic).

## His feet, and the ring in the tower's wall, on the map.
const FEET := Vector2(1846, 316)
const RING := Vector2(1859, 240)
const WALL := 289.0
## How much of the tune is gone: `thin`'s lamps out, and how many there are.
const THIN := [2, 7]


static func lies(view: MapView) -> bool:
	return view != null and view.data.id == Leash.TOWN and Finale.leashed(GameState.progression) and GameState.progression.bells == Bells.NONE


## Him on his chain in `view`, null when he isn't.
static func dragon_of(view: MapView) -> CollarDragon:
	var him: Variant = view.get_meta("chained") if view != null and view.has_meta("chained") else null
	return him if is_instance_valid(him) else null


func plan(view: MapView, slices: Slicer) -> void:
	if lies(view):
		slices.add("plan_collar", func() -> void:
			for cell in cells():
				view.data.covered[cell] = true
				view.bare[cell] = true
				view.solid_scatter.erase(cell))


func build(view: MapView, slices: Slicer) -> void:
	if lies(view):
		slices.add("collar", func() -> void: _stand(view))


func set_night(view: MapView, night: bool) -> void:
	var him := dragon_of(view)
	if him != null and him.ring != Vector2.INF:
		him.rests("sleeps" if night else "looks_far")


static func cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in range(Leash.BED.position.y, Leash.BED.end.y):
		for x in range(Leash.BED.position.x, Leash.BED.end.x):
			out.append(Vector2i(x, y))
	return out


static func _stand(view: MapView) -> void:
	var iron := Sprite2D.new()
	iron.texture = load(CollarDragon.DIR + "ring.png")
	iron.position = Vector2(RING.x, WALL)
	iron.offset.y = RING.y - WALL
	iron.add_to_group("decor")
	view.actors.add_child(iron)
	var him := CollarDragon.new()
	him.name = "chained"
	him.position = FEET
	him.ring = RING - FEET
	him.add_to_group("decor")
	him.rests("sleeps" if DayNight.is_night(GameState.world.steps) else "looks_far")
	view.actors.add_child(him)
	view.set_meta("chained", him)
	cast(view, FEET, TILE * 5.0, TILE * 2.0)
	for cell in cells():
		block(view, cell)
	var tune := SitMusic.new()
	tune.add_to_group("decor")
	view.actors.add_child(tune)
	tune.thin(THIN[0], THIN[1])
