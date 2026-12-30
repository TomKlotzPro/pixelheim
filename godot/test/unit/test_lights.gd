extends GutTest
## Light and darkness (PIX-221): the day's colours on its wheel, how dark
## each place is, lights that come up with the dark and flicker if they
## burn, and the world's words that the dark doesn't touch.


func after_each() -> void:
	GameState.progression.prologue = Prologue.DONE


func _at(share: float) -> float:
	return share * DayNight.DAY_CYCLE_STEPS


func test_the_day_turns_gold_then_peach_rose_violet_and_blue() -> void:
	# The golden hours (PIX-526): a gold morning and an hour of gold before
	# the evening's peach, the noon between them plain.
	assert_eq(Lights.outdoor(0.0), Lights.MORNING, "six is pale gold")
	assert_ne(Lights.outdoor(0.0), Lights.DAY, "six is no longer noon")
	assert_eq(Lights.outdoor(_at(2.0 / 24.0)), Lights.GOLD, "gold still at eight")
	assert_eq(Lights.outdoor(_at(3.5 / 24.0)), Lights.DAY, "plain daylight from half past nine")
	assert_eq(Lights.outdoor(_at(0.2)), Lights.DAY, "plain daylight")
	assert_eq(Lights.outdoor(_at(10.0 / 24.0)), Lights.DAY, "till four")
	assert_eq(Lights.outdoor(_at(11.0 / 24.0)), Lights.GOLD, "gold again at five")
	assert_eq(Lights.outdoor(_at(12.0 / 24.0)), Lights.PEACH, "peach at six in the evening")
	assert_eq(Lights.outdoor(_at(13.0 / 24.0)), Lights.AMBER, "amber at seven")
	assert_eq(Lights.outdoor(_at(14.0 / 24.0)), Lights.VIOLET, "violet at eight")
	assert_eq(Lights.outdoor(_at(0.75)), Lights.NIGHT, "a blue night")
	assert_eq(Lights.outdoor(_at(0.86)), Lights.NIGHT, "the night's end kept")
	assert_eq(Lights.outdoor(_at(0.93)), Lights.DAWN, "a gold dawn, where the Bells' dawn reads it")
	var wrap := Lights.outdoor(_at(1.0) - 0.01)
	assert_almost_eq(wrap.g, Lights.MORNING.g, 0.001, "the wheel comes round to the morning")
	assert_almost_eq(wrap.b, Lights.MORNING.b, 0.001)
	assert_eq(Lights.darkness(Lights.DAY), 0.0, "no lamp shows by day")
	assert_eq(Lights.darkness(Lights.NIGHT), 1.0, "every lamp shows at night")
	assert_lt(Lights.darkness(Lights.MORNING), 0.1, "the morning is bright")
	assert_lt(Lights.darkness(Lights.PEACH), Lights.darkness(Lights.AMBER), "the evening deepens")
	assert_lt(Lights.darkness(Lights.AMBER), Lights.darkness(Lights.VIOLET))
	assert_lt(Lights.darkness(Lights.VIOLET), 1.0, "and is not yet night")
	assert_true(Lights.PEACH.r > Lights.PEACH.g and Lights.PEACH.g > Lights.PEACH.b, "peach leans warm")
	assert_gt(Lights.AMBER.g, Lights.AMBER.b, "amber leans gold: a rose turned the pale roads salmon pink")
	var half_past := Lights.outdoor(_at(13.5 / 24.0))
	assert_gt(half_past.b, half_past.g, "and on its way to the violet it goes by rose")
	assert_true(Lights.VIOLET.b > Lights.VIOLET.r and Lights.VIOLET.b > Lights.VIOLET.g, "violet leans blue")
	for gold: Color in [Lights.MORNING, Lights.GOLD]:
		assert_true(gold.r > 1.0 and gold.r > gold.g and gold.g > gold.b, "gold, never grey")
	assert_gt(Lights.NIGHT.b, Lights.NIGHT.g * 1.5, "and the night blue")


func test_each_place_has_its_own_dark() -> void:
	var rig: Node = autofree(LightRig.new())
	var floor := MapData.new()
	floor.style = "cave"
	assert_eq(rig.light_for(floor), Lights.UNDERGROUND, "under the ground, whatever the hour")
	var room := MapData.load_by_id("town_inn")
	GameState.world.steps = _at(0.2)
	assert_eq(rig.light_for(room), Lights.INDOOR_DAY)
	GameState.world.steps = _at(0.75)
	assert_eq(rig.light_for(room), Lights.INDOOR_NIGHT, "a room at night, kinder than outside")
	GameState.world.steps = _at(0.2)
	assert_eq(rig.light_for(MapData.load_by_id("morvax_forge")), Lights.INDOOR_NIGHT, "a room in the rock by day: no window lets the day in (PIX-582)")
	GameState.world.steps = _at(0.75)
	var town := MapData.load_by_id("town")
	GameState.progression.prologue = Prologue.SCAVENGER
	assert_eq(rig.light_for(town), Lights.ASH_NIGHT, "the night the village burns")
	rig.ash_dawn = 1.0
	assert_eq(rig.light_for(town), Lights.ASH_DAWN, "and its dawn, grey over the ashes (PIX-543)")
	assert_lt(Lights.darkness(Lights.ASH_DAWN), Lights.RIM_DUSK, "light enough that nothing rims or burns as at night")


## From its road the burning village is as red as it is inside, and the night
## comes back the further one is from its walls: it was cold and blue there.
func test_the_night_reddens_toward_the_burning_village() -> void:
	var walls := Skyline.block(MapData.load_by_id("overworld").grid)
	assert_eq(LightRig.ash_seen(walls, Vector2(48.5, 42.5)), 1.0, "in the gate, all of it")
	assert_gt(LightRig.ash_seen(walls, Vector2(48.5, 38.5)), 0.7, "where the story starts, most of it")
	assert_between(LightRig.ash_seen(walls, Vector2(48.5, 34.0)), 0.2, 0.6, "on the great road, some")
	assert_eq(LightRig.ash_seen(walls, Vector2(48.5, 22.0)), 0.0, "over the river, none")


## A low sun comes rose through the snow country's cold air, never gold (on
## blue snow it was khaki); noon and night there are everywhere's.
func test_a_low_sun_is_rose_in_the_snow_country() -> void:
	var gold := Lights.outdoor(_at(0.02))
	assert_gt(gold.r, gold.b, "a low sun, gold everywhere else")
	var rose := Lights.frosted(gold, 1.0)
	assert_lt(rose.r - rose.b, (gold.r - gold.b) * 0.6, "half its gold gone in the snow")
	assert_lt(rose.g, gold.g, "for rose")
	assert_eq(Lights.frosted(gold, 0.0), gold, "and only there")
	var noon := Color(1.0, 1.0, 1.0)
	assert_eq(Lights.frosted(noon, 1.0), noon, "noon as it was")


## The moon shone through the Night of Ash's smoke from the first frame of
## its dawn's pan: the night was told by its colour, which the dawn greys.
func test_no_moon_through_the_night_of_ashs_smoke_or_its_dawn() -> void:
	var rig: LightRig = autofree(LightRig.new())
	var town := MapData.load_by_id("town")
	assert_eq(rig.moon(town, 1.0, 0.0), 1.0, "a clear night's moon")
	assert_eq(rig.moon(town, 1.0, 1.0), 0.0, "none through cloud")
	GameState.progression.prologue = Prologue.SCAVENGER
	for share: float in [0.0, 0.01, 0.5, 1.0]:
		rig.ash_dawn = share
		assert_eq(rig.moon(town, Lights.darkness(rig.light_for(town)), 0.0), 0.0, "none through the smoke, the dawn %s in" % share)
	var floor := MapData.new()
	floor.style = "cave"
	assert_eq(rig.moon(floor, 1.0, 0.0), 0.0, "none under the ground")


## The shafts of light between the trees: amber under a low sun, blue by the
## moon, gone with either.
func test_the_light_between_the_trees_is_the_suns_or_the_moons() -> void:
	var day := float(DayNight.DAY_CYCLE_STEPS)
	var noon := LightRig.shaft_light(DayNight.sun(day * 0.25), false)
	var evening := LightRig.shaft_light(DayNight.sun(day * 0.5), false)
	assert_gt(noon.r, noon.b, "the sun's is warm")
	assert_gt(evening.r / evening.g, noon.r / noon.g, "and amber as it sinks")
	assert_eq(LightRig.shaft_light(DayNight.sun(day * DayNight.SUNSET), false).g, 0.0, "gone with it")
	var night := LightRig.shaft_light(DayNight.moon_cast(1.0), true)
	assert_gt(night.b, night.r, "the moon's is blue")
	assert_eq(LightRig.shaft_light(DayNight.moon_cast(DayNight.MOON_FROM), true).g, 0.0, "and comes in from nothing")


## The moon's rim on what stands (PIX-545): a clear night's under the sky
## alone, and the lightning's, as bright as its flash, never the soft kind.
func test_the_moon_and_the_lightning_rim_what_stands() -> void:
	var rim_on := LightRig.rim_on
	LightRig.rim_on = true
	var rig: LightRig = autofree(LightRig.new())
	var town := MapData.load_by_id("town")
	assert_eq(rig.moon_rim(town, 1.0, 0.0), Lights.RIM, "whole under a clear night's moon")
	assert_eq(rig.moon_rim(town, 1.0, 1.0), 0.0, "none through cloud")
	assert_almost_eq(rig.moon_rim(town, 1.0, 0.5), 0.5 * Lights.RIM, 0.001, "half through half a sky of it")
	assert_eq(rig.moon_rim(town, 0.0, 0.0), 0.0, "none by day")
	assert_eq(rig.moon_rim(town, Lights.RIM_DUSK, 0.0), 0.0, "none until the dusk")
	var floor := MapData.new()
	floor.style = "cave"
	assert_eq(rig.moon_rim(floor, 1.0, 0.0), 0.0, "none under the ground")
	assert_eq(rig.moon_rim(MapData.load_by_id("town_smith"), 1.0, 0.0), 0.0, "none in a room")
	GameState.progression.prologue = Prologue.SCAVENGER
	assert_eq(rig.moon_rim(town, Lights.darkness(rig.light_for(town)), 0.0), 0.0, "none through the Night of Ash's smoke")
	assert_eq(LightRig.flash_rim(1.0, 1.0, false), Lights.RIM, "the lightning's, whole at its flash's height at night")
	assert_eq(LightRig.flash_rim(1.0, 0.25, false), 0.25 * Lights.RIM, "fading as the flash does")
	assert_eq(LightRig.flash_rim(1.0, 0.0, false), 0.0, "none between two strikes")
	assert_eq(LightRig.flash_rim(0.0, 1.0, false), 0.0, "none by day")
	assert_eq(LightRig.flash_rim(1.0, Weather.SOFT_LIGHT, true), 0.0, "none for the soft flash (Reduce motion, Flashes off)")
	LightRig.rim_on = false
	assert_eq(rig.moon_rim(MapData.load_by_id("town"), 1.0, 0.0) + LightRig.flash_rim(1.0, 1.0, false), 0.0, "--rim off holds both back")
	LightRig.rim_on = rim_on


## The Tin Lantern lights more underground (PIX-547: its pool was three
## cells wide in a cave): a larger reach and a stronger flame there, under a
## torch's blaze, Aske's trimming on top; the surface's night as it was.
func test_the_lantern_reaches_further_and_burns_brighter_underground() -> void:
	assert_eq(LightRig.lantern_reach(0.0), 96.0, "the surface's reach as it was")
	assert_eq(Lights.LANTERN_ENERGY, 0.3, "and its flame")
	assert_gt(LightRig.lantern_reach(0.0, true), LightRig.lantern_reach(0.0) * 1.4, "clearly further under the ground")
	assert_almost_eq(LightRig.lantern_reach(0.33, true), LightRig.LANTERN_REACH_UNDER * 1.33, 0.001, "Aske trims from the larger reach")
	assert_gt(LightRig.lantern_energy(true), LightRig.lantern_energy(false), "brighter there")
	assert_lt(LightRig.lantern_energy(true), Lights.TORCH_ENERGY, "under a torch's blaze")
	# The rig tends it as the hero goes down and comes back up.
	var items := GameState.pack.items.duplicate()
	var world: World = preload("res://test/bare_world.gd").new()
	add_child_autofree(world)
	world.map = MapData.load_by_id("town")
	var hero: Player = preload("res://test/bare_hero.gd").new()
	world.add_child(hero)
	var rig: LightRig = LightRig.new()
	rig.world = world
	world.add_child(rig)
	rig.give_lantern(hero)
	GameState.pack.add_item(Lights.HAND_LANTERN)
	GameState.pack_changed()
	var share: float = GameState.holdings.settler_share("lantern")
	for under: bool in [false, true, false]:
		world.map = MapData.load_by_id("seacave" if under else "town")
		rig._process(1.0 / 60.0)
		var where := "in the sea cave" if under else "in the town"
		assert_almost_eq(rig.lantern.texture_scale * Lights.TEXTURE_PX / 2.0, LightRig.lantern_reach(share, under), 0.001, "its reach " + where)
		assert_eq(float(rig.lantern.get_meta("energy")), LightRig.lantern_energy(under), "its flame " + where)
	GameState.pack.items = items


func test_a_light_comes_up_with_the_dark_and_fire_flickers() -> void:
	var lamp := Lights.make(Vector2(10, 20), 64.0, Lights.LAMP, 0.5, true)
	autofree(lamp)
	assert_eq(lamp.energy, 0.0, "the rig brings it up")
	assert_eq(float(lamp.get_meta("energy")), 0.5)
	assert_true(lamp.get_meta("flicker"))
	assert_true(lamp.is_in_group("lights"))
	assert_almost_eq(lamp.texture_scale * Lights.TEXTURE_PX, 128.0, 0.01, "reaching its radius")


func test_the_worlds_words_stay_bright() -> void:
	var tag: PanelContainer = autofree(PanelContainer.new())
	var label := Label.new()
	tag.add_child(label)
	Lights.unshade(tag)
	assert_eq((tag.material as CanvasItemMaterial).light_mode, CanvasItemMaterial.LIGHT_MODE_UNSHADED)
	assert_true(label.use_parent_material, "and what's in it")
	assert_eq(Lights.glow().blend_mode, CanvasItemMaterial.BLEND_MODE_ADD)
	assert_eq(Lights.glow().light_mode, CanvasItemMaterial.LIGHT_MODE_UNSHADED, "a glow is added to the night, not darkened by it")


## PIX-601: the Deepwood's pond mirrored Bertil's E. The E prompt stands
## on a layer of its own over the light's passes (the reflections, the
## clouds, the glow read the world drawn under them), under the HUD's, and
## following the camera so it stands where it did in the world.
func test_the_e_prompt_stands_over_the_reflections() -> void:
	var world: World = preload("res://test/bare_world.gd").new()
	add_child_autofree(world)
	var rig: LightRig = LightRig.new()
	rig.world = world
	world.add_child(rig)
	var interaction: Interaction = Interaction.new()
	interaction.world = world
	world.add_child(interaction)
	interaction.prompt.build_prompt()
	var layer := interaction.prompt.prompt_label.get_parent() as CanvasLayer
	assert_not_null(layer, "not in the world's canvas")
	assert_eq(layer.layer, LightRig.GLOW_LAYER, "the passes' layer, under the HUD's")
	assert_true(layer.follow_viewport_enabled, "moving with the camera")
	for passes: Node in world.get_children():
		if passes is CanvasLayer and passes != layer and (passes as CanvasLayer).layer == layer.layer:
			assert_gt(layer.get_index(), passes.get_index(), "drawn after the passes")
	# It bobbed, and leapt from one thing to the next: it stands where it is
	# put, and what comes next has it in a slide.
	world.fx = WorldFx.new()
	world.fx.world = world
	world.add_child(world.fx)
	var cap := interaction.prompt.prompt_label
	interaction.prompt._show_at(Vector2(100, 100))
	assert_eq(cap.position, Vector2(100, 100))
	assert_between(layer.offset.y, 0.5, 2.0, "it rises into its place")
	interaction.prompt._show_at(Vector2(120, 100))
	assert_eq(cap.position, Vector2(120, 100))
	assert_between(layer.offset.x, -19.5, -1.0, "on its way from the one before")
	for tick in 60:
		interaction.prompt._show_at(Vector2(120, 100))
	assert_eq([cap.position, layer.offset, cap.modulate.a], [Vector2(120, 100), Vector2.ZERO, 1.0], "and there it stays")


## PIX-222: the glow sits between the world and the HUD, and can be turned off.
func test_the_glow_sits_under_the_hud_and_can_be_turned_off() -> void:
	assert_lt(LightRig.GLOW_LAYER, 2, "under the HUD's layer, so the HUD never blooms")
	assert_eq(LightRig.GLOW_DAY, 0.0, "sunlit sand doesn't bloom")
	assert_gt(LightRig.GLOW_NIGHT, 0.0)
	var path := "user://test_glow_settings.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var settings := GameSettings.new(path)
	assert_true(settings.glow, "on unless turned off")
	settings.glow = false
	settings.save_file()
	var again := GameSettings.new(path)
	again.load_file()
	assert_false(again.glow, "remembered")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var shader := preload("res://shaders/bloom.gdshader")
	assert_string_contains(shader.code, "hint_screen_texture", "it blooms what the world drew")
