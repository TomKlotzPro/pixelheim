class_name GlassHall
extends SecondHalf
## areas: dungeon combat +icecave*
## Rimefang's hall in the second half of its fight, and its bed ever after.
## « The glass hall frosts over! »: from its roar on, black ice runs across
## the hall in bands (depths.json, the floor's `bands`), told on the ground
## `bandsTell` seconds first. Whoever steps on one slides (BlackIce), Rimefang
## too: across a band a hero is out of its charge's way before it lands, down
## one a blow sends it into the column at the end (EnemyWounds.crash). Between the
## bands lies ice that holds; the fight given up, all of it does again.
## Nothing of it is saved.
##
## Beaten, it stands down (combat.json's `yields`): the lantern it slept
## round goes home, and it sleeps round the stub of candle the hero lit from
## it, on this visit and every later one.

## Its bed before the ribs, and the candle between its paws, in pixels: just
## where it held the lantern the hero took home.
const NEST := Vector2(26.75, 14.9) * 16.0
const CANDLE := Vector2(24, 4)
const SNORE := Vector2(-22, -38)
## The picture of its fall it sleeps in: curled up.
const LIES := 5
const FREE := "bosses/rimefang_free"
## Paler than a fire: in its orange a white wyrm lay there brown as a boulder.
const CANDLELIGHT := Color(1.0, 0.88, 0.7)

## The cells the bands lie on, and how they stand: "" firm, "told", "black".
var cells: Array[Vector2i] = []
var stands := ""
var asleep := false
## Where it was last seen: it crawls to its bed from there.
var _lay := NEST
var _marks: Array[Polygon2D] = []
var _turning: Tween


func _init(of_view: MapView) -> void:
	super(of_view)
	name = "glass_hall"
	cells = bands_of(view.data)
	if boss() in GameState.progression.hunted:
		_sleep(false)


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


func _physics_process(delta: float) -> void:
	if asleep:
		return
	super(delta)
	if is_instance_valid(foe):
		_lay = foe.global_position
	if world != null and world.view == view and boss() in GameState.progression.hunted:
		_sleep(not GameState.settings.reduce_motion)


## Where the black ice will run, told as a blow is.
func _begin() -> void:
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


func _end() -> void:
	stands = ""
	_turning.kill()
	for mark: Variant in _marks:
		Telegraph.cancel(mark)
	_marks.clear()
	turn(view.data, cells, false)
	view.frozen.set_shader_parameter("glaze_map", null)


## Asleep in its bed, the candle burning by its nose. `walks` there from where
## it stood down and curls up on it: curled up already, it slid the length of
## its hall.
func _sleep(walks: bool) -> void:
	asleep = true
	var candle := WorldArt.sprite(DungeonArt.MORE, "candle")
	candle.position = NEST + CANDLE + Vector2(0, 5)
	candle.material = Lights.unshaded()
	var glow := Sprite2D.new()
	glow.texture = Lights.glow_texture(34, Lights.FIRE, 0.4, 6, true)
	glow.material = Lights.glow()
	glow.position = Vector2(0, -8)
	candle.add_child(glow)
	candle.add_child(Lights.make(Vector2(0, -8), 64.0, CANDLELIGHT, 0.5, true))
	var bed := Node2D.new()
	bed.position = _lay if walks else NEST
	var wyrm := EnemyDrawing.sleeper(boss(), "left", LIES, FREE)
	bed.add_child(wyrm)
	add_child(bed)
	add_child(candle)
	var snores := func() -> void: bed.add_child(EnemyDrawing.sleep_cue(SNORE))
	if not walks:
		snores.call()
		return
	var step := FigureArt.walk_of({"sheet": FREE})
	wyrm.play("walk_left" if NEST.x < _lay.x else "walk_right")
	var home := bed.create_tween()
	home.tween_property(bed, "position", NEST, _lay.distance_to(NEST) / (float(step["stride"]) * float(step["fps"])))
	home.tween_callback(wyrm.play.bind("death_left"))
	home.tween_interval(1.0)
	home.tween_callback(snores)


## The report's glasshall=.
func describe() -> String:
	if asleep:
		return "asleep"
	var said := "firm" if stands == "" else "%s %d" % [stands, cells.size()]
	return said + (" crashed %d" % foe.wounds.crashes if is_instance_valid(foe) else "")
