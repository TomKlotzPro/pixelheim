class_name NaveLight
extends MapLayer
## areas: rooms +town_house*
## The sun through the high windows of the castle's hall, which one never sees,
## looking down from as high as they are: each lies on the floor of the nave in
## its own colours, between two pairs of pillars. They walk as the sun does: on
## the west side in the morning, across the red cloth at noon, on the east side
## as the evening comes, longer and more slant the lower it is. By night the moon
## takes the same way through the same glass, the wheels of candles hung as
## high as that light the hall from end to end, and the cloths that say what is
## behind each door are seen by whoever looks for their bed.

## The nave's middle and the row each window lies on, in cells, and how far
## they go either side of that middle.
const MIDDLE := 19.5
const ROWS: Array[float] = [8.6, 15.4]
const WALKS := 5.5
const REACH := 70.0
const ENERGY := 1.5
## At sunrise and sunset: how slant (radians), how much longer and brighter,
## what colour.
const LEANS := 0.62
const LONGER := 0.45
const BRIGHTER := 0.4
const LOW := Color(1.0, 0.8, 0.46)
## The moon's hours, shares of the day: those when nothing of the day is left
## (Lights.DAY_LIGHT), so the one is out before the other comes.
const MOONRISE := 0.635
const MOONSET := 0.86
const MOON := 0.9
## Greener than the bed's (SleepScene.MOONLIGHT), which lay violet on this stone.
const MOONLIGHT := Color(0.46, 0.86, 1.0)
## The windows' lights, kept on the view.
const META := &"nave_light"
## The wheels, over the nave and, on each side, over what is done there and
## over the bench by the door: where, in cells, and how far each reaches, in
## pixels. No more and no wider: a block of the floor takes so many lights
## (Lights.PER_ITEM).
const WHEELS: Array[Vector3] = [Vector3(19.5, 13.5, 176.0), Vector3(8.0, 12.5, 110.0), Vector3(32.0, 9.5, 110.0), Vector3(8.5, 18.0, 90.0), Vector3(31.0, 18.0, 90.0)]
const WHEEL_ENERGY := 0.8
## The cloths at the doors, on the shell's picture (rooms.py's SIGNS): how
## large, and their upper left corners from the row of each door.
const SIGN := Vector2i(16, 24)
const SIGN_UP := 31
const SIGN_IN := 5
const BY_NIGHT := Color(0.78, 0.62, 0.52)

## Half as wide and half as high as it lies, shares of REACH.
const WIDE := 0.62
const HIGH := 0.66

static var _glass: Texture2D


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id + view.data.variant == Bearing.CASTLE:
		slices.add("nave_light", func() -> void: _hang(view))


static func _hang(view: MapView) -> void:
	var lie: Array[PointLight2D] = []
	for row in ROWS:
		var light := Lights.daylight(Vector2(MIDDLE, row) * TILE, REACH, Lights.SUN, ENERGY, glass())
		view.props.add_child(light)
		lie.append(light)
	view.set_meta(META, lie)
	for wheel in WHEELS:
		view.props.add_child(Lights.make(Vector2(wheel.x, wheel.y) * TILE, wheel.z, Lights.CANDLE, WHEEL_ENERGY, true))
	for door: Vector2i in view.data.portals:
		if not view.data.portals.has(door + Vector2i.UP) and door.x in [1, view.data.size.x - 2]:
			_light_sign(view, door)
	walk(view, GameState.world.steps)


static func _light_sign(view: MapView, door: Vector2i) -> void:
	var whole := WorldArt.texture("shells", "castle")
	var at := Vector2i(SIGN_IN if door.x == 1 else view.data.size.x * TILE - SIGN_IN - SIGN.x, door.y * TILE - SIGN_UP)
	var cloth := Sprite2D.new()
	cloth.texture = whole.atlas
	cloth.region_enabled = true
	cloth.region_rect = Rect2(whole.region.position + Vector2(at + Vector2i(0, TILE)), SIGN)
	cloth.centered = false
	cloth.position = at
	cloth.material = Lights.unshaded()
	cloth.self_modulate = BY_NIGHT
	cloth.visible = false
	view.props.add_child(cloth)
	view.night_glows.append(cloth)


static func on(view: MapView) -> Array:
	return [] if view == null else (view.get_meta(META, []) as Array).filter(func(light: Variant) -> bool: return is_instance_valid(light))


## Where the sun is at `steps`, or the moon, from -1 as it rises to 1 as it
## sets and until it rises again.
static func along(steps: float, rises := DayNight.SUNRISE, sets := DayNight.SUNSET) -> float:
	var t := wrapf(steps / DayNight.DAY_CYCLE_STEPS, rises, 1.0 + rises)
	return clampf(inverse_lerp(rises, sets, t), 0.0, 1.0) * 2.0 - 1.0


static func walk(view: MapView, steps: float) -> void:
	var moon := along(steps, MOONRISE, MOONSET)
	var night := moon < 1.0
	var at := moon if night else along(steps)
	var energy := MOON * (1.0 - at * at) if night else ENERGY * (1.0 + BRIGHTER * at * at)
	# Off a linear canvas (the browser's) a light adds to what the eye sees, and
	# as much sun burnt the stone white: what makes the floor as bright there.
	if not (night or DesktopLook.linear):
		energy = pow(1.0 + energy, 1.0 / 2.2) - 1.0
	for light: PointLight2D in on(view):
		light.position.x = (MIDDLE + at * WALKS) * TILE
		light.skew = at * LEANS
		light.scale.y = 1.0 + LONGER * absf(at)
		light.set_meta("by_day", not night)
		light.set_meta("tint", MOONLIGHT if night else Lights.SUN.lerp(LOW, at * at))
		light.set_meta("energy", energy)


## Two lights under one arch, thrown on the floor: the sky at the far end, then
## the sun, the hills and the amber of the foot, the leads dark between them.
## No red: on the pale stone it lay pink.
static func glass() -> Texture2D:
	if _glass == null:
		var size := 64
		var image := Image.create(size, size, false, Image.FORMAT_RGBA8)
		var blue := Color(0.36, 0.6, 1.0)
		var sky := Color(0.62, 0.88, 1.0)
		var gold := Color(1.0, 0.84, 0.36)
		var green := Color(0.42, 1.0, 0.6)
		var amber := Color(1.0, 0.7, 0.24)
		var panes: Array[Array] = [[blue, blue], [sky, blue], [gold, sky], [gold, sky], [green, gold], [green, green], [amber, amber]]
		for y in size:
			for x in size:
				var at := Vector2(x + 0.5, y + 0.5) / size * 2.0 - Vector2.ONE
				var lit := absf(at.x) < WIDE and at.y < HIGH and (at.y > WIDE - HIGH or Vector2(at.x, at.y - WIDE + HIGH).length() < WIDE)
				var row := (at.y + HIGH) / (2.0 * HIGH) * panes.size()
				var lead := absf(at.x) < 0.045 or fposmod(row, 1.0) < 0.14 or absf(absf(at.x) - WIDE / 2.0) < 0.018
				var tint: Color = panes[clampi(int(row), 0, panes.size() - 1)][0 if at.x < 0.0 else 1]
				image.set_pixel(x, y, Color(tint, 0.0 if not lit else (0.12 if lead else 0.9)))
		image.resize(Lights.TEXTURE_PX, Lights.TEXTURE_PX, Image.INTERPOLATE_BILINEAR)
		_glass = ImageTexture.create_from_image(image)
	return _glass
