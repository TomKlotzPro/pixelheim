extends GutTest
## ShaderWarm (the stutters a player feels, 2026-12-04): every shader file
## the game has is on its list with each way the engine draws, a few probes
## at a time, a frame unlit and a frame under a light that reaches nothing
## else; then it goes, its shaders kept, and a session does it once: a
## world made again mid-way takes the list up where it was. The title's
## entrance waits for the last on a version's first launch, on the others for
## the slow few.

var _settings: GameSettings


func before_each() -> void:
	_settings = GameState.settings
	GameState.settings = GameSettings.new("user://test_shader_warm.cfg")
	GameState.settings.read_only = true
	ShaderWarm.kept.clear()


func after_each() -> void:
	GameState.settings = _settings
	ShaderWarm.done = true
	ShaderWarm.warming = false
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


func test_a_few_probes_at_a_time_unlit_then_lit_then_gone() -> void:
	ShaderWarm.done = false
	var warm := ShaderWarm.new()
	add_child(warm)
	# Four ways to draw in Lights' four materials, then the game's own.
	var total := 16 + ShaderWarm.files().size()
	assert_eq(ShaderWarm.left.size(), total)
	for file in ShaderWarm.SLOW:
		warm._process(0.0)
		assert_eq(warm._probes.size(), 1, "%s by itself" % file)
		warm._process(0.0)
	total -= ShaderWarm.SLOW.size()
	assert_eq(warm._light.range_item_cull_mask, ShaderWarm.LIGHT_LAYER, "its light reaches its probes alone")
	warm._process(0.0)
	assert_eq(warm._probes.size(), ShaderWarm.AT_ONCE)
	var first: CanvasItem = warm._probes[0]
	assert_eq(first.light_mask, ShaderWarm.LIGHT_LAYER)
	assert_false(warm._light.visible, "a frame with no light on it")
	warm._process(0.0)
	assert_true(warm._light.visible, "then a frame under the light")
	assert_eq(warm._probes[0], first)
	warm._process(0.0)
	assert_true(first.is_queued_for_deletion())
	assert_ne(warm._probes[0], first)
	assert_false(warm._light.visible)
	assert_eq(ShaderWarm.left.size(), total - 2 * ShaderWarm.AT_ONCE)
	# The world made again (Continue pressed in the title's first second): the rest, not the list anew.
	warm.free()
	warm = ShaderWarm.new()
	add_child(warm)
	assert_eq(ShaderWarm.left.size(), total - 2 * ShaderWarm.AT_ONCE)
	assert_true(ShaderWarm.warming)
	var entrance := TitleEntrance.new()
	entrance._process(0.05)
	assert_eq(entrance.t, 0.0, "the title's entrance waits for the last of them")
	entrance.free()
	for frame in total * 2:
		if not warm.is_queued_for_deletion():
			warm._process(0.0)
	assert_true(warm.is_queued_for_deletion(), "gone once the last is drawn")
	assert_false(ShaderWarm.warming)
	assert_eq(GameState.settings.drawn_version, SaveCodec.game_version())
	assert_true(ShaderWarm.left.is_empty())
	assert_eq(ShaderWarm.kept.size(), ShaderWarm.files().size(), "the game's shaders kept: one let go is compiled again")
	var again := ShaderWarm.new()
	add_child(again)
	assert_true(again.is_queued_for_deletion(), "once a session")


func test_the_next_launches_wait_for_the_slow_few() -> void:
	GameState.settings.drawn_version = SaveCodec.game_version()
	ShaderWarm.done = false
	var warm := ShaderWarm.new()
	add_child_autofree(warm)
	var frames := 0
	while ShaderWarm.warming and frames < 20:
		warm._process(0.0)
		frames += 1
	assert_eq(frames, 2 * ShaderWarm.SLOW.size() + 1, "a handful of frames")
	assert_eq(ShaderWarm.kept.slice(0, ShaderWarm.SLOW.size()).map(func(shader: Shader) -> String: return shader.resource_path.get_file().get_basename()), ShaderWarm.SLOW as Array)
	assert_eq(warm._probes.size(), 1, "the rest one by one as the title plays")
