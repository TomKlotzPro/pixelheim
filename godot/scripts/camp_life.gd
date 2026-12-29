class_name CampLife
extends RefCounted
## areas: combat field night
## What a foe does at its pack's camp while no hero is about (EnemyPeace.camp).
## Of its folk the first sits by the fire, the second keeps watch where one
## comes from, its back to the light, and the third goes from the log to the
## tent and stops by whoever sits; of beasts one lies in the warmth and the
## others drift. Asleep, each lies on its own side of the fire. They stay far
## longer than they walk, and one of a pack walks at a time. Its dice are its
## own (the spawn, the day, its place in the pack), so the world's fall as they
## did, and it decides only as a stay ends.

const SITS := "sits"
const WATCHES := "watches"
const GOES := "roams"
const DRIFTS := "drifts"
const SLEEPS := "sleeps"
## A pack's parts in its order: its folk's, and its beasts'.
const FOLK: Array[String] = [SITS, WATCHES, GOES]
const BEASTS: Array[String] = [SITS, DRIFTS, DRIFTS]
## Drawn with the folk, but it lies by a fire as a beast does.
const LUMP := "troll"
## They drift through a camp as through all else, by the world's dice, from
## wherever about it they are met.
const SPIRITS: Array[String] = ["ghost", "shade"]
## The sides of a fire one sits or lies on, best first: beside it, before it
## at a corner, behind it at one. Never straight behind it, in its smoke, nor
## straight before it, its back hiding the flame.
const SIDES: Array[Vector2] = [Vector2(-1, 0.1), Vector2(1, 0.1), Vector2(-0.8, 0.6), Vector2(0.8, 0.6), Vector2(-0.8, -0.6), Vector2(0.8, -0.6)]
## Half a fire's ring and the gap one leaves before it, in pixels; how near it
## one stays at all, and how far off it the longest lies (an orc's axe before
## it).
const HEARTH := 12.0
const NEAREST := 20.0
const FURTHEST := 34.0
## How near two of them ever stay (a cell in a camp with fewer than NARROW to
## live on), how near one may lie over another, and the gap left between two
## side by side.
const APART := 1.5 * MapView.TILE
const NARROW := 10
const OVER := 1.4 * MapView.TILE
const GAP := 4.0
## What a tent hides of who stands behind it or against its side: this far
## from its middle, and this far up.
const HIDES := Vector2(2.2, 2.5) * MapView.TILE
## The rows a tree's crown hides over its foot.
const TALL := 4
## The most cells it walks to another place, and the longest it takes to
## (someone in its way): then it stays where it has come.
const WALK := 6
const WALK_S := 12.0
## The seconds of a stay, from and to: seated, one look of the watch's, one
## stop, one drift; and on one's feet before sitting down again.
const STAYS := {SITS: Vector2(10, 20), WATCHES: Vector2(3, 7), GOES: Vector2(5, 9), DRIFTS: Vector2(7, 14)}
const UP := Vector2(1.5, 3)
## How far out the watch stands, in cells from the fire.
const POST := Vector2(2, 3.7)
## How far off a road still draws the watch's eye, in cells, and how near one
## stops by what it looks at (the tent's middle is between its two cells).
const SEES := 7
const NEAR := {"tent": 2.8, "fire": 2.6, "log": 2.2, "bed": 2.2}

var foe: Enemy
var part := ""
## Its camp (`of`), shared by its pack.
var camp := {}
var dice := RandomNumberGenerator.new()
## Where it stays, or is on its way to, and what it looks at there.
var spot := Vector2.INF
var look := Vector2.DOWN
var walking := false
## How it is drawn there (`size`).
var drawn := Vector2.ZERO
## The seconds left of what it does, and how often it looks elsewhere before
## it moves on.
var left := 0.0
var looks := 0
## Whoever it has stopped by, who looks back at it.
var _host: Enemy


## The camp of `spawn`'s pack on `map`, its `pieces` as drawn (MapView.camps)
## and what `grew` round them (MapView.field): the middles of its fire, log, bed
## and tent, its home, the way one comes from and the cells it lives on; {} for
## a pack without one.
static func of(map: MapData, pieces: Dictionary, spawn: Dictionary, grew := {}) -> Dictionary:
	for tent: Vector2i in pieces:
		var piece: Dictionary = pieces[tent]
		if piece.get("spawn", "") != spawn["id"]:
			continue
		var camp := {"grew": grew, "home": Packs.middle(Vector2i(spawn["x"], spawn["y"])), "tent": Packs.middle(tent) + Vector2(MapView.TILE / 2.0, 0)}
		for part: String in ["fire", "log", "bed"]:
			if piece.has(part):
				camp[part] = Packs.middle(piece[part])
		if not camp.has("fire"):
			camp["fire"] = camp.get("log", camp["tent"])
		# Its own pieces hide nobody: they are what one comes to.
		camp["mine"] = pieces.keys().filter(func(cell: Vector2i) -> bool: return cell not in [tent, tent + Vector2i.RIGHT])
		var cells: Array[Vector2] = []
		var reach := int(Packs.rules()["wanderTiles"])
		for y in range(-reach, reach + 1):
			for x in range(-reach, reach + 1):
				var at := (camp["home"] as Vector2) + Vector2(x, y) * MapView.TILE
				var off := at - (camp["tent"] as Vector2)
				if not (absf(off.x) < HIDES.x and off.y < 1.0 and off.y > -HIDES.y) and stands(map, camp["home"], at):
					cells.append(at)
		camp["cells"] = cells
		for rows: int in [1, TALL]:
			var in_sight := cells.filter(func(at: Vector2) -> bool: return _seen(map, camp, at, 0.0, rows))
			if in_sight.size() >= NARROW:
				camp["cells"] = in_sight
		camp["way"] = _way_in(map, Packs.cell_of(camp["fire"]))
		return camp
	return {}


## Whether one may stay at `at`: open ground of its `home`'s region within its
## leash, off the ways and a cell off any door.
static func stands(map: MapData, home: Vector2, at: Vector2) -> bool:
	var cell := Packs.cell_of(at)
	if at.distance_to(home) > Packs.tiles("wanderTiles") or Hamlet.is_way(map.id, map.tile_at(cell)) or not Packs.walks_straight(map, at, at):
		return false
	return map.region_at(cell) == map.region_at(Packs.cell_of(home)) and not map.portals.has(cell) and not Packs.AROUND.any(func(step: Vector2i) -> bool: return map.portals.has(cell + step))


## Whether one at `at` is seen whole: nothing stands in the `rows` in front of
## it (a bush in the first, a tree's crown over TALL of them), nor `aside`
## pixels to its sides.
static func _seen(map: MapData, camp: Dictionary, at: Vector2, aside: float, rows: int) -> bool:
	var round_it := [Vector2(-aside, 0), Vector2(aside, 0), Vector2(0, 14)]
	for row in range(1, rows):
		for column: int in [-1, 0, 1]:
			round_it.append(Vector2(column, row) * MapView.TILE + Vector2(0, 14))
	return round_it.all(func(off: Vector2) -> bool:
		var cell := Packs.cell_of(at + off)
		# Some bushes one walks through, and they hide as much.
		var grown: String = camp["grew"].get(cell, "")
		return map.is_walkable(cell) and (grown == "" or Woods.size(grown).y <= MapView.TILE) or cell in camp["mine"])


## Which way one comes to a fire at `hearth` from: the nearest road, else
## where the ground lies open the furthest.
static func _way_in(map: MapData, hearth: Vector2i) -> Vector2:
	for far in range(2, SEES + 1):
		var way := Vector2.ZERO
		for along in range(-far, far + 1):
			for step: Vector2i in [Vector2i(along, -far), Vector2i(along, far), Vector2i(-far, along), Vector2i(far, along)]:
				if Hamlet.is_way(map.id, map.tile_at(hearth + step)):
					way += Vector2(step)
		if way != Vector2.ZERO:
			return way.normalized()
	var open := Vector2i.DOWN
	var furthest := -1
	for step: Vector2i in [Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT, Vector2i(-1, 1), Vector2i(1, 1), Vector2i.UP, Vector2i(-1, -1), Vector2i(1, -1)]:
		var far := range(2, SEES + 1).filter(func(cells: int) -> bool: return map.is_walkable(hearth + step * cells)).size()
		if far > furthest:
			furthest = far
			open = step
	return Vector2(open).normalized()


## Where one whose front reaches `front` pixels from its middle may stay at
## `camp` for `does` (a part, or SLEEPS), best first, and what it looks at
## there: [at, look] each.
static func places(map: MapData, camp: Dictionary, does: String, front: float) -> Array[Array]:
	var out: Array[Array] = []
	var fire: Vector2 = camp["fire"]
	var clear := minf(HEARTH + front, FURTHEST)
	match does:
		SITS, SLEEPS:
			# By a fire behind a roof one stays where the pack came, in sight:
			# Saltmere's captain showed his hat alone.
			if NightShadows.is_house(map.tile_at(Packs.cell_of(fire) + Vector2i(0, 2))):
				return [[camp["home"], fire - (camp["home"] as Vector2)]]
			# Those no tree hides first.
			for behind: bool in [false, true]:
				for side in SIDES:
					var at := (fire + side * clear).round()
					if stands(map, camp["home"], at) and _seen(map, camp, at, HEARTH, 1) and _seen(map, camp, at, HEARTH, TALL) != behind:
						out.append([at, fire - at])
			if out.is_empty() or does == SLEEPS:
				var near: Array[Vector2] = (camp["cells"] as Array[Vector2]).duplicate()
				near.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_squared_to(fire) < b.distance_squared_to(fire))
				for at in near:
					if at.distance_to(fire) > (clear if out else NEAREST):
						out.append([at, fire - at])
		WATCHES:
			var posts: Array[Vector2] = (camp["cells"] as Array[Vector2]).filter(func(at: Vector2) -> bool: return at.distance_to(fire) >= POST.x * MapView.TILE and at.distance_to(fire) <= POST.y * MapView.TILE)
			var out_there := func(at: Vector2) -> float: return (at - fire).normalized().dot(camp["way"])
			posts.sort_custom(func(a: Vector2, b: Vector2) -> bool: return out_there.call(a) > out_there.call(b))
			for at in posts:
				out.append([at, at - fire])
		GOES:
			for thing: String in ["log", "tent", "bed", "fire"]:
				for at: Vector2 in camp["cells"]:
					var to := (camp.get(thing, fire) as Vector2) - at
					if to.length() < (NEAR[thing] as float) * MapView.TILE and at.distance_to(fire) > clear:
						out.append([at, to])
		_:
			for at: Vector2 in camp["cells"]:
				if at.distance_to(fire) > clear:
					out.append([at, fire - at])
	return out


## How `frames` draw one `how` ("sit", "lie", or on its feet where they have no
## such picture), going right: how far its front reaches from its middle, and
## how wide it is.
static func size(frames: SpriteFrames, how: String) -> Vector2:
	var picture := frames.get_frame_texture(Figures.pick(frames, how if frames.has_animation(how + "_right") else "idle", "right"), 0)
	var ink := Ink.used(picture)
	return Vector2(ink.end.x - picture.get_width() / 2.0, ink.size.x)


## Whether two drawn `wide` and `other` across may stay `off` from each other:
## apart, and neither over the other's end; lying down (`lying`), as far apart
## whichever way.
static func clear_of(off: Vector2, wide: float, other: float, lying := false) -> bool:
	var beside := (wide + other) / 2.0 + GAP
	if lying:
		return off.length() >= maxf(APART, beside)
	return off.length() >= APART and (absf(off.x) >= beside or absf(off.y) >= OVER)


## Whether `who` is folk (they sit and keep watch), not a beast.
static func folk(who: Enemy) -> bool:
	return String(who.art["sheet"]).begins_with("foes/") and who.fighter["id"] != LUMP


## `pack` at its places on `day`, as if it had been there all along: its parts
## by its order, each where it stays, looking the right way. Made where nobody
## sees it: as the pack comes, and as it lies down or gets up by the hour.
static func settle(pack: Array, camp: Dictionary, day: int) -> void:
	var come := {true: 0, false: 0}
	var lives: Array[CampLife] = []
	var spirits: Array[CampLife] = []
	for i in pack.size():
		var who: Enemy = pack[i]
		who.peace.camp = null
		if camp.is_empty():
			continue
		var one := CampLife.new()
		one.foe = who
		one.camp = camp
		one.dice.seed = hash([who.spawn_id, day, i])
		if String(who.fighter["id"]) in SPIRITS:
			one.part = DRIFTS
			spirits.append(one)
			continue
		var parts := FOLK if folk(who) else BEASTS
		one.part = parts[mini(come[folk(who)], parts.size() - 1)]
		come[folk(who)] += 1
		who.peace.camp = one
		lives.append(one)
	for one in lives:
		var placed := one._pick()
		if not placed and one.part == SITS and not one.foe.peace.asleep:
			# No seat left by the fire.
			one.part = GOES if folk(one.foe) else DRIFTS
			placed = one._pick()
		if not placed:
			one._squeeze()
		one.foe.position = one.spot
		one.foe.reset_physics_interpolation()
		one.stay()
		one.left *= one.dice.randf()
		var frames := one.foe.sprite.sprite_frames
		one.foe.play(one.foe.peace.pose)
		one.foe.drawing.lain()
		one.foe.sprite.frame = one.dice.randi() % frames.get_frame_count(one.foe.sprite.animation)
	for one in spirits:
		if one._pick():
			one.foe.position = one.spot
			one.foe.reset_physics_interpolation()
			one.foe.face(one.look)


## A tick of it, nobody near.
func live(delta: float) -> void:
	foe.velocity = Vector2.ZERO
	left -= delta
	if walking and left > 0.0 and foe.global_position.distance_to(spot) > 1.0:
		foe.velocity = foe.route.heading(spot - foe.global_position, delta) * EnemyPeace.WANDER_SPEED
	elif walking:
		if left <= 0.0:
			spot = foe.global_position
		stay()
	elif left <= 0.0:
		_next()


## Back from a fight, or called off: to its place, and on with it.
func back() -> void:
	_set_off()


## At its place: down by the fire, or on its feet, looking at what it came for.
func stay() -> void:
	walking = false
	foe.face(look)
	foe.peace.take("lie" if foe.peace.asleep else "sit" if part == SITS else "idle")
	left = _seconds(STAYS[part])
	looks = 0 if part == SITS else dice.randi_range(3, 6) if part == WATCHES else dice.randi_range(0, 2)
	if _host != null and is_instance_valid(_host) and _host.peace.camp != null and not _host.peace.camp.walking and not _host.hunting:
		_host.face(foe.global_position - _host.global_position)


## A stay is over: another look round, up on its feet, or on to the next place.
func _next() -> void:
	var still := GameState.settings.reduce_motion
	if looks > 0 or still:
		looks -= 1
		left = _seconds(STAYS[part])
		# One way, then the other, and back to what it watches; a beast at
		# whoever is nearest.
		var turned := foe.facing != Gait.dir_of(look)
		foe.face(look if turned else _aside())
		return
	if part == SITS and foe.peace.pose != "idle":
		foe.peace.take("idle")
		left = _seconds(UP)
		return
	if _others().any(func(other: Enemy) -> bool: return other.spawn_id == foe.spawn_id and other.peace.camp != null and other.peace.camp.walking):
		left = _seconds(UP)
	elif (part == SITS and dice.randf() < 0.5) or not _pick():
		stay()
	else:
		_set_off()


func _set_off() -> void:
	walking = true
	foe.peace.take("idle")
	left = WALK_S


## Its next place for its part, clear of everyone's: false with none.
func _pick() -> bool:
	if _host != null and is_instance_valid(_host) and _host.peace.camp != null and not _host.hunting:
		_host.face(_host.peace.camp.look)
	_host = null
	var others := _others()
	var does := SLEEPS if foe.peace.asleep else part
	var from := spot
	drawn = size(foe.sprite.sprite_frames, "lie" if foe.peace.asleep else "sit" if part == SITS else "idle")
	if not foe.peace.asleep:
		# On its feet or seated, what it holds may be over another.
		drawn.y = minf(drawn.y, FigureArt.width(foe.art) + GAP)
	var open := places(foe.world.map, camp, does, drawn.x).filter(func(place: Array) -> bool: return (place[0] as Vector2).distance_to(from) > 1.0 and _clear(place[0], others))
	if from != Vector2.INF:
		var here := Packs.cell_of(foe.global_position)
		var grid := Packs.route_grid(foe.world.map, Rect2i(Packs.cell_of(foe.home), Vector2i.ONE).grow(int(Packs.rules()["wanderTiles"])))
		open = open.filter(func(place: Array) -> bool: return Packs.route(grid, here, Packs.cell_of(place[0])).size() in range(1, WALK + 2))
	if open.is_empty():
		return false
	# The best few: a watch keeps to the side one comes from, a seat beside the
	# fire before one behind it.
	var few := {SITS: 2, SLEEPS: 2, WATCHES: 4}.get(does, open.size()) as int
	var place: Array = open[dice.randi() % mini(few, open.size())]
	if part == GOES and from != Vector2.INF and dice.randf() < 0.3:
		for other in others:
			if other.spawn_id != foe.spawn_id or other.peace.camp == null or other.peace.camp.part != SITS or other.peace.camp.walking:
				continue
			var by := open.filter(func(at: Array) -> bool: return (at[0] as Vector2).distance_to(other.peace.camp.spot) < 2.2 * MapView.TILE)
			if not by.is_empty():
				_host = other
				place = [by[0][0], other.peace.camp.spot - by[0][0]]
	spot = place[0]
	look = place[1]
	return true


## Everyone else about: their places are theirs, there or on the way.
func _others() -> Array[Enemy]:
	var out: Array[Enemy] = []
	for mob: Enemy in foe.get_tree().get_nodes_in_group("mobs"):
		if mob != foe and not mob.dying and not mob.is_queued_for_deletion():
			out.append(mob)
	return out


func _clear(at: Vector2, others: Array[Enemy]) -> bool:
	# About a camp with hardly a cell each, a cell apart has to do.
	var narrow: bool = spot != Vector2.INF and (camp["cells"] as Array).size() < NARROW
	return others.all(func(other: Enemy) -> bool:
		var life := other.peace.camp
		if life != null and life.spot == Vector2.INF:
			return true
		var off := at - (other.global_position if life == null else life.spot)
		if narrow:
			return off.length() >= MapView.TILE
		return clear_of(off, drawn.y, FigureArt.width(other.art) if life == null else life.drawn.y, foe.peace.asleep))


## Its first place in a camp too narrow for it: as far from the others as may
## be; where it came, with no ground at all.
func _squeeze() -> void:
	var others := _others()
	var fire: Vector2 = camp["fire"]
	spot = foe.position
	var widest := -1.0
	for place in places(foe.world.map, camp, SLEEPS, NEAREST - HEARTH):
		var room := _room(place[0], others)
		if room > widest:
			widest = room
			spot = place[0]
	look = spot - fire if part == WATCHES and not foe.peace.asleep else fire - spot


## How far `at` is from the nearest of `others`.
func _room(at: Vector2, others: Array[Enemy]) -> float:
	var room := INF
	for other in others:
		var life := other.peace.camp
		if life == null or life.spot != Vector2.INF:
			room = minf(room, at.distance_to(other.global_position if life == null else life.spot))
	return room


## Somewhere else to look: another way it has before it, or a beast at the
## nearest of its pack.
func _aside() -> Vector2:
	if part == DRIFTS:
		var near: Enemy = null
		for other in _others():
			if other.spawn_id == foe.spawn_id and (near == null or other.global_position.distance_squared_to(foe.global_position) < near.global_position.distance_squared_to(foe.global_position)):
				near = other
		if near != null:
			return near.global_position - foe.global_position
	var ways := [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT].filter(func(way: Vector2) -> bool: return Gait.dir_of(way) != foe.facing and way.dot(look.normalized()) > -0.3)
	return ways[dice.randi() % ways.size()]


func _seconds(from_to: Vector2) -> float:
	return dice.randf_range(from_to.x, from_to.y)


## What it does now, where and which way it looks, for the report (camp=).
func says() -> String:
	var does := SLEEPS if foe.peace.asleep else "walks" if walking else "stands" if part == SITS and foe.peace.pose == "idle" else part
	var cell := Packs.cell_of(foe.global_position)
	return "%s %s %d,%d %s" % [foe.fighter["id"], does if foe.state == EnemyState.IDLE else foe.mode, cell.x, cell.y, foe.facing]
