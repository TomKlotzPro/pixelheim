extends Feature
## areas: rooms +town_house*
## The hero's throne, in the hall of their castle (Tom: "that I become king,
## with my court"): E sits them on it (ThroneSeat), and whoever waits on the
## carpet that morning (Court) tells their trouble and gets an answer; with
## nobody waiting, E is the next thing one thinks up there. A step gets them
## up. Its flows are in tools/flows.d/throne.txt and court.txt.

## Which thought comes next, the first again after the last.
var _thought := 0
## Whose waiting was said last: once each.
var _said := ""
## The place that joined at this hearing, its card still to come.
var _joined := {}


## Whoever waits is told of, in the village as in every room of the castle, for
## the hero wakes in one. In the hall the court
## comes in by the door as its morning begins, goes to its places, and out
## again once heard or once it's noon.
func every_second(world: World) -> void:
	if not (world.map.id == "town" or RoomArt.at_home(world.map.id)) or Screen.holds() > 0:
		return
	if not _joined.is_empty():
		_welcome(world)
	var hearing := Court.waiting(GameState)
	# Once nothing else is being said: the night's own words, as one gets up.
	if not hearing.is_empty() and _said != hearing["id"] and not world.messages.up():
		_said = hearing["id"]
		world.messages.flash(String(Town.court()["waits"]) % Npcs.by_id(hearing["npc"], [])["name"])
	if world.map.id != RoomArt.HOME:
		return
	var due := {}
	for who: Dictionary in Court.about(GameState):
		due[who["id"]] = who
	var door: Vector2i = world.map.portals.keys()[0] + Vector2i.UP
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		var id := String(villager.data["id"])
		if not id.begins_with("court_") or villager.is_queued_for_deletion():
			continue
		if due.has(id):
			villager.data = due[id]
			villager.rest_face = due[id]["face"]
			villager.home = Vector2i(int(due[id]["x"]), int(due[id]["y"]))
			villager.gather_at = villager.home
			due.erase(id)
		elif villager.cell == door:
			villager.queue_free()
		else:
			villager.gather_at = door
			# Heard already: no "!" on the way out.
			villager.data.erase("waits")
	for who: Dictionary in due.values():
		# Not onto the hero, on the mat.
		if world.player_cell != door:
			world.folk.walk_in(who)


## Whether E on `cell` is the throne: on it, or anywhere before it while somebody
## waits to be heard (turned to them, three cells off, E was the dragon's).
static func _offers(world: World, cell: Vector2i) -> bool:
	var throne := RoomArt.in_hall(world, "throne")
	return throne.has_point(cell) or (throne.has_area() and throne.grow(2).has_point(world.player_cell) and not Court.waiting(GameState).is_empty())


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if not _offers(world, cell) or ThroneSeat.taken(world) != null:
		return null
	return Rect2(seat_foot(world) + Vector2.UP - WorldArt.foot("furniture", "throne"), WorldArt.size("furniture", "throne"))


func interact(world: World, cell: Vector2i) -> bool:
	if not _offers(world, cell):
		return false
	if ThroneSeat.taken(world) == null:
		var seat := ThroneSeat.new()
		seat.hero = world.player
		seat.position = seat_foot(world)
		world.view.actors.add_child(seat)
	var hearing := Court.waiting(GameState)
	if not hearing.is_empty():
		_hear(world, hearing)
		return true
	var thoughts := _thoughts()
	world.messages.flash(thoughts[_thought % thoughts.size()])
	_thought += 1
	return true


## `hearing` told to the throne, and answered. Not under their own id: a talk
## with them takes the quest they offer as it closes (Questing), and this one
## never said it.
func _hear(world: World, hearing: Dictionary) -> void:
	var options := Court.offered(hearing, GameState)
	var box := DialogueBox.new()
	box.npc = Npcs.by_id(hearing["npc"], []).merged({"id": "court", "lines": Court.told(hearing, GameState)}, true)
	box.choices = options.map(func(option: Dictionary) -> String: return option["says"])
	box.replies = options.map(func(option: Dictionary) -> String: return option["line"])
	box.on_choice = func(index: int) -> void:
		Court.rule(GameState, hearing["id"], options[index]["id"])
		_joined = Realm.place(hearing["id"])
		if options[index].has("gives"):
			Sound.play("equip")
	world.add_child(box)


## The place that has just joined, said as a freed camp is: what it asked for
## on its way there, or where the crown's word to it is kept.
func _welcome(world: World) -> void:
	var words: String = _joined["promise"]["line"]
	if Realm.joined(GameState.settlement).size() == Realm.places().size():
		words = Text.t("That makes five, Majesty. Elder Maren says to sleep on it.")
	elif Realm.owed(_joined["id"], GameState.settlement):
		words = Text.t("They have your word. It waits at the council table.")
	Sound.play("quest_done")
	world.hud.cards.title_card(Text.t("%s: with the crown") % _joined["name"], HudCards.in_two(words), UiStyle.reading_seconds(words))
	_joined = {}


## Where whoever sits is sorted: just before the throne's own foot, its nudge with it.
static func seat_foot(world: World) -> Vector2:
	return RoomArt.standing(RoomArt.HOME + world.map.variant, "throne")["foot"] + Vector2.DOWN


static func _thoughts() -> Array[String]:
	return [
		Text.t("It's a chair. Taller than most, and yours."),
		Text.t("The crown itches a little. That'll be the spoon.") if GameState.has_seen(Crowning.CROWNED) else Text.t("Something's missing. Best sleep on it."),
		Text.t("Your feet don't touch the ground. Nobody needs to know."),
		Text.t("From up here you can see everything. Even the cheese Bram hid behind a pillar."),
		Text.t("The pigeon on the pillar is asleep. It has seen others come and go."),
		Text.t("Your old satchel hangs on the arm. There's still a letter in it."),
	]


# --- The report's fields, by name ---------------------------------------------

## The court this morning: who waits, who stands in the hall, the answers
## given so far and, in the village, what they laid out.
func field_court(report: HarnessReport) -> String:
	var given := Court.rulings(GameState.progression.story_seen).map(func(ruling: String) -> String: return ruling.trim_prefix("court:"))
	var here := report.world.get_tree().get_nodes_in_group("npcs").filter(func(villager: Npc) -> bool: return String(villager.data["id"]).begins_with("court_"))
	if given.is_empty() and here.is_empty():
		return ""
	var laid: Array = report.world.view.hamlet.get("pieces", []).filter(func(piece: Dictionary) -> bool: return piece.has("ruling")).map(func(piece: Dictionary) -> String: return piece["art"])
	return "%s; hall %s; given %s; laid %s" % [
		Court.waiting(GameState).get("id", "nobody"),
		"empty" if here.is_empty() else " ".join(here.map(func(villager: Npc) -> String: return "%s@%d,%d" % [villager.data["who"], villager.cell.x, villager.cell.y])),
		"none" if given.is_empty() else " ".join(given),
		"nothing" if laid.is_empty() else " ".join(laid)]


## In the castle: who is on the throne.
func field_throne(report: HarnessReport) -> String:
	var world := report.world
	if not RoomArt.in_hall(world, "throne").has_area():
		return ""
	return "taken" if ThroneSeat.taken(world) != null and not world.player.sprite.visible else "empty"
