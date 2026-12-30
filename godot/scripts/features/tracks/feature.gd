extends Feature
## areas: town travel story field night +overworld*
## Hortense's story in the world (Tracks says when, TracksLayer draws it): the
## prints followed, the sausage picked up, Sela grumbling as the hero goes by,
## the yaps by the cart after dark, and E on Hortense until she is won over (then
## she has her lines, as any villager). Its flows are in tools/flows.d/tracks.txt.

## So many of the prints' cells walked over in a morning, to so near where they give
## out (in cells), is a track followed.
const FOLLOWED := 6
const GIVE_OUT := 3.0
## How near Sela is overheard, and how near and how often the cart yaps, in cells
## and seconds.
const OVERHEARD := 5.0
const YAPS_NEAR := 11.0
const YAPS_S := 5.0
## The words stand this far over Sela's head, and over the cart's ground.
const AIR := 14.0
const OVER_CART := Vector2(0, -40)

## The world this is about: a feature outlives a game, and the next begins anew.
var _world := 0
var _trodden := {}
var _heard_day := -1
var _yapped := -INF
var _yap := 0
## What was last said over a head or the cart, for the report.
var _said := ""


func layers() -> Dictionary[String, MapLayer]:
	return {"tracks": TracksLayer.new()}


func stepped(world: World) -> void:
	if _world != world.get_instance_id():
		_world = world.get_instance_id()
		_trodden = {}
		_heard_day = -1
		_said = ""
	_grumble(world)
	if _printed() and TracksLayer.trodden(world.map.id).has(world.player_cell):
		_trodden[[world.map.id, world.player_cell]] = true
		var last: Vector2 = TracksLayer.WAY[Routes.MAP][-1]
		if world.map.id == Routes.MAP and _trodden.size() >= FOLLOWED and last.distance_to(Vector2(world.player_cell)) <= GIVE_OUT:
			GameState.mark_seen(Tracks.PRINTS)
			world.messages.flash(Tracks.words()["followed"])


static func _printed() -> bool:
	return Tracks.printed(GameState.progression, GameState.settlement, DayNight.minute_of(GameState.world.steps))


## Sela to herself, once a day, as the hero comes by in the inn.
func _grumble(world: World) -> void:
	var day := Gathering.day_of(GameState.world.steps)
	if world.map.id != "town_inn" or day == _heard_day or not Tracks.unsolved(GameState.progression, GameState.settlement):
		return
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] == "innkeeper" and not villager.away and Vector2(villager.cell).distance_to(Vector2(world.player_cell)) <= OVERHEARD:
			_heard_day = day
			var over := villager.figure().merge(villager.marked()) if villager.marked().has_area() else villager.figure()
			_say(world, Tracks.words()["grumbles"][day % 3], Vector2(over.get_center().x, over.position.y - AIR))
			GameState.mark_seen(Tracks.GRUMBLE)


func _say(world: World, words: String, at: Vector2) -> void:
	_said = words
	world.fx.say(words, at)


func every_second(world: World) -> void:
	var tree := world.get_tree()
	for prints: Node2D in tree.get_nodes_in_group(TracksLayer.PRINTS):
		# Followed, they stay till noon all the same.
		prints.visible = _printed() or (prints.visible and GameState.has_seen(Tracks.PRINTS) and DayNight.minute_of(GameState.world.steps) < Tracks.NOON)
	for little: LittleOne in tree.get_nodes_in_group(TracksLayer.LITTLE):
		little.hero = world.player
	if world.map.id != Routes.MAP or world.foes.in_fight() or Screen.holds() > 0 or not DayNight.is_night(GameState.world.steps) \
			or not Tracks.unsolved(GameState.progression, GameState.settlement) or GameClock.since(_yapped) < YAPS_S:
		return
	var cart := HouseArt.foot_of(TracksLayer.CART)
	if world.player.position.distance_to(cart) <= YAPS_NEAR * MapView.TILE:
		_yapped = GameClock.played()
		_say(world, Tracks.words()["yaps"][_yap % 3], cart + OVER_CART)
		_yap += 1
		GameState.mark_seen(Tracks.YAPS)


# --- E: the sausage on the path, and Hortense -----------------------------------

func prompt_at(world: World, cell: Vector2i) -> Variant:
	return Prompt.pixels(Rect2i(TracksLayer.DROPPED, Vector2i.ONE)) if _by_sausage(world, cell) else null


## Whether the sausage is on the faced `cell`, or underfoot, or beside the hero.
func _by_sausage(world: World, cell: Vector2i) -> bool:
	return world.map.id == Routes.MAP and Tracks.dropped(GameState.progression, GameState.settlement) \
			and (cell == TracksLayer.DROPPED or world.player_cell == TracksLayer.DROPPED or world.interaction.things.near(func(at: Vector2i) -> bool: return at == TracksLayer.DROPPED) != Things.NOWHERE)


func interact(world: World, cell: Vector2i) -> bool:
	if _by_sausage(world, cell):
		GameState.mark_seen(Tracks.SAUSAGE)
		world.get_tree().call_group(TracksLayer.SAUSAGE, "queue_free")
		Sound.play("pickup")
		world.messages.flash(Tracks.words()["picked"])
		return true
	var beside := world.folk.beside()
	if beside.is_empty() or beside["npc"]["id"] != Tracks.ID or world.map.id != Routes.MAP or GameState.has_seen(Tracks.MET):
		return false
	world.player.face(Vector2(beside["side"]))
	var words := Tracks.words()
	var given := GameState.has_seen(Tracks.SAUSAGE)
	var first: Array = [] if GameState.has_seen(Tracks.FOUND) else words["asks"]
	GameState.mark_seen(Tracks.FOUND)
	var box := DialogueBox.new()
	box.npc = (beside["npc"] as Dictionary).merged({"lines": first + (words["gives"] if given else words["again"])}, true)
	world.add_child(box)
	if given:
		GameState.dialogue_closed.connect(func(_who: String) -> void: _won_over(world), CONNECT_ONE_SHOT)
	return true


## She'd stay, had she a roof: the shop is the projects board's from now on.
func _won_over(world: World) -> void:
	GameState.mark_seen(Tracks.MET)
	if is_instance_valid(world):
		world.get_tree().call_group(TracksLayer.LITTLE, "set", "fed", true)


# --- The report's field ---------------------------------------------------------

## "" where nothing of it is, else prints:<drawn or gone>.<cells walked over> sausage:<there or gone>
## cart:<where the puppy is>.<where the kitten is, or none for no cart> said:<the last words>
func field_tracks(report: HarnessReport) -> String:
	var tree := report.world.get_tree()
	var out: PackedStringArray = []
	var prints := tree.get_nodes_in_group(TracksLayer.PRINTS)
	var little := tree.get_nodes_in_group(TracksLayer.LITTLE)
	if prints.is_empty() and little.is_empty() and _said == "":
		return ""
	out.append("prints:%s.%d" % ["drawn" if prints.any(func(node: Node2D) -> bool: return node.visible) else "gone", _trodden.size()])
	out.append("sausage:" + ("there" if not tree.get_nodes_in_group(TracksLayer.SAUSAGE).is_empty() else "gone"))
	out.append("cart:" + ("none" if little.is_empty() else ".".join(little.map(func(one: LittleOne) -> String: return one.place()))))
	if _said != "":
		out.append("said:" + _said)
	return " ".join(out)
