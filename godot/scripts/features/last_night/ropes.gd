class_name MusterRopes
extends Node2D
## areas: story night combat town
## What holds Fafnyr (Muster): a line from each banner that has played its part to his
## collar, pulled tight, and the collar's rivets still to strike, the next of them lit.

const ROPE := [Color("d9b779"), Color("8f6a3f")]
const CHAIN := [Color("c3cad6"), Color("5f6b80")]
const RIVET := [Color("e9eef6"), Color("39415a")]
const NEXT := Color("ffe08a")

var _muster: Muster
var _tied := 0


## The first `count` of those who came hold him, 0 for nobody.
func tie(muster: Muster, count: int) -> void:
	_muster = muster
	_tied = count
	queue_redraw()
	if count > 0:
		# Before him, and before whoever stands behind his neck.
		position = Vector2(0, muster.him.position.y + 1.0)
		reset_physics_interpolation()


func _draw() -> void:
	if _tied == 0 or not is_instance_valid(_muster.him):
		return
	var collar := _muster.rivet_at(2) - position
	for group in _muster.came.slice(0, _tied):
		var who: Mustered = _muster.people[group["id"]].front()
		_line(who.home + Vector2(0, -11) - position, collar, CHAIN if group["does"] == "chains" else ROPE)
	for i in range(_muster.rivets(), LastNight.RIVETS):
		var at := (_muster.rivet_at(i) - position).round()
		draw_rect(Rect2(at - Vector2.ONE, Vector2(3, 3)), RIVET[1])
		draw_rect(Rect2(at - Vector2.ONE, Vector2(2, 2)), NEXT if i == _muster.rivets() else RIVET[0])


## A pixel at a time, its underside dark, hanging by a hair.
func _line(from: Vector2, to: Vector2, inks: Array) -> void:
	var count := int(maxf(absf(to.x - from.x), absf(to.y - from.y)))
	for i in count:
		var way := float(i) / count
		var at := (from.lerp(to, way) + Vector2(0, 5.0 * sin(PI * way))).round()
		draw_rect(Rect2(at + Vector2.DOWN, Vector2.ONE), Color("2a2136"))
		draw_rect(Rect2(at, Vector2.ONE), inks[1 if i % 4 == 3 else 0])
