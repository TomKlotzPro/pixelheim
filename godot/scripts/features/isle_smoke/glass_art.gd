class_name GlassArt
## areas: travel town
## A piece of blown glass as it is seen (shaders/blown_glass.gdshader): on the bench in
## the hands, or hung somewhere, small and alight.

## Its tones by grain (Glass.GRAINS), from dark to light: the paintbox's.
const TONES: Array = [
	["24427e", "2f7cc0", "56bfec", "aeeeff"], ["a34e30", "d9852e", "f4b63e", "fff4b4"], ["1a7446", "2b9a42", "5ec945", "effcae"],
	["6e2039", "c13f38", "e3673f", "fba465"], ["4f2a96", "7d4ad6", "ae86ff", "e6d6ff"], ["4f7db0", "84b2d4", "b4d8e8", "fbffff"],
]
## The bench's pixels to one of a hung piece's.
const HUNG := 0.26

static var _white: ImageTexture


## An empty piece in a box of `box` pixels.
static func blank(box: Vector2) -> Sprite2D:
	if _white == null:
		var dot := Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
		dot.fill(Color.WHITE)
		_white = ImageTexture.create_from_image(dot)
	var out := Sprite2D.new()
	out.texture = _white
	out.centered = false
	out.scale = box
	var look := ShaderMaterial.new()
	look.shader = preload("res://shaders/blown_glass.gdshader")
	look.set_shader_parameter("box", box)
	out.material = look
	return out


static func grain(look: ShaderMaterial, colour: int) -> void:
	var tones := PackedVector3Array()
	for hex: String in TONES[clampi(colour, 0, TONES.size() - 1)]:
		var tone := Color(hex)
		tones.append(Vector3(tone.r, tone.g, tone.b))
	look.set_shader_parameter("tones", tones)


## `row` (Glass.piece) hung on a cord so long, its origin where the cord is tied.
static func hung(row: Dictionary, cord := 4, size := HUNG) -> Node2D:
	var shape := Vector4(maxf(2.5, float(row["r"]) * size), maxf(5.0, float(row["l"]) * size), float(row["d"]) / 100.0, float(row["b"]) * size)
	var box := Vector2(ceilf(shape.x * 2.0 + shape.w * 2.0) + 4.0, ceilf(shape.y) + 2.0)
	var out := Node2D.new()
	out.name = "blown"
	var string := ColorRect.new()
	string.color = Color("bfa585")
	string.size = Vector2(1, cord + 1)
	string.mouse_filter = Control.MOUSE_FILTER_IGNORE
	out.add_child(string)
	var glass := blank(box)
	glass.position = Vector2(-floorf(box.x / 2.0), cord)
	var look := glass.material as ShaderMaterial
	look.set_shader_parameter("from", Vector2(floorf(box.x / 2.0) + 0.5, 0.0))
	look.set_shader_parameter("shape", shape)
	look.set_shader_parameter("hat", float(row.has("hat")))
	grain(look, int(row["c"]))
	out.add_child(glass)
	return out
