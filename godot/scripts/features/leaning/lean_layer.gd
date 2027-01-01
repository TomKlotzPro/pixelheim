class_name LeanLayer
extends MapLayer
## areas: trade town
## The crate left where a shut counter's keeper stands, and the note on it (Leaning).

const NOTE := Vector2(0, -3)


func build(view: MapView, slices: Slicer) -> void:
	slices.add("leaning", func() -> void: lay(view))


## Put there, or taken away, as Leaning has it now.
static func lay(view: MapView) -> void:
	for old in view.actors.get_children():
		if old.is_in_group("leaning"):
			old.queue_free()
	for cell in Leaning.here(view.data.id, "shut", GameState):
		var crate := WorldArt.sprite("things", "crate")
		crate.position = Vector2((cell.x + 0.5) * TILE, (cell.y + 1.0) * TILE - 2.0)
		crate.material = see_through_material()
		crate.add_to_group("decor")
		crate.add_to_group("leaning")
		var note := WorldArt.sprite("things", "named_page")
		note.position = NOTE
		crate.add_child(note)
		view.actors.add_child(crate)
		block(view, cell).add_to_group("leaning")
