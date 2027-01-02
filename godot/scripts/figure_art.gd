class_name FigureArt
## areas: combat town title
## People and beasts drawn by our own hand (tools/hand/): a sheet of cells, a
## facing a row and a frame a column, and the json beside it that says which
## columns are what, cut into the SpriteFrames the game plays. Figures hands
## over here every spec whose family is "ours", so nothing that draws a figure
## knows whose hand drew it: {"sheet": "beasts/wolf", "family": "ours"} is
## assets/world/beasts/wolf.png, the line "wolf" of beasts/beasts.json.
##
## What a line says, in the cell's own pixels: its "cell" [wide, high], its
## "foot" (the middle of its base, on the ground line), its "columns" ({name:
## at, frames, fps, loop}), and what the game may ask of it (`about`): the
## "body" a sword hits, the "lift" of what flies, the "stride" it walks at. A
## line that tells no columns is a person's: they all move by one table, the
## rig's (hero/rig.json), a villager with a "task" of their own after it.
## Three rows are a person: front, side (to the right), back; five, the hero,
## whose last two are the ways between, down and right, then up and right. Two
## are a beast: towards us and away, both going right. The left is the right,
## mirrored. A sheet wider than a phone's browser takes is folded: its "line"
## is how many columns stand on a line, the rest on further lines of as many
## rows.

const FAMILY := "ours"
const FOLDER := "res://assets/world/"
## How far under its node a figure's ground line lies: where the feet of the
## figures before them stood, so nobody's reach, shadow or prompt moves.
const GROUND := 4.0
## Each way's row, and whether it is mirrored. A beast going down or up shows
## the side it last turned to (`side`): its "_left" is the other one.
const PERSON := {"down": [0, false], "right": [1, false], "up": [2, false], "left": [1, true]}
const HERO := {
	"down": [0, false], "right": [1, false], "up": [2, false], "left": [1, true],
	"down_right": [3, false], "up_right": [4, false], "up_left": [4, true], "down_left": [3, true],
}
const BEAST := {
	"down": [0, false], "right": [0, false], "up": [1, false], "left": [0, true],
	"down_left": [0, true], "up_left": [1, true],
}
## The seconds a blow, a hurt and a drink take: the fight's rules', whatever
## the frames and the fps its painter gave it. The rest plays at its own.
const SECONDS := {"attack": 0.3, "sword": 4 / 14.0, "backhand": 4 / 14.0, "slam": 4 / 14.0, "bow": 4 / 12.0, "staff": 0.3, "drink": 0.4, "hurt": 0.25}
## The hero's blows by the frames they play, each with its share of that time:
## the strike (PlayerSwing.STRIKE_FRAMES) falls when it always fell. The chain's
## second blow goes back up the way the first came down, on the same pictures
## (OF); its last leaps. A bow's arrow leaves as the string is let go, a
## staff's bolt as it is thrust, and either lands on the next frame.
const BLOWS := {
	"sword": [[0, 1.0], [1, 0.5], [2, 1.5], [3, 0.5], [4, 0.5]],
	"backhand": [[3, 1.0], [2, 0.5], [1, 0.5], [0, 1.0], [4, 1.0]],
	"slam": [[0, 0.5], [1, 0.5], [2, 1.0], [3, 1.0], [4, 1.0]],
	"bow": [[1, 0.5], [2, 0.5], [3, 1.0], [3, 1.0], [0, 1.0]],
	"staff": [[1, 0.4], [2, 0.6], [2, 1.0], [3, 1.0]],
}
const OF := {"backhand": "sword"}
## The blow of a great beast (a cell over the wolves') begins where it lands:
## its painter drew it coming down first, which is seen last, as it rises.
const LANDS := [[1, 1.0], [2, 1.0], [0, 1.0]]
## A named one's, drawn in four, shows its sweep a blink, then where it landed,
## its weight still on it longer than the rules' blow (nothing waits on it).
const FALLS := [[0, 0.5], [1, 1.5], [2, 3.0], [3, 1.0]]
const FALLS_S := 0.45
const WOLVES := 48
## What fell lies there this many times a frame before it dissolves
## (EnemyWounds.lie_down): its painter's last picture, seen.
const LIES := 3.0
## The one table every person's columns are in, and the frames of three breaths
## idle: the last of the four, a blink, comes once.
const RIG := "hero/rig.json"
const BREATHS := [[0, 1.0], [1, 1.0], [2, 1.0], [0, 1.0], [1, 1.0], [2, 1.0], [0, 1.0], [1, 1.0], [3, 1.0]]
## Seated: three slow breaths, then a mug lifted or a hand moved in talk; and
## somebody with no work of their own, a hand opened at the same pace.
const SEATED := [[0, 4.0], [1, 4.0], [0, 4.0], [1, 4.0], [0, 4.0], [1, 3.0], [2, 2.0], [3, 6.0], [2, 2.0]]

static var _tables := {}
static var _lit := {}
static var _said := {}


static func ours(spec: Dictionary) -> bool:
	return spec["family"] == FAMILY


## What is said of a figure, by its sheet ("beasts/wolf").
static func about(sheet: String) -> Dictionary:
	if not _said.has(sheet):
		var folder := sheet.get_slice("/", 0)
		var line: Dictionary = {} if folder == "hero" else table("%s/%s.json" % [folder, folder])[sheet.get_slice("/", 1)]
		_said[sheet] = line if line.has("columns") else line.merged(_person(line))
	return _said[sheet]


## A json of assets/world/, read once.
static func table(file: String) -> Dictionary:
	if not _tables.has(file):
		_tables[file] = JSON.parse_string(FileAccess.get_file_as_string(FOLDER + file))
	return _tables[file]


## The rig's cell, ground line and columns; a villager fights nobody, and
## their task lies where a fighter's first blow does.
static func _person(line: Dictionary) -> Dictionary:
	var rig := table(RIG)
	var columns := {}
	for action: String in ["idle", "walk", "give"] if line.has("task") else ["idle", "walk", "give", "sword", "backhand", "slam", "bow", "staff", "drink", "hurt", "death", "roll", "reach", "throw"]:
		columns[action] = rig[OF.get(action, action)]
	# The hero alone rides (features/horse): no other sheet has those columns.
	if line.is_empty():
		columns["ride"] = rig["ride"]
	columns["idle"] = (rig["idle"] as Dictionary).merged({"played": BREATHS})
	if line.has("task"):
		var at := int(rig["sword"]["at"]) + int(line["task"])
		columns["task"] = {"at": rig["sword"]["at"], "frames": line["task"], "fps": line["fps"], "loop": true}
		if line.has("chat"):
			columns["task"]["played"] = SEATED
		# Their quiet breath again with a smile, and with the head bowed; then seated.
		columns["glad"] = (columns["idle"] as Dictionary).merged({"at": at}, true)
		columns["grave"] = {"at": at + 4, "frames": 2, "fps": 1, "loop": true}
		if line.has("sit"):
			columns["sit"] = {"at": at + 6, "frames": line["sit"], "fps": 4, "loop": true, "played": SEATED}
		if line.has("lies"):
			columns["lies"] = {"at": at + 6 + int(line.get("sit", 0)), "frames": line["lies"], "fps": 1, "loop": true}
		if line.has("salute"):
			columns["salute"] = {"at": at + 6 + int(line.get("sit", 0)), "frames": 1, "fps": 1, "loop": true}
		# Drawn back and landing, by whoever leads the crown's company into a camp (Soldier).
		if line.has("blow"):
			columns["blow"] = {"at": at + 6 + int(line.get("sit", 0)) + int(line.get("salute", 0)), "frames": line["blow"], "fps": 1, "loop": false}
	return {"cell": rig["cell"], "foot": [rig["cell"] / 2, rig["ground"]], "columns": columns, "level": true}


## The rig's column a person's `frame` of `action` is drawn in: its last, for one
## past it. A sprite tells of its new animation while its frame is still the old
## one's (a blow's sixth, as they walk off), and a column no way has drawn was asked for.
static func drawn(action: String, frame: int) -> int:
	var played: Array = BLOWS.get(action, BREATHS if action == "idle" else [])
	var row: Dictionary = table(RIG)[OF.get(action, action)]
	return int(row["at"]) + (int(played[frame][0]) if frame < played.size() else mini(frame, int(row["frames"]) - 1))


static func texture(spec: Dictionary) -> Texture2D:
	return HeroArt.texture(spec["worn"]) if spec.has("worn") else load(FOLDER + String(spec["sheet"]) + ".png")


## A sheet's pixels, fetched off the graphics card once for whoever cuts,
## mirrors or measures it, 1 to 3 ms each time in a browser. The hero's, a new
## one for each outfit, and what shines, which nobody measures, aren't kept.
static func read(sheet: Texture2D) -> Image:
	var path := sheet.resource_path
	return sheet.get_image() if path == "" or path.ends_with("_lit.png") else Ink.sheet(sheet)


## What shines of a figure in the dark (the "_lit" sheet beside its own), cut
## as it is; null for one with none.
static func lit(spec: Dictionary) -> SpriteFrames:
	var path := FOLDER + String(spec["sheet"]) + "_lit.png"
	if not _lit.has(path):
		var shines: Texture2D = null
		if spec.has("worn"):
			shines = HeroArt.shining(spec["worn"])
		elif ours(spec) and ResourceLoader.exists(path):
			shines = load(path)
		_lit[path] = cut(shines, Figures.mirrored(shines), about(spec["sheet"])) if shines != null else null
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


## The top of its head from its node, where its json says it (its "head", in
## the cell's rows): what grows higher on it, a tree, is not its head.
static func head(spec: Dictionary) -> float:
	var said := about(spec["sheet"])
	return float(said["head"]) - _pair(said["foot"]).y + GROUND if said.has("head") else INF


## The middle of its body from its node: where a blow lands on it.
static func chest(spec: Dictionary) -> Vector2:
	var said := about(spec["sheet"])
	return Vector2(0, float(said["body"][1]) + float(said["body"][3]) / 2.0 - _pair(said["foot"]).y + GROUND).round()


## How wide its body is drawn.
static func width(spec: Dictionary) -> float:
	return float(about(spec["sheet"])["body"][2])


static func walk_of(spec: Dictionary) -> Dictionary:
	var said := about(spec["sheet"])
	var walk: Dictionary = said["columns"]["walk"]
	return {
		"cycle": range(int(walk["at"]), int(walk["at"]) + int(walk["frames"])), "fps": float(walk["fps"]),
		# The hero's run leaves the ground: levelled with motion reduced.
		"stride": float(said.get("stride", cell(spec).x / 8.0)), "level": said.get("level", false),
	}


## `sheet` cut by what is `said` of it: "<action>_<way>" for each way the
## action is drawn in (a villager's own gesture, only from the front).
static func cut(sheet: Texture2D, mirrored: Texture2D, said: Dictionary) -> SpriteFrames:
	var size := _pair(said["cell"])
	var image := read(sheet)
	var line := int(said.get("line", image.get_width() / size.x))
	var rows: int = (said["rows"] as Array).size() if said.has("rows") else image.get_height() / size.y
	var ways: Dictionary = {3: PERSON, 5: HERO}.get(rows, BEAST)
	var out := SpriteFrames.new()
	out.remove_animation("default")
	# What it stands on, for its shadow: its body's width along its ground
	# line, whatever of it flies above (EnemyDrawing.ground_shadow).
	if said.has("body"):
		out.set_meta(&"stands", Rect2i(int(said["body"][0]), int(said["foot"][1]), int(said["body"][2]), 0))
	var lamps: Array = said.get("lamp", [])
	for action: String in said["columns"]:
		var column: Dictionary = said["columns"][action]
		var played: Array = column.get("played", BLOWS.get(action, range(int(column["frames"])).map(func(i: int) -> Array: return [i, 1.0])))
		var seconds := float(SECONDS.get(action, 0.0))
		# The hero's animals (they alone have a joy) are drawn in their blow's own
		# order at every size.
		if action == "attack" and ways == BEAST and size.x > WOLVES and not said["columns"].has("joy"):
			var named := int(column["frames"]) != LANDS.size()
			played = FALLS if named else LANDS
			seconds = FALLS_S if named else seconds
		if action == "death":
			played[-1][1] = LIES
		var shares := 0.0
		for beat: Array in played:
			shares += beat[1]
		for way: String in ways:
			var corner := func(beat: int) -> Vector2i:
				var at := int(column["at"]) + beat
				return Vector2i(at % line, at / line * rows + int(ways[way][0])) * size
			if image.get_region(Rect2i(corner.call(0), size)).is_invisible():
				continue
			var anim := "%s_%s" % [action, way]
			out.add_animation(anim)
			out.set_animation_speed(anim, shares / seconds if seconds > 0.0 else float(column["fps"]))
			# A blow drawn back is held on its last frame until it falls.
			out.set_animation_loop(anim, column["loop"] and action != "windup")
			# A frame played twice is one texture, measured once (Ink).
			var made := {}
			for beat: Array in played:
				if not made.has(beat[0]):
					var frame := AtlasTexture.new()
					frame.atlas = mirrored if ways[way][1] else sheet
					var from: Vector2i = corner.call(int(beat[0]))
					# A mirrored sheet holds its first column at the far end.
					frame.region = Rect2(image.get_width() - from.x - size.x if ways[way][1] else from.x, from.y, size.x, size.y)
					# Where this picture holds a light (its json's "lamp"), from
					# the cell's middle, and the word for how it burns.
					var lamp: Variant = lamps[ways[way][0]][int(column["at"]) + int(beat[0])] if lamps else null
					if lamp != null:
						var x: float = size.x - 1 - lamp[0] if ways[way][1] else lamp[0]
						frame.set_meta(&"lamp", [Vector2(x + 0.5, lamp[1] + 0.5) - Vector2(size) / 2.0, lamp[2]])
					made[beat[0]] = frame
				out.add_frame(anim, made[beat[0]], beat[1])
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
