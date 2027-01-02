class_name LampsAgain
extends Node2D
## areas: dungeon +vault_5*
## The lamps of a king who was afraid of the dark and took everybody's. They
## hang dead along his walls, from the edge of his floor down into the black, and
## lie in heaps where there were no more hooks; each catches as somebody comes by
## with a light, and stays lit. The more of them burn, the more do of those a
## long way down (the rock's `burn`, dungeon.gdshader), which fall behind as one
## walks over them; and the black floor gives back the ones overhead.

const FPS := 8.0
## How near one comes for a lamp to catch, in pixels, and how long it takes to,
## in seconds, at the least and at the most.
const REACH := 104.0
const CATCHES := Vector2(0.1, 1.5)
## It flares as it does, this long.
const FLARE := 0.6
## The warm air round each: how wide, in pixels, and how strong; in a heap of them
## every one has the less of it.
const HALO := 48.0
const GLOW := 0.3
const WARM := Color(1.0, 0.66, 0.28)
## What those of one stretch of the floor light between them: how wide a
## stretch is, in pixels, how far, and how much when all of them burn.
const STRETCH := 144.0
const LIGHTS_TO := 150.0
const GIVES := 0.6
## How many cells of the floor's edge have a chain let down from them, and how
## far down, in pixels: this, and up to so much more.
const LET_DOWN := 0.52
const DROP := Vector2i(10, 62)
const LANTERNS := 6
## How many cells of the floor give back a lamp overhead.
const OVERHEAD := 0.13
## How much slower than the floor the drop goes by, and how fast its lamps follow.
const FAR := 0.34
const FOLLOW := 0.12

var wicks: PackedVector2Array
## How long each has burned, in seconds; under none: dead.
var burning: PackedFloat32Array
var _wait: PackedFloat32Array
var _overhead := false
var _view: MapView
var _hero: Player
var _lights: Array[PointLight2D] = []
## Of each stretch, how many lamps there are and how many burn; and of all, the share.
var _told := {}
var _share := 0.0
var _time := 0.0
var _frame := -1
var _burn := 0.0


func _init(view: MapView, at: PackedVector2Array, overhead := false) -> void:
	name = "lamps_again"
	_view = view
	_overhead = overhead
	wicks = at
	burning.resize(at.size())
	burning.fill(-1.0)
	for wick in at:
		_wait.append(lerpf(CATCHES.x, CATCHES.y, hash(wick) % 100 / 100.0))
	material = Lights.glow()
	view.set_meta(&"lamps_again", all_of(view) + [self])


## Every thing of `view` that has lamps of his on it, and still stands.
static func all_of(view: MapView) -> Array:
	return (view.get_meta(&"lamps_again", []) as Array).filter(func(one: Variant) -> bool: return is_instance_valid(one))


## How many of them burn.
static func lit(view: MapView) -> int:
	var many := 0
	for one: LampsAgain in all_of(view):
		many += 0 if one._overhead else one.burning.size() - one.burning.count(-1.0)
	return many


## Those along the walls, over the edge, in the heaps and overhead.
static func hang_all(view: MapView) -> void:
	var art := DungeonArt.family(view.dressing["look"])
	if not WorldArt.has(art, "wick"):
		return
	var at := PackedVector2Array()
	for cell: Vector2i in view.dressing["faces"]:
		for piece: String in view.dressing["faces"][cell]:
			if WorldArt.has(art, piece):
				for wick in Candles.of(art, piece):
					at.append(Vector2(cell * MapView.TILE) - Vector2.ONE + WorldArt.foot(art, piece) - Vector2(0, MapView.TILE) + wick)
	var hung := chains(view.data)
	for chain: Array in hung:
		at.append(chain[1] + Candles.of(art, chain[2])[0])
	var down := Node2D.new()
	# Every chain, then every lamp: what is of one picture goes in one draw.
	down.draw.connect(func() -> void:
		for chain: Array in hung:
			down.draw_rect(Rect2(chain[0], Vector2(1, chain[1].y - chain[0].y + 1.0)), Color("252c44"))
			for y in range(int(chain[0].y), int(chain[1].y), 4):
				down.draw_rect(Rect2(chain[0].x, y, 1, 2), Color("5d6e95"))
		for chain: Array in hung:
			down.draw_texture(WorldArt.texture(art, chain[2]), chain[1] - WorldArt.foot(art, chain[2])))
	view.dungeon_objects.add_child(down)
	view.dungeon_objects.add_child(LampsAgain.new(view, at))
	for cell: Vector2i in view.prop_nodes:
		var piece := String(view.data.pieces.get(cell, view.dressing["stands"].get(cell, "")))
		if view.prop_nodes[cell] is Sprite2D and not (view.prop_nodes[cell] as Node).is_queued_for_deletion() and WorldArt.has(art, piece) and WorldArt.about(art, piece).has("flames"):
			(view.prop_nodes[cell] as Node).add_child(LampsAgain.new(view, Candles.of(art, piece)))
	var given_back := PackedVector2Array()
	for cell: Vector2i in view.data.grid:
		if not DungeonLook.solid(view.data.grid, cell) and hash([cell, 9]) % 1000 < OVERHEAD * 1000.0:
			given_back.append(Vector2(cell * MapView.TILE) + Vector2(2 + hash([cell, 1]) % 12, 3 + hash([cell, 2]) % 10))
	view.dungeon_ground.add_child(LampsAgain.new(view, given_back, true))
	view.dungeon_ground.add_child(ColdRoundThem.new())
	(all_of(view)[0] as LampsAgain)._lights_of_all()


## The chains let down from the floor's southern edge: where each is made fast,
## where its lamp's ring is, and which lamp.
static func chains(map: MapData) -> Array:
	var out := []
	for cell: Vector2i in map.grid:
		if DungeonLook.solid(map.grid, cell) or hash([cell, 3]) % 1000 >= LET_DOWN * 1000.0:
			continue
		var long := DROP.x + hash([cell, 5]) % DROP.y
		# Nothing under it but the dark, nor the wall of another room.
		var clear := range(1, 6 + long / MapView.TILE).all(func(i: int) -> bool: return range(-1, 2).all(func(x: int) -> bool: return DungeonLook.solid(map.grid, cell + Vector2i(x, i))))
		if clear:
			var top := Vector2(cell * MapView.TILE) + Vector2(3 + hash([cell, 7]) % 10, MapView.TILE + 11)
			out.append([top, top + Vector2(0, long), "drop_%d" % (1 + hash([cell, 11]) % LANTERNS)])
	return out


func _process(delta: float) -> void:
	_time += delta
	if not _lights.is_empty():
		_go_by(delta)
	var frame := int(_time * FPS)
	if frame == _frame:
		return
	_frame = frame
	if not _lights.is_empty():
		_count()
	if not is_instance_valid(_hero):
		_hero = ReignsLayer.hero(_view)
	var by := to_local(_hero.global_position) if _hero != null else Vector2.INF
	for i in wicks.size():
		if burning[i] >= 0.0:
			burning[i] += 1.0 / FPS
		elif by.distance_to(wicks[i]) < REACH:
			_wait[i] -= 1.0 / FPS
			burning[i] = 0.0 if _wait[i] <= 0.0 else -1.0
	queue_redraw()


func _draw() -> void:
	var art := DungeonArt.family(_view.dressing["look"])
	var seen := (get_global_transform_with_canvas().affine_inverse() * get_viewport_rect()).grow(40.0)
	var still: bool = GameState.settings.reduce_motion
	var glow := GLOW / sqrt(maxf(1.0, wicks.size() * 0.45)) if get_parent() is Sprite2D else GLOW
	var lit_here := range(wicks.size()).filter(func(i: int) -> bool: return burning[i] >= 0.0 and seen.has_point(wicks[i]))
	for i: int in lit_here:
		var flare := 0.0 if still else maxf(0.0, 1.0 - burning[i] / FLARE)
		var beat := 0 if still else (_frame + hash(i * 7)) % 3
		if _overhead:
			draw_texture_rect(Lights.soft(), Rect2(wicks[i] - Vector2(6, 10), Vector2(13, 21)), false, Color(WARM, 0.26 + 0.03 * beat))
			continue
		for share: float in [1.0, 0.45]:
			var wide := Vector2.ONE * (HALO * share * (1.0 + 0.4 * flare) - beat * 2.0)
			draw_texture_rect(Lights.soft(), Rect2(wicks[i] - wide / 2.0, wide), false, Color(WARM, glow * (1.5 - share) * (1.0 + 0.5 * flare)))
	for i: int in lit_here:
		if _overhead:
			draw_rect(Rect2(wicks[i] - Vector2(0, 1), Vector2(1, 3)), Color(1.0, 0.86, 0.58, 0.5))
		else:
			draw_texture(WorldArt.texture(art, "wick", 0 if still else (_frame + hash(i * 7)) % 3), wicks[i] - Vector2(2, 5))


## The first of them sees to what they do together: the drop goes by more slowly
## than the floor, its lamps take after those up here, and each stretch of the
## floor is the lighter for its own.
func _go_by(delta: float) -> void:
	for light in _lights:
		var told: Vector2i = _told.get(light.get_meta("stretch"), Vector2i(1, 0))
		light.energy = move_toward(light.energy, GIVES * told.y / told.x, delta * 0.5)
	_burn = move_toward(_burn, _share, delta * FOLLOW)
	_view.rock.set_shader_parameter("burn", _burn)
	var middle := get_viewport().get_canvas_transform().affine_inverse() * (get_viewport_rect().size / 2.0)
	_view.rock.set_shader_parameter("behind", Vector2.ZERO if GameState.settings.reduce_motion else (middle * FAR).floor())


func _count() -> void:
	var all := Vector2i.ZERO
	_told.clear()
	for one: LampsAgain in all_of(_view):
		if one._overhead:
			continue
		for i in one.wicks.size():
			var stretch := int((one.global_position.x + one.wicks[i].x) / STRETCH)
			var lamp := Vector2i(1, int(one.burning[i] >= 0.0))
			_told[stretch] = (_told.get(stretch, Vector2i.ZERO) as Vector2i) + lamp
			all += lamp
	_share = float(all.y) / maxi(all.x, 1)


func _lights_of_all() -> void:
	# What burns down there takes nothing of the dark it hangs in.
	var dark: Array = Depths.floor_of(_view.data.id)["light"]
	_view.rock.set_shader_parameter("over", Vector3(1.0 / dark[0], 1.0 / dark[1], 1.0 / dark[2]))
	var at := {}
	for one: LampsAgain in all_of(_view):
		if not one._overhead:
			for wick in one.wicks:
				var stretch := int((one.global_position.x + wick.x) / STRETCH)
				at[stretch] = (at.get(stretch, []) as Array) + [one.global_position + wick]
	for stretch: int in at:
		var middle := Vector2.ZERO
		for wick: Vector2 in at[stretch]:
			middle += wick / (at[stretch] as Array).size()
		var light := Lights.make(middle, LIGHTS_TO, Depths.lamps(_view.data.id), 0.0)
		light.remove_from_group("lights")
		light.set_meta("stretch", stretch)
		add_child(light)
		_lights.append(light)
