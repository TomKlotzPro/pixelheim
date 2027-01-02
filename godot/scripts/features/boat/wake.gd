class_name BoatWake
extends Node2D
## areas: travel
## What the boat leaves on the water (Boat): smoothed, darker, where she has been, and
## two lines of foam that open behind her and break up over LASTS seconds; the curl at
## her bow is hers (`curl`). Drawn a pixel at a time, in the sea's own inks.

const LASTS := 2.0
const STEP := 5.0
const OPENS := 34.0
const FOAM := Color("fbffff")
const LACE := Color("c6efd0")
const SMOOTH := Color("1b2f57")

var boat: Boat
## Where her stern went: {at, side (a unit across her way), born, much (how fast, 0 to 1)}.
var _trail: Array[Dictionary] = []


func _process(_delta: float) -> void:
	# Moved with the world at a line (HandOver): its points go along, and it stays at
	# the actors' origin, where it is drawn before anybody standing on the water.
	if position != Vector2.ZERO:
		for point in _trail:
			point["at"] += position
		position = Vector2.ZERO
	var now := GameClock.played()
	while not _trail.is_empty() and now - float(_trail[0]["born"]) > LASTS:
		_trail.pop_front()
	var much := clampf(boat.velocity.length() / Boat.SPEED, 0.0, 1.0)
	var stern := boat.position - Boat.on_water(boat.heading, 22.0)
	if much > 0.15 and (_trail.is_empty() or stern.distance_to(_trail[-1]["at"]) >= STEP):
		_trail.append({"at": stern, "side": boat.velocity.orthogonal().normalized(), "born": now, "much": much})
	queue_redraw()


func _draw() -> void:
	var now := GameClock.played()
	var last := []
	for i in _trail.size():
		var point := _trail[i]
		var age: float = (now - float(point["born"])) / LASTS
		var wide: float = (4.0 + OPENS * age) * float(point["much"])
		var side: Vector2 = Vector2(point["side"]) * Vector2(1.0, 0.75)
		var at: Vector2 = point["at"]
		var ends := [at + side * wide, at - side * wide, age]
		if not last.is_empty() and (ends[0] as Vector2).distance_to(last[0]) < 30.0:
			var quad := PackedVector2Array([last[0], ends[0], ends[1], last[1]])
			if not Geometry2D.triangulate_polygon(quad).is_empty():
				draw_colored_polygon(quad, Color(SMOOTH, 0.42 * (1.0 - age)))
			for arm in 2:
				_foam(last[arm], ends[arm], age, i * 2 + arm + int(float(point["born"]) * 10.0))
			# The water she has churned, right behind her.
			if age < 0.3:
				_foam((last[0] as Vector2).lerp(last[1], 0.3 + 0.4 * _chance(i, 3)), (ends[0] as Vector2).lerp(ends[1], 0.5), age * 2.4 + 0.2, i + 70)
		last = ends


## A broken line of it from `from` to `to`: thick and white as it is made, then lace,
## then a pixel here and there.
func _foam(from: Vector2, to: Vector2, age: float, pick: int) -> void:
	var strays := 1.0 + 7.0 * age
	for k in 7:
		var chance := _chance(pick, k)
		if chance < age * 1.05:
			continue
		var at := from.lerp(to, k / 7.0) + Vector2(_chance(pick, k + 20) - 0.5, _chance(pick, k + 40) - 0.5) * strays
		var size := Vector2(3.0, 2.0) if age < 0.4 and chance > 0.6 else Vector2(3.0, 1.0) if age < 0.75 else Vector2(2.0, 1.0)
		draw_rect(Rect2(at.round(), size), FOAM if k < 3 and age < 0.6 else LACE)


static func _chance(a: int, b: int) -> float:
	return absi(hash(Vector2i(a, b))) % 1000 / 1000.0


## The curl at her bow, thrown up on both sides, drawn on `on`, whose origin is her
## middle: a new one six times a second, none with Reduce motion.
static func curl(on: CanvasItem, heading: float, much: float, beat: int) -> void:
	if much < 0.3:
		return
	var bow := Boat.on_water(heading, 29.0)
	var back := -Boat.on_water(heading, 1.0)
	for side: float in [-1.0, 1.0]:
		var out := Vector2.from_angle(heading + side * PI / 2.0) * Vector2(1.0, 0.7)
		for k in int(5.0 + 11.0 * much):
			var at := bow + back * k * 1.7 + out * (1.0 + 0.45 * k + sqrt(k) * 1.2)
			var chance := _chance(beat * 31 + k, int(side))
			if chance < k * 0.045:
				continue
			var high := 1.0 + floorf(3.0 * much * maxf(0.0, 1.0 - k / 5.0) * chance * 1.6)
			on.draw_rect(Rect2((at - Vector2(0, high)).round(), Vector2(2.0, high + 1.0)), FOAM if k < 9 else LACE)
		# A drop or two in the air.
		if much > 0.8 and _chance(beat, 5 + int(side)) > 0.4:
			on.draw_rect(Rect2((bow + out * 7.0 - Vector2(0, 6.0 + 5.0 * _chance(beat, 9))).round(), Vector2.ONE), FOAM)
