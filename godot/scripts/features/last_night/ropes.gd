class_name MusterRopes
extends Node2D
## areas: story night combat town
## What holds Fafnyr (Muster): lines from each banner that has played its part to his
## collar, pulled tight, and the collar's rivets still to strike, the next of them lit.

## Pale, since the night dims them.
const ROPE := [Color("ffeec4"), Color("cfa86e")]
const CHAIN := [Color("ffffff"), Color("a9b4c8")]
const RIVET := [Color("e9eef6"), Color("39415a")]
const NEXT := Color("ffe08a")

var _muster: Muster
var _tied := []


## Those who hold him, by what their order `does`; nobody, once he is loose.
func tie(muster: Muster, hands: Array) -> void:
	_muster = muster
	_tied = hands
	queue_redraw()
	if not hands.is_empty():
		# Before him, and before whoever stands behind his neck.
		position = Vector2(0, muster.him.position.y + 1.0)
		reset_physics_interpolation()


func _draw() -> void:
	if _tied.is_empty() or not is_instance_valid(_muster.him):
		return
	var collar := _muster.rivet_at(2) - position
	for does: String in _tied:
		var id: String = _muster.group_that(does)["id"]
		# The winch pulls its own; anybody else's are in their hands, at both ends of them.
		if does == "chains":
			_line(_muster.things[id][0].position + Vector2(-6, -20) - position, collar, CHAIN)
			continue
		for who: Mustered in [_muster.people[id].front(), _muster.people[id].back()]:
			_line(who.position + Vector2(0, -11) - position, collar, ROPE)
	for i in range(_muster.rivets(), LastNight.RIVETS):
		var at := (_muster.rivet_at(i) - position).round()
		draw_rect(Rect2(at - Vector2.ONE, Vector2(3, 3)), RIVET[1])
		draw_rect(Rect2(at - Vector2.ONE, Vector2(2, 2)), NEXT if i == _muster.rivets() and _muster.doing == Muster.HELD else RIVET[0])


## A pixel at a time, its underside dark, hanging by a hair; a chain link by link, one
## flat and one on edge.
func _line(from: Vector2, to: Vector2, inks: Array) -> void:
	var count := int(maxf(absf(to.x - from.x), absf(to.y - from.y)))
	for i in count:
		var way := float(i) / count
		var at := (from.lerp(to, way) + Vector2(0, 5.0 * sin(PI * way))).round()
		var thick := 2.0 if inks == CHAIN and i % 6 < 4 else 1.0
		draw_rect(Rect2(at + Vector2.DOWN * thick, Vector2.ONE), Color("2a2136"))
		draw_rect(Rect2(at, Vector2(1.0, thick)), inks[1 if i % 4 == 3 else 0])
