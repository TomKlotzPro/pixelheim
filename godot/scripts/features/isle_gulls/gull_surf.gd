class_name GullSurf
extends Node2D
## areas: travel
## The white water at the foot of the Stacks: four drawings of it, laid along the
## cliffs' feet two pixels at a time. Still with Reduce motion.

const STEP := 2
const FRAMES_A_SECOND := 4.0

## A run of points for each cliff, in map pixels.
var feet: Array[PackedVector2Array] = []
var _frame := -1


func _ready() -> void:
	light_mask = 0
	# Before the rock and behind whoever sails along it: sorted at its lowest, it ran over
	# the boat and the hero's head.
	position.y = feet[0][0].y
	for run in feet:
		for point in run:
			position.y = minf(position.y, point.y)


func _process(_delta: float) -> void:
	var frame := 0 if GameState.settings.reduce_motion else int(GameClock.played() * FRAMES_A_SECOND) % 4
	if frame != _frame:
		_frame = frame
		queue_redraw()


func _draw() -> void:
	var art := WorldArt.texture(GullRockLayer.ART, "surf", _frame)
	var box: Array = WorldArt.about(GullRockLayer.ART, "surf")["at"]
	var foot := WorldArt.foot(GullRockLayer.ART, "surf")
	for run in feet:
		var long := int(run[-1].x - run[0].x) + MapView.TILE + 6
		for k in range(0, long, STEP):
			var x := run[0].x - MapView.TILE / 2.0 - 3 + k
			var y := roundf(_height(run, x))
			draw_texture_rect_region(art, Rect2(x, y - foot.y - position.y, STEP, box[3]), Rect2(1 + int(x) % 64, 0, STEP, box[3]))


static func _height(run: PackedVector2Array, x: float) -> float:
	var i := clampf((x - run[0].x) / MapView.TILE, 0.0, run.size() - 1.0)
	return lerpf(run[int(i)].y, run[mini(int(i) + 1, run.size() - 1)].y, i - floorf(i))
