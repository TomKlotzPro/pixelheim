extends HarnessFields
## areas: all
## What the report line says of the run itself: its frames, its clock, its
## save, its sound, and how it went from map to map.


func field_save() -> String:
	return "%s%s" % [GameState.world.map_id, GameState.world.cell]


func field_draws() -> String:
	return str(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))


func field_paused() -> String:
	return str(world.get_tree().paused)


func field_ahead() -> String:
	return str(world.arrival.ahead_frames) if flags.has("ahead") else ""


func field_beside() -> String:
	if not flags.has("seamless"):
		return ""
	var ids: Array = world.neighbours.drawn.keys()
	ids.sort()
	return ",".join(ids) if not ids.is_empty() else "none"


func field_change() -> String:
	if not flags.has("fades"):
		return ""
	var change: String = world.crossing.scene_change
	return change if change != "" else "none"


func field_clock() -> String:
	return report.noted("clock")


func field_cpu() -> String:
	return report.noted("cpu")


func field_dark() -> String:
	if not flags.has("fades"):
		return ""
	return str(world.hud.root.get_children().filter(func(node: Node) -> bool: return node.has_meta("fade") and node.color.a > 0.5).size())


func field_day() -> String:
	return str(Gathering.day_of(GameState.world.steps)) if flags.has("--day") else ""


func field_frames() -> String:
	return report.noted("frames")


func field_free() -> String:
	return str(GameState.free_slot()) if flags.has("launch") else ""


func field_monkey() -> String:
	return Monkey.said


func field_music() -> String:
	return str(Sound.track) if world.foes.fled > 0 or HarnessFlags.given().has("music") else ""


func field_nap() -> String:
	return report.noted("nap")


func field_overflow() -> String:
	return report.noted("overflow")


func field_paced() -> String:
	return report.noted("paced")


func field_rooms() -> String:
	return report.noted("rooms")


func field_saves() -> String:
	return str(world.neighbours.saves) if flags.has("seamless") else ""


func field_soundtrack() -> String:
	return "%s %s" % [Sound.soundtrack, Sound.report()["music"]] if flags.has("music") else ""


func field_strolls() -> String:
	return report.noted("strolls")
