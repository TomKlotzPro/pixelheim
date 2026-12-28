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
## How much of a lamp's flame it throws back, drawn how much longer (stone is no
## looking-glass: a light runs in it), and how much of the glow round it.
const FLAME := 0.3
const RUNS := 1.75
const GLOW := 0.9

var _walls: Texture2D
var _flames: Node2D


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


## With the lamps, once they hang.
func _stones() -> void:
	super()
	if _flames == null:
		_flames = Node2D.new()
		# They shine by themselves, there as on the wall.
		_flames.material = Lights.glow()
		_flames.draw.connect(_draw_flames)
		add_child(_flames)


## Each lamp's flame upside down, as far out from the wall's foot as it burns
## over it.
func _draw_flames() -> void:
	var art := DungeonArt.family(view.dressing["look"])
	var about := WorldArt.about(art, "lamp")
	var from := Rect2(about["at"][0], about["at"][1], about["at"][2], MapView.TILE)
	for cell in view.wall_torches:
		var under := cell + Vector2i(0, 2)
		if String(view.dressing["flats"].get(under, "")).begins_with("carpet"):
			continue
		# Its picture lies a pixel out of its cell, from the one above it down.
		var on := Rect2(Vector2(under * MapView.TILE) - Vector2(1, 0), Vector2(from.size.x, -from.size.y * RUNS))
		_flames.draw_texture_rect_region(load(WorldArt.LIT % art), on, from, Color(1, 1, 1, FLAME))
		var glow := DungeonLayer.torch_glow()
		_flames.draw_texture(glow, on.position + Vector2(about["flame"][0], (from.size.y - about["flame"][1]) * RUNS) - glow.get_size() / 2.0, Color(1, 1, 1, GLOW))


func shows(at: Vector2) -> bool:
	return Rect2i(Vector2i.ZERO, view.data.size).has_point(Packs.cell_of(at))


func _shown_of(i: int, _at: Vector2) -> float:
	return GLEAMS[i] if i < GLEAMS.size() else 0.0


func _follow_ground() -> void:
	pass
