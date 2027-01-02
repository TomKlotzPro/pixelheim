class_name Herd
extends Node
## areas: town night
## The town's farm animals as they live (PIX-387): each stands a while, then
## steps to a cell beside it in its patch that no other stands on or is bound
## for (FarmAnimals.step), slowly, playing its walk, turned the way it goes;
## from dusk's end to dawn all sleep where they stand. Off the screen they
## rest as foes do (EnemyPeace.rests, PIX-360): nothing moves or plays until its
## edge comes within REST_MARGIN. Each animal throws dice of its own, seeded by its place in
## the plan, so the herd draws none of the world's (a kill's loot is the
## same with or without it). Standing among the actors, sorted by their
## feet, each with a body at its feet the hero bumps into (PIX-389): none
## steps into him or a villager, and one he stands facing steps aside, awake
## or asleep, so none ever shuts the way (a pig at the sty's gate by night).

## Each kind's pace, in pixels a second: what its drawn foot goes back in a
## frame of its walk, times the frames a second, so no foot slides.
const SPEED := {"hen": 14.0, "chick": 7.0, "sheep": 9.6, "pig": 9.6, "cow": 10.8, "bull": 10.8, "horse": 13.8}
## Ours are drawn at the world's own size.
## shortcut: only test_figures still asks, drop it when that file does.
const SCALE := 1.0
## Seconds standing between two steps.
const STAND := Vector2(2.0, 7.0)
## Where in its cell an animal's feet stand.
const FOOT := Vector2(8, 13)
## How far past the screen's edge an animal still lives, as a foe
## (EnemyPeace.REST_MARGIN).
const REST_MARGIN := 6.0 * MapView.TILE
## Every animal's picture is in it (the water shows them, WaterMirror).
const GROUP := "herd"
## Each kind's body, in pixels: its feet, inside its cell with room
## between two side by side.
const BODY := {"hen": Vector2(8, 6), "chick": Vector2(6, 5), "sheep": Vector2(12, 6), "pig": Vector2(12, 6), "cow": Vector2(14, 6), "bull": Vector2(14, 6), "horse": Vector2(14, 6)}

## {sprite, body, kind, cell, area, dice, wait, goal (while it walks),
## shooed (walking off from the hero), resting, way (the cells it leaves by)}.
var animals: Array[Dictionary] = []
var asleep := false
## The cells stood on or walked to.
var _taken := {}


## The herd of `plan` (FarmAnimals.plan_herd), its sprites under `actors`.
func _init(plan: Array[Dictionary], actors: Node2D) -> void:
	add_to_group("decor")
	for index in plan.size():
		var entry := plan[index]
		var dice := RandomNumberGenerator.new()
		dice.seed = hash([index, entry["cell"]])
		var sprite := FarmAnimals.stand(entry["sheet"], "right" if dice.randi() % 2 == 0 else "left")
		# No two peck, chew or walk in time.
		sprite.speed_scale = dice.randf_range(0.8, 1.2)
		sprite.position = foot(entry["cell"])
		sprite.add_to_group("decor")
		sprite.add_to_group(GROUP)
		actors.add_child(sprite)
		# Moved by hand, never pushed: it holds rather than walk into anyone.
		var body := AnimatableBody2D.new()
		body.sync_to_physics = false
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = BODY[entry["kind"]]
		shape.shape = rect
		shape.position = Vector2(0, -rect.size.y / 2.0 + 1.0)
		body.add_child(shape)
		body.position = sprite.position
		body.add_to_group("decor")
		actors.add_child(body)
		_taken[entry["cell"]] = true
		animals.append({"sprite": sprite, "body": body, "kind": entry["kind"], "cell": entry["cell"], "area": entry["area"], "dice": dice, "wait": dice.randf_range(0.0, STAND.y), "resting": false})


## A cell's spot for an animal's feet, in its map's pixels.
static func foot(cell: Vector2i) -> Vector2:
	return Vector2(cell * MapView.TILE) + FOOT


## Asleep (the night) or awake where they stand.
func sleep(night: bool) -> void:
	asleep = night
	for animal in animals:
		var sprite: AnimatedSprite2D = animal["sprite"]
		_pose(sprite, "sleep" if night else ("walk" if animal.has("goal") else "idle"))
		if animal["resting"]:
			sprite.pause()


## Wren's horse leaves the Reach with Wren, the day they move in: on its own four
## feet along `way`, for as long as anybody sees it.
func see_off_horse(map: MapData) -> void:
	if FarmAnimals.WREN not in GameState.settlement.settlers:
		return
	var gate := Bearing.before_way_out(map, "town")
	for animal in animals:
		if animal["kind"] == "horse" and not animal.has("way"):
			var from: Vector2i = animal.get("goal", animal["cell"])
			animal["way"] = Packs.route(Packs.route_grid(map, Packs.route_area(from, gate, 4)), from, gate).slice(1)
			animal["wait"] = 0.0


func _gone(animal: Dictionary) -> void:
	animal["sprite"].queue_free()
	animal["body"].queue_free()
	_taken.erase(animal["cell"])
	_taken.erase(animal.get("goal"))
	animals.erase(animal)


## The report's animals=: the town's age, how many of each kind, and
## `asleep` while they sleep (4:bull1,chick6,cow2,hen7,pig3,sheep5:asleep).
func describe() -> String:
	var counts := {}
	for animal in animals:
		counts[animal["kind"]] = int(counts.get(animal["kind"], 0)) + 1
	var kinds: PackedStringArray = []
	for kind: String in counts:
		kinds.append("%s%d" % [kind, counts[kind]])
	kinds.sort()
	return "%d:%s%s" % [GameState.town_tier(), ",".join(kinds), ":asleep" if asleep else ""]


func _process(delta: float) -> void:
	var viewport := get_viewport()
	var view := (viewport.get_canvas_transform().affine_inverse() * viewport.get_visible_rect()).grow(REST_MARGIN)
	for animal in animals:
		var sprite: AnimatedSprite2D = animal["sprite"]
		var resting := not view.has_point(sprite.global_position)
		if resting and animal.has("way"):
			_gone.call_deferred(animal)
		if resting != animal["resting"]:
			animal["resting"] = resting
			if resting:
				sprite.pause()
			else:
				sprite.play()
		if not resting and (not asleep or animal.has("shooed") or animal.has("way")):
			_live(animal, delta)


## The hero on `hero` facing `cell`: an animal standing there, or bound
## there, steps aside to a free cell of its patch (or ends its step), awake
## or asleep, and lies down again there if it's night.
func shoo(hero: Vector2i, cell: Vector2i) -> void:
	for animal in animals:
		if animal.has("goal"):
			if animal["goal"] == cell or animal["cell"] == cell:
				animal["shooed"] = true
				_pose(animal["sprite"], "walk")
			continue
		if animal["cell"] != cell or is_instance_valid(animal.get("heart")):
			continue
		var taken := _taken.duplicate()
		taken[hero] = true
		var next := FarmAnimals.step(animal["area"], cell, taken, animal["dice"])
		if next != cell:
			animal["shooed"] = true
			_set_off(animal, next)
			# It says so as it goes (PIX-413): a hen clucks, the bull lows.
			Sound.play("animal_%s" % animal["kind"])


## The hero's hand on the one nearest `cell`, which they face (it may be stepping
## aside from them): a heart over it, as over their own animal. Whether one was there.
func stroke(cell: Vector2i) -> bool:
	var reach := float(MapView.TILE)
	var under := {}
	for animal in animals:
		var off: float = (animal["sprite"] as Node2D).position.distance_to(foot(cell))
		if off <= reach and not animal.has("way"):
			reach = off
			under = animal
	if under.is_empty():
		return false
	var sprite: AnimatedSprite2D = under["sprite"]
	under["wait"] = maxf(under["wait"], STAND.x)
	under["heart"] = PetLight.heart(sprite, Vector2(0, Ink.crown(sprite.sprite_frames, [sprite.animation], sprite.offset) - 2.0))
	return true


## How the hens take the hero on `hero` (Pebbles): to them, 1, whom people love; off, -1,
## from one they fear; and 0, as hens. Within so many cells of them, and faster.
const SEES := 4.0
const HURRIES := 1.8


func hens_see(hero: Vector2i, how: int) -> void:
	for animal in animals:
		if animal["kind"] not in ["hen", "chick"]:
			continue
		animal.erase("sees")
		if how != 0 and not asleep and Vector2(animal["cell"] - hero).length() <= SEES:
			animal["sees"] = [hero, how]
			animal["wait"] = minf(animal["wait"], 0.4 * animal["sprite"].speed_scale)


## The cell beside `animal` it goes to for the hero it sees: no nearer than beside them,
## where it stands if none is better.
func _for_hero(animal: Dictionary) -> Vector2i:
	var hero: Vector2i = animal["sees"][0]
	var how: int = animal["sees"][1]
	var best: Vector2i = animal["cell"]
	for way: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var next: Vector2i = animal["cell"] + way
		if next in animal["area"] and not _taken.has(next) and next != hero and how * (next - hero).length_squared() < how * (best - hero).length_squared():
			best = next
	return best


## A frame of one animal's day: walking on to its goal, or standing until
## it steps again.
func _live(animal: Dictionary, delta: float) -> void:
	var sprite: AnimatedSprite2D = animal["sprite"]
	var body: AnimatableBody2D = animal["body"]
	if animal.has("goal"):
		var goal := foot(animal["goal"])
		var to := sprite.position.move_toward(goal, SPEED[animal["kind"]] * sprite.speed_scale * delta)
		# Held while the hero or a villager stands in its way.
		if body.test_move(body.global_transform, to - sprite.position):
			return
		sprite.position = to
		body.position = to
		if to.is_equal_approx(goal):
			_taken.erase(animal["cell"])
			animal["cell"] = animal["goal"]
			animal.erase("goal")
			animal.erase("shooed")
			animal["wait"] = (animal["dice"] as RandomNumberGenerator).randf_range(STAND.x, STAND.y)
			sprite.speed_scale = animal["calm"]
			_pose(sprite, "sleep" if asleep else "idle")
		return
	if animal.has("way"):
		if animal["way"].is_empty():
			_gone.call_deferred(animal)
		else:
			_set_off(animal, animal["way"].pop_front())
		return
	animal["wait"] -= delta
	if animal["wait"] > 0.0:
		return
	var cell: Vector2i = animal["cell"]
	var next := _for_hero(animal) if animal.has("sees") else FarmAnimals.step(animal["area"], cell, _taken, animal["dice"])
	if next == cell or FarmAnimals.elbowed(animal["kind"], next, _taken, cell) or body.test_move(body.global_transform, Vector2(next - cell) * MapView.TILE):
		animal["wait"] = STAND.x
		return
	_set_off(animal, next)


## An animal setting off for `next`, beside its cell.
func _set_off(animal: Dictionary, next: Vector2i) -> void:
	var sprite: AnimatedSprite2D = animal["sprite"]
	var cell: Vector2i = animal["cell"]
	_taken[next] = true
	animal["goal"] = next
	sprite.speed_scale = animal.get_or_add("calm", sprite.speed_scale) * (HURRIES if animal.has("sees") or animal.has("way") else 1.0)
	_pose(sprite, "walk", Gait.dir_of(next - cell))


## `sprite` doing `action`, turned `dir`, or still turned as it is.
static func _pose(sprite: AnimatedSprite2D, action: String, dir := "") -> void:
	var now := String(sprite.animation)
	sprite.play("%s_%s" % [action, FigureArt.side(sprite, dir) if dir != "" else now.substr(now.find("_") + 1)])
