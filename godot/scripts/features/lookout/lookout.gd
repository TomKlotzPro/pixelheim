class_name Lookout
extends MapLayer
## areas: travel night screen +mountain_road*
## The lookout on the mountain road (PIX-363, the Post's step 6b): a brass
## spyglass on a tripod beside the road where it turns under Morvax's forge,
## over the drop. After dark E at it opens the view over the Reach (LookoutScreen), every
## lit lamp in its kind's colour with the ring it has healed; by day it says
## to come back at night. The mountain road is a walled map of its own, off
## the Reach's plane, so nothing of the Reach is drawn from it: the view is
## the map screen's page of the Reach, drawn for the night.

const MAP := "mountain_road"
const CELL := Vector2i(16, 9)
const PIECE := "spyglass"


## Its cell taken before anything is drawn.
func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id == MAP:
		slices.add("plan_lookout", func() -> void: view.data.covered[CELL] = true)


## The spyglass standing on its cell among the actors, sorted by its foot,
## and its foot a blocker as every prop's (MapView.HAMLET_FOOT).
func build(view: MapView, slices: Slicer) -> void:
	if view.data.id != MAP:
		return
	slices.add("lookout", func() -> void:
		var sprite := Sprite2D.new()
		sprite.centered = false
		sprite.texture = HamletArt.texture(PIECE)
		stand_on(view, sprite, CELL, HamletArt.corner(PIECE))
		block(view, CELL))


## Whether E facing `cell` on `map_id` meets the spyglass (the prompt).
static func at(map_id: String, cell: Vector2i) -> bool:
	return map_id == MAP and cell == CELL


## E at the spyglass: the Reach by night, or by day a word to come back
## after dark. True when E meant it.
static func use(world: World, cell: Vector2i) -> bool:
	if not at(world.map.id, cell):
		return false
	if not DayNight.is_night(GameState.world.steps):
		world.messages.flash(Text.t("By day the Reach is only ash and roads from up here. Come back after dark, when the lamps are lit."))
		return true
	Sound.play("spyglass")
	var screen := LookoutScreen.new()
	screen.world = world
	world.add_child(screen)
	return true
