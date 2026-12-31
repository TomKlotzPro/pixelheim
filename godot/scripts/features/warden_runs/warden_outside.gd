class_name WardenOutside
extends MapLayer
## areas: travel field night +blackiron*
## The hill above Blackiron once the Seam Warden has gone up it: the hole it
## left by, a way back down into its hall that no map has before then (`lead`:
## the story's arrow would send one through a rock), and the Warden itself, asleep in the sun by day with the small birds
## on its back and the five picks still in it. At night there is only the dent.

const MAP := "blackiron"
const HOLE := Vector2i(44, 4)
## Where one comes out on either side of it, and the rows of the hall's grass one
## walks off by, at its east edge.
const OUT := Vector2i(46, 5)
const IN := Vector2i(44, 11)
const GRASS := Vector2i(6, 17)
## Where it lies: its feet, in cells, and what of the ground it takes.
const LIES := Vector2(46.2, 7.6)
const TAKES := Rect2(-30, -20, 60, 22)
## The hours it is out in, in minutes of the day.
const SUN := Vector2i(7 * 60 + 30, 18 * 60)
## The birds on it, from its feet, in pixels, the canary first.
const BIRDS := [Vector2(-3, -39), Vector2(-15, -34), Vector2(12, -30), Vector2(21, -16)]
const META := "warden_outside"


class Sleeper:
	extends Node2D
	var birds: Array[Sprite2D] = []
	var body := StaticBody2D.new()
	## Seconds to each bird's next peck, and whether its head is down in one.
	var _waits: Array[float] = []
	var _down: Array[bool] = []
	var _dice := RandomNumberGenerator.new()

	func _init() -> void:
		position = LIES * TILE
		add_to_group("decor")
		var lies := EnemyDrawing.sleeper("seam_warden", "right", 5)
		add_child(lies)
		var picks := WorldArt.sprite(WardenHall.ART, "picks")
		picks.position = Vector2(-2, -22)
		add_child(picks)
		for i in BIRDS.size():
			var bird := WorldArt.sprite(WardenHall.ART, "canary" if i == 0 else "bird")
			bird.position = BIRDS[i]
			bird.flip_h = i % 2 == 1
			add_child(bird)
			birds.append(bird)
			_waits.append(0.6 * i)
			_down.append(false)
		add_child(EnemyDrawing.sleep_cue(Vector2(20, -44)))
		var shape := CollisionShape2D.new()
		var room := RectangleShape2D.new()
		room.size = TAKES.size
		shape.shape = room
		shape.position = TAKES.get_center()
		body.add_child(shape)
		add_child(body)
		_dice.seed = 11

	func _process(delta: float) -> void:
		if not visible or GameState.settings.reduce_motion:
			return
		for i in birds.size():
			_waits[i] -= delta
			if _waits[i] <= 0.0:
				_down[i] = not _down[i]
				birds[i].texture = WorldArt.texture(WardenHall.ART, "canary" if i == 0 else "bird", int(_down[i]))
				_waits[i] = 0.16 if _down[i] else _dice.randf_range(0.8, 3.0)

	func lie(there: bool) -> void:
		visible = there
		body.process_mode = Node.PROCESS_MODE_INHERIT if there else Node.PROCESS_MODE_DISABLED


static func gone_up() -> bool:
	return String(Depths.floor_of("shafts_blackseam")["boss"]) in GameState.progression.hunted


## Whether it lies there at `steps` on the day's wheel.
static func lies_out(steps: float) -> bool:
	var minute := DayNight.minute_of(steps)
	return minute >= SUN.x and minute < SUN.y


## The way between the hall's grass and the hill, on whichever of the two `map`
## is: walked, no stair.
static func lead(map: MapData) -> void:
	if map.id == MAP:
		map.portals[HOLE] = {"kind": "map", "mapId": "shafts_blackseam", "x": IN.x, "y": IN.y}
	elif not WardenRun.walls(map.id).is_empty():
		for y in range(GRASS.x, GRASS.y + 1):
			var edge := Vector2i(map.size.x - 1, y)
			map.portals[edge] = {"kind": "map", "mapId": MAP, "x": OUT.x, "y": OUT.y}
			map.pieces[edge] = ""


static func of(view: MapView) -> Sleeper:
	return view.get_meta(META) as Sleeper if view != null and view.has_meta(META) else null


## It comes and goes only while nobody watches, or as one arrives.
static func keep_hours(world: World) -> void:
	var there := of(world.view)
	if there != null and there.visible != lies_out(GameState.world.steps) and not world.camera_rig.in_view(there.global_position):
		there.lie(not there.visible)


func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id != MAP or not gone_up():
		return
	slices.add("plan_warden_outside", func() -> void:
		# Nothing grows where it lies, nor before the hole.
		for cell in WardenRun.cells_of([[43, 5, 7, 3], [41, 3, 7, 3]]):
			view.bare[cell] = true)


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id != MAP or not gone_up():
		return
	slices.add("warden_outside", func() -> void:
		var hole := WorldArt.sprite(WardenHall.ART, "hole")
		hole.position = Vector2(HOLE * TILE) + Vector2(TILE / 2.0, 2)
		hole.add_to_group("decor")
		view.actors.add_child(hole)
		var dent := WorldArt.sprite(WardenHall.ART, "dent")
		dent.position = LIES * TILE - Vector2(0, 8)
		dent.z_index = -1
		dent.add_to_group("decor")
		view.actors.add_child(dent)
		var there := Sleeper.new()
		view.actors.add_child(there)
		view.set_meta(META, there)
		there.lie(lies_out(GameState.world.steps)))
