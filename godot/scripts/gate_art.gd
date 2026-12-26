class_name GateArt
## areas: travel story +overworld*
## What a shut gate looks like (PIX-254, Gates): the road still there and the
## land past it in sight, something drawn across it that blocks like any
## prop. The cliff road lies under a rockfall, the Frostgate road under an
## avalanche, a pine in it, sparkling by day: each a picture of its own among the
## places (WorldArt's `places`), as is the river bridge burnt on the Night of
## Ash, its planks gone in the middle and its piles standing in the water. Ulla's barricade is a log fence and crates across the
## Greyhold road, one of her old guard in front of it. Pure: GatesLayer draws the
## pieces, and its bodies stop the hero on the gate's cells.

## The sparkles by day on the avalanche: each on its foot row x cells along it,
## (y, z) px from that cell's top left.
const GLINTS: Array[Vector3] = [Vector3(0, 5, -22), Vector3(1, 7, -30), Vector3(2, 0, -14)]


## The pieces of `gate`'s look, and the cells whose own objects (a bridge's
## planks) aren't drawn while it's shut: {pieces: [piece], hides: [cell]}.
static func plan(gate: Dictionary) -> Dictionary:
	var cells := Gates.cells_of(gate)
	match String(gate["look"]):
		"rockfall":
			return {"pieces": [_wide(cells, "rockfall")] as Array[Dictionary], "hides": []}
		"burnt_bridge":
			return {"pieces": [_wide(cells, "bridge_burnt")] as Array[Dictionary], "hides": cells}
		"barricade":
			return {"pieces": _barricade(cells), "hides": []}
		"avalanche":
			return {"pieces": _avalanche(cells), "hides": []}
	return {"pieces": [] as Array[Dictionary], "hides": []}


## A piece on `cell`: `art` of `sheet` (a family of WorldArt's; "villager",
## PunyArt's; "glint", a sparkle), `at` px off its place there, its foot in the
## middle of the cell's bottom; `flat`, lying on the ground under everyone. It may
## say more: `wide`, how many cells it stands on; `day`, shown by day only.
static func piece(cell: Vector2i, sheet: String, art := "", at := Vector2.ZERO, flat := false) -> Dictionary:
	return {"cell": cell, "sheet": sheet, "art": art, "at": at, "flat": flat}


## Our picture `art` over all of `cells`, its foot on their last row.
static func _wide(cells: Array[Vector2i], art: String) -> Dictionary:
	var low := cells[0]
	var high := cells[0]
	for cell in cells:
		low = low.min(cell)
		high = high.max(cell)
	var out := piece(Vector2i(low.x, high.y), Rampart.FAMILY, art)
	out["wide"] = high.x - low.x + 1
	return out


## A log fence down the road's width, crates at its ends, and one of
## Ulla's old guard in front of it between them, facing whoever comes up
## the road.
static func _barricade(cells: Array[Vector2i]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in cells.size():
		out.append(piece(cells[i], "things", PunyProps.fence(cells, cells[i]), Vector2(4, 0)))
		if i != cells.size() / 2:
			out.append(piece(cells[i], "things", "crate", Vector2(-2, 1)))
	out.append(piece(cells[cells.size() / 2], "villager", "guard", Vector2(-1, 0)))
	return out


## The bank of snow across the road, a few sparkles on it by day.
static func _avalanche(cells: Array[Vector2i]) -> Array[Dictionary]:
	var bank := _wide(cells, "avalanche")
	var out: Array[Dictionary] = [bank]
	for at: Vector3 in GLINTS:
		var sparkle := piece(bank["cell"] + Vector2i(int(at.x), 0), "glint", "", Vector2(at.y, at.z))
		sparkle["day"] = true
		out.append(sparkle)
	return out
