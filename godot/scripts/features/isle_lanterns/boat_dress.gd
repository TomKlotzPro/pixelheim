class_name BoatDress
extends Node2D
## areas: travel night
## What the courier's boat wears from the night market: her sail dyed
## (assets/world/boat/boat_cloth.png: the pale of her sail alone, laid over it
## in the dye's colour) and who looks ahead from her bow.

const CLOTH := "res://assets/world/boat/boat_cloth.png"
const ROLL := "res://assets/world/boat/furled_cloth.png"
const DYES := {"sail_lilac": Color(0.64, 0.5, 0.86), "sail_amber": Color(1.0, 0.72, 0.3)}
## Her stem's head: how far ahead of her middle and how high over the water.
const STEM := 31.0
const HIGH := 13.0

## The dye's own sheet over her sail, under her patch and her postmark (Boat.lay_over),
## and over it rolled up.
var cloths: Array[Sprite2D] = []
var rolls: Array[Sprite2D] = []
## The dye it has, "" for none.
var sail := ""
var _head := Sprite2D.new()
var _shines := Sprite2D.new()
var _figure := ""


func _ready() -> void:
	for one: Sprite2D in [_head, _shines]:
		one.centered = false
		add_child(one)
	_head.material = Npc.rim_material()
	_shines.material = Lights.unshaded()


## The sail and the figure chosen last.
func wear() -> void:
	if sail != NightMarket.worn("sail", GameState):
		sail = NightMarket.worn("sail", GameState)
		for cloth in cloths + rolls:
			cloth.texture = null if sail == "" else load(CLOTH if cloth in cloths else ROLL)
			cloth.modulate = DYES.get(sail, Color.WHITE)
	var figure := NightMarket.worn("head", GameState)
	if figure != _figure:
		_figure = figure
		_head.texture = WorldArt.texture(MarketBoats.FAMILY, figure) if figure != "" else null
		_shines.texture = WorldArt.texture(MarketBoats.FAMILY, figure, 0, true) if figure == "head_moon" else null


func pose(heading: float, lit: bool) -> void:
	if _figure == "":
		return
	position = (Boat.on_water(heading, STEM) - Vector2(0, HIGH)).round()
	# Heading away from us, she is before it.
	show_behind_parent = sin(heading) < -0.2
	var back := cos(heading) < -0.1
	var foot := WorldArt.foot(MarketBoats.FAMILY, _figure)
	for one: Sprite2D in [_head, _shines]:
		one.flip_h = back
		one.offset = Vector2((foot.x - WorldArt.size(MarketBoats.FAMILY, _figure).x) if back else -foot.x, -foot.y)
	_shines.visible = lit
