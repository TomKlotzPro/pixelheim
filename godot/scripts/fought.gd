class_name Fought
## areas: combat dungeon
## Whoever a foe can fight, the hero, the companion and the animal walking
## with them (World.friends), and the one way a foe's blow lands on them.
## Bites, marks, charges, shots and a boss's fire all ask `caught` who stands
## where they strike, then `hurt` each: nothing drawn on the ground spares the
## one it wasn't aimed at. Who a foe goes for is its own (EnemyAttack.target,
## by `goes_for_companion`).

## How long a companion's blow is held against them, and how long a foe
## keeps to the one it picked, longer to the hero: a mind changed at every
## swing walks to and fro between the two and bites neither.
const GRUDGE_SECONDS := 3.0
const ON_COMPANION_SECONDS := 2.0
const ON_HERO_SECONDS := 4.0


## Who a blow landing now strikes, `covers(spot)` saying whether it strikes
## one standing there: the hero first, a last-instant roll judged as it
## lands (PlayerHealth.judge_roll, once an `attack`), then the companion on
## their feet.
static func caught(world: World, covers: Callable, attack := []) -> Array[Node2D]:
	var out: Array[Node2D] = []
	var hero := world.player
	hero.health.judge_roll(covers, attack)
	if not hero.dead and covers.call(hero.global_position):
		out.append(hero)
	for friend in world.friends():
		if up(friend) and covers.call(friend.global_position):
			out.append(friend)
	# The crown's company, where it fights beside them (RealmBattle).
	for one: Companion in hero.get_tree().get_nodes_in_group(&"company") if hero.is_inside_tree() else []:
		if up(one) and covers.call(one.global_position):
			out.append(one)
	return out


## Whether `spot` lies in a struck mark's `shape`, for `caught`.
static func inside(shape: PackedVector2Array) -> Callable:
	return func(spot: Vector2) -> bool: return Geometry2D.is_point_in_polygon(spot, shape)


## A blow of `fighter`'s on `who`, `power` times its bite, from `from`, a
## `shot` flown there or not: what it took from them (nothing when a roll, a
## ward or their grace took it).
static func hurt(world: World, who: Node2D, fighter: Dictionary, power: float, from: Vector2, inflicts: Variant = null, grace := true, shot := false) -> int:
	var damage := roundi(Bestiary.monster_attack_damage(fighter, GameState.hero, GameState.pack, GameState.roll) * power)
	if who is Companion:
		var felt := (who as Companion).take_hit(damage)
		if felt > 0 and who is Pet:
			(who as Pet).struck_by(fighter)
		return felt
	var was := GameState.hero.hp
	world.player.take_hit(damage, from, inflicts, grace, shot)
	return was - GameState.hero.hp


## Whether a companion is there to be fought: with the hero, on their feet, and
## not asked to keep out of it.
static func up(companion: Companion) -> bool:
	return companion != null and is_instance_valid(companion) and not companion.down() and not companion.kept_back()


## Whether a foe goes for the companion rather than the hero: only when
## theirs was the last blow it felt, and lately (`hero_struck`,
## `companion_struck`: seconds since each struck it). A fight nobody is
## winning is the hero's: standing behind a companion hides them from nobody.
static func goes_for_companion(hero_struck: float, companion_struck: float) -> bool:
	return companion_struck < GRUDGE_SECONDS and companion_struck < hero_struck
