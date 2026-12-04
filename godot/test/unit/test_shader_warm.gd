extends GutTest
## ShaderWarm (the stutters a player feels, 2026-12-04): every shader file
## the game has is on its list with each way the engine draws, one probe at
## a time, a frame unlit and a frame under a light that reaches nothing
## else; then it goes, its shaders kept, and a session does it once: a
## world made again mid-way takes the list up where it was.


func after_each() -> void:
	ShaderWarm.done = true
	ShaderWarm.left.clear()


func test_every_shader_file_is_on_the_list() -> void:
	var files := ShaderWarm.files()
	var here := 0
	for file in DirAccess.get_files_at(ShaderWarm.SHADERS):
		if file.ends_with(".gdshader"):
			here += 1
			assert_has(files, ShaderWarm.SHADERS.path_join(file))
	assert_gt(here, 20, "the shaders' folder is read")
	assert_eq(files.size(), here)


func test_one_probe_at_a_time_unlit_then_lit_then_gone() -> void:
	ShaderWarm.done = false
	ShaderWarm.kept.clear()
	var warm := ShaderWarm.new()
	add_child(warm)
	# Four ways to draw in Lights' four materials, then the game's own.
	var total := 16 + ShaderWarm.files().size()
	assert_eq(ShaderWarm.left.size(), total)
	assert_eq(warm._light.range_item_cull_mask, ShaderWarm.LIGHT_LAYER, "its light reaches its probes alone")
	warm._process(0.0)
	var first := warm._probe
	assert_eq(first.light_mask, ShaderWarm.LIGHT_LAYER)
	assert_false(warm._light.visible, "a frame with no light on it")
	warm._process(0.0)
	assert_true(warm._light.visible, "then a frame under the light")
	assert_eq(warm._probe, first)
	warm._process(0.0)
	assert_true(first.is_queued_for_deletion())
	assert_ne(warm._probe, first)
	assert_false(warm._light.visible)
	assert_eq(ShaderWarm.left.size(), total - 2)
	# The world made again (Continue pressed in the title's first second): the rest, not the list anew.
	warm.free()
	warm = ShaderWarm.new()
	add_child(warm)
	assert_eq(ShaderWarm.left.size(), total - 2)
	for frame in total * 2:
		if not warm.is_queued_for_deletion():
			warm._process(0.0)
	assert_true(warm.is_queued_for_deletion(), "gone once the last is drawn")
	assert_true(ShaderWarm.left.is_empty())
	assert_eq(ShaderWarm.kept.size(), ShaderWarm.files().size(), "the game's shaders kept: one let go is compiled again")
	var again := ShaderWarm.new()
	add_child(again)
	assert_true(again.is_queued_for_deletion(), "once a session")
