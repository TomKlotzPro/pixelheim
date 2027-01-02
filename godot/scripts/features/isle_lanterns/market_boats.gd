class_name MarketBoats
extends Node2D
## areas: travel night
## The night market's boats at their ring (NightMarket has the hours and the
## sellers): at eight they come in out of the dark, each a light first and then
## a boat, a little after the last; towards midnight they put their lamps out
## one by one and let go. By day there is nothing here but the bird.

const FAMILY := "isle_lanterns"
const PARTS := 6
## Seconds for all of them to tie up, or to be gone, and what each takes of it.
const ALL_S := 11.0
const EACH := 0.3
## How far out each comes from.
const COMES := 54.0
## Bumped, it swings on its rope so far, and for so long.
const SWINGS := 5.0
const ROCKS_S := 1.6
const WARM := Color(1.0, 0.56, 0.2)
const TINTS := {"amber": Color(1.0, 0.56, 0.2), "red": Color(1.0, 0.26, 0.2), "sea": Color(0.3, 0.9, 0.86)}
## The others: each skiff's foot in the isle's pixels, and which.
const SKIFFS: Array[Vector3i] = [
	# on the water inside the ring
	Vector3i(190, 166, 1), Vector3i(246, 170, 4), Vector3i(310, 165, 2), Vector3i(362, 171, 5),
	# along the south side, and behind them
	Vector3i(154, 346, 3), Vector3i(206, 350, 6), Vector3i(338, 349, 4), Vector3i(394, 345, 1),
	Vector3i(112, 372, 2), Vector3i(176, 380, 5), Vector3i(370, 381, 3), Vector3i(430, 370, 6),
	# beyond the sellers, north, and clear of the jetty: a boat from the bay comes in there
	Vector3i(120, 46, 4), Vector3i(182, 30, 2), Vector3i(218, 40, 6), Vector3i(340, 32, 1),
	Vector3i(384, 42, 5), Vector3i(428, 34, 3),
	# and off both ends
	Vector3i(48, 112, 5), Vector3i(36, 236, 1), Vector3i(50, 316, 4), Vector3i(492, 116, 2),
	Vector3i(506, 236, 6), Vector3i(496, 330, 1),
]
## Lights still further out, of whoever found no room: nothing of them but that.
const FAR: Array[Vector2i] = [Vector2i(14, 70), Vector2i(4, 170), Vector2i(10, 290), Vector2i(70, 396),
		Vector2i(150, 410), Vector2i(260, 4), Vector2i(300, -8), Vector2i(90, 10),
	Vector2i(470, 8), Vector2i(530, 80), Vector2i(540, 180), Vector2i(534, 300), Vector2i(470, 400),
	Vector2i(400, 412), Vector2i(330, 404), Vector2i(212, 408)]
## Paper boats with a candle on the water in the middle.
const AFLOAT: Array[Vector2i] = [Vector2i(200, 206), Vector2i(236, 222), Vector2i(262, 200), Vector2i(292, 218),
		Vector2i(322, 204), Vector2i(350, 224), Vector2i(180, 226), Vector2i(276, 192)]
## The strings over the heads of whoever walks there: their left end.
const STRINGS := [["string_wide", Vector2i(171, 176)], ["string_wide", Vector2i(262, 180)],
		["string_1", Vector2i(190, 62)], ["string_2", Vector2i(352, 62)]]

## One boat and all that hangs on it, each with its `turn` (0 the first in), the
## way it `comes` from, and its line of the view's `afloat`.
class Moored:
	var turn := 0.0
	var comes := Vector2.ZERO
	var at := Vector2.ZERO
	var nodes: Array[Node2D] = []
	var shines: Array[CanvasItem] = []
	var light: PointLight2D
	var hull := Vector4.ZERO
	## The water that is its own: so far to each side of its foot, and up.
	var holds := Vector2(20, 12)
	var line := -1
	## Since it was bumped, and which way that sent it.
	var rocked := INF
	var sent := Vector2.ZERO

var view: MapView
var boats: Array[Moored] = []
## 0 nobody there, 1 all tied up.
var tide := 0.0
var _bird: AnimatedSprite2D
var _was := -1.0


func _ready() -> void:
	y_sort_enabled = true
	tide = float(NightMarket.open(GameState.world.steps))
	# Laid a part at a time, frames between them: nothing moves till the last is there.
	set_process(false)


## Whether the sellers are at their boards.
func trading() -> bool:
	return tide >= 1.0


func lay(part: int) -> void:
	match part:
		0, 1:
			for id: String in NightMarket.STALLS.keys().slice(part * 5, part * 5 + 5):
				_stall(id)
		2, 3:
			for i in range((part - 2) * 12, (part - 1) * 12):
				_skiff(i)
		4:
			_skiff_of("silence", Vector3i(NightMarket.SILENT["at"].x, NightMarket.SILENT["at"].y, 0))
			for hung: Array in STRINGS:
				var one := _moored(hung[1], Vector2(0, -1))
				one.comes = Vector2.ZERO
				one.turn = 0.9
				var string := _piece(one, hung[0], Vector2(hung[1]), 0.0)
				# Over whoever stands under it.
				for node in string:
					node.z_index = 3
		5:
			for i in FAR.size():
				var one := _moored(FAR[i], Vector2(FAR[i]) - Vector2(272, 206))
				_flame(one, Vector2(FAR[i]), ["amber", "amber", "red", "sea", "amber"][i % 5], 9, 4.0)
			for i in AFLOAT.size():
				var one := _moored(AFLOAT[i], Vector2.DOWN)
				one.turn = 0.82 + 0.02 * i
				one.comes = Vector2.ZERO
				var paper := RiverLantern.new(RiverLantern.SHAPES[i % 3], _dice)
				paper.visible = true
				paper.position = MarketLayer.px() + Vector2(AFLOAT[i])
				add_child(paper)
				one.nodes.append(paper)
			_bird = AnimatedSprite2D.new()
			_bird.sprite_frames = WorldArt.frames(FAMILY, "cormorant", 0.35)
			_bird.centered = false
			_bird.offset = -WorldArt.foot(FAMILY, "cormorant") - Vector2(0, 29)
			_bird.position = MarketLayer.px() + Vector2(MarketLayer.POSTS[0].x, MarketLayer.POSTS[0].y + 1)
			_bird.play()
			add_child(_bird)
			set_process(true)


var _dice := RandomNumberGenerator.new()


func _moored(at: Vector2i, from: Vector2) -> Moored:
	var one := Moored.new()
	one.at = MarketLayer.px() + Vector2(at)
	one.comes = from.normalized() * COMES
	_dice.seed = hash(at)
	one.turn = _dice.randf()
	boats.append(one)
	return one


## `piece` and its lit picture, its foot at `at`, sorted `up` pixels behind it.
func _piece(one: Moored, piece: String, at: Vector2, up: float) -> Array[Node2D]:
	var out: Array[Node2D] = []
	for lit: bool in [false, true]:
		var sprite := WorldArt.sprite(FAMILY, piece, lit)
		if sprite.texture == null:
			continue
		sprite.position = MarketLayer.px() + at - Vector2(0, up)
		sprite.offset.y += up
		if lit:
			sprite.material = Lights.unshaded()
		add_child(sprite)
		one.nodes.append(sprite)
		out.append(sprite)
	return out


func _stall(id: String) -> void:
	var at: Vector2i = NightMarket.STALLS[id]["at"]
	var one := _moored(at, Vector2(at) - Vector2(272, 300 if at.y > 200 and at.y < 294 and at.x > 100 and at.x < 440 else 206))
	# Those inside the ring were the first there.
	if at.y == 292:
		one.turn *= 0.2
		one.comes = Vector2(0, -COMES)
	_piece(one, id + "_back", Vector2(at), 22.0)
	_piece(one, id + "_near", Vector2(at), 0.0)
	for lamp: Array in WorldArt.about(FAMILY, id + "_back")["lamps"]:
		_halo(one, Vector2(at) + Vector2(int(lamp[0]), int(lamp[1]) - 2), lamp[2], 15, 0.5)
	one.light = Lights.make(MarketLayer.px() + Vector2(at) - Vector2(0, 18), 66.0, Lights.LAMP, 0.62, true)
	add_child(one.light)
	one.hull = Vector4(at.x - 33, at.y, at.x + 33, MapLayer.MIRRORED * 2.0)
	# Its awning too.
	one.holds = Vector2(30, 56)


func _skiff(i: int) -> void:
	_skiff_of("", SKIFFS[i])


func _skiff_of(who: String, which: Vector3i) -> void:
	var at := Vector2(which.x, which.y)
	var inside := Rect2(160, 144, 224, 140).has_point(at)
	var one := _moored(Vector2i(at), Vector2(0, 1) if inside else at - Vector2(272, 206))
	if who != "":
		# No lamp on his: he lies by everybody else's.
		_piece(one, "skiff_bare", at, 12.0)
		_piece(one, "skiff_bare_near", at, 0.0)
	else:
		_piece(one, "skiff_%d" % which.z, at, 0.0)
		var lamp: Array = WorldArt.about(FAMILY, "skiff_%d" % which.z)["lamps"][0]
		_halo(one, at + Vector2(int(lamp[0]), int(lamp[1])), lamp[2], 16, 0.5)
		_gleam(one, at + Vector2(int(lamp[0]), 5), lamp[2], 6.0)
	one.hull = Vector4(at.x - 20, at.y, at.x + 20, MapLayer.MIRRORED)


func _halo(one: Moored, at: Vector2, paper: String, radius: int, peak: float) -> void:
	var halo := LightsLayer.halo_of(radius, peak, TINTS[paper])
	halo.position = MarketLayer.px() + at
	halo.z_index = 5
	add_child(halo)
	one.nodes.append(halo)
	one.shines.append(halo)


## The flame in the water under it, drawn on the sea and under every hull.
func _gleam(one: Moored, at: Vector2, paper: String, fps: float) -> void:
	var gleam := AnimatedSprite2D.new()
	gleam.sprite_frames = WorldArt.frames(FAMILY, "gleam_" + paper, fps)
	gleam.centered = false
	gleam.offset = -WorldArt.foot(FAMILY, "gleam_" + paper)
	gleam.position = MarketLayer.px() + at
	gleam.material = Lights.unshaded()
	gleam.modulate.a = 0.8
	gleam.z_index = -1
	gleam.frame = absi(hash(at)) % 4
	if not GameState.settings.reduce_motion:
		gleam.play()
	add_child(gleam)
	one.nodes.append(gleam)
	one.shines.append(gleam)


## A light too far off to have a boat under it.
func _flame(one: Moored, at: Vector2, paper: String, radius: int, fps: float) -> void:
	_halo(one, at, paper, radius, 0.9)
	_gleam(one, at + Vector2(0, 12), paper, fps)


func _process(delta: float) -> void:
	var open := NightMarket.open(GameState.world.steps)
	var quick: bool = GameState.settings.reduce_motion
	tide = move_toward(tide, float(open), delta / (1.5 if quick else ALL_S))
	_bird.visible = tide <= 0.0
	for one in boats:
		if one.rocked < ROCKS_S:
			_swing(one, delta)
	if tide == _was:
		return
	_was = tide
	for one in boats:
		_tie(one, clampf((tide - one.turn * (1.0 - EACH)) / EACH, 0.0, 1.0), quick)


## `one` so far in, 0 to 1: first its light, then the boat under it.
func _tie(one: Moored, there: float, quick: bool) -> void:
	var off := Vector2.ZERO if quick else one.comes * (1.0 - smoothstep(0.0, 1.0, there))
	for node in one.nodes:
		if not node.has_meta("at"):
			node.set_meta("at", node.position)
		node.position = ((node.get_meta("at") as Vector2) + off).round()
		node.visible = there > 0.0
		node.self_modulate.a = clampf(there * 4.0, 0.0, 1.0) if node in one.shines else clampf(there * 2.5 - 0.6, 0.0, 1.0)
	if one.light != null:
		one.light.set_meta("unlit", there < 0.5)
	if one.hull != Vector4.ZERO:
		if one.line < 0:
			one.line = view.afloat.size()
			view.afloat.append(Vector4.ZERO)
		var px := MarketLayer.px()
		view.afloat[one.line] = Vector4(one.hull.x + px.x, one.hull.y + px.y, one.hull.z + px.x,
				one.hull.w) if there >= 1.0 else Vector4.ZERO
		_hold(one, there > 0.0)


## Nobody sails through a boat that is there.
func _hold(one: Moored, there: bool) -> void:
	if one.get_meta("held", false) == there:
		return
	one.set_meta("held", there)
	for x in range(floori((one.at.x - one.holds.x) / 16.0), floori((one.at.x + one.holds.x) / 16.0) + 1):
		for y in range(floori((one.at.y - one.holds.y) / 16.0), floori((one.at.y - 2) / 16.0) + 1):
			var cell := Vector2i(x, y)
			if view.data.tile_at(cell) in Offing.WATER:
				if there:
					view.data.covered[cell] = true
				else:
					view.data.covered.erase(cell)
	if there and is_instance_valid(Boat.here):
		Boat.here.make_way()


## The one that whoever sails to `at`, so far from her middle to her ends and her sides,
## would lie over; null for none.
func against(at: Vector2, half: Vector2) -> Moored:
	for one in boats:
		if one.hull == Vector4.ZERO or not one.get_meta("held", false):
			continue
		var apart := (at - one.at + Vector2(0, 5)) / (half + Vector2((one.hull.z - one.hull.x) / 2.0, 7))
		if apart.length_squared() < 1.0:
			return one
	return null


## Bumped by somebody on their way `by`: it swings on its rope, less each time.
func rock(one: Moored, by: Vector2) -> void:
	if not GameState.settings.reduce_motion:
		one.rocked = 0.0
		one.sent = by.normalized()


func _swing(one: Moored, delta: float) -> void:
	one.rocked += delta
	var left := maxf(0.0, 1.0 - one.rocked / ROCKS_S)
	var off := one.sent * SWINGS * sin(one.rocked * TAU / 0.8) * left * left
	for node in one.nodes:
		if node.has_meta("at"):
			node.position = ((node.get_meta("at") as Vector2) + off).round()


## The report's: how many boats are in, of how many.
func describe() -> String:
	return "%d/%d" % [boats.filter(func(one: Moored) -> bool: return one.hull != Vector4.ZERO and (tide - one.turn * (1.0 - EACH)) / EACH >= 1.0).size(), boats.filter(func(one: Moored) -> bool: return one.hull != Vector4.ZERO).size()]
