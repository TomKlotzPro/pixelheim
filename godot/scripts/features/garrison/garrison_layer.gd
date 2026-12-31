class_name GarrisonLayer
extends MapLayer
## areas: dungeon story +cellars*
## The garrison's posts, their portcullis and the hall's lights, on the floors
## of the Greyhold cellars (GarrisonPosts).


func build(view: MapView, slices: Slicer) -> void:
	if String(Depths.floor_of(view.data.id).get("dungeon", "")) == "cellars":
		slices.add("garrison", func() -> void: view.dungeon_objects.add_child(GarrisonPosts.new(view)))
