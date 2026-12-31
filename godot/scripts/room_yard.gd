class_name RoomYard
extends Node2D
## areas: rooms +town_house*
## The ground round a room, its roof and its walls cut away: it stood in a flat
## black hole, half the screen of it. Now its yard lies there, half seen: the
## grass and the way to its door (the snow, a court, the rock), a few of the
## house's things against its walls, the hour on them and the rain or the snow
## falling; going to the dark by steps the farther it lies. What is where is
## data (interiors.json, each room's `yard`): its `land`, the `paving` of the
## way to its door by the town's age (as Streets' `from`), a `court` (its look
## and the cells it covers), and its `things`, each by its foot, in cells.

## The lands a yard may lie in, by their rows of the ground's inks
## (meadow.gdshaderinc's LAND_*); and the rock Morvax's forge is cut in.
const LANDS := {"grass": 0, "mire": 5, "snow": 6, "ash": 7, "mine": 13, "wood": 14, "rock": -1}
const ROCK := "res://assets/world/forge_rock.png"
## The light on that rock, at every hour the same: no day comes down there.
const ROCK_LIGHT := Color(0.72, 0.65, 0.62)
## How far it goes on past the room's map, in cells: past what is still seen.
const REACH := 9
## What the walls take of their map's edge, in pixels: left, top, right and
## bottom of the shell's own outline (tools/hand/rooms.py).
const WALLS := [24, -9, 24, 21]
## How thick the dusk over it is by the walls, 0..1: the room is the bright
## place of the picture at every hour. Pale stone and snow take more of it
## (a yard's own `dusk`).
const DUSK := 0.54
## Its colour: the blue of what is out of the light, and the night the
## village burned.
const BLUE := Vector3(0.065, 0.095, 0.225)
const BURNING := Vector3(0.24, 0.075, 0.07)
## The light that falls from its door at night, how far.
const DOOR_REACH := 72.0
## The radius of a corner that cuts one cell off a room's floor.
const CUT := MapView.TILE / 0.586
## How the way to a door wears the grass, and round its step.
const TRODDEN := 3.2
const STEP := 5.0

## What draws the dusk and the weather over it.
var dusk: ShaderMaterial
var _fallen: PointLight2D
## Whether anyone keeps a light in the room, to fall from its door.
var tended := true
## The hour's light on it, and the room's own that the canvas lays on it.
var _hour := Color.WHITE
var _within := Color.WHITE


## The yard of a room `size` cells large, as its layout has it (`plan`), its
## `corners` cut by so many cells (Homes): the shade at its foot goes round them.
static func round_room(size: Vector2i, plan: Dictionary, corners := 0) -> RoomYard:
	var yard := RoomYard.new()
	var corner := -Vector2.ONE * REACH * MapView.TILE
	var whole := Vector2(size * MapView.TILE) - corner * 2.0
	var land := ShaderMaterial.new()
	land.shader = preload("res://shaders/room_yard.gdshader")
	for sheet: String in Meadow.SHEETS:
		land.set_shader_parameter(sheet, load(Meadow.SHEETS[sheet]))
	land.set_shader_parameter("map_origin", corner)
	land.set_shader_parameter("meadow_pixels", whole)
	land.set_shader_parameter("land", LANDS[plan["land"]])
	if plan["land"] == "rock":
		land.set_shader_parameter("rock", load(ROCK))
	land.set_shader_parameter("year_life", plan["land"] == "grass")
	land.set_shader_parameter("paved_life", plan.has("paving") or plan.has("court"))
	GroundPlans.lay(land, {"meadow": _grown(size, plan), "paved": _paved(size, plan)})
	yard.add_child(_laid(corner, whole, land))
	yard.dusk = ShaderMaterial.new()
	yard.dusk.shader = preload("res://shaders/room_dusk.gdshader")
	yard.dusk.set_shader_parameter("corner", corner)
	yard.dusk.set_shader_parameter("dusk", float(plan.get("dusk", DUSK)))
	yard.dusk.set_shader_parameter("walls", Vector4(WALLS[0], WALLS[1], size.x * MapView.TILE - WALLS[2], size.y * MapView.TILE - WALLS[3]))
	if corners > 0:
		yard.dusk.set_shader_parameter("bend", minf(corners * CUT + WALLS[0], (size.y * MapView.TILE - WALLS[1] - WALLS[3]) / 2.0))
	yard.dusk.set_shader_parameter("dark", Vector3(MapView.DARK.r, MapView.DARK.g, MapView.DARK.b))
	yard.add_child(_laid(corner, whole, yard.dusk))
	var step := Vector2(_door(size, plan).x, size.y) * MapView.TILE - Vector2(0.0, WALLS[3])
	yard.dusk.set_shader_parameter("door", Vector3(step.x, step.y, DOOR_REACH))
	yard._fallen = Lights.make(step, DOOR_REACH, Lights.LAMP, Lights.LAMP_ENERGY, false, Lights.spill())
	yard._fallen.range_item_cull_mask = Lights.YARD
	yard.add_child(yard._fallen)
	return yard


static func _laid(corner: Vector2, whole: Vector2, material: ShaderMaterial) -> ColorRect:
	var rect := ColorRect.new()
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.position = corner
	rect.size = whole
	rect.material = material
	rect.light_mask = Lights.YARD
	return rect


## The family of our own drawings a thing of it is of.
static func family(thing: String) -> String:
	return "nature" if WorldArt.has("nature", thing) else "things"


## Stands `thing` in it, under the dusk.
func stand(thing: Node2D) -> void:
	add_child(thing)
	move_child(thing, 1)


## Its door, in cells: every room's is in the middle of its front wall's
## ninth, but the castle's (`door`), and the animals', which has none: theirs
## is said to be where nobody sees it.
static func _door(size: Vector2i, plan: Dictionary) -> Vector2:
	return Vector2(float(plan.get("door", 8)) + 0.5, size.y - 1.5)


## How its grass stands (Meadow), worn along the way to the door.
static func _grown(size: Vector2i, plan: Dictionary) -> Image:
	var image := Meadow.blank(size + Vector2i.ONE * REACH * 2)
	Meadow.ease_out(image)
	var door := (_door(size, plan) + Vector2.ONE * REACH) * Meadow.FINE
	Meadow.tread(image, [door, Vector2(door.x, image.get_height())], 1, TRODDEN, 0.6)
	Meadow.tread(image, [door, door + Vector2(0.0, 5.0)], 1, STEP, 0.0)
	return image


## Which paving lies on each of its cells: the court's, and the way's to the
## door, worn; in their joints the snow or the grass.
static func _paved(size: Vector2i, plan: Dictionary) -> Image:
	var image := Image.create(size.x + REACH * 2, size.y + REACH * 2, false, Image.FORMAT_RGB8)
	var joints := 2 if plan["land"] == "snow" else 1
	if plan.has("court"):
		var over: Array = plan["court"]
		image.fill_rect(Rect2i(int(over[1]) + REACH, int(over[2]) + REACH, int(over[3]), int(over[4])), Color8(Streets.LOOKS.find(over[0]) + 1, 0, joints))
	var look := Streets.look_at({"from": plan.get("paving", {})}, GameState.town_tier())
	if look != "":
		var door := _door(size, plan)
		image.fill_rect(Rect2i(Vector2i(door.floor()) + Vector2i.ONE * REACH, Vector2i(1, REACH + 2)), Color8(Streets.LOOKS.find(look) + 1, 1, joints))
	return image


## The `hour` on it (LightRig), `within` the room's own light, that the
## canvas lays on it; and what falls or flies there, how much of each, 0..1:
## `rain`, a storm's `gale`, `snow`, `fireflies`.
func shine(hour: Color, within: Color, air: Dictionary) -> void:
	_hour = hour
	_within = within
	flash(Color.BLACK)
	var lit := (1.0 if hour == ROCK_LIGHT else Lights.darkness(hour)) * float(tended)
	_fallen.set_meta("energy", Lights.LAMP_ENERGY * lit)
	dusk.set_shader_parameter("door_lit", lit)
	dusk.set_shader_parameter("light", Vector3(hour.r, hour.g, hour.b))
	for what: String in air:
		dusk.set_shader_parameter(what, air[what])


## A strike's light on it (Storm), over the hour's.
func flash(sky: Color) -> void:
	modulate = Color((_hour.r + sky.r) / _within.r, (_hour.g + sky.g) / _within.g, (_hour.b + sky.b) / _within.b)
