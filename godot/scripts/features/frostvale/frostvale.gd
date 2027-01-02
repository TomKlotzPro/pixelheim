class_name Frostvale
extends MapLayer
## areas: travel field night +frostgate*
## The Frostgate under its lights (tools/hand/frostvale.py): at Gunnar's camp the
## drivers' great tent, one candle behind its hides, their dog, and the rope
## across the road whose rags say which way the wind blows. Only drawn, but for
## what it all stands on.

const MAP := "frostgate"
const FAMILY := "frostvale"
## The great tent's foot, its dog's, and the pole the rope goes to.
const KOTA := Vector2i(30, 38)
const KOTA_FOOT := Vector2(520, 622)
const HUSKY := Vector2i(30, 39)
const POLE := Vector2i(24, 39)
## The foot of the crag at the head of the pass and of the fall frozen on it, and
## the hot water under it: its middle and its near side.
const FALLS_FOOT := Vector2(624, 92)
const SPRING_FOOT := Vector2(624, 144)
## The hand of stone out of the lake's ice, and how much of the arm shows through it.
const HAND := Vector2i(43, 23)
const UNDER := 0.55
## Somebody's seat by the hole in the ice.
const FISHER := Vector2i(41, 24)
## How far a lantern set down lights the snow (_lantern).
const LANTERN_REACH := 64.0
## The gate's foot (Landmarks' "gate"), and how fast its signs are read.
const GATE := Vector2(400, 238)
const MARKS_FPS := 2.5
const MARKS := "gate_marks"
## What is left of the wall it stood in, on either hand: the foot of the post still
## up, and how far from it lies the length of lintel that came down.
const RUINS := {"ruin_west": [Vector2(344, 254), -34.0], "ruin_east": [Vector2(600, 254), 40.0]}
## The cells it all stands on: what one may look at first (box_at); the last is
## the one between the eastern ruin and its firs, which nobody could leave.
const STANDS := [Rect2i(30, 37, 5, 2), Rect2i(30, 39, 2, 1), Rect2i(36, 6, 7, 3), Rect2i(42, 23, 3, 1), Rect2i(41, 24, 1, 1), Rect2i(24, 39, 1, 1), Rect2i(33, 2, 13, 4), Rect2i(18, 15, 5, 1), Rect2i(36, 15, 6, 1), Rect2i(40, 14, 1, 1)]
## Where nothing grows: round them, behind them, and before the tent's door.
const CLEAR := [Rect2i(28, 36, 9, 4), Rect2i(30, 34, 5, 2), Rect2i(23, 38, 3, 2), Rect2i(33, 1, 13, 9), Rect2i(17, 14, 7, 2), Rect2i(35, 14, 8, 2)]
const RIPPLE_FPS := 2.5
## The water's own glow by night, and where it smokes.
const WARMTH := Color(0.3, 0.85, 0.75)
const STEAM := [Vector2(-32, -32), Vector2(-16, -42), Vector2(-26, -16), Vector2(24, -14), Vector2(34, -28)]
## What its candle throws on the snow before its door, and how hard.
const REACH := 92.0
const ENERGY := 0.5
const FLAP_FPS := 8.0
const DOG := "husky"


func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id != MAP:
		return
	slices.add("plan_frostvale", func() -> void:
		for cell in _cells(CLEAR):
			view.bare[cell] = true
			if view.solid_scatter.erase(cell):
				view.data.covered.erase(cell)
		for cell in taken():
			view.data.covered[cell] = true)


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id != MAP:
		return
	slices.add("frostvale_camp", func() -> void:
		_kota(view)
		_rope(view)
		_spring(view)
		_hand(view)
		_fisher(view)
		_gate(view)
		view.ground.add_child(FrostTrails.new())
		var dog := WorldArt.sprite(FAMILY, "husky")
		dog.name = DOG
		stand_on(view, dog, HUSKY, Vector2(TILE, TILE - 3))
		view.set_meta(DOG, dog)
		for cell in taken():
			block(view, cell))


## The cells nobody walks on.
static func taken() -> Array[Vector2i]:
	return _cells(STANDS)


static func _cells(rects: Array) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for rect: Rect2i in rects:
		for i in rect.get_area():
			out.append(rect.position + Vector2i(i % rect.size.x, i / rect.size.x))
	return out


## What `piece`'s picture says stands at `fact`, its foot at `foot`, in map pixels.
static func point(piece: String, fact: String, foot: Vector2) -> Vector2:
	var at: Array = WorldArt.about(FAMILY, piece)[fact]
	return foot + Vector2(at[0], at[1]) - WorldArt.foot(FAMILY, piece)


static func _kota(view: MapView) -> void:
	var root := Node2D.new()
	root.position = KOTA_FOOT
	root.add_to_group("decor")
	var hides := WorldArt.sprite(FAMILY, "kota")
	see_through(hides)
	root.add_child(hides)
	var lit := WorldArt.sprite(FAMILY, "kota", true)
	lit.material = Lights.unshaded()
	lit.self_modulate = TentArt.LIT
	lit.visible = false
	root.add_child(lit)
	view.actors.add_child(root)
	cast(view, KOTA_FOOT, 92, 84)
	# Lit as the huts' windows are, at its own minute of the evening.
	var light := Lights.make(point("kota", "door", KOTA_FOOT) + Vector2(2, 8), REACH, Lights.LAMP, ENERGY, true)
	view.props.add_child(light)
	lit.set_meta("light", light)
	lit.set_meta("cell", KOTA)
	view.hut_glows.append(lit)
	SettlementsLayer.add_smoke_thread(view, point("kota", "smoke", KOTA_FOOT), "cottage")


## The rope, from the tent's crown over the road to its pole.
static func _rope(view: MapView) -> void:
	var pole := WorldArt.sprite(FAMILY, "pole")
	var root := stand_on(view, pole, POLE, Vector2(TILE / 2.0, TILE - 2))
	cast(view, root.position + pole.position, 8, 60)
	var flags := AnimatedSprite2D.new()
	flags.sprite_frames = WorldArt.frames(FAMILY, "flags", FLAP_FPS)
	flags.centered = false
	flags.offset = point("pole", "tie", root.position + pole.position) - point("flags", "tie", Vector2.ZERO) - WorldArt.foot(FAMILY, "flags") - KOTA_FOOT
	flags.position = KOTA_FOOT
	flags.add_to_group("decor")
	if not GameState.settings.reduce_motion:
		flags.play()
	view.actors.add_child(flags)


## The fall frozen in the act at the head of the pass, and the hot water under it.
static func _spring(view: MapView) -> void:
	var crag := WorldArt.sprite(FAMILY, "falls")
	crag.position = FALLS_FOOT
	crag.add_to_group("decor")
	view.actors.add_child(crag)
	var water := AnimatedSprite2D.new()
	water.sprite_frames = WorldArt.frames(FAMILY, "spring", RIPPLE_FPS)
	water.centered = false
	water.offset = -WorldArt.foot(FAMILY, "spring")
	water.position = SPRING_FOOT
	water.add_to_group("decor")
	view.actors.add_child(water)
	var glows := WorldArt.sprite(FAMILY, "spring", true)
	glows.material = Lights.unshaded()
	glows.self_modulate = Color(1, 1, 1, 0.8)
	glows.visible = false
	water.add_child(glows)
	view.night_glows.append(glows)
	if not GameState.settings.reduce_motion:
		water.play()
	LightsLayer.add_halo(view, SPRING_FOOT - Vector2(0, 28), 70, 0.16, WARMTH)
	_lantern(view, point("spring", "flame", SPRING_FOOT))
	for at: Vector2 in STEAM:
		SettlementsLayer.add_smoke_thread(view, SPRING_FOOT + at, "steam")


## The hand out on the lake, and the arm going down from it under the ice.
static func _hand(view: MapView) -> void:
	var foot := Vector2(HAND * TILE) + Vector2(TILE / 2.0, TILE - 2)
	var arm := WorldArt.sprite(FAMILY, "under")
	arm.position = foot + Vector2(0, arm.texture.get_height() - 6)
	arm.modulate.a = UNDER
	arm.light_mask |= Lights.FLOOR
	arm.add_to_group("decor")
	view.ground.add_child(arm)
	# Over what the ice gives back of the sky, which is drawn on the ground.
	_wakes(view, view.under, "under", arm.position)
	var stone := WorldArt.sprite(FAMILY, "hand")
	see_through(stone)
	stone.position = foot
	stone.add_to_group("decor")
	view.actors.add_child(stone)
	cast(view, foot, 30, 66)


## A seat, a line and a lantern by the hole in the ice.
static func _fisher(view: MapView) -> void:
	var seat := WorldArt.sprite(FAMILY, "fisher")
	var root := stand_on(view, seat, FISHER, Vector2(TILE / 2.0, TILE - 2))
	cast(view, root.position + seat.position, 22, 14)
	var lit := WorldArt.sprite(FAMILY, "fisher", true)
	lit.material = Lights.unshaded()
	lit.position = seat.position
	lit.visible = false
	root.add_child(lit)
	view.night_glows.append(lit)
	_lantern(view, point("fisher", "flame", root.position + seat.position))


## The light of a lantern set down in the snow, its flame at `flame`.
static func _lantern(view: MapView, flame: Vector2) -> void:
	LightsLayer.add_halo(view, flame, 18, 0.35)
	view.props.add_child(Lights.make(flame, LANTERN_REACH, Lights.LAMP, ENERGY, true))


## The signs on the gate's lintel, and on what fell on either hand of it.
static func _gate(view: MapView) -> void:
	var lit := AnimatedSprite2D.new()
	lit.sprite_frames = WorldArt.frames(FAMILY, "marks", MARKS_FPS)
	lit.centered = false
	# A pixel nearer than the gate, for it to be drawn over it.
	lit.offset = -WorldArt.foot(FAMILY, "marks") - point("marks", "gate", Vector2.DOWN)
	lit.position = GATE + Vector2.DOWN
	lit.material = Lights.unshaded()
	lit.add_to_group("decor")
	view.actors.add_child(lit)
	if not GameState.settings.reduce_motion:
		lit.play()
	view.set_meta(MARKS, signs(view) + [lit])
	for piece: String in RUINS:
		var foot: Vector2 = RUINS[piece][0]
		var root := Node2D.new()
		root.position = foot
		root.add_to_group("decor")
		var stones := WorldArt.sprite(FAMILY, piece)
		see_through(stones)
		root.add_child(stones)
		_wakes(view, root, piece)
		view.actors.add_child(root)
		cast(view, foot, 28, 40)
		cast(view, foot + Vector2(RUINS[piece][1], 0), 44, 20)
	answer(view, NorthernLights.now())


## The signs cut in `piece`, its foot at `at` on `root`: the lit sky wakes them
## (answer).
static func _wakes(view: MapView, root: Node2D, piece: String, at := Vector2.ZERO) -> void:
	var lit := WorldArt.sprite(FAMILY, piece, true)
	lit.material = Lights.unshaded()
	lit.position = at
	lit.add_to_group("decor")
	root.add_child(lit)
	view.set_meta(MARKS, signs(view) + [lit])


## The gate's signs as bright as the northern lights are `strong`.
static func answer(view: MapView, strong: float) -> void:
	for lit: CanvasItem in signs(view):
		lit.visible = strong > 0.0
		lit.modulate.a = strong


## What the lit sky wakes on `view`.
static func signs(view: MapView) -> Array:
	return view.get_meta(MARKS, []).filter(is_instance_valid) if view != null else []


## What stands on `cell`, its picture's box, or nothing.
static func box_at(cell: Vector2i) -> Rect2:
	if (STANDS[0] as Rect2i).has_point(cell):
		return Rect2(KOTA_FOOT - Vector2(36, 72), Vector2(72, 72))
	if (STANDS[2] as Rect2i).has_point(cell):
		return Rect2(SPRING_FOOT - Vector2(4, 50), Vector2(28, 28))
	if (STANDS[3] as Rect2i).has_point(cell):
		return Rect2(Vector2(HAND * TILE) - Vector2(16, 66), Vector2(50, 78))
	return Rect2(HUSKY * TILE, Vector2(TILE * 2, TILE)) if (STANDS[1] as Rect2i).has_point(cell) else Rect2()


## The drivers' dog on `view`, or null.
static func dog(view: MapView) -> Sprite2D:
	return view.get_meta(DOG) if view != null and view.has_meta(DOG) and is_instance_valid(view.get_meta(DOG)) else null
