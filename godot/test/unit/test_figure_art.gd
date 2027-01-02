extends GutTest
## Figures drawn by our own hand (FigureArt): a sheet and what is said of it
## become the animations the game plays, and every sheet that stands in
## assets/world/<folder>/ is as its json says.

const SIZE := 8


## A sheet of `rows` facings, a stand and two steps, each cell a grey of its
## own with one white pixel on its right: which way it goes.
func _sheet(rows: int) -> ImageTexture:
	var image := Image.create(SIZE * 4, SIZE * rows, false, Image.FORMAT_RGBA8)
	for row in rows:
		for column in 3 if row > 0 else 4:
			image.fill_rect(Rect2i(column * SIZE + 2, row * SIZE + 2, 4, 5), Color8(10 + row * 40 + column * 8, 0, 0))
			image.set_pixel(column * SIZE + 5, row * SIZE + 3, Color.WHITE)
	return ImageTexture.create_from_image(image)


func _cut(rows: int) -> SpriteFrames:
	var sheet := _sheet(rows)
	return FigureArt.cut(sheet, Figures.mirrored(sheet), {
		"cell": [SIZE, SIZE], "foot": [4, 7], "columns": {
			"idle": {"at": 0, "frames": 1, "fps": 4, "loop": true}, "walk": {"at": 1, "frames": 2, "fps": 9, "loop": true},
			"task": {"at": 3, "frames": 1, "fps": 4, "loop": true},
		},
	})


## The grey and the side of the white pixel in a frame.
func _seen(frames: SpriteFrames, anim: String, frame := 0) -> Array:
	var image := frames.get_frame_texture(anim, frame).get_image()
	return [image.get_pixel(3, 5).r8, "right" if image.get_pixel(5, 3) == Color.WHITE else "left" if image.get_pixel(2, 3) == Color.WHITE else "?"]


func test_a_person_has_a_front_a_side_and_a_back() -> void:
	var frames := _cut(3)
	assert_eq(_seen(frames, "idle_down"), [10, "right"])
	assert_eq(_seen(frames, "walk_right", 1), [66, "right"])
	assert_eq(_seen(frames, "walk_left", 0), [58, "left"], "the side mirrored, its frames in order")
	assert_eq(_seen(frames, "walk_left", 1), [66, "left"])
	assert_eq(_seen(frames, "idle_up"), [90, "right"])
	assert_eq(frames.get_animation_speed("walk_down"), 9.0)
	assert_true(frames.has_animation("task_down"))
	assert_false(frames.has_animation("task_left"), "a gesture is drawn from the front only")


func test_a_beast_keeps_the_side_it_last_showed() -> void:
	var sprite: AnimatedSprite2D = autofree(AnimatedSprite2D.new())
	sprite.sprite_frames = _cut(2)
	assert_eq(_seen(sprite.sprite_frames, "walk_up"), [58, "right"], "away from us")
	assert_eq(_seen(sprite.sprite_frames, "walk_left"), [18, "left"])
	assert_eq(FigureArt.side(sprite, "down"), "down")
	sprite.play("walk_left")
	assert_eq(FigureArt.side(sprite, "up"), "up_left")
	sprite.play("walk_up_left")
	assert_eq(FigureArt.side(sprite, "down"), "down_left")
	assert_eq(FigureArt.side(sprite, "right"), "right")
	sprite.sprite_frames = _cut(3)
	sprite.play("walk_left")
	assert_eq(FigureArt.side(sprite, "down"), "down", "a person has a front")


## A sheet folded onto a second line is cut as the same one unfolded.
func test_a_folded_sheet_is_the_same_figure() -> void:
	var folded := Image.create(SIZE * 2, SIZE * 4, false, Image.FORMAT_RGBA8)
	var whole := _sheet(2).get_image()
	for column in 4:
		folded.blit_rect(whole, Rect2i(column * SIZE, 0, SIZE, SIZE * 2), Vector2i(column % 2 * SIZE, column / 2 * SIZE * 2))
	var sheet := ImageTexture.create_from_image(folded)
	var frames := FigureArt.cut(sheet, Figures.mirrored(sheet), {
		"cell": [SIZE, SIZE], "foot": [4, 7], "line": 2, "rows": ["towards", "away"], "columns": {
			"idle": {"at": 0, "frames": 1, "fps": 4, "loop": true}, "walk": {"at": 1, "frames": 2, "fps": 9, "loop": true},
		},
	})
	var flat := _cut(2)
	for anim: String in frames.get_animation_names():
		for i in frames.get_frame_count(anim):
			assert_eq(_seen(frames, anim, i), _seen(flat, anim, i), "%s %d" % [anim, i])
	assert_eq(_seen(frames, "walk_left", 1), [26, "left"], "over the fold, mirrored")


## A blow takes the time its rule gives it, however many frames it's drawn in.
func test_blows_take_the_time_they_took() -> void:
	var sheet := _sheet(3)
	for count: int in [1, 3]:
		var frames := FigureArt.cut(sheet, sheet, {"cell": [SIZE, SIZE], "columns": {"attack": {"at": 0, "frames": count, "fps": 30, "loop": false}}})
		assert_almost_eq(count / frames.get_animation_speed("attack_down"), 0.3, 0.001, "%d frames" % count)


func test_what_fell_lies_a_moment() -> void:
	var sheet := _sheet(3)
	var frames := FigureArt.cut(sheet, sheet, {"cell": [SIZE, SIZE], "columns": {"death": {"at": 0, "frames": 3, "fps": 8, "loop": false}}})
	assert_eq(range(3).map(func(i: int) -> float: return frames.get_frame_duration("death_down", i)), [1.0, 1.0, FigureArt.LIES])


## Those that camp sit by their fire and sleep by it, whichever way they turn
## and whichever coat they wear: whole in their cell, and lying lower than they
## stand.
func test_those_that_camp_sit_and_lie() -> void:
	for id: String in ["goblin", "goblin_digger", "goblin_spear", "orc", "pirate", "pirate_gunner", "pirate_captain", "turncoat", "turncoat_bowman", "cutthroat", "skeleton", "troll", "wolf", "frost_wolf", "yeti", "wyvern", "golem", "crab"]:
		for spec: Dictionary in Figures.coats(id):
			var frames := Figures.frames(spec)
			var lit := FigureArt.lit(spec)
			if lit:
				assert_eq(load(FigureArt.FOLDER + String(spec["sheet"]) + "_lit.png").get_size(), FigureArt.texture(spec).get_size(), "%s: its lit sheet" % spec["sheet"])
			for way: String in Figures.DIRS:
				var stands := Ink.used(frames.get_frame_texture("idle_" + way, 0))
				var rests := PackedStringArray(["sit_" + way, "lie_" + way])
				# The captain keeps the watch himself; the great ones and the crab
				# only sleep.
				if id == "pirate_captain":
					rests.remove_at(1)
				elif id in ["yeti", "wyvern", "golem", "crab"]:
					rests.remove_at(0)
				for anim in rests:
					var what := "%s: %s" % [spec["sheet"], anim]
					assert_true(frames.has_animation(anim), what)
					assert_true(frames.get_animation_loop(anim), what)
					for i in frames.get_frame_count(anim):
						var ink := Ink.used(frames.get_frame_texture(anim, i))
						assert_true(Rect2i(Vector2i.ZERO, FigureArt.cell(spec)).grow(-1).encloses(ink), "%s %d touches its cell's edge" % [what, i])
						if anim.begins_with("lie"):
							assert_gt(ink.position.y, stands.position.y, "%s %d is lower than it stands" % [what, i])


func test_every_sheet_is_as_its_json_says() -> void:
	var seen := 0
	for folder: String in DirAccess.get_directories_at(FigureArt.FOLDER) if DirAccess.dir_exists_absolute(FigureArt.FOLDER) else PackedStringArray():
		# The hero's are layers (test_outfit), the spells' are strips (test_skill_fx),
		# and a picture or two with no one in it says nothing.
		if folder in ["hero", "spells"] or not FileAccess.file_exists("%s%s/%s.json" % [FigureArt.FOLDER, folder, folder]):
			continue
		var said: Variant = JSON.parse_string(FileAccess.get_file_as_string("%s%s/%s.json" % [FigureArt.FOLDER, folder, folder]))
		for name: String in said:
			if not ResourceLoader.exists("%s%s/%s.png" % [FigureArt.FOLDER, folder, name]):
				continue
			# What of one passes over another (the horse's neck) is no figure.
			if said[name].has("over"):
				continue
			seen += 1
			var spec := {"sheet": "%s/%s" % [folder, name], "family": FigureArt.FAMILY}
			var cell := FigureArt.cell(spec)
			var image := FigureArt.texture(spec).get_image()
			assert_eq(image.get_size() % cell, Vector2i.ZERO, "%s: whole cells" % name)
			var frames := Figures.frames(spec)
			for way: String in Figures.DIRS:
				for anim: String in ["idle_" + way, "walk_" + way]:
					assert_true(frames.has_animation(anim), "%s: no %s" % [name, anim])
					for i in frames.get_frame_count(anim):
						var ink := Ink.used(frames.get_frame_texture(anim, i))
						assert_true(ink.has_area(), "%s: %s %d is empty" % [name, anim, i])
						assert_true(Rect2i(Vector2i.ZERO, cell).grow(-1).encloses(ink), "%s: %s %d touches its cell's edge" % [name, anim, i])
	pass_test("%d figures" % seen)
