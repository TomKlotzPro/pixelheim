class_name Candles
extends Node2D
## areas: dungeon +vault_3*
## The candles of a king who was afraid to die: every small flame of one thing
## (a piece's `flames`, where its wicks are), and the light they make between
## them. One that somebody brushes past goes out; a little later it is lit
## again, and nobody was seen to do it.

const FPS := 7.0
## How near one passes a wick to put it out, in pixels across and down, and how
## long it stays so, in seconds, at the least and at the most.
const BRUSH := Vector2(7.0, 12.0)
const DARK_FOR := Vector2(5.0, 11.0)
## The warm air round each: how wide, and how strong.
const HALO := 30.0
const HALO_TINT := Color(1.0, 0.62, 0.28, 0.13)
## What one cluster lights: how far, for one wick and for twenty, and how much;
## a small one this near another (in pixels) is lit by that.
const SHARES := 60.0
const REACH := Vector2(46.0, 110.0)
const ENERGY := Vector2(0.48, 0.72)
const SMOKE := Color(0.78, 0.72, 0.82)

var wicks: PackedVector2Array
## How long each has still to wait for its light, in seconds (0 where it burns).
var out: PackedFloat32Array
var _view: MapView
var _hero: Player
var _flame: Array[Texture2D] = []
var _time := 0.0
var _frame := -1


func _init(view: MapView, at: PackedVector2Array) -> void:
	name = "candles"
	_view = view
	wicks = at
	out.resize(at.size())
	material = Lights.unshaded()
	var art := DungeonArt.family(view.dressing["look"])
	for k in int(WorldArt.about(art, "flame")["frames"]):
		_flame.append(WorldArt.texture(art, "flame", k))


func _ready() -> void:
	if wicks.is_empty():
		return
	var middle := Vector2.ZERO
	for wick in wicks:
		middle += wick / wicks.size()
	var many := clampf(wicks.size() / 20.0, 0.0, 1.0)
	var lit: Array = _view.get_meta(&"candles_lit", [])
	if many < 0.5 and lit.any(func(other: Vector2) -> bool: return other.distance_to(to_global(middle)) < SHARES):
		return
	_view.set_meta(&"candles_lit", lit + [to_global(middle)])
	add_child(Lights.make(middle + Vector2(0, 10), lerpf(REACH.x, REACH.y, many), Depths.lamps(_view.data.id), lerpf(ENERGY.x, ENERGY.y, many), true))


## Where `piece`'s wicks are, from its foot.
static func of(art: String, piece: String) -> PackedVector2Array:
	var at := PackedVector2Array()
	for wick: Array in WorldArt.about(art, piece).get("flames", []):
		at.append(Vector2(float(wick[0]), float(wick[1])) - WorldArt.foot(art, piece))
	return at


## Those on the walls' shelves and on what stands in the rooms.
static func light_all(view: MapView) -> void:
	var art := DungeonArt.family(view.dressing["look"])
	if not WorldArt.has(art, "flame"):
		return
	for cell: Vector2i in view.dressing["faces"]:
		for piece: String in view.dressing["faces"][cell]:
			if WorldArt.has(art, piece) and WorldArt.about(art, piece).has("flames"):
				var shelf := Candles.new(view, of(art, piece))
				# Its picture lies a pixel out of its cell, from the one above it down.
				shelf.position = Vector2(cell * MapView.TILE) - Vector2.ONE + WorldArt.foot(art, piece) - Vector2(0, MapView.TILE)
				view.dungeon_objects.add_child(shelf)
	for cell: Vector2i in view.prop_nodes:
		var piece := String(view.data.pieces.get(cell, view.dressing["stands"].get(cell, "")))
		if view.prop_nodes[cell] is Sprite2D and WorldArt.has(art, piece) and WorldArt.about(art, piece).has("flames"):
			(view.prop_nodes[cell] as Node).add_child(Candles.new(view, of(art, piece)))


func _process(delta: float) -> void:
	_time += delta
	var still: bool = GameState.settings.reduce_motion
	var frame := 0 if still and _frame >= 0 else int(_time * FPS)
	if frame == _frame:
		return
	_frame = frame
	if not is_instance_valid(_hero):
		_hero = ReignsLayer.hero(_view)
	var by := to_local(_hero.global_position) if _hero != null else Vector2.INF
	for i in wicks.size():
		out[i] = maxf(0.0, out[i] - 1.0 / FPS)
		if absf(by.x - wicks[i].x) < BRUSH.x and by.y > wicks[i].y and by.y - wicks[i].y < BRUSH.y:
			out[i] = lerpf(DARK_FOR.x, DARK_FOR.y, hash([i, _frame]) % 100 / 100.0)
	queue_redraw()


func _draw() -> void:
	for i in wicks.size():
		if out[i] <= 0.0:
			draw_texture_rect(Lights.soft(), Rect2(wicks[i] - Vector2(HALO, HALO + 4.0) / 2.0, Vector2(HALO, HALO)), false, HALO_TINT)
	for i in wicks.size():
		if out[i] <= 0.0:
			draw_texture(_flame[(_frame + hash(i * 7)) % _flame.size()], wicks[i] - Vector2(3, 9))
		elif out[i] > DARK_FOR.x - 2.0:
			var up := posmod(_frame + i, 9)
			draw_rect(Rect2(wicks[i] + Vector2(roundi(sin(up * 0.9)), -up), Vector2.ONE), Color(SMOKE, 0.5 - up * 0.05))
