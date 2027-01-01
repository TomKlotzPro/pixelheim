extends Feature
## areas: town rooms story night +town_house*
## The evening of a banquet, in the world (Banquet's rules, features/banquet_table's
## page): the castle's hall being laid from five, the bell and a word at seven
## wherever the hero is, the scene as they walk in (BanquetScene), then the hall
## as they have it till eleven, everybody with a word on the meal, some dancing,
## and home by the door. `--feast` and the report's feast=; its flows are in
## tools/flows.d/banquet.txt.

## Who gets up to dance once the plates are empty, and where, before the hearth.
const DANCERS := {
	"settler_iva": Vector2i(8, 7), "settler_wren": Vector2i(9, 8), "villager_ana": Vector2i(11, 7), "settler_mira": Vector2i(8, 10),
	"kid_nell": Vector2i(10, 10), "perrine": Vector2i(11, 9), "settler_tomas": Vector2i(5, 11), "saltmere_wenna": Vector2i(6, 12),
}
## What one does at table by themselves, so many at once, for so many seconds.
const DOES := ["eat", "cup", "eat", "talk", "laugh", "rest"]
const BUSY := 3
const BUSY_S := 4
## The dancers get up from this hour on, one after the other.
const DANCING := 19 * 60 + 30
## An hour after its doors opened, the kitchen says so.
const LATE := 20 * 60

## The small scenes a run asked for (`--feast`), by id, and whether it asked for
## the evening's end.
static var asked: Array = []
static var _late := false
## What was said last of the doors, and of the evening's end.
var _said := ""
var _tasted := 0
var _busy := {}


func layers() -> Dictionary[String, MapLayer]:
	return {"feast": FeastLayer.new()}


func before_first_map(flags: HarnessFlags) -> void:
	asked = flags.list("--feast") if flags.has("--feast") else []
	_late = "late" in asked


func every_second(world: World) -> void:
	if _late:
		_late = false
		GameState.world.steps += Banquet.TILL - DayNight.minute_of(GameState.world.steps) - 3
	if Screen.holds() > 0 or world.has_meta("gathering"):
		return
	_call(world)
	if world.map.id != RoomArt.HOME or world.foes.in_fight() or world.player.dead:
		return
	if Banquet.due(GameState):
		_open(world)
	elif not Banquet.on(GameState).is_empty():
		_party(world)
	elif BanquetHall.is_laid(world.map.id, GameState):
		_lay(world)
	elif not guests(world).is_empty():
		_see_out(world)


static func guests(world: World) -> Array:
	return world.get_tree().get_nodes_in_group("npcs").filter(func(villager: Npc) -> bool: return BanquetHall.is_guest(villager.data) and not villager.is_queued_for_deletion())


# --- Before ---------------------------------------------------------------------

## Seven o'clock, wherever the hero is: the castle's bell in the village and
## under its own roof, and a word; an hour on, one from the kitchen.
func _call(world: World) -> void:
	if not Banquet.due(GameState) or world.map.id == RoomArt.HOME:
		return
	var which := "late" if DayNight.minute_of(GameState.world.steps) >= LATE else "doors"
	var said := "%s %d" % [which, Gathering.day_of(GameState.world.steps)]
	if said == _said or world.messages.up():
		return
	_said = said
	if which == "doors" and (world.map.id.begins_with("town") or RoomArt.at_home(world.map.id)):
		Sound.play("bell_ring", false, 0.7)
	world.messages.flash(BanquetHall.words()[which])


## Being laid while the hero stands there: one more thing on the tables every
## few minutes, and whoever carries them going to and fro.
func _lay(world: World) -> void:
	var table := FeastTable.of(world.view)
	if table == null:
		_draw_again(world, world.player_cell)
		return
	var there := table.stands.size()
	if table.lay(DayNight.minute_of(GameState.world.steps)) > there:
		Sound.play("equip", true, 1.3, -8.0)
	for hand: Npc in guests(world):
		_carry(hand)


## From the kitchen's door to the tables with something in their hands, and
## back for the next.
static func _carry(hand: Npc) -> void:
	if not hand.data.get("hand", false):
		return
	var kitchen := Vector2i(2, 17)
	if hand.gather_at != Npc.NOWHERE and hand.cell != hand.gather_at:
		return
	var load_: Node = hand.get_node_or_null("load")
	if load_ != null:
		load_.queue_free()
		load_.name = "gone"
	if hand.cell == kitchen or (load_ == null and hand.gather_at == Npc.NOWHERE):
		BanquetScene.give(hand, ["cloche", "dish_bread", "posy_" + Almanac.season(Gathering.day_of(GameState.world.steps)), "cloche"][Npcs.id_hash(hand.data["id"]) % 4])
		hand.gather_at = BanquetHall.HANDS[hand.data["who"]] if hand.cell == kitchen and BanquetHall.HANDS[hand.data["who"]].x > 10 else Vector2i(18, 9 + Npcs.id_hash(hand.data["id"]) % 8)
	else:
		hand.gather_at = kitchen


## The hall as it has become while the hero was in it, under a breath of dark.
func _draw_again(world: World, at: Vector2i) -> void:
	world.set_meta("gathering", true)
	await world.hushed_build(true)
	world.remove_meta("gathering")
	world.go(world.load_map(RoomArt.HOME), BanquetHall.DOORSTEP if BanquetHall.TABLES.has_point(at) else at, Passage.CUT)


# --- The evening ----------------------------------------------------------------

## The hero is in the hall and everybody is waiting.
func _open(world: World) -> void:
	if FeastTable.of(world.view) == null or guests(world).filter(func(guest: Npc) -> bool: return guest.data.has("place")).is_empty():
		_draw_again(world, world.player_cell)
		return
	var scene := BanquetScene.new()
	scene.world = world
	scene.asked = asked
	world.add_child(scene)


## Till eleven: some eat, some talk, the plates empty and the candles burn down;
## the dancers dance.
func _party(world: World) -> void:
	var minute := DayNight.minute_of(GameState.world.steps)
	var table := FeastTable.of(world.view)
	if table != null:
		table.wear(minute)
	if GameState.settings.reduce_motion:
		return
	var sitting: Array = []
	var rises := minute >= DANCING
	for guest: Npc in guests(world):
		if guest.seated():
			var id: String = guest.data["who"]
			if DANCERS.has(id) and rises:
				rises = false
				guest.leave_table(BanquetHall.beside(guest.data["place"]))
				guest.home = DANCERS[id]
				guest.rest_face = "down"
				guest.gather_at = guest.home
				guest.set_meta("dancing", true)
			else:
				sitting.append(guest)
		elif guest.has_meta("dancing") and guest.cell == guest.home:
			FourGiftsFeature._dance(guest)
	for id: String in _busy.keys():
		_busy[id] -= 1
		if _busy[id] <= 0:
			_busy.erase(id)
			for guest: Npc in sitting.filter(func(one: Npc) -> bool: return one.data["id"] == id):
				guest.at_table("rest")
	while _busy.size() < mini(BUSY, sitting.size()):
		var guest: Npc = sitting.pick_random()
		_busy[guest.data["id"]] = BUSY_S
		guest.at_table(DOES.pick_random())


const FourGiftsFeature := preload("res://scripts/features/four_gifts/feature.gd")


## Eleven: home by the door, the nearest to it first and one after the other;
## the last two together, for one of them needs an arm.
func _see_out(world: World) -> void:
	var door := FourGifts.door(world.map)
	var staying: Array = []
	for guest: Npc in guests(world):
		if guest.cell == door:
			guest.queue_free()
		elif guest.gather_at != door:
			staying.append(guest)
	if staying.is_empty():
		return
	var day := "over %d" % Gathering.day_of(GameState.world.steps)
	if _said != day:
		_said = day
		world.messages.flash(BanquetHall.words()["over"])
	if FeastTable.of(world.view) != null:
		FeastTable.of(world.view).eat(range(FeastTable.SLOTS.size()))
	staying.sort_custom(func(a: Npc, b: Npc) -> bool: return a.position.distance_squared_to(MapView.center(door)) < b.position.distance_squared_to(MapView.center(door)))
	if staying.size() == 2:
		world.fx.say(BanquetHall.words()["last"], (staying[1] as Npc).position + Vector2(0, -34))
	for one: Npc in staying if staying.size() == 2 else staying.slice(0, 1):
		if one.has_meta("dances"):
			(one.get_meta("dances") as Tween).kill()
			one.sprite.position = one.get_meta("stood")
		if one.seated():
			one.leave_table(BanquetHall.beside(one.data["place"]))
		elif one.data.has("pose"):
			# Off the boards, a step before them.
			one.data.erase("pose")
			one.data.erase("lean")
			one.place_at(Vector2i(7, 10))
		one.gather_at = door


# --- E --------------------------------------------------------------------------

## The cells of the tables one takes something from: before the hero's own
## plate, and the long ones' near ends.
static func _dish_at(cell: Vector2i) -> bool:
	return cell == BanquetHall.PLATE or (cell.y == 17 and (cell.x in [15, 16, 22, 23]))


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if not _at_table(world):
		return null
	if cell == BanquetHall.CHAIR_CELL and world.player_cell == BanquetHall.BEHIND and ThroneSeat.taken(world) == null:
		return Rect2(BanquetHall.CHAIR - Vector2(11, 38), Vector2(22, 36))
	return Rect2(cell * MapView.TILE, Vector2.ONE * MapView.TILE) if _dish_at(cell) else null


func interact(world: World, cell: Vector2i) -> bool:
	if not _at_table(world):
		return false
	if cell == BanquetHall.CHAIR_CELL and world.player_cell == BanquetHall.BEHIND:
		# Sitting, E is for whoever sits beside them.
		if ThroneSeat.taken(world) != null:
			return false
		BanquetHall.sit(world)
		return true
	if not _dish_at(cell):
		return false
	var table := FeastTable.of(world.view)
	var dishes := BanquetHall.dishes(table.menu, table.season)
	world.messages.flash(BanquetHall.words()["tastes"][dishes[_tasted % dishes.size()]])
	Sound.play("item_use")
	_tasted += 1
	return true


static func _at_table(world: World) -> bool:
	return world.map != null and world.map.id == RoomArt.HOME and FeastTable.of(world.view) != null and not Banquet.on(GameState).is_empty()


# --- The report's field ---------------------------------------------------------

## Who is there, how many of them seated, up by their places, dancing or going
## home, what stands on the tables, whether the hero sits, and what is being said
## in the scene, or that it asks.
func field_feast(report: HarnessReport) -> String:
	var world := report.world
	var table := FeastTable.of(world.view) if world.view != null and world.map.id == RoomArt.HOME else null
	if table == null:
		return ""
	var there := guests(world)
	var count := func(test: Callable) -> int: return there.filter(test).size()
	var scenes := world.get_children().filter(func(node: Node) -> bool: return node is BanquetScene)
	return "there %d; seated %d; up %d; dancing %d; dishes %d; hero %s; scene %s" % [
		there.size(), count.call(func(one: Npc) -> bool: return one.seated() and not one.data.get("up", false)), count.call(func(one: Npc) -> bool: return one.data.get("up", false)),
		count.call(func(one: Npc) -> bool: return one.has_meta("dances")), table.stands.size(), "sits" if ThroneSeat.taken(world) != null else "stands",
		scenes[0].now() if not scenes.is_empty() else "none"]
