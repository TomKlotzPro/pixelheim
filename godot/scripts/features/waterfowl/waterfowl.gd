class_name Waterfowl
extends MapLayer
## areas: travel field town +overworld* +deepwood* +mirefen*
## The birds of the inland waters (Heron, Ducks), each map's own; where the ash
## fell they come back as the village does (BACK_AT).

## Where the heron stands on each map: cells of water under a north bank, its
## feet FEET into them, past the drawn bank.
const HERONS := {
	"overworld": [Vector2i(45, 28), Vector2i(35, 28), Vector2i(24, 28), Vector2i(65, 28), Vector2i(79, 28)],
	"town": [Vector2i(32, 36), Vector2i(18, 36), Vector2i(48, 36), Vector2i(60, 36)],
	"deepwood": [Vector2i(14, 8), Vector2i(6, 8)],
	"mirefen": [Vector2i(17, 4), Vector2i(23, 5), Vector2i(24, 16), Vector2i(16, 39), Vector2i(27, 39)],
}
const FEET := Vector2(8, 24)
## Whose water it is, in cells: open, with no bridge over it.
const DUCKS := {
	"overworld": Rect2(38, 29.5, 10, 1.2),
	"town": Rect2(68, 26, 1.6, 8),
	"deepwood": Rect2(8.4, 11.7, 5.2, 1.6),
}
const PAIR := ["duck", "drake"]
const FAMILY := ["duck", "duckling", "duckling", "duckling", "duckling", "drake"]
## The age of the village from which each is back, where the ash fell; the
## woods and the mire never lost them.
const BACK_AT := {"overworld": {"heron": 1, "ducks": 2, "young": 3}, "town": {"heron": 1, "ducks": 2, "young": 3}}
## The view's meta that holds them.
const META := "fowl"


## Whether `who` ("heron", "ducks", "young") lives on map `id` at `age`.
static func back(who: String, id: String, age: int) -> bool:
	return age >= int(BACK_AT.get(id, {}).get(who, 0))


static func places(id: String) -> PackedVector2Array:
	return PackedVector2Array(HERONS[id].map(func(cell: Vector2i) -> Vector2: return Vector2(cell * MapView.TILE) + FEET))


func build(view: MapView, slices: Slicer) -> void:
	var id := view.data.id
	if not HERONS.has(id):
		return
	slices.add("fowl", func() -> void:
		var age := GameState.town_tier()
		var here := {}
		if back("heron", id, age):
			here["heron"] = Heron.new(places(id))
			view.actors.add_child(here["heron"])
		if DUCKS.has(id) and back("ducks", id, age):
			var theirs := Rect2(DUCKS[id].position * MapView.TILE, DUCKS[id].size * MapView.TILE)
			here["ducks"] = Ducks.new(FAMILY if back("young", id, age) else PAIR, theirs, view.actors)
			view.actors.add_child(here["ducks"])
		view.set_meta(META, here))


func set_night(view: MapView, night: bool) -> void:
	for who: Variant in of(view).values():
		if is_instance_valid(who):
			who.sleep(night)


## {"heron": Heron, "ducks": Ducks}, those of `view` that are here.
static func of(view: MapView) -> Dictionary:
	return view.get_meta(META) if view != null and view.has_meta(META) else {}
