class_name CompanionRail
extends MapLayer
## areas: story field
## The rail Bram leaves by the road at Blackiron as he goes home. Three
## lengths of Shade's log fence, the ones his own fence in Pixelheim is
## built from, at elbow height, where `Company.mark` says; E leans on it.

const RAIL := [4304, 4305, 4306]


## Its ground kept clear while it may yet be put up under the hero's eyes.
func plan(view: MapView, slices: Slicer) -> void:
	if not _here(view) or not (Company.done(GameState.progression) or GameState.progression.companion == Company.WITH):
		return
	slices.add("plan_companion_rail", func() -> void:
		for cell in cells():
			view.bare[cell] = true
			if Company.done(GameState.progression):
				view.data.covered[cell] = true)


func build(view: MapView, slices: Slicer) -> void:
	if _here(view):
		slices.add("companion_rail", _stand.bind(view))


## As he goes home, wherever its map is drawn now: the hero's own, or one
## beside it (Neighbours); one still being drawn puts it up itself.
static func put_up(on: World) -> void:
	var views: Array[MapView] = [on.view]
	for beside: Dictionary in on.neighbours.drawn.values():
		if beside["state"] != "dropping" and beside["view"] != null:
			views.append(beside["view"])
	for view in views:
		if _here(view) and view.stand != null:
			_stand(view)


static func _here(view: MapView) -> bool:
	return view.data.id == Company.data()["mark"]["mapId"]


## The rail on its cells, once he has gone home, and once a drawing.
static func _stand(view: MapView) -> void:
	if not Company.done(GameState.progression) or view.has_meta(&"companion_rail"):
		return
	view.set_meta(&"companion_rail", true)
	for i in RAIL.size():
		var sprite := Sprite2D.new()
		sprite.centered = false
		sprite.texture = PunyProps.texture(RAIL[i])
		view.data.covered[cells()[i]] = true
		stand_on(view, sprite, cells()[i], Vector2(0, TILE - sprite.texture.get_height()))
		block(view, cells()[i])


static func cells() -> Array[Vector2i]:
	var left: Dictionary = Company.data()["mark"]
	var out: Array[Vector2i] = []
	for i in RAIL.size():
		out.append(Vector2i(int(left["x"]) + i, int(left["y"])))
	return out
