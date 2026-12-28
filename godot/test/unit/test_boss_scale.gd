extends GutTest
## A boss is big, and everything of it fits (PIX-314): each named monster and
## Fafnyr has a drawing of its own (assets/world/bosses/), on the world's own
## pixels like everything round it, taller than its kind and than any other
## foe. Its name, level and bar sit on its head as drawn, its shadow under its
## feet, what a sword hits of it inside its body.



## A foe as the world spawns it, standing still (no world to hunt in).
func _foe(fighter: Dictionary) -> Node:
	var foe: Node = Enemy.new()
	foe.fighter = fighter
	add_child_autofree(foe)
	foe.set_physics_process(false)
	return foe


## Every boss: each named monster, and Fafnyr as the Night of Bells brings him.
func _bosses() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for entry in Hunts.all():
		out.append(Hunts.fighter(entry["id"]))
	out.append(Bells.fafnyr())
	return out


## The pixels the frame `foe` rests on draws, from its feet, in world pixels.
static func _drawn(foe: Node) -> Rect2:
	var frame: Texture2D = foe.sprite.sprite_frames.get_frame_texture(foe.sprite.animation, 0)
	var ink: Rect2i = Ink.used(frame)
	var size: float = foe.sprite.scale.x
	var corner: Vector2 = foe.sprite.position - frame.get_size() * size / 2.0
	return Rect2(corner + Vector2(ink.position) * size, Vector2(ink.size) * size)


func test_every_foe_is_drawn_on_the_worlds_own_pixels() -> void:
	var fighters := _bosses()
	for species: String in Figures.MONSTERS:
		fighters.append(Bestiary.spawn(species))
		fighters.append(Bestiary.spawn(species, true))
	for fighter in fighters:
		var foe := _foe(fighter)
		var who := String(fighter["name"])
		assert_eq(foe.sprite.scale, Vector2.ONE, "%s: a pixel of it is a pixel of the world" % who)
		var frame: Texture2D = foe.sprite.sprite_frames.get_frame_texture(foe.sprite.animation, 0)
		var corner: Vector2 = foe.sprite.position - frame.get_size() / 2.0
		assert_eq(corner, corner.round(), "%s: its frame's corner on a whole pixel" % who)


## The rules' growth (`scale`) is what a named one is hit and stopped by; the
## drawing is its own, and no copy of its kind's.
func test_a_named_monster_towers_in_a_drawing_of_its_own() -> void:
	var tallest := 0.0
	for species: String in Figures.MONSTERS:
		if species != Bells.fafnyr()["id"]:
			tallest = maxf(tallest, _drawn(_foe(Bestiary.spawn(species))).size.y)
	for fighter in _bosses():
		var who := String(fighter["name"])
		var sheet := String(Figures.fighter(fighter)["sheet"])
		assert_eq(sheet, "bosses/" + String(fighter.get("named", "fafnyr")), "%s: its own" % who)
		assert_true(FigureArt.lit(Figures.fighter(fighter)) != null, "%s: and what shines of it" % who)
		assert_gt(Enemy.growth(fighter), 1, "%s: bigger than its kind to a blade too" % who)
		assert_gt(_drawn(_foe(fighter)).size.y, tallest, "%s: over every common foe" % who)


## The story's monsters on its stages, on the same pixels.
func test_the_storys_monsters_are_drawn_as_they_are() -> void:
	var actors := 0
	for scene_id: String in Cutscene.scenes():
		for step: Dictionary in Cutscene.scenes()[scene_id]:
			if step.get("kind", "") == "actor" and String(step.get("sheet", "")).begins_with("bosses/"):
				actors += 1
				assert_false(step.has("scale"), "%s's %s: at its own size" % [scene_id, step["sheet"]])
	assert_gt(actors, 4, "the story's monsters were looked at")


## Facing us and turned away, when some stand twenty pixels higher.
func test_a_bosses_words_sit_on_its_head() -> void:
	for fighter in _bosses():
		var foe := _foe(fighter)
		for way: String in ["down", "up", "left"]:
			foe.sprite.play(Figures.pick(foe.sprite.sprite_frames, "walk", way))
			var who := "%s facing %s" % [fighter["name"], way]
			var row := "up" if way == "up" else "down"
			# What its json says is its head where something grows higher on it
			# (Mossback's tree), what it is drawn up to otherwise.
			var ink: float = Ink.crown(foe.sprite.sprite_frames, ["idle_" + row, "walk_" + row], foe.rest_at)
			var told := FigureArt.head(foe.art)
			var head := ink if told == INF else told
			assert_lte(absf(head - ink), 12.0, "%s: and that is near its top" % who)
			var bar: float = foe.drawing.health_bar.position.y
			assert_eq(bar, roundf(bar), "%s: its bar on a whole pixel" % who)
			assert_lte(bar + foe.drawing.health_bar.size.y, head - 1.0, "%s: its bar clear of its head" % who)
			# Not out in the air twenty pixels a size put it (the Tidecaller's
			# name floated two heads over it).
			assert_lte(head - bar, EnemyDrawing.HEAD_CLEAR + 4.0, "%s: its bar just over its head (%s over it)" % [who, head - bar])
			assert_eq(foe.drawing.health_bar_back.position, foe.drawing.health_bar.position, "%s: the bar's back under it" % who)
			assert_lt(foe.drawing.mark_foot(), bar, "%s: a mark over the head over its words" % who)


func test_a_common_foe_keeps_its_bar_where_it_was() -> void:
	for species: String in Figures.MONSTERS:
		if species == Bells.fafnyr()["id"]:
			continue
		var foe := _foe(Bestiary.spawn(species))
		var head: float = Ink.crown(foe.sprite.sprite_frames, Array(foe.sprite.sprite_frames.get_animation_names()).filter(
			func(anim: String) -> bool: return anim.begins_with("idle") or anim.begins_with("walk")), foe.rest_at, foe.rest_scale)
		var bar: float = foe.drawing.health_bar.position.y
		assert_lte(bar + foe.drawing.health_bar.size.y, head - 1.0, "%s: its bar clear of its head" % species)
		if head > EnemyDrawing.BAR_Y + EnemyDrawing.HEAD_CLEAR:
			assert_eq(bar, EnemyDrawing.BAR_Y, "%s: its bar where it always stood" % species)


## What a blade must reach (Enemy.body_of) is there to be seen: no wider than
## it is drawn at the height a blade swings.
func test_what_a_blade_hits_of_a_boss_is_its_body() -> void:
	for fighter in _bosses():
		var foe := _foe(fighter)
		var who := String(fighter["name"])
		var frame: Texture2D = foe.sprite.sprite_frames.get_frame_texture(foe.sprite.animation, 0)
		var low := frame.get_image().get_region(Rect2i(0, frame.get_height() / 2, frame.get_width(), frame.get_height() / 2)).get_used_rect()
		var half := Enemy.body_of(fighter).x / 2.0
		var middle := frame.get_width() / 2.0
		assert_lte(half, maxf(middle - low.position.x, low.end.x - middle), "%s: a blade that lands is on it" % who)


func test_an_elites_box_is_as_big_as_it_ever_was() -> void:
	var orc := Bestiary.spawn("orc", true)
	var flanks := Vector2(2.0 * Reach.wider(orc), 0.0)
	assert_eq(Enemy.body_of(orc), Enemy.BODY * Enemy.ELITE_BODY + flanks, "hit over the body it had when drawn 1.2, out to its flanks")
	assert_eq(Enemy.body_of(Bestiary.spawn("orc")), Enemy.BODY + flanks, "a common foe's as it was, the same")


func test_a_boss_stands_on_its_shadow() -> void:
	for fighter in _bosses():
		var foe := _foe(fighter)
		var who := String(fighter["name"])
		var shadow: Sprite2D = foe.drawing.shadow
		assert_not_null(shadow, "%s: a shadow" % who)
		assert_eq(shadow.scale, foe.sprite.scale, "%s: its shadow on its own pixels" % who)
		var half := shadow.texture.get_size() / 2.0
		assert_eq(shadow.position - half, (shadow.position - half).round(), "%s: its shadow's corner on a whole pixel" % who)
		var below := shadow.position.y + half.y - _drawn(foe).end.y
		assert_true(below > 0.0 and below <= 1.0, "%s: a pixel of shadow under its feet (%s)" % [who, below])
		# What it stands on lies on it: the last few rows drawn, its paws or its
		# hem, whatever it holds out further up.
		var frame: Texture2D = foe.sprite.sprite_frames.get_frame_texture(foe.sprite.animation, 0)
		var ink := Ink.used(frame)
		var feet := frame.get_image().get_region(Rect2i(0, ink.end.y - 6, frame.get_width(), 6)).get_used_rect()
		var middle := feet.position.x + feet.size.x / 2.0 - frame.get_width() / 2.0
		assert_between(middle, shadow.position.x - half.x, shadow.position.x + half.x, "%s: under its feet" % who)
		assert_gte(half.x * 2.0, feet.size.x * 0.8, "%s: as wide as it stands" % who)
		assert_true(shadow.get_index() < foe.sprite.get_index(), "%s: the shadow drawn under it" % who)


## PIX-606: in a cave's dark a boss's own light falls on its body alone, so
## the Seam Warden side on is no dark smear, and the hero beside it and the
## floor look as without it.
func test_a_boss_stands_in_a_light_of_its_own() -> void:
	assert_eq(Lights.OWN & (1 | Lights.FLOOR | Lights.SIGN | NightShadows.LAMP), 0, "its bit is no one else's")
	for fighter in _bosses():
		var foe := _foe(fighter)
		var who := String(fighter["name"])
		var light: PointLight2D = foe.drawing.limelight
		assert_not_null(light, "%s: a light of its own" % who)
		assert_eq(light.range_item_cull_mask, Lights.OWN, "%s: it lights its body alone" % who)
		assert_eq(foe.sprite.light_mask & Lights.OWN, Lights.OWN, "%s: its body answers to it" % who)
		assert_true(light.is_in_group("lights") and not light.has_meta("casts"), "%s: lit in the dark, casting nothing" % who)
		assert_eq(light.position, foe.rest_at, "%s: on its body's middle" % who)
		assert_eq(light.get_meta("tint"), EnemyDrawing.aura_color(fighter), "%s: its glow's colour" % who)
	assert_null(_foe(Bestiary.spawn("wolf")).drawing.limelight, "a common foe has none")


## The glow round a boss's feet is a light on the floor alone: drawn with
## the ground, under every actor and pickup, so nothing standing in it is
## tinted or faded (the first glow, a sprite added over the boss, washed
## out the hero beside the Tidecaller).
func test_a_bosses_glow_lights_the_floor_alone_round_its_feet() -> void:
	assert_eq(Lights.FLOOR & 1, 0, "the floor's bit is not the one every canvas item answers to")
	for fighter in _bosses():
		var foe := _foe(fighter)
		var who := String(fighter["name"])
		var aura: PointLight2D = foe.drawing.aura
		assert_not_null(aura, "%s: a glow of its own" % who)
		assert_eq(aura.range_item_cull_mask, Lights.FLOOR, "%s: it lights the floor alone" % who)
		assert_true(aura.is_in_group("lights") and aura.get_meta("pulse", false), "%s: lit in the dark, breathing" % who)
		assert_eq(foe.sprite.light_mask & Lights.FLOOR, 0, "%s: not its own body" % who)
		assert_eq(aura.position, foe.drawing.shadow.position, "%s: round its feet" % who)
		# Tight round them: a little past its body either side, half as far
		# before and behind (the first one reached the hero five cells off).
		var reach := aura.texture.get_size() * aura.texture_scale / 2.0
		var body := _drawn(foe)
		assert_lte(reach.x, body.size.x / 2.0 + EnemyDrawing.AURA_PAST + 1.0, "%s: no further than a little past its body" % who)
		assert_eq(reach.y, reach.x / 2.0, "%s: an oval on the ground" % who)
		# Stepped in whole pixels, as a wall torch's glow.
		assert_eq(aura.texture_scale, 1.0, "%s: a texel a world pixel" % who)
		var levels := {}
		var image := aura.texture.get_image()
		for y in image.get_height():
			for x in image.get_width():
				levels[image.get_pixel(x, y).r8] = true
		assert_lte(levels.size(), EnemyDrawing.AURA_STEPS + 1, "%s: in %d steps (and none)" % [who, EnemyDrawing.AURA_STEPS])


## What stands in the glow answers to the world's lights only: the hero,
## the foes, a patch or a pouch on the ground, a prop. The floor under them
## answers to it, outdoors and in a dungeon.
func test_only_the_floor_answers_to_a_bosses_glow() -> void:
	var standing: Array[CanvasItem] = [
		autofree(preload("res://scripts/player.gd").new()),
		autofree(PatchesLayer.pickup(HamletArt.texture("pouch"), Vector2i(2, 2))),
	]
	var foe := _foe(Bestiary.spawn("orc"))
	standing.append(foe.sprite)
	for item in standing:
		for node: Node in [item] + item.find_children("*", "CanvasItem", true, false):
			assert_eq((node as CanvasItem).light_mask & Lights.FLOOR, 0, "%s stands untinted" % node.name)
	for map_id: String in ["seacave_grotto", "overworld"]:
		var root := Node2D.new()
		add_child_autofree(root)
		var actors := Node2D.new()
		root.add_child(actors)
		var data := MapData.load_by_id(map_id)
		var view := MapView.new(data, actors)
		view.plan(data.spawn)
		view.build(root)
		var floors := view.under.find_children("*", "TileMapLayer", true, false).filter(
			func(layer: Node) -> bool: return (layer as CanvasItem).light_mask & Lights.FLOOR != 0)
		assert_gt(floors.size(), 0, "%s: its floor answers to the glow" % map_id)
		assert_lt(view.under.get_index(), actors.get_index(), "%s: the floor it lights drawn before the actors" % map_id)
		for node in actors.find_children("*", "CanvasItem", true, false):
			assert_eq((node as CanvasItem).light_mask & Lights.FLOOR, 0, "%s: %s stands untinted" % [map_id, node.name])


func test_a_common_foe_has_a_shadow_but_no_glow() -> void:
	var foe := _foe(Bestiary.spawn("orc", true))
	assert_not_null(foe.drawing.shadow, "on the ground like everyone (PIX-441)")
	assert_true(foe.drawing.shadow.get_index() < foe.sprite.get_index(), "drawn under it")
	assert_eq(foe.find_children("*", "Sprite2D", false, false).filter(func(node: Node) -> bool: return (node as Sprite2D).texture == foe.drawing.shadow.texture).size(), 1, "one shadow, no double")
	assert_null(foe.drawing.aura, "an elite's weight is its gold")


func test_a_bosses_glow_is_its_own_colour() -> void:
	var cinderjaw := EnemyDrawing.aura_color(Hunts.fighter("cinderjaw"))
	assert_gt(cinderjaw.r, cinderjaw.b, "Cinderjaw's fire")
	var rimefang := EnemyDrawing.aura_color(Hunts.fighter("rimefang"))
	assert_gt(rimefang.b, rimefang.r, "Rimefang's ice")
	assert_eq(EnemyDrawing.aura_color(Bells.fafnyr()), Lights.FIRE, "Fafnyr's fire")


## The Hollow King's lamp hangs dark while he rests and is lit as he lifts it:
## its light goes with the picture. In a second half every fire burns higher.
func test_a_lamp_lights_what_stands_by_it_while_it_is_drawn_lit() -> void:
	var king := _foe(Hunts.fighter("hollow_king"))
	var lamp: PointLight2D = king.drawing.lamp
	king.sprite.play("idle_down")
	assert_true(lamp.get_meta("unlit"), "dark while he rests")
	king.sprite.play("windup_down")
	king.sprite.frame = 2
	assert_false(lamp.get_meta("unlit"), "lit as he lifts it")
	var energy: float = lamp.get_meta("energy")
	king.drawing.burn(1.4)
	assert_almost_eq(float(lamp.get_meta("energy")), energy * 1.4, 0.001, "higher in his second half")
	assert_eq(king.drawing.limelight.get_meta("energy"), EnemyDrawing.LIMELIGHT_ENERGY, "the light on his body no higher: Rimefang's white back was a blank")
