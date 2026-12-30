extends GutTest
## Each skill's own strips (PIX-396): every skill in the catalogue plays
## strips of our own hand, the weapons and the blows theirs, and a blow lands
## when its picture does.

## What reaches the foe, and goes round without an end while it does.
const GOING := ["fly", "fall", "wave"]
## What plays once, where it is.
const LANDING := ["hit", "land", "round", "self", "arc"]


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
		for part: String in GOING + LANDING:
			if look[part] != "":
				_assert_strip(look[part], part in GOING, skill["name"])
		if look["fall"] != "":
			assert_true(ItemIcons.spell(look["fall"]).has("from"), "%s falls from somewhere" % skill["name"])
		if int(look["many"]) > 1 or look["wave"] != "":
			assert_ne(look["land"], "", "%s: the others land too" % skill["name"])


func test_the_weapons_and_the_blows_have_theirs() -> void:
	for weapon: String in ["bow", "staff"]:
		_assert_strip(ItemIcons.shot(weapon), true, weapon)
	_assert_strip(ItemIcons.lands("staff"), false, "a staff's bolt landing")
	for great: bool in [false, true]:
		_assert_strip(ItemIcons.impact(great), false, "impact, great %s" % great)
	_assert_strip("thud", false, "the finisher's landing")
	for blow: Dictionary in _finishers():
		_assert_strip(blow["lands"], false, "a finisher")


## A skill that reaches from afar is seen crossing the gap (PIX-410): it flies
## something to its foe, drops something on them or rolls a wall at them,
## unless its blow opens where they stand, from the sky or the ground; one up
## close does none of these. None does two at once.
func test_a_ranged_skill_is_seen_crossing_the_gap() -> void:
	const THERE := ["lash", "storm_lash", "heaven_bolt", "divine_sword", "bell", "light_hammer", "dawn", "noon", "ignite", "inferno", "supernova", "frost_nova", "soul_rend", "rot", "harvest", "tomb_spears", "bone_cage", "bloom", "sky_bolt", "bramble", "root_grasp"]
	for skill: Dictionary in _catalogue():
		if skill["kind"] != "damage":
			continue
		var look := ItemIcons.skill_look(skill["name"])
		var ways := GOING.filter(func(part: String) -> bool: return look[part] != "")
		assert_lt(ways.size(), 2, "%s reaches its foe one way" % skill["name"])
		if skill["reach"] == "ranged":
			assert_true(ways.size() == 1 or look["arc"] != "" or look["hit"] in THERE, "%s crosses to its foe or opens where they stand" % skill["name"])
		elif skill["reach"] in ["melee", "sweep"]:
			assert_eq(ways, [], "%s is a blow up close" % skill["name"])


## What crosses goes round without an end, what lands goes out: none does both.
func test_no_strip_both_flies_and_lands() -> void:
	var flown: Array[String] = [ItemIcons.shot("bow"), ItemIcons.shot("staff")]
	var landed: Array[String] = [ItemIcons.impact(), ItemIcons.impact(true), ItemIcons.lands("staff"), "thud"]
	for skill: Dictionary in _catalogue():
		var look := ItemIcons.skill_look(skill["name"])
		flown.append_array(GOING.map(func(part: String) -> String: return look[part]).filter(func(strip: String) -> bool: return strip != ""))
		landed.append_array(LANDING.map(func(part: String) -> String: return look[part]))
	for strip in flown:
		assert_false(strip in landed, "%s both flies and lands" % strip)


## A blow lands with its picture: at once for a cut, once the bolt has
## crossed, the rock has fallen, the wall has come as far or the ring has
## opened, and at the frame the strip strikes on.
func test_a_blow_lands_when_its_picture_does() -> void:
	var fx: SkillFx = add_child_autofree(SkillFx.new())
	var hero: Player = add_child_autofree(preload("res://test/bare_hero.gd").new())
	var near: Node2D = add_child_autofree(Node2D.new())
	var far: Node2D = add_child_autofree(Node2D.new())
	near.position = hero.position + Vector2(22, 0)
	far.position = hero.position + Vector2(66, 0)
	var strikes := func(strip: String) -> float: return float(ItemIcons.spell(strip)["strikes"]) / float(ItemIcons.spell(strip)["fps"])
	for one: Array in [
		["Power Strike", [0.0, 0.0]],
		["Fireball", [SkillFx.FLIGHT, SkillFx.FLIGHT]],
		["Radiant Hammer", [strikes.call("light_hammer"), strikes.call("light_hammer")]],
		["Holy Nova", [strikes.call("light_nova"), strikes.call("light_nova")]],
		["Rain of Arrows", [SkillFx.FALL + SkillFx.SHOWER / 2.0, SkillFx.FALL + SkillFx.SHOWER / 2.0]],
		["Flame Wave", [22.0 / SkillFx.ROLL, 66.0 / SkillFx.ROLL]],
	]:
		var waits := fx.cast({"name": one[0], "kind": "damage"}, hero, [near, far])
		assert_eq(waits.size(), 2, one[0])
		for nth in waits.size():
			assert_almost_eq(waits[nth], float(one[1][nth]), 0.0001, "%s, foe %d" % [one[0], nth])


## A chain's bolt is laid from the hero to the first foe, and from each to the
## next once it has struck: as long as the way between them, at any slope.
func test_a_chain_is_seen_leaping() -> void:
	var fx: SkillFx = add_child_autofree(SkillFx.new())
	var foes: Array[Node2D] = []
	for at: Vector2 in [Vector2(40, 0), Vector2(40, 48)]:
		foes.append(add_child_autofree(Node2D.new()))
		foes.back().position = at
	var waits := fx.cast({"name": "Lash of Vines", "kind": "damage", "chain": 2}, add_child_autofree(preload("res://test/bare_hero.gd").new()), foes)
	var strikes := func(strip: String) -> float: return float(ItemIcons.spell(strip)["strikes"]) / float(ItemIcons.spell(strip)["fps"])
	assert_almost_eq(waits[0], strikes.call("vine_arc") + strikes.call("vine_bite"), 0.0001, "struck once the vine has grown to it")
	assert_almost_eq(waits[1] - waits[0], SkillFx.FLIGHT, 0.0001, "then the next")
	var laid := fx.get_children().filter(func(node: Node) -> bool: return node is SkillArc)
	assert_eq(laid.size(), 1, "the next leap waits for the first")
	assert_eq(laid[0]._to, Vector2(40, 0), "all the way to the foe")


## A storm that strikes once comes up over all it reaches, and on its foes.
func test_a_great_storm_sows_the_ground() -> void:
	for storm: String in ["Heavenfall", "Wrath of the Forest"]:
		var fx: SkillFx = add_child_autofree(SkillFx.new())
		var foe: Node2D = add_child_autofree(Node2D.new())
		var waits := fx.cast({"name": storm, "kind": "damage", "reach": "storm"}, add_child_autofree(preload("res://test/bare_hero.gd").new()), [foe, foe, foe])
		assert_true(ItemIcons.skill_look(storm)["field"] in fx.asked, "%s: the ground too" % storm)
		assert_almost_eq(waits[2] - waits[0], SkillFx.SOWING * 2.0 / 3.0, 0.0001, "%s: its foes one after the other" % storm)


## With "Flashes" off the bolts from the sky are dimmed, and nothing else is.
func test_bolts_are_dimmed_without_flashes() -> void:
	var fx: SkillFx = add_child_autofree(SkillFx.new())
	var foe: Node2D = add_child_autofree(Node2D.new())
	var was: bool = GameState.settings.flashes
	GameState.settings.flashes = false
	for one: Array in [["heaven_bolt", SkillFx.DIMMED], ["forest_spire", 1.0]]:
		assert_almost_eq(fx.play(one[0], foe).modulate.a, float(one[1]), 0.01, one[0])
	GameState.settings.flashes = was


## What falls on a foe gone before it lands still lands, where they stood.
func test_a_rock_falls_where_its_foe_stood() -> void:
	var fx: SkillFx = add_child_autofree(SkillFx.new())
	var foe := Node2D.new()
	add_child(foe)
	foe.position = Vector2(48, 16)
	fx.cast({"name": "Meteor", "kind": "damage"}, add_child_autofree(preload("res://test/bare_hero.gd").new()), [foe])
	var rock: AnimatedSprite2D = fx._pool[0]
	var from: Array = ItemIcons.spell("meteor")["from"]
	assert_eq(rock.position, (Vector2(48, 16) + Vector2(from[0], from[1]) + SkillFx.ON_BODY).round(), "from high up on one side")
	foe.free()
	var fall: Tween = rock.get_meta("tween")
	fall.pause()
	fall.custom_step(SkillFx.FALL + 0.001)
	assert_eq(fx._pool.filter(func(one: AnimatedSprite2D) -> bool: return one.visible).size(), 1, "the crater, and the rock gone")
	assert_eq(fx.asked, ["meteor", "meteor_burst"] as Array[String])


## The bolt reaches its foe in the blow's time - where the foe is by then -
## turned a quarter to fly right, then goes back to the pool.
func test_a_bolt_lands_in_the_blows_time() -> void:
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
		["dawn", Vector2(-20, 3), 1.0, 0.0],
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
	assert_true(fx.cast({"name": "Mend", "kind": "heal"}, hero, []).is_empty(), "still: nothing drawn")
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
