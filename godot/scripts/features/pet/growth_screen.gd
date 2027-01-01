class_name GrowthScreen
extends Screen
## areas: combat town field dungeon rooms
## The hero's animal growing into its next age (Pet.grow). The world falls dark
## and still; the animal comes forward, shakes itself and goes to light; the body
## it had and the one it is to have stand there turn about, faster and faster;
## then the light gives, a paper sun opens, and the new one is there, cut out of
## card as the hero is at a new rank (RankupScreen, whose sheet this one draws
## from), with what it is now and what it has learnt. E hurries it that far, then
## leaves; Esc leaves at once: it has grown all the same. With Reduce motion the
## one fades into the other, once, and nothing flies; with the flashes off the
## two change places no faster than they began.

## The art drawn so many pixels of the canvas to its own, twice the world's; less
## where the new one is so tall that its top would come over this line.
const CLOSE := 6.0
const TOPMOST := 24.0
## The middle of its sun, which the new one stands in the middle of.
const HEART := Vector2(639, 288)
## The lowest its feet come, over the ribbon; a tall one rises out of its sun.
const STANDS := 438.0
const HUSH := 0.86
## How long it takes: the dark and its coming forward, shaking itself, going to
## light, each of its bodies turn about, its colours coming back, and from there
## to its name; then how long it stands before it leaves by itself.
const COMES_S := 0.6
const SHAKES_S := 0.65
const WHITENS_S := 0.35
const TURNS := [0.36, 0.32, 0.28, 0.24, 0.2, 0.17, 0.14, 0.12, 0.1, 0.09, 0.08, 0.07, 0.07, 0.07, 0.07]
const COLOURS_S := 0.55
const NAMED_AFTER := 0.4
const HOLD_AFTER := 6.0
const LIGHT := Color("ffd27a")
const CREAM := Color("fff6df")
## The strip its new trick is written on: its middle and its height, in the art's pixels.
const SLIP := Vector2(213, 192)
const SLIP_TALL := 25.0

var pet: Pet
## What it is and is to be.
var from := 0
var to := 0
var grown := false
## Where both its bodies stand, and how close they are drawn.
var feet := HEART
var near := CLOSE
var shade: ColorRect
var glow: TextureRect
var sun: TextureRect
var words: Control
## The light coming in to it (none with Reduce motion).
var motes: CPUParticles2D
## Its two bodies, the one it had and the new.
var bodies: Array[AnimatedSprite2D] = []
var _art: BookSheet
var _tween: Tween
var _left := INF


static func of(whose: Pet, next: int) -> GrowthScreen:
	var out := GrowthScreen.new()
	out.pet = whose
	out.from = whose.age
	out.to = next
	return out


func _eases_in() -> bool:
	return false


func _is_scene() -> bool:
	return true


func _open() -> void:
	layer = 6
	var still: bool = GameState.settings.reduce_motion
	_art = BookSheet.of("rankup")
	_show_floats(false)
	shade = ColorRect.new()
	shade.position = -offset
	shade.size = Touch.view_size(self)
	add_child(shade)
	glow = TextureRect.new()
	glow.texture = Lights.soft()
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.material = Lights.glow()
	add_child(glow)
	var behind := Control.new()
	behind.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(behind)
	sun = _art.lay(behind, "rankup/sun_3")
	sun.position.y += HEART.y - RankupScreen.HEART.y * Book.PX
	sun.hide()
	for age: int in [from, to]:
		bodies.append(_body(age))
	bodies[1].hide()
	var frames := bodies[1].sprite_frames
	var tall := -Ink.crown(frames, [bodies[1].animation], bodies[1].offset)
	# Nor does it leap off the screen, pleased with itself.
	var leaps := -Ink.crown(frames, [Figures.pick(frames, "joy", "right")], bodies[1].offset)
	near = minf(CLOSE, floorf(minf((STANDS - TOPMOST) / (tall + FigureArt.GROUND), STANDS / (leaps + FigureArt.GROUND))))
	feet.y = minf(feet.y + tall * near / 2.0, STANDS - FigureArt.GROUND * near)
	# Nor does it leap off the screen for joy.
	near = minf(near, floorf(-feet.y / Ink.crown(bodies[1].sprite_frames, [Figures.pick(bodies[1].sprite_frames, "joy", "right")], bodies[1].offset)))
	for body in bodies:
		body.position = feet
		body.scale = Vector2.ONE * near
	words = Control.new()
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(words)
	_put_hud_aside()
	pet.hide()
	_shine(0.0)
	_tween = create_tween()
	if still:
		_dark(1.0)
		_tween.tween_interval(0.5)
		_tween.tween_callback(bodies[1].show)
		_tween.tween_method(_fade, 0.0, 1.0, 0.8)
		_tween.tween_callback(_give)
		return
	var stood := pet.get_global_transform_with_canvas()
	Sound.play("quest_taken", false, 0.8)
	_tween.tween_method(_dark, 0.0, 1.0, COMES_S)
	_tween.parallel().tween_method(func(way: float) -> void:
		bodies[0].position = (stood.origin - offset).lerp(feet, way)
		bodies[0].scale = Vector2.ONE * lerpf(stood.get_scale().x, near, way), 0.0, 1.0, COMES_S).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	for shake in 9:
		_tween.tween_property(bodies[0], "position:x", feet.x + (0.0 if shake == 8 else near if shake % 2 == 0 else -near), SHAKES_S / 9.0)
	_tween.tween_callback(_motes)
	_tween.tween_method(_white, 0.0, 1.0, WHITENS_S)
	var whole := 0.0
	for turn in TURNS.size():
		var long: float = TURNS[turn] if GameState.settings.flashes else TURNS[0]
		if not GameState.settings.flashes and turn > 5:
			break
		_tween.tween_callback(_turn_about.bind(turn))
		_tween.tween_method(_shine, whole, whole + 1.0 / TURNS.size(), long)
		whole += 1.0 / TURNS.size()
	_tween.tween_callback(_give)


func _process(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		close()


# ---- its two bodies ---------------------------------------------------------------------

## It as it is drawn at `age`, its feet where it stands, a shadow of card under it.
func _body(age: int) -> AnimatedSprite2D:
	var coat: String = Pets.kept(GameState.settlement, pet.id)["coat"]
	var art := Pets.sheet(pet.id, age, coat)
	var out := AnimatedSprite2D.new()
	out.sprite_frames = Figures.frames(art)
	out.offset.y = Figures.lift(art)
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://shaders/growing.gdshader")
	out.material = paint
	add_child(out)
	out.play(Figures.pick(out.sprite_frames, "idle", "right"))
	Pet.script_of(pet.id).adorn(out, age, coat)
	return out


func _white(much: float) -> void:
	for body in bodies:
		(body.material as ShaderMaterial).set_shader_parameter("white", much)


## The one before the other, each a breath shorter, a small high note with it.
func _turn_about(turn: int) -> void:
	bodies[0].visible = turn % 2 == 1
	bodies[1].visible = turn % 2 == 0
	Sound.play("crystal", false, 0.8 + 0.05 * turn, -16.0)


func _fade(way: float) -> void:
	bodies[0].modulate.a = 1.0 - way
	bodies[1].modulate.a = way


# ---- the light ----------------------------------------------------------------------------

func _dark(way: float) -> void:
	shade.color = Color(0.03, 0.02, 0.06, DesktopLook.veil(HUSH, DesktopLook.linear) * way)


## The light it stands in, wider and brighter as it comes.
func _shine(way: float) -> void:
	var wide := lerpf(260.0, 620.0, way)
	glow.size = Vector2(wide, wide * 0.8)
	glow.position = HEART - glow.size / 2.0
	glow.modulate = Color(LIGHT, 0.1 + 0.3 * way)


## Motes of the light, in to it from all round.
func _motes() -> void:
	motes = CPUParticles2D.new()
	motes.amount = 44
	motes.lifetime = 0.9
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE_SURFACE
	motes.emission_sphere_radius = 300.0
	motes.position = HEART
	motes.gravity = Vector2.ZERO
	motes.spread = 0.0
	motes.initial_velocity_min = 0.0
	motes.initial_velocity_max = 0.0
	motes.radial_accel_min = -900.0
	motes.radial_accel_max = -620.0
	motes.scale_amount_min = Book.PX
	motes.scale_amount_max = Book.PX * 2
	motes.color_ramp = Motes.fading(LIGHT)
	add_child(motes)
	move_child(motes, bodies[0].get_index())


## The light gives: the new one, in white, then in its colours on its sun.
func _give() -> void:
	if grown:
		return
	grown = true
	_tween.kill()
	pet.wear(to)
	pet.hp = pet.most()
	Sound.play("ascend_flare")
	bodies[0].hide()
	bodies[1].show()
	bodies[1].modulate.a = 1.0
	(bodies[1].material as ShaderMaterial).set_shader_parameter("card", CREAM)
	_dark(1.0)
	_shine(1.0)
	sun.show()
	if motes != null:
		motes.emitting = false
	_tween = create_tween()
	if GameState.settings.reduce_motion:
		_white(0.0)
		_tween.tween_callback(_named)
		return
	_white(1.0)
	_burst()
	sun.texture = _art.picture("rankup/sun_1")
	for size: int in [2, 3]:
		_tween.tween_interval(RankupScreen.SUN_S)
		_tween.tween_callback(func() -> void: sun.texture = _art.picture("rankup/sun_%d" % size))
	_tween.parallel().tween_method(_white, 1.0, 0.0, COLOURS_S).set_ease(Tween.EASE_IN)
	# Its joy ends with its back to them: round again.
	_tween.tween_callback(func() -> void:
		bodies[1].play(Figures.pick(bodies[1].sprite_frames, "joy", "right"))
		bodies[1].animation_finished.connect(bodies[1].play.bind(Figures.pick(bodies[1].sprite_frames, "idle", "right")), CONNECT_ONE_SHOT))
	_tween.tween_interval(NAMED_AFTER)
	_tween.tween_callback(_named)


func _burst() -> void:
	var sparks := Motes.burst(46, 0.9, 180.0, Vector2(300, 680), Vector2(0, 300))
	sparks.position = HEART
	sparks.scale_amount_min = Book.PX
	sparks.scale_amount_max = Book.PX * 2
	sparks.color_ramp = Motes.fading(LIGHT)
	add_child(sparks)
	sparks.finished.connect(sparks.queue_free)
	sparks.restart()


# ---- what it is now -------------------------------------------------------------------------

## Its new name for what it is on the ribbon, whose it is under it, and what it
## has learnt on a strip of paper.
func _named() -> void:
	var said: String = Pets.kind(pet.id)["ages"][to]
	var mark: Dictionary = _art.marks["ribbon"]
	var px := Book.fitting(said, (mark["halves"][-1] - 12.0) * 2.0 * Book.PX, [mark["size"], 32, 28, 24, 20], true)
	var needs := Book.wide(said, px, true) / Book.PX / 2.0 + 12.0
	var half: float = mark["halves"].filter(func(one: float) -> bool: return one >= needs)[0]
	_art.stamp(words, "rankup/ribbon_%d" % int(half), mark["at"])
	BookSheet.say(words, said, Vector2(213, mark["middle"]), px, CREAM, true, "center")
	var who := Text.t("%s, level %d") % [pet.called, Pets.level(GameState.settlement, pet.id)]
	var tag: Dictionary = _art.marks["tag"]
	var room: float = roundf(Book.wide(who, 18) / Book.PX) + 2.0 * tag["pad"]
	_art.stretch(words, "rankup/tag", Vector2(213.0 - floorf(room / 2.0), tag["box"][1]), room + 3.0)
	BookSheet.say(words, who, Vector2(213, tag["middle"]), 18, UiStyle.INK, false, "center")
	var tricks := Pets.tricks(pet.id, to)
	if tricks.size() > to:
		_learnt(tricks[to])
	words.modulate.a = 1.0
	if not GameState.settings.reduce_motion:
		words.modulate.a = 0.0
		words.create_tween().tween_property(words, "modulate:a", 1.0, 0.25)
	UiStyle.refooted(self, null, "{key:interact}  onward")
	_left = HOLD_AFTER


func _learnt(trick: Dictionary) -> void:
	var name := Text.t("New trick: %s") % trick["name"]
	var px := 20
	var wide := maxf(Book.wide(name, px, true), Book.wide(trick["does"], 18)) / Book.PX + 20.0
	_art.stretch(words, "shared/slip", SLIP - Vector2(floorf(wide / 2.0), 0.0), wide, SLIP_TALL + 6.0)
	BookSheet.say(words, name, SLIP + Vector2(0, 8), px, UiStyle.LAMP, true, "center")
	BookSheet.say(words, trick["does"], SLIP + Vector2(0, 18), 18, UiStyle.INK, false, "center")


# ---- the hand on it ---------------------------------------------------------------------------

func _command(event: InputEvent) -> Callable:
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or event.is_action_pressed("attack"):
		return close if _left < INF else hurry
	return Callable()


## On to what it is now.
func hurry() -> void:
	if grown:
		_tween.custom_step(10.0)
	else:
		_give()


func close() -> void:
	if not grown:
		_give()
	_tween.kill()
	pet.show()
	super.close()
	pet.glad()
