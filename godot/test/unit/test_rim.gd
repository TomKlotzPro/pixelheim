extends GutTest
## The lights' rim (PIX-531): its strength by how dark it is (none by day nor
## by a room's dim day), what the LightRig hands the shaders, which shaders
## take it (only what stands: the characters, the domed props, the
## see-through ones; never the ground, a house or a lamp's own post), and the
## villagers' one shared material.

var _rim_on := true


func before_each() -> void:
	_rim_on = LightRig.rim_on


func after_each() -> void:
	LightRig.rim_on = _rim_on


## PIX-546: Rim light in Options, on by default and remembered; off, the
## shaders' `light_rim` and `rim_flash` are 0 whatever the hour and the sky,
## so no lamp, moon, lightning or inner edge rims anything.
func test_the_setting_is_remembered_and_takes_every_rim_off() -> void:
	var path := "user://test_rim_settings.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var settings := GameSettings.new(path)
	settings.load_file()
	assert_true(settings.rim, "on, with no file yet")
	settings.rim = false
	settings.save_file()
	var again := GameSettings.new(path)
	again.load_file()
	assert_false(again.rim, "remembered off")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var read_only := GameState.settings.read_only
	GameState.settings.read_only = true
	GameState.settings.rim = true
	var options := OptionsScreen.new()
	var rows := options.rows_of(OptionsScreen.TABS.find("Display")).filter(func(row: Dictionary) -> bool: return row["label"] == "Rim light")
	assert_eq(rows.size(), 1, "a Rim light row on Display")
	assert_eq(rows[0]["value"], "On")
	(rows[0]["adjust"] as Callable).call(1)
	options.free()
	GameState.settings.read_only = read_only
	assert_false(GameState.settings.rim, "flipped off")
	assert_false(LightRig.rim_on, "the rig's one switch")
	assert_eq(LightRig.rim_strength(1.0), 0.0, "light_rim: none at night")
	assert_eq(LightRig.sun_rim(1.0), 0.0, "sun_rim: none at noon")
	assert_eq(LightRig.flash_rim(1.0, 1.0, false), 0.0, "rim_flash: none at a strike's height")
	var rig := LightRig.new()
	assert_eq(rig.moon_rim(MapData.load_by_id("town"), 1.0, 0.0), 0.0, "nor the moon's")
	rig.dark = 1.0
	assert_eq(rig.ash_rim(MapData.load_by_id("town")), 0.0, "nor the burning village's")
	rig.free()


func test_none_by_day_whole_in_the_dark() -> void:
	LightRig.rim_on = true
	assert_eq(LightRig.rim_strength(0.0), 0.0, "none by day")
	assert_eq(LightRig.rim_strength(Lights.darkness(Lights.INDOOR_DAY)), 0.0, "none by a room's dim day")
	assert_eq(LightRig.rim_strength(Lights.RIM_DUSK), 0.0, "none until the dusk")
	assert_eq(LightRig.rim_strength(Lights.LANTERN_DARK), Lights.RIM, "whole where the hand lantern lights")
	assert_eq(LightRig.rim_strength(1.0), Lights.RIM, "whole at night")
	LightRig.rim_on = false
	assert_eq(LightRig.rim_strength(1.0), 0.0, "--rim off holds it back")


func test_the_rig_hands_the_shaders_the_rim() -> void:
	assert_true(ProjectSettings.has_setting("shader_globals/light_rim"), "a global the shaders read")
	var rig := FileAccess.get_file_as_string("res://scripts/light_rig.gd")
	assert_string_contains(rig.substr(rig.find("func _process(")), "global_shader_parameter_set(\"light_rim\", rim_strength(dark))", "set every frame")


## Only what stands takes the rim, through the relief's one light().
func test_only_what_stands_is_rimmed() -> void:
	var rimmed := ["fighter.gdshader", "relief.gdshader", "see_through.gdshader", "sign.gdshader", "tree.gdshader"]
	for file in DirAccess.get_files_at("res://shaders"):
		if not file.ends_with(".gdshader"):
			continue
		var code := FileAccess.get_file_as_string("res://shaders/" + file)
		if file in rimmed:
			var define := code.find("#define RELIEF_RIM")
			assert_gt(define, -1, "%s rims" % file)
			assert_lt(define, code.find("#include \"res://shaders/relief.gdshaderinc\""), "%s defines it before the include" % file)
			var finds := "rim_bend(" if file == "tree.gdshader" else "RIM_FIND("
			assert_string_contains(code, finds, "%s finds which way its edge faces" % file)
			assert_lt(code.find(finds), code.find("\tRIM_SKY;\n" if file == "fighter.gdshader" else "\tMOONLIT_SKY;\n"), "%s takes the moon's tone once that is found (PIX-545)" % file)
		else:
			assert_false(code.contains("RELIEF_RIM"), "%s never rims (the ground, dungeon floors)" % file)
	var include := FileAccess.get_file_as_string("res://shaders/relief.gdshaderinc")
	var block := include.substr(include.find("#ifdef RELIEF_RIM\n\tif (light_rim > 0.0"))
	block = block.substr(0, block.find("#endif"))
	assert_string_contains(block, "light_rim > 0.0 && !LIGHT_IS_DIRECTIONAL", "a lamp's rim: nothing by day, never the lightning's sky")
	assert_string_contains(block, "LIGHT_IS_DIRECTIONAL && rim_flash > 0.0", "the lightning's own, by its flash (PIX-545)")
	assert_string_contains(include, "RIM_MOON_SHARE * light_rim * smoothstep(0.0, 0.7, sun.w)", "the moon's: nothing by day, by the moon's share")
	assert_string_contains(include, "#define RIM_AWAY(way) (rim_piece.z <= 0.0 ? 0.0", "no far side on what no light rims (a rising stair)")
	assert_true(ProjectSettings.has_setting("shader_globals/rim_flash"), "a global the shaders read")
	assert_string_contains(FileAccess.get_file_as_string("res://scripts/storm.gd"), "global_shader_parameter_set(\"rim_flash\", LightRig.flash_rim(world.lights.hour_dark, ", "set with every flash, by the hour's own dark: none at a storm's noon")
	assert_gt(Lights.darkness(Lights.DAY * Weather.RAIN_LIGHT * Weather.STORM_LIGHT), Lights.RIM_DUSK, "for a storm's day is dark enough to rim")


## A carved or plain piece never rims, nor a lamp's own post (its light pools
## at its foot, between its lanterns); every other domed piece does.
func test_a_lamps_post_is_never_rimmed() -> void:
	var post := Relief.lamp_post()
	assert_eq(post, Relief.lamp_post(), "one for every post")
	assert_eq(post.get_shader_parameter("relief_form"), Relief.DOMED, "domed as every prop")
	assert_eq(post.get_shader_parameter("relief_rimmed"), false, "never rimmed")
	assert_ne(Relief.material(Relief.DOMED, false).get_shader_parameter("relief_rimmed"), false, "a prop is")
	assert_string_contains(FileAccess.get_file_as_string("res://scripts/map_layers/props_layer.gd"), "post.material = Relief.lamp_post()")


## A way out's stair wears the fighters' shader to rise, but is a floor.
func test_a_rising_stair_is_never_rimmed() -> void:
	assert_string_contains(FileAccess.get_file_as_string("res://scripts/stair_rise.gd"), "_stair.material.set_shader_parameter(\"relief_rimmed\", false)")
	assert_string_contains(FileAccess.get_file_as_string("res://shaders/fighter.gdshader"), "if (relief_rimmed && !past) {\n\t\tRIM_FIND(0);")


## The villagers share one material of the fighters' shader (never flashed
## nor dissolved, so they still draw together); the hero and each foe keep
## their own.
func test_the_villagers_share_the_fighters_shader() -> void:
	var folk := Npc.rim_material()
	assert_eq(folk.shader, Juice.FIGHTER_SHADER, "rimmed as the hero and the foes")
	assert_eq(Npc.rim_material(), folk, "one for every villager")
	assert_string_contains(FileAccess.get_file_as_string("res://scripts/npc.gd"), "sprite.material = rim_material()")
	assert_ne(Juice.fighter_material(), Juice.fighter_material(), "a fighter's own")


## The sun rims what stands by day, as strongly as it casts shadows: none at
## night, indoors or under a covered sky.
func test_the_sun_rims_by_day() -> void:
	assert_true(ProjectSettings.has_setting("shader_globals/sun_rim"), "a global the shaders read")
	assert_eq(LightRig.sun_rim(0.0), 0.0, "no sun, no rim")
	assert_eq(LightRig.sun_rim(DayNight.sun(DayNight.DAY_CYCLE_STEPS * 0.25).z), 1.0, "whole by a clear day")
