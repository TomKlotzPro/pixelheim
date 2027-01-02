extends GutTest
## areas: town night
## The crown's muster yard (Royal.YARD), which test_yards sees laid whole: the
## sheep out of the archer's way, and three recruits at their drill there by
## day, each with room and with what they aim at in reach.

const TownYards := preload("res://test/unit/test_yards.gd")
const GameStateScript := preload("res://scripts/state/game_state.gd")


func _recruits(state: GameStateScript) -> int:
	return Folk.on("town", state.progression, state.settlement, state.post, false, 3).filter(func(npc: Dictionary) -> bool: return String(npc["sprite"]).begins_with("recruit_")).size()


func test_paid_once_and_they_come() -> void:
	var state: GameStateScript = autofree(GameStateScript.new())
	state.new_game("Tom", "warrior")
	state.settlement.town_tier = Town.MAX_TIER
	state.settlement.projects.assign(Town.projects_through(Town.MAX_TIER))
	state.pack.gold = int(Royal.work(Royal.YARD)["cost"])
	assert_eq(Royal.order(Royal.YARD, state), "", "not before they are the boss of Pixelheim")
	state.mark_seen(Crowning.CROWNED)
	assert_eq(_recruits(state), 0, "nobody before the yard")
	assert_ne(Royal.order(Royal.YARD, state), "")
	assert_eq(state.pack.gold, 0)
	assert_eq(Royal.order(Royal.YARD, state), "", "once")
	assert_eq(_recruits(state), 3)


func _sheep(ordered: Array[String]) -> Array:
	var town := TownYards._town(Town.MAX_TIER, ordered)
	var kept := FarmAnimals.kept_on(town["map"], null, town["planned"]["pieces"])
	return FarmAnimals.plan_herd(town["map"], Town.MAX_TIER, kept).filter(func(animal: Dictionary) -> bool: return animal["kind"] == "sheep")


func test_no_sheep_before_the_archer() -> void:
	var before := _sheep([])
	var archer := Npcs.by_id("recruit_bow", [])
	for ordered: Array[String] in [[Royal.YARD] as Array[String], [Royal.YARD, Royal.GARDENS] as Array[String]]:
		var after := _sheep(ordered)
		assert_eq(after.size(), before.size(), "every one of them, with %s" % [ordered])
		for sheep: Dictionary in after:
			assert_false(sheep["area"].any(func(cell: Vector2i) -> bool: return cell.y == int(archer["y"]) and cell.x >= int(archer["x"])), "none in the line of fire")


func test_three_at_their_drill_by_day() -> void:
	var folk := Npcs.townsfolk().filter(func(npc: Dictionary) -> bool: return npc.get("when", {}).get("projectId", "") == Royal.YARD)
	assert_eq(folk.size(), 3)
	for npc: Dictionary in folk:
		var at := Vector2i(int(npc["x"]), int(npc["y"]))
		assert_not_null(Faces.of(npc["sprite"]), "%s has a face" % npc["id"])
		assert_true(Crowd.about(npc, 11 * 60) and not Crowd.about(npc, 21 * 60 + 30), "%s is there by day alone" % npc["id"])
		var reach := 4 if npc["id"] == "recruit_bow" else 2
		assert_true(Yards.WORKS.any(func(piece: Dictionary) -> bool: return piece["cell"] == at + Vector2i(reach, 0)), "%s has something to hit" % npc["id"])
		for other: Vector2i in Yards.WORKS.map(func(piece: Dictionary) -> Vector2i: return piece["cell"]) + folk.filter(func(one: Dictionary) -> bool: return one != npc).map(func(one: Dictionary) -> Vector2i: return Vector2i(int(one["x"]), int(one["y"]))):
			assert_gt(maxi(absi(other.x - at.x), absi(other.y - at.y)), 1, "%s has room to swing" % npc["id"])
