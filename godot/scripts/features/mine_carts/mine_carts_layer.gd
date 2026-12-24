class_name MineCartsLayer
extends MapLayer
## areas: dungeon +shafts*
## The mine's carts laid on a floor that has any (MineCarts), their rails
## under everyone who walks there.


func build(view: MapView, slices: Slicer) -> void:
	if MineCarts.on(view.data):
		slices.add("mine_carts", func() -> void: view.dungeon_objects.add_child(MineCarts.new(view)))
