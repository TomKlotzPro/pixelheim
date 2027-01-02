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
## The cells it all stands on.
const STANDS := [Rect2i(30, 37, 5, 2), Rect2i(30, 39, 2, 1), Rect2i(24, 39, 1, 1)]
## Where nothing grows: round them, and before the tent's door.
const CLEAR := [Rect2i(28, 36, 9, 4), Rect2i(23, 38, 3, 2)]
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


## What stands on `cell`, its picture's box, or nothing.
static func box_at(cell: Vector2i) -> Rect2:
	if (STANDS[0] as Rect2i).has_point(cell):
		return Rect2(KOTA_FOOT - Vector2(36, 72), Vector2(72, 72))
	return Rect2(HUSKY * TILE, Vector2(TILE * 2, TILE)) if (STANDS[1] as Rect2i).has_point(cell) else Rect2()


## The drivers' dog on `view`, or null.
static func dog(view: MapView) -> Sprite2D:
	return view.get_meta(DOG) if view != null and view.has_meta(DOG) and is_instance_valid(view.get_meta(DOG)) else null
