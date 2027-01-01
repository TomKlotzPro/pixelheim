class_name ClimbLayer
extends MapLayer
## areas: field travel story night +frostgate*
## What stands on the way up to the Frostgate (Climb), drawn by
## tools/hand/climb.py: Liane's six cairns, cold or with their fires; and while
## the storm is on, the banks of snow it has thrown across the pass, the wands
## with a red rag that say where the road went, and the storm itself (Blizzard).

const ART := "climb"
## The group the cairns are in, each with its number from the foot of the pass
## up ("n").
const CAIRNS := &"climb_cairns"
## What the storm brought and takes with it when it goes.
const LEFT := &"climb_storm"
## The view's meta: its fires burn whatever the hour, the storm on in it or
## over since.
const BURNS := &"climb_burns"
## The ground a cairn holds, in pixels, up from the foot of its cell.
const FOOT := Vector2(30, 11)
## The coals over that foot, the fire's light and its glow.
const COALS := Vector2(0, -44)
const POOL := 104.0
const GLOW := 92.0
const GLOW_PEAK := 0.26
## Less than a campfire each, as they are seen by the row.
const ENERGY := 0.46
## How far apart the wands stand along the way, in cells.
const WANDS := 4


func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id != Climb.MAP:
		return
	slices.add("plan_climb", func() -> void:
		for cell in Climb.CAIRNS:
			view.data.covered[cell] = true
		if Climb.on(GameState.progression):
			for cell in Climb.banked():
				if view.data.is_walkable(cell):
					view.data.shut[cell] = true)


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id != Climb.MAP:
		return
	slices.add("decor_climb", func() -> void:
		for i in Climb.CAIRNS.size():
			_cairn(view, i))
	if not Climb.on(GameState.progression):
		return
	view.set_meta(BURNS, true)
	slices.add("decor_climb_storm", func() -> void:
		for i in Climb.BANKS.size():
			_bank(view, i)
		_wands(view)
		var storm := Blizzard.new()
		storm.view = view
		view.actors.add_child(storm))


## The fires by night, and by day while the storm's own still burn.
func set_night(view: MapView, night: bool) -> void:
	if view.data.id != Climb.MAP:
		return
	for root in cairns(view):
		var fire := root.get_node_or_null("fire") as Node2D
		if fire != null:
			fire.visible = night or view.has_meta(BURNS)


## The cairns of `view`.
static func cairns(view: MapView) -> Array[Node2D]:
	var out: Array[Node2D] = []
	for node in view.actors.get_children():
		if node.is_in_group(CAIRNS) and not node.is_queued_for_deletion():
			out.append(node)
	return out


static func _cairn(view: MapView, i: int) -> void:
	var root := StaticBody2D.new()
	root.position = foot(i)
	root.set_meta(&"n", i)
	root.add_to_group("decor")
	root.add_to_group(CAIRNS)
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = FOOT
	shape.shape = box
	shape.position.y = -FOOT.y / 2.0
	root.add_child(shape)
	view.actors.add_child(root)
	cast(view, root.position, 26.0, 40.0)
	show_lit(root, i < Climb.lit(GameState.progression))


## Where cairn `i` stands: the middle of its foot, in pixels.
static func foot(i: int) -> Vector2:
	return Vector2(Climb.CAIRNS[i] * TILE) + Vector2(TILE / 2.0, TILE)


## A cairn's stones cold, or black with their fire over them.
static func show_lit(root: Node2D, lit: bool) -> void:
	for old in ["stones", "fire"]:
		if root.has_node(old):
			var gone := root.get_node(old)
			gone.name = "gone_" + old
			gone.queue_free()
	var stones := WorldArt.sprite(ART, "cairn_lit" if lit else "cairn")
	stones.name = "stones"
	stones.material = see_through_material()
	root.add_child(stones)
	if not lit:
		return
	var fire := Node2D.new()
	fire.name = "fire"
	root.add_child(fire)
	var coals := WorldArt.sprite(ART, "cairn_lit", true)
	coals.material = Lights.unshaded()
	fire.add_child(coals)
	var flame := AnimatedSprite2D.new()
	flame.sprite_frames = FireArt.frames("tongue", int(root.get_meta(&"n")) % FireArt.VARIANTS)
	flame.centered = false
	flame.offset = -Vector2(FireArt.KINDS["tongue"].x / 2.0, FireArt.KINDS["tongue"].y - 2)
	flame.position = COALS + Vector2(0, 2)
	flame.material = Lights.unshaded()
	flame.speed_scale = FireArt.STILL_FPS / FireArt.FPS if GameState.settings.reduce_motion else 1.0
	flame.play("default")
	fire.add_child(flame)
	var halo := LightsLayer.halo_of(int(GLOW), GLOW_PEAK)
	halo.position = COALS + Vector2(0, -10)
	halo.z_index = 5
	fire.add_child(halo)
	fire.add_child(Lights.make(Vector2(0, -12), POOL, Lights.LAMP, ENERGY, true))


## Bank `i` of the storm's snow, one long drawing laid by the stretches of it on
## one row of cells, each sorted on its own foot, with the body that bars it.
static func _bank(view: MapView, i: int) -> void:
	var said := WorldArt.about(ART, "bank_%d" % i)
	var at: Array = said["at"]
	var corner := Vector2i(int(said["cell"][0]), int(said["cell"][1]))
	var sheet: Texture2D = load(WorldArt.SHEET % ART)
	var cells := Climb.bank(i)
	var from := 0
	for n in cells.size():
		if n + 1 < cells.size() and cells[n + 1].y == cells[n].y:
			continue
		var wide := (n + 1 - from) * TILE
		var root := StaticBody2D.new()
		root.position = Vector2(cells[from].x * TILE, (cells[from].y + 1) * TILE)
		root.add_to_group("decor")
		root.add_to_group(LEFT)
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(wide, TILE)
		shape.shape = box
		shape.position = Vector2(wide / 2.0, -TILE / 2.0)
		root.add_child(shape)
		var snow := Sprite2D.new()
		snow.texture = Ink.part(sheet, Rect2(float(at[0]) + from * TILE, float(at[1]), wide, float(at[3])))
		snow.centered = false
		snow.position.y = corner.y * TILE - float(said["foot"][1]) - root.position.y
		snow.material = see_through_material()
		root.add_child(snow)
		view.actors.add_child(root)
		from = n + 1


## Which wand stands at `n` along `way`: its rag flies where the road goes from
## there, or whoever reads it as an arrow is sent off into the storm.
static func wand_at(way: Array[Vector2i], n: int) -> String:
	var on := way[mini(n + WANDS, way.size() - 1)] - way[n]
	return "wand_up" if absi(on.x) <= absi(on.y) else "wand_west" if on.x < 0 else "wand"


## The wands along the way from each cairn to the next, a step off it, and none
## in a cairn's fire.
static func _wands(view: MapView) -> void:
	var ground := Climb.ground(view.data)
	var stand: Array[Vector2i] = []
	for i in range(Climb.CAIRNS.size() - 1):
		var way := ground.get_id_path(Climb.CAIRNS[i] + Vector2i.DOWN, Climb.CAIRNS[i + 1] + Vector2i.DOWN)
		for n in range(WANDS, way.size() - 3, WANDS):
			for off: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.RIGHT, Vector2i.LEFT]:
				var cell: Vector2i = way[n] + off
				var behind := Climb.CAIRNS.any(func(one: Vector2i) -> bool: return absi(cell.x - one.x) < 2 and cell.y <= one.y and cell.y > one.y - 5)
				if cell not in way and view.data.is_walkable(cell) and view.data.tile_at(cell) != "forest" and not behind:
					# Where two legs share the ground, one row of them.
					if stand.any(func(other: Vector2i) -> bool: return cell.distance_squared_to(other) < WANDS * WANDS - 4):
						break
					stand.append(cell)
					var piece := wand_at(way, n)
					var wand := WorldArt.sprite(ART, piece)
					sway_thing(wand, piece, false, ART)
					var root := stand_on(view, wand, cell, Vector2(TILE / 2.0, TILE - 2))
					root.add_to_group(LEFT)
					break
