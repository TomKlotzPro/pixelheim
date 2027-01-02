extends Feature
## areas: town rooms night +town_house*
## The guard about the village (Guard): the council table, in the town's hall or
## the castle's, opens on whom to sign for (CouncilScreen), the captain's morning
## report is E's on them, and Young Wick walks the streets by night with a
## lantern.

const WATCHMAN := "guard_wick"
## The night's round: the old castle, the square and the market, over the bridge
## and up the avenue, round the great fountain, then back by the gate's road,
## corner after corner.
const ROUND: Array[Vector2i] = [
	Vector2i(20, 27), Vector2i(33, 27), Vector2i(40, 27), Vector2i(49, 26), Vector2i(75, 21), Vector2i(96, 21), Vector2i(122, 28), Vector2i(140, 28), Vector2i(140, 21),
	Vector2i(96, 21), Vector2i(75, 21), Vector2i(49, 12), Vector2i(40, 12), Vector2i(33, 12), Vector2i(20, 12), Vector2i(20, 20),
]
## Where the village ends until there is a castle to walk round.
const VILLAGE_ENDS := 76
## His lantern's light: its height over his feet, its reach.
const LANTERN := Vector2(-12, -10)
const LANTERN_REACH := 78.0

var _corner := 0


func every_second(world: World) -> void:
	if world.map.id != "town" or not GameState.has_seen(Guard.key("wick")):
		return
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] != WATCHMAN:
			continue
		if not villager.has_node("lantern"):
			var light := Lights.make(LANTERN, LANTERN_REACH, Lights.LAMP, 1.0, true)
			light.name = "lantern"
			villager.add_child(light)
		if not villager.away and villager.gather_at in [Npc.NOWHERE, villager.cell]:
			# Up the avenue and round its fountain once there is a castle there.
			var round_ := ROUND.filter(func(corner: Vector2i) -> bool: return corner.x < VILLAGE_ENDS or Crowning.lives_in_castle(GameState.settlement))
			_corner = (_corner + 1) % round_.size()
			villager.gather_at = round_[_corner]


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if not _table(world, cell):
		return null
	var stands := RoomArt.at_council(world, "table_council")
	return Rect2(stands.position * MapView.TILE, stands.size * MapView.TILE)


func interact(world: World, cell: Vector2i) -> bool:
	if _table(world, cell):
		world.add_child(CouncilScreen.new())
		return true
	var by := world.folk.beside()
	var told := Guard.report(GameState)
	if told.is_empty() or by.is_empty() or not (by["npc"] as Dictionary).get("reports", false):
		return false
	world.player.face(Vector2(by["side"]))
	Guard.take(GameState)
	Sound.play("coin_gain")
	var box := DialogueBox.new()
	box.npc = (by["npc"] as Dictionary).merged({"lines": [told["line"]]}, true)
	world.add_child(box)
	return true


## Whether `cell` is the council's table, with something to sign on it.
static func _table(world: World, cell: Vector2i) -> bool:
	return RoomArt.at_council(world, "table_council").has_point(cell) and not CouncilScreen.ribbons().is_empty()


# --- The report's fields, by name ---------------------------------------------

## Who serves, who of them stands on this map and where, and whether the
## captain's report waits.
func field_guard(report: HarnessReport) -> String:
	var serving := Guard.serving(GameState.progression.story_seen)
	if serving.is_empty():
		return ""
	var ids: Array = []
	for hire: Dictionary in serving:
		ids.append_array(hire["who"])
	var here := report.world.get_tree().get_nodes_in_group("npcs").filter(func(villager: Npc) -> bool: return villager.data["id"] in ids and not villager.away)
	return "%s; here %s; report %s" % [
		" ".join(serving.map(func(hire: Dictionary) -> String: return hire["id"])),
		"nobody" if here.is_empty() else " ".join(here.map(func(villager: Npc) -> String: return "%s@%d,%d" % [String(villager.data["id"]).get_slice("_", 1), villager.cell.x, villager.cell.y])),
		"waits" if not Guard.report(GameState).is_empty() else "told"]
