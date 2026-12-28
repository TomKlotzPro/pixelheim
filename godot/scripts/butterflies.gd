class_name Butterflies
extends Node2D
## areas: field dungeon +seacave* +overworld*
## Butterflies over a few flowers, by day and in fair weather (`awake`): each
## goes from one to another, up and down on the beat of its wings, and rests
## there a while, opening and shutting them; off as soon as the hero is upon
## it. They block nothing and no rule knows of them; their dice are their own.

const COLOURS := ["white", "yellow", "blue"]
const OPEN := 0
const HALF := 1
const SHUT := 2
## Its flight: how fast, how far it strays from its way, up and down and
## across it, in pixels, and how many beats of its wings a second.
const SPEED := 20.0
const STRAYS := Vector2(5.0, 4.0)
const BEATS := 7.0
## How long it rests on a flower, in seconds, how high over a flower's foot it
## sits, and how near the hero may come.
const RESTS := Vector2(1.5, 7.0)
const SITS := 8.0
const SHY := 18.0

var awake := true
## Where the flowers stand, by their feet.
var flowers := PackedVector2Array()
## {sprite, piece, at, goal, rest, beat}, `at` its way without its straying.
var flies: Array[Dictionary] = []
var _dice := RandomNumberGenerator.new()


func _init(over: PackedVector2Array, count: int) -> void:
	flowers = over
	name = "butterflies"
	z_index = 1
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_dice.seed = hash(over)
	for i in count if not over.is_empty() else 0:
		var piece: String = "butterfly_" + COLOURS[i % COLOURS.size()]
		var sprite := WorldArt.sprite(Woods.FAMILY, piece)
		sprite.material = Woods.material("still")
		add_child(sprite)
		var at := _flower()
		flies.append({"sprite": sprite, "piece": piece, "at": at, "goal": at, "rest": _dice.randf_range(0.0, RESTS.y), "beat": _dice.randf_range(0.0, TAU)})
		_show(flies[-1], SHUT, at)


func _process(delta: float) -> void:
	visible = awake
	if not awake or GameState.settings.reduce_motion:
		return
	var world := get_tree().current_scene as World
	var hero := to_local(world.player.global_position) if world != null and world.player != null else Vector2.INF
	for fly in flies:
		_live(fly, hero, delta)


func _live(fly: Dictionary, hero: Vector2, delta: float) -> void:
	fly["beat"] += delta
	var at: Vector2 = fly["at"]
	if fly["rest"] > 0.0:
		fly["rest"] = 0.0 if at.distance_to(hero) < SHY else fly["rest"] - delta
		# Shut, and slowly open now and then.
		_show(fly, SHUT if sin(fly["beat"] * 1.9) < 0.3 else HALF, at)
		if fly["rest"] <= 0.0:
			fly["goal"] = _flower()
		return
	fly["at"] = at.move_toward(fly["goal"], SPEED * delta)
	var left: float = fly["at"].distance_to(fly["goal"])
	if left <= 0.0:
		fly["rest"] = _dice.randf_range(RESTS.x, RESTS.y)
	var strays := STRAYS * minf(left / 12.0, 1.0)
	var beat: float = fly["beat"]
	_show(fly, OPEN if fmod(beat * BEATS, 1.0) < 0.5 else HALF, fly["at"] + Vector2(sin(beat * 2.3) * strays.x, sin(beat * 5.1) * strays.y - strays.y))


func _show(fly: Dictionary, wings: int, at: Vector2) -> void:
	var sprite: Sprite2D = fly["sprite"]
	sprite.position = at.round()
	sprite.texture = WorldArt.texture(Woods.FAMILY, fly["piece"], wings)


## One of the flowers, on its head.
func _flower() -> Vector2:
	return flowers[_dice.randi() % flowers.size()] - Vector2(0.0, SITS)
