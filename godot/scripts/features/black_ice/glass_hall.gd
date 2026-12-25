class_name GlassHall
extends Node2D
## areas: dungeon combat +icecave*
## Rimefang's hall in the second half of its fight, and its bed ever after.
## « The glass hall frosts over! »: from its roar on, black ice runs across
## the hall in bands (depths.json, the floor's `bands`), told on the ground
## `bandsTell` seconds first. Whoever steps on one slides (BlackIce), Rimefang
## too: across a band a hero is out of its charge's way before it lands, down
## one a blow sends it into the column at the end (Enemy.crash). Between the
## bands lies ice that holds; the fight given up, all of it does again.
## Nothing of it is saved.
##
## Beaten, it stands down (combat.json's `yields`): the lantern it slept
## round goes home, and it sleeps in its nest round the stub of candle the
## hero lit from it, on this visit and every later one.

## Its nest, and the candle by its nose, in pixels.
const NEST := Vector2(28.5, 13.4) * 16.0
const CANDLE := Vector2(-24, 9)
const SNORE := Vector2(-20, -26)
const CRAWL_S := 1.4

var view: MapView
var world: World
## The cells the bands lie on, and how they stand: "" firm, "told", "black".
var cells: Array[Vector2i] = []
var stands := ""
var asleep := false
var _drake: Enemy
## Where it was last seen: it crawls to its nest from there.
var _lay := NEST
var _marks: Array[Polygon2D] = []
var _turning: Tween


func _init(of_view: MapView) -> void:
	view = of_view
	name = "glass_hall"
	cells = bands_of(view.data)
	if boss() in GameState.progression.hunted:
		_sleep(false)


func boss() -> String:
	return Depths.floor_of(view.data.id)["boss"]


## The cells of `map` its bands turn: ice that holds, never a column.
static func bands_of(map: MapData) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for band: Dictionary in Depths.floor_of(map.id)["bands"]:
		for y in int(band["h"]):
			for x in int(band["w"]):
				var cell := Vector2i(int(band["x"]) + x, int(band["y"]) + y)
				if map.tile_at(cell) == "ice" and cell not in out:
					out.append(cell)
	return out


## `of` turned to black ice, or back to ice that holds.
static func turn(map: MapData, of: Array[Vector2i], black: bool) -> void:
	for cell in of:
		map.grid[cell] = BlackIce.TILE_ID if black else "ice"


func _physics_process(_delta: float) -> void:
	if world == null:
		world = get_tree().current_scene as World
	# Drawn ahead, or already left.
	if world == null or world.view != view or asleep:
		return
	if boss() in GameState.progression.hunted:
		_firm()
		_sleep(not GameState.settings.reduce_motion)
		return
	if not is_instance_valid(_drake):
		for mob: Enemy in get_tree().get_nodes_in_group("mobs"):
			if mob.fighter.get("named", "") == boss():
				_drake = mob
		return
	_lay = _drake.global_position
	var raging: bool = _drake.hunting and not _drake.dying and (_drake.brain as EliteBrain).acted
	if raging and stands == "":
		_tell()
	elif not raging and stands != "":
		_firm()


## Where the black ice will run, told as a blow is.
func _tell() -> void:
	stands = "told"
	var seconds := float(Depths.floor_of(view.data.id)["bandsTell"])
	for band: Dictionary in Depths.floor_of(view.data.id)["bands"]:
		var lies := Rect2(float(band["x"]), float(band["y"]), float(band["w"]), float(band["h"]))
		var from := Vector2(lies.position.x, lies.get_center().y) * MapView.TILE
		_marks.append(Telegraph.mark(world, Telegraph.band(from, from + Vector2.RIGHT, lies.size.x * MapView.TILE, lies.size.y * MapView.TILE), seconds, Callable(), _marks.is_empty(), true))
	_turning = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_turning.tween_interval(seconds)
	_turning.tween_callback(_freeze)


func _freeze() -> void:
	stands = "black"
	_marks.clear()
	turn(view.data, cells, true)
	view.frozen.set_shader_parameter("glaze_map", DungeonLayer.ice_mask(view.data, [BlackIce.TILE_ID]))
	Sound.play("cast_ice")
	world.camera_rig.shake(3.0, 0.3)


## The hall as it was: the fight is over, or given up.
func _firm() -> void:
	if stands == "":
		return
	stands = ""
	_turning.kill()
	for mark: Variant in _marks:
		Telegraph.cancel(mark)
	_marks.clear()
	turn(view.data, cells, false)
	view.frozen.set_shader_parameter("glaze_map", null)


## Asleep in its nest, `crawls` there from where it stood down, the candle
## burning by its nose.
func _sleep(crawls: bool) -> void:
	asleep = true
	var candle := Sprite2D.new()
	candle.texture = BossRoomArt.texture("candle")
	candle.position = NEST + CANDLE
	candle.material = Lights.unshaded()
	add_child(candle)
	var glow := Sprite2D.new()
	glow.texture = Lights.glow_texture(34, Lights.FIRE, 0.4, 6, true)
	glow.material = Lights.glow()
	glow.position = Vector2(0, -3)
	candle.add_child(glow)
	candle.add_child(Lights.make(Vector2(0, -3), 110.0, Lights.FIRE, 0.8, true))
	var bed := Node2D.new()
	bed.position = _lay if crawls else NEST
	bed.add_child(EnemyDrawing.sleeper(boss(), "left"))
	bed.add_child(EnemyDrawing.sleep_cue(SNORE))
	add_child(bed)
	if crawls:
		bed.create_tween().tween_property(bed, "position", NEST, CRAWL_S).set_trans(Tween.TRANS_SINE)


## The report's glasshall=.
func describe() -> String:
	if asleep:
		return "asleep"
	var said := "firm" if stands == "" else "%s %d" % [stands, cells.size()]
	return said + (" crashed %d" % _drake.crashes if is_instance_valid(_drake) else "")
