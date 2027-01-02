class_name WindowLight
extends PointLight2D
## areas: dungeon +vault_3*
## What a window of coloured glass throws on the floor before it: its own
## picture (the piece's lit one, `throws` of it), laid down and drawn out as
## light is, and whoever crosses it crosses its colours.

## How much longer than it is high it lies, how far from its foot, and to the side.
const LIES := Vector2(1.25, 0.78)
const FROM := Vector2(10, 44)
const STRONG := 2.1

static var _thrown := {}


func _init(art: String, piece: String) -> void:
	name = "window_light"
	texture = thrown(art, piece)
	position = FROM
	blend_mode = Light2D.BLEND_MODE_MIX
	height = Lights.RELIEF_HEIGHT


func _process(_delta: float) -> void:
	energy = ReignsLayer.strong(STRONG)


## The glass of `piece`, its leads left dark, each pane a little into the next.
static func thrown(art: String, piece: String) -> Texture2D:
	if not _thrown.has(piece):
		var at: Array = WorldArt.about(art, piece)["at"]
		var of: Array = WorldArt.about(art, piece)["throws"]
		var glass := (load(WorldArt.LIT % art) as Texture2D).get_image().get_region(Rect2i(int(at[0]) + int(of[0]), int(at[1]) + int(of[1]), int(of[2]), int(of[3])))
		glass.convert(Image.FORMAT_RGBA8)
		var size := Vector2i(Vector2(glass.get_size()) * LIES)
		glass.resize(size.x / 3, size.y / 3, Image.INTERPOLATE_TRILINEAR)
		glass.resize(size.x, size.y, Image.INTERPOLATE_CUBIC)
		_thrown[piece] = ImageTexture.create_from_image(glass)
	return _thrown[piece]
