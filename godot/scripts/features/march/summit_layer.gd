class_name SummitLayer
extends MapLayer
## areas: travel story night combat +summit*
## The mountain's top on its own map (MapView.SUMMIT): the painting of it
## (SummitView), what the old kings left standing there, and whoever they left
## tied to it (SummitBeast), until he isn't.


func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id == Ascent.ROAD:
		slices.add("plan_march_gate", MarchRoad.clear_ground.bind(view))


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id == Ascent.ROAD:
		slices.add("march_gate", MarchRoad.stand_gate.bind(view))
	if view.data.style == MapView.SUMMIT:
		slices.add("summit_ground", func() -> void: view.under.add_child(SummitView.new(view)))
		slices.add("summit_works", func() -> void: SummitView.on(view).raise())
	slices.add("march", March.set_out.bind(view))
