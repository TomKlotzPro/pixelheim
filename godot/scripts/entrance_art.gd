class_name EntranceArt
## areas: travel story rooms +blackiron* +saltmere* +overworld* +mountain_road* +observatory*
## What a dungeon's way in looks like (PIX-290, Tom: « Pas super beau les
## entrées de donjon, porte du Fernoir et le premier »). Each reads as what it
## is, set into its rock, by our own hand (tools/hand/places.py):
## - the Blackiron shafts: a mine's mouth, its timbers and the lantern hung on
##   them, the rails running out of it down the road;
## - the sea cave: a dark arch at the sea cliff's foot, the tide standing in
##   it, a barrel of the smugglers' rum afloat;
## - the Ashen Mountain's gate (both its sides): a castle's gatehouse in the
##   rock, its portcullis down while the story bars it, a torch on each tower
##   burning at night (PIX-312);
## - the Kings' Vault (PIX-312: it was a pale grille tile): a door of black
##   iron two cells tall, studded and banded, in an arch cut in the rock
##   under the old kings' carved crown, a stone king keeping it either
##   side; open, its leaves swung in on the dark and the hoard's gold
##   glinting in it;
## - the ice cave's stair down through Liane's floor: frost creeping out
##   over the boards and the carpet round it, and the cold's pale light
##   coming up it (shaders/stair_frost.gdshader). The Greyhold cellars'
##   stair in the keep is Shade's royal stairwell already (PIX-256).
## No signpost, no name box (PIX-269): the land and what was built in it.
## The cliff round each cave mouth runs on unbroken in the map itself
## (blackiron, saltmere), so the mouth sits in the rock's face.
## Pure: MapView draws the pieces (GateArt's: a cell, a sheet, a tile, a
## pixel offset, a tone, flat on the ground or standing on its cell's foot),
## and a piece standing on open ground blocks that cell, as the art stands.

## A way in by where it leads (its portal's map): the look it's drawn in.
const LOOKS := {
	"shafts": "mine", "seacave": "sea_cave", "vault_1": "vault_door",
	"mountain_road": "mountain_gate", "overworld": "mountain_gate",
}
## The rails out of the mine: how many cells of them.
const RAILS := 3
## The dungeons whose stair down from a room breathes frost up it.
const FROSTED := ["icecave"]
## How far the frost creeps from such a stair, in cells, and how far the
## cold's light reaches, in pixels, and how strong it is at full dark.
const FROST_REACH := 3.0
const FROST_GLOW := 64.0
const FROST_ENERGY := 0.36
## Where the frost's rim wanders (PIX-317), shares of its reach: nearest
## and farthest. In from the carpet's sides round the stair and out past
## its corners, so the frost never follows the carpet's square.
const FROST_RIM := Vector2(0.5, 1.1)
## The frost's colours (PIX-317), the shader's in the screen's colours: the
## rime, its deeper blue in the grain and the shade, snow where it lies
## thick and in a crystal's heart, the stair's steps and the dark down it.
## Cold enough to stay blue under the room's warm light (Lights.INDOOR_DAY,
## a candle at night), lit as `on_frost` says.
const FROST_TONES := {
	"rime": Color(0.74, 0.86, 1.0),
	"rime_deep": Color(0.5, 0.64, 0.88),
	"snow": Color(0.9, 0.96, 1.0),
	"steps": Color(0.6, 0.72, 0.9),
	"depths": Color(0.06, 0.08, 0.2),
}
## How sharply on_frost tells a warm light from a cold one.
const WARM_SHARPNESS := 8.0


## The look of `way` ("" for none): a cave mouth, or a gate in the rock,
## leading to a dungeon or through the mountain.
static func look_of(way: Dictionary) -> String:
	var kind := String(way.get("kind", ""))
	if kind != "cave" and not (kind == "gate" and way.get("rock", false)):
		return ""
	return LOOKS.get(String((way.get("to", {}) as Dictionary).get("mapId", "")), "")


## The pieces of `way`'s look on `map`: {look, pieces: [piece], hides:
## [cells whose own object - the plain mouth, the castle gate - isn't
## drawn], blocks: [open cells the pieces stand on], clear: [cells before
## it where nothing grows]}. `barred`: the story keeps the way shut.
static func plan(map: MapData, way: Dictionary, barred: bool) -> Dictionary:
	var look := look_of(way)
	var pieces: Array[Dictionary] = []
	var hides: Array[Vector2i] = []
	var blocks: Array[Vector2i] = []
	var clear: Array[Vector2i] = []
	var out := {"look": look, "pieces": pieces, "hides": hides, "blocks": blocks, "clear": clear}
	if look == "":
		return out
	var at: Vector2i = way["at"]
	hides.append(at)
	match look:
		"mine":
			_mine(at, pieces)
		"sea_cave":
			pieces.append(_ours(at, "cave_sea"))
		"mountain_gate":
			pieces.append(_ours(at, "fort_gate_shut" if barred else "fort_gate_open"))
			# The gatehouse's front and its torches stand clear (PIX-590: a
			# dead tree on the rock before each tower stood across its torch,
			# another by its side across its corner).
			for side: int in [-1, 1]:
				clear.append_array([at + Vector2i(side, 1), at + Vector2i(2 * side, 0)])
		"vault_door":
			_vault_door(at, barred, pieces)
	for piece: Dictionary in pieces:
		var cell: Vector2i = piece["cell"]
		if not piece["flat"] and cell != at and cell not in blocks and WorldTiles.is_walkable(map.tile_at(cell)):
			blocks.append(cell)
	return out


static func _piece(cell: Vector2i, sheet: String, tile: int, at := Vector2.ZERO, tone := "", flat := false) -> Dictionary:
	return {"cell": cell, "sheet": sheet, "tile": tile, "sprite": "", "at": at, "tone": tone, "flat": flat}


## One of our own hand's (WorldArt's `places`), by its name.
static func _ours(cell: Vector2i, name: String, flat := false) -> Dictionary:
	var piece := _piece(cell, Rampart.FAMILY, -1, Vector2.ZERO, "", flat)
	piece["sprite"] = name
	return piece


## One of our own pieces drawn in code (HamletArt, PIX-312), by its name:
## sheet "hamlet"; or a moving one ("glint") MapView animates.
static func _art(cell: Vector2i, sheet: String, name: String, at := Vector2.ZERO) -> Dictionary:
	var piece := _piece(cell, sheet, -1, at)
	piece["sprite"] = name
	return piece


## The shafts' mouth at `at`, come at from below: the mouth in the cliff and
## the rails out down the road.
static func _mine(at: Vector2i, pieces: Array[Dictionary]) -> void:
	pieces.append(_ours(at, "mine_mouth"))
	for i in RAILS:
		pieces.append(_ours(at + Vector2i.DOWN * (i + 1), "rail_5" if i < RAILS - 1 else "rail_1", true))


## The Kings' Vault's door at `at` (PIX-312: it was a pale grille tile): a
## door of black iron two cells tall (PIX-521), studded and banded, its two
## leaves in an arch cut in the rock, the old kings' crown carved over it
## and a stone king keeping it either side; open, its leaves swung in on
## the dark, and the hoard's gold glinting in it.
static func _vault_door(at: Vector2i, barred: bool, pieces: Array[Dictionary]) -> void:
	pieces.append(_art(at, "hamlet", "vault_door" if barred else "vault_door_open"))
	pieces.append(_art(at + Vector2i.UP * 2, "hamlet", "vault_lintel"))
	if not barred:
		pieces.append(_art(at, "glint", "glint"))
	pieces.append(_piece(at + Vector2i.LEFT, "dungeon", PunyDungeon.STATUE, Vector2(3, 0)))
	pieces.append(_piece(at + Vector2i.RIGHT, "dungeon", PunyDungeon.STATUE, Vector2(-3, 0)))


## How `light` falls on the frost (PIX-317, shaders/stair_frost.gdshader's
## light(), which does the same): a warm light - a candle, the sun through
## the window - comes back white, as bright but not as warm, so the frost
## stays cold under a lamplit room's light (it went pink); a cold one, the
## stair's own, stays itself.
static func on_frost(light: Color) -> Color:
	var grey := light.r * 0.299 + light.g * 0.587 + light.b * 0.114
	var warm := clampf((grey - light.b) / maxf(grey, 0.001) * WARM_SHARPNESS, 0.0, 1.0)
	return light.lerp(Color(grey, grey, grey, light.a), warm)


## The stairs down from a room into a frosted dungeon (FROSTED): the ice
## cave's under Liane's floor.
static func frosted_stairs(map: MapData) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for cell: Vector2i in map.portals:
		if map.tile_at(cell) == "stairwell" and Depths.root(String(map.portals[cell].get("mapId", ""))) in FROSTED:
			out.append(cell)
	return out
