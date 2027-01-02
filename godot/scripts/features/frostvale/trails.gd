class_name FrostTrails
extends Node2D
## areas: travel field +frostgate*
## Who has gone where over the Frostgate's snow: the two runners of a sledge, and
## the bare feet of somebody very large, on their way to their bath and back to
## the drivers' tent. One drawing, flat on the ground.

## The ways, in cells: the ice goes from the lake to the road, the loads come in
## from the south to Gunnar's yard; and the feet, from the yetis' cave.
const SLEDGES := [
	[Vector2(31.2, 25.4), Vector2(29.4, 24.9), Vector2(27.2, 25.7), Vector2(25.6, 25.2), Vector2(24.4, 26.6)],
	[Vector2(28.9, 45.6), Vector2(30.2, 43.6), Vector2(33.4, 42.5), Vector2(37.6, 42.6), Vector2(41.6, 41.6)],
]
const FEET := [
	[Vector2(42.2, 13.0), Vector2(40.4, 12.2), Vector2(39.3, 10.6), Vector2(39.6, 9.4)],
	[Vector2(47.6, 15.6), Vector2(49.8, 19.0), Vector2(49.6, 24.0), Vector2(49.0, 29.6), Vector2(44.4, 33.0), Vector2(39.6, 34.6), Vector2(36.6, 36.4)],
]
## Half the breadth of a sledge, how long a stride is, how far a foot is from the
## middle of the way, in pixels; the snow's shade in what was pressed, and its lip.
const RUNNERS := 4
const STRIDE := 19.0
const ASIDE := 5.0
const SHADE := Color("8fa6d0", 0.75)
const LIP := Color("fbfcf8", 0.8)
## A right foot going up the screen, a pixel a character.
const FOOT := ["#.#....", "#.#.#..", "....#.#", "####..#", "######.", "#######", ".######", ".#####.", "..###.."]


func _init() -> void:
	name = "frost_trails"
	light_mask |= Lights.FLOOR


func _draw() -> void:
	for way: Array in SLEDGES:
		for at: Dictionary in _along(way, 1.0):
			for side: int in [-RUNNERS, RUNNERS]:
				var px: Vector2 = (at["at"] + at["out"] * side).floor()
				draw_rect(Rect2(px + Vector2(1, 1), Vector2.ONE), LIP)
				draw_rect(Rect2(px, Vector2.ONE), SHADE)
	for way: Array in FEET:
		var right := true
		for at: Dictionary in _along(way, STRIDE):
			right = not right
			var px: Vector2 = (at["at"] + at["out"] * (-ASIDE if right else ASIDE)).floor()
			_foot(px + Vector2.DOWN, right, at["out"].x < 0.0, LIP)
			_foot(px, right, at["out"].x < 0.0, SHADE)


## One print, its heel towards us when it goes `up` the screen.
func _foot(px: Vector2, right: bool, up: bool, ink: Color) -> void:
	for y in FOOT.size():
		for x in FOOT[y].length():
			if FOOT[y][x] == "#":
				draw_rect(Rect2(px + Vector2(x if right == up else FOOT[y].length() - 1 - x, y if up else FOOT.size() - 1 - y), Vector2.ONE), ink)


## Every `step` pixels of a way through `cells`: where, and which way is aside.
static func _along(cells: Array, step: float) -> Array[Dictionary]:
	var curve := Curve2D.new()
	for i in cells.size():
		var lean: Vector2 = (cells[mini(i + 1, cells.size() - 1)] - cells[maxi(i - 1, 0)]) * MapView.TILE / 6.0
		curve.add_point(cells[i] * MapView.TILE, -lean, lean)
	var out: Array[Dictionary] = []
	for i in int(curve.get_baked_length() / step):
		var at := curve.sample_baked(i * step)
		out.append({"at": at, "out": (curve.sample_baked(i * step + 1.0) - at).normalized().orthogonal()})
	return out
