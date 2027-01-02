extends Feature
## areas: town combat
## The ground one practises on without a foe (Practice): what stands there (PracticeGround), E on
## it and the exercise of the weapon in hand begins (PracticePlay), and what it taught floats
## over the hero. No box, no score, no clock.

const NODE := "practice"
const PLAYS := "res://scripts/features/practice/%s.gd"

## The last one's grade and what it taught, for the report.
var _went := ""


func layers() -> Dictionary[String, MapLayer]:
	return {"practice": PracticeGround.new()}


static func playing(world: World) -> PracticePlay:
	return world.get_node_or_null(NODE) as PracticePlay


static func _there(world: World, cell: Vector2i) -> bool:
	return world.map.id == "town" and Practice.there(GameState) and PracticeGround.things().has(cell)


func prompt_at(world: World, cell: Vector2i) -> Variant:
	return Rect2(Vector2(cell) * MapView.TILE, Vector2(MapView.TILE, MapView.TILE)) if playing(world) == null and _there(world, cell) else null


func interact(world: World, cell: Vector2i) -> bool:
	if playing(world) != null:
		return true
	if not _there(world, cell):
		return false
	if Practice.enough(GameState):
		world.messages.flash(Practice.rules()["alone"]["enough"])
	else:
		start(world)
	return true


func struck(world: World, finds: Callable) -> void:
	var play := playing(world)
	if play != null and not play.over:
		play.struck(finds)


func start(world: World, which := "", bot := false) -> PracticePlay:
	var kind := which if which != "" else Practice.kind(world.player.art["attack"])
	var play: PracticePlay = load(PLAYS % kind).new()
	play.name = NODE
	play.world = world
	play.row = {"kind": kind}
	play.bot = bot
	play.ended.connect(_ended.bind(world, play))
	world.add_child(play)
	play.go()
	return play


func _ended(grade: int, world: World, play: PracticePlay) -> void:
	if grade == Afternoons.MISSED:
		_went = ""
		play.queue_free()
		return
	var taught := Practice.finish(grade, GameState)
	_went = "%s %s +%d" % [play.row["kind"], ["poor", "good", "superb"][grade], taught]
	Sound.play("quest_done" if grade == Afternoons.SUPERB else "gather")
	world.fx.show_gains({"xp": taught}, world.player.global_position + WorldFx.OVER_HERO, true, true)
	if play.teacher != null:
		play.tell(play.words[play.row["kind"]]["ends"][grade])
		if Practice.enough(GameState):
			play.tell(play.words["enough"])
	# What was set out stays a moment, and whoever taught finishes their word.
	await world.get_tree().create_timer(4.6 if Practice.enough(GameState) else 2.6, false).timeout
	if is_instance_valid(play):
		play.queue_free()


# --- The harness ------------------------------------------------------------------

## `--practice candles:done`: as many as the arms have in them were done today.
func before_first_map(flags: HarnessFlags) -> void:
	_went = ""
	if flags.value("--practice").ends_with(":done"):
		GameState.settlement.practice = {"day": Gathering.day_of(GameState.world.steps), "times": int(Practice.rules()["aDay"])}


## `--practice candles:play`: begun at once, for the keys; `:bot`, played by itself to its
## end, `:badly` the same by somebody who isn't looking, `:bot:9` its first nine seconds.
func step_practice(h: Harness) -> void:
	var said := h.flags.value("--practice")
	var how := said.get_slice(":", 1)
	if how not in ["play", "bot", "badly"]:
		return
	await h.get_tree().create_timer(1.2).timeout
	var play := start(h.world, said.get_slice(":", 0), how != "play")
	play.badly = how == "badly"
	if how == "play":
		return
	var whole := said.get_slice_count(":") < 3
	var till := GameClock.seconds() + (120.0 if whole else float(said.get_slice(":", 2)))
	while is_instance_valid(play) and not play.over and GameClock.seconds() < till:
		await h.get_tree().physics_frame
	if whole:
		_went += " in %ds" % roundi(play.clock) if is_instance_valid(play) else ""
		await h.get_tree().create_timer(0.8).timeout


# --- The report's fields, by name ---------------------------------------------

func field_practice(report: HarnessReport) -> String:
	var world := report.world
	if world.map == null or not Practice.there(GameState):
		return ""
	if playing(world) != null and not playing(world).over:
		return "%s played" % playing(world).row["kind"]
	return ("%s, " % _went if _went != "" else "") + "%d today" % Practice.done(GameState)
