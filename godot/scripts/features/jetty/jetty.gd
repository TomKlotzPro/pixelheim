class_name Jetty
extends MapLayer
## areas: travel field night +saltmere*
## A pier standing in the sea (PIX-521, the audit of the world's small art:
## Saltmere's jetty was Shade's bridge planks laid flat on open sea, « no
## piles, no shadow on the water, no head at the end and no mooring posts,
## and the moored boats tied to nothing »). Every `dock` cell on the sea, on
## any map: a pile in the water under each side of its deck, where the sea
## already froths round a post (region_tint's pier_posts), mirrored by
## shaders/reflections.gdshader; under an end over the water, the legs
## Shade's planks show carried down into it; the deck's shade on the water
## along its east side and under its end, by day; a bollard on each end of
## its head (the cells its planks run across at its end: the map's own, and
## PunyTerrain.span_axis lays them); and a rope from each moored boat
## (Hamlet's `moored` pieces) to the pile beside it, or to a stake in the
## sand where it is drawn up on a shore. Pure but for the drawing: `lay`.
## The piles, legs, bollard and stake are drawn here in code, in Shade's
## woods (ART), and so are the shade and the ropes.

## Its pieces, a pixel a letter in HamletArt's inks (Shade's woods, drawn
## in code on purpose: he has no pile): a pile standing in the sea beside
## the deck, its head lit from the top left, dark where it meets the water;
## a leg under an end, his planks' own carried down into the water; a
## bollard on the head, a stout post with a mooring line's turns round its
## waist; a stake driven in the sand.
const ART := {
	"pile": [
		".oo.",
		"o65o",
		"o54o",
		"o43o",
		"o43o",
		"o32o",
		"o21o",
		".11.",
	],
	"leg": [
		"o4o",
		"o3o",
		"o3o",
		"o2o",
		".1.",
	],
	"bollard": [
		"..oooo..",
		".o6665o.",
		".o5544o.",
		"..o54o..",
		".oBbBbo.",
		".obBbBo.",
		"..o43o..",
		"..o32o..",
		".oo32oo.",
		"..oooo..",
	],
	"stake": [
		".o.",
		"o5o",
		"o4o",
		"o3o",
		"o2o",
		".o.",
	],
}
## Where a pile stands in the cell beside the deck: its top row, and how
## wide and tall it is drawn (ART's "pile"). Its foot, the first
## row of water under it, is where reflections.gdshader mirrors it
## (PILE_FOOT there: PILE_AT + PILE_SIZE.y).
const PILE_AT := 4
const PILE_SIZE := Vector2i(4, 8)
## Where the legs under an end stand across its cell (ART's "leg", LEG_FOOT
## rows of it in the water: reflections.gdshader's).
const LEGS_AT: Array[int] = [2, 10]
## The deck's shade on the water: how far it reaches east of the deck and
## south of an end, in pixels, its tone, and how dark it is by the deck.
const SHADE_REACH := Vector2i(8, 5)
const SHADE := Color(0.03, 0.1, 0.2)
const SHADE_DEPTH := 0.42
## Where a run of shade begins (no shade on the cell before it), it comes
## in over this many pixels: no ruled corner on the water.
const SHADE_EASE := 5.0
## Where a bollard stands on its cell of the head, from the cell's top left.
const BOLLARD_AT := Vector2(4, 1)
## Where a rope is made fast on a boat, from its hull's top left: at its
## stern (west) and its bow (east), HamletArt's "boat".
const CLEATS: Array[Vector2i] = [Vector2i(6, 6), Vector2i(25, 6)]
## How far from a boat with no pier beside it its stake may stand, in
## cells, and where in its cell, from the cell's top left (toward the boat).
const STAKE_REACH := 3
const STAKE_AT := Vector2i(11, 5)
## A rope's inks (HamletArt's): its pale hemp, and every third pixel its
## twist (his wood's tones were lost on a hull).
const ROPE := ["B", "b"]

static var _textures := {}
static var _shades := {}
static var _ropes := {}


## What stands at `map`'s piers: {"piles": [their top-left pixels], "legs":
## [the same], "shade": [the cells of water east of the deck], "under":
## [the cells of water south of an end], "bollards": [cells], "ropes":
## [{"from", "to": pixels, "stake": the stake's top-left pixel, if any}]}.
## `moored`: the boats afloat there, each {"cell", "wide", "at": its hull's
## top-left pixel} (boats_of).
static func lay(map: MapData, moored: Array[Dictionary] = []) -> Dictionary:
	var piles: Array[Vector2i] = []
	var legs: Array[Vector2i] = []
	var shade: Array[Vector2i] = []
	var under: Array[Vector2i] = []
	var bollards: Array[Vector2i] = []
	var ropes: Array[Dictionary] = []
	var out := {"piles": piles, "legs": legs, "shade": shade, "under": under, "bollards": bollards, "ropes": ropes}
	var grid := map.grid
	for cell: Vector2i in grid:
		if not on_sea(grid, cell):
			continue
		var west := _open(grid, cell + Vector2i.LEFT)
		var east := _open(grid, cell + Vector2i.RIGHT)
		if west:
			piles.append(pile_at(cell, -1))
		if east:
			piles.append(pile_at(cell, 1))
			shade.append(cell + Vector2i.RIGHT)
		if _open(grid, cell + Vector2i.DOWN):
			under.append(cell + Vector2i.DOWN)
			for x: int in LEGS_AT:
				legs.append((cell + Vector2i.DOWN) * TILE + Vector2i(x, 0))
		# Its head's two ends: where its planks run across, at the end of a run.
		if PunyTerrain.span_axis(grid, cell) == Vector2i.RIGHT and west != east:
			bollards.append(cell)
	for boat: Dictionary in moored:
		var cell: Vector2i = boat["cell"]
		var hull: Vector2i = boat["at"]
		var last := cell + Vector2i(int(boat["wide"]) - 1, 0)
		if on_sea(grid, cell + Vector2i.LEFT):
			ropes.append({"from": pile_at(cell + Vector2i.LEFT, 1) + Vector2i(1, 1), "to": hull + CLEATS[0]})
		elif on_sea(grid, last + Vector2i.RIGHT):
			ropes.append({"from": pile_at(last + Vector2i.RIGHT, -1) + Vector2i(2, 1), "to": hull + CLEATS[1]})
		else:
			# Drawn up on a shore: a stake in the nearest dry ground, west then east.
			for side in 2:
				var step := Vector2i.LEFT if side == 0 else Vector2i.RIGHT
				var from := cell if side == 0 else last
				var found := false
				for reach in range(1, STAKE_REACH + 1):
					var ground := from + step * reach
					if map.is_walkable(ground) and not PunyTerrain.is_wet(map.tile_at(ground)) and not map.portals.has(ground):
						var stake := ground * TILE + (STAKE_AT if side == 0 else Vector2i(TILE - STAKE_AT.x - String(ART["stake"][0]).length(), STAKE_AT.y))
						ropes.append({"from": stake + Vector2i(1, 1), "to": hull + CLEATS[side], "stake": stake})
						found = true
						break
				if found:
					break
	return out


## Whether `cell` is a pier's over the sea: a dock a river doesn't run under.
static func on_sea(grid: Dictionary, cell: Vector2i) -> bool:
	return grid.get(cell, "") == "dock" and PunyTerrain.ground_at(grid, cell) != PunyTerrain.ground_of("water")


## Where the pile on `side` (-1 west, 1 east) of the deck's cell `cell`
## stands: its top-left pixel, in the water beside the deck.
static func pile_at(cell: Vector2i, side: int) -> Vector2i:
	return Vector2i((cell.x + 1) * TILE if side > 0 else cell.x * TILE - PILE_SIZE.x, cell.y * TILE + PILE_AT)


## Open water beside a deck: wet, and no planks over it.
static func _open(grid: Dictionary, cell: Vector2i) -> bool:
	var tile: String = grid.get(cell, "")
	return PunyTerrain.is_wet(tile) and tile not in PunyTerrain.SPANS


## The boats afloat on `view`'s map (Hamlet's `moored` pieces), each where
## SettlementsLayer draws its hull.
static func boats_of(view: MapView) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for piece: Dictionary in view.hamlet.get("pieces", []):
		if piece["kind"] != "moored":
			continue
		var cell: Vector2i = piece["cell"]
		var wide := HamletArt.cells_wide(String(piece["art"]))
		out.append({"cell": cell, "wide": wide, "at": cell * TILE + Vector2i(SettlementsLayer.mooring(view.data.grid, cell, wide), TILE - HamletArt.size(String(piece["art"])).y - 1 + HamletArt.AFLOAT_SINK)})
	return out


# --- The layer ------------------------------------------------------------------

func plan(view: MapView, slices: Slicer) -> void:
	# A pier is a settlement's: the Reach's great map isn't read for one.
	if Hamlet.look_of(view.data.id) == "":
		return
	slices.add("plan_jetty", func() -> void:
		var laid := lay(view.data, boats_of(view))
		if laid["piles"].is_empty():
			return
		# A bollard stands on its cell of the head.
		for cell: Vector2i in laid["bollards"]:
			view.data.covered[cell] = true
		view.set_meta("jetty", laid))


func build(view: MapView, slices: Slicer) -> void:
	if not view.has_meta("jetty"):
		return
	var laid: Dictionary = view.get_meta("jetty")
	slices.add("decor_jetty", func() -> void:
		# The shade first, under the piles standing in it; gone with the sun.
		for part: Array in [["shade", Vector2i(SHADE_REACH.x, TILE), false], ["under", Vector2i(TILE, SHADE_REACH.y), true]]:
			var cells: Array[Vector2i] = laid[part[0]]
			for cell: Vector2i in cells:
				var begins := (cell + (Vector2i.LEFT if part[2] else Vector2i.UP)) not in cells
				var shade := _flat(view, shade_texture(part[1], part[2], begins), cell * TILE)
				view.day_glows.append(shade)
		for at: Vector2i in laid["piles"]:
			_flat(view, texture("pile"), at)
		for at: Vector2i in laid["legs"]:
			_flat(view, texture("leg"), at)
		for cell: Vector2i in laid["bollards"]:
			var bollard := Sprite2D.new()
			bollard.centered = false
			bollard.texture = texture("bollard")
			stand_on(view, bollard, cell, BOLLARD_AT)
			block(view, cell)
		for rope: Dictionary in laid["ropes"]:
			if rope.has("stake"):
				_flat(view, texture("stake"), rope["stake"])
			var from: Vector2i = rope["from"]
			var to: Vector2i = rope["to"]
			var line := Sprite2D.new()
			line.centered = false
			line.texture = rope_texture(to - from)
			# Over the boat it holds: sorted a pixel past the boat's own foot.
			var foot := (floori(to.y / float(TILE)) + 1) * TILE + 1
			line.position = Vector2(from.min(to)) - Vector2(0, foot)
			var root := Node2D.new()
			root.position = Vector2(0, foot)
			root.add_to_group("decor")
			root.add_child(line)
			view.actors.add_child(root))


## Piece `name` (ART) as a texture, drawn once a session.
static func texture(name: String) -> Texture2D:
	if not _textures.has(name):
		var rows: Array = ART[name]
		var image := Image.create(String(rows[0]).length(), rows.size(), false, Image.FORMAT_RGBA8)
		for y in rows.size():
			var row := String(rows[y])
			for x in row.length():
				if row[x] != ".":
					image.set_pixel(x, y, HamletArt.INKS[row[x]])
		_textures[name] = ImageTexture.create_from_image(image)
	return _textures[name]


## `drawn` lying flat on the ground at pixel `at`.
static func _flat(view: MapView, drawn: Texture2D, at: Vector2i) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.centered = false
	sprite.texture = drawn
	sprite.position = Vector2(at)
	sprite.add_to_group("decor")
	view.ground.add_child(sprite)
	return sprite


## The deck's shade on the water, `size` pixels: darkest by the deck (its
## west side, or its top `down`), gone at its far edge; where a run
## `begins`, coming in along the deck over SHADE_EASE pixels. Made once a
## look.
static func shade_texture(size: Vector2i, down: bool, begins := false) -> Texture2D:
	var key := [size, down, begins]
	if not _shades.has(key):
		var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
		for y in size.y:
			for x in size.x:
				var far := (y + 0.5) / size.y if down else (x + 0.5) / size.x
				var along := (x + 0.5 if down else y + 0.5) / SHADE_EASE
				image.set_pixel(x, y, Color(SHADE, SHADE_DEPTH * (1.0 - far) * (minf(along, 1.0) if begins else 1.0)))
		_shades[key] = ImageTexture.create_from_image(image)
	return _shades[key]


## A rope from one end to the other, `span` pixels apart (its picture's
## corners): slack, a pixel or two of sag, never a ruled line. Made once a
## span.
static func rope_texture(span: Vector2i) -> Texture2D:
	if not _ropes.has(span):
		var size := span.abs() + Vector2i.ONE
		var sag := clampi(size.x / 8, 1, 3)
		var image := Image.create(size.x, size.y + sag, false, Image.FORMAT_RGBA8)
		var from := Vector2i(0 if span.x >= 0 else size.x - 1, 0 if span.y >= 0 else size.y - 1)
		var steps := maxi(size.x, size.y) - 1
		for i in steps + 1:
			var t := i / float(maxi(steps, 1))
			var at := Vector2(from) + Vector2(span) * t + Vector2(0, sag * 4.0 * t * (1.0 - t))
			image.set_pixelv(Vector2i(at.round()), HamletArt.INKS[ROPE[1] if i % 3 == 2 else ROPE[0]])
		_ropes[span] = ImageTexture.create_from_image(image)
	return _ropes[span]


## What the harness reports (jetty=): piles 20 shade 9 bollards 2 ropes 3.
static func describe(view: MapView) -> String:
	if view == null or not view.has_meta("jetty"):
		return ""
	var laid: Dictionary = view.get_meta("jetty")
	return "piles %d shade %d bollards %d ropes %d" % [laid["piles"].size() + laid["legs"].size(), laid["shade"].size() + laid["under"].size(), laid["bollards"].size(), laid["ropes"].size()]
