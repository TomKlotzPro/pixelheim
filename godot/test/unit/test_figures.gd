extends GutTest
## Everyone on screen has a sheet (PIX-130): every role, every villager the
## web game names, every species in the bestiary, with the animations the
## scene scripts ask for in all four directions.

const DIRS := ["down", "right", "up", "left"]


func _assert_walks_everywhere(spec: Dictionary, who: String) -> void:
	assert_not_null(FigureArt.texture(spec), "%s: missing %s" % [who, spec["sheet"]])
	var frames := Figures.frames(spec)
	for dir in DIRS:
		assert_true(frames.has_animation("walk_" + dir), "%s: no walk_%s" % [who, dir])
		assert_gt(frames.get_frame_count("walk_" + dir), 1, "%s: walk_%s doesn't move" % [who, dir])


func test_every_role_fights_in_four_directions() -> void:
	for role_id: String in Catalog._data()["roles"]:
		var spec := Figures.plain(role_id)
		assert_true(Figures.ROLE_ATTACKS.has(role_id), "%s falls back to the sword" % role_id)
		_assert_walks_everywhere(spec, role_id)
		var frames := Figures.frames(spec)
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
		assert_true(Figures.drawn(sprite), "%s would fall back" % sprite)
		_assert_walks_everywhere(Figures.villager(sprite), sprite)


func test_every_species_has_a_sheet() -> void:
	for id: String in Bestiary._data()["monsters"]:
		assert_true(Figures.MONSTERS.has(id), "%s would fall back to the slime" % id)
		_assert_walks_everywhere(Figures.monster(id), id)


## A pack isn't one wolf drawn three times: two coats by turns, and a leader.
func test_a_packs_wolves_are_told_apart() -> void:
	for kind: String in ["wolf", "frost_wolf"]:
		assert_eq(Figures.fighter({"id": kind, "coat": 2}), Figures.monster(kind))
		assert_eq(Figures.fighter({"id": kind, "coat": 3})["sheet"], "beasts/%s_second" % kind)
		assert_eq(Figures.fighter({"id": kind, "coat": 3, "elite": true})["sheet"], "beasts/%s_leader" % kind)
	assert_eq(Figures.fighter({"id": "orc", "coat": 1, "elite": true}), Figures.monster("orc"), "a kind of one look keeps it")


func test_pick_falls_back_to_what_the_sheet_draws() -> void:
	var slime := Figures.frames(Figures.monster("slime"))
	assert_eq(Figures.pick(slime, "attack", "left"), "attack_left", "a beast strikes to either side")
	var child := Figures.frames(Figures.villager("child"))
	assert_eq(Figures.pick(child, "attack", "left"), "walk_left", "a villager fights nobody: their walk, that way")
	var hero := Figures.frames(Figures.plain("warrior"))
	assert_eq(Figures.pick(hero, "sword", "up"), "sword_up")
	assert_eq(Figures.pick(hero, "attack", "up"), "walk_up", "heroes swing their weapon instead")


func test_frames_are_shared_per_sheet() -> void:
	assert_same(Figures.frames(Figures.monster("skeleton")), Figures.frames(Figures.monster("skeleton")))


## No loop holds a white frame: walking monsters never blink.
func test_no_loop_flashes_white() -> void:
	for monster_id: String in Figures.MONSTERS:
		var frames := Figures.frames(Figures.monster(monster_id))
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


## A step on each foot, whoever walks: the walk's two halves differ.
func test_everyone_puts_both_feet_down() -> void:
	for spec: Dictionary in [Figures.plain("warrior"), Figures.villager("sela")]:
		var frames := Figures.frames(spec)
		for dir in DIRS:
			var half := frames.get_frame_count("walk_" + dir) / 2
			assert_ne(frames.get_frame_texture("walk_" + dir, 0).get_image().get_data(), frames.get_frame_texture("walk_" + dir, half).get_image().get_data(), dir)
	assert_eq(Figures.frames(Figures.monster("king_slime")).get_frame_count("walk_down"), 6, "the king slime's whole hop, not cut at the top")


func test_every_walk_frame_is_drawn() -> void:
	var specs := {}
	specs["hero"] = Figures.plain("warrior")
	for id: String in FigureArt.table("folk/folk.json").keys() + Figures.PETS.keys():
		specs[id] = Figures.villager(id)
	for id: String in Figures.MONSTERS:
		specs[id] = Figures.monster(id)
	for who: String in specs:
		var frames := Figures.frames(specs[who])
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
	var frames := Figures.frames(Figures.monster("wolf"))
	assert_gt(_white_side(frames.get_frame_texture("attack_right", 0).get_image()), 0.0, "fangs to the right")
	assert_lt(_white_side(frames.get_frame_texture("attack_left", 0).get_image()), 0.0, "fangs to the left")


## PIX-606: Old Greymaw at twice the size was a featureless slab from behind:
## every wolf going north is drawn from its own row, the one going away, its
## legs apart under it.
func test_a_wolf_from_behind_shows_its_legs() -> void:
	for id in ["wolf", "frost_wolf"]:
		var spec := Figures.monster(id)
		var frames := Figures.frames(spec)
		for anim in ["idle_up", "walk_up", "attack_up", "hurt_up"]:
			var frame := frames.get_frame_texture(anim, 0) as AtlasTexture
			assert_eq(frame.region.position.y, float(FigureArt.cell(spec).y), "%s %s: the row going away" % [id, anim])
		for anim in ["idle_up", "walk_up"]:
			assert_gt(_runs(frames.get_frame_texture(anim, 0).get_image(), _foot(spec).y - 5), 1, "%s %s: legs, not a slab" % [id, anim])


## Where a figure of ours stands in its cell.
func _foot(spec: Dictionary) -> Vector2i:
	var foot: Array = FigureArt.about(spec["sheet"])["foot"]
	return Vector2i(int(foot[0]), int(foot[1]))


## How many separate stretches of ink row `y` holds.
func _runs(image: Image, y: int) -> int:
	var count := 0
	var inked := false
	for x in image.get_width():
		var ink := image.get_pixel(x, y).a > 0.0
		count += int(ink and not inked)
		inked = ink
	return count


## How far a figure reaches right of where it stands, and left of it.
func _reach(image: Image, foot: Vector2i) -> Vector2i:
	var used := image.get_used_rect()
	return Vector2i(used.end.x - foot.x, foot.x - used.position.x)


## PIX-243: walking right, a fighter faces the side they strike to: both are
## drawn in one row, the blow reaching out ahead of them, further than they
## held it back; and their left is their right in a mirror.
func test_fighters_face_the_way_they_walk() -> void:
	for id in ["pirate", "goblin_digger", "imp", "iron_demon", "wendigo"]:
		var spec := Figures.monster(id)
		var frames := Figures.frames(spec)
		var foot := _foot(spec)
		var walk := frames.get_frame_texture("walk_right", 0) as AtlasTexture
		var blow := frames.get_frame_texture("attack_right", 0) as AtlasTexture
		assert_eq(walk.region.position.y, blow.region.position.y, "%s walks right in the row that strikes right" % id)
		var struck := _reach(blow.get_image(), foot)
		assert_gt(struck.x, _reach(frames.get_frame_texture("windup_right", 0).get_image(), foot).x, "%s strikes out to the right" % id)
		assert_gt(struck.x, struck.y, "%s: ahead, not behind" % id)
		for anim in ["walk", "attack"]:
			var mirrored := frames.get_frame_texture(anim + "_right", 0).get_image()
			mirrored.flip_x()
			assert_eq(frames.get_frame_texture(anim + "_left", 0).get_image().get_data(), mirrored.get_data(), "%s's %s to the left" % [id, anim])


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
	for id: String in Figures.MONSTERS:
		var frames := Figures.frames(Figures.monster(id))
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


## The big ones' claws and every blade's arc are out as the blow lands (the
## attack's first frame), held back until then: never short of the furthest
## the blow reaches by more than a hand; and however many frames a sheet
## draws, the blow takes the time it took.
func test_the_swipe_shows_as_the_blow_lands() -> void:
	var swing := ["troll", "yeti", "ghost", "wendigo", "shade", "imp", "iron_demon", "golem", "frost_mammoth",
		"skeleton", "boneknight", "turncoat", "hollow_guard", "cutthroat", "pirate", "pirate_captain", "goblin_digger"]
	for id: String in Figures.MONSTERS:
		var spec := Figures.monster(id)
		var frames := Figures.frames(spec)
		for dir: String in DIRS:
			if not frames.has_animation("windup_" + dir):
				assert_does_not_have(swing, id, "%s draws its blow back" % id)
				continue
			var blow := "attack_" + dir
			var long := range(frames.get_frame_count(blow)).reduce(func(sum: float, i: int) -> float: return sum + frames.get_frame_duration(blow, i), 0.0) as float
			# A great one's weight stays on what it struck a moment more.
			assert_almost_eq(long / frames.get_animation_speed(blow), FigureArt.FALLS_S if id == "dragon" else 0.3, 0.001, "%s %s: as long as ever" % [id, blow])
		if id in swing:
			var foot := _foot(spec)
			var lands := _reach(frames.get_frame_texture("attack_right", 0).get_image(), foot).x
			assert_gt(lands, _reach(frames.get_frame_texture("windup_right", 0).get_image(), foot).x, "%s: out as it lands" % id)
			for i in range(1, frames.get_frame_count("attack_right")):
				assert_gte(lands, _reach(frames.get_frame_texture("attack_right", i).get_image(), foot).x - 5, "%s: the reach first" % id)


func _opaque(image: Image) -> int:
	var count := 0
	for y in image.get_height():
		for x in image.get_width():
			count += int(image.get_pixel(x, y).a > 0.0)
	return count


## How many pixels differ between two frames of one size.
func _unlike(one: Image, other: Image) -> int:
	var count := 0
	for y in one.get_height():
		for x in one.get_width():
			if not one.get_pixel(x, y).is_equal_approx(other.get_pixel(x, y)):
				count += 1
	return count


## PIX-243: nobody walks backwards. Their left is their right in a mirror,
## frame for frame, and going away is never drawn as coming towards us.
func test_everyone_walks_their_own_way() -> void:
	for id: String in Figures.MONSTERS:
		var frames := Figures.frames(Figures.monster(id))
		for i in frames.get_frame_count("walk_right"):
			var mirrored := frames.get_frame_texture("walk_right", i).get_image()
			mirrored.flip_x()
			assert_eq(frames.get_frame_texture("walk_left", i).get_image().get_data(), mirrored.get_data(), "%s frame %d" % [id, i])
		assert_gt(_unlike(frames.get_frame_texture("walk_up", 0).get_image(), frames.get_frame_texture("walk_down", 0).get_image()), 20, "%s: its back" % id)


## The town's dog and cat beside the farm animals (PIX-393): of one hand, so
## a pixel of theirs is a pixel of the cow's, they stand on one ground line,
## and each picture is clear of its cell's edges: the rim's light has room.
func test_the_dog_and_cat_match_the_farm_animals() -> void:
	var cow := {"sheet": "beasts/cow", "family": "ours"}
	for id: String in ["dog", "cat"]:
		var art := Figures.villager(id)
		assert_eq(float(art.get("scale", 1.0)), Herd.SCALE, "%s: at the herd's size" % id)
		assert_eq([FigureArt.cell(art), _foot(art)], [FigureArt.cell(cow), _foot(cow)], "%s: in the cow's cell, on its line" % id)
		var frames := Figures.frames(art)
		for anim: String in frames.get_animation_names():
			for i in frames.get_frame_count(anim):
				var image := frames.get_frame_texture(anim, i).get_image()
				assert_true(Rect2i(Vector2i.ZERO, image.get_size()).encloses(image.get_used_rect().grow(1)), "%s %s frame %d: room round it" % [id, anim, i])


## An elite is warmer than its kind, but a leader drawn as one keeps its own
## colours: tinted, the white wolves' was beige.
func test_a_leader_keeps_its_own_colours() -> void:
	for kind: String in ["orc", "frost_wolf"]:
		var foe := Enemy.new()
		foe.fighter = Bestiary.spawn(kind, true)
		add_child_autofree(foe)
		assert_eq(foe.sprite.self_modulate, Enemy.ELITE_TINT if kind == "orc" else Color.WHITE, kind)


## A page's picture of somebody nobody has met is the one they'd have, met.
func test_a_still_is_the_first_of_their_breath() -> void:
	var specs: Array[Dictionary] = []
	for id: String in Bestiary.monster_ids():
		specs.append(Figures.monster(id))
	for sprite: String in FigureArt.table("folk/folk.json"):
		specs.append(Figures.villager(sprite))
	# The bounty board's named ones.
	for entry in Hunts.all():
		specs.append(Figures.fighter(Hunts.fighter(entry["id"])))
	for spec in specs:
		var met := Figures.frames(spec)
		Figures._frames_cache.erase(Figures.look_of(spec))
		assert_true(_same(Figures.still(spec), met), spec["sheet"])
		var shines := FigureArt.lit(spec)
		if shines == null or not shines.has_animation("idle_down"):
			assert_false(Figures.still(spec, true).has_animation("idle_down"), "%s: nothing shines" % spec["sheet"])
		else:
			assert_true(_same(Figures.still(spec, true), shines), "%s: what shines" % spec["sheet"])


func _same(still: SpriteFrames, met: SpriteFrames) -> bool:
	return still.get_frame_texture("idle_down", 0).get_image().get_data() == met.get_frame_texture("idle_down", 0).get_image().get_data()
