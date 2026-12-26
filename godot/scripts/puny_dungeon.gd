class_name PunyDungeon
## areas: field travel combat
## Shade's Puny Dungeon (assets/puny/dungeon, CC0, PIX-130): what the world
## outside still borrows of it - the stone walls and floors of ruins under the
## open sky, a mine's winch, the props by a cave's mouth. The dungeons
## themselves are ours (DungeonArt).

const SHEET := "res://assets/puny/dungeon/punyworld-dungeon-tileset.png"
const TSX := "res://assets/puny/dungeon/puny-dungeon-tiles.tsx"
const COLUMNS := 26

const FLOORS := [4, 5, 6, 7, 30, 31, 32, 33, 56, 57, 58, 59, 82, 83, 84, 85]
## Plain stone, the floor under ruins.
const FLOOR := 4
## Wall face (floor to the south); a lone column's foot when it runs north.
const FACE := [78, 79, 80, 81]

const POT := 517
const WHEEL := 466
## An iron-banded timber post (the pithead's winch stands on two, PIX-290).
const POST := 513

static var _sheet: PunySheet


static func sheet() -> PunySheet:
	if _sheet == null:
		_sheet = PunySheet.new(SHEET, TSX, COLUMNS)
	return _sheet
