class_name CarriedPlate
extends Sprite2D
## areas: trade
## What the hero made, on its plate in their hands until it is set down before somebody (Cooking.plate):
## out of the way in a fight or on an animal's back, and steaming all the while, for nobody is in a hurry.

const NODE := "carried_plate"
## Where the plate is from the hero's middle, by the way they face.
const HELD := {"down": Vector2(0, -5), "up": Vector2(0, -8), "left": Vector2(-7, -5), "right": Vector2(7, -5)}

var hero: Player


## Theirs to carry, or not any more.
static func keep(of: Player) -> void:
	var here := of.get_node_or_null(NODE)
	if Cooking.plate(GameState.hero).is_empty():
		if here != null:
			here.queue_free()
	elif here == null:
		var plate := CarriedPlate.new()
		plate.name = NODE
		plate.hero = of
		plate.centered = false
		# Lit as the hero is: indoors, in the browser, it was black.
		plate.material = Juice.fighter_material()
		# For seven, the whole pan goes.
		var what := "pan_held" if Cooking.lesson(Cooking.CARRY, GameState) == "cooking_3" else "plate_held"
		plate.texture = WorldArt.texture(PanScreen.ART, what)
		plate.offset = -WorldArt.foot(PanScreen.ART, what)
		of.add_child(plate)


func _process(_delta: float) -> void:
	var way := Gait.dir_of(hero.facing)
	visible = not hero.attacking and hero.carrying == null and Ride.now == null
	position = HELD[way]
	show_behind_parent = way == "up"
	if hero.gait.walking and not GameState.settings.reduce_motion:
		position.y -= int(GameClock.played() / 0.16) % 2
	queue_redraw()


func _draw() -> void:
	var now := GameClock.played() if not GameState.settings.reduce_motion else 0.6
	for i in 2:
		var age := fposmod(now * 0.7 + i * 0.5, 1.0)
		draw_rect(Rect2(Vector2(-2.0 + i * 3.0 + sin(age * 6.0 + i) * 1.4, -6.0 - age * 9.0).round(), Vector2(1, 2)), Color(1, 0.97, 0.92, 0.75 * (1.0 - age)))
