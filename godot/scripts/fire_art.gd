class_name FireArt
## areas: story town night
## The fires of a burning house (PIX-327): the Night of Ash's ruins and the
## Night of Bells' roofs. Few, big, and each burning something: a ruin's
## picture says where and with what (its "fire": x, y, which flame), so a post
## burns at its head, a beam along it, and one great blaze in the timbers that
## fell in the heart of the house; a standing house burns along its ridge, up
## through its roof and out of its windows. (They were thirty small ones a house, on a grid the
## pictures knew nothing of.) The flames are drawn by tools/fire.py, each kind
## in VARIANTS loops of FRAMES frames, its foot in the middle of its picture's
## last row but one. Smoke, sparks and coals are drawn by shaders
## (shaders/fire_*.gdshader), the light by Lights.blaze.

const TILE := 16
## The sheets' layout, as tools/fire.py draws them.
const FRAMES := 16
const VARIANTS := 3
const SHEET := "res://assets/fire/flame_%s.png"
## Each kind's frame, in art pixels.
const KINDS := {
	"lick": Vector2i(16, 20),
	"tongue": Vector2i(32, 36),
	"post": Vector2i(38, 48),
	"run": Vector2i(68, 42),
	"brand": Vector2i(36, 34),
	"pyre": Vector2i(56, 54),
	"blaze": Vector2i(76, 76),
	"roof": Vector2i(76, 76),
	"hole": Vector2i(32, 36),
}
## What each kind dies down to, a size at a time (none: out).
const LESS := {
	"blaze": "pyre", "pyre": "brand", "brand": "lick", "roof": "hole", "hole": "lick",
	"run": "tongue", "post": "tongue", "tongue": "lick",
}
## What a roof's fires leave when they are out: the hole each came up
## through, cold (a variant a row, as large as the flame's own picture).
const SCORCH := "res://assets/fire/scorch_%s.png"
const HOLES := ["roof", "hole"]
## The frames a second a flame plays at, and with Reduce motion: calmer.
const FPS := 12.0
const STILL_FPS := 4.0
## What lies across a burning ruin's doorway: it bars the way in
## (CampsLayer._bar), and is seen to (PIX-515).
const DOOR := "brand"
## How far apart fires stand along a burning ridge, in pixels.
const RIDGE_STEP := 40.0
## How far under the ridge the near side lies of the hole burnt through it.
const HOLE_UNDER := 20.0
## How high a fire's smoke climbs over it, and how wide it may spread, in
## pixels; how high over a house its sparks fly.
const SMOKE := Vector2(176, 150)
const SPARKS_ABOVE := 56


## The fires of a burnt house (`frame`, one of HouseArt.frames), as its picture
## says, and the one across its doorway: [{at, sort, kind, variant, frame,
## cell}], the furthest first. `at` is the flame's foot in map pixels, `sort`
## the line it is drawn in front of (y-sorted with the actors), both whole
## pixels: what burns on the far wall is before that wall, what burns on the
## floor stands where it is; and before the whole house where nobody walks in
## (HouseArt.lay stands it in one piece).
static func ruin(frame: Dictionary) -> Array[Dictionary]:
	var facts := HouseArt.about(frame["piece"])
	var foot := HouseArt.foot_of(frame["rect"])
	var before := foot.y + 1.0
	if frame["door"].x >= 0:
		before = HouseArt.point(frame["piece"], foot, [0, facts["back"]]).y + 1.0
	var out: Array[Dictionary] = []
	for spot: Array in facts["fire"]:
		var at := HouseArt.point(frame["piece"], foot, spot)
		out.append(_flame(at, maxf(at.y, before), spot[2]))
	var door: Array = facts["door"]
	var sill := HouseArt.point(frame["piece"], foot, [(float(door[0]) + float(door[2])) / 2.0, float(door[3]) - 1.0])
	out.append(_flame(sill, foot.y + 1.0, DOOR))
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["at"].y < b["at"].y)
	return out


## The fires of a standing house, `piece` on `rect` (cells): along its roof's
## ridge, up through the holes it has burnt in the slope, and out of the
## windows at `glass` (map pixels). All before the house.
static func roof(piece: String, rect: Rect2i, glass: Array) -> Array[Dictionary]:
	var foot := HouseArt.foot_of(rect)
	var front := foot.y + 1.0
	var out: Array[Dictionary] = []
	# [its eaves' ends and height, its ridge's ends and height, its shape].
	var over: Array = HouseArt.about(piece)["roofs"][0]
	var from := float(over[3])
	var long := float(over[4]) - from
	var fires := maxi(1, roundi(long / RIDGE_STEP))
	for i in fires:
		var great := i == fires / 2
		var at := foot + Vector2(from + long * (i + 0.5) / fires, (HOLE_UNDER if great else 4.0) - float(over[5]))
		out.append(_flame(at, front, "roof" if great else "run"))
	out.append(_flame(foot + Vector2(lerpf(float(over[0]), float(over[1]), 0.24), -lerpf(float(over[2]), float(over[5]), 0.3)), front, "hole"))
	for pane: Vector2 in glass:
		out.append(_flame(pane, front, "tongue"))
	return out


## The greatest of `flames`, the heart of the fire: its smoke rises from it.
static func heart(flames: Array[Dictionary]) -> Dictionary:
	var best := flames[0]
	for flame in flames:
		if KINDS[flame["kind"]].y > KINDS[best["kind"]].y:
			best = flame
	return best


## The animation of one kind of flame, cut from its sheet: FRAMES frames
## at FPS, looping. The same SpriteFrames for every flame of a kind and
## variant, so they draw from one texture.
static var _cache := {}


static func frames(kind: String, variant: int) -> SpriteFrames:
	var key := "%s:%d" % [kind, variant]
	if _cache.has(key):
		return _cache[key]
	var sheet: Texture2D = load(SHEET % kind)
	var size: Vector2i = KINDS[kind]
	var out := SpriteFrames.new()
	out.set_animation_speed("default", FPS)
	out.set_animation_loop("default", true)
	for f in FRAMES:
		var cut := AtlasTexture.new()
		cut.atlas = sheet
		cut.region = Rect2(f * size.x, variant * size.y, size.x, size.y)
		out.add_frame("default", cut)
	_cache[key] = out
	return out


## How fast a flame plays against FPS: each a little its own, so flames side
## by side never beat together; with Reduce motion, calmer.
static func pace(flame: Dictionary, still: bool) -> float:
	var own := 0.85 + 0.3 * _dice(flame["cell"], 13 + int(flame["frame"]))
	return own * (STILL_FPS / FPS if still else 1.0)


## Where the smoke and the sparks of `flames` stand, burning over `rect` (cells),
## in map pixels: {smoke: Rect2, source: Vector2 (in the quad), sparks: Rect2,
## born: Vector2 (the sparks' first row and how deep they are born, in the
## quad), coals: Rect2}. Whole pixels; both lean downwind (east).
static func air(rect: Rect2i, flames: Array[Dictionary]) -> Dictionary:
	var house := Rect2(Vector2(rect.position * TILE), Vector2(rect.size * TILE))
	var burns := heart(flames)
	var source: Vector2 = burns["at"] - Vector2(0, KINDS[burns["kind"]].y * 0.5)
	var smoke := Rect2(source - Vector2(SMOKE.x * 0.3, SMOKE.y - 12.0), SMOKE)
	var sparks := Rect2(house.position + Vector2(-8, -SPARKS_ABOVE), Vector2(house.size.x + 32, SPARKS_ABOVE + house.size.y))
	return {
		"smoke": smoke,
		"source": source - smoke.position,
		"sparks": sparks,
		"born": Vector2(SPARKS_ABOVE - 12, house.size.y - 4),
		"coals": house.grow(-TILE),
	}


static func _flame(at: Vector2, sort: float, kind: String) -> Dictionary:
	var cell := Vector2i(at / TILE)
	return {
		"at": at.floor(), "sort": floorf(sort), "kind": kind, "cell": cell,
		"variant": int(_dice(cell, 20) * VARIANTS) % VARIANTS,
		"frame": int(_dice(cell, 21) * FRAMES) % FRAMES,
	}


## A fixed die for a cell (0..1), one for each `salt`: the same fire every
## time the map is drawn.
static func _dice(cell: Vector2i, salt: int) -> float:
	var n := (cell.x * 374761393 + cell.y * 668265263 + salt * 1442695041) & 0xFFFFFFFF
	n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
	n = n ^ (n >> 16)
	return float(n & 0xFFFF) / 65536.0
