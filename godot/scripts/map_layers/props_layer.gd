class_name PropsLayer
extends MapLayer
## areas: town rooms travel +town-age*
## What stands outdoors where the map says so, the street lamps among it
## (PunyProps, LampArt, PIX-163, PIX-311): MapView's `decor_props` units, and
## the lamps lit at night (PIX-359).

## The props drawn a unit (Slicer): a handful.
const PROPS_A_UNIT := 16


## The standing props, a handful a unit.
func build(view: MapView, slices: Slicer) -> void:
	var standing: Array = view.outdoor_props["props"]
	slices.add_each("decor_props", ceili(standing.size() / float(PROPS_A_UNIT)), func(i: int) -> void:
		for prop: Dictionary in standing.slice(i * PROPS_A_UNIT, (i + 1) * PROPS_A_UNIT):
			add_puny_prop(view, prop))


## The street lamps' glass lit from dusk's end to dawn, cold by day; a lamp
## put out stays out (MapView.lamps_out).
func set_night(view: MapView, night: bool) -> void:
	for lamp: Dictionary in view.lamps:
		if is_instance_valid(lamp["flame"]) and not lamp.get("out", false):
			lamp["flame"].visible = night


## One of the map's props among the actors (PunyProps): sorted on the bottom
## of its foot, so the hero passes behind it from the north and in front from
## the south, with a body exactly where the foot is.
static func add_puny_prop(view: MapView, prop: Dictionary) -> Node2D:
	var foot: Rect2 = prop["foot"]
	var sort_y := foot.end.y if foot.has_area() else float(TILE)
	var root := Node2D.new()
	root.position = Vector2(prop["cell"] * TILE) + Vector2(0, sort_y)
	root.add_to_group("decor")
	var kind: String = prop["kind"]
	if kind == "lamp":
		_add_lamp_post(view, root, prop["cell"], sort_y)
	else:
		# A barrel's and a crate's as the settlement keeps them (Hamlet.store),
		# its picture up the cell with the folk's (PunyProps.STORE_RISE).
		var stored := kind in ["barrel", "crate"]
		var art := in_snow(view, prop["cell"], Hamlet.store(view.data.id, kind, prop["cell"]) if stored else prop["art"])
		var rise := PunyProps.STORE_RISE if stored else 0
		var still := stand_thing(root, art, Vector2(HamletArt.cells_wide(art) * TILE / 2.0, sort_y - rise) - Vector2(0, sort_y))
		if kind == "fountain":
			_light_fountain(view, root, still, prop["cell"])
		elif WorldArt.about("things", art).has("flame"):
			_burn(view, root, still, art)
		# A run of fence's posts would lay a dark band, so it casts none.
		if kind != "fence":
			ShadowsLayer.cast_art(view, art, Vector2(prop["cell"] * TILE) + Vector2(0, sort_y - rise))
	# A lamp hung on a wall stands on nothing (PIX-524).
	if foot.has_area() and not (prop["kind"] == "lamp" and on_wall(view, prop["cell"])):
		var body := StaticBody2D.new()
		# The foot first: the night's shadows are cast from a body's first
		# box (NightShadowsLayer._foot), never from the well's roof over it.
		for box: Rect2 in [foot, prop.get("roof", Rect2())]:
			if not box.has_area():
				continue
			var shape := CollisionShape2D.new()
			var rect := RectangleShape2D.new()
			rect.size = box.size
			shape.shape = rect
			shape.position = box.get_center() - Vector2(0, sort_y)
			body.add_child(shape)
		root.add_child(body)
	view.actors.add_child(root)
	view.prop_nodes[prop["cell"]] = root
	return root


## `art` as it stands on `cell`: under last night's snow where snow lies and
## our hand drew it so.
static func in_snow(view: MapView, cell: Vector2i, art: String) -> String:
	return art + "_snow" if WorldArt.has("things", art + "_snow") and snowy(view, cell) else art


## Whether snow lies on `cell`: a snowfield's, or what blew off one.
static func snowy(view: MapView, cell: Vector2i) -> bool:
	return view.data.id in PunyTerrain.SNOWFIELDS or PunyTerrain.snows_on(view.data.id, cell)


## `art`, one of our own things, on `root` with its foot at `at`: its frames
## played (the fountain's jet, the flag), its cloth in the wind (`sway`), and
## seen through round the hero it stands over when it is taller than they are.
## What has no picture there yet (a mine's coal) is HamletArt's rows, on theirs.
static func stand_thing(root: Node2D, art: String, at: Vector2) -> Node2D:
	if not HamletArt.ours(art):
		var rows := Sprite2D.new()
		rows.texture = HamletArt.texture(art)
		rows.centered = false
		rows.position = at - Vector2(HamletArt.size(art).x / 2.0, HamletArt.size(art).y)
		root.add_child(rows)
		return rows
	var said := WorldArt.about("things", art)
	var still: Node2D
	if int(said["frames"]) > 1:
		var moving := AnimatedSprite2D.new()
		moving.sprite_frames = WorldArt.frames("things", art, THING_FPS)
		moving.centered = false
		moving.offset = -WorldArt.foot("things", art)
		# Each on its own beat; still with Reduce motion.
		moving.frame = absi(hash(root.position)) % int(said["frames"])
		if not GameState.settings.reduce_motion:
			moving.play()
		still = moving
	else:
		still = WorldArt.sprite("things", art)
	still.position = at
	root.add_child(still)
	if said.has("sway"):
		sway_thing(still, art)
	elif WorldArt.size("things", art).y > SEEN_OVER:
		still.material = see_through_material()
	return still


## How fast a thing's frames play, and how tall one may be and never hide the
## hero behind it.
const THING_FPS := 7.0
const SEEN_OVER := 24


## The square's fountain lit at night (PIX-382 step 3: the plaza was the
## darkest place in the City): what shines of its water drawn again over the
## dark, the stone left to the night, and the water's cold light on the paving
## round the basin.
static func _light_fountain(view: MapView, root: Node2D, basin: Node2D, cell: Vector2i) -> void:
	var lit := AnimatedSprite2D.new()
	lit.sprite_frames = WorldArt.frames("things", "fountain", THING_FPS, true)
	lit.centered = false
	lit.offset = -WorldArt.foot("things", "fountain")
	lit.position = basin.position
	lit.material = Lights.unshaded()
	lit.visible = false
	if basin is AnimatedSprite2D:
		lit.frame = (basin as AnimatedSprite2D).frame
	lit.play()
	root.add_child(lit)
	view.night_glows.append(lit)
	var light := Lights.make(Vector2(cell * TILE) + FOUNTAIN_POOL, FOUNTAIN_REACH, Lights.ICE, FOUNTAIN_ENERGY)
	view.props.add_child(light)
	lit.set_meta("light", light)
	lit.tree_exiting.connect(light.queue_free)


## A thing's small flame at night (a shrine's candle): what shines of it over
## the dark and a halo round it, no light of its own.
static func _burn(view: MapView, root: Node2D, still: Node2D, art: String) -> void:
	var lit := WorldArt.sprite("things", art, true)
	lit.position = still.position
	lit.material = Lights.unshaded()
	lit.visible = false
	root.add_child(lit)
	view.night_glows.append(lit)
	view._add_halo(root.position + still.position - WorldArt.foot("things", art) + HamletArt.shine_at(art), CANDLE_HALO, MapView.LAMP_HALO_PEAK)


const CANDLE_HALO := 7


## Where the fountain's light pools, from its cell's corner (the basin's
## middle), how far and how bright: about a lamp's, a little dimmer.
const FOUNTAIN_POOL := Vector2(16, 18)
const FOUNTAIN_REACH := 64.0
const FOUNTAIN_ENERGY := 0.34


## A street lamp (PIX-311: a cold torch read as a bug on the road by day):
## a post with its lantern (LampArt), its foot on the bottom of the cell;
## at night its glass lit (the dark doesn't touch it), a soft halo round
## the glass and its light pooled on the ground about its foot. In its look
## (PIX-524, `look_of`): at the square's corners a lantern either side of a
## taller post, a halo round each and one light, so the budget holds; hung
## on a house's wall by its corner, a lantern on a bracket, its halo alone
## as the keepers' door lanterns have (test_night_light), no shadow on the
## ground.
static func _add_lamp_post(view: MapView, root: Node2D, cell: Vector2i, sort_y: float) -> void:
	var look := look_of(view, cell)
	var hung := look.begins_with("bracket")
	var drawn := LampArt.look(look, snowy(view, cell))
	var foot: Vector2 = drawn["foot"]
	var bottom := Vector2(TILE / 2.0, TILE - sort_y - (WALL_RISE if hung else 0))
	var post := Sprite2D.new()
	post.texture = drawn["cold"]
	post.centered = false
	post.offset = -foot
	post.position = bottom
	# Domed, never rimmed by its own pool (PIX-531).
	post.material = Relief.lamp_post()
	root.add_child(post)
	var flame := AnimatedSprite2D.new()
	flame.sprite_frames = drawn["lit"]
	flame.material = Lights.unshaded()
	flame.centered = false
	flame.offset = -foot
	flame.position = bottom
	flame.play()
	# Each lamp flickers on its own beat.
	flame.frame = absi(hash(cell)) % flame.sprite_frames.get_frame_count("default")
	root.add_child(flame)
	var halo: Sprite2D
	for glass: Vector2 in drawn["halos"]:
		var one := view._add_halo(root.position + bottom - foot + glass, MapView.LAMP_HALO - (3 if hung else 0), MapView.LAMP_HALO_PEAK)
		if not view.house_style.get("snow", false):
			one.material = Lights.lamp_halo()
		if halo == null:
			halo = one
		else:
			# Put out with the first (MapView.lamps_out), at its z, not on
			# top of the first's (over the smoke and embers).
			one.reparent(halo)
			one.z_as_relative = false
	view.lamps.append({"flame": flame, "unlit": post, "glow": halo, "cell": cell})
	if hung:
		return
	var light := Lights.make(Vector2(cell * TILE) + MapView.LAMP_POOL, MapView.LAMP_REACH, Lights.LAMP, Lights.LAMP_ENERGY, true)
	view.props.add_child(light)
	halo.tree_exiting.connect(light.queue_free)
	halo.set_meta("light", light)
	lamp_shadow(view, cell, WorldArt.size("things", LampArt.LOOKS[look]).y)


## How the lamp on `cell` looks (LampArt.LOOKS, PIX-524): hung on a house's
## wall (Yards' corner lamps), on a bracket; at the town square's corners
## (Yards.SQUARE_LAMPS) from the Town age, a lantern either side; elsewhere
## the street lamp. A lamp on a wall looks away from its house, those either
## side of a road at one another, and two at a door, a step apart, away
## from it.
static func look_of(view: MapView, cell: Vector2i) -> String:
	if on_wall(view, cell):
		return "bracket" if on_wall(view, cell + Vector2i.LEFT) else "bracket_left"
	if view.data.id == "town" and cell in Yards.SQUARE_LAMPS and GameState.town_tier() >= Yards.SQUARE_LAMPS_AGE:
		return "double"
	if view.data.tile_at(cell + Vector2i.RIGHT * 2) == "lamp":
		return "post_left"
	var way_left := _way_by(view, cell, Vector2i.LEFT) and not _way_by(view, cell, Vector2i.RIGHT)
	return "post_left" if way_left and view.data.tile_at(cell + Vector2i.LEFT * 2) != "lamp" else "post"


## Whether a road runs by `cell` on its `side`: within two cells, or a
## square's corner past it.
static func _way_by(view: MapView, cell: Vector2i, side: Vector2i) -> bool:
	return [side, side * 2, side + Vector2i.UP].any(func(off: Vector2i) -> bool: return Hamlet.is_way(view.data.id, view.data.tile_at(cell + off)))


## Whether `cell` is a house's: its roof, or its front's walls and door.
static func on_wall(view: MapView, cell: Vector2i) -> bool:
	var tile := view.data.tile_at(cell)
	return tile.begins_with("roof") or tile.begins_with("door")


## How wide a lamp's shadow is: its post's foot and its lantern; and how far
## up its wall a lamp on a bracket hangs, over the door's lock.
const LAMP_SHADOW_WIDE := 6.0
const WALL_RISE := 10


## A lamp's shadow by day (PIX-449): a lamp `tall` pixels high stands in the
## middle of `cell`; the shadow is the post's, long and thin, the lantern at
## its end.
static func lamp_shadow(view: MapView, cell: Vector2i, tall: int) -> void:
	cast(view, Vector2(cell * TILE) + Vector2(TILE / 2.0, TILE - 1), LAMP_SHADOW_WIDE, tall - 4)
