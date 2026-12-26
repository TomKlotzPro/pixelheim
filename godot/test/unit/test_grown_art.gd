extends GutTest
## The grown foes drawn on the world's own pixels (GrownArt): every named
## monster and Fafnyr at the size their kind's sheet gave them at 2x and 3x,
## their feet and heads where they were, and no fat pixel left in them.


## Every grown foe: the fourteen named, and Fafnyr on the Night of Bells.
func _fighters() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for entry in Hunts.all():
		out.append(Hunts.fighter(entry["id"]))
	out.append(Bells.fafnyr())
	return out


## The pixels of one of its frames, off the sheet it is drawn on (headless,
## a texture updated is not read back).
static func _drawn(grown: GrownArt, anim: String, frame: int) -> Image:
	var cut: AtlasTexture = grown.frames.get_frame_texture(anim, frame)
	return grown._image.get_region(Rect2i(cut.region))


## How much of `image` is drawn in squares of `size` pixels of one colour, on
## the grid its kind's pixels would lie on: all of it in a sheet scaled up.
static func _fat(image: Image, size: int) -> float:
	var squares := 0
	var fat := 0
	for y in range(GrownArt.PAD, image.get_height() - GrownArt.PAD, size):
		for x in range(GrownArt.PAD, image.get_width() - GrownArt.PAD, size):
			var first := image.get_pixel(x, y)
			if first.a == 0.0:
				continue
			squares += 1
			var same := true
			for v in size:
				for u in size:
					same = same and image.get_pixel(x + u, y + v) == first
			fat += int(same)
	return float(fat) / squares


func test_a_grown_foe_is_as_big_as_it_was_and_in_no_fat_pixels() -> void:
	for fighter in _fighters():
		var who := String(fighter["name"])
		var size := Enemy.drawn_size(fighter)
		var kin := PunyArt.frames(GrownArt.KINS[fighter["id"]])
		var grown := GrownArt.of(fighter)
		grown.finish()
		assert_eq(Array(grown.frames.get_animation_names()), Array(kin.get_animation_names()), "%s: every move of its kind" % who)
		for anim: String in kin.get_animation_names():
			assert_eq(grown.frames.get_frame_count(anim), kin.get_frame_count(anim), "%s: %s, frame for frame" % [who, anim])
			for i in kin.get_frame_count(anim):
				var small := kin.get_frame_texture(anim, i)
				var frame := grown.frames.get_frame_texture(anim, i)
				assert_eq(frame.get_size(), small.get_size() * size + Vector2.ONE * 2 * GrownArt.PAD, "%s: its kind's cell grown, and room round it" % who)
		var image := _drawn(grown, "idle_down", 0)
		var fat := _fat(image, size)
		# Its kind's sheet at this size is 1.0; what is left is flat stretches.
		assert_lt(fat, 0.6, "%s: drawn on the world's own pixels (%.2f of it in squares)" % [who, fat])


func test_its_feet_and_head_stay_where_its_kinds_were() -> void:
	for fighter in _fighters():
		var who := String(fighter["name"])
		var size := Enemy.drawn_size(fighter)
		var kin := PunyArt.frames(GrownArt.KINS[fighter["id"]])
		var grown := GrownArt.of(fighter)
		grown.finish()
		for way: String in ["down", "right", "up", "left"]:
			var anim := "idle_" + way
			var small := kin.get_frame_texture(anim, 0)
			var frame := grown.frames.get_frame_texture(anim, 0)
			var pad := Vector2i.ONE * GrownArt.PAD
			assert_eq(Ink.used(frame), Rect2i(Ink.used(small).position * size + pad, Ink.used(small).size * size), "%s: measured as its kind's, grown" % who)
			# As drawn: its lowest pixel on its kind's foot line, give or
			# take the pixel its outline lost and an icicle or a hem.
			var ink := _drawn(grown, anim, 0).get_used_rect()
			assert_almost_eq(ink.end.y, Ink.used(frame).end.y, ceili(2.0 * size / Enemy.growth(fighter)), "%s %s: its feet on the ground" % [who, way])


func test_a_named_foe_has_a_look_of_its_own() -> void:
	for fighter in _fighters():
		var look := GrownLooks.of(String(fighter.get("named", "fafnyr")))
		assert_true(look.has("over"), "%s: drawn over, not only grown" % fighter["name"])


func test_a_foe_wears_its_drawing_at_the_worlds_size() -> void:
	var foe: Node = Enemy.new()
	foe.fighter = Hunts.fighter("seam_warden")
	add_child_autofree(foe)
	assert_eq(foe.sprite.scale, Vector2.ONE, "a texel a world pixel")
	assert_true(foe.grown.whole(), "whole with no world to spread it over")
	assert_eq(foe.sprite.self_modulate, Color.WHITE, "in its own colours, untinted")
	foe.play("walk")
	assert_eq(foe.drawing.shine.animation, foe.sprite.animation, "what shines of it moves with it")


## The story's scenes stand Fafnyr at the fight's size and at a smaller one
## (Cutscene): the same drawing, never his kind's sheet scaled up.
func test_the_storys_dragon_wears_the_fights_drawing() -> void:
	var sheet := String(GrownArt.KINS["dragon"]["sheet"])
	var sizes := {}
	for scene_id: String in Cutscene.scenes():
		for step: Dictionary in Cutscene.scenes()[scene_id]:
			if step.get("sheet", "") != sheet or int(step.get("scale", 1)) < 2:
				continue
			sizes[int(step["scale"])] = true
			assert_eq(Cutscene._drawn_anew(step).frames.get_meta(&"grown"), int(step["scale"]), "%s: at the size it stands him" % scene_id)
	assert_true(sizes.has(2) and sizes.has(3), "both sizes are in the story")
	assert_same(Cutscene._drawn_anew({"sheet": sheet, "scale": 3}), GrownArt.of(Bells.fafnyr()), "the Night of Bells' own")
	assert_null(Cutscene._drawn_anew({"sheet": sheet, "scale": 1}), "small over the stars: his kind's")


## Drawn while the scene is dark, a frame's worth at a time, and slower over
## one already seen: no frame of it waits for the whole dragon.
func test_a_scene_draws_its_dragon_in_the_dark() -> void:
	var scene: Cutscene = autofree(Cutscene.new())
	scene.black = autofree(ColorRect.new())
	var drawing := GrownArt.new(PunyArt.frames(GrownArt.KINS["dragon"]), 2, GrownLooks.of("fafnyr", 2), 2)
	scene._drawings.append(drawing)
	var steps := drawing.left()
	scene.black.color = Color.TRANSPARENT
	scene._draw_on()
	assert_eq(drawing.left(), steps - 1, "seen: half a frame of him")
	scene.black.color = Color.BLACK
	scene._draw_on()
	assert_lt(drawing.left(), steps - 1, "dark: as many as fit")
	for frame in steps:
		scene._draw_on()
	assert_true(drawing.whole(), "and he is whole")


func test_a_sleeper_wears_it_with_its_eyes_shut() -> void:
	for who: Array in [["rimefang", "left"], ["hollow_king", "down"]]:
		var fighter := Hunts.fighter(who[0])
		var asleep := EnemyDrawing.sleeper(who[0], who[1])
		add_child_autofree(asleep)
		var grown := GrownArt.asleep(fighter, who[1])
		assert_same(asleep.sprite_frames, grown.frames, "%s: drawn anew" % who[0])
		assert_eq(asleep.scale, Vector2.ONE, "%s: at the world's size" % who[0])
		assert_true(grown.whole() and grown.shining == null, "%s: whole, and nothing of it shines" % who[0])
		# What glows of it awake: its shining ramps' tones no other has.
		var look := GrownLooks.of(who[0])
		var glow := {}
		for shines: bool in [true, false]:
			for letter: String in look["ramps"]:
				if String(look["shines"]).contains(letter) != shines:
					continue
				for tone in String(look["ramps"][letter]).split(" "):
					if shines:
						glow[Color(tone).to_html()] = true
					else:
						glow.erase(Color(tone).to_html())
		assert_gt(glow.size(), 0, "%s: its eyes have a colour of their own" % who[0])
		var lit := 0
		for frame in grown.frames.get_frame_count("idle_" + String(who[1])):
			var image := _drawn(grown, "idle_" + String(who[1]), frame)
			for y in image.get_height():
				for x in image.get_width():
					lit += int(image.get_pixel(x, y).a > 0.0 and glow.has(image.get_pixel(x, y).to_html()))
		assert_eq(lit, 0, "%s: its eyes are shut in every breath" % who[0])
