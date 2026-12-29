class_name FallingStar
extends Sprite2D
## areas: town travel field night +falling-star*
## A star that falls on a clear night, for whoever happens to look at the water:
## the ground looked down on shows no sky, so it is seen only where a pond, a
## river or the sea throws it back, a line of light pulled apart by the ripples.
## Drawn over the water and under the ground, which hides the rest of its way.

const LASTS := 0.9
## From where it is first seen to where it is gone, in pixels.
const WAY := Vector2(-170, 68)
## The line it draws, and its tones from the head to the end of the tail.
const LONG := 62
const TONES: Array[Color] = [Color(1.0, 1.0, 0.94), Color(0.72, 0.86, 1.0, 0.85), Color(0.5, 0.68, 0.98, 0.6), Color(0.36, 0.5, 0.86, 0.34)]
## What has to be open water for one to be worth it: the middle of its way.
const SEEN: Array[float] = [0.3, 0.45, 0.6]
const TRIES := 24

static var _line: ImageTexture

## Seconds into its fall.
var fell := 0.0
var _from := Vector2.ZERO


## One over the water of `view`, first seen at `from`.
static func fall(view: MapView, from: Vector2) -> FallingStar:
	var star := FallingStar.new()
	star.name = "falling_star"
	star.texture = _drawn()
	star.centered = false
	star.material = Lights.glow()
	star._from = from
	view.ground.add_child(star)
	view.ground.move_child(star, view.water_layer.get_index() + 1)
	star._place()
	return star


## Where one would begin to cross the open water in `sight` (map pixels), or
## Vector2.INF where there is too little of it.
static func over(grid: Dictionary, sight: Rect2, dice: RandomNumberGenerator) -> Vector2:
	var wet: Array[Vector2] = []
	var first := Packs.cell_of(sight.position)
	var last := Packs.cell_of(sight.end)
	for y in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1):
			if _open(grid, MapView.center(Vector2i(x, y))):
				wet.append(MapView.center(Vector2i(x, y)))
	for i in TRIES if not wet.is_empty() else 0:
		var from := wet[dice.randi() % wet.size()] - WAY * SEEN[1]
		if SEEN.all(func(part: float) -> bool: return _open(grid, from + WAY * part)):
			return from
	return Vector2.INF


static func _open(grid: Dictionary, at: Vector2) -> bool:
	return PunyTerrain.ground_of(str(grid.get(Packs.cell_of(at), ""))) in PunyTerrain.WATER_GROUNDS


## A dash of light on each line of the water, two deep near the head; every few
## of them the ripples have swallowed or moved aside.
static func _drawn() -> ImageTexture:
	if _line == null:
		var slope := -WAY.y / WAY.x
		var image := Image.create(LONG + 5, ceili(LONG * slope) + 4, false, Image.FORMAT_RGBA8)
		var foot := image.get_height() - 3
		for x in LONG:
			var y := int(x * slope)
			if x > 9 and y % 6 == 4:
				continue
			var tone := TONES[mini(x * TONES.size() / LONG, TONES.size() - 1)]
			for deep in 2 if x < LONG * 0.55 else 1:
				image.set_pixel(x + 1 + (2 if y % 3 == 1 else 0), foot - y + deep, tone)
		# Its head, a small star of its own.
		for at: Vector2i in [Vector2i(2, -1), Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1), Vector2i(2, 2)]:
			image.set_pixel(at.x, foot + at.y, TONES[0])
		_line = ImageTexture.create_from_image(image)
	return _line


## Kept `at` seconds into its fall (the harness).
func hold(at: float) -> void:
	fell = at
	_place()
	set_process(false)


func _place() -> void:
	var part := fell / LASTS
	position = (_from + WAY * part - Vector2(0, texture.get_height())).round()
	# Up at once, held, let go.
	modulate.a = minf(1.0, part * 8.0) * (1.0 - smoothstep(0.6, 1.0, part))


func _process(delta: float) -> void:
	fell += delta
	if fell >= LASTS:
		queue_free()
	else:
		_place()
