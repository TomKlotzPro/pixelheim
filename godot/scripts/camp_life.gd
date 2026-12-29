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
const GOES := "goes about"
const DRIFTS := "drifts"
const SLEEPS := "sleeps"
## A pack's parts in its order: its folk's, and its beasts'.
const FOLK: Array[String] = [SITS, WATCHES, GOES]
const BEASTS: Array[String] = [SITS, DRIFTS, DRIFTS]
## Drawn with the folk, but it lies by a fire as a beast does.
const LUMP := "troll"
## They drift through a camp as through all else, by the world's dice.
const SPIRITS: Array[String] = ["ghost", "shade"]
## The sides of a fire one sits or lies on, best first: beside it, before it
## at a corner, behind it; straight before it only with no other left (its
## back hides the flame).
const SIDES: Array[Vector2] = [Vector2(-1, 0.1), Vector2(1, 0.1), Vector2(-0.8, 0.6), Vector2(0.8, 0.6), Vector2(-0.8, -0.6), Vector2(0.8, -0.6), Vector2(0, -0.85), Vector2(0, 1)]
## Half a fire's ring and the gap one leaves before it, in pixels.
const HEARTH := 12.0
## How near two of them ever stay.
const APART := 1.5 * MapView.TILE
## The seconds of a stay, from and to: seated, one look of the watch's, one
## stop, one drift; and on one's feet before sitting down again.
const STAYS := {SITS: Vector2(10, 20), WATCHES: Vector2(3, 7), GOES: Vector2(5, 9), DRIFTS: Vector2(7, 14)}
const UP := Vector2(1.5, 3)
## How far out the watch stands, in cells from the fire.
const POST := Vector2(2, 3.7)
## How far off a road still draws the watch's eye, in cells, and how near one
## stops by what it looks at (the tent's middle is between its two cells).
const SEES := 7
const NEAR := {"tent": 2.4}

var foe: Enemy
var part := ""
## Its camp (`of`), shared by its pack.
var camp := {}
var dice := RandomNumberGenerator.new()
## Where it stays, or is on its way to, and what it looks at there.
var spot := Vector2.INF
var look := Vector2.DOWN
var walking := false
## The seconds left of what it does, and how often it looks elsewhere before
## it moves on.
var left := 0.0
var looks := 0
## Whoever it has stopped by, who looks back at it.
var _host: Enemy


## The camp of `spawn`'s pack on `map`, its `pieces` as drawn (MapView.camps):
## the middles of its fire, log, bed and tent, its home, the way one comes from
## and the cells it lives on; {} for a pack without one.
static func of(map: MapData, pieces: Dictionary, spawn: Dictionary) -> Dictionary:
	for tent: Vector2i in pieces:
		var piece: Dictionary = pieces[tent]
		if piece.get("spawn", "") != spawn["id"]:
			continue
		var camp := {"home": Packs.middle(Vector2i(spawn["x"], spawn["y"])), "tent": Packs.middle(tent) + Vector2(MapView.TILE / 2.0, 0)}
		for part: String in ["fire", "log", "bed"]:
			if piece.has(part):
				camp[part] = Packs.middle(piece[part])
		if not camp.has("fire"):
			camp["fire"] = camp.get("log", camp["tent"])
		var cells: Array[Vector2] = []
		var reach := int(Packs.rules()["wanderTiles"])
		for y in range(-reach, reach + 1):
			for x in range(-reach, reach + 1):
				var at := (camp["home"] as Vector2) + Vector2(x, y) * MapView.TILE
				# Not where its tent stands up over them.
				if Packs.cell_of(at) - tent not in CampsLayer.RISE and stands(map, camp["home"], at):
					cells.append(at)
		camp["cells"] = cells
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


## Where one `wide` pixels wide may stay at `camp` for `does` (a part, or
## SLEEPS), best first, and what it looks at there: [at, look] each.
static func places(map: MapData, camp: Dictionary, does: String, wide: float) -> Array[Array]:
	var out: Array[Array] = []
	var fire: Vector2 = camp["fire"]
	match does:
		SITS, SLEEPS:
			for side in SIDES:
				var at := (fire + side * (HEARTH + wide / 2.0 + (4.0 if does == SLEEPS else 0.0))).round()
				if stands(map, camp["home"], at):
					out.append([at, fire - at])
			if out.is_empty() or does == SLEEPS:
				var near: Array[Vector2] = (camp["cells"] as Array[Vector2]).duplicate()
				near.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_squared_to(fire) < b.distance_squared_to(fire))
				for at in near:
					if at.distance_to(fire) > HEARTH + wide / 2.0:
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
					if to.length() < NEAR.get(thing, 1.8) * MapView.TILE and at.distance_to(fire) > HEARTH + wide / 2.0:
						out.append([at, to])
		_:
			for at: Vector2 in camp["cells"]:
				if at.distance_to(fire) > HEARTH + wide / 2.0:
					out.append([at, fire - at])
	return out


## How wide `who` is drawn, about.
static func wide(who: Enemy) -> float:
	return maxf(20.0, FigureArt.width(who.art) + 4.0)


## `pack` at its places on `day`, as if it had been there all along: its parts
## by its order, each where it stays, looking the right way. Made where nobody
## sees it: as the pack comes, and as it lies down or gets up by the hour.
static func settle(pack: Array, camp: Dictionary, day: int) -> void:
	var parts := {true: FOLK.duplicate(), false: BEASTS.duplicate()}
	var lives: Array[CampLife] = []
	for i in pack.size():
		var who: Enemy = pack[i]
		who.peace.camp = null
		if camp.is_empty() or String(who.fighter["id"]) in SPIRITS:
			continue
		var one := CampLife.new()
		one.foe = who
		one.camp = camp
		one.part = (parts[String(who.art["sheet"]).begins_with("foes/") and who.fighter["id"] != LUMP] as Array).pop_front()
		one.dice.seed = hash([who.spawn_id, day, i])
		who.peace.camp = one
		lives.append(one)
	for one in lives:
		if one._pick():
			one.foe.position = one.spot
			one.foe.reset_physics_interpolation()
		else:
			one.spot = one.foe.position
		one.stay()
		one.left *= one.dice.randf()
		var frames := one.foe.sprite.sprite_frames
		one.foe.play(one.foe.peace.pose)
		one.foe.sprite.frame = one.dice.randi() % frames.get_frame_count(one.foe.sprite.animation)


## A tick of it, nobody near.
func live(delta: float) -> void:
	foe.velocity = Vector2.ZERO
	left -= delta
	if walking and left > 0.0 and foe.global_position.distance_to(spot) > 1.0:
		foe.velocity = foe.route.heading(spot - foe.global_position, delta) * EnemyPeace.WANDER_SPEED
	elif walking:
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
	foe.peace.take(("lie" if foe.peace.asleep else "sit") if part == SITS or foe.peace.asleep else "idle")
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
	left = 1.0 + 2.0 * foe.global_position.distance_to(spot) / EnemyPeace.WANDER_SPEED


## Its next place for its part, clear of everyone's: false with none.
func _pick() -> bool:
	if _host != null and is_instance_valid(_host) and _host.peace.camp != null and not _host.hunting:
		_host.face(_host.peace.camp.look)
	_host = null
	var others := _others()
	var does := SLEEPS if foe.peace.asleep else part
	var from := spot
	var open := places(foe.world.map, camp, does, wide(foe)).filter(func(place: Array) -> bool: return (place[0] as Vector2).distance_to(from) > 1.0 and _clear(place[0], others))
	if open.is_empty():
		return false
	# The best few: a watch keeps to the side one comes from, a seat beside the
	# fire before one behind it.
	var few := {SITS: 3, SLEEPS: 2, WATCHES: 4}.get(does, open.size()) as int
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
	return others.all(func(other: Enemy) -> bool:
		var theirs := other.peace.camp.spot if other.peace.camp != null else other.global_position
		return theirs == Vector2.INF or at.distance_to(theirs) >= maxf(APART, (wide(foe) + wide(other)) / 2.0))


## Somewhere else to look: to one side, or a beast at the nearest of its pack.
func _aside() -> Vector2:
	if part == DRIFTS:
		var near: Enemy = null
		for other in _others():
			if other.spawn_id == foe.spawn_id and (near == null or other.global_position.distance_squared_to(foe.global_position) < near.global_position.distance_squared_to(foe.global_position)):
				near = other
		if near != null:
			return near.global_position - foe.global_position
	return look.orthogonal() * (1.0 if dice.randf() < 0.5 else -1.0)


func _seconds(from_to: Vector2) -> float:
	return dice.randf_range(from_to.x, from_to.y)


## What it does now, where and which way it looks, for the report (camp=).
func says() -> String:
	var does := SLEEPS if foe.peace.asleep else "walks" if walking else "stands" if part == SITS and foe.peace.pose == "idle" else part
	var cell := Packs.cell_of(foe.global_position)
	return "%s %s %d,%d %s" % [foe.fighter["id"], does if foe.state == EnemyState.IDLE else foe.mode, cell.x, cell.y, foe.facing]
