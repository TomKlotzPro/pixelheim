extends Feature
## areas: town travel field night +falling-star*
## Now and then on a clear night, while water is in sight, a star falls in it
## (FallingStar). Told by nobody, saved nowhere, none with Reduce motion. In
## the harness `--falling-star` holds one so many seconds into its fall; the
## report's fallingstar= says it is there. Flows in
## tools/flows.d/falling_stars.txt.

## Seconds between two, and before looking for water again.
const APART := Vector2(30, 80)
const AGAIN := 6.0

var _wait := 15.0
var _dice := RandomNumberGenerator.new()


func _init() -> void:
	_dice.seed = hash("falling_stars")


func every_second(world: World) -> void:
	if GameState.settings.reduce_motion or not may_fall(world):
		return
	_wait -= 1.0
	if _wait > 0.0:
		return
	var from := FallingStar.over(world.map.grid, world.camera_rig.view_rect(), _dice)
	_wait = AGAIN if from == Vector2.INF else _dice.randf_range(APART.x, APART.y)
	if from != Vector2.INF:
		FallingStar.fall(world.view, from)


## Under the open sky at night, no rain, none of the story's own nights, and no
## fight on: a streak of light there would be an arrow.
static func may_fall(world: World) -> bool:
	var steps := GameState.world.steps
	var story := GameState.progression
	return world.view != null and world.view.has_ground_layers() and Lights.under_sky(world.map) and not world.foes.in_fight() \
			and DayNight.is_night(steps) and Weather.rain_at(steps) == 0.0 and story.prologue == Prologue.DONE and story.bells == Bells.NONE


func step_falling_star(h: Harness) -> void:
	var from := FallingStar.over(h.world.map.grid, h.world.camera_rig.view_rect(), _dice)
	if from != Vector2.INF:
		FallingStar.fall(h.world.view, from).hold(float(h.flags.value("--falling-star")))


func field_fallingstar(report: HarnessReport) -> String:
	var star := report.world.view.ground.get_node_or_null("falling_star") as FallingStar if report.world.view != null and is_instance_valid(report.world.view.ground) else null
	return "%.1f" % star.fell if star != null else ""
