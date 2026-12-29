class_name DeerHerd
extends Node
## areas: travel field night +overworld* +deepwood*
## A herd of deer at the edge of its woods (DeerGrounds says where and when).
## They feed and drift together, one of them always on watch. When the hero comes
## its head goes up, then all of theirs, quite still; nearer, or if the hero rolls
## or fights, they are off to the trees in long bounds, the fawn last. A hero who
## stands still long enough is forgotten: the heads go down again, and the fawn
## comes a few steps nearer to look, until its mother stamps. They block nothing,
## no foe or rule knows of them, and their dice are their own (as Herd's).

## How near the hero comes before the heads go up, and before they are off; how
## much further they must be to be forgotten (pixels).
const SEES := 96.0
const SHY := 64.0
const LETS_BE := 24.0
## A roll or a blow is seen from this far.
const STARTLES := 150.0
## How many seconds the hero stands still before they feed again; how near the
## fawn then comes to look, how far from the others, and its pace.
const PATIENCE := 5.0
const NEAREST := 42.0
const VENTURES := 84.0
const TROTS := 14.0
## Where each stands round the herd's middle, in pixels, as DeerGrounds.HERD
## counts them: the one on watch out in front, the stag behind and apart.
const STAND: Array[Vector2] = [Vector2(-42, 5), Vector2(38, -9), Vector2(10, 13), Vector2(34, 22), Vector2(-2, -15)]
## Two feed no nearer one another than this.
const ROOM := Vector2(24, 9)
## Their pace as they feed, and leaving for the woods with nobody after them, or
## with Reduce motion.
const PACE := 11.0
const LEAVES := 20.0
const HURRIES := 32.0
## Seconds between two moves of one that feeds, and between two watches.
const FEEDS := Vector2(4.0, 12.0)
const WATCHES := Vector2(7.0, 13.0)
## How far apart they set off, in seconds, and how much later still the fawn does.
const FOLLOWS := 0.16
const FAWN_LAGS := 0.3
## By night their coats sink into the dark more than a figure's do: they are to be
## found, not shown.
const BY_NIGHT := Color(0.66, 0.7, 0.86)
const DARKENS := 4.0
## How near the hero hears their hooves, in pixels, and how softly.
const EARSHOT := 190.0
const SOFT_DB := -8.0

## "feeds", "looks", "trusts", "flees", "lies", "leaves" (the hour is over) or
## "gone" (nobody to be seen).
var mood := "gone"
var deer: Array[Deer] = []
## Told each second by the feature; null until then, and past a map's line.
var world: World
var watch: Deer
## Alone, of an evening, where they are not; null where none goes round.
var fox: Fox
## Where they are this turn (DeerGrounds.place).
var place := {}
var _id := ""
var _hours := ""
## What is about to happen: [in how many seconds, what].
var _soon: Array[Array] = []
var _still := 0.0
var _was := Vector2.INF
var _met := false
var _dice := RandomNumberGenerator.new()


func _init(kinds: Array[String], view: MapView) -> void:
	add_to_group("decor")
	_id = view.data.id
	for kind in kinds:
		var one := Deer.new(kind)
		one.hide()
		deer.append(one)
		view.actors.add_child(one)
		one.sprite.frame_changed.connect(_heard.bind(one))
	watch = deer[0]


## As the map is drawn, the clock at `steps`: where they would be by now.
func set_out(steps: float) -> void:
	_hours = DeerGrounds.hours(steps)
	_settle(steps)
	for i in deer.size():
		if _hours == "" or (_hours == "lies" and i >= _beds().size()):
			continue
		deer[i].position = _spot(i)
		deer[i].modulate = _coat()
		deer[i].show()
		deer[i].reset_physics_interpolation()
	_take_up()


## Each second: what the hour asks of them, walking there out of the woods or back.
func keep_hours(steps: float) -> void:
	var now := DeerGrounds.hours(steps)
	if now == _hours or mood == "flees":
		return
	_hours = now
	if deer.all(func(one: Deer) -> bool: return not one.visible):
		_settle(steps)
	_soon.clear()
	for i in deer.size():
		var one := deer[i]
		var stays := now == "feeds" or (now == "lies" and i < _beds().size())
		if stays and not one.visible:
			one.position = _wood(one, _middle())
			one.show()
			one.reset_physics_interpolation()
		if one.visible:
			create_tween().tween_property(one, "modulate", _coat(), DARKENS)
			one.walk(_spot(i) if stays else _wood(one, _middle()), LEAVES, ("sleep" if now == "lies" else "graze") if stays else "gone")
	mood = "leaves" if now == "" else now
	if now == "feeds":
		_soon.append([_wood(watch, _middle()).distance_to(_middle()) / LEAVES, _take_up])


## This turn's place and throws.
func _settle(steps: float) -> void:
	var turn := DeerGrounds.turn(steps)
	place = DeerGrounds.place(_id, turn)
	_dice.seed = hash([DeerGrounds.SEED, _id, turn])
	_met = false


## At what the hour asks, where they stand.
func _take_up() -> void:
	mood = "gone" if _hours == "" else _hours
	for one in deer:
		if not one.visible:
			continue
		one.stand("sleep" if mood == "lies" else "graze", _dice.randf() - 0.5)
		one.sprite.frame = _dice.randi() % 2
	if mood == "feeds":
		_feed()


func _feed() -> void:
	mood = "feeds"
	_soon.clear()
	for one in deer:
		_soon.append([_dice.randf_range(0.3, 1.6), one.stand.bind("idle" if one == watch else "graze")])
	_drift()


func _drift() -> void:
	for one in deer:
		_soon.append([_dice.randf_range(FEEDS.x, FEEDS.y), _step.bind(one)])
	_soon.append([_dice.randf_range(WATCHES.x, WATCHES.y), _change_watch])


## A few steps on, where there is grass and room; to its place for one a hero
## stopped on its way out of the wood.
func _step(one: Deer) -> void:
	_soon.append([_dice.randf_range(FEEDS.x, FEEDS.y), _step.bind(one)])
	if one == watch or one.doing != "graze":
		return
	var to := one.position + Vector2(_dice.randf_range(-22.0, 22.0), _dice.randf_range(-7.0, 7.0))
	if not _on_grass(one.position):
		to = _spot(deer.find(one))
	if _on_grass(to) and deer.all(func(other: Deer) -> bool: return other == one or absf(other.position.x - to.x) > ROOM.x or absf(other.position.y - to.y) > ROOM.y):
		one.walk(to, PACE * (0.75 if one.kind == "fawn" else 1.0))


## The next one's head is up before this one's goes down. The fawn never watches.
func _change_watch() -> void:
	var next := deer[_dice.randi() % deer.size()]
	if next != watch and next.kind != "fawn" and next.doing == "graze":
		next.stand("idle")
		_soon.append([1.6, watch.stand.bind("graze")])
		watch = next
	_soon.append([_dice.randf_range(WATCHES.x, WATCHES.y), _change_watch])


func _physics_process(delta: float) -> void:
	if world == null or mood == "gone":
		return
	for one: Array in _soon.duplicate():
		one[0] -= delta
		if one[0] <= 0.0:
			_soon.erase(one)
			(one[1] as Callable).call()
	if deer.all(func(one: Deer) -> bool: return not one.visible):
		mood = "gone"
		SeenThrough.runs = null
		return
	var hero := world.player
	if mood == "flees" or hero == null:
		return
	_still = _still + delta if hero.global_position == _was else 0.0
	_was = hero.global_position
	var near := _nearest(hero)
	if (near < SHY and (mood != "trusts" or _still == 0.0)) or (near < STARTLES and (hero.dodging or hero.attacking or hero.casting)):
		_flee(hero.global_position - _shift())
	elif mood in ["lies", "leaves"]:
		return
	elif near < SEES and (mood == "feeds" or (mood == "trusts" and _still == 0.0)):
		_look(hero)
	elif mood in ["looks", "trusts"] and near > SEES + LETS_BE:
		_feed()
	elif mood == "looks" and _still > PATIENCE:
		_trust(hero)
	elif mood == "looks":
		for one in deer:
			if one.doing == "look":
				one.look(hero.global_position)


## Every head up, the one on watch first.
func _look(hero: Player) -> void:
	mood = "looks"
	_soon.clear()
	for i in deer.size():
		var late := 0.0 if deer[i] == watch else 0.3 + i * 0.17 + _dice.randf() * 0.15
		_soon.append([late, func() -> void: deer[i].look(hero.global_position)])


## They have forgotten a hero who doesn't move, but for the one on watch. The
## fawn hasn't: it comes to see, stops, comes nearer, until its mother stamps.
func _trust(hero: Player) -> void:
	mood = "trusts"
	_soon.clear()
	for i in deer.size():
		if deer[i] != watch:
			_soon.append([0.4 + i * 0.7, deer[i].stand.bind("graze")])
	var young := deer.filter(func(one: Deer) -> bool: return one.kind == "fawn")
	if young.is_empty() or _met:
		_soon.append([3.0, _drift])
		return
	_met = true
	var fawn: Deer = young[0]
	var mother: Deer = deer[2]
	var home := fawn.position
	var way := hero.global_position - _shift() - home
	way = way.limit_length(maxf(way.length() - NEAREST, 0.0)).limit_length(VENTURES)
	var half := way.length() / 2.0 / TROTS
	var at := 4.5
	for leg in 2:
		_soon.append([at, fawn.walk.bind(home + way * (leg + 1) / 2.0, TROTS, "look")])
		at += half + 1.6
	_soon.append([at + 0.6, func() -> void:
		mother.look(fawn.global_position)
		mother.stand("stamp", fawn.position.x - mother.position.x)
		_sound(mother, 0.0)])
	_soon.append([at + 1.1, func() -> void: fawn.look(mother.global_position)])
	_soon.append([at + 1.7, func() -> void: fawn.walk(home, HURRIES) if GameState.settings.reduce_motion else fawn.bound(home, "graze")])
	_soon.append([at + 3.4, func() -> void: mother.stand("idle" if mother == watch else "graze")])
	_soon.append([at + 4.0, _drift])


## Off to the woods: the nearest to who comes, then those ahead, so that none
## runs another down, the fawn last.
func _flee(from: Vector2) -> void:
	mood = "flees"
	_soon.clear()
	var first := deer.filter(func(one: Deer) -> bool: return one.visible)
	var near: Deer = first.reduce(func(a: Deer, b: Deer) -> Deer: return a if a.position.distance_to(from) <= b.position.distance_to(from) else b)
	var way := (_wood(near, from) - near.position).normalized()
	var turn := func(one: Deer) -> float: return 1e5 if one.kind == "fawn" else -1e5 if one == near else -one.position.dot(way)
	first.sort_custom(func(a: Deer, b: Deer) -> bool: return turn.call(a) < turn.call(b))
	var calm := GameState.settings.reduce_motion
	for i in first.size():
		var one: Deer = first[i]
		var to := _wood(one, from)
		var late := i * FOLLOWS + (_dice.randf() * 0.08 if i > 0 else 0.0) + (FAWN_LAGS if one.kind == "fawn" else 0.0)
		if i > 0:
			_soon.append([late * 0.4, one.look.bind(from + _shift())])
		_soon.append([late, one.walk.bind(to, HURRIES, "gone") if calm else one.bound.bind(to)])
	if not calm:
		SeenThrough.runs = first[0]


# --- Where ---------------------------------------------------------------------

func _beds() -> Array:
	return place["beds"]


func _middle() -> Vector2:
	return Vector2((place["meadow"] as Rect2i).get_center() * MapView.TILE)


func _coat() -> Color:
	return BY_NIGHT if _hours == "lies" else Color.WHITE


## Where the `i`-th of them is at this hour.
func _spot(i: int) -> Vector2:
	return Herd.foot(_beds()[i]) if _hours == "lies" else _middle() + STAND[i]


## Where in the woods `one` is gone from someone standing `from`: away from them,
## each on a way of its own beside the others'. By night each lies apart, and
## goes from its own bed (from the meadow's middle, one ran through the hero).
func _wood(one: Deer, from: Vector2) -> Vector2:
	var at_first := one.position if mood in ["lies", "flees"] and _hours == "lies" else _middle()
	var best := Vector2.ZERO
	var most := -INF
	for cell: Vector2i in place["woods"]:
		var at := Herd.foot(cell)
		var away := (at - at_first).normalized().dot((at_first - from).normalized())
		if away > most:
			most = away
			best = at
	return best + STAND[deer.find(one)]


func _on_grass(at: Vector2) -> bool:
	return Rect2((place["meadow"] as Rect2i).position * MapView.TILE, (place["meadow"] as Rect2i).size * MapView.TILE).has_point(at)


## From their own space to the world's: past a map's line the two differ.
func _shift() -> Vector2:
	return deer[0].global_position - deer[0].position


func _nearest(hero: Player) -> float:
	return deer.filter(func(one: Deer) -> bool: return one.visible).map(func(one: Deer) -> float: return one.global_position.distance_to(hero.global_position)).min()


# --- Heard ---------------------------------------------------------------------

## Hooves in the grass as one comes down.
func _heard(one: Deer) -> void:
	if one.doing == "leap" and one.sprite.frame in [1, 4]:
		_sound(one, SOFT_DB)


func _sound(one: Deer, db: float) -> void:
	if world != null and world.player != null and one.global_position.distance_to(world.player.global_position) < EARSHOT:
		Sound.play("step_grass", true, 1.0, db)
