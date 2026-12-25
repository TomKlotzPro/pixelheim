extends GutTest
## areas: town travel
## The paintbox every hand draws from (tools/hand/kit.py) and its copy in the
## shaders (paintbox.gdshaderinc, written by tools/hand/water.py) hold the
## same colours.


func test_the_shaders_paintbox_is_the_hands() -> void:
	var kit := FileAccess.get_file_as_string("res://tools/hand/kit.py")
	var shader := (load("res://shaders/paintbox.gdshaderinc") as ShaderInclude).code
	var ramps := RegEx.create_from_string("const vec3 INK_(\\w+)\\[(\\d+)\\] = vec3\\[\\d+\\]\\(([^;]*)\\);").search_all(shader)
	assert_gt(ramps.size(), 5, "the ramps were read")
	for ramp in ramps:
		var line := RegEx.create_from_string("'%s':\\s*\\[([^\\]]*)\\]" % ramp.get_string(1).to_lower()).search(kit)
		assert_not_null(line, "%s is in the paintbox" % ramp.get_string(1))
		if line == null:
			continue
		var hexes := Array(line.get_string(1).split(",")).map(func(ink: String) -> String: return ink.strip_edges())
		var inks := RegEx.create_from_string("vec3\\(([\\d.]+), ([\\d.]+), ([\\d.]+)\\)").search_all(ramp.get_string(3))
		assert_eq(inks.size(), hexes.size(), ramp.get_string(1))
		for i in mini(inks.size(), hexes.size()):
			var colour := Color(float(inks[i].get_string(1)), float(inks[i].get_string(2)), float(inks[i].get_string(3)))
			var hex: String = hexes[i]
			# The shared darks are written by their names there.
			if hex.begins_with("'"):
				assert_eq(colour.to_html(false), hex.trim_prefix("'").trim_suffix("'"), "%s %d" % [ramp.get_string(1), i])
