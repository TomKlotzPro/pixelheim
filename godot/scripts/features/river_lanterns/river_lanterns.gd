class_name RiverLanterns
extends Node2D
## areas: town night +river-lantern*
## The lanterns on the village's river (RiverNight has the hours): from the pond
## down to the wall with the current, set down at the bank as it gets dark, each
## in its own turn, gone out one by one in the small hours, and the hero's
## among them once they have set one down. They block nothing and no rule knows
## of them; nothing is saved but that the hero's is there.

## The current's way, where a lantern's foot goes, in the map's pixels.
const WAY: Array[Vector2] = [Vector2(1068, 508), Vector2(1064, 556), Vector2(1044, 588), Vector2(1004, 599), Vector2(36, 599)]
const MANY := 44
const PACE := 8.0
## How far to a side of it each keeps, and how far off it the bank is.
const SIDE := 5.0
const BANK := -10.0
## They come out of the dark at one end and go into it at the other.
const FADES := 24.0
## Drawn while the river is this near the screen, in pixels.
const NEAR := 24.0

var lanterns: Array[RiverLantern] = []
## The hero's, null until they set it down.
var own: RiverLantern
var _way := Curve2D.new()
var _seconds := 0.0
var _dice := RandomNumberGenerator.new()
var _cart_lit: Sprite2D
var _cart_halo: Sprite2D
var _cart_light: PointLight2D


func _init(view: MapView, handcart: Sprite2D) -> void:
	y_sort_enabled = true
	_dice.seed = hash(RiverNight.META)
	for at in WAY:
		_way.add_point(at)
	var length := _way.get_baked_length()
	var now := RiverNight.now()
	for i in MANY:
		var one := _made(RiverLantern.SHAPES[_dice.randi() % RiverLantern.SHAPES.size()])
		one.start = (i + _dice.randf() * 1.4) * length / MANY
		one.turn = _dice.randf()
		if one.turn < now:
			one.lit = 1.0
			one.age = RiverLantern.DRIFTS
	_cart_lit = WorldArt.sprite(RiverLantern.FAMILY, "handcart", true)
	_cart_lit.material = Lights.unshaded()
	handcart.add_child(_cart_lit)
	var lamp: Array = WorldArt.about(RiverLantern.FAMILY, "handcart")["lamp"]
	var at := handcart.position - WorldArt.foot(RiverLantern.FAMILY, "handcart") + Vector2(lamp[0], lamp[1])
	_cart_halo = LightsLayer.add_halo(view, at, LightsLayer.LAMP_HALO, LightsLayer.LAMP_HALO_PEAK)
	_cart_light = Lights.make(handcart.position, RiverNight.LAMP_REACH, Lights.LAMP, SettlementsLayer.LANTERN_ENERGY, true)
	view.props.add_child(_cart_light)


func _made(shape: String) -> RiverLantern:
	var one := RiverLantern.new(shape, _dice)
	one.side = _dice.randf_range(-SIDE, SIDE)
	one.pace = _dice.randf_range(0.88, 1.12)
	add_child(one)
	lanterns.append(one)
	return one


## The hero's own, from the bank by the handcart; `gone`, some way down already.
func lay(gone := false) -> void:
	own = _made("petals")
	own.start = _way.get_closest_offset(RiverNight.cart_foot()) - _seconds * PACE * own.pace
	own.turn = -1.0
	if gone:
		own.start += 6.0 * MapView.TILE
		own.lit = 1.0
		own.age = RiverLantern.DRIFTS


## The handcart's are lit while there are some on the river.
func light_cart() -> void:
	var on := RiverNight.now() > 0.0
	_cart_lit.visible = on
	_cart_halo.visible = on
	_cart_light.set_meta("unlit", not on)


func _process(delta: float) -> void:
	_seconds += delta
	var share := RiverNight.now()
	var viewport := get_viewport()
	var seen: Rect2 = (viewport.get_canvas_transform().affine_inverse() * viewport.get_visible_rect()).grow(NEAR)
	var length := _way.get_baked_length()
	var still: bool = GameState.settings.reduce_motion
	for one in lanterns:
		one.burn(share > 0.0 and one.turn < share, delta)
		if not one.visible:
			continue
		var far := fposmod(one.start + _seconds * PACE * one.pace, length)
		var at := _way.sample_baked(far)
		if not seen.has_point(global_position + at):
			continue
		at.y += lerpf(BANK, one.side, smoothstep(0.0, RiverLantern.DRIFTS, one.age))
		if not still:
			at.y += roundf(sin(_seconds * 1.7 + one.start) * 0.8)
		one.float_at(at, clampf(minf(far, length - far) / FADES, 0.0, 1.0), still)


## The report's: how many are lit, and the hero's.
func describe() -> String:
	var lit := lanterns.filter(func(one: RiverLantern) -> bool: return one.visible and one != own).size()
	return "%d%s" % [lit, "+1" if own != null and own.visible else ""]
