extends Feature
## areas: travel story quest
## The Isle of Lost Letters: what stands there (IsleLettersLayer), the waves that
## bring the letters in (Tideline), and Constance, who weighs them and has the hero
## deliver some (LostLetters). `--lost` and the report's lost= are beside this
## script, its flows in tools/flows.d/isle_letters.txt.

## How many she asks about before she gives a bag: one the first time.
const ASKS := 2


func flags_after() -> String:
	return "--tale"


func layers() -> Dictionary[String, MapLayer]:
	return {"isle_letters": IsleLettersLayer.new()}


func every_second(world: World) -> void:
	var tide := IsleLettersLayer.tide_of(world.view)
	if tide != null:
		tide.world = world


func stepped(world: World) -> void:
	every_second(world)


func interact(world: World, cell: Vector2i) -> bool:
	if world.map.id == Offing.MAP and absi(cell.x - IsleLettersLayer.at(IsleLettersLayer.OFFICE).x) <= 1 and cell.y == IsleLettersLayer.at(IsleLettersLayer.OFFICE).y:
		# What nobody points out: the bottom row of the office has the hero's name on it, long before she says so.
		_say(world, {"id": "letter", "name": ""}, LostLetters.doc()["says"]["hole_after" if Tales.told(LostLetters.TALE, GameState) else "hole"])
		return true
	var beside := world.folk.beside()
	if beside.is_empty() or beside["npc"]["id"] != LostLetters.WHO:
		return false
	world.player.face(Vector2(beside["side"]))
	var tide := IsleLettersLayer.tide_of(world.view)
	var says: Dictionary = LostLetters.doc()["says"]
	var npc: Dictionary = beside["npc"]
	match LostLetters.stands(GameState):
		"new":
			_say(world, npc, LostLetters.doc()["beats"][0]["lines"], func() -> void: Tales.go_on(LostLetters.TALE, GameState))
		"tide":
			if tide.arms >= LostLetters.WANTS:
				_weigh(world, npc, 1 if LostLetters.delivered(GameState).is_empty() else ASKS)
			else:
				_say(world, npc, says["none"] if tide.arms == 0 else [says["few"][0] % [Text.t("one"), Text.t("two"), Text.t("three"), Text.t("four"), Text.t("five")][tide.arms - 1]])
		"yours":
			_say(world, npc, says["yours"], func() -> void:
				_say(world, {"id": "letter", "name": ""}, says["letter"], func() -> void:
					_say(world, npc, says["stamp"], func() -> void:
						Sound.play("postmark")
						Tales.go_on(LostLetters.TALE, GameState)
						if is_instance_valid(Boat.here):
							Boat.here.dress()
						GameState.save_now())))
		"told":
			if tide.arms < LostLetters.WANTS or not LostLetters.again(GameState):
				return false
			_say(world, npc, says["again"], func() -> void:
				tide.empty()
				world.messages.flash(Text.t("+%d gold") % LostLetters.pay_again(GameState)))
		var where:
			_say(world, npc, says[where])
	return true


## `lines` said by `npc`, then `then` once they are heard out. Under an id of its own:
## a talk takes the quests of whoever it is with.
static func _say(world: World, npc: Dictionary, lines: Array, then := Callable()) -> void:
	var box := DialogueBox.new()
	box.npc = npc.merged({"id": "tale", "lines": lines}, true)
	if then.is_valid():
		GameState.dialogue_closed.connect(func(_who: String) -> void:
			if GameState.questing.heard_out:
				then.call_deferred(), CONNECT_ONE_SHOT)
	world.add_child(box)


## One on the scale: what is it? Right or wrong it goes in its basket, and after
## `left` of them the day's bag is handed over.
static func _weigh(world: World, npc: Dictionary, left: int) -> void:
	var doc := LostLetters.doc()
	var asked := LostLetters.weigh(GameState)
	var box := DialogueBox.new()
	box.npc = npc.merged({"id": "tale", "lines": [asked["clue"]]}, true)
	box.choices = doc["baskets"].map(func(basket: Dictionary) -> String: return basket["label"])
	box.replies = doc["baskets"].map(func(basket: Dictionary) -> String:
		return asked["right"] if basket["id"] == asked["basket"] else doc["wrong"][basket["id"]])
	box.on_choice = func(_index: int) -> void:
		LostLetters.weighed(GameState)
		GameState.dialogue_closed.connect(func(_who: String) -> void:
			_drop_in(world, asked["basket"])
			if left > 1:
				_weigh.call_deferred(world, npc, left - 1)
			else:
				_give.call_deferred(world, npc), CONNECT_ONE_SHOT)
	world.add_child(box)


## The letter over from her scale into its basket.
static func _drop_in(world: World, basket: String) -> void:
	Sound.play("ui_page")
	if GameState.settings.reduce_motion:
		return
	var from := IsleLettersLayer.foot(Catalog.one(IsleLettersLayer.PIECES, "table", "art")) - Vector2(13, 26)
	var to := IsleLettersLayer.foot(Catalog.one(IsleLettersLayer.PIECES, "tray_" + basket, "art")) - Vector2(0, 12)
	var sprite := WorldArt.sprite(IsleLettersLayer.FAMILY, "sealed")
	sprite.z_index = 1
	world.actors.add_child(sprite)
	var fly := func(by: float) -> void: sprite.position = (from.lerp(to, by) - Vector2(0, 26.0 * sin(PI * by))).round()
	fly.call(0.0)
	var tween := sprite.create_tween()
	tween.tween_method(fly, 0.0, 1.0, 0.55)
	tween.tween_callback(sprite.queue_free)


static func _give(world: World, npc: Dictionary) -> void:
	var tide := IsleLettersLayer.tide_of(world.view)
	if tide != null:
		tide.empty()
	var says: Dictionary = LostLetters.doc()["says"]
	var bag := LostLetters.give(GameState)
	var lines: Array = says["give_one"] if bag.size() == 1 else [says["give"][0] % bag.size()]
	Sound.play("post_taken")
	_say(world, npc, lines + bag.map(func(letter: Dictionary) -> String: return Text.t("(On the front:) \"%s.\"") % letter["address"]), func() -> void:
		GameState.progression.tracked = Tales.KEY + LostLetters.TALE
		GameState.mark_dirty())


# --- The harness ----------------------------------------------------------------

## `--lost arms:6`, `done:3` (so many delivered), `bag:fog+gate` (those carried).
func before_first_map(flags: HarnessFlags) -> void:
	for spec: String in flags.list("--lost"):
		if spec.begins_with("bag:"):
			Tales.keep(LostLetters.TALE, "bag", Array(spec.get_slice(":", 1).split("+")), GameState)
			Tales.keep(LostLetters.TALE, "day", Gathering.day_of(GameState.world.steps), GameState)
		elif spec.begins_with("done:"):
			Tales.keep(LostLetters.TALE, "done", LostLetters.letters().slice(0, int(spec.get_slice(":", 1))).map(func(each: Dictionary) -> String: return each["id"]), GameState)


## `arms:6`: in the hero's arms; `wave:4.2`: the tide so many seconds in.
func step_lost(h: Harness) -> void:
	every_second(h.world)
	var tide := IsleLettersLayer.tide_of(h.world.view)
	for spec: String in h.flags.list("--lost"):
		if spec.begins_with("arms:"):
			tide.arms = int(spec.get_slice(":", 1))
		elif spec.begins_with("wave:"):
			for _tick in int(float(spec.get_slice(":", 1)) * 30.0):
				tide._process(1.0 / 30.0)


## Where the hero stands with Constance, what is in their arms, what is in the bag,
## how many are delivered: tide:arms 3:bag sister,goose:done 4.
func field_lost(report: HarnessReport) -> String:
	if not Tales.begun(LostLetters.TALE, GameState) and report.world.map.id != Offing.MAP:
		return ""
	var tide := IsleLettersLayer.tide_of(report.world.view)
	return "%s:arms.%d:bag.%s:done.%d" % [LostLetters.stands(GameState), tide.arms if tide != null else 0,
			",".join(LostLetters.carried(GameState).map(func(each: Dictionary) -> String: return each["id"])), LostLetters.delivered(GameState).size()]
