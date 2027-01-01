class_name BakeryTable
extends MapLayer
## areas: town story
## What One Night Off leaves in front of the bakery: a table and two chairs, pulled
## close, and the goose loaf varnished in the window. The morning it happened the
## sisters sleep there; one morning in seven they have breakfast at it. Whoever is
## at the table isn't at her counter (`placed`).

const ART := "tale_bakery"
const GROUP := &"bakery_table"
const PARASOL := "parasol"
const CELL := Vector2i(93, 33)
const WINDOW := Vector2(1390, 456)
## One day in so many, and the hour they get up from it.
const EVERY := 7
const ON := 2
const NOON := 12 * 60
const EVENING := 20 * 60
const FPS := {"table_both": 2.0, "table_asleep": 0.7, "table": 1.0}
const SISTERS: Array[String] = ["odette", "perrine"]


## The piece that stands there now, "" before the tale is told (its scene lays its own).
static func now() -> String:
	if not Tales.told(BakeryNight.TALE, GameState):
		return ""
	var day := Gathering.day_of(GameState.world.steps)
	var minute := DayNight.minute_of(GameState.world.steps)
	if day == int(Tales.kept(BakeryNight.TALE, "told_day", GameState, -1)) and minute >= DayNight.MORNING_MINUTE and minute < EVENING:
		return "table_asleep"
	return "table_both" if posmod(day, EVERY) == ON and minute >= DayNight.MORNING_MINUTE and minute < NOON else "table"


static func cells() -> Rect2i:
	return Rect2i(CELL - Vector2i(1, 0), Vector2i(3, 1))


## `folk` of map `map_id` without the two while they are at their table, nor Odette
## twice on market day.
static func placed(folk: Array, map_id: String) -> Array:
	if map_id != "town":
		return folk
	var away: Array[String] = []
	if Tales.beat(BakeryNight.TALE, GameState).get("id", "") == "breakfast" or now() in ["table_asleep", "table_both"]:
		away = SISTERS
	elif folk.any(func(npc: Dictionary) -> bool: return npc["id"] == "market_odette"):
		away = ["odette"]
	return folk.filter(func(npc: Dictionary) -> bool: return npc["id"] not in away)


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id == "town":
		slices.add("bakery_table", func() -> void: lay(view))


## The parasol somebody puts up over the table when it rains.
static func shelter(view: MapView) -> void:
	var over := view.actors.get_node_or_null(PARASOL) as Sprite2D
	if over != null:
		over.visible = Weather.rain_at(GameState.world.steps) > 0.0


## The table as it is now, in place of what stood there.
static func lay(view: MapView) -> void:
	for node in view.actors.get_children():
		if node.is_in_group(GROUP):
			node.free()
	var piece := now()
	if piece == "":
		return
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = WorldArt.frames(ART, piece, FPS[piece])
	sprite.centered = false
	stand_on(view, sprite, CELL, Vector2(12, 15) - WorldArt.foot(ART, piece)).add_to_group(GROUP)
	if not GameState.settings.reduce_motion:
		sprite.play()
	# Behind them, and open while it rains (`shelter`).
	var over := WorldArt.sprite(ART, PARASOL)
	over.name = PARASOL
	over.material = MapLayer.see_through_material()
	over.position = (Vector2(CELL) * TILE + Vector2(12, 11)).round()
	over.add_to_group(GROUP)
	view.actors.add_child(over)
	shelter(view)
	var goose := Sprite2D.new()
	goose.texture = WorldArt.texture(ART, "goose")
	goose.centered = false
	var at := Vector2i(WINDOW / TILE) + Vector2i.DOWN
	stand_on(view, goose, at, WINDOW - Vector2(at * TILE) - WorldArt.foot(ART, "goose")).add_to_group(GROUP)
	for x in range(cells().position.x, cells().end.x):
		block(view, Vector2i(x, CELL.y)).add_to_group(GROUP)
