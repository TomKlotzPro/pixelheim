class_name PolishedFloor
extends IceMirror
## areas: dungeon +vault* +cellars* +seacave*
## A dungeon's floor that throws back the walls from their feet, columns, banners
## and all, their lamps, and whoever and whatever stands on it (as black ice
## does): the Kings' Vault's, polished for kings, but for its carpets; in the
## Greyhold Cellars the water that has come through their vaults and lies in the
## floor's hollows; in the Sea Cave its pools, and the sea as it comes in; and on
## the Vault's fourth floor the water its king had let in.

## How far out from its foot a wall shows, in pixels: in polished stone, in
## water.
const HIGH := {"vault": 40, "coin": 46, "crypt": 64, "sea": 64, "blade": 64, "night": 64}
## How much shows of each strip of who stands there, from the foot on.
const GLEAMS: Array[float] = [0.62, 0.54, 0.45, 0.36, 0.27, 0.18, 0.1, 0.05]
const EDGE := DungeonArt.EDGE * MapView.TILE
## How much of a crypt's floor one hollow takes at most, in pixels.
const HOLLOW := Vector2i(76, 34)
## How much of a lamp's flame it throws back, drawn how much longer (stone is no
## looking-glass: a light runs in it), and how much of the glow round it.
const FLAME := 0.3
const RUNS := 1.75
const GLOW := 0.9

var _walls: Texture2D
var _flames: Node2D


## `rock`: the dungeon's walls in one picture; `shine`: how its floor shines
## (worked).
func _init(of: MapView, rock: Texture2D, shine: Dictionary) -> void:
	super(of)
	_walls = rock
	for told: String in shine:
		(material as ShaderMaterial).set_shader_parameter(told, shine[told])
	for told: String in ["pools", "map_pixels"]:
		(material as ShaderMaterial).set_shader_parameter(told, view.stone.get_shader_parameter(told))


## What the shader is told of a floor that shines, empty for one that doesn't
## (`work`: how it was painted, DungeonArt).
static func worked(map: MapData, work: Dictionary) -> Dictionary:
	var look: String = work["plan"]["look"]
	var pools: Dictionary = work["plan"]["water"]
	if not HIGH.has(look) or DungeonLook.WATER_ABOVE.has(look) and pools.is_empty():
		return {}
	var out := {"high": float(HIGH[look]), "feet": ImageTexture.create_from_image(_feet(work)), "pooled": DungeonLook.WATER_ABOVE.has(look)}
	if look == "crypt":
		out["seeps"] = true
		out["hollows"] = ImageTexture.create_from_image(_hollows(map, (work["rock"] as Image).get_size()))
	return out


func _wear() -> void:
	name = "polished_floor"
	material = ShaderMaterial.new()
	(material as ShaderMaterial).shader = preload("res://shaders/polished.gdshader")
	(material as ShaderMaterial).set_shader_parameter("edge", float(EDGE))


## The dungeon's picture, a texel a pixel: how far out from the foot of the wall
## over it each lies, and whether it is bare stone.
static func _feet(work: Dictionary) -> Image:
	var size: Vector2i = (work["rock"] as Image).get_size()
	var out := Image.create(size.x, size.y, false, Image.FORMAT_RG8)
	out.fill(Color(0, 1, 0))
	var high: int = HIGH[work["plan"]["look"]]
	var rows := Image.create(size.x, high, false, Image.FORMAT_RG8)
	for row in high:
		rows.fill_rect(Rect2i(0, row, size.x, 1), Color((row + 1) / 255.0, 1, 0))
	for run: Array in work["runs"]:
		# No further than the ground runs, nor than the wall is high.
		out.blit_rect(rows, Rect2i(0, 0, run[1], mini(high, mini(run[4] - run[3], run[3] - run[2]))), Vector2i(run[0], run[3]))
	for cell: Vector2i in work["plan"]["flats"]:
		if String(work["plan"]["flats"][cell]).begins_with("carpet"):
			out.fill_rect(Rect2i(cell * MapView.TILE + Vector2i.ONE * EDGE, Vector2i.ONE * MapView.TILE), Color(0, 0, 0))
	return out


## How low each pixel of a crypt's floor lies (over the shader's WATERLINE, water
## stands): worn before most of its lamps, for their flames to lie in, and here
## and there on its floor, no two alike.
static func _hollows(map: MapData, size: Vector2i) -> Image:
	var lies := FastNoiseLite.new()
	lies.seed = hash(map.id)
	lies.frequency = 0.03
	lies.fractal_octaves = 2
	# Wider than deep, as the floor is seen.
	var out := lies.get_image(size.x / 2, size.y)
	out.resize(size.x, size.y, Image.INTERPOLATE_CUBIC)
	out.convert(Image.FORMAT_RGBA8)
	var worn := Image.create(HOLLOW.x, HOLLOW.y, false, Image.FORMAT_RGBA8)
	for y in HOLLOW.y:
		for x in HOLLOW.x:
			var off := (Vector2(x + 0.5, y + 0.5) / Vector2(HOLLOW) * 2.0 - Vector2.ONE).length()
			worn.set_pixel(x, y, Color(1, 1, 1, clampf(1.5 * (1.0 - off), 0.0, 0.8)))
	for cell: Vector2i in map.grid:
		var at := cell * MapView.TILE + Vector2i.ONE * EDGE - HOLLOW / 2
		if map.grid[cell] == "lamp" and hash(cell) % 3 > 0:
			out.blend_rect(worn, Rect2i(Vector2i.ZERO, HOLLOW), at + Vector2i(8, 2 * MapView.TILE + 16))
		elif hash(cell) % 37 == 0:
			out.blend_rect(worn, Rect2i(Vector2i.ZERO, HOLLOW), at)
	out.convert(Image.FORMAT_R8)
	return out


## The walls, told from the rest by their red.
func _draw() -> void:
	draw_texture(_walls, -Vector2.ONE * EDGE, Color(0, 1, 1))


## With the lamps, once they hang.
func _stones() -> void:
	super()
	if _flames == null:
		_flames = Node2D.new()
		_flames.use_parent_material = true
		_flames.draw.connect(_draw_flames)
		add_child(_flames)
		var tone := DungeonLayer.lamp_tone(view.data.id)
		(material as ShaderMaterial).set_shader_parameter("burns", Vector3(tone.r, tone.g, tone.b))


## Each lamp's flame upside down, as far out from the wall's foot as it burns
## over it.
func _draw_flames() -> void:
	var art := DungeonArt.family(view.dressing["look"])
	var about := WorldArt.about(art, "lamp")
	# The part of its picture its flame is in.
	var top: int = about["flame"][1] - MapView.TILE / 2
	var from := Rect2(about["at"][0], about["at"][1] + top, about["at"][2], MapView.TILE)
	for cell in view.wall_torches:
		var under := cell + Vector2i(0, 2)
		if String(view.dressing["flats"].get(under, "")).begins_with("carpet"):
			continue
		# Its picture lies a pixel out of its cell, from the one above it down.
		var on := Rect2(Vector2(under * MapView.TILE) - Vector2(1, top), Vector2(from.size.x, -from.size.y * RUNS))
		_flames.draw_texture_rect_region(load(WorldArt.LIT % art), on, from, Color(1, 0, 1, FLAME))
		var glow := DungeonLayer.torch_glow()
		_flames.draw_texture(glow, on.position + Vector2(about["flame"][0], from.size.y / 2.0 * RUNS) - glow.get_size() / 2.0, Color(1, 0, 1, GLOW))


func shows(at: Vector2) -> bool:
	var cell := Packs.cell_of(at)
	if DungeonLook.WATER_ABOVE.has(view.dressing["look"]):
		return range(3).any(func(down: int) -> bool: return _wet(cell + Vector2i(0, down)))
	return Rect2i(Vector2i.ZERO, view.data.size).has_point(cell)


## Whether water stands on `cell` of a sea cave, or may when the tide is in.
func _wet(cell: Vector2i) -> bool:
	return view.data.shallows.has(cell) or view.data.grid.get(cell, "") in [Tide.DEEP, Tide.RAFT, Tide.FORD]


## Whoever wades turns about their waterline.
func _below(figure: Node2D) -> float:
	return -2.0 * Wading.sunk(figure.get("sprite")) if figure.get("sprite") is AnimatedSprite2D else 0.0


func _shown_of(i: int, _at: Vector2) -> float:
	if DungeonLook.WATER_ABOVE.has(view.dressing["look"]):
		return maxf(lerpf(0.85, 0.0, i * STRIP / HIGH["sea"]), 0.0)
	return GLEAMS[i] if i < GLEAMS.size() else 0.0


## The sea as it stands now (Tide, Flood).
func _follow_ground() -> void:
	if view.dressing["look"] != "sea":
		return
	for told: String in ["tide", "tideway"]:
		(material as ShaderMaterial).set_shader_parameter(told, view.stone.get_shader_parameter(told))
