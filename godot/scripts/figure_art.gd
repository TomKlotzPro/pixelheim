class_name FigureArt
## areas: combat town title
## People and beasts drawn by our own hand (tools/hand/): a sheet of cells, a
## facing a row and a frame a column, and the json beside it that says which
## columns are what, cut into the SpriteFrames the game plays. PunyArt hands
## over here every spec whose family is "ours", so nothing that draws a figure
## knows whose hand drew it: {"sheet": "beasts/wolf", "family": "ours"} is
## assets/world/beasts/wolf.png, the line "wolf" of beasts/beasts.json.
##
## What a line says, in the cell's own pixels: its "cell" [wide, high], its
## "foot" (the middle of its base, on the ground line), its "columns" ({name:
## at, frames, fps, loop}), and what the game may ask of it (`about`): the
## "body" a sword hits, the "lift" of what flies, the "stride" it walks at.
## Three rows are a person: front, side (to the right), back. Two are a beast:
## towards us and away, both going right. The left is the right, mirrored.

const FAMILY := "ours"
const FOLDER := "res://assets/world/"
## How far under its node a figure's ground line lies: where the feet of the
## figures before them stood, so nobody's reach, shadow or prompt moves.
const GROUND := 4.0
## Each way's row, and whether it is mirrored. A beast going down or up shows
## the side it last turned to (`side`): its "_left" is the other one.
const PERSON := {"down": [0, false], "right": [1, false], "up": [2, false], "left": [1, true]}
const BEAST := {
	"down": [0, false], "right": [0, false], "up": [1, false], "left": [0, true],
	"down_left": [0, true], "up_left": [1, true],
}
## The seconds a blow, a hurt and a drink take: the fight's rules', whatever
## the frames and the fps its painter gave it. The rest plays at its own.
const SECONDS := {"attack": 0.3, "sword": 4 / 14.0, "bow": 4 / 12.0, "staff": 0.3, "drink": 0.4, "hurt": 0.25}

static var _tables := {}
static var _lit := {}


static func ours(spec: Dictionary) -> bool:
	return spec["family"] == FAMILY


## What is said of a figure, by its sheet ("beasts/wolf").
static func about(sheet: String) -> Dictionary:
	var folder := sheet.get_slice("/", 0)
	if not _tables.has(folder):
		_tables[folder] = JSON.parse_string(FileAccess.get_file_as_string("%s%s/%s.json" % [FOLDER, folder, folder]))
	return _tables[folder][sheet.get_slice("/", 1)]


static func texture(spec: Dictionary) -> Texture2D:
	return load(FOLDER + String(spec["sheet"]) + ".png")


## What shines of a figure in the dark (the "_lit" sheet beside its own), cut
## as it is; null for one with none.
static func lit(spec: Dictionary) -> SpriteFrames:
	var path := FOLDER + String(spec["sheet"]) + "_lit.png"
	if not _lit.has(path):
		_lit[path] = cut(load(path), PunyArt._mirrored(load(path)), about(spec["sheet"])) if ours(spec) and ResourceLoader.exists(path) else null
	return _lit[path]


static func cell(spec: Dictionary) -> Vector2i:
	return _pair(about(spec["sheet"])["cell"])


## From the middle of the cell down to the ground line: what a squash holds
## still.
static func feet(spec: Dictionary) -> float:
	return _pair(about(spec["sheet"])["foot"]).y - cell(spec).y / 2.0


## Where a sprite centred on its cell goes for the figure to stand on its node.
static func lift(spec: Dictionary) -> float:
	return GROUND - feet(spec)


## The middle of its body from its node: where a blow lands on it.
static func chest(spec: Dictionary) -> Vector2:
	var said := about(spec["sheet"])
	return Vector2(0, float(said["body"][1]) + float(said["body"][3]) / 2.0 - _pair(said["foot"]).y + GROUND).round()


static func walk_of(spec: Dictionary) -> Dictionary:
	var said := about(spec["sheet"])
	var walk: Dictionary = said["columns"]["walk"]
	return {
		"cycle": range(int(walk["at"]), int(walk["at"]) + int(walk["frames"])), "fps": float(walk["fps"]),
		"stride": float(said.get("stride", cell(spec).x / 8.0)), "level": texture(spec).get_height() / cell(spec).y == 3,
	}


## `sheet` cut by what is `said` of it: "<action>_<way>" for each way the
## action is drawn in (a villager's own gesture, only from the front).
static func cut(sheet: Texture2D, mirrored: Texture2D, said: Dictionary) -> SpriteFrames:
	var size := _pair(said["cell"])
	var image := sheet.get_image()
	var ways := PERSON if image.get_height() / size.y == 3 else BEAST
	var out := SpriteFrames.new()
	out.remove_animation("default")
	# What it stands on, for its shadow: its body's width along its ground
	# line, whatever of it flies above (EnemyDrawing.ground_shadow).
	if said.has("body"):
		out.set_meta(&"stands", Rect2i(int(said["body"][0]), int(said["foot"][1]), int(said["body"][2]), 0))
	for action: String in said["columns"]:
		var column: Dictionary = said["columns"][action]
		var count := int(column["frames"])
		for way: String in ways:
			var from := Vector2i(int(column["at"]), int(ways[way][0])) * size
			if image.get_region(Rect2i(from, size)).is_invisible():
				continue
			var anim := "%s_%s" % [action, way]
			out.add_animation(anim)
			out.set_animation_speed(anim, count / float(SECONDS[action]) if SECONDS.has(action) else float(column["fps"]))
			out.set_animation_loop(anim, column["loop"])
			for i in count:
				var frame := AtlasTexture.new()
				frame.atlas = mirrored if ways[way][1] else sheet
				# A mirrored sheet holds its first column at the far end.
				var x := image.get_width() - from.x - (i + 1) * size.x if ways[way][1] else from.x + i * size.x
				frame.region = Rect2(x, from.y, size.x, size.y)
				out.add_frame(anim, frame)
	return out


## `dir` as `sprite`'s sheet draws it: a beast going down or up keeps the side
## it last showed, which the animation it plays now tells.
static func side(sprite: AnimatedSprite2D, dir: String) -> String:
	var kept := dir + "_left"
	if String(sprite.animation).ends_with("_left") and sprite.sprite_frames.has_animation("walk_" + kept) and not sprite.sprite_frames.has_animation("walk_down_right"):
		return kept
	return dir


static func _pair(at: Variant) -> Vector2i:
	return Vector2i(int(at[0]), int(at[1])) if at is Array else Vector2i(int(at), int(at))
