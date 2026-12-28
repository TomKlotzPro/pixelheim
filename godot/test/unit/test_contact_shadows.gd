extends GutTest
## Everyone stands on the ground (PIX-441): the hero, villagers and foes each
## have one soft shadow under their feet (a boss's is the same one, PIX-314),
## planted where the squash and the walk don't move it.

const PlayerScript := preload("res://scripts/player.gd")


func _hero() -> CharacterBody2D:
	var hero: CharacterBody2D = PlayerScript.new()
	# Never run: its steps reach for a world the test has none of.
	hero.process_mode = Node.PROCESS_MODE_DISABLED
	add_child_autofree(hero)
	return hero


## How far the shadow reaches past the feet of the frame the figure stands in.
func _past_the_feet(shadow: Sprite2D, sprite: AnimatedSprite2D, rest_y: float, size := 1.0) -> float:
	var frame := sprite.sprite_frames.get_frame_texture(Figures.pick(sprite.sprite_frames, "idle", "down"), 0)
	var feet := (Ink.used(frame).end.y - frame.get_height() / 2.0) * size + rest_y
	return shadow.position.y + shadow.texture.get_height() * size / 2.0 - feet


func test_the_hero_stands_on_one_shadow_the_squash_leaves_planted() -> void:
	var hero := _hero()
	var shadow: Sprite2D = hero.drawing._shadow
	assert_lt(shadow.get_index(), hero.sprite.get_index(), "drawn under them")
	assert_eq(_past_the_feet(shadow, hero.sprite, Figures.lift(hero.art)), 1.0, "a pixel past their feet")
	var at := shadow.position
	hero.drawing.squash = Vector2(1.3, 0.7)
	assert_eq(shadow.position, at, "the squash leaves it where it lies")
	assert_ne(hero.sprite.position.y, Figures.lift(hero.art), "though the sprite moved")


func test_a_new_sheet_lays_one_new_shadow() -> void:
	var hero := _hero()
	hero.drawing._lay_shadow()
	assert_eq(hero.get_children().filter(func(node: Node) -> bool: return node is Sprite2D and (node as Sprite2D).texture == hero.drawing._shadow.texture).size(), 1, "one shadow, no double")
	assert_lt(hero.drawing._shadow.get_index(), hero.sprite.get_index(), "still under them")


func test_a_villager_at_any_size_stands_on_theirs() -> void:
	for look: String in ["villager", "bram", "cat"]:
		var art := Figures.villager(look)
		var size: float = art.get("scale", 1.0)
		var sprite := AnimatedSprite2D.new()
		autofree(sprite)
		sprite.sprite_frames = Figures.frames(art)
		var shadow: Sprite2D = autofree(EnemyDrawing.ground_shadow(sprite, size, Figures.lift(art) * size))
		assert_almost_eq(_past_the_feet(shadow, sprite, Figures.lift(art) * size, size), size, 0.01, "%s: a pixel of theirs past their feet" % look)
		assert_false(shadow.z_as_relative, "%s: not raised over the hero with them (the hero's head would darken)" % look)
		assert_eq(shadow.z_index, 0, "%s: on the ground's own z" % look)


## A great beast is drawn behind its feet, its head where it fights: its shadow
## and its glow lie under its body, whichever side it has turned to.
func test_a_great_beasts_shadow_turns_with_its_body() -> void:
	for id: String in ["greymaw", "rimefang"]:
		var foe := Enemy.new()
		foe.fighter = Hunts.fighter(id)
		add_child_autofree(foe)
		foe.set_physics_process(false)
		foe.facing = "right"
		foe.play("idle")
		var under := foe.drawing.shadow.position.x
		assert_lt(under, -10.0, "%s: behind it as it faces right" % id)
		foe.facing = "left"
		foe.play("idle")
		assert_eq(foe.drawing.shadow.position.x, -under, "%s: and as it faces left" % id)
		assert_eq(foe.drawing.aura.position.x, -under, "%s: its glow with it" % id)
