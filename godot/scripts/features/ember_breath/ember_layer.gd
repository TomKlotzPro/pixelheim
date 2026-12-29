class_name EmberLayer
extends MapLayer
## areas: field night +overworld* +mountain_road*
## The fire asleep under the ash (EmberBed), laid at once.


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id in EmberBed.MAPS:
		slices.add("ember_bed", func() -> void: EmberBed.under(view))
