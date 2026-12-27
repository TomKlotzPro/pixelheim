class_name ScorchedLawns
extends MapLayer
## areas: town night +town-age*
## The village's grass round each house that still lies burnt: the lawns were
## fresh and in flower right up to the ruins the morning after the Night of
## Ash. Cinders by the walls, stubble, then dry grass
## (shaders/scorched_lawn.gdshader), on a line that wanders and goes further
## downwind (east, as that night's smoke did), and no flower stands in it. It
## is read from what has been rebuilt (Town.ruins), so a lawn is green again
## the day its house is; only drawn, never on a road, and nothing walks or
## blocks otherwise for it.

const MAP := "town"
## How far from its walls a house burnt the grass, in cells, how much nearer
## than it is a cell downwind counts and how much further one upwind; how far
## the line swings, and the cells between two bends.
const REACH := 3.6
const DOWNWIND := 0.55
const UPWIND := 1.5
const SWING := 2.0
const BENDS := 2.3
const GROWN := ["grass", "flowers"]
## Burnt this hard, a cell grows nothing.
const BARE := 0.12


## How hard each cell of grass of `grid` burnt round `ruins` (Town.ruins'),
## 0 to 1.
static func burnt(grid: Dictionary, ruins: Array[Dictionary]) -> Dictionary:
	var out := {}
	for ruin in ruins:
		var rect: Rect2i = ruin["rect"]
		var land := rect.grow(ceili((REACH + SWING / 2.0) / DOWNWIND))
		for y in range(land.position.y, land.end.y):
			for x in range(land.position.x, land.end.x):
				var cell := Vector2i(x, y)
				if grid.get(cell, "") not in GROWN:
					continue
				var off := Vector2(cell - cell.clamp(rect.position, rect.end - Vector2i.ONE))
				off.x *= DOWNWIND if off.x > 0.0 else UPWIND
				var far := off.length() - 1.0 + (DungeonLook.noise(Vector2(cell) / BENDS, 151) - 0.5) * SWING
				var hard := clampf(1.0 - far / REACH, 0.0, 1.0)
				if hard > out.get(cell, 0.0):
					out[cell] = hard
	return out


func plan(view: MapView, slices: Slicer) -> void:
	if view.data.id != MAP:
		return
	slices.add("plan_scorched", func() -> void:
		var lawns := burnt(view.data.grid, Town.ruins(Town.done_projects(GameState.settlement)))
		if lawns.is_empty():
			return
		view.set_meta("scorched", lawns)
		view.outdoor_props = view.outdoor_props.duplicate()
		view.outdoor_props["flat"] = (view.outdoor_props["flat"] as Dictionary).duplicate()
		for cell: Vector2i in lawns:
			if lawns[cell] > BARE:
				view.bare[cell] = true
				view.outdoor_props["flat"].erase(cell))


func build(view: MapView, slices: Slicer) -> void:
	if not view.has_meta("scorched"):
		return
	slices.add("scorched", func() -> void:
		var lawns: Dictionary = view.get_meta("scorched")
		var mask := Image.create(view.data.size.x, view.data.size.y, false, Image.FORMAT_R8)
		for cell: Vector2i in lawns:
			mask.set_pixelv(cell, Color(lawns[cell], 0, 0))
		var lawn := Sprite2D.new()
		lawn.texture = ImageTexture.create_from_image(mask)
		lawn.centered = false
		lawn.scale = Vector2(TILE, TILE)
		lawn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		var material := ShaderMaterial.new()
		material.shader = preload("res://shaders/scorched_lawn.gdshader")
		for sheet: String in Meadow.SHEETS:
			material.set_shader_parameter(sheet, load(Meadow.SHEETS[sheet]))
		lawn.material = material
		# Over the grass and what grew in it, under the houses' floors.
		var under := view.growing_layer.get_parent()
		under.add_child(lawn)
		under.move_child(lawn, view.growing_layer.get_index() + 1))
