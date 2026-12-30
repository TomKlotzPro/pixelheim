extends RefCounted
## areas: all
## The harness's steps that move the hero or the camera (PIX-357): a cell
## stood on, the zoom and the overview, scripted walks, the maps beside the hero
## settled, the map screen, doorways.
##
## Each `step_<name>()` is the step a flag names in scripts/harness_flags.txt
## (`flag | takes | does | step | order`); harness.gd runs the steps of the
## flags it was given in their order, awaiting each.

## The harness (harness.gd): its tree, its key presses and what's open.
var h: Harness
var world: World
var flags: HarnessFlags
## The report line's fields; a value known only part-way through is noted
## as it's known.
var report: HarnessReport


## Terrain review: `--at x,y` stands the hero on a cell (before `--walk`,
## so a walk can test what stops them), `--zoom Z` changes the camera
## (`--zoom play`: the play zoom, CameraRig.ZOOM, which a headless run's
## window doesn't fit); `overview` (below) frames the whole map.
func step_at() -> void:
	var at := flags.list("--at")
	world.player_cell = Vector2i(int(at[0]), int(at[1]))
	world.player.position = MapView.center(world.player_cell)
	world.camera_rig.cut()
	world.camera_rig.camera.reset_smoothing()


func step_zoom() -> void:
	var zoom: String = flags.value("--zoom")
	world.camera_rig.camera.zoom = Vector2.ONE * (CameraRig.ZOOM if zoom == "play" else float(zoom))


func step_seamless() -> void:
	# The maps beside the hero drawn and stitched first (One Reach,
	# PIX-269), so a road out is walked over, not a door.
	await _settled()


func step_walk() -> void:
	# A timed walk waits for the web's audio packs (PIX-603): mounting one is
	# a frame of 13-17 ms wherever its download ends (PIX-518), and
	# on a page a few seconds old that was in the walk, read as the line's.
	# Frames run back to back there, some 3 ms each: a minute of them at most.
	for frame in 20000:
		if not (flags.has("crossing") and Sound.packs_coming()):
			break
		await h.get_tree().process_frame
	var clock := _frame_clock() if flags.has("crossing") else {}
	await _walk(flags.list("--walk"))
	if not clock.is_empty():
		report.note("frames", _read_clock(clock))


func step_overview() -> void:
	var view := h.get_viewport().get_visible_rect().size
	var fit := minf(view.x / (world.map.size.x * world.TILE), view.y / (world.map.size.y * world.TILE))
	world.camera_rig.follows = false
	world.camera_rig.camera.zoom = Vector2(fit, fit)
	world.camera_rig.camera.limit_right = 1 << 20
	world.camera_rig.camera.limit_bottom = 1 << 20
	world.camera_rig.camera.limit_left = -(1 << 20)
	world.camera_rig.camera.limit_top = -(1 << 20)
	world.camera_rig.camera.global_position = Vector2(world.map.size * world.TILE) / 2.0
	world.camera_rig.camera.reset_smoothing()
	await h.get_tree().create_timer(0.2).timeout


func step_waypoints() -> void:
	# Every waypoint found (Solid Ground): the map's list at its longest.
	# The waystations built too (PIX-322).
	for waypoint: Dictionary in Routes.every_waypoint(GameState.settlement):
		var at := Vector2i(int(waypoint["at"]["x"]), int(waypoint["at"]["y"]))
		Discovery.discover_around(GameState.world.discovered, MapData.load_by_id(waypoint["mapId"]), at)


func step_charted() -> void:
	# A hero who has walked the whole Reach (PIX-266): every page of the
	# map drawn whole.
	Atlas.walk_all(GameState.world.discovered)


func step_worldmap() -> void:
	# The map over the world: the lairs the board posts on it (`--hunted`).
	var screen := preload("res://scripts/map_screen.gd").new()
	screen.world = world
	world.add_child(screen)
	await h.get_tree().create_timer(0.3).timeout
	# `--choose waystation_saltmere` (PIX-322): that waypoint chosen, as
	# a click on its card would.
	if flags.has("--choose"):
		screen.show_waypoint(flags.value("--choose"))
		await h.get_tree().create_timer(0.3).timeout


func step_portal() -> void:
	# Walk into the map's nearest doorway from a free side, as a player would.
	var doors: Array = world.map.portals.keys()
	doors.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return a.distance_squared_to(world.player_cell) < b.distance_squared_to(world.player_cell)
	)
	for door: Vector2i in doors:
		var sides := [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT].filter(
			func(side: Vector2i) -> bool:
				return world.map.is_walkable(door + side) and not world.map.portals.has(door + side)
		)
		if sides.is_empty():
			continue
		var side: Vector2i = sides[0]
		world.player.position = MapView.center(door + side)
		world.camera_rig.cut()
		world.player_cell = door + side
		world.player.scripted_dir = Vector2(-side)
		await h.get_tree().create_timer(0.4).timeout
		world.player.scripted_dir = Vector2.ZERO
		break
	await h.get_tree().create_timer(0.3).timeout


## `--then-walk r,u`: steps taken once all that is done (PIX-292: a boss
## down, straight out by its way out, once it has risen: PIX-339).
func step_then_walk() -> void:
	while world.delve.stair() in ["waiting", "cracking", "sinking"]:
		await h.get_tree().create_timer(0.1).timeout
	await _walk(flags.list("--then-walk"))


## Scripted steps, a fifth of a second each (l, r, u, d), or a question's
## first answer given (1: a way out asks before it takes the hero).
func _walk(moves: PackedStringArray) -> void:
	var dirs := {
		"l": Vector2.LEFT, "r": Vector2.RIGHT, "u": Vector2.UP, "d": Vector2.DOWN,
		"dl": Vector2(-1, 1), "dr": Vector2(1, 1), "ul": Vector2(-1, -1), "ur": Vector2(1, -1),
	}
	for move in moves:
		if move == "1":
			world.player.scripted_dir = Vector2.ZERO
			await h.tap(KEY_1)
			continue
		world.player.scripted_dir = (dirs[move] as Vector2).normalized()
		await h.get_tree().create_timer(0.2).timeout
	world.player.scripted_dir = Vector2.ZERO


## `led`: the hero walks as the arrow points (HudArrow), as a newcomer trusting
## it does, then straight to what it led to once that is in sight, from one
## thing on this map to the next, and strikes nobody. They stop a second in
## every four to look about: who never stops outruns whatever hunts them.
## Against a wall or a stream they go round by the arrow's own walk.
func step_led() -> void:
	var arrow := world.hud.arrow
	var map := world.map
	var whole := GameState.hero.hp
	var hunters := {}
	var been: Array[Vector2i] = []
	while world.map == map and not world.player.dead:
		world.hud.next.look_again()
		var to := Packs.cell_of(arrow.goal()) if arrow.goal() != Vector2.INF else Bearing.NOWHERE
		if to == Bearing.NOWHERE or to in been:
			break
		been.append(to)
		var stood := Vector2.INF
		var round_it := 0
		var tick := 0
		while world.map == map and not world.player.dead and world.player_cell != to:
			var at := world.player.global_position
			if tick % 240 < 180 and tick % 12 == 0:
				round_it = 40 if stood.distance_to(at) < 6.0 else round_it
				stood = at
			tick += 1
			round_it -= 1
			var way := arrow.way_to(to)
			if way.is_empty():
				break
			if tick % 240 >= 180:
				world.player.scripted_dir = Vector2.ZERO
			elif round_it > 0:
				world.player.scripted_dir = at.direction_to(MapView.center(way[1]))
			elif arrow.pointing and not arrow.arrow_over:
				world.player.scripted_dir = Vector2.from_angle(arrow.way * TAU / Marks.ARROW_WAYS)
			else:
				world.player.scripted_dir = at.direction_to(MapView.center(to))
			await h.get_tree().physics_frame
			if world.map == map:
				for foe: Enemy in h.get_tree().get_nodes_in_group("mobs"):
					if foe.hunting:
						hunters[foe.get_instance_id()] = true
	world.player.scripted_dir = Vector2.ZERO
	var led := " ".join(been.map(func(cell: Vector2i) -> String: return "%d,%d" % [cell.x, cell.y]))
	report.note("led", "%s%s hp%d/%d hunted %d" % [led, " fell" if world.player.dead else "", GameState.hero.hp, whole, hunters.size()])


## Waits (up to ten seconds) until the maps wanted beside the hero's are
## drawn and stitched (Neighbours) and the camera may look over them, and a
## few frames more.
func _settled() -> void:
	for i in 600:
		if not world.neighbours.drawn.is_empty() and world.neighbours.settled() and world.camera_rig.settled():
			break
		await h.get_tree().process_frame
	for i in 3:
		await h.get_tree().process_frame


## `crossing` (PIX-269): each frame timed while the hero walks, its work
## (from its first physics tick to the drawing, as PerfProbe reads it) and
## its length (from one drawing to the next), how much of the work its
## physics ticks took (PIX-603), and what the maps beside the hero were
## doing; stopped by _read_clock.
func _frame_clock() -> Dictionary:
	var clock := {"phys": 0, "proc": 0, "last": 0, "work": [], "physics": [], "length": [], "streaming": [], "doing": [], "was": ""}
	clock["on_phys"] = func() -> void:
		if int(clock["phys"]) == 0:
			clock["phys"] = Time.get_ticks_usec()
	clock["on_proc"] = func() -> void:
		clock["proc"] = Time.get_ticks_usec()
		if int(clock["phys"]) == 0:
			clock["phys"] = clock["proc"]
	clock["on_pre"] = func() -> void:
		var now := Time.get_ticks_usec()
		if int(clock["phys"]) > 0:
			(clock["work"] as Array).append((now - int(clock["phys"])) / 1000.0)
			(clock["physics"] as Array).append((int(clock["proc"]) - int(clock["phys"])) / 1000.0)
		clock["phys"] = 0
		if int(clock["last"]) > 0:
			(clock["length"] as Array).append((now - int(clock["last"])) / 1000.0)
		clock["last"] = now
		(clock["streaming"] as Array).append(world.neighbours.spent)
		# What changed beside the hero this frame: a map drawn, stitched,
		# ready, let go; the hand-over.
		var doing: Array = world.neighbours.drawn.keys().map(func(id: String) -> String: return "%s %s" % [id, world.neighbours.drawn[id]["state"]])
		var now_doing := "%s, %d handed over" % [", ".join(doing), world.neighbours.handovers]
		(clock["doing"] as Array).append(now_doing if now_doing != clock["was"] else "")
		clock["was"] = now_doing
	h.get_tree().physics_frame.connect(clock["on_phys"])
	h.get_tree().process_frame.connect(clock["on_proc"])
	RenderingServer.frame_pre_draw.connect(clock["on_pre"])
	return clock


## The walk's frames: a CROSSING line with the work's and the length's most,
## 99th percentile and middle, ms; the report's frames= text.
func _read_clock(clock: Dictionary) -> String:
	h.get_tree().physics_frame.disconnect(clock["on_phys"])
	h.get_tree().process_frame.disconnect(clock["on_proc"])
	RenderingServer.frame_pre_draw.disconnect(clock["on_pre"])
	# The lambdas hold the clock that holds them: let go, or the run leaks
	# them at its quit.
	for held: String in ["on_phys", "on_proc", "on_pre"]:
		clock.erase(held)
	var said := {}
	for part: String in ["work", "length", "streaming"]:
		var times: Array = (clock[part] as Array).duplicate()
		times.sort()
		if times.is_empty():
			times = [0.0]
		said[part] = [times[-1], times[mini(times.size() - 1, int(times.size() * 0.99))], times[times.size() / 2]]
	print("CROSSING frames %d  work: max %.2f p99 %.2f median %.2f ms  length: max %.2f p99 %.2f median %.2f ms  streaming: max %.2f p99 %.2f ms  handovers %d" % [
		(clock["work"] as Array).size(), said["work"][0], said["work"][1], said["work"][2], said["length"][0], said["length"][1], said["length"][2],
		said["streaming"][0], said["streaming"][1], world.neighbours.handovers])
	# The longest frames, and what changed beside the hero when.
	var lengths: Array = clock["length"]
	var order := range(lengths.size())
	order.sort_custom(func(a: int, b: int) -> bool: return lengths[a] > lengths[b])
	for i: int in order.slice(0, 3):
		print("CROSSING long frame %d: %.1f ms long" % [i + 1, lengths[i]])
	# The frames with the most work, and how much of it the physics ticks
	# took (a hand-over is one's) and the maps drawn beside (Neighbours).
	var work: Array = clock["work"]
	var busiest := range(work.size())
	busiest.sort_custom(func(a: int, b: int) -> bool: return work[a] > work[b])
	for i: int in busiest.slice(0, 3):
		print("CROSSING busy frame %d: %.1f ms of work, %.1f of it physics, %.1f the maps beside" % [i, work[i], clock["physics"][i], clock["streaming"][i]])
	# The kinds of unit that have taken more than a frame's share of the
	# streaming (PIX-603): each runs alone in its frame, and is that long.
	var learned: Dictionary = world.neighbours.learned
	for kind: String in learned:
		if float(learned[kind]) > Neighbours.BUDGET_MS:
			print("CROSSING unit %s: %.1f ms at most" % [kind, learned[kind]])
	var doing: Array = clock["doing"]
	for i in doing.size():
		if doing[i] != "":
			print("CROSSING at frame %d: %s" % [i, doing[i]])
	return "%d max %.1f p99 %.1f" % [(clock["work"] as Array).size(), said["work"][0], said["work"][1]]
