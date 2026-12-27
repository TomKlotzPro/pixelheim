class_name EnemyStance
extends RefCounted
## areas: combat
## How near the hero a foe comes, and so how far it reaches from there
## (Enemy.stance): to its edge beside or above them, not as near below them,
## where it is drawn in front, and never so far that a blade misses it. Its
## step stops there (keep_off) and its move ends no nearer (hold_off).

## The hero's half-width at their feet (their shadow, 14 px across): a foe
## closing in stops at its edge (edge_of).
const HERO_HALF := 7.0
## Where the hero's feet begin as drawn, from where they stand (their soles
## two pixels lower): a foe below them, drawn in front, may hide their feet
## and no more (stop_at).
const HERO_FEET := 2.0
## How much nearer than it stops a foe must stand for hold_off to count the
## hero as having walked up to it: past a float's error, short of the hero's
## step a tick.
const WALKED_UP := 0.5
## How fast, in pixels a second, it gives ground to a hero who walks up to it
## nearer than that (hold_off): slower than they walk.
const GIVES := 60.0

var foe: Enemy
## How near the hero's feet it comes (edge_of), and how far past the ring's
## nearest that is: its bite and its trick reach that much further, so from
## where it stops they reach as a common foe's from the ring's nearest.
var edge := 0.0
var beyond := 0.0
## Below the hero (stop_at): how far below their feet its own stand when its
## head clears their body, and the furthest off a blade still reaches it
## (edge_of's).
var depth := 0.0
var farthest := 0.0
## Whether it gave ground this tick, a step back with its face to them.
var gave := false


func _init(of: Enemy) -> void:
	foe = of


## How near it comes, worked out once as it enters the field: by the rules
## (Reach.stands), whatever it is drawn as.
func take() -> void:
	var near := float(Packs.rules()["ring"]["near"])
	var stands := stands_of(foe.fighter)
	var body := Enemy.body_of(foe.fighter).x / 2.0
	edge = edge_of(stands.x, body)
	beyond = maxf(0.0, edge - near)
	farthest = body + near
	depth = HERO_FEET + stands.y


## How wide it stands either side of its feet, and how high (Reach.stands),
## grown with it.
static func stands_of(fighter: Dictionary) -> Vector2:
	return Reach.stands(fighter) * Enemy.growth(fighter) + Vector2(Reach.wider(fighter), 0)


## How near the hero's feet a foe `foot` wide either side of its feet, its
## body for blows `body` either side, comes: to the hero's edge, so the two
## stand side by side (an elite and Fafnyr stood on the hero, hiding them);
## but never so far that its body is out of a blade's reach - its near edge no
## further off than the ring's nearest stands, which spares Fafnyr's wings at
## the Night of Bells.
static func edge_of(foot: float, body: float) -> float:
	return minf(HERO_HALF + foot, body + float(Packs.rules()["ring"]["near"]))


## How near the hero's feet a foe stops standing `away` from them: at its
## `edge` beside or above them; below them, where lower sprites draw in
## front, as deep as its head clears their body - `depth` straight below,
## easing to its edge as it comes round beside them - but never so far that
## a blade misses it (`farthest`, edge_of's). A foe it wasn't worked out for
## (no depth) stops at its edge all round.
static func stop_at(away: Vector2, edge: float, depth: float, farthest: float) -> float:
	if away.y <= 0.0:
		return edge
	var deep := depth * away.length() / away.y
	if away.x != 0.0:
		deep = minf(deep, edge * away.length() / absf(away.x))
	return maxf(edge, minf(deep, farthest))


## How near what lies `to` away it stops (stop_at).
func stop(to: Vector2) -> float:
	return stop_at(-to, edge, depth, farthest)


## How far past the ring's nearest it stops toward what lies `to` away:
## its beyond, and as much again as it stops deeper below the hero, so its
## bite and its trick reach that much further.
func past(to: Vector2) -> float:
	return beyond + stop(to) - edge


## Its bite's reach (Reach.bite_tell and bite_lands) toward what lies `to`
## away, from where it stops: past its edge as far as it stops past it, so it
## reaches as far from there as a common foe from the ring's nearest.
func bite_tell(to: Vector2) -> float:
	return Reach.bite_tell() + past(to)


func bite_lands(to: Vector2) -> float:
	return Reach.bite_lands() + past(to)


## At its edge it comes no nearer, deeper below them (stop): the step toward
## them goes and the step round them stays (to its place in the ring), and
## stopped, it faces them. A hero may still walk up to it (hold_off) or roll
## through it, and a blow still shoves it.
func keep_off(to_player: Vector2, delta: float) -> void:
	var apart := to_player.length()
	if apart <= 0.0:
		return
	var toward := to_player / apart
	var closing := foe.velocity.dot(toward) - maxf(0.0, apart - stop(to_player)) / delta
	if closing <= 0.0:
		return
	foe.velocity -= toward * closing
	if foe.velocity.length() <= 1.0:
		foe.facing = Gait.steer(foe.facing, to_player)


## However its move went - a slide along a wall, or its pack pressing it on,
## which Godot passes body to body until the hero is squeezed into a wall and
## held there - it ends no nearer the hero than it stops (stop), nor than it
## stood if it stood nearer (the hero walked up): put back out along the line
## from them, whatever presses behind it (that one is pushed back in turn).
## From a hero who walked up it steps back as well, till it has its room again:
## drawn over one another, neither could be read.
## Come round below them, it steps back out: standing a float's hair nearer
## than it stopped is no hero who walked up (WALKED_UP), or it would keep the
## hair, and every step round after it.
func hold_off(from: Vector2, delta: float) -> void:
	gave = false
	var hero: Vector2 = foe.world.player.global_position
	var out := foe.global_position - hero
	var apart := out.length()
	if apart <= 0.0:
		return
	var least := stop(-out)
	var was := from.distance_to(hero)
	if was < stop(hero - from) - WALKED_UP:
		var back := minf(least, was + GIVES * delta)
		gave = _may_give() and not foe.test_move(foe.global_transform, out * (back / apart - 1.0))
		least = back if gave else minf(least, was)
	if apart < least:
		foe.global_position = hero + out * (least / apart)


## Not in the middle of a blow, nor from a hero rolling through it; and a boss
## stands its ground.
func _may_give() -> bool:
	return foe.state == EnemyState.CHASE and foe.attack.tell_left < 0.0 and not foe.boss_like and not (foe.world.player as Player).dodging
