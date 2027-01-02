extends GutTest
## What stands over a foe's head keeps off the hero and off what rises and
## flies (PIX-469, PIX-470): the level tag makes way for a hero under it,
## a blow's number is drawn over the tags and clear of them from its first
## frame, and a foe's shot flies over them, a few pixels of it.

const TILE := 16.0


class StubHud extends Hud:
	func plates_over() -> Array[Rect2]:
		return []


## What Foes' pass over the words asks of the world. The camera and the HUD
## stand out of the tree (the camera has no world to follow): the bare world
## frees them with itself.
class StubWorld extends "res://test/bare_world.gd":
	func _init() -> void:
		player = preload("res://test/bare_hero.gd").new()
		camera_rig = CameraRig.new()
		fx = WorldFx.new()
		hud = StubHud.new()
		for part: Node in [player, fx]:
			add_child(part)


## A real foe, a slime unless `fighter` says, its feet at `at` (as
## test_foes_rest's), its tag laid out.
func _foe(at: Vector2, fighter := {}) -> Node:
	var foe: Node = Enemy.new()
	foe.fighter = Bestiary.spawn("slime") if fighter.is_empty() else fighter
	add_child_autofree(foe)
	foe.set_physics_process(false)
	foe.global_position = at
	foe.add_to_group("mobs")
	await wait_process_frames(2)
	return foe


## The real tag and bar over a real foe (PIX-469): gone with the hero in the
## cell above, back with the hero below.
func test_a_foes_tag_and_bar_make_way_for_the_hero_above_it() -> void:
	var foe: Node = await _foe(Vector2(200, 200))
	var over: Array = [foe.level_tag, foe.drawing.health_bar, foe.drawing.health_bar_back]
	assert_gt(foe.level_tag.get_global_rect().size.y, 0.0, "a tag laid out")
	for step in 3:
		foe.drawing.make_way(foe.global_position + Vector2(0, -TILE), 0.2)
	for words: CanvasItem in over:
		assert_eq(words.modulate.a, 0.0, "gone under the hero")
	for step in 3:
		foe.drawing.make_way(foe.global_position + Vector2(0, TILE), 0.2)
	for words: CanvasItem in over:
		assert_eq(words.modulate.a, 1.0, "back with the hero below")
	# PIX-602: its labels as the HUD's card keeps off them, only while shown.
	foe.level_tag.visible = true
	assert_eq(foe.drawing.labels(), [foe.level_tag.get_global_rect()] as Array[Rect2], "its tag, shown")
	foe.level_tag.visible = false
	assert_true(foe.drawing.labels().is_empty(), "none hidden")


## Foes' pass asks each foe to make way, and holds the hero's figure in the
## faded tag's place: a blow's number steps up clear of the hero.
func test_the_pass_fades_the_tag_and_keeps_numbers_off_the_hero() -> void:
	var world := StubWorld.new()
	add_child_autofree(world)
	autofree(world.camera_rig)
	var foes := Foes.new()
	foes.world = world
	foes.set_process(false)
	world.add_child(foes)
	var foe: Node = await _foe(Vector2(200, 200))
	foe.level_tag.visible = true
	world.player.global_position = foe.global_position + Vector2(0, -TILE)
	for step in 3:
		foes._process(0.2)
	assert_eq(foe.level_tag.modulate.a, 0.0, "the pass made the tag make way")
	var hero := Rect2(world.player.global_position + Foes.HERO.position, Foes.HERO.size)
	world.fx.float_number(14, foe.global_position + Vector2(0, -20), Color.WHITE)
	assert_eq(world.fx.shown().size(), 1)
	for word in world.fx.shown():
		assert_false(word.intersects(hero), "%s clear of the hero %s" % [word, hero])
		# PIX-515: stepped up over the hero's head, it read as damage taken.
		assert_gt(word.position.y, hero.position.y, "%s beside the hero %s, not over their head" % [word, hero])
	world.player.global_position = foe.global_position + Vector2(0, TILE)
	for step in 3:
		foes._process(0.2)
	assert_eq(foe.level_tag.modulate.a, 1.0, "and back")


## Foes whose hours are only counted: two packs to come, one each asking.
class CountingFoes extends Foes:
	var asked := 0

	func keep_hours(_arriving := false, _at_most := -1) -> int:
		asked += 1
		return 1 if asked <= 2 else 0


## PIX-603: over a line the packs come a frame each, the first not in the
## crossing's own frame nor the folk's after it (it was 5.7 ms of the web's 16).
func test_over_a_line_the_packs_come_after_the_crossings_frames() -> void:
	var world := StubWorld.new()
	add_child_autofree(world)
	autofree(world.camera_rig)
	world.map = MapData.load_by_id("deepwood")
	var foes := CountingFoes.new()
	foes.world = world
	foes.set_process(false)
	world.add_child(foes)
	foes.come_in()
	for frame in Foes.COME_AFTER - 1:
		foes._process(0.016)
	assert_eq(foes.asked, 0, "none in the crossing's frame or the next")
	for frame in 5:
		foes._process(0.016)
	assert_eq(foes.asked, 3, "then a pack a frame, until none is left to come")


## Folk who are only counted: seven wanderers live on the map walked into.
class CountingFolk extends Folk:
	var stood := 0
	var hours := 0

	func folk_of(_data: MapData) -> Array:
		var seven := []
		for i in 7:
			seven.append({"wander": true})
		return seven

	func stand_one(_npc: Dictionary, _by := Npc.NOWHERE) -> Npc:
		stood += 1
		return null

	func keep_hours(_arriving := false) -> void:
		hours += 1


## PIX-603: and its folk a few a frame from the frame after the crossing's,
## each lot put where the hour has it (Saltmere's at once were 12 ms).
func test_over_a_line_the_folk_come_a_few_a_frame() -> void:
	var world := StubWorld.new()
	add_child_autofree(world)
	autofree(world.camera_rig)
	world.map = MapData.load_by_id("saltmere")
	var folk := CountingFolk.new()
	folk.world = world
	folk.set_process(false)
	world.add_child(folk)
	var came := [0]
	folk.come_in(func(_villager: Npc) -> void: came[0] += 1)
	folk._process(0.016)
	assert_eq(folk.stood, 0, "none in the crossing's frame")
	var by_frame: Array[int] = []
	for frame in 5:
		folk._process(0.016)
		by_frame.append(folk.stood)
	assert_eq(by_frame, [3, 6, 7, 7, 7] as Array[int])
	assert_eq(folk.hours, 3, "each lot where the hour puts it")
	assert_eq(came[0], 7, "and each coming into sight")
	folk.come_in(func(_villager: Npc) -> void: pass)
	folk._process(0.016)
	folk._process(0.016)
	folk.spawn_for(world.map)
	folk._process(0.016)
	assert_eq(folk.stood, 7 + 3 + 7, "a door taken meanwhile makes its own folk, and none of the line's after")
## PIX-614: a slime the Tidecaller called kept its "Lv 1" over « The
## Tidecaller », and the boss's "Lv 6" went. In a fight a boss's tag comes
## first, nearest or not, and its name under it is its own too: a slime's
## tag on the name hides, and the name is held as the tag is, what the
## words rising over the world keep off.
func test_a_bosss_tag_and_name_come_before_a_slimes() -> void:
	var world := StubWorld.new()
	add_child_autofree(world)
	autofree(world.camera_rig)
	var foes := Foes.new()
	foes.world = world
	foes.set_process(false)
	world.add_child(foes)
	var boss: Node = await _foe(Vector2(200, 200), Hunts.fighter("tidecaller"))
	var slime: Node = await _foe(Vector2(200, 200))
	var plate: Label = boss.drawing.name_plate
	assert_not_null(plate, "a named boss shows its name")
	# The slime's tag on the middle of the boss's name, its tag's left of it;
	# the hero beside the slime, nearer it than the boss, under neither.
	slime.global_position += plate.get_global_rect().get_center() - slime.level_tag.get_global_rect().get_center()
	slime.global_position.x -= 8.0
	world.player.global_position = slime.global_position + Vector2(-3.0 * TILE, 0)
	assert_lt(world.player.global_position.distance_to(slime.global_position), world.player.global_position.distance_to(boss.global_position), "the slime nearer")
	foes.hunted_at = GameClock.played()
	for foe: Node in [boss, slime]:
		foe.level_tag.visible = true
	foes._process(0.0)
	assert_true(boss.level_tag.visible, "the boss's tag kept")
	assert_true(plate.visible, "and its name")
	assert_false(slime.level_tag.visible, "the slime's on the name hidden")
	var name_rect := plate.get_global_rect()
	assert_true(world.fx._reserved.any(func(held: Rect2) -> bool: return held.encloses(name_rect) and held.encloses(boss.level_tag.get_global_rect())), "the name held with the tag: %s in %s" % [name_rect, world.fx._reserved])


## PIX-649: at Duchess's camp, idle, her « Lv 6 » never showed: her wolf,
## nearer the hero, kept its « Lv 4 » on her name, and her goblin's « Lv 2 »
## stood on her body. A legend's name and level come before its pack's tags,
## and the tags on its figure hide; in a fight it is the tag its pack keeps.
func test_a_legends_name_and_level_come_before_its_packs_tags() -> void:
	var world := StubWorld.new()
	add_child_autofree(world)
	autofree(world.camera_rig)
	var foes := Foes.new()
	foes.world = world
	foes.set_process(false)
	world.add_child(foes)
	var fighter := Bestiary.spawn("goblin", true, 5)
	fighter.merge({"name": "Duchess", "legend": "duchess"})
	var legend: Node = await _foe(Vector2(200, 200), fighter)
	var wolf: Node = await _foe(Vector2(200, 200))
	var goblin: Node = await _foe(Vector2(200, 200))
	var plate: Label = legend.drawing.name_plate
	assert_not_null(plate, "the legend shows its name")
	# The wolf's tag on the end of her name, the goblin's on her body; both
	# nearer the hero, who stands under none of it.
	wolf.global_position += plate.get_global_rect().end - wolf.level_tag.get_global_rect().get_center()
	goblin.global_position += legend.global_position + Vector2(0, -6) - goblin.level_tag.get_global_rect().get_center()
	world.player.global_position = legend.global_position + Vector2(3.0 * TILE, 2.0 * TILE)
	for mate: Node in [wolf, goblin]:
		assert_lt(world.player.global_position.distance_to(mate.global_position), world.player.global_position.distance_to(legend.global_position), "the mate nearer")
	for foe: Node in [legend, wolf, goblin]:
		foe.level_tag.visible = true
	foes._process(0.0)
	assert_true(legend.level_tag.visible, "her level kept")
	assert_eq((legend.level_tag.get_child(0) as Label).text, str(Bestiary.level_of(fighter)), "her own")
	assert_true(plate.visible, "and her name")
	assert_false(wolf.level_tag.visible, "the wolf's on her name hidden")
	assert_false(goblin.level_tag.visible, "the goblin's on her body hidden")
	# In a fight the pack's one tag is hers, reading its highest.
	foes.hunted_at = GameClock.played()
	for foe: Node in [legend, wolf, goblin]:
		foe.level_tag.visible = true
	foes._process(0.0)
	assert_true(legend.level_tag.visible, "in a fight the pack's tag is hers")
	assert_false(wolf.level_tag.visible or goblin.level_tag.visible, "and theirs wait")


## PIX-649 at the ticket's own cell: the hero two cells north of Duchess,
## walking down to her camp, stood where her « Lv 6 » and « Duchess » stand,
## and both faded (PIX-469). A named foe's words step under its feet, with
## no figure there, and read there; its bar still makes way, and back over
## its head they go once the hero has left.
func test_a_legends_words_step_under_its_feet_for_the_hero() -> void:
	var fighter := Bestiary.spawn("goblin", true, 5)
	fighter.merge({"name": "Duchess", "legend": "duchess"})
	var legend: Node = await _foe(Vector2(200, 200), fighter)
	var plate: Label = legend.drawing.name_plate
	var head: Array[Rect2] = [legend.level_tag.get_global_rect(), plate.get_global_rect()]
	var north: Vector2 = legend.global_position + Vector2(0, -2.0 * TILE)
	assert_true(head.any(func(words: Rect2) -> bool: return Foes.hero_under(words, north)), "the hero two cells north under her words")
	for step in 3:
		legend.drawing.make_way(north, 0.2)
	for words: Control in [legend.level_tag, plate]:
		assert_eq(words.modulate.a, 1.0, "read")
		assert_gt(words.get_global_rect().position.y, legend.global_position.y, "under her feet")
		assert_false(Foes.hero_under(words.get_global_rect(), north), "off the hero")
	assert_eq(legend.drawing.health_bar.modulate.a, 0.0, "her bar makes way")
	for step in 3:
		legend.drawing.make_way(legend.global_position + Vector2(0, TILE), 0.2)
	# Moved and back, a Control's size keeps a float's crumb (31 to 30.999998).
	var back: Array[Control] = [legend.level_tag, plate]
	for at in back.size():
		assert_true(back[at].get_global_rect().is_equal_approx(head[at]), "back over her head: %s" % back[at].get_global_rect())
	assert_eq(legend.drawing.health_bar.modulate.a, 1.0, "and her bar")


## PIX-666: in a pack of gunners the pack's one « Lv 5 », on its nearest,
## stood over a reloading gunner's clock and only the clock's rim showed;
## a lone gunner's own tag waits under it. The pack's tag gives way to a
## foe's tell as a foe's own does, and is back once the tell is over. A
## named foe's "!" stands over its own words, which keep.
func test_a_packs_tag_gives_way_to_a_foes_tell() -> void:
	var world := StubWorld.new()
	add_child_autofree(world)
	autofree(world.camera_rig)
	var foes := Foes.new()
	foes.world = world
	foes.set_process(false)
	world.add_child(foes)
	var reloading: Node = await _foe(Vector2(200, 200))
	var nearest: Node = await _foe(Vector2(200, 200))
	var clock := AnimatedSprite2D.new()
	clock.sprite_frames = ItemIcons.effect(TrickBrain.CLOCK)
	clock.centered = false
	clock.position = Vector2(-8, reloading.drawing.head_foot() - 16.0)
	reloading.add_child(clock)
	reloading.drawing.trick_mark = clock
	reloading.drawing.tick()
	assert_false(reloading.level_tag.visible, "its own tag waits under its clock")
	# The nearest's tag on the clock, the hero under neither.
	nearest.global_position += reloading.drawing.mark_rect().get_center() - nearest.level_tag.get_global_rect().get_center()
	world.player.global_position = nearest.global_position + Vector2(-3.0 * TILE, 0)
	assert_lt(world.player.global_position.distance_to(nearest.global_position), world.player.global_position.distance_to(reloading.global_position), "the nearest nearer")
	foes.hunted_at = GameClock.played()
	nearest.level_tag.visible = true
	foes._process(0.0)
	assert_false(nearest.level_tag.visible, "the pack's tag gives way to the clock")
	assert_eq(foes.tags_shown, [] as Array[Rect2], "none over it")
	clock.free()
	for foe: Node in [reloading, nearest]:
		foe.level_tag.visible = true
	foes._process(0.0)
	assert_eq(foes.tags_shown.size(), 1, "its clock gone, the pack's one tag back")
	var fighter := Bestiary.spawn("goblin", true, 5)
	fighter.merge({"name": "Duchess", "legend": "duchess"})
	var legend: Node = await _foe(Vector2(400, 200), fighter)
	legend.drawing.alert(0.5)
	assert_true(legend.drawing.mark_rect().has_area(), "her \"!\" up")
	legend.level_tag.visible = true
	foes._process(0.0)
	assert_true(legend.level_tag.visible, "a legend's level under her own \"!\"")


## PIX-649's review: at the ticket's own cell her goblin stands under
## Duchess's feet, and her words stepped down across it, reading as its.
## They step beside her, on the side no figure stands, and keep over her
## head, fading, where no side has room.
func test_a_legends_words_keep_off_its_packs_figures() -> void:
	var fighter := Bestiary.spawn("goblin", true, 5)
	fighter.merge({"name": "Duchess", "legend": "duchess"})
	var legend: Node = await _foe(Vector2(200, 200), fighter)
	var goblin: Node = await _foe(legend.global_position + Vector2(0, TILE))
	var wolf: Node = await _foe(legend.global_position + Vector2(TILE, 0))
	var plate: Label = legend.drawing.name_plate
	var north: Vector2 = legend.global_position + Vector2(0, -2.0 * TILE)
	for step in 3:
		legend.drawing.make_way(north, 0.2)
	assert_lt(legend.drawing.aside.x, 0.0, "beside her, left, where no figure stands")
	for words: Control in [legend.level_tag, plate]:
		assert_eq(words.modulate.a, 1.0, "read")
		assert_false(Foes.hero_under(words.get_global_rect(), north), "off the hero")
		for figure: Node in [legend, goblin, wolf]:
			assert_false(words.get_global_rect().intersects(figure.drawing.figure()), "off every figure: %s" % figure.fighter["name"])
	# One on her left too: no room, so over her head, and faded.
	await _foe(legend.global_position + Vector2(-TILE, 0))
	for step in 3:
		legend.drawing.make_way(north, 0.2)
	assert_eq(legend.drawing.aside, Vector2.ZERO, "over her head")
	assert_eq(plate.modulate.a, 0.0, "faded")


## PIX-614: beside the Seam Warden the hero's red 15 had no room over its
## tag and name within NUMBER_LIFT, was lifted that far all the same and
## stood on « The Seam Warden ». A number that can't clear the words over
## it stays under them, its whole rise, and no lower than it came up.
func test_a_number_stays_under_a_name_it_cannot_clear() -> void:
	var world := StubWorld.new()
	add_child_autofree(world)
	autofree(world.camera_rig)
	world.fx.world = world
	world.player.global_position = Vector2(200, 200)
	var hero := Rect2(world.player.global_position + Foes.HERO.position, Foes.HERO.size)
	# A boss's tag and name over the hero's head, too tall to step over.
	var words := Rect2(160, hero.position.y - 32.0, 80, 22)
	world.fx.keep_clear([words] as Array[Rect2], [] as Array[Rect2], [hero] as Array[Rect2])
	world.fx.float_number(15, world.player.global_position + Vector2(0, -22), Color.RED, false, world.player)
	var label: Label = world.fx.get_children().filter(func(stand: Node) -> bool: return stand.has_meta("word"))[0].get_meta("word")
	var born := world.fx.shown()[0]
	assert_false(born.intersects(words), "%s under the words %s" % [born, words])
	assert_false(born.intersects(hero), "and off the hero's face %s" % hero)
	# Its rise, a step at a time, as its tween takes it up.
	for step in 4:
		label.position.y -= WorldFx.NUMBER_RISE / 4.0
		world.fx.keep_clear([words] as Array[Rect2], [] as Array[Rect2], [hero] as Array[Rect2])
		var number: Rect2 = world.fx.shown()[0]
		assert_false(number.intersects(words), "step %s: %s under the words %s, not on them" % [step + 1, number, words])
		assert_gte(number.position.y, born.position.y - WorldFx.NUMBER_RISE, "risen no further than its rise")
	# Words whose foot is just over the hero's head: under them still, the
	# rise all gone, though the tween has taken it past their foot.
	var came := float(label.get_meta("born")) + WorldFx.ink_of("15").position.y
	var close := Rect2(160, hero.position.y - 25.0, 80, 22)
	world.fx.keep_clear([close] as Array[Rect2], [] as Array[Rect2], [hero] as Array[Rect2])
	var under: Rect2 = world.fx.shown()[0]
	assert_false(under.intersects(close), "%s under the words %s" % [under, close])
	assert_lte(under.position.y, came, "no lower than it came up")
	# Words down over where it came up: there, no lower.
	var low := Rect2(160, came - 18.0, 80, 20)
	world.fx.keep_clear([low] as Array[Rect2], [] as Array[Rect2], [hero] as Array[Rect2])
	assert_almost_eq(world.fx.shown()[0].position.y, came, 0.5, "never under where it came up")


## A camera that shows what lies left of `edge` and nothing past it.
class EdgeCamera extends CameraRig:
	var edge := 0.0

	func view_rect(_margin := 0.0) -> Rect2:
		return Rect2()

	func in_view(at: Vector2, _margin := 0.0) -> bool:
		return at.x <= edge


## PIX-571: a pack in a file, an orc's 81 came up over the orc behind it and
## read as that one's; and at the view's edge a fireball's number stepped
## aside off the screen, so the hit showed none. A blow's number rises by
## the foe it hit, never over another, and where the camera shows it.
func test_a_number_keeps_by_its_own_foe_and_on_the_screen() -> void:
	var world := StubWorld.new()
	add_child_autofree(world)
	world.camera_rig.free()
	var rig := EdgeCamera.new()
	rig.camera = autofree(Camera2D.new())
	rig.edge = 10000.0
	world.camera_rig = rig
	world.fx.world = world
	world.player.global_position = Vector2(100, 400)
	var hit := Node2D.new()
	var behind := Node2D.new()
	for foe: Node2D in [hit, behind]:
		add_child_autofree(foe)
		foe.add_to_group("mobs")
	hit.global_position = Vector2(200, 200)
	behind.global_position = Vector2(200, 200 - TILE)
	world.fx.float_number(81, hit.global_position + Vector2(0, -18), Color.WHITE, false, hit)
	var number: Rect2 = world.fx.shown()[0]
	var other := Rect2(behind.global_position + Foes.HERO.position, Foes.HERO.size)
	var path := number.grow_individual(0.0, WorldFx.NUMBER_RISE, 0.0, 0.0)
	assert_false(path.intersects(other), "%s never rises over the foe behind %s" % [number, other])
	assert_lt(absf(number.get_center().x - hit.global_position.x), 1.5 * TILE, "by the foe it hit")
	assert_gt(number.end.y, hit.global_position.y - 2.0 * TILE, "and no higher than its head")
	# The view ends just right of the foes: the number takes the left.
	# (In another colour: one of its own would count up where the 81 stands.)
	behind.global_position = Vector2(400, 200 - TILE)
	hit.global_position = Vector2(400, 200)
	rig.edge = 408.0
	world.fx.float_number(40, hit.global_position + Vector2(0, -18), Color.YELLOW, false, hit)
	var seen: Rect2 = world.fx.shown()[1]
	assert_lte(seen.end.x, rig.edge, "%s on the screen" % seen)


## PIX-586: three orcs in a file beside the hero, one swing on all three:
## the bottom one's 18 had no side free (the hero at one, the middle one's
## number at the other) and stood on the middle orc's body. Each number
## rises by its own foe, off every other and off the hero, whatever the
## order the blows land in.
func test_a_file_of_foes_each_number_by_its_own() -> void:
	for order: Array in [[0, 1, 2], [2, 1, 0], [1, 0, 2], [1, 2, 0]]:
		var world := StubWorld.new()
		add_child_autofree(world)
		autofree(world.camera_rig)
		world.fx.world = world
		world.player.global_position = Vector2(200, 200)
		var hero := Rect2(world.player.global_position + Foes.HERO.position, Foes.HERO.size)
		world.fx.keep_clear([] as Array[Rect2], [] as Array[Rect2], [hero] as Array[Rect2])
		var file: Array[Node2D] = []
		for row in 3:
			var foe := Node2D.new()
			add_child_autofree(foe)
			foe.add_to_group("mobs")
			foe.global_position = Vector2(200 + TILE, 200 + (row - 1) * TILE)
			file.append(foe)
		for index: int in order:
			world.fx.float_number(23 - index, file[index].global_position + Vector2(0, -18), Color.WHITE, false, file[index])
		for at in order.size():
			var foe: Node2D = file[order[at]]
			var number: Rect2 = world.fx.shown()[at]
			var path := number.grow_individual(0.0, WorldFx.NUMBER_RISE, 0.0, 0.0)
			assert_false(path.intersects(hero), "order %s: %s off the hero %s" % [order, number, hero])
			for other: Node2D in file:
				var body := Rect2(other.global_position + Foes.HERO.position, Foes.HERO.size)
				assert_true(other == foe or not path.intersects(body), "order %s: %s never over the foe at %s" % [order, number, other.global_position])
			assert_lte(absf(number.get_center().x - foe.global_position.x), WorldFx.ASIDE_MOST + 4.5, "order %s: %s by its foe %s" % [order, number, foe.global_position])
			assert_lt(number.position.y, foe.global_position.y, "order %s: %s over its feet" % [order, number])
		for foe in file:
			foe.remove_from_group("mobs")


## PIX-653: Shield Slam stunned the roaring Turncoat in a file beside the
## hero, and « Interrupted! », stepped up clear of its tag and risen, stood
## over the Turncoat three rows up and read as that one's; an orc's, the orc
## knocked back and gone on, was left over the orc above. A foe's own word
## keeps by its foe: under the foe over it all through its rise, two rows up
## or three, and moving as its foe moves; its foe freed, where it was.
func test_a_foes_word_keeps_by_its_foe_in_a_file() -> void:
	# Settled at its size: the pop's double size is drawn about its middle.
	var still := GameState.settings.reduce_motion
	GameState.settings.reduce_motion = true
	for rows: int in [2, 3]:
		var world := StubWorld.new()
		add_child_autofree(world)
		autofree(world.camera_rig)
		world.fx.world = world
		world.player.global_position = Vector2(200 + TILE, 200)
		var hero := Rect2(world.player.global_position + Foes.HERO.position, Foes.HERO.size)
		var struck := Node2D.new()
		var above := Node2D.new()
		for foe: Node2D in [struck, above]:
			add_child_autofree(foe)
			foe.add_to_group("mobs")
		struck.global_position = Vector2(200, 200)
		above.global_position = Vector2(200, 200 - rows * TILE)
		var body := Rect2(above.global_position + Foes.HERO.position, Foes.HERO.size)
		# The pack's tag over the struck one.
		var tags: Array[Rect2] = [Rect2(190, 170, 20, 9)]
		world.fx.keep_clear(tags, [] as Array[Rect2], [hero] as Array[Rect2])
		world.fx.float_text("Interrupted!", struck.global_position + Vector2(0, -26), Color.WHITE, true, struck)
		var label: Label = world.fx.get_children().filter(func(stand: Node) -> bool: return stand.has_meta("word"))[0].get_meta("word")
		# Its rise, a step at a time, as its tween takes it up.
		for step in 5:
			var word: Rect2 = world.fx.shown()[0]
			assert_false(word.intersects(body), "%s rows, step %s: %s never over the foe above %s" % [rows, step, word, body])
			assert_almost_eq(word.get_center().x, struck.global_position.x, 1.0, "%s rows: over its own foe" % rows)
			assert_lt(word.end.y, struck.global_position.y - 8.0, "%s rows: over its head" % rows)
			label.position.y -= 4.0
			world.fx.keep_clear(tags, [] as Array[Rect2], [hero] as Array[Rect2])
		# Knocked back and on: the word goes with it.
		var before: Rect2 = world.fx.shown()[0]
		struck.global_position += Vector2(-2.0 * TILE, TILE)
		world.fx.keep_clear([] as Array[Rect2], [] as Array[Rect2], [hero] as Array[Rect2])
		assert_eq(world.fx.shown()[0].position - before.position, Vector2(-2.0 * TILE, TILE), "%s rows: with its foe" % rows)
		# A door frees it: the word stays where it was (PIX-503).
		before = world.fx.shown()[0]
		struck.free()
		world.fx.keep_clear([] as Array[Rect2], [] as Array[Rect2], [hero] as Array[Rect2])
		assert_eq(world.fx.shown()[0], before, "%s rows: its foe gone, where it was" % rows)
		above.remove_from_group("mobs")
	GameState.settings.reduce_motion = still


## PIX-586: an orc in the cell over the hero, the hero's own red 5 rose on
## its body and read as a blow dealt to it. It comes up at the hero's
## head's side then, off the foe.
func test_the_heros_own_number_keeps_off_a_foe_over_them() -> void:
	var world := StubWorld.new()
	add_child_autofree(world)
	autofree(world.camera_rig)
	world.fx.world = world
	world.player.global_position = Vector2(200, 200)
	var hero := Rect2(world.player.global_position + Foes.HERO.position, Foes.HERO.size)
	world.fx.keep_clear([] as Array[Rect2], [] as Array[Rect2], [hero] as Array[Rect2])
	var foe := Node2D.new()
	add_child_autofree(foe)
	foe.add_to_group("mobs")
	foe.global_position = Vector2(200, 200 - TILE)
	world.fx.float_number(5, world.player.global_position + Vector2(0, -22), Color.RED, false, world.player)
	var number: Rect2 = world.fx.shown()[0]
	var body := Rect2(foe.global_position + Foes.HERO.position, Foes.HERO.size)
	assert_false(number.grow_individual(0.0, WorldFx.NUMBER_RISE, 0.0, 0.0).intersects(body), "%s and its rise off the foe %s" % [number, body])
	assert_false(number.intersects(hero), "off the hero's face %s" % hero)
	assert_lte(absf(number.get_center().x - hero.get_center().x), WorldFx.ASIDE_MOST + 4.5, "by the hero")
	assert_between(number.get_center().y, hero.position.y - WorldFx.NUMBER_LIFT, hero.get_center().y, "at their head")
	foe.remove_from_group("mobs")


## PIX-571: with no side free (the hero at one, the view's end at the other)
## under a pack's marks, the number stood three cells over the foe it hit.
## It steps up NUMBER_LIFT at most and shows there, by its foe.
func test_a_number_with_no_room_stays_by_its_foe() -> void:
	var fx := WorldFx.new()
	add_child_autofree(fx)
	var foe := Vector2(200, 200)
	# Marks and figures everywhere over it and at its sides.
	fx.keep_clear([] as Array[Rect2], [] as Array[Rect2], [Rect2(140, 100, 120, 100)] as Array[Rect2])
	fx.float_number(68, foe + Vector2(0, -18), Color.WHITE, false, autofree(Node.new()))
	var number: Rect2 = fx.shown()[0]
	assert_gte(number.position.y, foe.y - 18.0 - WorldFx.NUMBER_LIFT - 1.0, "%s by its foe, not cells above it" % number)


## PIX-576: the hero's own number, with marks and figures all about, rose
## two cells over their head. It steps up NUMBER_LIFT at most, as a foe's.
func test_the_heros_own_number_stays_by_their_head() -> void:
	var world := StubWorld.new()
	add_child_autofree(world)
	autofree(world.camera_rig)
	world.fx.world = world
	world.player.global_position = Vector2(200, 200)
	world.fx.keep_clear([] as Array[Rect2], [] as Array[Rect2], [Rect2(140, 100, 120, 100)] as Array[Rect2])
	world.fx.float_number(6, world.player.global_position + Vector2(0, -22), Color.RED, false, world.player)
	var number: Rect2 = world.fx.shown()[0]
	assert_gte(number.position.y, 200.0 - 22.0 - WorldFx.NUMBER_LIFT - 1.0, "%s by the hero, not cells above them" % number)


## PIX-571: a foe falling is no figure a number must keep off.
func test_a_number_does_not_avoid_a_dying_foe() -> void:
	var fx := WorldFx.new()
	add_child_autofree(fx)
	var foe: Enemy = await _foe(Vector2(200, 200))
	var hit: Node = autofree(Node.new())
	assert_eq(fx._others(hit).size(), 1, "a standing foe is kept off")
	foe.dying = true
	assert_eq(fx._others(hit), [] as Array[Rect2], "a dying one isn't")


## A foe's tag as Enemy lays it out, over its head: the foe's feet at `at`.
func _tag(at: Vector2) -> Rect2:
	return Rect2(at.x - 10.0, at.y - 18.0 - 9.0, 20.0, 9.0)


func test_a_tag_is_over_the_hero_in_the_cell_above_its_foe_only() -> void:
	var foe := Vector2(200, 200)
	assert_true(Foes.hero_under(_tag(foe), foe + Vector2(0, -TILE)), "the cell above: the playtest's rogue over the gunner")
	assert_true(Foes.hero_under(_tag(foe), foe + Vector2(8, -TILE)), "half a cell to the side of it")
	assert_false(Foes.hero_under(_tag(foe), foe + Vector2(0, TILE)), "below the foe")
	assert_false(Foes.hero_under(_tag(foe), foe + Vector2(TILE, 0)), "beside it")
	assert_false(Foes.hero_under(_tag(foe), foe + Vector2(0, -3 * TILE)), "well above")


func test_what_rises_and_flies_is_drawn_over_the_tags() -> void:
	assert_gt(Foes.OVER_TAGS, Foes.TAG_Z)
	var fx := WorldFx.new()
	add_child_autofree(fx)
	fx.float_number(14, Vector2(100, 100), Color.WHITE)
	fx.float_text("dodged", Vector2(100, 60), Color.WHITE)
	for stand: Node in fx.get_children():
		assert_gt((stand.get_meta("word") as Label).z_index, Foes.TAG_Z, "a word over the tags")
	var bolt := Firebolt.new()
	bolt.look = "ball"
	bolt.set_physics_process(false)
	add_child_autofree(bolt)
	assert_gt(bolt.z_index, Foes.TAG_Z, "a shot over the tags")
	assert_false(bolt.get_children().any(func(part: Node) -> bool: return part is Polygon2D), "no flash of its own: the gunner's sheet draws one")
	var plain := Firebolt.new()
	plain.look = "ball"
	plain.flash = true
	plain.set_physics_process(false)
	add_child_autofree(plain)
	assert_true(plain.get_children().any(func(part: Node) -> bool: return part is Polygon2D), "a flash for a shooter with no attack drawn")


## PIX-657: « Interrompu ! »'s narrow space is a screen pixel at the
## float's scale, lost in its outlines: a float has a word space there.
func test_a_floats_narrow_space_is_a_word_space() -> void:
	var fx := WorldFx.new()
	add_child_autofree(fx)
	fx.float_text("Interrompu !", Vector2(100, 60), Color.WHITE)
	assert_eq((fx.get_child(0).get_meta("word") as Label).text, "Interrompu !")


## The number began behind the plate and stepped up a frame late: a blow
## landing after the frame's pass.
func test_a_number_is_clear_of_the_tag_from_its_first_frame() -> void:
	var fx := WorldFx.new()
	add_child_autofree(fx)
	var tag := Rect2(90, 73, 20, 9)
	fx.keep_clear([tag] as Array[Rect2])
	fx.float_number(14, Vector2(100, 72), Color.WHITE)
	for word in fx.shown():
		assert_false(word.intersects(tag), "%s clear of the tag %s" % [word, tag])
	assert_eq(fx.shown().size(), 1)


## One cream pixel on the sand could not be seen: a gun's ball is a few
## pixels of it, rimmed dark.
func test_a_ball_is_not_one_pixel() -> void:
	for along: Vector2 in [Vector2.RIGHT, Vector2.UP, Vector2(-1, -3).normalized()]:
		var shot := Firebolt.ball(along)
		var drawn := Rect2()
		var rimmed := false
		for part: ColorRect in shot.get_children():
			var rect := Rect2(part.position, part.size)
			rimmed = rimmed or part.color == Firebolt.RIM
			drawn = rect if drawn.size == Vector2.ZERO else drawn.merge(rect)
		assert_gte(maxf(drawn.size.x, drawn.size.y), 4.0, "along %s it is %s" % [along, drawn.size])
		assert_true(rimmed, "in a dark rim")
		shot.free()


## PIX-515: a blow's number on a foe under the hero stepped up clear of them
## and floated over the hero's head, where the damage they take is told. It
## comes up at the foe's side, its whole rise off the hero; the hero's own
## number stands over their head, off their face.
func test_a_blow_dealt_never_floats_over_the_heros_head() -> void:
	var world := StubWorld.new()
	add_child_autofree(world)
	autofree(world.camera_rig)
	world.fx.world = world
	var foe := Vector2(200, 200)
	world.player.global_position = foe + Vector2(0, -TILE)
	var hero := Rect2(world.player.global_position + Foes.HERO.position, Foes.HERO.size)
	world.fx.keep_clear([] as Array[Rect2], [] as Array[Rect2], [hero] as Array[Rect2])
	world.fx.float_number(14, foe + Vector2(0, -18), Color.WHITE, false, autofree(Node.new()))
	var dealt: Rect2 = world.fx.shown()[0]
	var rise := dealt.grow_individual(0.0, WorldFx.NUMBER_RISE, 0.0, 0.0)
	assert_false(rise.intersects(hero), "its whole rise %s off the hero %s" % [rise, hero])
	assert_gt(rise.position.y, hero.position.y, "never over their head")
	assert_true(dealt.position.x >= hero.end.x or dealt.end.x <= hero.position.x, "at the side")
	assert_lte(absf(dealt.get_center().x - foe.x), WorldFx.ASIDE_MOST + 4.5, "by its foe still")
	world.fx.float_number(6, world.player.global_position + Vector2(0, -22), Color.RED, false, world.player)
	var taken: Rect2 = world.fx.shown()[1]
	assert_almost_eq(taken.get_center().x, hero.get_center().x, 4.5, "the hero's own over them")
	assert_lte(taken.end.y, hero.position.y, "over their head, off their face")


## PIX-515 (review): with a number, a win or a mark at both sides of the
## foe already, the number stayed over it and stepped up over the hero's
## head all the same. It takes the far side then, off the hero's column.
func test_a_blow_dealt_in_a_crowd_keeps_off_the_heros_head() -> void:
	var fx := WorldFx.new()
	add_child_autofree(fx)
	var foe := Vector2(200, 200)
	var hero := Rect2(foe + Vector2(0, -TILE) + Foes.HERO.position, Foes.HERO.size)
	var sides: Array[Rect2] = [hero, Rect2(foe.x - 34.0, foe.y - 40.0, 26.0, 40.0), Rect2(foe.x + 8.0, foe.y - 40.0, 26.0, 40.0)]
	fx.keep_clear([] as Array[Rect2], [] as Array[Rect2], sides)
	fx.float_number(14, foe + Vector2(0, -18), Color.WHITE, false, autofree(Node.new()))
	var dealt: Rect2 = fx.shown()[0]
	assert_true(dealt.position.x >= hero.end.x or dealt.end.x <= hero.position.x, "%s beside the hero %s, not over their head" % [dealt, hero])


## PIX-515 (review): blows joined into one number (PIX-334) jumped from
## side to side, each stepping aside of the number it replaced, 18 px left
## then right and 6 px lower at every blow. The number counts up where it
## was: over its foe, or at the same side of a hero standing there.
func test_blows_joined_count_up_in_one_place() -> void:
	var fx := WorldFx.new()
	add_child_autofree(fx)
	var foe := Vector2(100, 200)
	var who: Node = autofree(Node.new())
	for blow in 4:
		fx.float_number(3, foe + Vector2(0, -18), Color.WHITE, false, who)
		assert_eq(fx.shown().size(), 1, "one number, the last on its way out")
		assert_almost_eq(fx.shown()[0].get_center().x, foe.x, 4.5, "blow %s over its foe" % (blow + 1))
	# Another foe, the hero in the cell over it.
	foe.x = 300.0
	var hero := Rect2(foe + Vector2(0, -TILE) + Foes.HERO.position, Foes.HERO.size)
	fx.keep_clear([] as Array[Rect2], [] as Array[Rect2], [hero] as Array[Rect2])
	var other: Node = autofree(Node.new())
	var side := 0.0
	for blow in 4:
		fx.float_number(3, foe + Vector2(0, -18), Color.WHITE, false, other)
		assert_eq(fx.shown().size(), 2, "the first foe's number and this one's")
		var at: Rect2 = fx.shown()[1]
		if blow == 0:
			side = signf(at.get_center().x - foe.x)
		assert_eq(signf(at.get_center().x - foe.x), side, "blow %s at the side the first took" % (blow + 1))
		assert_almost_eq(absf(at.get_center().x - foe.x), WorldFx.ASIDE_NEAR, 4.5, "and as near")


## PIX-515: a hound's 14 stood between its tag and the last hound's gold,
## three rows on one spot. With a win over its foe a number comes up beside
## the tag, its rise ending under the win; alone it rises over the tag as it
## did (test_a_number_is_clear_of_the_tag_from_its_first_frame).
func test_a_number_steps_aside_of_a_win_over_its_foe() -> void:
	var fx := WorldFx.new()
	add_child_autofree(fx)
	var foe := Vector2(100, 200)
	var tag := Rect2(foe.x - 9.0, foe.y - 27.0, 18.0, 9.0)
	var gold := Gains.none()
	gold["gold"] = 8
	gold["xp"] = 18
	fx.show_gains(gold, foe + WorldFx.OVER_FOE)
	fx.keep_clear([tag] as Array[Rect2])
	fx.float_number(14, foe + Vector2(0, -18), Color.WHITE, false, autofree(Node.new()))
	assert_eq(fx.shown().size(), 2)
	var win: Rect2 = fx.shown()[0]
	var number: Rect2 = fx.shown()[1]
	assert_true(number.position.x >= tag.end.x or number.end.x <= tag.position.x, "%s beside the tag %s" % [number, tag])
	assert_gt(number.position.y - WorldFx.NUMBER_RISE, win.end.y, "its rise ends under the win %s" % win)
	# The next blow, the first number still up: at the other side.
	fx.float_number(9, foe + Vector2(0, -18), Color.WHITE, false, autofree(Node.new()))
	var next: Rect2 = fx.shown()[2]
	assert_false(next.grow(WorldFx.SLOT_MARGIN).intersects(number), "%s off the first %s" % [next, number])
	assert_false(next.grow(WorldFx.SLOT_MARGIN).intersects(win), "and off the win")


## PIX-515: at a level-up the killing blow's grey number touched LEVEL UP's
## underside. A big word keeps its air, from a word born before it and from
## one born after.
func test_a_big_word_keeps_its_air() -> void:
	var fx := WorldFx.new()
	add_child_autofree(fx)
	fx.float_number(16, Vector2(100, 100), Color.WHITE)
	fx.float_text("LEVEL UP", Vector2(100, 96), Color.GOLD, true)
	fx.float_text("dodged", Vector2(100, 90), Color.WHITE)
	var number: Rect2 = fx.shown()[0]
	var big: Rect2 = fx.shown()[1]
	var after: Rect2 = fx.shown()[2]
	assert_gte(number.position.y - big.end.y, WorldFx.BIG_MARGIN, "over the number %s: %s" % [number, big])
	assert_gte(big.position.y - after.end.y, WorldFx.BIG_MARGIN, "under the next word %s" % after)
	# And a word just beside another steps up: a space apart, or over it
	# (a foe's 11 beside the hero's red 4 read "114").
	fx.float_text("4", Vector2(number.end.x + 3.0, 100), Color.RED)
	var beside: Rect2 = fx.shown()[3]
	assert_true(beside.position.x - number.end.x >= WorldFx.SIDE_AIR or beside.end.y < number.position.y, "%s no digit of %s" % [beside, number])


## PIX-693: LEVEL UP stood on a boss's win of three rows, one more than a
## word steps up. The rows as they stood in boss-fall-words.
func test_level_up_clears_a_win_of_three_rows() -> void:
	var fx := WorldFx.new()
	add_child_autofree(fx)
	fx.float_text("LEVEL UP", Vector2(376, 137), Color.GOLD, true)
	var unlifted: Rect2 = fx.shown()[0]
	var win := Rect2(360, unlifted.end.y - 38.0, 96, 40)
	fx.keep_clear([win])
	assert_false(fx.shown()[0].intersects(win), "%s off the win %s" % [fx.shown()[0], win])


## PIX-680 review: bursting in, a big word was measured half its width west
## of where it is drawn (its pivot moves its origin while it grows), and
## kept the lift off the hero that gave it: Jory's cry stood on Odette. It
## is measured where it settles, all through the burst.
func test_a_bursting_word_is_measured_where_it_settles() -> void:
	var fx := WorldFx.new()
	add_child_autofree(fx)
	fx.float_text("Market day!", Vector2(100, 96), Color.WHITE, true)
	var word: Label = fx.get_child(0).get_meta("word")
	assert_gt(word.scale.x, CameraRig.LABEL_SCALE, "bursting in")
	var ink := WorldFx.ink_of("Market day!")
	assert_almost_eq(fx.shown()[0].position, Vector2(Ink.centred(ink, 100.0), 96.0) + ink.position, Vector2.ONE * 0.01)


## PIX-515: at a level-up the two bursts on the hero hid them whole. Given
## the hero, a burst is drawn behind them and goes where they go.
func test_a_levels_burst_is_drawn_behind_the_hero() -> void:
	var fx := WorldFx.new()
	add_child_autofree(fx)
	fx.world = autofree(preload("res://test/bare_world.gd").new())
	var hero: Node2D = add_child_autofree(Node2D.new())
	hero.position = Vector2(40, 40)
	fx.skill_flash(Vector2(40, 32), Color.GOLD, true, hero)
	var bursts := hero.get_children().filter(func(node: Node) -> bool: return node is Sprite2D)
	assert_eq(bursts.size(), 1, "the hero's own")
	assert_true((bursts[0] as Sprite2D).show_behind_parent, "behind them")
	assert_eq((bursts[0] as Sprite2D).z_index, 0, "not over the actors")
	assert_eq((bursts[0] as Sprite2D).global_position, Vector2(40, 32))


## PIX-515: a hound's "!" stood over its level tag, two cells from it, on
## the shoulder of a hero above. It stands right over its head, the tag
## waiting until it has gone, and makes way for a hero under it as the tag
## does.
func test_a_foes_mark_has_its_tags_place_and_makes_way_for_the_hero() -> void:
	var foe: Node = await _foe(Vector2(200, 200))
	foe.drawing.alert(0.5)
	var mark: Sprite2D = foe.drawing.mark
	assert_eq(mark.position.y + mark.texture.get_height(), floorf(foe.drawing.bar_at - EnemyDrawing.MARK_CLEAR), "right over its head")
	foe.drawing.tick()
	assert_false(foe.level_tag.visible, "the tag waits for it")
	# A blow's number comes up beside it or under it, not on it.
	var fx := WorldFx.new()
	add_child_autofree(fx)
	var burst: Rect2 = foe.drawing.mark_rect()
	assert_eq(burst.size, mark.texture.get_size(), "the mark's place, while it shows")
	fx.keep_clear([] as Array[Rect2], [] as Array[Rect2], [Rect2(0, 0, 12, 22), burst] as Array[Rect2])
	fx.float_number(13, foe.global_position + Vector2(0, -18), Color.WHITE, false, foe)
	var number: Rect2 = fx.shown()[0]
	assert_false(number.grow_individual(0.0, WorldFx.NUMBER_RISE, 0.0, 0.0).intersects(burst), "%s and its rise off the mark %s" % [number, burst])
	foe.drawing.make_way(foe.global_position + Vector2(0, -TILE), 0.2)
	assert_eq(mark.self_modulate.a, 0.0, "gone under the hero")
	foe.drawing.make_way(foe.global_position + Vector2(0, TILE), 0.2)
	assert_eq(mark.self_modulate.a, 1.0, "back with the hero below")
	mark.modulate.a = 0.0
	assert_false(foe.drawing._marked(), "faded: the tag's turn")


## A kill's win: its gold and XP, and a piece with a long name.
func _win() -> Dictionary:
	var won := Gains.none()
	won["gold"] = 8
	won["xp"] = 1
	won["items"].append({"id": "potion_hp", "count": 1, "rarity": "fine", "name": "Abyssal Hunting Bow of the Wall"})
	return won


## PIX-669: the Bone Abbot's « blocked », a guarded blow after a guarded
## blow, rose clear of its tag and name and of the last one onto a kill's
## « +8 gold · +1 XP », the boss bar over both: with no clear height within
## its rise a word stays under the tags over where it came up, as a number
## does, off the win.
func test_a_word_with_no_room_stays_under_the_tags_off_a_win() -> void:
	var fx := WorldFx.new()
	add_child_autofree(fx)
	var foe := Vector2(100, 200)
	var words := Rect2(70, foe.y - 40.0, 60, 14)
	fx.keep_clear([words] as Array[Rect2])
	fx.show_gains(_win(), foe + WorldFx.OVER_FOE)
	var win: Rect2 = fx.shown()[0]
	# The boss bar just over the win: nothing rises past it.
	var bar := Rect2(0, win.position.y - 30.0, 400, 29)
	fx.keep_clear([words] as Array[Rect2], [bar] as Array[Rect2])
	win = fx.shown()[0]
	for blow in 3:
		fx.float_text("blocked", foe + Vector2(0, -26), Color.WHITE)
	for word: Rect2 in fx.shown().slice(1):
		assert_false(word.intersects(win), "%s off the win %s" % [word, win])
		assert_false(word.intersects(words), "and off the tags %s" % words)


## A camera that shows `view` alone.
class ViewCamera extends CameraRig:
	var view := Rect2()

	func view_rect(_margin := 0.0) -> Rect2:
		return view


## PIX-669: a summoned knight's kill at the view's left edge, its bow's long
## name centred over where it fell, began off the screen, its icon gone. A
## win keeps inside the view across.
func test_a_win_keeps_inside_the_view() -> void:
	var world := StubWorld.new()
	add_child_autofree(world)
	world.camera_rig.free()
	var rig := ViewCamera.new()
	rig.camera = autofree(Camera2D.new())
	rig.view = Rect2(40, 0, 400, 300)
	world.camera_rig = rig
	world.fx.world = world
	world.fx.show_gains(_win(), Vector2(50, 200))
	world.fx.keep_clear([] as Array[Rect2])
	var left: Rect2 = world.fx.shown()[0]
	assert_gte(left.position.x, rig.view.position.x, "%s inside the view's left edge" % left)
	world.fx.show_gains(_win(), Vector2(430, 120))
	world.fx.keep_clear([] as Array[Rect2])
	var right: Rect2 = world.fx.shown()[1]
	assert_lte(right.end.x, rig.view.end.x, "%s inside its right edge" % right)


## A medal hugs the head it's over while no bar stands between them, and a
## slime's is over the slime, not over its hop: it read as the orc's beside it.
func test_a_medal_stands_close_over_its_own_foe() -> void:
	for kind: String in ["slime", "orc", "goblin"]:
		var foe: Enemy = await _foe(Vector2(200, 200), Bestiary.spawn(kind, false))
		await wait_process_frames(2)
		var standing := EnemyDrawing.crown_of(foe.sprite.sprite_frames, foe.rest_at, 1.0, ["idle"])
		var foot := func() -> float: return foe.level_tag.position.y + foe.level_tag.size.y * CameraRig.LABEL_SCALE
		assert_almost_eq(foot.call(), standing - EnemyDrawing.TAG_CLEAR, 1.0, "%s: just over its head" % kind)
		foe.drawing.show_health(true)
		assert_lt(foot.call(), foe.drawing.health_bar.position.y, "%s: over its bar once hurt" % kind)
		foe.drawing.hide_health()
		assert_almost_eq(foot.call(), standing - EnemyDrawing.TAG_CLEAR, 1.0, "%s: and down again" % kind)


func test_a_great_name_reads_beside_the_clock_not_under_it() -> void:
	var fighter := Bestiary.spawn("goblin", true, 5)
	fighter.merge({"name": "Duchess", "legend": "duchess"})
	var legend: Enemy = await _foe(Vector2(200, 200), fighter)
	var words := legend.level_tag.get_global_rect().merge(legend.drawing.name_plate.get_global_rect())
	var clock := Rect2(words.end.x - 6.0, words.position.y - 4.0, 40.0, 30.0)
	legend.drawing.make_way(legend.global_position + Vector2(0, TILE * 3), 0.2, Rect2(), clock)
	assert_false(legend.drawing.name_plate.get_global_rect().intersects(clock))
	legend.drawing.make_way(legend.global_position + Vector2(0, TILE * 3), 0.2)
	assert_eq(legend.drawing.aside, Vector2.ZERO, "back over its head once clear")
