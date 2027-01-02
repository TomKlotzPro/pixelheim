extends Feature
## areas: town story rooms
## The afternoon of the ruler in the village (Afternoons): at two whoever is
## wanted for it walks to where it goes on; E on the one with a "!" begins it,
## a play on the open ground (AfternoonPlay) or a word of the ruler's; what
## they did is answered, something of it stays (AfternoonTraces), and by seven
## everybody goes home.

const PLAYS := {
	"herd": preload("res://scripts/features/afternoon/plays/herd.gd"), "hen": preload("res://scripts/features/afternoon/plays/herd.gd"),
	"between": preload("res://scripts/features/afternoon/plays/between.gd"), "keeper": preload("res://scripts/features/afternoon/plays/keeper.gd"),
	"catch": preload("res://scripts/features/afternoon/plays/catch.gd"), "launch": preload("res://scripts/features/afternoon/plays/launch.gd"),
	"beat": preload("res://scripts/features/afternoon/plays/beat.gd"), "search": preload("res://scripts/features/afternoon/plays/search.gd"),
	"pick": preload("res://scripts/features/afternoon/plays/pick.gd"), "carry": preload("res://scripts/features/afternoon/plays/carry.gd"),
	"rope": preload("res://scripts/features/afternoon/plays/rope.gd"), "tune": preload("res://scripts/features/afternoon/plays/tune.gd"),
}
const NODE := "afternoon_play"

## The day whose afternoon was called, so it is once.
var _called := -1
## The last one's grade, for the report.
var _went := ""


func flags_after() -> String:
	return "--epithet"


func layers() -> Dictionary[String, MapLayer]:
	return {"afternoon_traces": AfternoonTraces.new()}


## The one set out or being played.
static func play_of(world: World) -> AfternoonPlay:
	return world.get_node_or_null(NODE) as AfternoonPlay


## The one being played, null for none.
static func played(world: World) -> AfternoonPlay:
	var play := play_of(world)
	return play if play != null and not play.waiting and not play.over else null


func every_second(world: World) -> void:
	if Screen.holds() > 0:
		return
	var play := play_of(world)
	if play != null and world.map.id != "town":
		_put_away(play)
	# What has begun is played to its end, whatever the clock says.
	if play != null and not play.waiting:
		return
	Afternoons.begin(GameState)
	if not world.messages.up():
		world.messages.flash(Afternoons.missed(GameState))
	var wanted := Afternoons.waits(GameState)
	var day := Gathering.day_of(GameState.world.steps)
	if wanted != "" and _called != day and (world.map.id == "town" or RoomArt.at_home(world.map.id)):
		_called = day
		# What goes on there; what to do about it, where the Next line doesn't say it already.
		world.hud.next.look_again()
		var row := Afternoons.about(wanted)
		world.messages.flash(Text.t("This afternoon: %s") % row["title" if world.hud.next.next_line().begins_with(row["step"]) else "step"])
	if world.map.id == "town":
		_gather(world)


## Everybody to their place, on foot if they are seen; and home once it's over.
func _gather(world: World) -> void:
	var ruling := Afternoons.on(GameState)
	var due := {}
	if ruling != "":
		for who: Dictionary in Afternoons.gathered(ruling, GameState):
			due[who["id"]] = who
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		var id := String(villager.data["id"])
		if villager.is_queued_for_deletion():
			continue
		if due.has(id):
			if not villager.data.get("afternoon", false):
				villager.set_meta("before", villager.data)
				_to(world, villager, due[id])
			villager.data["waits"] = due[id]["waits"]
			due.erase(id)
		elif villager.data.get("afternoon", false):
			_home(world, villager)
	for who: Dictionary in due.values():
		var spot := Vector2i(int(who["x"]), int(who["y"]))
		if spot != world.player_cell:
			world.folk.walk_in(who, _door(world, who, spot))
	# What they are at stands there too, for whoever passes by.
	var wanted := Afternoons.waits(GameState)
	var play := play_of(world)
	if play != null and play.ruling != wanted:
		_put_away(play)
	elif play == null and wanted != "" and Afternoons.about(wanted)["do"] != "word":
		_set_out(world, wanted)


func _set_out(world: World, ruling: String) -> AfternoonPlay:
	var play: AfternoonPlay = PLAYS[Afternoons.about(ruling)["do"]].new()
	play.name = NODE
	play.world = world
	play.ruling = ruling
	play.row = Afternoons.about(ruling)
	play.ended.connect(_ended.bind(world, play))
	world.add_child(play)
	return play


static func _put_away(play: AfternoonPlay) -> void:
	play.name = "afternoon_over"
	play.queue_free()


func _to(world: World, villager: Npc, who: Dictionary) -> void:
	villager.data = who.duplicate()
	villager.home = Vector2i(int(who["x"]), int(who["y"]))
	villager.rest_face = who["face"]
	villager.gather_at = villager.home
	if villager.away or not (_seen(world, villager.cell) or _seen(world, villager.home)):
		villager.set_away(false, villager.home)
		villager.rest_face = who["face"]


## Back to what they were at; whoever lives indoors goes in by their door.
func _home(world: World, villager: Npc) -> void:
	var before: Dictionary = villager.get_meta("before", {})
	if before.is_empty():
		var lives := _own(world, String(villager.data["id"]))
		if lives.is_empty():
			var door := _door(world, villager.data, villager.cell)
			if not _seen(world, villager.cell) or villager.cell == door:
				villager.queue_free()
			villager.gather_at = door
			return
		before = lives
	villager.data = before
	villager.remove_meta("before")
	villager.home = Vector2i(int(before["x"]), int(before["y"]))
	villager.rest_face = before.get("face", "down")
	villager.offsets = Npcs.offsets_for(before, world.map, {})
	villager.gather_at = villager.home
	if not (_seen(world, villager.cell) or _seen(world, villager.home)):
		villager.set_away(false)


## `id` as they live in the village at this hour, {} for somebody who doesn't.
static func _own(world: World, id: String) -> Dictionary:
	for who: Dictionary in world.folk.folk_of(world.map):
		if who["id"] == id and not who.get("afternoon", false):
			return who
	return {}


static func _seen(world: World, cell: Vector2i) -> bool:
	return world.camera_rig.in_view(MapView.center(cell), world.TILE)


## Where whoever isn't out of doors comes from: the step before their own
## door, else their place itself, or the edge of what is seen.
static func _door(world: World, who: Dictionary, spot: Vector2i) -> Vector2i:
	if not _seen(world, spot):
		return spot
	var lives := Npcs.by_id(who["id"], [])
	for cell: Vector2i in world.map.portals:
		if world.map.portals[cell].get("mapId", "") == lives.get("mapId", "town"):
			return cell + Vector2i.DOWN
	return Vector2i(40, 20)


func lead(world: World) -> Dictionary:
	var play := played(world)
	return play.lead() if play != null else {}


# --- E --------------------------------------------------------------------------

func prompt_at(world: World, _cell: Vector2i) -> Variant:
	var play := played(world)
	if play == null:
		return null
	var target := play.target()
	return target if target.has_area() else null


func interact(world: World, _cell: Vector2i) -> bool:
	var play := played(world)
	if play != null:
		return play.press()
	if world.map.id != "town":
		return false
	var by := world.folk.beside()
	if by.is_empty() or not (by["npc"] as Dictionary).get("afternoon", false) or not (by["npc"] as Dictionary).get("waits", false):
		return false
	var ruling := Afternoons.waits(GameState)
	if ruling == "":
		return false
	world.player.face(Vector2(by["side"]))
	(by["who"] as Npc).look_to(-Vector2i(by["side"]))
	_ask(world, ruling, by["npc"])
	return true


## The host's words, then the play, or the ruler's.
func _ask(world: World, ruling: String, host: Dictionary) -> void:
	var row := Afternoons.about(ruling)
	var box := DialogueBox.new()
	var again := Afternoons.again(GameState, ruling) and row.has("again")
	box.npc = host.merged({"id": "afternoon", "lines": [row["again"]] if again else row["lines"]}, true)
	if row["do"] == "word":
		box.choices = row["choices"]
		box.replies = row["ends"]
		box.on_choice = func(_index: int) -> void:
			_over(world, ruling, Afternoons.GOOD)
			AfternoonTraces.put(world.view, ruling)
			for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
				if villager.data.get("afternoon", false):
					AfternoonPlay.hop(villager)
	else:
		box.choices = [Text.t("Let's see to it"), Text.t("In a moment")]
		box.on_choice = func(index: int) -> void:
			if index == 0:
				start.call_deferred(world, ruling)
	world.add_child(box)


func start(world: World, ruling: String, bot := false) -> AfternoonPlay:
	var play := play_of(world)
	if play == null:
		play = _set_out(world, ruling)
	play.bot = bot
	world.messages.flash(play.row["how"])
	play.go()
	return play


func _ended(grade: int, world: World, play: AfternoonPlay) -> void:
	var ruling := play.ruling
	var row := play.row
	# What they held and herded is seen a moment longer, then told.
	await world.get_tree().create_timer(0.2 if grade == Afternoons.MISSED else 1.4, false).timeout
	if not is_instance_valid(world):
		return
	if grade == Afternoons.MISSED:
		if is_instance_valid(play):
			_put_away(play)
		if world.map.id == "town" and not world.player.dead:
			world.messages.flash(Text.t("They'll wait for you until seven."))
		return
	_over(world, ruling, grade)
	while Screen.holds() > 0:
		await world.get_tree().process_frame
	# The last word is heard: whoever is still on the move, or still pressing E,
	# stepped over it.
	Screen.hush()
	var box := DialogueBox.new()
	box.npc = _host(row).merged({"id": "afternoon", "lines": [row["ends"][grade]]}, true)
	box.must_hear = true
	world.add_child(box)
	await box.tree_exited
	if is_instance_valid(play):
		_put_away(play)
	if is_instance_valid(world) and world.is_inside_tree():
		AfternoonTraces.put(world.view, ruling)


## Who has the last word: the host, but the soup's is whoever drinks it.
static func _host(row: Dictionary) -> Dictionary:
	return Npcs.by_id(row["folk"][1 if row["do"] == "carry" else 0]["who"], [])


func _over(world: World, ruling: String, grade: int) -> void:
	Afternoons.end(GameState, ruling, grade)
	_went = ["poor", "good", "superb"][grade]
	Sound.play("quest_done" if grade == Afternoons.SUPERB else "gather")
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.data.get("afternoon", false):
			villager.data["waits"] = false


# --- The harness ------------------------------------------------------------------

## `--afternoon goose:ban`: that answer given, and every other afternoon held,
## so it is this one's; the hero crowned in their castle.
func before_first_map(flags: HarnessFlags) -> void:
	if not flags.has("--afternoon"):
		return
	_went = ""
	_called = -1
	var asked := flags.value("--afternoon").split(",")
	var ruling := "court:" + asked[0]
	for seen: String in [Crowning.CROWNED, "crown:king", ruling]:
		GameState.mark_seen(seen)
	var went := {}
	for given in Court.rulings(GameState.progression.story_seen):
		if given != ruling:
			went[given] = {"grade": Afternoons.GOOD, "day": 0}
	if "told" in asked:
		GameState.settlement.house[Afternoons.TODAY] = {"of": ruling, "day": Gathering.day_of(GameState.world.steps)}
		GameState.settlement.house[Afternoons.HELD] = went
		Afternoons.end(GameState, ruling, Afternoons.GOOD)
		return
	GameState.settlement.house[Afternoons.HELD] = went


## `--afternoon goose:ban,play`: begun at once and left to the keys;
## `,bot`: played by itself to its end.
func step_afternoon(h: Harness) -> void:
	var asked := h.flags.value("--afternoon").split(",")
	if not ("play" in asked or "bot" in asked):
		return
	await h.get_tree().create_timer(1.2).timeout
	var play := start(h.world, "court:" + asked[0], "bot" in asked)
	if "bot" in asked:
		var till := GameClock.played() + 130.0
		# (What is a matter of a tenth of a second isn't hurried.)
		Engine.time_scale = 1.0 if play is AfternoonBeat or play is AfternoonCarry else 3.0
		while is_instance_valid(play) and not play.over and GameClock.played() < till:
			await h.get_tree().physics_frame
		await h.get_tree().create_timer(2.5).timeout
		Engine.time_scale = 1.0


# --- The report's fields, by name ---------------------------------------------

## Whose afternoon it is, how it stands, and who is there.
func field_afternoon(report: HarnessReport) -> String:
	var ruling := Afternoons.today(GameState)
	if ruling == "":
		return ""
	var state := "done" if Afternoons.done(GameState) else "later" if not Afternoons.hour(GameState) else "played" if played(report.world) != null else "waits"
	var here := report.world.get_tree().get_nodes_in_group("npcs").filter(func(one: Npc) -> bool: return one.data.get("afternoon", false) and not one.away)
	return "%s %s%s; here %s" % [ruling.trim_prefix("court:"), state, " " + _went if _went != "" else "", "nobody" if here.is_empty() else " ".join(here.map(func(one: Npc) -> String: return "%s@%d,%d" % [one.data["id"], one.cell.x, one.cell.y]))]
