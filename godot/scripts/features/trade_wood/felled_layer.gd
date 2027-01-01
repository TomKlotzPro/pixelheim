class_name FelledLayer
extends MapLayer
## areas: trade field travel +deepwood*
## The marked trees as they are today (Felling), drawn by tools/hand/felled.py: one
## that stands, in Bertil's ring of chalk; one that was felled, its trunk flat on the
## ground or over the stream, under whoever walks there, its crown about them till the
## cart has been; its stump, and the young tree beside it.

const ART := "felled"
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
			var kept: Array[Vector2i] = [Felling.cell_of(row)]
			for way: String in row["lies"]:
				kept.append_array(Felling.cells(row, way))
			for cell in kept:
				view.bare[cell] = true
				view.patches.erase(cell)
				if view.solid_scatter.has(cell):
					view.solid_scatter.erase(cell)
					view.data.covered.erase(cell)
			view.data.covered[kept[0]] = true
		for cell in Felling.bridged(view.data, GameState.world.timber):
			view.drawn_as[cell] = "water")


func build(view: MapView, slices: Slicer) -> void:
	var rows := Felling.on_map(view.data.id)
	slices.add_each("felled", rows.size(), func(i: int) -> void:
		block(view, Felling.cell_of(rows[i]))
		raise(view, rows[i]))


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
		var stem := _put(view, row, "%s_stem_%s" % [kind, lying], at, at.y, view.under)
		stem.material = Woods.material("still")
		if Felling.fresh(row, timber, GameState.world.steps):
			_put(view, row, "%s_crown_%s" % [kind, lying], at, sorts_at(row, lying)).material = Woods.material("still")
	if Felling.stands(id, timber, today):
		_shade(view, row, 15.0)
		var tree := _put(view, row, kind, at, at.y)
		tree.material = Woods.material()
		tree.set_meta("trunk", Woods.TRUNK)
		return
	_put(view, row, kind + "_stump", at, at.y).material = Woods.material("still")
	var age := Felling.age(id, timber, today)
	if age > 0:
		_shade(view, row, 2.0 + age * 2.5, YOUNG)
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
static func _put(view: MapView, row: Dictionary, piece: String, at: Vector2, sorts: float, on: Node2D = null) -> Sprite2D:
	var sprite := WorldArt.sprite(ART, piece)
	sprite.offset.y += at.y - sorts
	sprite.position = Vector2(at.x, sorts)
	sprite.add_to_group("decor")
	sprite.add_to_group(group(row))
	(on if on != null else view.actors).add_child(sprite)
	return sprite


## The ground a crown darkens: not among the country's own shadows, which are laid once.
static func _shade(view: MapView, row: Dictionary, wide: float, off := Vector2.ZERO) -> void:
	var spot := Spot.new()
	spot.wide = wide
	spot.position = foot(row) + off + Vector2(wide * 0.25, 1)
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
