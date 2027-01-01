class_name SpoonSign
extends MapLayer
## areas: field travel +overworld*
## What the goblins of one small camp in the Reach put up once the spoons have gone
## home: a board by their fire, which E reads.

const MAP := "overworld"
## The camp, and how far round it the board may stand.
const CAMP := Vector2i(82, 42)
const META := "spoon_sign"


func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id != MAP or not Tales.told(SniktDinner.ID, GameState):
		return
	slices.add("plan_spoon_sign", func() -> void:
		for reach in range(3, 7):
			for at: Vector2i in [Vector2i(-reach, 1), Vector2i(reach, 1), Vector2i(-1, reach), Vector2i(-2, -reach)]:
				var cell := CAMP + at
				if view.data.is_walkable(cell) and not view.data.covered.has(cell) and not view.data.portals.has(cell) and Ways.kept_open(view.data, [cell], view.data.covered):
					view.data.covered[cell] = true
					view.bare[cell] = true
					view.set_meta(META, cell)
					return)


func build(view: MapView, slices: Slicer) -> void:
	slices.add("spoon_sign", func() -> void:
		if not view.has_meta(META):
			return
		var cell: Vector2i = view.get_meta(META)
		stand_on(view, WorldArt.sprite(DinnerStage.FAMILY, "sign_spoons"), cell, Vector2(8, 15))
		block(view, cell))
