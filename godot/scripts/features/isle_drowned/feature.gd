extends Feature
## areas: travel story
## Undertow, the village under the tide (Undertow): what stands there (UndertowLayer),
## its sea (UndertowTide), the seat on its belfry (UndertowPerch), and Marin, its last
## lamplighter, who rows in at low tide to wind the clock and shut the windows people
## left open. `--undertow` and the report's undertow= are beside this script, its flows
## in tools/flows.d/isle_drowned.txt.

const WHO := "marin"
## The bell heard from Saltmere's jetty: so near it, one night in so many.
const HEARD := 9.0
const NIGHTS := 3
static var _heard := -1


func flags_after() -> String:
	return "--boat"


func layers() -> Dictionary[String, MapLayer]:
	return {"isle_drowned": UndertowLayer.new()}


func every_second(world: World) -> void:
	var tide := UndertowLayer.tide_of(world.view)
	if tide != null:
		tide.world = world
		tide.gather(Undertow.they_come(GameState))
	elif world.map.id == Offing.BAY:
		_listen(world)


func stepped(world: World) -> void:
	every_second(world)


## Some nights, from the jetty, it is heard.
func _listen(world: World) -> void:
	var day := Gathering.day_of(GameState.world.steps)
	if _heard == day or day % NIGHTS != 0 or not GameState.has_seen(Offing.landed_mark(Undertow.ISLE)) or not DayNight.is_night(GameState.world.steps) \
			or Vector2(world.player_cell - Offing.JETTY).length() > HEARD:
		return
	_heard = day
	var rings := world.create_tween()
	for _i in 2:
		rings.tween_callback(Sound.play.bind("forge_strike", false, 0.42, -16.0))
		rings.tween_interval(1.4)
	world.messages.flash(Text.t("A bell, a long way out, and under something."))


func prompt_at(world: World, cell: Vector2i) -> Variant:
	var tide := UndertowLayer.tide_of(world.view)
	if tide == null:
		return null
	if Undertow.BELFRY.has_point(Undertow.own(cell)):
		var foot := UndertowLayer.foot_of(Undertow.BELFRY)
		return Rect2(foot - Vector2(9, 32), Vector2(18, 32))
	var house := Undertow.house_at(cell)
	return _sill(house) if house != "" and tide.out() and house not in tide.shut else null


static func _sill(house: String) -> Rect2:
	var hole: Array = WorldArt.about(UndertowLayer.FAMILY, house)["window"]
	var foot := UndertowLayer.foot_of(Undertow.HOUSES[house]["block"]) - WorldArt.foot(UndertowLayer.FAMILY, house)
	return Rect2(foot + Vector2(hole[0] - 8, hole[1] - 14), Vector2(16, 15))


func interact(world: World, cell: Vector2i) -> bool:
	var tide := UndertowLayer.tide_of(world.view)
	if tide == null:
		return false
	tide.world = world
	if Undertow.BELFRY.has_point(Undertow.own(cell)):
		UndertowPerch.climb(world)
		return true
	var house := Undertow.house_at(cell)
	if house != "" and tide.out():
		if house not in tide.shut:
			_shut(world, tide, house)
		return true
	var beside := world.folk.beside()
	if beside.is_empty() or beside["npc"]["id"] != WHO:
		return false
	world.player.face(Vector2(beside["side"]))
	_marin(world, tide, beside["npc"])
	return true


## What was left on the sill, the first time; then its shutters, pulled to.
static func _shut(world: World, tide: UndertowTide, house: String) -> void:
	var shuts := func() -> void:
		tide.shut_window(house)
		var many := tide.shut.size()
		world.fx.float_text("%d/%d" % [many, Undertow.HOUSES.size()], _sill(house).get_center() - Vector2(0, 14), UiStyle.CREAM)
		if many == Undertow.HOUSES.size():
			world.messages.flash(Text.t("All four are shut. Marin will have counted."))
	if house in Undertow.read(GameState):
		shuts.call()
		return
	_say(world, {"id": "sill", "name": ""}, Undertow.HOUSES[house]["lines"].map(func(line: String) -> String: return Text.t(line)), func() -> void:
		Undertow.reads(house, GameState)
		shuts.call())


static func _marin(world: World, tide: UndertowTide, npc: Dictionary) -> void:
	if Undertow.they_come(GameState):
		_say(world, npc, [Text.t("That's the Pruitts, over their own chimney. She'd know it anywhere."), Text.t("I told you. Winter things.")])
	elif tide.shut.size() == Undertow.HOUSES.size() and not Undertow.has_sign(GameState):
		_say(world, npc, [Text.t("All four. My knees thank you, and they don't thank anybody."), Text.t("Take the baker's board. She'd want it out in the air. Hang it where there's boats."),
				Text.t("And the first night of winter, come back. They'll be wanting their winter things.")], func() -> void:
			GameState.mark_seen(Undertow.SIGN)
			Sound.play("rare_drop")
			world.messages.flash(Text.t("The baker's board will hang by Saltmere's jetty."))
			GameState.save_now())
	elif tide.shut.size() == Undertow.HOUSES.size():
		_say(world, npc, [Text.t("All four again. The sea will have them open by morning. It's only being friendly.")])
	elif tide.out():
		var line := Text.t("Four windows open down there. I do the clock. You do the windows, you've the legs.") if tide.shut.is_empty() else Text.t("%d shut. I can count them from here. It's the going down I can't do.") % tide.shut.size()
		_say(world, npc, [line, Text.t("When the bell goes, mind your feet.")])
	elif Undertow.waits(GameState):
		_say(world, npc, [Text.t("It's about to go out. It waits till there's somebody looking. It was always polite.")])
	else:
		_wait(world, npc)


## The sea is in: wait for the next tide on his bench, or don't.
static func _wait(world: World, npc: Dictionary) -> void:
	var box := DialogueBox.new()
	box.npc = npc.merged({"id": "tale", "lines": [Text.t("It came up a hand a year. People had time to pack. Some of them packed twice."), Text.t("It'll be out again by and by. There's room on the bench.")]}, true)
	box.choices = [Text.t("Wait with him"), Text.t("Not now")]
	box.on_choice = func(index: int) -> void:
		if index == 0:
			_pass(world)
	world.add_child(box)


## The hours going by over the water.
static func _pass(world: World) -> void:
	var to := Undertow.next_tide(GameState.world.steps) + 30.0
	if GameState.settings.reduce_motion:
		GameState.world.steps = to
		return
	world.create_tween().tween_property(GameState.world, "steps", to, 3.5).set_trans(Tween.TRANS_SINE)


## `lines` said by `npc`, then `then` once they are heard out.
static func _say(world: World, npc: Dictionary, lines: Array, then := Callable()) -> void:
	var box := DialogueBox.new()
	box.npc = npc.merged({"id": "tale", "lines": lines}, true)
	if then.is_valid():
		GameState.dialogue_closed.connect(func(_who: String) -> void:
			if GameState.questing.heard_out:
				then.call_deferred(), CONNECT_ONE_SHOT)
	world.add_child(box)


# --- The harness ----------------------------------------------------------------

## `--undertow spent` (this tide is gone: the sea stays in), `sign` (the board is theirs).
func before_first_map(flags: HarnessFlags) -> void:
	for spec: String in flags.list("--undertow"):
		if spec == "spent" or spec == "in":
			Undertow.spend(GameState)
		elif spec == "sign":
			GameState.mark_seen(Undertow.SIGN)
			GameState.mark_seen(Offing.landed_mark(Undertow.ISLE))


## `out:30`: the sea so many seconds into its tide; `shut:baker`: that window; `sit`.
func step_undertow(h: Harness) -> void:
	every_second(h.world)
	var tide := UndertowLayer.tide_of(h.world.view)
	for spec: String in h.flags.list("--undertow"):
		if spec.begins_with("out:"):
			Undertow.spend(GameState)
			tide.go_out(maxf(0.01, float(spec.get_slice(":", 1))))
		elif spec.begins_with("shut:"):
			tide.shut_window(spec.get_slice(":", 1))
		elif spec == "sit":
			UndertowPerch.climb(h.world)


## The sea (in, out, and how high), the windows shut, the sills read, how often the
## hero was carried off, the boats come back: out:0:shut.2:read.1:washed.0:boats.0.
func field_undertow(report: HarnessReport) -> String:
	var tide := UndertowLayer.tide_of(report.world.view)
	if tide == null or not GameState.has_seen(Offing.landed_mark(Undertow.ISLE)) and not tide.out() and Offing.isle_at(report.world.player_cell) != Undertow.ISLE:
		return ""
	return "%s:%d:shut.%d:read.%d:washed.%d:boats.%d%s" % ["out" if tide.out() else "in", roundi(tide.level), tide.shut.size(), Undertow.read(GameState).size(), tide.washed, tide.here(),
			":sat" if is_instance_valid(UndertowPerch.taken) else ""]
