class_name LightRig
extends Node
## areas: field night
## The world's light, frame by frame (PIX-221): the darkness for the place
## and the hour (Lights' colours) on a CanvasModulate, and every light in the
## "lights" group brought up as it gets dark - fires flickering, the lantern
## the hero carries with them (PIX-530: none without one). With reduced
## motion, nothing flickers.
##
## And the open air's motion (PIX-223): the world's clock and the wind that
## the shaders read (shaders/wind.gdshaderinc), the banks mirrored in the
## water, and cloud shadows drifting over the land by day; and the sun the
## scenery's shadows follow (PIX-449, DayNight.sun). The clock stops while the game is paused; with
## reduced motion it stops too, the wind drops and the clouds stand still.
##
## And the desktop app's look (PIX-227, DesktopLook): the canvas in linear
## HDR and a wider glow at night, where the desktop renderer runs; the
## browser's look everywhere else.

var world: World
var darkness: CanvasModulate
var lantern: PointLight2D
## The glow (PIX-222): a screen pass between the world and the HUD.
var bloom: ColorRect
## The glow's canvas layer: over the world, under the HUD (layer 2).
const GLOW_LAYER := 1
## How strongly bright things bloom by day and at night: not in the sun
## (sunlit sand is bright too), a soft halo round every flame in the dark.
const GLOW_DAY := 0.0
const GLOW_NIGHT := 0.9
## How bright a thing must be to glow, by day and at full night (the screen's
## colours, and linear light for the desktop's wide glow): a low sun's earth
## bloomed as a lamp does, and the whole square at dusk came out one pale blur.
const GLOWS_FROM := Vector2(1.0, 0.58)
const WIDE_FROM := Vector2(1.0, 0.45)
## How strongly a room blooms at night, a share of the open air's (PIX-311).
const ROOM_GLOW := 0.7
## The light now and how dark it is (0 by day, 1 at night).
var light := Color.WHITE
var dark := 0.0
## The light that comes down in shafts between the trees (atmosphere.gdshader).
var shaft := Color.BLACK
## How dark the hour is by itself, before the rain's and the storm's clouds
## dim it (PIX-545: a storm's day is over LANTERN_DARK, and its lightning
## rimmed everything at noon).
var hour_dark := 0.0
## How much cloud covers the sky here, 0..1 (rain, the mire's fog, snow).
var overcast := 0.0
## How far the Night of Ash's red has turned to its dawn's grey (PIX-543:
## the DawnScreen's, "Dawn came grey" stood over the night's red and its
## lit lamps); 0 again once the day begins.
var ash_dawn := 0.0
## The night let down while fireworks go up over it, 0 to 1 (FireworkShow).
var hush := 0.0
## The hour shown while a night asleep goes by (SleepScene), in steps; under
## 0, the game's own.
var hour := -1.0
## The water's reflections, the cloud shadows and the region's air (PIX-224,
## the Atmosphere node sets it), under the glow on its layer, and the map the
## reflections were laid out for; the world's clock and the wind's strength
## (1, or 0 with reduced motion).
var reflections: ColorRect
var clouds: ColorRect
var air: ColorRect
## A pass that reads the screen sees what was drawn before the first such
## pass on the layer unless the screen is copied again (a probe found): one
## copy before the air and one before the glow, shown only with them.
var _air_copy: BackBufferCopy
var _glow_copy: BackBufferCopy
var _water_of: MapData
var _mirror_version := -1
var _afloat := PackedVector4Array()
## The desktop app's wider glow (PIX-227, DesktopLook): the brights marked
## last on the layer (after a fresh copy), then spread by a pass alone on a
## canvas layer of its own right after this one (its screen copy is the one
## whose blur keeps the mark). Only where the desktop renderer runs; null in
## the browser.
var glow_mask: ColorRect
var _mask_copy: BackBufferCopy
var glow_wide: ColorRect
var _wide_layer: CanvasLayer
## The passes' own canvas layer (GLOW_LAYER).
var _layer: CanvasLayer
var time := 0.0
var wind := 1.0
## How hard a thunderstorm blows over the open air here, 0..1 (PIX-491,
## the Storm node's): the sky darker, the wind harder.
var gale := 0.0
## How much of its shade (shaders/clouds.gdshader) a cloud's shadow casts in
## full day.
const CLOUD_SHADE := 0.85
## How much of the sky a snowfall covers: the sun and the moon come through
## it, and the trees lay blue shadows on the snow.
const SNOW_CLOUD := 0.35
## How far a whole flame lights the snow on the climb to the Frostgate, in pixels.
const FLAME_REACH := 96.0
## The day over the Frostgate the storm has just left, against any other's.
const OPEN_SKY := Color(0.99, 1.01, 1.06)
## How far a storm takes a room from its day's light to its night's.
const STORM_INDOORS := 0.6
## What is left of the night's light under fireworks: the lamps keep theirs.
const HUSHED := Color(0.62, 0.62, 0.7)
## The night to whoever has owl drops in them.
const OWL := Color(0.86, 0.9, 1.0)
## Where the lantern the hero carries burns, from their feet: at their feet
## since it casts shadows (PIX-490; it was 6 pixels up, at the chest), as
## the hero's body keeps their feet out of every wall, and a light inside a
## wall's cell is shut in, its whole pool gone dark under a north wall.
const LANTERN_AT := Vector2.ZERO
## How far the hero's lantern reaches untrimmed, in pixels.
const LANTERN_REACH := 96.0
## And under the ground (PIX-547), where it is the hero's light: a pool
## five or six cells across where the surface's is three.
const LANTERN_REACH_UNDER := 144.0
const BARE_REACH := 72.0
const BARE_ENERGY := 0.45
## Whether the lantern is tended for a map under the ground now.
var _under := false
## How much of its light the lantern gives now (PIX-559): it fades in over
## LANTERN_FADE seconds as the dark passes LANTERN_DARK, and out as it
## falls back, at once with Reduce motion and as a map is drawn
## (lantern_fade).
var lantern_lit := 0.0
const LANTERN_FADE := 1.0
## A light of no energy over everything for the first frames of a map
## drawn (PIX-559, warm()): the web's WebGL compiles a shader's lit variant
## the first frame a light touches what it draws, and the frame waits for
## it (the town's eleven made a frame of 110 ms as the lantern lit). Shown
## under the map's build, it compiles them there; then it goes, and the day
## is drawn unlit as before. With it, one clear instance at the hero's feet
## drawn as particles are (`_probe`): the walk's dust, which no map shows
## as it is drawn, was the last to compile as the lantern lit.
var _warm: DirectionalLight2D
var _probe: MultiMeshInstance2D
var _warm_frames := WARM_FRAMES
const WARM_FRAMES := 3
## The lights casting shadows now (PIX-490, NightShadows): the lamps
## nearest the hero, up to the cap, never the lantern; and how many of the
## flames burning could (the report's nightshadows=).
var casting: Array[PointLight2D] = []
var candidates := 0
## No cloud shadows, and plain daylight under the sky, while true: the
## harness's motion check (PIX-275) finds the hero by its shirt's exact reds,
## which a shadow drifting over it or the golden hours' tint change (PIX-526).
var clear_sky := false
## The air's noise (its fog, frost and mist): one seamless sheet, NOISE_PX
## square.
const NOISE_PX := 256
var noise: NoiseTexture2D


func _ready() -> void:
	darkness = CanvasModulate.new()
	# A story played over the world stands its actors in this light too
	# (Cutscene's world stage, PIX-253 step 9).
	darkness.add_to_group(&"world_light")
	world.add_child(darkness)
	_warm = DirectionalLight2D.new()
	_warm.energy = 0.0
	_warm.color = Color.BLACK
	world.add_child(_warm)
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_2D
	many.use_colors = true
	many.mesh = QuadMesh.new()
	many.instance_count = 1
	many.set_instance_color(0, Color.TRANSPARENT)
	_probe = MultiMeshInstance2D.new()
	_probe.multimesh = many
	_warm.add_child(_probe)
	# Its own layer, under the HUD's: only the world blooms.
	var layer := CanvasLayer.new()
	layer.layer = GLOW_LAYER
	world.add_child(layer)
	_layer = layer
	reflections = _screen_pass(layer, preload("res://shaders/reflections.gdshader"))
	clouds = _screen_pass(layer, preload("res://shaders/clouds.gdshader"))
	var shapes: Texture2D = preload("res://assets/world/cloud_shapes.png")
	(clouds.material as ShaderMaterial).set_shader_parameter("clouds", shapes)
	_air_copy = _copy(layer)
	air = _screen_pass(layer, preload("res://shaders/atmosphere.gdshader"))
	noise = soft_noise()
	(air.material as ShaderMaterial).set_shader_parameter("noise", noise)
	(air.material as ShaderMaterial).set_shader_parameter("clouds", shapes)
	air.visible = false
	_glow_copy = _copy(layer)
	bloom = _screen_pass(layer, preload("res://shaders/bloom.gdshader"))
	var app := DesktopLook.here()
	if app:
		_mask_copy = _copy(layer)
		glow_mask = _screen_pass(layer, preload("res://shaders/glow_mask.gdshader"))
		_wide_layer = CanvasLayer.new()
		_wide_layer.layer = GLOW_LAYER
		world.add_child(_wide_layer)
		glow_wide = _screen_pass(_wide_layer, preload("res://shaders/glow_wide.gdshader"))
		_show_wide(false)
	wear(DesktopLook.pick(app, HarnessFlags.given()))
	# The windows' light shapes made now (PIX-311), not in the frame a map
	# with windows is first drawn beside the hero.
	Lights.spill()
	Lights.shaft()


## Wears a look (DesktopLook.LOOKS): the canvas in linear HDR or not, and
## the wider glow or not. Only the desktop renderer can; the browser keeps
## its own look.
func wear(look: String) -> void:
	if glow_wide == null:
		look = DesktopLook.BROWSER
	DesktopLook.look = look
	DesktopLook.linear = DesktopLook.hdr(look)
	if glow_wide != null:
		var root := get_tree().root
		root.use_hdr_2d = DesktopLook.linear
		root.use_debanding = DesktopLook.linear
	RenderingServer.global_shader_parameter_set("world_linear", 1.0 if DesktopLook.linear else 0.0)


## While the title's backdrop covers the whole view (PIX-249), the passes
## rest: they would only draw over a world no one sees. They come back as
## it goes, the wider glow with the next frame's dark.
func rest(resting: bool) -> void:
	_layer.visible = not resting
	if resting and _wide_layer != null:
		_wide_layer.visible = false


func _show_wide(on: bool) -> void:
	glow_mask.visible = on
	_mask_copy.visible = on
	_wide_layer.visible = on


## A fresh copy of the screen for the passes after it.
func _copy(layer: CanvasLayer) -> BackBufferCopy:
	var copy := BackBufferCopy.new()
	copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	layer.add_child(copy)
	return copy


## A shader over the whole view, on `layer` after what's already there.
func _screen_pass(layer: CanvasLayer, shader: Shader) -> ColorRect:
	var rect := ColorRect.new()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = shader
	rect.material = material
	layer.add_child(rect)
	return rect


## The shaders' `relief` global, set each frame (PIX-528): Lights.RELIEF
## with Light relief on, 0 off, where every shader lights as before.
static func relief_strength() -> float:
	return Lights.RELIEF if GameState.settings.relief else 0.0


## The rim on what stands (PIX-531), every one of them: the player's Rim
## light in Options (PIX-546, GameSettings.rim), which the harness's
## `--rim off` sets for a run too.
static var rim_on: bool:
	get:
		return GameState.settings.rim
	set(value):
		GameState.settings.rim = value


## The shaders' `light_rim` global (PIX-531) when it is `dark_now` dark: none by
## day nor by a room's dim day, whole from where the hand lantern lights.
## The relief's setting is not read: the rim needs none of its normals.
static func rim_strength(dark_now: float) -> float:
	return Lights.RIM * smoothstep(Lights.RIM_DUSK, Lights.LANTERN_DARK, dark_now) if rim_on else 0.0


## The sun's rim, as strong as the shadows it casts are (`strength`,
## DayNight.sun's z under this sky): so none in a room, by night or in rain.
static func sun_rim(strength: float) -> float:
	return smoothstep(0.0, 0.5, strength) if rim_on else 0.0


## The rim of the sky over the burning village, on the Night of Ash: as strong
## as its red is over `map`, gone as its dawn greys.
func ash_rim(map: MapData) -> float:
	return rim_strength(dark) * ash_night(map) * (1.0 - ash_dawn)


## The moon's rim (PIX-545), as the shaders make it of `light_rim` and the
## sun's w: a clear night's under the sky, none through cloud, underground,
## indoors or through the Night of Ash's smoke.
func moon_rim(map: MapData, dark_now: float, overcast_now: float) -> float:
	return rim_strength(dark_now) * moon(map, dark_now, overcast_now)


## The shaders' `rim_flash` global (PIX-545, Storm sets it): the lightning's
## rim, as bright as its `flash` is now; none by day (`dark_now` is the
## hour's own, `hour_dark`: a storm's clouds make no night of its day), nor
## for the `soft` flash of Reduce motion or the Flashes option off.
static func flash_rim(dark_now: float, flash: float, soft: bool) -> float:
	return 0.0 if soft else rim_strength(dark_now) * flash


## The hero's lantern, at their feet: it burns only while they carry one
## (PIX-530, Lights.carried: no light follows a hero without one, the night
## is its lamps', windows', fires' and torches') and only shows when it's
## dark. Once Aske lives in Pixelheim he keeps it trimmed (PIX-255: his
## perk, the settlers' `lantern` share), and it reaches that much further,
## from the moment he comes home. The light stays on the hero unlit without
## one: the shadows read where the hero stands from it.
func give_lantern(player: Player) -> void:
	lantern = Lights.make(LANTERN_AT, lantern_reach(GameState.holdings.settler_share("lantern")), Lights.LANTERN, Lights.LANTERN_ENERGY, true)
	# The hero never blocks their own lantern (PIX-490).
	lantern.shadow_item_cull_mask = NightShadows.LANTERN
	player.add_child(lantern)
	_tend_lantern()
	GameState.settlers_changed.connect(_tend_lantern)
	GameState.inventory_changed.connect(_tend_lantern)


## How much further the lamp left on for the dead reaches.
const GRAVE_LAMP_SHARE := 0.5


## How far the hero's lantern reaches, in pixels, with `share` more: from
## the larger reach `under` the ground (PIX-547).
static func lantern_reach(share: float, under := false) -> float:
	return (LANTERN_REACH_UNDER if under else LANTERN_REACH) * (1.0 + share)


## How strongly it burns at full dark, more `under` the ground (PIX-547).
static func lantern_energy(under: bool) -> float:
	return Lights.LANTERN_ENERGY_UNDER if under else Lights.LANTERN_ENERGY


## The lantern trimmed as far as Aske keeps it, and lit only while the
## hero carries one: at energy 0 the frame keeps it hidden. Without one,
## under the ground, eyes used to the dark still make out who stands within
## arm's reach: goblins and hero were one black shape in the mine's corners.
func _tend_lantern() -> void:
	if is_instance_valid(lantern):
		# The lamp left on for the dead reaches further than any other.
		var lamp: bool = HeroRules.passives(GameState.hero, GameState.pack)["deadKeepOff"]
		var carried := Lights.held(GameState.pack) or Blizzard.flame > 0.0
		var share := GameState.holdings.settler_share("lantern") + (GRAVE_LAMP_SHARE if lamp else 0.0)
		Lights.reach(lantern, lantern_reach(share, _under) if carried or not _under else BARE_REACH)
		lantern.set_meta("energy", lantern_energy(_under) if carried else BARE_ENERGY if _under else 0.0)
		# The flame carried up to the Frostgate, as much of it as is left.
		if Blizzard.flame >= 0.0:
			Lights.reach(lantern, FLAME_REACH * lerpf(0.5, 1.0, Blizzard.flame))
			lantern.set_meta("energy", lantern_energy(true) * lerpf(0.45, 1.3, Blizzard.flame) if Blizzard.flame > 0.0 else 0.0)


## A map was just drawn (Arrival._draw_map): its lit shaders warmed under
## its build, and the lantern as lit as the dark there says.
func warm() -> void:
	_warm_frames = WARM_FRAMES


## The lantern's share lit `delta` seconds on from `lit` when it is
## `dark_now` dark: toward whole in the real dark (Lights.LANTERN_DARK),
## toward out under it, LANTERN_FADE seconds from one to the other; there
## at once when `snap`.
static func lantern_fade(lit: float, dark_now: float, delta: float, snap: bool) -> float:
	return move_toward(lit, 1.0 if dark_now >= Lights.LANTERN_DARK else 0.0, INF if snap else delta / LANTERN_FADE)


## Seamless soft noise for the air: big puffs with ragged rims.
static func soft_noise() -> NoiseTexture2D:
	var puffs := FastNoiseLite.new()
	puffs.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	puffs.frequency = 0.012
	puffs.fractal_octaves = 4
	puffs.seed = 7
	var texture := NoiseTexture2D.new()
	texture.width = NOISE_PX
	texture.height = NOISE_PX
	texture.seamless = true
	texture.noise = puffs
	return texture


## The shafts of light between the trees: how much a high sun's
## brighten what they cross, a low one's, amber, and the moon's.
const SHAFT_HIGH := Color(0.95, 0.8, 0.22)
const SHAFT_LOW := Color(1.75, 1.05, 0.14)
const SHAFT_MOON := Color(0.47, 0.85, 1.24)


## The shafts' light between the trees, by the shadows the sun casts
## (DayNight.sun) or the moon (moon_cast): the lower the sun, the longer its
## way through the air.
static func shaft_light(cast: Vector3, by_moon: bool) -> Color:
	if by_moon:
		return SHAFT_MOON * cast.z
	var low := clampf(inverse_lerp(DayNight.SHADOW_NOON, 1.0, Vector2(cast.x, cast.y).length()), 0.0, 1.0)
	return SHAFT_HIGH.lerp(SHAFT_LOW, low) * cast.z


## How far from the village's walls its fire still reddens the sky, in cells.
const ASH_SEEN := 14.0


## How much of the Night of Ash's red sky is over `map`: all of it in the
## village, through its dawn too, and outside its walls more the nearer the
## hero comes to them (Skyline), so the light at the gate is one light.
func ash_night(map: MapData) -> float:
	if GameState.progression.prologue == Prologue.DONE:
		return 0.0
	if map.id == "town":
		return 1.0
	if world.view == null or world.view.skyline.is_empty() or not is_instance_valid(world.player):
		return 0.0
	return ash_seen(world.view.skyline["block"], world.player.position / MapView.TILE)


## The same red `at` a cell outside the burning village's `walls`: whole at
## their foot, none ASH_SEEN cells off.
static func ash_seen(walls: Rect2i, at: Vector2) -> float:
	return 1.0 - smoothstep(0.0, ASH_SEEN, at.distance_to(at.clamp(Vector2(walls.position), Vector2(walls.end))))


## The moon's share (the sun's w): the night's dark under the sky, none
## through cloud, nor through the Night of Ash's smoke. The night is told by
## its state, not its colour: its dawn greys the light (ash_dawn) while the
## smoke still hangs.
func moon(map: MapData, darkness_now: float, overcast: float) -> float:
	if not Lights.under_sky(map):
		return 0.0
	return darkness_now * (1.0 - overcast) * (1.0 - ash_night(map))


## How dark the hour is under the open sky, whatever the clouds: how blue
## the land lies (region_tint's MOONLIT) and how far the figures are lifted
## off it (fighter's NIGHT_LIFT). None by day, indoors, underground or
## through the Night of Ash.
func night(map: MapData) -> float:
	return moon(map, hour_dark, 0.0)


## The light for `map` at this hour.
func light_for(map: MapData) -> Color:
	if map == null:
		return Lights.DAY
	if Lights.underground(map):
		# A region dungeon's floor may keep its own dark (PIX-255).
		return Color(map.light, 1.0) if map.light.a > 0.0 else Lights.UNDERGROUND
	if RoomArt.is_room(map.id):
		# A room cut into the rock lets no day in (PIX-582: Morvax's forge
		# was lit flat by a day it has no window for): its candles light it.
		return Lights.INDOOR_NIGHT if map.id in RoomArt.WINDOWLESS else Lights.indoor(sky_steps())
	var open := Lights.outdoor(sky_steps())
	if map.id in Seasons.LANDS:
		open = Lights.in_season(open, Seasons.sky(GameState))
	return open.lerp(Lights.ASH_NIGHT.lerp(Lights.ASH_DAWN, ash_dawn), ash_night(map))


## `light` under the rain's cloud, none of a low sun's warmth coming through
## it, and a thunderstorm's, darker still (PIX-491).
static func clouded(under: Color, rain: float, storm: float) -> Color:
	under = under.lerp(Color(minf(under.r, under.g), under.g, maxf(under.b, under.g)) * Weather.RAIN_LIGHT, rain)
	return under.lerp(under * Weather.STORM_LIGHT, storm)


## The hour and the weather on the ground round a room: the village's on the
## Night of Ash red with its fires.
func _light_yard(yard: RoomYard, storm: float) -> void:
	var now := sky_steps()
	var village := world.map.id.begins_with("town_")
	var under := Lights.outdoor(now)
	var burning := village and GameState.progression.prologue != Prologue.DONE
	if burning:
		under = Lights.ASH_NIGHT.lerp(Lights.ASH_DAWN, ash_dawn)
	elif world.map.id in RoomArt.WINDOWLESS:
		under = RoomYard.ROCK_LIGHT
	var rain := Weather.rain_at(steps()) if Weather.under_roof(world.map) else 0.0
	var snow := Weather.snow_at(steps()) if Weather.under_roof(world.map) else 0.0
	yard.shine(clouded(under, maxf(rain, SNOW_CLOUD * snow), storm), light, {
		"rain": rain, "gale": storm, "snow": 1.0 if world.map.id == "observatory" else snow,
		"fireflies": Motes.fireflies_at(Lights.darkness(under), rain) if village and Weather.village_rains() else 0.0,
		"shade": RoomYard.BURNING if burning else RoomYard.BLUE,
	})


## The steps the light is of: the game's own, or the hour a night asleep shows.
func steps() -> float:
	return hour if hour >= 0.0 else GameState.world.steps


## Where they have the sun in the season's sky: a winter's evening falls sooner.
func sky_steps() -> float:
	return DayNight.by_season(steps(), Seasons.sky(GameState))


func _process(delta: float) -> void:
	light = light_for(world.map)
	# The lantern burns up as the hero goes under the ground (PIX-547).
	if Lights.underground(world.map) != _under:
		_under = not _under
		_tend_lantern()
	# The motion check walks in plain daylight (PIX-526): it finds the hero by
	# the shirt's exact reds, which the golden hours' tint and grey change, as
	# a cloud's shadow does (clear_sky).
	if clear_sky and Lights.under_sky(world.map):
		light = Lights.DAY
	# Rain darkens and cools the light, and the lamps come up a little; under
	# rain, fog or snow the sky is all cloud.
	hour_dark = Lights.darkness(light)
	var rain := 0.0
	overcast = 0.0
	if world.atmosphere != null:
		rain = world.atmosphere.rain
		var frost: float = world.atmosphere.weights.get("frost", 0.0)
		overcast = maxf(rain, maxf(world.atmosphere.weights.get("mire", 0.0), SNOW_CLOUD * world.atmosphere.snowing))
		overcast = maxf(overcast, world.atmosphere.snowfall)
		light = Lights.frosted(light, frost)
		light = clouded(light, SNOW_CLOUD * world.atmosphere.snowfall, 0.0)
	# A thunderstorm's wind blows harder (PIX-491): the trees lean further, the
	# grass ripples more.
	# The one on the way up to the Frostgate too (Blizzard); and when that drops,
	# the light on the snow under a sky with nothing left in it.
	gale = maxf(world.storm.storm, Blizzard.blows) if world.storm != null and Lights.under_sky(world.map) else 0.0
	overcast = maxf(overcast, Blizzard.blows)
	light = light.lerp(light * OPEN_SKY, Blizzard.open_sky * (1.0 - hour_dark))
	light = clouded(light, rain, gale)
	light = light.lerp(light * HUSHED, hush)
	# Heard from a room, it darkens that too, the candles lit (Weather.lamps_lit).
	var indoors: float = world.storm.storm if world.storm != null and world.storm.inside else 0.0
	light = light.lerp(Lights.INDOOR_NIGHT, STORM_INDOORS * indoors)
	if world.view != null and world.view.yard != null:
		_light_yard(world.view.yard, indoors)
	# With owl drops in them, the dark is a colour and hides nothing (Brewing).
	if Brewing.under("owl", GameState.hero, GameState.world.steps):
		light = light.lerp(OWL, Lights.darkness(light) * 0.75)
	darkness.color = light
	RenderingServer.global_shader_parameter_set("world_tone", Vector4(light.r, light.g, light.b, night(world.map)))
	RenderingServer.global_shader_parameter_set("season", Seasons.now(GameState))
	RenderingServer.global_shader_parameter_set("seasoned", float(Lights.under_sky(world.map)))
	dark = Lights.darkness(light)
	bloom.visible = GameState.settings.glow
	_glow_copy.visible = bloom.visible
	_air_copy.visible = air.visible
	# A room blooms with the night outside, a little less (PIX-311): by its
	# own dim day its sunlit windows would glow into the dark round it.
	var glowing := dark
	if world.map != null and RoomArt.is_room(world.map.id):
		glowing = ROOM_GLOW * Lights.darkness(Lights.outdoor(sky_steps()))
	if bloom.visible:
		(bloom.material as ShaderMaterial).set_shader_parameter("strength", lerpf(GLOW_DAY, GLOW_NIGHT, glowing))
		(bloom.material as ShaderMaterial).set_shader_parameter("threshold", lerpf(GLOWS_FROM.x, GLOWS_FROM.y, glowing))
	if glow_wide != null:
		var wide := DesktopLook.wide(DesktopLook.look, glowing, GameState.settings.glow)
		_show_wide(wide > 0.0)
		(glow_wide.material as ShaderMaterial).set_shader_parameter("strength", wide)
		(glow_mask.material as ShaderMaterial).set_shader_parameter("threshold", lerpf(WIDE_FROM.x, WIDE_FROM.y, glowing))
	tick(delta)
	var at := world_view()
	_mirror_water(at)
	_drift_clouds(at, overcast)
	# The scenery's shadows follow the sun (PIX-449), and the moon once it is
	# gone: none indoors or underground, and none under a sky all cloud. The
	# moon (w) is the
	# night's dark under the sky (the roofs' rim, PIX-523): none through
	# cloud, nor through the Night of Ash's smoke.
	var outside := Lights.under_sky(world.map)
	var sun := DayNight.sun(sky_steps()) if outside else Vector3.ZERO
	var moonlight := moon(world.map, dark, overcast)
	var cast := sun if sun.z > 0.0 else DayNight.moon_cast(moon(world.map, dark, 0.0))
	RenderingServer.global_shader_parameter_set("sun", Vector4(cast.x, cast.y, cast.z * (1.0 - overcast), moonlight))
	shaft = shaft_light(cast, sun.z <= 0.0) * (1.0 - overcast)
	# The lamps and the lantern shape the art, with Light relief on (PIX-528).
	RenderingServer.global_shader_parameter_set("relief", relief_strength())
	# And rim what stands on its side facing them, in the dark (PIX-531).
	RenderingServer.global_shader_parameter_set("light_rim", rim_strength(dark))
	RenderingServer.global_shader_parameter_set("sun_rim", sun_rim(sun.z * (1.0 - overcast)))
	RenderingServer.global_shader_parameter_set("ash_rim", ash_rim(world.map))
	var still: bool = GameState.settings.reduce_motion
	_warm.visible = _warm_frames > 0
	if _warm.visible and is_instance_valid(lantern):
		_probe.global_position = lantern.global_position
	lantern_lit = lantern_fade(lantern_lit, dark, delta, still or _warm.visible)
	_warm_frames = maxi(_warm_frames - 1, 0)
	var t := GameClock.seconds()
	# The day through a room's window follows the sky, not the room's dark
	# (PIX-311), and dims under rain.
	var day := (1.0 - Lights.darkness(Lights.outdoor(sky_steps()))) * (1.0 - 0.5 * rain) * (1.0 - STORM_INDOORS * indoors)
	var flames: Array[PointLight2D] = []
	for node in get_tree().get_nodes_in_group("lights"):
		var lamp := node as PointLight2D
		var share: float = day if lamp.get_meta("by_day", false) else dark
		# Out, and staying so: a village's lamps all day long.
		if share == 0.0 and not lamp.visible:
			continue
		if lamp.has_meta("tint"):
			lamp.color = DesktopLook.canvas_color(lamp.get_meta("tint"), DesktopLook.linear)
		var energy := float(lamp.get_meta("energy", 1.0)) * share
		# The hero's lantern burns only in the real dark, fading in and out
		# (lantern_lit, PIX-559), and goes out at once as the fallen hero puts
		# it away (PIX-530): the glass in their hand is lit by this
		# (lantern.visible), so the pool never burns round a cold one.
		# A lamp's or a window's pool waits for its glass (LightsLayer._show, PIX-526).
		if lamp.get_meta("unlit", false) or (lamp == lantern and (lantern.get_parent() as Player).dead):
			energy = 0.0
		elif lamp == lantern:
			energy *= lantern_lit
		if lamp.get_meta("flicker", false) and not still:
			energy *= Lights.flicker(t, float(lamp.get_meta("phase", 0.0)), lamp.get_meta("blaze", false))
		# A way out breathes (PIX-292), held still with reduced motion.
		if lamp.get_meta("pulse", false) and not still:
			energy *= 1.0 + Lights.PULSE_DEPTH * sin(t * Lights.PULSE_SPEED)
		lamp.energy = energy
		lamp.visible = energy > 0.01
		if lamp.visible and lamp.has_meta("casts"):
			flames.append(lamp)
	_cast_shadows(flames, delta)


## The nearest of `flames` (the map's lamps, torches and fires burning
## now) cast shadows (PIX-490, NightShadows), never the lantern: on the floor
## alone (Lights.FLOOR), each leaving a share of its light in its shadow,
## a lamp's fading in and out as the hero nears and leaves it. Only where
## the map has occluders (not in a room), in the dark, and with the
## Shadows setting on.
func _cast_shadows(flames: Array[PointLight2D], delta: float) -> void:
	var on: bool = GameState.settings.shadows and is_instance_valid(lantern) and world.view != null \
		and not NightShadowsLayer.laid(world.view).is_empty()
	var cap := NightShadows.LAMPS if on else 0
	candidates = flames.size()
	var wanted: Array[PointLight2D] = []
	if on:
		var hero: Vector2 = (lantern.get_parent() as Node2D).global_position
		var far := PackedFloat32Array()
		for flame in flames:
			far.append(flame.global_position.distance_to(hero))
		for i in NightShadows.nearest(far, cap):
			wanted.append(flames[i])
	# Those casting already, then those wanted: each a step on.
	var now: Array[PointLight2D] = []
	# A lamp freed with its map is still in `casting` (PIX-496): asked for by
	# its type, it stopped the whole filter with an error, and the lamps
	# fading out were dropped still casting.
	var lamps: Array[PointLight2D] = []
	for light: Variant in casting:
		if is_instance_valid(light) and light != lantern:
			lamps.append(light)
	var busy := lamps.size()
	for light: PointLight2D in wanted:
		if not light in lamps:
			lamps.append(light)
	for light: PointLight2D in lamps:
		var before := float(light.get_meta("shade", 0.0))
		# A lamp gone out (the day, a doused fire) stops at once.
		var strength := NightShadows.faded(before, light in wanted, busy < cap, delta) if on and light.visible else 0.0
		busy += int(before == 0.0 and strength > 0.0)
		light.set_meta("shade", strength)
		light.shadow_enabled = strength > 0.0
		if strength > 0.0:
			light.shadow_color = NightShadows.left_in_shadow(strength)
			now.append(light)
	# The hero's own lantern casts none: shadows thrown out from the hero
	# read as a field of view (Tom, 2026-11-18).
	if is_instance_valid(lantern):
		lantern.shadow_enabled = false
	casting = now


## The world's clock and the wind, for the shaders: with reduced motion the
## clock stops and the wind drops.
func tick(delta: float) -> void:
	var still: bool = GameState.settings.reduce_motion
	if not still:
		time += delta
	wind = 0.0 if still else 1.0 + Weather.STORM_WIND * gale + (Weather.season_wind(world.map) if world != null else 0.0)
	RenderingServer.global_shader_parameter_set("world_time", time)
	RenderingServer.global_shader_parameter_set("world_wind", wind)


## The world under the screen: [its top-left corner, its size], in pixels.
func world_view() -> Array[Vector2]:
	var screen := get_viewport().get_visible_rect()
	var to_world := get_viewport().get_canvas_transform().affine_inverse()
	return [to_world * screen.position, to_world.basis_xform(screen.size)]


## The sea's piers and boats mirrored in it, on maps under the sky with water:
## on the Reach's plane (One Reach, PIX-269) the water of every map drawn
## round the hero's, laid out in the plane (Neighbours.mirror), the view in
## the plane's pixels, so nothing jumps at a line.
func _mirror_water(view: Array[Vector2]) -> void:
	var map: MapData = world.map
	var mirror := reflections.material as ShaderMaterial
	var laid: Dictionary = world.neighbours.mirror if world.neighbours != null else {}
	var version: int = world.neighbours.mirror_version if world.neighbours != null else 0
	if map != _water_of or version != _mirror_version:
		_water_of = map
		_mirror_version = version
		var wet := Lights.under_sky(map) and (not laid.is_empty() or map.grid.values().any(func(tile: String) -> bool: return PunyTerrain.ground_of(tile).begins_with("seawater")))
		reflections.visible = wet
		if wet and not laid.is_empty():
			mirror.set_shader_parameter("water_map", laid["texture"])
			mirror.set_shader_parameter("map_pixels", laid["cells"] * MapView.TILE)
			mirror.set_shader_parameter("mirror_origin", laid["origin"])
		elif wet:
			# The ground as drawn, so a feature's planks over drawn water
			# (MapView.drawn_as) are no bank to mirror (PIX-519).
			mirror.set_shader_parameter("water_map", PunyTerrain.water_map(world.view.look() if world.view != null else map.grid, map.size, map.id, map.shallows))
			mirror.set_shader_parameter("map_pixels", Vector2(map.size * MapView.TILE))
			mirror.set_shader_parameter("mirror_origin", world.plane_px() / MapView.TILE)
	if reflections.visible:
		var hulls := hulls_in(Rect2(view[0], view[1]), world.view.afloat) if world.view != null else PackedVector4Array()
		if hulls != _afloat:
			_afloat = hulls.duplicate()
			var off := world.plane_px()
			for i in hulls.size():
				hulls[i] += Vector4(off.x, off.y, off.x, 0.0)
			mirror.set_shader_parameter("afloat", hulls)
			mirror.set_shader_parameter("afloat_count", hulls.size())
		mirror.set_shader_parameter("view_origin", view[0] + world.plane_px())
		mirror.set_shader_parameter("view_size", view[1])


## As many as reflections.gdshader's `afloat` holds: read past its end, it gave whatever
## lay there, a mirror from the shore to the foot of the view.
const HULLS := 24


## Of what floats, what the water in `view` mirrors.
static func hulls_in(view: Rect2, afloat: PackedVector4Array) -> PackedVector4Array:
	var out := PackedVector4Array()
	for hull in afloat:
		if out.size() < HULLS and hull.z > view.position.x and hull.x < view.end.x and hull.y + hull.w > view.position.y and hull.y < view.end.y:
			out.append(hull)
	return out


## The cloud shadows lie on the world under the camera, by day under the
## sky; under an `overcast` sky there are none, and the mountain's top is over
## them.
func _drift_clouds(view: Array[Vector2], overcast: float) -> void:
	var amount := (1.0 - dark) * (1.0 - overcast) * CLOUD_SHADE if Lights.under_sky(world.map) and not clear_sky and world.map.style != MapView.SUMMIT else 0.0
	clouds.visible = amount > 0.0
	if not clouds.visible:
		return
	var sky := clouds.material as ShaderMaterial
	# The clouds drift over the plane, unbroken at a line (PIX-269).
	sky.set_shader_parameter("view_origin", view[0] + world.plane_px())
	sky.set_shader_parameter("view_size", view[1])
	sky.set_shader_parameter("depth", amount)
