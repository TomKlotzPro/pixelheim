class_name RoomsLayer
extends MapLayer
## areas: town rooms travel +town-age*
## Inside, the rooms drawn by our own hand (RoomArt): the room planned, the
## hero's house as its improvements have it (PIX-628), its shell, rugs and
## what hangs on its walls on the ground, then its furniture among the actors,
## each piece by its foot, with its fires, candles and windows; MapView's
## `plan_room` and `ground_room` units (PIX-359).

## How fast a hearth's fire plays.
const FIRE_FPS := 8.0
## A glass of brew's or a boiling pot's light round it.
const BREW := Color(0.62, 1.0, 0.55)
## What burns by day too, its fire seen whatever the light: a hearth or a
## forge warms the whole room, a still's or a pot's fire the floor before it,
## this far.
const HEARTHS := ["hearth", "hearth_home", "hearth_great", "hearth_hall", "hearth_chamber", "hearth_kitchen_0", "hearth_kitchen_1", "hearth_kitchen_2", "forge_hearth", "coal_bed"]
const POTS := {"cauldron": BREW, "cauldron_arbour": BREW, "cauldron_2": Lights.FIRE, "still": Lights.FIRE, "slab_warm": Lights.FIRE, "gift_ore": Lights.FIRE, "gift_ice": Lights.ICE}
const POT_REACH := 40.0
## The same for a piece whose picture says it `burns`: as a hearth, or as a pot by the colour of its light.
const BURNS := {"hearth": Lights.FIRE, "fire": Lights.FIRE, "brew": BREW, "ice": Lights.ICE}
## What of them burns, to be let down for the night (SleepScene).
const FIRES := &"fires"
## How far the day through a window lies on the floor (Lights.shaft).
const SUN_REACH := 64.0
## Through the castle's stained glass, further: it is the picture of the glass.
const STAINED_REACH := 104.0
const MOON_ENERGY := 0.5
## A fire gone out (PIX-543): what glowed of it, dark as the mouth round it.
const COLD := Color(0.13, 0.1, 0.17)
## The short shade a piece throws on the floor, down and to its right, as the
## light from the upper left has it: how much of the piece throws it, how far
## it leans and how flat it lies.
const SHADE_HIGH := 22
const SHADE_LEAN := 0.45
const SHADE_FLAT := 0.18
const SHADE := Color(0.12, 0.08, 0.17, 0.3)

static var _shades := {}


## The room planned.
func plan(view: MapView, slices: Slicer) -> void:
	slices.add("plan_room", func() -> void: _plan_room(view))


## A room's shell and what lies on its floor and hangs on its walls, in the
## ground's slot.
func build(view: MapView, slices: Slicer) -> void:
	if not view.room.is_empty():
		slices.add("ground_room", func() -> void: view.ground_root(_build_room(view, view.data)))


## What the furniture stands on blocks.
static func _plan_room(view: MapView) -> void:
	if not RoomArt.is_room(view.data.id):
		return
	# The hero's house as its improvements have it (PIX-628): a fixture not
	# yet bought is open floor.
	var steps: Dictionary = GameState.household.improvements() if RoomArt.at_home(view.data.id) else {}
	if RoomArt.at_home(view.data.id):
		RoomArt.unbuilt(view.data.grid, steps)
	view.room = RoomArt.plan(view.data.id + view.data.variant, view.data.grid, steps.merged(Standing.laid(view.data.id, GameState)).merged(FourGifts.laid(view.data.id, GameState)).merged(BanquetHall.laid(view.data.id, GameState)).merged(SniktDinner.laid(view.data.id, GameState)).merged(BankScreen.laid(view.data.id)).merged(Tales.laid(GameState.progression.story_seen)), Letters.shut_on(view.data.id, GameState.progression))
	LetterFrames.fill(view.room["pieces"], GameState.progression)
	for cell: Vector2i in view.room["blocked"]:
		view.data.grid[cell] = "wall"


## The dark beyond the room, its shell, then what lies on the floor and what
## hangs on the walls; the ice cave's stair frosts the floor round it.
static func _build_room(view: MapView, data: MapData) -> Node2D:
	var root := Node2D.new()
	root.add_child(MapView.dark_beyond(data))
	# A room under the ground has none round it (the Night Guard's den).
	if not (view.room["yard"] as Dictionary).is_empty():
		root.add_child(_yard(view, data))
	var frost := _stair_frost(view, data, root)
	_lay_shell(root, view.room, frost)
	for way: String in ["flat", "hung"]:
		for piece: Dictionary in view.room["pieces"]:
			if piece["way"] != way or FourGifts.still_to_come(piece, GameState):
				continue
			var set_down := Node2D.new()
			set_down.position = piece["foot"]
			root.add_child(set_down)
			var still := draw_piece(set_down, piece)
			if way == "flat" and frost != null:
				still.material = frost if piece["name"] != "stairwell" else _iced(frost)
			_hang(set_down, piece)
	var sheets := {}
	for piece: Dictionary in view.room["pieces"]:
		if piece["way"] == "stands" and not FourGifts.still_to_come(piece, GameState):
			_shade(root, piece, sheets)
	return root


## `piece` of the room's plan that was still to come (FourGifts), put in its
## place while one looks: on the wall, or on the floor with its shade and light.
static func set_down(view: MapView, piece: Dictionary) -> void:
	if piece["way"] == "stands":
		_shade(view.under, piece, {})
		_furnish(view, piece)
	else:
		var hung := Node2D.new()
		hung.position = piece["foot"]
		view.under.add_child(hung)
		draw_piece(hung, piece)
	# As MapView dresses its whole drawing: the lamps leave a bare piece near black.
	Relief.dress(view.under, false)
	Relief.dress(view.stand)


## The ground round the room (RoomYard), its things standing there by their feet,
## each with its shade on it.
static func _yard(view: MapView, data: MapData) -> RoomYard:
	var plan: Dictionary = view.room["yard"]
	view.yard = RoomYard.round_room(data.size, plan, int(Homes.of(data.id).get("corners", 0)))
	var things := Node2D.new()
	var sheets := {}
	var pieces: Array = (plan.get("things", []) as Array).map(func(line: Array) -> Dictionary:
		return {"name": line[0], "family": RoomYard.family(line[0]), "foot": Vector2(float(line[1]), float(line[2])) * TILE})
	pieces.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["foot"].y < b["foot"].y)
	for piece: Dictionary in pieces:
		_shade(things, piece, sheets)
	for piece: Dictionary in pieces:
		var root := Node2D.new()
		root.position = piece["foot"]
		things.add_child(root)
		var drawn := draw_piece(root, piece)
		drawn.light_mask = Lights.YARD
		if drawn is Sprite2D and plan["land"] == "grass":  # it lies in the year, which stops at the room's walls
			var look := (drawn as Sprite2D).texture.duplicate() as AtlasTexture
			look.region.position.x += WorldArt.season_px(look.atlas, piece["foot"], Seasons.now(GameState))
			(drawn as Sprite2D).texture = look
	view.yard.stand(things)
	view.yard.tended = not untended(view)
	return view.yard


## The stair itself in its `frost`: its kerb and its steps gone cold, no rime
## over them, so the way down reads.
static func _iced(frost: ShaderMaterial) -> ShaderMaterial:
	var kerb := frost.duplicate() as ShaderMaterial
	kerb.set_shader_parameter("stair_half", float(TILE))
	return kerb


## The room's shell, a row above its cells (the back wall's coping), in blocks
## no wider than a tile layer's: a canvas item takes only so many lights
## (Lights.PER_ITEM), and a room's candles are many.
static func _lay_shell(root: Node2D, room: Dictionary, frost: ShaderMaterial) -> void:
	var family := RoomArt.shells(room)
	var whole := WorldArt.texture(family, room["shell"])
	var size := WorldArt.size(family, room["shell"])
	var block := MapView.LIGHT_BLOCK * TILE
	for y in range(0, size.y, block):
		for x in range(0, size.x, block):
			var part := Sprite2D.new()
			part.texture = whole.atlas
			part.region_enabled = true
			part.region_rect = Rect2(whole.region.position + Vector2(x, y), Vector2(mini(block, size.x - x), mini(block, size.y - y)))
			part.centered = false
			part.position = Vector2(x, y - TILE)
			part.material = frost
			root.add_child(part)


## `piece`'s picture on `root`, which is at its foot, its fire playing.
static func draw_piece(root: Node2D, piece: Dictionary, lit := false) -> Node2D:
	var family: String = piece["family"]
	var name: String = piece["name"]
	if int(WorldArt.about(family, name)["frames"]) == 1:
		var still := WorldArt.sprite(family, name, lit)
		root.add_child(still)
		return still
	var moving := AnimatedSprite2D.new()
	moving.sprite_frames = WorldArt.frames(family, name, float(WorldArt.about(family, name).get("fps", FIRE_FPS)), lit)
	moving.centered = false
	moving.offset = -WorldArt.foot(family, name)
	# Each on its own beat, its glow on the same; still with Reduce motion.
	moving.frame = absi(hash(root.position)) % int(WorldArt.about(family, name)["frames"])
	if not GameState.settings.reduce_motion:
		moving.play()
	root.add_child(moving)
	return moving


## The shade `piece` throws on the floor, drawn from its picture the first time
## it stands anywhere; `sheets` keeps the families' own, each read back from the
## card once a room.
static func _shade(root: Node2D, piece: Dictionary, sheets: Dictionary) -> void:
	var key := "%s/%s" % [piece["family"], piece["name"]]
	if not _shades.has(key):
		var whole := WorldArt.texture(piece["family"], piece["name"])
		if not sheets.has(piece["family"]):
			sheets[piece["family"]] = whole.atlas.get_image()
		var picture: Image = (sheets[piece["family"]] as Image).get_region(Rect2i(whole.region))
		var wide := picture.get_width()
		var foot := picture.get_used_rect().end.y - 1
		var image := Image.create(wide + ceili(SHADE_HIGH * SHADE_LEAN), ceili(SHADE_HIGH * SHADE_FLAT) + 1, false, Image.FORMAT_RGBA8)
		for up in mini(SHADE_HIGH, foot) + 1:
			for x in wide:
				if picture.get_pixel(x, foot - up).a > 0.5:
					image.set_pixel(x + int(up * SHADE_LEAN), image.get_height() - 1 - int(up * SHADE_FLAT), SHADE)
		_shades[key] = ImageTexture.create_from_image(image)
	var shade := Sprite2D.new()
	shade.texture = _shades[key]
	shade.centered = false
	shade.position = piece["foot"] - Vector2(WorldArt.foot(piece["family"], piece["name"]).x, shade.texture.get_height() - 1)
	root.add_child(shade)


## The furniture among the actors, sorted by its foot, and everything that
## burns or lets the day in. A bed sorts by its head: whoever stands or wakes
## on its foot is drawn over it. The hero behind a tall piece is seen through
## it, but not through one with a flame, which is drawn by itself over the dark
## (_burn): its candles hung in the air before them. A post or a pillar hides all of
## them, and its lantern or its candle does hang in the air.
static func furnish(view: MapView) -> void:
	for piece: Dictionary in view.room["pieces"]:
		if not FourGifts.still_to_come(piece, GameState):
			_furnish(view, piece)


## The row `piece` sorts by: a bed by its head, a long table and its benches by their
## far end (everybody at them is before them), and one nudged down off its cells where
## they end: whoever walked up against it was behind it, the king inside their throne.
static func row_of(piece: Dictionary) -> float:
	var foot: float = piece["foot"].y
	if String(piece["name"]).begins_with("bed_"):
		return foot - TILE
	return minf(foot, (piece["cells"] as Rect2i).end.y * TILE + 1.0) - float(WorldArt.about(piece["family"], piece["name"]).get("far", 0))


static func _furnish(view: MapView, piece: Dictionary) -> void:
	var root := Node2D.new()
	root.position = piece["foot"]
	var still: Node2D = null
	if piece["way"] == "stands":
		root.add_to_group("decor")
		view.actors.add_child(root)
		still = draw_piece(root, piece)
		root.position.y = row_of(piece)
		still.position.y += piece["foot"].y - root.position.y
		if not String(piece["name"]).begins_with("bed_") and not WorldArt.about(piece["family"], piece["name"]).has("far") and WorldArt.size(piece["family"], piece["name"]).y > PropsLayer.SEEN_OVER and (String(piece["name"]).begins_with("post_") or String(piece["name"]).begins_with("pillar_") or not WorldArt.about(piece["family"], piece["name"]).has("flame")):
			still.material = see_through_material()
		# The jewel case, whose flame is small and stands at its edge.
		if WorldArt.about(piece["family"], piece["name"]).get("through", false):
			still.material = see_through_material()
		_hang(root, piece)
	else:
		view.props.add_child(root)
	_burn(view, root, piece, still)


## Whether nobody tends this room's fires: the hall on the Night of Ash,
## empty and its table bare. Out that night; the morning's hall is drawn anew,
## and they burn.
static func untended(view: MapView) -> bool:
	return view.data.id == "town_hall" and GameState.progression.prologue != Prologue.DONE


## What shines of `piece`: a hearth's fire and a pot's by day too, candles and
## a window's glass by night, each with its light on the room; the day through
## a window until then. In a room nobody tends (untended) every fire
## is out, its mouth and its wicks cold; so is Morvax's forge, his iron run out.
static func _burn(view: MapView, root: Node2D, piece: Dictionary, still: Node2D) -> void:
	var said := WorldArt.about(piece["family"], piece["name"])
	var window := said.has("panes")
	var at: Vector2 = still.position if still != null else Vector2.ZERO
	var corner := at - WorldArt.foot(piece["family"], piece["name"])
	var hearth: bool = piece["name"] in HEARTHS or said.get("burns", "") == "hearth"
	var out: bool = not window and (untended(view) or (view.data.id == "morvax_forge" and hearth))
	if said.has("steam") and not out:
		SettlementsLayer.add_smoke_thread(view, root.position + corner + _point(said["steam"]), "steam")
	# The winter garden's glass has the sky's own hour in it (Glasshouse).
	if not said.has("flame") and not window or said.has("glasshouse"):
		return
	var always: bool = hearth or POTS.has(piece["name"]) or said.has("burns")
	var lit := draw_piece(root, piece, true)
	lit.position = at
	if still is AnimatedSprite2D:
		(lit as AnimatedSprite2D).frame = (still as AnimatedSprite2D).frame
	if out:
		lit.self_modulate = COLD
		for fire: Node2D in [still, lit]:
			if fire is AnimatedSprite2D:
				(fire as AnimatedSprite2D).stop()
				(fire as AnimatedSprite2D).frame = 0
		return
	lit.material = Lights.unshaded()
	# How far its candles reach, where many stand close (the castle's hall).
	var reach: float = said.get("reach", LightsLayer.CANDLE_REACH)
	if always:
		lit.add_to_group(FIRES)
	else:
		lit.visible = false
		view.night_glows.append(lit)
	if window:
		_let_the_day_in(view, root, piece, corner)
	elif hearth:
		LightsLayer.add_hearth(view, root.position + corner + _point(said["flame"]))
		for candle: Array in said.get("candles", []):
			LightsLayer.add_candle(view, root.position + corner + _point(candle), Lights.CANDLE, reach)
	else:
		for flame: String in ["flame", "flame2"]:
			if said.has(flame):
				LightsLayer.add_candle(view, root.position + corner + _point(said[flame]), POTS.get(piece["name"], BURNS.get(said.get("burns", ""), Lights.CANDLE)), POT_REACH if always else reach)


static func _point(at: Array) -> Vector2:
	return Vector2(float(at[0]), float(at[1]))


## The day through a window (PIX-311): the sky in its panes, bright whatever
## the room's own light, and the sun lying slant on the floor below it.
static func _let_the_day_in(view: MapView, root: Node2D, window: Dictionary, corner: Vector2) -> void:
	var said := WorldArt.about(window["family"], window["name"])
	var panes: Array = said["panes"]
	var glass := Sprite2D.new()
	var whole := WorldArt.texture(window["family"], window["name"])
	glass.texture = whole.atlas
	glass.region_enabled = true
	glass.region_rect = Rect2(whole.region.position + _point(panes), Vector2(float(panes[2]), float(panes[3])))
	glass.centered = false
	glass.position = corner + _point(panes)
	glass.material = Lights.unshaded()
	root.add_child(glass)
	view.day_glows.append(glass)
	var stained: bool = said.get("stained", false)
	var reach := float(said.get("reach", STAINED_REACH if stained else SUN_REACH))
	# A bay of windows throws a shaft for each of its lights (`shafts`: where, across the picture).
	for x: float in said.get("shafts", [-corner.x]):
		var foot := root.position + Vector2(corner.x + x, 0)
		var beam := Lights.daylight(foot, reach, Lights.SUN, Lights.SUN_ENERGY * (1.3 if stained else 1.0), Lights.stained() if stained else Lights.shaft())
		view.props.add_child(beam)
		view.beams.append(beam)
		# The window the moon stands in lays it on the floor by night.
		if said.get("moon", false):
			view.props.add_child(Lights.make(foot, reach, SleepScene.MOONLIGHT, MOON_ENERGY, false, Lights.shaft()))


## The trophy shelf, hung again as a trophy goes up or comes down
## (HomeScreen).
const TROPHY_WALL := &"trophy_wall"


## What the hero shows on `piece`, on `root`: their best weapons on the
## rack's pegs (PIX-628), best first from the left, and on the trophy shelf
## what they shelved (PIX-672).
static func _hang(root: Node2D, piece: Dictionary) -> void:
	var said := WorldArt.about(piece["family"], piece["name"])
	if not said.has("places"):
		return
	var wall := Node2D.new()
	wall.set_meta(&"places", (said["places"] as Array).map(func(at: Array) -> Vector2: return _point(at) - WorldArt.foot(piece["family"], piece["name"])))
	root.add_child(wall)
	if piece["way"] == "hung":
		_show(wall, GameState.household.best_weapons((said["places"] as Array).size()))
	else:
		wall.add_to_group(TROPHY_WALL)
		hang_trophies(wall)


## The trophies shelved last, from the left; the places none has taken are
## bare, their brass waiting.
static func hang_trophies(wall: Node2D) -> void:
	var shelved := GameState.household.trophies()
	_show(wall, shelved.slice(maxi(0, shelved.size() - (wall.get_meta(&"places") as Array).size())))


## `items` on `wall`, each its own icon, what is seen of it with its foot on its
## place.
static func _show(wall: Node2D, items: Array) -> void:
	for icon in wall.get_children():
		icon.free()
	var places: Array = wall.get_meta(&"places")
	for index in mini(items.size(), places.size()):
		var icon := Sprite2D.new()
		icon.texture = ItemIcons.texture(String(items[index]))
		icon.centered = false
		var seen := icon.texture.get_image().get_used_rect()
		icon.position = places[index] - Vector2(seen.get_center().x, seen.end.y)
		wall.add_child(icon)


## The ice cave's stair down through Liane's floor (PIX-290, EntranceArt):
## frost creeps out over the boards, the rug and the stair
## (shaders/stair_frost.gdshader: rime and crystals in its blues, cold
## under the room's warm light, PIX-317), and the cold's pale light comes
## up it, keeping the way down seen at night. The material, or null in a
## room with no such stair.
static func _stair_frost(view: MapView, data: MapData, root: Node2D) -> ShaderMaterial:
	var stairs := EntranceArt.frosted_stairs(data)
	if stairs.is_empty():
		return null
	var stair := stairs[0]
	root.add_child(Lights.make(MapView.center(stair), EntranceArt.FROST_GLOW, Lights.ICE, EntranceArt.FROST_ENERGY))
	var frost := ShaderMaterial.new()
	frost.shader = preload("res://shaders/stair_frost.gdshader")
	frost.set_shader_parameter("stair", MapView.center(stair) + view.offset)
	frost.set_shader_parameter("reach", EntranceArt.FROST_REACH * TILE)
	frost.set_shader_parameter("rim_range", EntranceArt.FROST_RIM)
	frost.set_shader_parameter("stair_half", TILE / 2.0)
	frost.set_shader_parameter("warm_sharpness", EntranceArt.WARM_SHARPNESS)
	for tone: String in EntranceArt.FROST_TONES:
		var color: Color = EntranceArt.FROST_TONES[tone]
		frost.set_shader_parameter(tone, Vector3(color.r, color.g, color.b))
	return frost
