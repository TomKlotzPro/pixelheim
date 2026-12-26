extends GutTest
## How a fight feels (PIX-226): the flash and the dissolve on a fighter's own
## material, what edges one, and what a fallen foe leaves.


func test_each_fighter_flashes_on_its_own() -> void:
	var one := Juice.fighter_material()
	var two := Juice.fighter_material()
	assert_ne(one, two, "a blow on one doesn't flash the pack")
	assert_eq(one.shader, Juice.FIGHTER_SHADER)
	var sprite: Sprite2D = autofree(Sprite2D.new())
	add_child(sprite)
	sprite.material = one
	Juice.flash(sprite)
	assert_eq(float(one.get_shader_parameter("flash")), 1.0, "pure white at the blow")
	var code: String = Juice.FIGHTER_SHADER.code
	assert_string_contains(code, "TEXTURE_PIXEL_SIZE", "it dissolves by the art's own pixels")
	var ink := RegEx.create_from_string("const float INK = ([0-9.]+);").search(code)
	assert_between(float(ink.get_string(1)), 54.0 / 255.0, 58.0 / 255.0, "our outline keeps its ink through it, and nothing lighter (PIX-497)")
	Juice.heats(sprite).call(0.6)
	assert_eq([one.get_shader_parameter("heat"), two.get_shader_parameter("heat")], [0.6, null], "its own outline heats, not the pack's")
	for still: bool in [false, true]:
		GameState.settings.reduce_motion = still
		Juice.sheens(sprite, Color.RED, true).call(0.5)
		assert_eq([one.get_shader_parameter("sheen"), one.get_shader_parameter("glint")], [Color(1, 0, 0, 0.5), 0.0 if still else 1.0], "edged in steel, its glint still with motion reduced")
	GameState.settings.reduce_motion = false


func test_a_fallen_foe_leaves_embers_or_dust() -> void:
	assert_ne(Juice.remains_color("fireborn"), Juice.remains_color("beasts"), "embers from the fireborn")
	assert_ne(Juice.remains_color("undead"), Juice.remains_color("beasts"), "cold motes from the undead")
	var remains: CPUParticles2D = autofree(Motes.make_remains())
	assert_true(remains.one_shot)
	assert_lt(remains.gravity.y, 0.0, "they drift up")


func test_the_hero_springs_back_with_feet_on_the_ground() -> void:
	assert_gt(Juice.SET_OFF.y, 1.0, "taller setting off")
	assert_lt(Juice.SETTLE.y, 1.0, "lower settling (PIX-243)")
	assert_lt(Juice.LAND.y, 1.0, "flatter landing a roll")
	assert_lt(Juice.SETTLE.x - 1.0, Juice.LAND.x - 1.0, "a stop settles more gently than a roll lands")
	# PIX-243: the feet stand where the hero's frames draw them, below the
	# middle of the cell, so a squash about them keeps them on the ground:
	# standing, setting off (the walk's rise) and swinging.
	var frames := Figures.frames(Figures.plain("warrior"))
	var size := float(Figures.frame_size(Figures.plain("warrior")))
	for anim in ["idle_down", "idle_right", "walk_down", "walk_right", "sword_down"]:
		var used := frames.get_frame_texture(anim, 0).get_image().get_used_rect()
		assert_eq(float(used.end.y) - size / 2.0, Figures.feet(Figures.plain("warrior")), anim)
