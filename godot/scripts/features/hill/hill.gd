class_name Hill
extends MapLayer
## areas: travel field night screen +overworld*
## The courier's hill: the very one the title's painting is seen from. A
## knoll on the Reach under the village's south-east corner, where the trail
## round the walls comes out: the painting's signpost, the cat, a few
## flowers, and the grass worn bare where one stops to look. E at the post
## looks out from it (HillScreen).

const MAP := "overworld"
const POST := Vector2i(65, 60)
const CAT := Vector2i(63, 60)
const FAMILY := "hill"
## Where the knoll's foot comes, from the post's, in pixels.
const KNOLL := Vector2(-2, 24)
## Its flowers, by where each grows from the post's foot, of `nature`.
const FLOWERS := {
	Vector2(-40, -14): "flower_white_1", Vector2(-31, -20): "flower_white_2", Vector2(-47, -5): "flower_yellow_1",
	Vector2(19, -13): "flower_lilac_1", Vector2(28, -8): "flower_lilac_2", Vector2(24, -20): "flower_white_1",
	Vector2(-14, -24): "flower_yellow_2", Vector2(33, 1): "flower_red_1",
}


func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id != MAP:
		return
	slices.add("plan_hill", func() -> void:
		var kept := Hamlet.kept_on(view.data, {})
		var stood: Array[Vector2i] = []
		for cell: Vector2i in [POST, CAT]:
			var one: Array[Vector2i] = [cell]
			if not Hamlet.fits(view.data, one, kept, stood):
				return
			stood.append(cell)
		for cell in stood:
			view.data.covered[cell] = true
		for cell in cells():
			view.solid_scatter.erase(cell)
			view.bare[cell] = true
			view.patches.erase(cell)
		view.set_meta("hill", stood))


## Every cell the knoll lies on.
static func cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in range(POST.y - 2, POST.y + 1):
		for x in range(POST.x - 3, POST.x + 3):
			out.append(Vector2i(x, y))
	return out


static func foot() -> Vector2:
	return Vector2(POST * TILE) + Vector2(TILE / 2.0, TILE - 2)


func build(view: MapView, slices: Slicer) -> void:
	if not view.has_meta("hill"):
		return
	slices.add("decor_hill", func() -> void:
		var knoll := WorldArt.sprite(FAMILY, "knoll")
		knoll.position = foot() + KNOLL
		knoll.add_to_group("decor")
		view.under.add_child(knoll)
		var beds := Landmarks.Blooms.new()
		for at: Vector2 in FLOWERS:
			beds.laid.append({"piece": FLOWERS[at], "foot": foot() + at})
		beds.material = Woods.material("strewn")
		beds.add_to_group("decor")
		view.under.add_child(beds)
		var post := WorldArt.sprite(FAMILY, "post")
		post.material = see_through_material()
		post.position = foot()
		post.add_to_group("decor")
		view.actors.add_child(post)
		cast(view, foot(), 6.0, 40.0)
		block(view, POST)
		var cat := Node2D.new()
		cat.position = Vector2(CAT * TILE) + Vector2(TILE / 2.0, TILE - 4)
		cat.add_to_group("decor")
		cat.add_child(FarmAnimals.stand("cat", "down"))
		view.actors.add_child(cat)
		block(view, CAT)
		view.set_meta("hill_cat", cat.get_child(0)))


## Curled up from dusk's end to dawn.
func set_night(view: MapView, night: bool) -> void:
	if view.has_meta("hill_cat"):
		(view.get_meta("hill_cat") as AnimatedSprite2D).play("sleep_down" if night else "idle_down")


## Whether E facing `cell` on `map_id` meets the post.
static func at(map_id: String, cell: Vector2i) -> bool:
	return map_id == MAP and cell == POST


static func use(world: World, cell: Vector2i) -> bool:
	if not at(world.map.id, cell):
		return false
	var screen := HillScreen.new()
	screen.world = world
	world.add_child(screen)
	return true
