class_name PurseThings
extends MapLayer
## areas: town story
## The purse on the hero's own doormat, at the foot of their door, to one side: the
## way in stays clear. One purse, their share of the village's (Share) and what
## Prudence brought in (Takings).

const ART := "pouch"
## From the middle of the mat, in pixels: beside the door.
const ASIDE := Vector2(13, -5)


func build(view: MapView, slices: Slicer) -> void:
	slices.add("purse", func() -> void: lay(view))


## Put there, or taken away, as they have it now.
static func lay(view: MapView) -> void:
	var there := view.actors.get_node_or_null("purse")
	var lies := view.data.id == "town" and waits() > 0
	if (there != null) == lies:
		return
	if there != null:
		there.name = "purse_gone"
		there.queue_free()
		return
	var sprite := WorldArt.sprite("things", ART)
	sprite.name = "purse"
	sprite.position = MapView.center(mat()) + ASIDE
	sprite.add_to_group("decor")
	view.actors.add_child(sprite)


static func waits() -> int:
	return Share.waits(GameState) + Takings.mat(GameState)


## Where whoever comes out of it stands.
static func mat() -> Vector2i:
	return GameState.household.door() + Vector2i.DOWN
