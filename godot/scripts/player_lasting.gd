class_name PlayerLasting
extends RefCounted
## areas: combat
## What a skill leaves running once it is cast (Player.lasting): the ward that
## takes blows in the hero's place, what it lends them for a while
## (HeroState.boons), the mending that comes back second by second, the
## ground, or the air round them, that goes on striking, and whoever it called
## to fight beside them (Summoned). All on the game's clock, none of it saved,
## gone when they fall.

## A field strikes, and a mending comes, this often.
const EVERY := 1.0
## Felled and up again (the passive "risesOnce"): how long before it may
## happen again, and how long nothing touches the hero as they get up.
const RISES_EVERY := 300.0
const RISES_SAFE := 1.6
const HEALS := Color(0.5, 1, 0.6)
const WARDED := Color(0.62, 0.86, 1.0)

var hero: Player
## What is left of the ward, how much it was, until when it holds, and the key
## of the skill it is of.
var ward := 0
var ward_whole := 0
var ward_until := 0.0
var _ward_key := ""
## [{key, left (of its `times`), next, amount}]
var _mends: Array[Dictionary] = []
## [{skill, left, next, at, map}]: `at` where it was laid, for one that stays.
var fields: Array[Dictionary] = []
## Who came when called, till they go of themselves.
var called: Array[Summoned] = []
## What is seen of each while it runs, by its skill's key.
var _seen := {}
var _trickle := 0.0
var _rises_at := 0.0
## For the harness's report: blows a ward took, fields' strikes, times up again,
## and what those called took off foes, and the hero while they were there.
var soaked := 0
var strikes := 0
var rose := 0
var helped := 0
var beside := 0


func _init(of: Player) -> void:
	hero = of


## All that `skill` leaves running, as it goes off on `targets` (none for one
## that strikes nobody).
func begin(skill: Dictionary, targets: Array) -> void:
	var state := GameState.hero
	var key := String(skill.get("key", ""))
	var centre: Vector2 = targets[0].global_position if not targets.is_empty() and Reach.skill(skill).has("around") else hero.global_position
	if skill.has("ward"):
		ward_whole = Skills.ward_power(state, GameState.pack, skill)
		ward = ward_whole
		ward_until = GameClock.played() + float(skill["ward"]["seconds"])
		_ward_key = key
	if skill.has("boon"):
		_lend(key, skill["boon"])
	if skill.has("over"):
		var times := roundi(float(skill["over"]) / EVERY)
		_mends = _mends.filter(func(one: Dictionary) -> bool: return one["key"] != key)
		_mends.append({"key": key, "left": times, "times": times, "next": 0.0, "amount": maxi(1, roundi(float(Skills.heal_power(state, GameState.pack, skill)) / times))})
	if skill.has("field"):
		fields = fields.filter(func(one: Dictionary) -> bool: return one["skill"].get("key", "") != key)
		# Its first strike was the cast's.
		fields.append({"skill": skill, "left": roundi(float(skill["field"]["seconds"]) / EVERY) - 1, "next": EVERY, "at": centre, "map": hero.world.map.id})
	if skill.has("summon"):
		send_home(key)
		for _nth in int(skill["summon"]["count"]):
			called.append(Summoned.come(skill, hero))
	if share_left(key) > 0.0:
		if is_instance_valid(_seen.get(key)):
			(_seen[key] as Node).queue_free()
		_seen[key] = SkillStay.begin(skill, hero, centre, Reach.px(_ground(skill)) if skill.has("field") else 0.0)


## Those the skill on `key` called go, or everyone.
func send_home(key := "") -> void:
	for one: Summoned in called.duplicate():
		if key in ["", one.key]:
			one.leave()


## The ground a field strikes, as Reach reads it.
static func _ground(skill: Dictionary) -> Dictionary:
	var reach := Reach.skill(skill)
	return {"cells": reach.get("around", reach["cells"])}


func _lend(key: String, boon: Dictionary) -> void:
	var state := GameState.hero
	state.boons = state.boons.filter(func(one: Dictionary) -> bool: return one["key"] != key)
	state.boons.append({"key": key, "passive": boon["passive"], "until": GameClock.played() + float(boon["seconds"]), "seconds": float(boon["seconds"])})


## The share (1 to 0) still to run of what the skill on `key` left, for its
## slot on the dock; 0 for nothing.
func share_left(key: String) -> float:
	var now := GameClock.played()
	var most := 0.0
	if ward > 0 and _ward_key == key:
		most = float(ward) / ward_whole
	for boon in GameState.hero.boons:
		if boon["key"] == key:
			most = maxf(most, (float(boon["until"]) - now) / float(boon["seconds"]))
	for field in fields:
		if field["skill"].get("key", "") == key:
			most = maxf(most, float(int(field["left"]) + 1) * EVERY / float(field["skill"]["field"]["seconds"]))
	for mend in _mends:
		if mend["key"] == key:
			most = maxf(most, float(mend["left"]) / float(mend["times"]))
	for one in called:
		if one.key == key:
			most = maxf(most, one.left())
	return clampf(most, 0.0, 1.0)


func tick(delta: float) -> void:
	var now := GameClock.played()
	if ward > 0 and now >= ward_until:
		ward = 0
	if not GameState.hero.boons.is_empty():
		GameState.hero.boons = GameState.hero.boons.filter(func(boon: Dictionary) -> bool: return now < float(boon["until"]))
	for mend in _mends:
		mend["next"] -= delta
		if mend["next"] <= 0.0:
			mend["next"] += EVERY
			mend["left"] -= 1
			_restore(int(mend["amount"]))
	_mends = _mends.filter(func(mend: Dictionary) -> bool: return int(mend["left"]) > 0)
	_regain(delta)
	for field in fields.duplicate():
		field["next"] -= delta
		if field["next"] <= 0.0:
			field["next"] += EVERY
			field["left"] -= 1
			_strike(field)
	fields = fields.filter(func(field: Dictionary) -> bool:
		return int(field["left"]) > 0 and (field["skill"]["field"].get("follows", false) or field["map"] == hero.world.map.id))


func _restore(amount: int) -> void:
	var restored := GameState.upkeep.heal_hero(amount)
	if restored > 0:
		hero.world.fx.float_number(restored, hero.global_position + Player.OVER, HEALS, false, hero)


## The passive that mends a little every second, in a fight or out of one: no
## number over the head for it.
func _regain(delta: float) -> void:
	var share := float(HeroRules.passives(GameState.hero, GameState.pack)["regen"])
	if share <= 0.0 or GameState.hero.hp >= int(GameState.hero.stats["maxHp"]):
		_trickle = 0.0
		return
	_trickle += delta * share * int(GameState.hero.stats["maxHp"])
	if _trickle >= 1.0:
		GameState.upkeep.heal_hero(floori(_trickle))
		_trickle -= floorf(_trickle)


## A field's strike: on every foe standing in it, or on so many of them
## ("strikes"), the nearest the hero.
func _strike(field: Dictionary) -> void:
	if field["map"] != hero.world.map.id and not field["skill"]["field"].get("follows", false):
		return
	var skill: Dictionary = field["skill"]
	var centre: Vector2 = hero.global_position if skill["field"].get("follows", false) else field["at"]
	var ground := _ground(skill)
	var foes := hero.swing.living_foes()
	var spots := PlayerSwing.spots_of(foes)
	var radii := PlayerSwing.radii_of(foes)
	var caught: Array = []
	for i in foes.size():
		if Reach.lands(centre, Vector2.ZERO, spots[i], radii[i], ground):
			caught.append(foes[i])
	if skill["field"].has("strikes"):
		var from := hero.global_position
		caught.sort_custom(func(a: Node2D, b: Node2D) -> bool: return from.distance_squared_to(a.global_position) < from.distance_squared_to(b.global_position))
		caught.resize(mini(caught.size(), int(skill["field"]["strikes"])))
	hero.world.fx.skills.again(skill, centre, Reach.px(ground), caught)
	for foe: Enemy in caught:
		strikes += 1
		hero.skills.sear(skill, foe)


## What is left of a blow of `damage` once the ward has taken its share.
func soak(damage: int) -> int:
	var took := mini(ward, damage)
	if took <= 0:
		return damage
	ward -= took
	soaked += 1
	Sound.play("ward")
	hero.world.fx.float_number(took, hero.global_position + Player.OVER, WARDED, false, hero)
	return damage - took


## Felled, and up again: once every RISES_EVERY for a hero whose skills say so.
## True when they are.
func rises() -> bool:
	var share := float(HeroRules.passives(GameState.hero, GameState.pack)["risesOnce"])
	if share <= 0.0 or GameClock.played() < _rises_at:
		return false
	_rises_at = GameClock.played() + RISES_EVERY
	rose += 1
	hero.ailments.clear()
	hero.drawing.show_ailment()
	GameState.upkeep.heal_hero(roundi(int(GameState.hero.stats["maxHp"]) * share))
	hero.health.hp = GameState.hero.hp
	hero.health.spared(RISES_SAFE)
	hero.world.fx.skill_flash(hero.global_position, UiStyle.GOLD, true)
	hero.world.fx.skills.rise(HeroRules.granted_by(GameState.hero, "risesOnce"), hero)
	hero.world.fx.float_text(Text.t("Not yet!"), hero.global_position + Player.OVER, UiStyle.GOLD, true, hero)
	hero.world.camera_rig.shake(3.0, 0.25)
	Sound.play("ward", false, 0.8)
	return true


## All of it gone: the hero has fallen.
func clear() -> void:
	ward = 0
	_mends.clear()
	fields.clear()
	send_home()
	GameState.hero.boons.clear()
