extends GutTest
## The tents (TentArt): each drawn whole and by night within its outline,
## one to each folk that camps and to each friend who sleeps in one, seen
## through round a hero behind them, and lit from the evening until dawn, a
## wild camp's only while its pack is up.

## Who sleeps at each of the world's 38 camps.
const CAMPS := {
	"goblin": ["forest_2"],
	"goblin_mine": ["mines_1", "mines_2", "mines_3"],
	"orc": ["ash_1", "ash_2", "ash_3"],
	"troll": ["deep_1", "deep_2", "deep_3"],
	"grave": ["marsh_1", "marsh_2", "mire_1", "mire_2", "mire_3", "mire_4"],
	"pirate": ["coast_2", "coast_4", "coast_captain"],
	"bandit": ["greyhold_1", "greyhold_2", "greyhold_3", "greyhold_4", "greyhold_5"],
	"yeti": ["frost_3", "frost_4"],
	"traveller": ["ash_4", "forest_1", "forest_3", "marsh_3", "deep_4", "coast_1", "coast_3", "road_1", "road_3"],
	"traveller_snow": ["frost_1", "frost_2"],
}
const FRIENDS := ["sela", "mabel", "iva", "fair_teal", "fair_red", "crown", "crown_letter", "crown_blue", "crown_green", "crown_plum"]
const TILE := MapView.TILE

var _steps: float
var _slain: Array[String]


func before_each() -> void:
	_steps = GameState.world.steps
	_slain = GameState.world.slain.duplicate()


func after_each() -> void:
	GameState.world.steps = _steps
	GameState.world.slain = _slain


func test_each_tent_is_drawn_whole_on_its_two_cells() -> void:
	var names := CAMPS.keys() + FRIENDS
	for name: String in names:
		assert_false(TentArt.about(name).is_empty(), "%s in tents.json" % name)
	assert_eq(TentArt.names().size(), names.size(), "and no tent nobody sleeps in")
	for name: String in TentArt.names():
		var day := WorldArt.texture(TentArt.FAMILY, name).get_image()
		var lit := WorldArt.texture(TentArt.FAMILY, name, 0, true).get_image()
		var whole := Rect2i(Vector2i.ZERO, day.get_size())
		assert_eq(lit.get_size(), whole.size, name)
		var inked := day.get_used_rect()
		assert_eq(inked, whole.grow(-1), "%s: cut on no side" % name)
		# Its two cells, in its picture.
		var cells := Rect2i(Vector2i(-TentArt.corner(name)), Vector2i(2 * TILE, TILE))
		assert_eq(inked.end.y, cells.end.y, "%s stands on its ground line" % name)
		assert_true(cells.grow_individual(TILE, 4 * TILE, TILE, 0).encloses(inked), "%s: no more than a cell past its own" % name)
		var astray := 0
		var shining := 0
		for y in whole.size.y:
			for x in whole.size.x:
				if lit.get_pixel(x, y).a > 0.0:
					shining += 1
					astray += int(day.get_pixel(x, y).a == 0.0)
		assert_eq(astray, 0, "%s: it shines within its outline" % name)
		assert_gt(shining, 0, "%s: somebody is home" % name)
		var facts := TentArt.about(name)
		assert_between((facts["flaps"] as Array).size(), 1, 2, "%s: something of it moves in the wind" % name)
		for flap: Array in facts["flaps"]:
			assert_true(whole.encloses(Rect2i(flap[0], flap[1], flap[2], flap[3])), "%s: its flap on its picture" % name)
		var door := Rect2i(facts["door"][0], facts["door"][1], facts["door"][2], facts["door"][3])
		assert_true(inked.encloses(door) and door.end.y > cells.position.y, "%s: its door in it, at its foot" % name)
		assert_between(door.get_center().x, cells.position.x, cells.end.x - 1, "%s: its door on its cells" % name)
		assert_true(door.size.x >= 14 and door.size.y >= 22, "%s: a door a body stoops through" % name)
		assert_true(door.has_point(Vector2i(facts["lamp"][0], facts["lamp"][1])), "%s: its lamp seen through it" % name)
		assert_between(int(facts["wide"]), 2 * TILE, inked.size.x, "%s: its shadow no wider than it is" % name)
		assert_eq(int(facts["tall"]), inked.size.y, "%s: as tall as it is drawn" % name)


## Most camps' stashes stand at their tent's shoulder, on the row behind it
## (CampsLayer.STASH_AT): more of the chest shows than is behind the cloth.
func test_a_chest_at_a_tents_shoulder_shows() -> void:
	var maps := {}
	for spawn: Dictionary in Bestiary._data()["spawns"]:
		maps[spawn["mapId"]] = true
	var seen := 0
	for id: String in maps:
		var camps := CampsLayer.plan_camps(MapData.load_by_id(id))
		for cell: Vector2i in camps:
			var step: Vector2i = camps[cell].get("stash", cell) - cell
			if step.y != -1:
				continue
			seen += 1
			var tent: String = camps[cell]["art"]
			var chest := Rect2i(step * TILE + Vector2i(1, TILE - 12), Vector2i(14, 12))
			assert_lt(_covered(tent, chest), chest.get_area() / 2, "%s %s: the chest by its %s tent" % [id, cell, tent])
	assert_gt(seen, 25, "chests at their tents' shoulders")


## Nobody to reach is behind Sela's while the inn is rubble: she stands at one
## side of it, Hilda three steps behind her, and a fall wakes at the other.
func test_selas_tent_hides_nobody() -> void:
	var tent := Town.ashes_tent([])
	var wake := Town.ashes_wake()
	var near := {"the hero waking": Vector2i(int(wake["x"]), int(wake["y"]))}
	for npc: Dictionary in Npcs.townsfolk():
		if npc.has("stall"):
			near[npc["name"]] = Vector2i(int(npc["stall"]["x"]), int(npc["stall"]["y"]))
	assert_gt(near.size(), 2)
	for who: String in near:
		var body := Rect2i((near[who] - tent) * TILE + Vector2i(1, TILE - 24), Vector2i(14, 24))
		assert_lt(_covered("sela", body), body.get_area() / 8, "%s, seen past Sela's tent" % who)


func test_who_sleeps_there_decides_the_tent() -> void:
	var camped := {}
	for spawn: Dictionary in Bestiary._data()["spawns"]:
		var map := MapData.load_by_id(spawn["mapId"])
		if map.style != "cave" and not Packs.of_the_night(spawn) and not spawn.has("nest"):
			var tent := TentArt.of(Bestiary.species_of(spawn, map.region_at(Vector2i(spawn["x"], spawn["y"]))), map.id)
			camped.get_or_add(tent, []).append(spawn["id"])
	for tent: String in CAMPS:
		var told: Array = CAMPS[tent].duplicate()
		var found: Array = camped.get(tent, [])
		told.sort()
		found.sort()
		assert_eq(found, told, "who sleeps in %s" % tent)
	assert_eq(camped.size(), CAMPS.size(), "and nobody in another's")


func test_a_tent_lights_with_the_evening_and_goes_out_with_its_pack() -> void:
	var view := _view(MapData.load_by_id("deepwood"))
	var lit := view.hut_glows.filter(func(glow: Node2D) -> bool: return glow.has_meta("spawn"))
	var whose := {}
	for glow: Node2D in lit:
		whose[glow.get_meta("spawn")] = true
	assert_eq(whose.keys(), ["deep_1", "deep_2", "deep_3", "deep_4"], "each camp shines")
	GameState.world.slain.clear()
	GameState.world.steps = 0.25 * DayNight.DAY_CYCLE_STEPS
	view.set_night(false)
	assert_false(lit.any(_shown), "none by day")
	view.set_night(true)
	assert_true(lit.all(_shown), "all by night")
	GameState.world.slain.append("deep_2")
	view.set_night(true)
	assert_true(lit.all(func(glow: Node2D) -> bool: return glow.visible == (glow.get_meta("spawn") != "deep_2")), "the second's is dark, its pack down, and no other")
	GameState.world.slain.clear()
	view.set_night(true)
	assert_true(lit.all(_shown), "and lit again with its pack back")
	# No light of its own: a map's budget is as it was (PIX-221).
	for glow: Node2D in lit:
		assert_eq(glow.find_children("*", "PointLight2D", true, false).size() + int(glow.has_meta("light")), 0)


## Whoever a tent is drawn over is seen in it: its cloth's origin, where the
## seeing through begins, is the line it is sorted on. From the top of its
## cells, a hero beside the smugglers' was lost under its chest.
func test_a_tent_shows_whoever_it_is_drawn_over() -> void:
	var view := _view(MapData.load_by_id("saltmere"))
	var seen := 0
	for cell: Vector2i in view.camps:
		if view.camps[cell]["kind"] != "camp":
			continue
		var stands := Vector2(cell * MapView.TILE) + Vector2(0, CampsLayer.TENT_BLOCK.end.y)
		for sprite: Node in view.stand.find_children("*", "Sprite2D", true, false):
			var cloth := sprite as Sprite2D
			if cloth.global_position == stands and (cloth.material as ShaderMaterial).get_shader_parameter("see"):
				seen += 1
				assert_eq((cloth.get_parent() as Node2D).position, stands, "%s where it is sorted" % cell)
	assert_eq(seen, 10, "five tents and what shines of them")


## Iva's on the Night of Bells, at every age: both its cells open with nothing
## standing right before it, she and her patients clear of it.
func test_ivas_tent_leaves_her_room(tier: int = use_parameters(range(1, Town.MAX_TIER + 1))) -> void:
	GameState.settlement.town_tier = tier
	GameState.settlement.projects.assign(Town.projects_through(tier))
	var view := _view(MapData.load_tiered("town", Town.projects_through(tier), 1))
	var heal := Bells.job("heal", ["settler_iva"], 2)
	var cell := Bells.cell(heal["tent"])
	var iva := Bells.cell(heal["at"])
	for own: Vector2i in [cell, cell + Vector2i.RIGHT]:
		assert_true(view.data.is_walkable(own) and not view.data.covered.has(own), "%s open for it" % own)
		assert_false(view.data.covered.has(own + Vector2i.DOWN), "%s hidden by nothing" % own)
	CampsLayer.pitch_tent(view, cell)
	for own: Vector2i in [cell, cell + Vector2i.RIGHT]:
		assert_true(view.data.covered.has(own), "%s blocked" % own)
		for job: Dictionary in Bells.all_jobs():
			assert_ne(Bells.cell(job["at"]), own, "%s not in it" % job["who"])
	var round := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].filter(func(step: Vector2i) -> bool: return view.data.is_walkable(iva + step) and not view.data.covered.has(iva + step))
	assert_eq(round.size(), 4, "a hero reaches her from every side")


## How many pixels of `box` (from the top left of its west cell) `tent` is
## drawn over.
func _covered(tent: String, box: Rect2i) -> int:
	var drawn := WorldArt.texture(TentArt.FAMILY, tent).get_image()
	var whole := Rect2i(Vector2i.ZERO, drawn.get_size())
	var out := 0
	for y in range(box.position.y, box.end.y):
		for x in range(box.position.x, box.end.x):
			var at := Vector2i(x, y) - Vector2i(TentArt.corner(tent))
			out += int(whole.has_point(at) and drawn.get_pixelv(at).a > 0.0)
	return out


func _shown(glow: Node2D) -> bool:
	return glow.visible


func _view(map: MapData) -> MapView:
	var root: Node2D = add_child_autofree(Node2D.new())
	var actors := Node2D.new()
	root.add_child(actors)
	var view := MapView.new(map, actors)
	view.plan(map.spawn)
	view.build(root)
	return view


func test_something_cooks_at_the_camps_of_the_living() -> void:
	for meal: String in CampsLayer.COOKS.values():
		assert_true(WorldArt.has(TentArt.FAMILY, meal), meal)
	var cooked := {}
	for map_id: String in ["overworld", "saltmere", "greyhold", "mirefen"]:
		var camps := CampsLayer.plan_camps(MapData.load_by_id(map_id))
		for tent: Vector2i in camps:
			if camps[tent].has("fire"):
				var meal: String = camps[camps[tent]["fire"]].get("cooks", "")
				assert_eq(meal, CampsLayer.COOKS.get(camps[tent]["art"], ""), "%s, %s" % [map_id, tent])
				cooked[meal] = true
	assert_eq(cooked.size(), 5, "the four of them, and the dead's bare fires")
