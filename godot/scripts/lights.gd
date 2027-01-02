class_name Lights
## areas: field night
## Light and darkness (PIX-221). The world itself darkens with the hour (a
## CanvasModulate the LightRig sets) instead of a dark veil laid over it, and
## real lights - lamps, windows, fires, torches, spells, the lantern the
## hero carries - pierce the dark. This holds the colours of the day, the
## one soft light shape every light shares, and the materials that let
## flames and the world's own words (damage numbers, prompts, health bars)
## stay bright at night. Pure helpers; the LightRig does the per-frame work.

const DAY := Color(1, 1, 1)
## Gold at dawn, then a golden morning (PIX-526: six o'clock looked like
## noon) that pales until half past nine, the sun a little brighter than
## noon's on what it lights; and the same gold again from four, before the
## evening's peach. Between them, a clear noon.
const DAWN := Color(1.0, 0.86, 0.72)
const MORNING := Color(1.04, 0.94, 0.76)
const GOLD := Color(1.06, 0.97, 0.82)
## The evening, two hours of it (PIX-526: dusk was one flat orange wash):
## peach at six, amber at seven, violet at eight; then a deep blue night the
## lights cut through. The rose is what the amber turns to on its way to the
## violet, at half past: a rose of its own turned our pale roads salmon pink.
const PEACH := Color(1.0, 0.84, 0.68)
const AMBER := Color(0.84, 0.72, 0.62)
const VIOLET := Color(0.55, 0.49, 0.68)
const NIGHT := Color(0.31, 0.385, 0.655)
## Under the mountain and in caves: a cold dark the torches warm.
const UNDERGROUND := Color(0.36, 0.34, 0.46)
## The Night of Ash: the sky red with the burning village.
const ASH_NIGHT := Color(0.56, 0.34, 0.32)
## Its dawn (PIX-543): grey over the ashes, the fires and the lamps out.
const ASH_DAWN := Color(0.8, 0.79, 0.84)
## Indoors: a little dim and warm by day, so the day through the windows
## pools on the floor below them; at night dark but where the hearth and the
## candles burn, the corners left in shadow (PIX-311: rooms were lit flat by
## day and only a little darker at night; PIX-582: at 0.4 the night still
## lit every corner as the candles did, and they seemed to light nothing).
const INDOOR_DAY := Color(0.86, 0.82, 0.77)
const INDOOR_NIGHT := Color(0.36, 0.32, 0.4)
## [position in the day's wheel 0..1 (DayNight: hours after six over 24),
## the world's light then]. The night's end stays at 0.86 and the dawn at
## 0.93, where the Night of Bells' dawn reads them (Bells.sky_at: 0.91).
const DAY_LIGHT := [
	[0.0, MORNING], [2.0 / 24.0, GOLD], [3.5 / 24.0, DAY], [10.0 / 24.0, DAY], [11.0 / 24.0, GOLD],
	[12.0 / 24.0, PEACH], [13.0 / 24.0, AMBER], [14.0 / 24.0, VIOLET], [15.25 / 24.0, NIGHT],
	[0.86, NIGHT], [0.93, DAWN], [1.0, MORNING],
]
## What spring's, autumn's and winter's air does to the day's light, a shade:
## washed clear, a low gold, and cold.
const SEASON_TINTS := {"spring": Color(0.985, 1.0, 1.0), "autumn": Color(1.02, 0.985, 0.93), "winter": Color(0.95, 0.985, 1.04)}
## The shapes' colours: warm flame, a window's candle, cold magic.
const FIRE := Color(1.0, 0.62, 0.3)
## A burning house's: amber on ash, whose grey is near pink (it came out salmon).
const BLAZE := Color(1.0, 0.62, 0.17)
const LAMP := Color(1.0, 0.76, 0.45)
const WINDOW := Color(1.0, 0.8, 0.5)
const LANTERN := Color(1.0, 0.82, 0.58)
## A waystation's ember lamp (PIX-322): the mountain's warmth, redder than a
## street lamp's flame.
const EMBER := Color(1.0, 0.6, 0.34)
## A candle or a sconce in a room (PIX-311), and the day through a room's
## window.
const CANDLE := Color(1.0, 0.7, 0.38)
const SUN := Color(1.0, 0.95, 0.82)
## The ice cave's frozen floors (PIX-255): a cold light the ice gives back.
const ICE := Color(0.62, 0.84, 1.0)
## A way out of a dungeon once its boss is down (PIX-292): daylight, pale
## and warm, that breathes.
const WAY_OUT := Color(1.0, 0.93, 0.74)
## How strong each kind of light is at full dark. A 2D light adds to the
## night before the colours are multiplied, so near 1 it washes the ground
## out: these keep a lamp's pool warm, not white.
const LAMP_ENERGY := 0.42
const FIRE_ENERGY := 0.55
## A room's hearth or forge (PIX-582): what lights a room at night, so it
## burns up as a candle does there.
const HEARTH_ENERGY := 0.8
## A burning house's pools (PIX-285): fewer lights over it than it had
## flames, so each a little stronger.
const BLAZE_ENERGY := 0.48
const TORCH_ENERGY := 0.7
const WINDOW_ENERGY := 0.36
const LANTERN_ENERGY := 0.3
## Under the ground it burns up (PIX-547: a playtest found its pool three
## cells wide in a cave, hardly there where it matters most), still under a
## torch's blaze.
const LANTERN_ENERGY_UNDER := 0.5
## The light the hero carries (PIX-530): no light follows a hero without
## one; the Tin Lantern in their pack burns round them in the dark.
const HAND_LANTERN := "tin_lantern"
## Every lantern that lights the way when carried (PIX-535): Odo's, and
## Liane's, the relic under Rimefang, « the only warm thing down here ».
const LANTERNS: Array[String] = [HAND_LANTERN, "lianes_lantern"]
## How dark it must be before it is lit (PIX-530): never by a room's dim
## day nor a rainy one, so the glass in hand and the pool round the hero
## light together, and the hint that Odo sells one waits for the same dark.
const LANTERN_DARK := 0.5
const EMBER_ENERGY := 0.5
const CANDLE_ENERGY := 0.75
## The sun through a window at noon: added to a room a little dim by day.
const SUN_ENERGY := 0.85
const ICE_ENERGY := 0.22
const WAY_OUT_ENERGY := 0.5
## How far a breathing light swells and fades, a share of its energy, and
## how fast (radians a second).
const PULSE_DEPTH := 0.3
const PULSE_SPEED := 3.0
## The size of the shared light texture, in pixels.
const TEXTURE_PX := 256
## How many lights Godot lights one canvas item with, in both renderers
## (its MAX_LIGHTS_PER_ITEM less one, PIX-285): the lights past these that
## reach it light the items beside it but not it, and stop at its edge.
## MapView draws tile layers in small blocks so none is reached by more.
const PER_ITEM := 15
## The floor's own light bit (PIX-314): the ground's and the dungeons' floor
## layers answer to it besides the world's lights (MapView), and a light
## that lights only it (`range_item_cull_mask`) falls on the floor alone -
## a boss's glow round its feet, under every actor and pickup standing in
## it, none of them tinted. It is the bit a shadow falls on too (PIX-490,
## NightShadows): a canvas item takes a light's shadows only when its light
## bits meet the light's shadow bits, in both renderers, so a lamp's
## shadows lie on the floor and never black out the tree that casts them,
## nor anyone standing there.
const FLOOR := 1 << 10
## The shop signs' own light bit (PIX-553): a door's lantern lights the sign
## hanging by it with a light that reaches this bit alone, so the ground's
## and the houses' blocks never count it among theirs (PER_ITEM). Clear of
## the shadows' bits (NightShadows.FOLK, WALLS), or a lamp's shadows would
## fall on the signs.
const SIGN := 1 << 13
## The ground round a room and what stands on it (RoomYard) answer to this bit
## alone: a room's candles shine on its floor, never through its walls, and
## what falls from its door at night lies on its yard.
const YARD := 1 << 15
## A boss's own light bit (PIX-606): its body alone answers to it, so the
## light of its own colour that shows it in a cave's dark (EnemyDrawing's
## limelight) lights neither the hero beside it nor the floor. Clear of the
## shadows' bits, as the signs'.
const OWN := 1 << 14


## The open air's light at `steps` on the day's wheel.
static func outdoor(steps: float) -> Color:
	var t := fposmod(steps, float(DayNight.DAY_CYCLE_STEPS)) / DayNight.DAY_CYCLE_STEPS
	var i := 0
	while i < DAY_LIGHT.size() - 2 and float(DAY_LIGHT[i + 1][0]) < t:
		i += 1
	var from: Array = DAY_LIGHT[i]
	var to: Array = DAY_LIGHT[i + 1]
	var span: float = float(to[0]) - float(from[0])
	return (from[1] as Color).lerp(to[1], (t - float(from[0])) / span if span > 0 else 0.0)


## `light` in the snow country's cold clear air, as far as the hero is in it
## (`share`): a low sun comes rose through it, not gold, and leaves the shade
## on the snow violet (gold on blue snow was khaki). Noon and night are as
## they were.
static func frosted(light: Color, share: float) -> Color:
	var low := maxf(light.r - light.b, 0.0) * share
	return Color(light.r, light.g - low * 0.12, light.b + low * 0.5)


## `light` in the air of a land that is so much of each season (Seasons.now).
static func in_season(light: Color, looks: Vector4) -> Color:
	for season: String in SEASON_TINTS:
		light = light.lerp(light * (SEASON_TINTS[season] as Color), looks[Seasons.NAMES.find(season)])
	return light


## A room's light: as dark as the night outside is, but kinder.
static func indoor(steps: float) -> Color:
	return INDOOR_DAY.lerp(INDOOR_NIGHT, darkness(outdoor(steps)))


## Whether the sky is over the map: not indoors, not under the ground.
static func under_sky(map: MapData) -> bool:
	return map != null and not underground(map) and not RoomArt.is_room(map.id)


## Whether the map is under the ground: a cave, a mine, the deep, a dungeon.
static func underground(map: MapData) -> bool:
	return map != null and map.style == "cave"


## Whether the hero has a light in hand: a lantern in `pack`, or the lamp left
## on for the dead on their arm.
static func held(pack: InventoryState) -> bool:
	return carried(pack.items) or "left_on" in pack.worn_quirks()


## Whether the hero has one at all, were it put away at home.
static func owned(pack: InventoryState, house: Dictionary) -> bool:
	return held(pack) or carried(house["storage"])


## Whether a pack's `items` hold a lantern (PIX-530; Liane's too, PIX-535).
static func carried(items: Dictionary) -> bool:
	return LANTERNS.any(func(id: String) -> bool: return int(items.get(id, 0)) > 0)


## How dark a light is, 0 by day to 1 at night: how strongly lamps and
## fires show against it.
static func darkness(light: Color) -> float:
	return clampf((1.0 - light.get_luminance()) / (1.0 - NIGHT.get_luminance()), 0.0, 1.0)


static var _soft: Texture2D


## The soft round light every light shares: full at its heart, a long warm
## falloff, nothing at the edge.
static func soft() -> Texture2D:
	if _soft == null:
		var ramp := Gradient.new()
		ramp.set_color(0, Color(1, 1, 1, 1))
		ramp.set_color(1, Color(1, 1, 1, 0))
		ramp.add_point(0.3, Color(1, 1, 1, 0.62))
		ramp.add_point(0.65, Color(1, 1, 1, 0.18))
		var texture := GradientTexture2D.new()
		texture.gradient = ramp
		texture.fill = GradientTexture2D.FILL_RADIAL
		texture.fill_from = Vector2(0.5, 0.5)
		texture.fill_to = Vector2(1.0, 0.5)
		texture.width = TEXTURE_PX
		texture.height = TEXTURE_PX
		_soft = texture
	return _soft


## How strongly the lights shape the art with Light relief on (PIX-528,
## shaders/relief.gdshaderinc), and how high over the art a light stands for
## it, in pixels: lower lights graze, and shape it further from them.
const RELIEF := 1.0
const RELIEF_HEIGHT := 40.0
## A light's reach rides in its height, this many pixels of it to one of
## height (nothing the relief can show), a window's spill under it, not over:
## the open land's shader draws its pool by it (region_tint.gdshaderinc, whose
## LIGHT_HEIGHT and LIGHT_PACK these are).
const REACH_PACK := 1024.0
## How strongly the lights rim what stands on its side facing them in the
## dark (PIX-531, the shaders' `light_rim`), and how dark it must be before
## any rim shows: none by day nor by a room's dim day (0.26 at noon, 0.32 at
## six in the morning), so a window's sunbeam never rims; whole from
## LANTERN_DARK.
const RIM := 1.0
const RIM_DUSK := 0.35


## A light at `at` reaching `radius` pixels, of `color`, at full `energy`
## when it's darkest; fire flickers. The LightRig sets its energy each frame.
## Its `shape` is soft() unless given (a window's spill, a sunbeam).
static func make(at: Vector2, radius: float, color: Color, energy: float, flicker := false, shape: Texture2D = null) -> PointLight2D:
	var light := PointLight2D.new()
	light.texture = shape if shape != null else soft()
	reach(light, radius)
	# Picked by eye, in the screen's colours: on the desktop app's linear
	# canvas made linear (PIX-227, DesktopLook), the LightRig keeping it so.
	light.set_meta("tint", color)
	light.color = DesktopLook.canvas_color(color, DesktopLook.linear)
	light.energy = 0.0
	# Whether lamps add or not is the shaders' to say (moonlit.gdshaderinc's
	# LAMP_SHOWS): Godot would add them all, on a face too.
	light.blend_mode = Light2D.BLEND_MODE_MIX
	# Ready to cast shadows, soft-edged, on the floor alone, when the
	# LightRig says so (PIX-490, NightShadows).
	light.shadow_filter = Light2D.SHADOW_FILTER_PCF5
	light.shadow_filter_smooth = NightShadows.SOFT
	light.shadow_item_cull_mask = NightShadows.LAMP
	light.position = at
	light.set_meta("energy", energy)
	light.set_meta("flicker", flicker)
	light.set_meta("phase", fmod(absf(at.x * 0.37 + at.y * 0.61), TAU))
	light.add_to_group("lights")
	return light


## Has `light` reach `radius` pixels, standing over the art for the relief.
static func reach(light: PointLight2D, radius: float) -> void:
	light.texture_scale = radius * 2.0 / TEXTURE_PX
	var pool := radius if light.texture == soft() else (-radius if light.texture == spill() else 0.0)
	light.height = RELIEF_HEIGHT + pool / REACH_PACK


## A burning house's light (PIX-327): a pool of fire light that flickers as
## a blaze does (`flicker`), harder than a lamp's.
static func blaze(at: Vector2, radius: float) -> PointLight2D:
	var light := make(at, radius, BLAZE, BLAZE_ENERGY, true)
	light.set_meta("blaze", true)
	return light


## How a flickering light's energy swings at `t` seconds (a share of it, about
## 1): a lamp's or a torch's a little, a burning house's (`blaze`) hard and
## unevenly, its three beats never quite coming round together. The LightRig
## holds it at 1 with Reduce motion.
static func flicker(t: float, phase: float, blaze := false) -> float:
	if blaze:
		return 1.0 + 0.13 * sin(t * 6.1 + phase) + 0.08 * sin(t * 15.7 + phase * 1.9) + 0.05 * sin(t * 31.3 + phase * 0.7)
	return 1.0 + 0.07 * sin(t * 8.3 + phase) + 0.04 * sin(t * 21.7 + phase * 1.9)


## The day through a window (PIX-311): up with the sky, gone with the dusk
## (the LightRig reads `by_day`), whatever the room's own dark.
static func daylight(at: Vector2, radius: float, color: Color, energy: float, shape: Texture2D) -> PointLight2D:
	var light := make(at, radius, color, energy, false, shape)
	light.set_meta("by_day", true)
	return light


static var _spill: Texture2D
static var _shaft: Texture2D
static var _stained: Texture2D


## A lit window's light (PIX-311): a little round the glass on the wall, and
## thrown out on the ground below it, wider as it goes and fading - the
## window's shape on the street, not a ball of light round it. Its middle
## stands on the foot of the wall.
static func spill() -> Texture2D:
	if _spill == null:
		_spill = cast(0.0, 0.24, 0.55, 0.3)
	return _spill


## The day through a room's window (PIX-311): a pool slanting down the floor
## from the foot of the back wall, as the sun comes in from the left.
static func shaft() -> Texture2D:
	if _shaft == null:
		_shaft = cast(0.4, 0.22, 0.12, 0.0, 1.0, 0.55)
	return _shaft


## The same through stained glass, thrown on the floor upside down: the amber
## of its foot nearest the wall (its own red lay pink on the marble), then its road and its hills, then its sky.
static func stained() -> Texture2D:
	if _stained == null:
		var glass := Gradient.new()
		glass.offsets = [0.0, 0.2, 0.4, 0.62, 1.0]
		glass.colors = [Color(1.0, 0.5, 0.2), Color(1.0, 0.62, 0.26), Color(1.0, 0.86, 0.42), Color(0.55, 1.0, 0.66), Color(0.5, 0.78, 1.0)]
		_stained = cast(0.4, 0.2, 0.08, 0.0, 0.7, 0.7, glass)
	return _stained


## A light thrown down from a window, TEXTURE_PX square, its middle at the
## foot of the wall: below it a band `width` wide at the top (a share of the
## half size) widening by `spread` and leaning by `lean` as it goes down,
## soft at its sides from `edge` of its width and fading to nothing at the
## bottom (the steeper, the higher `fade`); above it a soft `halo` round the
## middle. Smooth, as every light is: built small and scaled up. `tint`: its
## colour down the band, white without.
static func cast(lean: float, width: float, spread: float, halo: float, fade := 2.0, edge := 0.3, tint: Gradient = null) -> Texture2D:
	var size := 32
	var image := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in size:
		for x in size:
			var u := (x + 0.5) / size * 2.0 - 1.0
			var v := (y + 0.5) / size * 2.0 - 1.0
			var amount := 0.0
			if v > 0.0:
				var across := absf(u - lean * v) / (width + spread * v)
				amount = (1.0 - smoothstep(edge, 1.0, across)) * pow(1.0 - v, fade) * smoothstep(0.0, 0.05, v)
			amount = maxf(amount, halo * (1.0 - smoothstep(0.0, 0.32, Vector2(u, v * 1.3).length())))
			image.set_pixel(x, y, Color(tint.sample(maxf(v, 0.0)) if tint != null else Color.WHITE, amount))
	image.resize(TEXTURE_PX, TEXTURE_PX, Image.INTERPOLATE_BILINEAR)
	return ImageTexture.create_from_image(image)


static var _unshaded: CanvasItemMaterial
static var _glow: CanvasItemMaterial
static var _lamp_halo: ShaderMaterial


## What the dark doesn't touch: flames, and the world's words and bars.
static func unshaded() -> CanvasItemMaterial:
	if _unshaded == null:
		_unshaded = CanvasItemMaterial.new()
		_unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return _unshaded


## A glow sprite's: added onto what's under it, and never darkened.
static func glow() -> CanvasItemMaterial:
	if _glow == null:
		_glow = CanvasItemMaterial.new()
		_glow.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_glow.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return _glow


## A lamp's halo in the open: a glow, and the moths that come to its glass.
static func lamp_halo() -> ShaderMaterial:
	if _lamp_halo == null:
		_lamp_halo = ShaderMaterial.new()
		_lamp_halo.shader = preload("res://shaders/lamp_halo.gdshader")
	return _lamp_halo


## Added onto what's under it, but darkened as the world is (a spark, a
## flash, a haze on the air).
static func additive() -> CanvasItemMaterial:
	var material := CanvasItemMaterial.new()
	material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return material


## The 4x4 order a stepped glow's rings dither by.
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]


## A light in stepped rings, the way pixel games draw glow; `dithered`, each
## ring dithers into the next, so a wide one shows no hard edges.
static func glow_texture(radius: int, color: Color, peak: float, steps: int, dithered := false) -> ImageTexture:
	var size := radius * 2
	var image := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in size:
		for x in size:
			var d := Vector2(x + 0.5 - radius, y + 0.5 - radius).length() / radius
			if d >= 1.0:
				continue
			var level := ceilf((1.0 - d) * steps) / steps
			if dithered:
				var ring := (1.0 - d) * steps
				var threshold: float = (BAYER[(y % 4) * 4 + x % 4] + 0.5) / 16.0
				level = (floorf(ring) + (1.0 if ring - floorf(ring) > threshold else 0.0)) / steps
			image.set_pixel(x, y, Color(color, peak * level * level))
	return ImageTexture.create_from_image(image)


## `node` and everything under it stay bright at night.
static func unshade(node: CanvasItem) -> void:
	node.material = unshaded()
	_share_material(node)


static func _share_material(node: Node) -> void:
	for child in node.get_children():
		if child is CanvasItem:
			(child as CanvasItem).use_parent_material = true
		_share_material(child)
