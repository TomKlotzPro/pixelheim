class_name RealmBattle
extends Node2D
## areas: combat field story
## The fight at one of the realm's camps (Battles): at a great one the company
## before it, waiting for the hero; on their word the camp's foes, awake, in
## waves, and the soldiers among them (Soldier); and once their chief is down
## or nobody is left, the cheer, the crown's standard carried to the camp's
## fire, the captain's report and the camp free (Realm.free_camp). It goes
## with the map: lost or left, the company stands there whole next time.
## At a small one (`alone`) nobody asks: they are at blows before the hero comes
## in sight, nobody the better for it till the hero is with them (`joined`).

enum { WAITING, FIGHTING, CHEERING, OVER }

## A hero further than this from the camp has left the fight.
const LEFT_BEHIND := 26.0 * MapView.TILE
## At a small camp the hero is with them from so near a foe, or from their first
## blow, and the battle's music comes in from so near.
const JOINS := 6.0 * MapView.TILE
const MUSIC_FROM := 13.0 * MapView.TILE
## How far off, across and down, whoever leads them hails the hero: well within the
## screen, for all of it to be read.
const HAILS := Vector2(8.5, 6.0) * MapView.TILE
## The second half of what two of them shout, after the first; and of what one
## says alone, once the first is gone from over their head.
const ANSWERS_S := 1.3
const GOES_ON_S := 2.1
## The camp hears them coming from so far, or after so long.
const HEARD := 5.5 * MapView.TILE
const HEARD_AFTER := 6.0
## The next wave comes a breath after so few of the last stand, or after so long.
const FEW := 1
const BREATH_S := 3.0
const NEXT_AFTER := 30.0
## How they come out, round the first of them, in cells.
const DRAWN_UP: Array[Vector2i] = [Vector2i.ZERO, Vector2i(-2, 1), Vector2i(2, 1), Vector2i(0, 2), Vector2i(-3, 0), Vector2i(3, 0)]
## How often who fights whom is looked at again, and how long a foe keeps to
## the hero who struck it.
const LOOKS_AGAIN := 0.35
const KEEPS_TO_HERO := 3.0
## The share of the foes that come for the hero by themselves, one at least and
## only from so near, how many at once whatever they did, their chief one of
## them, and how many go for one soldier.
const HEROS := 0.3
const ON_HERO := 2
const IN_IT := 9.0 * MapView.TILE
const ON_ONE := 2
## At a small camp the chief is the company's for so long, unless the hero
## strikes him.
const HOLD_CHIEF_S := 14.0
## The ways round a foe a soldier may stand, and how near two of them do.
const WAYS := 10
const APART := 18.0
## A foe driven off runs so long, then is lost to sight.
const RUNS_S := 1.5
const FADES_S := 0.5
const CHEERS_S := 2.2
## The standard is seen planted before the card says whose the road is, and
## the card gone before the captain speaks.
const SEEN_S := 1.4
const CARD_S := 3.4
## Where the company stands once the camp is theirs, from its fire.
const ROUND_THE_FIRE: Array[Vector2] = [Vector2(-34, 6), Vector2(34, 6), Vector2(-22, 26), Vector2(22, 26), Vector2(-50, 20), Vector2(50, 20)]
## And the squads' soldiers, in a ring outside it.
const OUTSIDE := 1.8
## Where the squads the crown has signed for (Guard.squads) stand behind the
## others at a great camp, round its captain, in cells: a way through the middle.
const SECOND_RANK: Array[Vector2i] = [
	Vector2i(-5, 2), Vector2i(-3, 2), Vector2i(-4, 3), Vector2i(3, 2), Vector2i(5, 2), Vector2i(4, 3), Vector2i(-2, 4), Vector2i(2, 4), Vector2i(0, 5),
]
## The standard from whoever carries it, and how long that takes at most.
const ON_SHOULDER := Vector2(-4, -3)
const CARRIED_BY := 16.0
const STANDARD := "standard_crown"

var world: World
var entry := {}
var numbers := {}
var doing := WAITING
## Whether the hero is with them: at a small camp once they are near.
var joined := true
## Whoever leads: the captain, or one of the guard at a small camp.
var captain: Soldier
var soldiers: Array[Soldier] = []
## How many of them are of the squads: the more come, the more come out.
var squads := 0
var foes: Array[Enemy] = []
var chief: Enemy
var wave := 0
## For the report: the foes that ran, and the health of all who came out.
var ran := 0
var health := 0
## Over the captain while he waits for a word, as over a villager.
var _mark: Sprite2D
var _standard: Node2D
var _bearer: Soldier
var _camp := {}
var _since := 0.0
var _looks_in := 0.0
## How long so few of a wave have stood.
var _few_for := 0.0
## Whether the camp has seen them coming.
var _met := false
var _told := false
## Whether the camp is still to be drawn as the crown keeps it (_settle).
var _settling := false
var _hailed := false


## The company at `camp` on the world's map, waiting or at blows.
static func at(on: World, camp: Dictionary) -> RealmBattle:
	var battle := RealmBattle.new()
	battle.world = on
	battle.entry = camp
	battle.numbers = Battles.of(camp["id"])
	battle.joined = not camp["alone"]
	battle.y_sort_enabled = true
	# With the place it goes, as what stands there does.
	battle.add_to_group("decor")
	on.actors.add_child(battle)
	return battle


func _ready() -> void:
	for spawn: Dictionary in Bestiary.spawns_on(world.map.id):
		if spawn["id"] == entry["spawn"]:
			_camp = CampLife.of(world.map, world.view.camps, spawn, world.view.field)
			if _camp.is_empty():
				var home := MapView.center(Vector2i(spawn["x"], spawn["y"]))
				_camp = {"home": home, "fire": home, "tent": home}
	var stand := Battles.captains_cell(entry["id"])
	captain = _post(numbers.get("captain", "captain"), stand, "stands", numbers["facing"])
	if GameState.settings.quest_marks and not entry["alone"]:
		_mark = Npc.mark_sprite("offer", false)
		_mark.position = Npc.mark_spot(_mark.texture.get_size(), captain.sprite.sprite_frames, captain.sprite.animation, captain.sprite.position, captain.sprite.scale)
		captain.add_child(_mark)
	for each: Array in numbers["who"]:
		# In his row they face the camp; behind it, one another.
		var looks: String = numbers["facing"] if int(each[1]) == 0 else "right" if int(each[0]) < 0 else "left"
		soldiers.append(_post(each[2], stand + Vector2i(int(each[0]), int(each[1])), each[3] if each.size() > 3 else "stands", looks))
	if not entry["alone"]:
		for id in Guard.squads(GameState.progression.story_seen):
			soldiers.append(_post(Soldier.SQUADS[id], stand + SECOND_RANK[squads], "stands", numbers["facing"], id))
			squads += 1
	_standard = Node2D.new()
	_standard.position = captain.position + Vector2(15 if numbers["facing"] == "left" else -15, -3)
	_standard.add_child(WorldArt.sprite("things", STANDARD))
	add_child(_standard)
	if entry["alone"]:
		_met = true
		_rise()
		_first_wave()


func _post(kind: String, cell: Vector2i, how: String, looks: String, sheet := "") -> Soldier:
	var one := Soldier.new()
	one.world = world
	one.battle = self
	one.kind = kind
	one.sheet = sheet
	one.how = how
	one.looks = looks
	one.position = MapView.center(_open_by(cell))
	add_child(one)
	one.reset_physics_interpolation()
	return one


## `cell`, or the open one nearest it that nobody stands on.
func _open_by(cell: Vector2i, taken := {}) -> Vector2i:
	for one: Soldier in company():
		taken[Packs.cell_of(one.position)] = true
	for far in 6:
		for y in range(-far, far + 1):
			for x in range(-far, far + 1):
				var spot := cell + Vector2i(x, y)
				if maxi(absi(x), absi(y)) == far and not taken.has(spot) and world.map.is_walkable(spot) and not world.map.portals.has(spot):
					return spot
	return cell


## The captain and all who came with them.
func company() -> Array[Soldier]:
	var out: Array[Soldier] = soldiers.duplicate()
	if captain != null:
		out.append(captain)
	return out


func captains_name() -> String:
	return Guard.one(entry["lead"])["name"] if entry["alone"] else String(Npcs.by_id("greyhold_fenwick", [])["hired"]["as"]["name"])


## The card that says a small camp is free, in the words of whoever led them
## there: there and then (_plant), or in the morning (features/realm_map).
static func news(on: World, camp: Dictionary) -> void:
	var words := _report_of(camp)
	on.hud.cards.title_card(Text.t("%s: all clear") % camp["land"], HudCards.in_two(words), UiStyle.reading_seconds(words))


static func _report_of(camp: Dictionary) -> String:
	return Text.t("%s: \"%s\"") % [Guard.one(camp["lead"])["name"], Standing.addressed(camp["report"])]


# --- The word -----------------------------------------------------------------

## The hero before the captain: his lines and the question, his report again
## once it is over.
func talk() -> void:
	if doing == OVER and not _told:
		_report()
		return
	captain.facing = Gait.dir_of(world.player.global_position - captain.global_position)
	captain.play("idle")
	world.player.face(captain.global_position - world.player.global_position)
	var said := Battles.data()
	var box := DialogueBox.new()
	box.npc = {"id": "company", "name": captains_name(), "sprite": Soldier.SHEETS[captain.kind], "lines": [entry["report"]] if doing == OVER else [said["again"]] if Realm.out(GameState.settlement).get("tried", false) else numbers["ask"]}
	if doing == WAITING:
		box.choices = [said["yes"], said["no"]]
		box.replies = ["", said["later"]]
		box.on_choice = func(index: int) -> void:
			if index == 0:
				begin.call_deferred()
	world.add_child(box)


## The hero has said yes: everybody up, and the camp with them. At a small camp
## they are up already, and the hero is with them.
func begin() -> void:
	if doing == FIGHTING:
		_join(true)
	if doing != WAITING:
		return
	if _mark != null:
		_mark.queue_free()
	# Lost or left, the captain asks otherwise the next time.
	Realm.out(GameState.settlement)["tried"] = true
	GameState.mark_dirty()
	_since = 0.0
	Sound.play("boss_sighted")
	captain.say(Battles.data()["charge"][0] if GameState.has_seen(Crowning.CROWNED) else Text.t("For Pixelheim!"), true)
	_rise()
	soldiers[1].say(Battles.data()["charge"][1])
	soldiers[3].say(Battles.data()["charge"][2])
	_first_wave()


func _rise() -> void:
	doing = FIGHTING
	for one in company():
		one.rise()


## The hero with a small camp's company from now on, or gone from it: what is
## taken for theirs (the dragon that won't be ridden off, the purse nobody
## searches after a fall) goes by the group.
func _join(yes: bool) -> void:
	if joined != yes:
		joined = yes
		_since = 0.0
		for one in company():
			if yes:
				one.add_to_group(&"company")
			else:
				one.remove_from_group(&"company")


## Whether the hero is with them at a small camp, `away` when they can't be:
## hailed as they come in sight, and the music theirs once they are close.
func _with_them(left: Array[Enemy], away: bool) -> bool:
	var hero := world.player
	var near := INF
	for foe in left:
		near = minf(near, foe.global_position.distance_to(hero.global_position))
	away = away or hero.aloft
	if away or near < JOINS or left.any(func(foe: Enemy) -> bool: return foe.attack.hero_struck > 0.0):
		_join(not away)
	for foe in left:
		foe.hunting = joined or (not away and near < MUSIC_FROM)
	var off := (captain.global_position - hero.global_position).abs()
	if not _hailed and not away and off.x < HAILS.x and off.y < HAILS.y:
		_hailed = true
		var said := _shout("hail")
		if Realm.just_left(GameState):
			get_tree().create_timer(said + GOES_ON_S, false).timeout.connect(soldiers[-1].say.bind(Battles.data()["short_cut"], true))
	return joined


## What is shouted at a small camp: each piece by whoever leads it (0) or by the
## first of the others (1), one after the other. When the last is, in seconds.
func _shout(which: String) -> float:
	var at_s := 0.1
	var before: Soldier = null
	for piece: Array in numbers[which]:
		var who := captain if int(piece[0]) == 0 else soldiers[0]
		if before != null:
			at_s += GOES_ON_S if who == before else ANSWERS_S
		before = who
		get_tree().create_timer(at_s, false).timeout.connect(who.say.bind(piece[1], true))
	return at_s


# --- The foes -----------------------------------------------------------------

## The camp's own pack where each stood, awake and at the hero's level, and
## some more of them; out before their gate already where the camp has one, and
## at a small camp each before one of ours (`met`), with whoever `takes` brings.
func _first_wave() -> void:
	var kinds := _coming()
	var spots: Array[Vector2] = []
	for cell: Array in numbers.get("met", []):
		spots.append(MapView.center(_open_by(Battles.captains_cell(entry["id"]) + Vector2i(int(cell[0]), int(cell[1])))))
	var takes: Array = numbers.get("takes", [])
	for id: String in takes:
		GameState.spoils.clear_pack(id)
	for mob: Enemy in get_tree().get_nodes_in_group("mobs"):
		if (mob.spawn_id == entry["spawn"] or mob.spawn_id in takes) and not mob.dying:
			if not numbers.has("gate") and not entry["alone"]:
				spots.append(mob.global_position)
			mob.remove_from_group("mobs")
			mob.queue_free()
	# Or the hour brings them home meanwhile.
	world.foes.fought = entry["spawn"]
	wave = 1
	for i in kinds.size():
		_call_out(kinds[i], spots[i] if i < spots.size() else _by(_gate() if numbers.has("gate") else _camp["fire"], i), i, false)


## Who comes out next: the camp's own, and one more of them for each squad.
func _coming() -> Array:
	var kinds: Array = numbers["foes"][wave]
	return kinds + kinds.slice(0, ceili(squads / 3.0))


## Where they come out of their camp.
func _gate() -> Vector2:
	return MapView.center(Vector2i(int(numbers["gate"][0]), int(numbers["gate"][1]))) if numbers.has("gate") else _camp["tent"] + Vector2(0, MapView.TILE)


## The next of them, in the last their leader first; ours who sat it out have
## their breath back, and get up for it.
func _next_wave() -> void:
	var kinds := _coming()
	wave += 1
	_since = 0.0
	var last := _last()
	if last:
		world.messages.log_fight(numbers["leader"])
		if entry["alone"]:
			_shout("more")
	else:
		captain.say(Battles.data()["more"], true)
	Sound.play("boss_sighted")
	for one in company():
		if one.down():
			one.rise()
	for i in kinds.size():
		var foe := _call_out(kinds[i], _by(_gate(), i), i, last and i == 0)
		world.fx.appear(foe)
		if foe.fighter["elite"]:
			chief = foe


func _last() -> bool:
	return wave == numbers["foes"].size()


func _call_out(kind: String, at_spot: Vector2, breath: int, elite: bool) -> Enemy:
	var cell := Packs.cell_of(at_spot)
	var foe: Enemy = world.foes.spawn_enemy(kind, cell, world.map.region_at(cell), "", elite, true, Vector2i(-1, -1), Battles.lift(kind, GameState.hero.level))
	foe.global_position = at_spot
	foe.reset_physics_interpolation()
	Battles.harden(foe.fighter, entry["id"])
	# Theirs is to fight, whoever the hero is, and where they are.
	foe.woken = true
	foe.at_bay = true
	foes.append(foe)
	health += int(foe.fighter["maxHp"])
	if wave > 1:
		_wake(foe, breath)
	elif entry["alone"]:
		foe.peace.wake()
		foe.enter(EnemyState.CHASE)
	return foe


## Up and at them, each a breath after the one before.
func _wake(foe: Enemy, breath: int) -> void:
	var id := foe.get_instance_id()
	get_tree().create_timer(0.02 + 0.13 * breath, false).timeout.connect(func() -> void:
		var up := instance_from_id(id) as Enemy
		if up != null and not up.dying and up.state == EnemyState.IDLE:
			up.notice())


## Whether one of ours is near enough for the camp to be up.
func _heard(left: Array[Enemy]) -> bool:
	for foe in left:
		if foe.global_position.distance_to(world.player.global_position) < HEARD:
			return true
		for one in company():
			if foe.global_position.distance_to(one.global_position) < HEARD:
				return true
	return _since > HEARD_AFTER


## The `i`th open place about `spot`, each a cell from the others.
func _by(spot: Vector2, i: int) -> Vector2:
	var taken := {}
	for foe in standing():
		taken[Packs.cell_of(foe.global_position)] = true
	return MapView.center(_open_by(Packs.cell_of(spot) + DRAWN_UP[i % DRAWN_UP.size()], taken))


## Those still in the fight.
func standing() -> Array[Enemy]:
	var out: Array[Enemy] = []
	for foe: Variant in foes:
		if is_instance_valid(foe) and not foe.dying and not foe.faded and not foe.is_queued_for_deletion():
			out.append(foe)
	return out


## One has had enough: a start back, and off (EnemyFlight), no blow finding it,
## till it is lost to sight. It is out of the fight at once.
func drive_off(foe: Enemy) -> void:
	if foe.dying or foe.faded:
		return
	ran += 1
	foes.erase(foe)
	foe.quarry = null
	foe.wounds.interrupt(false)
	foe.attack.drop_tell()
	foe.vanish()
	foe.hunting = false
	foe.drawing.hide_health()
	if EnemyState.allowed(foe.state, EnemyState.FLEE):
		foe.run_off()
		foe.drawing.fright(GameState.settings.reduce_motion)
		Sound.play("foe_fright")
	var off := foe.create_tween()
	off.tween_interval(RUNS_S)
	off.tween_property(foe, "modulate:a", 0.0, FADES_S)
	off.tween_callback(foe.queue_free)


# --- The fight ----------------------------------------------------------------

func _physics_process(delta: float) -> void:
	_since += delta
	match doing:
		WAITING:
			_greet()
		FIGHTING:
			_fight(delta)
		CHEERING:
			# A digger that was under the ground as it was won comes up to this.
			for foe in standing():
				drive_off(foe)
			_carry()


## The captain turns to a hero who comes up, his mark away for E's cap, and
## back to the camp.
func _greet() -> void:
	var to := world.player.global_position - captain.global_position
	var near := to.length() < 4.0 * MapView.TILE
	if _mark != null:
		_mark.visible = not near
	var way: String = Gait.dir_of(to) if near else captain.looks
	if way != captain.facing:
		captain.facing = way
		captain.play("idle")


func _fight(delta: float) -> void:
	var away: bool = world.player.dead or world.player.global_position.distance_to(_camp["home"]) > LEFT_BEHIND
	if away and not entry["alone"]:
		return
	_looks_in -= delta
	if _looks_in > 0.0:
		return
	_looks_in = LOOKS_AGAIN
	var left := standing()
	if entry["alone"] and not _with_them(left, away):
		_pair_off(left)
		return
	if not _met and _heard(left):
		_met = true
		_since = 0.0
		for i in left.size():
			_wake(left[i], i)
	_few_for = _few_for + LOOKS_AGAIN if left.size() <= FEW else 0.0
	if not _last() and (_few_for > BREATH_S or (_met and _since > NEXT_AFTER)):
		_few_for = 0.0
		_next_wave()
		left = standing()
	elif _last() and (left.is_empty() or not is_instance_valid(chief) or chief.dying or chief.faded):
		_won(left)
		return
	_pair_off(left)


## Who goes for whom: the chief, those who shoot, those the hero has struck
## and the nearest of the rest are the hero's, the others a soldier's; and any
## but the chief a shield has just struck, that shield's.
func _pair_off(left: Array[Enemy]) -> void:
	var hero := world.player.global_position
	left.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.global_position.distance_squared_to(hero) < b.global_position.distance_squared_to(hero))
	var up := company().filter(func(one: Soldier) -> bool: return not one.done)
	var on := {}
	var heros := maxi(1, roundi(left.size() * HEROS))
	var chief_his: bool = not entry["alone"] or _since > HOLD_CHIEF_S or up.is_empty() or (chief in left and GameClock.played() - chief.attack.hero_struck < KEEPS_TO_HERO)
	var on_hero := int(chief in left and chief_his)
	for i in left.size():
		var foe := left[i]
		if foe.attack.tell_left >= 0.0 or foe.state == EnemyState.CAST:
			continue
		var best: Soldier = null
		var nearest: Soldier = null
		var his := joined and (foe == chief and chief_his or foe != chief and on_hero < ON_HERO and (not foe.attack.shot.is_empty() or i < heros or GameClock.played() - foe.attack.hero_struck < KEEPS_TO_HERO))
		if not his or foe.global_position.distance_to(hero) > IN_IT or not Packs.walks_straight(world.map, foe.global_position, hero):
			for one: Soldier in up:
				if int(on.get(one, 0)) < ON_ONE and (best == null or one.global_position.distance_squared_to(foe.global_position) < best.global_position.distance_squared_to(foe.global_position)):
					best = one
				if nearest == null or one.global_position.distance_squared_to(foe.global_position) < nearest.global_position.distance_squared_to(foe.global_position):
					nearest = one
			# Every one of them taken: with nobody to go for it lost heart, and walked home.
			if best == null:
				best = nearest
		if foe != chief:
			for one: Soldier in up:
				if one.draws(foe):
					best = one
		foe.quarry = best
		on_hero += int(best == null and foe != chief)
		if best != null:
			on[best] = int(on.get(best, 0)) + 1
		if _met:
			# Until the next look: no leash, however far the hero is.
			foe.route.bound_until = GameClock.played() + 1.0
		if _met and foe.state in [EnemyState.IDLE, EnemyState.HOMEWARD]:
			foe.at_bay = true
			foe.woken = true
			if joined and foe.state == EnemyState.IDLE:
				foe.notice()
			else:
				foe.enter(EnemyState.CHASE)
	# And each soldier the foe they are at, else the nearest with the fewest on it.
	var at_it := {}
	for one: Soldier in up:
		var foe := instance_from_id(one.foe_id) as Enemy if one.foe_id != 0 else null
		if foe != null and foe in left:
			at_it[foe] = int(at_it.get(foe, 0)) + 1
		else:
			one.foe_id = 0
	for one: Soldier in up:
		if one.foe_id == 0:
			var best: Enemy = null
			var least := INF
			# A shield looks for whoever is at the hero.
			var from := hero if one.kind == "shield" else one.global_position
			for foe in left:
				var far := from.distance_to(foe.global_position) + 40.0 * int(at_it.get(foe, 0)) + (30.0 if foe == chief else 0.0)
				if far < least:
					least = far
					best = foe
			if best != null:
				one.foe_id = best.get_instance_id()
				at_it[best] = int(at_it.get(best, 0)) + 1
	_places(up)


## The foe `one` is at, null for none.
func foe_of(one: Soldier) -> Enemy:
	if doing != FIGHTING or one.foe_id == 0:
		return null
	var foe := instance_from_id(one.foe_id) as Enemy
	return foe if foe != null and not foe.dying and not foe.faded else null


## Each beside their foe on a side of their own, over open ground, clear of the
## hero.
func _places(up: Array) -> void:
	var taken: Array[Vector2] = [world.player.global_position]
	for one: Soldier in up:
		var foe := foe_of(one)
		if foe == null:
			continue
		var middle := foe.global_position
		var reach := one.reach_of(foe)
		var from := middle.angle_to_point(one.global_position)
		var least := INF
		# Nobody shoots through a wall: with no clear line, half as far.
		for i in WAYS * (2 if one.kind == "bow" else 1):
			var off := Vector2.from_angle(from + TAU * i / WAYS) * (reach if i < WAYS else reach / 2.0)
			var spot := middle + off
			if (i >= WAYS and least < INF) or not Packs.walks_straight(world.map, middle, spot):
				continue
			# From its side, where a blow reads.
			var costs := one.global_position.distance_to(spot) + 24.0 * absf(off.y) / reach
			for other in taken:
				if other.distance_to(spot) < APART:
					costs += 90.0
			if costs < least:
				least = costs
				one.beside = off
		taken.append(middle + one.beside)


## Where everybody else is, for `one` to keep off them.
func crowd(one: Soldier) -> Array[Vector2]:
	var out: Array[Vector2] = [world.player.global_position]
	for other in company():
		if other != one:
			out.append(other.global_position)
	return out


# --- Over ---------------------------------------------------------------------

## The camp is the crown's at once, with what it had put by, and saved: a page
## shut on the cheering has won all the same. The gold is seen by the fire.
func _won(left: Array[Enemy]) -> void:
	doing = CHEERING
	_since = 0.0
	GameState.pack.gold += int(numbers["gold"])
	var found: Dictionary = numbers.get("found", {})
	for id: String in found:
		GameState.pack.add_item(id, int(found[id]))
	GameState.spoils.clear_pack(entry["spawn"])
	if entry["alone"]:
		GameState.mark_seen(Realm.LENT + entry["id"])
	Realm.free_camp(entry["id"], GameState)
	# As the crown keeps it, drawn a little of each frame while they cheer.
	world.arrival.drop_ahead()
	world.arrival.draw_again_begun()
	for foe in left:
		drive_off(foe)
	for one in company():
		one.go_to(one.global_position)
		one.cheer()
	Sound.play("boss_down")
	world.camera_rig.shake(3.0, 0.2)
	var words: Array = Battles.data()["won"].duplicate()
	if entry["alone"]:
		_shout("won")
	else:
		for i in mini(soldiers.size(), 4):
			get_tree().create_timer(0.15 + 0.32 * i, false).timeout.connect(soldiers[i].say.bind(words[i], i == 0))
	get_tree().create_timer(CHEERS_S, false).timeout.connect(_to_the_fire)


## The standard to the camp's fire, on the shoulder of whoever is nearest it,
## and the others round.
func _to_the_fire() -> void:
	var fire: Vector2 = _camp["fire"]
	var six := _nearest(soldiers, _standard.global_position)
	var first := six[0]
	first.go_to(_standard.position - ON_SHOULDER, func() -> void:
		_bearer = first
		first.go_to(_mast(), _plant))
	for i in range(1, six.size()):
		six[i].go_to(_open_spot(fire + ROUND_THE_FIRE[(i - 1) % ROUND_THE_FIRE.size()] * (1.0 if i <= ROUND_THE_FIRE.size() else OUTSIDE)))
	if entry["alone"]:
		captain.go_to(_open_spot(fire + ROUND_THE_FIRE[-1]))


## `some` of them, whoever is nearest `spot` first.
static func _nearest(some: Array[Soldier], spot: Vector2) -> Array[Soldier]:
	var out := some.duplicate()
	out.sort_custom(func(a: Soldier, b: Soldier) -> bool: return a.global_position.distance_squared_to(spot) < b.global_position.distance_squared_to(spot))
	return out


## `spot`, or the middle of the open cell nearest it.
func _open_spot(spot: Vector2) -> Vector2:
	return spot if Packs.walks_straight(world.map, spot, spot) else MapView.center(_open_by(Packs.cell_of(spot)))


## The standard on its bearer's shoulder; and by the fire at last, whatever
## kept them.
func _carry() -> void:
	if _bearer != null:
		_standard.position = _bearer.position + ON_SHOULDER
	if _since > CARRIED_BY:
		_standard.position = _mast() + ON_SHOULDER
		_plant()


## Where the standard is planted: where the camp has the crown's own.
func _mast() -> Vector2:
	return _open_spot(MapView.center(Vector2i(int(entry["post"][0]["x"]), int(entry["post"][0]["y"]))))


## Planted there, once.
func _plant() -> void:
	if doing == OVER:
		return
	_bearer = null
	doing = OVER
	_standard.position = _standard.position.round()
	world.fx.dust(_standard.position)
	Sound.play("strike")
	GameState.pack_changed()
	var won := Gains.none()
	won["gold"] = int(numbers["gold"])
	for id: String in numbers.get("found", {}):
		Gains.add_item(won, id, int(numbers["found"][id]))
	world.fx.burst_gains(won, _standard.position)
	for one in soldiers:
		one.cheer()
	if entry["alone"]:
		get_tree().create_timer(SEEN_S, false).timeout.connect(func() -> void:
			_settling = true
			_told = true
			news(world, entry)
			world.messages.make_way())
		get_tree().create_timer(SEEN_S + UiStyle.reading_seconds(_report_of(entry)), false).timeout.connect(world.messages.log_here.bind(numbers["share"]))
		return
	get_tree().create_timer(SEEN_S, false).timeout.connect(func() -> void:
		_settling = true
		world.hud.cards.title_card(entry["land"], Battles.data()["free"])
		world.messages.make_way())
	get_tree().create_timer(SEEN_S + CARD_S, false).timeout.connect(func() -> void:
		var hero := world.player.global_position
		captain.go_to(_open_spot(hero + hero.direction_to(captain.global_position) * 22.0), _report))


## The camp as the crown keeps it from now on, before their eyes: what the
## company brought is put down in dust, and those who stay to keep it walk to
## their post from where they stood by the fire.
func _settle() -> void:
	# The place goes, and the company with it only when the hero leaves.
	remove_from_group("decor")
	var drawn := world.arrival.draw_again()
	add_to_group("decor")
	if not drawn:
		return
	_settling = false
	world.foes.fought = ""
	_standard.queue_free()
	for piece in Realm.laid(world.map.id, GameState.settlement):
		if piece["camp"] == entry["id"] and piece["art"] != STANDARD:
			world.fx.dust(MapView.center(piece["cell"]))
	Sound.play("rebuild")
	for keeper: Npc in get_tree().get_nodes_in_group("npcs"):
		for one in _nearest(soldiers, keeper.global_position):
			if keeper.data.get("camp", "") == entry["id"] and keeper.data["sprite"] == one.sheet:
				var post := keeper.cell
				keeper.place_at(Packs.cell_of(one.global_position))
				keeper.gather_at = post
				soldiers.erase(one)
				one.queue_free()
				break


func _process(_delta: float) -> void:
	if _settling:
		_settle()


## The captain's word on it.
func _report() -> void:
	if _told or world.player.dead:
		return
	if Screen.holds() > 0:
		get_tree().create_timer(0.5, false).timeout.connect(_report)
		return
	_told = true
	talk()


## Whether a small camp's company has done without a hero who isn't there to see.
func done_alone() -> bool:
	return doing == FIGHTING and entry["alone"] and Realm.fighting(GameState).is_empty() and not world.camera_rig.in_view(captain.global_position, 6.0 * MapView.TILE)


## The place left, or the hero down: what wasn't won is for another day, the
## camp's pack home again.
func _exit_tree() -> void:
	world.foes.fought = ""
	for foe in standing():
		foe.queue_free()


## Whether the captain has said it is over.
func told() -> bool:
	return _told


## How it stands, for the report: "orcs waits; 7 there", "orcs fights; wave 2; ...".
func says() -> String:
	if doing == WAITING:
		return "%s waits; %d there" % [entry["id"], company().size()]
	return "%s %s; wave %d; foes %d; up %d; ran %d; sat %d" % [entry["id"], "alone" if not joined else "fights" if doing == FIGHTING else "cheers" if doing == CHEERING else "won", wave, standing().size(), company().filter(func(one: Soldier) -> bool: return not one.done).size(), ran, company().reduce(func(all: int, one: Soldier) -> int: return all + one.falls, 0)]
