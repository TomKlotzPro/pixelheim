class_name BoatDress
extends Node2D
## areas: travel night
## What the courier's boat wears from the night market: her sail dyed
## (assets/world/boat/boat_cloth.png: the pale of her sail alone, laid over it
## in the dye's colour) and who looks ahead from her bow.

const CLOTH := "res://assets/world/boat/boat_cloth.png"
const DYES := {"sail_lilac": Color(0.64, 0.5, 0.86), "sail_amber": Color(1.0, 0.72, 0.3)}
## Her stem's head: how far ahead of her middle and how high over the water.
const STEM := 31.0
const HIGH := 13.0

var _cloths: Array[Sprite2D] = []
var _head := Sprite2D.new()
var _shines := Sprite2D.new()
var _sail := ""
var _figure := ""


## On `parts`, the boat's drawn layers (all of her, what passes before who steers
## and before who lies in her bow); this node lies among them, for the figure.
func lay_over(parts: Array[Sprite2D]) -> void:
	for part in parts:
		var cloth := Sprite2D.new()
		cloth.region_enabled = true
		cloth.centered = false
		cloth.use_parent_material = true
		part.add_child(cloth)
		cloth.set_meta("part", part)
		_cloths.append(cloth)
	for one: Sprite2D in [_head, _shines]:
		one.centered = false
		add_child(one)
	_head.material = Npc.rim_material()
	_shines.material = Lights.unshaded()


func pose(heading: float, lit: bool) -> void:
	var sail := NightMarket.worn("sail", GameState)
	if sail != _sail:
		_sail = sail
		for cloth in _cloths:
			cloth.texture = load(CLOTH) if sail != "" else null
			cloth.modulate = DYES.get(sail, Color.WHITE)
	if sail != "":
		for cloth in _cloths:
			var part: Sprite2D = cloth.get_meta("part")
			cloth.region_rect = part.region_rect
			cloth.offset = part.offset
	var figure := NightMarket.worn("head", GameState)
	if figure != _figure:
		_figure = figure
		_head.texture = WorldArt.texture(MarketBoats.FAMILY, figure) if figure != "" else null
		_shines.texture = WorldArt.texture(MarketBoats.FAMILY, figure, 0, true) if figure == "head_moon" else null
	if figure == "":
		return
	position = (Boat.on_water(heading, STEM) - Vector2(0, HIGH)).round()
	# Heading away from us, she is before it.
	get_parent().move_child(self, 0 if sin(heading) < -0.2 else get_parent().get_child_count() - 1)
	var back := cos(heading) < -0.1
	var foot := WorldArt.foot(MarketBoats.FAMILY, figure)
	for one: Sprite2D in [_head, _shines]:
		one.flip_h = back
		one.offset = Vector2((foot.x - WorldArt.size(MarketBoats.FAMILY, figure).x) if back else -foot.x, -foot.y)
	_shines.visible = lit
