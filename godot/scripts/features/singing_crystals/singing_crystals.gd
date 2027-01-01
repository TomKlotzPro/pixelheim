class_name SingingCrystals
extends Node2D
## areas: dungeon +shafts*
## The west gallery's seven crystals (tools/hand/singers.py): each wakes and
## sounds its note when the hero passes, strikes it or lays a hand on it, the
## big ones low. With all seven awake they play it back, their light goes
## round the hall in specks (shaders/hall_stars.gdshader), and they sing on by
## themselves until the hero leaves the floor.

const SAID := "said:singing_crystals"
## How near the hero wakes one, how much further off it is ready to sound
## again, and how thick it is to a blow, in pixels.
const NEAR := 30.0
const AGAIN := 8.0
const THICK := 14.0
## Seconds the light takes up one, a flash to go, before they play it back,
## from one of its notes to the next, and for the specks to come.
const WAKES := 0.7
const FLASH := 1.3
const BEFORE := 1.1
const BEAT := 0.16
const COMES := 2.5
## Its light awake, and what a flash adds.
const ENERGY := 0.6
const FLASHES := 0.5
const LOUD := -4.0
const SOFT := -15.0
## The hall the specks go round, in cells about its middle.
const HALL := Vector2i(20, 16)

## Each: its foot, its note (Sound.play's tuning), whether it's awake, how
## far its light is up, its flash, and whether the hero has gone from it.
class Singer:
	var at: Vector2
	var note: float
	## A great one wakes from further off.
	var near := NEAR
	var awake := false
	var glow := 0.0
	var flash := 0.0
	var ready := true
	var shows: ShaderMaterial
	var light: PointLight2D

var words := {}
var singers: Array[Singer] = []
## Seconds since the seventh woke, under 0 before.
var sung := -1.0
var _stars: ShaderMaterial
var _played := 0
var _next := 0.0
var _dice := RandomNumberGenerator.new()


func _init(laid: Dictionary) -> void:
	words = laid
	name = "singing_crystals"
	position = Vector2(laid["x"], laid["y"]) * MapView.TILE
	_dice.seed = 7


## The crystals `laid` says, on `on`, all dark.
static func grow(on: MapView, laid: Dictionary) -> void:
	var out := SingingCrystals.new(laid)
	on.dungeon_objects.add_child(out)
	var colours := PackedVector3Array()
	for told: Dictionary in laid["crystals"]:
		var one := Singer.new()
		one.at = Vector2(told["x"], told["y"]) * MapView.TILE
		one.note = told["note"]
		one.near = told.get("near", NEAR)
		var art: String = told.get("art", DungeonArt.MORE)
		var body := WorldArt.sprite(art, told["piece"])
		body.position = one.at
		body.add_to_group("decor")
		on.actors.add_child(body)
		var inside := WorldArt.sprite(art, told["piece"])
		inside.texture = WorldArt.texture(art, told["piece"], 1)
		one.shows = ShaderMaterial.new()
		one.shows.shader = preload("res://shaders/crystal_light.gdshader")
		one.shows.set_shader_parameter("tall", float(WorldArt.size(art, told["piece"]).y))
		inside.material = one.shows
		body.add_child(inside)
		var colour := Color(String(told["colour"]))
		one.light = Lights.make(one.at - out.position - Vector2(0, 14), told["reach"], colour, ENERGY)
		one.light.remove_from_group("lights")
		out.add_child(one.light)
		colours.append(Vector3(colour.r, colour.g, colour.b))
		out.singers.append(one)
	out._light_hall(on, colours)
	out.show_it()


## The specks' own canvas, over whoever stands in the hall, dark for now.
func _light_hall(on: MapView, colours: PackedVector3Array) -> void:
	var from := Vector2i(position / MapView.TILE) - HALL / 2
	var open := Image.create_empty(HALL.x, HALL.y, false, Image.FORMAT_L8)
	for y in HALL.y:
		for x in HALL.x:
			var cell := from + Vector2i(x, y)
			if String(on.data.grid.get(cell, "wall")) not in ["wall", "lamp"] or DungeonLook.is_face(on.data, cell):
				open.set_pixel(x, y, Color.WHITE)
	_stars = ShaderMaterial.new()
	_stars.shader = preload("res://shaders/hall_stars.gdshader")
	_stars.set_shader_parameter("hall", ImageTexture.create_from_image(open))
	_stars.set_shader_parameter("cells", Vector2(HALL))
	_stars.set_shader_parameter("colours", colours)
	var size := Vector2(HALL * MapView.TILE)
	var canvas := Polygon2D.new()
	canvas.polygon = [-size / 2.0, Vector2(size.x, -size.y) / 2.0, size / 2.0, Vector2(-size.x, size.y) / 2.0]
	canvas.position = Vector2((from + HALL / 2) * MapView.TILE)
	canvas.material = _stars
	canvas.z_index = 1
	on.actors.add_child(canvas)


func awake() -> int:
	return singers.filter(func(one: Singer) -> bool: return one.awake).size()


func _process(delta: float) -> void:
	var world := get_tree().current_scene as World
	if world != null and world.player != null:
		live(delta, world.player.global_position, world)


## `delta` seconds on, the hero `at` a spot.
func live(delta: float, at: Vector2, world: World = null) -> void:
	for one in singers:
		var off := one.at.distance_to(at)
		if off < one.near and one.ready:
			ring(one, world)
		elif off > one.near + AGAIN:
			one.ready = true
		one.glow = move_toward(one.glow, 1.0 if one.awake else 0.0, delta / WAKES)
		one.flash = move_toward(one.flash, 0.0, delta / FLASH)
	if sung >= 0.0:
		sung += delta
		_sing()
	show_it()


## `one` sounds, awake from then on: struck, touched or passed.
func ring(one: Singer, world: World = null) -> void:
	one.ready = false
	one.awake = true
	_sound(one, LOUD)
	if awake() == singers.size() and sung < 0.0:
		sung = 0.0
		if world != null:
			world.messages.log_here(words["all"])
	elif world != null and not GameState.has_seen(SAID):
		GameState.mark_seen(SAID)
		world.messages.log_here(words["first"])


func _sound(one: Singer, db: float) -> void:
	one.flash = 1.0 if db == LOUD else 0.5
	Sound.play("crystal", false, one.note, db)


## All seven awake: they play it back from the lowest up, then now and then
## one of them sings, softly.
func _sing() -> void:
	if _played < singers.size():
		if sung > BEFORE + _played * BEAT:
			_sound(singers[_played], LOUD)
			_played += 1
			_next = sung + 3.0
	elif sung > _next:
		_sound(singers[_dice.randi() % singers.size()], SOFT)
		_next = sung + _dice.randf_range(1.2, 3.6)


func show_it() -> void:
	for one in singers:
		one.shows.set_shader_parameter("glow", one.glow)
		one.shows.set_shader_parameter("flash", one.flash)
		one.light.energy = one.glow * (ENERGY + FLASHES * one.flash)
	_stars.set_shader_parameter("there", clampf((sung - BEFORE) / COMES, 0.0, 1.0))


## The one within E's reach of `at`, null for none.
func beside(at: Vector2) -> Singer:
	for one in singers:
		if one.at.distance_to(at) < NEAR:
			return one
	return null


## For the report: how many are awake, and whether they sing.
func describe() -> String:
	return "%d of %d%s" % [awake(), singers.size(), " singing" if sung >= 0.0 else ""]
