extends Feature
## areas: town story
## The purse on the doormat, the hero's share of the village's (Share): it is there
## the morning after any day they were of use, and E, on the mat or before it,
## takes it, with what Prudence left there (Takings), or, once a week, writes back on
## the label. `--share 2:write` has two days' worth there, and that room; the report's
## share=.

## What the last one held, for the report.
var _took := 0


func flags_after() -> String:
	return "--thanks"


func layers() -> Dictionary[String, MapLayer]:
	return {"share": PurseThings.new()}


func every_second(world: World) -> void:
	if Share.note(GameState):
		PurseThings.lay(world.view)


func prompt_at(world: World, cell: Vector2i) -> Variant:
	return Rect2(MapView.center(PurseThings.mat()) + PurseThings.ASIDE - Vector2(8, 14), Vector2(18, 16)) if _by(world, cell) else null


func interact(world: World, cell: Vector2i) -> bool:
	if not _by(world, cell):
		return false
	var answers := Share.answers(GameState)
	if Share.waits(GameState) > 0 and answers.size() > 1:
		_ask(world, answers)
		return true
	var label := Takings.label(Share.waits(GameState), GameState)
	_took = Share.take(GameState) + Takings.take(GameState)
	PurseThings.lay(world.view)
	Sound.play("coin_gain")
	world.fx.show_gains({"gold": _took}, world.player.global_position + WorldFx.OVER_HERO)
	world.messages.flash(label)
	return true


## The label with room on it for an answer, one of `answers` (Share.answers).
func _ask(world: World, answers: Array[String]) -> void:
	var words := Share.words()
	var box := DialogueBox.new()
	box.npc = {"id": "share", "name": Text.t("Your share"), "lines": [words["asks"]]}
	box.choices = answers.map(func(answer: String) -> String: return words["write"][answer])
	box.replies = answers.map(func(answer: String) -> String: return words["answers"].get(answer, ""))
	box.on_choice = func(index: int) -> void:
		_took = Share.write(answers[index], GameState) + Takings.take(GameState)
		GameState.pack_changed()
		PurseThings.lay(world.view)
		world.fx.earned(_took, box)
	world.add_child(box)


## Whether `cell`, faced, or the one the hero stands on is the mat, and something
## lies on it.
static func _by(world: World, cell: Vector2i) -> bool:
	return world.map != null and world.map.id == "town" and PurseThings.waits() > 0 and PurseThings.mat() in [cell, world.player_cell]


# --- The harness ------------------------------------------------------------------

## `--share 2`: two days' worth on the mat.
func before_first_map(flags: HarnessFlags) -> void:
	_took = 0
	if flags.value("--share") != "":
		var today := Gathering.day_of(GameState.world.steps)
		GameState.settlement.share = {"asked": -99 if flags.value("--share").ends_with(":write") else today, "day": today, "thanks": Thanks.count(GameState.progression, GameState.settlement), "waits": int(flags.value("--share").get_slice(":", 0))}


# --- The report's fields, by name ---------------------------------------------

func field_share(report: HarnessReport) -> String:
	if not Standing.may("share", GameState.progression, GameState.settlement):
		return ""
	return "%d a day; waits %d; took %d" % [Share.pays(GameState), Share.waits(GameState), _took]
