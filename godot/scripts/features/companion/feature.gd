extends Feature
## areas: story combat field dungeon
## Bram's chapter beside the hero, plugged in: brought in and out as the map
## and the story say (Company), his words on the way (CompanionTalk), his
## goodbye at the first calm moment once what he came for is over, a hand up
## with E while he sits, and the rail he leaves at Blackiron (CompanionRail).
## His walking and fighting are the Companion's; his joining is a talk
## (Interaction.talk).

## Calm so long (seconds), out under the sky, and he says goodbye.
const GOODBYE_AFTER := 3

var _talk: CompanionTalk
var _calm := 0


func layers() -> Dictionary[String, MapLayer]:
	return {"companion_rail": CompanionRail.new()}


func before_first_map(flags: HarnessFlags) -> void:
	if not flags.has("--companion"):
		return
	var progress := GameState.progression
	var said := flags.value("--companion")
	# His chapter: the story is at the step after the Tidecaller's.
	if "tidecaller" not in progress.hunted:
		progress.hunted.append("tidecaller")
	match said:
		"asks":
			progress.companion = ""
		"home":
			GameState.mark_seen(String(Company.data()["sceneId"]))
		_:
			progress.companion = said


func every_second(world: World) -> void:
	Companion.keep(world)
	var him := world.companion
	if him == null:
		if is_instance_valid(_talk):
			_talk.queue_free()
		_talk = null
		return
	if not is_instance_valid(_talk) or _talk.who != him:
		if is_instance_valid(_talk):
			_talk.queue_free()
		_talk = CompanionTalk.new()
		_talk.world = world
		_talk.who = him
		world.hud.root.add_child(_talk)
	_calm = _calm + 1 if Company.leaving(GameState.progression) and Lights.under_sky(world.map) and _talk.calm() else 0
	if _calm >= GOODBYE_AFTER:
		_calm = 0
		_talk.hush()
		Companion.goodbye(world)
	elif not Company.leaving(GameState.progression):
		_talk.second()


## The hand he can be given, over him; the rail, over its cell.
func prompt_at(world: World, cell: Vector2i) -> Variant:
	if world.companion != null and world.companion.in_hand():
		return world.companion.figure()
	if cell in CompanionRail.cells() and not Company.mark(world.map.id, GameState.progression).is_empty():
		return Rect2(Vector2(cell * MapView.TILE), Vector2.ONE * MapView.TILE)
	return null


func interact(world: World, cell: Vector2i) -> bool:
	if world.companion != null and world.companion.in_hand():
		world.companion.helped()
		return true
	var mark := Company.mark(world.map.id, GameState.progression)
	if mark.is_empty() or cell not in CompanionRail.cells():
		return false
	world.messages.flash(String(mark["line"]))
	return true


# --- The harness ----------------------------------------------------------------

## `bramdown`: the companion knocked down beside the hero.
func step_bramdown(h: Harness) -> void:
	Companion.keep(h.world)
	h.world.companion.global_position = h.world.player.global_position + Vector2(18, 0)
	h.world.companion.reset_physics_interpolation()
	h.world.companion.take_hit(h.world.companion.hp)
	await h.get_tree().create_timer(0.2).timeout


## `bramleaves`: his goodbye waited for as the world gives it (with --hunted
## seam_warden), for --keys to hear out.
func step_bramleaves(h: Harness) -> void:
	for _tick in 600:
		if Screen.holds() > 0:
			return
		await h.get_tree().physics_frame


## The line he is saying, by its id.
func field_bramsays(report: HarnessReport) -> String:
	return _talk.saying if report.world.companion != null and is_instance_valid(_talk) else ""


## How he is and how far from the hero (in cells), or what the story has of
## him where he isn't out: with:up:100%:1.4, asks, alone, home.
func field_companion(report: HarnessReport) -> String:
	var world := report.world
	var him := world.companion
	if him == null:
		if Company.done(GameState.progression):
			return "home"
		return "asks" if Company.asks(GameState.progression, GameState.settlement) else GameState.progression.companion
	return "with:%s:%d%%:%.1f" % ["down" if him.down() else "up", roundi(100.0 * him.hp / him.most()), him.global_position.distance_to(world.player.global_position) / MapView.TILE]


## His share of what the two took off foes, his falls, hands and blows
## together: 24%:falls1,hands0,together3.
func field_helped(report: HarnessReport) -> String:
	var him := report.world.companion
	if him == null or him.dealt + him.hero_dealt == 0:
		return ""
	return "%d%%:falls%d,hands%d,together%d" % [roundi(100.0 * him.dealt / (him.dealt + him.hero_dealt)), him.falls, him.hands, him.together]
