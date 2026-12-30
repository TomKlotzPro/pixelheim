class_name Battles
extends RefCounted
## areas: combat field story
## The crown's four great camps, fought beside its soldiers (battles.json): who
## waits for the hero before each and how, who comes out of it and at what
## level, and what a soldier's blow is worth. Which camp the company stands
## before is Realm.waiting's to say; the fight itself is features/realm_battle.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const DATA := "res://assets/data/battles.json"

static var _doc := {}


static func data() -> Dictionary:
	if _doc.is_empty():
		_doc = Text.localize(SaveCodec.parse_json(FileAccess.get_file_as_string(DATA)))
	return _doc


## The fight at a great camp by its id in realm.json, {} for a small one's.
static func of(camp_id: String) -> Dictionary:
	return data()["camps"].get(camp_id, {})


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
