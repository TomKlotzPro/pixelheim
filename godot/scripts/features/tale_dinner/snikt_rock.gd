class_name SniktRock
extends MapLayer
## areas: field story
## The rock Snikt digs by at Blackiron, as tall as he is: his manners are tried on it
## before anybody else (DinnerLesson).

const MAP := "blackiron"
## On his right hand (npcs.json has him beside it).
const CELL := Vector2i(23, 22)


func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id == MAP:
		slices.add("plan_snikt_rock", func() -> void:
			view.data.covered[CELL] = true
			view.bare[CELL] = true)


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id == MAP:
		slices.add("snikt_rock", func() -> void:
			stand_on(view, WorldArt.sprite("nature", "stone_2"), CELL, Vector2(8, 13))
			block(view, CELL))
