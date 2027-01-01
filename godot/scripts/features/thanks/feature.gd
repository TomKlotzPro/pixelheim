extends Feature
## areas: town quest
## The thanks as they come (Thanks): one more floats off the hero as gold does, and
## the one that is enough for the village's next age has the square say so, at once
## to who is in the village (Holdings.note_age_open, Stage.tell_age_open). `--thanks load:12,want:3` and the report's thanks=.

## What there was at the last look, and whose: a save just loaded is no news.
var _had := 0
var _of: SettlementState
var _came := false


func flags_after() -> String:
	return "--wish"


func before_first_map(flags: HarnessFlags) -> void:
	for said: String in flags.list("--thanks"):
		GameState.settlement.thanks[said.get_slice(":", 0)] = int(said.get_slice(":", 1))


func every_second(world: World) -> void:
	# A breath after the one that was enough, which floats off first (in a harness
	# run, only after one that came in it: the others are where it starts from).
	if not world.harness or _came:
		world.stage.tell_age_open()
	var now := Thanks.count(GameState.progression, GameState.settlement)
	if _of == GameState.settlement and now > _had:
		_came = true
		world.fx.float_text(Text.t("+1 thanks") if now == _had + 1 else Text.t("+%d thanks") % (now - _had), world.player.global_position + Player.OVER, UiStyle.GOLD, false, world.player)
	_had = now
	_of = GameState.settlement


# --- The report's fields, by name ---------------------------------------------

func field_thanks(report: HarnessReport) -> String:
	if report.world.map == null:
		return ""
	var all := Thanks.times(GameState.progression, GameState.settlement)
	return "%d %s" % [Thanks.count(GameState.progression, GameState.settlement), " ".join(all.keys().filter(func(kind: String) -> bool: return all[kind] > 0).map(func(kind: String) -> String: return "%s:%d" % [kind, all[kind]]))]
