class_name Ironworks
extends MapLayer
## areas: travel field night +blackiron*
## Blackiron's ironworks, at the bend of its road: the blast furnace, which is
## never let out, its fire in the arch on the ground before it and its smoke lit
## from under by night, and the floor its iron is run out on (CastingFloor). It
## burns whatever the story has come to. Only drawn, but for what it stands on.

const MAP := "blackiron"
const FAMILY := "ironworks"
## The furnace's foot, and the top the view goes up to (CameraRig.sight).
const FOOT := Vector2(759, 272)
const TOP := Vector2(760, 150)
## The rows of cells the furnace stands on, and the floor lies on.
const STANDS := [Rect2i(45, 15, 5, 1), Rect2i(45, 16, 7, 1), Rect2i(40, 17, 8, 2)]
## Where no dead tree is drawn: round them, and before them to the road.
const CLEAR := Rect2i(39, 13, 14, 6)
## How far the fire in its arch lights the yard, and how hard; the glow over the
## arch, and over its throat.
const REACH := 128.0
const ENERGY := 0.62
const GLOW := 52
const THROAT := 40
const PEAK := 0.3
const BLAZE_FPS := 9.0
const META := "casting_floor"


func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id != MAP:
		return
	slices.add("plan_ironworks", func() -> void:
		for i in CLEAR.get_area():
			view.bare[CLEAR.position + Vector2i(i % CLEAR.size.x, i / CLEAR.size.x)] = true
		for cell in taken():
			view.data.covered[cell] = true)


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id != MAP:
		return
	slices.add("ironworks", func() -> void:
		_furnace(view)
		var iron := CastingFloor.new(view, point("flame"))
		view.set_meta(META, iron)
		for cell in taken():
			block(view, cell))


## The cells nobody walks on.
static func taken() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for rect: Rect2i in STANDS:
		for i in rect.get_area():
			out.append(rect.position + Vector2i(i % rect.size.x, i / rect.size.x))
	return out


## What the furnace's picture says stands at `fact`, in map pixels.
static func point(fact: String) -> Vector2:
	var at: Array = WorldArt.about(FAMILY, "furnace")[fact]
	return FOOT + Vector2(at[0], at[1]) - WorldArt.foot(FAMILY, "furnace")


static func _furnace(view: MapView) -> void:
	var root := Node2D.new()
	root.position = FOOT
	root.add_to_group("decor")
	var stack := WorldArt.sprite(FAMILY, "furnace")
	see_through(stack)
	root.add_child(stack)
	# What its fires light of it by night.
	var lit := WorldArt.sprite(FAMILY, "furnace", true)
	lit.material = Lights.unshaded()
	lit.visible = false
	root.add_child(lit)
	view.night_glows.append(lit)
	var blaze := AnimatedSprite2D.new()
	blaze.sprite_frames = WorldArt.frames(FAMILY, "blaze", BLAZE_FPS)
	blaze.centered = false
	blaze.offset = -WorldArt.foot(FAMILY, "blaze")
	blaze.position = point("throat") - FOOT
	blaze.material = Lights.unshaded()
	if not GameState.settings.reduce_motion:
		blaze.play()
	root.add_child(blaze)
	view.actors.add_child(root)
	cast(view, FOOT, 60, 108)
	cast(view, FOOT + Vector2(46, 0), 34, 24)
	LightsLayer.add_halo(view, point("flame"), GLOW, PEAK)
	LightsLayer.add_halo(view, point("throat") - Vector2(0, 8), THROAT, PEAK)
	LightsLayer.add_halo(view, point("lamp"), LightsLayer.LAMP_HALO, LightsLayer.LAMP_HALO_PEAK)
	# It breathes with its bellows.
	var light := Lights.make(point("flame") + Vector2(0, 14), REACH, Lights.FIRE, ENERGY)
	light.set_meta("pulse", true)
	view.props.add_child(light)
	SettlementsLayer.add_smoke_thread(view, point("throat") - Vector2(0, 14), "furnace").light_mask = 0


## The floor's iron on `view`, or null.
static func iron_of(view: MapView) -> CastingFloor:
	return view.get_meta(META) if view != null and view.has_meta(META) and is_instance_valid(view.get_meta(META)) else null
