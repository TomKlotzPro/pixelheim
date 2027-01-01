class_name MineHeart
extends MapLayer
## areas: trade dungeon
## The heart of Blackiron, where the seam comes from: great crystals round a frozen pool, which
## sing as the west gallery's do (SingingCrystals; mining.json's `heart`), and nobody.

const MAP := "mine_heart"
const ART := "mine_heart"
## Where one comes in, and where one comes out of it again, before the rock a coat hung on.
const IN := Vector2i(4, 15)


func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id == MAP:
		slices.add("plan_mine_heart", func() -> void:
			for cell in _feet():
				view.data.covered[cell] = true)


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id == MAP:
		slices.add("mine_heart", func() -> void:
			SingingCrystals.grow(view, Text.doc("mining")["heart"])
			for cell in _feet():
				block(view, cell))


## The cells they stand on, three for a great one.
static func _feet() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for told: Dictionary in Text.doc("mining")["heart"]["crystals"]:
		for x in ([-1, 0, 1] if told["piece"] in ["heart_1", "heart_2", "heart_3"] else [0]):
			out.append(Vector2i(floori(told["x"]) + x, floori(told["y"] - 0.01)))
	return out
