class_name FarBoxLayer
extends MapLayer
## areas: travel
## What stands on the Far Isle: the post's own red box, on the point that looks at the haze,
## and in the sand before it the steps of somebody who came out of the water and went back.
## And that somebody, off the point in the haze, waving, for who has answered all of theirs.

const CELL := Vector2i(103, 112)
const META := "far_box"
## Where they drew their boat up, a pixel of the map, and how far apart they step.
const BEACHED := Vector2(1694, 1880)
const STEP := 7.0
const PRINT := Color("a67c5b")
const EDGE := Color("f7e6bd")
## Where they lie then, a pixel of the map, for how many seconds, and how near one sees them from.
const SEEN_AT := Vector2(1522, 1846)
const SEEN_S := 14.0
const SEEN_FROM := 260.0
const ROWER := "far_rower"
const HAZE := Color(0.86, 0.92, 0.92)


func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id != Offing.MAP:
		return
	slices.add("plan_isle_far", func() -> void:
		view.data.covered[CELL] = true
		for x in range(-1, 2):
			for y in range(0, 3):
				view.bare[CELL + Vector2i(x, y)] = true)


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id != Offing.MAP:
		return
	slices.add("isle_far", func() -> void:
		block(view, CELL)
		var box := WorldArt.sprite("things", "post_box")
		var root := stand_on(view, box, CELL, Vector2(TILE / 2.0, TILE))
		see_through(box)
		view.set_meta(META, PatchesLayer.add_post(root))
		cast(view, root.position + Vector2(TILE / 2.0, 0), 18.0, 34.0)
		var steps := Node2D.new()
		steps.light_mask = 0
		steps.add_to_group("decor")
		steps.draw.connect(_draw_steps.bind(steps))
		view.actors.add_child(steps)
		show_post(view))


## There and back, and the furrow of a keel where they begin.
static func _draw_steps(on: Node2D) -> void:
	var box := Vector2(CELL * TILE) + Vector2(TILE / 2.0, TILE + 9.0)
	for way: Array in [[BEACHED + Vector2(4, -4), box + Vector2(5, 0)], [box + Vector2(-6, 3), BEACHED + Vector2(-9, -2)]]:
		var along := ((way[1] as Vector2) - (way[0] as Vector2)).normalized()
		for n in int((way[0] as Vector2).distance_to(way[1]) / STEP):
			var at := ((way[0] as Vector2) + along * n * STEP + along.orthogonal() * (sin(n * 0.7) * 1.5 + (2.0 if n % 2 == 0 else -2.0))).round()
			on.draw_rect(Rect2(at, Vector2(2, 3)), PRINT)
			on.draw_rect(Rect2(at + Vector2(0, 3), Vector2(2, 1)), EDGE)
	for n in 9:
		for side: int in [0, 5]:
			on.draw_rect(Rect2(BEACHED + Vector2(side + n / 2, 8 - n), Vector2(1, 1)), PRINT)


## Their letter out of its slot while it lies there.
static func show_post(view: MapView) -> void:
	if view != null and view.has_meta(META) and is_instance_valid(view.get_meta(META)):
		(view.get_meta(META) as Sprite2D).visible = FarBox.full(GameState)


## Out of the haze, both arms in the air, and back into it.
static func come_by(view: MapView) -> void:
	if view == null or waves(view):
		return
	var root := Node2D.new()
	root.name = ROWER
	root.position = SEEN_AT
	root.modulate.a = 0.0
	root.draw.connect(_draw_bank.bind(root))
	var boat := AnimatedSprite2D.new()
	boat.sprite_frames = WorldArt.frames("isle_far", "rower", 5.0)
	boat.centered = false
	boat.offset = -WorldArt.foot("isle_far", "rower")
	boat.play()
	root.add_child(boat)
	var drift := Node2D.new()
	drift.draw.connect(_draw_drift.bind(drift))
	root.add_child(drift)
	view.actors.add_child(root)
	var tween := root.create_tween()
	tween.tween_property(root, "modulate:a", 0.9, 3.0)
	tween.tween_interval(SEEN_S)
	tween.tween_property(root, "modulate:a", 0.0, 8.0)
	tween.parallel().tween_property(root, "position:x", SEEN_AT.x - 56.0, 8.0)
	tween.tween_callback(root.queue_free)


static func waves(view: MapView) -> bool:
	return view != null and view.actors.has_node(ROWER)


## The haze they stand against, in level strokes as the bank's own (sea_haze.gdshader).
static func _draw_bank(on: Node2D) -> void:
	for y in range(-51, 15, 3):
		var half := 58.0 * sqrt(maxf(0.0, 1.0 - pow((y + 18.0) / 36.0, 2.0))) + absi(hash(y * 37)) % 24
		var off := absi(hash(y * 91)) % 37 - 22
		on.draw_rect(Rect2(roundf(off - half - 13), y, roundf(half * 2 + 26), 3), Color(HAZE, 0.3))
		on.draw_rect(Rect2(roundf(off - half), y, roundf(half * 2), 3), Color(HAZE, 0.72))


## And what of it passes before them.
static func _draw_drift(on: Node2D) -> void:
	for n in 4:
		on.draw_rect(Rect2(n * 17 % 40 - 62, 3 - n * 5, 70 + n * 11, 3), Color(HAZE, 0.5))
