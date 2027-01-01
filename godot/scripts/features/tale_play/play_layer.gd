class_name PlayLayer
extends MapLayer
## areas: town rooms +town-age*
## What the play leaves standing: its stage on an evening it is given (PlayStage),
## and before the playhouse's door, for good, the bill with the goose at the top.

const BILL := Vector2i(100, 19)


static func billed(map_id: String) -> bool:
	return map_id == "town" and PlayNight.given(GameState) > 0


func plan(view: MapView, slices: Slicer) -> void:
	if billed(view.data.id):
		slices.add("plan_play", func() -> void:
			view.data.covered[BILL] = true
			for down in 3:
				view.solid_scatter.erase(BILL + Vector2i.DOWN * down)
				view.bare[BILL + Vector2i.DOWN * down] = true)


func build(view: MapView, slices: Slicer) -> void:
	if billed(view.data.id):
		slices.add("decor_play", func() -> void:
			stand_on(view, WorldArt.sprite(PlayStage.FAMILY, "bill"), BILL, Vector2(8, 14))
			var lit := WorldArt.sprite(PlayStage.FAMILY, "bill", true)
			lit.material = Lights.unshaded()
			stand_on(view, lit, BILL, Vector2(8, 14))
			block(view, BILL))
	elif view.data.id == PlayNight.ROOM and PlayNight.on(GameState):
		slices.add("decor_play", func() -> void:
			var stage := PlayStage.new()
			stage.closed = 1.0 if PlayNight.waits(GameState) else 0.0
			view.actors.add_child(stage))
