class_name WatchFloor
extends Node2D
## areas: dungeon +cellars*
## The picture in the crypt's floor (tools/hand/watch_floor.py): the garrison
## round its keep, laid in small stones, grey under fifty years of dust, an
## oil lamp by each. A step on a face lights its lamp, which clears it
## (shaders/watch_floor.gdshader); with the twelfth the keep's own lamp
## burns, and for a breath the whole watch stands round the hero. Lit once,
## it stays lit (SEEN).

## Half the picture, in pixels.
const HALF := Vector2(92, 57)
## Who stands at each lamp and which way they face, from the north as the
## sun goes: as the picture has them.
const WATCH: Array[Array] = [["crowd_draper", "down"], ["guard", "down"], ["crowd_player", "left"], ["crowd_elder", "left"], ["dog", "left"], ["crowd_baker", "up"],
	["mason_pell", "up"], ["crowd_reader", "up"], ["crowd_grey", "right"], ["crowd_fisher", "right"], ["smuggler", "right"], ["crowd_carrier", "down"]]
const SEEN := "said:watch_floor"
const FIRST := "said:watch_floor_first"
## Seconds a face takes to clear, from one of the watch to the next, for one
## to come or go, and that they all stand.
const CLEARS := 1.1
const AFTER := 0.12
const COMES := 0.7
const STANDS := 5.0
## The light three lamps give together, and how far it reaches; how far the
## keep's own does.
const ENERGY := 0.62
const REACH := 62.0
const HEART := 78.0
const FLAMES := 8.0

var view: MapView
var words := {}
var lit: Array[bool] = []
## How far each face is cleared, and the keep.
var cleared := PackedFloat32Array()
var keep := 0.0
## Seconds since the watch came to stand, under 0 while it doesn't.
var stood := -1.0
var picture: Sprite2D
var _lamps: Array[Sprite2D] = []
var _lights: Array[PointLight2D] = []
var _heart: PointLight2D
var _watch: Array[AnimatedSprite2D] = []
var _clock := 0.0


func _init(of: MapView, laid: Dictionary) -> void:
	view = of
	words = laid
	name = "watch_floor"
	position = Vector2(laid["x"], laid["y"]) * MapView.TILE
	cleared.resize(WATCH.size())
	lit.resize(WATCH.size())
	for quarter in 4:
		var light := Lights.make(_round(45.0 + quarter * 90.0, 0.8), REACH, Lights.CANDLE, ENERGY)
		light.remove_from_group("lights")
		add_child(light)
		_lights.append(light)
	_heart = Lights.make(Vector2(0, -16), HEART, Lights.LAMP, ENERGY)
	_heart.remove_from_group("lights")
	add_child(_heart)


## The picture and its lamps, on `on`: all lit where they have been.
static func lay(on: MapView, laid: Dictionary) -> void:
	var out := WatchFloor.new(on, laid)
	out.picture = WorldArt.sprite(DungeonArt.MORE, "watch_floor")
	out.picture.position = out.position + Vector2(0, HALF.y + 1.0)
	out.picture.material = ShaderMaterial.new()
	(out.picture.material as ShaderMaterial).shader = preload("res://shaders/watch_floor.gdshader")
	on.dungeon_ground.add_child(out.picture)
	for face in WATCH.size():
		var lamp := WorldArt.sprite(DungeonArt.MORE, "watch_lamp")
		lamp.position = (out.position + _round(face * 30.0 + 8.0, 1.1)).round()
		lamp.add_to_group("decor")
		on.actors.add_child(lamp)
		var flame := WorldArt.sprite(DungeonArt.MORE, "watch_lamp", true)
		flame.material = Lights.unshaded()
		lamp.add_child(flame)
		out._lamps.append(lamp)
	on.dungeon_objects.add_child(out)
	if GameState.has_seen(SEEN):
		out.lit.fill(true)
		out.cleared.fill(1.0)
		out.keep = 1.0
	out.show_it()


## The spot `turn` degrees from the north, `far` out from the middle (1: the
## picture's edge).
static func _round(turn: float, far: float) -> Vector2:
	var angle := deg_to_rad(turn)
	return Vector2(sin(angle), -cos(angle)) * HALF * far


## The face `at` stands on, in the map's pixels, -1 for none.
func face_under(at: Vector2) -> int:
	var by := (at - position) / HALF
	if by.length() < 0.42 or by.length() > 1.3:
		return -1
	return posmod(roundi(rad_to_deg(atan2(by.x, -by.y)) / 30.0), WATCH.size())


func burning() -> int:
	return lit.count(true)


func _process(delta: float) -> void:
	var world := get_tree().current_scene as World
	if world != null and world.player != null:
		live(delta, world.player.global_position, world)


## `delta` seconds on, the hero `at` a spot.
func live(delta: float, at: Vector2, world: World = null) -> void:
	_clock += delta
	var face := face_under(at)
	if face >= 0 and not lit[face]:
		lit[face] = true
		Sound.play("lamp_lit", false, 1.0 + 0.03 * burning(), -8.0)
		if world != null and not GameState.has_seen(FIRST):
			GameState.mark_seen(FIRST)
			world.messages.log_here(words["first"])
	for i in lit.size():
		if lit[i]:
			cleared[i] = minf(cleared[i] + delta / CLEARS, 1.0)
	if burning() == lit.size():
		if keep <= 0.0:
			_come(world)
		keep = minf(keep + delta / CLEARS, 1.0)
	if stood >= 0.0:
		_stand(delta)
	show_it()


## All twelve lit: the watch comes to stand.
func _come(world: World) -> void:
	stood = 0.0
	GameState.mark_seen(SEEN)
	Sound.play("bell_ring", false, 0.8, -4.0)
	if world != null:
		world.messages.log_here(words["stood"])
	for i in WATCH.size():
		var spec := Figures.villager(WATCH[i][0])
		var one := AnimatedSprite2D.new()
		one.sprite_frames = Figures.frames(spec)
		one.offset.y = -Figures.feet(spec)
		one.position = (position + _round(i * 30.0, 0.97)).round()
		one.material = ShaderMaterial.new()
		(one.material as ShaderMaterial).shader = preload("res://shaders/echo.gdshader")
		one.play(Figures.pick(one.sprite_frames, "idle", WATCH[i][1]))
		view.actors.add_child(one)
		_watch.append(one)


## They come one after the other, stand, and go the same way.
func _stand(delta: float) -> void:
	stood += delta
	var last := WATCH.size() * AFTER + COMES
	for i in _watch.size():
		var came := (stood - i * AFTER) / COMES
		var goes := (stood - last - STANDS - i * AFTER) / COMES
		(_watch[i].material as ShaderMaterial).set_shader_parameter("there", clampf(came, 0.0, 1.0) - clampf(goes, 0.0, 1.0))
	if stood > last * 2.0 + STANDS:
		for one in _watch:
			one.queue_free()
		_watch.clear()
		stood = -1.0


## The picture, the lamps and their light as they stand.
func show_it() -> void:
	var shows := picture.material as ShaderMaterial
	shows.set_shader_parameter("cleared", cleared)
	shows.set_shader_parameter("keep_cleared", keep)
	for i in _lamps.size():
		var frame := 1 + (int(_clock * FLAMES) + i) % 3 if lit[i] else 0
		_lamps[i].texture = WorldArt.texture(DungeonArt.MORE, "watch_lamp", frame)
		(_lamps[i].get_child(0) as Sprite2D).texture = WorldArt.texture(DungeonArt.MORE, "watch_lamp", frame, true)
	for quarter in 4:
		var burn := 0.0
		for i in 3:
			burn += cleared[quarter * 3 + i]
		_lights[quarter].energy = ENERGY * burn / 3.0 * (1.0 + 0.05 * sin(_clock * 9.0 + quarter * 2.0))
	_heart.energy = ENERGY * keep


## What E in the middle of it says.
func answer() -> String:
	return words["reads"] if keep > 0.0 else words["dusty"]


## For the report: how many lamps burn, and whether the watch stands.
func describe() -> String:
	return "%d of %d%s" % [burning(), lit.size(), " standing" if stood >= 0.0 else ""]
