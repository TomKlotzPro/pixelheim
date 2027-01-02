extends Feature
## areas: town story rooms
## Gudrun's tale of the blue house in the world (Tales, Geraniums): her string hung
## and stood still by, the lady's word, eight geraniums taken from two carts and
## carried to the house each would like, everybody's push (PushScene), and what is
## left of it all (Sills). Then the lady has another one to place now and then, and
## goes round the village on market days (crowd.json). `--geraniums` and the
## report's geraniums=; its flows are in tools/flows.d/tale_geraniums.txt.

const Regards := preload("res://scripts/features/regard/feature.gd")
const ID := Geraniums.ID
## A pot is offered on any of a front's cells so near its door.
const FRONT := 3
## Between two good mornings to a pot, in seconds, and how near to whoever says it.
const GREETS_S := 3.5
const NEAR := 44.0
## Where Gudrun waits while her string hangs, her back to it: she can't look.
const WATCHES := Vector2i(92, 40)

var _greeted := -INF
var _greeters := {}
var _greets := 0
var _asked := {}


func flags_after() -> String:
	return "--tale"


## `--geraniums placed=colonel.ernest;hand=mathilde;lean=-0.35`.
func before_first_map(flags: HarnessFlags) -> void:
	for spec in flags.value("--geraniums").split(";", false):
		var what := spec.get_slice("=", 0)
		var says := spec.get_slice("=", 1)
		Tales.keep(ID, what, Array(says.split(".")) if what == "placed" else float(says) if what == "lean" else says, GameState)


func layers() -> Dictionary[String, MapLayer]:
	return {"geraniums": Sills.new()}


func stepped(world: World) -> void:
	_carry(world)
	if _pot(world) != null:
		_greet(world)
	var string := _string(world)
	if string != null and Tales.at(ID, "string", GameState):
		if string.stirred < 0.5:
			_gudrun_says(world, Geraniums.data()["string"]["moves"])
		string.stir()


func every_second(world: World) -> void:
	_carry(world)
	Sills.lay(world.view)
	if Tales.beat(ID, GameState).get("id", "") == "string" and world.map.id == "town":
		_bring_gudrun(world)
		var string := _string(world)
		if string != null and string.still():
			world.player.drawing.play("idle")
			_gudrun_says(world, Geraniums.data()["string"]["still"])
			Sound.play("crystal", false, 0.8, -8.0)
			Tales.go_on(ID, GameState)
	if world.map.id == Geraniums.ROOM and _visiting():
		for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
			if villager.data["id"] == Geraniums.LADY and not villager.away:
				villager.set_away(true)


## The lady is out on her round (the crowd's rows): not at home as well.
static func _visiting() -> bool:
	return Tales.told(ID, GameState) and MarketDay.open(GameState.progression, GameState.settlement, Gathering.day_of(GameState.world.steps)) \
			and Crowd.about({"hours": [8, 12.5]}, DayNight.minute_of(GameState.world.steps))


## Over her head; on the plate, with her name, where she isn't seen.
static func _gudrun_says(world: World, words: String) -> void:
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] == "gudrun" and not villager.away:
			var lines := BanquetScene.in_lines(words)
			var at := Regards.over(world, villager, lines)
			if at != Vector2.INF:
				world.fx.say(lines, at)
				return
	world.messages.flash(Text.t("%s: %s") % ["Gudrun", words])


static func _bring_gudrun(world: World) -> void:
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] == "gudrun" and villager.home != WATCHES and not villager.away \
				and not world.camera_rig.in_view(villager.position, MapView.TILE) and not world.camera_rig.in_view(MapView.center(WATCHES), MapView.TILE):
			villager.home = WATCHES
			villager.offsets = [Vector2i.ZERO]
			villager.rest_face = "down"
			villager.place_at(WATCHES)


# --- In their arms -------------------------------------------------------------------

static func _pot(world: World) -> CarriedPot:
	return world.player.carrying as CarriedPot if is_instance_valid(world.player.carrying) else null


## The pot in the hero's arms as the tale has it: there again after a door or a
## game loaded, and back on its cart once out of the village, or as soon as there
## is a fight: both hands are needed for that.
func _carry(world: World) -> void:
	var id := Geraniums.hand(GameState)
	var fights := world.foes.in_fight()
	if id != "" and (fights or not (Regards.in_the_village(world) or RoomArt.at_home(world.map.id))):
		if not fights:
			world.messages.flash(Geraniums.data()["travels"] % Geraniums.pot(id)["name"])
		if not Geraniums.pot(id).has("cart"):
			Tales.keep(ID, "gave", -99, GameState)
		Geraniums.put_back(GameState)
		id = ""
	var pot := _pot(world)
	if pot != null and pot.who != id:
		pot.queue_free()
		world.player.carrying = null
		pot = null
	if pot == null and id != "" and not is_instance_valid(world.player.carrying):
		CarriedPot.give(world.player, id)


## Whoever they pass has a word for the one in the pot.
func _greet(world: World) -> void:
	if GameClock.since(_greeted) < GREETS_S or Screen.holds() > 0:
		return
	var pot := Geraniums.hand(GameState)
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		var said := "%s/%s" % [pot, villager.data["id"]]
		if _greeters.has(said) or villager.position.distance_to(world.player.position) > NEAR or not villager.at_leisure() or villager.data["id"] in ["town_cat", "town_dog"]:
			continue
		var all: Array = Geraniums.data()["greets"]
		var words := BanquetScene.in_lines(all[_greets % all.size()] % Text.bare(Geraniums.pot(pot)["name"]))
		var at := Regards.over(world, villager, words)
		if at == Vector2.INF:
			continue
		_greets += 1
		_greeters[said] = true
		_greeted = GameClock.played()
		villager.look_to(Vector2i(world.player.position - villager.position))
		world.fx.say(words, at)
		return


# --- What E meets ------------------------------------------------------------------------

func prompt_at(world: World, cell: Vector2i) -> Variant:
	if world.map.id != "town" or GameState.town_tier() < Town.MAX_TIER:
		return null
	if Geraniums.hand(GameState) != "":
		var door := _front(world, cell)
		if door != "":
			return Rect2(Sills.sill(world.view, door) - Vector2(8, 20), Vector2(16, 20))
	var cart := _cart(cell)
	if cart != "":
		return Rect2(Vector2((Sills.cart_cell(cart) + Vector2i(-1, -1)) * MapView.TILE), Vector2(48, 32))
	if _at_the_blue_house(world, cell):
		return Rect2(Vector2(cell * MapView.TILE), Vector2.ONE * MapView.TILE)
	return null


## The house whose front the hero faces, a pot in their arms: its id, "" for none.
static func _front(world: World, cell: Vector2i) -> String:
	for door: Dictionary in Geraniums.data()["doors"]:
		var at := Sills.cell_of(door)
		if cell.y == at.y and absi(cell.x - at.x) <= FRONT and world.player_cell.y > cell.y and Sills.sill(world.view, door["id"]) != Vector2.INF:
			return door["id"]
	return ""


static func _cart(cell: Vector2i) -> String:
	for cart: String in ["avenue", "square"]:
		if cell - Sills.cart_cell(cart) in Sills.COVERS and not Geraniums.on_cart(cart, GameState).is_empty():
			return cart
	return ""


static func _at_the_blue_house(world: World, cell: Vector2i) -> bool:
	return Sills.ground_of(world.view, Geraniums.DOOR).has_point(cell) and (Tales.at(ID, "push", GameState) or Tales.at(ID, "string", GameState) and _string(world) == null)


## The house whose room the hero stands in, by where its way out leads: "" for none.
static func _inside(world: World) -> String:
	for way: Dictionary in world.map.portals.values():
		for door: Dictionary in Geraniums.data()["doors"]:
			if way.get("mapId", "") == "town" and Sills.cell_of(door).distance_to(Vector2i(int(way["x"]), int(way["y"]))) < 3.0:
				return door["id"]
	return ""


func interact(world: World, cell: Vector2i) -> bool:
	# Brought in by the front door, to whoever is there: asked once, if it isn't theirs.
	var house := _inside(world) if Geraniums.hand(GameState) != "" and not world.folk.beside().is_empty() else ""
	if house != "" and not _asked.has(Geraniums.hand(GameState) + "/" + house):
		_asked[Geraniums.hand(GameState) + "/" + house] = true
		_offer(world, house)
		return true
	if world.map.id == Geraniums.ROOM:
		var beside := world.folk.beside()
		if not beside.is_empty() and beside["npc"]["id"] == Geraniums.LADY and Tales.begun(ID, GameState):
			return _lady(world, beside)
		return false
	if prompt_at(world, cell) == null:
		return false
	if Geraniums.hand(GameState) != "" and _front(world, cell) != "":
		_offer(world, _front(world, cell))
	elif _cart(cell) != "":
		var id := Geraniums.take(_cart(cell), GameState)
		_carry(world)
		Sills.lay(world.view)
		world.player.drawing.reach()
		Sound.play("pickup", false, 0.9)
		var one := Geraniums.pot(id)
		world.messages.flash(Text.t("%s: %s") % [one["name"], one["letter"]])
	elif Tales.at(ID, "push", GameState):
		_push(world)
	else:
		world.player.face(Vector2.UP)
		world.player.drawing.hold_out()
		PushScene.hang(world, PushScene.BY_CORNER)
		Sound.play("equip", false, 1.2, -6.0)
	return true


static func _push(world: World) -> void:
	if world.foes.in_fight():
		return
	var scene := PushScene.new()
	scene.world = world
	world.add_child(scene)


static func _string(world: World) -> PlumbLine:
	return world.view.actors.get_node_or_null("plumb_line") as PlumbLine


## The pot held out at a house: it has a home, or it hangs its head and is told why.
func _offer(world: World, door: String) -> void:
	var one := Geraniums.pot(Geraniums.hand(GameState))
	var answer := Geraniums.offer(door, GameState)
	world.messages.flash(answer["line"])
	if not answer["right"]:
		_pot(world).droop()
		Sound.play("ui_deny", false, 0.8, -6.0)
		return
	_carry(world)
	Sills.lay(world.view)
	world.player.drawing.reach()
	Sound.play("equip", false, 0.9, -4.0)
	Sound.play("heal", false, 1.2, -8.0)
	_bloom(world, one["id"])
	if not one.has("cart"):
		GameState.pack.earn(Geraniums.THANKS)
		GameState.gold_changed.emit(GameState.pack.gold)
		world.fx.show_gains({"gold": Geraniums.THANKS}, world.player.position)
	if Geraniums.all_placed(GameState) and Tales.at(ID, "pots", GameState):
		Tales.go_on(ID, GameState)
	GameState.save_now()


## It lifts its head, and flowers.
static func _bloom(world: World, id: String) -> void:
	var root := world.view.actors.get_node_or_null("geranium_" + id)
	if root == null or GameState.settings.reduce_motion:
		return
	var still := root.get_child(0) as Sprite2D
	var full := still.texture
	still.texture = WorldArt.texture(Sills.FAMILY, id, CarriedPot.DROOPS)
	var lifts := still.create_tween()
	lifts.tween_interval(0.35)
	lifts.tween_callback(func() -> void: still.texture = WorldArt.texture(Sills.FAMILY, id, CarriedPot.STANDS))
	lifts.tween_interval(0.3)
	lifts.tween_callback(func() -> void:
		still.texture = full
		still.scale = Vector2(0.85, 1.2))
	lifts.tween_property(still, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## A word with the lady of the house: her letters, then whoever is in the hero's
## arms, and once it is all told another one to place.
func _lady(world: World, beside: Dictionary) -> bool:
	var words: Dictionary = Geraniums.data()["lady"]
	world.player.face(Vector2(beside["side"]))
	if Tales.at(ID, "lady", GameState):
		_talk(world, words["lines"], words["choices"], func() -> void:
			if Tales.at(ID, "lady", GameState):
				Tales.go_on(ID, GameState))
		return true
	var one := Geraniums.pot(Geraniums.hand(GameState))
	if not one.is_empty():
		world.messages.flash(words["hint"] % [Catalog.one(Geraniums.data()["doors"], one["home"])["name"], one["name"]])
	elif Geraniums.another(GameState) != "":
		var next := Geraniums.pot(Geraniums.another(GameState))
		_talk(world, [words["later"], words["gives"] % next["name"]], [], func() -> void:
			Geraniums.give_another(GameState)
			_carry(world)
			world.messages.flash(Text.t("%s: %s") % [next["name"], next["letter"]]))
	else:
		world.messages.flash(words["after" if Tales.told(ID, GameState) else "meanwhile"])
	return true


static func _talk(world: World, lines: Array, options: Array, then: Callable) -> void:
	var box := DialogueBox.new()
	box.npc = {"id": "tale", "name": Geraniums.data()["lady"]["name"], "sprite": "lady_blue", "lines": lines}
	box.choices = options.map(func(option: Dictionary) -> String: return option["label"])
	box.replies = options.map(func(option: Dictionary) -> String: return option["line"])
	if options.is_empty():
		world.interaction.talks.once_heard(then)
	else:
		box.on_choice = func(_index: int) -> void:
			GameState.dialogue_closed.connect(func(_who: String) -> void: then.call(), CONNECT_ONE_SHOT)
	world.add_child(box)


## With a pot in their arms the Next line is its letter; else, the tale followed, the
## cart that still has somebody on it.
func lead(world: World) -> Dictionary:
	var title: String = Geraniums.data()["title"]
	var one := Geraniums.pot(Geraniums.hand(GameState))
	if not one.is_empty():
		return Bearing.at_place(title, Text.t("%s: %s") % [one["name"], one["letter"]], "", Bearing.NOWHERE)
	if GameState.progression.tracked != Tales.KEY + ID or world.map == null or Tales.beat(ID, GameState).get("id", "") != "pots":
		return {}
	var carts: Array = ["avenue", "square"].filter(func(cart: String) -> bool: return not Geraniums.on_cart(cart, GameState).is_empty())
	return Tales.lead(ID, GameState).merged(Bearing.at_place(title, Tales.beat(ID, GameState)["text"], "town", Sills.cart_cell(carts[0]) + Vector2i.DOWN), true) if not carts.is_empty() else {}


# --- The report's field ------------------------------------------------------------------

func field_geraniums(report: HarnessReport) -> String:
	if not Tales.begun(ID, GameState) and not Tales.told(ID, GameState):
		return ""
	var hand := Geraniums.hand(GameState)
	var scene: Array = report.world.get_children().filter(func(node: Node) -> bool: return node is PushScene)
	var laid := report.world.view.actors.get_children().filter(func(node: Node) -> bool: return String(node.name).begins_with("geranium_") and not node.is_queued_for_deletion()).size() if report.world.view != null else 0
	return "hand %s; placed %d; laid %d; lean %.2f%s%s" % [hand if hand != "" else "none", Geraniums.placed(GameState).size(), laid, Geraniums.lean(GameState),
		"; pushed %d" % scene[0].heaves if not scene.is_empty() else "", ";hung" if _string(report.world) != null else ""]
