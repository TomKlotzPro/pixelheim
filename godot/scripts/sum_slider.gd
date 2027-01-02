class_name SumSlider
extends Control
## areas: screen
## A sum chosen on a page of the courier's book: a ruled line, and a coin that
## slides along it from 1 to all there is. The mouse or a finger leaves the
## coin where it likes, a key's press takes it a step on (`stepped`, a tenth of
## it all or so); the page writes the sum beside it each time it `moved`.

signal moved(sum: int)

## Its two pieces (tools/ledgers/options.py), and how tall a place a finger has
## to find the line in, in the art's pixels.
const LINE := "ledger/line"
const COIN := "ledger/slid_coin"
const TALL := 18
const SLIDES_S := 0.08

var sum := 0
var most := 0
## The line's ends on its picture, and the middle of the coin.
var _track: Array
var _middle: Array
var _coin: TextureRect
var _slide: Tween


func _init() -> void:
	var pieces: Dictionary = Book.doc("ledger/ledger")["pieces"]
	_track = pieces["line"]["track"]
	_middle = pieces["slid_coin"]["middle"]
	var line := Book.drawn(Book.texture(LINE), Vector2(0, (TALL - int(pieces["line"]["size"][1])) / 2))
	_track = [_track[0], _track[1], line.position.y / Book.PX + float(_track[2])]
	_coin = Book.drawn(Book.texture(COIN), Vector2.ZERO)
	_coin.position.y = (float(_track[2]) - float(_middle[1])) * Book.PX
	add_child(line)
	add_child(_coin)
	size = Vector2(line.size.x, TALL * Book.PX)
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


## The coin where `of` lies of `all`: it slides there, but under a hand, with
## Reduce motion or for another line's worth.
func show_sum(of: int, all: int) -> void:
	var glides := all == most and of != sum and is_visible_in_tree() and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not GameState.settings.reduce_motion
	sum = of
	most = all
	var to := lerpf(_track[0], _track[1], float(sum) / maxi(1, most))
	if _slide != null:
		_slide.kill()
	if not glides:
		_lay(to)
		return
	_slide = create_tween()
	_slide.tween_method(_lay, _coin.position.x / Book.PX + float(_middle[0]), to, SLIDES_S)


## The coin's middle at `x`, on the art's whole pixels.
func _lay(x: float) -> void:
	_coin.position.x = (roundf(x) - float(_middle[0])) * Book.PX


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	var drag := event as InputEventMouseMotion
	if (click == null or click.button_index != MOUSE_BUTTON_LEFT or not click.pressed) and (drag == null or not drag.button_mask & MOUSE_BUTTON_MASK_LEFT):
		return
	accept_event()
	moved.emit(dropped(inverse_lerp(_track[0], _track[1], (event as InputEventMouse).position.x / Book.PX), most))


## The sum a coin left `share` of the way along is, to a fine number of them.
static func dropped(share: float, all: int) -> int:
	return all if share >= 1.0 else clampi(snappedi(share * all, fine(all / 100.0)), 1, all)


## Half of `all`, as round as a coin left there would make it.
static func half(all: int) -> int:
	return dropped(0.5, all) if all > 0 else 0


## The sum one press `way` (-1 or 1) takes `from` to: a tenth of `all`, or the
## fine number nearest it, and under the first of those by the fine numbers
## themselves, or 100 of 20,000 would be out of the keys' reach.
static func stepped(from: int, way: int, all: int) -> int:
	var by := fine(all / 10.0)
	if from > by or (from == by and way > 0):
		return clampi((from / by + 1 if way > 0 else ceili(from / float(by)) - 1) * by, 1, all)
	var to := 1
	while (to <= from) if way > 0 else (_after(to) < from):
		to = _after(to)
	return clampi(to, 1, all)


## The one of 1, 2, 5, 10, 20, 50, 100... that `about` is nearest.
static func fine(about: float) -> int:
	var out := 1
	while out * _after(out) < about * about:
		out = _after(out)
	return out


static func _after(number: int) -> int:
	return number / 2 * 5 if str(number).begins_with("2") else number * 2
