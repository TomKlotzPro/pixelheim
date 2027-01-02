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
## The cloths their scarf and their own cloak come in, hero.json's too: the
## country's (Realm), and the first is what is drawn when nobody chose.
const CLOTHS := ["red", "blue", "green", "plum"]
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
## The dyed pieces of the outfit last drawn: a crown put on dyes a head again,
## never the whole hero (a tenth of a second in a browser).
static var _kept := {}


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
	# Borrowed, till the morning (Brewing).
	if worn.has("beard"):
		out["beard"] = ["beard", Color.WHITE]
	var weapon := Catalog.item(worn.get("weapon", ""))
	if cloaked(worn):
		if not _capes().has(out["body"][0]):
			out["cloak"] = ["cloak", Color.WHITE]
		out["emblem"] = ["emblem_" + String(worn["emblem"]), Color.WHITE]
	if ResourceLoader.exists("%sweapon_%s.png" % [FOLDER, weapon.get("sprite", "")]):
		out["weapon"] = ["weapon_" + String(weapon["sprite"]), Figures.tint_of(weapon, Color.WHITE)]
	var shield := Catalog.item(worn.get("offhand", ""))
	if ResourceLoader.exists("%sshield_%s.png" % [FOLDER, shield.get("shape", "")]):
		out["shield"] = ["shield_" + String(shield["shape"]), Figures.tint_of(shield, Color.WHITE)]
	return out


## Whether their own cloak shows (its look: `cloth`, and once it is sewn `hem`,
## the cloth of its lining, and `emblem`): over anything but leaves, feathers
## and the crown's mantle.
static func cloaked(worn: Dictionary) -> bool:
	return worn.has("hem") and worn.get("body", "") not in FigureArt.table("hero/hero.json")["over_enough"]


## `worn`'s arm as one sees it from close by, its tones dark to light: five of the sleeve (their
## own cloak's cloth, or what they have on), five of the hand, bare or gloved.
static func arm(worn: Dictionary) -> PackedColorArray:
	var said := FigureArt.table("hero/hero.json")
	var out: Array = (said["swap"]["cloth"][worn.get("cloth", CLOTHS[0])] if cloaked(worn) else said["sleeves"][layers(worn)["body"][0]]) + said["swap"]["skin"].get(worn.get("skin", ""), said["swap"]["skin"]["skin"])
	var glove := Catalog.item(worn.get("hands", ""))
	if glove.has("tint"):
		var dyed: Array = Figures.swap_of(SKIN, Figures.tint_of(glove, Color.WHITE)).values()
		dyed.reverse()
		out = out.slice(0, 5) + dyed.map(func(tone: int) -> Color: return Color.hex((tone << 8) | 0xff))
	return PackedColorArray(out.map(func(tone: Variant) -> Color: return Color(tone)))


## The sheets with a cloak in them, and what of their own goes where in it.
static func _capes() -> Dictionary:
	return FigureArt.table("hero/hero.json")["capes"]


static func _drawn(kind: String, piece: String, otherwise: String) -> String:
	return kind + (piece if piece != "" and ResourceLoader.exists("%s%s%s.png" % [FOLDER, kind, piece]) else otherwise)


## `worn` as one string: two outfits are the same only where they draw the
## same.
static func key(worn: Dictionary) -> String:
	var gloves := Figures.tint_of(Catalog.item(worn.get("hands", "")), Color.TRANSPARENT)
	var boots := Figures.tint_of(Catalog.item(worn.get("feet", "")), Color.TRANSPARENT)
	return "%s %s %s %s %s %s %s" % [layers(worn), gloves.to_html(), boots.to_html(), worn.get("hair", ""), worn.get("skin", ""), worn.get("cloth", ""), worn.get("hem", "")]


static func texture(worn: Dictionary) -> Texture2D:
	var name := key(worn)
	if not _sheets.has(name):
		_sheets[name] = ImageTexture.create_from_image(_dress(worn))
	return _sheets[name]


## The cells of a night's sleep, seen from the front, in the order `abed` has
## them: the shirt's (column, row) and the head's column. Standing, their eyes
## shut, bent down, half up again, their arms out, and up in a stretch.
const NIGHT := [[Vector2i(0, 0), 0], [Vector2i(3, 0), 3], [Vector2i(42, 0), 42], [Vector2i(43, 0), 43], [Vector2i(10, 3), 0], [Vector2i(11, 3), 3]]
## Where in its sheet (column, row) each weapon stands on end.
const ON_END := {
	"sword": Vector2i(13, 2), "axe": Vector2i(13, 2), "hammer": Vector2i(35, 2), "dagger": Vector2i(12, 0),
	"bow": Vector2i(20, 1), "staff": Vector2i(21, 0), "wand": Vector2i(21, 0),
	"greatsword": Vector2i(0, 0), "spear": Vector2i(0, 0), "mace": Vector2i(35, 2), "rapier": Vector2i(12, 0), "scythe": Vector2i(21, 0), "crossbow": Vector2i(0, 1),
}


## Bare-headed in their night's shirt: NIGHT's cells side by side.
static func abed(worn: Dictionary) -> Texture2D:
	var own := _own_dyes(worn)
	var whole := Rect2i(0, 0, NIGHT.size() * CELL, CELL)
	var out := Image.create(whole.size.x, CELL, false, Image.FORMAT_RGBA8)
	var head: String = layers(worn.merged({"head": ""}, true))["head"][0]
	for layer: Array in [["body_night", own["skin"]], [head, own["hair"].merged(own["skin"])]]:
		var strip := Image.create(whole.size.x, CELL, false, Image.FORMAT_RGBA8)
		for i in NIGHT.size():
			var cell: Vector2i = NIGHT[i][0] if layer[0] != head else Vector2i(NIGHT[i][1], 0)
			strip.blit_rect(_image(layer[0]), Rect2i(cell * CELL, Vector2i.ONE * CELL), Vector2i(i * CELL, 0))
		out.blend_rect(Figures.dyed(strip, CELL, layer[1]), whole, Vector2i.ZERO)
	return ImageTexture.create_from_image(out)


## Their boots, side by side on the floor.
static func boots(worn: Dictionary) -> Texture2D:
	var pair := _image("body_plain").get_region(Rect2i(18, 35, 12, 5))
	for x in pair.get_width():
		pair.set_pixel(x, 0, pair.get_pixel(x, 4))
	var item := Catalog.item(worn.get("feet", ""))
	return ImageTexture.create_from_image(Figures.dyed(pair, 12, Figures.swap_of(BOOT, Figures.tint_of(item, Color.WHITE)) if item.has("tint") else {}))


## Their weapon by itself, on end; null for one nobody drew.
static func on_end(worn: Dictionary) -> Texture2D:
	var weapon: Array = layers(worn).get("weapon", [])
	if weapon.is_empty():
		return null
	var alone := _image(weapon[0]).get_region(Rect2i(ON_END[String(weapon[0]).trim_prefix("weapon_")] * CELL, Vector2i.ONE * CELL))
	return ImageTexture.create_from_image(_dyed(weapon[0], weapon[1], alone.get_region(alone.get_used_rect())))


## How far a hat rises over an armour stand's bare knob.
const HAT := 8


## An outfit (slot -> item id) as it hangs on an armour stand, with nobody in
## it: a cell from the front to lay over the stand's own picture, the weapon in
## its holder on one side, the shield leant on the other (tools/hand/stands.py).
static func on_stand(worn: Dictionary) -> Texture2D:
	var name := "stand_%s" % [worn]
	if not _sheets.has(name):
		var out := Image.create(CELL, CELL, false, Image.FORMAT_RGBA8)
		var weapon := Catalog.item(worn.get("weapon", ""))
		var shield := Catalog.item(worn.get("offhand", ""))
		var gear := _gear_dyes(worn)
		_hang(out, "weapon", weapon.get("sprite", ""), Figures.tint_of(weapon, Color.WHITE))
		_hang(out, "pair", "feet" if worn.has("feet") else "", Color.WHITE, gear)
		_hang(out, "body", worn.get("body", ""), Color.WHITE, _own_dyes(worn)["cloth"])
		_hang(out, "pair", "hands" if worn.has("hands") else "", Color.WHITE, gear)
		_hang(out, "head", worn.get("head", ""))
		_hang(out, "shield", shield.get("shape", ""), Figures.tint_of(shield, Color.WHITE))
		_sheets[name] = ImageTexture.create_from_image(out)
	return _sheets[name]


## `piece` of a `row` of the stands' sheets (stands.json), laid on `out` in its
## item's colour; nothing for one nobody drew.
static func _hang(out: Image, row: String, piece: String, tint := Color.WHITE, dyes := {}) -> void:
	var said := FigureArt.table("hero/stands.json")
	var column := (said[row] as Array).find(piece)
	if column < 0:
		return
	var at: Array = said["at"][row]
	var alone := _dyed("%s_%s" % [row, piece], tint, _image(at[0]).get_region(Rect2i(Vector2i(column, at[1]) * CELL, Vector2i.ONE * CELL)))
	out.blend_rect(alone if dyes.is_empty() else Figures.dyed(alone, CELL, dyes), Rect2i(Vector2i.ZERO, Vector2i.ONE * CELL), Vector2i.ZERO)


## What shines of them in the dark (their pieces' "_lit" sheets); null where
## nothing they wear does.
static func shining(worn: Dictionary) -> Texture2D:
	var glows := {}
	var wanted := layers(worn)
	for layer: String in wanted:
		var sheet := String(wanted[layer][0]) + "_lit"
		if ResourceLoader.exists(FOLDER + sheet + ".png"):
			glows[layer] = _dyed(sheet, wanted[layer][1])
	return null if glows.is_empty() else ImageTexture.create_from_image(_dress(worn, glows))


## Every piece laid over the ones under it, cell by cell; or only what shines of
## them (`glows`, by layer), hidden where another piece lies over it.
static func _dress(worn: Dictionary, glows := {}) -> Image:
	var pieces := {}
	var wanted := layers(worn)
	var own := _own_dyes(worn)
	var gear := _gear_dyes(worn).merged(own["skin"])
	var over := {"body": gear.merged(own["cloth"]).merged(_cape_dyes(wanted["body"][0], worn)), "hand": gear, "head": own["hair"].merged(own["skin"]), "cloak": own["cloth"].merged(_cape_dyes("cloak", worn))}
	var kept := {}
	for layer: String in wanted:
		var dyes: Dictionary = over.get(layer, {})
		var made := str(wanted[layer], dyes)
		if not _kept.has(made):
			var piece := _dyed(wanted[layer][0], wanted[layer][1])
			_kept[made] = piece if dyes.is_empty() else Figures.dyed(piece, CELL, dyes)
		kept[made] = _kept[made]
		pieces[layer] = kept[made]
	_kept = kept
	var size: Vector2i = pieces["body"].get_size()
	var out := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	var dark := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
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
				if not pieces.has(layer):
					continue
				if glows.is_empty():
					out.blend_rect(pieces[layer], cell, cell.position)
					continue
				out.blit_rect_mask(dark, pieces[layer], cell, cell.position)
				if glows.has(layer):
					out.blend_rect(glows[layer], cell, cell.position)
	return out


static func _image(name: String) -> Image:
	if not _layers.has(name):
		var image := (load(FOLDER + name + ".png") as Texture2D).get_image()
		image.convert(Image.FORMAT_RGBA8)
		_layers[name] = image
	return _layers[name]


## A layer in its item's colour: laid over its steel, a gem and a bow's limbs
## all of it; the gilt, a haft and the outline stay as drawn, as in the book.
static func _dyed(name: String, tint: Color, of: Image = null) -> Image:
	var image := of if of != null else _image(name)
	if tint == Color.WHITE:
		return image
	var swap := Figures.swap_of(GEM, tint)
	if name == "weapon_bow":
		swap.merge(Figures.swap_of(WOOD, tint))
	for tone: String in STEEL:
		swap[Color(tone).to_rgba32() >> 8] = (Color(tone) * tint).to_rgba32() >> 8
	return Figures.dyed(image, CELL, swap)


## What the hair, the skin and the red cloth they are drawn with turn to:
## {"hair": tones, "skin": tones, "cloth": tones}, each empty for the one that
## is drawn.
static func _own_dyes(worn: Dictionary) -> Dictionary:
	var out := {}
	for part: String in ["hair", "skin", "cloth"]:
		var ramps: Dictionary = FigureArt.table("hero/hero.json")["swap"][part]
		var drawn: Array = ramps.values()[0]
		var own: Array = ramps.get(worn.get(part, ""), drawn)
		out[part] = {}
		for i in drawn.size() if own != drawn else 0:
			out[part][Color(drawn[i]).to_rgba32() >> 8] = Color(own[i]).to_rgba32() >> 8
	return out


## What the cloak in `sheet` turns to: their own cloth, and the other one it is
## lined and hemmed with.
static func _cape_dyes(sheet: String, worn: Dictionary) -> Dictionary:
	var out := {}
	if not cloaked(worn):
		return out
	var cloths: Dictionary = FigureArt.table("hero/hero.json")["swap"]["cloth"]
	var tones: Array = cloths[worn.get("cloth", CLOTHS[0])] + cloths[CLOTHS[0]] + cloths[worn["hem"]]
	var said: Dictionary = _capes().get(sheet, {})
	for tone: String in said:
		out[Color(tone).to_rgba32() >> 8] = Color(tones[int(said[tone])]).to_rgba32() >> 8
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
