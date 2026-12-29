class_name EnemyPeace
extends RefCounted
## areas: combat field
## A foe at home, in no fight (Enemy.peace): wandering round its place, at its
## camp (CampLife), its meal or its post, asleep by its camp's fire, resting
## while it is well off the screen, and mending once the hero has kept away.

const WANDER_SPEED := 22.0
## Asleep: its idle played this much slower, a sleeper's breath.
const SLEEP_BREATH := 0.35
## A foe at peace this far past the screen's edge rests: its tick skipped, as
## each cost about 0.02 ms of the frame (the night's overworld has 45). The
## hero (95 px/s) brings the edge a second nearer before it must wake, so none
## is ever seen standing still or popping in.
const REST_MARGIN := 6.0 * MapView.TILE
## How long after the last of its pack one at its camp gets up and comes as
## well, and how long it waits for a hero still too far off for its chase.
const BREATH := 0.2
const WAITS := 3.0

var foe: Enemy
## Busy where it stands (the Night of Ash's scavenger at its meal): it
## doesn't wander, and only notices a hero at arm's length or a blow.
var feeding := false
## The way a guard at its post looks, standing there like one at its meal
## (`feeding`; a spawn's `post`), or "" for any other foe.
var post := ""
## Asleep at home by its camp's fire (a pack that sleeps after dark): it lies
## still, a "Z" drifting up off it, and as at a meal only a hero at arm's
## length or a blow wakes it - and its pack with it.
var asleep := false
## Resting well off the screen (rest): its tick skipped.
var resting := false
## Its part in its pack's camp, or null: it wanders. And how it stays there:
## on its feet, or as `take` has it.
var camp: CampLife
var pose := "idle"
## How long until it comes as well, one of its pack having seen the hero
## (Foes.call_pack); INF while nobody calls. And whether it has called them.
var comes_in := INF
var roused := false
## The step it wanders, and how long it has left.
var wander_dir := Vector2.ZERO
var wander_time := 0.0
## How long it has stood at home wounded with the hero out of its notice
## (mend): a pack's foe is whole again only after Packs.mends.
var out_for := 0.0


func _init(of: Enemy) -> void:
	foe = of


## A step this way or that, never past the leash, or its part in its camp. The
## world's dice are thrown for that one too, so all they decide falls as ever.
func wander(delta: float) -> void:
	if feeding or asleep:
		foe.velocity = Vector2.ZERO
		return
	wander_time -= delta
	if wander_time <= 0:
		wander_time = randf_range(0.8, 2.0)
		var pick: Vector2 = [Vector2.ZERO, Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT].pick_random()
		# Apart from the foes about and off a camp's fire and tent (a camp's
		# crabs stood heaped, the lowest one's claws over the fire's ring).
		# Resting, it walks nowhere, so it asks no one: every foe on the map
		# asked every other.
		var others: Array[Vector2] = []
		if not resting and camp == null:
			for mob: Node in foe.get_tree().get_nodes_in_group("mobs"):
				var other := mob as Enemy
				if other != null and other != foe and not other.dying:
					others.append(other.global_position)
			if foe.world.view != null:
				for cell: Vector2i in foe.world.view.camps:
					if foe.world.view.camps[cell]["kind"] in ["fire", "camp", "beside"]:
						others.append(MapView.center(cell))
		wander_dir = Packs.wander_dir(foe.home, foe.global_position, pick, others, wander_time * WANDER_SPEED)
	if camp != null:
		if comes_in != INF:
			# Up, and looking for what its pack has seen.
			foe.velocity = Vector2.ZERO
			foe.face(foe.world.player.global_position - foe.global_position)
		elif not resting:
			camp.live(delta)
		return
	# Wandered into a blocker's open strip (a slime stood in a camp's fire):
	# the rest of this stretch back out of it, the dice thrown as ever.
	var out := Packs.way_out(foe.world.map, foe.global_position)
	if out != Vector2.ZERO:
		wander_dir = out.normalized()
	foe.velocity = wander_dir * WANDER_SPEED


## Lies down to sleep by its camp's fire (`on`), or gets up: the world's
## choice by the hour (Foes.keep_hours), made where nobody sees it. Its
## breath slows and a "Z" drifts up off it; it no longer wanders.
func set_asleep(on: bool) -> void:
	asleep = on
	take("lie" if on else "idle")
	if foe.sprite != null:
		foe.sprite.speed_scale = SLEEP_BREATH if on and pose == "idle" else 1.0
	foe.drawing.sleep(on)


## Stays as `how` has it ("sit", "lie") from now on, on its feet where its
## kind isn't drawn so.
func take(how: String) -> void:
	pose = how if foe.sprite != null and foe.sprite.sprite_frames.has_animation(how + "_right") else "idle"
	if foe.sprite != null:
		foe.drawing.stoop(pose)


## Up from its fire or its sleep at once, and its pack with it (a fight by the
## fire wakes everyone).
func wake() -> void:
	take("idle")
	comes_in = INF
	if camp != null and not roused:
		roused = true
		foe.world.foes.call_pack(foe)
	if not asleep:
		return
	set_asleep(false)
	foe.world.foes.wake_pack(foe.spawn_id)


## Whether one called by its pack comes now: its breath out, and the hero not
## too far for a chase.
func comes(delta: float) -> bool:
	comes_in -= delta
	if comes_in < -WAITS:
		comes_in = INF
	return comes_in <= 0.0 and not Packs.gives_up(foe.home, foe.global_position, foe.world.player.global_position)


## Where it goes home to: its place at its camp.
func place() -> Vector2:
	return camp.spot if camp != null else foe.home


## Home, and at peace again.
func settle() -> void:
	out_for = 0.0
	roused = false
	if post != "":
		foe.facing = post
	if camp != null:
		camp.back()


## Whether a foe at `at` rests: at peace (Enemy.at_peace) and further than
## REST_MARGIN past the edge of `view`, the screen. A view of no size (no
## camera yet) rests nobody.
static func rests(view: Rect2, at: Vector2, peaceful: bool) -> bool:
	return peaceful and view.has_area() and not view.grow(REST_MARGIN).has_point(at)


## Rests or wakes by `view`, the screen (Foes asks every frame): resting,
## its physics tick only throws its wander's dice, so it neither moves nor
## looks; its sprite still breathes, and the world's clocks (its pack's
## hours) run on. Its tick is skipped, not switched off: the look book holds
## foes still by switching it off, and waking mustn't undo that.
func rest(view: Rect2) -> void:
	resting = rests(view, foe.global_position, foe.at_peace())


## At home and out of the fight a pack's foe mends: whole again once the hero
## has kept out of its notice long enough (Packs.mends), counted from the
## start whenever they come near. Never a boss or a named monster; leaving
## the map makes the pack anew.
func mend(delta: float) -> void:
	if foe.boss_like or int(foe.fighter["hp"]) >= int(foe.fighter["maxHp"]):
		return
	out_for = 0.0 if Packs.within_notice(foe.global_position, foe.world.player.global_position) else out_for + delta
	if not Packs.mends(out_for):
		return
	out_for = 0.0
	foe.fighter["hp"] = foe.fighter["maxHp"]
	foe.drawing.mended()
