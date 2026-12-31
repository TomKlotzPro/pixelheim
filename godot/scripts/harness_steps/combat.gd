extends RefCounted
## areas: all
## The harness's fighting steps (PIX-357): the hero's level, gear and wounds,
## a foe fought, cast at or felled, the fall, the mimic, a flight.
##
## Each `step_<name>()` is the step a flag names in scripts/harness_flags.txt
## (`flag | takes | does | step | order`); harness.gd runs the steps of the
## flags it was given in their order, awaiting each.

## The harness (harness.gd): its tree, its key presses and what's open.
var h: Harness
var world: World
var flags: HarnessFlags
## The report line's fields; a value known only part-way through is noted
## as it's known.
var report: HarnessReport

## How long `kill` swings at most, in the game's seconds (PIX-379: a level-1
## hero's swings fell the Hollow King in about 222).
const KILL_SECONDS := 300.0


func step_clear() -> void:
	# Fell every foe on the map at once (a floor of the Kings' Vault, PIX-257).
	# Twice more for what a blow leaves (PIX-489: a slime's halves, a
	# skeleton's bones), each once the halves can be struck.
	for again in 3:
		for foe in h.get_tree().get_nodes_in_group("mobs"):
			foe.take_hit(99999, foe.global_position + Vector2.LEFT)
		await h.get_tree().create_timer(preload("res://scripts/trick_brain.gd").BURST_SECONDS + 0.05).timeout
	await h.get_tree().create_timer(0.6).timeout


## `--wear iron_helm,iron_armor`: gear put on the hero (drawn on them, PIX-129).
func step_wear() -> void:
	for item_id: String in flags.list("--wear"):
		var piece := InventoryState.create_gear(item_id)
		GameState.pack.gear.append(piece)
		GameState.upkeep.equip(piece["uid"])


## `wounded` (PIX-322): a quarter of the hero's health left, for a bench
## to mend.
func step_wounded() -> void:
	GameState.upkeep.hurt(int(GameState.hero.stats["maxHp"]) - maxi(1, int(GameState.hero.stats["maxHp"]) / 4))
	world.player.health.heal()


## `--ail poison` (PIX-484): the hero afflicted, sure to take, as a foe's
## blow would.
func step_ail() -> void:
	world.player.health.afflict({"kind": flags.value("--ail"), "chance": 1.0, "turns": 30, "power": 1})
	await h.get_tree().create_timer(0.3).timeout


func step_mimic() -> void:
	# Pair with `--map mirefen`: open the mire's mimic chest; `--wait`
	# catches its shudder (under 0.6 s) or the ambush after.
	world.player.position = MapView.center(Vector2i(42, 13))
	world.camera_rig.cut()
	world.player_cell = Vector2i(42, 13)
	world.player.health.invulnerable = true
	world.player.face(Vector2.UP)
	world.interaction.interact()


## A blow no hero survives: the fall, then waking at the inn; after the
## fight when there's one (PIX-288: felled mid-fight).
func step_die() -> void:
	if not flags.has("fight"):
		await _die()


func step_cast() -> void:
	# A foe where the skill reaches - two steps away, a step for a blow
	# (PIX-410) - then the first skill: the strike, the flash, the log.
	# `--skill N` (PIX-396): the dock's Nth skill, or any the hero knows by its
	# name (ice_armour), put on the first key; `--crowd N`, so many foes, `--foe`
	# of that kind.
	var asked := flags.value("--skill", "1")
	if not asked.is_valid_int():
		Skills.bind(GameState.hero, Harness.key_of(asked), 0)
		asked = "1"
	var index := int(asked) - 1
	var docked: Array = Skills.docked(GameState.hero)
	var at: Vector2i = world.player_cell + Vector2i(1 if index < docked.size() and docked[index].get("reach", "") in ["melee", "sweep"] else 2, 0)
	world.player.health.invulnerable = true
	for nth in int(flags.value("--crowd", "1")):
		var cell: Vector2i = at + [Vector2i.ZERO, Vector2i(1, -1), Vector2i(1, 1), Vector2i(2, 0), Vector2i(0, 2), Vector2i(0, -2), Vector2i(3, 1), Vector2i(3, -1)][nth % 8]
		world.foes.spawn_enemy(flags.value("--foe", "orc"), cell, world.map.region_at(cell))
	world.player.face(Vector2.RIGHT)
	await h.get_tree().create_timer(0.2).timeout
	world.player.skills.cast(index)
	await h.get_tree().create_timer(0.15).timeout


func step_fight() -> void:
	# `--foe <species>` picks the opponent (default orc); `hurt` lets it bite.
	var foe := flags.value("--foe", "orc")
	world.player.health.invulnerable = not flags.has("hurt")
	# `--foe-distance N` stands it N cells off (an elite's opener from range);
	# by default where the hero's swing reaches it (PIX-410): a step off for
	# a blade, two for a bow or a staff (two for every swing until the
	# blade's reach was cut to the cell in front).
	var shot: bool = Reach.swing(world.player.art["attack"]).get("shot", false)
	var foe_distance := int(flags.value("--foe-distance", "2" if shot else "1"))
	# A named monster's id (`--foe greymaw`) brings it out of its lair (PIX-156):
	# the one in its lair on this map when it's here (PIX-255: no twin
	# beside it in the shot).
	var opponent: Node = null
	# One that keeps to a hall (PIX-693) is met there, not by the floor's
	# stair, where no `--at` says; its guards down, as its fight begins.
	_send_off_guards(Hunts.named(foe))
	if not flags.has("--at"):
		_meet_in_hall(Hunts.named(foe))
	var at: Vector2i = world.player_cell + Vector2i(foe_distance, 0)
	# `--foe-at x,y` (PIX-288): on that cell instead (a boss across water).
	if flags.has("--foe-at"):
		var spot := flags.list("--foe-at")
		at = Vector2i(int(spot[0]), int(spot[1]))
	if not Hunts.named(foe).is_empty():
		for mob in h.get_tree().get_nodes_in_group("mobs"):
			if not mob.dying and mob.fighter.get("named", "") == foe:
				opponent = mob
		if opponent != null:
			opponent.position = MapView.center(at)
			opponent.home = opponent.position
			opponent.reset_physics_interpolation()
		else:
			opponent = world.foes.spawn_named(foe, at)
	else:
		# The map's region where it stands (PIX-379): its loot, its shards.
		opponent = world.foes.spawn_enemy(foe, at, world.map.region_at(at), "", flags.has("elite"))
	# `alone`: its room's own pack gone first, as a hero clears it.
	if flags.has("alone"):
		_send_off(func(mob: Enemy) -> bool: return mob != opponent)
	world.player.face(Vector2.RIGHT)
	# `pack` (PIX-340): the rest of its pack round it, all on the hunt.
	var pack: Array[Node] = [opponent]
	if flags.has("pack"):
		# `--pack-size N` (PIX-492): that many, a second pair a cell on, each
		# where it walks straight from the first (by the village's wall two
		# stood behind it), so back past the first where a wall stops them.
		for i in range(0, 16):
			var cell: Vector2i = at + [Vector2i.DOWN, Vector2i.UP][i % 2] + Vector2i([0, 1, 2, 3, -1, -2, -3, -4][i / 2], 0)
			if pack.size() < int(flags.value("--pack-size", str(Foes.PACK_SIZE))) and Packs.walks_straight(world.map, MapView.center(at), MapView.center(cell)):
				pack.append(world.foes.spawn_enemy(foe, cell, world.map.region_at(at)))
		for member in pack:
			member.notice()
	# `--foe-left S` (PIX-288): the fight already on, the foe hunting the
	# hero with its bar up, then a blow down to that share of its health,
	# its ghost still easing as the swings that follow land.
	if flags.has("--foe-left"):
		opponent.notice()
		await h.get_tree().create_timer(0.3).timeout
		var left := maxi(1, roundi(int(opponent.fighter["maxHp"]) * float(flags.value("--foe-left"))))
		opponent.take_hit(maxi(0, int(opponent.fighter["hp"]) - left), opponent.global_position + Vector2.LEFT)
	# `--foe-ail poison`: afflicted, sure to take, its next tick as strong
	# as the health it has left (PIX-288: a boss an ailment finishes).
	if flags.has("--foe-ail"):
		var ailment := {"kind": flags.value("--foe-ail"), "chance": 1.0, "turns": 3, "power": int(opponent.fighter["hp"])}
		opponent.ailments.inflict(ailment, func() -> float: return 0.0)
	if flags.has("slay"):
		# Felled outright: what its death pays (a named one's bounty); a
		# blow as big as its health, so the number over it reads true.
		await h.get_tree().create_timer(0.2).timeout
		opponent.guarding = false
		opponent.take_hit(int(opponent.fighter["hp"]), opponent.global_position + Vector2.LEFT)
		await _hear_out(opponent)
	# A `play` session (PIX-435) fights with its own keys: handed over before
	# the first swing, with no wait, the foe whole and where the flags stood it.
	if flags.has("play"):
		return
	if flags.has("--roll"):
		await fight_rolling(pack, float(flags.value("--roll")))
		return
	# `kill` swings until the foe (its pack) drops, KILL_SECONDS at most
	# (PIX-379); plain `fight` swings once a foe and is caught mid-swing.
	var swings := pack.size()
	var kills_before: int = world.foes.kills
	var since := GameClock.played()
	# What the fight costs (PIX-410): every blow's health (a level-up's heal
	# gives none back) until the foe falls, or the hero does.
	var cost := {"lost": 0, "at": GameState.hero.hp, "fell": -1.0}
	var count := func(hp: int, _max_hp: int) -> void:
		if float(cost["fell"]) >= 0.0:
			return
		cost["lost"] += maxi(0, int(cost["at"]) - hp)
		cost["at"] = hp
		if hp == 0:
			_say_left(pack)
			cost["fell"] = GameClock.played() - since
	GameState.hp_changed.connect(count)
	var i := 0
	while flags.has("kill") or i < swings:
		if _wants_potion():
			await _drink()
		if _cast_skill():
			while world.player.attacking or world.player.stepping:
				await h.get_tree().physics_frame
		# At the nearest of the pack still standing (a lone foe's a pack of
		# one: PIX-410, a blade reaches only the way the hero faces). A
		# Variant, as a freed foe can't be passed as a Node to be checked
		# (PIX-372).
		var standing := pack.filter(func(member: Variant) -> bool: return is_instance_valid(member) and not member.dying)
		if not standing.is_empty():
			var hero: Vector2 = world.player.global_position
			standing.sort_custom(func(a: Node2D, b: Node2D) -> bool: return a.global_position.distance_to(hero) < b.global_position.distance_to(hero))
			await _close_on(standing[0])
			if is_instance_valid(standing[0]):
				world.player.face(standing[0].global_position - world.player.global_position)
		world.player.swing.attack()
		i += 1
		if flags.has("kill") or i < swings:
			await h.get_tree().create_timer(minf(PlayerSwing.ATTACK_COOLDOWN, float(world.player.swing.blow.get("cooldown", PlayerSwing.ATTACK_COOLDOWN)))).timeout
			# A finisher takes longer to recover from (PIX-693).
			while not world.player.swing.attack_ready:
				await h.get_tree().physics_frame
		# Down when it fell or stood down, not when something else did
		# (PIX-379: a bone knight beside the Bone Abbot).
		if pack.all(func(member: Variant) -> bool: return not is_instance_valid(member) or member.dying) or GameClock.played() - since > KILL_SECONDS:
			break
		# The wins rising while some of the pack still stand (PIX-343:
		# at each kill, not held to the fight's end).
		# Once one is up: a kill's float rises as its first spark lands
		# (PIX-492), a breath after the fall.
		if world.foes.kills > kills_before and report.noted("rising") == "" and world.fx.rising_now() > 0:
			report.note("rising", str(world.fx.rising_now()))
	GameState.hp_changed.disconnect(count)
	if flags.has("kill"):
		# How long it took and what it cost (PIX-410: the reaches' balance).
		var fell := float(cost["fell"]) >= 0.0
		report.note("fought", "%.1fs -%d%s" % [float(cost["fell"]) if fell else GameClock.played() - since, cost["lost"], " fell" if fell else ""])
		await _hear_out(opponent)
	await h.get_tree().create_timer(0.4 if flags.has("kill") else 0.1).timeout
	if flags.has("die"):
		await _die()


## A step after a foe gone for a friend of the hero's, as a player takes (alone, it
## comes to the hero, who stands): a second at most, to a blade's reach.
func _close_on(foe: Enemy) -> void:
	if world.friends().is_empty() or Reach.swing(world.player.art["attack"]).get("shot", false):
		return
	for _tick in 60:
		if not is_instance_valid(foe) or foe.dying or foe.global_position.distance_to(world.player.global_position) < 22.0:
			break
		world.player.scripted_dir = world.player.global_position.direction_to(foe.global_position)
		await h.get_tree().physics_frame
	world.player.scripted_dir = Vector2.ZERO


## Every run's: a fifth of a second where a fight would be (a fight's own
## waits stand in for it).
func step_breath() -> void:
	if not flags.has("fight"):
		await h.get_tree().create_timer(0.2).timeout


func step_rollaway() -> void:
	# Two rolls away from the foe (PIX-493: they sent a wolf home, whole
	# again), each once the last is over.
	var hero: Vector2 = world.player.global_position
	var away := Vector2.LEFT
	for mob: Node2D in h.get_tree().get_nodes_in_group("mobs"):
		if mob.hunting and not mob.dying:
			away = (hero - mob.global_position).normalized()
	for i in 2:
		world.player.moves.dodge(away)
		await h.get_tree().create_timer(0.6).timeout


func step_ontell() -> void:
	# Once a foe's trick shows its mark, the hero a row over that foe, where
	# the mark stands (PIX-667: the loud orc a row under the hero, its arm
	# hidden through the whole rally); a tick for the mark to make room.
	for _tick in 600:
		for mob: Enemy in h.get_tree().get_nodes_in_group("mobs"):
			if not mob.dying and is_instance_valid(mob.drawing.trick_mark):
				world.player.position = mob.global_position + Vector2(0, -MapView.TILE)
				await h.get_tree().physics_frame
				return
		await h.get_tree().physics_frame


func step_flee() -> void:
	# Run for the way out mid-fight (PIX-232): whatever hunts the hero
	# has seen them, then the map's first portal is taken.
	for mob in h.get_tree().get_nodes_in_group("mobs"):
		if not mob.hunting and not mob.dying:
			mob.notice()
	world.departure.use_portal(world.map.portals.values()[0])
	await h.get_tree().create_timer(0.5).timeout


## `meeting`: whoever this map's named foes wait behind, gone, so they rise.
func step_meeting() -> void:
	for entry: Dictionary in Hunts.all():
		if entry["mapId"] == world.map.id:
			_send_off_guards(entry)


## A named foe's guards gone (Foes.guarded).
func _send_off_guards(entry: Dictionary) -> void:
	if entry.has("guards"):
		_send_off(func(mob: Enemy) -> bool: return mob.spawn_id == entry["guards"])


## The foes `goes` picks gone, their packs on the slain ledger: only freed,
## Foes.keep_hours brought them home, out of sight, into the fight.
func _send_off(goes: Callable) -> void:
	for mob: Enemy in h.get_tree().get_nodes_in_group("mobs"):
		if not goes.call(mob):
			continue
		if mob.spawn_id != "" and mob.spawn_id not in GameState.world.slain:
			GameState.world.slain.append(mob.spawn_id)
			GameState.world.slain_at[mob.spawn_id] = GameState.world.steps
		mob.remove_from_group("mobs")
		mob.queue_free()


## The hero stood before `entry`'s lair, for one that keeps to a hall
## (Hunts.hall).
func _meet_in_hall(entry: Dictionary) -> void:
	if not Hunts.hall(entry).has_area():
		return
	var cell := Hunts.lair(entry) + Vector2i.DOWN
	world.player.position = MapView.center(cell)
	world.player.reset_physics_interpolation()
	world.player_cell = cell
	world.last_player_position = world.player.position
	world.camera_rig.cut()


## Seconds until the next told blow that would land on the hero where they
## stand, INF for none: a mark under them, or a bite told in reach.
func _due() -> float:
	var hero: Vector2 = world.player.global_position
	var due := INF
	for mark: Polygon2D in h.get_tree().get_nodes_in_group(Telegraph.TOLD):
		if not mark.has_meta("struck") and Geometry2D.is_point_in_polygon(hero, mark.polygon):
			due = minf(due, float(mark.get_meta("strikes_at")) - GameClock.played())
	for mob: Enemy in h.get_tree().get_nodes_in_group("mobs"):
		if mob.attack.tell_left >= 0.0 and not mob.dying and mob.attack.bites_at(hero):
			due = minf(due, mob.attack.tell_left)
	var carts := _carts()
	return due if carts == null else minf(due, carts.due(hero))


## The mine's carts, or null (out of a dungeon there are no such objects).
func _carts() -> MineCarts:
	var objects := world.view.dungeon_objects
	return null if objects == null else objects.get_node_or_null("mine_carts") as MineCarts


## `carting`: the boss's cart used as a hero who understood the mine does: to
## the cart, off its rail, and sent once `foe` stands on its way. True while
## that is what they are about.
func _cart_at(foe: Enemy) -> bool:
	var hero := world.player
	var carts := _carts()
	if not flags.has("carting") or carts == null or carts.carts[0].heap != null:
		return false
	var cart := carts.carts[0]
	var opened: bool = (foe.brain as EliteBrain).telling == "spent" and foe.state == EnemyState.CAST
	# Open, it is struck while it lasts; on its way, the cart is waited for.
	if cart.way != 0 or (opened and hero.global_position.distance_to(foe.global_position) < 4.0 * MapView.TILE):
		return cart.way != 0 and not opened and hero.swing.struck().is_empty()
	var from := cart.cells[cart.at]
	var beside: Array[Vector2i] = []
	for step in BlackIce.WAYS:
		if world.map.is_walkable(from + step) and from + step not in cart.cells:
			beside.append(from + step)
	beside.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return hero.global_position.distance_to(Packs.middle(a)) < hero.global_position.distance_to(Packs.middle(b)))
	var stand := Packs.middle(beside[0]) + Vector2(beside[0] - from) * 3.0
	if hero.global_position.distance_to(stand) > 10.0:
		hero.scripted_dir = hero.global_position.direction_to(stand)
		return true
	var to_foe := foe.global_position - Packs.middle(from)
	var ahead := Vector2(cart.cells[MineCarts.end_of(cart.cells, MineCarts.way_of(cart.cells, cart.at, {}))] - from).normalized()
	if to_foe.dot(ahead) > 0.0 and absf(to_foe.dot(ahead.orthogonal())) < (Enemy.body_of(foe.fighter).x + MineCarts.WIDE.y) / 2.0:
		carts.send(cart)
	return hero.swing.struck().is_empty()


## Whether a `carting` hero has a cart to keep clear of, and the way off its
## rail from where they stand.
func _cart_comes() -> bool:
	return flags.has("carting") and _carts() != null and _carts().carts[0].way != 0


func _off_the_rail() -> Vector2:
	var rail := _carts().carts[0].cells
	var across := Vector2(rail[1] - rail[0]).orthogonal()
	return across if (world.player.global_position - Packs.middle(rail[0])).dot(across) >= 0.0 else -across


## `--potions greater_potion:3` (PIX-694): the health potions in the pack,
## and no others.
func step_potions() -> void:
	for id: String in GameState.pack.items.keys():
		if Catalog.item(id).has("restoreHp"):
			GameState.pack.items.erase(id)
	for entry in flags.list("--potions"):
		GameState.pack.add_item(entry.get_slice(":", 0), int(entry.get_slice(":", 1)))
	GameState.pack_changed()


## How long a hand takes over the pack, from opening it to the drink.
const PACK_SECONDS := 1.5


## A `--drink` hero drinks under this share of their health: a half, a third.
var drinks_under := 2


## Whether a `--drink` hero drinks now: under that share, and free to.
func _wants_potion() -> bool:
	var hero := world.player
	if not flags.has("--drink") or GameState.hero.hp * drinks_under >= int(GameState.hero.stats["maxHp"]) or not hero.can_act() or hero.attacking:
		return false
	return GameState.upkeep.potions_left() > 0 and hero.health.may_drink()


## `skilled`: the hero's skills used as a player does who presses what they
## can pay for: under half their health the smallest heal that makes them
## whole (else the largest), otherwise a ward or a boon that isn't on them
## already, then the strongest strike that reaches, never into a raised guard.
## True when one went.
func _cast_skill() -> bool:
	var hero := world.player
	if not flags.has("skilled") or not hero.skills.can_cast():
		return false
	var missing := int(GameState.hero.stats["maxHp"]) - GameState.hero.hp
	var hurt := missing * 2 > int(GameState.hero.stats["maxHp"])
	var foes: Array = hero.swing.living_foes().filter(func(foe: Enemy) -> bool: return foe.hunting and not foe.turns_blows())
	var best := -1
	var worth := 0.0
	var docked := Skills.docked(GameState.hero)
	for index in docked.size():
		var skill: Dictionary = docked[index]
		if skill.is_empty() or Skills.cast_block(GameState.hero, skill) != "" or (int(skill.get("hpCost", 0)) > 0 and hurt):
			continue
		# What it left last time still runs: not again yet.
		if hero.lasting.share_left(skill["key"]) > 0.0:
			continue
		var value := 0.0
		if skill["kind"] == "heal":
			var mended := Skills.heal_power(GameState.hero, GameState.pack, skill)
			# Over any strike's; past what is missing, less is better.
			value = 0.0 if not hurt else 1000.0 + (mended if mended < missing else 2.0 * missing - mended * 0.001)
		elif skill["kind"] == "self":
			value = 0.0 if foes.is_empty() else 100.0 - int(skill["mpCost"])
		else:
			var struck: int = hero.skills.skill_targets(skill, foes).size()
			# A field's comes again each second, on as many as it may strike.
			value = float(skill["multiplier"]) * mini(struck, int(skill.get("field", {}).get("strikes", struck))) * float(skill.get("field", {}).get("seconds", 1.0))
		if value > worth:
			worth = value
			best = index
	if best >= 0:
		hero.skills.cast(best)
		casts += int(hero.casting)
	report.note("casts", str(casts))
	return hero.casting


## Skills cast by `skilled` so far.
var casts := 0


## A potion drunk mid-fight as `--drink` says (PIX-694): from the pack, the
## screen opened, read a moment and E on its first potion.
func _drink() -> void:
	world.player.scripted_dir = Vector2.ZERO
	if flags.value("--drink") == "key":
		world.player.health.press_quick(0)
		return
	world.screens.open_inventory()
	var pack := world.get_children().filter(func(node: Node) -> bool: return node is InventoryScreen)[-1] as InventoryScreen
	await h.get_tree().create_timer(PACK_SECONDS).timeout
	pack.selected = Prologue.potion_row(pack._rows())
	pack._primary()
	if not pack.is_queued_for_deletion():
		pack.close()
	while h.get_tree().paused:
		await h.get_tree().physics_frame


## How late a `--roll` may come: held by a swing past that, it is let go, or
## a roll asked for too soon would turn into one at the last instant.
const LEAD_SLACK := 0.05
## Who knows the ways round what stands between the hero and a foe, null in a
## fight on open ground.
var guide: Companion


## `--roll S` (PIX-693): the fight as a hero who reads it has it, on the
## game's own rules (its roll, its chain): they close in on the nearest of
## `pack`, swing when it can be struck, hold their blade while it is told a
## blow is coming or a guard is up, and roll through it S seconds before the
## blow lands. Once and it is over, unless `kill`. `--reads 0.5` rolls only
## that share of the blows, every other one, and stands in the rest. `pack` may
## grow as it is fought (RealmBattle's next wave).
func fight_rolling(pack: Array, lead: float) -> void:
	var hero := world.player
	var since := GameClock.played()
	var lost := {"hp": 0, "at": GameState.hero.hp}
	var count := func(hp: int, _max_hp: int) -> void:
		lost["hp"] += maxi(0, int(lost["at"]) - hp)
		lost["at"] = hp
		if hp == 0:
			_say_left(pack)
	GameState.hp_changed.connect(count)
	# How much of the next blow is read: rolled each time it adds up to one.
	var share := float(flags.value("--reads", "1"))
	var read := share
	var was_due := INF
	hero.swing.craft.rules = HeroRules.craft(GameState.hero, GameState.pack)
	while GameClock.played() - since < KILL_SECONDS and not hero.dead:
		var standing := pack.filter(func(member: Variant) -> bool: return is_instance_valid(member) and not member.dying)
		if standing.is_empty():
			break
		standing.sort_custom(func(a: Node2D, b: Node2D) -> bool: return a.global_position.distance_to(hero.global_position) < b.global_position.distance_to(hero.global_position))
		var foe := standing[0] as Enemy
		var to_foe := foe.global_position - hero.global_position
		var due := _due()
		# A new blow told once the last has landed or been left behind.
		if was_due != INF and (due == INF or due > was_due + 0.02):
			read = fmod(read, 1.0) + share
		was_due = due
		hero.scripted_dir = Vector2.ZERO
		# A bow is drawn behind a guard and held till it is at its best and the
		# guard down; a roll lets the string go.
		var draws: bool = hero.swing.craft.rules.has("draw")
		if hero.swing.drawn and not foe.turns_blows() and due > lead + 0.28 and GameClock.played() - hero.swing.craft._drawn_at >= float(hero.swing.craft.rules["draw"]["full"]):
			hero.swing.holding = false
		if due == INF and _wants_potion():
			await _drink()
		elif read >= 1.0 and due <= lead and due > lead - LEAD_SLACK and hero.moves.can_dodge():
			hero.moves.dodge(to_foe if not _cart_comes() else _off_the_rail())
			if not flags.has("kill"):
				break
		elif due > lead + 0.28 and _cart_at(foe):
			pass
		elif hero.can_act() and due > lead + PlayerSwing.ATTACK_COOLDOWN:
			hero.face(to_foe)
			if _cast_skill():
				pass
			elif hero.swing.struck().is_empty():
				hero.scripted_dir = _way_to(foe)
			elif hero.swing.can_attack() and (draws or not foe.turns_blows()):
				hero.swing.holding = draws
				hero.swing.attack()
		await h.get_tree().physics_frame
	hero.scripted_dir = Vector2.ZERO
	GameState.hp_changed.disconnect(count)
	report.note("fought", "%.1fs -%d%s" % [GameClock.played() - since, lost["hp"], " fell" if hero.dead else ""])
	await h.get_tree().create_timer(0.4).timeout


func _way_to(foe: Enemy) -> Vector2:
	var hero := world.player.global_position
	if guide != null and not Packs.walks_straight(world.map, hero, foe.global_position):
		var way := guide.plan(Packs.cell_of(hero), Packs.cell_of(foe.global_position))
		if way.size() > 1:
			return hero.direction_to(Packs.middle(way[1]))
	return hero.direction_to(foe.global_position)


## How far the hero got as they fell, in the log: a balance pass reads it.
func _say_left(pack: Array) -> void:
	for foe: Variant in pack:
		if is_instance_valid(foe):
			print("[fight] %s left at %d%%" % [foe.fighter["id"], roundi(100.0 * float(foe.fighter["hp"]) / float(foe.fighter["maxHp"]))])


## One that stands down rather than falls (PIX-255) has its say: the run
## waits for its words, which --keys then read through. A Variant: the
## foe may be freed (PIX-372).
func _hear_out(foe: Variant) -> void:
	var waited := 0.0
	while is_instance_valid(foe) and foe.stood_down and waited < 3.0 and not world.get_children().any(func(node: Node) -> bool:
			return node.get_script() == preload("res://scripts/dialogue_box.gd")):
		await h.get_tree().create_timer(0.1).timeout
		waited += 0.1


## A blow no hero survives: the fall, then waking at the inn.
func _die() -> void:
	world.player.take_hit(99999, world.player.global_position + Vector2.LEFT)
	await h.get_tree().create_timer(Fall.LIES_S + Fall.CLOSES_S + 0.6).timeout
