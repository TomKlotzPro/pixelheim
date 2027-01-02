class_name SitSeat
extends Node2D
## areas: story night travel +summit*
## The hero sitting on the bare ground with their back to us, in what they wear:
## their own drawing less their legs, which are crossed before them. The hero that
## walks waits where they sit, unseen.

## Where the coat ends in a person's cell (FigureArt's rig), and how much lower
## they are for sitting.
const HIPS := 34
const LOWER := 5

var hero: Player
var _top := Sprite2D.new()


func _ready() -> void:
	var ground := int(FigureArt.table(FigureArt.RIG)["ground"])
	_top.texture = HeroArt.texture(GameState.upkeep.hero_clad())
	_top.region_enabled = true
	_top.centered = false
	_top.position = Vector2(-HeroArt.CELL / 2.0, LOWER - ground)
	_top.material = Npc.rim_material()
	add_child(_top)
	hero.drawing.show_shadow(false)
	hero.sprite.hide()
	_process(0.0)


func _draw() -> void:
	for row in 5:
		var half := 11.0 - absf(row - 2.0) * 2.0
		draw_rect(Rect2(-half, row - 3.0, half * 2.0, 1.0), Color(0.02, 0.02, 0.07, 0.4))


func _process(_delta: float) -> void:
	_top.region_rect = Rect2(FigureArt.drawn("idle", hero.sprite.frame) * HeroArt.CELL, int(FigureArt.PERSON["up"][0]) * HeroArt.CELL, HeroArt.CELL, HIPS)


## A breath on the back of the neck: over by a pixel, and back.
func blown() -> void:
	var at := _top.position
	var goes := create_tween()
	goes.tween_property(_top, "position", at + Vector2(1, 0), 0.0).set_delay(0.08)
	goes.tween_property(_top, "position", at, 0.0).set_delay(0.5)


func _exit_tree() -> void:
	if is_instance_valid(hero) and hero.is_inside_tree():
		hero.sprite.show()
		hero.drawing.show_shadow(true)
