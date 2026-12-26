class_name RuinsLayer
extends MapLayer
## areas: travel field
## The old stone ruins in the open (Ruins, PIX-381): planned with the props, the
## crofts' among them (Landmarks), then stood among the actors as a house is;
## MapView's `plan_ruins` and `ruins` units. A map without any adds no node.

## How many a slice of the drawing sets up.
const A_SLICE := 12


func plan(view: MapView, slices: Slicer) -> void:
	slices.add("plan_ruins", func() -> void:
		var outdoor := view.data.style != "cave" and view.room.is_empty() and PunyTerrain.is_outdoor(view.data.grid)
		view.ruins.assign(Ruins.plan(view.data.grid) if outdoor else []))


func build(view: MapView, slices: Slicer) -> void:
	slices.add_each("ruins", ceili(view.ruins.size() / float(A_SLICE)), func(i: int) -> void:
		for one: Dictionary in view.ruins.slice(i * A_SLICE, (i + 1) * A_SLICE):
			if one["piece"] == Ruins.STONE:
				WoodsLayer.add_wood(view, Ruins.STONE, HouseArt.foot_of(Rect2i(one["cell"], Vector2i.ONE)))
			else:
				HouseArt.stand_on_row(view, one["piece"], one["cell"], one["wide"]))
