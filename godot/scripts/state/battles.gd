class_name Battles
extends RefCounted
## areas: combat field story
## The realm's camps, fought beside the crown's soldiers (battles.json): who
## waits for the hero before each great one and how, or is at blows already at a
## small one, who comes out of it and at what level, and what a soldier's blow is
## worth. Which camp the company is at is Realm's to say (waiting, fighting); the
## fight itself is features/realm_battle.

const GameStateScript := preload("res://scripts/state/game_state.gd")


static func data() -> Dictionary:
	return Text.doc("battles")


## The fight at a camp by its id in realm.json.
static func of(camp_id: String) -> Dictionary:
	return data()["camps"].get(camp_id, {})


## Where whoever leads the company stands.
static func captains_cell(camp_id: String) -> Vector2i:
	return Vector2i(int(of(camp_id)["stand"][0]), int(of(camp_id)["stand"][1]))


## How far over its own level one of `kind` comes to a hero of `hero_level`: a
## little under them, never under its kind.
static func lift(kind: String, hero_level: int) -> int:
	var level: Dictionary = data()["level"]
	return maxi(0, mini(hero_level - int(level["under"]), int(level["most"])) - int(Bestiary.monster(kind)["level"]))


## `fighter`, one of `camp_id`'s, as it stands in a battle: it lasts longer than
## its kind does alone against the hero, and strikes less hard.
static func harden(fighter: Dictionary, camp_id: String) -> void:
	var level: Dictionary = data()["level"].merged(of(camp_id).get("level", {}), true)
	fighter["maxHp"] = roundi(int(fighter["maxHp"]) * float(level["leader" if fighter["elite"] else "hardy"]))
	fighter["hp"] = fighter["maxHp"]
	fighter["attack"] = roundi(int(fighter["attack"]) * float(level["strikes"]))


## What a soldier's blow takes off `foe`: a share of the hero's own plain one,
## through its armour, and never its last: that one is the hero's, or it runs.
static func blow(state: GameStateScript, foe: Dictionary) -> int:
	var raw := Bestiary.variance(HeroRules.attack(state.hero, state.pack) * float(data()["blow"]["share"]), state.roll)
	return mini(Bestiary.through_armor(raw, int(foe["defense"])), maxi(0, int(foe["hp"]) - 1))


## Whether a soldier's blow sends one with this much left running: they drive
## foes off, and fell none.
static func breaks(foe: Dictionary) -> bool:
	return not foe["elite"] and int(foe["hp"]) <= int(foe["maxHp"]) / 6
