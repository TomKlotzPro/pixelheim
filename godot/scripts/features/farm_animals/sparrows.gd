class_name Sparrows
extends Node
## areas: town night travel field +overworld*
## Small flocks of sparrows about the town and the Reach's fields, by day:
## each pecks and hops round its flock's spot, and all of them are off over
## the roofs the moment the hero comes at them, to come down again once the
## spot has been left alone a while. They block nothing and no rule knows of
## them; their dice are their own (as Herd's), and off the screen they bide.

## Each map's flocks by hand: the cell each pecks round. In the town once it
## has crumbs to spare (AGE).
const FLOCKS := {
	"town": [Vector2i(36, 25), Vector2i(24, 31), Vector2i(76, 29), Vector2i(22, 4), Vector2i(62, 23)],
	"overworld": [Vector2i(43, 39), Vector2i(53, 35), Vector2i(44, 59), Vector2i(56, 59)],
}
const AGE := 1
const BIRDS := 4
## How near the hero comes before they are off, in pixels, and how many
## seconds the spot is left alone before they are back.
const SCARE := 40.0
## The same for a hero people fear, and for one they love (Pebbles.side, told too).
const SCARES := {-2: 84.0, 2: 15.0}
const BACK := 8.0
## Their flight: how fast, and for how long it is seen.
const SPEED := 120.0
const SEEN := 1.4
## Seconds between two hops, and how far one goes.
const PECK := Vector2(0.5, 2.5)
const HOP := 7.0
const HOP_SPEED := 40.0

## Told each second by the feature; null until then.
var hero: Node2D
var side := 0
var night := false
## {spot, away (seconds until they are back, 0 while they are here), birds:
## [{sprite, home, goal, wait, way (of its flight)}]}.
var flocks: Array[Dictionary] = []
var _dice := RandomNumberGenerator.new()


## The flocks of `map`, each bird on open ground, a road's too, clear of
## `kept` (FarmAnimals.kept_on), under `actors`.
func _init(map: MapData, kept: Dictionary, actors: Node2D) -> void:
	add_to_group("decor")
	for spot: Vector2i in FLOCKS[map.id]:
		_dice.seed = hash([map.id, spot])
		var birds: Array[Dictionary] = []
		for bird in BIRDS:
			var cell := spot + Vector2i(bird % 2 * 2 - _dice.randi() % 2, bird / 2)
			if kept.has(cell) or not map.is_walkable(cell):
				continue
			var sprite := FarmAnimals.stand("sparrow", ["left", "right"][_dice.randi() % 2])
			sprite.speed_scale = _dice.randf_range(0.8, 1.3)
			sprite.add_to_group("decor")
			actors.add_child(sprite)
			var home := Vector2(cell * MapView.TILE) + Vector2(_dice.randi_range(3, 13), _dice.randi_range(6, 14))
			sprite.position = home
			birds.append({"sprite": sprite, "home": home, "goal": home, "wait": _dice.randf_range(0.0, PECK.y), "way": Vector2.ZERO})
		flocks.append({"spot": Herd.foot(spot), "away": 0.0, "birds": birds})


## Gone to roost, or down again in the morning.
func sleep(asleep: bool) -> void:
	night = asleep
	for flock in flocks:
		_settle(flock)


func _process(delta: float) -> void:
	if night:
		return
	var viewport := get_viewport()
	var view := (viewport.get_canvas_transform().affine_inverse() * viewport.get_visible_rect()).grow(Herd.REST_MARGIN)
	for flock in flocks:
		if not view.has_point(flock["spot"]):
			if flock["away"] > 0.0:
				_settle(flock)
			continue
		var near: bool = is_instance_valid(hero) and hero.global_position.distance_to(flock["spot"]) < SCARES.get(side, SCARE)
		if near and flock["away"] <= 0.0:
			_scatter(flock)
		elif flock["away"] > 0.0:
			flock["away"] -= delta
			if near:
				flock["away"] = maxf(flock["away"], BACK - SEEN)
			elif flock["away"] <= 0.0:
				_come_down(flock)
		for bird: Dictionary in flock["birds"]:
			_live(bird, flock["away"], delta)


## Where they peck, at once: nobody saw them come.
func _settle(flock: Dictionary) -> void:
	flock["away"] = 0.0
	for bird: Dictionary in flock["birds"]:
		bird["goal"] = bird["home"]
		bird["sprite"].position = bird["home"]
		_land(bird)
		bird["sprite"].visible = not night


## All off at once, each its own way, away from the hero and up.
func _scatter(flock: Dictionary) -> void:
	flock["away"] = BACK
	for bird: Dictionary in flock["birds"]:
		var sprite: AnimatedSprite2D = bird["sprite"]
		var side := signf(sprite.global_position.x - hero.global_position.x + _dice.randf_range(-6.0, 6.0))
		bird["way"] = Vector2(side * _dice.randf_range(0.5, 1.0), -_dice.randf_range(0.5, 0.9)).normalized()
		_take_wing(sprite, side)


## Down from over the roofs to where they pecked.
func _come_down(flock: Dictionary) -> void:
	for bird: Dictionary in flock["birds"]:
		var sprite: AnimatedSprite2D = bird["sprite"]
		bird["goal"] = bird["home"]
		var side: float = -signf(bird["way"].x)
		sprite.position = bird["home"] - Vector2(side, -0.7) * SPEED * SEEN * _dice.randf_range(0.7, 1.0)
		sprite.visible = true
		_take_wing(sprite, side)


## Flying, over everything, its shadow left behind.
func _take_wing(sprite: AnimatedSprite2D, side: float) -> void:
	sprite.play("fly_right" if side > 0.0 else "fly_left")
	sprite.z_index = 50
	(sprite.get_child(0) as Node2D).visible = false


func _land(bird: Dictionary) -> void:
	var sprite: AnimatedSprite2D = bird["sprite"]
	sprite.play("idle_left" if String(sprite.animation).ends_with("left") else "idle_right")
	sprite.z_index = 0
	(sprite.get_child(0) as Node2D).visible = true
	bird["wait"] = _dice.randf_range(PECK.x, PECK.y)


## A frame of one bird: away over the roofs, on its way down or to its next
## crumb, or pecking until it hops.
func _live(bird: Dictionary, away: float, delta: float) -> void:
	var sprite: AnimatedSprite2D = bird["sprite"]
	if away > 0.0:
		sprite.position += bird["way"] * SPEED * delta
		sprite.visible = away > BACK - SEEN
		return
	if sprite.position != bird["goal"]:
		var flying := String(sprite.animation).begins_with("fly")
		sprite.position = sprite.position.move_toward(bird["goal"], (SPEED if flying else HOP_SPEED) * delta)
		if sprite.position == bird["goal"]:
			_land(bird)
		return
	bird["wait"] -= delta
	if bird["wait"] <= 0.0:
		bird["goal"] = bird["home"] + Vector2(_dice.randf_range(-HOP, HOP), _dice.randf_range(-HOP, HOP) / 2.0).round()
		sprite.play("walk_right" if bird["goal"].x > sprite.position.x else "walk_left")
