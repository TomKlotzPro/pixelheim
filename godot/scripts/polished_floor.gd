class_name PolishedFloor
extends IceMirror
## areas: dungeon +vault*
## The Kings' Vault's floor, polished for kings: it throws back the walls from
## their feet, columns, banners and all, and whoever and whatever stands on it
## (as black ice does); a carpet throws nothing back.

## How far out from its foot a wall shows, in pixels.
const HIGH := 40
## How much shows of each strip of who stands there, from the foot on.
const GLEAMS: Array[float] = [0.62, 0.54, 0.45, 0.36, 0.27, 0.18, 0.1, 0.05]
const EDGE := DungeonArt.EDGE * MapView.TILE

var _walls: Texture2D


## `rock`: the dungeon's walls in one picture; `work`: how it was painted
## (DungeonArt).
func _init(of: MapView, rock: Texture2D, work: Dictionary) -> void:
	super(of)
	_walls = rock
	(material as ShaderMaterial).set_shader_parameter("feet", ImageTexture.create_from_image(_feet(work)))


func _wear() -> void:
	name = "polished_floor"
	material = ShaderMaterial.new()
	(material as ShaderMaterial).shader = preload("res://shaders/polished.gdshader")
	(material as ShaderMaterial).set_shader_parameter("edge", float(EDGE))
	(material as ShaderMaterial).set_shader_parameter("high", float(HIGH))


## The dungeon's picture, a texel a pixel: how far out from the foot of the wall
## over it each lies, and whether it is bare stone.
static func _feet(work: Dictionary) -> Image:
	var size: Vector2i = (work["rock"] as Image).get_size()
	var out := Image.create(size.x, size.y, false, Image.FORMAT_RG8)
	out.fill(Color(0, 1, 0))
	var rows := Image.create(size.x, HIGH, false, Image.FORMAT_RG8)
	for row in HIGH:
		rows.fill_rect(Rect2i(0, row, size.x, 1), Color((row + 1) / 255.0, 1, 0))
	for run: Array in work["runs"]:
		out.blit_rect(rows, Rect2i(0, 0, run[1], mini(HIGH, run[4] - run[3])), Vector2i(run[0], run[3]))
	for cell: Vector2i in work["plan"]["flats"]:
		if String(work["plan"]["flats"][cell]).begins_with("carpet"):
			out.fill_rect(Rect2i(cell * MapView.TILE + Vector2i.ONE * EDGE, Vector2i.ONE * MapView.TILE), Color(0, 0, 0))
	return out


## The walls, told from the rest by their red.
func _draw() -> void:
	draw_texture(_walls, -Vector2.ONE * EDGE, Color(0, 1, 1))


func shows(at: Vector2) -> bool:
	return Rect2i(Vector2i.ZERO, view.data.size).has_point(Packs.cell_of(at))


func _shown_of(i: int, _at: Vector2) -> float:
	return GLEAMS[i] if i < GLEAMS.size() else 0.0


func _follow_ground() -> void:
	pass
