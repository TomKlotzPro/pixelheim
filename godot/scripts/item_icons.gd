class_name ItemIcons
## areas: trade screen title
## Every small picture of the menus and the HUD, drawn by our own hand
## (tools/hand/icons.py): the items, small and large, the skills, the stats,
## the screens, the ailments' marks, the Hollow King's things. And what plays
## over a fight (tools/hand/spells.py), with which skill plays what
## (assets/data/skill_look.json).

## The small ones and the large on a sheet each, and where each lies.
const OURS := "res://assets/ui/icons/"
const LARGE := 28
const SPELLS := "res://assets/world/spells"
const LOOKS := "res://assets/data/skill_look.json"

static var _lies := {}
static var _spells := {}
static var _looks := {}
static var _cache := {}


## Where every icon lies on its sheet: group -> name -> [column, row].
static func groups() -> Dictionary:
	if _lies.is_empty():
		_lies = JSON.parse_string(FileAccess.get_file_as_string(OURS + "icons.json"))
		_lies.erase("about")
	return _lies


## `name` of `group` (items, large, skills, stats, screens, ailments, hoard),
## or null when nobody drew it.
static func _drawn(group: String, name: String) -> Texture2D:
	var key := group + ":" + name
	if _cache.has(key):
		return _cache[key]
	var cell: Array = groups()[group].get(name, [])
	if cell.is_empty():
		return null
	var side := LARGE if group == "large" else 16
	_cache[key] = Ink.part(load(OURS + ("large.png" if group == "large" else "small.png")), Rect2(cell[0] * side, cell[1] * side, side, side))
	return _cache[key]


## An item's icon, 16x16.
static func texture(item_id: String) -> Texture2D:
	return _drawn("items", item_id)


## The same thing large, 28x28, for the stamp of the chosen one: its icon
## when it isn't drawn large.
static func large(item_id: String) -> Texture2D:
	var big := _drawn("large", item_id)
	return big if big != null else texture(item_id)


## The mark over the hero for an ailment (poison, burn, stun).
static func ailment(kind: String) -> Texture2D:
	return _drawn("ailments", kind)


## A screen's icon in the dock's menu ("inventory", "map"...).
static func screen(screen_id: String) -> Texture2D:
	return _drawn("screens", screen_id)


## One of the Hollow King's things (features/kings_count).
static func hoard(thing: String) -> Texture2D:
	return _drawn("hoard", thing)


## A stat's icon: maxHp, mana, energy, strength, intelligence, dexterity,
## defense, and the pack's attack, armor (total defence) and weight.
static func stat(name: String) -> Texture2D:
	return _drawn("stats", name)


## A skill's icon by the name the player reads, cast or not, or null.
static func skill(skill_name: String) -> Texture2D:
	return _drawn("skills", english_skill(skill_name))


static func _look() -> Dictionary:
	if _looks.is_empty():
		_looks = JSON.parse_string(FileAccess.get_file_as_string(LOOKS))
	return _looks


## What a skill plays (SkillFx), by the name the player reads: its theme's
## strips, its own over them, each a strip's name or "" - "fly" (a bolt from
## the hero to the foe), "fall" (what comes down on them from the sky, "many"
## of it, the others landing round them with their "land", and "over": so many
## more over all its ground), "wave" (what rolls out over the ground, and its
## end, "land"; several with commas; "lead" flies at its head), "arc" (what is
## laid from the hero to the foe and on to the next, for a chain: SkillArc),
## "ground" (laid under everyone, "turns" of it by quarter turns), "round" (what
## opens round the hero as they cast), "above" (what stands once over the first
## foe, for all of those round them), "hit" (what lands on the foe), "field"
## (what comes up on the ground of one that goes on striking there, or all over
## what a great storm reaches, once), "mark" (what it leaves on the ground for a
## while), "self" (what rises round the hero for a heal, a ward or a boon) - and
## for as long as what it leaves runs (SkillStay) "stays" (what goes on round
## them), "stands" (what is planted where it was cast) and "floor" (what its
## ground is paved with). "light" is the colour the ground is lit where they land
## (a hex code, or ""), "within" how much of it a field's ground takes, "shake"
## how hard it shakes, "hush" how long the music holds its breath, in seconds.
## Of a passive: "self" as it lifts the hero up again, "fly" and "hit" as what
## ails a foe leaps from it as it falls.
static func skill_look(skill_name: String) -> Dictionary:
	var look := {
		"fly": "", "fall": "", "many": 1, "over": 0, "land": "", "wave": "", "lead": "", "arc": "", "ground": "", "turns": 1, "round": "", "above": "", "hit": "", "field": "", "mark": "",
		"self": "", "stays": "", "stands": "", "floor": "", "light": "", "within": 0.13, "shake": 0.0, "hush": 0.0,
	}
	look.merge(_look()["themes"].get(skill_theme(skill_name), {}), true)
	look.merge(_look()["skills"].get(english_skill(skill_name), {}), true)
	return look


## Reads the sheets a skill plays from before it is cast: a first cast never waits
## for them (HudSlots, as a skill comes onto a key).
static func warm(skill_name: String) -> void:
	for part: Variant in skill_look(skill_name).values():
		if part is String:
			for strip: String in part.split(",", false):
				if not spell(strip).is_empty():
					_sheet(spell(strip)["on"])


## A skill's theme ("Fire", "Light", "Melee"...), by the name the player
## reads; "" for one nobody casts. Its sound goes by it too (PIX-411).
static func skill_theme(skill_name: String) -> String:
	return _look()["of"].get(english_skill(skill_name), "")


## The strip a weapon's plain shot flies ("" for one that looses nothing).
static func shot(weapon: String) -> String:
	return _look()["swings"].get(weapon, "")


## The strip a weapon's plain shot bursts into where it lands, in place of the
## impact ("" for one that has none of its own).
static func lands(weapon: String) -> String:
	return _look()["lands"].get(weapon, "")


## The strip a weapon's plain shot leaves where it falls when it meets nobody
## ("" for one that only goes out).
static func missed(weapon: String) -> String:
	return _look()["missed"].get(weapon, "")


## The strip a landed blow plays, and a `great` one (a crit, a finisher, one
## that fells).
static func impact(great := false) -> String:
	return _look()["great_impact" if great else "impact"]


## A skill's English name, which the tables are keyed by, from the name the
## player reads (PIX-196: the dock shows them translated); "" if unknown.
static func english_skill(skill_name: String) -> String:
	return skill_name if groups()["skills"].has(skill_name) else String(_translated_skills().get(skill_name, ""))


static var _skill_names := {}
static var _skill_generation := -1


## The skills' English names by their translated ones.
static func _translated_skills() -> Dictionary:
	if _skill_generation != Text.generation:
		_skill_generation = Text.generation
		_skill_names = {}
		for english: String in groups()["skills"]:
			_skill_names[Text.t(english)] = english
	return _skill_names


## What spells.json says of a fight's strip: its family's sheet, its place
## there, its pace, the point of its frame that stands on a fighter, whether it is light
## ({} for one nobody drew).
static func spell(name: String) -> Dictionary:
	if _spells.is_empty():
		_spells = JSON.parse_string(FileAccess.get_file_as_string(SPELLS + ".json"))
	return _spells.get(name, {})


## A family's sheet, kept once read.
static func _sheet(family: String) -> Texture2D:
	return _cache.get_or_add("sheet:" + family, load("%s/%s.png" % [SPELLS, family]))


## What plays over a fight, by name (a fireball, a blow, smoke), as frames
## at its own pace.
static func effect(name: String, loop := true) -> SpriteFrames:
	var key := "effect:%s:%s" % [name, loop]
	if _cache.has(key):
		return _cache[key]
	var said := spell(name)
	var frames := SpriteFrames.new()
	frames.set_animation_speed("default", float(said["fps"]))
	frames.set_animation_loop("default", loop)
	var at: Array = said["cell"]
	for i in int(said["frames"]):
		frames.add_frame("default", Ink.part(_sheet(said["on"]), Rect2(at[0] + i * at[2], at[1], at[2], at[3])))
	_cache[key] = frames
	return frames


## How far its frames are set off, so that the point of them meant for the
## fighter's body stands on what plays them.
static func effect_off(name: String) -> Vector2:
	var said := spell(name)
	return Vector2(said["cell"][2], said["cell"][3]) / 2.0 - Vector2(said["at"][0], said["at"][1])
