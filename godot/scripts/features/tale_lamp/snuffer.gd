class_name Snuffer
extends Node2D
## areas: town story night
## The widow's candle-snuffer: her window opens on the red house's second floor, a
## pole far too long for anybody comes down out of it, misses the lamp twice,
## and has it. It is drawn a whole pixel at a time, since it trembles.

const FAMILY := "tale_lamp"
## The window's upper left pane in the house's picture, and where her hands are
## in it.
const PANE := Vector2(25, 48)
const HANDS := PANE + Vector2(4, 11)
## Seconds: the window open before the pole shows, and where the bell is by then
## (from the lamp's glass; the first is her hands), one after the other.
const WAY := [[1.2, Vector2.INF], [4.4, Vector2(9, -16)], [5.2, Vector2(-9, -7)], [5.9, Vector2(-7, -9)], [6.8, Vector2(8, -6)], [7.5, Vector2(3, -12)], [8.3, Vector2(0, -9)], [8.7, Vector2(0, -2)]]
## The bell on the flame, kept there, and the way home.
const PUT := 8.7
const KEPT := 0.9
const HOME_S := 2.6
const SHUT := 0.5
const SMOKE_S := 2.2

signal out
## Nothing is left of it in the street.
signal gone

var glass: Vector2
var hands: Vector2
## It waits on the lamp to be seen doing it (NightWatch).
var waits := Callable()
var t := 0.0
## Seconds since the flame went, -1 before.
var since := -1.0
var _home := 0.0
var _window: Sprite2D
var _bell: Sprite2D


## At work on the lamp whose glass is at `lamp` (map pixels), the house's picture's corner at `house`.
func _init(house: Vector2, lamp: Vector2) -> void:
	glass = lamp.round()
	hands = house + HANDS
	z_index = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	_window = WorldArt.sprite(FAMILY, "watch")
	_window.position = house + PANE
	_window.material = Lights.unshaded()
	_bell = WorldArt.sprite(FAMILY, "bell")
	_bell.material = Lights.unshaded()
	_bell.modulate = Color(0.78, 0.74, 0.82)
	material = Lights.unshaded()
	add_child(_window)
	add_child(_bell)


func _ready() -> void:
	Sound.play("door", true, 1.5, -12.0)
	advance(0.0)


func _process(delta: float) -> void:
	advance(delta)


func advance(delta: float) -> void:
	t += delta
	if since >= 0.0:
		since += delta
		if since > KEPT and not (waits.is_valid() and _home == 0.0 and waits.call()):
			_home += delta
	elif t >= PUT:
		since = 0.0
		Sound.play("douse", true, 1.2, -10.0)
		out.emit()
	if _home > HOME_S + SHUT:
		gone.emit()
		queue_free()
		return
	_window.texture = WorldArt.texture(FAMILY, "watch", int(t * 2.5) % 2)
	_window.modulate = Color(0.9, 0.86, 0.9, clampf((HOME_S + SHUT - _home) / SHUT, 0.0, 1.0))
	_bell.visible = _reach() > 0.0
	_bell.position = tip()
	queue_redraw()


## How much of the pole is out, 0 to 1.
func _reach() -> float:
	return clampf((t - float(WAY[0][0])) / 0.4, 0.0, 1.0) * float(_home < HOME_S)


## Where the bell's ring is: on its way through WAY, shaking with the length of it.
func tip() -> Vector2:
	var at := hands
	if since >= 0.0:
		at = (glass + (WAY[-1][1] as Vector2)).lerp(hands, smoothstep(0.0, HOME_S, _home))
	else:
		for i in range(1, WAY.size()):
			if t < float(WAY[i][0]):
				at = _spot(i - 1).lerp(_spot(i), smoothstep(float(WAY[i - 1][0]), float(WAY[i][0]), t))
				break
	if since < 0.0 and t > float(WAY[0][0]) and not GameState.settings.reduce_motion:
		var far := at.distance_to(hands) / glass.distance_to(hands)
		at += Vector2(sin(t * 17.0) * 1.6, cos(t * 13.0) * 1.1) * far
	return at.round()


func _spot(i: int) -> Vector2:
	return hands if i == 0 else glass + (WAY[i][1] as Vector2)


func _draw() -> void:
	if _reach() > 0.0:
		_pole(hands, tip() + Vector2(0, -8))
	if since >= 0.0 and since < SMOKE_S:
		for i in 9:
			var up := since * 11.0 - i * 2.0
			if up > 0.0:
				var at := (glass + Vector2(sin(up * 0.35 + i) * 2.0, -up)).round()
				draw_rect(Rect2(at, Vector2.ONE), Color(0.78, 0.78, 0.86, 0.7 * (1.0 - since / SMOKE_S)))


## Two pixels of ash wood and their dark side; it sags under its own length.
func _pole(from: Vector2, to: Vector2) -> void:
	var along := int(maxf(absf(to.x - from.x), absf(to.y - from.y)))
	var steep := absf(to.y - from.y) > absf(to.x - from.x)
	var over := Vector2.RIGHT if steep else Vector2.DOWN
	for i in along + 1:
		var part := float(i) / maxf(along, 1)
		var at := (from.lerp(to, part) + Vector2(0, sin(part * PI) * along * 0.04)).round()
		draw_rect(Rect2(at - over, over * 4.0 + Vector2(over.y, over.x)), Color("2e2036"))
	for i in along + 1:
		var part := float(i) / maxf(along, 1)
		var at := (from.lerp(to, part) + Vector2(0, sin(part * PI) * along * 0.04)).round()
		draw_rect(Rect2(at, Vector2.ONE), Color("d0a273"))
		draw_rect(Rect2(at + over, Vector2.ONE), Color("946446"))
