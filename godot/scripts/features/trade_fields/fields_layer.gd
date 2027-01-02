class_name FieldsLayer
extends MapLayer
## areas: trade field travel
## The scythe's fields as they are today (Reaping): gold, the country's own (FieldLayer); cut,
## the stubble with its stooks and, in the one tuft left standing, a quail and her five; then
## bare; then green. And Bram's scythe against the fence, while nobody has it; the bank sown for
## whoever walks past; and the ewe who won't be shorn (Ewe).

const ART := "field_things"
const GROUP := "mown"
const SCYTHE := "mown_scythe"
const STRIP := "mown_strip"
const STOOK := "mown_stook"
## Where a cell's wheat stands, and the half clump before it (as FieldLayer's).
const IN_ROWS := Vector2(8, 15)
const HALF := Vector2(0, 7)
## How the quail takes her five round their tuft, in pixels from its foot.
const ROUND: Array[Vector2] = [Vector2(12, 3), Vector2(26, 8), Vector2(10, 14), Vector2(-14, 10), Vector2(-20, -2), Vector2(-4, -6), Vector2(0, -1)]


static func _today() -> int:
	return Gathering.day_of(GameState.world.steps)


func plan(view: MapView, slices: Slicer) -> void:
	for row: Dictionary in Reaping.on_map(view.data.id):
		slices.add("plan_mown", func() -> void:
			var look := Reaping.look(row["id"], GameState.world.mown, _today())
			if look != "gold":
				for cell in Reaping.cells(row):
					view.bare[cell] = true
			if look == "stooks":
				for at: Array in row["stooks"]:
					view.data.covered[Reaping.cell_of(at)] = true)


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id == Reaping.strip()["mapId"]:
		slices.add("sown", func() -> void:
			raise_strip(view)
			Ewe.bring(view))
	for row: Dictionary in Reaping.on_map(view.data.id):
		slices.add("mown", func() -> void:
			raise(view, row)
			block(view, Reaping.cell_of(row["scythe"]))
			if Reaping.look(row["id"], GameState.world.mown, _today()) == "stooks":
				for at: Array in row["stooks"]:
					block(view, Reaping.cell_of(at)))


## Out with the country's own wheat on field `row` (FieldLayer's), which is down; drawn again with
## its map, it isn't there.
static func down(view: MapView, row: Dictionary) -> void:
	var box := Reaping.area(row)
	for node: Node in view.actors.get_children():
		if node is Sprite2D and node.is_in_group("decor") and not node.is_in_group(GROUP) and box.has_point(Vector2i(((node.position - Vector2.DOWN) / TILE).floor())):
			node.queue_free()


## Field `row` drawn again as it is now.
static func raise(view: MapView, row: Dictionary) -> void:
	for old: Node in view.actors.get_children() + view.under.get_children():
		if old.is_in_group(GROUP):
			old.queue_free()
	_stand(view, ART, "scythe", Vector2(Reaping.cell_of(row["scythe"]) * TILE) + Vector2(6, 17)).add_to_group(SCYTHE)
	var look := Reaping.look(row["id"], GameState.world.mown, _today())
	for cell in Reaping.cells(row) if look != "gold" else []:
		if look == "green":
			_grow(view, cell, "wheat_green_%d" % (1 + absi(hash(cell)) % 5))
		elif look == "stooks" or absi(hash(cell)) % 3 == 0:
			stubble(view, cell)
	if look != "stooks":
		return
	for at: Array in row["stooks"]:
		stook(view, Reaping.cell_of(at))
	if GameState.world.mown[row["id"]]["nest"]:
		var tuft := Reaping.nest(row, int(GameState.world.mown[row["id"]]["day"]))
		_grow(view, tuft, "wheat_gold_%d" % (1 + absi(hash(tuft)) % 5))
		_walk_out(view, Vector2(tuft * TILE) + IN_ROWS)


## The bank below the south street, by the days since each handful fell: seed, green, in flower;
## in the winter it is green and no more.
static func raise_strip(view: MapView) -> void:
	for old: Node in view.actors.get_children():
		if old.is_in_group(STRIP):
			old.queue_free()
	var cold := Seasons.on(view.data.id, _today()) == "winter"
	for i: int in Reaping.strip()["at"].size():
		var was: Dictionary = GameState.world.mown.get(Reaping.SOWN + str(i), {})
		if was.is_empty():
			continue
		var age := mini(1 if cold else 2, _today() - int(was["day"]))
		for dx in range(-1, 2):
			for half in 2:
				var tuft := WorldArt.sprite(ART, "strip_%d_%d" % [age, 1 + absi(hash(Vector3i(i, dx, half))) % 4])
				tuft.position = Vector2((Reaping.cell_of(Reaping.strip()["at"][i]) + Vector2i(dx, 0)) * TILE) + Vector2(5 + half * 7, 9 + half * 6)
				tuft.add_to_group("decor")
				tuft.add_to_group(STRIP)
				view.actors.add_child(tuft)


static func _stand(view: MapView, family: String, piece: String, at: Vector2) -> Sprite2D:
	var sprite := WorldArt.sprite(family, piece)
	sprite.position = at
	sprite.add_to_group("decor")
	sprite.add_to_group(GROUP)
	view.actors.add_child(sprite)
	return sprite


static func _grow(view: MapView, cell: Vector2i, piece: String) -> void:
	for off: Vector2 in [HALF, IN_ROWS]:
		var clump := Woods.sprite(piece)
		clump.position = Vector2(cell * TILE) + off
		clump.add_to_group("decor")
		clump.add_to_group(GROUP)
		view.actors.add_child(clump)


## What the scythe left on `cell`, flat on the ground.
static func stubble(view: MapView, cell: Vector2i) -> void:
	var cut := Woods.sprite("wheat_cut_%d" % (1 + absi(cell.x + cell.y * 2) % 3))
	cut.position = Vector2(cell * TILE) + IN_ROWS
	cut.add_to_group(GROUP)
	view.under.add_child(cut)


static func stook(view: MapView, cell: Vector2i) -> Sprite2D:
	var up := _stand(view, Woods.FAMILY, "stook_%d" % (1 + int(cell.x % 5 == 0)), Vector2(cell * TILE) + Vector2(8, 14))
	up.add_to_group(STOOK)
	return up


## The quail and her five, out for a walk round their roof and in again, one behind another.
static func _walk_out(view: MapView, tuft: Vector2) -> void:
	for i in 6:
		var bird := _stand(view, ART, "quail" if i == 0 else "quail_chick", tuft - Vector2(0, 1))
		bird.visible = false
		var walk := bird.create_tween().set_loops()
		walk.tween_interval(2.0 + 0.34 * i)
		walk.tween_callback(bird.show)
		var from := tuft - Vector2(0, 1)
		for off in ROUND:
			var to := tuft + off
			var steps := maxi(2, int(from.distance_to(to) / 3.0))
			for k in steps:
				var at := from.lerp(to, (k + 1.0) / steps).round()
				walk.tween_callback(func() -> void:
					bird.flip_h = to.x < from.x
					bird.texture = WorldArt.texture(ART, "quail" if i == 0 else "quail_chick", k % 2)
					bird.position = at)
				walk.tween_interval(0.11)
			from = to
		walk.tween_callback(bird.hide)
		walk.tween_interval(6.0)
