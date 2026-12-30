class_name PawPrints
extends Node2D
## areas: town travel story
## A morning's small prints on the ground of one map (TracksLayer.prints_on).

var map_id := ""


func _draw() -> void:
	for print_: Dictionary in TracksLayer.prints_on(map_id):
		var art := WorldArt.texture(TracksLayer.ART, print_["art"] + ("_side" if print_["side"] else ""))
		var size := art.get_size()
		var turned := Vector2(-1.0, 1.0) if print_["side"] and not print_["back"] else Vector2(1.0, -1.0) if not print_["side"] and print_["back"] else Vector2.ONE
		draw_set_transform(print_["at"], 0.0, turned)
		draw_texture(art, -(size / 2.0).floor(), Color(1.0, 1.0, 1.0, print_["ink"]))
	draw_set_transform(Vector2.ZERO)
