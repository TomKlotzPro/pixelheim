class_name BridgeRopes
extends MapLayer
## areas: town travel field
## A slack rope to hold down each side of a bridge, from a post at one end to a
## post at the other (WorldArt's `places`), wherever water lies beside its planks;
## a long way across the screen has a post every two or three cells. A bridge
## whose middle has burnt has none left. They stop nobody: the water beyond them
## does. And under the near edge of a way across, the piles it stands on in the
## dark of its own shade (`carried`): its boards lie over the water. A way down
## through shallows, where nothing would stop who walks through a rope, stands
## between its piles as a pier does (`flanked`).

## Where the ropes hang, in pixels: beside a way north, off its planks' edges;
## of a way east, how far down its far cell their far edge is, and how far up its
## near one the near edge is (the boards' own ends show under it).
const BESIDE := 1
const BEHIND := 4
const ABOVE := 6
## The most cells from one post to the next on a way east.
const REACH := 3
## The piles under a way east: their pictures (`things`), where the first cell of
## water before it has their feet, and how high up the shade on it begins.
const PILES := ["leg_long", "leg_long_2", "leg_long"]
const PILE_AT := Vector2i(8, 7)
const SHADE := Vector2i(16, 9)
const SHADE_UP := 3


func build(view: MapView, slices: Slicer) -> void:
	if not view.room.is_empty() or not PunyTerrain.is_outdoor(view.data.grid):
		return
	slices.add("decor_ropes", func() -> void:
		# Nobody strings a rope along a tree that fell there (Felling).
		var gone := view.gate_hides.duplicate()
		for cell in Felling.bridged(view.data, GameState.world.timber):
			gone[cell] = true
		for one: Dictionary in strung(view.data.grid, gone):
			var rope := WorldArt.sprite(Rampart.FAMILY, one["piece"])
			rope.position = one["foot"]
			rope.offset.y -= one["up"]
			rope.add_to_group("decor")
			view.actors.add_child(rope)
		var under := carried(view.look(), gone)
		for cell: Vector2i in under:
			var at := cell * TILE
			view.day_glows.append(Jetty.flat(view, Jetty.shade_texture(SHADE, true, cell + Vector2i.LEFT not in under), at - Vector2i(0, SHADE_UP)))
		for cell: Vector2i in under:
			var deal := absi(hash(cell))
			Jetty.post(view, PILES[deal % PILES.size()], cell * TILE + PILE_AT + Vector2i(deal / 7 % 5 - 2, 0))
		var beside := flanked(view.look(), view.data.grid, gone)
		for one: Array in beside:
			var cell: Vector2i = one[0]
			if one[1] == 1:
				var begins := beside.find([cell + Vector2i.UP, 1]) < 0
				view.day_glows.append(Jetty.flat(view, Jetty.shade_texture(Vector2i(Jetty.SHADE_REACH.x, TILE), false, begins), (cell + Vector2i.RIGHT) * TILE))
		for one: Array in beside:
			# In pairs, two cells apart, no two driven to the same depth.
			if posmod((one[0] as Vector2i).y, 2) == 0:
				var deal := absi(hash(one))
				Jetty.post(view, Jetty.PILES[deal % Jetty.PILES.size()], Jetty.pile_at(one[0], one[1]) + Vector2i(Jetty.PILE_SIZE.x / 2, Jetty.PILE_SIZE.y + deal / 7 % 4 - 1)))


## The cells of water a way across the screen stands over by its near edge, on
## the `grid` as it is drawn (the mire's own walks are laid over shallows).
static func carried(grid: Dictionary, gone: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for cell: Vector2i in grid:
		var before: String = grid.get(cell + Vector2i.DOWN, "")
		if grid[cell] == "bridge" and not gone.has(cell) and PunyTerrain.is_wet(before) and before not in PunyTerrain.SPANS and PunyTerrain.span_axis(grid, cell) == Vector2i.RIGHT:
			out.append(cell + Vector2i.DOWN)
	return out


## The sides no rope hangs along of a way down the screen, on the grid as it is
## drawn (`look`) over the map's own (`grid`): [its cell, -1 west or 1 east] each.
static func flanked(look: Dictionary, grid: Dictionary, gone: Dictionary) -> Array[Array]:
	var out: Array[Array] = []
	for cell: Vector2i in look:
		if look[cell] != "bridge" or gone.has(cell) or PunyTerrain.span_axis(look, cell) != Vector2i.DOWN:
			continue
		for side: int in [-1, 1]:
			var beside := cell + Vector2i(side, 0)
			if look.get(beside, "") in PunyTerrain.WATERS and grid.get(beside, "") not in PunyTerrain.WATERS:
				out.append([cell, side])
	return out


## Every length of rope on `grid`: [{"piece", "foot" (on the map), "up": how
## many pixels over its foot it is drawn}]. `gone`: the cells whose planks aren't
## there.
static func strung(grid: Dictionary, gone: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for cell: Vector2i in grid:
		if grid[cell] != "bridge" or gone.has(cell):
			continue
		var along := PunyTerrain.span_axis(grid, cell)
		var over := Vector2i(along.y, along.x)
		for side: int in [-1, 1]:
			if not _held(grid, gone, cell, along, over * side):
				continue
			var before := _held(grid, gone, cell - along, along, over * side)
			var after := _held(grid, gone, cell + along, along, over * side)
			if not before and not after:
				# A plank left at the bank of a burnt one.
				continue
			if along == Vector2i.DOWN:
				var part := "" if before and after else ("_s" if before else "_n")
				out.append({"piece": "bridge_rope_y" + part, "foot": Vector2(cell * TILE) + Vector2(-BESIDE if side < 0 else TILE + BESIDE, TILE), "up": 0})
				continue
			var run := [0, 0]
			for i in 2:
				while _held(grid, gone, cell + along * (run[i] + 1) * (i * 2 - 1), along, over * side):
					run[i] += 1
			var part := _part(run[0], run[0] + run[1] + 1)
			out.append({"piece": "bridge_rope_x" + part, "foot": Vector2(cell * TILE) + Vector2(TILE / 2.0, TILE if side > 0 else BEHIND), "up": ABOVE if side > 0 else 0})
	return out


## The part of a rope the cell `i` of a run of `long` has: from its west post, to
## its east one, or between the two. Posts stand REACH cells apart, or one less.
static func _part(i: int, long: int) -> String:
	while long > REACH:
		var first := REACH if long != REACH + 1 else REACH - 1
		if i < first:
			long = first
			break
		i -= first
		long -= first
	return "_w" if i == 0 else ("_e" if i == long - 1 else "")


## Whether a rope runs beside `cell`, on its `out` side: planks along `along` with
## water there.
static func _held(grid: Dictionary, gone: Dictionary, cell: Vector2i, along: Vector2i, out: Vector2i) -> bool:
	return grid.get(cell, "") == "bridge" and not gone.has(cell) and grid.get(cell + out, "") in PunyTerrain.WATERS and PunyTerrain.span_axis(grid, cell) == along
