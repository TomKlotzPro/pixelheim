class_name BridgeRopes
extends MapLayer
## areas: town travel field
## A slack rope to hold down each side of a bridge, from a post at one end to a
## post at the other (WorldArt's `places`), wherever water lies beside its planks.
## A bridge whose middle has burnt has none left. They stop nobody: the water
## beyond them does.

## How far off the planks' own edges the ropes hang, in pixels: beside a way
## north, and behind a way east.
const BESIDE := 1
const BEHIND := 2


func build(view: MapView, slices: Slicer) -> void:
	if view.buildings.has("floor") or not PunyTerrain.is_outdoor(view.data.grid):
		return
	slices.add("decor_ropes", func() -> void:
		for one: Dictionary in strung(view.data.grid, view.gate_hides):
			var rope := WorldArt.sprite(Rampart.FAMILY, one["piece"])
			rope.position = one["foot"]
			rope.add_to_group("decor")
			view.actors.add_child(rope))


## Every length of rope on `grid`: [{"piece", "foot" (on the map)}]. `gone`: the
## cells whose planks aren't there.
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
			var ends: Array = ["_w", "_e"] if along == Vector2i.RIGHT else ["_n", "_s"]
			var foot := Vector2(cell * TILE) + (Vector2(TILE / 2.0, TILE if side > 0 else BEHIND) if along == Vector2i.RIGHT else Vector2(-BESIDE if side < 0 else TILE + BESIDE, TILE))
			out.append({"piece": "bridge_rope_%s%s" % ["x" if along == Vector2i.RIGHT else "y", "" if before and after else ends[int(before)]], "foot": foot})
	return out


## Whether a rope runs beside `cell`, on its `out` side: planks along `along` with
## water there.
static func _held(grid: Dictionary, gone: Dictionary, cell: Vector2i, along: Vector2i, out: Vector2i) -> bool:
	return grid.get(cell, "") == "bridge" and not gone.has(cell) and grid.get(cell + out, "") in PunyTerrain.WATERS and PunyTerrain.span_axis(grid, cell) == along
