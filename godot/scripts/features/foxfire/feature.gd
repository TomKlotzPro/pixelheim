extends Feature
## areas: field night +deepwood*
## The Deepwood's foxfire (FoxfireFloor sows it, wakes it and draws it), what is
## said the first night it lights the whole wood, the owl that crosses it then,
## and the report's foxfire=, its row beside this script and its flows in
## tools/flows.d/foxfire.txt.

const SEEN := "said:foxfire"
const OWL := "seen:owl"
## Seconds the wood has been lit when the owl comes, how often out of ten it
## does after the first time, and how far from the hero, in pixels.
const COMES := 3
const OFTEN := 4
const ASIDE := Vector2(48, 96)

var _lit := 0
var _dice := RandomNumberGenerator.new()


func layers() -> Dictionary[String, MapLayer]:
	return {"foxfire": FoxfireLayer.new()}


func every_second(world: World) -> void:
	var under := FoxfireFloor.of(world.view)
	_lit = _lit + 1 if under != null and under.whole() else 0
	if _lit == 1 and not GameState.has_seen(SEEN):
		GameState.mark_seen(SEEN)
		world.messages.log_here("Stand still, and the whole wood lights up. One step, and it goes out.")
	if _lit == COMES and (not GameState.has_seen(OWL) or _dice.randi() % 10 < OFTEN):
		GameState.mark_seen(OWL)
		Owl.over(world.view, world.camera_rig.view_rect(), _dice.randf_range(ASIDE.x, ASIDE.y) * (1 if _dice.randi() % 2 else -1))


func field_foxfire(report: HarnessReport) -> String:
	var under := FoxfireFloor.of(report.world.view)
	return under.describe() + (" owl" if GameState.has_seen(OWL) else "") if under != null else ""
