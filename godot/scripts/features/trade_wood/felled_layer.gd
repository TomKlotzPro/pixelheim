class_name FelledLayer
extends MapLayer
## areas: trade field travel +deepwood*
## The marked trees as they are today (Felling), drawn by tools/hand/felled.py: one
## that stands, in Bertil's ring of chalk; one that was felled, its trunk flat on the
## ground or over the stream, under whoever walks there, its crown about them till the
## cart has been; its stump, and the young tree beside it.

const ART := "felled"
const THINGS := "wood_things"
## The stack in Gudrun's yard, and Bertil's fence by the wood's way in, his board beside it.
const YARD := {"map": "town", "cell": Vector2i(84, 17), "wide": 3}
const FENCE := {"map": "deepwood", "from": Vector2i(2, 4), "wide": 4}
const TALLY := Vector2i(10, 4)
## The ground the young wood has to itself.
const GROVE := Rect2i(38, 21, 8, 7)
## Where the young tree stands by the stump, and how dark the ground is under a crown.
const YOUNG := Vector2(10, 2)
const SHADE := Color(0.1, 0.06, 0.22, 0.3)


static func foot(row: Dictionary) -> Vector2:
	return Vector2(Felling.cell_of(row) * TILE) + Woods.FOOT


func plan(view: MapView, slices: Slicer) -> void:
	var rows := Felling.on_map(view.data.id)
	if rows.is_empty():
		return
	slices.add("plan_felled", func() -> void:
		for row: Dictionary in rows:
			for way: String in row["lies"]:
				_clear(view, Felling.cells(row, way))
			_keep(view, [Felling.cell_of(row)])
		for row: Dictionary in Felling.finds(view.data.id):
			_keep(view, Felling.under(row))
		for row: Dictionary in Text.doc("felling")["stands"]:
			if row["mapId"] == view.data.id:
				_clear(view, Felling.under(row))
		if view.data.id == Felling.grove()[0]["mapId"]:
			for y in range(GROVE.position.y, GROVE.end.y):
				for x in range(GROVE.position.x, GROVE.end.x):
					_clear(view, [Vector2i(x, y)])
			view.healed.merge(Lamps.healed(view.data.grid, Felling.rings(GameState.world.timber, Gathering.day_of(GameState.world.steps))))
		if view.data.id == FENCE["map"]:
			_keep(view, _fence())
			_keep(view, [TALLY, TALLY + Vector2i.RIGHT])
		for cell in Felling.bridged(view.data, GameState.world.timber):
			view.drawn_as[cell] = "water")


## Nothing of the country's own grows on `cells`.
static func _clear(view: MapView, cells: Array) -> void:
	for cell: Vector2i in cells:
		view.bare[cell] = true
		view.patches.erase(cell)
		if view.solid_scatter.has(cell):
			view.solid_scatter.erase(cell)
			view.data.covered.erase(cell)


## Nor does anybody walk there.
static func _keep(view: MapView, cells: Array) -> void:
	_clear(view, cells)
	for cell: Vector2i in cells:
		view.data.covered[cell] = true


static func _fence() -> Array:
	return range(FENCE["wide"]).map(func(i: int) -> Vector2i: return FENCE["from"] + Vector2i(i, 0))


func build(view: MapView, slices: Slicer) -> void:
	var rows := Felling.on_map(view.data.id)
	slices.add_each("felled", rows.size(), func(i: int) -> void:
		block(view, Felling.cell_of(rows[i]))
		raise(view, rows[i]))
	if not rows.is_empty():
		slices.add("felled_about", func() -> void:
			for row: Dictionary in Felling.finds(view.data.id) + Felling.stands_about(view.data.id, GameState.progression.story_seen):
				for cell in Felling.under(row):
					block(view, cell)
			if view.data.id == FENCE["map"]:
				for cell: Vector2i in _fence() + [TALLY, TALLY + Vector2i.RIGHT]:
					block(view, cell)
			if view.data.id == YARD["map"]:
				for i: int in YARD["wide"]:
					block(view, YARD["cell"] + Vector2i(i, 0))
			raise_about(view))


## What stands about besides the trees, as it is now: what the bridges lead to, what was
## made for somebody, the stack in the yard, the fence and its tally, the young wood.
static func raise_about(view: MapView) -> void:
	for old: Node in view.actors.get_children() + view.under.get_children():
		if old.is_in_group("felled_about"):
			old.queue_free()
	var timber: Dictionary = GameState.world.timber
	var steps := GameState.world.steps
	var about := {"id": "about"}
	for row: Dictionary in Felling.finds(view.data.id) + Felling.stands_about(view.data.id, GameState.progression.story_seen):
		if row.has("art"):
			var family: String = row["art"][0]
			var box := Felling.under(row)
			var at := Vector2(Felling.cell_of(row) * TILE) + Vector2(maxi(box.size(), 1) * TILE / 2.0, TILE - 1)
			var sprite := WorldArt.sprite(family, row["art"][1])
			# In the middle of the cells it stands on, whatever side its foot is.
			sprite.offset.x = -roundf(WorldArt.size(family, row["art"][1]).x / 2.0)
			sprite.position = at
			sprite.add_to_group("decor")
			sprite.add_to_group(group(about))
			sprite.material = see_through_material()
			view.actors.add_child(sprite)
		elif not GameState.has_seen("find:" + String(row["id"])):
			var sheep := FarmAnimals.stand("sheep", "left")
			sheep.position = Vector2(Felling.cell_of(row) * TILE) + Vector2(8, 13)
			sheep.set_meta("find", row["id"])
			sheep.add_to_group(group(about))
			view.actors.add_child(sheep)
	if view.data.id == YARD["map"]:
		_stack(view, about, Felling.stacked(timber, steps))
	if view.data.id == FENCE["map"]:
		_fence_up(view, about, timber, steps)
	if view.data.id == Felling.grove()[0]["mapId"]:
		_grow(view, about, timber)


## The logs the cart brought, on their ends, three a tree: four, three, two, one.
static func _stack(view: MapView, about: Dictionary, kinds: Array[String]) -> void:
	var logs: Array[String] = []
	for kind in kinds:
		for i in 3:
			logs.append(kind)
	logs = logs.slice(-10)
	var foot := Vector2(YARD["cell"] * TILE) + Vector2(4, TILE - 2)
	for i in logs.size():
		var row: int = 0 if i < 4 else 1 if i < 7 else 2 if i < 9 else 3
		var at: int = i - int([0, 4, 7, 9][row])
		_put(view, about, "end_" + logs[i], foot + Vector2(6 + at * 11 + row * 5.5, -row * 9).floor(), foot.y + row * 0.1, null, THINGS)


## Bertil's fence, but where a tree lies on it; and a stroke of chalk on his board for each
## that came down where it shouldn't, the fifth across the four.
static func _fence_up(view: MapView, about: Dictionary, timber: Dictionary, steps: float) -> void:
	var down := Felling.on_map(FENCE["map"]).any(func(row: Dictionary) -> bool: return Felling.fresh(row, timber, steps) and Felling.lies(row, timber[row["id"]]["way"]) == "fence")
	var cells := _fence()
	for i in cells.size():
		if down:
			continue
		var at := Vector2(cells[i] * TILE) + Vector2(8, TILE - 1)
		_put(view, about, "fence_%d" % ((2 if i < cells.size() - 1 else 0) + (8 if i > 0 else 0)), at, at.y, null, "things")
	var foot := Vector2(TALLY * TILE) + Vector2(TILE, TILE - 1)
	var board := _put(view, about, "tally", foot, foot.y, null, THINGS)
	var many := Felling.tally(timber)
	board.draw.connect(func() -> void:
		for i in many:
			var five := i / 5
			var from := Vector2(-9 + five % 2 * 11, -21 + five / 2 * 6)
			if i % 5 < 4:
				board.draw_rect(Rect2(from + Vector2(i % 5 * 2, 0), Vector2(1, 4)), Color("f4ecd8"))
			else:
				board.draw_line(from + Vector2(-1, 4), from + Vector2(8, 0), Color("f4ecd8"), 1.0))


## The young wood on the burnt land: a peg where a tree is to go, then the tree at its age.
static func _grow(view: MapView, about: Dictionary, timber: Dictionary) -> void:
	var wanted: bool = Tales.beat("woodcutting_3", GameState).get("id", "") == "plant"
	var today := Gathering.day_of(GameState.world.steps)
	for row: Dictionary in Felling.grove():
		var at := foot(row)
		var age := Felling.age(row["id"], timber, today)
		if age > 0:
			_shade(view, about, 2.0 + age * 2.5, at)
			_put(view, about, String(row["kind"]) + ("_tall" if age >= Felling.TALL else "_young_%d" % age), at, at.y).material = Woods.material()
		elif wanted:
			_put(view, about, "peg", at, at.y, null, THINGS)


static func group(row: Dictionary) -> StringName:
	return StringName("felled_" + String(row["id"]))


## `row` as it is now, in place of how it stood before.
static func raise(view: MapView, row: Dictionary) -> void:
	for root: Node in [view.actors, view.under]:
		for old: Node in root.get_children() if root != null else []:
			if old.is_in_group(group(row)):
				old.queue_free()
	var timber: Dictionary = GameState.world.timber
	var id: String = row["id"]
	var kind: String = row["kind"]
	var today := Gathering.day_of(GameState.world.steps)
	var at := foot(row)
	var lying := Felling.lying(row, timber, GameState.world.steps)
	if lying != "":
		if Felling.fresh(row, timber, GameState.world.steps):
			for part: String in ["stem", "crown"]:
				var under := _put(view, row, "%s_%s_%s" % [kind, part, lying], at + Vector2(3, 5), at.y + 5.0, view.under)
				under.modulate = SHADE
				under.material = Woods.material("still")
		var stem := _put(view, row, "%s_stem_%s" % [kind, lying], at, at.y, view.under)
		stem.material = Woods.material("still")
		if Felling.fresh(row, timber, GameState.world.steps):
			_put(view, row, "%s_crown_%s" % [kind, lying], at, sorts_at(row, lying)).material = Woods.material("still")
	if Felling.stands(id, timber, today):
		_shade(view, row, 15.0, at)
		var tree := _put(view, row, kind, at, at.y)
		tree.material = Woods.material()
		tree.set_meta("trunk", Woods.TRUNK)
		return
	_put(view, row, kind + "_stump", at, at.y).material = Woods.material("still")
	var age := Felling.age(id, timber, today)
	if age > 0:
		_shade(view, row, 2.0 + age * 2.5, at + YOUNG)
		_put(view, row, "%s_young_%d" % ["oak" if kind == "burnt" else kind, age], at + YOUNG, at.y + YOUNG.y).material = Woods.material()


## The tree of `row` that stands on `view`.
static func standing(view: MapView, row: Dictionary) -> Sprite2D:
	for node: Node in view.actors.get_children():
		if node.is_in_group(group(row)) and node.has_meta("trunk"):
			return node as Sprite2D
	return null


## Where the crown of what lies that `way` sorts among those who walk.
static func sorts_at(row: Dictionary, way: String) -> float:
	var long := int(Felling.kind(row)["long"]) * TILE
	return foot(row).y + {"n": -float(long) * 0.5, "s": long * 0.9, "e": 7.0, "w": 7.0}[way]


## `piece` with its foot `at`, sorted on the line `sorts`.
static func _put(view: MapView, row: Dictionary, piece: String, at: Vector2, sorts: float, on: Node2D = null, family := ART) -> Sprite2D:
	var sprite := WorldArt.sprite(family, piece)
	sprite.offset.y += at.y - sorts
	sprite.position = Vector2(at.x, sorts)
	sprite.add_to_group("decor")
	sprite.add_to_group(group(row))
	(on if on != null else view.actors).add_child(sprite)
	return sprite


## The ground a crown darkens: not among the country's own shadows, which are laid once.
static func _shade(view: MapView, row: Dictionary, wide: float, at: Vector2) -> void:
	var spot := Spot.new()
	spot.wide = wide
	spot.position = at + Vector2(wide * 0.25, 1)
	spot.add_to_group("decor")
	spot.add_to_group(group(row))
	view.under.add_child(spot)


class Spot extends Node2D:
	var wide := 10.0

	func _draw() -> void:
		var high := ceilf(wide * 0.34)
		for y in range(-int(high), int(high) + 1):
			var half := roundf(wide * sqrt(maxf(0.0, 1.0 - y * y / (high * high + 0.5))))
			draw_rect(Rect2(-half, y, half * 2.0, 1), SHADE)
