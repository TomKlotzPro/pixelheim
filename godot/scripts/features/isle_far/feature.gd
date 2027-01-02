extends Feature
## areas: travel
## The Far Isle, where there is nobody: a post box, and the letters of whoever empties it
## from the other side of the haze (FarBox, FarBoxLayer). `--far` and the report's far= are
## beside this script, its flows in tools/flows.d/isle_far.txt.

## When they row out, from and to which minute of the day.
const DAWN := Vector2i(300, 450)
var _seen := -1


func flags_after() -> String:
	return "--tale"


func layers() -> Dictionary[String, MapLayer]:
	return {"isle_far": FarBoxLayer.new()}


func every_second(world: World) -> void:
	if world.map.id != Offing.MAP:
		return
	FarBoxLayer.show_post(world.view)
	# They set out before it is light, so that is when one meets them.
	var minute := DayNight.minute_of(GameState.world.steps)
	if minute >= DAWN.x and minute < DAWN.y and FarBox.friends(GameState) and _seen != Gathering.day_of(GameState.world.steps) \
			and world.player.position.distance_to(Vector2(FarBoxLayer.CELL * MapView.TILE)) < FarBoxLayer.SEEN_FROM:
		_seen = Gathering.day_of(GameState.world.steps)
		FarBoxLayer.come_by(world.view)


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if world.map.id != Offing.MAP or cell != FarBoxLayer.CELL:
		return null
	return Rect2(Vector2(cell * MapView.TILE) + Vector2(-3, MapView.TILE - HamletArt.size("post_box").y), HamletArt.size("post_box"))


func interact(world: World, cell: Vector2i) -> bool:
	if world.map.id != Offing.MAP or cell != FarBoxLayer.CELL:
		return false
	if not FarBox.full(GameState):
		world.messages.flash(FarBox.doc()["empty"])
		return true
	var letter := FarBox.letter(GameState)
	var box := DialogueBox.new()
	box.npc = {"id": "letter", "name": "", "lines": letter["lines"]}
	if letter.has("writes"):
		box.choices = letter["writes"]
		box.replies = (letter["writes"] as Array).map(func(_line: String) -> String: return letter["posted"])
		box.on_choice = _write.bind(world, letter.get("stamp", ""))
	else:
		world.interaction.talks.once_heard(_write.bind(0, world, ""))
	Sound.play("post_taken")
	world.add_child(box)
	return true


## Line `wrote` posted, and the `stamp` that came for it kept.
func _write(wrote: int, world: World, stamp: String) -> void:
	FarBox.take(wrote, GameState)
	FarBoxLayer.show_post(world.view)
	Sound.play("postmark")
	if stamp != "":
		world.interaction.talks.once_heard(func() -> void:
			world.messages.flash(GameState.questing.pay({"item": stamp}, Text.t("The stamp is yours.")))
			if FarBox.friends(GameState):
				world.player.face(FarBoxLayer.SEEN_AT - world.player.position)
				FarBoxLayer.come_by(world.view))
	else:
		GameState.save_now()


# --- The harness ----------------------------------------------------------------

## `--far 3`: so many of the letters answered, with the first line of each, the last yesterday.
func before_first_map(flags: HarnessFlags) -> void:
	if flags.has("--far"):
		Tales.keep(FarBox.ID, "answered", int(flags.value("--far")), GameState)


## How many are answered, whether another lies there, and whether they are seen: 3.full, 4.empty.waves.
func field_far(report: HarnessReport) -> String:
	if report.world.map.id != Offing.MAP:
		return ""
	return "%d.%s%s" % [FarBox.answered(GameState), "full" if FarBox.full(GameState) else "empty", ".waves" if FarBoxLayer.waves(report.world.view) else ""]
