class_name Sweep
extends Sprite2D
## areas: combat
## What a swung blade leaves in the air (sweep.gdshader): a crescent that goes
## where the drawn blade's tip does and frays into lines behind it, in the
## weapon's own colour. One a blow (`swing`), gone by itself.

const SHADER := preload("res://shaders/sweep.gdshader")
## The picture's side, the shader's SIDE.
const SIDE := 80.0
## How long one lasts, and a finisher's.
const SECONDS := 0.2
const HEAVY_SECONDS := 0.26
## What a finisher's adds to its reach and its breadth.
const HEAVIER := Vector2(4, 3)
## Over the fighters, under the world's words.
const Z := 5
## From a fighter's feet to the middle their blade turns about.
const CHEST := Vector2(0, -13)
## Each drawn blow (FigureArt.BLOWS) by the way faced: where its tip sets off
## and ends about the chest, in degrees from the right, turning up; how much
## of the crescent's width is seen (a blow straight at us is seen edge on); and
## how much of the weapon's reach it goes out to. One to the left is the
## right's, mirrored.
const TURNS: Dictionary[String, Dictionary] = {
	"sword": {"down": [112, 300, 1.0, 1.0], "right": [138, -46, 1.0, 1.0], "up": [40, 166, 1.0, 1.0]},
	"backhand": {"down": [300, 112, 1.0, 1.0], "right": [-52, 140, 1.0, 1.0], "up": [166, 36, 1.0, 1.0]},
	"slam": {"down": [88, 268, 0.45, 0.92], "right": [128, -40, 1.0, 1.0], "up": [-40, 92, 0.6, 0.85]},
}
## How far along it is as the blow lands: a cut lands as the blade passes, a
## leap as it is down.
const LANDS := {"slam": 0.82}
## How far each kind of weapon's tip goes from the chest, and how broad a
## crescent it leaves; a bare hand's.
const TIPS := {
	"sword": Vector2(24, 9), "axe": Vector2(23, 11), "hammer": Vector2(23, 12), "dagger": Vector2(17, 6), "staff": Vector2(18, 7), "wand": Vector2(15, 6),
	"greatsword": Vector2(29, 14), "spear": Vector2(29, 6), "mace": Vector2(22, 12), "rapier": Vector2(25, 4), "scythe": Vector2(24, 12),
}
const HAND := Vector2(12, 4)
## The crescent's paint, light to dark, by its weapon's rarity, and a caster's
## (PIX-226).
const STEEL: Array[Color] = [Color("fdfcf4"), Color("d8d8e4"), Color("b0aec8"), Color("8480a4")]
const FINE: Array[Color] = [Color("f4fbfd"), Color("a9dcf0"), Color("6fa8dc"), Color("4470b4")]
const EPIC: Array[Color] = [Color("fbf4ff"), Color("dcc0f4"), Color("b58ae0"), Color("7f56b0")]
## How much of a weapon's own colour (its item's "tint") its paint takes.
const TINTED := 0.6


## `who` swings `weapon` (its kind, "" for a bare hand) the `way` they face, in
## the drawn `blow`; `heavy`, a finisher's.
static func swing(who: Node2D, blow: String, way: String, weapon: String, paint: Array[Color], heavy := false) -> Sweep:
	var out := Sweep.new()
	var said: Array = TURNS.get(blow, TURNS["sword"])["right" if way == "left" else way]
	var tip: Vector2 = TIPS.get(weapon, HAND) + (HEAVIER if heavy else Vector2.ZERO)
	out.texture = _blank()
	out.scale = Vector2(-SIDE if way == "left" else SIDE, SIDE)
	out.position = CHEST
	# One that goes up the screen passes behind them.
	out.show_behind_parent = way == "up"
	out.z_index = 0 if way == "up" else Z
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("turn", Vector2(said[0], said[1]))
	material.set_shader_parameter("seen", said[2])
	material.set_shader_parameter("lands", LANDS.get(blow, 0.5))
	material.set_shader_parameter("radius", tip.x * float(said[3]))
	material.set_shader_parameter("broad", tip.y)
	for i in 4:
		material.set_shader_parameter(["edge", "light", "body", "deep"][i], Vector3(paint[i].r, paint[i].g, paint[i].b))
	out.material = material
	who.add_child(out)
	var goes := out.create_tween()
	var ages := func(age: float) -> void: material.set_shader_parameter("age", age)
	if GameState.settings.reduce_motion:
		# Whole and still, then gone.
		ages.call(0.3)
		goes.tween_interval(SECONDS)
	else:
		goes.tween_method(ages, 0.0, 1.0, HEAVY_SECONDS if heavy else SECONDS)
	goes.tween_callback(out.queue_free)
	return out


## What a blade of `rarity` leaves, warmed by its item's own `tint`: its hue,
## not how dark it is.
static func paint_of(rarity: String, tint := Color.WHITE) -> Array[Color]:
	var ramp := FINE if rarity == "fine" else EPIC if rarity == "epic" else STEEL
	var most := maxf(tint.r, maxf(tint.g, tint.b))
	var hue := Color.WHITE.lerp(Color(tint.r / most, tint.g / most, tint.b / most), TINTED)
	var out: Array[Color] = [ramp[0]]
	for i in range(1, 4):
		out.append(ramp[i] * hue)
	return out


static var _white: ImageTexture


static func _blank() -> ImageTexture:
	if _white == null:
		var one := Image.create(1, 1, false, Image.FORMAT_RGBA8)
		one.fill(Color.WHITE)
		_white = ImageTexture.create_from_image(one)
	return _white
