class_name HeroState
extends Resource
## areas: save
## The hero record, field for field the web `Hero` (src/game/types.ts). The
## real-time combat keeps its own action-scale HP until combat v2 maps these
## stats onto it (PIX-126), so hp/mp/stats travel through Godot untouched.

const JOBS := ["smithing", "alchemy", "foraging"]

var hero_name := ""
var role_id := "warrior"
## The hair and the skin chosen as they were made, by the names of their
## drawings: "cut", "hair", "skin" (HeroArt.CHOICES). The first of each is
## never written down.
var look := {}
var level := 1
var xp := 0
var xp_to_next := 46
var hp := 0
var mp := 0
## maxHp, maxMp, strength, intelligence, dexterity, defense, endurance
var stats := {}
var stat_points := 0
var skill_points := 0
var skill_nodes: Array[String] = []
## The skill on each of the six keys (PIX-190), by key; empty until the hero
## sets it or learns a seventh (Skills.dock_keys).
var skill_dock: Array[String] = []
## Ranks bought beyond a finished tree (PIX-217): track id -> rank.
var beyond := {}
## What the shrine's keeper has made this hero forget (PIX-331: Skills'
## FORGOT_SKILLS, FORGOT_TRAINING): the first time of each is free.
var forgot: Array[String] = []
## job id -> {level, xp, best, finds} (Trades), what was drunk with alchemy's (Brewing)
var jobs := {}
## Additive web fields: null means absent, and absent stays absent on save.
var spec: Variant = null
var path: Variant = null
var mastery: Variant = null
## What a skill lends them for a while (PlayerSkills.bestow): {key, passive,
## until}, `until` on GameClock.played. A fight's, never saved.
var boons: Array[Dictionary] = []


## XP from one level to the next (PIX-141): it climbs, so kills that pay
## more deeper down don't shrink each level to a fight or two.
static func xp_to_next_for(at_level: int) -> int:
	return 30 + 12 * at_level + 4 * at_level * at_level


static func fresh_jobs() -> Dictionary:
	var out := {}
	for job: String in JOBS:
		out[job] = {"level": 1, "xp": 0}
	for trade: Dictionary in Trades.all():
		if trade.get("open", false):
			out[trade["id"]] = {"level": 1, "xp": 0}
	# What tells them from a hero of before the cauldron was worked by hand (Brewing.settle).
	out["alchemy"]["finds"] = []
	return out


## A level-1 hero of the role (createHero in character.ts).
static func create(name: String, role: String, own_look := {}) -> HeroState:
	var base: Dictionary = Catalog.role(role)["baseStats"]
	var hero := HeroState.new()
	hero.hero_name = name
	hero.role_id = role
	hero.look = own_look.duplicate()
	hero.xp_to_next = xp_to_next_for(1)
	hero.hp = base["maxHp"]
	hero.mp = base["maxMp"]
	hero.stats = base.duplicate()
	hero.skill_nodes.assign([Catalog.skill_roots(role)[0]])
	hero.jobs = fresh_jobs()
	return hero


static func from_dict(data: Dictionary) -> HeroState:
	var hero := HeroState.new()
	hero.hero_name = data["name"]
	hero.role_id = data["roleId"]
	hero.look = data.get("look", {}).duplicate()
	hero.level = data["level"]
	hero.xp = data["xp"]
	hero.xp_to_next = data["xpToNext"]
	hero.hp = data["hp"]
	hero.mp = data["mp"]
	hero.stats = data["stats"].duplicate()
	hero.stat_points = data["statPoints"]
	hero.skill_points = data["skillPoints"]
	hero.skill_nodes.assign(data["skillNodes"])
	hero.skill_dock.assign(data.get("skillDock", []))
	hero.beyond = data.get("beyond", {}).duplicate()
	hero.forgot.assign(data.get("forgot", []))
	hero.jobs = data["jobs"].duplicate(true)
	hero.spec = data.get("spec")
	hero.path = data.get("path")
	hero.mastery = data.get("mastery")
	return hero


func to_dict() -> Dictionary:
	var out := {
		"name": hero_name,
		"roleId": role_id,
		"level": level,
		"xp": xp,
		"xpToNext": xp_to_next,
		"hp": hp,
		"mp": mp,
		"stats": stats.duplicate(),
		"statPoints": stat_points,
		"skillPoints": skill_points,
		"skillNodes": skill_nodes.duplicate(),
		"jobs": jobs.duplicate(true),
	}
	if not look.is_empty():
		out["look"] = look.duplicate()
	if spec != null:
		out["spec"] = spec
	if path != null:
		out["path"] = path.duplicate()
	if mastery != null:
		out["mastery"] = mastery.duplicate()
	if not skill_dock.is_empty():
		out["skillDock"] = skill_dock.duplicate()
	if not beyond.is_empty():
		out["beyond"] = beyond.duplicate()
	if not forgot.is_empty():
		out["forgot"] = forgot.duplicate()
	return out

