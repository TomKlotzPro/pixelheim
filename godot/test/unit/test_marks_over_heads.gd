extends GutTest
## The marks over heads sit centred on them (PIX-268: Tom found the "!" over
## a villager a pixel left of their head). A quest's talk mark (Marks,
## PIX-289) is centred by its glyph on the head of every villager sheet,
## whichever way they face, in whole pixels; a monster's danger and fright
## marks on its head; the words and numbers floating over the world on where
## they happened. The heads are read off the art here, apart from Ink, so the
## two check each other.



func _face() -> Font:
	return UiStyle.pixel_font()


## The middle of the figure's top HEAD_ROWS drawn rows in `anim`'s first
## frame, as a centred sprite at `at` and `scale` draws it, read pixel by
## pixel.
func _head_middle(frames: SpriteFrames, anim: String, at: Vector2, scale: float) -> float:
	var image := _image(frames.get_frame_texture(anim, 0))
	var top := _top(image)
	var left := image.get_width()
	var right := -1
	for y in range(top, mini(top + Figures.HEAD_ROWS, image.get_height())):
		for x in image.get_width():
			if image.get_pixel(x, y).a > 0.0:
				left = mini(left, x)
				right = maxi(right, x)
	return at.x + ((left + right + 1) / 2.0 - image.get_width() / 2.0) * scale


## The highest any frame of their idle and walk draws, every way they face.
func _crown(frames: SpriteFrames, at: Vector2, scale: float) -> float:
	var highest := INF
	for way: String in Figures.DIRS:
		for anim: String in [Figures.pick(frames, "idle", way), Figures.pick(frames, "walk", way)]:
			for i in frames.get_frame_count(anim):
				var image := _image(frames.get_frame_texture(anim, i))
				highest = minf(highest, at.y + (_top(image) - image.get_height() / 2.0) * scale)
	return highest


func _image(frame: Texture2D) -> Image:
	var cut := frame as AtlasTexture
	return cut.atlas.get_image().get_region(Rect2i(cut.region))


func _top(image: Image) -> int:
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x, y).a > 0.0:
				return y
	return 0


func test_a_glyph_is_measured_by_its_ink_not_its_box() -> void:
	# Pixeloid Bold's "!" is two pixels wide with a pixel of spacing after
	# it: centred on its box it leaned half a pixel left, and the box itself,
	# measured out of the tree, was the fallback face's at twice the size.
	assert_eq(Ink.of_text("!", _face(), UiStyle.BODY_PX), Rect2(0, 2, 2, 7))
	assert_eq(Ink.of_text("?", _face(), UiStyle.BODY_PX), Rect2(0, 2, 6, 7))
	assert_eq(_face().get_string_size("!", HORIZONTAL_ALIGNMENT_LEFT, -1, UiStyle.BODY_PX).x, 3.0, "its box runs a pixel past its ink")
	assert_eq(Ink.of_text("!", _face(), UiStyle.BODY_PX * 2), Rect2(0, 4, 4, 14), "at 2x, every pixel twice")
	assert_eq(Ink.of_text("12", _face(), UiStyle.BODY_PX), Rect2(0, 2, 13, 7), "a word's ink runs across its glyphs")
	assert_eq(Ink.of_text("", _face(), UiStyle.BODY_PX), Rect2(), "nothing drawn, no ink")


func test_a_head_is_the_figures_top_rows() -> void:
	var sheet := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	sheet.fill_rect(Rect2i(3, 2, 10, 12), Color.WHITE)
	var farmer := SpriteFrames.new()
	for anim: String in ["idle_down", "walk_down"]:
		farmer.add_animation(anim)
		farmer.add_frame(anim, ImageTexture.create_from_image(sheet))
		# The walk's rise reaches a pixel higher.
		sheet.fill_rect(Rect2i(3, 1, 10, 12), Color.WHITE)
	assert_eq(Ink.head(farmer, "idle_down"), Rect2(-5, -6, 10, 7), "a farmer's head, from the frame's middle")
	assert_eq(Ink.head(farmer, "idle_down", Vector2(0, -3), Vector2.ONE * 0.75), Rect2(-3.75, -7.5, 7.5, 5.25), "where the sprite draws it")
	# A pirate's head isn't over his frame's middle, and it moves as he turns.
	var pirate := Figures.frames(Figures.monster("pirate"))
	assert_eq(Ink.head(pirate, "idle_down").get_center().x, 1.0)
	assert_eq(Ink.head(pirate, "idle_right").get_center().x, -2.0)
	for anim: String in ["idle_down", "idle_right"]:
		assert_eq(Ink.head(pirate, anim).get_center().x, _head_middle(pirate, anim, Vector2.ZERO, 1.0), "%s: as its pixels say" % anim)
	assert_eq(Ink.rest_pose(pirate, "walk_right"), "idle_right", "a step is measured at rest")
	assert_eq(Ink.crown(farmer, ["idle_down", "walk_down"]), -7.0, "the walk's rise reaches a pixel higher than the idle")


func test_whole_pixels_lean_the_same_way() -> void:
	assert_eq(Ink.centred(Rect2(0, 0, 2, 7), 0.0), -1.0)
	assert_eq(Ink.centred(Rect2(0, 0, 2, 7), 0.5), 0.0, "half a pixel over, to the right")
	assert_eq(Ink.centred(Rect2(0, 0, 2, 7), -0.5), -1.0, "and to the right on the left too")
	assert_eq(Ink.centred(Rect2(0, 0, 13, 7), 100.0), 94.0)


## The middle of the glyph (`i`) in a mark's rows, in its own pixels.
func _glyph_middle(rows: Array) -> float:
	var left := 1000
	var right := -1
	for row: String in rows:
		for x in row.length():
			if not row[x] in "o.":
				left = mini(left, x)
				right = maxi(right, x)
	return (left + right + 1) / 2.0


func test_a_villagers_mark_is_centred_on_their_head_every_way_they_face() -> void:
	for sprite: String in FigureArt.table("folk/folk.json").keys() + Figures.PETS.keys():
		var art := Figures.villager(sprite)
		var size: float = art.get("scale", 1.0)
		var frames := Figures.frames(art)
		# As the villager's sprite stands (npc.gd).
		var at := Vector2(0, Figures.lift(art) * size)
		var crown := _crown(frames, at, size)
		for glyph: String in Marks.TALK:
			var mark := Marks.talk(glyph, "plain").get_size()
			var middle := _glyph_middle(Marks.TALK[glyph])
			for way: String in Figures.DIRS:
				var head := _head_middle(frames, Figures.pick(frames, "idle", way), at, size)
				for anim: String in [Figures.pick(frames, "idle", way), Figures.pick(frames, "walk", way)]:
					var spot: Vector2 = Npc.mark_spot(mark, frames, anim, at, Vector2.ONE * size)
					var who := "%s's %s, %s" % [sprite, glyph, anim]
					assert_eq(spot, spot.round(), "%s: on whole pixels" % who)
					assert_almost_eq(spot.x + middle, head, 0.5, "%s: its glyph centred on the head" % who)
					var gap := crown - (spot.y + mark.y)
					assert_true(gap >= 1.0 and gap < 2.0, "%s: its tail a pixel over the head's highest (%s)" % [who, gap])


## And reads as theirs: it lies on nobody else where they all stand. Vex's and
## Sela's "!" sat on the chests of Odo and Hilda, two cells behind them.
func test_a_villagers_mark_is_on_nobody_else() -> void:
	var settled := Npcs.recruits().map(func(recruit: Dictionary) -> String: return recruit["id"])
	for map_id: String in ["town", "saltmere", "blackiron", "greyhold", "frostgate"]:
		for ruined: bool in [true, false]:
			var stood := {}
			var marks := {}
			for npc: Dictionary in Npcs.on_map(map_id, 0, [], []) if ruined else Npcs.on_map(map_id, Town.MAX_TIER, settled):
				var art := Figures.villager(Faces.drawn_as(npc["sprite"]))
				var frames := Figures.frames(art)
				var at := MapView.center(Vector2i(int(npc["x"]), int(npc["y"])))
				var lift := Vector2(0, Figures.lift(art))
				var figure := Rect2(Ink.used(frames.get_frame_texture(Figures.pick(frames, "idle", "down"), 0)))
				var frame := frames.get_frame_texture(Figures.pick(frames, "idle", "down"), 0).get_size()
				stood[npc["id"]] = Rect2(at + lift - frame / 2.0 + figure.position, figure.size)
				var size := Marks.talk("!", "plain").get_size()
				marks[npc["id"]] = Rect2(at + Npc.mark_spot(size, frames, Figures.pick(frames, "idle", "down"), lift, Vector2.ONE), size)
			for who: String in marks:
				for other: String in stood:
					assert_false(who != other and (marks[who] as Rect2).intersects(stood[other]), "%s, %s: %s's mark on %s" % [map_id, "in ruins" if ruined else "grown", who, other])


func test_the_danger_marks_bang_is_its_middle() -> void:
	var size := Marks.alert().get_size()
	assert_eq(_glyph_middle(Marks.BURST), size.x / 2.0, "the \"!\" in the burst's middle columns")
	for glyph: String in Marks.TALK:
		assert_eq(_glyph_middle(Marks.TALK[glyph]), Marks.talk(glyph, "plain").get_width() / 2.0, "the talk mark's %s in its middle" % glyph)


## Every monster's danger and fright mark, placed as in the world, every way
## it faces.
func test_a_monsters_marks_are_centred_on_its_head() -> void:
	for species: String in Figures.MONSTERS:
		var art := Figures.monster(species)
		var size: float = art.get("scale", 1.0)
		var frames := Figures.frames(art)
		for way: String in Figures.DIRS:
			var foe: Enemy = autofree(Enemy.new())
			foe.fighter = Bestiary.spawn(species)
			foe.sprite = autofree(AnimatedSprite2D.new())
			foe.sprite.sprite_frames = frames
			foe.sprite.play(Figures.pick(frames, "walk", way))
			foe.rest_at = Vector2(0, Figures.lift(art) * size)
			foe.rest_scale = Vector2.ONE * size
			# Its words over its head as drawn (PIX-314).
			foe.drawing.bar_at = EnemyDrawing.over_head(EnemyDrawing.crown_of(frames, foe.rest_at, size))
			var head := _head_middle(frames, Figures.pick(frames, "idle", way), foe.rest_at, size)
			for tone: String in Marks.BURST_TONES:
				var burst: Sprite2D = autofree(EnemyDrawing.alert_mark(tone))
				foe.drawing._place_mark(burst)
				var who := "%s's %s facing %s" % [species, tone, way]
				assert_eq(burst.position, burst.position.round(), "%s: on whole pixels" % who)
				assert_almost_eq(burst.position.x + burst.texture.get_width() / 2.0, head, 0.5, "%s: centred on the head" % who)
				# PIX-515: over the tag it stood a tag's height off its owner,
				# on a hero in the cell above; the tag waits for it instead.
				assert_eq(burst.position.y + burst.texture.get_height(), floorf(foe.drawing.bar_at - EnemyDrawing.MARK_CLEAR), "%s: its foot right over the head, where the tag stands" % who)


func test_words_over_the_world_are_centred_by_their_ink() -> void:
	var fx: WorldFx = add_child_autofree(WorldFx.new())
	fx.float_text("dodged", Vector2(100, 50.4), UiStyle.CREAM)
	var word: Label = fx.get_child(0).get_child(0)
	assert_eq(word.position, word.position.round(), "on whole pixels")
	assert_almost_eq(word.position.x + WorldFx.ink_of("dodged").get_center().x, 100.0, 0.5)


func test_damage_numbers_land_about_the_foe_not_left_of_it() -> void:
	var fx: WorldFx = add_child_autofree(WorldFx.new())
	var off := 0.0
	for i in 40:
		fx.float_number(12, Vector2(100, 50), Color.WHITE)
		var number: Label = fx.get_child(-1).get_child(0)
		var middle := number.position.x + WorldFx.ink_of("12").get_center().x
		assert_eq(number.position, number.position.round(), "on whole pixels")
		assert_almost_eq(middle, 100.0, 4.5, "a few pixels either way")
		off += middle - 100.0
		# Each lands alone: on the last one's place it would step aside.
		number.free()
	assert_almost_eq(off / 40.0, 0.0, 1.5, "about the foe on average (it sat five pixels left)")


## Blows on one foe close together add up into one number (PIX-334: a
## pack's flurry read as a heap of numbers); another foe's is its own.
func test_blows_on_one_foe_close_together_add_up() -> void:
	var fx: WorldFx = add_child_autofree(WorldFx.new())
	var foe: Node = autofree(Node.new())
	fx.float_number(12, Vector2(100, 50), Color.WHITE, false, foe)
	fx.float_number(13, Vector2(100, 50), Color.WHITE, false, foe)
	fx.float_number(4, Vector2(140, 50), Color.WHITE, false, autofree(Node.new()))
	await wait_physics_frames(2)
	var shown: Array = fx.get_children().filter(func(stand: Node) -> bool: return not stand.is_queued_for_deletion())
	assert_eq(shown.map(func(stand: Node) -> String: return (stand.get_child(0) as Label).text), ["25", "4"])


## A number stepping up clear of a level tag (PIX-340: they stacked onto
## the pack's tags): the pass a frame lifts its stand over the tag.
func test_a_number_rises_clear_of_a_tag() -> void:
	var fx: WorldFx = add_child_autofree(WorldFx.new())
	fx.float_number(12, Vector2(100, 50), Color.WHITE)
	var stand: Node2D = fx.get_child(0)
	var number: Label = stand.get_child(0)
	var ink := WorldFx.ink_of("12")
	var tag := Rect2(number.global_position + ink.position, ink.size).grow(2.0)
	fx.keep_clear([tag] as Array[Rect2])
	assert_lt(stand.position.y, 0.0, "lifted")
	assert_eq(stand.position.y, roundf(stand.position.y), "on whole pixels")
	assert_false(Rect2(number.global_position + ink.position, ink.size).intersects(tag), "clear of the tag")
	var lifted := stand.position.y
	fx.keep_clear([] as Array[Rect2])
	assert_eq(stand.position.y, lifted, "and never back down")


## A kill's win rises in the fight again (PIX-343), among the pack's tags:
## it steps up whole, just clear of a tag on its words, and stays there.
func test_a_win_rises_clear_of_a_tag() -> void:
	var fx: WorldFx = add_child_autofree(WorldFx.new())
	var win := Gains.none()
	win["xp"] = 7
	win["gold"] = 36
	Gains.add_item(win, "wolf_pelt")
	fx.show_gains(win, Vector2(100, 50))
	var rows: Array = fx.get_child(0).get_children()
	var words := func() -> Array[Rect2]:
		var out: Array[Rect2] = []
		for row: Node in rows:
			var label: Label = row.get_node("text")
			out.append(Rect2(label.global_position + WorldFx.ink_of(label.text).position, WorldFx.ink_of(label.text).size))
		return out
	var gap: float = words.call()[0].position.y - words.call()[1].position.y
	var tag: Rect2 = words.call()[0].grow(2.0)
	fx.keep_clear([tag] as Array[Rect2])
	for rect: Rect2 in words.call():
		assert_false(rect.intersects(tag), "clear of the tag")
	assert_almost_eq(words.call()[0].position.y - words.call()[1].position.y, gap, 0.001, "its rows together")
	var lifted: float = words.call()[0].position.y
	fx.keep_clear([] as Array[Rect2])
	assert_eq(words.call()[0].position.y, lifted, "and never back down")


## PIX-345: at a boss's fall LEVEL UP rose into the boss bar and was cut.
## A word stays under the HUD's plates over it - stepping down under one
## it stands in, never lifted into one by a tag - and a win too, whole.
func test_what_rises_stays_under_a_plate_over_it() -> void:
	var fx: WorldFx = add_child_autofree(WorldFx.new())
	fx.float_text("LEVEL UP", Vector2(100, 50), Color.WHITE, true)
	var word: Label = fx.get_child(0).get_child(0)
	# Where it settles, bursting in (PIX-680 review).
	var drawn := func() -> Rect2: return WorldFx._drawn(word)
	var bar := Rect2(0, drawn.call().position.y - 20, 300, 24)
	fx.keep_clear([] as Array[Rect2], [bar] as Array[Rect2])
	assert_false(drawn.call().intersects(bar), "stepped down under the bar")
	var tag: Rect2 = drawn.call()
	fx.keep_clear([tag] as Array[Rect2], [bar] as Array[Rect2])
	assert_false(drawn.call().intersects(bar), "a tag under it doesn't lift it into the bar")
	var win := Gains.none()
	win["xp"] = 100
	Gains.add_item(win, "wolf_pelt")
	fx.show_gains(win, Vector2(400, 50))
	var rows: Array = fx.get_child(1).get_children()
	var words := func() -> Array[Rect2]:
		var out: Array[Rect2] = []
		for row: Node in rows:
			var label: Label = row.get_node("text")
			out.append(Rect2(label.global_position + WorldFx.ink_of(label.text).position, WorldFx.ink_of(label.text).size))
		return out
	var gap: float = words.call()[0].position.y - words.call()[1].position.y
	var card := Rect2(300, words.call()[1].position.y - 10, 300, 20)
	fx.keep_clear([] as Array[Rect2], [card] as Array[Rect2])
	for rect: Rect2 in words.call():
		assert_false(rect.intersects(card), "the win under the card")
	assert_almost_eq(words.call()[0].position.y - words.call()[1].position.y, gap, 0.001, "its rows together")


func test_a_wins_row_is_centred_by_its_ink() -> void:
	var fx: WorldFx = add_child_autofree(WorldFx.new())
	var win := Gains.none()
	win["xp"] = 12
	fx.show_gains(win, Vector2(100, 50))
	var row: Node2D = fx.get_child(0).get_child(0)
	var words: Label = row.get_node("text")
	assert_almost_eq(words.position.x + WorldFx.ink_of(words.text).get_center().x, 0.0, 0.5)


## The share of a villager the hero hides, both standing: the hero `off` them,
## facing them.
func _hidden(sprite: String, way: String, off: Vector2i) -> float:
	var one := Figures.frames(Figures.villager(sprite)).get_frame_texture("idle_down", 0).get_image()
	var hero := Figures.frames(Figures.plain("warrior")).get_frame_texture("idle_" + way, 0).get_image()
	var theirs := 0
	var hidden := 0
	for y in one.get_height():
		for x in one.get_width():
			if one.get_pixel(x, y).a > 0.0:
				theirs += 1
				var at := Vector2i(x, y) - off
				hidden += int(Rect2i(Vector2i.ZERO, hero.get_size()).has_point(at) and hero.get_pixelv(at).a > 0.0)
	return hidden / float(theirs)


## PIX-484: the hero stood half over Bram, Vex and Odo, talking from the
## side. Their body keeps the hero's feet far enough off that the two stand
## clear of each other (but for a thing held out: the Smith's hammer), and no
## further than the middle of the next cell, so the column beside them is
## still walked.
func test_the_hero_stops_clear_of_a_villager_from_the_side() -> void:
	var apart := roundi(Npc.BODY.x / 2.0 + Player.BODY.x / 2.0)
	assert_lt(apart, 16, "the next column's middle is free")
	for sprite: String in FigureArt.table("folk/folk.json"):
		assert_lt(_hidden(sprite, "right", Vector2i(-apart, 0)), 0.4, "%s, from their right" % sprite)
		assert_lt(_hidden(sprite, "left", Vector2i(apart, 0)), 0.4, "%s, from their left" % sprite)


## How far under a hero's middle their feet are drawn, standing, whichever
## way they face.
func _hero_foot() -> float:
	var low := -INF
	var art := Figures.plain("warrior")
	var frames := Figures.frames(art)
	for way: String in Figures.DIRS:
		var frame := frames.get_frame_texture(Figures.pick(frames, "idle", way), 0)
		low = maxf(low, Figures.lift(art) + Ink.used(frame).end.y - frame.get_height() / 2.0)
	return low


## PIX-515: from the cell above, the hero came 10 px off a villager, whoever
## they were, and stood half over Maren, Bram and Sela, hidden behind them
## and under their "!" (PIX-484 had fixed the sides only). A villager's body
## begins as high as it may, the middle of the cell above still free: a hero
## walking that row's middle passes them, as the next column's is passed
## (PIX-484). Theirs being drawn over the hero's legs, the hero's face shows
## whole; and its foot is where it was, so the row under them is still walked.
func test_the_hero_stops_clear_of_a_villager_from_above() -> void:
	var feet: float = Player.BODY_AT.y + Player.BODY.y / 2.0
	var foot := _hero_foot()
	assert_lte(foot, Npc.FIGURE_FOOT, "the hero's feet as low as Npc takes them")
	# A head is fourteen rows of the rig.
	var hero := Figures.plain("warrior")
	var chin := _crown(Figures.frames(hero), Vector2(0, Figures.lift(hero)), 1.0) + 14.0
	for sprite: String in FigureArt.table("folk/folk.json").keys() + Figures.PETS.keys():
		var art := Figures.villager(sprite)
		var size: float = art.get("scale", 1.0)
		var crown := _crown(Figures.frames(art), Vector2(0, Figures.lift(art) * size), size)
		var body := Npc.body_of(crown)
		# The hero's middle over theirs, stopped on their body.
		var apart := feet - body.position.y
		var who := sprite
		assert_lt(apart, 16.0, "%s: the middle of the row above is free" % who)
		# Behind them, the hero's face is over their head (a hat's top aside).
		assert_lte(chin - apart, crown + 5.0, "%s: the hero's chin over their head (%s px apart, their head %s up)" % [who, apart, -crown])
		assert_eq(body.end.y, Npc.BODY_FOOT, "%s: the row under them as it was" % who)
		assert_eq(body.size.x, Npc.BODY.x, "%s: and their sides" % who)


## E's tag has one place, over what it is for, whichever side the hero is on
## (it leapt from over a villager to their side and back as the hero walked
## round them): with the hero in the way, over the hero's head, in the same
## column; on nobody, nor within a pixel of them.
func test_es_tag_has_one_place_over_who_it_is_for() -> void:
	var tag: PromptTag = autofree(PromptTag.new())
	tag.show_key("E")
	var size := tag.size
	var at := Vector2(104, 104)
	var figure := Rect2(at.x - Npc.FIGURE_WIDE / 2.0, at.y - 13.0, Npc.FIGURE_WIDE, 13.0 + Npc.FIGURE_FOOT)
	var over := Rect2(Prompt.spot_over(figure, size), size)
	assert_almost_eq(over.end.y, figure.position.y - Prompt.PROMPT_CLEAR, 0.4, "over their head")
	assert_almost_eq(over.get_center().x, at.x, 0.4, "in its middle")
	for way: Vector2i in Npcs.SIDES:
		var feet := at + Vector2(way) * 16.0
		var hero := Rect2(feet + Vector2(-Npc.FIGURE_WIDE / 2.0, Hud.HERO_BODY.position.y), Vector2(Npc.FIGURE_WIDE, Hud.HERO_BODY.size.y))
		var here := Rect2(Prompt.spot_over(figure, size, hero), size)
		assert_almost_eq(here.position.x, over.position.x, 0.01, "%s: the same column" % way)
		assert_false(here.intersects(hero), "%s: off the hero" % way)
		assert_false(here.intersects(figure), "%s: off the villager" % way)
		assert_eq(here == over, way != Vector2i.UP, "%s: moved for the hero over them alone" % way)
	# Their mark waits while the plate has its place.
	var villager: Npc = autofree(Npc.new())
	villager._mark = autofree(Npc.mark_sprite("offer", true))
	villager.prompted = true
	assert_false(villager._mark.visible, "the mark gone under the plate")
	villager.prompted = false
	assert_true(villager._mark.visible, "and back")
