extends RefCounted
## areas: all
## The harness's steps in the world itself (PIX-357): the hour, the festival,
## the cast's lineup, a chest, a station or a bed used, and the shot held.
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


func step_night() -> void:
	# That day's night (`--day`'s, else the first's).
	GameState.world.steps = (Gathering.day_of(GameState.world.steps) + 0.7) * DayNight.DAY_CYCLE_STEPS
	# The night's packs out, as if the hero had just arrived after dark
	# (PIX-252): play swaps them only off the screen (nightfall). The
	# lamps and windows lit for it too (PIX-311), as the world's next
	# second would.
	world.foes.keep_hours(true)
	world.view.set_night(true)


func step_nightfall() -> void:
	# Night falls while the hero looks on (PIX-252): the world's look
	# each second changes only the packs whose homes are off the screen.
	GameState.world.steps = (Gathering.day_of(GameState.world.steps) + 0.7) * DayNight.DAY_CYCLE_STEPS
	await h.get_tree().create_timer(1.5).timeout


func step_festival() -> void:
	# A festival day (PIX-159): the town comes back with its stalls, its
	# barker and confetti, everyone on the square.
	GameState.holdings.start_festival(maxi(1, GameState.town_tier()))
	# Seen from another map (the courier's hill), the hero stays on it.
	if h.flags.value("--map", "town") != "town":
		return
	world.go(world.load_map("town"), world.player_cell, Passage.REDRAW)
	await h.get_tree().create_timer(0.3).timeout


func step_noon() -> void:
	# Midday (PIX-449): the sun at its height over the scenery's shadows.
	GameState.world.steps = (Gathering.day_of(GameState.world.steps) + 0.25) * DayNight.DAY_CYCLE_STEPS


func step_hour() -> void:
	# `--hour` (PIX-526): the hour asked, not the minutes from the hero's
	# spawn to the cell --at stood them on, as a step a minute.
	world.last_player_position = world.player.position


func step_year() -> void:
	# The same place through the year (Seasons), each season in the morning, at
	# dusk and by night, its lamps lit: a picture of each beside --shot's.
	for season in Seasons.NAMES:
		Seasons.held = season
		GroundLayer.turn_year(world.view)
		while not world.view.turning.is_empty():
			GroundLayer.turn_year(world.view)
		for hour: String in ["11:00", "19:30", "23:00"]:
			GameState.world.steps = Cutscene.steps_at(hour)
			world.last_player_position = world.player.position
			world.folk.keep_hours(true)
			await h.get_tree().create_timer(1.2).timeout
			(await DesktopLook.snapshot(h)).save_png("%s_%s_%s.png" % [String(flags.value("--shot", "res://screenshot.png")).get_basename(), season, hour.left(2)])


func step_dusk() -> void:
	# Evening (PIX-159): the town's folk on the square.
	GameState.world.steps = (Gathering.day_of(GameState.world.steps) + 0.5) * DayNight.DAY_CYCLE_STEPS
	world.folk.keep_hours(true)


func step_lineup() -> void:
	# Every hero role, villager and monster sheet, walking down then right.
	_lineup()
	await h.get_tree().create_timer(0.5).timeout


func step_picked() -> void:
	# The day's patches all picked (PIX-560) and what they gave spent: the
	# pack is as short as it was.
	for cell: Vector2i in world.view.patches:
		GameState.world.gathered_at[world.view.patches[cell]["id"]] = int(GameState.world.steps)
	world.hud.next.look_again()


func step_chest() -> void:
	# Pair with `--map town`: warp beside the nook chest, face it, open it.
	world.player.position = MapView.center(Vector2i(79, 4))
	world.camera_rig.cut()
	world.player_cell = Vector2i(79, 4)
	world.player.face(Vector2.RIGHT)
	world.interaction.interact()
	await h.get_tree().create_timer(0.3).timeout


func step_station() -> void:
	# Pair with `--map town_alchemist` (or town_smith): stand below the
	# room's first station (a cauldron, a forge), or the one above --at's
	# cell (PIX-402: the smithy's coal bed), face it and press E (PIX-234);
	# the report adds the tab the counter opened on.
	var map: MapData = world.map
	var station: Vector2i = world.player_cell + Vector2i.UP if flags.has("--at") else Vector2i(-1, -1)
	for y in map.size.y:
		for x in map.size.x:
			if station.x < 0 and Economy.station_job(map.id, map.tile_at(Vector2i(x, y))) != "":
				station = Vector2i(x, y)
	world.player.position = MapView.center(station + Vector2i.DOWN)
	world.camera_rig.cut()
	world.player_cell = station + Vector2i.DOWN
	world.player.face(Vector2.UP)
	world.interaction.interact()
	await h.get_tree().create_timer(0.3).timeout
	var counters: Array = world.get_children().filter(func(node: Node) -> bool: return node is ShopScreen)
	var counter: ShopScreen = counters[-1] if not counters.is_empty() else null
	report.note("tab", counter.tabs[counter.tab] if counter != null else "none")


func step_sleep() -> void:
	# Pair with `--map town_inn` (and `night`): face the room's first bed
	# from a free cell beside it, press E and say yes to its price (PIX-246,
	# PIX-687); the report adds the clock the hero woke at.
	var map: MapData = world.map
	var over: Dictionary = world.view.room.get("over", {})
	var bed := Vector2i(-1, -1)
	var stand := Vector2i(-1, -1)
	for y in map.size.y:
		for x in map.size.x:
			var cell := Vector2i(x, y)
			if bed.x >= 0 or over.get(cell, map.tile_at(cell)) != "bed":
				continue
			for side: Vector2i in [Vector2i.DOWN, Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP]:
				if stand.x < 0 and map.is_walkable(cell + side):
					bed = cell
					stand = cell + side
	world.player.position = MapView.center(stand)
	world.camera_rig.cut()
	world.player_cell = stand
	world.player.face(Vector2(bed - stand))
	world.interaction.interact()
	# A bed asks when to wake them first, an inn's with its price (PIX-687):
	# the first answer is the morning, `--wake N` the Nth.
	if Screen.holds() > 0:
		for next in int(flags.value("--wake", "1")):
			await h.tap(KEY_D)
		await h.tap(KEY_E)
	await step_sleep_at()
	await h.get_tree().create_timer(0.3).timeout
	# The dream the night brought plays on a place and an hour of its own
	# (PIX-577): passed, the hero is back by the bed at the hour they woke.
	for node in world.get_children():
		if node is Cutscene:
			(node as Cutscene).finish()
	var woke := DayNight.clock(GameState.world.steps)
	report.note("clock", "%02d:%02d" % [woke.x, woke.y])


## `--sleep-at S,S`: the night on screen held at each of those seconds, a
## picture of each beside the shot, then left to run to its morning.
func step_sleep_at() -> void:
	var night := world.get_node_or_null("sleep_scene") as SleepScene
	if night == null:
		return
	for second in SleepScene.stops:
		if is_instance_valid(night):
			night.hold_at = second
		while is_instance_valid(night) and night.at < second:
			await h.get_tree().process_frame
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			(await DesktopLook.snapshot(h)).save_png("%s_%.2f.png" % [String(flags.value("--shot", "res://screenshot.png")).get_basename(), second])
	if is_instance_valid(night):
		night.hold_at = INF
	while is_instance_valid(night):
		await h.get_tree().process_frame
	report.note("nap", "seen")


## `--wait S` holds the shot (an entrance still playing: the title's logo).
func step_wait() -> void:
	await h.get_tree().create_timer(float(flags.value("--wait"))).timeout


## Harness `lineup`: the cast Figures assigns, side by side with names:
## the heroes, everyone who talks (PIX-405: by name, each their own look)
## and the monsters, 20 a line, the HUD put away.
func _lineup() -> void:
	for node in h.get_tree().get_nodes_in_group("mobs") + h.get_tree().get_nodes_in_group("npcs"):
		node.queue_free()
	(world.hud.dock.get_parent() as CanvasLayer).hide()
	world.camera_rig.camera.zoom = Vector2(2, 2)
	var rows := [
		Figures.ROLE_ATTACKS.keys().map(func(role: String) -> Array: return [role, Figures.plain(role)]),
		Npcs.people().map(func(person: Dictionary) -> Array: return [_short(person["name"]), Figures.villager(person["sprite"])]),
		Figures.MONSTERS.keys().map(func(id: String) -> Array: return [id, Figures.monster(id)]),
	]
	var origin: Vector2 = world.player.position + Vector2(-290, -120)
	var y := 0
	for row: Array in rows:
		for line in range(0, row.size(), 20):
			for dir: String in ["down", "right"]:
				var x := 0
				for entry: Array in row.slice(line, line + 20):
					var spec: Dictionary = entry[1]
					var sprite := AnimatedSprite2D.new()
					sprite.sprite_frames = Figures.frames(spec)
					sprite.play(Figures.pick(sprite.sprite_frames, "walk", dir))
					sprite.scale = Vector2.ONE * spec.get("scale", 1.0)
					sprite.self_modulate = spec.get("tint", Color.WHITE)
					sprite.position = origin + Vector2(x * 30, y * 28)
					world.add_child(sprite)
					if dir == "down":
						var label := Label.new()
						label.text = entry[0]
						label.add_theme_font_override("font", UiStyle.pixel_font())
						label.add_theme_font_size_override("font_size", 5)
						label.position = sprite.position + Vector2(-12, 9)
						world.add_child(label)
					x += 1
				y += 1


## A person's name as the lineup prints it: "Merchant Odo" is Odo, "Mira the
## Weaver" Mira.
static func _short(name: String) -> String:
	var words := name.split(" ")
	return words[0] if " the " in name else words[-1]
