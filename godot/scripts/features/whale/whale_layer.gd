class_name WhaleLayer
extends MapLayer
## areas: travel field night +saltmere*
## The old whale's sheets, read a unit each as her sea is drawn: nothing is
## left to load when she comes.


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id != WhalePass.MAP:
		Whale.forget()
	else:
		var names := Whale.sheets()
		slices.add_each("whale", names.size(), func(i: int) -> void: Whale.sheet(names[i]))
