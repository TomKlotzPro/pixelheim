extends GutTest
## The Seam Warden (features/warden_runs): a charge goes through a cracked wall
## and stops at whole rock, the way out holds till the other two are down, a
## hall it has left stands open, and no blow of any kind counts on it.

const HALL := "shafts_blackseam"
const LAIR := Vector2(26.5, 11.5) * MapView.TILE
const Stubs := preload("res://test/unit/test_boss_acts.gd")

var _seen: Array
var _hunted: Array


func before_each() -> void:
	_seen = GameState.progression.story_seen.duplicate()
	_hunted = GameState.progression.hunted.duplicate()
	GameState.progression.hunted.erase("seam_warden")
	for wall: Dictionary in WardenRun.walls(HALL):
		GameState.progression.story_seen.erase(WardenRun.seen_id(wall))


func after_each() -> void:
	GameState.progression.story_seen.assign(_seen)
	GameState.progression.hunted.assign(_hunted)


func _hall() -> MapData:
	var map := MapData.load_by_id(HALL)
	WardenRun.shut(map)
	return map


func _wall(id: String) -> Dictionary:
	return WardenRun.walls(HALL).filter(func(wall: Dictionary) -> bool: return wall["id"] == id)[0]


## Its run from where it sleeps, or `from`, at the middle of `wall`'s cracks.
func _run_at(map: MapData, wall: Dictionary, from := LAIR) -> Dictionary:
	var crack := WardenRun.rect_of(wall["crack"])
	return WardenRun.path(map, from, from.direction_to((Vector2(crack.position) + Vector2(crack.size) / 2.0) * MapView.TILE), WardenBrain.WIDE)


func test_a_charge_goes_through_cracks_and_stops_at_whole_rock() -> void:
	var map := _hall()
	for wall: Dictionary in WardenRun.walls(HALL):
		for cell in WardenRun.cells_of(wall["plug"] + wall["room"]):
			assert_false(map.is_walkable(cell), "%s: rock at first, at %s" % [wall["id"], cell])
		var met := _run_at(map, wall)
		assert_eq(met["wall"].get("id", ""), wall["id"], "%s: a run at its cracks meets it" % wall["id"])
		assert_gt(float(met["far"]), 3.0 * MapView.TILE, "%s: with a run-up" % wall["id"])
	var plain := WardenRun.path(map, LAIR, Vector2(1.0, 1.0).normalized(), WardenBrain.WIDE)
	assert_eq(plain["wall"], {}, "whole rock has no way through")
	assert_true(map.is_walkable(Packs.cell_of(LAIR + Vector2(1.0, 1.0).normalized() * float(plain["far"]))), "and it stops short of it")


func test_the_way_out_holds_till_the_other_two_are_down() -> void:
	assert_true(WardenRun.gives(HALL, _wall("rest")) and WardenRun.gives(HALL, _wall("gallery")))
	assert_false(WardenRun.gives(HALL, _wall("out")), "the weight of the rock is on it yet")
	GameState.progression.story_seen.append(WardenRun.seen_id(_wall("rest")))
	assert_false(WardenRun.gives(HALL, _wall("out")), "and with one down")
	assert_true(_hall().is_walkable(Vector2i(18, 8)) and _hall().is_walkable(Vector2i(13, 9)), "what gave way stays so")
	assert_false(_hall().is_walkable(Vector2i(24, 28)))
	GameState.progression.story_seen.append(WardenRun.seen_id(_wall("gallery")))
	assert_true(WardenRun.gives(HALL, _wall("out")))


## An old save that beat it: every place open, and nothing left to run at.
## Back from the miners' rest room it set off right behind its own heap: every
## run at a hero to the east stopped on it after a step, and brought the roof down.
func test_the_next_wall_is_a_run_away_from_where_it_comes_back_to() -> void:
	for ids: Array in [["rest", "gallery"], ["gallery", "rest"]]:
		var back := Packs.middle(WardenRun.cell_of(_wall(ids[0])["mouth"]))
		GameState.progression.story_seen.append("wall_" + ids[0])
		assert_eq(_run_at(_hall(), _wall(ids[1]), back)["wall"].get("id", ""), ids[1], "%s down first" % ids[0])
		GameState.progression.story_seen.append("wall_" + ids[1])
		assert_eq(_run_at(_hall(), _wall("out"), back)["wall"].get("id", ""), "out", "%s down last" % ids[0])
		for id: String in ids:
			GameState.progression.story_seen.erase("wall_" + id)


func test_a_hall_it_has_left_stands_open() -> void:
	GameState.progression.hunted.append("seam_warden")
	assert_eq(WardenRun.standing(HALL), [])
	var map := _hall()
	for wall: Dictionary in WardenRun.walls(HALL):
		assert_true(map.is_walkable(WardenRun.cell_of(wall["into"])), wall["id"])


## The hole on the hill is no way for anyone, nor for the story's arrow, before
## the Warden has gone by it; then one walks through, both ways.
func test_the_way_over_the_hill_is_there_once_it_has_gone_by_it() -> void:
	var ways := func(map: MapData, to: String) -> Array: return map.portals.keys().filter(func(cell: Vector2i) -> bool: return map.portals[cell]["mapId"] == to)
	for map_id: String in [HALL, WardenOutside.MAP]:
		var other: String = WardenOutside.MAP if map_id == HALL else HALL
		GameState.progression.hunted.erase("seam_warden")
		var map := MapData.load_by_id(map_id)
		WardenRun.shut(map)
		assert_eq(ways.call(map, other), [], map_id + ": no way yet")
		GameState.progression.hunted.append("seam_warden")
		map = MapData.load_by_id(map_id)
		WardenRun.shut(map)
		var cells: Array = ways.call(map, other)
		assert_false(cells.is_empty(), map_id + ": a way now")
		var there := MapData.load_by_id(other)
		for cell: Vector2i in cells:
			assert_true(map.is_walkable(cell), "%s: %s is walked onto" % [map_id, cell])
			var to: Dictionary = map.portals[cell]
			assert_true(there.is_walkable(Vector2i(to["x"], to["y"])), "%s: and comes out on open ground" % map_id)
		if map_id == HALL:
			Depths.open_shortcut(map, GameState.progression.hunted)
			assert_has(cells, Depths.way_out_toward(map, "town", Vector2i(36, 12)), "the arrow goes out by its wall, the cage nearer or not")


## By day it sleeps in the sun on the hill, by night it is off.
func test_it_is_out_in_the_sun_and_gone_at_night() -> void:
	assert_true(WardenOutside.lies_out(DayNight.DAY_CYCLE_STEPS * 5.0 / 24.0), "at eleven")
	assert_false(WardenOutside.lies_out(DayNight.DAY_CYCLE_STEPS * 17.0 / 24.0), "at eleven at night")


func test_no_blow_counts_on_it() -> void:
	var world: Stubs.StubWorld = add_child_autofree(Stubs.StubWorld.new())
	var foe := Enemy.new()
	foe.world = world
	foe.fighter = Hunts.fighter("seam_warden")
	foe.position = Stubs.HERO + Vector2(-64, 0)
	world.add_child(foe)
	foe.set_physics_process(false)
	foe.brain.set_physics_process(false)
	foe.enter(EnemyState.CHASE)
	var whole := int(foe.fighter["hp"])
	var from := Stubs.HERO
	for blow: Callable in [
		func() -> void: foe.take_hit(9999, from, {"kind": "stun", "chance": 1.0, "turns": 3, "power": 0}, true, "hit_blade", true),
		func() -> void: foe.wounds.seared(9999, {"kind": "burn", "chance": 1.0, "turns": 3, "power": 9}, true),
		func() -> void: foe.wounds.pricked(99),
		func() -> void: foe.wounds.chip(9999, Color.WHITE),
		func() -> void: foe.wounds.freeze(3),
		func() -> void: foe.wounds.push(from, 9.0),
		func() -> void: foe.wounds.daze(3),
		func() -> void: foe.wounds.crash(),
	]:
		blow.call()
		assert_eq([int(foe.fighter["hp"]), foe.dying, foe.ailments.is_stunned(), foe.wounds.knock_left], [whole, false, false, 0.0], "it rings, and that is all")
	assert_gt((foe.brain as WardenBrain).rang, 0)
	foe.free()
