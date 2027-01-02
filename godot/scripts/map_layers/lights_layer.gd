class_name LightsLayer
extends MapLayer
## areas: town rooms night +town-age*
## What is lit on a map and when: the halos and small fires every layer lays (a
## lamp's, a candle's, a hearth's), the evening's windows and lamps one by one,
## and the lamps a story puts out or holds dark; MapView's `decor_lights` and
## `decor_shafts` units. What a light is, is Lights'; a street lamp's post is
## PropsLayer's, a room's fires RoomsLayer's.

## A street lamp's halo at night, soft, this big round its glass; and how far
## its light reaches.
const LAMP_HALO := 11
const LAMP_HALO_PEAK := 0.32
const LAMP_REACH := 72.0
## A candle's or a sconce's light in a room at night, and its halo.
const CANDLE_REACH := 80.0
const CANDLE_HALO := 6
const CANDLE_HALO_PEAK := 0.45
## A room's hearth's or forge's warmth, how far it reaches: a pool round the
## oven, the room's far side left to its candles.
const HEARTH_REACH := 128.0
## A halo's warmth; a lamp of another kind's colour tints its own.
const HALO_TINT := Color(1.0, 0.72, 0.38)
static var _halo_textures := {}


func build(view: MapView, slices: Slicer) -> void:
	slices.add("decor_lights", func() -> void: _decor_lights(view))
	slices.add("decor_shafts", func() -> void: _decor_shafts(view))


## A room's furniture and its lights; a house lights its own
## (HouseArt.stand).
static func _decor_lights(view: MapView) -> void:
	if not view.room.is_empty():
		RoomsLayer.furnish(view)


## The sun through the canopy's edge into the Deepwood's glades by day
## (Woods.shafts), gone at night with the day.
static func _decor_shafts(view: MapView) -> void:
	view.shafts = []
	for cell: Vector2i in Woods.shafts(view.data):
		var shaft := Lights.daylight(Vector2(cell * TILE) + Vector2(TILE / 4.0, 0), Woods.SHAFT_REACH, Lights.SUN, Woods.SHAFT_ENERGY, Lights.shaft())
		view.props.add_child(shaft)
		view.shafts.append(shaft)


## The glows lit from dusk's end to dawn, a room's windows full of the day
## until then. The first layer to know (MapView._layers), so one after it may
## keep a glow dark: Lantern Night's lamps waiting for Fafnyr.
func set_night(view: MapView, night: bool) -> void:
	for glow in view.night_glows:
		if is_instance_valid(glow):
			_show(view, glow, night)
	for pane in view.day_glows:
		if is_instance_valid(pane):
			pane.visible = not night


## Every second (MapView.set_night), the evening's windows lit one by one
## before the lamps (DayNight.lit_before_night), then the street lamps.
static func light_evening(view: MapView, night: bool) -> void:
	# The hour as the season's sky has it: a winter's lamps are lit sooner.
	var seen := DayNight.by_season(GameState.world.steps, Seasons.sky(GameState))
	var dark := night or (DayNight.is_night(seen) and not DayNight.is_night(GameState.world.steps))
	# A pane a layer keeps dark (`dark`: the hall on the Night of Ash) stays so
	# as the evening lights the rest one by one, and a wild camp's tent is dark
	# while its pack is down (`spawn`, TentArt.pitch).
	for pane in view.panes + view.hut_glows:
		if is_instance_valid(pane):
			_show(view, pane, not pane.get_meta("dark", false) and pane.get_meta("spawn", "") not in GameState.world.slain and (dark or DayNight.lit_before_night(seen, pane.get_meta("cell", Vector2i(pane.position / TILE)))))
	# Then the street lamps, one by one (DayNight.lamp_lit_before_night), or as
	# somebody comes to them (`lit`, features/lamplighter); a lamp put out stays
	# out.
	if not night:
		for lamp: Dictionary in view.lamps:
			if is_instance_valid(lamp["flame"]) and not lamp.get("out", false):
				var on: bool = lamp.get("lit", dark or DayNight.lamp_lit_before_night(seen, lamp["cell"]))
				lamp["flame"].visible = on
				_show(view, lamp["glow"], on)


## `glow` shown or not, and under the sky its pool of light with it (a lamp's
## or a window's pool never comes up while its glass is still cold). A room's
## candles keep theirs.
static func _show(view: MapView, glow: Node2D, on: bool) -> void:
	glow.visible = on
	var light: Variant = glow.get_meta("light") if glow.has_meta("light") else null
	if is_instance_valid(light) and Lights.under_sky(view.data):
		(light as Node).set_meta("unlit", not on)


## Every lamp in the village out (Aske puts them out, all but the five
## lanterns, so the dragon comes down on the square): each flame and its glow
## gone, its light dark, the cold torch shown.
static func lamps_out(view: MapView) -> void:
	for lamp: Dictionary in view.lamps:
		lamp["out"] = true
		if is_instance_valid(lamp["flame"]):
			lamp["flame"].visible = false
			lamp["unlit"].visible = true
		var glow: Node2D = lamp.get("glow")
		if not is_instance_valid(glow):
			continue
		glow.visible = false
		view.night_glows.erase(glow)
		# Its light gone with it, so the square's own lights have the
		# ground's blocks to themselves (test_night_light).
		if glow.has_meta("light"):
			if is_instance_valid(glow.get_meta("light")):
				(glow.get_meta("light") as Node).free()
			glow.remove_meta("light")
	_hold_dark(view, true)


## The street lamps as a story's scene has them (Cutscene's "lamps"): the
## `lit` nearest `from` burn, the rest are held dark, each pool with its
## glass (unlike lamps_out, they come back).
static func light_lamps(view: MapView, lit: int, from := Vector2i.ZERO) -> void:
	var turn := func(lamp: Dictionary) -> Vector3i:
		var cell: Vector2i = lamp["cell"]
		return Vector3i(from.distance_squared_to(cell), cell.x, cell.y)
	var near := view.lamps.filter(func(lamp: Dictionary) -> bool: return is_instance_valid(lamp["flame"]) and is_instance_valid(lamp["glow"]))
	near.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return turn.call(a) < turn.call(b))
	for i in near.size():
		near[i]["out"] = i >= lit
		near[i]["flame"].visible = i < lit
		_show(view, near[i]["glow"], i < lit)
	_hold_dark(view, lit < near.size())


## One window or one street lamp (`what`: a pane, or a row of the view's lamps) put
## out by a story, its light with it, and it stays so.
static func put_out(view: MapView, what: Variant) -> void:
	if what is Dictionary:
		what["out"] = true
		if is_instance_valid(what["flame"]):
			what["flame"].visible = false
			_show(view, what["glow"], false)
	elif is_instance_valid(what):
		(what as Node2D).set_meta("dark", true)
		_show(view, what, false)


## The garlands' lanterns and the candles out with the street lamps, or free to
## burn again at light_evening's next second. A tent stays lit: on the Night of
## Bells Iva's shows the hero where to be healed.
static func _hold_dark(view: MapView, dark: bool) -> void:
	for glow in view.hut_glows:
		if is_instance_valid(glow) and glow.has_meta("candle"):
			glow.set_meta("dark", dark)
			glow.visible = glow.visible and not dark


## A soft halo round a small flame: smooth to nothing at its rim,
## not a disc of steps, added onto the night and shown only then; the glow
## pass blooms the flame itself.
static func add_halo(view: MapView, at: Vector2, radius: int, peak: float, tint := HALO_TINT) -> Sprite2D:
	var halo := halo_of(radius, peak, tint)
	halo.position = at
	halo.z_index = 5
	halo.add_to_group("decor")
	view.props.add_child(halo)
	view.night_glows.append(halo)
	return halo


## The same for what carries its own about with it.
static func halo_of(radius: int, peak: float, tint := HALO_TINT) -> Sprite2D:
	var key := "%d:%f:%s" % [radius, peak, tint.to_html()]
	if not _halo_textures.has(key):
		var size := radius * 2
		var image := Image.create(size, size, false, Image.FORMAT_RGBA8)
		for y in size:
			for x in size:
				var d := Vector2(x + 0.5 - radius, y + 0.5 - radius).length() / radius
				if d < 1.0:
					image.set_pixel(x, y, Color(tint, peak * pow(1.0 - d, 2.2)))
		_halo_textures[key] = ImageTexture.create_from_image(image)
	var halo := Sprite2D.new()
	halo.texture = _halo_textures[key]
	halo.material = Lights.glow()
	return halo


## A candle's or a sconce's flame at `at`, or a small fire's of
## another `color`: lit at night, a halo round it and its light on the floor
## round it.
static func add_candle(view: MapView, at: Vector2, color := Lights.CANDLE, reach := CANDLE_REACH) -> void:
	var halo := add_halo(view, at, CANDLE_HALO, CANDLE_HALO_PEAK, HALO_TINT if color == Lights.CANDLE else color)
	var light := Lights.make(at + Vector2(0, TILE / 2.0), reach, color, Lights.CANDLE_ENERGY, true)
	view.props.add_child(light)
	halo.set_meta("light", light)
	view.flames.append(halo)


## A hearth's or a forge's fire: its light on the room from `at`,
## and embers rising off it.
static func add_hearth(view: MapView, at: Vector2) -> void:
	view.props.add_child(Lights.make(at, HEARTH_REACH, Lights.FIRE, Lights.HEARTH_ENERGY, true))
	var embers := _still(Motes.make_embers())
	embers.position = at
	embers.z_index = 6
	embers.add_to_group(RoomsLayer.FIRES)
	view.props.add_child(embers)
