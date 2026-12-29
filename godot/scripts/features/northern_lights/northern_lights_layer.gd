class_name NorthernLightsLayer
extends MapLayer
## areas: field night +frostgate*
## The northern lights on the Frostgate's ground (Curtains), over all that lies
## flat on it and under everyone.


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id == NorthernLights.MAP:
		slices.add("northern_lights", func() -> void: view.ground.add_child(Curtains.new(view)))
