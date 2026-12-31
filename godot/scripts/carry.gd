class_name Carry
extends Control
## areas: screen
## What the mouse or a finger carries over a page of the courier's book: a
## thing's picture, lifted off the paper with its shadow left on it, on the
## art's whole pixels. The page hands it the events of the controls things lie
## on (`took`) and says what lies under the hand, in the art's pixels: its
## "id", its "picture", "at" the middle of where it lies, "over" the part of
## the page it may be let go on, "lights" the place there, "lifted" what
## carrying it off does, and "lands" what letting it go there does, which
## answers where its picture comes to rest. Pressed on its picture a thing
## lifts at once; by its words, only once they are drawn aside, so a list
## still runs under a finger. A press let go where it was is a click, which is
## the page's own; one let go anywhere else glides home.

## What is aloft, or whether it would land, changed: what shows it is drawn
## again.
signal changed

## How high over the paper, and over a finger that would hide it.
const LIFTED := 2.0
const OVER_FINGER := 12.0
## How far the hand goes before a press is no click, and how far aside before
## a thing's words lift its picture.
const STARTS := 2.0
const ASIDE := 6.0
const HOME_S := 0.18
const LANDS_S := 0.1
## How much is left to see of what a picture was lifted from.
const PALE := 0.4
const SHADOW := Color(0, 0, 0, 0.28)

## The thing off the page until it's back on it, {} for none, and whether it
## would land if let go now.
var aloft := {}
var over := false
## Whether it was let go where it goes, its picture on its way there.
var landing := false
## What the press took hold of, where, and how far the picture's middle is
## from the hand.
var _thing := {}
var _pressed := Vector2.ZERO
var _hand := Vector2.ZERO
var _grip := Vector2.ZERO
var _going := false
var _picture: Control
var _glide: Tween


func _init() -> void:
	name = "in_hand"
	size = Touch.DESIGN
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Whether `id` is off the page, in the hand or on its way out of it.
func holds(id: String) -> bool:
	return aloft.get("id", "") == id


## Whether the hand is carrying something: the page takes no key meanwhile.
func going() -> bool:
	return _going


## `event`, on a control with its corner at `corner` on the page; `finds` says
## what lies under the hand, {} for nothing that can be taken. True when it was
## the carry's; else a click, or a list being run.
func took(event: InputEvent, corner: Vector2, finds: Callable) -> bool:
	var mouse := event as InputEventMouse
	if mouse == null:
		return false
	_hand = (corner + mouse.position) / Book.PX
	var click := event as InputEventMouseButton
	if click != null and click.button_index != MOUSE_BUTTON_LEFT:
		return _going
	if click != null and click.pressed:
		_settle()
		_thing = finds.call(_hand)
		_pressed = _hand
		if not _thing.is_empty():
			var off := (_hand - (_thing["at"] as Vector2)).abs()
			if maxf(off.x, off.y) <= 9.0:
				_lift()
		return false
	# A move without its button: it was let go outside the window.
	if click != null or not mouse.button_mask & MOUSE_BUTTON_MASK_LEFT:
		return _let_go()
	return not _thing.is_empty() and _follow()


## Put back where it was, let go of or not (Esc, or the page closing).
func put_back() -> void:
	_going = false
	_thing = {}
	over = false
	if not aloft.is_empty():
		changed.emit()
		_glide_to(aloft["at"], HOME_S)


func _lift() -> void:
	aloft = _thing
	landing = false
	_grip = (aloft["at"] as Vector2) - _pressed
	_picture = Control.new()
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var high := OVER_FINGER if Touch.enabled() else LIFTED
	var shadow := GoodsPage.icon(aloft["picture"], 1, 1)
	shadow.modulate = SHADOW
	_picture.add_child(shadow)
	_picture.add_child(GoodsPage.icon(aloft["picture"], 0, -high))
	add_child(_picture)
	_lay()
	changed.emit()


func _follow() -> bool:
	var by := _hand - _pressed
	if aloft.is_empty():
		if absf(by.x) < ASIDE or absf(by.x) <= absf(by.y):
			return false
		_lift()
		# Taken by its words, the picture comes to the hand.
		if GameState.settings.reduce_motion:
			_grip = Vector2.ZERO
		else:
			_picture.create_tween().tween_property(self, "_grip", Vector2.ZERO, LANDS_S)
	if not _going:
		if by.length() < STARTS:
			return true
		_going = true
		(aloft["lifted"] as Callable).call()
	_lay()
	var was := over
	over = (aloft["over"] as Rect2).has_point(_hand)
	if over != was:
		changed.emit()
	return true


func _process(_delta: float) -> void:
	if _going:
		_lay()


func _lay() -> void:
	if is_instance_valid(_picture):
		_picture.position = (_hand + _grip).round() * Book.PX


func _let_go() -> bool:
	var went := _going
	if not went or not over:
		if went:
			put_back()
		else:
			_thing = {}
			_settle()
		return went
	_going = false
	_thing = {}
	over = false
	landing = true
	_glide_to((aloft["lands"] as Callable).call(), LANDS_S)
	return true


func _glide_to(to: Vector2, seconds: float) -> void:
	if GameState.settings.reduce_motion or not is_instance_valid(_picture):
		_settle()
		return
	var from := _picture.position / Book.PX
	_glide = create_tween()
	_glide.tween_method(func(share: float) -> void: _picture.position = from.lerp(to, share).round() * Book.PX, 0.0, 1.0, seconds).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	_glide.tween_callback(_settle)


## On the page again: nothing is aloft.
func _settle() -> void:
	if _glide != null:
		_glide.kill()
		_glide = null
	Layout.clear(self)
	_picture = null
	if not aloft.is_empty():
		aloft = {}
		changed.emit()
