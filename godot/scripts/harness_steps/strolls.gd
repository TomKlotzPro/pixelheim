extends RefCounted
## areas: all
## How freely the hero walks among what stands about (`strolls`): held one way
## after another, eight ways from every cell of the ways people take on this
## map, and where they are stopped dead though the ground is open beside them.

## The harness (harness.gd): its tree, its key presses and what's open.
var h: Harness
var world: World
var flags: HarnessFlags
## The report line's fields; a value known only part-way through is noted
## as it's known.
var report: HarnessReport

const HELD: Array[Vector2] = [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1)]
## Where in a cell they set off from: from the middle of every cell, and from the
## others in every second one, as the next cell's ways cross it too.
const FROM: Array[Vector2] = [Vector2(0, 0), Vector2(-6, -3), Vector2(5, 3), Vector2(-3, 4), Vector2(3, -6)]
const TICK := 1.0 / 60.0
## Each way is held for a cell and a half's walk, in ticks; so many without a step
## are a stop (somebody walked into steps aside for them after a moment), and
## ground so many pixels aside is beside them: half a cell.
const TICKS := 16
const STILL := 3
const STILL_BY_SOMEBODY := 30
const BESIDE := 8
## A way on must stay open this far to be one.
const ON := 14.0
## And a way between two things is this wide, in pixels: a cell and a half.
const ROOM := 24.0


func step_strolls() -> void:
	await h.get_tree().physics_frame
	var hero := world.player
	var was := hero.position
	var lanes := _lanes()
	var tried := 0
	var stops := {"beside": 0, "small": 0, "taken": 0, "beast": 0, "wall": 0}
	var worst := {}
	for cell: Vector2i in lanes:
		for from in FROM if (cell.x + cell.y) % 2 == 0 else FROM.slice(0, 1):
			for way in HELD:
				hero.position = MapView.center(cell) + from
				if hero.test_move(hero.global_transform, Vector2.ZERO) or hero.test_move(hero.global_transform.translated(-way), way):
					continue
				tried += 1
				if not _stopped(way.normalized()):
					continue
				var stop := _stop(way)
				stops[stop["kind"]] += 1
				if stop["kind"] in ["beside", "small"]:
					var key: String = "%s %s" % [stop["kind"], stop["who"]]
					worst[key] = worst.get(key, [])
					worst[key].append("%s@%d,%d" % [Gait.dir_of(way) if way.x == 0.0 or way.y == 0.0 else "%s%s" % ["u" if way.y < 0 else "d", "l" if way.x < 0 else "r"], hero.position.x, hero.position.y])
	hero.scripted_dir = Vector2.ZERO
	var narrow := 0
	for cell: Vector2i in lanes:
		var gap := _gap(cell)
		if gap != "":
			narrow += 1
			print("GAP %s: %s" % [cell, gap])
	hero.position = was
	var names: Array = worst.keys()
	names.sort_custom(func(a: String, b: String) -> bool: return worst[a].size() > worst[b].size())
	for who: String in names:
		print("STROLL %4d %s: %s" % [worst[who].size(), who, " ".join(worst[who].slice(0, 4))])
	report.note("strolls", "%d beside %d small %d taken %d beasts %d wall %d cells %d gaps %d" % [tried, stops["beside"], stops["small"], stops["taken"], stops["beast"], stops["wall"], lanes.size(), narrow])


## The way through `cell` where less than ROOM is left between what stands
## either side of it, one of them small: how wide, and between what, "" for none.
func _gap(cell: Vector2i) -> String:
	var hero := world.player
	hero.position = MapView.center(cell)
	if hero.test_move(hero.global_transform, Vector2.ZERO):
		return ""
	for across: Vector2 in [Vector2.RIGHT, Vector2.DOWN]:
		var along := Vector2(across.y, across.x) * ON
		if hero.test_move(hero.global_transform, along) or hero.test_move(hero.global_transform, -along):
			continue
		var wide := Player.BODY.dot(across)
		var sides: Array[String] = []
		for side: float in [-1.0, 1.0]:
			var hit := hero.move_and_collide(across * side * ROOM, true)
			if hit == null:
				break
			wide += hit.get_travel().length()
			sides.append("%s %s" % [_name(hit.get_collider(), Packs.cell_of(hit.get_position() - hit.get_normal() * 2.0)), Packs.cell_of(hit.get_position() - hit.get_normal() * 2.0)])
		if sides.size() == 2 and wide < ROOM and not sides.all(func(who: String) -> bool: return who.begins_with("tile")):
			return "%d px %s between %s and %s" % [roundi(wide), "wide" if across == Vector2.RIGHT else "high", sides[0], sides[1]]
	return ""


## Whether the hero, `way` held from where they stand, is stopped dead.
func _stopped(way: Vector2) -> bool:
	var hero := world.player
	hero.scripted_dir = way
	var still := 0
	for tick in TICKS + STILL_BY_SOMEBODY:
		if still == 0 and tick >= TICKS:
			break
		var at := hero.position
		hero.moves.walk(TICK)
		still = still + 1 if hero.position.distance_to(at) < 0.3 else 0
		if still == STILL_BY_SOMEBODY:
			return true
		if still == STILL:
			var hit := hero.move_and_collide(way, true)
			if hit == null or not hit.get_collider() is Npc:
				return true
	return false


## What stopped them, and whether the ground is open beside them ("beside"), or
## what they walked into is no wider than they are ("small"), else a "wall".
func _stop(way: Vector2) -> Dictionary:
	var hero := world.player
	var straight := way.x == 0.0 or way.y == 0.0
	var hit := hero.move_and_collide(way, true)
	var who := "nothing"
	var wide := INF
	if hit != null:
		var body := hit.get_collider() as Node2D
		var cell := Vector2i(((hit.get_position() - hit.get_normal() * 2.0) / MapView.TILE).floor())
		who = "%s %s" % [_name(body, cell), cell]
		if body is CollisionObject2D:
			var shape := hit.get_collider_shape() as CollisionShape2D
			if shape != null:
				wide = minf(shape.shape.get_rect().size.x, 99) if way.x == 0.0 else shape.shape.get_rect().size.y
	# What E takes is walked up to, and holds them; an animal steps aside (Herd),
	# and nobody walks round a foe.
	var things := world.interaction.things
	var ahead := things.meant(Packs.cell_of(hero.position) + Vector2i(way))
	if straight and (things.takes(ahead) != &"" or world.interaction.minds(ahead)):
		return {"kind": "taken", "who": who}
	if who.begins_with("beast"):
		return {"kind": "beast", "who": who}
	var sides: Array[Vector2] = [Vector2(way.y, way.x), -Vector2(way.y, way.x)]
	if not straight:
		sides = [Vector2(-way.x, 0), Vector2(0, -way.y)]
	for side in sides:
		var on := way * ON if straight else (Vector2(0, way.y) if side.y == 0.0 else Vector2(way.x, 0)) * ON
		for over in range(1, BESIDE + 1):
			if hero.test_move(hero.global_transform, side * over):
				break
			if not hero.test_move(hero.global_transform.translated(side * over), on):
				return {"kind": "beside", "who": who}
	return {"kind": "small" if wide <= MapView.TILE else "wall", "who": who}


func _name(body: Node2D, cell: Vector2i) -> String:
	if body == world.view.tile_layer:
		return "tile " + world.map.tile_at(cell)
	if body is Npc:
		return "npc " + str((body as Npc).data["id"])
	if body.is_in_group("mobs"):
		return "beast " + str((body as Enemy).fighter["id"])
	var view := world.view
	for piece: Dictionary in view.hamlet["pieces"]:
		if cell in piece["cells"]:
			return "piece " + str(piece.get("art", piece["kind"]))
	if view.solid_scatter.has(cell):
		return "scatter " + str(view.solid_scatter[cell])
	if view.camps.has(cell):
		return "camp " + str(view.camps[cell]["kind"])
	return "%s %s" % ["beast" if body is AnimatableBody2D or body.is_in_group("mobs") else "body", world.map.tile_at(cell)]


## The cells people walk on this map: from where one comes in to every door,
## board, stall and person, and from each of those to its neighbours, a cell
## either side; all of the floor in a room.
func _lanes() -> Array[Vector2i]:
	var map := world.map
	var ground := HudArrow.ground_of(map)
	var goals: Array[Vector2i] = [map.spawn]
	for way in Ways.on(map):
		goals.append(way["from"])
	for cell: Vector2i in world.view.camps:
		goals.append(cell + Vector2i.DOWN)
	for prop: Dictionary in world.view.outdoor_props["props"]:
		if prop["kind"] in ["fountain", "stall", "well", "shrine"]:
			for step: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				goals.append(prop["cell"] + step * (2 if prop["kind"] == "fountain" else 1))
	for npc: Npc in h.get_tree().get_nodes_in_group("npcs"):
		goals.append(npc.cell + Vector2i.DOWN)
	goals = goals.filter(func(cell: Vector2i) -> bool: return map.is_walkable(cell))
	var lanes := {}
	for goal in goals:
		var near := goals.duplicate()
		near.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.distance_squared_to(goal) < b.distance_squared_to(goal))
		for to: Vector2i in [map.spawn] + near.slice(1, 5):
			for cell: Vector2i in Packs.route(ground, goal, to):
				lanes[cell] = true
	if Ways.indoors(map):
		for cell: Vector2i in map.grid:
			lanes[cell] = true
	var out: Array[Vector2i] = []
	var all := {}
	for cell: Vector2i in lanes:
		for y in range(-1, 2):
			for x in range(-1, 2):
				var beside := cell + Vector2i(x, y)
				if not all.has(beside) and map.is_walkable(beside) and not map.portals.has(beside):
					all[beside] = true
					out.append(beside)
	return out
