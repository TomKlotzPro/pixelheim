extends GutTest
## Lamps that read as lamps, windows that glow like windows, and rooms with
## character (PIX-311, PIX-315). By day a street lamp was a cold wall
## torch, a dark speck that read as a bug on the road; at night a lit window
## was a round orb on the wall and a lamp's halo a filled disc; rooms were
## lit flat, their rugs flat teal, the dark round them twinkling, and
## Liane's observatory a bedroom. Now: a post with its lantern, its glass alone lit at night; a window's own glass lit
## and its light thrown on the ground below it; a room's day through its
## windows and its candles at night; a telescope, a chart of the sky and a
## globe of it in the observatory.

var _saved := {}


func before_each() -> void:
	_saved = {
		"steps": GameState.world.steps,
		"prologue": GameState.progression.prologue,
		"tier": GameState.settlement.town_tier,
		"projects": GameState.settlement.projects.duplicate(),
	}


func after_each() -> void:
	GameState.world.steps = _saved["steps"]
	GameState.progression.prologue = _saved["prologue"]
	GameState.settlement.town_tier = _saved["tier"]
	GameState.settlement.projects.assign(_saved["projects"])


## Each cell of `rows` that isn't clear.


## Our own dragon's lamps (WorldArt's `things`): cold by day, their flame
## where the picture says it is.
func test_a_lamp_is_a_post_with_its_lantern() -> void:
	for name: String in LampArt.LOOKS:
		var art: String = LampArt.LOOKS[name]
		var look := LampArt.look(name)
		var size := WorldArt.size("things", art)
		assert_gt(size.y, 16, "%s: taller than its cell" % art)
		assert_true(Rect2(Vector2.ZERO, size).has_point(look["foot"]), "%s: its foot on its picture" % art)
		assert_eq((look["halos"] as Array).size(), 2 if name == "double" else 1, "%s: a halo a lantern" % art)
		for halo: Vector2 in look["halos"]:
			assert_true(Rect2(Vector2.ZERO, size).has_point(halo), "%s: its halo at its own flame, %s" % [art, halo])
	assert_gt(WorldArt.size("things", "lamp_post").y, 32, "a street lamp stands over the folk's heads")


## By night a lamp's flame moves in its glass and nothing else of it does.
func test_only_the_lanterns_glass_lights_up() -> void:
	for name: String in LampArt.LOOKS:
		var lit: SpriteFrames = LampArt.look(name)["lit"]
		assert_gt(lit.get_frame_count("default"), 1, "%s: the flame's beats" % name)
		assert_eq(lit.get_frame_texture("default", 0).get_size(), WorldArt.size("things", LampArt.LOOKS[name]) as Vector2, "%s: laid over its post" % name)


func test_a_windows_light_falls_on_the_ground_below_it() -> void:
	for shape: Texture2D in [Lights.spill(), Lights.shaft()]:
		assert_eq(shape.get_size(), Vector2(Lights.TEXTURE_PX, Lights.TEXTURE_PX), "a light's texture, so its reach is counted as every light's")
	var spill := Lights.spill().get_image()
	var half := Lights.TEXTURE_PX / 2
	var below := spill.get_pixel(half, half + half / 4).a
	var far := spill.get_pixel(half, Lights.TEXTURE_PX - 4).a
	var beside := spill.get_pixel(Lights.TEXTURE_PX / 16, half + half / 4).a
	var above := spill.get_pixel(half, half / 3).a
	assert_gt(below, 0.3, "bright on the ground just below the window")
	assert_lt(far, below / 4.0, "fading as it goes")
	assert_lt(beside, 0.05, "the window's width, not a ball of light round it")
	assert_lt(above, 0.05, "not up over the roof")
	# The day through a room's window slants down the floor as it goes.
	var shaft := Lights.shaft().get_image()
	var row := half + half / 2
	var weight := 0.0
	var sum := 0.0
	for x in Lights.TEXTURE_PX:
		weight += shaft.get_pixel(x, row).a
		sum += shaft.get_pixel(x, row).a * x
	assert_gt(sum / weight, half + 8.0, "leaning away from the sun")
	assert_eq(shaft.get_pixel(half, half / 2).a, 0.0, "nothing up the wall")


func test_the_day_through_a_window_follows_the_sky() -> void:
	var sun := Lights.daylight(Vector2.ZERO, 64.0, Lights.SUN, Lights.SUN_ENERGY, Lights.shaft())
	autofree(sun)
	assert_true(sun.get_meta("by_day", false), "the rig brings it up by day")
	assert_true(sun.is_in_group("lights"))
	assert_eq(sun.texture, Lights.shaft())
	assert_gt(Lights.darkness(Lights.INDOOR_DAY), 0.1, "a room by day a little dim, so the day pools in it")
	assert_gt(Lights.darkness(Lights.INDOOR_NIGHT), 0.85, "and dark at night but for its candles")


func test_lianes_observatory_keeps_the_stars() -> void:
	var map := MapData.load_tiered("observatory", [], 1)
	var plan := RoomArt.plan("observatory", map.grid)
	for piece: String in ["telescope", "star_chart", "globe"]:
		var there: Array = plan["pieces"].filter(func(laid: Dictionary) -> bool: return laid["name"] == piece)
		assert_eq(there.size(), 1, "the %s" % piece)
		if piece == "star_chart":
			assert_eq(there[0]["way"], "hung", "the chart hangs on the back wall")
		else:
			assert_has(plan["blocked"], there[0]["cells"].position, "the %s stands in the way" % piece)


func test_a_rooms_dust_floats_over_its_floor() -> void:
	var map := MapData.load_tiered("observatory", [], 1)
	var floor := Motes.room_rect(map)
	assert_eq(floor, Rect2(32, 32, 256, 144), "the room's cells, door row and all, not the dark round them")
	for cell: Vector2i in map.grid:
		var inside := floor.has_point(Vector2(cell * MapView.TILE) + Vector2.ONE * 8.0)
		if map.grid[cell] != "wall":
			assert_true(inside, "%s" % cell)
	assert_eq(Motes.room_rect(MapData.new()), Rect2(), "nothing over no room")


## `map_id` drawn as a door draws it, in the tree.
func _view(map: MapData) -> MapView:
	var root := Node2D.new()
	add_child_autofree(root)
	var actors := Node2D.new()
	root.add_child(actors)
	var view := MapView.new(map, actors)
	view.plan(map.spawn)
	view.build(root)
	return view


func test_a_rooms_windows_and_candles() -> void:
	GameState.world.steps = 0.2 * DayNight.DAY_CYCLE_STEPS
	var view := _view(MapData.load_tiered("town_inn", [], 1))
	var windows: Array = view.room["pieces"].filter(func(piece: Dictionary) -> bool: return WorldArt.about(piece["family"], piece["name"]).has("panes"))
	assert_gt(windows.size(), 0)
	assert_eq(view.beams.size(), windows.size(), "the day in through every window")
	assert_eq(view.day_glows.size(), windows.size(), "every window's glass full of the sky")
	assert_gt(view.flames.size(), 0, "the inn's candles")
	for flame: Node2D in view.flames:
		assert_false(flame.visible, "out by day")
		assert_true(flame.get_meta("light") is PointLight2D, "each warms the floor round it")
	view.set_night(true)
	for pane: Node2D in view.day_glows:
		assert_false(pane.visible, "no day in the glass at night")
	for flame: Node2D in view.flames:
		assert_true(flame.visible, "lit at night")


func test_a_lit_window_is_its_glass_not_an_orb() -> void:
	GameState.world.steps = 0.75 * DayNight.DAY_CYCLE_STEPS
	GameState.progression.prologue = Prologue.DONE
	GameState.settlement.town_tier = Town.MAX_TIER
	GameState.settlement.projects.assign(Town.projects_through(Town.MAX_TIER))
	var view := _view(MapData.load_tiered("town", Town.projects_through(Town.MAX_TIER), 1))
	var shining := 0
	for rect: Rect2i in view.houses:
		var root: Node2D = view.houses[rect]
		var panes := root.get_children().filter(func(part: Node) -> bool: return view.panes.has(part))
		assert_gt(panes.size(), 0, "the house at %s has its windows lit" % rect)
		shining += panes.size()
		for pane: Sprite2D in panes:
			assert_true(pane.texture is AtlasTexture, "a window's own glass, of its house's night picture")
			assert_lt(pane.texture.get_size().x, rect.size.x * MapView.TILE * 0.75, "a window or a row of them, not the house")
			if pane.has_meta("light"):
				var light: PointLight2D = pane.get_meta("light")
				assert_eq(light.texture, Lights.spill(), "its light thrown on the ground below it")
				assert_eq(light.position.y, float(rect.end.y * MapView.TILE), "from the foot of the wall")
	var walls: Array = view.panes.filter(func(pane: Node) -> bool: return (pane.texture as AtlasTexture).atlas == WorldArt.texture(Rampart.FAMILY, "tower", 0, true).atlas)
	assert_eq(view.panes.size(), shining + walls.size(), "and nothing else shines as a window but the wall's own, its slits, towers and gate")
	assert_false(walls.any(func(pane: Node) -> bool: return pane.has_meta("light")), "too high up to light the ground")
	# The map's lamps and what hangs among the hamlet's pieces (PIX-524).
	var hung: Array = view.hamlet["pieces"].filter(func(piece: Dictionary) -> bool: return piece.get("lamp", false))
	assert_eq(view.lamps.size(), view.outdoor_props["props"].filter(func(prop: Dictionary) -> bool: return prop["kind"] == "lamp").size() + hung.size(), "every lamp a lamp")
	# On a wall, that is: a yard over the river has its street lamp on a post.
	hung = hung.filter(func(piece: Dictionary) -> bool: return piece.get("wall", false))
	var looks := {}
	for lamp: Dictionary in view.lamps:
		for look: String in LampArt.LOOKS:
			if (lamp["unlit"] as Sprite2D).texture == LampArt.look(look)["cold"]:
				looks[look] = int(looks.get(look, 0)) + 1
	assert_eq(int(looks.get("bracket", 0)) + int(looks.get("bracket_left", 0)), hung.size(), "a lamp on a wall on its bracket")
	assert_gt(int(looks.get("post_left", 0)), 0, "the avenue's dragons look at one another")
	var grand := Yards.SQUARE_LAMPS.size() if GameState.town_tier() >= Yards.SQUARE_LAMPS_AGE else 0
	assert_eq(looks.get("double", 0), grand, "the square's corners a lantern either side, from the Town age")
	assert_eq(looks.values().reduce(func(sum: int, count: int) -> int: return sum + count, 0), view.lamps.size(), "every lamp in a look of its own")


## The street lamps a scene holds dark (the first lamp's night) come back,
## the nearest first, and none is left out of the nights after.
func test_lamps_held_dark_for_a_scene_all_come_back() -> void:
	GameState.progression.prologue = Prologue.DONE
	GameState.settlement.town_tier = Town.MAX_TIER
	GameState.settlement.projects.assign(Town.projects_through(Town.MAX_TIER))
	GameState.world.steps = 0.75 * DayNight.DAY_CYCLE_STEPS
	var view := _view(MapData.load_tiered("town", Town.projects_through(Town.MAX_TIER), 1))
	var burning := func() -> Array:
		return view.lamps.filter(func(lamp: Dictionary) -> bool:
			var light: Variant = lamp["glow"].get_meta("light") if lamp["glow"].has_meta("light") else null
			assert_eq(lamp["glow"].visible, lamp["flame"].visible, "a halo with its glass")
			assert_true(light == null or light.get_meta("unlit", false) != lamp["flame"].visible, "and a pool")
			return lamp["flame"].visible).map(func(lamp: Dictionary) -> Vector2i: return lamp["cell"])
	view.set_night(true)
	assert_eq(burning.call().size(), view.lamps.size())
	LightsLayer.light_lamps(view, 0)
	view.set_night(true)
	assert_eq(burning.call(), [], "held dark")
	LightsLayer.light_lamps(view, 2, FirstLamp.GATE)
	var pair: Array = burning.call()
	pair.sort()
	assert_eq(pair, [Vector2i(38, 4), Vector2i(42, 4)], "the gate's own two first")
	LightsLayer.light_lamps(view, view.lamps.size())
	assert_eq(burning.call().size(), view.lamps.size(), "none left dark")
	view.set_night(false)
	assert_eq(burning.call(), [], "out by day as ever")
	view.set_night(true)
	assert_eq(burning.call().size(), view.lamps.size(), "and lit the next night")


func test_a_pool_of_light_waits_for_its_glass() -> void:
	# PIX-526: at dusk a cold lamp's or a dark window's pool showed on the
	# ground; the evening's windows light one by one before the lamps.
	GameState.progression.prologue = Prologue.DONE
	GameState.settlement.town_tier = 3
	GameState.settlement.projects.assign(Town.projects_through(3))
	GameState.world.steps = 13.0 / 24.0 * DayNight.DAY_CYCLE_STEPS
	var view := _view(MapData.load_tiered("town", Town.projects_through(3), 1))
	var pools: Array = view.lamps.filter(func(lamp: Dictionary) -> bool: return is_instance_valid(lamp["glow"]) and (lamp["glow"] as Node).has_meta("light"))
	assert_gt(pools.size(), 0, "the street lamps throw pools")
	for lamp: Dictionary in pools:
		var light: Node = (lamp["glow"] as Node).get_meta("light")
		assert_true(light.get_meta("unlit", false), "no pool under a cold lamp at seven")
	var lit: Array = view.panes.filter(func(pane: Node2D) -> bool: return pane.visible)
	assert_between(lit.size(), 1, view.panes.size() - 1, "some windows lit at seven, not all")
	for pane: Node2D in view.panes:
		if pane.has_meta("light"):
			assert_eq((pane.get_meta("light") as Node).get_meta("unlit", false), not pane.visible, "a window's pool with its glass")
	GameState.world.steps = 0.75 * DayNight.DAY_CYCLE_STEPS
	view.set_night(true)
	for pane: Node2D in view.panes:
		assert_true(pane.visible, "every window lit at night")
	for glow: Node2D in view.night_glows:
		if glow.has_meta("light") and is_instance_valid(glow.get_meta("light")):
			assert_false((glow.get_meta("light") as Node).get_meta("unlit", false), "every pool with its light at night")
	GameState.world.steps = 0.25 * DayNight.DAY_CYCLE_STEPS
	view.set_night(false)
	for pane: Node2D in view.panes:
		assert_false(pane.visible, "no window lit by day")
	# A room's candles keep their pools as PIX-311 left them.
	var room := _view(MapData.load_tiered("town_inn", [], 1))
	room.set_night(true)
	room.set_night(false)
	for flame: Node2D in room.flames:
		assert_false((flame.get_meta("light") as Node).has_meta("unlit"), "a room's candles lit by their own dark")


## PIX-535: a waystation hut's window and the Mirefen stilt huts' lit all at
## once at 19:55, with the lamps. Each lights at its own minute of the
## evening, as the town's (DayNight.lit_before_night), and all by night.
func test_the_huts_windows_light_one_by_one_as_the_towns() -> void:
	GameState.progression.prologue = Prologue.DONE
	var kept_post := GameState.post
	GameState.post = PostState.new()
	var done := Town.done_projects(GameState.settlement)
	for place: String in Routes.places():
		if not Routes.station(place).is_empty():
			Routes.tally(GameState.post, place, "bram", Routes.station_at(place))
			done.append(String(Routes.station(place)["work"]))
	GameState.settlement.projects.assign(done)
	for map: String in [Routes.MAP, "mirefen"]:
		GameState.world.steps = 0.25 * DayNight.DAY_CYCLE_STEPS
		var view := _view(MapData.load_by_id(map))
		assert_gt(view.hut_glows.size(), 1, "%s: its huts' windows" % map)
		var minutes := {}
		for share: float in [0.25, 12.5 / 24.0, 13.0 / 24.0, 13.5 / 24.0, 13.8 / 24.0]:
			GameState.world.steps = share * DayNight.DAY_CYCLE_STEPS
			view.set_night(false)
			for glow: Node2D in view.hut_glows:
				var cell: Vector2i = glow.get_meta("cell")
				assert_eq(glow.visible, DayNight.lit_before_night(GameState.world.steps, cell), "%s %s at %.2f: lit from its own minute" % [map, cell, share])
				if glow.visible and not minutes.has(cell):
					minutes[cell] = share
		assert_gt(minutes.values().max(), minutes.values().min(), "%s: not all at once" % map)
		assert_true(view.hut_glows.all(func(glow: Node2D) -> bool: return glow.visible), "%s: all lit before the lamps" % map)
		view.set_night(true)
		assert_true(view.hut_glows.all(func(glow: Node2D) -> bool: return glow.visible), "%s: and through the night" % map)
	GameState.post = kept_post


## The square's paper lanterns light with the evening, before the night, and
## go out with the street lamps: the first lamp's scene holds them all dark,
## then gives them back, and Aske puts them out for good - but not Iva's tent,
## where the hero is healed that night.
func test_a_garlands_lanterns_go_with_the_street_lamps() -> void:
	GameState.progression.prologue = Prologue.DONE
	GameState.settlement.town_tier = Town.MAX_TIER
	GameState.settlement.projects.assign(Town.projects_through(Town.MAX_TIER))
	GameState.world.steps = 0.25 * DayNight.DAY_CYCLE_STEPS
	var view := _view(MapData.load_tiered("town", Town.projects_through(Town.MAX_TIER), 1))
	CampsLayer.pitch_tent(view, Bells.cell(Bells.job("heal", ["settler_iva"], Town.MAX_TIER)["tent"]))
	var tent := view.hut_glows.filter(func(glow: Node2D) -> bool: return not glow.has_meta("candle"))
	assert_gt(tent.size(), 0, "Iva's tent glows")
	var lit := func(night: bool) -> int:
		view.set_night(night)
		return view.hut_glows.filter(func(glow: Node2D) -> bool: return glow.visible and glow not in tent).size()
	var all := view.hut_glows.size() - tent.size()
	assert_gt(all, 4, "the City's garlands hang lanterns all year")
	assert_eq(lit.call(false), 0, "cold by day")
	GameState.world.steps = 13.8 / 24.0 * DayNight.DAY_CYCLE_STEPS
	assert_eq(lit.call(false), all, "lit before the night")
	GameState.world.steps = 0.75 * DayNight.DAY_CYCLE_STEPS
	assert_eq(lit.call(true), all, "and through it")
	LightsLayer.light_lamps(view, 0)
	assert_eq(lit.call(true), 0, "held dark with the lamps")
	LightsLayer.light_lamps(view, view.lamps.size())
	assert_eq(lit.call(true), all, "and back with them")
	LightsLayer.lamps_out(view)
	assert_eq(lit.call(true), 0, "put out with them")
	assert_true(tent.all(func(glow: Node2D) -> bool: return glow.visible), "Iva's tent still lit")


## PIX-535: on the Night of Ash the empty hall's hearth and candles still
## burnt. Out that night, their mouths and wicks cold (PIX-543); the next day
## they burn again.
func test_the_halls_fires_are_out_on_the_night_of_ash() -> void:
	GameState.progression.prologue = 6
	var ash := _view(MapData.load_tiered("town_hall", [], 1))
	assert_eq(_burning(ash), 0, "no hearth, no candle in the empty hall")
	assert_eq(ash.props.find_children("*", "PointLight2D", true, false).size(), ash.beams.size(), "and no light but the windows'")
	var cold := _glows(ash).filter(func(glow: Node2D) -> bool: return glow.self_modulate == RoomsLayer.COLD)
	var fires := (ash.room["pieces"] as Array).filter(func(piece: Dictionary) -> bool: return WorldArt.about(piece["family"], piece["name"]).has("flame"))
	assert_gt(fires.size(), 3, "a hearth, the desk's candle and the candelabra")
	assert_eq(cold.size(), fires.size(), "every one of them drawn cold")
	GameState.progression.prologue = Prologue.DONE
	assert_gt(_burning(_view(MapData.load_tiered("town_hall", [], 1))), 1, "the next day they burn again")
	GameState.progression.prologue = 6
	assert_gt(_burning(_view(MapData.load_tiered("town_inn", [], 1))), 0, "Sela's hearth burns that night")


## Morvax's forge is as his story has it: the iron ran out and no fire burns
## in it; he works by his candles.
func test_morvaxs_forge_is_cold() -> void:
	var view := _view(MapData.load_tiered("morvax_forge", [], 1))
	var cold := _glows(view).filter(func(glow: Node2D) -> bool: return glow.self_modulate == RoomsLayer.COLD)
	assert_eq(cold.size(), 1, "its forge")
	assert_gt(view.flames.size(), 1, "and candles")


## What holds a flame stays whole when the hero stands behind it: seen through,
## it left its candles hanging in the air. But a post, which would hide them
## whole, and is seen through with its lantern on (RoomsLayer).
func test_no_flame_without_its_candle() -> void:
	for id: String in RoomArt.ROOMS:
		var view := _view(MapData.load_tiered(id, [], 1))
		var posts := (view.room["pieces"] as Array).filter(func(piece: Dictionary) -> bool: return String(piece["name"]).begins_with("post_")).map(func(piece: Dictionary) -> Vector2: return piece["foot"])
		var burning := _glows(view).filter(func(glow: Node2D) -> bool: return glow.material == Lights.unshaded() and (glow.get_parent() as Node2D).position not in posts)
		assert_gt(burning.size(), 0, id)
		for glow: Node2D in burning:
			var stands: Node2D = glow.get_parent().get_child(0)
			assert_ne(stands.material, MapLayer.see_through_material(), "%s at %s" % [id, stands.global_position])


## The fires that burn in a room: hearths and pots playing, candles.
func _burning(view: MapView) -> int:
	return view.actors.find_children("*", "AnimatedSprite2D", true, false).filter(func(fire: AnimatedSprite2D) -> bool: return fire.is_playing()).size() + view.flames.size()


## Every piece drawn over another: what shines of it.
func _glows(view: MapView) -> Array:
	return view.actors.find_children("*", "Node2D", true, false) + view.props.find_children("*", "Node2D", true, false)


## A row of LampArt.ARMS with no lamp in it any more hangs nothing.
func test_every_arm_holds_a_lamp() -> void:
	for id: String in LampArt.ARMS:
		var grid := MapData.load_by_id(id).grid
		var rows := grid.keys().filter(func(cell: Vector2i) -> bool: return grid[cell] == "lamp").map(func(cell: Vector2i) -> int: return cell.y)
		for row: int in LampArt.ARMS[id]:
			assert_has(rows, row, "%s: a lamp stands in row %d" % [id, row])
			for side: String in ["", "_left"]:
				assert_has(LampArt.LOOKS, LampArt.ARMS[id][row] + side, "%s, drawn both ways" % LampArt.ARMS[id][row])
