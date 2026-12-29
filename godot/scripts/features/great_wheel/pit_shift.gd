class_name PitShift
extends MapLayer
## areas: travel field night +blackiron*
## Blackiron at work once the Seam Warden is down: when its great wheel turns
## (GreatWheel), when the shift walks home and back (PitCrew), and the ore that
## comes up (PitCart). Nothing is saved: the warden's name among those hunted, and
## the clock, say it all.

const MAP := "blackiron"
const WARDEN := "seam_warden"
## The wheel's foot, on the rock beside the mine's gate, and the cells it stands
## before, where no dead tree is drawn.
const FOOT := Vector2(483, 68)
const CLEAR := Rect2i(27, 1, 6, 4)
## The top of the wheel, for the view to go up to (CameraRig.sight).
const TOP := Vector2(483, 0)
## The hours it turns, in minutes of the day; its lamp is lit as it runs down.
const WORKS := Vector2i(6 * 60 + 20, 18 * 60 + 30)
const META := "great_wheel"
const CREW := "pit_crew"
const CART := "pit_cart"


static func quiet() -> bool:
	return WARDEN in GameState.progression.hunted


static func turns(steps: float) -> bool:
	var minute := DayNight.minute_of(steps)
	return minute >= WORKS.x and minute < WORKS.y


static func lamp_lit(steps: float) -> bool:
	return DayNight.is_night(steps) or DayNight.minute_of(steps) >= WORKS.y or DayNight.minute_of(steps) < WORKS.x


func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id != MAP:
		return
	slices.add("plan_great_wheel", func() -> void:
		for i in CLEAR.get_area():
			view.bare[CLEAR.position + Vector2i(i % CLEAR.size.x, i / CLEAR.size.x)] = true
		for cell in PitCart.HEAP_ON if quiet() else [] as Array[Vector2i]:
			view.data.covered[cell] = true)


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id != MAP:
		return
	slices.add("great_wheel", func() -> void:
		var wheel := GreatWheel.new(view, FOOT, quiet())
		view.actors.add_child(wheel)
		view.set_meta(META, wheel)
		wheel.keep_hours(GameState.world.steps, true, true)
		cast(view, FOOT, 40, 62)
		cast(view, FOOT + Vector2(36, 0), 28, 24)
		if quiet():
			var crew := PitCrew.new(view)
			view.actors.add_child(crew)
			view.set_meta(CREW, crew)
			crew.keep_hours(GameState.world.steps, true)
			var cart := PitCart.new(view)
			view.actors.add_child(cart)
			view.set_meta(CART, cart)
			var heap := WorldArt.sprite(GreatWheel.FAMILY, "heap")
			heap.position = PitCart.HEAP
			heap.material = see_through_material()
			heap.add_to_group("decor")
			view.actors.add_child(heap)
			cast(view, PitCart.HEAP, 34, 16)
			for cell in PitCart.HEAP_ON:
				block(view, cell))


## The wheel, the crew or the cart of `view`, by its meta, or null.
static func of(view: MapView, meta := META) -> Node:
	return view.get_meta(meta) if view != null and view.has_meta(meta) and is_instance_valid(view.get_meta(meta)) else null
