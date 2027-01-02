class_name ColdRoundThem
extends Node2D
## areas: dungeon +vault_5*
## The cold of the dark round whoever keeps it: the black floor is a little
## paler behind every foe, so that what is black itself is seen against it.

const SIZE := Vector2(64, 60)
## From its feet to the middle of it.
const UP := 13.0
const COLD := Color(0.3, 0.46, 1.0, 0.42)


func _init() -> void:
	name = "cold_round_them"
	material = Lights.glow()


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	for foe: Enemy in get_tree().get_nodes_in_group("mobs"):
		if foe.visible and not foe.dying and not foe.faded:
			draw_texture_rect(Lights.soft(), Rect2(to_local(foe.global_position) - SIZE / 2.0 - Vector2(0, UP), SIZE), false, Color(COLD, COLD.a * foe.modulate.a))
