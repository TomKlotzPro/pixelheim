class_name ItemIcons
## areas: trade screen title
## Every item's icon, the ailment marks and the stats', all Shade's
## (PIX-138), as mapped in assets/puny/icons.json:
## - "free/<sheet>@c,r": a cell of his CC0 icon sheets in assets/puny/icons/;
## - "medieval@<tile>": a tile of the Medieval Age atlas (food, furniture);
## - "drawn@lantern": the Tin Lantern, drawn in code in his palette
##   (LampArt.ICON, PIX-535: no icon of his reads as the lantern in hand);
##   "drawn@letter", a sealed letter (HamletArt's sealed_letter, PIX-639:
##   his papers read as a sack); "drawn@nightcap", Rolf's;
## - anything else: a file of his paid icon packs, which scripts/
##   fetch-private-art.sh copies from the private pixelheim-assets repo into
##   assets/puny/shade/ (git-ignored), "@c,r" picking a cell of a sheet.
## Skills map a skill's name to "<theme>/<n>" in the Puny Skills pack; those
## nobody casts (upgrades, passives, the tracks beyond the tree) may name a
## paid pack's file as items do. A castable one keeps to a theme: its strips
## and its sound go by it.

const MAP := "res://assets/puny/icons.json"
const FREE := "res://assets/puny/icons/"
const PRIVATE := "res://assets/puny/shade/"

static var _doc := {}
static var _cache := {}


static func _data() -> Dictionary:
	if _doc.is_empty():
		_doc = JSON.parse_string(FileAccess.get_file_as_string(MAP))
	return _doc


## The source an item maps to ("" when unmapped).
static func source(item_id: String) -> String:
	return _data()["items"].get(item_id, "")


## Where a source's art lives: {"path", "cell" (Vector2i, or -1s for a whole
## file), "tile" (-1 unless a Medieval tile)}.
static func resolve(src: String) -> Dictionary:
	if src.begins_with("medieval@"):
		return {"path": PunyTown.SHEET, "cell": Vector2i(-1, -1), "tile": int(src.get_slice("@", 1))}
	if src.begins_with("drawn@"):
		return {"path": "", "cell": Vector2i(-1, -1), "tile": -1}  # no file: LampArt's
	var file := src.get_slice("@", 0)
	var cell := Vector2i(-1, -1)
	if "@" in src:
		var at := src.get_slice("@", 1).split(",")
		cell = Vector2i(int(at[0]), int(at[1]))
	var path := FREE + file.trim_prefix("free/") if file.begins_with("free/") else PRIVATE + file
	return {"path": path, "cell": cell, "tile": -1}


## An item's icon, 16x16, or null (none mapped).
static func texture(item_id: String) -> Texture2D:
	return _texture(source(item_id))


## The mark over the hero for an ailment (poison, burn, stun), or null.
static func ailment(kind: String) -> Texture2D:
	return _texture(_data()["ailments"].get(kind, ""))


## A screen's icon in the dock's menu (PIX-388: "inventory", "map"...), or
## null (none mapped).
static func screen(screen_id: String) -> Texture2D:
	return _texture(_data().get("screens", {}).get(screen_id, ""))


## One of the Hollow King's things (features/kings_count), or null.
static func hoard(thing: String) -> Texture2D:
	return _texture(_data()["hoard"].get(thing, ""))


## A stat's icon on hero creation (PIX-391: maxHp, mana, energy, strength,
## intelligence, dexterity, defense) and StatBlock's (PIX-626: attack,
## armor, which is total defence, and weight too), or null (none mapped).
static func stat(name: String) -> Texture2D:
	return _texture(_data()["stats"].get(name, ""))


## A skill's icon by its name, castable or not, or null (no icon).
static func skill(skill_name: String) -> Texture2D:
	var code: String = _data()["skills"].get(english_skill(skill_name), "")
	return _texture(skill_file(code)) if code != "" else null


## What a skill plays (PIX-396, SkillFx), by the name the player reads: its
## icon's theme's strips in skill_fx, its own entry over them - "fly" (a bolt
## from the hero to the foe), "hit" (what lands on the foe), "self" (what
## rises round the hero for a heal), each an effect's name or "", and
## "light", the colour the ground is lit where they land (a hex code, or "").
static func skill_look(skill_name: String) -> Dictionary:
	var english := english_skill(skill_name)
	var theme := skill_theme(skill_name)
	var look := {"fly": "", "hit": "", "self": "", "light": ""}
	look.merge(skill_fx().get("themes", {}).get(theme, {}), true)
	look.merge(skill_fx().get("skills", {}).get(english, {}), true)
	return look


## A skill's theme in the skills pack ("Fire", "Light", "Melee"...), by the
## name the player reads; "" without one. Its sound goes by it too (PIX-411).
static func skill_theme(skill_name: String) -> String:
	return String(_data()["skills"].get(english_skill(skill_name), "")).get_slice("/", 0)


## icons.json's skill_fx (PIX-396): the themes' and skills' strips, the
## weapons' own, the impact and which strips glow.
static func skill_fx() -> Dictionary:
	return _data().get("skill_fx", {})


## A skill's English name, which the map is keyed by, from the name the
## player reads (PIX-196: the dock shows them translated); "" if unknown.
static func english_skill(skill_name: String) -> String:
	return skill_name if _data()["skills"].has(skill_name) else String(_translated_skills().get(skill_name, ""))


static var _skill_names := {}
static var _skill_generation := -1


## The skills' English names by their translated ones.
static func _translated_skills() -> Dictionary:
	if _skill_generation != Text.generation:
		_skill_generation = Text.generation
		_skill_names = {}
		for english: String in _data()["skills"]:
			_skill_names[Text.t(english)] = english
	return _skill_names


## "Fire/9" -> its file in the Puny Skills pack, under retro-rpg/shade/; a
## file of another pack ("survival-rpg-icons/Tools/Axe-06.png") as it is.
static func skill_file(code: String) -> String:
	if ".png" in code:
		return code
	var theme := code.get_slice("/", 0)
	var prefix := "Buff" if theme == "Buffs&Debuffs" else theme
	return "puny-skills/Icons/Transparent Background/%s/%s-Icon-%03d.png" % [theme, prefix, int(code.get_slice("/", 1))]


static func _texture(src: String) -> Texture2D:
	if src == "":
		return null
	if _cache.has(src):
		return _cache[src]
	if src == "drawn@lantern":
		_cache[src] = LampArt.icon()
		return _cache[src]
	if src == "drawn@letter" or src == "drawn@nightcap":
		_cache[src] = HamletArt.texture("sealed_letter" if src == "drawn@letter" else "nightcap")
		return _cache[src]
	var where := resolve(src)
	var art: Texture2D = load(where["path"])
	var icon := art
	var cell: Vector2i = where["cell"]
	if where["tile"] >= 0:
		icon = PunyProps.texture(where["tile"])
	elif cell.x >= 0:
		var region := AtlasTexture.new()
		region.atlas = art
		region.region = Rect2(cell * 16, Vector2(16, 16))
		icon = region
	_cache[src] = icon
	return icon


## One of Shade's animated effects (icons.json "effects": the flame, the
## embers, the smoke; PIX-151) as frames of 16 px cut along its strip, or
## null for a name it doesn't map.
static func effect(name: String, fps := 10.0, loop := true) -> SpriteFrames:
	var key := "effect:%s" % name
	if _cache.has(key):
		return _cache[key]
	var src: String = _data().get("effects", {}).get(name, "")
	if src == "":
		return null
	var strip: Texture2D = load(PRIVATE + src)
	var frames := SpriteFrames.new()
	frames.set_animation_speed("default", fps)
	frames.set_animation_loop("default", loop)
	for i in strip.get_width() / 16:
		var cell := AtlasTexture.new()
		cell.atlas = strip
		cell.region = Rect2(i * 16, 0, 16, 16)
		frames.add_frame("default", cell)
	_cache[key] = frames
	return frames


## Every file the paid packs must provide, relative to retro-rpg/shade/ (what
## the fetch script copies).
static func private_files() -> Array[String]:
	var files: Array[String] = []
	for group: String in ["items", "ailments", "effects", "screens", "stats"]:
		for src: String in _data().get(group, {}).values():
			if not src.begins_with("free/") and not src.begins_with("medieval@") and not src.begins_with("drawn@"):
				var file := src.get_slice("@", 0)
				if file not in files:
					files.append(file)
	for code: String in _data()["skills"].values():
		var file := skill_file(code).get_slice("@", 0)
		if file not in files:
			files.append(file)
	return files
