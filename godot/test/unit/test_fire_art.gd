extends GutTest
## The fires of a burning house (PIX-327): few, big, and each on what burns.
## The Night of Ash's flames were a status icon in a grid on the ash, each in a
## round glow, a field of lightbulbs; then some thirty small ones a house, on
## the cells of a log fence nobody saw any more. Now a burnt house's picture
## says where it burns. The flames move in whole pixels, a loop without a seam;
## the light flickers as a blaze does, still with Reduce motion; and the
## village burns so on the night.


var _saved := {}


func before_each() -> void:
	_saved = {
		"prologue": GameState.progression.prologue,
		"doused": GameState.progression.prologue_doused.duplicate(),
		"tier": GameState.settlement.town_tier,
		"projects": GameState.settlement.projects.duplicate(),
		"steps": GameState.world.steps,
		"still": GameState.settings.reduce_motion,
	}


func after_each() -> void:
	GameState.progression.prologue = _saved["prologue"]
	GameState.progression.prologue_doused.assign(_saved["doused"])
	GameState.settlement.town_tier = _saved["tier"]
	GameState.settlement.projects.assign(_saved["projects"])
	GameState.world.steps = _saved["steps"]
	GameState.settings.reduce_motion = _saved["still"]


static func _sheet(kind: String) -> Image:
	var image := (load(FireArt.SHEET % kind) as Texture2D).get_image()
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	return image


static func _frame(sheet: Image, kind: String, variant: int, frame: int) -> Image:
	var size: Vector2i = FireArt.KINDS[kind]
	return sheet.get_region(Rect2i(Vector2i(frame * size.x, variant * size.y), size))


static func _lit(frame: Image, row: int) -> int:
	var lit := 0
	for x in frame.get_width():
		if frame.get_pixel(x, row).a > 0.5:
			lit += 1
	return lit


static func _changed(a: Image, b: Image) -> int:
	var changed := 0
	for y in a.get_height():
		for x in a.get_width():
			if a.get_pixel(x, y) != b.get_pixel(x, y):
				changed += 1
	return changed


func test_each_sheet_holds_its_kinds_frames_and_variants() -> void:
	for kind: String in FireArt.KINDS:
		var size: Vector2i = FireArt.KINDS[kind]
		assert_eq(_sheet(kind).get_size(), Vector2i(size.x * FireArt.FRAMES, size.y * FireArt.VARIANTS), "%s: tools/fire.py's layout" % kind)


## Whole pixels, a foot on the picture's last row but one (whoever stands a
## flame counts on it), narrower at its tips than at its foot, always moving.
func test_every_frame_stands_on_its_foot_tapers_and_moves() -> void:
	for kind: String in FireArt.KINDS:
		var sheet := _sheet(kind)
		var size: Vector2i = FireArt.KINDS[kind]
		for variant in FireArt.VARIANTS:
			for f in FireArt.FRAMES:
				var frame := _frame(sheet, kind, variant, f)
				var foot := _lit(frame, size.y - 2) + _lit(frame, size.y - 3) + _lit(frame, size.y - 4)
				assert_gt(foot, 0, "%s %d/%d stands on its foot" % [kind, variant, f])
				assert_eq(_lit(frame, 0) + _lit(frame, size.y - 1), 0, "%s %d/%d whole in its picture" % [kind, variant, f])
				assert_lt(_lit(frame, 2), _lit(frame, size.y * 2 / 3), "%s %d/%d tapers to its tips" % [kind, variant, f])
				var next := _frame(sheet, kind, variant, (f + 1) % FireArt.FRAMES)
				assert_gt(_changed(frame, next), 0, "%s %d/%d moves into the next" % [kind, variant, f])
		var bytes := sheet.get_data()
		var torn := range(3, bytes.size(), 4).filter(func(i: int) -> bool: return bytes[i] not in [0, 255])
		assert_eq(torn.size(), 0, "%s: a pixel is there or it isn't" % kind)


## The last frame steps into the first about as any frame steps into the
## next (the noise wraps and the sway turns once a loop): no seam.
func test_the_loop_has_no_seam() -> void:
	for kind: String in FireArt.KINDS:
		var sheet := _sheet(kind)
		for variant in FireArt.VARIANTS:
			var most := 0
			for f in FireArt.FRAMES - 1:
				most = maxi(most, _changed(_frame(sheet, kind, variant, f), _frame(sheet, kind, variant, f + 1)))
			var seam := _changed(_frame(sheet, kind, variant, FireArt.FRAMES - 1), _frame(sheet, kind, variant, 0))
			assert_lte(float(seam), most * 1.25, "%s %d loops round" % [kind, variant])


static func _frames() -> Array[Dictionary]:
	return HouseArt.frames(MapData.load_tiered("town", [], 1).grid, 0)


## A burnt house burns where its picture says and across its doorway (PIX-515:
## the fire bars it, and is seen to): a few fires, one of them great, none on
## bare floor.
func test_a_burnt_house_burns_where_its_picture_says() -> void:
	var frames := _frames()
	assert_eq(frames.size(), Town.ruins([]).size(), "each has its picture")
	for frame in frames:
		var facts := HouseArt.about(frame["piece"])
		var flames := FireArt.ruin(frame)
		assert_eq(flames.size(), facts["fire"].size() + 1, "%s: what burns, and the doorway" % frame["piece"])
		assert_lt(flames.size(), 10, "few")
		assert_gte(FireArt.KINDS[FireArt.heart(flames)["kind"]].y, 54, "and one of them great")
		var picture := Rect2(HouseArt.point(frame["piece"], HouseArt.foot_of(frame["rect"]), [0, 0]), WorldArt.size(HouseArt.family_of(frame["piece"]), frame["piece"]))
		for flame in flames:
			assert_has(FireArt.KINDS, flame["kind"])
			assert_true(picture.has_point(flame["at"]), "%s's %s stands in it" % [frame["piece"], flame["kind"]])
			assert_eq(flame["at"], (flame["at"] as Vector2).floor(), "on the pixel grid")
			assert_gte(float(flame["sort"]), (flame["at"] as Vector2).y, "never behind what it burns")
		var door := HouseArt.door_of(frame)
		assert_true(flames.any(func(flame: Dictionary) -> bool: return flame["kind"] == FireArt.DOOR and door.grow(2).has_point(flame["at"])), "its doorway burns")


## Where nobody walks in, the house is one picture (HouseArt.lay): a fire on its
## floor sorted by its own foot was drawn under it, and four homes smoked with
## nothing burning.
func test_a_fire_stands_before_a_house_drawn_in_one() -> void:
	var shut := _frames().filter(func(frame: Dictionary) -> bool: return frame["door"].x < 0)
	assert_gt(shut.size(), 0)
	for frame: Dictionary in shut:
		for flame in FireArt.ruin(frame):
			assert_gt(float(flame["sort"]), HouseArt.foot_of(frame["rect"]).y)


func test_a_roof_burns_along_its_ridge_and_out_of_its_windows() -> void:
	var rect := Rect2i(10, 4, 9, 6)
	var foot := HouseArt.foot_of(rect)
	var glass: Array[Vector2] = [foot + Vector2(-40, -20), foot + Vector2(40, -20)]
	var flames := FireArt.roof("alchemist", rect, glass)
	var ridge: Array = HouseArt.about("alchemist")["roofs"][0]
	var along := flames.filter(func(flame: Dictionary) -> bool: return absf(foot.y - flame["at"].y - float(ridge[5])) < 8.0)
	assert_gte(along.size(), 1, "the ridge burns")
	var great := FireArt.heart(flames)
	assert_eq(great["kind"], "roof", "and hardest up through a hole in it")
	assert_between(foot.y - (great["at"] as Vector2).y, float(ridge[2]), float(ridge[5]), "which lies in the slope, none of it over the ridge")
	for sill in glass:
		assert_true(flames.any(func(flame: Dictionary) -> bool: return flame["at"] == sill), "fire out of the window at %s" % sill)
	for flame in flames:
		assert_gt(float(flame["sort"]), foot.y, "drawn in front of the house")


func test_the_same_fire_every_time() -> void:
	assert_eq(FireArt.ruin(_frames()[1]), FireArt.ruin(_frames()[1]))


func test_a_blaze_flickers_harder_than_a_lamp() -> void:
	var swing := {false: [10.0, -10.0], true: [10.0, -10.0]}
	for step in 600:
		var t := step / 60.0
		for blaze: bool in [false, true]:
			var at := Lights.flicker(t, 1.3, blaze)
			swing[blaze] = [minf(swing[blaze][0], at), maxf(swing[blaze][1], at)]
	assert_gt(swing[true][1] - swing[true][0], (swing[false][1] - swing[false][0]) * 1.5, "a burning house flickers harder than a lamp")
	assert_gt(swing[true][0], 0.7, "and never near out")
	assert_lt(swing[true][1], 1.3, "nor near double")


func test_reduce_motion_calms_the_flames() -> void:
	for flame in FireArt.ruin(_frames()[0]):
		assert_lte(FireArt.pace(flame, true) * FireArt.FPS, FireArt.STILL_FPS * 1.2, "a calm flame")
		assert_gte(FireArt.pace(flame, false) * FireArt.FPS, FireArt.FPS * 0.8, "a lively one")


## The town drawn on the Night of Ash, as a door draws it.
func _night_of_ash(still: bool) -> Node2D:
	GameState.progression.prologue = Prologue.FIRES
	GameState.progression.prologue_doused.clear()
	GameState.settlement.town_tier = 0
	GameState.settlement.projects.clear()
	GameState.world.steps = Prologue.night_steps()
	GameState.settings.reduce_motion = still
	var map := MapData.load_tiered("town", [], 1)
	var root := Node2D.new()
	add_child_autofree(root)
	var actors := Node2D.new()
	root.add_child(actors)
	var view := MapView.new(map, actors)
	view.plan(map.spawn)
	view.build(root)
	root.set_meta("view", view)
	return root


static func _parts(root: Node) -> Dictionary:
	var out := {"flames": [], "smoke": [], "sparks": [], "coals": []}
	for node in root.find_children("*", "", true, false):
		if node.has_meta("fire"):
			out[node.get_meta("fire")].append(node)
	return out


func test_the_night_of_ash_burns_with_our_flames() -> void:
	var root := _night_of_ash(false)
	var ruins := Town.ruins([])
	var parts := _parts(root)
	assert_eq((root.get_meta("view") as MapView).fires.size(), ruins.size(), "every ruin burns")
	assert_gte(parts["flames"].size(), ruins.size() * 3, "fires in every house")
	assert_lt(parts["flames"].size(), ruins.size() * 9, "few and big")
	for part: String in ["smoke", "sparks", "coals"]:
		assert_eq(parts[part].size(), ruins.size(), "a house's %s" % part)
	for flame: AnimatedSprite2D in parts["flames"]:
		var frame := flame.sprite_frames.get_frame_texture("default", 0) as AtlasTexture
		assert_true(frame.atlas.resource_path.begins_with("res://assets/fire/"), "our own flames, not the paid pack's icon")
		assert_true(flame.get_parent().y_sort_enabled, "sorted with the actors")
		assert_true(flame.is_playing(), "burning")
	# No round glow on every flame any more: the light is the pools'.
	for node in root.find_children("*", "Sprite2D", true, false):
		if (node as Sprite2D).material != Lights.glow():
			continue
		for ruin: Dictionary in ruins:
			var house := Rect2(Vector2((ruin["rect"] as Rect2i).position * MapView.TILE), Vector2((ruin["rect"] as Rect2i).size * MapView.TILE))
			assert_false(house.has_point((node as Sprite2D).position), "no glow ball on the burning house at %s" % ruin["rect"])


func test_reduce_motion_keeps_the_fire_calm() -> void:
	var parts := _parts(_night_of_ash(true))
	assert_eq(parts["sparks"].size(), 0, "no sparks flying")
	assert_gt(parts["smoke"].size(), 0, "the smoke stands, still")
	for flame: AnimatedSprite2D in parts["flames"]:
		assert_lte(flame.speed_scale * FireArt.FPS, FireArt.STILL_FPS * 1.2, "the flames calm")


func test_a_fire_put_out_goes_and_its_ruin_smoulders() -> void:
	var root := _night_of_ash(false)
	var view: MapView = root.get_meta("view")
	var parts := _parts(root)
	var before: int = parts["flames"].size()
	CampsLayer.douse_ruin(view, 0, 0.01)
	await wait_seconds(0.2)
	var after := _parts(root)
	assert_lt(after["flames"].size(), before, "its flames gone")
	assert_eq(after["smoke"].size(), view.fires.size() - 1, "its smoke column gone")
	assert_true(view.fires[0]["out"], "out")


## The pail hangs from a hand in every frame of a hero who carries water, and
## is flung: no two frames of the throw have it in the same place.
func test_the_pail_is_in_hand_and_flung() -> void:
	var rig := FigureArt.table(FigureArt.RIG)
	for way: String in HeroArt.FACINGS:
		for action: String in ["idle", "walk", "throw"]:
			var seen := {}
			for frame in int(rig[action]["frames"]):
				var pail := HeroArt.pail(action + "_" + way, frame, true)
				assert_false(pail.is_empty(), "%s %s %d" % [action, way, frame])
				seen[pail] = true
			if action == "throw":
				assert_eq(seen.size(), int(rig[action]["frames"]), way)


## The water is heard as it lands, not at the key.
func test_the_pail_is_heard_as_the_water_lands() -> void:
	var world: World = add_child_autofree(preload("res://test/bare_world.gd").new())
	world.view = _night_of_ash(false).get_meta("view")
	world.player = preload("res://test/bare_hero.gd").new()
	world.add_child(world.player)
	world.interaction = Interaction.new()
	world.interaction.world = world
	Sound._played_at.clear()
	world.interaction.fling(world.player_cell + Vector2i.UP)
	assert_true(Sound._played_at.is_empty(), "still in the air")
	await wait_seconds(CampsLayer.POUR_SECONDS + 0.1)
	assert_eq(Sound._played_at.size(), 1, "down")


## Drowned, a fire goes a few flames at a time once the water has crossed, and
## leaves the floor wet: a house walked into, and one that is not.
func test_a_pail_of_water_puts_a_fire_out_in_fits() -> void:
	var view: MapView = _night_of_ash(false).get_meta("view")
	for ruin in [0, 8]:
		var fire: Dictionary = view.fires[ruin]
		var flames: Array = (fire["nodes"] as Array).filter(func(node: Node) -> bool: return node.has_meta("flame"))
		var counts := {}
		CampsLayer.douse_ruin(view, ruin, 0.6, Vector2((fire["rect"] as Rect2i).get_center() * CampsLayer.TILE))
		for i in 14:
			counts[flames.filter(func(node: Variant) -> bool: return is_instance_valid(node) and node.visible).size()] = true
			await wait_seconds(0.1)
		assert_has(counts, flames.size(), "the water crosses first")
		assert_has(counts, 0, "then all of them are out")
		assert_gt(counts.size(), 2, "a few at a time")
		var under: Node = view.ground if ruin == 0 else view.actors
		var wet := under.get_children().filter(func(node: Node) -> bool: return node is AnimatedSprite2D and node.sprite_frames == ItemIcons.effect("wet"))
		assert_eq(wet.size(), 1, "the floor wet")
	var ash := view.props.get_node("ash_fall") as CanvasItem
	assert_eq(ash.modulate.a, 1.0, "ash falls while a fire burns")
	for i in view.fires.size():
		CampsLayer.douse(view, i, 0.01)
	await wait_seconds(0.5)
	assert_lt(ash.modulate.a, 1.0, "and thins once the last is out")


## A roof's fire comes up through holes it has burnt; the thatch healed as the
## fire died. They stay, cold, where they were.
func test_a_roof_put_out_keeps_its_holes() -> void:
	var view: MapView = _night_of_ash(false).get_meta("view")
	var burning := CampsLayer.burn(view, view.homes[0]["rect"])
	var flames := (view.fires[burning]["nodes"] as Array).filter(func(node: Node) -> bool: return node.has_meta("flame") and node.get_meta("flame")["kind"] in FireArt.HOLES)
	assert_eq(flames.size(), FireArt.HOLES.size(), "one great, one small")
	var where := flames.map(func(node: Node2D) -> Vector2: return node.position)
	CampsLayer.douse(view, burning, 0.01)
	await wait_seconds(0.3)
	assert_true(flames.all(func(node: Variant) -> bool: return not is_instance_valid(node)), "the fire is out")
	var holes := view.actors.get_children().filter(func(node: Node) -> bool: return node is Sprite2D and (node as Sprite2D).texture != null and (node as Sprite2D).texture.resource_path.contains("/scorch_"))
	assert_eq(holes.map(func(node: Node2D) -> Vector2: return node.position), where)


## The lawns burn by the walls and further downwind than up, right to the
## roads' edges (the ground's shader, that draws them, knows those), and are
## green again the day the houses stand.
func test_the_lawns_are_burnt_until_the_houses_stand_again() -> void:
	assert_gt(ScorchedLawns.burnt(Town.ruins([])).size(), 80)
	assert_true(ScorchedLawns.burnt([] as Array[Dictionary]).is_empty())
	var one: Array[Dictionary] = [{"rect": Rect2i(0, 0, 6, 5)}]
	var round_it := ScorchedLawns.burnt(one)
	var east := round_it.keys().filter(func(cell: Vector2i) -> bool: return cell.x > 5).size()
	var west := round_it.keys().filter(func(cell: Vector2i) -> bool: return cell.x < 0).size()
	assert_gt(east, west * 2)
	assert_gt(round_it[Vector2i(6, 2)], round_it.get(Vector2i(10, 2), 0.0), "hardest by the wall")


## PIX-571: a spent puff thinned to a chequer, every other pixel, and stood
## over each chimney as a grey chequered square the size of a cell. The smoke
## frays by a grain of its own, toward its rim and as it thins, and no chequer
## is left in it.
func test_smoke_frays_into_air_with_no_chequer() -> void:
	var shader := FileAccess.get_file_as_string("res://shaders/fire_smoke.gdshader")
	assert_false(shader.contains("mod(px.x + px.y, 2.0)"), "no chequer")
	assert_string_contains(shader, "if (grain >= left * (1.0 - 0.8 * smoothstep(0.6, 1.0, far / rim))) {")
	assert_string_contains(shader, "float left = clamp(thick / 0.6, 0.0, 1.0);", "gone by the plume's top")
