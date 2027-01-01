extends GutTest
## Light relief (PIX-528, PIX-529): the option, kept and flipped, and what
## the LightRig hands the shaders for it; the rule that keeps
## it off exactly as before (every shader writing NORMAL_MAP lights through
## relief.gdshaderinc's light()); the plain pieces it dresses, in which form,
## and those it leaves; the stone it carves and the sheets' padding its taps
## rely on; and the lights' height.

var _kept := {}


func before_each() -> void:
	var settings := GameState.settings
	_kept = {"relief": settings.relief, "read_only": settings.read_only}
	# Never the player's own settings.cfg.
	settings.read_only = true


func after_each() -> void:
	GameState.settings.relief = _kept["relief"]
	GameState.settings.read_only = _kept["read_only"]


## On for a player with no settings file (PIX-546, as PIX-529 shipped); a
## file that says off keeps it off.
func test_on_by_default_and_remembered() -> void:
	var path := "user://test_relief_settings.cfg"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var settings := GameSettings.new(path)
	settings.load_file()
	assert_true(GameSettings.default_relief())
	assert_true(settings.relief, "on, with no file yet")
	settings.relief = false
	settings.save_file()
	var again := GameSettings.new(path)
	again.load_file()
	assert_false(again.relief, "remembered off")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func test_options_flip_it() -> void:
	var options := OptionsScreen.new()
	var row := _row(options, "Light relief")
	assert_false(row.is_empty(), "a Light relief row")
	GameState.settings.relief = true
	assert_eq(_row(options, "Light relief")["value"], "On")
	(row["adjust"] as Callable).call(1)
	assert_false(GameState.settings.relief, "flipped off")
	assert_eq(_row(options, "Light relief")["value"], "Off")
	(_row(options, "Light relief")["adjust"] as Callable).call(-1)
	assert_true(GameState.settings.relief, "and on again")
	options.free()


## What the LightRig hands the shaders each frame: nothing with the option
## off, so every shader lights as before.
func test_the_rig_hands_the_shaders_the_setting() -> void:
	GameState.settings.relief = false
	assert_eq(LightRig.relief_strength(), 0.0, "off: lit as before")
	GameState.settings.relief = true
	assert_eq(LightRig.relief_strength(), Lights.RELIEF, "on: the lights shape the art")
	var rig := FileAccess.get_file_as_string("res://scripts/light_rig.gd")
	assert_string_contains(rig.substr(rig.find("func _process(")), "global_shader_parameter_set(\"relief\", relief_strength())", "set every frame")


func _row(options: OptionsScreen, label: String) -> Dictionary:
	for row: Dictionary in options._build():
		if row.get("label", "") == label:
			return row
	return {}


func test_every_shader_with_a_normal_lights_through_the_relief() -> void:
	var include := FileAccess.get_file_as_string("res://shaders/relief.gdshaderinc")
	assert_string_contains(include, "void light()", "the light() that keeps it off as before")
	var dir := DirAccess.open("res://shaders")
	var found := 0
	for file in dir.get_files():
		if not file.ends_with(".gdshader"):
			continue
		var code := FileAccess.get_file_as_string("res://shaders/" + file)
		if code.contains("NORMAL_MAP"):
			found += 1
			assert_string_contains(code, "#include \"res://shaders/relief.gdshaderinc\"", "%s lights through the relief's light()" % file)
			assert_true(code.contains("RELIEF_FLAT"), "%s writes a flat normal when the relief is off" % file)
	assert_gt(found, 4, "the ground, the houses (flat), the plain pieces, see-through props, dungeons")


func test_dress_rounds_what_stands_and_carves_the_tile_layers() -> void:
	var root := Node2D.new()
	var bare := Sprite2D.new()
	var layer := TileMapLayer.new()
	var unshaded := Sprite2D.new()
	unshaded.material = Lights.unshaded()
	var shares := Sprite2D.new()
	shares.use_parent_material = true
	var flame := AnimatedSprite2D.new()
	var holder := Node2D.new()
	var deep := Sprite2D.new()
	holder.add_child(deep)
	for child: Node in [bare, layer, unshaded, shares, flame, holder]:
		root.add_child(child)
	Relief.dress(root)
	Relief.dress(root)
	assert_eq(bare.material, Relief.material(Relief.DOMED, false), "a bare sprite, domed")
	assert_eq(layer.material, Relief.material(Relief.CARVED, true), "a bare tile layer, carved")
	assert_eq(deep.material, Relief.material(Relief.DOMED, false), "however deep")
	assert_eq(unshaded.material, Lights.unshaded(), "never what has a material")
	assert_null(shares.material, "nor what wears its parent's")
	assert_eq(flame.material, Relief.material(Relief.PLAIN, false), "an animated sprite, flat")
	assert_eq(Relief.worn(root), 4, "dressed twice, the same four")
	root.free()
	# What lies under the actors: its tile layers carved, its sprites flat.
	var lying := Node2D.new()
	var rug := Sprite2D.new()
	var floor := TileMapLayer.new()
	lying.add_child(rug)
	lying.add_child(floor)
	Relief.dress(lying, false)
	assert_eq(rug.material, Relief.material(Relief.PLAIN, false), "a sprite lying flat")
	assert_eq(floor.material, Relief.material(Relief.CARVED, true), "a floor, carved")
	lying.free()
	for form: int in [Relief.CARVED, Relief.DOMED]:
		for tiles: bool in [false, true]:
			var made := Relief.material(form, tiles)
			assert_eq(made.get_shader_parameter("relief_form"), form)
			assert_eq(made.get_shader_parameter("relief_tiles"), tiles)


## The hero's ailment icon, a foe's or a villager's ground shadow, the
## dodge's ghost among the actors: characters stay as they were.
func test_dress_leaves_the_characters() -> void:
	var root := Node2D.new()
	var hero := CharacterBody2D.new()
	var icon := Sprite2D.new()
	hero.add_child(icon)
	var folk := AnimatableBody2D.new()
	var shadow := Sprite2D.new()
	folk.add_child(shadow)
	root.add_child(hero)
	root.add_child(folk)
	Relief.dress(root)
	Relief.dress(icon)
	assert_null(icon.material, "the hero's ailment icon")
	assert_null(shadow.material, "a villager's ground shadow")
	assert_true(Relief.on_character(icon))
	assert_false(Relief.on_character(root))
	root.free()
	var code := FileAccess.get_file_as_string("res://scripts/player_drawing.gd")
	assert_string_contains(code.substr(code.find("func leave_ghost()")), "ghost.use_parent_material = true", "the dodge's ghost, added among the actors")


## Whatever the town draws with no material of its own wears the relief's,
## with the pack or without: none is left flat by a place that makes it,
## but a sprite lying under the actors; and each toning material its form.
func test_a_drawn_town_leaves_no_plain_piece_flat() -> void:
	var data := MapData.load_by_id("town")
	var root := Node2D.new()
	add_child_autofree(root)
	var standing := Node2D.new()
	root.add_child(standing)
	var view := MapView.new(data, standing)
	view.plan(data.spawn)
	view.build(root)
	var flat := []
	for top: Node in [view.under, view.stand]:
		for piece: Node in top.find_children("*", "", true, false):
			var item := piece as CanvasItem
			if (piece is TileMapLayer or (piece is Sprite2D and top == view.stand)) and item.material == null and not item.use_parent_material and not Relief.on_character(piece):
				flat.append(item.get_path())
	assert_eq(flat, [], "every plain piece dressed")
	assert_gt(Relief.worn(view.under) + Relief.worn(view.stand), 0)
	for plain: Material in [view.ground_layer.material, view.ground_tint]:
		assert_true((plain as ShaderMaterial).get_shader_parameter("relief_form") in [null, Relief.PLAIN], "the ground plain")
	for stands: ShaderMaterial in [view.decor_still]:
		assert_eq(stands.get_shader_parameter("relief_form"), Relief.DOMED, "the decor and trees domed")
		assert_eq(stands.get_shader_parameter("relief_tiles"), false, "as sprites")
	assert_eq(view.canopy.get_shader_parameter("relief_form"), Relief.DOMED, "the forest's crowns domed")
	assert_true(view.canopy.get_shader_parameter("relief_tiles") in [null, true], "as tiles")
	# Cloth hangs flat wherever a place hangs it, at any age: a garland's and a
	# line's washing, in the wind's own shader (PIX-521).
	assert_string_contains(FileAccess.get_file_as_string("res://shaders/sway.gdshaderinc"), "NORMAL_MAP = RELIEF_FLAT;")
	KeptGround.forget()


## The relief's taps keep to a tile at RELIEF_PITCH 18 on a tile layer's
## sheet: a TileSet pads each 16 px tile with a copy of its edge.
func test_the_tile_sheets_are_padded_as_the_relief_reads_them() -> void:
	var sets: Array[TileSet] = [PunyTerrain.tileset(), GroundDetail.tileset()]
	for tileset: TileSet in sets:
		for i: int in tileset.get_source_count():
			var source := tileset.get_source(tileset.get_source_id(i)) as TileSetAtlasSource
			assert_eq(source.texture_region_size, Vector2i(16, 16))
			assert_eq(source.separation, Vector2i.ZERO)
			assert_eq(source.margins, Vector2i.ZERO)
			assert_true(source.use_texture_padding, "padded")


## Relief's forms and the shader's are the same numbers; a CC0 sheet's tile
## layer carves only in the dungeons' own shader (a ruin's thin bricks
## turned to a checker).
func test_the_forms_match_the_shader() -> void:
	var include := FileAccess.get_file_as_string("res://shaders/relief.gdshaderinc")
	for line: String in ["RELIEF_PLAIN = %d;" % Relief.PLAIN, "RELIEF_CARVED = %d;" % Relief.CARVED, "RELIEF_DOMED = %d;" % Relief.DOMED, "RELIEF_PITCH = 18.0;", "#define RELIEF_OTHER_JOINT 0.0"]:
		assert_string_contains(include, line)
	var dungeon := FileAccess.get_file_as_string("res://shaders/dungeon.gdshader")
	var asks := dungeon.find("#define RELIEF_OTHER_JOINT RELIEF_JOINT")
	assert_gt(asks, -1, "the dungeons' stone carves")
	assert_lt(asks, dungeon.find("#include \"res://shaders/relief.gdshaderinc\""), "set before the include")


## A round light's height keeps its reach in what lies past the point, too
## little to turn its light, and flat ground pools it by that (Lights.reach,
## light_pool.gdshaderinc); a window's spill keeps its own under the point.
func test_the_lights_stand_over_the_art() -> void:
	var light := Lights.make(Vector2.ZERO, 64.0, Lights.LAMP, 1.0)
	assert_almost_eq(light.height, Lights.RELIEF_HEIGHT, 0.2)
	assert_almost_eq((light.height - Lights.RELIEF_HEIGHT) * Lights.REACH_PACK, 64.0, 0.01, "its reach")
	light.texture = Lights.spill()
	Lights.reach(light, 48.0)
	assert_almost_eq((light.height - Lights.RELIEF_HEIGHT) * Lights.REACH_PACK, -48.0, 0.01, "a window's, told from a lamp's")
	light.free()
	var pool := FileAccess.get_file_as_string("res://shaders/light_pool.gdshaderinc")
	assert_string_contains(pool, "LIGHT_HEIGHT = %.1f;" % Lights.RELIEF_HEIGHT)
	assert_string_contains(pool, "LIGHT_PACK = %.1f;" % Lights.REACH_PACK)


## `file`'s code with what it includes.
func _whole(file: String) -> String:
	var out := ""
	for line in FileAccess.get_file_as_string("res://shaders/" + file).split("\n"):
		out += _whole(line.get_slice("\"", 1).get_file()) if line.begins_with("#include") else line + "\n"
	return out


## Drawn where no lamp reaches: over the view on a layer of its own, in a
## screen, or taking no light at all.
const UNDER_NO_LAMP := ["atmosphere", "book_pencil", "book_plate", "book_tree", "clouds", "crt", "flight_clouds", "groove", "lamplight", "map_paper", "mist", "reflections", "sea_haze"]


## Every lamp mixes (Lights.make), and a shader's light() answers for it
## (LAMP_SHOWS); one left with Godot's own came out near black under a lamp.
func test_every_shader_answers_a_lamp() -> void:
	for file in DirAccess.get_files_at("res://shaders"):
		if not file.ends_with(".gdshader") or file.get_basename() in UNDER_NO_LAMP:
			continue
		var code := _whole(file)
		if code.contains("void light()"):
			assert_string_contains(code, "LAMP_SHOWS(", file)
			assert_false(code.contains("SHADOW_MODULATE.rgb = COLOR"), "%s leaves its shadows to LAMP_SHOWS" % file)
		else:
			assert_string_contains(code, "unshaded", "%s has no light() of its own, and lamps reach it" % file)
	var lamp: PointLight2D = autofree(Lights.make(Vector2.ZERO, 10.0, Lights.LAMP, 1.0))
	assert_eq(lamp.blend_mode, Light2D.BLEND_MODE_MIX)
	var rig := FileAccess.get_file_as_string("res://scripts/light_rig.gd")
	assert_string_contains(rig, "\"world_tone\", Vector4(light.r, light.g, light.b, night(world.map))")


## A constant of moonlit.gdshaderinc, its numbers.
func _moonlit(name: String) -> PackedFloat64Array:
	var line := RegEx.create_from_string("const \\w+ %s = (?:vec\\d\\()?([^);]+)" % name).search(FileAccess.get_file_as_string("res://shaders/moonlit.gdshaderinc"))
	return line.get_string(1).split_floats(",")


## A figure's colour as the night shows it (night_lifts).
func _by_night(c: Color) -> Color:
	var warm := _moonlit("LIFT_WARM")
	var pale := smoothstep(0.6, 0.95, c.r * 0.299 + c.g * 0.587 + c.b * 0.114)
	var skin := smoothstep(warm[0], warm[1], c.r - c.b)
	var out := Color.BLACK
	for i in 3:
		var fur := _moonlit("NIGHT_LIFT")[i]
		var lift := lerpf(fur, lerpf(fur * (1.0 - _moonlit("LIFT_PALE")[0]), _moonlit("LIFT_SKIN")[i], skin), pale)
		out[i] = c[i] * minf(1.0 + lift, maxf(_moonlit("LIFT_MOST")[0] / Lights.NIGHT[i], 1.0)) * Lights.NIGHT[i]
	return out


## Pale skin, taken for white fur, was slate between its own brown shades.
func test_every_skin_is_skin_by_night() -> void:
	var skins: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/world/hero/hero.json"))["swap"]["skin"]
	for skin: String in skins:
		var under := 0.0
		for tone: String in skins[skin]:
			var shown := _by_night(Color(tone))
			assert_gt(shown.get_luminance(), under, "%s's %s is lighter than the tone under it" % [skin, tone])
			# Its darkest lines are plum by day too.
			if Color(tone).r - Color(tone).b > 0.12:
				assert_gt(shown.r - maxf(shown.g, shown.b), 0.03, "%s's %s is warm" % [skin, tone])
			under = shown.get_luminance()


## However many lamps burn by them, a figure is no lighter than drawn: each
## mixes towards its own day, in a room and a cave as under the sky.
func test_a_figure_never_adds_its_lamps() -> void:
	var code := FileAccess.get_file_as_string("res://shaders/fighter.gdshader")
	for line: String in ["#define FIGURE", "#define LAMPS_MIX true"]:
		assert_between(code.find(line), 0, code.find("relief.gdshaderinc\""), "%s, before the light it changes" % line)
