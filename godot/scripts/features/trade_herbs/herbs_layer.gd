class_name HerbsLayer
extends MapLayer
## areas: trade town field
## The plants with manners where they grow (HerbPlant), and what Hessa's three pieces leave
## in the village (tale_foraging_*.json): the nettle hung to dry at Ana's window, Mira's red
## wool, and the garden of remedies across the way from the shrine, which comes up, flowers,
## has its bees and sleeps under straw.

const ART := HerbPlant.ART
const HOME := "town"
const WINDOW := Vector2i(62, 10)
const WOOL := Vector2i(11, 17)
## The glass the window fern comes up on: an old door in the snow by Linnea's.
const PANE := Vector2i(6, 38)
## The bed's own cells, and the one its foot is in the middle of.
const BED := Rect2i(13, 13, 4, 2)
## The garden is sown in so many rows; its day is kept by the tale.
const ROWS := 3
const SOWN := "sown"
const LAST := "foraging_3"


## Whether tale `id` has been told as far as its teacher's verdict, past which it shows.
static func came_of(id: String) -> bool:
	return Tales.told(id, GameState) or Tales.beat(id, GameState).get("id", "") == "judged"


static func sown_on() -> int:
	return int(Tales.kept(LAST, SOWN, GameState, -1))


static func age() -> int:
	var today := Gathering.day_of(GameState.world.steps)
	return Herbs.garden_age(sown_on(), today, Almanac.season(today)) if sown_on() >= 0 else 0


## The ground of the bed is the village's own till she has dug it.
static func dug() -> bool:
	return sown_on() >= 0 or Tales.beat(LAST, GameState).get("id", "") == "sow"


func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id == HOME and dug():
		slices.add("plan_herbs", func() -> void:
			for x in range(BED.position.x, BED.end.x):
				for y in range(BED.position.y, BED.end.y):
					view.bare[Vector2i(x, y)] = true
					view.patches.erase(Vector2i(x, y))
					view.data.covered[Vector2i(x, y)] = true)


func build(view: MapView, slices: Slicer) -> void:
	slices.add("herbs", func() -> void:
		for row: Dictionary in Herbs.growing(view.data.id, GameState.hero):
			grow(view, row)
		if view.data.id == "frostgate":
			_stand(view, PANE, "sash", Vector2(8, 13))
			block(view, PANE)
		if view.data.id != HOME:
			return
		leave(view)
		if dug():
			lay_garden(view))


## What her first two pieces left, put up if it isn't yet.
static func leave(view: MapView) -> void:
	if came_of("foraging_1") and view.actors.get_node_or_null(^"herb_bunches") == null:
		stand_on(view, WorldArt.sprite(ART, "bunches"), WINDOW, Vector2(8, 10)).name = "herb_bunches"
	if came_of("foraging_2") and view.actors.get_node_or_null(^"herb_red_wool") == null:
		_stand(view, WOOL, "red_wool", Vector2(5, 15))
		for x in 3:
			block(view, WOOL + Vector2i(x - 1, 0))


static func grow(view: MapView, row: Dictionary) -> HerbPlant:
	var plant := HerbPlant.new()
	plant.name = "herb_" + String(row["id"])
	plant.row = row
	plant.position = Vector2(Herbs.cell_of(row) * TILE) + Vector2(8, 13) + Vector2(row["at"][0], row["at"][1])
	view.actors.add_child(plant)
	return plant


static func _stand(view: MapView, cell: Vector2i, piece: String, at: Vector2) -> Node2D:
	var sprite := WorldArt.sprite(ART, piece)
	var root := stand_on(view, sprite, cell, at)
	root.name = "herb_" + piece
	see_through(sprite)
	cast(view, Vector2(cell * TILE) + at, WorldArt.size(ART, piece).x * 0.7, WorldArt.size(ART, piece).y * 0.5)
	return root


## The bed as it is today, and its bees.
static func lay_garden(view: MapView) -> void:
	var old := view.actors.get_node_or_null(^"herb_garden")
	if old != null:
		old.free()
	var garden := Garden.new()
	garden.name = "herb_garden"
	garden.age = age()
	garden.rows = ROWS if sown_on() >= 0 else 0
	garden.position = Vector2(BED.position.x + BED.size.x / 2.0, BED.end.y) * TILE - Vector2(0, 1)
	view.actors.add_child(garden)
	for x in range(BED.position.x, BED.end.x):
		for y in range(BED.position.y, BED.end.y):
			block(view, Vector2i(x, y))


## Eight remedies in two rows, and who comes for them.
class Garden:
	extends Node2D

	const BEES := 5
	var age := 0
	## How many of its rows are sown yet, while they are at it.
	var rows := 0
	var _t := 0.0


	func _process(delta: float) -> void:
		if age == Herbs.IN_FLOWER and not GameState.settings.reduce_motion:
			_t += delta
			queue_redraw()


	func _draw() -> void:
		GestureScreen.piece_on(self, HerbPlant.ART, "garden", age, Vector2.ZERO)
		if age == 0:
			# A label at the head of each, as one goes: she can't read them either.
			for i in rows:
				var at := Vector2(-22 + i * 21, -22)
				draw_rect(Rect2(at, Vector2(2, 7)), Color("6d4430"))
				draw_rect(Rect2(at + Vector2(-2, -3), Vector2(6, 4)), Color("e9d9b4"))
				for seed in 6:
					draw_rect(Rect2(at + Vector2(-5 + seed * 3, 9 + seed % 2 * 9), Vector2(1, 1)), Color("e9d9b4"))
		if age != Herbs.IN_FLOWER or DayNight.is_night(GameState.world.steps):
			return
		for i in BEES:
			# From one flower to the next: a while on each, and not in a straight line.
			var leg := _t * (0.35 + i * 0.03) + i * 1.7
			var from := _flower(i, int(leg))
			var to := _flower(i, int(leg) + 1)
			var far := smoothstep(0.45, 1.0, fmod(leg, 1.0))
			var at := (from.lerp(to, far) + Vector2(sin(_t * 9.0 + i), cos(_t * 7.0 + i * 2)) * (1.0 + 3.0 * sin(far * PI))).round()
			draw_rect(Rect2(at, Vector2(2, 2)), Color("f2b632"))
			draw_rect(Rect2(at + Vector2(1, 0), Vector2(1, 2)), Color("3b2320"))
			if int(_t * 24.0 + i) % 2 == 0:
				draw_rect(Rect2(at + Vector2(0, -1), Vector2(2, 1)), Color(1, 1, 1, 0.8))


	static func _flower(bee: int, leg: int) -> Vector2:
		var nth := absi(hash(Vector2i(bee, leg))) % 8
		return Vector2([-24, -11, 3, 17, -18, -3, 10, 24][nth], [-21, -25, -21, -27, -11, -9, -9, -11][nth])
