extends Feature
## areas: combat field story
## The realm's camps, fought beside the crown's soldiers (RealmBattle): the
## company stands before the great one Realm.waiting says, once the hero is on
## its map, and E on the captain asks whether to go in; at the small one
## Realm.fighting says it is at blows already. The soldiers in the fight are
## Soldier's, its numbers and words battles.json's (Battles).

## How near the hero stands to the captain for E to be his: past the soldiers
## round him, who fill the road.
const BESIDE := 52.0
const Fighting := preload("res://scripts/harness_steps/combat.gd")

var battle: RealmBattle


func every_second(world: World) -> void:
	if is_instance_valid(battle):
		if battle.world != world or battle.entry["mapId"] != world.map.id or battle.done_alone():
			battle.queue_free()
			battle = null
		return
	battle = null
	var camp := Realm.waiting(GameState)
	if camp.is_empty():
		camp = Realm.fighting(GameState)
	if not camp.is_empty() and camp["mapId"] == world.map.id and world.view != null and not world.player.dead and not Battles.of(camp["id"]).is_empty():
		battle = RealmBattle.at(world, camp)
		if not camp["alone"]:
			# Cleared lately or not, they are at home to it.
			GameState.spoils.revive_pack(camp["spawn"])


## The captain, waiting or with his report told.
func _captain(world: World, cell: Vector2i) -> Soldier:
	if not is_instance_valid(battle) or battle.doing not in [RealmBattle.WAITING, RealmBattle.OVER]:
		return null
	var him := battle.captain
	return him if Packs.cell_of(him.global_position) == cell or him.global_position.distance_to(world.player.global_position) < BESIDE else null


func prompt_at(world: World, cell: Vector2i) -> Variant:
	var him := _captain(world, cell)
	return him.figure() if him != null else null


func interact(world: World, cell: Vector2i) -> bool:
	if _captain(world, cell) == null:
		return false
	battle.talk()
	return true


# --- The harness --------------------------------------------------------------

## `battle`: the hero says yes and fights, going round what stands between and
## swinging at the nearest foe, until it is over; or `--battle-for` seconds of
## it, `won:<s>` counted from the last foe's.
func step_battle(h: Harness) -> void:
	var world := h.world
	every_second(world)
	world.player.health.invulnerable = not h.flags.has("hurt")
	battle.begin()
	if h.flags.has("--roll"):
		await _played(h)
		return
	var asked := String(h.flags.value("--battle-for", "150"))
	var most := float(asked.trim_prefix("won:"))
	var since := GameClock.played()
	var gave_up := since + 150.0
	while is_instance_valid(battle) and not world.player.dead and GameClock.played() < gave_up and not battle.told():
		if asked.begins_with("won:") and battle.doing == RealmBattle.FIGHTING:
			since = GameClock.played()
		elif GameClock.played() - since > most:
			break
		_drive(world, _nearest(world))
		await h.get_tree().physics_frame
	world.player.scripted_dir = Vector2.ZERO


## `--roll`, `--reads`, `skilled` and `--drink`, as a fight in the wild takes
## them: a player's own fight, and in the log what it cost, for a balance pass.
func _played(h: Harness) -> void:
	var hero := h.world.player
	var fighter := Fighting.new()
	fighter.h = h
	fighter.world = h.world
	fighter.flags = h.flags
	fighter.report = h.report
	fighter.guide = battle.captain
	fighter.drinks_under = 3
	var most := int(GameState.hero.stats["maxHp"])
	var potions := GameState.upkeep.potions_left()
	var least := [most]
	var falls := func(hp: int, _most: int) -> void: least[0] = mini(least[0], hp)
	GameState.hp_changed.connect(falls)
	var since := GameClock.played()
	# A door taken in the heat of it ends it (every_second).
	var how := "left"
	while is_instance_valid(battle) and GameClock.played() < since + 240.0:
		if hero.dead or battle.doing != RealmBattle.FIGHTING:
			how = "FELL" if hero.dead else "won"
			break
		await fighter.fight_rolling(battle.foes, float(h.flags.value("--roll")))
		await h.get_tree().physics_frame
	GameState.hp_changed.disconnect(falls)
	if not is_instance_valid(battle):
		print("[battle] ", how, " ", h.world.map.id)
		return
	print("[battle] %s %s %d dice %s: %s %.0fs least %d%% left %d%% drank %d soldiers %d%% sat %d ran %d wave %d" % [
		battle.entry["id"], GameState.hero.role_id, GameState.hero.level, h.flags.value("--dice", "0"), how, GameClock.played() - since,
		100 * least[0] / most, 100 * GameState.hero.hp / most, potions - GameState.upkeep.potions_left(), roundi(100.0 * battle.company().reduce(func(all: int, one: Soldier) -> int: return all + one.dealt, 0) / battle.health),
		battle.company().reduce(func(all: int, one: Soldier) -> int: return all + one.falls, 0), battle.ran, battle.wave])


## The hero toward `foe`, and at it once there; standing when there is none.
func _drive(world: World, foe: Enemy) -> void:
	var hero := world.player
	hero.scripted_dir = Vector2.ZERO
	if foe == null or battle.doing != RealmBattle.FIGHTING:
		return
	var gap := foe.global_position - hero.global_position
	if gap.length() < 22.0:
		hero.face(gap)
		hero.swing.attack()
		return
	if not Packs.walks_straight(world.map, hero.global_position, foe.global_position):
		var way := battle.captain.plan(Packs.cell_of(hero.global_position), Packs.cell_of(foe.global_position))
		if way.size() > 1:
			gap = Packs.middle(way[1]) - hero.global_position
	hero.scripted_dir = gap.normalized()


func _nearest(world: World) -> Enemy:
	var best: Enemy = null
	for foe in battle.standing():
		if best == null or foe.global_position.distance_to(world.player.global_position) < best.global_position.distance_to(world.player.global_position):
			best = foe
	return best


## Where the company is in it: who waits, the wave, the foes and the soldiers
## still up, the foes that ran, how often a soldier sat down.
func field_battle(report: HarnessReport) -> String:
	return battle.says() if is_instance_valid(battle) and battle.world == report.world else ""
