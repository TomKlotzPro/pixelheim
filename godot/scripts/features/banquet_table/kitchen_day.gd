class_name KitchenDay
extends MapLayer
## areas: rooms +castle_kitchen*
## What a banquet's day lays about the castle's kitchen (BanquetDay): its biggest
## fire, the dishes ready on the long table, one more as the hours go, the pie
## that won't go through the door; afterwards what is to be washed
## (tools/hand/kitchen_day.py); and the plate kept for the hero, under its cover.

const FAMILY := "kitchen_day"
const DISHES := "furniture"
const TABLE := "counter_long"
const PLATE := "cloche"
## What stands by the door, on two stools: where their feet are.
const TOO_WIDE := {"dish_wheel_pie": Vector2(392, 158)}
## Where the dishes and the piles stand on the table, in pixels from its own foot.
const SPOTS: Array[Vector2] = [Vector2(-50, -20), Vector2(-17, -23), Vector2(16, -19), Vector2(48, -22)]
const PLATE_SPOT := Vector2(-20, -18)
const DIRTY := {"plates_tower": Vector2(-48, -21), "pans_dirty": Vector2(12, -19), "plates_pile": Vector2(48, -22)}
## The suds, over the sink's basin.
const SINK := "sink_stone"
const SUDS := Vector2(-6, -13)
## The nodes laid and what for (`_now`), kept on the view.
const META := &"kitchen_day"


func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id == BanquetDay.KITCHEN:
		slices.add("plan_kitchen_day", func() -> void: _light(view))


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id == BanquetDay.KITCHEN:
		slices.add("kitchen_day", lay.bind(view))


## The fire as large as it gets, the pot and the joint over it.
static func _light(view: MapView) -> void:
	for piece: Dictionary in view.room["pieces"]:
		if String(piece["name"]).begins_with("hearth_kitchen_") and BanquetDay.work(GameState) == BanquetDay.COOKING:
			piece["name"] = "hearth_kitchen_2"


## Everything laid as it is now, in place of what lay there: true when that
## changed.
static func lay(view: MapView) -> bool:
	var dishes := BanquetDay.dishes(GameState)
	var now := [BanquetDay.work(GameState), dishes, not Banquet.plate(GameState).is_empty()]
	var before: Array = view.get_meta(META, [[], []])
	if before[1] == now:
		return false
	for node: Node in before[0]:
		node.queue_free()
	var laid: Array[Node] = []
	var table := _foot(TABLE)
	var spot := 0
	for dish: String in dishes:
		var piece := "dish_" + dish
		if TOO_WIDE.has(piece):
			var by_door: Vector2 = TOO_WIDE[piece]
			for side: float in [-1.0, 1.0]:
				_stand(view, laid, DISHES, "stool", by_door + Vector2(12.0 * side, 0), by_door.y)
			_stand(view, laid, DISHES, piece, by_door - Vector2(0, 11), by_door.y)
		else:
			_stand(view, laid, DISHES, piece, table + SPOTS[spot], table.y)
			spot += 1
	if now[0] == BanquetDay.WASHING:
		for piece: String in DIRTY:
			_stand(view, laid, FAMILY, piece, table + DIRTY[piece], table.y)
		_stand(view, laid, FAMILY, "suds", _foot(SINK) + SUDS, _foot(SINK).y)
	if now[2]:
		_stand(view, laid, DISHES, PLATE, table + PLATE_SPOT, table.y)
	view.set_meta(META, [laid, now])
	return true


## `piece` with its foot `at`, in front of whatever stands on the line `on`.
static func _stand(view: MapView, laid: Array[Node], family: String, piece: String, at: Vector2, on: float) -> void:
	if not WorldArt.has(family, piece):
		return
	var root := Node2D.new()
	root.position = Vector2(at.x, on + 0.1)
	root.add_to_group("decor")
	var still := WorldArt.sprite(family, piece)
	still.position.y = at.y - root.position.y
	root.add_child(still)
	view.actors.add_child(root)
	Relief.dress(root, false)
	laid.append(root)


## The foot of the kitchen's own `piece`.
static func _foot(piece: String) -> Vector2:
	var cells := cells_of(piece)
	return Vector2(cells.get_center().x if cells.size.x % 2 == 0 else cells.position.x + cells.size.x / 2.0, cells.end.y) * TILE


static func cells_of(piece: String) -> Rect2i:
	return RoomArt.placed(BanquetDay.KITCHEN, piece)
