class_name Seam
## areas: travel
## The lines between the Reach's maps (One Reach, PIX-269, steps 5 and 6).
## Tom found crossing a cut; the plane (ReachPlane) puts each map where its
## roads meet its neighbour's, and here is what joins two of them on screen:
## when the map past a road is drawn (Neighbours), when it is let go, where
## the hero lands across the line, what the ground looks like along it, and
## how often crossing saves. Pure: the drawing is MapView's, the walking the
## world's.
##
## Along a line both maps draw the same corner tiles, worked out from the
## cells on both sides: a road runs on into the road, a cliff stands in the
## sea. Each map draws the ground on past its edges (its pad, MapView
## .EDGE_PAD) as it lies there (KeptGround), the map beside it or the ridge
## (ReachPlane.RIDGE: rock, crowned, its cliffs standing in the sea where
## the sea meets it); where the other map is drawn its pad goes (but for
## its first corners' crowns, the other's own: crowns_over), and the
## forest that crowns a ridge stops where the rock under it meets something
## else across the line, so a cliff's rim faces open ground or the sea as it
## does inside a map.

## How near the hero must come to a road out, in cells either way, for the
## map past it to be drawn: about half a screen (at play zoom the world
## above the dock shows some 27 by 12 cells) and a few steps more, so a
## region (5 to 20 frames of 3 ms, PR #338) is drawn well before it shows.
const NEAR := Vector2i(20, 14)
## How far the hero walks from it before it's let go: a few seconds' walk
## past NEAR, so walking along the line doesn't draw and drop it again and
## again. It also stays while the view still shows any of it (Neighbours).
const FAR := Vector2i(30, 22)
## Crossing a line back and forth within this long saves once.
const SAVE_AGAIN_MS := 5000
## How many cells round a map its masks are laid with its neighbours'
## (the pad's four, and the region's soft edge reading two cells out). The
## ridge is never toned and holds no water.
const MASK_MARGIN := 6
## How far the ridge is drawn past what the camera may show, in cells.
const RIDGE_MARGIN := 16


## The roads out of `map` into the map beside it in the plane: [{"way" (a
## Ways.on way, kind "edge"), "to": the map's id, "offset": where that
## map's cell (0, 0) lies from this one's, in cells}]. None off the plane.
static func roads_out(map: MapData) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not ReachPlane.holds(map.id):
		return out
	for way: Dictionary in Ways.on(map):
		var to := String(way["to"].get("mapId", ""))
		if way["kind"] != "edge" or not ReachPlane.holds(to):
			continue
		out.append({"way": way, "to": to, "offset": ReachPlane.origin(to) - ReachPlane.origin(map.id)})
	return out


## Whether `cell` is within `reach` cells (each way) of any of `way`'s cells.
static func near(cell: Vector2i, way: Dictionary, reach: Vector2i) -> bool:
	for at: Vector2i in way["cells"]:
		if absi(cell.x - at.x) <= reach.x and absi(cell.y - at.y) <= reach.y:
			return true
	return false


## Across the line from `map_id`: the map of the plane that holds `cell`
## (a cell of `map_id`'s, off its edge) and its cell there, {"map", "cell"};
## {} while it's still `map_id`'s own or the ridge's.
static func across(map_id: String, cell: Vector2i) -> Dictionary:
	if not ReachPlane.holds(map_id) or Rect2i(Vector2i.ZERO, ReachPlane.size_of(map_id)).has_point(cell):
		return {}
	var there := ReachPlane.at(ReachPlane.to_plane(map_id, cell))
	return there if there.get("map", map_id) != map_id else {}


## Whether a handover at `now` (ms) saves, the last one that did at `last`:
## crossing back and forth within SAVE_AGAIN_MS saves once (the autosave
## catches up with the rest).
static func saves(now: int, last: int) -> bool:
	return now - last >= SAVE_AGAIN_MS


## A cell of the plane's terrain, for the ground along a line: `grids` (map
## id -> its grid as drawn) looked up where a map lies, any other map's as
## its file has it, the ridge elsewhere.
static func tile_at(cell: Vector2i, grids: Dictionary) -> String:
	var at := ReachPlane.at(cell)
	if at.is_empty():
		# The ridge, or the sea running on past a map's edge (PIX-309).
		return ReachPlane.tile(cell)
	if not grids.has(at["map"]):
		return ReachPlane.tile(cell)
	return String((grids[at["map"]] as Dictionary).get(at["cell"], ReachPlane.RIDGE))


## What `map_id`'s ground and crowns change to beside `other_id` (both
## drawn), in `map_id`'s dual cells (corner (x, y) of its cells; `pad` past
## its edges): {cell: [ground, crown, rim]}, -1 none (the rim: a cliff
## standing in the water or a road, PunyTerrain.rimmed). A corner on the line both
## maps share is worked out from the cells on both sides, its variant picked
## by where it lies in the plane so both draw the same; the pad's corners
## inside the other map go (crowns_over puts the first's crowns back); a
## corner inside the map near the line keeps its
## ground and has its crown worked out across the line. `grids`: map id ->
## its grid, for every map the line's corners touch (the ridge elsewhere);
## `kept`: `map_id`'s KeptGround; `burnt`: map id -> its burnt rock as it
## reads it (KeptGround.burnt_read, `_burns`), which grows no pines on either
## side of the line (PIX-308; PIX-332 found green pines along the Ash's
## lines). Only what differs from the kept ground.
static func stitch(map_id: String, other_id: String, grids: Dictionary, kept: KeptGround, pad: int, burnt := {}) -> Dictionary:
	var out := {}
	var origin := ReachPlane.origin(map_id)
	var size := ReachPlane.size_of(map_id)
	var other := ReachPlane.rect_of(other_id)
	# The other map's corners, its edges' included (a rect of corners is one
	# wider than its cells).
	var other_corners := Rect2i(other.position, other.size + Vector2i.ONE)
	var own_corners := Rect2i(Vector2i.ZERO, size + Vector2i.ONE)
	# The zone: the other map's corners, and one more round them for the
	# crowns of this map's edge cells (rock is crowned by its four
	# neighbours, so only a cell on the edge sees across); within this map's
	# drawn corners.
	var zone := Rect2i(other_corners.position - origin, other_corners.size).grow(1) \
		.intersection(Rect2i(-Vector2i.ONE * pad, size + Vector2i.ONE * (1 + 2 * pad)))
	if not zone.has_area():
		return out
	# The plane's cells round the zone, their ground and whether the forest
	# crowns them, looked up once.
	var window := Rect2i(zone.position + origin, zone.size).grow(3)
	var tiles := {}
	for y in range(window.position.y, window.end.y):
		for x in range(window.position.x, window.end.x):
			tiles[Vector2i(x, y)] = tile_at(Vector2i(x, y), grids)
	var terrain := {}
	var walled := {}
	for cell: Vector2i in tiles:
		terrain[cell] = PunyTerrain.ground_of(tiles[cell])
		var rock: bool = tiles[cell] == "mountain"
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if not rock:
				break
			rock = tiles.get(cell + step, ReachPlane.RIDGE) == "mountain"
		walled[cell] = rock
	# Its edge ragged as each map keeps it (PunyTerrain.crown_kept, PIX-309).
	var crowned := {}
	for cell: Vector2i in tiles:
		var deep := true
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			deep = deep and walled.get(cell + step, true)
		crowned[cell] = "trees" if walled[cell] and PunyTerrain.crown_kept(cell, deep) and not _burns(cell, map_id, burnt) else "air"
	var air := PunyTerrain.corner_tile(["air", "air", "air", "air"], 0)
	for y in range(zone.position.y, zone.end.y):
		for x in range(zone.position.x, zone.end.x):
			var cell := Vector2i(x, y)
			var plane := origin + cell
			var on_other := other_corners.has_point(plane)
			var own := own_corners.has_point(cell)
			var corner_tiles: Array
			if on_other and not own:
				corner_tiles = [-1, -1, -1]
			elif on_other:
				var rimmed := PunyTerrain.rimmed(_round(plane, terrain), hash(plane))
				corner_tiles = [rimmed[0], _crown(plane, crowned, hash(plane), air), rimmed[1]]
			elif own:
				corner_tiles = [kept.ground_at(cell), _crown(plane, crowned, hash(cell), air), kept.rim_at(cell)]
			else:
				continue
			if corner_tiles != [kept.ground_at(cell), kept.crown_at(cell), kept.rim_at(cell)]:
				out[cell] = corner_tiles
	return out


## `changes` (stitch, `map_id` beside `other_id`) with the crowns on the
## pad's first corners past the line as `other_id` draws them there
## (`theirs`, its stitch beside `map_id`, else `other_kept`), its ground and
## cliffs still gone. The crowns lean in the wind (region_tint's `canopy`)
## and the ground under them stands: the map drawn over the other ended its
## pines a fraction of a pixel inside its own ground's edge, and a thin line
## of its bare grass ran down the pines along the line, through their
## shadows too (PIX-587: the Reach's beside the Mirefen's). One corner on,
## over the other's very own, they cover it.
static func crowns_over(map_id: String, other_id: String, changes: Dictionary, theirs: Dictionary, other_kept: KeptGround) -> Dictionary:
	var out := changes.duplicate()
	var first := Rect2i(-Vector2i.ONE, ReachPlane.size_of(map_id) + Vector2i.ONE * 3)
	var shift := ReachPlane.origin(map_id) - ReachPlane.origin(other_id)
	for cell: Vector2i in changes:
		if first.has_point(cell) and changes[cell] == [-1, -1, -1]:
			var at := cell + shift
			out[cell] = [-1, theirs[at][1] if theirs.has(at) else other_kept.crown_at(at), -1]
	return out


## Whether the rock at plane cell `cell` burns: as the map holding it has it
## (`burnt`, map id -> its burnt rock as it reads it, past its lines too:
## KeptGround.burnt_read), the ridge between two maps as the map it takes
## after reads it (ReachPlane.between); a third map's rock where three meet,
## or the ridge round the plane, as the map of `burnt` nearest it reads it
## (the first by id of two as near). PIX-659: the ridge took `map_id`'s
## edge cell nearest it, so the two maps either side of the ridge between
## them each ruled their own edge's burn across it, and a third map's burnt
## rock, not in `burnt`, was read as green: a strip of pines under the
## Reach's dead trees where it meets Blackiron and the Mirefen. PIX-661:
## the ridge's own rock, which both maps bend as their own (AshLand
## .Burning._bands), not the edge cell it takes after.
static func _burns(cell: Vector2i, map_id: String, burnt: Dictionary) -> bool:
	var at := ReachPlane.at(cell)
	if at.is_empty():
		at = ReachPlane.between(cell)
		if not at.is_empty():
			at = {"map": at["map"], "cell": cell - ReachPlane.origin(at["map"])}
	if not at.is_empty() and burnt.has(at["map"]):
		return (burnt[at["map"]] as Dictionary).has(at["cell"])
	var by := map_id
	var nearest := -1
	var ids: Array = burnt.keys()
	ids.sort()
	for id: String in ids:
		var away := ReachPlane.away(id, cell)
		if nearest < 0 or away < nearest:
			by = id
			nearest = away
	return (burnt.get(by, {}) as Dictionary).has(cell - ReachPlane.origin(by))


## What `cells` holds at the four cells round plane corner `corner`, top
## left first, clockwise (the order Shade's corner tiles read them in).
static func _round(corner: Vector2i, cells: Dictionary) -> Array:
	return [cells[corner + Vector2i(-1, -1)], cells[corner + Vector2i(0, -1)], cells[corner], cells[corner + Vector2i(-1, 0)]]


## The forest's crown at plane corner `corner` (-1 bare): rock walled in by
## rock on all four sides crowned, the ridge counting as rock.
static func _crown(corner: Vector2i, crowned: Dictionary, pick: int, air: int) -> int:
	var tile := PunyTerrain.corner_tile(_round(corner, crowned), pick)
	return -1 if tile == air else tile


## `image` (a map's mask, a cell a pixel) laid MASK_MARGIN cells out past
## its edges, and every map of `beside` (map id -> its mask) laid where it
## lies from `map_id` in the plane: the masks a map reads beside its
## neighbours. Where no map lies is the ridge, untoned, dry: a region's tone
## fades at its edge as it does inside a map, the same on both sides of a
## line, and the sea's foam laps at the ridge's cliffs. `image` null: a map
## of `size` with nothing in it (its pines never toned). With `burnt` (map
## id -> its burnt rock as read, `_burns`) the rock of the ridge between two
## maps that burns is toned burnt rock, as a map's own (PIX-659: between
## Blackiron and the Mirefen it lay green under the burn, a lawn ruled
## along the row). With `files` (KeptGround.beside_image) the maps not drawn
## are toned as their files have them (_lay_files, PIX-660), and with
## `ridge` (KeptGround.ridge_image) the rest of the ridge as it lies
## (_lay_ridge, PIX-664: beside the Frostgate the Reach's burnt pad lay a
## lime lawn under its pines, and the Frostgate's snow stopped dead on its
## west line).
static func masks_beside(map_id: String, image: Image, beside: Dictionary, size := Vector2i.ZERO, burnt := {}, files: Image = null, ridge: Image = null) -> Image:
	var m := MASK_MARGIN
	if image != null:
		size = image.get_size()
	var format := image.get_format() if image != null else (beside.values()[0] as Image).get_format()
	var out := Image.create(size.x + 2 * m, size.y + 2 * m, false, format)
	if image != null:
		out.blit_rect(image, Rect2i(Vector2i.ZERO, size), Vector2i(m, m))
	if files != null:
		_lay_files(out, map_id, files)
	for other_id: String in beside:
		var other: Image = beside[other_id]
		var at := ReachPlane.origin(other_id) - ReachPlane.origin(map_id) + Vector2i(m, m)
		var rect := Rect2i(at, other.get_size()).intersection(Rect2i(Vector2i.ZERO, out.get_size()))
		if rect.has_area():
			out.blit_rect(other, Rect2i(rect.position - at, rect.size), rect.position)
	if burnt.values().any(func(cells: Dictionary) -> bool: return not cells.is_empty()):
		var first := ReachPlane.origin(map_id) - Vector2i(m, m)
		var tone := Color(PunyTerrain.TINTS["burnt_rock"], PunyTerrain.KIND_TONE)
		# Only the ridges' cells under the mask: asking every pixel cost each
		# map's lay about a millisecond (PIX-659's review).
		for gap: Dictionary in ReachPlane.gaps():
			var between := (gap["rect"] as Rect2i).intersection(Rect2i(first, out.get_size()))
			for y in range(between.position.y, between.end.y):
				for x in range(between.position.x, between.end.x):
					if _burns(Vector2i(x, y), map_id, burnt):
						out.set_pixel(x - first.x, y - first.y, tone)
	_lay_ridge(out, ridge)
	return out


## A map's mask (`image`, a cell a pixel) with no map beside it, laid out
## MASK_MARGIN cells past its edges as masks_beside lays it (MapView
## .own_masks): its edge carried on, as the shader's clamped read of the
## map's own had it, and the cells of `burnt` there (rock that burns as the
## map's crowns read it, KeptGround.burnt_past) toned burnt rock (PIX-659's
## review: from inside Blackiron the ridge's burnt cells lay as a lawn).
## With `files` (KeptGround.beside_image) the cells of the maps beside
## `map_id` there are toned as their files have them (_lay_files), and with
## `ridge` (KeptGround.ridge_image) the ridge's as it lies (_lay_ridge).
static func masks_alone(image: Image, burnt := {}, map_id := "", files: Image = null, ridge: Image = null) -> Image:
	var m := MASK_MARGIN
	var size := image.get_size()
	var out := Image.create(size.x + 2 * m, size.y + 2 * m, false, image.get_format())
	out.blit_rect(image, Rect2i(Vector2i.ZERO, size), Vector2i(m, m))
	for k in m:
		out.blit_rect(image, Rect2i(0, 0, size.x, 1), Vector2i(m, k))
		out.blit_rect(image, Rect2i(0, size.y - 1, size.x, 1), Vector2i(m, m + size.y + k))
	var column := Rect2i(0, 0, 1, out.get_height())
	var left := out.get_region(Rect2i(m, 0, 1, out.get_height()))
	var right := out.get_region(Rect2i(m + size.x - 1, 0, 1, out.get_height()))
	for k in m:
		out.blit_rect(left, column, Vector2i(k, 0))
		out.blit_rect(right, column, Vector2i(m + size.x + k, 0))
	if files != null:
		_lay_files(out, map_id, files)
	var tone := Color(PunyTerrain.TINTS["burnt_rock"], PunyTerrain.KIND_TONE)
	var laid := Rect2i(Vector2i.ZERO, out.get_size())
	for cell: Vector2i in burnt:
		if laid.has_point(cell + Vector2i(m, m)):
			out.set_pixelv(cell + Vector2i(m, m), tone)
	_lay_ridge(out, ridge)
	return out


## The ridge's cells under a map's masks laid out (`out`) toned as `ridge`
## has them (KeptGround.ridge_image, laid out the same: a whole tone where it
## tones one, nothing elsewhere), over what was laid there.
static func _lay_ridge(out: Image, ridge: Image) -> void:
	if ridge != null:
		out.blend_rect(ridge, Rect2i(Vector2i.ZERO, ridge.get_size()), Vector2i.ZERO)


## The cells of the maps of the plane beside `map_id` under its mask laid
## out (`out`, MASK_MARGIN past its edges) as `files` holds them, laid out
## the same (KeptGround.beside_image: as their files tone them). A map not
## drawn beside it left its edge carried on there, or nothing: from inside
## the Mirefen, Blackiron's ash past its north edge lay a lime lawn (PIX-660).
static func _lay_files(out: Image, map_id: String, files: Image) -> void:
	var first := ReachPlane.origin(map_id) - Vector2i(MASK_MARGIN, MASK_MARGIN)
	for other: String in ReachPlane.maps():
		var rect := ReachPlane.rect_of(other).intersection(Rect2i(first, out.get_size()))
		if other != map_id and rect.has_area():
			out.blit_rect(files, Rect2i(rect.position - first, rect.size), rect.position - first)


## The water of every map in `maps` (map id -> its water mask) laid out in
## the plane over the cells they cover together: {"image", "origin" (the
## plane cell at its first pixel)}, for the reflections.
static func water_beside(maps: Dictionary) -> Dictionary:
	var bounds := Rect2i()
	for map_id: String in maps:
		var rect := ReachPlane.rect_of(map_id)
		bounds = rect if not bounds.has_area() else bounds.merge(rect)
	var out := Image.create(maxi(1, bounds.size.x), maxi(1, bounds.size.y), false, Image.FORMAT_RGBA8)
	for map_id: String in maps:
		var image: Image = maps[map_id]
		out.blit_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), ReachPlane.origin(map_id) - bounds.position)
	return {"image": out, "origin": bounds.position}


## The cells the camera may show round `maps` (map ids): every one of them,
## as one rect of the plane.
static func bounds_of(maps: Array) -> Rect2i:
	var bounds := Rect2i()
	for map_id: String in maps:
		var rect := ReachPlane.rect_of(map_id)
		bounds = rect if not bounds.has_area() else bounds.merge(rect)
	return bounds


## The ridge's tile (ridge_texture), this many cells a side (at play zoom
## the screen shows some 27 cells across: a tree comes again once at most),
## and the woods' look over it (Woods.LOOKS): green, and under the snow off a
## snowfield the Frostgate's own (PIX-664: past its pad the ridge was a green
## and autumn wood under its falling snow), on Shade's rock and crowns toned
## as the snow tones them (region_tint's tone, MapView.TONE).
const RIDGE_CELLS := 24
const RIDGE_LOOK := "green"
const RIDGE_SNOWY := Woods.SNOWY
const RIDGE_LOOKS: Array[String] = [RIDGE_LOOK, RIDGE_SNOWY]
## Its units (ridge_unit): the sheets read, then for each look the rock and
## its crowns a row each, the trees a row each, then its texture.
const RIDGE_LOOK_UNITS := 2 * RIDGE_CELLS + 1
const RIDGE_UNITS := 1 + RIDGE_LOOK_UNITS * 2
## Where the Medieval Age's trees lie on its sheet (Woods.TALL, SMALL, BIG).
const RIDGE_TREES := Rect2i(256, 0, 144, 240)
## How much the snow tones the rock and the crowns under it.
const RIDGE_TONE := 0.85

static var _ridges := {}
static var _ridge_image: Image
static var _ridge_rock: Image
static var _ridge_trees: Image
static var _ridge_toned := {}
static var _ridge_next := 0


## The ridge between the maps in `look` (RIDGE_LOOKS), as drawn where the
## camera may look past them and no map lies, or where a map lies not drawn:
## Shade's cliffs under a forest's crowns, RIDGE_CELLS square, tiled, under
## the woods as a rim grows them (Woods.RIDGE: two trees a cell, mixed kinds
## and sizes, back to front, wrapped so the tiles meet unseen; PIX-663: four
## cells of the crowns alone tiled were Shade's one pine in a ruled grid, the
## Frostgate's west edge a block of it the screen's height). Neighbours lays
## it from the plane's cell (0, 0), on the cells' grid as MapView's rim
## woods, the snowy one over the green where the snow lies (PunyTerrain
## .snow_mask). Worked out a unit at a time (ridge_unit), or what's left of
## it at once here.
static func ridge_texture(look := RIDGE_LOOK) -> ImageTexture:
	while _ridge_next < RIDGE_UNITS:
		ridge_unit(_ridge_next)
	return _ridges[look]


## The ridge's `i`-th unit (Neighbours.plane_units; each runs once, in
## order): Shade's two sheets read back off the graphics card (the Medieval
## Age's cut to its trees at once); then for each look a row of rock under
## the crowns, a row of trees (a row of 24 cells was 0.3 ms on the desktop
## under load), then the top rows' crowns wrapped onto the bottom and the
## texture made; the sheets let go after the last.
static func ridge_unit(i: int) -> void:
	if i != _ridge_next:
		return
	_ridge_next += 1
	var side := RIDGE_CELLS * PunyTerrain.TILE
	if i == 0:
		_ridge_rock = (load(PunyTerrain.SHEET) as Texture2D).get_image()
		_ridge_rock.convert(Image.FORMAT_RGBA8)
		_ridge_trees = (load(Woods.SHEET) as Texture2D).get_image().get_region(RIDGE_TREES)
		_ridge_trees.convert(Image.FORMAT_RGBA8)
		return
	var look: String = RIDGE_LOOKS[(i - 1) / RIDGE_LOOK_UNITS]
	var j := (i - 1) % RIDGE_LOOK_UNITS
	if j < RIDGE_CELLS:
		if j == 0:
			_ridge_image = Image.create(side, side, false, Image.FORMAT_RGBA8)
		for x in RIDGE_CELLS:
			var pick := hash(Vector2i(x, j))
			var at := Vector2i(x, j) * PunyTerrain.TILE
			var rock := PunyTerrain.corner_tile(["cliff", "cliff", "cliff", "cliff"], pick)
			var crown := PunyTerrain.corner_tile(["trees", "trees", "trees", "trees"], pick)
			if look == RIDGE_SNOWY:
				var tile := Rect2i(0, 0, PunyTerrain.TILE, PunyTerrain.TILE)
				_ridge_image.blit_rect(_snowed(rock), tile, at)
				_ridge_image.blend_rect(_snowed(crown), tile, at)
			else:
				_ridge_image.blit_rect(_ridge_rock, Rect2i(PunyTerrain.region(rock)), at)
				_ridge_image.blend_rect(_ridge_rock, Rect2i(PunyTerrain.region(crown)), at)
	elif j < 2 * RIDGE_CELLS:
		var y := j - RIDGE_CELLS
		if y == 0:
			# A foot past the tile's bottom shows at its top, behind.
			_ridge_row(RIDGE_CELLS - 1, -side, look)
		_ridge_row(y, 0, look)
	else:
		# A crown over the tile's top shows at its bottom, in front.
		for y in 2:
			_ridge_row(y, side, look)
		_ridges[look] = ImageTexture.create_from_image(_ridge_image)
		_ridge_image = null
		if i == RIDGE_UNITS - 1:
			_ridge_rock = null
			_ridge_trees = null
			_ridge_toned = {}


## Shade's tile `tile_id` under the snow, as region_tint tones it: each
## pixel toward its luma in the snow's hue, RIDGE_TONE of the way. Kept.
static func _snowed(tile_id: int) -> Image:
	if not _ridge_toned.has(tile_id):
		var image := _ridge_rock.get_region(Rect2i(PunyTerrain.region(tile_id)))
		var snow: Color = PunyTerrain.TINTS["snow"]
		for y in image.get_height():
			for x in image.get_width():
				var c := image.get_pixel(x, y)
				var luma := c.r * 0.299 + c.g * 0.587 + c.b * 0.114
				var toned := Color(snow.r * luma * 2.0, snow.g * luma * 2.0, snow.b * luma * 2.0)
				image.set_pixel(x, y, Color(lerpf(c.r, toned.r, RIDGE_TONE), lerpf(c.g, toned.g, RIDGE_TONE), lerpf(c.b, toned.b, RIDGE_TONE), c.a))
		_ridge_toned[tile_id] = image
	return _ridge_toned[tile_id]


## Row `y` of the ridge's trees in `look`, back to front, `down` pixels
## lower, each also a tile's width either side where it overhangs. On the
## ground's dual grid the tile lies half a cell up and left of the cells
## (Neighbours), so the trees stand half a cell down and right in it, on the
## cells' own grid.
static func _ridge_row(y: int, down: int, look: String) -> void:
	var side := RIDGE_CELLS * PunyTerrain.TILE
	var trees: Array[Dictionary] = []
	for x in RIDGE_CELLS:
		var cell := Vector2i(x, y)
		for piece: Dictionary in Woods.pieces(Woods.RIDGE, cell, Woods.ridge_choice(cell), look):
			piece["foot"] = Vector2(cell * PunyTerrain.TILE) + (piece["foot"] as Vector2) + Vector2.ONE * PunyTerrain.TILE / 2.0
			trees.append(piece)
	trees.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return (a["foot"] as Vector2).y < (b["foot"] as Vector2).y)
	for piece: Dictionary in trees:
		var rect := Rect2i(piece["rect"] as Rect2)
		var at := Vector2i((piece["foot"] as Vector2) - Vector2(rect.size.x / 2.0, rect.size.y)) + Vector2i(0, down)
		var from := Rect2i(rect.position - RIDGE_TREES.position, rect.size)
		_ridge_image.blend_rect(_ridge_trees, from, at)
		if at.x < 0:
			_ridge_image.blend_rect(_ridge_trees, from, at + Vector2i(side, 0))
		elif at.x + rect.size.x > side:
			_ridge_image.blend_rect(_ridge_trees, from, at - Vector2i(side, 0))
