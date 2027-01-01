class_name NameScene
extends TourScene
## areas: town story
## What the mayor hands over with a name (Standing): he has it in his hand while he
## says it, and it goes over to the hero's, everybody looking. RevealScreen puts it
## on the square as its stop opens and takes it away as the tour goes; from then on
## it hangs at the hero's home (interiors.json's `named`).

## From somebody's feet to what they hold out, and how it goes from one to the other.
## (a wide one further off, or the ledger hid whoever held it).
const HAND := Vector2(11, -5)
const WIDE := 20.0
const GIVEN_S := 1.0
const RISE := 12.0

var _thing: Sprite2D
var _art := ""
var _hand := HAND


func _init(of: World, step: int) -> void:
	super(of, Standing.at("hero"))
	_art = "named_" + String(Standing.all()[step]["art"])


func _ready() -> void:
	_thing = WorldArt.sprite("things", _art)
	_hand.x += maxf(0.0, WorldArt.size("things", _art).x - WIDE)
	_thing.position = Standing.at("mayor") + _hand
	# Before both of them, whichever way it goes.
	_thing.z_index = 6
	add_child(_thing)


func give() -> void:
	_begin()
	_look(middle)
	var from := _thing.position
	_now.tween_method(func(way: float) -> void:
		_thing.position = (from.lerp(middle + _hand, way) - Vector2(0, sin(way * PI) * RISE)).round(), 0.0, 1.0, seconds(GIVEN_S)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
