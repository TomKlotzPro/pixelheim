class_name HeroArt
## areas: combat town title
## The hero in all they wear, drawn by our own hand (tools/hand/hero.py): a
## sheet a layer on the rig's cells (assets/world/hero/), laid on each other in
## the order hero.json gives for the way they face, a weapon and a shield in
## their item's colour, gloves and boots dyed with theirs. PunyArt.dressed
## gives the spec, FigureArt cuts the sheet made here, once an outfit.

const FOLDER := FigureArt.FOLDER + "hero/"
const CELL := 48
const FACINGS := {"down": "front", "right": "side", "left": "side", "up": "back"}

static var _sheets := {}
static var _layers := {}


## What `worn` (slot -> item id) is drawn with: layer -> [its sheet, its
## tint]. A piece nobody drew leaves the plain clothes or the bare head.
static func layers(worn: Dictionary) -> Dictionary:
	var out := {"body": [_drawn("body_", worn.get("body", ""), "plain"), Color.WHITE], "head": [_drawn("head_", worn.get("head", ""), "bare"), Color.WHITE]}
	var weapon := Catalog.item(worn.get("weapon", ""))
	if ResourceLoader.exists("%sweapon_%s.png" % [FOLDER, weapon.get("sprite", "")]):
		out["weapon"] = ["weapon_" + String(weapon["sprite"]), PunyArt.tint_of(weapon, Color.WHITE)]
	var shield := Catalog.item(worn.get("offhand", ""))
	if ResourceLoader.exists("%sshield_%s.png" % [FOLDER, shield.get("shape", "")]):
		out["shield"] = ["shield_" + String(shield["shape"]), PunyArt.tint_of(shield, Color.WHITE)]
	return out


static func _drawn(kind: String, piece: String, otherwise: String) -> String:
	return kind + (piece if piece != "" and ResourceLoader.exists("%s%s%s.png" % [FOLDER, kind, piece]) else otherwise)


## `worn` as one string: two outfits are the same only where they draw the
## same.
static func key(worn: Dictionary) -> String:
	var gloves := PunyArt.tint_of(Catalog.item(worn.get("hands", "")), Color.TRANSPARENT)
	var boots := PunyArt.tint_of(Catalog.item(worn.get("feet", "")), Color.TRANSPARENT)
	return "%s %s %s" % [layers(worn), gloves.to_html(), boots.to_html()]


static func texture(worn: Dictionary) -> Texture2D:
	var name := key(worn)
	if not _sheets.has(name):
		_sheets[name] = ImageTexture.create_from_image(_dress(worn))
	return _sheets[name]


static func _dress(worn: Dictionary) -> Image:
	var pieces := {}
	var wanted := layers(worn)
	for layer: String in wanted:
		pieces[layer] = _tinted(_image(wanted[layer][0]), wanted[layer][1])
	var size: Vector2i = pieces["body"].get_size()
	var out := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	for row in 3:
		for column in size.x / CELL:
			var cell := Rect2i(column * CELL, row * CELL, CELL, CELL)
			for layer: String in ["body", "head"]:
				if pieces.has(layer):
					out.blend_rect(pieces[layer], cell, cell.position)
	return out


static func _image(name: String) -> Image:
	if not _layers.has(name):
		var image := (load(FOLDER + name + ".png") as Texture2D).get_image()
		image.convert(Image.FORMAT_RGBA8)
		_layers[name] = image
	return _layers[name]


## `image` in an item's colour, multiplied: its light side takes it, its
## outline stays dark.
static func _tinted(image: Image, tint: Color) -> Image:
	if tint == Color.WHITE:
		return image
	var out := image.duplicate() as Image
	for y in out.get_height():
		for x in out.get_width():
			var here := out.get_pixel(x, y)
			if here.a > 0.0:
				out.set_pixel(x, y, Color(here.r * tint.r, here.g * tint.g, here.b * tint.b))
	return out


## Where the main hand is in that frame of `anim` as the sprite shows it, from
## its middle: what they carry hangs from it (the rig's table).
static func hand(anim: String, frame: int) -> Vector2:
	var rig := FigureArt.table(FigureArt.RIG)
	var way := anim.get_slice("_", 1)
	var fist: Array = rig["builds"]["medium"]["hand"][FACINGS[way]][int(rig[anim.get_slice("_", 0)]["at"]) + frame]
	# A fist is two pixels by two, told by its upper left one.
	var at := Vector2(float(fist[0]) + 1.0, float(fist[1]) + 1.0) - Vector2.ONE * CELL / 2.0
	return Vector2(-at.x, at.y) if way == "left" else at
