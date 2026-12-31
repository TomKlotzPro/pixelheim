class_name FeastTable
extends Node2D
## areas: rooms night +town_house*
## What is on and round the three tables of a banquet (BanquetHall), beside the
## furniture itself (interiors.json's `banquet`): the season's garlands, posies,
## candles that burn down, covers before the dishes come, and the tables' own
## linen, laid, eaten at and left. A child of the hall's actors, sorted among
## them.

## The five places along a long table where a dish or a light stands, its foot.
const ROWS := [165, 191, 217, 243, 269]
const MIDDLES := {"left": 265, "right": 359}
## Where the high table's front turns over, how far down it is sorted (its
## furniture's `far` over its foot: the hero stands right against it), and where
## on it dishes stand.
const EDGE := 113.0
const SORTED := 126.0
const HIGH := [262, 362]
## The menu's dishes go to these in their turn, the high table's first.
const SLOTS := ["h0", "h1", "left2", "right2", "left0", "right0", "left4", "right4"]
const LIGHTS := ["left1", "right1", "left3", "right3"]
## A light round each candlestick, drawn and not cast: the hall is at its limit
## of lights (Lights.PER_ITEM).
const GLOW := 40
const GLOW_PEAK := 0.2
## When what is on the tables before the dishes comes, in minutes from five
## o'clock: every so many, one more thing.
const EVERY := 7
## The candles are a third shorter from then on, and shorter still.
const BURNT := [21 * 60, 22 * 60 + 15]
## From this hour on the plates are empty.
const LEFT := 21 * 60 + 30

static var _glow: ImageTexture

var view: MapView
var menu: Dictionary
var season: String
## Slot -> what stands there.
var stands := {}
var _candles: Array[Node2D] = []
var _burnt := 1


## The one in `view`'s hall, null for none.
static func of(view_: MapView) -> FeastTable:
	for node in view_.actors.get_children():
		if node is FeastTable and not node.is_queued_for_deletion():
			return node
	return null


static func spot(slot: String) -> Vector2:
	if slot.begins_with("h"):
		return Vector2(HIGH[int(slot.right(1))], EDGE)
	var side := slot.left(-1)
	return Vector2(MIDDLES[side], ROWS[int(slot.right(1))])


func _ready() -> void:
	y_sort_enabled = true
	for piece: Dictionary in view.room["pieces"]:
		if String(piece["name"]).begins_with("pillar_cloth"):
			_put("garland_" + season, piece["foot"] + Vector2(0, 0.5), -41.0)
	for i in 5:
		_put("swag_" + season, Vector2(251 + i * 30.5, SORTED + 0.4), EDGE + 12.0 - SORTED)
	for x in [239, 385]:
		_put("posy_" + season, Vector2(x, SORTED + 0.6), EDGE - SORTED)


## `name` of the furniture's sheet with its foot `up` over where it is sorted.
func _put(name: String, at: Vector2, up := 0.0) -> Node2D:
	var root := Node2D.new()
	root.position = at.floor() + Vector2(0, at.y - floorf(at.y))
	add_child(root)
	draw(root, name).position.y = up
	return root


## `name` of the furniture's sheet under `root`, by its foot; as MapView dresses
## its own, for the lamps leave a bare piece near black.
static func draw(root: Node2D, name: String, lit := false) -> Node2D:
	var drawn := RoomsLayer._draw(root, {"family": "furniture", "name": name}, lit)
	if lit:
		drawn.material = Lights.unshaded()
	else:
		Relief.dress(root)
	return drawn


## What stands on `slot` from now on ("" for nothing), sorted by its foot; on
## the high table over everything the table is before.
func set_on(slot: String, name: String) -> void:
	if stands.has(slot):
		_take_off(stands[slot])
		stands.erase(slot)
	if name == "":
		return
	var at := spot(slot)
	var high := slot.begins_with("h")
	stands[slot] = _put(name, Vector2(at.x, SORTED + 0.7 if high else at.y), at.y - SORTED if high else 0.0)
	if name == "cloche":
		(stands[slot] as Node2D).set_meta("cover", true)


## A cover is lifted off, everything else is gone.
func _take_off(thing: Node2D) -> void:
	if not thing.has_meta("cover") or GameState.settings.reduce_motion or not is_inside_tree():
		thing.queue_free()
		return
	thing.z_index = 1
	var lifts := thing.create_tween().set_parallel()
	lifts.tween_property(thing, "position:y", thing.position.y - 14.0, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	lifts.tween_property(thing, "modulate:a", 0.0, 0.25).set_delay(0.15)
	lifts.chain().tween_callback(thing.queue_free)


## The candles on slot `slot`, lit.
func light(slot: String, name := "candles_three") -> void:
	set_on(slot, name)
	var root: Node2D = stands[slot]
	draw(root, name, true)
	if _glow == null:
		_glow = Lights.glow_texture(GLOW, Lights.CANDLE, GLOW_PEAK, 5)
	var halo := Sprite2D.new()
	halo.texture = _glow
	halo.material = Lights.additive()
	halo.position = Vector2(0, -24)
	halo.z_index = 1
	root.add_child(halo)


## The linen of the three tables: "laid", "served" or "left".
func linen(how: String) -> void:
	for piece: Dictionary in view.room["pieces"]:
		if not String(piece["name"]).begins_with("table_long") and not String(piece["name"]).begins_with("table_high"):
			continue
		var at: Vector2 = piece["foot"] - Vector2(0, float(WorldArt.about("furniture", piece["name"]).get("far", 0)))
		for node in view.actors.get_children():
			if node is Node2D and (node as Node2D).position == at and node.get_child_count() > 0 and node.get_child(0) is Sprite2D:
				(node.get_child(0) as Sprite2D).texture = WorldArt.texture("furniture", String(piece["name"]).trim_suffix("laid") + how)


## What is there before the doors open, `minute` of the day: more every few
## minutes, the candles last. How many things there are.
func lay(minute: int) -> int:
	var coming: Array = []
	for i in SLOTS.size():
		coming.append([SLOTS[i], "cloche" if i % 3 != 2 else "dish_bread"])
	for slot: String in LIGHTS:
		coming.append([slot, "candles_three"])
	var there := clampi((minute - Banquet.LAID) / EVERY, 0, coming.size())
	for one: Array in coming.slice(0, there):
		if not stands.has(one[0]):
			if one[1] == "candles_three":
				light(one[0])
			else:
				set_on(one[0], one[1])
	return there


## Every dish on the tables, however few the menu has.
func serve() -> void:
	var dishes := BanquetHall.dishes(menu, season)
	for i in SLOTS.size():
		set_on(SLOTS[i], "dish_" + String(dishes[i % dishes.size()]))
	for slot: String in LIGHTS:
		if not stands.has(slot):
			light(slot)


## The evening as far gone as it is by `minute`: the candles down, then half the
## dishes eaten and the plates left as they are.
func wear(minute: int) -> void:
	_burn(minute)
	if minute >= LEFT:
		linen("left")
		eat([1, 2, 5, 6])


## Nothing is left of what stands on those of SLOTS.
func eat(which: Array) -> void:
	for i: int in which:
		if stands.has(SLOTS[i]):
			var dish: Node2D = stands[SLOTS[i]]
			stands.erase(SLOTS[i])
			var goes := dish.create_tween()
			goes.tween_property(dish, "modulate:a", 0.0, TourScene.seconds(0.6))
			goes.tween_callback(dish.queue_free)


## The candles as they are by `minute`.
func _burn(minute: int) -> void:
	var stage := 1 + BURNT.filter(func(at: int) -> bool: return minute >= at).size()
	if stage == _burnt:
		return
	_burnt = stage
	for slot: String in LIGHTS:
		if stands.has(slot):
			light(slot, "candles_three" if stage == 1 else "candles_three_%d" % stage)
