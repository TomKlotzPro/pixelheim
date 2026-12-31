class_name WorldArt
## areas: field town travel rooms dungeon
## What stands in the world, drawn by our own hand in one paintbox
## (tools/hand/kit.py): a sheet a family, assets/world/<family>.png, what
## shines of it at night in <family>_lit.png where anything does, and
## <family>.json, a line a piece: where it lies ("at": x, y, wide and high of
## its first frame, its "frames" side by side) and what the game needs of it,
## in the piece's own pixels: its "foot" (the middle of its base, on the ground
## line), a flame, a door, a chimney, what the wind moves.

const SHEET := "res://assets/world/%s.png"
const LIT := "res://assets/world/%s_lit.png"
const FACTS := "res://assets/world/%s.json"
## A sheet drawn once a season holds its looks this far apart, side by side:
## summer's, autumn's, winter's and, for what grows, spring's
## (season.gdshaderinc).
const SEASON_BAND := 1024.0

static var _facts := {}
static var _cuts := {}
static var _loops := {}


## Every piece of `family` with what is said of it.
static func family(name: String) -> Dictionary:
	if not _facts.has(name):
		_facts[name] = JSON.parse_string(FileAccess.get_file_as_string(FACTS % name))
	return _facts[name]


## Whether `piece` is one of `family`'s.
static func has(name: String, piece: String) -> bool:
	return family(name).has(piece)


## What is said of `piece`, {} for none of the family's.
static func about(name: String, piece: String) -> Dictionary:
	return family(name).get(piece, {})


## The family's pieces whose names begin with `start`, in order: the four
## oaks for "oak_".
static func named(name: String, start := "") -> Array:
	var out := family(name).keys().filter(func(piece: String) -> bool: return piece.begins_with(start))
	out.sort()
	return out


## One of `piece`'s pictures, or what shines of it at night (`lit`: null where
## nothing of the family does).
static func texture(name: String, piece: String, frame := 0, lit := false) -> AtlasTexture:
	# The crown's standard is hung with the flag the country has (Realm.flag),
	# and its arms, its crates and its tents wear that flag's cloth.
	if piece == "standard_crown":
		piece = "standard_" + Realm.flag(GameState.settlement)
	elif piece in ["spear_rack", "supply_crates"] or (piece == "crown" and name == TentArt.FAMILY):
		piece = Realm.clothed(piece, family(name), GameState.settlement)
	var key := "%s/%s/%d/%s" % [name, piece, frame, lit]
	if not _cuts.has(key):
		var sheet := (LIT if lit else SHEET) % name
		var cut: AtlasTexture = null
		if ResourceLoader.exists(sheet):
			var at: Array = about(name, piece)["at"]
			cut = Ink.part(load(sheet), Rect2(float(at[0]) + frame * float(at[2]), float(at[1]), float(at[2]), float(at[3])))
		_cuts[key] = cut
	return _cuts[key]


## `piece`'s frames in a loop, or what shines of each at night (`lit`), one
## for every sprite that plays them.
static func frames(name: String, piece: String, fps: float, lit := false) -> SpriteFrames:
	var key := "%s/%s/%s" % [name, piece, lit]
	if not _loops.has(key):
		var made := SpriteFrames.new()
		made.set_animation_speed("default", fps)
		for i in int(about(name, piece)["frames"]):
			made.add_frame("default", texture(name, piece, i, lit))
		_loops[key] = made
	return _loops[key]


## How big one of `piece`'s frames is.
static func size(name: String, piece: String) -> Vector2i:
	var at: Array = about(name, piece)["at"]
	return Vector2i(int(at[2]), int(at[3]))


static func foot(name: String, piece: String) -> Vector2:
	var at: Array = about(name, piece)["foot"]
	return Vector2(float(at[0]), float(at[1]))


## How far right of summer's lies the look on `sheet` of what stands `at`, in the
## plane's pixels, while the year is `looks` (Seasons.now): season.gdshaderinc's
## season_px, for what draws it by hand (a mirror, what a room's door gives on).
static func season_px(sheet: Texture2D, at: Vector2, looks: Vector4) -> float:
	var bands := sheet.get_width() / SEASON_BAND
	if bands != 3.0 and bands != 4.0:
		return 0.0
	var cell := (at / 16.0).floor() * 0.1031
	var p := Vector3(fposmod(cell.x, 1.0), fposmod(cell.y, 1.0), fposmod(cell.x, 1.0))
	p += Vector3.ONE * p.dot(Vector3(p.y, p.z, p.x) + Vector3.ONE * 33.33)
	var turns := fposmod((p.x + p.y) * p.z, 1.0)
	if turns < looks.x:
		return 3.0 * SEASON_BAND if bands == 4.0 else 0.0
	if turns < looks.x + looks.y:
		return 0.0
	if turns < looks.x + looks.y + looks.z:
		return 0.0 if bands == 4.0 and fposmod(turns * 37.0, 1.0) < 0.1 else SEASON_BAND
	return 2.0 * SEASON_BAND


## `piece` with its foot at its origin, so a root on the ground line sorts it
## there and see_through and sway hold it by its foot.
static func sprite(name: String, piece: String, lit := false) -> Sprite2D:
	var out := Sprite2D.new()
	out.texture = texture(name, piece, 0, lit)
	out.centered = false
	out.offset = -foot(name, piece)
	return out
