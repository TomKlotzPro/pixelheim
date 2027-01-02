class_name CheeseProps
extends MapLayer
## areas: town story quest
## What the tale of the cheese leaves in the village: the stone at the corner of
## Upper Street, whole, then dented, then with its plate; the cradle by the
## shrine, with a new wheel in it for the Cheese Roll, and the slate facing it with
## the hands laid on it in chalk.

const STONE := Vector2i(50, 13)
const CRADLE := Vector2i(14, 13)
## Across the street from the cradle, before the shrine's wood: beside it stood a gate, a
## lamp and Mira's washing, and one read none of them.
const SLATE := Vector2i(14, 10)
const GROUP := "cheese_props"
## The day of each season the whole village races, the sixth.
const ROLL := 6
const CHALK := Color("cde0ee")
## Where the rows of the slate are, from its foot: the goose, Pip, the hero.
const ROWS: Array[Vector2] = [Vector2(-6, -28), Vector2(-6, -21), Vector2(-6, -14)]


static func roll_day() -> bool:
	return Almanac.day_in(Gathering.day_of(GameState.world.steps)) == ROLL


static func raced() -> bool:
	return Tales.told(CheeseStage.ID, GameState)


func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id == "town":
		slices.add("plan_cheese", func() -> void:
			for cell in cells():
				view.data.covered[cell] = true
				if cell == SLATE:
					for x in range(-1, 2):
						view.bare[cell + Vector2i(x, 0)] = true)


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id == "town" and GameState.settlement.town_tier >= 2:
		slices.add("decor_cheese", func() -> void:
			keep(view)
			for cell in cells():
				block(view, cell)
			CheeseStage.lay(view))


static func cells() -> Array[Vector2i]:
	if GameState.settlement.town_tier < 2:
		return []
	return [STONE, CRADLE, SLATE] if raced() else [STONE]


## All of it as the tale now has it, in place of what was there.
static func keep(view: MapView) -> void:
	for old in view.actors.get_tree().get_nodes_in_group(GROUP) if view.actors.is_inside_tree() else []:
		old.queue_free()
	var hit: bool = raced() or Tales.kept(CheeseStage.ID, "dent", GameState, false)
	_stand(view, STONE, "stone", 2 if raced() else 1 if hit else 0)
	if not raced():
		return
	var cradle := _stand(view, CRADLE, "cradle")
	# The dragon's slice, where Bram left it. Somebody came.
	if Tales.kept(CheeseStage.ID, "first", GameState, "") == "dragon":
		var slice := WorldArt.sprite(CheeseWheel.ART, "slice")
		slice.texture = WorldArt.texture(CheeseWheel.ART, "slice", 1)
		slice.position = Vector2(-30, 0)
		cradle.add_child(slice)
	var slate := _stand(view, SLATE, "slate")
	slate.add_child(Tallies.new())
	if Tales.kept(CheeseStage.ID, "ribbon", GameState, false):
		var ribbon := WorldArt.sprite(CheeseWheel.ART, "ribbon")
		ribbon.position = Vector2(15, -32)
		slate.add_child(ribbon)


static func _stand(view: MapView, cell: Vector2i, piece: String, frame := 0) -> Node2D:
	var sprite := WorldArt.sprite(CheeseWheel.ART, piece)
	sprite.texture = WorldArt.texture(CheeseWheel.ART, piece, frame)
	sprite.material = see_through_material()
	var root := stand_on(view, sprite, cell, _foot(piece))
	root.add_to_group(GROUP)
	return sprite


## The wheel goes into the corner's stone: the bite is there from that moment.
static func dent(view: MapView) -> void:
	Tales.keep(CheeseStage.ID, "dent", true, GameState)
	keep(view)


## The pixels of the thing in `cell`.
static func over(cell: Vector2i, piece: String) -> Rect2:
	var size := Vector2(WorldArt.size(CheeseWheel.ART, piece))
	return Rect2(Vector2(cell * MapView.TILE) + _foot(piece) - WorldArt.foot(CheeseWheel.ART, piece), size)


## Where it stands on its cell: the cradle keeps off Ana's gate (Yards.RULINGS), and the slate off the cradle.
static func _foot(piece: String) -> Vector2:
	return Vector2({"cradle": 14, "slate": 16}.get(piece, 8), 14)


static func reads_slate() -> String:
	var rolled: Array = Tales.kept(CheeseStage.ID, "rolled", GameState, [])
	if rolled.is_empty():
		return Text.t("Hands on the cheese, in chalk. Nobody yet. The whole village races on the sixth of each season.")
	return Text.t("Hands on the cheese: the goose %d, Pip %d, you %d. Your best: %d.") % [int(rolled[2]), int(rolled[1]), int(rolled[3]), int(Tales.kept(CheeseStage.ID, "best", GameState, 0))]


## The chalk itself: a stroke a hand, every fifth across the four before it.
class Tallies:
	extends Node2D

	func _draw() -> void:
		var rolled: Array = Tales.kept(CheeseStage.ID, "rolled", GameState, [])
		if rolled.is_empty():
			return
		for row in 3:
			var many := mini(int([rolled[2], rolled[1], rolled[3]][row]), 10)
			for i in many:
				var x := i / 5 * 11 + i % 5 * 2
				var at := ROWS[row] + Vector2(x, 0)
				if i % 5 == 4:
					draw_rect(Rect2(at + Vector2(-9, 2), Vector2(9, 1)), CHALK)
				else:
					draw_rect(Rect2(at, Vector2(1, 5)), CHALK)
