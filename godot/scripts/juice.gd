class_name Juice
## areas: combat
## How a fight feels (PIX-226): a pure-white flash when a blow lands, a
## death that dissolves pixel by pixel into embers, a squash and stretch on
## the hero, and a slash's arc trailing every swing in the weapon's colour.
## Pure helpers and constants; the fighters and the world call them.

const FIGHTER_SHADER := preload("res://shaders/fighter.gdshader")
## How long a hit's flash and a death's dissolve take.
const FLASH_SECONDS := 0.1
const KILL_FLASH_SECONDS := 0.18
const DISSOLVE_SECONDS := 0.45
## The hero's flash leaves texels darker than this as they are (PIX-497):
## Shade's outline, (4, 4, 4) of 255, so the hero keeps their shape under a
## bite's spark where a foe goes white whole.
const HERO_KEEP := 0.05
## The hero's shapes: setting off (taller, with the walk's first frame, the
## rise off the back foot: PIX-243), settling when the walk stops (a little
## wider, the weight coming down onto both feet), landing a roll (wider), a
## swing (wound up), each springing back to rest.
const SET_OFF := Vector2(0.9, 1.1)
const SETTLE := Vector2(1.08, 0.92)
const LAND := Vector2(1.18, 0.84)
const SWING := Vector2(1.12, 0.9)
## Tucking into a roll (PIX-583): low and wide for a blink, then the roll.
const TUCK := Vector2(1.2, 0.8)
## A foe hitting the ground under the blow that kills it (PIX-583), and how
## many times a blow's shove that blow carries its body.
const DROP := Vector2(1.25, 0.75)
const FELL := 1.5
## The chain's three blows (PIX-693), each its shape and its lean (the
## sprite's skew, toward the way faced): wound one way, back the other, then
## drawn up tall for the finisher, which comes down wide.
const CHAIN: Array[Array] = [[SWING, 0.16], [Vector2(1.06, 0.94), -0.2], [Vector2(0.84, 1.18), -0.3]]
const SPRING_SECONDS := 0.16
## How far below a sprite's centre its feet stand (Shade's 32px frames: a
## standing hero's feet end at row 23, 7 below the middle; a step reaches a
## row lower): a squash keeps them on the ground. It was 16, from older 64px
## frames, so every squash lifted the feet off the ground or sank them in.
const FEET := 7.0
## The slash's arc: how far ahead of the hero, how long it lingers, and its
## colour by the weapon in hand (a staff's arcane, a blade's by its rarity).
const SLASH_REACH := 13.0
const SLASH_SECONDS := 0.14
## How far a chain's blow carries its arc across, either side (PIX-693).
const SWEEP := 4.0
## Over the fighters, under the world's words.
const SLASH_Z := 5
const STEEL := Color(0.86, 0.93, 1.0)
const ARCANE := Color(0.72, 0.56, 1.0)


## A blow's weight (PIX-583), one scale for all it sets off: the hit stop
## (three frames of sixty for a solid blow, four for a crit, six for a kill,
## none for one turned aside: the stop ends on the first frame past its time,
## so each stands mid-frame, clear of a frame's edge), the shove
## (stop_seconds, shove) and what the camera does. A blow the hero takes is
## heavy from this share of their health: only then does the camera shake,
## along the blow.
const STOP := 0.045
const CRIT_STOP := 0.06
## A finisher's or a counter-blow's (PIX-693): five frames.
const HEAVY_STOP := 0.078
const KILL_STOP := 0.095
const HEAVY := 0.15
const HEAVY_SHAKE := 4.0
const HEAVY_SHAKE_S := 0.2


## How long the world holds its breath for a blow on a foe.
static func stop_seconds(crit: bool, fell: bool, blocked := false, heavy := false) -> float:
	if fell:
		return KILL_STOP
	if blocked:
		return 0.0
	return HEAVY_STOP if heavy else CRIT_STOP if crit else STOP


## The share of a foe's shove a blow gives: half turned aside, half as much
## again for a crit. A crit's 9 px is PIX-377's ceiling: more throws a foe
## out of its bite.
static func shove(crit: bool, blocked := false) -> float:
	if blocked:
		return 0.5
	return 1.5 if crit else 1.0


## Whether losing `lost` of `max_hp` is a heavy blow to the hero.
static func heavy(lost: int, max_hp: int) -> bool:
	return lost >= HEAVY * max_hp


## A fighter's own copy of the flash-and-dissolve material, outlined in
## `outline` (the week's legend's gold, PIX-678) or not at all.
static func fighter_material(keep := 0.0, outline := Color.TRANSPARENT) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = FIGHTER_SHADER
	material.set_shader_parameter("keep", keep)
	material.set_shader_parameter("outline", outline)
	return material


## Flashes `sprite` pure white and back over `seconds`; not with reduced
## motion (PIX-583: the option promised no flashes, and a blow still flashed).
static func flash(sprite: CanvasItem, seconds := FLASH_SECONDS) -> void:
	var material := sprite.material as ShaderMaterial
	if material == null or GameState.settings.reduce_motion:
		return
	material.set_shader_parameter("flash", 1.0)
	sprite.create_tween().tween_method(_setter(material, "flash"), 1.0, 0.0, seconds)


## Dissolves `sprite` into embers of `color` over `seconds`; the tween, to
## chain what follows.
static func dissolve(sprite: CanvasItem, color: Color, seconds := DISSOLVE_SECONDS) -> Tween:
	var material := sprite.material as ShaderMaterial
	var tween := sprite.create_tween()
	if material == null:
		tween.tween_property(sprite, "modulate:a", 0.0, seconds)
		return tween
	material.set_shader_parameter("ember", color)
	tween.tween_method(_setter(material, "dissolve"), 0.0, 1.0, seconds).set_ease(Tween.EASE_IN)
	return tween


## Sets `material`'s `parameter`: tweened through set_shader_parameter, as a
## fresh material doesn't answer to its shader_parameter/ paths until its
## property list has been read.
static func _setter(material: ShaderMaterial, parameter: String) -> Callable:
	return func(value: float) -> void: material.set_shader_parameter(parameter, value)


## What a fallen foe leaves as it goes: embers from the undead and the
## fireborn, dust from the rest.
static func remains_color(family: String) -> Color:
	match family:
		"undead":
			return Color(0.62, 0.86, 1.0)
		"fireborn":
			return Color(1.0, 0.55, 0.2)
	return Color(0.86, 0.78, 0.6)


## The slash's colour for the weapon in hand: a staff's arcane, a blade
## white steel, gold for fine and violet for epic.
static func slash_color(attack: String, rarity: String) -> Color:
	if attack == "staff":
		return ARCANE
	match rarity:
		"fine":
			return UiStyle.FINE
		"epic":
			return UiStyle.EPIC
	return STEEL


static var _arcs := {}


## A crescent of pixels sweeping across the way the hero faces (drawn facing
## down: the caller turns it by quarter turns, so the pixels stay square).
## Four pixels thick in the middle of the sweep and tapering to its tips
## (PIX-583: under three it was a hairline at play zoom, lost on sand).
## `heavy`, the finisher's (PIX-693): half as big again and thicker, on the
## same pixels.
static func arc(heavy := false) -> Texture2D:
	if not _arcs.has(heavy):
		var size := Vector2i(36, 19) if heavy else Vector2i(24, 14)
		var near := 14.0 if heavy else 12.0
		var most := 6.4 if heavy else 4.2
		var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
		var middle := Vector2(size.x / 2.0, -4.0)
		for y in size.y:
			for x in size.x:
				var reach := (Vector2(x + 0.5, y + 0.5) - middle).length()
				# A band between two radii, thickest in the middle of the sweep.
				var thick := most - absf(x + 0.5 - size.x / 2.0) / size.x * 7.0
				if reach > near and reach < near + thick:
					image.set_pixel(x, y, Color(1, 1, 1, 1.0 if reach < near + thick - 1.0 else 0.55))
		_arcs[heavy] = ImageTexture.create_from_image(image)
	return _arcs[heavy]


## The quarter turn that points the arc (drawn facing down) along `facing`.
static func arc_turn(facing: Vector2) -> float:
	if facing == Vector2.UP:
		return PI
	if facing == Vector2.LEFT:
		return PI / 2.0
	if facing == Vector2.RIGHT:
		return -PI / 2.0
	return 0.0


## A frightened foe's cue (PIX-251): its "!" in a pale, cold blue instead
## of the charge's red, and a drop of sweat beside its head.
const FRIGHT_INK := Color("5f86b0")
const SWEAT := Color("a9dcff")
const SWEAT_RIM := Color("23395a")
## The drop, a pixel per letter: o its rim, s the sweat, w the glint.
const DROP_ROWS: Array[String] = ["..o..", ".oso.", "ossso", "oswso", "ossso", ".ooo."]

static var _drop: Texture2D


## The drop of sweat at 1x, so its pixels are the art's.
static func sweat_drop() -> Texture2D:
	if _drop == null:
		var image := Image.create(DROP_ROWS[0].length(), DROP_ROWS.size(), false, Image.FORMAT_RGBA8)
		var inks := {"o": SWEAT_RIM, "s": SWEAT, "w": Color.WHITE}
		for y in DROP_ROWS.size():
			for x in DROP_ROWS[y].length():
				var ink: String = DROP_ROWS[y][x]
				if inks.has(ink):
					image.set_pixel(x, y, inks[ink])
		_drop = ImageTexture.create_from_image(image)
	return _drop
