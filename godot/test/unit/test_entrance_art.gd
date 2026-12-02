extends GutTest
## Every dungeon's way in reads as an entrance in its setting (PIX-290, Tom:
## « Pas super beau les entrées de donjon, porte du Fernoir et le premier »):
## the shafts' mine mouth and the sea cave's arch set into an unbroken cliff
## rather than a little mound on a lone block, the Ashen Mountain's
## gatehouse from both its sides, the Kings' Vault's black iron door, and
## the frost round the ice cave's stair in Liane's floor. Never in the way in or on the road up to it.

## Each way in from the open air, by map and cell: its look.
const MOUTHS := {
	"blackiron": {Vector2i(26, 4): "mine"},
	"saltmere": {Vector2i(6, 23): "sea_cave"},
	"overworld": {Vector2i(48, 6): "mountain_gate"},
	"mountain_road": {Vector2i(17, 30): "mountain_gate", Vector2i(12, 2): "vault_door"},
}
## The ways in `map_id` draws as entrances, as a visit plans them: cell ->
## the plan.
func _planned(map_id: String) -> Dictionary:
	var data := MapData.load_by_id(map_id)
	var view := MapView.new(data, null)
	view.plan(data.spawn)
	var out := {}
	for entrance: Dictionary in view.entrances:
		for cell: Vector2i in entrance["hides"]:
			out[cell] = entrance
	return out


func _way_at(map: MapData, cell: Vector2i) -> Dictionary:
	for way: Dictionary in Ways.on(map):
		if way["at"] == cell:
			return way
	return {}


func test_every_dungeon_s_way_in_is_drawn_in_its_setting() -> void:
	for map_id: String in MOUTHS:
		var planned := _planned(map_id)
		for cell: Vector2i in MOUTHS[map_id]:
			assert_true(planned.has(cell), "%s: the way in at %s is drawn as an entrance" % [map_id, cell])
			if planned.has(cell):
				assert_eq(planned[cell]["look"], MOUTHS[map_id][cell], "%s at %s" % [map_id, cell])
				assert_false(planned[cell]["pieces"].is_empty(), "%s at %s: drawn with pieces" % [map_id, cell])


func test_nothing_it_places_stands_in_the_way_in_or_on_the_road_up_to_it() -> void:
	for map_id: String in MOUTHS:
		var map := MapData.load_by_id(map_id)
		for cell: Vector2i in MOUTHS[map_id]:
			var way := _way_at(map, cell)
			var plan := EntranceArt.plan(map, way, true)
			for block: Vector2i in plan["blocks"]:
				assert_ne(block, way["at"], "%s: nothing stands in the way in" % map_id)
				assert_ne(block, way["from"], "%s: nor on the road up to it" % map_id)
				assert_true(WorldTiles.is_walkable(map.tile_at(block)), "%s: a block is open ground the art stands on" % map_id)
			for piece: Dictionary in plan["pieces"]:
				if piece["cell"] == way["from"]:
					assert_true(piece["flat"], "%s: only what lies flat (the rails) is on the road up to it" % map_id)


func test_a_cave_mouth_sits_in_an_unbroken_cliff() -> void:
	# Tom's shot: the shafts' mouth a small black square on a lone mossy
	# block. The rock runs on either side of each mouth and over it.
	for map_id: String in ["blackiron", "saltmere"]:
		var map := MapData.load_by_id(map_id)
		for cell: Vector2i in MOUTHS[map_id]:
			for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i(-1, -1), Vector2i(1, -1)]:
				assert_eq(map.tile_at(cell + step), "mountain", "%s: rock at %s round the mouth at %s" % [map_id, cell + step, cell])
			assert_true(WorldTiles.is_walkable(map.tile_at(cell + Vector2i.DOWN)), "%s: the road comes up to it" % map_id)


func test_the_mine_has_its_timbers_rails_and_winch() -> void:
	var map := MapData.load_by_id("blackiron")
	var tiles: Array = EntranceArt.plan(map, _way_at(map, Vector2i(26, 4)), false)["pieces"].map(func(piece: Dictionary) -> int: return piece["tile"])
	assert_has(tiles, EntranceArt.MINE_TOP, "the rock and the timber lintel over the dark")
	assert_has(tiles, EntranceArt.MINE_MOUTH, "its posts and the cart at its foot")
	assert_has(tiles, EntranceArt.RAIL, "the rails running out down the road")
	assert_has(tiles, PunyDungeon.WHEEL, "the pithead's winch")


func test_a_barred_gate_shows_its_portcullis_down_and_the_vault_its_iron() -> void:
	var road := MapData.load_by_id("mountain_road")
	var gate := _way_at(road, Vector2i(17, 30))
	assert_has(_tiles(road, gate, true), EntranceArt.GATE_BARRED, "barred: the portcullis down")
	assert_has(_tiles(road, gate, false), EntranceArt.GATE_OPEN, "open: raised")
	assert_has(_tiles(road, gate, true), Rampart.TOWER[0], "a tower either side")
	assert_has(_sprites(road, gate, true), "torch", "a torch on each tower (PIX-312)")
	var vault := _way_at(road, Vector2i(12, 2))
	# PIX-312: a door of black iron in an arch under a carved crown, not a
	# pale grille tile; open, the dark and the hoard's glint in it.
	assert_has(_sprites(road, vault, true), "vault_door", "black iron while the Vault is shut")
	assert_has(_sprites(road, vault, true), "vault_lintel", "the old kings' crown over it")
	assert_does_not_have(_sprites(road, vault, true), "glint", "nothing glints behind a shut door")
	assert_has(_sprites(road, vault, false), "vault_door_open", "its leaves swung in once it opens")
	assert_has(_sprites(road, vault, false), "glint", "the hoard's gold glinting in it")
	assert_does_not_have(_tiles(road, vault, true), PunyDungeon.GRILLE, "no grille tile")
	assert_has(_tiles(road, vault, false), PunyDungeon.STATUE, "a stone king keeping it")


## The story's goal stands taller than the village's own gate (PIX-521: it
## was two cells, a tower and its roof): in the rock's face three cells,
## foot, shaft and roof, the gabled gate roof between the towers, all in
## the mountain's dark stone; from behind, on the mountain road, as low as
## it was and nothing of it on the road. The Vault's door is two cells
## tall, its crown over that.
func test_the_mountains_gate_stands_three_cells_tall_and_the_vaults_door_two() -> void:
	var reach := MapData.load_by_id("overworld")
	var at := Vector2i(48, 6)
	var plan := EntranceArt.plan(reach, _way_at(reach, at), true)
	var by_cell := {}
	for piece: Dictionary in plan["pieces"]:
		if piece["sheet"] == "props":
			by_cell[piece["cell"]] = piece["tile"]
			assert_eq(piece["tone"], "dark", "the mountain's dark stone at %s" % piece["cell"])
	for side in 2:
		var tower := at + (Vector2i.LEFT if side == 0 else Vector2i.RIGHT)
		assert_eq(by_cell.get(tower, -1), Rampart.TOWER[side], "a tower's foot")
		assert_eq(by_cell.get(tower + Vector2i.UP, -1), EntranceArt.SHAFT[side], "its shaft")
		assert_eq(by_cell.get(tower + Vector2i.UP * 2, -1), Rampart.ROOF[side], "its roof, three cells up")
	assert_eq(by_cell.get(at + Vector2i.UP * 2, -1), EntranceArt.GABLE[0], "the gate's gabled roof between them")
	assert_true(plan["blocks"].is_empty(), "all of it in the rock: nothing new blocked")
	assert_eq(plan["pieces"].filter(func(piece: Dictionary) -> bool: return piece["sprite"] == "torch").size(), 2, "and its two torches kept")
	var road := MapData.load_by_id("mountain_road")
	var behind := Vector2i(17, 30)
	var low := EntranceArt.plan(road, _way_at(road, behind), false)
	for piece: Dictionary in low["pieces"]:
		assert_ne(piece["cell"], behind + Vector2i.UP, "nothing stands on the road down to it")
		assert_gte((piece["cell"] as Vector2i).y, behind.y - 1, "two cells from behind")
	var vault := EntranceArt.plan(road, _way_at(road, Vector2i(12, 2)), true)
	assert_eq(HamletArt.size("vault_door").y, 2 * MapView.TILE, "the Vault's door two cells tall")
	assert_eq(HamletArt.size("vault_door_open"), HamletArt.size("vault_door"), "open as shut")
	for piece: Dictionary in vault["pieces"]:
		if piece["sprite"] == "vault_lintel":
			assert_eq(piece["cell"], Vector2i(12, 0), "its crown over the two")


func _tiles(map: MapData, way: Dictionary, barred: bool) -> Array:
	return EntranceArt.plan(map, way, barred)["pieces"].map(func(piece: Dictionary) -> int: return piece["tile"])


func _sprites(map: MapData, way: Dictionary, barred: bool) -> Array:
	return EntranceArt.plan(map, way, barred)["pieces"].map(func(piece: Dictionary) -> String: return piece["sprite"])


func test_only_dungeon_mouths_and_gates_in_the_rock_are_dressed() -> void:
	var town := MapData.load_by_id("town")
	for way: Dictionary in Ways.on(town):
		assert_eq(EntranceArt.look_of(way), "", "the village's ways are its own: %s" % way["at"])
	var keep := MapData.load_by_id("keep")
	for way: Dictionary in Ways.on(keep):
		assert_eq(EntranceArt.look_of(way), "", "a room's door and stair are its own")


func test_the_ice_cave_s_stair_breathes_frost_and_the_keep_s_does_not() -> void:
	assert_eq(EntranceArt.frosted_stairs(MapData.load_by_id("observatory")), [Vector2i(13, 5)] as Array[Vector2i], "Liane's stair down to the ice cave")
	assert_true(EntranceArt.frosted_stairs(MapData.load_by_id("keep")).is_empty(), "the keep's down to the cellars is dry stone")
	assert_true(EntranceArt.frosted_stairs(MapData.load_by_id("town")).is_empty())


## Brightness as the frost shader reads it.
static func _luma(color: Color) -> float:
	return color.r * 0.299 + color.g * 0.587 + color.b * 0.114


func test_the_frost_stays_cold_under_the_room_s_warm_light() -> void:
	# PIX-317: under Liane's lamplit room the frost read pink. Lit as the
	# shader lights it (EntranceArt.on_frost), every one of its tones keeps
	# more blue than red, by day in the sun through her window and at night
	# by a candle, at their strongest.
	var lights := {
		"by day in the sun through the window": [Lights.INDOOR_DAY, Lights.SUN, Lights.SUN_ENERGY],
		"at night by a candle": [Lights.INDOOR_NIGHT, Lights.CANDLE, Lights.CANDLE_ENERGY],
	}
	for tone: String in EntranceArt.FROST_TONES:
		var color: Color = EntranceArt.FROST_TONES[tone]
		for when: String in lights:
			var room: Color = lights[when][0]
			var light := EntranceArt.on_frost(lights[when][1])
			var energy: float = lights[when][2]
			var lit := Color(color.r * (room.r + light.r * energy), color.g * (room.g + light.g * energy), color.b * (room.b + light.b * energy))
			assert_gt(lit.b, lit.r, "the frost's %s %s reads cold, not pink: %s" % [tone, when, lit])


func test_a_warm_light_comes_back_white_on_the_frost_and_a_cold_one_stays() -> void:
	for warm: Color in [Lights.CANDLE, Lights.SUN, Lights.LAMP, Lights.FIRE]:
		var on := EntranceArt.on_frost(warm)
		assert_almost_eq(on.r, on.b, 0.001, "%s comes back white" % warm)
		assert_almost_eq(on.g, on.b, 0.001, "%s comes back white" % warm)
		assert_almost_eq(_luma(on), _luma(warm), 0.001, "%s as bright as it was" % warm)
	assert_eq(EntranceArt.on_frost(Lights.ICE), Lights.ICE, "the stair's own cold light stays blue on it")


func test_the_frost_s_rim_never_follows_the_carpet_s_square() -> void:
	# The red carpet round the stair (PunyInterior.STAIRWELL_RING) showed the
	# old frost's edge as a square: its rim now wanders in from the carpet's
	# sides and out past its corners.
	var ring := 0
	for step: Vector2i in PunyInterior.STAIRWELL_RING:
		ring = maxi(ring, maxi(absi(step.x), absi(step.y)))
	var side := (ring + 0.5) * MapView.TILE
	var reach := EntranceArt.FROST_REACH * MapView.TILE
	assert_lte(EntranceArt.FROST_RIM.x * reach, side, "in from the carpet's sides")
	assert_gte(EntranceArt.FROST_RIM.y * reach, side * sqrt(2.0), "out past its corners")


func test_the_stair_reads_as_a_way_down_through_its_frost() -> void:
	# Its dark goes deep, well under the rime round it, and its cold light
	# reaches as far as the frost.
	var tones := EntranceArt.FROST_TONES
	assert_lt(_luma(tones["depths"]) * 4.0, _luma(tones["rime_deep"]), "the dark down the stair under the rime's deepest blue")
	assert_lt(_luma(tones["steps"]), _luma(tones["rime"]), "its steps under the rime round them")
	assert_gte(EntranceArt.FROST_GLOW, EntranceArt.FROST_RIM.y * EntranceArt.FROST_REACH * MapView.TILE, "the cold light reaches the frost's rim")


## PIX-590: a dead tree on the rock before each tower of the mountain's
## gatehouse stood across its torch, another by its side across its corner.
## The cells before the towers and beside them grow nothing, drawn.
func test_nothing_grows_before_the_mountains_gatehouse() -> void:
	var reach := MapData.load_by_id("overworld")
	var at := Vector2i(48, 6)
	var clear: Array = EntranceArt.plan(reach, _way_at(reach, at), true)["clear"]
	for cell: Vector2i in [Vector2i(47, 7), Vector2i(49, 7), Vector2i(46, 6), Vector2i(50, 6)]:
		assert_has(clear, cell)
	var root := Node2D.new()
	add_child_autofree(root)
	var standing := Node2D.new()
	root.add_child(standing)
	var view := MapView.new(reach, standing)
	view.plan(reach.spawn)
	view.build(root)
	assert_gt(view.snags.size(), 50, "dead trees on the burnt rock still")
	for cell: Vector2i in clear:
		assert_false(view.snags.has(cell) or view.field.has(cell), "the gatehouse's front clear at %s" % cell)
