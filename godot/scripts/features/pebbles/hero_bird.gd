class_name HeroBird
extends Node2D
## areas: town field night
## The robin that comes down beside a hero people love, the crow that keeps behind one
## they fear (Pebbles): out of doors, by day, once they have stood still a moment, off
## again as they walk on, and there again where they stop next. Nothing knows of it but
## the eye. With motion reduced it is there or it isn't.

const NAME := "hero_bird"
## By Pebbles.side: who comes, how long the hero stands still first, how far from them it
## lands and how near they may come, in pixels, and what its flight is paced by.
const KINDS := {
	2: {"art": "robin", "after": 2.2, "lands": 24.0, "near": 13.0, "beats": 15.0},
	-2: {"art": "crow", "after": 1.2, "lands": 40.0, "near": 24.0, "beats": 9.0},
}
## How far it is left behind before it is off after them.
const LEFT := 88.0
## Where it comes from and goes to, and for how long it is seen on the way.
const SKY := Vector2(104, -96)
const FLIES_S := 1.0
## Between two goes of looking and pecking.
const LOOKS := Vector2(0.5, 1.9)

var world: World
var side := 0
## Whether it is down, and by whom.
var down := false
var _art: Sprite2D
var _wait := 0.0
var _dice := RandomNumberGenerator.new()
var _still := 0.0
var _was := Vector2.ZERO
var _flies: Tween


## Kept as people's minds are now: one on the map for a hero they love or fear.
static func keep(world: World) -> HeroBird:
	if world.view == null or world.view.actors == null:
		return null
	var there := world.view.actors.get_node_or_null(NAME) as HeroBird
	var side := Pebbles.side(GameState) if Lights.under_sky(world.map) else 0
	if there != null and there.side != side:
		there.name = NAME + "_gone"
		there.queue_free()
		there = null
	if there == null and KINDS.has(side):
		there = HeroBird.new()
		there.name = NAME
		there.world = world
		there.side = side
		world.view.actors.add_child(there)
	return there


func _ready() -> void:
	add_to_group("decor")
	_art = WorldArt.sprite(JarLayer.FAMILY, KINDS[side]["art"])
	add_child(_art)
	hide()
	_was = world.player.position
	Relief.dress(self)


func _process(delta: float) -> void:
	var hero := world.player.position
	_still = 0.0 if hero.distance_to(_was) > 0.5 else _still + delta
	_was = hero
	if _flies != null and _flies.is_running():
		return
	var kind: Dictionary = KINDS[side]
	if down:
		var far := hero.distance_to(position)
		if far < kind["near"] or far > LEFT or DayNight.is_night(GameState.world.steps) or world.foes.in_fight():
			_leave(hero)
			return
		_wait -= delta
		if _wait <= 0.0:
			_wait = _dice.randf_range(LOOKS.x, LOOKS.y)
			_show(0 if _frame() != 0 else 1)
			_art.flip_h = hero.x > position.x
	elif _still > kind["after"] and not DayNight.is_night(GameState.world.steps) and not world.foes.in_fight() and Screen.holds() == 0:
		_come(hero)


func _frame() -> int:
	return int(_art.get_meta("frame", 0))


func _show(frame: int) -> void:
	_art.set_meta("frame", frame)
	_art.texture = WorldArt.texture(JarLayer.FAMILY, KINDS[side]["art"], frame)


## Down on open ground nobody stands on: the robin before them, the crow at their back.
func _come(hero: Vector2) -> void:
	var lands: float = KINDS[side]["lands"]
	var back := -world.player.facing if side < 0 else Vector2(0, 0.4)
	for way: Vector2 in [Vector2(-1, 0.4), Vector2(1, 0.4), Vector2(0, 1), Vector2(-0.8, -0.6), Vector2(0.8, -0.6)]:
		var spot := (hero + (way + back).normalized() * lands).round()
		var cell := Packs.cell_of(spot)
		if not world.is_walkable(cell) or get_tree().get_nodes_in_group("npcs").any(func(who: Npc) -> bool: return not who.away and who.position.distance_to(spot) < 14.0):
			continue
		down = true
		_wait = LOOKS.y
		if GameState.settings.reduce_motion:
			position = spot
			_art.flip_h = hero.x > spot.x
			_show(0)
			show()
			return
		var left := spot.x < hero.x
		position = spot
		show()
		_fly(SKY * Vector2(-1.0 if left else 1.0, 1.0), Vector2.ZERO, left)
		_flies.tween_callback(func() -> void:
			_show(0)
			z_index = 0
			_art.flip_h = world.player.position.x > position.x)
		return
	_still = 0.0


func _leave(hero: Vector2) -> void:
	down = false
	_still = 0.0
	if GameState.settings.reduce_motion:
		hide()
		return
	var right := position.x > hero.x
	_fly(Vector2.ZERO, SKY * Vector2(1.0 if right else -1.0, 1.0), right)
	_flies.tween_callback(hide)


## From one place over where it lands to another, its wings going, over everything.
func _fly(from: Vector2, to: Vector2, right: bool) -> void:
	z_index = 50
	_art.flip_h = right
	var rests := _art.get_meta("rests", _art.position) as Vector2
	_art.set_meta("rests", rests)
	_flies = create_tween()
	_flies.tween_method(func(share: float) -> void:
		_art.position = rests + from.lerp(to, share).round()
		_art.modulate.a = minf(4.0 * (share if to == Vector2.ZERO else 1.0 - share), 1.0)
		_show(2 + int(share * KINDS[side]["beats"]) % 2), 0.0, 1.0, FLIES_S).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT if to == Vector2.ZERO else Tween.EASE_IN)
