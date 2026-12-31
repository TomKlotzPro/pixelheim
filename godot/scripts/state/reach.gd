class_name Reach
## areas: combat field
## How far every blow reaches (PIX-410, Tom: « je peux toucher les ennemis de
## loin mais ça fait pas sens si je suis un guerrier »): the hero's swing by
## the swing drawn, a skill by its kind, a foe's bite and its shot, from
## combat.json's "reach", in cells on the ground. Melee is contact, the cell
## in front and its corners, never two cells off; a bow, a staff, a spell or
## a foe's shot reaches from afar and is seen flying there. Pure; the hero's
## pieces and enemy.gd ask it who a blow lands on.

const TILE := 16.0
## Half a piercing bolt's breadth, in pixels.
const BOLT_HALF := 4.0
## Where round its foe a step lands (PIX-455), in degrees off straight past
## it: behind first, then its back corners, then beside it.
const STEP_TURNS: Array[float] = [0.0, 45.0, -45.0, 90.0, -90.0]


static func rules() -> Dictionary:
	return Bestiary.reach_rules()


## The hero's swing with `attack` in hand, by the swing Figures draws
## (sword, bow or staff), or by the weapon's own `kind` where it reaches
## otherwise (a spear): {cells, arc, shot}.
static func swing(attack: String, kind := "") -> Dictionary:
	var swings: Dictionary = rules()["swings"]
	return swings.get(kind, swings.get(attack, swings["sword"]))


## A damage skill's reach, by the kind it names (combat.json's reach.skills
## says what each is).
static func skill(entry: Dictionary) -> Dictionary:
	return rules()["skills"][String(entry["reach"])]


## A foe's shot (its kind's `shoots`: arrow, ball, flame), or {} for a foe
## that only bites.
static func shot(monster_id: String) -> Dictionary:
	var kind := String(Bestiary.monster(monster_id).get("shoots", ""))
	return {} if kind == "" else rules()["shots"][kind].merged({"look": kind})


## How wide `fighter`'s kind stands for the fight, either side of its feet, and
## how high over them, in pixels: the rules', whatever it is drawn as.
static func stands(fighter: Dictionary) -> Vector2:
	var said := _stance(fighter)
	return Vector2(float(said[0]), float(said[1]))


## How much further out than that its flank is drawn: its body for blows, how
## near it comes and its bite all move out by as much, so a blade reaches as
## far past its flank as it did and its bite is as easy to step out of. A
## named one says its own ("wider"), if it needs any.
static func wider(fighter: Dictionary) -> float:
	if fighter.has("named"):
		return float(Hunts.named(fighter["named"]).get("wider", 0.0))
	var said := _stance(fighter)
	return 0.0 if said.size() < 3 or fighter.has("size") else float(said[2])


static func _stance(fighter: Dictionary) -> Array:
	return rules()["stands"]["slime_small" if fighter.get("small", false) else String(fighter["id"])]


## A reach's cells in pixels.
static func px(reach: Dictionary, key := "cells") -> float:
	return float(reach[key]) * TILE


## How near the hero a foe tells its bite, and how near they must still be
## for it to land, in pixels (kept: asked every tick by every hunting foe).
static var _bite := Vector2.ZERO


static func bite_tell() -> float:
	return _bite_px().x


static func bite_lands() -> float:
	return _bite_px().y


static func _bite_px() -> Vector2:
	if _bite == Vector2.ZERO:
		var bite: Dictionary = rules()["bite"]
		_bite = Vector2(px(bite, "tell"), px(bite))
	return _bite


## Whether the feet at `to` stand in the cell in front of the one `from`
## stands in, the way `facing` looks.
static func in_front(from: Vector2, facing: Vector2, to: Vector2) -> bool:
	return facing != Vector2.ZERO and Vector2i((to / TILE).floor()) == Vector2i((from / TILE).floor()) + Vector2i(facing.round())


## Whether a blow from `from`, facing `facing` (ZERO: whichever way), lands
## on a body `radius` wide either side of its feet at `to`: within the
## reach's cells of the body's near edge and, with an `arc`, within its
## degrees about the facing, widened by the body's own breadth (a body half
## in the arc is in it). A melee skill's `front` is targets()'s, not this.
static func lands(from: Vector2, facing: Vector2, to: Vector2, radius: float, reach: Dictionary) -> bool:
	var offset := to - from
	var apart := offset.length()
	if apart - radius > px(reach):
		return false
	if facing == Vector2.ZERO or not reach.has("arc") or apart <= radius:
		return true
	var half := deg_to_rad(float(reach["arc"]) / 2.0) + asin(radius / apart)
	return absf(facing.angle_to(offset)) <= half


## Which of the foes standing at `spots` (their feet, each `radii` wide
## either side) a swing from `from` facing `facing` lands on, by index:
## every one a blade reaches, the nearest one a shot does.
static func struck(from: Vector2, facing: Vector2, spots: Array[Vector2], radii: Array[float], reach: Dictionary) -> Array[int]:
	var hit: Array[int] = []
	for i in spots.size():
		if lands(from, facing, spots[i], radii[i], reach):
			hit.append(i)
	if reach.get("shot", false) and hit.size() > 1:
		hit.sort_custom(func(a: int, b: int) -> bool: return from.distance_to(spots[a]) < from.distance_to(spots[b]))
		hit.resize(1)
	return hit


## The way a swing from `from` facing `facing` has to look to land: as it is
## with a foe in its reach there or none anywhere round, else towards the nearest.
static func turned(from: Vector2, facing: Vector2, spots: Array[Vector2], radii: Array[float], reach: Dictionary) -> Vector2:
	if not struck(from, facing, spots, radii, reach).is_empty():
		return facing
	var nearest := struck(from, Vector2.ZERO, spots, radii, reach.merged({"shot": true}, true))
	return facing if nearest.is_empty() else from.direction_to(spots[nearest[0]])


## Who a damage skill strikes among the foes at `spots`, by index: the
## nearest it reaches, those ahead of `facing` first; for an area skill
## every foe in its area as well (round that foe for one with an `around`, a
## ranged one, a step or a charge; else round the hero, or before them within
## its `arc`); for a chain the nearest others, each from the last. None when
## no foe is in reach.
static func targets(from: Vector2, facing: Vector2, spots: Array[Vector2], radii: Array[float], entry: Dictionary) -> Array[int]:
	var reach := skill(entry)
	var first := -1
	var best := INF
	for i in spots.size():
		# Whichever way they face, and the cell in front where the reach has it.
		if not lands(from, Vector2.ZERO, spots[i], radii[i], reach) and not (reach.get("front", false) and in_front(from, facing, spots[i])):
			continue
		var offset := spots[i] - from
		var score := offset.length() - (12.0 if offset.normalized().dot(facing) > 0.5 else 0.0)
		if score < best:
			best = score
			first = i
	if first < 0:
		return []
	var hit: Array[int] = [first]
	if entry.get("area", false):
		var around := {"cells": reach["around"]} if reach.has("around") else reach
		var centre := spots[first] if reach.has("around") else from
		var way := from.direction_to(spots[first]) if around.has("arc") else Vector2.ZERO
		for i in spots.size():
			if i != first and lands(centre, way, spots[i], radii[i], around):
				hit.append(i)
	for _leap in int(entry.get("chain", 0)):
		var last := spots[hit[-1]]
		var next := -1
		for i in spots.size():
			if i not in hit and lands(last, Vector2.ZERO, spots[i], radii[i], rules()["skills"]["chain"]) \
					and (next < 0 or last.distance_squared_to(spots[i]) < last.distance_squared_to(spots[next])):
				next = i
		if next < 0:
			break
		hit.append(next)
	return hit


## Who else a chain's last bolt reaches from `from` once it lands on the foe
## at `spots[first]`, by index (combat.json's craft `spread`): a `burst`
## every foe within its cells of that one, a `pierce` every foe in line
## behind it as far as its cells from the hero, a `leap` the nearest other
## within its cells, or the same foe again when it stands alone.
static func spread(from: Vector2, spots: Array[Vector2], radii: Array[float], first: int, entry: Dictionary) -> Array[int]:
	var others: Array[int] = []
	var struck_at := spots[first]
	var way := from.direction_to(struck_at)
	for i in spots.size():
		if i == first:
			continue
		if entry["kind"] == "pierce":
			var past := spots[i] - from
			if past.dot(way) > 0.0 and absf(past.cross(way)) <= radii[i] + BOLT_HALF and past.length() - radii[i] <= px(entry):
				others.append(i)
		elif lands(struck_at, Vector2.ZERO, spots[i], radii[i], entry):
			others.append(i)
	if entry["kind"] != "leap":
		return others
	others.sort_custom(func(a: int, b: int) -> bool: return struck_at.distance_to(spots[a]) < struck_at.distance_to(spots[b]))
	return [others[0] if not others.is_empty() else first]


## Where a step from `from` to the foe at `to` lands (Shadowstep, PIX-455):
## `edge` past its feet, where it would stand by the hero (EnemyStance.edge_of),
## on its far side, else round it to beside it: the first spot `open` takes.
## `near` for a charge: on the hero's own side of it. `from` when it takes
## none, the blow struck from where the hero stands.
static func landing(from: Vector2, to: Vector2, edge: float, open: Callable, near := false) -> Vector2:
	if near and from.distance_to(to) <= edge:
		return from
	var past := (to - from).normalized() if to != from else Vector2.RIGHT
	if near:
		past = -past
	for turn in STEP_TURNS:
		var spot := to + past.rotated(deg_to_rad(turn)) * edge
		if open.call(spot):
			return spot
	return from
