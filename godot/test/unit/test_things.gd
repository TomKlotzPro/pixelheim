extends GutTest
## Every kind of thing the maps hold has its row in Things, or is named below
## as something E leaves alone: a new kind fails here until that is decided.
## What has a row wears its cap, and answers for itself when faced, whatever
## stands beside it (the bounty board had swallowed the post box by it).
## The hamlet's own pieces are scenery: a feature answers for one of its own.

const BareWorld := preload("res://test/bare_world.gd")
const BareHero := preload("res://test/bare_hero.gd")

## What no row takes, as the maps name it.
const LEFT_ALONE: Array[String] = [
	# Walls and water.
	"wall", "roof", "door_shut", "sealed", "fence", "mountain", "rock", "water", "shore", "sea", "deep_sea",
	# What is only looked at.
	"camp", "bedroll", "beside", "fire", "log", "hut", "lamp", "shrine", "stall", "winch", "chasm", "ice_column", "pine",
	# The water E carries on a night of fires, before the rows (Interaction.water_beside).
	"well", "fountain",
	# A feature's own (Feature.prompt_at).
	"bell",
]


## The hero who has done it all is not left to the next file.
func after_each() -> void:
	GameState.new_game("Robin", "warrior")


## `map_id` with nobody on it, as a new hero finds it, or `full`: all built and
## settled, every quest done, on the Night of Bells, its lanterns still dark.
func _stand(map_id: String, full: bool) -> World:
	GameState.new_game("Robin", "warrior")
	var progression := GameState.progression
	var settlement := GameState.settlement
	progression.prologue = Prologue.DONE
	if full:
		progression.bells = Bells.LANTERNS
		for quest: Dictionary in Quests.all():
			progression.quests[quest["id"]] = {"progress": 1, "done": true}
		settlement.town_tier = Town.MAX_TIER
		settlement.projects.assign(Town.projects_through(Town.MAX_TIER))
		for recruit: Dictionary in Npcs.recruits():
			settlement.settlers.append(String(recruit["id"]))
		for place: String in Routes.places():
			settlement.projects.append_array([Routes.station(place).get("work", ""), Routes.lamp_of(place).get("work", "")].filter(func(work: String) -> bool: return work != ""))
			Routes.tally(GameState.post, place, "bram", Routes.station_at(place) if not Routes.station(place).is_empty() else Routes.signs_at(place))
		Routes.raise_signs(GameState.post)
	var world: World = BareWorld.new()
	world.player = BareHero.new()
	world.map = MapData.load_tiered(map_id, Town.done_projects(settlement), 3 if full else 1)
	world.view = MapView.new(world.map, null)
	world.view.plan(world.map.spawn)
	world.hud = Hud.new()
	world.hud.boss_bar = autofree(BossBar.new())
	world.hud.boss_bar.modulate.a = 0.0  # no fight on
	world.night = Night.new()
	world.night.world = world
	world.folk = NobodyAbout.new()
	world.interaction = Interaction.new()
	world.interaction.world = world
	return world


## All that stands on `world`'s map: [what kind the maps name it, a cell of it].
func _held(world: World) -> Array:
	var map: MapData = world.map
	var view: MapView = world.view
	var held := []
	for cell: Vector2i in map.grid:
		if not WorldTiles.is_walkable(map.grid[cell]):
			held.append([map.grid[cell], cell])
	for prop: Dictionary in view.outdoor_props["props"]:
		held.append([prop["kind"], prop["cell"]])
	for cell: Vector2i in view.camps:
		held.append([view.camps[cell]["kind"], cell])
	for piece: Dictionary in view.routes["pieces"]:
		held.append([piece["kind"], piece["cell"]])
	for chest: Dictionary in Interactables.chests_on(map.id):
		held.append([chest["look"], Vector2i(int(chest["x"]), int(chest["y"]))])
	for reading: Dictionary in Letters.readings():
		if reading["mapId"] == map.id:
			held.append(["reading", Letters.reading_rect(reading).position])
	for gate: Dictionary in view.gates:
		held.append(["gate", Gates.cells_of(gate)[0]])
	for house: Dictionary in view.homes:
		held.append(["door", house["door"]])
	for cells: Array in [["note", map.notes.keys()], ["patch", view.patches.keys()], ["way", map.portals.keys()], ["lantern", Bells.lanterns() if map.id == "town" else []]]:
		for cell: Vector2i in cells[1]:
			held.append([cells[0], cell])
	return held


func _map_ids() -> Dictionary:
	var ids := {}
	for file: String in DirAccess.get_files_at("res://assets/maps"):
		if file.ends_with(".json") and not file.contains("@") and not file.begins_with("demo") and file != "interactables.json":
			ids[file.get_basename()] = true
	for dungeon: String in Depths.dungeons():
		for level: Dictionary in Depths.floors(dungeon):
			ids[String(level["mapId"])] = true
	return ids


func test_every_kind_of_thing_on_the_maps_has_its_row() -> void:
	var kinds := {}
	var rows := {}
	for full: bool in [false, true]:
		for map_id: String in _map_ids():
			var world := _stand(map_id, full)
			var things := world.interaction.things
			for thing: Array in _held(world):
				var kind: String = thing[0]
				var cell: Vector2i = thing[1]
				var row := things.takes(cell) if kind not in LEFT_ALONE else &""
				kinds[kind] = kinds.get(kind, false) or row != &""
				if row == &"":
					continue
				rows[row] = true
				if things.meant(cell) != cell:
					fail_test("the %s at %s on %s answers for the %s E faces there" % [things.takes(things.meant(cell)), things.meant(cell), map_id, row])
				if not things.cap_over(row, cell).has_area():
					fail_test("the %s at %s on %s wears no cap" % [row, cell, map_id])
			world.free()
	assert_eq(kinds.keys().filter(func(kind: String) -> bool: return not kinds[kind] and kind not in LEFT_ALONE), [], "a row in Things.rows, or its name in LEFT_ALONE")
	assert_eq(LEFT_ALONE.filter(func(kind: String) -> bool: return not kinds.has(kind)), [], "still on the maps")
	assert_eq((autofree(Things.new()) as Things).rows.keys().filter(func(row: StringName) -> bool: return not rows.has(row)), [&"way_out"], "each row is met on some map, but the way out a boss's fall opens")


## The Hollow King's coffers were read where his things go back.
func test_a_hero_with_both_hands_full_takes_nothing() -> void:
	var world := _stand("vault_5", false)
	var things := world.interaction.things
	assert_eq(things.takes(Vector2i(49, 13)), &"note")
	world.player.carrying = autofree(Node2D.new())
	assert_eq(things.takes(Vector2i(49, 13)), &"")
	world.free()


## A chest pushed at from the foot of its row, a hair of the feet over its
## side: the corner the hero steps round anywhere else took them off it, and E
## missed. Once open it is walked by like any corner.
func test_a_hero_pushing_at_a_chest_does_not_slip_by_it() -> void:
	var world := _stand("icecave_lake", false)
	var hero: Player = add_child_autofree(world.player)
	hero.world = world
	var chest := Vector2i(30, 17)
	world.map.covered[chest] = true
	var low := MapView.center(chest + Vector2i.RIGHT) + Vector2(0, 6)
	hero.position = low
	hero.moves._round(Vector2.LEFT, 3.0)
	assert_eq(hero.position, low, "shut: they stay at it")
	GameState.world.opened_chests.append("icecave_frozen")
	hero.moves._round(Vector2.LEFT, 3.0)
	assert_eq(hero.position.x, low.x)
	assert_ne(hero.position.y, low.y, "open: round it")
	world.free()


## Nobody stands beside the hero: what E faces has E.
class NobodyAbout extends Folk:
	func beside() -> Dictionary:
		return {}


class HeldFoes extends Foes:
	var boss: Node = null

	func boss_hunting() -> Node:
		return boss


class HeardMessages extends Messages:
	var said: Array[String] = []

	func flash(text: String, _then := Callable()) -> void:
		said.append(text)


class Guardian extends Node:
	var fighter := {"name": "Grimshade"}


## Roll after roll of a guardian's fight ended on his stair.
func test_a_stair_is_barred_while_a_boss_hunts() -> void:
	var world := _stand("vault_2", false)
	world.foes = HeldFoes.new()
	world.messages = HeardMessages.new()
	world.departure = Departure.new()
	world.departure.world = world
	(world.foes as HeldFoes).boss = autofree(Guardian.new())
	var stair: Vector2i = world.map.portals.keys().filter(func(cell: Vector2i) -> bool: return Ways.goes_down(world.map, cell))[0]
	for i in 3:
		world.interaction.things.use(&"down", stair)
	assert_eq((world.messages as HeardMessages).said, ["Grimshade is after you: no leaving until the fight is over."] as Array[String], "said once")
	world.free()


## The first of the morning's loads stands against the bounty board: taken up from
## in front of it, E opened the board.
func test_a_load_by_the_board_answers_for_itself() -> void:
	var world := _stand("town", false)
	for at in Loads.spots():
		world.view.set_meta(LoadsLayer.META, {"there": {at: {"id": "madam", "what": "waits", "hurt": 0.0}}})
		for side: Vector2i in Npcs.SIDES:
			world.player_cell = at + side
			assert_eq(world.interaction.things.meant(at), at, "%s faced from %s" % [at, at + side])
