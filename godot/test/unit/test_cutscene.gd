extends GutTest
## Cutscenes (PIX-31): scenes are data (assets/data/story.json) that the
## Cutscene screen plays; Esc always skips to what comes next, once.


## The world as a screen finds it (Screen._put_hud_aside): its HUD.
## The scene a cutscene finds the HUD on: Screen reads it off a `World`.
class FakeWorld extends "res://test/bare_world.gd":
	pass


func _press(action: StringName) -> InputEventAction:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	return event


func test_every_step_is_a_kind_the_player_knows_with_what_it_needs() -> void:
	var needs := {
		"stage": ["stage"], "fade": ["to"], "caption": ["text"], "tint": ["color"],
		"actor": ["sheet", "family"], "card": ["text"], "credits": ["lines"],
		"camera": ["to", "seconds"], "clock": ["to", "seconds"], "sound": ["event"], "theme": ["name"],
		"prop": ["piece", "cell"], "strip": ["strip", "cell"],
	}
	for scene_id: String in Cutscene.scenes():
		var steps: Array = Cutscene.scenes()[scene_id]
		assert_gt(steps.size(), 0, "%s has steps" % scene_id)
		# The actors a scene has named so far, and whether its stage is the world.
		var cast := {}
		var on_world := false
		for step: Dictionary in steps:
			assert_true(String(step["kind"]) in Cutscene.KINDS, "%s: %s is a step" % [scene_id, step["kind"]])
			if step["kind"] == "stage":
				assert_true(String(step["stage"]) in Cutscene.STAGES, "%s is a stage" % step["stage"])
				on_world = step["stage"] == "world"
				assert_eq(step.has("picture"), step["stage"] == "picture", "%s: a painting has its name" % scene_id)
				assert_true(StoryPicture.doc().has(step.get("picture", "1")), "%s: %s is painted" % [scene_id, step.get("picture")])
				cast.clear()
			# A step naming an actor on stage moves it on or changes what it does
			# (PIX-253 step 9: Fafnyr takes off).
			if step["kind"] == "actor" and cast.has(String(step.get("name", ""))):
				assert_true(step.has("to") or step.has("to_cell") or step.has("anim") or step.has("dir"), "%s: %s does something" % [scene_id, step["name"]])
				continue
			# A villager (PIX-405: Maren) comes dressed as they are in the world, and so does the hero.
			var dressed := step.has("villager") or step.has("worn") or step.has("hero")
			if step.get("gone", false):
				continue
			if step["kind"] == "prop" and step.has("to"):
				assert_true(step.has("from") and step.has("seconds") and step.has("name"), "%s: a prop is drawn along" % scene_id)
				continue
			if step["kind"] == "prop":
				assert_true(WorldArt.has(step.get("family", "things"), step["piece"]), "%s: %s is drawn" % [scene_id, step["piece"]])
			if step["kind"] == "strip":
				assert_false(ItemIcons.spell(step["strip"]).is_empty(), "%s: %s is drawn" % [scene_id, step["strip"]])
			if step.has("villager"):
				assert_true(Figures.drawn(step["villager"]), "%s: %s is a villager" % [scene_id, step["villager"]])
			for field: String in [] if dressed else needs.get(step["kind"], []):
				assert_true(step.has(field), "%s: a %s step needs %s" % [scene_id, step["kind"], field])
			if step["kind"] == "actor":
				var look := Cutscene.look_of(step)
				var sheet: String = look["sheet"]
				assert_not_null(FigureArt.texture(look), "%s is drawn" % sheet)
				for item: String in Cutscene._story()["five"].get(step.get("worn", ""), {}).values():
					assert_false(Catalog.item(item).is_empty(), "%s is a thing one wears" % item)
				assert_true(step.has("at") or step.has("cell") or step.has("path") or (step.has("from") and step.has("to")), "an actor stands, crosses or walks a path")
				# On the world's stage an actor stands on a cell of it, or walks its cells.
				assert_eq(step.has("cell") or step.has("path"), on_world, "%s: %s stands where its stage is" % [scene_id, sheet])
				if step.has("name"):
					cast[String(step["name"])] = true


func test_the_opening_ends_on_black_before_hero_creation() -> void:
	var opening: Array = Cutscene.scenes()["opening"]
	assert_eq(opening[0]["kind"], "stage", "it sets its stage first")
	var last: Dictionary = opening[-1]
	assert_eq([last["kind"], last.get("to")], ["fade", "black"])


## Side on, Fafnyr hung over his shadow, which his front frame measures, and
## seemed to hover (#715's review).
func test_fafnyr_on_the_ground_stands_on_his_shadow() -> void:
	var world: World = autofree(FakeWorld.new())
	world.actors = autofree(Node2D.new())
	var scene: Cutscene = autofree(Cutscene.new())
	scene.world = world
	for scene_id: String in ["bells_collar", "roofs"]:
		var step: Dictionary = Cutscene.scenes()[scene_id].filter(func(one: Dictionary) -> bool: return one.get("name", "") == "fafnyr" and not one.get("fly", false))[0]
		scene._stand(step, step)
		var sprite: AnimatedSprite2D = (scene.cast["fafnyr"] as Node).find_children("*", "AnimatedSprite2D", true, false)[0]
		var shadow: Sprite2D = (scene.cast["fafnyr"] as Node).find_children("*", "Sprite2D", true, false)[0]
		var below := func(anim: String) -> float:
			var frame := sprite.sprite_frames.get_frame_texture(anim, 0)
			var feet := sprite.position.y + (Ink.used(frame).end.y - frame.get_height() / 2.0) * sprite.scale.y
			return shadow.position.y + shadow.texture.get_height() * shadow.scale.y / 2.0 - feet
		var stands: float = below.call("idle_left")
		assert_true(stands > 0.0 and stands <= sprite.scale.y, "%s: a pixel of shadow under his feet (%s)" % [scene_id, stands])
		assert_true(below.call(sprite.animation) <= sprite.scale.y, "%s: nor over it on his way there" % scene_id)


## By the clock their legs went at twice the road's pace, and the ending opens
## on Morvax walking home.
func test_folk_in_a_scene_step_by_the_ground_they_cover() -> void:
	var world: World = autofree(FakeWorld.new())
	world.actors = autofree(Node2D.new())
	var scene: Cutscene = autofree(Cutscene.new())
	scene.world = world
	var step := {"kind": "actor", "villager": "morvax", "name": "him", "seconds": 8.0, "path": [[0, 0], [10, 0]]}
	var spec := Cutscene.look_of(step)
	scene._stand(step, spec)
	var sprite: AnimatedSprite2D = (scene.cast["him"] as Node).find_children("*", "AnimatedSprite2D", true, false)[0]
	var go: Callable = scene._tracks[-1]["run"]
	go.call(0.26)
	var steps := int(0.26 * 10 * MapView.TILE / float(Figures.walk_of(spec)["stride"]))
	assert_eq([String(sprite.animation), sprite.frame, sprite.is_playing()], ["walk_right", steps % 6, false])
	go.call(1.0)
	assert_eq([String(sprite.animation), sprite.is_playing()], ["idle_right", true], "there, they stand and breathe")


## He wears it until Maren and Morvax open it, and never again.
func test_the_collar_is_off_fafnyr_once_it_is_opened() -> void:
	var worn := {}
	for scene_id: String in Cutscene.scenes():
		for step: Variant in Cutscene.scenes()[scene_id]:
			if step is Dictionary and String(step.get("sheet", "")).begins_with("bosses/fafnyr"):
				worn.get_or_add(scene_id, []).append(not String(step["sheet"]).ends_with("_free"))
	assert_does_not_have(worn["dream_corners"], false, "he dreams with it on")
	var opened: int = worn["bells_collar"].find(false)
	assert_gt(opened, 0, "on until they open it")
	assert_does_not_have(worn["bells_collar"].slice(opened), true, "off as he speaks and flies home")
	for scene_id: String in ["vault_door", "lantern_night", "roofs", "first_lamp"]:
		assert_does_not_have(worn[scene_id], true, scene_id)


## Told a new gesture, one in a place keeps who they are and where their walk
## ended, and nothing of the gesture before.
func test_a_new_gesture_leaves_the_rest_of_an_actor_as_it_was() -> void:
	var lay := {"kind": "actor", "name": "a", "sheet": "x_free", "path": [[1, 2], [3, 4]], "anim": "death", "last": true, "speed": 0.5}
	var up := Cutscene.stood_anew(lay, {"kind": "actor", "name": "a", "anim": "idle", "dir": "left"})
	assert_eq(up, {"kind": "actor", "name": "a", "sheet": "x_free", "cell": [3, 4], "anim": "idle", "dir": "left"})
	assert_eq(Cutscene.stood_anew(lay, {"name": "a", "cell": [9, 9]})["cell"], [9, 9], "unless told where to stand")


## The small hours of a scene were those of the night before its dry day, and
## it rained on Morvax's lantern while the square below was dry.
func test_it_is_dry_at_every_hour_a_scene_names() -> void:
	for scene_id: String in Cutscene.scenes():
		for step: Dictionary in Cutscene.scenes()[scene_id]:
			for hour: String in [step.get("hour", ""), step["to"] if step["kind"] == "clock" else ""]:
				if hour != "":
					assert_eq(Weather.rain_at(Cutscene.steps_at(hour)), 0.0, "%s, %s" % [scene_id, hour])


func test_esc_skips_to_what_comes_next_once() -> void:
	var scene := Cutscene.new()
	var calls := [0]
	scene.on_done = func() -> void: calls[0] += 1
	var skip := scene._command(_press(&"ui_cancel"))
	assert_true(skip.is_valid(), "Esc is the cutscene's own")
	skip.call()
	skip.call()
	assert_eq(calls[0], 1, "what comes next comes once")
	assert_true(scene.finished)
	assert_false(scene._closes_on(_press(&"ui_cancel")), "Esc never just closes it")
	assert_true(scene._is_scene(), "and a right click, Esc on a page, skips nothing")


func test_e_moves_on_without_ending() -> void:
	var scene: Cutscene = autofree(Cutscene.new())
	var next := scene._command(_press(&"interact"))
	next.call()
	assert_true(scene.advance)
	assert_false(scene.finished)


func test_a_seen_moment_is_kept_in_the_save_and_only_once() -> void:
	var state := ProgressionState.new()
	var bare := {}
	state.write_into(bare)
	assert_false(bare.has("storySeen"), "none written while there is none")
	state.story_seen.append("fafnyr")
	var written := {}
	state.write_into(written)
	assert_eq(written["storySeen"], ["fafnyr"])
	written["quests"] = {}
	var back := ProgressionState.from_dict(written)
	assert_eq(back.story_seen, ["fafnyr"] as Array[String])



## PIX-368: Lantern Night's pass opened with the Saltmere waystation's sign
## near the top of the screen, and the letterbox's top bar cut it in half.
## Every cutscene puts the HUD aside while it plays, and it's back after.
func test_nothing_of_the_hud_stands_under_a_cutscene_bar() -> void:
	var tree := get_tree()
	var kept := tree.current_scene
	var world := FakeWorld.new()
	world.hud = Hud.new()
	world.hud.root = CanvasLayer.new()
	world.add_child(world.hud.root)
	tree.root.add_child(world)
	tree.current_scene = world
	# The sign's plate where the shot had it, over the hut at the top.
	var plate := PanelContainer.new()
	plate.position = Vector2(498, 52)
	plate.size = Vector2(284, 66)
	world.hud.root.add_child(plate)
	var scene := Cutscene.new()
	tree.root.add_child(scene)
	var bar := Rect2(0, 0, Cutscene.VIEW.x, Cutscene.BAR)
	var under := world.hud.root.visible and plate.get_global_rect().intersects(bar)
	scene.finish()
	await tree.process_frame
	await tree.process_frame
	var back := world.hud.root.visible
	tree.current_scene = kept
	world.hud.free()
	world.free()
	tree.paused = false
	assert_false(under, "the sign's plate under the top bar")
	assert_true(back, "the HUD back once the scene ends")


## A click on the opening went through to the title's planks under it (crash
## hunt, 2026-11-16): the scene takes it and moves on.
func test_a_click_moves_the_scene_on_and_reaches_nothing_under_it() -> void:
	var scene := Cutscene.new()
	get_tree().root.add_child(scene)
	var catchers := scene.get_children().filter(func(node: Node) -> bool:
		return node is Control and (node as Control).mouse_filter == Control.MOUSE_FILTER_STOP and (node as Control).size == Cutscene.VIEW)
	assert_eq(catchers.size(), 1, "one control over the whole view takes the mouse")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	scene.advance = false
	(catchers[0] as Control).gui_input.emit(click)
	assert_true(scene.advance, "and a click moves the scene on")
	scene.finish()
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().paused = false


## PIX-576: a line passed with E played the sounds on the way to the next
## one all at once (two bells stacked at the name). They are dropped, in
## every scene; a scene left to play sounds each.
func test_a_line_passed_drops_the_sounds_on_the_way() -> void:
	var scene: Cutscene = autofree(Cutscene.new())
	var sounds := 0
	for scene_id: String in Cutscene.scenes():
		for step: Dictionary in Cutscene.scenes()[scene_id]:
			if step["kind"] != "sound":
				continue
			sounds += 1
			Sound._played_at.clear()
			scene._passing = true
			await scene._run(step)
			assert_true(Sound._played_at.is_empty(), "%s: %s isn't heard in passing" % [scene_id, step["event"]])
			scene._passing = false
			await scene._run(step)
			assert_false(Sound._played_at.is_empty(), "%s: %s is heard when the scene plays" % [scene_id, step["event"]])
	assert_gt(sounds, 0, "the opening rings its bell")
