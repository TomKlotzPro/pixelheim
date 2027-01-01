class_name JewelLight
extends Node2D
## areas: rooms +town_house*
## What the jewels at home do with the light there is. A glint: one small star
## on one of them, and gone. And, the first time a whole row lies in its beds,
## a star and a soft note along it, and the spots of light it throws, each
## jewel its own colour: out over the walls and the floor, a slow way round the
## room, and out. With Reduce motion they come and go where they are.

const GROUP := &"jewel_light"
## Over whoever and whatever stands in the room, as a halo is.
const OVER := 5
const STAR := [1, 2, 3, 3, 2, 1]
const STAR_S := 0.07
## From one jewel of the row to the next, and the note each has.
const APART_S := 0.24
const NOTES := [0.75, 0.84375, 0.9375, 1.125, 1.25]
const NOTE_DB := -12.0
## The spots lie in three rounds about the case, as a rose window's light on a
## floor: how far off each is, how many in it and how large (tools/hand/jewels.py).
const ROUNDS: Array[Vector2i] = [Vector2i(38, 8), Vector2i(68, 13), Vector2i(104, 18)]
const WAYS := 8
## How long they take to fly out, to live and to fade, how far round they go in
## a second, how bright they are, and how much nearer up and down than across.
const OUT_S := 1.4
const LASTS_S := 7.5
const FADES_S := 1.8
const TURNS := 0.07
const BRIGHT := 0.62
const SQUASHED := 0.62

var _spots: Array[Dictionary] = []
var _room := Rect2()
## The middle of the case: what they go round.
var _from := Vector2.ZERO
var _at := 0.0


## One star on the jewel `id` of the case on view.
static func glint(view: MapView, id: String) -> void:
	var star := Sprite2D.new()
	star.centered = false
	star.material = Lights.unshaded()
	star.position = JewelCase.catches(view, id).round()
	star.z_index = OVER
	view.actors.add_child(star)
	var tween := star.create_tween()
	for step: int in STAR:
		tween.tween_callback(func() -> void:
			star.texture = WorldArt.texture(JewelCase.FAMILY, "glint_%d" % step)
			star.offset = -WorldArt.foot(JewelCase.FAMILY, "glint_%d" % step))
		tween.tween_interval(STAR_S)
	tween.tween_callback(star.queue_free)


## The moment of the row `row` (Jewels.rows), in the room on view.
static func of_row(view: MapView, row: Dictionary) -> void:
	var out := JewelLight.new()
	out.add_to_group(GROUP)
	out.material = Lights.glow()
	out.z_index = OVER
	out._room = room(view)
	out._from = ArmourStands.picture(JewelCase.of(view)).get_center()
	var holds: Array = row["holds"]
	# The whole case rings as its last row does, not twenty-five times.
	var rung: Array = holds.slice(-NOTES.size())
	for size in ROUNDS.size():
		for index in ROUNDS[size].y:
			var id: String = holds[(index * 2 + size) % holds.size()]
			out._spots.append({
				"from": JewelCase.catches(view, id), "size": size, "color": Color(String(WorldArt.about(JewelCase.FAMILY, id)["throws"])),
				"turn": TAU * (index + size * 0.5) / ROUNDS[size].y, "after": APART_S * (rung.find(id) if id in rung else index % NOTES.size()),
			})
	view.actors.add_child(out)
	var tween := out.create_tween()
	for index in rung.size():
		tween.tween_callback(func() -> void:
			Sound.play("crystal", false, NOTES[index], NOTE_DB)
			if not GameState.settings.reduce_motion:
				glint(view, rung[index]))
		tween.tween_interval(APART_S)


## The room's own floor and its far wall: no spot falls in the garden.
static func room(view: MapView) -> Rect2:
	var floor := Rect2()
	for cell: Vector2i in view.data.grid:
		if view.data.grid[cell] != "wall":
			var at := Rect2(cell * MapView.TILE, Vector2.ONE * MapView.TILE)
			floor = at if floor.size == Vector2.ZERO else floor.merge(at)
	return floor.grow_side(SIDE_TOP, MapView.TILE).grow_side(SIDE_BOTTOM, -MapView.TILE)


func _process(delta: float) -> void:
	_at += delta
	queue_redraw()
	if _at >= LASTS_S + APART_S * NOTES.size():
		queue_free()


func _draw() -> void:
	for spot in _spots:
		var age: float = _at - float(spot["after"])
		if age <= 0.0 or age >= LASTS_S:
			continue
		var still: bool = GameState.settings.reduce_motion
		var out := 1.0 if still else 1.0 - pow(1.0 - minf(age / OUT_S, 1.0), 3.0)
		# Each round the other way from the one before it.
		var turn: float = float(spot["turn"]) + (0.0 if still else age * TURNS * (1 - 2 * (int(spot["size"]) % 2)))
		var way := Vector2.from_angle(turn) * Vector2(1, SQUASHED)
		var at: Vector2 = (spot["from"] as Vector2).lerp(_from, out) + way * ROUNDS[spot["size"]].x * out
		if _room.has_point(at):
			var color: Color = spot["color"]
			color.a = BRIGHT * minf(age / OUT_S, 1.0) * clampf((LASTS_S - age) / FADES_S, 0.0, 1.0)
			var drawn := "spot_%d_%d" % [spot["size"], posmod(roundi(way.angle() / PI * WAYS), WAYS)]
			draw_texture(WorldArt.texture(JewelCase.FAMILY, drawn), (at - WorldArt.foot(JewelCase.FAMILY, drawn)).round(), color)
