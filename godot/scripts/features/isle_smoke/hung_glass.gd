class_name HungGlass
## areas: travel town
## The hero's own glass where it hangs away from the island (Glass.PLACES): by their
## front door, and off Saltmere's jetty as Ola's float; each with its light at night.
## The mast's is the boat's.

const NAME := "hung_glass"
## Ola's, on the water by the jetty: the middle of it, in Saltmere's cells.
const FLOAT := Vector2(34.4, 33.1)

## How near one hears it, in pixels.
const HEARD := 130.0


## Put up on the hero's map as they have it, asked each second.
static func keep(world: World) -> void:
	var place: String = {"town": "door", "saltmere": "ola"}.get(world.map.id, "")
	var old := world.view.actors.get_node_or_null(NAME) if place != "" else null
	var row := Glass.at(GameState.settlement.glass, place) if place != "" else {}
	var at := _spot(place)
	if old != null and old.get_meta("row") == [row, at]:
		_sing(world, row, at)
		return
	if old != null:
		old.free()
	if row.is_empty():
		return
	var root := Node2D.new()
	root.name = NAME
	root.set_meta("row", [row, at])
	root.add_to_group("decor")
	root.position = at
	var up := 33.0 if place == "door" else 0.0
	if place == "door":
		for bar: Rect2 in [Rect2(-7, -up - 1, 8, 1), Rect2(-7, -up - 3, 1, 6)]:
			var iron := ColorRect.new()
			iron.color = Color("3f364c")
			iron.position = bar.position
			iron.size = bar.size
			root.add_child(iron)
	var piece := GlassArt.hung(row, 3 if place == "door" else 0)
	piece.position.y = -up if place == "door" else -7.0
	root.add_child(piece)
	root.add_child(Lights.make(Vector2(0, -up + 8.0), 60.0, Glass.light(row), Lights.LAMP_ENERGY, false))
	world.view.actors.add_child(root)
	if place == "ola" and not GameState.settings.reduce_motion:
		var bobs := piece.create_tween().set_loops()
		bobs.tween_property(piece, "position:y", -5.0, 1.3).set_trans(Tween.TRANS_SINE)
		bobs.tween_property(piece, "position:y", -7.0, 1.3).set_trans(Tween.TRANS_SINE)


## On a windy night it rings, for whoever is near: one note, its own, low for a wide one.
static func _sing(world: World, row: Dictionary, at: Vector2) -> void:
	var steps: float = GameState.world.steps
	var blows := Weather.season_wind(world.map) > 0.2 or Weather.rain_at(steps) > 0.0
	if blows and DayNight.is_night(steps) and int(GameClock.played()) % 7 == 0 and world.player.position.distance_to(at) < HEARD:
		Sound.play("crystal", false, clampf(1.9 - float(row["r"]) / 28.0, 0.7, 1.7), -16.0)


## The ground under it, in the map's pixels: right of the door, on the wall's foot (the
## house's own sign hangs on the left).
static func _spot(place: String) -> Vector2:
	if place == "ola":
		return FLOAT * MapView.TILE
	return Vector2(GameState.household.door() * MapView.TILE) + Vector2(MapView.TILE + 9, MapView.TILE + 1)
