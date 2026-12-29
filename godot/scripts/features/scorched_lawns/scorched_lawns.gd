class_name ScorchedLawns
extends MapLayer
## areas: town night +town-age*
## The village's grass round each house that still lies burnt: the lawns were
## fresh and in flower right up to the ruins the morning after the Night of
## Ash. Black by the walls, ash, the black line the fire stopped on, singed
## straw, then dry grass, further out downwind (east, as that night's smoke
## did), drawn by the ground's own shader to its roads' edges, the soot that
## blew over those too (region_tint.gdshaderinc's land_burnt), and no flower stands in it. It
## is read from what has been rebuilt (Town.ruins), so a lawn is green again
## the day its house is; only drawn: nothing walks or blocks otherwise for it.

const MAP := "town"
## How far from its walls a house burnt the grass, in cells, how much nearer
## than it is a cell downwind counts and how much further one upwind; how far
## the line swings, and the cells between two bends.
const REACH := 3.6
const DOWNWIND := 0.55
const UPWIND := 1.5
const SWING := 2.0
const BENDS := 2.3
## Burnt this hard, a cell of lawn grows nothing.
const BARE := 0.12
## What the fire left lying there (GroundDetail's), on this share of the cells
## in a hundred: by the walls, burnt harder than CLOSE, what fell off the
## house, then the black stalks of the grass, where it burnt harder than STALKS.
const LEFT := 40
const CLOSE := 0.5
const STALKS := 0.32
const FELL := ["charcoal", "cinders", "charcoal", "ash_stones", "burnt_tuft"]
const LAWN := ["grass", "flowers"]


## How hard each cell round `ruins` (Town.ruins') burnt, 0 to 1: a road's and
## a wall's too, so a lawn's edge there is the road's own.
static func burnt(ruins: Array[Dictionary]) -> Dictionary:
	var out := {}
	for ruin in ruins:
		var rect: Rect2i = ruin["rect"]
		var land := rect.grow(ceili((REACH + SWING / 2.0) / DOWNWIND))
		for y in range(land.position.y, land.end.y):
			for x in range(land.position.x, land.end.x):
				var cell := Vector2i(x, y)
				var off := Vector2(cell - cell.clamp(rect.position, rect.end - Vector2i.ONE))
				off.x *= DOWNWIND if off.x > 0.0 else UPWIND
				var far := off.length() - 1.0 + (DungeonLook.noise(Vector2(cell) / BENDS, 151) - 0.5) * SWING
				var hard := clampf(1.0 - far / REACH, 0.0, 1.0)
				if hard > out.get(cell, 0.0):
					out[cell] = hard
	return out


## What lies on `cell`, burnt `hard`: "" for nothing.
static func left(cell: Vector2i, hard: float) -> String:
	var h := absi(hash(Vector3i(cell.x, cell.y, 151)))
	if hard <= STALKS or h % 100 >= LEFT:
		return ""
	return FELL[(h >> 7) % FELL.size()] if hard > CLOSE else "burnt_tuft"


func plan(view: MapView, slices: Slicer) -> void:
	# From the Reach's road too, on what's seen past its gate (Skyline).
	var seen := view.data.id in PunyTerrain.SKYLINE_MAPS
	if view.data.id != MAP and not seen:
		return
	slices.add("plan_scorched", func() -> void:
		var lawns := burnt(Town.ruins(Town.done_projects(GameState.settlement)))
		if lawns.is_empty():
			return
		view.burnt_lawns = Image.create(view.data.size.x, view.data.size.y, false, Image.FORMAT_R8)
		view.outdoor_props = view.outdoor_props.duplicate()
		view.outdoor_props["flat"] = (view.outdoor_props["flat"] as Dictionary).duplicate()
		var land: Dictionary = view.skyline["ground"] if seen else view.data.grid
		for lawn: Vector2i in lawns:
			var cell := lawn + (Skyline.TOWN_AT if seen else Vector2i.ZERO)
			if not land.has(cell):
				continue
			view.burnt_lawns.set_pixelv(cell, Color(lawns[lawn], 0, 0))
			if lawns[lawn] > BARE and land[cell] in LAWN:
				view.bare[cell] = true
				view.outdoor_props["flat"].erase(cell)
				var lies := left(lawn, lawns[lawn])
				if lies != "":
					view.outdoor_props["flat"][cell] = lies)
