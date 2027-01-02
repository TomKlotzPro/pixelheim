class_name Column
extends Node2D
## areas: story combat +summit*
## The crown's people behind the hero, two by two, along the very way the hero
## walked: they need no route of their own and never cut a corner through a rock.
## Who they are is Ascent.column's; what happens to them on the way is the map's
## own (MarchRoad, SummitFight).

## The first pair from the hero, each pair from the one before, and how far off
## the way each of the two walks.
const FIRST := 25.0
const ROW := 16.0
const ROW_ON_THE_ROAD := 23.0
const ASIDE := 7.0
## One in so many torches lights the ground, and no more than so many of them:
## a map takes fifteen lights on a piece of ground (Lights).
const LIT := 3
const MOST_LIT := 8
const CATCHES_UP := 150.0
const STEP := 3.0

var world: World
var people: Array[Marcher] = []
## The way: its points, how far along it each is, and where on it they come
## out into sight (under a gate, out of a door).
var _way := PackedVector2Array()
var _far := PackedFloat32Array()
var _seen_from := 0.0
var halted := false
var row := ROW
## They wait so far behind the hero, one behind another, where it is narrow.
var narrow := false


## Along `way`, from behind everybody to where the hero stands now, in sight
## from `seen_from` px along it.
func _init(of: World, way: Array[Vector2], seen_from := 0.0) -> void:
	world = of
	name = "column"
	row = ROW_ON_THE_ROAD if of.map.id == Ascent.ROAD else ROW
	y_sort_enabled = true
	_seen_from = seen_from
	for at in way:
		_goes_by(at)


func _ready() -> void:
	var lit := 0
	var had := {}
	var torches := 0
	for who: Dictionary in Ascent.column(GameState):
		var holds := "torch"
		# No banner in the first pair: it would hang over the hero.
		if people.size() > 1 and not had.has(who["group"]) and who["group"] != "village":
			had[who["group"]] = true
			holds = "banner"
		else:
			torches += 1
		var lights := holds == "torch" and torches % LIT == 1 and lit < MOST_LIT
		lit += int(lights)
		var one := Marcher.new(world, who, holds, lights)
		one.name = "marcher_%d" % people.size()
		people.append(one)
		one.along = length() - behind(people.size() - 1)
		one.position = _spot(one, people.size() - 1)
		add_child(one)


func length() -> float:
	return _far[-1] if not _far.is_empty() else 0.0


func behind(i: int) -> float:
	@warning_ignore("integer_division")
	return FIRST + row * (i / 2) if not narrow else FIRST + row * 0.6 * i


func _goes_by(at: Vector2) -> void:
	if _way.is_empty():
		_far.append(0.0)
	else:
		_far.append(_far[-1] + _way[-1].distance_to(at))
	_way.append(at)


## Where the way is `along` px from its beginning.
func at(along: float) -> Vector2:
	var i := clampi(_far.bsearch(along), 1, _way.size() - 1)
	return _way[i - 1].lerp(_way[i], clampf(inverse_lerp(_far[i - 1], _far[i], along), 0.0, 1.0))


func _spot(one: Marcher, i: int) -> Vector2:
	var on := at(one.along)
	var heads := (at(one.along + 9.0) - at(one.along - 9.0)).normalized()
	var side := 0.0 if narrow else ASIDE * (1.0 if i % 2 == 0 else -1.0)
	var spot := on + heads.orthogonal() * side
	if world.map != null and not world.map.is_walkable(Packs.cell_of(spot)):
		side = 0.0
	one.aside = move_toward(one.aside, side, 0.6)
	return on + heads.orthogonal() * one.aside


func _process(delta: float) -> void:
	var hero := world.player.global_position
	if hero.distance_to(_way[-1]) > STEP and hero.distance_to(_way[-1]) < 200.0:
		_goes_by(hero)
	for i in people.size():
		var one := people[i]
		if one.goal != Vector2.INF or one.has_meta("posted"):
			continue
		var to := length() - behind(i)
		if halted:
			to = one.along
		if to > one.along:
			one.along = move_toward(one.along, to, CATCHES_UP * delta)
			one.step(_spot(one, i), delta)
		else:
			one.stand(delta)
		one.visible = one.along >= _seen_from


## Back in the file wherever they have been, by the way.
func falls_in(one: Marcher) -> void:
	one.remove_meta("posted")


func of(group: String) -> Array[Marcher]:
	var out: Array[Marcher] = []
	for one in people:
		if one.group == group and one.visible:
			out.append(one)
	return out


## Of `group`, or whoever comes first if nobody of it is here.
func some(group: String, count: int) -> Array[Marcher]:
	var out := of(group)
	if out.is_empty():
		out = people.filter(func(one: Marcher) -> bool: return one.visible)
	return out.slice(0, count)
