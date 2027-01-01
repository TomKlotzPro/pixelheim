extends Feature
## areas: town quest travel
## The three worst, put right, seen through in the world (RightScene): two as soon as the
## talk is over, and the five red cloaks out of Greyhold by the north stair the first
## night the hero is there. The report's righting=.

## In the story ledger once the five have been seen off.
const SEEN := "right:north_stair"
## How near Fenwick's yard the hero sees them go by.
const YARD := Vector2i(17, 26)
const NEAR := 12.0

var _due := ""
var _on: RightScene
var _last := ""


func flags_after() -> String:
	return "--pebbles"


func _laid(id: String) -> void:
	if id in [RightScene.PEARL, RightScene.PENNIES] and Pebbles.colour(id, GameState) == Pebbles.GREY:
		_due = id


## Whether the five leave tonight, with the hero there to see it.
static func leaving(world: World) -> bool:
	return world.map.id == "greyhold" and GameState.progression.pebbles.get(RightScene.STAIR, {}).has("righted") and not GameState.has_seen(SEEN) \
			and DayNight.is_night(GameState.world.steps) and Vector2(world.player_cell).distance_to(Vector2(YARD)) < NEAR


func every_second(world: World) -> void:
	if not GameState.pebble_laid.is_connected(_laid):
		GameState.pebble_laid.connect(_laid)
	if Screen.holds() > 0 or is_instance_valid(_on) or world.foes.in_fight():
		return
	if leaving(world):
		GameState.mark_seen(SEEN)
		_due = RightScene.STAIR
	if _due != "":
		_last = _due
		_on = RightScene.play(world, _due)
		_due = ""


# --- The report's fields, by name ---------------------------------------------

func field_righting(_report: HarnessReport) -> String:
	return "" if _last == "" else "%s %s" % [_last, "going on" if is_instance_valid(_on) else "done"]
