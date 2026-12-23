extends GutTest
## Everyone on screen has a Puny sheet (PIX-130): every role, every villager the
## web game names, every species in the bestiary, with the animations the
## scene scripts ask for in all four directions.

const DIRS := ["down", "right", "up", "left"]


func _assert_walks_everywhere(spec: Dictionary, who: String) -> void:
	# A head and body joined (PIX-409: Teo) draws from both sheets.
	for sheet: String in [spec["head"], spec["body"]] if spec.has("head") else [spec["sheet"]]:
		assert_true(ResourceLoader.exists(PunyArt.path(sheet)), "%s: missing %s" % [who, sheet])
	var frames := PunyArt.frames(spec)
	if spec["family"] == "strip":
		assert_true(frames.has_animation("walk"), "%s: no walk" % who)
		return
	for dir in DIRS:
		assert_true(frames.has_animation("walk_" + dir), "%s: no walk_%s" % [who, dir])
		assert_gt(frames.get_frame_count("walk_" + dir), 1, "%s: walk_%s doesn't move" % [who, dir])


func test_every_role_fights_in_four_directions() -> void:
	for role_id: String in Catalog._data()["roles"]:
		var spec := PunyArt.hero(role_id)
		assert_true(PunyArt.HEROES.has(role_id), "%s falls back to the warrior" % role_id)
		_assert_walks_everywhere(spec, role_id)
		var frames := PunyArt.frames(spec)
		for anim in ["idle", spec["attack"], "hurt", "death"]:
			for dir in DIRS:
				assert_true(frames.has_animation("%s_%s" % [anim, dir]), "%s: no %s_%s" % [role_id, anim, dir])


func test_every_villager_the_web_names_has_a_sheet() -> void:
	var sprites := {}
	for npc: Dictionary in Npcs._data()["npcs"]:
		sprites[npc["sprite"]] = true
	for recruit: Dictionary in Npcs._data()["recruits"]:
		sprites[recruit["sprite"]] = true
	for sprite: String in sprites:
		assert_true(PunyArt.VILLAGERS.has(sprite), "%s would fall back" % sprite)
		_assert_walks_everywhere(PunyArt.villager(sprite), sprite)


func test_every_species_has_a_sheet() -> void:
	for id: String in Bestiary._data()["monsters"]:
		assert_true(PunyArt.MONSTERS.has(id), "%s would fall back to the slime" % id)
		_assert_walks_everywhere(PunyArt.monster(id), id)


func test_pick_falls_back_to_what_the_sheet_draws() -> void:
	var slime := PunyArt.frames(PunyArt.monster("slime"))
	assert_eq(PunyArt.pick(slime, "attack", "left"), "walk", "a strip has one walk for every way")
	var hero := PunyArt.frames(PunyArt.hero("warrior"))
	assert_eq(PunyArt.pick(hero, "sword", "up"), "sword_up")
	assert_eq(PunyArt.pick(hero, "attack", "up"), "walk_up", "heroes swing their weapon instead")


func test_frames_are_shared_per_sheet() -> void:
	assert_same(PunyArt.frames(PunyArt.monster("skeleton")), PunyArt.frames(PunyArt.monster("skeleton")))


## One sheet a role (PIX-391: no colourways to pick), each one there.
func test_each_role_has_its_sheet() -> void:
	assert_eq(PunyArt.hero("ranger")["sheet"], "characters/Archer-Green.png")
	for role_id: String in PunyArt.HEROES:
		assert_true(ResourceLoader.exists(PunyArt.path(PunyArt.hero(role_id)["sheet"])), role_id)


## No loop holds a sheet's white hit flash (Slime.png keeps one in its strip
## at frame 6): walking monsters never blink white.
func test_no_loop_flashes_white() -> void:
	for monster_id: String in PunyArt.MONSTERS:
		var frames := PunyArt.frames(PunyArt.monster(monster_id))
		for anim: String in frames.get_animation_names():
			if not frames.get_animation_loop(anim):
				continue
			for i in frames.get_frame_count(anim):
				assert_false(_all_white(frames.get_frame_texture(anim, i)), "%s %s frame %d" % [monster_id, anim, i])


func _all_white(texture: Texture2D) -> bool:
	var image := texture.get_image()
	var opaque := 0
	for y in image.get_height():
		for x in image.get_width():
			var pixel := image.get_pixel(x, y)
			if pixel.a < 0.5:
				continue
			opaque += 1
			if pixel.r < 0.85 or pixel.g < 0.85 or pixel.b < 0.85:
				return false
	return opaque > 0


## The columns a walk steps through, by its frames' place on the sheet.
func _columns(frames: SpriteFrames, anim: String, size: int) -> Array:
	var out := []
	for i in frames.get_frame_count(anim):
		out.append(int((frames.get_frame_texture(anim, i) as AtlasTexture).region.position.x) / size)
	return out


## PIX-243: the hero passes through Shade's rise between the two steps (his
## Mini World walks' order), a pixel up as the feet pass.
func test_the_hero_walks_four_beats() -> void:
	var frames := PunyArt.frames(PunyArt.plain("warrior"))
	for dir in DIRS:
		assert_eq(_columns(frames, "walk_" + dir, 32), [1, 2, 1, 3], dir)


## PIX-293: Puny Characters draw the four ways between in the rows between
## (down-right 1, up-right 3, up-left 5, down-left 7); the hero walks and
## stands in them, the same four beats. A sheet that draws four ways has
## none.
func test_the_ways_between_are_drawn() -> void:
	var frames := PunyArt.frames(PunyArt.plain("warrior"))
	var rows := {"down_right": 1, "up_right": 3, "up_left": 5, "down_left": 7}
	for dir: String in rows:
		assert_eq(_columns(frames, "walk_" + dir, 32), [1, 2, 1, 3], dir)
		assert_true(frames.has_animation("idle_" + dir), "standing %s" % dir)
		var region := (frames.get_frame_texture("walk_" + dir, 0) as AtlasTexture).region
		assert_eq(int(region.position.y) / 32, rows[dir], "%s from its row" % dir)
	assert_false(frames.has_animation("sword_down_right"), "a swing faces one of the four")
	assert_false(PunyArt.frames(PunyArt.villager("villager")).has_animation("walk_down_right"), "Mini World draws four ways")


## PIX-243: Mini World's walkers stand in column 0 and walk 1-4; the old
## walk (0-3) never put the second foot down.
func test_villagers_put_both_feet_down() -> void:
	var frames := PunyArt.frames(PunyArt.villager("villager"))
	assert_eq(_columns(frames, "walk_down", 16), [1, 2, 3, 4])
	var one := frames.get_frame_texture("walk_down", 1).get_image()
	var other := frames.get_frame_texture("walk_down", 3).get_image()
	assert_ne(one.get_data(), other.get_data(), "a step on each foot")
	var king := PunyArt.frames(PunyArt.monster("king_slime"))
	assert_eq(king.get_frame_count("walk_down"), 6, "the king slime's whole hop, not cut at the top")


func test_every_walk_frame_is_drawn() -> void:
	var specs := {}
	for role_id: String in PunyArt.HEROES:
		specs[role_id] = PunyArt.hero(role_id)
	for id: String in PunyArt.VILLAGERS:
		specs[id] = PunyArt.villager(id)
	for id: String in PunyArt.MONSTERS:
		specs[id] = PunyArt.monster(id)
	for who: String in specs:
		var frames := PunyArt.frames(specs[who])
		for anim: String in frames.get_animation_names():
			if not anim.begins_with("walk"):
				continue
			for i in frames.get_frame_count(anim):
				assert_true(frames.get_frame_texture(anim, i).get_image().get_used_rect().has_area(), "%s %s frame %d" % [who, anim, i])


## Which side of the cell `image`'s near-white pixels (a fang, a blade's arc)
## lie on, weighed by how many and how far: positive to the right.
func _white_side(image: Image) -> float:
	var middle := image.get_width() / 2.0
	var sum := 0.0
	for y in image.get_height():
		for x in image.get_width():
			var pixel := image.get_pixel(x, y)
			if pixel.a > 0.5 and pixel.r > 0.86 and pixel.g > 0.86 and pixel.b > 0.86:
				sum += x + 0.5 - middle
	return sum


## PIX-243: PunyMonsters turn clockwise like the characters - the wolf bites
## with its fangs to the right in row 2 (and walks in the bite's row), so the
## beasts no longer walk backwards.
func test_beasts_face_the_way_they_walk() -> void:
	var frames := PunyArt.frames(PunyArt.monster("wolf"))
	assert_gt(_white_side(frames.get_frame_texture("attack_right", 0).get_image()), 0.0, "fangs to the right")
	assert_lt(_white_side(frames.get_frame_texture("attack_left", 0).get_image()), 0.0, "fangs to the left")


## PIX-606: Shade's wolf from straight behind is a plain grey hide, and Old
## Greymaw at twice the size a featureless slab: every wolf walking, standing
## or biting north is drawn from its three-quarter back row, legs and tail
## in sight.
func test_a_wolf_from_behind_shows_its_legs_and_tail() -> void:
	for id in ["wolf", "frost_wolf"]:
		var frames := PunyArt.frames(PunyArt.monster(id))
		for anim in ["idle_up", "walk_up", "attack_up", "hurt_up"]:
			assert_eq((frames.get_frame_texture(anim, 0) as AtlasTexture).region.position.y, 3.0 * 32.0, "%s %s: the three-quarter back row" % [id, anim])


## PIX-243: Mini World draws a side row's swing on the side it faces, and its
## walk the same way round: walking right is drawn like swinging right.
func test_mini_world_fighters_face_the_way_they_walk() -> void:
	for id in ["pirate", "goblin_digger", "imp", "iron_demon", "wendigo"]:
		var frames := PunyArt.frames(PunyArt.monster(id))
		# The whole swing in that row, the blade's arc on the side it faces.
		var first := frames.get_frame_texture("attack_right", 0) as AtlasTexture
		var sheet := first.atlas.get_image()
		var swing := 0.0
		for column in sheet.get_width() / 16:
			swing += _white_side(sheet.get_region(Rect2i(column * 16, int(first.region.position.y), 16, 16)))
		assert_gt(swing, 0.0, "%s swings right to the right" % id)
		var right := frames.get_frame_texture("windup_right", 0).get_image()
		assert_lt(_unlike(frames.get_frame_texture("walk_right", 0).get_image(), right), _unlike(frames.get_frame_texture("walk_left", 0).get_image(), right), "%s walks right facing right" % id)


## The pixels `frame` puts on screen, its clear margins included.
func _shown(frame: AtlasTexture) -> Image:
	var drawn := frame.atlas.get_image().get_region(Rect2i(frame.region))
	var whole := Image.create(frame.get_width(), frame.get_height(), false, drawn.get_format())
	whole.blit_rect(drawn, Rect2i(Vector2i.ZERO, drawn.get_size()), Vector2i(frame.margin.position))
	return whole


## Rimefang vanished after each bite and the goblin spearman was a floating
## spear tip: every frame a foe plays is on its sheet and draws a whole body,
## at least half of what it draws standing, its middle where it stands.
func test_no_foe_vanishes_in_any_frame() -> void:
	for id: String in PunyArt.MONSTERS:
		var frames := PunyArt.frames(PunyArt.monster(id))
		for anim: String in frames.get_animation_names():
			# A slime's splat is meant to leave nothing.
			if anim.begins_with("death"):
				continue
			assert_gt(frames.get_frame_count(anim), 0, "%s %s" % [id, anim])
			var rest := _shown(frames.get_frame_texture(Ink.rest_pose(frames, anim), 0) as AtlasTexture)
			for i in frames.get_frame_count(anim):
				var frame := frames.get_frame_texture(anim, i) as AtlasTexture
				var who := "%s %s frame %d" % [id, anim, i]
				assert_true(Rect2(Vector2.ZERO, frame.atlas.get_size()).encloses(frame.region), "%s: on its sheet" % who)
				var shown := _shown(frame)
				assert_gt(_opaque(shown), _opaque(rest) / 2, "%s: a whole body" % who)
				# What the standing cell covers of it: a thrust reaches past it.
				var cell := Rect2i((shown.get_size() - rest.get_size()) / 2, rest.get_size())
				assert_gt(_opaque(shown.get_region(cell)), _opaque(rest) / 2, "%s: standing where it stood" % who)


## The big ones' claws and every blade's arc are on screen as the blow lands
## (the attack's first frame), drawn back until then; and however many frames
## a sheet draws, the blow takes the time it took.
func test_the_swipe_shows_as_the_blow_lands() -> void:
	var swing := ["troll", "yeti", "ghost", "wendigo", "shade", "imp", "iron_demon", "golem", "frost_mammoth",
		"skeleton", "boneknight", "turncoat", "hollow_guard", "cutthroat", "pirate", "pirate_captain", "goblin_digger"]
	for id: String in PunyArt.MONSTERS:
		var frames := PunyArt.frames(PunyArt.monster(id))
		for dir: String in DIRS:
			if not frames.has_animation("windup_" + dir):
				assert_does_not_have(swing, id, "%s draws its blow back" % id)
				continue
			var blow := "attack_" + dir
			assert_almost_eq(frames.get_frame_count(blow) / frames.get_animation_speed(blow), 0.3, 0.001, "%s %s: as long as ever" % [id, blow])
			if id in swing:
				var arc := _whites(frames.get_frame_texture(blow, 0).get_image())
				assert_gt(arc, _whites(frames.get_frame_texture("windup_" + dir, 0).get_image()) + 5, "%s %s: its arc as it lands" % [id, dir])
				for i in range(1, frames.get_frame_count(blow)):
					assert_gte(arc, _whites(frames.get_frame_texture(blow, i).get_image()) - 16, "%s %s: the arc first" % [id, dir])


func _opaque(image: Image) -> int:
	var count := 0
	for y in image.get_height():
		for x in image.get_width():
			count += int(image.get_pixel(x, y).a > 0.0)
	return count


func _whites(image: Image) -> int:
	var count := 0
	for y in image.get_height():
		for x in image.get_width():
			var pixel := image.get_pixel(x, y)
			count += int(pixel.a > 0.5 and pixel.r > 0.86 and pixel.g > 0.86 and pixel.b > 0.86)
	return count


## How many pixels differ between two frames of one size.
func _unlike(one: Image, other: Image) -> int:
	var count := 0
	for y in one.get_height():
		for x in one.get_width():
			if not one.get_pixel(x, y).is_equal_approx(other.get_pixel(x, y)):
				count += 1
	return count


## PIX-243: sheets laid out apart from their family (PunyArt.LAYOUTS).
func test_odd_sheets_walk_their_own_way() -> void:
	# The troll's sheet draws one side: walking left is its right, mirrored.
	var troll := PunyArt.frames(PunyArt.monster("troll"))
	for i in troll.get_frame_count("walk_right"):
		var mirrored := troll.get_frame_texture("walk_right", i).get_image()
		mirrored.flip_x()
		assert_eq(troll.get_frame_texture("walk_left", i).get_image().get_data(), mirrored.get_data(), "troll frame %d" % i)
	assert_eq(_columns(troll, "walk_right", 16), [0, 1, 2, 3], "not its swing")
	# The mammoth's first two rows are its sides, mirror images of each other.
	var mammoth := PunyArt.frames(PunyArt.monster("golem"))
	var side := mammoth.get_frame_texture("walk_right", 0).get_image()
	side.flip_x()
	assert_lt(_unlike(mammoth.get_frame_texture("walk_left", 0).get_image(), side), 40, "side on both ways")
	assert_gt(_unlike(mammoth.get_frame_texture("walk_down", 0).get_image(), side), 60, "and its front walking down")


## PIX-393: the retouch on two 4 px frames side by side, a light, a mid and
## a shade in the first, the shade on its right edge; the second clear.
func test_restyle_outlines_clear_pixels_and_merges_tones() -> void:
	var image := Image.create(8, 4, false, Image.FORMAT_RGBA8)
	image.set_pixel(1, 1, Color("f7bd4a"))
	image.set_pixel(2, 1, Color("dd993a"))
	image.set_pixel(3, 1, Color("976523"))
	var out := PunyArt.restyle(image, 4, {"dd993a": "f7bd4a"})
	assert_eq(out.get_size(), image.get_size(), "the frames keep their size")
	assert_eq(_tones(image), 3, "three tones drawn")
	assert_eq(_tones(out), 2, "the mid merged into the light")
	assert_eq(out.get_pixel(2, 1), Color("f7bd4a"), "drawn as the light")
	var frame := Rect2i(0, 0, 4, 4)
	for y in 4:
		for x in 8:
			var opaque := image.get_pixel(x, y).a > 0.0
			var beside := false
			for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var by := Vector2i(x, y) + side
				beside = beside or (frame.has_point(Vector2i(x, y)) and frame.has_point(by) and image.get_pixelv(by).a > 0.0)
			var outlined := out.get_pixel(x, y) == PunyArt.OUTLINE
			assert_eq(outlined, not opaque and beside, "(%d, %d): outlined only clear beside the figure" % [x, y])
	assert_eq(out.get_pixel(4, 1).a, 0.0, "never spilling into the next frame")


## The town's dog and cat beside the farm animals (PIX-393): drawn at the
## herd's size, outlined, flatter than Shade drew them, each figure clear of
## its frame's edges so the outline fits in 32 px.
func test_the_dog_and_cat_match_the_farm_animals() -> void:
	for id: String in ["dog", "cat"]:
		var art := PunyArt.villager(id)
		assert_eq(float(art["scale"]), Herd.SCALE, "%s: an art pixel two screen pixels, as the herd's" % id)
		var drawn: Image = load(PunyArt.path(art["sheet"])).get_image()
		for y in range(0, drawn.get_height(), 32):
			for x in range(0, drawn.get_width(), 32):
				var used := drawn.get_region(Rect2i(x, y, 32, 32)).get_used_rect()
				assert_true(not used.has_area() or Rect2i(0, 0, 32, 32).encloses(used.grow(1)), "%s's frame at (%d, %d): room for its outline" % [id, x, y])
		var frame := PunyArt.frames(art).get_frame_texture("walk_right", 0) as AtlasTexture
		assert_eq(frame.region.size, Vector2(32, 32), "%s: its frames' size" % id)
		assert_lt(_tones(frame.atlas.get_image()), _tones(drawn), "%s: fewer tones" % id)
		assert_gt(_count(frame.get_image(), PunyArt.OUTLINE), 20, "%s: outlined" % id)


## How many opaque colours `image` draws, its outline aside.
func _tones(image: Image) -> int:
	var seen := {}
	for y in image.get_height():
		for x in image.get_width():
			var colour := image.get_pixel(x, y)
			if colour.a > 0.0 and colour != PunyArt.OUTLINE:
				seen[colour] = true
	return seen.size()


func _count(image: Image, colour: Color) -> int:
	var count := 0
	for y in image.get_height():
		for x in image.get_width():
			count += int(image.get_pixel(x, y) == colour)
	return count
