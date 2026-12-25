class_name BlackIce
extends RefCounted
## areas: dungeon combat +icecave*
## Black ice (the ice cave's idea to play with): on a `glaze` cell nobody
## walks. Whoever steps on slides on, straight, the way they stepped, until
## firm ground or something in the way stops them; stopped on the ice, they
## push off another way. A roll is the one thing that turns a slide. A blow
## throws whoever stands on it, and one thrown into a wall pays for it. One
## rule for the hero and for every foe (the hero's and each foe's own `ice`),
## its numbers in depths.json (the dungeon's `idea`). A foe has claws besides:
## it sails past once, then minds its step back to the fight (Enemy._on_ice).
##
## A slide keeps to the middle of its row or column, so where it ends is a
## matter of cells alone (`rest_of`), which is what lets test_black_ice walk
## every place a hero can come to a stop and find the way out of each.

const TILE_ID := "glaze"
const WAYS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]
## How fast a slider is drawn to the middle of its row, pixels a second.
const CENTRING := 160.0
## Held up by a body this long, a slide is over.
const HELD_S := 0.08
## The least lean another way off the ice needs for a foe to take it rather
## than slide back the way it came.
const LEAN := 0.15

## The way it slides, ZERO at rest or off the ice.
var way := Vector2i.ZERO
## A blow set it sliding.
var thrown := false
## What it should move at this tick (after `carries`).
var velocity := Vector2.ZERO
## Slides begun, for the report.
var slides := 0
## How many cells the slide that has just hit a wall ran, thrown (`hits`).
var _ran := 0
var _hit := false
var _last_way := Vector2i.ZERO
var _was := Vector2.INF
var _held := 0.0


static func on(map: MapData, at: Vector2) -> bool:
	return map.tile_at(Packs.cell_of(at)) == TILE_ID


## Whether the ice carries a body at `at` this tick, its `velocity` then to
## be moved by: sliding already, or setting off the way it `want`s to go
## (any length but nothing). False off the ice, and at rest on it with
## nowhere wanted or open. `throws`: `want` is a blow's shove. `rolls`: a
## roll, which turns a slide and goes at `pace` if that is faster. `wary`: a
## foe, which doesn't slide back and forth over the one it wants.
func carries(map: MapData, at: Vector2, want: Vector2, delta: float, throws := false, rolls := false, pace := 0.0, wary := false) -> bool:
	var cell := Packs.cell_of(at)
	if map.tile_at(cell) != TILE_ID:
		rest()
		return false
	var numbers := Depths.idea(map.id)
	var speed := maxf(float(numbers["speed"]), pace if rolls else 0.0)
	# Held up by a body in its way.
	if way != Vector2i.ZERO and _was.is_finite():
		_held = _held + delta if (at - _was).dot(Vector2(way)) < speed * delta * 0.2 else 0.0
		if _held > HELD_S:
			rest()
	if way == Vector2i.ZERO or throws or rolls:
		var next := way_of(map, cell, want, _last_way if wary and not throws else Vector2i.ZERO)
		if next != Vector2i.ZERO and next != way:
			way = next
			# A roll another way takes the slide back from the blow.
			thrown = false
			_last_way = next
			_ran = 0
			_held = 0.0
			slides += 1
		if throws and next != Vector2i.ZERO:
			thrown = true
	if way == Vector2i.ZERO:
		return false
	if _was.is_finite() and Packs.cell_of(_was) != cell:
		_ran += 1
	_was = at
	var off := Packs.middle(cell) - at
	var along := Vector2(way)
	var ahead := off.dot(along)
	var forward := speed
	if not map.is_walkable(cell + way):
		if ahead < 0.5:
			_hit = thrown and _ran >= int(numbers["slamCells"])
			rest()
			return false
		forward = minf(speed, ahead / delta)
	velocity = along * forward + (off - along * ahead).limit_length(CENTRING * delta) / delta
	return true


## Whether a thrown slide ended in a wall since this was last asked.
func hits() -> bool:
	var hit := _hit
	_hit = false
	return hit


## What hitting a wall costs one of `most` health.
static func slam(map: MapData, most: int) -> int:
	return maxi(1, roundi(most * float(Depths.idea(map.id)["slam"])))


## Its slide over, where it stands: a wall or a body met, firm ground, or a
## foe digging its claws in (Enemy._on_ice).
func rest() -> void:
	way = Vector2i.ZERO
	thrown = false
	_was = Vector2.INF
	_held = 0.0


## The way one at rest on `cell` sets off, wanting to go `want`: of the four,
## the one it leans to most, or the other it leans to when that is shut;
## ZERO for none. Never back along `last` while it leans another open way.
static func way_of(map: MapData, cell: Vector2i, want: Vector2, last := Vector2i.ZERO) -> Vector2i:
	if want.length() < 0.01:
		return Vector2i.ZERO
	var lean := want.normalized()
	var ways: Array[Vector2i] = [Vector2i(int(signf(lean.x)), 0), Vector2i(0, int(signf(lean.y)))]
	if absf(lean.y) > absf(lean.x):
		ways.reverse()
	if last != Vector2i.ZERO and ways[0] == -last:
		ways.reverse()
	for each in ways:
		if each != Vector2i.ZERO and absf(lean.dot(Vector2(each))) >= LEAN and map.is_walkable(cell + each):
			return each
	return Vector2i.ZERO


## Where one who sets off `step` from `cell` comes to rest, nobody in the
## way: the first firm cell, or the last of the ice before what stops it.
static func rest_of(map: MapData, cell: Vector2i, step: Vector2i) -> Vector2i:
	var at := cell
	while map.is_walkable(at + step):
		at += step
		if map.tile_at(at) != TILE_ID:
			break
	return at
