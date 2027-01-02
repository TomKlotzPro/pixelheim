class_name HoofPrints
extends Node2D
## areas: travel field
## What Tomorrow's hooves leave in the snow, sunk as the prints drawn on the ground itself
## are (tools/hand/ground.py, crossed): a shade, and a lit rim under it. Filled in again
## after a while.

const NAME := "hoof_prints"
## So many seconds till one is filled in, the last of them going; and the most there are.
const LASTS := 26.0
const GOES := 8.0
const MOST := 120
## How far from one to the next, and to either side of his way they fall.
const EVERY := 10.0
const APART := 2.0
const SHADE := Color("7d97cf")
const RIM := Color("f6fcff")

## Each: where, and when it was left (Vector3).
var _left: Array[Vector3] = []
var _near_side := false


## Whether snow lies at `at`: the Frostgate's, or a winter's on the grass, never on a street
## nor a trail feet have worn bare (Meadow).
static func lies(world: World, at: Vector2) -> bool:
	var cell := Packs.cell_of(at)
	var tile: String = world.view.drawn_as.get(cell, world.map.tile_at(cell))
	if tile != "grass":
		return tile == "snow"
	if world.view.streets.has(cell) or world.map.id not in Seasons.LANDS or Seasons.now(GameState).w <= 0.5:
		return false
	for trail: Array in Meadow.TRAILS.get(world.map.id, []):
		for leg in range(1, trail.size()):
			if Geometry2D.get_closest_point_to_segment(at, MapView.center(trail[leg - 1]), MapView.center(trail[leg])).distance_to(at) < MapView.TILE:
				return false
	return true


## How many there are on this map.
static func count(world: World) -> int:
	var prints := world.view.ground.get_node_or_null(NAME) as HoofPrints
	return prints._left.size() if prints != null else 0


## One more, where he stands at `here`, going `way`.
static func tread(world: World, here: Vector2, way: Vector2) -> void:
	var prints := world.view.ground.get_node_or_null(NAME) as HoofPrints
	if prints == null:
		prints = HoofPrints.new()
		prints.name = NAME
		world.view.ground.add_child(prints)
	prints._near_side = not prints._near_side
	var at := prints.to_local(here + way.orthogonal() * (APART if prints._near_side else -APART)).round()
	prints._left.append(Vector3(at.x, at.y, GameClock.played()))
	if prints._left.size() > MOST:
		prints._left.pop_front()
	prints.queue_redraw()


func _process(_delta: float) -> void:
	if _left.is_empty():
		return
	while not _left.is_empty() and GameClock.played() - _left[0].z > LASTS:
		_left.pop_front()
	if Engine.get_process_frames() % 20 == 0:
		queue_redraw()


func _draw() -> void:
	for one in _left:
		var ink := clampf((LASTS - GameClock.played() + one.z) / GOES, 0.0, 1.0)
		draw_rect(Rect2(one.x - 1.0, one.y, 3.0, 2.0), Color(SHADE, ink))
		draw_rect(Rect2(one.x, one.y + 2.0, 2.0, 1.0), Color(RIM, ink))
