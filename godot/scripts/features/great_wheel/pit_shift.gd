class_name PitShift
extends MapLayer
## areas: travel field night +blackiron*
## Blackiron at work once the Seam Warden is down: when its great wheel turns
## (GreatWheel) and when the shift walks home and back. Nothing is saved: the
## warden's name among those hunted, and the clock, say it all.

const MAP := "blackiron"
const WARDEN := "seam_warden"
## The wheel's foot, on the rock behind the mine's gate, and the cells its frame
## stands before, where no dead tree is drawn.
const FOOT := Vector2(460, 79)
const CLEAR := Rect2i(27, 1, 6, 4)
## The top of the wheel, for the view to go up to (CameraRig.sight).
const TOP := Vector2(469, 2)
## The hours it turns, in minutes of the day; its lamp is lit as it runs down.
const WORKS := Vector2i(6 * 60 + 20, 18 * 60 + 30)
const META := "great_wheel"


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
			view.bare[CLEAR.position + Vector2i(i % CLEAR.size.x, i / CLEAR.size.x)] = true)


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id != MAP:
		return
	slices.add("great_wheel", func() -> void:
		var wheel := GreatWheel.new(view, FOOT, quiet())
		view.actors.add_child(wheel)
		view.set_meta(META, wheel)
		wheel.keep_hours(GameState.world.steps, true)
		cast(view, FOOT + Vector2(4, 0), 26, 70))


## The wheel of `view`, or null.
static func wheel_of(view: MapView) -> GreatWheel:
	return view.get_meta(META) as GreatWheel if view != null and view.has_meta(META) and is_instance_valid(view.get_meta(META)) else null
