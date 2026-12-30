class_name HeroArt
## areas: combat town title
## The hero in all they wear, drawn by our own hand (tools/hand/hero.py): a
## sheet a layer on the rig's cells (assets/world/hero/), laid on each other in
## the order hero.json gives for the way they face, a weapon and a shield in
## their item's colour, gloves and boots dyed with theirs, their hair and their
## skin the ones they chose. Figures.dressed gives the spec, FigureArt cuts the
## sheet made here, once an outfit.

const FOLDER := FigureArt.FOLDER + "hero/"
const CELL := 48
## The rows of a head seen from the front, down to its chin.
const CHIN := 23
const FACINGS := {
	"down": "front", "right": "side", "left": "side", "up": "back",
	"down_right": "quarter", "down_left": "quarter", "up_right": "away", "up_left": "away",
}
## What a hero's own look is chosen from (HeroState's `look`), by the names of
## the drawings and of hero.json's tones; the first of each is what is drawn
## when nobody chose, and is never kept.
const CHOICES := {
	"cut": ["tousled", "braid", "curls", "bun"],
	"hair": ["chestnut", "hair", "jet", "straw", "silver"],
	"skin": ["skin", "tan", "umber", "cocoa"],
}
## The paintbox's tones (tools/hand/kit.py), light to dark, that take an item's
## colour.
const SKIN := ["ffe6c2", "f6c795", "dc9866", "b0654c", "7a3b45"]
const BOOT := ["bd8c60", "9c6a4c", "7c4c44", "5a3440", "38233c"]
const STEEL := ["ebe6d8", "cbc8c4", "a6a5b2", "7f7d98", "5a5678", "3b3656"]
const WOOD := ["e9bd80", "c98f5c", "a26a4a", "7b4a42", "55303e", "35203a"]
const GEM := ["d4f0f4", "8fc6e6", "558dcc", "3a57a0", "27306a"]
const FLAME := ["fffbd8", "ffe07a", "fbb440", "ea7a2e", "a8402e"]
## The tin lantern: its cell's side, its flame's frames, and its ring in it.
const LANTERN_CELL := 10
const LANTERN_FRAMES := 3
const LANTERN_RING := Vector2(5, 2)
## The pail of the nights the village burns: the ways it hangs and swings,
## side by side (tools/hand/pail.py).
const PAIL_WAYS := 10

static var _sheets := {}
static var _layers := {}


## What `worn` (slot -> item id, their "role" and their look: Figures.clad) is
## drawn with: layer -> [its sheet, its tint]. A piece nobody drew leaves the
## clothes their class set out in, or the bare head; a hat has a sheet for each
## cut of the hair it lets out.
static func layers(worn: Dictionary) -> Dictionary:
	var out := {
		"body": [_drawn("body_", worn.get("body", ""), "plain_" + worn["role"] if worn.has("role") else "plain"), Color.WHITE],
		"head": [_drawn(_drawn("head_", worn.get("head", ""), "bare"), "_" + worn.get("cut", ""), ""), Color.WHITE],
		"hand": ["hand", Color.WHITE],
	}
	var weapon := Catalog.item(worn.get("weapon", ""))
	if ResourceLoader.exists("%sweapon_%s.png" % [FOLDER, weapon.get("sprite", "")]):
		out["weapon"] = ["weapon_" + String(weapon["sprite"]), Figures.tint_of(weapon, Color.WHITE)]
	var shield := Catalog.item(worn.get("offhand", ""))
	if ResourceLoader.exists("%sshield_%s.png" % [FOLDER, shield.get("shape", "")]):
		out["shield"] = ["shield_" + String(shield["shape"]), Figures.tint_of(shield, Color.WHITE)]
	return out


static func _drawn(kind: String, piece: String, otherwise: String) -> String:
	return kind + (piece if piece != "" and ResourceLoader.exists("%s%s%s.png" % [FOLDER, kind, piece]) else otherwise)


## `worn` as one string: two outfits are the same only where they draw the
## same.
static func key(worn: Dictionary) -> String:
	var gloves := Figures.tint_of(Catalog.item(worn.get("hands", "")), Color.TRANSPARENT)
	var boots := Figures.tint_of(Catalog.item(worn.get("feet", "")), Color.TRANSPARENT)
	return "%s %s %s %s %s" % [layers(worn), gloves.to_html(), boots.to_html(), worn.get("hair", ""), worn.get("skin", "")]


static func texture(worn: Dictionary) -> Texture2D:
	var name := key(worn)
	if not _sheets.has(name):
		_sheets[name] = ImageTexture.create_from_image(_dress(worn))
	return _sheets[name]


## Their head on a pillow, bare and its eyes shut: the front's blink, down to
## the chin.
static func asleep(worn: Dictionary) -> Texture2D:
	var own := _own_dyes(worn)
	var head := Figures.dyed(_image(layers(worn.merged({"head": ""}, true))["head"][0]), CELL, own["hair"].merged(own["skin"]))
	return ImageTexture.create_from_image(head.get_region(Rect2i(FigureArt.drawn("idle", FigureArt.BREATHS.size() - 1) * CELL, 0, CELL, CHIN)))


static func _dress(worn: Dictionary) -> Image:
	var pieces := {}
	var wanted := layers(worn)
	for layer: String in wanted:
		pieces[layer] = _dyed(wanted[layer][0], wanted[layer][1])
	var own := _own_dyes(worn)
	var gear := _gear_dyes(worn).merged(own["skin"])
	for dyes: Array in [["body", gear], ["hand", gear], ["head", own["hair"].merged(own["skin"])]]:
		if not dyes[1].is_empty():
			pieces[dyes[0]] = Figures.dyed(pieces[dyes[0]], CELL, dyes[1])
	var size: Vector2i = pieces["body"].get_size()
	var out := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	var said := FigureArt.table("hero/hero.json")
	var weapon := String(wanted.get("weapon", ["weapon_"])[0]).trim_prefix("weapon_")
	var behind: Dictionary = said["weapon_first"].get(weapon, {})
	var both_hands: Array = said["both_hands"].get(weapon, [])
	for row in (said["facings"] as Array).size():
		var facing: String = said["facings"][row]
		for column in int(said["drawn"][facing]):
			var order: Array = said["order"][facing]
			if float(column) in behind.get(facing, []):
				order = ["weapon"] + order.filter(func(layer: String) -> bool: return layer != "weapon")
			if float(column) in both_hands:
				order = order.filter(func(layer: String) -> bool: return layer != "shield")
			var cell := Rect2i(column * CELL, row * CELL, CELL, CELL)
			for layer: String in order:
				if pieces.has(layer):
					out.blend_rect(pieces[layer], cell, cell.position)
	return out


static func _image(name: String) -> Image:
	if not _layers.has(name):
		var image := (load(FOLDER + name + ".png") as Texture2D).get_image()
		image.convert(Image.FORMAT_RGBA8)
		_layers[name] = image
	return _layers[name]


## A layer in its item's colour: laid over its steel, a gem and a bow's limbs
## all of it; the gilt, a haft and the outline stay as drawn, as in the book.
static func _dyed(name: String, tint: Color) -> Image:
	if tint == Color.WHITE:
		return _image(name)
	var swap := Figures.swap_of(GEM, tint)
	if name == "weapon_bow":
		swap.merge(Figures.swap_of(WOOD, tint))
	for tone: String in STEEL:
		swap[Color(tone).to_rgba32() >> 8] = (Color(tone) * tint).to_rgba32() >> 8
	return Figures.dyed(_image(name), CELL, swap)


## What the hair and the skin they are drawn with turn to: {"hair": tones,
## "skin": tones}, each empty for the one that is drawn.
static func _own_dyes(worn: Dictionary) -> Dictionary:
	var out := {}
	for part: String in ["hair", "skin"]:
		var ramps: Dictionary = FigureArt.table("hero/hero.json")["swap"][part]
		var drawn: Array = ramps[CHOICES[part][0]]
		var own: Array = ramps.get(worn.get(part, ""), drawn)
		out[part] = {}
		for i in drawn.size() if own != drawn else 0:
			out[part][Color(drawn[i]).to_rgba32() >> 8] = Color(own[i]).to_rgba32() >> 8
	return out


## What gloves and boots dye on the body: the bare hands and the leather.
static func _gear_dyes(worn: Dictionary) -> Dictionary:
	var out := {}
	for part: Array in [["hands", SKIN], ["feet", BOOT]]:
		var item := Catalog.item(worn.get(part[0], ""))
		if item.has("tint"):
			out.merge(Figures.swap_of(part[1], Figures.tint_of(item, Color.WHITE)))
	return out


## Where the ring of the Tin Lantern hangs in that frame of `anim` as the
## sprite shows it, from its middle; null while they lie on the ground.
static func ring(anim: String, frame: int) -> Variant:
	var said := FigureArt.table("hero/hero.json")
	var at: Variant = said["lantern"][_facing(anim)][FigureArt.drawn(anim.get_slice("_", 0), frame)]
	if at == null:
		return null
	var from := Vector2(at[0], at[1]) - Vector2.ONE * CELL / 2.0
	return Vector2(-from.x, from.y) if anim.ends_with("left") else from


## The facing `anim` is drawn in: "walk_down_right" is a "quarter".
static func _facing(anim: String) -> String:
	return FACINGS[anim.substr(anim.find("_") + 1)]


## Whether the lantern hangs behind them that way.
static func ring_behind(anim: String) -> bool:
	return _facing(anim) in FigureArt.table("hero/hero.json")["lantern_first"]


## Where that frame of `anim` has the pail, with water in it or without: {at
## (its upper left corner, from the sprite's middle, as the sheet has it),
## frame, behind}; empty while both hands fight.
static func pail(anim: String, frame: int, full: bool) -> Dictionary:
	var said: Variant = FigureArt.table("hero/hero.json")["pail"][_facing(anim)][FigureArt.drawn(anim.get_slice("_", 0), frame)]
	if said == null:
		return {}
	return {"at": Vector2(said[0], said[1]) - Vector2.ONE * CELL / 2.0, "frame": int(said[2 if full else 3]), "behind": bool(said[4])}


## The Tin Lantern at the belt, its flame's frames side by side: put out, and the
## glass alone, lit, laid over it at night.
static func lantern() -> Texture2D:
	return ImageTexture.create_from_image(Figures.dyed(_image("lantern"), LANTERN_CELL, Figures.swap_of(FLAME, Color(STEEL[4]))))


static func lantern_glass() -> Texture2D:
	return load(FOLDER + "lantern_lit.png")
