class_name PlayerDrawing
extends RefCounted
## areas: combat town title
## How the hero is drawn: their sprite, what hangs on it (the lantern in
## their hand, the shadow under their feet, an ailment's icon over their
## head), the squash it springs back from, and the ghosts a roll leaves. The
## sprite is the sheet of the hero's role (Figures): idle, walk,
## hurt and death in four directions, and the attack of the weapon in hand
## (sword, staff or bow; the role's own when bare-handed), which carries the
## weapon. The player and its other pieces say when; this builds the nodes as
## the player's own children, in the order they have always stood.
##
## The hero is the same size at every rank: a rank shows only in the
## ascension and the title (Tom found an aura ugly and the ranked hero too
## big; gear is what shows).

## The roll's trail: a ghost of the hero every GHOST_GAP pixels along it,
## three in a roll, each fading in GHOST_S.
const GHOST_GAP := 15.0
const GHOST_S := 0.2
const GHOST_ALPHA := 0.4
## The hero's sprite while an ailment wears on their health (the icon over
## the head is a few pixels). Poison's a pale green that leaves the robe its
## colour: any deeper, a mage blinking from a hit is a flat olive shape among
## the goblins, face and robe lost.
const AILING_TINTS := {"poison": Color(0.85, 1.0, 0.8), "burn": Color(1.0, 0.7, 0.5)}

## The hero it draws: every node here is a child of theirs.
var hero: Player
## The sprite's shape: squashed or stretched for a moment, the feet kept on
## the ground.
var squash := Vector2.ONE:
	set(value):
		squash = value
		_shape()
## Where the saddle has them, off the ground they'd stand on (Tomorrow); ZERO on foot.
var seat := Vector2.ZERO:
	set(value):
		seat = value
		_shape()
## The lantern in the hero's hand and its glass, lit when the lamps are: the
## pool round them always has a source to see.
var held: Sprite2D
var held_glass: Sprite2D
## The pail in their hand on a night of fires.
var pail: Sprite2D
var ailment_icon: Sprite2D
var _spring: Tween
## What shines of their gear in the dark, over them: hot seams, a wisp's jar.
var shine: AnimatedSprite2D
## On the ground under their feet: stays there through the squash.
var _shadow: Sprite2D
## Where the last ghost was left.
var _ghost_at := Vector2.ZERO


func _init(of: Player) -> void:
	hero = of


## The hero's sprite, its lantern and its shadow, standing.
func raise_figure() -> void:
	hero.art = GameState.upkeep.hero_art()
	var sprite := AnimatedSprite2D.new()
	hero.sprite = sprite
	sprite.sprite_frames = Figures.frames(hero.art)
	sprite.position = Vector2(0, Figures.lift(hero.art))
	# A clean white flash when struck, the outline kept.
	sprite.material = Juice.fighter_material()
	hero.add_child(sprite)
	shine = EnemyDrawing.shine_on(sprite, _shining())
	# On the sprite, so it takes its squash and lift, but neither its tint
	# nor its flash (its own material).
	held = Sprite2D.new()
	held.texture = HeroArt.lantern()
	held.hframes = HeroArt.LANTERN_FRAMES
	held.centered = false
	held.visible = false
	held_glass = Sprite2D.new()
	held_glass.texture = HeroArt.lantern_glass()
	held_glass.hframes = HeroArt.LANTERN_FRAMES
	held_glass.centered = false
	held_glass.material = Lights.unshaded()
	# Unshaded, it takes no light, so no lit variant of it compiles in the
	# frame its own light first reaches it.
	held_glass.light_mask = 0
	held.add_child(held_glass)
	sprite.add_child(held)
	pail = Sprite2D.new()
	pail.texture = load(HeroArt.FOLDER + "pail.png")
	pail.hframes = HeroArt.PAIL_WAYS
	pail.centered = false
	pail.visible = false
	sprite.add_child(pail)
	OnBack.hang(sprite)
	hero.gait = Gait.new(sprite, hero.art)
	play("idle")
	_lay_shadow()


## An ailment's icon over their head, hidden till one holds.
func raise_icon() -> void:
	ailment_icon = Sprite2D.new()
	ailment_icon.position = Player.OVER
	# Read in the dark too (a flame as brown as the night).
	ailment_icon.material = Lights.unshaded()
	ailment_icon.visible = false
	hero.add_child(ailment_icon)


## Puts on what is worn now: a new helmet or armour shows at once, mid-step.
func dress() -> void:
	var next := GameState.upkeep.hero_art()
	# The swing follows the weapon even when the look doesn't change (a bow
	# for a staff keeps the sheet, not the draw).
	var same_look: bool = next["sheet"] == hero.art["sheet"]
	hero.art = next
	if same_look:
		return
	var sprite := hero.sprite
	var playing := sprite.animation
	var at := sprite.frame
	sprite.sprite_frames = Figures.frames(hero.art)
	shine.sprite_frames = _shining()
	sprite.play(playing if sprite.sprite_frames.has_animation(playing) else Figures.pick(sprite.sprite_frames, "idle", "down"))
	sprite.frame = at
	_lay_shadow()


## What shines of what they wear now; frames of nothing where nothing does.
func _shining() -> SpriteFrames:
	var frames := FigureArt.lit(hero.art)
	return frames if frames != null else SpriteFrames.new()


## The shadow for the sheet worn now, under the sprite: none while it is hidden,
## the hero drawn sitting on the throne or lying in a bed.
func _lay_shadow() -> void:
	if _shadow != null:
		_shadow.free()
	_shadow = EnemyDrawing.ground_shadow(hero.sprite, 1.0, Figures.lift(hero.art))
	_shadow.visible = hero.sprite.visible and not hero.dead and hero.mount == null
	hero.add_child(_shadow)
	hero.move_child(_shadow, hero.sprite.get_index())


## Fallen, the hero has no shadow; up again, they do.
func show_shadow(shown: bool) -> void:
	_shadow.visible = shown


## Plays `anim` the way the hero faces. The sheets draw all four directions, so
## there's no mirroring. The walk is the gait's; anything else played takes
## the hero out of it. The hero stands the way the walk left them, a diagonal
## too; a swing, a hurt or a fall turns them to the way they face.
func play(anim: String, pace := 1.0) -> void:
	# In the saddle they sit as he goes, and nothing else (Tomorrow).
	if hero.mount != null:
		return
	hero.gait.halt()
	var way := hero.dir_name()
	if anim == "idle":
		way = hero.gait.shown
	else:
		hero.gait.face(way)
	var name := Figures.pick(hero.sprite.sprite_frames, anim, way)
	if hero.sprite.animation != name or not hero.sprite.is_playing():
		hero.sprite.play(name, pace)


## A hand out to who they face, as a letter or a thing changes hands
## (Npc.hold_out).
func hold_out(pose := "give") -> void:
	play(pose)
	hero.sprite.frame = 1


## Down to a thing they take and up with it; not on their way past, nor with
## reduced motion, nor never drawn (a test's bare hero).
func reach() -> void:
	if hero.gait != null and not hero.gait.walking and not GameState.settings.reduce_motion:
		play("reach")


## A pail's water flung the way they face; a step breaks it off, and it is
## never seen with reduced motion.
func fling() -> void:
	if hero.gait != null and not GameState.settings.reduce_motion:
		play("throw")


## Up again where they wake from a fall (Departure): the fall, the other way.
func rise() -> void:
	if not GameState.settings.reduce_motion:
		hero.sprite.play_backwards(Figures.pick(hero.sprite.sprite_frames, "death", hero.dir_name()))


## Whether that, or a thing taken, plays on: they stand again after.
func reaching() -> bool:
	return hero.sprite.animation.get_slice("_", 0) in ["reach", "throw", "death"] and hero.sprite.is_playing()


## Squashes or stretches the hero to `shape`, leaning `lean` toward the way
## they face (a chain's blow), and springs back; not with reduced motion.
func spring_from(shape: Vector2, lean := 0.0) -> void:
	if GameState.settings.reduce_motion:
		return
	if _spring != null:
		_spring.kill()
	squash = shape
	hero.sprite.skew = lean * (-1.0 if hero.facing == Vector2.LEFT else 1.0)
	# On physics ticks, with the walk's frames and the interpolated body.
	_spring = hero.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_spring.tween_property(self, "squash", Vector2.ONE, Juice.SPRING_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_spring.parallel().tween_property(hero.sprite, "skew", 0.0, Juice.SPRING_SECONDS)


func springing() -> bool:
	return _spring != null and _spring.is_running()


## Down from the saddle at `from`, in one hop.
func let_down(from: Vector2) -> void:
	seat = Vector2.ZERO
	if GameState.settings.reduce_motion:
		return
	var down := func(t: float) -> void: seat = from * (1.0 - t) + Vector2(0, -Tomorrow.HOP * sin(PI * t))
	down.call(0.0)
	hero.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).tween_method(down, 0.0, 1.0, Tomorrow.DOWN_S)


## Out of a squash at once, its lean too.
func straighten() -> void:
	if _spring != null:
		_spring.kill()
	squash = Vector2.ONE
	hero.sprite.skew = 0.0


## The sprite at the squash, its feet where they stand at rest: squashed
## about its middle, the feet would sink below the ground.
func _shape() -> void:
	if hero.sprite == null:
		return
	hero.sprite.scale = squash
	hero.sprite.position = Vector2(seat.x, seat.y + Figures.lift(hero.art) + Figures.feet(hero.art) * (1.0 - squash.y))


## The Tin Lantern at the hero's belt, where this frame has it
## (HeroArt.ring), gone while they carry something over their head or lie on
## the ground; its glass lit while its light burns (the LightRig's: in the
## real dark, Lights.LANTERN_DARK), cold by day and in a room by day.
func hold_lantern() -> void:
	if held == null:
		return
	_hold_pail()
	# Down with them when the shader sinks the hero (Wading).
	var sunk := Vector2(0, Wading.sunk(hero.sprite))
	shine.position = sunk
	var ring: Variant = HeroArt.ring(hero.sprite.animation, hero.sprite.frame)
	held.visible = ring != null and hero.carrying == null and (Lights.carried(GameState.pack.items) or Blizzard.flame >= 0.0)
	if held.visible:
		held.show_behind_parent = HeroArt.ring_behind(hero.sprite.animation)
		held.position = ring - HeroArt.LANTERN_RING + sunk
		var lights: LightRig = hero.world.lights if hero.world != null else null
		held_glass.visible = lights != null and is_instance_valid(lights.lantern) and lights.lantern.visible and Blizzard.flame < 0.0
		# Fading in and out with its light.
		if held_glass.visible:
			held_glass.modulate.a = lights.lantern_lit
			if not GameState.settings.reduce_motion:
				held_glass.frame = int(GameClock.played() * 6.0) % HeroArt.LANTERN_FRAMES


## The pail in their hand, where this frame has it (HeroArt.pail): on a night
## of fires from the first one filled (Interaction.pail), and till its throw
## is over.
func _hold_pail() -> void:
	var with: String = hero.world.interaction.pail() if hero.world != null and hero.world.interaction != null else ""
	if with == "" and hero.sprite.animation.begins_with("throw"):
		with = "empty"
	var where := HeroArt.pail(hero.sprite.animation, hero.sprite.frame, with == "full") if with != "" else {}
	pail.visible = not where.is_empty()
	if pail.visible:
		pail.frame = where["frame"]
		pail.position = where["at"]
		pail.scale.x = 1.0
		pail.show_behind_parent = where["behind"]
		if hero.sprite.animation.ends_with("_left"):
			pail.position.x *= -1.0
			pail.scale.x = -1.0


## What ails the hero now: its icon over their head, its colour on them.
func show_ailment() -> void:
	var kinds := hero.ailments.kinds()
	ailment_icon.visible = not kinds.is_empty()
	if ailment_icon.visible:
		ailment_icon.texture = ItemIcons.ailment(kinds[0])
	# The roll's and a hit's blinks tween the alpha alone.
	hero.sprite.modulate = Color(AILING_TINTS.get(hero.ailments.wearing(), Color.WHITE), hero.sprite.modulate.a)


## A ghost behind a hero carried on, one each GHOST_GAP of the way.
func trail() -> void:
	if hero.global_position.distance_to(_ghost_at) >= GHOST_GAP:
		leave_ghost()


## A ghost of the hero's frame now where they stand, fading behind the roll:
## its feet where the hero's are, sorted among the actors as the hero is,
## without the hero's white flash, gone once faded. Not with reduced motion.
func leave_ghost() -> void:
	_ghost_at = hero.global_position
	if GameState.settings.reduce_motion:
		return
	var sprite := hero.sprite
	var ghost := Sprite2D.new()
	ghost.texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	ghost.offset = sprite.position
	ghost.position = hero.position
	ghost.self_modulate = sprite.self_modulate
	ghost.modulate.a = GHOST_ALPHA
	# Lit as the hero is, never dressed in Light relief among the actors.
	ghost.use_parent_material = true
	# It stays put: nothing to smooth between physics ticks.
	ghost.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	hero.get_parent().add_child(ghost)
	var fade := ghost.create_tween()
	fade.tween_property(ghost, "modulate:a", 0.0, GHOST_S)
	fade.tween_callback(ghost.queue_free)
