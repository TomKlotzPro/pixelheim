extends GutTest
## The town's farm animals (PIX-387): how many of each kind at each age,
## none ever standing or stepping where a road, a door, a villager, a stall,
## the story or the yards are, nor cattle by the water, the pigs inside their
## sty, the same plan on every run; a step stays in
## its patch, off its herd-mates; the herd's day (Herd); and their bodies,
## which the hero bumps into and which step aside from him (PIX-389).

const Towns := preload("res://test/unit/test_yards.gd")


## The animals at `age`, planned on the town as MapView plans it (its
## houses, props and yards): {plan, map, kept}.
static func _herd(age: int) -> Dictionary:
	var town := Towns._town(age)
	var map: MapData = town["map"]
	for cell: Vector2i in town["planned"]["blocks"]:
		map.covered[cell] = true
	var kept := FarmAnimals.kept_on(map, null, town["planned"]["pieces"])
	return {"plan": FarmAnimals.plan_herd(map, age, kept), "map": map, "kept": kept}


static func _counts(plan: Array[Dictionary]) -> Dictionary:
	var out := {}
	for animal in plan:
		out[animal["kind"]] = int(out.get(animal["kind"], 0)) + 1
	return out


func test_how_many_live_in_the_town_at_each_age() -> void:
	assert_eq(_counts(_herd(0)["plan"]), {}, "none in the Ashes")
	assert_eq(_counts(_herd(1)["plan"]), {"hen": 3}, "a few hens in the Hamlet")
	assert_eq(_counts(_herd(2)["plan"]), {"hen": 5, "chick": 3, "sheep": 3, "pig": 2, "cow": 1}, "the Village")
	var farmyard := {"hen": 7, "chick": 6, "sheep": 5, "pig": 3, "cow": 2, "bull": 1}
	assert_eq(_counts(_herd(3)["plan"]), farmyard, "the whole farmyard in the Town")
	assert_eq(_counts(_herd(Town.MAX_TIER)["plan"]), farmyard, "and in the City")


func test_none_ever_stands_where_it_must_not() -> void:
	for age in range(1, Town.MAX_TIER + 1):
		var herd := _herd(age)
		var map: MapData = herd["map"]
		var starts := {}
		for animal: Dictionary in herd["plan"]:
			assert_false(starts.has(animal["cell"]), "age %d: %s starts alone" % [age, animal["cell"]])
			starts[animal["cell"]] = true
			assert_has(animal["area"], animal["cell"], "age %d: it starts in its patch" % age)
			assert_gt(animal["area"].size(), 3, "age %d: a %s has room to wander" % [age, animal["kind"]])
			for cell: Vector2i in animal["area"]:
				var tile := map.tile_at(cell)
				var why := "age %d: a %s never on %s (%s)" % [age, animal["kind"], cell, tile]
				assert_true(map.is_walkable(cell), why)
				assert_does_not_have(Hamlet.WAYS, tile, why)
				assert_false(tile.begins_with("door") or map.portals.has(cell), why)
				assert_false(map.tile_at(cell + Vector2i.UP).begins_with("door"), why)
				assert_false(herd["kept"].has(cell), why)
				assert_false(Yards.kept().has(cell), why)
				# Cattle are wider than a cell: beside the river a tail stood in it.
				if animal["kind"] in ["cow", "bull"]:
					assert_false(map.tile_at(cell + Vector2i.LEFT) == "water" or map.tile_at(cell + Vector2i.RIGHT) == "water", why + ": by the water")


## What the crown builds by the river leaves them no field there: the sheep
## have the south bank, each with room to lie, and the cattle are out on the
## Reach. (Eight of them stood heaped over a recruit in a dozen cells.)
func test_the_crowns_works_leave_no_heap_by_the_river() -> void:
	for works: Array[String] in [[Guard.HOUSE] as Array[String], [Royal.YARD] as Array[String], [Royal.GARDENS, Royal.YARD, Guard.HOUSE] as Array[String]]:
		var town := Towns._town(Town.MAX_TIER, works)
		var kept := FarmAnimals.kept_on(town["map"], null, town["planned"]["pieces"])
		var plan := FarmAnimals.plan_herd(town["map"], Town.MAX_TIER, kept)
		assert_eq(_counts(plan), {"hen": 7, "chick": 6, "sheep": 5, "pig": 3}, "%s" % [works])
		for sheep: Dictionary in plan.filter(func(animal: Dictionary) -> bool: return animal["kind"] == "sheep"):
			assert_eq(FarmAnimals.SOUTH_BANK.has_point(sheep["cell"]), Royal.GARDENS in works, "%s" % sheep["cell"])
			assert_false(FarmAnimals.elbowed("sheep", sheep["cell"], _cells_of(plan), sheep["cell"]), "%s lies over no other" % sheep["cell"])


static func _cells_of(plan: Array[Dictionary]) -> Dictionary:
	var out := {}
	for animal in plan:
		out[animal["cell"]] = true
	return out


## Wren's horse stands on the Reach until Wren moves in, then by their post,
## off both their places; it leaves the Reach with Wren, and only it.
func test_wrens_horse_is_where_wren_is() -> void:
	var horses := func(plan: Array) -> Array: return plan.filter(func(animal: Dictionary) -> bool: return animal["kind"] == "horse")
	var reach := MapData.load_by_id("overworld")
	MapView.new(reach, null).plan(reach.spawn)
	var open := FarmAnimals.kept_on(reach, null, [])
	assert_eq(horses.call(FarmAnimals.plan_herd(reach, 0, open, [FarmAnimals.WREN])), [], "gone from the Reach")
	for age in Town.MAX_TIER + 1:
		var town := _herd(age)
		assert_eq(horses.call(town["plan"]), [], "age %d: not in the town before Wren" % age)
		var out := {"overworld": FarmAnimals.plan_herd(reach, age, open), "town": FarmAnimals.plan_herd(town["map"], age, town["kept"], [FarmAnimals.WREN])}
		for where: String in out:
			var found: Array = horses.call(out[where])
			assert_eq(found.size(), 1, "age %d: one horse on %s" % [age, where])
			for horse: Dictionary in found:
				assert_gt(horse["area"].size(), 3, "age %d: room to graze on %s, %s" % [age, where, horse["area"]])
				var wren := Npcs.by_id(FarmAnimals.WREN, [] if where == "overworld" else [FarmAnimals.WREN])
				for offset in Npcs.LOOP:
					assert_does_not_have(horse["area"], Vector2i(int(wren["x"]), int(wren["y"])) + offset, "age %d: off Wren's own steps on %s" % [age, where])
	var actors: Node2D = _screen().get_child(0)
	var herd := Herd.new(FarmAnimals.plan_herd(reach, Town.MAX_TIER, open), actors)
	actors.add_child(herd)
	herd.set_process(false)
	var horse: Dictionary = herd.animals.filter(func(animal: Dictionary) -> bool: return animal["kind"] == "horse")[0]
	herd.see_off_horse(reach)
	assert_false(horse.has("way"), "still there while Wren is")
	GameState.settlement.settlers.append(FarmAnimals.WREN)
	herd.see_off_horse(reach)
	GameState.settlement.settlers.erase(FarmAnimals.WREN)
	# On foot while anybody sees it, each step beside the last; not gone as one looks.
	var gate := Bearing.before_way_out(reach, "town")
	(actors.get_parent() as SubViewport).canvas_transform = Transform2D(0.0, Vector2(160, 90) - Herd.foot(gate))
	var way: Array = [horse["cell"]] + horse["way"]
	assert_eq(way.back(), gate, "as far as the village's gate")
	for i in way.size() - 1:
		assert_lte((way[i + 1] - way[i]).length_squared(), 2, "a cell at a time")
	for i in 400:
		if horse["cell"] != gate:
			herd._process(0.1)
	assert_eq(horse["cell"], gate, "walked there")
	herd._process(0.1)
	await get_tree().process_frame
	assert_does_not_have(herd.animals, horse, "and gone with Wren")
	_assert_cells_kept(herd)


func test_the_pigs_keep_to_their_sty() -> void:
	var herd := _herd(Town.MAX_TIER)
	var map: MapData = herd["map"]
	for animal: Dictionary in herd["plan"]:
		if animal["kind"] == "pig":
			for cell: Vector2i in animal["area"]:
				assert_true(FarmAnimals.STY.has_point(cell), "a pig only in its sty: %s" % cell)
	# Round it, the town map's fence and the wall, but for its gate. (Nobody
	# walks out by a corner.)
	var gates: Array[Vector2i] = []
	var ring := FarmAnimals.STY.grow(1)
	for y in range(ring.position.y, ring.end.y):
		for x in range(ring.position.x, ring.end.x):
			var cell := Vector2i(x, y)
			var corner := x in [ring.position.x, ring.end.x - 1] and y in [ring.position.y, ring.end.y - 1]
			if not corner and not FarmAnimals.STY.has_point(cell) and map.tile_at(cell) not in ["fence", "wall"]:
				gates.append(cell)
	assert_eq(gates.size(), 1, "fenced all round but its gate: %s" % [gates])
	assert_true(gates.size() == 1 and map.tile_at(gates[0] + Vector2i.DOWN) in Hamlet.WAYS, "its gate on the road")


func test_the_plan_is_the_same_on_every_run() -> void:
	var city := _herd(Town.MAX_TIER)
	assert_eq(FarmAnimals.plan_herd(city["map"], Town.MAX_TIER, city["kept"]), city["plan"])
	assert_eq(_herd(Town.MAX_TIER)["plan"], city["plan"])


func test_a_step_stays_in_the_patch_off_the_others() -> void:
	var area: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(1, 1)]
	var dice := RandomNumberGenerator.new()
	dice.seed = 387
	var cell := Vector2i(1, 0)
	for i in 200:
		var taken := {Vector2i(2, 0): true}
		var next := FarmAnimals.step(area, cell, taken, dice)
		assert_true(next in area and not taken.has(next), "%s steps within its patch, off the others" % next)
		assert_eq(absi(next.x - cell.x) + absi(next.y - cell.y) <= 1, true, "a cell at a time")
		cell = next
	assert_eq(FarmAnimals.step(area, Vector2i(2, 0), {Vector2i(1, 0): true}, dice), Vector2i(2, 0), "boxed in, it stays")


## Their feet hold the ground: each covers a pixel to four of it a frame of
## its walk, as its legs are drawn to (PIX-387's ran nearly on the spot).
func test_the_herds_pace_is_its_walks() -> void:
	for kind: String in Herd.SPEED:
		var walk := FigureArt.walk_of({"sheet": "beasts/" + ("hen_white" if kind == "hen" else kind)})
		assert_between(Herd.SPEED[kind] / float(walk["fps"]), 1.0, 4.0, kind)


## Two hens sharing a row of three cells through Herd's day: they live on
## the screen and rest off it, fall asleep mid-step and walk on after, and
## never stand on or head for the same cell (Herd._taken). In a viewport of
## their own.
func test_the_herd_rests_sleeps_and_keeps_its_cells() -> void:
	var screen := _screen()
	var actors: Node2D = screen.get_child(0)
	var row: Array[Vector2i] = [Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 2)]
	var plan: Array[Dictionary] = [
		{"sheet": "hen_white", "kind": "hen", "cell": row[0], "area": row},
		{"sheet": "hen_white", "kind": "hen", "cell": row[2], "area": row},
	]
	var herd := Herd.new(plan, actors)
	herd.set_process(false)
	actors.add_child(herd)
	# On the screen they live: one sets off within a minute.
	var walker := {}
	for i in 600:
		herd._process(0.1)
		_assert_cells_kept(herd)
		for animal: Dictionary in herd.animals:
			if animal.has("goal") and animal["sprite"].position != Herd.foot(animal["cell"]):
				walker = animal
		if not walker.is_empty():
			break
	assert_false(walker.is_empty(), "a hen sets off")
	if walker.is_empty():
		return
	var sprite: AnimatedSprite2D = walker["sprite"]
	assert_true(sprite.is_playing() and sprite.animation.begins_with("walk_"), "walking, it plays its walk")
	# Off the screen they rest: nothing moves or plays.
	screen.canvas_transform = Transform2D(0.0, Vector2(-4000, 0))
	var at := sprite.position
	for i in 20:
		herd._process(0.1)
	assert_true(herd.animals.all(func(animal: Dictionary) -> bool: return animal["resting"]), "off the screen they rest")
	assert_eq(sprite.position, at, "resting, it doesn't move")
	assert_false(sprite.is_playing(), "resting, it doesn't play")
	# Night falls mid-step while they rest; back on the screen they sleep.
	herd.sleep(true)
	assert_false(sprite.is_playing(), "asleep off the screen, still")
	screen.canvas_transform = Transform2D.IDENTITY
	herd._process(0.1)
	for animal: Dictionary in herd.animals:
		var hen: AnimatedSprite2D = animal["sprite"]
		assert_false(animal["resting"], "back on the screen they wake from their rest")
		assert_true(hen.is_playing() and hen.animation.begins_with("sleep_"), "and sleep where they stand")
	for i in 20:
		herd._process(0.1)
	assert_eq(sprite.position, at, "asleep, it doesn't move")
	_assert_cells_kept(herd)
	# Day: it plays its walk again and finishes the step it began.
	var goal: Vector2i = walker["goal"]
	herd.sleep(false)
	assert_true(sprite.is_playing() and sprite.animation.begins_with("walk_"), "awake, it walks on")
	for i in 100:
		herd._process(0.1)
		_assert_cells_kept(herd)
		if walker["cell"] == goal:
			break
	assert_eq(walker["cell"], goal, "it ends the step it began")
	assert_eq(sprite.position, Herd.foot(goal), "standing in its new cell")


## Each hen's cell and the one it heads for are its own, and held (_taken).
func _assert_cells_kept(herd: Herd) -> void:
	var held := {}
	for animal: Dictionary in herd.animals:
		for key: String in ["cell", "goal"]:
			if animal.has(key):
				assert_false(held.has(animal[key]), "%s held once" % animal[key])
				held[animal[key]] = true
	assert_eq(herd._taken, held, "the cells held are theirs")


## A hen between the hero and a free cell: he bumps into her, she never
## steps into him, and facing her at night he sends her to the free cell,
## where she lies down again.
func test_the_hero_bumps_into_them_and_they_step_aside() -> void:
	var screen := _screen()
	var actors: Node2D = screen.get_child(0)
	var row: Array[Vector2i] = [Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 2)]
	var plan: Array[Dictionary] = [{"sheet": "hen_white", "kind": "hen", "cell": row[1], "area": row}]
	var herd := Herd.new(plan, actors)
	herd.set_process(false)
	actors.add_child(herd)
	# The hero on the row's east cell, his box as player.gd's.
	var hero := CharacterBody2D.new()
	var box := CollisionShape2D.new()
	box.shape = RectangleShape2D.new()
	(box.shape as RectangleShape2D).size = Vector2(10, 8)
	box.position = Vector2(0, 3)
	hero.add_child(box)
	hero.position = Vector2(row[2] * MapView.TILE) + Vector2(8, 8)
	actors.add_child(hero)
	assert_true(hero.test_move(hero.global_transform, Vector2(-MapView.TILE, 0)), "he bumps into her")
	var hen: Dictionary = herd.animals[0]
	for i in 600:
		herd._process(0.1)
		assert_ne(hen.get("goal", hen["cell"]), row[2], "she never heads into him")
		assert_ne(hen["cell"], row[2], "nor stands on him")
	# Night: she sleeps where she stands, until he faces her.
	herd._process(0.1)
	for i in 100:
		if not hen.has("goal"):
			break
		herd._process(0.1)
	herd.sleep(true)
	var at: Vector2i = hen["cell"]
	var free: Vector2i = row[0] if at == row[1] else row[1]
	herd.shoo(row[2], at)
	for i in 100:
		herd._process(0.1)
		if hen["cell"] == free:
			break
	assert_eq(hen["cell"], free, "facing her, he sends her to the free cell")
	assert_eq(hen["body"].position, Herd.foot(free), "her body with her")
	var sprite: AnimatedSprite2D = hen["sprite"]
	assert_true(sprite.is_playing() and sprite.animation.begins_with("sleep_"), "where she lies down again")
	_assert_cells_kept(herd)


func test_a_hand_on_one_leaves_a_heart_and_it_stays_under_it() -> void:
	var actors := _screen().get_child(0) as Node2D
	var row: Array[Vector2i] = [Vector2i(4, 4), Vector2i(5, 4), Vector2i(6, 4)]
	var plan: Array[Dictionary] = [{"sheet": "horse", "kind": "horse", "cell": row[1], "area": row}]
	var herd := Herd.new(plan, actors)
	herd.set_process(false)
	actors.add_child(herd)
	assert_false(herd.stroke(row[1] - Vector2i(2, 0)), "nobody stands there")
	assert_true(herd.stroke(row[1]))
	herd.shoo(row[2], row[1])
	assert_false(herd.animals[0].has("goal"), "under the hand it doesn't step aside")
	herd.animals[0]["heart"].free()
	herd.shoo(row[2], row[1])
	assert_true(herd.animals[0].has("goal"), "then it does, and never shuts the way")


## A viewport of its own with an actors layer (its first child).
func _screen() -> SubViewport:
	var screen := SubViewport.new()
	screen.size = Vector2i(320, 180)
	add_child_autofree(screen)
	screen.add_child(Node2D.new())
	return screen


## A sheep, a pig, a cow are drawn two cells long: side by side in a row they
## were one animal with two heads.
func test_the_long_ones_keep_elbow_room() -> void:
	assert_true(FarmAnimals.elbowed("cow", Vector2i(4, 2), {Vector2i(5, 2): true}))
	assert_false(FarmAnimals.elbowed("cow", Vector2i(4, 2), {Vector2i(5, 2): true}, Vector2i(5, 2)), "its own cell, left behind")
	assert_false(FarmAnimals.elbowed("cow", Vector2i(4, 2), {Vector2i(4, 3): true}), "one in the row before it")
	assert_false(FarmAnimals.elbowed("hen", Vector2i(4, 2), {Vector2i(5, 2): true}), "a hen is a cell wide")
	var plan: Array[Dictionary] = _herd(Town.MAX_TIER)["plan"]
	for animal in plan:
		for mate in plan:
			if mate != animal:
				assert_false(FarmAnimals.elbowed(animal["kind"], animal["cell"], {mate["cell"]: true}), "%s at %s clear of %s" % [animal["kind"], animal["cell"], mate["cell"]])


## A flock pecks, is off as the hero comes at it, stays away while they stand
## there, and is back on the ground once they have gone.
func test_sparrows_fly_off_and_come_back() -> void:
	var screen := _screen()
	screen.size = Vector2i(2000, 2000)
	var actors: Node2D = screen.get_child(0)
	var city := _herd(1)
	var flocks := Sparrows.new(city["map"], city["kept"], actors)
	flocks.set_process(false)
	actors.add_child(flocks)
	var flock: Dictionary = flocks.flocks[0]
	assert_gt(flock["birds"].size(), 1, "a flock, not one bird")
	flocks.hero = Node2D.new()
	actors.add_child(flocks.hero)
	flocks.hero.position = flock["spot"] + Vector2(200, 0)
	for i in 60:
		flocks._process(0.1)
	var bird: AnimatedSprite2D = flock["birds"][0]["sprite"]
	assert_lt(bird.position.distance_to(flock["spot"]), 40.0, "they keep about their spot")
	flocks.hero.position = flock["spot"] + Vector2(20, 0)
	flocks._process(0.1)
	assert_true(bird.animation.begins_with("fly_"), "off as they come")
	for i in 200:
		flocks._process(0.1)
	assert_false(bird.visible, "and never back under their feet")
	flocks.hero.position = flock["spot"] + Vector2(200, 0)
	for i in 120:
		flocks._process(0.1)
	assert_true(bird.visible and not bird.animation.begins_with("fly_"), "down again once they have gone")
	assert_lt(bird.position.distance_to(flock["spot"]), 40.0)
	flocks.sleep(true)
	assert_false(bird.visible, "to roost at night")
