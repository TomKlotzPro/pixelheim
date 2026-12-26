extends GutTest
## The game's parts still fit together: every script parses against the
## others (a function renamed on one branch, called by its old name on
## another) and every shader compiles (one that doesn't draws plain tiles and
## says so only in the log). Seconds, where the whole suite takes minutes: run
## it alone after a merge.


func test_every_script_loads() -> void:
	var broken: Array[String] = []
	var files := _files("res://scripts", ".gd") + _files("res://test", ".gd") + _files("res://tools", ".gd")
	for path in files:
		var script := load(path) as GDScript
		if script == null or not script.can_instantiate() and not script.is_abstract():
			broken.append(path)
	assert_gt(files.size(), 500, "the scripts were found")
	assert_eq(broken, [] as Array[String], "every script loads")


func test_every_shader_compiles() -> void:
	var broken: Array[String] = []
	for path in ShaderWarm.files():
		var said := get_errors().size()
		RenderingServer.get_shader_parameter_list((load(path) as Shader).get_rid())
		if get_errors().size() > said:
			broken.append(path)
	assert_eq(broken, [] as Array[String], "every shader compiles")



## A browser hands a shader sixteen pictures, and Godot binds its own from the
## ninth on (canvas.glsl: normals, shadows, lights): a ninth of ours reads as
## one of those there, though every desktop draws it right.
func test_no_shader_reads_more_pictures_than_a_browser_gives() -> void:
	var over: Array[String] = []
	for path in ShaderWarm.files():
		var pictures := RenderingServer.get_shader_parameter_list((load(path) as Shader).get_rid()).filter(func(each: Dictionary) -> bool: return each["type"] == TYPE_OBJECT)
		if pictures.size() > 8:
			over.append("%s: %d" % [path, pictures.size()])
	assert_eq(over, [] as Array[String], "eight pictures at most")


## Some phones' browsers refuse a picture wider or higher than 4096: a sheet
## that is gets folded by the hand that writes it (kit.grid).
func test_no_picture_is_bigger_than_a_phones_browser_takes() -> void:
	var over: Array[String] = []
	for path in _files("res://assets/world", ".png.import"):
		var size := (load(path.trim_suffix(".import")) as Texture2D).get_size()
		if maxf(size.x, size.y) > 4096.0:
			over.append("%s: %s" % [path, size])
	assert_eq(over, [] as Array[String], "4096 either way at most")


func _files(folder: String, ending: String) -> Array[String]:
	var out: Array[String] = []
	for file in DirAccess.get_files_at(folder):
		if file.ends_with(ending):
			out.append(folder.path_join(file))
	for inner in DirAccess.get_directories_at(folder):
		out.append_array(_files(folder.path_join(inner), ending))
	return out
