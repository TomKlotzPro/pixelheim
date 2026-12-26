class_name AshArt
## areas: travel field +blackiron* +overworld* +mountain_road*
## What a mine stands in (PIX-308): the timber shoring at a working's face,
## boarded across, and the spoil heaped at its foot; and the beam that fell on
## Bram. Drawn here a pixel a letter: a dark outline, light from the top left.

## The colours: K his dark outline; the burnt wood, charred to grey where
## the light catches it (N X P); ash heaped at a foot (Q); timber, his
## woods (L W M D) and the dark behind boards (O); an ember's or ore's glint
## (E F).
const INKS := {
	"K": Color("2e2036"), "N": Color("3b3134"), "X": Color("54443f"), "P": Color("8f8780"),
	"Q": Color("6f6862"),
	"L": Color("c18f4f"), "W": Color("966a3a"), "M": Color("79542d"), "D": Color("644227"), "O": Color("1d1a20"),
	"E": Color("e0743a"), "F": Color("e8b04a"),
}
## A working's face: timber posts and a lintel shoring the rock, the way
## in boarded across.
const SHORING := [
	"................",
	"................",
	"KKKKKKKKKKKKKKKK",
	"KLLLLLLLLLLLLLLK",
	"KWWWWWWWWWWWWWWK",
	"KKKKKKKKKKKKKKKK",
	".KLWK......KLWK.",
	".KLWKOOOOOOKLWK.",
	".KLWKMMMMMMKLWK.",
	".KLWKDDDDDDKLWK.",
	".KLWKOOOOOOKLWK.",
	".KLWKMMMMMMKLWK.",
	".KLWKDDDDDDKLWK.",
	".KLWKOOOOOOKLWK.",
	".KLWK......KLWK.",
	".KKKK......KKKK.",
]
## Spoil heaped at a working's foot, low on the ground: a broad heap, and a
## small one with a glint of ore in it.
const SPOIL_A := [
	"......KKK.......",
	"....KKQPQKK.....",
	"...KQPQNQPQK....",
	"..KQPNQQXNQPK...",
	".KQNQPQNQQNQQK..",
	".KNQQNXQPNQXNQK.",
	"KNXNNQNNQNNXNNNK",
	".KKKKKKKKKKKKKK.",
]
const SPOIL_B := [
	".........KKK....",
	"..KKK...KQPQK...",
	".KQPQK.KQPFQNK..",
	"KQPNQNKQNQQNXNK.",
	"KNQXNNQNXNNQNNK.",
	".KKKKKKKKKKKKK..",
]
## The burning beam across Bram on the Night of Ash (PIX-515): a charred
## log, its end's rings warm to the west, embers in its cracks.
const BEAM := [
	"..KKKKKKKKKKKKKKKK..",
	".KDDKXNXNXXNXNXXNXK.",
	"KDMDKXXNKXNXXNXXNXNK",
	"KMLMKNNNNNEKNNNNXNNK",
	"KDMDKNNNNNNNNKNNENNK",
	".KDDKNXNXNNNNNNNNNK.",
	"..KKKKKKKKKKKKKKKK..",
]
const TILE := 16

static var _textures := {}


## A piece's picture by name: "shoring", "spoil_a", "spoil_b" or "beam", made
## once a session.
static func texture(name: String) -> Texture2D:
	if not _textures.has(name):
		_textures[name] = ImageTexture.create_from_image(draw(name))
	return _textures[name]


## Piece `name`, drawn: 16 px wide, a cell tall; the beam its own rows and no
## more.
static func draw(name: String) -> Image:
	var rows: Array = []
	var height := TILE
	match name:
		"shoring":
			rows = SHORING
		"spoil_a":
			rows = SPOIL_A
		"spoil_b":
			rows = SPOIL_B
		"beam":
			rows = BEAM
			height = rows.size()
	var image := Image.create((rows[0] as String).length(), height, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	# Feet on the bottom row (the heaps one up, on the ground's middle).
	var top := height - rows.size() - (2 if name.begins_with("spoil") else 0)
	for y in rows.size():
		var line: String = rows[y]
		for x in line.length():
			if INKS.has(line[x]):
				image.set_pixel(x, top + y, INKS[line[x]])
	return image
