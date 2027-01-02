class_name CollarDragon
extends Node2D
## areas: story night town
## Fafnyr with the old kings' collar back on him, in the plays tools/hand/leash.py drew:
## on the square as it shuts, then by the old tower, his back to us and the mountain
## before him, the chain from his neck to the ring in the wall behind him.

const DIR := "res://assets/collar/"
const PACE := 0.14
const BREATH := 0.34
## From link to link of the chain (SummitChain's own), and how slack it hangs.
const PITCH := 7.0
const HANGS := 22.0

static var _about := {}

## Where the ring is from his feet, INF while he is on no chain.
var ring := Vector2.INF
var left := true
var play := ""
var skin := Sprite2D.new()
var night := Sprite2D.new()
var _shown := 0
var _moves: Tween


func _init() -> void:
	if _about.is_empty():
		_about = JSON.parse_string(FileAccess.get_file_as_string(DIR + "fafnyr.json"))
	skin.texture = load(DIR + "fafnyr.png")
	skin.material = Juice.fighter_material()
	night.texture = load(DIR + "fafnyr_lit.png")
	night.material = Lights.unshaded()
	for part: Sprite2D in [skin, night]:
		part.centered = false
		part.region_enabled = true
		add_child(part)


func _show(frame: int) -> void:
	_shown = frame
	var cell := Vector2(_about["cell"][0], _about["cell"][1])
	var foot := Vector2(_about["foot"][0], _about["foot"][1])
	for part: Sprite2D in [skin, night]:
		part.region_rect = Rect2(Vector2(frame % int(_about["columns"]), frame / int(_about["columns"])) * cell, cell)
		part.flip_h = left
		part.offset = -Vector2(cell.x - foot.x if left else foot.x, foot.y)
	queue_redraw()


## `name` played once; awaited, it is over.
func plays_out(name_: String, pace := PACE) -> void:
	var n := _begin(name_)
	var at := _shown
	_moves = create_tween()
	if SitStage.still():
		_show(at + n - 1)
		_moves.tween_interval(0.5)
	else:
		_moves.tween_method(func(k: float) -> void: _show(at + mini(int(k), n - 1)), 0.0, float(n), n * pace)
	await _moves.finished


## `name` over and over: he breathes in it.
func rests(name_: String) -> void:
	var n := _begin(name_)
	var at := _shown
	if not SitStage.still():
		_moves = create_tween().set_loops()
		_moves.tween_method(func(k: float) -> void: _show(at + mini(int(k), n - 1)), 0.0, float(n), n * BREATH)


func _begin(name_: String) -> int:
	play = name_
	if _moves != null:
		_moves.kill()
	_show(int(_about["plays"][name_]["at"]))
	return int(_about["plays"][name_]["frames"])


## Where the chain hangs from his collar.
func collar() -> Vector2:
	var at: Array = _about["collar"][_shown]
	return Vector2(-float(at[0]) if left else float(at[0]), float(at[1]))


## The chain off him: it stays by the wall.
func let_go() -> void:
	ring = Vector2.INF
	queue_redraw()


## From his neck to the ring, with room to spare: it hangs, and he is drawn over what of
## it is behind him.
func _draw() -> void:
	if ring == Vector2.INF:
		return
	var way := Curve2D.new()
	way.add_point(collar(), Vector2.ZERO, Vector2(8, HANGS))
	way.add_point(ring + Vector2(0, 5), Vector2(-2, HANGS))
	for i in int(way.get_baked_length() / PITCH) + 1:
		var on := way.sample_baked_with_rotation(i * PITCH)
		var turn := posmod(roundi(on.get_rotation() / (PI / SummitChain.WAYS)), SummitChain.WAYS)
		draw_texture(WorldArt.texture(SummitView.ART, "link", turn + SummitChain.WAYS * (i % 2)), (on.origin - Vector2(8.5, 8.5)).round())
