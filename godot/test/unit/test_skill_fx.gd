extends GutTest
## Each skill's own strips (PIX-396): every skill in the catalogue plays
## strips the Puny Skills pack has, the weapons and the blows theirs, and a
## bolt lands in the blow's time.


## Every skill a hero can cast: each role's actives, every path's signature.
func _catalogue() -> Array[Dictionary]:
	var skills: Array[Dictionary] = []
	for role: String in Bestiary._data()["skillTrees"]:
		for entry: Dictionary in Skills.tree(role):
			if entry["kind"] == "active":
				skills.append(entry["skill"])
	for path: Dictionary in Bestiary._data()["pathNodes"]:
		if path.has("signature"):
			skills.append(path["signature"])
	return skills


## Every chain's last blow that bursts into something of its own.
func _finishers() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for rhythm: Dictionary in Bestiary._data()["craft"]["rhythms"].values():
		for blow: Dictionary in rhythm.get("chain", {}).get("blows", []):
			if blow.has("lands"):
				out.append(blow)
	return out


## A strip of ours: drawn, moving, its frames whole on the sheet.
func _assert_strip(strip: String, loop: bool, what: String) -> void:
	var said := ItemIcons.spell(strip)
	assert_false(said.is_empty(), "%s: %s is drawn (tools/hand/spells.py)" % [what, strip])
	if said.is_empty():
		return
	var frames := ItemIcons.effect(strip, loop)
	assert_gt(frames.get_frame_count("default"), 1, strip)
	assert_eq(frames.get_animation_loop("default"), loop, strip)
	var last := frames.get_frame_texture("default", frames.get_frame_count("default") - 1) as AtlasTexture
	assert_true(Rect2(Vector2.ZERO, last.atlas.get_size()).encloses(last.region), "%s lies whole on its sheet" % strip)


func test_every_skill_plays_strips_of_ours() -> void:
	var skills := _catalogue()
	assert_gt(skills.size(), 80)
	for skill: Dictionary in skills:
		var look := ItemIcons.skill_look(skill["name"])
		var own: String = look["self"] if skill["kind"] == "heal" else look["hit"]
		assert_ne(own, "", "%s plays something of its own" % skill["name"])
		assert_true(Color.html_is_valid(look["light"]), "%s lights the ground in its strips' colour" % skill["name"])
		if skill["kind"] == "heal":
			_assert_strip(look["self"], false, skill["name"])
			continue
		_assert_strip(look["hit"], false, skill["name"])
		if look["fly"] != "":
			_assert_strip(look["fly"], true, skill["name"])


func test_the_weapons_and_the_blows_have_theirs() -> void:
	for weapon: String in ["bow", "staff"]:
		_assert_strip(ItemIcons.shot(weapon), true, weapon)
	_assert_strip(ItemIcons.lands("staff"), false, "a staff's bolt landing")
	for great: bool in [false, true]:
		_assert_strip(ItemIcons.impact(great), false, "impact, great %s" % great)
	_assert_strip("thud", false, "the finisher's landing")
	for blow: Dictionary in _finishers():
		_assert_strip(blow["lands"], false, "a finisher")


## A skill that reaches from afar is seen crossing the gap (PIX-410): it
## flies something to its foe unless its blow falls from the sky; a melee
## one flies nothing.
func test_a_ranged_skill_is_seen_crossing_the_gap() -> void:
	const SKY := ["thunder", "divine_sword"]
	for skill: Dictionary in _catalogue():
		if skill["kind"] != "damage":
			continue
		var look := ItemIcons.skill_look(skill["name"])
		if skill["reach"] == "ranged":
			assert_true(look["fly"] != "" or look["hit"] in SKY, "%s flies to its foe or falls from the sky" % skill["name"])
		elif skill["reach"] in ["melee", "sweep"]:
			assert_eq(look["fly"], "", "%s is a blow up close" % skill["name"])


## What flies goes round without an end, what lands goes out: none does both.
func test_no_strip_both_flies_and_lands() -> void:
	var flown: Array[String] = []
	var landed: Array[String] = [ItemIcons.impact(), ItemIcons.impact(true), ItemIcons.lands("staff"), "thud"]
	for skill: Dictionary in _catalogue():
		var look := ItemIcons.skill_look(skill["name"])
		if look["fly"] != "":
			flown.append(look["fly"])
		landed.append_array([look["hit"], look["self"]])
	flown.append_array([ItemIcons.shot("bow"), ItemIcons.shot("staff")])
	for strip in flown:
		assert_false(strip in landed, "%s both flies and lands" % strip)


## The bolt reaches its foe in the blow's time - where the foe is by then -
## turned a quarter to fly right, then goes back to the pool.
func test_a_bolt_lands_in_the_blows_time() -> void:
	assert_true(SkillFx.FLIGHT <= Juice.FLASH_SECONDS, "a skill's bolt lands while its foe still flashes from the blow")
	assert_gt(int(PlayerSwing.STRIKE_FRAMES["bow"][0]), 0, "the bow has a frame to fly its arrow in")
	var fx: SkillFx = add_child_autofree(SkillFx.new())
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = SpriteFrames.new()
	sprite.sprite_frames.add_frame("default", PlaceholderTexture2D.new())
	fx.add_child(sprite)
	var foe: Node2D = add_child_autofree(Node2D.new())
	foe.position = Vector2(64, 0)
	fx._flight(sprite, Vector2.ZERO, foe, foe.position, SkillFx.FLIGHT)
	assert_almost_eq(sprite.rotation, PI / 2.0, 0.0001, "bolts are drawn pointing up: a quarter turn flies right")
	assert_eq(sprite.position, SkillFx.ON_BODY, "from the hero")
	# Stepped by hand: a frame's delta in a test run is no measure.
	var flight: Tween = sprite.get_meta("tween")
	flight.pause()
	flight.custom_step(SkillFx.FLIGHT / 2.0)
	assert_true(sprite.visible, "on its way")
	assert_eq(sprite.position, Vector2(32, 0) + SkillFx.ON_BODY, "halfway at half the time, on whole pixels")
	foe.position = Vector2(64, 32)
	flight.custom_step(SkillFx.FLIGHT / 2.0 + 0.001)
	assert_eq(sprite.position, (foe.position + SkillFx.ON_BODY).round(), "on the foe where it stepped to")
	assert_false(sprite.visible, "landed, back in the pool")


## A cut goes the way its blow goes: mirrored to the left, and what flies from
## the point struck turned a quarter for a blow that goes up or down.
func test_a_strip_goes_the_way_the_blow_goes() -> void:
	var fx: SkillFx = add_child_autofree(SkillFx.new())
	var foe: Node2D = add_child_autofree(Node2D.new())
	for one: Array in [
		["slash", Vector2(20, 3), 1.0, 0.0],
		["slash", Vector2(-20, 3), -1.0, 0.0],
		["slash", Vector2(2, 20), 1.0, 0.0],
		["impact", Vector2(-20, 3), -1.0, 0.0],
		["impact", Vector2(-2, 20), 1.0, PI / 2.0],
		["impact", Vector2(2, -20), 1.0, -PI / 2.0],
		["thunder", Vector2(-20, 3), 1.0, 0.0],
	]:
		var sprite := fx.play(one[0], foe, Vector2.ZERO, 1.0, one[1])
		assert_eq(sprite.scale.x, one[2], "%s for a blow that goes %s" % [one[0], one[1]])
		assert_almost_eq(sprite.rotation, one[3], 0.0001, "%s for a blow that goes %s" % [one[0], one[1]])
		sprite.hide()


## Under a skill's own strips the ground is still lit where it lands
## (PIX-221): only the soft burst gives way to them.
func test_the_ground_is_lit_under_the_strips() -> void:
	var fx: WorldFx = add_child_autofree(WorldFx.new())
	fx.world = autofree(preload("res://test/bare_world.gd").new())
	for glow: bool in [false, true]:
		var before := fx.get_child_count()
		fx.skill_flash(Vector2.ZERO, Color.ORANGE, glow)
		var added := fx.get_children().slice(before)
		assert_eq(added.filter(func(node: Node) -> bool: return node is PointLight2D).size(), 1, "the ground lit, glow %s" % glow)
		assert_eq(added.filter(func(node: Node) -> bool: return node is Sprite2D).size(), 1 if glow else 0, "the burst only without strips")


## A finisher, a crit or the blow that fells bursts wider than the others.
func test_a_great_blow_bursts_wider() -> void:
	var fx: SkillFx = add_child_autofree(SkillFx.new())
	var foe: Node2D = add_child_autofree(Node2D.new())
	fx.impact(foe, Vector2(-16, 0))
	fx.impact(foe, Vector2(-16, 0), SkillFx.IMPACT_ALPHA, true)
	assert_eq(fx.asked, [ItemIcons.impact(), ItemIcons.impact(true)] as Array[String])
	assert_gt(float(ItemIcons.spell(ItemIcons.impact(true))["cell"][2]), float(ItemIcons.spell(ItemIcons.impact())["cell"][2]))


## A skill's strips are its impact; with motion reduced nothing is drawn
## (the caller's glow stands in), though the harness still hears what was
## asked.
func test_held_impacts_and_reduced_motion() -> void:
	var fx: SkillFx = add_child_autofree(SkillFx.new())
	fx.impacts_held = true
	fx.impact(add_child_autofree(Node2D.new()), Vector2.ZERO)
	assert_eq(fx.asked, [] as Array[String], "held under a skill's blows")
	fx.impacts_held = false
	var was: bool = GameState.settings.reduce_motion
	GameState.settings.reduce_motion = true
	var hero: Player = add_child_autofree(preload("res://test/bare_hero.gd").new())
	assert_false(fx.cast({"name": "Mend", "kind": "heal"}, hero, []), "still: nothing drawn")
	assert_null(fx.play("impact", hero))
	GameState.settings.reduce_motion = was
	assert_eq(fx.asked, ["vitality_heal"] as Array[String])
	assert_eq(fx.drawn, 0)


## The bow's arrow and the staff's bolt are seen flying (PIX-410); a blade
## looses nothing, and with motion reduced nothing flies.
func test_the_heros_shot_flies() -> void:
	var fx: SkillFx = add_child_autofree(SkillFx.new())
	var foe: Node2D = add_child_autofree(Node2D.new())
	foe.position = Vector2(48, 0)
	for weapon: String in ["bow", "staff"]:
		assert_true(fx.swing(weapon, Vector2.ZERO, foe, foe.position, 0.1), "%s: its shot flies" % weapon)
	assert_false(fx.swing("sword", Vector2.ZERO, foe, foe.position, 0.1), "a blade looses nothing")
	var was: bool = GameState.settings.reduce_motion
	GameState.settings.reduce_motion = true
	assert_false(fx.swing("bow", Vector2.ZERO, foe, foe.position, 0.1), "still: nothing flies")
	GameState.settings.reduce_motion = was
