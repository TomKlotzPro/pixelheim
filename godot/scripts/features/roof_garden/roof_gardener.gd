class_name RoofGardener
extends Node2D
## areas: dungeon +seacave*
## Who keeps the garden under the cave's fallen roof (RoofGarden): one of the
## smugglers, long dead, in a straw hat (tools/hand/gardener.py). Goes from
## plant to plant along the bed with the can, fills it again at the pool,
## looks up at whoever comes close, and lets the rain do it when it rains in.
## Nobody's foe: it blocks nothing, no blow meets it, no rule knows of it.

const PIECE := "gardener"
## Each thing it does: its first frame, how many, and how many a second.
const MOVES := {"stand": [0, 4, 3.0], "walk": [4, 6, 6.0], "pour": [10, 4, 8.0], "fill": [14, 2, 2.0]}
const BED: Array[String] = ["sprout", "leek", "carrot"]
const SPEED := 22.0
## Seconds over a plant and at the pool, and where a plant is watered from.
const POURS := 2.2
const FILLS := 3.0
const FROM := Vector2(-13, -2)
## How near the hero comes before it looks up, and for how many seconds;
## how near they answer it with E.
const NEAR := 34.0
const LOOKS := 2.5
const REACH := 40.0

var rained := false
## What it does now, by MOVES.
var doing := "stand"
## Its rounds: {at, does}.
var rounds: Array[Dictionary] = []
var words := {}
var _next := 0
var _left := 0.0
var _looks := 0.0
var _met := false
var _clock := 0.0
var _said := 0
var _gave := false
var _sprite: Sprite2D


func _init(garden: Dictionary) -> void:
	name = PIECE
	words = garden["keeper"]
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for piece: String in garden["plants"]:
		if BED.any(func(sown: String) -> bool: return piece.begins_with(sown)):
			for cell: Array in garden["plants"][piece]:
				rounds.append({"at": Vector2(cell[0], cell[1]) * MapView.TILE + FROM, "does": "pour"})
	rounds.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["at"].y < b["at"].y or (a["at"].y == b["at"].y and a["at"].x < b["at"].x))
	rounds.append({"at": Vector2(words["pool"][0], words["pool"][1]) * MapView.TILE, "does": "fill"})
	position = rounds[0]["at"]
	var shadow := Sprite2D.new()
	shadow.texture = EnemyDrawing.shadow_texture(14)
	shadow.material = EnemyDrawing.foot_shade()
	add_child(shadow)
	_sprite = WorldArt.sprite(DungeonArt.MORE, PIECE)
	_sprite.material = Npc.rim_material()
	add_child(_sprite)


func _process(delta: float) -> void:
	var world := get_tree().current_scene as World
	live(delta, world.player.global_position if world != null and world.player != null else Vector2.INF)


func live(delta: float, hero: Vector2) -> void:
	_clock += delta
	var near := position.distance_to(hero) < NEAR
	if near and not _met:
		_looks = LOOKS
	_met = near
	if rained or _looks > 0.0:
		_looks -= delta
		_show("stand")
		return
	var stop := rounds[_next]
	if _left > 0.0:
		_left -= delta
		_show(stop["does"])
		if _left <= 0.0:
			_next = (_next + 1) % rounds.size()
		return
	var to: Vector2 = stop["at"]
	if to.x != position.x:
		_sprite.flip_h = to.x < position.x
	position = position.move_toward(to, SPEED * delta)
	_show("walk")
	if position == to:
		_left = POURS if stop["does"] == "pour" else FILLS
		_sprite.flip_h = stop["does"] == "fill"


func _show(does: String) -> void:
	doing = does
	var move: Array = MOVES[does]
	_sprite.texture = WorldArt.texture(DungeonArt.MORE, PIECE, move[0] + int(_clock * move[2]) % int(move[1]))


## What E gets of it. The second time, whoever is hurt gets a leek, once.
func answer() -> String:
	if rained:
		return words["rain"]
	_said += 1
	if _said > 1 and not _gave and GameState.hero.hp < int(GameState.hero.stats["maxHp"]):
		_gave = true
		GameState.upkeep.heal_hero(int(GameState.hero.stats["maxHp"]))
		return words["gives"]
	return words["says"][(_said - 1) % (words["says"] as Array).size()]
