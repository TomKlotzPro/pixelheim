extends GutTest
## Each dungeon looks like its place (PIX-310, the audit: « five dungeons,
## one brick look »): the sea cave wet rock round pools of the sea, the
## Blackiron shafts timbered with a rail line through them and carts on it,
## the Greyhold cellars a crypt with its niches and cobwebs, the ice cave
## frosted, the Kings' Vault a treasury with its rugs and banners; and the
## planned floors no longer all open in the same room. None of it changes a
## map: what lies flat lies on open floor off the ways, what hangs hangs on
## a wall's face, never a torch, and what stands stands where it already
## blocked. All of it is painted from the look's own sheet (DungeonArt): not a
## hole in it, and nothing asked for that isn't drawn.

const PLANNED := ["seacave_galleries", "shafts_gallery", "cellars_crypt", "vault_1", "vault_2", "vault_3", "vault_4", "vault_5"]


## Every floor of every dungeon, laid as a visit lays it.
func _floors() -> Array[MapData]:
	var out: Array[MapData] = []
	for dungeon_id: String in Depths.dungeons():
		for entry: Dictionary in Depths.floors(dungeon_id):
			out.append(MapData.load_by_id(entry["mapId"]))
	return out


## Everything a dungeon's floors are dressed in, counted.
func _counts(dungeon_id: String) -> Dictionary:
	var out := {}
	for entry: Dictionary in Depths.floors(dungeon_id):
		var counts: Dictionary = DungeonLook.plan(MapData.load_by_id(entry["mapId"]))["counts"]
		for kind: String in counts:
			out[kind] = int(out.get(kind, 0)) + int(counts[kind])
	return out


func test_each_dungeon_has_a_look_of_its_own() -> void:
	var looks := {}
	for dungeon_id: String in Depths.dungeons():
		var look := String(DungeonLook.LOOKS.get(dungeon_id, ""))
		assert_ne(look, "", "%s has a look" % dungeon_id)
		assert_false(looks.has(look), "%s's look is its own" % dungeon_id)
		looks[look] = true
		assert_true(ResourceLoader.exists(WorldArt.SHEET % DungeonArt.family(look)), "%s is drawn on a sheet of its own" % look)
		assert_true(DungeonLayer.STAIR_HUE.has(look), "its stairs shine in a hue of their own: %s" % look)
		for entry: Dictionary in Depths.floors(dungeon_id):
			if not entry.has("reign"):
				assert_eq(DungeonLook.of(entry["mapId"]), look, "%s is dressed as its dungeon" % entry["mapId"])
				continue
			var reign := DungeonLook.of(entry["mapId"])
			assert_eq(reign, entry["reign"], "%s is dressed as its king's" % entry["mapId"])
			assert_false(looks.has(reign) and reign != look, "no two floors are one king's: %s" % reign)
			looks[reign] = true
			assert_true(ResourceLoader.exists(WorldArt.SHEET % DungeonArt.family(reign)), "%s is drawn on a sheet of its own" % reign)
			assert_true(DungeonLayer.STAIR_HUE.has(reign), "its stairs shine in a hue of their own: %s" % reign)
	for map_id: String in ["town", "overworld", "saltmere", "town_inn", "mountain_road"]:
		assert_eq(DungeonLook.of(map_id), "", "%s is no dungeon" % map_id)


## A heap is as wide as two cells: two side by side cut one another (Tom's lanterns),
## so they are one, over both.
func test_no_heap_is_cut_by_the_next() -> void:
	var heaps := 0
	for map in _floors():
		var plan := DungeonLook.plan(map)
		var stands: Dictionary = plan["stands"]
		for cell: Vector2i in stands:
			if stands[cell] == "" or not DungeonLook.is_heap(plan["look"], stands[cell]):
				continue
			heaps += 1
			var next: String = stands.get(cell + Vector2i.RIGHT, "")
			assert_false(next != "" and DungeonLook.is_heap(plan["look"], next), "%s: one heap at %s, not two" % [map.id, cell])
	assert_gt(heaps, 20, "the Vault's kings still have their hoards")


func test_each_look_draws_what_its_place_has() -> void:
	var sea := _counts("seacave")
	assert_gt(int(sea.get("water", 0)), 20, "the sea cave has pools of the sea")
	assert_gt(int(sea.get("weed", 0)), 20, "and weed at its walls' feet")
	var mine := _counts("shafts")
	assert_gt(int(mine.get("rail", 0)), 100, "the shafts have a rail line through every floor")
	assert_gt(int(mine.get("props", 0)), 10, "and timber props along their walls")
	assert_gt(int(mine.get("ore", 0)), 0, "and ore heaped")
	var crypt := _counts("cellars")
	assert_gt(int(crypt.get("niches", 0)), 10, "the cellars have niches in their walls")
	assert_gt(int(crypt.get("webs", 0)), 5, "and cobwebs in their corners")
	assert_gt(int(crypt.get("bones", 0)), 5, "and bones by their walls")
	var vault := _counts("vault")
	assert_gt(int(vault.get("rugs", 0)), 0, "the Vault has a rug in its rooms, where its king had any")
	for entry: Dictionary in Depths.floors("vault"):
		var counts: Dictionary = DungeonLook.plan(MapData.load_by_id(entry["mapId"]))["counts"]
		assert_gt(int(counts.get("hung", 0)), 0, "and what each king had hung on his walls: %s" % entry["mapId"])
	assert_gt(int(vault.get("urns", 0)), 0, "and urns where a king had those (PIX-582)")
	assert_gt(int(vault.get("armour", 0)), 3, "and their suits of armour")
	assert_gt(int(mine.get("carts", 0)), 1, "and ore carts, on the floor where none runs")


func test_every_floor_has_its_rail_line_unbroken_from_the_way_in_to_the_way_on() -> void:
	for entry: Dictionary in Depths.floors("shafts"):
		var map := MapData.load_by_id(entry["mapId"])
		var plan := DungeonLook.plan(map)
		var line := DungeonLook.rail_line(map, DungeonLook._kept_clear(map))
		assert_gt(line.size(), 20, "%s has a line" % map.id)
		assert_eq(line[0], map.spawn, "%s's line starts where a hero comes in" % map.id)
		assert_eq(line[-1], DungeonLook._way_on(map), "%s's line runs to the way on" % map.id)
		for i in line.size():
			if i > 0:
				assert_eq((line[i] - line[i - 1]).length_squared(), 1, "%s: the line runs cell to cell at %s" % [map.id, line[i]])
			var ways := 0
			for other: int in [i - 1, i + 1]:
				if other >= 0 and other < line.size():
					ways |= DungeonLook.way_bit(line[other] - line[i])
			var laid := String(plan["flats"][line[i]])
			assert_eq(laid.get_slice("_", 1).to_int(), ways, "%s: the rail at %s joins its neighbours" % [map.id, line[i]])
			assert_eq(laid.get_slice("_", 0), "sleepers" if MineCarts.on(map) else "rail", "%s: and has its iron or has lost it, %s" % [map.id, line[i]])


## Where a cart can be sent (MineCarts), nothing else looks as if it could:
## the line keeps its sleepers alone, and no barrel is drawn as a cart.
func test_every_rail_and_cart_seen_beside_a_real_one_runs() -> void:
	for map_id: String in ["shafts", "shafts_blackseam"]:
		var map := MapData.load_by_id(map_id)
		var plan := DungeonLook.plan(map)
		var theirs := {}
		for rail: Array[Vector2i] in MineCarts.rails_of(map):
			for cell in rail:
				theirs[cell] = true
		for cell: Vector2i in plan["flats"]:
			if String(plan["flats"][cell]).begins_with("rail_"):
				assert_true(theirs.has(cell), "%s: iron at %s where no cart runs" % [map_id, cell])
		assert_eq(int(plan["counts"].get("carts", 0)), 0, map_id)


func test_dressing_a_floor_leaves_its_map_as_it_was() -> void:
	for map: MapData in _floors():
		var grid := map.grid.duplicate()
		var portals := map.portals.duplicate(true)
		var covered := map.covered.duplicate()
		DungeonLook.plan(map)
		assert_eq(map.grid, grid, "%s's cells" % map.id)
		assert_eq(map.portals, portals, "%s's ways" % map.id)
		assert_eq(map.covered, covered, "%s's blockers" % map.id)


## PIX-571: the pool by the sea cave's way in ran up through the doorway into
## the passage, a torch at its rim. A pool keeps to a room, a cell clear of
## any passage and of every torch, and each of its cells lies in a square of
## four (what the cut left thinner was a sliver or a point).
func test_the_seas_pools_keep_to_the_rooms_and_off_the_torches() -> void:
	for map: MapData in _floors():
		if DungeonLook.of(map.id) != "sea":
			continue
		var water: Dictionary = DungeonLook.plan(map)["water"]
		for cell: Vector2i in water:
			assert_true(DungeonLook.pools(map, cell), "%s: a pool at %s" % [map.id, cell])
			assert_true(DungeonLook._squared(water, cell), "%s: no sliver at %s" % [map.id, cell])
			assert_gte(float(water[cell]), DungeonLook.SHALLOWEST, "%s: water inside its shallows at %s" % [map.id, cell])
	var first := MapData.load_by_id("seacave")
	for cell: Vector2i in [Vector2i(7, 20), Vector2i(8, 21), Vector2i(8, 22), Vector2i(9, 22)]:
		assert_false(DungeonLook.pools(first, cell), "the passage, its mouth and the torch's foot at %s" % cell)
	assert_true(DungeonLook.pools(first, Vector2i(6, 24)), "the room's own floor")


## PIX-593: the Kings' Vault's rugs lie as rugs, smaller than their rooms
## (they ran a cell off the walls, a carpet fitted wall to wall): two cells
## of floor round each, and never a rug against a wall.
func test_the_vaults_rugs_leave_a_margin_of_floor() -> void:
	var rugs := 0
	for map: MapData in _floors():
		if Depths.floor_of(map.id)["dungeon"] != "vault":
			continue
		var flats: Dictionary = DungeonLook.plan(map)["flats"]
		for cell: Vector2i in flats:
			if not String(flats[cell]).begins_with("carpet_"):
				continue
			rugs += 1
			assert_true(DungeonLook.rooms(map).any(func(room: Rect2i) -> bool: return room.grow(-2).has_point(cell)), "%s: the rug at %s two cells inside its room" % [map.id, cell])
			for y in range(-1, 2):
				for x in range(-1, 2):
					assert_false(DungeonLook.solid(map.grid, cell + Vector2i(x, y)), "%s: the rug at %s off the wall" % [map.id, cell])
	assert_gt(rugs, 50, "the Vault's rugs were looked at")


func test_what_lies_flat_lies_on_open_floor_off_the_ways() -> void:
	for map: MapData in _floors():
		var chests := Interactables.chests_on(map.id).map(func(chest: Dictionary) -> Vector2i: return Vector2i(int(chest["x"]), int(chest["y"])))
		var plan := DungeonLook.plan(map)
		# The carts' own rails lie on the map's track.
		var tracks := {}
		for rail: Array[Vector2i] in MineCarts.rails_of(map):
			for cell in rail:
				tracks[cell] = true
		for kind: String in ["flats", "water", "worn"]:
			for cell: Vector2i in plan[kind]:
				if tracks.has(cell):
					continue
				assert_false(DungeonLook.solid(map.grid, cell), "%s: %s at %s on the floor, not a wall" % [map.id, kind, cell])
				assert_false(map.portals.has(cell) or map.grid[cell] in DungeonLook.WAYS_OUT, "%s: nothing on the way at %s" % [map.id, cell])
				# A rug lies under what stands on it (a chest, the hoard,
				# a hero coming in); the rails run from the stair's foot.
				var piece := String(plan[kind][cell]) if kind == "flats" else ""
				if piece.begins_with("carpet_"):
					continue
				assert_eq(map.grid[cell], "floor", "%s: %s at %s on open floor" % [map.id, kind, cell])
				assert_true(map.is_walkable(cell), "%s: %s at %s walked over" % [map.id, kind, cell])
				assert_false(map.pieces.has(cell) or map.notes.has(cell), "%s: nor under the set piece at %s" % [map.id, cell])
				assert_false(cell in chests, "%s: nor under a chest at %s" % [map.id, cell])
				if kind != "worn" and not piece.begins_with("rail_") and not piece.begins_with("sleepers_"):
					assert_ne(cell, map.spawn, "%s: nor where a hero comes in" % map.id)


## What is wider than its cell (a net, what the ice kept) hangs on faces all
## the way; only the mine's beams run on over the torches, holding the roof.
func test_what_hangs_hangs_on_a_walls_face_never_a_torch() -> void:
	for map: MapData in _floors():
		var plan := DungeonLook.plan(map)
		for cell: Vector2i in plan["faces"]:
			for piece: String in plan["faces"][cell]:
				for i in roundi(WorldArt.size(DungeonArt.family(plan["look"]), piece).x / 16.0):
					var on := cell + Vector2i(i, 0)
					assert_true(DungeonLook.on_face(map.grid, on), "%s: %s on the wall's face at %s" % [map.id, piece, on])
					assert_true(map.grid[on] == "wall" or piece == "beam", "%s: %s hung on a wall at %s, not a torch" % [map.id, piece, on])


## All that blocks is seen, and what stands blocked already: a barrel, a pot, a
## stone, a grille and a wall one cell deep (a pillar) by its look (STANDS), a
## set piece by its floor; a boss's centrepiece is test_boss_acts', the shafts'
## chasm test_deep_halls'.
func test_what_stands_stands_where_it_blocked_and_all_that_blocks_is_seen() -> void:
	for map: MapData in _floors():
		var stands: Dictionary = DungeonLook.plan(map)["stands"]
		for cell: Vector2i in stands:
			assert_false(map.is_walkable(cell), "%s: %s at %s blocked already" % [map.id, stands[cell], cell])
			assert_false(map.pieces.has(cell), "%s: one thing at %s" % [map.id, cell])
		for cell: Vector2i in map.grid:
			var tile := String(map.grid[cell])
			if map.is_walkable(cell) or DungeonLook.solid(map.grid, cell) and not DungeonLook.is_pillar(map.grid, cell):
				continue
			if tile == "wreck" and Hunts.living_on(map.id, [], []).size() > 0 or tile in DungeonLook.SEA_WAYS or tile in [WatchBells.BELL, "chasm"]:
				continue
			assert_true(stands.has(cell) or map.pieces.has(cell) or map.portals.has(cell), "%s: %s seen at %s" % [map.id, tile, cell])


## A pool that shines takes two cells that block, and the galleries have some.
## It reads as a healing spring: facing it, the hero is told it is none.
func test_the_sea_cave_has_pools_that_shine() -> void:
	var map := MapData.load_by_id("seacave_galleries")
	var stands: Dictionary = DungeonLook.plan(map)["stands"]
	var pools := stands.keys().filter(func(cell: Vector2i) -> bool: return stands[cell] == "phosphor")
	assert_gt(pools.size(), 0)
	for cell: Vector2i in pools:
		assert_eq(stands.get(cell + Vector2i.RIGHT), "", "nothing else on its second cell, %s" % cell)
		assert_true(map.notes.has(cell) and map.notes.has(cell + Vector2i.RIGHT), "its words, at %s" % cell)


## Everything a floor asks for is on its look's sheet, or among what they share.
func test_every_piece_a_floor_asks_for_is_drawn() -> void:
	for map: MapData in _floors():
		var plan := DungeonLook.plan(map)
		var asked := {}
		for cell: Vector2i in plan["faces"]:
			for piece: String in plan["faces"][cell]:
				asked[piece] = true
		for piece: String in plan["flats"].values() + plan["stands"].values() + map.pieces.values():
			asked[piece] = true
		asked.erase("")
		for piece: String in asked:
			var found := DungeonArt.find(plan["look"], piece)
			assert_true(WorldArt.has(found[0], found[1]), "%s: %s is drawn" % [map.id, piece])


## A floor painted whole: not a pixel of it left out, and the rock past the
## walls one dark (test_dungeon_shape: open ground is seen as open ground).
func test_a_floor_is_painted_with_no_hole_in_it() -> void:
	# The rock over the highest wall, its line's own wandering and its coping's.
	var deep := ceili((DungeonShape.HIGH + DungeonShape.COPING + DungeonShape.STRAYS.y * 2) / DungeonArt.TILE)
	for map: MapData in _floors():
		var painted := DungeonArt.paint(map, DungeonLook.plan(map))
		var rock: Image = painted["rock"]
		var whole := (painted["ground"] as Image).duplicate() as Image
		whole.blend_rect(rock, Rect2i(Vector2i.ZERO, rock.get_size()), Vector2i.ZERO)
		assert_eq(whole.detect_alpha(), Image.ALPHA_NONE, "%s: painted all over" % map.id)
		for cell: Vector2i in map.grid:
			var middle := (cell + Vector2i.ONE * DungeonArt.EDGE) * DungeonArt.TILE + Vector2i(8, 8)
			var held := (painted["caught"] as Array[Rect2i]).any(func(thing: Rect2i) -> bool: return thing.has_point(middle))
			if not held and range(3 * (deep + 3)).all(func(i: int) -> bool: return DungeonLook.solid(map.grid, cell + Vector2i(i % 3 - 1, i / 3 - 2))):
				assert_eq(rock.get_pixelv(middle), painted["dark"], "%s: the dark at %s" % [map.id, cell])


## How far into the rock a cell lies: nothing where one can stand, a step more
## for every cell of it between there and here.
func test_the_rock_is_deeper_the_farther_it_lies() -> void:
	for map: MapData in _floors():
		var painted := DungeonArt.paint(map, DungeonLook.plan(map))
		var buried: Image = painted["buried"]
		assert_eq(buried.get_size(), map.size + Vector2i.ONE * DungeonArt.EDGE * 2, map.id)
		var steepest := 0
		for y in buried.get_height():
			for x in range(1, buried.get_width()):
				steepest = maxi(steepest, absi(buried.get_pixel(x, y).r8 - buried.get_pixel(x - 1, y).r8))
		assert_eq(steepest, DungeonArt.NEXT, "%s: no cell of rock deeper than a step past the one beside it" % map.id)
		assert_eq(buried.get_pixelv(map.spawn + Vector2i.ONE * DungeonArt.EDGE).r8, 0, "%s: none where a hero stands" % map.id)


## What the rock holds lies in it whole, on the map (the view stops at its
## edge), and none over another; a dungeon has one great thing.
func test_the_rock_holds_what_nobody_dug_out() -> void:
	var great := {}
	for map: MapData in _floors():
		var plan := DungeonLook.plan(map)
		var painted := DungeonArt.paint(map, plan)
		var held: Array[Rect2i] = painted["caught"]
		assert_gt(held.size(), 2, "%s holds a few" % map.id)
		for i in held.size():
			assert_true(Rect2i(Vector2i.ZERO, map.size * DungeonArt.TILE).grow(DungeonArt.EDGE * DungeonArt.TILE).encloses(held[i]), "%s: on the map, %s" % [map.id, held[i]])
			for j in i:
				assert_false(held[i].intersects(held[j]), "%s: %s apart from %s" % [map.id, held[i], held[j]])
			for y in range(held[i].position.y, held[i].end.y, DungeonArt.TILE):
				for x in range(held[i].position.x, held[i].end.x, DungeonArt.TILE):
					var cell := Vector2i(x, y) / DungeonArt.TILE - Vector2i.ONE * DungeonArt.EDGE
					assert_true(DungeonLook.solid(map.grid, cell), "%s: rock at %s" % [map.id, cell])
		if held[0].size.x > 64:
			var dungeon: String = Depths.floor_of(map.id)["dungeon"]
			great[dungeon] = int(great.get(dungeon, 0)) + 1
	assert_eq(great, {"seacave": 1, "shafts": 1, "cellars": 1, "icecave": 1, "vault": 1})


## Nothing of the rock is seen twice on one screen, the dark leaves something
## of it (an import repaints what is under a faint alpha), and every floor says
## where in it it begins.
func test_the_rock_is_larger_than_a_screen() -> void:
	var screen := Vector2(1280, 720) / CameraRig.ZOOM
	for map: MapData in _floors():
		var rock := DungeonArt.deep(DungeonLook.of(map.id)).get_image()
		assert_true(rock.get_width() > screen.x and rock.get_height() > screen.y, "%s: %s past a screen's %s" % [map.id, rock.get_size(), screen])
		assert_true(DungeonArt.ROCK_FROM.has(map.id), "%s begins somewhere in it" % map.id)
		var faintest := 255
		for y in range(0, rock.get_height(), 8):
			for x in range(0, rock.get_width(), 8):
				faintest = mini(faintest, rock.get_pixel(x, y).a8)
		assert_gt(faintest, 70, "%s: its fainter rock keeps its colours" % map.id)


func test_the_dressing_is_the_same_every_visit() -> void:
	for map_id: String in ["seacave", "shafts_gallery", "cellars_crypt", "icecave", "vault_3"]:
		assert_eq(DungeonLook.plan(MapData.load_by_id(map_id)), DungeonLook.plan(MapData.load_by_id(map_id)), map_id)


# ---- The way in ---------------------------------------------------------------------

func test_no_two_planned_floors_open_in_the_same_room() -> void:
	var seen := {}
	for map_id: String in PLANNED:
		var plan := Depths.plan(map_id)
		var map: MapData = plan["map"]
		var entrance: Rect2i = plan["rooms"][0]
		var shape: PackedStringArray = []
		for y in range(entrance.position.y - 1, entrance.end.y + 1):
			var row := ""
			for x in range(entrance.position.x - 1, entrance.end.x + 1):
				row += "#" if DungeonLook.solid(map.grid, Vector2i(x, y)) else "."
			shape.append(row)
		var key := "\n".join(shape)
		assert_false(seen.has(key), "%s opens in a room of its own, not %s's" % [map_id, seen.get(key, "")])
		seen[key] = map_id


func test_nobody_arrives_behind_a_pillar() -> void:
	for map_id: String in PLANNED:
		var map: MapData = Depths.plan(map_id)["map"]
		for down in range(1, DungeonFloor.PILLAR_HIDES + 1):
			assert_false(DungeonLook.is_pillar(map.grid, map.spawn + Vector2i(0, down)), "%s, %d below" % [map_id, down])


func test_the_entrance_keeps_its_stair_and_lights_and_leaves_the_floor_beyond_as_it_was() -> void:
	for map_id: String in PLANNED:
		var plan := Depths.plan(map_id)
		var map: MapData = plan["map"]
		var entrance: Rect2i = plan["rooms"][0]
		assert_eq(plan["stairs"], Vector2i(2, 9), "%s: the stair up where it was" % map_id)
		assert_eq(map.spawn, Vector2i(3, 9), "%s: a hero arrives where they did" % map_id)
		assert_true(entrance.has_point(map.spawn), "%s: in the entrance" % map_id)
		assert_eq(entrance.position.x, 2, "%s: grown north or south only" % map_id)
		assert_eq(entrance.size.x, DungeonFloor.ENTRANCE.x, "%s: as wide as it was" % map_id)
		assert_between(entrance.size.y, DungeonFloor.ENTRANCE.y, DungeonFloor.ENTRANCE.y + 2 * DungeonFloor.ENTRANCE_GROWTH, map_id)
		# Every open cell of it reached from where a hero arrives.
		var reached := {map.spawn: true}
		var queue: Array[Vector2i] = [map.spawn]
		while not queue.is_empty():
			var at: Vector2i = queue.pop_back()
			for step: Vector2i in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
				var next := at + step
				if entrance.has_point(next) and map.is_walkable(next) and not reached.has(next):
					reached[next] = true
					queue.append(next)
		for y in range(entrance.position.y, entrance.end.y):
			for x in range(entrance.position.x, entrance.end.x):
				var cell := Vector2i(x, y)
				if map.is_walkable(cell):
					assert_true(reached.has(cell), "%s: %s reached from the stair" % [map_id, cell])


# ---- Drawn --------------------------------------------------------------------------

## The ground, the rock and the dark past its edge are the dungeon's own shader's,
## and one node holds the dust in all the torches' light: none of it with
## Reduce motion.
func test_a_floor_is_drawn_dressed_with_dust_in_its_torches_light() -> void:
	var still: bool = GameState.settings.reduce_motion
	for map_id: String in ["seacave", "shafts_gallery", "cellars_crypt", "icecave", "vault_1"]:
		for calm: bool in [false, true]:
			GameState.settings.reduce_motion = calm
			var map := MapData.load_by_id(map_id)
			var root := Node2D.new()
			add_child_autofree(root)
			var actors := Node2D.new()
			root.add_child(actors)
			var view := MapView.new(map, actors)
			view.plan(map.spawn)
			view.build(root)
			assert_eq(view.dressing["look"], DungeonLook.of(map_id), map_id)
			var by := func(type: String, shader: Shader) -> int:
				return root.find_children("*", type, true, false).filter(func(node: Node) -> bool:
					var material := (node as CanvasItem).material as ShaderMaterial
					return material != null and material.shader == shader).size()
			assert_eq(by.call("TileMapLayer", preload("res://shaders/dungeon.gdshader")), 2, "%s's ground and its rock" % map_id)
			assert_eq(by.call("ColorRect", preload("res://shaders/dungeon.gdshader")), 1, "%s's rock runs on past its edge" % map_id)
			assert_eq(by.call("Node2D", preload("res://shaders/torch_motes.gdshader")), 0 if calm else 1, "%s: dust in the torches' light" % map_id)
			var fires := view.dungeon_objects.get_parent().get_children().filter(func(layer: Node) -> bool: return layer is TileMapLayer and (layer as TileMapLayer).material == Lights.unshaded())
			assert_eq(fires.size(), 1, "%s: its lamps' fires, one layer" % map_id)
			assert_lt((fires[0] as Node).get_index(), view.dungeon_objects.get_index(), "%s: what is set before a wall hides them too" % map_id)
	GameState.settings.reduce_motion = still


## Seen whole in its shade, the hero sat on a stone king's shoulders.
func test_whoever_is_behind_a_figure_of_stone_shows_on_both_sides_of_it() -> void:
	var map := MapData.load_by_id("vault_1")
	var root := Node2D.new()
	add_child_autofree(root)
	var actors := Node2D.new()
	root.add_child(actors)
	var view := MapView.new(map, actors)
	view.plan(map.spawn)
	view.build(root)
	assert_eq((view.prop_nodes[Vector2i(52, 9)] as Sprite2D).material, MapLayer.hides_material())
	for piece: String in DungeonLayer.FIGURES:
		var found := DungeonArt.find("crypt" if piece == "statue" else "noon", piece)
		assert_lt(WorldArt.size(found[0], found[1]).x, 26, "%s is no wider than the hero" % piece)
