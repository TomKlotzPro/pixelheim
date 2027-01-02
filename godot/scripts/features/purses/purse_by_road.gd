class_name PurseByRoad
extends MapLayer
## areas: travel story +saltmere* +blackiron* +mirefen* +deepwood* +greyhold* +frostgate*
## The purse of the day by a road (Purses), lying where nothing grows.

const ART := "pouch"
const NODE := "purse_by_road"

## The harness's own, there whatever the day.
static var asked := ""


func plan(view: MapView, slices: Slicer) -> void:
	slices.add("purse_ground", func() -> void:
		for purse: Dictionary in Purses.data()["purses"]:
			if purse["mapId"] == view.data.id:
				view.bare[cell_of(purse)] = true)


func build(view: MapView, slices: Slicer) -> void:
	slices.add("purse_by_road", func() -> void: lay(view))


static func cell_of(purse: Dictionary) -> Vector2i:
	return Vector2i(int(purse["x"]), int(purse["y"]))


## Put there, or taken away, as Purses has it now.
static func lay(view: MapView) -> void:
	var there := view.actors.get_node_or_null(NODE)
	var purse := Purses.lies(view.data.id, GameState, asked)
	if (there != null) == not purse.is_empty():
		return
	if there != null:
		there.name = NODE + "_gone"
		there.queue_free()
		return
	var sprite := WorldArt.sprite("things", ART)
	sprite.name = NODE
	sprite.position = MapView.center(cell_of(purse))
	sprite.add_to_group("decor")
	view.actors.add_child(sprite)
