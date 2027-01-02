class_name Figures
## areas: combat town title
## Which sheet of our own hand draws whom (assets/world/, FigureArt), and what
## the game asks of a figure whoever it is: its frames, its walk, where its
## feet stand. Everyone is drawn at 1x on the 16px grid.

const DIRS := ["down", "right", "up", "left"]
## How each role strikes with no weapon in hand: blades swing, casters cast,
## rangers draw.
const ROLE_ATTACKS := {
	"warrior": "sword", "paladin": "sword", "rogue": "sword", "cleric": "staff",
	"mage": "staff", "necromancer": "staff", "ranger": "bow",
}
## The attack a worn weapon swings (PIX-172), by its catalog sprite: blades,
## daggers and heads swing (a throw draws no weapon, so a dagger
## slashes), bows draw, staves and wands cast, and so does a scythe, a caster's
## own. Bare hands keep the role's own.
const WEAPON_ATTACKS := {
	"sword": "sword", "axe": "sword", "hammer": "sword", "dagger": "sword",
	"bow": "bow", "staff": "staff", "wand": "staff",
	"greatsword": "sword", "spear": "sword", "mace": "sword", "rapier": "sword", "scythe": "staff", "crossbow": "bow",
}
## A head is measured on the figure's top rows, whatever it holds out at its
## side (Ink).
const HEAD_ROWS := 7
## Everyone who talks has a sheet of their own by our hand, by their sprite id
## (assets/world/folk/); the two who aren't people are the farmyard's.
const PETS := {
	"cat": {"sheet": "beasts/cat", "family": "ours"},
	"dog": {"sheet": "beasts/dog", "family": "ours"},
}
## Who stands in for a sprite nobody drew.
const ANYONE := "wat"


## The bestiary by monster id, drawn by our own hand (FigureArt): one sheet a
## kind, at the world's 1x. A named one has a sheet of its own (`fighter`),
## and there is one dragon.
const MONSTERS := {
	"slime": {"sheet": "beasts/slime", "family": "ours"},
	"wolf": {"sheet": "beasts/wolf", "family": "ours"},
	"frost_wolf": {"sheet": "beasts/frost_wolf", "family": "ours"},
	"crab": {"sheet": "beasts/crab", "family": "ours"},
	"ghost": {"sheet": "beasts/ghost", "family": "ours"},
	"shade": {"sheet": "beasts/shade", "family": "ours"},
	"mimic": {"sheet": "beasts/mimic", "family": "ours"},
	"king_slime": {"sheet": "beasts/king_slime", "family": "ours"},
	"golem": {"sheet": "great/golem", "family": "ours"},
	"yeti": {"sheet": "great/yeti", "family": "ours"},
	"frost_mammoth": {"sheet": "great/frost_mammoth", "family": "ours"},
	"wendigo": {"sheet": "great/wendigo", "family": "ours"},
	"wyvern": {"sheet": "great/wyvern", "family": "ours"},
	"frost_drake": {"sheet": "great/frost_drake", "family": "ours"},
	"dragon": {"sheet": "bosses/fafnyr", "family": "ours"},
	"goblin": {"sheet": "foes/goblin", "family": "ours"},
	"skeleton": {"sheet": "foes/skeleton", "family": "ours"},
	"orc": {"sheet": "foes/orc", "family": "ours"},
	"goblin_digger": {"sheet": "foes/goblin_digger", "family": "ours"},
	"goblin_spear": {"sheet": "foes/goblin_spear", "family": "ours"},
	"pirate": {"sheet": "foes/pirate", "family": "ours"},
	"pirate_gunner": {"sheet": "foes/pirate_gunner", "family": "ours"},
	"pirate_captain": {"sheet": "foes/pirate_captain", "family": "ours"},
	"boneknight": {"sheet": "foes/boneknight", "family": "ours"},
	"turncoat": {"sheet": "foes/turncoat", "family": "ours"},
	"turncoat_bowman": {"sheet": "foes/turncoat_bowman", "family": "ours"},
	"cutthroat": {"sheet": "foes/cutthroat", "family": "ours"},
	"hollow_guard": {"sheet": "foes/hollow_guard", "family": "ours"},
	"imp": {"sheet": "foes/imp", "family": "ours"},
	"iron_demon": {"sheet": "foes/iron_demon", "family": "ours"},
	"troll": {"sheet": "foes/troll", "family": "ours"},
}

static var _frames_cache := {}


## The hero as dressed: their class's plain clothes under whatever is worn
## (`worn`: slot -> item id, HeroArt), the hair and skin they chose (`look`,
## HeroState), and the blow of the weapon in hand (PIX-172), else their role's
## own.
static func dressed(role_id: String, worn: Dictionary, look := {}) -> Dictionary:
	var weapon := Catalog.item(worn.get("weapon", ""))
	var all := clad(role_id, worn, look)
	return {
		"sheet": "hero/" + HeroArt.key(all), "family": FigureArt.FAMILY, "worn": all,
		"attack": WEAPON_ATTACKS.get(weapon.get("sprite", ""), ROLE_ATTACKS.get(role_id, "sword")), "kind": weapon.get("sprite", ""),
	}


## `worn` and whose it is, for the map's figure (HeroArt) and the book's
## (HeroDoll): what shows where nothing is worn is their class's, and their
## own hair and skin.
static func clad(role_id: String, worn: Dictionary, look := {}) -> Dictionary:
	return worn.merged({"role": role_id}).merged(look)


## The hero in plain clothes: everyone starts a courier and a survivor, not a
## soldier (PIX-242), in what someone of their class would leave home in.
static func plain(role_id: String) -> Dictionary:
	return dressed(role_id, {})


## An item's colour from the catalogue ("tint"), or `fallback` without one.
static func tint_of(item: Dictionary, fallback: Color) -> Color:
	if not item.has("tint"):
		return fallback
	var shade: Array = item["tint"]
	return Color(float(shade[0]), float(shade[1]), float(shade[2]))


## A colour's ramp, light to dark.
static func _ramp(tint: Color, steps: int) -> Array[Color]:
	var out: Array[Color] = []
	for i in steps:
		var amount := 0.22 - 0.5 * float(i) / maxf(1.0, steps - 1)
		out.append(tint.lightened(amount) if amount > 0.0 else tint.darkened(-amount))
	return out


static func villager(sprite: String) -> Dictionary:
	if PETS.has(sprite):
		return PETS[sprite]
	# One who gave up (Mercy) keeps the clothes they were met in.
	if MONSTERS.has(sprite):
		return MONSTERS[sprite]
	return {"sheet": "folk/" + (sprite if drawn(sprite) else ANYONE), "family": FigureArt.FAMILY}


## Whether `sprite` is a look of its own.
static func drawn(sprite: String) -> bool:
	return PETS.has(sprite) or MONSTERS.has(sprite) or FigureArt.table("folk/folk.json").has(sprite)


## A head on a pillow in the sheet of them all (tools/hand/folk.py's abed.png), so
## many looks a line, each with its eyes open, then shut.
const PILLOW := Vector2i(24, 18)
const ABED := 8
static var _pillowed := {}


## `sprite`'s head on a pillow, as SleepScene.Lying takes one: its eyes open, then
## shut, each in a cell of the hero's size, its chin where the hero's is.
static func pillowed(sprite: String) -> Texture2D:
	if not _pillowed.has(sprite):
		var at := FigureArt.table("folk/folk.json").keys().find(sprite)
		var heads := Ink.sheet(preload("res://assets/world/folk/abed.png"))
		var strip := Image.create(2 * HeroArt.CELL, HeroArt.CELL, false, Image.FORMAT_RGBA8)
		for eyes in 2:
			strip.blit_rect(heads, Rect2i(Vector2i(at % ABED * 2 + eyes, at / ABED) * PILLOW, PILLOW), Vector2i(eyes * HeroArt.CELL + (HeroArt.CELL - PILLOW.x) / 2, HeroArt.CHIN - PILLOW.y))
		_pillowed[sprite] = ImageTexture.create_from_image(strip)
	return _pillowed[sprite]


## What a spec looks like, as one string: two looks are the same only where
## they draw the same.
static func look_of(spec: Dictionary) -> String:
	return spec["sheet"]


## `tones` (hex, light to dark) and the ramp of `tint` drawn in their place,
## as 0xRRGGBB, for `dyed`.
static func swap_of(tones: Array, tint: Color) -> Dictionary:
	var out := {}
	var ramp := _ramp(tint, tones.size())
	for i in tones.size():
		out[Color(tones[i]).to_rgba32() >> 8] = ramp[i].to_rgba32() >> 8
	return out


## `image`, a sheet of `size` px frames, with the tones of `swap` for others.
## Only each figure's bytes are looked at: once a session, 3-10 ms a sheet.
static func dyed(image: Image, size: int, swap: Dictionary) -> Image:
	var out := image.duplicate() as Image
	out.convert(Image.FORMAT_RGBA8)
	var width := out.get_width()
	var data := out.get_data()
	for top in range(0, out.get_height(), size):
		for left in range(0, width, size):
			var used := out.get_region(Rect2i(left, top, size, size)).get_used_rect()
			for y in range(top + used.position.y, top + used.end.y):
				for at in range((y * width + left + used.position.x) * 4, (y * width + left + used.end.x) * 4, 4):
					if data[at + 3] == 0:
						continue
					var into: int = swap.get((data[at] << 16) | (data[at + 1] << 8) | data[at + 2], -1)
					if into >= 0:
						data[at] = into >> 16
						data[at + 1] = (into >> 8) & 0xff
						data[at + 2] = into & 0xff
	return Image.create_from_data(width, out.get_height(), false, Image.FORMAT_RGBA8, data)


static func monster(id: String) -> Dictionary:
	return MONSTERS.get(id, MONSTERS["slime"])


## A fighter as drawn: a named one as itself (assets/world/bosses/), once
## somebody has drawn it, anyone else as its kind: an elite in its leader's
## look, the others in its coats by turns (`coat`).
static func fighter(who: Dictionary) -> Dictionary:
	var named := String(who.get("named", ""))
	if FigureArt.table("bosses/bosses.json").has(named):
		return {"sheet": "bosses/" + named, "family": FigureArt.FAMILY}
	var looks := coats(who["id"])
	return looks[-1 if who.get("elite", false) else mini(int(who.get("coat", 0)) % 2, looks.size() - 1)]


## A kind's looks: its first, then what a kind that goes in packs also has
## drawn, a second coat and its leader's.
static func coats(id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = [monster(id)]
	var sheet := String(out[0]["sheet"])
	var folder := sheet.get_slice("/", 0)
	for other: String in ["_second", "_leader"]:
		if FigureArt.table("%s/%s.json" % [folder, folder]).has(sheet.get_slice("/", 1) + other):
			out.append(out[0].merged({"sheet": sheet + other}, true))
	return out


## `spec` half its size (PIX-489: the two a slain slime bursts into): a sheet
## of its own, drawn small.
static func small(spec: Dictionary) -> Dictionary:
	return spec.merged({"sheet": String(spec["sheet"]) + "_small"}, true)


static func frame_size(spec: Dictionary) -> int:
	return FigureArt.cell(spec).x


## A spec's "<anim>_<dir>" animations, cut once a sheet: a pack of twelve
## shares one set of frames.
static func frames(spec: Dictionary) -> SpriteFrames:
	var key := look_of(spec)
	if not _frames_cache.has(key):
		var sheet := FigureArt.texture(spec)
		_frames_cache[key] = FigureArt.cut(sheet, mirrored(sheet), FigureArt.about(spec["sheet"]))
	return _frames_cache[key]


static var _stills := {}


## `spec` for its picture on a page, or what shines of it (`lit`; no animation
## in it where nothing does): its frames once somebody has met it, else how it
## stands and no more, on a picture of its own. A sheet cut whole is some 9 ms
## in a browser and stays in memory, and the codex opens on thirty.
static func still(spec: Dictionary, lit := false) -> SpriteFrames:
	if not lit and _frames_cache.has(look_of(spec)):
		return _frames_cache[look_of(spec)]
	var key := [look_of(spec), lit]
	if not _stills.has(key):
		var out := SpriteFrames.new()
		out.remove_animation("default")
		var shines := FigureArt.FOLDER + String(spec["sheet"]) + "_lit.png"
		if not lit or ResourceLoader.exists(shines):
			var sheet: Texture2D = load(shines) if lit else FigureArt.texture(spec)
			var stands := sheet.get_image().get_region(Rect2i(Vector2i.ZERO, FigureArt.cell(spec)))
			if not stands.is_invisible():
				out.add_animation("idle_down")
				out.add_frame("idle_down", Ink.part(Ink.made(stands), Rect2(Vector2.ZERO, stands.get_size())))
		_stills[key] = out
	return _stills[key]


## How `spec` walks: its cycle, fps, stride (the ground a frame carries it,
## in the sheet's pixels) and level.
static func walk_of(spec: Dictionary) -> Dictionary:
	return FigureArt.walk_of(spec)


static var _flipped := {}


## A sheet mirrored left to right: everyone is drawn going right.
static func mirrored(texture: Texture2D) -> Texture2D:
	if not _flipped.has(texture):
		# A copy: this one is kept, and headless it is the texture's own.
		var image := FigureArt.read(texture).duplicate() as Image
		image.flip_x()
		_flipped[texture] = ImageTexture.create_from_image(image)
	return _flipped[texture]


## How far above the walk's lowest frame each frame of `anim` stands (its
## feet's last row, from the art): the cycle's rise, its bob. Read once per
## animation and kept on the frames.
static func rises(sheet: SpriteFrames, anim: String) -> PackedInt32Array:
	var meta := StringName("rise_" + anim)
	if sheet.has_meta(meta):
		return sheet.get_meta(meta)
	var images := {}
	var feet := PackedInt32Array()
	for i in sheet.get_frame_count(anim):
		var frame := sheet.get_frame_texture(anim, i) as AtlasTexture
		if frame == null:
			feet.append(0)
			continue
		if not images.has(frame.atlas):
			images[frame.atlas] = frame.atlas.get_image()
		var used := (images[frame.atlas] as Image).get_region(Rect2i(frame.region)).get_used_rect()
		feet.append(used.end.y)
	var lowest := 0
	for bottom in feet:
		lowest = maxi(lowest, bottom)
	var out := PackedInt32Array()
	for bottom in feet:
		out.append(lowest - bottom)
	sheet.set_meta(meta, out)
	return out


## The animation to play for `anim` facing `dir`, falling back to walking and
## idling when a sheet doesn't draw that action.
static func pick(sheet: SpriteFrames, anim: String, dir: String) -> String:
	for candidate: String in ["%s_%s" % [anim, dir], anim, "walk_%s" % dir, "idle_%s" % dir, "walk", "idle"]:
		if sheet.has_animation(candidate):
			return candidate
	return sheet.get_animation_names()[0]


## The row of a person's cell the legs begin on (tools/hand/folk.py's HIP), and
## a bow: how many pixels down they are and for how many tenths of a second.
const HIP := 34
const BOW := [[0, 1.0], [1, 1.0], [2, 5.0], [1, 1.5], [0, 2.0]]
const BOW_LOW := [[0, 1.0], [1, 1.0], [2, 1.0], [3, 1.0], [4, 10.0], [3, 1.5], [2, 1.0], [1, 1.0], [0, 2.0]]


## A bow facing `dir`, made the once out of the head a person bows (folk.py's
## "grave"): all that is over the legs comes down on them, and from the side
## leans forward, a pixel at a time; further, and for longer, when it is a `deep`
## one. Its animation, "" for who has none (the cat, the dog).
static func bow(sheet: SpriteFrames, dir: String, deep := false) -> String:
	var anim := ("bowed_low_" if deep else "bowed_") + dir  # "bow" is the archers' shot.
	if sheet.has_animation(anim):
		return anim
	if not sheet.has_animation("grave_" + dir):
		return ""
	var stood := sheet.get_frame_texture("grave_" + dir, 0)
	var image := Ink.pixels(stood)
	var size := image.get_size()
	var ahead := {"right": 1, "left": -1}.get(dir, 0) as int
	var low: Array[Texture2D] = [stood]
	for down in [1, 2, 3, 4] if deep else [1, 2]:
		var bent := Image.create_empty(size.x, size.y, false, image.get_format())
		bent.blit_rect(image, Rect2i(0, HIP, size.x, size.y - HIP), Vector2i(0, HIP))
		for row in HIP:
			bent.blend_rect(image, Rect2i(0, row, size.x, 1), Vector2i(ahead * down * (HIP - row) / 16, row + down))
		low.append(ImageTexture.create_from_image(bent))
	sheet.add_animation(anim)
	sheet.set_animation_loop(anim, false)
	sheet.set_animation_speed(anim, 10.0)
	for beat: Array in BOW_LOW if deep else BOW:
		sheet.add_frame(anim, low[beat[0]], beat[1])
	return anim


## How far to lift a sprite so its feet stand on the node.
static func lift(spec: Dictionary) -> float:
	return FigureArt.lift(spec)


## From a sprite's middle down to its feet, which a squash keeps where they
## stand.
static func feet(spec: Dictionary) -> float:
	return FigureArt.feet(spec)
