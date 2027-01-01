class_name PropsLayer
extends MapLayer
## areas: town rooms travel +town-age*
## What stands outdoors where the map says so, the street lamps among it
## (MapProps, LampArt, PIX-163, PIX-311): MapView's `plan_props` and
## `decor_props` units, and the lamps lit at night (PIX-359).

## The props drawn a unit (Slicer): a handful.
const PROPS_A_UNIT := 16


func plan(view: MapView, slices: Slicer) -> void:
	slices.add("plan_props", func() -> void: _plan_props(view))


## Outdoors, the props stand where the web's did (MapProps): what they
## stand on blocks, even ground the web left open (the fountain's basin).
## The packs' camps and the town's boards, stalls and tent follow
## (CampsLayer.planning).
static func _plan_props(view: MapView) -> void:
	var outdoor := PunyTerrain.is_outdoor(view.data.grid)
	view.outdoor_props = KeptGround.props(view.data) if outdoor else {"props": [], "flat": {}, "drawn": {}}
	if not view.frames.is_empty():
		view.outdoor_props = HouseArt.unfenced(view.outdoor_props, view.frames)
	# The village past its gate brings its own (Skyline), on a copy: the plan is kept.
	if not view.skyline.is_empty():
		var own := view.outdoor_props
		view.outdoor_props = {"props": own["props"] + view.skyline["props"], "flat": own["flat"].merged(view.skyline["flat"]), "drawn": own["drawn"].merged(view.skyline["drawn"])}
	view.data.covered = {}
	for prop: Dictionary in view.outdoor_props["props"]:
		if (prop["foot"] as Rect2).has_area():
			for cell: Vector2i in prop["covers"]:
				view.data.covered[cell] = true
	# The gatehouse's towers stand a cell above the wall: nothing grows or
	# walks there.
	if not view.rampart.get("covers", []).is_empty():
		# The props' plan may be kept for the session (KeptGround.props):
		# added to on a copy of its own.
		view.outdoor_props = view.outdoor_props.duplicate()
		view.outdoor_props["drawn"] = (view.outdoor_props["drawn"] as Dictionary).duplicate()
	for cell: Vector2i in view.rampart.get("covers", []):
		view.data.covered[cell] = true
		view.outdoor_props["drawn"][cell] = true


## The standing props, a handful a unit.
func build(view: MapView, slices: Slicer) -> void:
	var standing: Array = view.outdoor_props["props"]
	slices.add_each("decor_props", ceili(standing.size() / float(PROPS_A_UNIT)), func(i: int) -> void:
		for prop: Dictionary in standing.slice(i * PROPS_A_UNIT, (i + 1) * PROPS_A_UNIT):
			add_puny_prop(view, prop))


## The street lamps' glass lit from dusk's end to dawn, cold by day; a lamp
## put out stays out (LightsLayer.lamps_out).
func set_night(view: MapView, night: bool) -> void:
	for lamp: Dictionary in view.lamps:
		if is_instance_valid(lamp["flame"]) and not lamp.get("out", false):
			lamp["flame"].visible = night


## One of the map's props among the actors (MapProps): sorted on the bottom
## of its foot, so the hero passes behind it from the north and in front from
## the south, with a body exactly where the foot is.
static func add_puny_prop(view: MapView, prop: Dictionary) -> Node2D:
	var foot: Rect2 = prop["foot"]
	var sort_y := foot.end.y if foot.has_area() else float(TILE)
	var root := Node2D.new()
	root.position = Vector2(prop["cell"] * TILE) + Vector2(0, sort_y)
	root.add_to_group("decor")
	var kind: String = prop["kind"]
	var look := look_of(view, prop)
	if kind == "lamp":
		_add_lamp_post(view, root, prop["cell"], sort_y, look)
	else:
		# A barrel's and a crate's picture up the cell with the folk's
		# (MapProps.STORE_RISE).
		var art := in_snow(view, prop["cell"], look)
		var rise := MapProps.STORE_RISE if kind in STORED else 0
		var still := stand_thing(root, art, Vector2(HamletArt.cells_wide(art) * TILE / 2.0, sort_y - rise) - Vector2(0, sort_y))
		if kind == "fountain":
			_light_fountain(view, root, still, prop["cell"])
			_sink_scale(view, root, still)
		elif WorldArt.about(HamletArt.family(art), art).has("flame"):
			burn(view, root, still, art)
		# A run of fence's posts would lay a dark band, so it casts none.
		if kind != "fence":
			ShadowsLayer.cast_art(view, art, Vector2(prop["cell"] * TILE) + Vector2(0, sort_y - rise))
	if foot.has_area():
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
## the hero it stands over seen through it when it is taller than they are.
## What has no picture there yet (a mine's coal) is HamletArt's rows, on theirs.
static func stand_thing(root: Node2D, art: String, at: Vector2) -> Node2D:
	if not HamletArt.ours(art):
		var rows := Sprite2D.new()
		rows.texture = HamletArt.texture(art)
		rows.centered = false
		rows.position = at - Vector2(HamletArt.size(art).x / 2.0, HamletArt.size(art).y)
		root.add_child(rows)
		return rows
	var said := WorldArt.about(HamletArt.family(art), art)
	var still: Node2D
	if int(said["frames"]) > 1:
		var moving := AnimatedSprite2D.new()
		moving.sprite_frames = WorldArt.frames(HamletArt.family(art), art, THING_FPS)
		moving.centered = false
		moving.offset = -WorldArt.foot(HamletArt.family(art), art)
		# Each on its own beat; still with Reduce motion.
		moving.frame = absi(hash(root.position)) % int(said["frames"])
		if not GameState.settings.reduce_motion:
			moving.play()
		still = moving
	else:
		still = WorldArt.sprite(HamletArt.family(art), art)
		# A stall is sheeted over when nobody keeps it (Crowd.sheet).
		if WorldArt.has(HamletArt.family(art), art + "_shut"):
			still.set_meta(Crowd.STALLS, art)
			still.add_to_group(Crowd.STALLS)
	still.position = at
	root.add_child(still)
	if said.has("sway"):
		sway_thing(still, art, false, HamletArt.family(art))
	elif WorldArt.size(HamletArt.family(art), art).y > SEEN_OVER:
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


## Fafnyr's scale on the basin's floor, from the dawn he is free: under the water
## by day, its warmth over the dark by night. In the fountain's own pixels, so
## laid on the fountain's foot (`under`, tools/hand/story.py).
static func _sink_scale(view: MapView, root: Node2D, basin: Node2D) -> void:
	if not Bells.over(GameState.progression):
		return
	var under: Array = WorldArt.about("story", "scale_sunk")["under"]
	for lit: bool in [false, true]:
		var sunk := AnimatedSprite2D.new()
		sunk.name = "scale_lit" if lit else "scale"
		sunk.sprite_frames = WorldArt.frames("story", "scale_sunk", THING_FPS, lit)
		sunk.centered = false
		sunk.offset = -Vector2(under[0], under[1])
		sunk.position = basin.position
		if not GameState.settings.reduce_motion:
			sunk.play()
		if lit:
			sunk.material = Lights.unshaded()
			sunk.visible = false
			view.night_glows.append(sunk)
		root.add_child(sunk)


## A thing's small flames (a shrine's candle, a garland's paper lanterns): what
## shines of it over the dark, in the wind with it, and a halo round each, no
## light of their own. Lit of an evening as the huts' windows are, all of a
## garland's at once.
static func burn(view: MapView, root: Node2D, still: Node2D, art: String) -> void:
	var family := HamletArt.family(art)
	var lit := WorldArt.sprite(family, art, true)
	lit.position = still.position
	lit.material = Lights.unshaded()
	lit.visible = false
	root.add_child(lit)
	var glows: Array[Node2D] = [lit]
	var said := WorldArt.about(family, art)
	if said.has("sway"):
		sway_thing(lit, art, true, family)
	for flame: Array in said.get("flames", [said.get("flame")]):
		glows.append(LightsLayer.add_halo(view, root.position + still.position - WorldArt.foot(family, art) + Vector2(flame[0], flame[1]), CANDLE_HALO, LightsLayer.LAMP_HALO_PEAK))
	for glow in glows:
		glow.set_meta("cell", Vector2i(root.position / TILE))
		glow.set_meta("candle", true)
	view.hut_glows.append_array(glows)


const CANDLE_HALO := 7


## Where the fountain's light pools, from its cell's corner (the basin's
## middle), how far and how bright: about a lamp's, a little dimmer.
const FOUNTAIN_POOL := Vector2(8, 10)
const FOUNTAIN_REACH := 72.0
const FOUNTAIN_ENERGY := 0.34


## Where a street lamp's light pools, about its foot, from its cell's top left.
const LAMP_POOL := Vector2(8, 12)


## A street lamp (PIX-311: a cold torch read as a bug on the road by day):
## a post with its lantern (LampArt), its foot on the bottom of the cell;
## at night its glass lit (the dark doesn't touch it), a soft halo round
## the glass and its light pooled on the ground about its foot. In its look
## (PIX-524, `lamp_look`): at the square's corners a lantern either side of a
## taller post, a halo round each and one light, so the budget holds
## (test_night_light).
static func _add_lamp_post(view: MapView, root: Node2D, cell: Vector2i, sort_y: float, look: String) -> void:
	var drawn := LampArt.look(look, snowy(view, cell))
	var foot: Vector2 = drawn["foot"]
	var bottom := Vector2(TILE / 2.0, TILE - sort_y)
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
		var one := LightsLayer.add_halo(view, root.position + bottom - foot + glass, LightsLayer.LAMP_HALO, LightsLayer.LAMP_HALO_PEAK)
		if Hamlet.look_of(view.data.id) != "frost":
			one.material = Lights.lamp_halo()
		if halo == null:
			halo = one
		else:
			# Put out with the first (LightsLayer.lamps_out), at its z, not on
			# top of the first's (over the smoke and embers).
			one.reparent(halo)
			one.z_as_relative = false
	view.lamps.append({"flame": flame, "unlit": post, "glow": halo, "cell": cell})
	var light := Lights.make(Vector2(cell * TILE) + LAMP_POOL, LightsLayer.LAMP_REACH, Lights.LAMP, Lights.LAMP_ENERGY, true)
	view.props.add_child(light)
	halo.tree_exiting.connect(light.queue_free)
	halo.set_meta("light", light)
	lamp_shadow(view, cell, WorldArt.size("things", LampArt.LOOKS[look]).y)


## How the lamp on `cell` looks (LampArt.LOOKS, PIX-524): the town square's
## great one (Yards.SQUARE_LAMPS) from the Town age, a lantern either side;
## elsewhere the street lamp, on its arm (LampArt.ARMS). Those either side of
## a road look at one another, and two at a door, a step apart, away from it.
static func lamp_look(view: MapView, cell: Vector2i) -> String:
	if view.data.id == "town" and cell in Yards.SQUARE_LAMPS and GameState.town_tier() >= Yards.SQUARE_LAMPS_AGE:
		return "double"
	var arm: String = LampArt.ARMS.get(view.data.id, {}).get(cell.y, "post")
	if view.data.tile_at(cell + Vector2i.RIGHT * 2) == "lamp":
		return arm + "_left"
	var way_left := _way_by(view, cell, Vector2i.LEFT) and not _way_by(view, cell, Vector2i.RIGHT)
	return arm + "_left" if way_left and view.data.tile_at(cell + Vector2i.LEFT * 2) != "lamp" else arm


## Whether a road runs by `cell` on its `side`: within two cells, or a
## square's corner past it.
static func _way_by(view: MapView, cell: Vector2i, side: Vector2i) -> bool:
	return [side, side * 2, side + Vector2i.UP].any(func(off: Vector2i) -> bool: return Hamlet.is_way(view.data.id, view.data.tile_at(cell + off)))


## What a settlement keeps in its own way (Hamlet.store).
const STORED := ["barrel", "crate"]


## What `prop` looks like on this map: a lamp its LampArt.LOOKS, a barrel or a
## crate as the settlement keeps them, anything else its picture. One seen past
## the village's gate carries the town's own answer (Skyline).
static func look_of(view: MapView, prop: Dictionary) -> String:
	if prop.has("look"):
		return prop["look"]
	if prop["kind"] == "lamp":
		return lamp_look(view, prop["cell"])
	return Hamlet.store(view.data.id, prop["kind"], prop["cell"]) if prop["kind"] in STORED else prop["art"]


## How wide a lamp's shadow is: its post's foot and its lantern.
const LAMP_SHADOW_WIDE := 6.0


## A lamp's shadow by day (PIX-449): a lamp `tall` pixels high stands in the
## middle of `cell`; the shadow is the post's, long and thin, the lantern at
## its end.
static func lamp_shadow(view: MapView, cell: Vector2i, tall: int) -> void:
	cast(view, Vector2(cell * TILE) + Vector2(TILE / 2.0, TILE - 1), LAMP_SHADOW_WIDE, tall - 4)
