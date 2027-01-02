class_name SitSlippers
extends Node2D
## areas: story night town
## What one puts on to run out on the square at five in the morning: a pair, no two
## alike, over whatever else is on their feet.

const INKS: Array[Color] = [Color("c8566a"), Color("5f86b8"), Color("c9a24e"), Color("7ba36a"), Color("9a6bb0"), Color("b8b2c8")]
const LINE := Color("2a1d33")
const PUFF := Color("f4ead6")

var ink := INKS[0]


static func on(who: Npc, which: int) -> void:
	var pair := SitSlippers.new()
	pair.ink = INKS[which % INKS.size()]
	pair.z_index = 1
	who.sprite.add_sibling(pair)
	pair.position = Vector2(0, 7)


func _draw() -> void:
	for side in [-1, 1]:
		var at := Vector2(side * 3 - 2.0, -3.0)
		draw_rect(Rect2(at + Vector2(0, -1), Vector2(4, 4)), LINE)
		draw_rect(Rect2(at + Vector2(-1, 0), Vector2(6, 2)), LINE)
		draw_rect(Rect2(at, Vector2(4, 2)), ink)
		draw_rect(Rect2(at, Vector2(2, 1)), ink.lightened(0.4))
		draw_rect(Rect2(at + Vector2(1, -1), Vector2(2, 1)), PUFF)
