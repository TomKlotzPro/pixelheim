class_name MercyThings
extends MapLayer
## areas: town story
## What somebody the hero once let go has left on their step (Mercy): a folded note on the
## mat, before the village's purse (PurseThings) and the presents (Doorstep).

const ART := "letter"
## From the middle of the mat, in pixels: in front of what else may lie by the door (Doorstep).
const ASIDE := Vector2(-3, 5)


func build(view: MapView, slices: Slicer) -> void:
	slices.add("mercy_note", func() -> void: lay(view))


## Put there, or taken away, as Mercy has it now.
static func lay(view: MapView) -> void:
	var there := view.actors.get_node_or_null("mercy_note")
	var waits := view.data.id == "town" and not Mercy.left_on_step(GameState).is_empty()
	if (there != null) == waits:
		return
	if there != null:
		there.name = "mercy_note_gone"
		there.queue_free()
		return
	var sprite := WorldArt.sprite("things", ART)
	sprite.name = "mercy_note"
	sprite.position = MapView.center(PurseThings.mat()) + ASIDE
	sprite.add_to_group("decor")
	view.actors.add_child(sprite)
