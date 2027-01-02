class_name KeptGround
extends RefCounted
## areas: town rooms travel +town-age*
## A map's ground as its first visit this session worked it out (One Reach,
## PIX-269, step 4): Shade's corner tiles on the dual grid, the forest's
## crowns on the ridges, the region tint and the water masks the shaders
## read, and where the map's wild patches may grow. Working those out was
## most of what entering a map cost (the Ashenreach's 60 ms of 110, the
## crowns alone 33), and none of it changes while the map doesn't: coming
## back takes it from here, and the tiles go down in one call from the
## layers the first visit filled.
## Step 5 draws the map beside the hero from the same kept rows, and works
## them out ahead a few rows a frame (`working`, on a Slicer): a cold
## Ashenreach is some sixty frames of 3 ms in the browser (PR #338), so the
## seven maps under the Reach's sky are worked out early in the session,
## long before the hero reaches an edge. The props, the village past its gate and
## the field's blocking scatter, the slow parts of planning a map, are kept
## the same way (props, skyline, solid), and so are its woods, the slowest
## part of drawing one (woods: the Deepwood's 25 ms of 33, PIX-360).
## One per drawing of a map (a village that has grown since works its own
## out again and replaces it), a tile to an int: everything kept for the
## whole Reach, the village and its six regions is about a megabyte.

## The dual grid's first corner (`-pad`, `-pad`) and how many corners a row
## holds: corner i is `corner + Vector2i(i % width, i / width)`.
var corner := Vector2i.ZERO
var width := 0
## Shade's tile at each corner, row by row, the cliff standing on it where
## one stands in water, sand or a road (PunyTerrain.rimmed) and the crowns'
## (-1 where none).
var ground := PackedInt32Array()
var rims := PackedInt32Array()
var crowns := PackedInt32Array()
## The corners water is drawn at, or its bank or beach (corner -> true): a
## cell round every wet one.
var wet := {}
## The masks the map reads with no map beside it (GroundLayer.own_masks). On
## the plane they are laid `mask_margin` cells past its edges, as beside a
## map (Seam.masks_alone), so the burnt rock there is toned (PIX-659's
## review); off it they are the map's own (`mask_margin` 0).
var tint_map: ImageTexture
var water_map: ImageTexture
var mask_margin := 0
## Whether the tint mask holds snow, so the ground frays its edge
## (PunyTerrain.holds_snow, region_tint's `snow_edge`, PIX-681).
var snowy := false
## The masks' pixels, a cell each: a map drawn beside another reads the
## other's beside its own across the line (MapView.lay_masks).
var tint_image: Image
var water_image: Image
## The shape of the country roads' ends and turns (RoadShape, PIX-404), a
## cell a texel from cell (-RoadShape.RING, -RoadShape.RING); null on the
## village's map, whose streets keep their cells' shape.
var road_image: Image
var road_map: ImageTexture
## Where the sand meets the grass (SandShape, PIX-551), laid out as the
## road's; null but on SandShape.MAPS.
var sand_map: ImageTexture
## What the land does to the grass round it (Meadow: tall by the trees,
## short by a road), from cell (-`_ring`, -`_ring`): its image while it's
## worked out, then its texture alone.
var meadow_image: Image
## The rock that walls the map (red, cliffs.gdshaderinc) and the sea (green,
## sea.gdshaderinc), a cell a texel from cell (-`_ring`, -`_ring`).
var rock_image: Image
## How deep that sea lies, 0 to 1, on the same cells, BED_FINE texels each;
## null on a map with none.
var bed_image: Image
const BED_FINE := 2
var _rocky := false
var _salty := false
## Whether the region tones the pines on its ridges too (PIX-169: under
## snow), so a map beside it tones its own along the line alike.
var crowns_toned := false
## The tone the crowns take, a cell a texel (null where they keep their
## green): the region's (crowns_toned), or the snow a few cells past a
## snowfield's edge (PIX-309, PunyTerrain.snow_image), or the fire's on the
## mountain road (Woods.fire_image).
var crown_image: Image
var crown_map: ImageTexture
## How much of each cell the forest covers (Woods.shade_rows), for the
## ground darker under its canopy (PIX-309); null on a map with none.
var shade_image: Image
var shade_map: ImageTexture
var _shaded := 0
## The open ground's small things (Scatter.detail: cell -> GroundDetail's
## tile), PIX-305.
var details := {}
## The rock by the ash that burns (AshLand.burnt, PIX-308): cell -> true.
## No pines crown it; dead trees stand on it (MapView).
var burnt := {}
## The same with, on the Reach's plane, the rock ACROSS cells past the map's
## lines that burns as it reads it (AshLand.Burning.past, PIX-659): what its
## pad's crowns and the lines (Seam) read.
var burnt_read := {}
## Its pad's cells past its edges on the plane that burn as its crowns read
## them (_crowned_rows): what its own masks tone (Seam.masks_alone).
var burnt_past := {}
## On the plane, its tint mask laid out as its masks are (Seam.MASK_MARGIN
## past its edges) with only the maps beside it there, as their files tone
## them (_beside_row; not their fringe or spill): what its masks read where
## those maps aren't drawn (Seam._lay_files, PIX-660).
var beside_image: Image
## And the ridge's cells there, no map's and not the ridge between two
## (Seam's own), toned as they lie (_beside_row): under the snow off a
## snowfield (PunyTerrain.snows_at), else burnt rock where it reads them
## burnt (PIX-664: beside the Frostgate the Reach's burnt pad lay a flat lime
## lawn under its pines, and the Frostgate's snow stopped on its west line,
## ruled down the screen); and the snow alone, for its crowns, with the
## crowns of the maps beside as each tones its own (its region's, or under
## the snow). What its masks lay over the ridge, alone and beside a map
## (Seam.masks_alone, masks_beside).
var ridge_image: Image
var ridge_snow_image: Image
## The cells the forest crowns, on the map and past it as far as its pad's
## crowns are drawn (half a cell past EDGE_PAD on the dual grid), row by row
## (_crowned_rows): what the rims' woods stand over (WoodsLayer._decor_rims,
## PIX-663: the crowns alone are Shade's one pine in a ruled grid).
var crowned: Array[Vector2i] = []
## The layers as the first visit filled them (TileMapLayer.tile_map_data).
var ground_cells := PackedByteArray()
var water_cells := PackedByteArray()
var rim_cells := PackedByteArray()
var crown_cells := PackedByteArray()
## What it was worked out from: the ground as drawn, the grid, the regions.
var _fingerprint := 0
## While it's worked out: the map, its ground as drawn, how far past its
## edges; the cells its corners read, its own and a ring round it `_ring`
## deep (`_across` a row, from (-_ring, -_ring)): each one's tile, ground
## terrain and whether the forest crowns it (kept: crowned_at); and each
## column's water above the row reached.
var _data: MapData
var _look: Dictionary
var _village := {}
var _pad := 0
var _ring := 0
var _across := 0
var _tiles := PackedStringArray()
var _terrain := PackedStringArray()
var _crowned := PackedByteArray()
var _above := PackedInt32Array()
## Whether the map lies in the Reach's plane: past its edges lies the map
## beside it there, or the ridge's rock (PIX-269). A map off the plane (the
## village, a cave) carries its own edge on past it.
var _plane := false
var _origin := Vector2i.ZERO

## How many rows of cells, or of corners, one slice works out; the water's
## a row at a time, inland water's depth and banks being the dearest rows
## (PIX-306: a river's row is about a third of a millisecond).
const ROWS_A_SLICE := 4
const WATER_ROWS_A_SLICE := 1
## How many corners on end the rock's back rim (Shade's 109: rock in a
## corner's two lower cells, open ground in its two upper) runs straight
## before it reads as a ruled line (_ruled_rims, PIX-680).
const RULED_RIM := 5
## How many cells past its half cell the far woods come in over a pad
## (_wooded_past, PIX-685).
const WOODED_IN := 2
## A cell and the four round it (crowns_on).
const SIDES: Array[Vector2i] = [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]

## A drawing of a map (its id and variant) -> its KeptGround.
static var _kept := {}
## The same drawing -> where its patches may grow (Gathering.decks), and
## what that was worked out from.
static var _decks := {}
## The same drawing -> its props, its village past the gate, its blocking
## scatter and the packs' camps: {"fingerprint", "value"} each (props,
## skyline, solid, camps).
static var _props := {}
static var _skylines := {}
static var _solids := {}
static var _camps := {}
## Plane cell -> whether the forest crowns it (crowns_on): the maps' files
## never change.
static var _crowns_on := {}


## `data`'s ground as drawn (`look`: the village drawn in past its gate on the
## overworld), `pad` corners on past its edges: kept, or worked out now.
static func of(data: MapData, look: Dictionary, pad: int) -> KeptGround:
	var kept := kept_for(data, look, pad)
	if kept != null:
		return kept
	var slices := Slicer.new()
	kept = working(data, look, pad, slices)
	slices.finish()
	return kept


## The same, kept already; null when it isn't (or was worked out from a
## different drawing).
static func kept_for(data: MapData, look: Dictionary, pad: int) -> KeptGround:
	var kept: KeptGround = _kept.get(data.id + data.variant)
	if kept != null and kept._fingerprint == _fingerprint_of(data, look, pad):
		return kept
	return null


## The same, kept already, or worked out by `slices` a few rows at a time
## (kept once its last slice has run; the ground isn't whole before).
static func working(data: MapData, look: Dictionary, pad: int, slices: Slicer) -> KeptGround:
	var kept := kept_for(data, look, pad)
	if kept != null:
		return kept
	kept = KeptGround.new()
	kept._fingerprint = _fingerprint_of(data, look, pad)
	kept._data = data
	kept._look = look
	kept._village = skyline(data) if data.id in PunyTerrain.SKYLINE_MAPS else {}
	kept._pad = pad
	kept.corner = Vector2i(-pad, -pad)
	kept.width = data.size.x + 1 + 2 * pad
	var corner_rows := data.size.y + 1 + 2 * pad
	# The corners read the cells one past the pad; whether the forest crowns
	# those reads one more, and whether they lie deep in the rock (its
	# ragged edge, PIX-309) one more again.
	kept._ring = pad + 3
	kept._across = data.size.x + 2 * kept._ring
	var ring_rows := data.size.y + 2 * kept._ring
	kept._plane = ReachPlane.holds(data.id)
	kept._origin = ReachPlane.origin(data.id) if kept._plane else Vector2i.ZERO
	kept.crowns_toned = PunyTerrain.region_toned(data.regions)
	kept._tiles.resize(kept._across * ring_rows)
	kept._terrain.resize(kept._across * ring_rows)
	kept._crowned.resize(kept._across * ring_rows)
	kept.ground.resize(kept.width * corner_rows)
	kept.rims.resize(kept.width * corner_rows)
	kept.crowns.resize(kept.width * corner_rows)
	kept.tint_image = Image.create(data.size.x, data.size.y, false, Image.FORMAT_RGBA8)
	kept.tint_image.fill(Color(0, 0, 0, 0))
	kept.water_image = Image.create(data.size.x, data.size.y, false, Image.FORMAT_RGBA8)
	kept._above.resize(data.size.x)
	var cell_slices := ceili(data.size.y / float(ROWS_A_SLICE))
	var ring_slices := ceili(ring_rows / float(ROWS_A_SLICE))
	# The rock that burns, before the crowns and the tint read it (PIX-308):
	# its edge a few rows a slice, then spread through the rock a few
	# hundred cells a slice (each held back at most HELD_BACK turns, so at most
	# that many times every cell of the map's, often far fewer).
	# On the plane it is read a few cells across the map's lines too
	# (AshLand.ACROSS, PIX-602), so those rows and cells are worked out as well.
	var burning := AshLand.Burning.new(look, data.size, data.regions, data.id)
	var burn_size := data.size + Vector2i.ONE * 2 * burning.across
	slices.add_each("kept_burnt", ceili(burn_size.y / float(ROWS_A_SLICE)), func(i: int) -> void:
		burning.rows(i * ROWS_A_SLICE - burning.across, (i + 1) * ROWS_A_SLICE - burning.across))
	slices.add_each("kept_burnt_spread", ceili(burn_size.x * burn_size.y * AshLand.HELD_BACK / float(AshLand.SPREAD_A_SLICE)), func(_i: int) -> void:
		burning.spread(AshLand.SPREAD_A_SLICE)
		kept.burnt = burning.out)
	# Its line with the green bent and frayed, once it has spread (PIX-636),
	# a unit each (PIX-661: bent round the ridge between two maps too, the
	# two were a millisecond on the desktop).
	slices.add_each("kept_burnt_bend", 1, func(_i: int) -> void: burning.bend())
	slices.add_each("kept_burnt_fray", 1, func(_i: int) -> void:
		burning.fray()
		kept.burnt_read = burning.out.merged(burning.past))
	slices.add_each("kept_terrain", cell_slices, func(i: int) -> void: kept._terrain_rows(i * ROWS_A_SLICE))
	slices.add_each("kept_ring", ring_slices, func(i: int) -> void: kept._ring_rows(i * ROWS_A_SLICE - kept._ring))
	slices.add_each("kept_crowned", ring_slices, func(i: int) -> void: kept._crowned_rows(i * ROWS_A_SLICE - kept._ring))
	slices.add_each("kept_corners", ceili(corner_rows / float(ROWS_A_SLICE)), func(i: int) -> void: kept._corner_rows(i * ROWS_A_SLICE - pad))
	kept.rock_image = Image.create(kept._across, ring_rows, false, Image.FORMAT_RG8)
	kept.bed_image = Image.create(kept._across, ring_rows, false, Image.FORMAT_R8)
	slices.add_each("kept_rock", ring_slices, func(i: int) -> void: kept._rock_rows(i * ROWS_A_SLICE - kept._ring))
	slices.add("kept_sea_bed", kept._sea_bed)
	slices.add_each("kept_tint", cell_slices, func(i: int) -> void:
		PunyTerrain.tint_rows(kept.tint_image, look, data.regions, i * ROWS_A_SLICE, mini((i + 1) * ROWS_A_SLICE, data.size.y), kept.burnt, data.id))
	slices.add_each("kept_tint_fringe", cell_slices, func(i: int) -> void:
		PunyTerrain.tint_fringe_rows(kept.tint_image, look, i * ROWS_A_SLICE, mini((i + 1) * ROWS_A_SLICE, data.size.y)))
	slices.add_each("kept_tint_spill", 2, func(_ring: int) -> void: PunyTerrain.tint_spill(kept.tint_image, look))
	slices.add_each("kept_water", ceili(data.size.y / float(WATER_ROWS_A_SLICE)), func(i: int) -> void:
		PunyTerrain.water_rows(kept.water_image, look, i * WATER_ROWS_A_SLICE, mini((i + 1) * WATER_ROWS_A_SLICE, data.size.y), kept._above, data.id, data.shallows))
	kept.meadow_image = Meadow.blank(Vector2i(kept._across, ring_rows))
	slices.add_each("kept_meadow", ring_slices, func(i: int) -> void: kept._meadow_rows(i * ROWS_A_SLICE - kept._ring))
	slices.add("kept_meadow_ease", func() -> void:
		Meadow.tread_camps(kept.meadow_image, data.id, kept._ring)
		Meadow.ease_out(kept.meadow_image))
	slices.add_each("kept_meadow_trails", Meadow.TRAILS.get(data.id, []).size(), func(i: int) -> void: Meadow.wear(kept.meadow_image, data.id, i, kept._ring))
	slices.add_each("kept_detail", cell_slices, func(i: int) -> void: kept._detail_rows(i * ROWS_A_SLICE))
	# The edges of its roads and streets (PIX-404).
	var shaping := RoadShape.new(look, kept._beyond, data.size, RoadShape.WANDERS.has(data.id), kept._village.get("block", Rect2i()))
	slices.add_each("kept_roads", ceili(shaping.read_count() / float(ROWS_A_SLICE)), func(i: int) -> void:
		shaping.read_rows(i * ROWS_A_SLICE, (i + 1) * ROWS_A_SLICE))
	slices.add_each("kept_road_shape", ceili(shaping.draw_count() / float(ROWS_A_SLICE)), func(i: int) -> void:
		shaping.draw_rows(i * ROWS_A_SLICE, (i + 1) * ROWS_A_SLICE)
		kept.road_image = shaping.image)
	# Saltmere's sand against its grass (PIX-551), a few rows a slice too.
	var sanding: SandShape = SandShape.new(look, kept._beyond_read, data.size) if data.id in SandShape.MAPS else null
	if sanding != null:
		slices.add_each("kept_sand", ceili(sanding.read_count() / float(ROWS_A_SLICE)), func(i: int) -> void:
			sanding.read_rows(i * ROWS_A_SLICE, (i + 1) * ROWS_A_SLICE))
		slices.add_each("kept_sand_shape", ceili(sanding.draw_count() / float(ROWS_A_SLICE)), func(i: int) -> void:
			sanding.draw_rows(i * ROWS_A_SLICE, (i + 1) * ROWS_A_SLICE))
	# The ground under the forest, darker (PIX-309).
	slices.add_each("kept_shade", cell_slices, func(i: int) -> void:
		if kept.shade_image == null:
			kept.shade_image = Image.create(data.size.x, data.size.y, false, Image.FORMAT_RGBA8)
		kept._shaded += Woods.shade_rows(kept.shade_image, look, i * ROWS_A_SLICE, (i + 1) * ROWS_A_SLICE))
	# The maps beside it as their files tone them, a row a slice (a cell is
	# some 4 us: PIX-660).
	if kept._plane:
		var laid := data.size + Vector2i.ONE * 2 * Seam.MASK_MARGIN
		kept.beside_image = Image.create(laid.x, laid.y, false, Image.FORMAT_RGBA8)
		kept.ridge_image = Image.create(laid.x, laid.y, false, Image.FORMAT_RGBA8)
		kept.ridge_snow_image = Image.create(laid.x, laid.y, false, Image.FORMAT_RGBA8)
		slices.add_each("kept_beside", laid.y, func(i: int) -> void: kept._beside_row(i - Seam.MASK_MARGIN))
	slices.add("kept_masks", func() -> void:
		kept.mask_margin = Seam.MASK_MARGIN if kept._plane else 0
		kept.snowy = PunyTerrain.holds_snow(data.id, data.grid, data.regions, kept.mask_margin)
		kept.tint_map = kept._own(kept.tint_image, kept.burnt_past, kept.beside_image, kept.ridge_image)
		kept.water_map = kept._own(kept.water_image)
		# The pines whiten under snow (PIX-169), and a few cells past a
		# snowfield's edge too (PIX-309, PunyTerrain.snow_image), the ridge's
		# round it as well (PIX-664).
		kept.crown_image = kept.tint_image if kept.crowns_toned else PunyTerrain.snow_image(data.id, data.size)
		if kept.crown_image == null and kept.ridge_snow_image != null and not kept.ridge_snow_image.is_invisible():
			kept.crown_image = Image.create(data.size.x, data.size.y, false, Image.FORMAT_RGBA8)
		kept.crown_map = kept.tint_map if kept.crowns_toned else (null if kept.crown_image == null else kept._own(kept.crown_image, {}, null, kept.ridge_snow_image))
		if data.id == Woods.SINGED_MAP:
			kept.crown_image = Woods.fire_image(data.size)
			kept.crown_map = kept._own(kept.crown_image)
		kept.shade_map = ImageTexture.create_from_image(kept.shade_image) if kept._shaded > 0 else null
		kept.road_map = ImageTexture.create_from_image(kept.road_image) if kept.road_image != null else null
		kept.sand_map = ImageTexture.create_from_image(sanding.image) if sanding != null else null
		# Done: kept, and what it was worked out from let go.
		kept._data = null
		kept._look = {}
		kept._village = {}
		kept._tiles = PackedStringArray()
		kept._terrain = PackedStringArray()
		_kept[data.id + data.variant] = kept)
	return kept


## Mask `image` as the map reads it alone: laid past its edges on the plane
## (`mask_margin`, Seam.masks_alone, `burnt` toned there, the maps beside it
## as `files` has them and the ridge as `ridge`), else as it is.
func _own(image: Image, burnt := {}, files: Image = null, ridge: Image = null) -> ImageTexture:
	return ImageTexture.create_from_image(Seam.masks_alone(image, burnt, _data.id, files, ridge) if _plane else image)


## Row `y` (from -Seam.MASK_MARGIN) of beside_image: the cells of the maps
## beside it toned as their files have them, their rock burnt as it reads it;
## of ridge_image, the ridge's cells toned as they lie; and of
## ridge_snow_image, the crowns' tone over both.
func _beside_row(y: int) -> void:
	var m := Seam.MASK_MARGIN
	for x in range(-m, _data.size.x + m):
		var plane := _origin + Vector2i(x, y)
		var there := ReachPlane.at(plane)
		if there.is_empty():
			if PunyTerrain.snows_at(plane):
				var snow := Color(PunyTerrain.TINTS["snow"], PunyTerrain.KIND_TONE)
				ridge_image.set_pixel(x + m, y + m, snow)
				ridge_snow_image.set_pixel(x + m, y + m, snow)
			elif burnt_read.has(Vector2i(x, y)) and ReachPlane.between(plane).is_empty():
				ridge_image.set_pixel(x + m, y + m, Color(PunyTerrain.TINTS["burnt_rock"], PunyTerrain.KIND_TONE))
			continue
		if there["map"] == _data.id:
			continue
		var map_id: String = there["map"]
		var at: Vector2i = there["cell"]
		var region := MapData.region_by_id(map_id, at)
		var tone := PunyTerrain.tone(MapData.tile_by_id(map_id, at), region, burnt_read.has(Vector2i(x, y)), map_id, at)
		beside_image.set_pixel(x + m, y + m, tone)
		# Its crowns as that map tones its own (PIX-685: the far woods' crowns
		# over the Frostgate's snow in a pad drawn beside the Reach were green).
		if PunyTerrain.REGION_TINTS.has(region) or PunyTerrain.snows_on(map_id, at):
			ridge_snow_image.set_pixel(x + m, y + m, tone)


static func _fingerprint_of(data: MapData, look: Dictionary, pad: int) -> int:
	return hash([look.hash() if not is_same(look, data.grid) else 0, data.grid.hash(), data.regions.hash(), data.size, pad, data.shallows.hash()])


## The small things in the open ground (Scatter.detail, PIX-305), rows
## [from, from + ROWS_A_SLICE): cell -> GroundDetail's tile.
func _detail_rows(from: int) -> void:
	for y in range(from, mini(from + ROWS_A_SLICE, _data.size.y)):
		for x in _data.size.x:
			var cell := Vector2i(x, y)
			# Past the village's gate, the town's own (Skyline).
			var inside: bool = not _village.is_empty() and _village["ground"].has(cell)
			var look: Dictionary = _village["look"] if inside else _look
			var at := cell - Skyline.TOWN_AT if inside else cell
			var kind := Scatter.detail(look, at, _data.regions.get(cell, ""))
			if kind != "":
				details[cell] = GroundDetail.coords(kind, Scatter.detail_variant(look, at))


## The rock and the sea on the ring's cells (rock_image), and how deep it is
## (bed_image), rows [from, from + ROWS_A_SLICE) (from -_ring).
func _rock_rows(from: int) -> void:
	for y in range(from, mini(from + ROWS_A_SLICE, _data.size.y + _ring)):
		for x in range(-_ring, _data.size.x + _ring):
			var terrain := _terrain[_index(Vector2i(x, y))]
			var deep := PunyTerrain.SEAS.find(terrain)
			if deep >= 0 or terrain == "river":
				for i in 16:
					wet[Vector2i(x - 1 + i % 4, y - 1 + i / 4)] = true
			if terrain == "cliff":
				rock_image.set_pixel(x + _ring, y + _ring, Color.RED)
				_rocky = true
			elif deep >= 0:
				rock_image.set_pixel(x + _ring, y + _ring, Color.GREEN)
				# Under a pier, as deep as west of it.
				var off := x
				while off > -_ring and _tiles[_index(Vector2i(off, y))] in PunyTerrain.SPANS:
					off -= 1
				deep = PunyTerrain.SEAS.find(_terrain[_index(Vector2i(off, y))])
				bed_image.set_pixel(x + _ring, y + _ring, Color(deep / float(PunyTerrain.SEAS.size() - 1), 0.0, 0.0))
				_salty = true


## The sea's three depths eased into one long slope: shrunk, so each cell
## takes its neighbours', and grown again on curves.
func _sea_bed() -> void:
	if not _salty:
		bed_image = null
		return
	# The open sea has no shore to fall away from: a longer slope, or its banks lie
	# on it cell by cell, cut out.
	var ease := 4.0 if _data.id == Offing.MAP else 2.0
	bed_image.resize(ceili(rock_image.get_width() / 2.0), ceili(rock_image.get_height() / 2.0), Image.INTERPOLATE_BILINEAR)
	if ease > 2.0:
		bed_image.resize(ceili(rock_image.get_width() / ease), ceili(rock_image.get_height() / ease), Image.INTERPOLATE_BILINEAR)
	bed_image.resize(rock_image.get_width() * BED_FINE, rock_image.get_height() * BED_FINE, Image.INTERPOLATE_CUBIC)


## What each cell of the ring does to the grass round it (Meadow.PUSH), rows
## [from, from + ROWS_A_SLICE) (from -_ring).
func _meadow_rows(from: int) -> void:
	for y in range(from, mini(from + ROWS_A_SLICE, _data.size.y + _ring)):
		for x in range(-_ring, _data.size.x + _ring):
			var push: Array = Meadow.PUSH.get(_tiles[_index(Vector2i(x, y))], [])
			if not push.is_empty():
				meadow_image.set_pixel(x + _ring, y + _ring, Meadow.ink(push))


## Each cell's tile and ground terrain (PunyTerrain.ground_at), rows
## [from, from + ROWS_A_SLICE) of the map's own.
func _terrain_rows(from: int) -> void:
	var size := _data.size
	for y in range(from, mini(from + ROWS_A_SLICE, size.y)):
		for x in size.x:
			var cell := Vector2i(x, y)
			var at := _index(cell)
			_tiles[at] = _look.get(cell, "")
			_terrain[at] = PunyTerrain.ground_at(_look, cell)


## The ring's cells in rows [from, from + ROWS_A_SLICE) (from -_ring): on the
## plane what lies there, the map beside this one or the ridge's rock (One
## Reach, PIX-269: the ground drawn past a map's edge is the ground there,
## a cliff where the ridge stands, not this map's edge carried on into it);
## off it, the nearest of the map's own cells.
func _ring_rows(from: int) -> void:
	var size := _data.size
	var origin := ReachPlane.origin(_data.id) if _plane else Vector2i.ZERO
	for y in range(from, mini(from + ROWS_A_SLICE, size.y + _ring)):
		for x in range(-_ring, size.x + _ring):
			if x >= 0 and y >= 0 and x < size.x and y < size.y:
				continue
			var cell := Vector2i(x, y)
			var at := _index(cell)
			if _plane:
				_tiles[at] = ReachPlane.tile(origin + cell)
				_terrain[at] = PunyTerrain.ground_of(_tiles[at])
			else:
				var edge := _index(Vector2i(clampi(x, 0, size.x - 1), clampi(y, 0, size.y - 1)))
				_tiles[at] = _tiles[edge]
				_terrain[at] = _terrain[edge]


## Whether the forest crowns each cell (PunyTerrain.forest_tiles: rock
## walled in by rock on all four sides, and not burnt), rows [from, from + ROWS_A_SLICE)
## (from -_ring). On the plane the cells past the edge are what lies there,
## burnt as the map reads them; off it the map's edge repeats, and a cell of
## the ring is crowned as the edge cell nearest it is.
func _crowned_rows(from: int) -> void:
	var size := _data.size
	for y in range(from, mini(from + ROWS_A_SLICE, size.y + _ring)):
		for x in range(-_ring, size.x + _ring):
			var cell := Vector2i(x, y)
			var own := x >= 0 and y >= 0 and x < size.x and y < size.y
			var looked := cell if own or _plane else _clamped(cell)
			# Burnt rock grows no pines (PIX-308). Past the edge on the plane
			# as the burn read there, the ridge between two maps too (PIX-659:
			# the edge's cell copied straight out ruled a strip of pines down
			# that ridge; PIX-661: so did each cell taking after one map's
			# edge or the other's, a line zigzagging on two rows).
			var burns := burnt.has(cell) if own else (burnt_read.has(cell) if _plane else burnt.has(_clamped(cell)))
			if burns and _plane and not own:
				burnt_past[cell] = true
			var crowned_here := (_walled_in(looked) and _crown_kept(looked) or (_plane and not own and _wooded_past(cell))) and not burns
			_crowned[_index(cell)] = 1 if crowned_here else 0
			# The cells a crown is drawn on, its pad's last half too.
			if crowned_here and x >= -_pad - 1 and y >= -_pad - 1 and x <= size.x + _pad and y <= size.y + _pad:
				crowned.append(cell)


## Whether the forest keeps its crown on walled-in rock `cell` (PunyTerrain
## .crown_kept: its edge ragged), picked by where it lies in the plane; off
## the plane by the map's own cell, its edge repeating past it.
func _crown_kept(cell: Vector2i) -> bool:
	var deep := true
	for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		deep = deep and _walled_in(cell + step if _plane else _clamped(cell + step))
	return PunyTerrain.crown_kept(_origin + cell, deep)


## Whether the forest crowns plane cell `plane` by what lies there alone, the
## burn aside: _crowned_rows' rule past a drawing's ring (WoodsLayer._wooded).
static func crowns_on(plane: Vector2i) -> bool:
	if not _crowns_on.has(plane):
		var walled := func(at: Vector2i) -> bool: return SIDES.all(func(step: Vector2i) -> bool: return ReachPlane.tile(at + step) == "mountain")
		_crowns_on[plane] = walled.call(plane) and PunyTerrain.crown_kept(plane, SIDES.all(func(step: Vector2i) -> bool: return walled.call(plane + step)))
	return _crowns_on[plane]


## Whether the forest crowns `cell` past the map's edges on the plane, a cell
## of another map, as the far woods do (PIX-685): past every pad, where no
## map is drawn, the ridge's tile stands woods on rock whatever map lies
## there, so a pad over another map's open ground (the Frostgate's snow off
## Greyhold's west lawn, and past the Reach's north edge) ended on a ruled
## line, the tile's trees cut along it, a block of them in a rectangle. From
## the pad's half cell past its last (the pad of the map nearest it) the woods
## come in over it, a cell or two more by turns along that edge, never the
## same three cells on end (WOODED_IN), and end on small trees in front.
## Read from the plane alone, so every map's pad over the
## cell agrees; never over water, nor over that map's rock, crowned as it
## crowns it (PIX-691: its rim's lip crowned here and stood in for, which it
## drawn leaves bare, and by the ridge between two maps crowned with nothing
## stood on it). Drawn beside, that map takes it off (Seam.stitch), and its
## trees, its stand-ins (WoodsLayer._decor_rims), hide.
func _wooded_past(cell: Vector2i) -> bool:
	var plane := _origin + cell
	var there := ReachPlane.at(plane)
	if there.is_empty() or there["map"] == _data.id or _tiles[_index(cell)] in PunyTerrain.WATERS or _tiles[_index(cell)] == "mountain":
		return false
	var by := ReachPlane.rect_of(ReachPlane.nearest(plane, there["map"]))
	var off := Vector2i(maxi(0, maxi(by.position.x - plane.x, plane.x - by.end.x + 1)), maxi(0, maxi(by.position.y - plane.y, plane.y - by.end.y + 1)))
	var along := plane.y if off.x >= off.y else plane.x
	# By pairs along the edge, the second a cell further in (round to none):
	# no three on end alike.
	var deep := posmod(absi(hash(Vector2i(along >> 1, 685))) + along, WOODED_IN + 1)
	return maxi(off.x, off.y) >= _pad + 1 - deep


func _clamped(cell: Vector2i) -> Vector2i:
	return Vector2i(clampi(cell.x, 0, _data.size.x - 1), clampi(cell.y, 0, _data.size.y - 1))


## The ground past the map's edges, as the road's wear reads it (GroundLayer
## ._street_rows): on the plane what lies there, off it the edge carried on.
func _beyond(cell: Vector2i) -> String:
	if _plane:
		return ReachPlane.tile(_origin + cell)
	return _look.get(_clamped(cell), "")


## The same, from the ring's tiles already read where they reach (asking the
## plane again cost the sand's mask 5 ms: PIX-551's review).
func _beyond_read(cell: Vector2i) -> String:
	if cell.x < -_ring or cell.y < -_ring or cell.x >= _data.size.x + _ring or cell.y >= _data.size.y + _ring:
		return _beyond(cell)
	return _tiles[_index(cell)]


## Whether `cell` and its four neighbours are all rock (false at the ring's
## outer edge, which no corner reads).
func _walled_in(cell: Vector2i) -> bool:
	for step: Vector2i in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var near := cell + step
		if near.x < -_ring or near.y < -_ring or near.x >= _data.size.x + _ring or near.y >= _data.size.y + _ring:
			return false
		if _tiles[_index(near)] != "mountain":
			return false
	return true


## Where `cell` (of the map's, or its ring's) lies in the cell arrays.
func _index(cell: Vector2i) -> int:
	return (cell.y + _ring) * _across + cell.x + _ring


## The corner tiles of the ground, the cliffs standing in it and the
## crowns, corner rows [from, from + ROWS_A_SLICE), as PunyTerrain
## .ground_tiles and forest_tiles lay them, the ring past the edges read
## as it lies.
func _corner_rows(from: int) -> void:
	var last := _data.size.y + _pad
	var air := PunyTerrain.corner_tile(["air", "air", "air", "air"], 0)
	for y in range(from, mini(from + ROWS_A_SLICE, last + 1)):
		var up := _index(Vector2i(0, y - 1))
		var down := _index(Vector2i(0, y))
		var hidden := _ruled_rims(y, up, down)
		for x in range(-_pad, _data.size.x + 1 + _pad):
			var cell := Vector2i(x, y)
			var at := (x + _pad) + (y + _pad) * width
			var corners := [_terrain[up + x - 1], _terrain[up + x], _terrain[down + x], _terrain[down + x - 1]]
			if hidden.has(x):
				# The ground before it runs on to the woods' feet.
				corners = [corners[0], corners[1], corners[1], corners[0]]
			var tiles := PunyTerrain.rimmed(corners, hash(cell))
			ground[at] = tiles[0]
			rims[at] = tiles[1]
			var crown := PunyTerrain.corner_tile([
				"trees" if _crowned[up + x - 1] else "air", "trees" if _crowned[up + x] else "air",
				"trees" if _crowned[down + x] else "air", "trees" if _crowned[down + x - 1] else "air"], hash(cell))
			crowns[at] = -1 if crown == air else crown


## The corners of corner row `y` (its cells' rows from `up` and `down` in
## the cell arrays) whose back rim isn't drawn (PIX-680): a
## straight run of it RULED_RIM corners or longer, where the forest crowns
## the rock behind it within two rows. Under the woods no rock shows, and
## Shade's thin rim ran ruled through the trees as a stray line across the
## floor (the Deepwood's south edge, the Frostgate's). A ragged rim round
## the bays of a ridge (the Reach's, Greyhold's) still outlines the rock;
## bare or burnt rock keeps its rim, and so does a rim over another ground
## than the rock's top (_back_rim).
func _ruled_rims(y: int, up: int, down: int) -> Dictionary:
	var out := {}
	var run: Array[int] = []
	for x in range(-_pad, _data.size.x + 2 + _pad):
		# Rock under Shade's grass (not a road, the sand, the ash or water:
		# a cliff stands in those) by its arrays first: asked of every corner.
		if x <= _data.size.x + _pad and _terrain[down + x] == "cliff" and _terrain[down + x - 1] == "cliff" \
				and _terrain[up + x] == "grass" and _terrain[up + x - 1] == "grass" and _back_rim(x, y, up):
			run.append(x)
			continue
		if run.size() >= RULED_RIM:
			for at: int in run:
				if [Vector2i(at - 1, y + 1), Vector2i(at, y + 1), Vector2i(at - 1, y + 2), Vector2i(at, y + 2)].any(func(cell: Vector2i) -> bool: return _crowned[_index(cell)] == 1):
					out[at] = true
		run.clear()
	return out


## Whether the back rim at corner (x, y), rock in its two lower cells and
## Shade's grass in its two upper (row `up` in the cell arrays), lies over
## open ground toned as the rock's top (the floor, a wood's, the snow). Over
## the mire's murk or at a wall's foot the rim is where that ground ends,
## and without it the two would meet ruled.
func _back_rim(x: int, y: int, up: int) -> bool:
	if _tiles[up + x] not in PunyTerrain.OUTDOOR or _tiles[up + x - 1] not in PunyTerrain.OUTDOOR:
		return false
	var tone := _tone(Vector2i(x, y))
	return _tone(Vector2i(x - 1, y)) == tone and _tone(Vector2i(x, y - 1)) == tone and _tone(Vector2i(x - 1, y - 1)) == tone


## The tint `cell` takes (PunyTerrain.tone), as tint_rows gives it; past the
## map's edges on the plane as its masks lay it there: the map beside as its
## file tones it (_beside_row), its rock burnt as this map reads it
## (PIX-685: read with this map's regions, the Frostgate's rock under the
## Reach's pad wasn't toned as its snow, so its ruled back rim stayed drawn,
## a straight seam across the snow off Greyhold's west lawn).
func _tone(cell: Vector2i) -> Color:
	if not _plane or Rect2i(Vector2i.ZERO, _data.size).has_point(cell):
		return PunyTerrain.tone(_tiles[_index(cell)], _data.regions.get(cell, ""), burnt.has(cell), _data.id, cell)
	var there := ReachPlane.at(_origin + cell)
	if there.is_empty():
		return PunyTerrain.tone(_tiles[_index(cell)], "", burnt_read.has(cell), _data.id, cell)
	var at: Vector2i = there["cell"]
	return PunyTerrain.tone(_tiles[_index(cell)], MapData.region_by_id(there["map"], at), burnt_read.has(cell), there["map"], at)


## Where `data`'s wild patches may grow (Gathering.decks, read from the map
## as it loads, before anything is drawn over it): kept, or dealt now. The
## decks are only read, never changed.
static func decks(data: MapData) -> Dictionary:
	var fingerprint := hash([data.grid.hash(), data.regions.hash(), data.portals.hash(), data.spawn])
	var drawing := data.id + data.variant
	var kept: Dictionary = _decks.get(drawing, {})
	if not kept.is_empty() and int(kept["fingerprint"]) == fingerprint:
		return kept["decks"]
	var dealt := Gathering.decks(data)
	_decks[drawing] = {"fingerprint": fingerprint, "decks": dealt}
	return dealt


## The same, kept already, or dealt by `slices` a few hundred cells at a
## time (kept once its last slice has run).
static func decks_working(data: MapData, slices: Slicer) -> void:
	var fingerprint := hash([data.grid.hash(), data.regions.hash(), data.portals.hash(), data.spawn])
	var kept: Dictionary = _decks.get(data.id + data.variant, {})
	if not kept.is_empty() and int(kept["fingerprint"]) == fingerprint:
		return
	var dealing := Gathering.dealing_decks(data)
	var cells: int = (dealing["cells"] as Array).size()
	slices.add_each("kept_decks", ceili(cells / float(DECK_CELLS)), func(_i: int) -> void:
		if Gathering.deal_cells(dealing, DECK_CELLS):
			_decks[data.id + data.variant] = {"fingerprint": fingerprint, "decks": Gathering.dealt_decks(dealing)})


## How many cells one slice of dealing the decks looks at.
const DECK_CELLS := 600


## The props Shade's pack stands on `data` as planned so far (MapProps
## .compose): kept for the maps under the Reach's sky, read only.
static func props(data: MapData) -> Dictionary:
	if not ReachPlane.holds(data.id):
		return MapProps.plan(data.grid)
	return _keep(_props, data.id + data.variant, data.grid.hash(),
		func() -> Dictionary: return MapProps.plan(data.grid))


## The camps round `data`'s packs (CampsLayer.plan_camps), which reads only
## the map, as {"kept": camps} if they are kept, {} if not: kept for the
## maps under the Reach's sky while the map doesn't change, read only
## (PIX-603: planned anew each time a map was drawn beside the hero and once
## more working it out ahead, Saltmere's 12 ms of a frame on the desktop).
static func camps_kept(data: MapData) -> Dictionary:
	var kept: Dictionary = _camps.get(data.id + data.variant, {})
	if kept.is_empty() or int(kept["fingerprint"]) != _camps_print(data):
		return {}
	return {"kept": kept["value"]}


## `camps` kept as `data`'s (camps_kept), and handed back.
static func keep_camps(data: MapData, camps: Dictionary) -> Dictionary:
	if ReachPlane.holds(data.id):
		_camps[data.id + data.variant] = {"fingerprint": _camps_print(data), "value": camps}
	return camps


## What the camps' plan reads of `data`.
static func _camps_print(data: MapData) -> int:
	return hash([data.grid.hash(), data.regions.hash(), data.covered.hash(), data.portals.hash(), data.spawn])


## The village past its gate on `data` (Skyline.plan), from the town as its own
## map plans it now: kept while the town doesn't change, read only.
static func skyline(data: MapData) -> Dictionary:
	var slices := Slicer.new()
	skyline_working(data, slices)
	slices.finish()
	return _skylines[data.id + data.variant]["value"]


## The same, kept already, or worked out by `slices`, a part of the town at a
## time: 10 ms of a frame when the Reach is drawn beside the hero.
static func skyline_working(data: MapData, slices: Slicer) -> void:
	var age := GameState.town_tier()
	var wishes := Town.wishes_standing(GameState.settlement, Gathering.day_of(GameState.world.steps)) + Court.laid(GameState) + Desk.laid(GameState) + Share.laid(GameState) + OneSide.laid(GameState) + Guard.laid(GameState.progression.story_seen) + Keepsakes.home(GameState.progression.story_seen) + GameState.settlement.projects + Country.laid(GameState.settlement) + School.laid(GameState.settlement)
	var fingerprint := hash([data.grid.hash(), Town.raised(GameState.settlement), age, wishes, Realm.on_walls(GameState.settlement)])
	if int(_skylines.get(data.id + data.variant, {}).get("fingerprint", 0)) == fingerprint:
		return
	var town := SettlementsLayer.plan_town(slices)
	slices.add("town_seen", func() -> void:
		_skylines[data.id + data.variant] = {"fingerprint": fingerprint, "value": Skyline.plan(data.grid, town[0], age)})


## The field decor that blocks on `data` (Scatter.solid), around the cells
## `kept` open and the props `drawn`: kept for the maps under the Reach's
## sky while those don't change, read only.
static func solid(data: MapData, kept: Dictionary, drawn: Dictionary) -> Dictionary:
	if not ReachPlane.holds(data.id):
		return Scatter.solid(data, kept, drawn)
	return _keep(_solids, data.id + data.variant, hash([data.grid.hash(), data.covered.hash(), data.portals.hash(), kept.keys(), drawn.hash()]),
		func() -> Dictionary: return Scatter.solid(data, kept, drawn))


static func _keep(store: Dictionary, drawing: String, fingerprint: int, work: Callable) -> Dictionary:
	var kept: Dictionary = store.get(drawing, {})
	if not kept.is_empty() and int(kept["fingerprint"]) == fingerprint:
		return kept["value"]
	var value: Dictionary = work.call()
	store[drawing] = {"fingerprint": fingerprint, "value": value}
	return value


## Lays the ground on `layer` (on PunyTerrain's tileset): from the first
## visit's layer when there was one, else tile by tile.
func lay_ground(layer: TileMapLayer) -> void:
	ground_cells = _lay(layer, ground, ground_cells)


## The waters' own layer, over the ground's: the same tiles where it is wet.
func lay_waters(layer: TileMapLayer) -> void:
	if not water_cells.is_empty():
		layer.tile_map_data = water_cells
		return
	for cell: Vector2i in wet:
		if ground_at(cell) >= 0:
			PunyTerrain.place(layer, cell, ground_at(cell))
	water_cells = layer.tile_map_data


func lay_rims(layer: TileMapLayer) -> void:
	rim_cells = _lay(layer, rims, rim_cells)


func lay_crowns(layer: TileMapLayer) -> void:
	crown_cells = _lay(layer, crowns, crown_cells)


## Lays one block of the ground, its waters, the cliffs standing in it and the crowns,
## corners `block` (a rect of dual cells), tile by tile: a map drawn beside
## the hero a block a slice, each block whole rendering quadrants of the
## layers, drawn once.
func lay_block(ground_layer: TileMapLayer, water_layer: TileMapLayer, rim_layer: TileMapLayer, crown_layer: TileMapLayer, block: Rect2i) -> void:
	for y in range(block.position.y, block.end.y):
		for x in range(block.position.x, block.end.x):
			var at := (x - corner.x) + (y - corner.y) * width
			if ground[at] >= 0:
				PunyTerrain.place(ground_layer, Vector2i(x, y), ground[at])
				if wet.has(Vector2i(x, y)):
					PunyTerrain.place(water_layer, Vector2i(x, y), ground[at])
			if rims[at] >= 0:
				PunyTerrain.place(rim_layer, Vector2i(x, y), rims[at])
			if crowns[at] >= 0:
				PunyTerrain.place(crown_layer, Vector2i(x, y), crowns[at])


## Has `material` (region_tint) draw the land by our own hand (Meadow).
func grow_meadow(material: ShaderMaterial) -> void:
	material.set_shader_parameter("meadow_life", true)
	material.set_shader_parameter("meadow_origin", -Vector2.ONE * _ring * MapView.TILE)
	material.set_shader_parameter("meadow_pixels", Vector2(meadow_image.get_size()) / Meadow.FINE * MapView.TILE)


## Has `material` (region_tint) draw the rock that walls the map
## (cliffs.gdshaderinc), where it has any.
func raise_cliffs(material: ShaderMaterial) -> void:
	material.set_shader_parameter("rock_life", _rocky)
	material.set_shader_parameter("rock_origin", -Vector2.ONE * _ring * MapView.TILE)
	material.set_shader_parameter("rock_pixels", Vector2(rock_image.get_size()) * MapView.TILE)


## Has `material` (region_tint) draw the waters, and the sea
## (sea.gdshaderinc) where there is one, its rock cut as the land's.
func pour_waters(material: ShaderMaterial) -> void:
	material.set_shader_parameter("water_life", true)
	material.set_shader_parameter("sea_life", _salty)
	raise_cliffs(material)


## Tells `material` how deep the sea lies (scenery_shadow.gdshader's `sea`).
func sound_sea(material: ShaderMaterial) -> void:
	material.set_shader_parameter("sea", ImageTexture.create_from_image(bed_image))
	material.set_shader_parameter("sea_origin", -Vector2.ONE * _ring * MapView.TILE)
	material.set_shader_parameter("sea_size", Vector2(rock_image.get_size()) * MapView.TILE)


## The dual grid's corners as a rect.
func corners() -> Rect2i:
	return Rect2i(corner, Vector2i(width, ground.size() / width))


## The corner tile at dual cell `cell`, -1 off the kept grid.
func ground_at(cell: Vector2i) -> int:
	return _at(ground, cell)


## Whether `cell` lies past all this drawing reads (its ring): the ridge
## runs on there.
func past(cell: Vector2i) -> bool:
	var at := cell + Vector2i(_ring, _ring)
	return at.x < 0 or at.y < 0 or at.x >= _across or at.y * _across >= _crowned.size()


## Whether the forest crowns `cell` (the map's, or past its edges as far as
## its corners read): the woods run on over it (WoodsLayer._wooded).
func crowned_at(cell: Vector2i) -> bool:
	var at := cell + Vector2i(_ring, _ring)
	return at.x >= 0 and at.y >= 0 and at.x < _across and at.y * _across < _crowned.size() and _crowned[_index(cell)] == 1


## The crown at dual cell `cell`, -1 where bare or off the kept grid.
func crown_at(cell: Vector2i) -> int:
	return _at(crowns, cell)


## The cliff standing in the water, sand or road at dual cell `cell`, -1 where
## none or off the kept grid.
func rim_at(cell: Vector2i) -> int:
	return _at(rims, cell)


func _at(tiles: PackedInt32Array, cell: Vector2i) -> int:
	var at := cell - corner
	if at.x < 0 or at.y < 0 or at.x >= width or at.x + at.y * width >= tiles.size():
		return -1
	return tiles[at.x + at.y * width]


func _lay(layer: TileMapLayer, tiles: PackedInt32Array, laid: PackedByteArray) -> PackedByteArray:
	if not laid.is_empty():
		layer.tile_map_data = laid
		return laid
	for i in tiles.size():
		if tiles[i] >= 0:
			PunyTerrain.place(layer, corner + Vector2i(i % width, i / width), tiles[i])
	return layer.tile_map_data


## What the session keeps, in bytes: the tiles, the layers' cells, the masks'
## and the meadow's pixels and the decks' cells (a Vector2i in an Array is
## about 24 bytes).
static func bytes() -> int:
	var total := 0
	for drawing: String in _kept:
		var kept: KeptGround = _kept[drawing]
		total += (kept.ground.size() + kept.rims.size() + kept.crowns.size()) * 4
		total += kept.ground_cells.size() + kept.rim_cells.size() + kept.crown_cells.size()
		# Eight bits a channel, four each (the tint, the water), each once
		# as an image and once as a texture.
		total += 2 * (kept.tint_image.get_width() * kept.tint_image.get_height() * 4 + kept.water_image.get_width() * kept.water_image.get_height() * 4)
		if kept.road_image != null:
			total += 2 * kept.road_image.get_width() * kept.road_image.get_height() * 4
		total += kept.meadow_image.get_width() * kept.meadow_image.get_height() * 2
		total += kept.rock_image.get_width() * kept.rock_image.get_height() * 2
		if kept.bed_image != null:
			total += kept.bed_image.get_width() * kept.bed_image.get_height()
	for drawing: String in _decks:
		for deck: Array in (_decks[drawing]["decks"] as Dictionary).values():
			total += deck.size() * 24
	return total


## Whether `data`'s ground as drawn is kept (worked out ahead, PIX-269).
static func has(data: MapData, look: Dictionary, pad: int) -> bool:
	return kept_for(data, look, pad) != null


## Lets everything go (a test's clean slate).
static func forget() -> void:
	_kept.clear()
	_decks.clear()
	_props.clear()
	_skylines.clear()
	_solids.clear()
	_camps.clear()
