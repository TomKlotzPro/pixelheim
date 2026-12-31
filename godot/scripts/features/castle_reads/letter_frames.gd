class_name LetterFrames
## areas: rooms quest
## Maren's five letters on the wall of the castle's library: five frames, one
## for each in the story's order, empty until its letter is delivered.

const ROOM := "castle_library"
const EMPTY := "frame_empty"
const FRAMED := "frame_letter"


## The letters' quests as they hang: the four, then Morvax's.
static func quests() -> Array[Dictionary]:
	return Letters.all() + [Letters.fifth_quest()]


static func delivered(i: int, progression: ProgressionState) -> bool:
	return Letters.found(progression) and Letters.delivered(quests()[i], progression)


## Each empty frame of a room's `pieces` holds its letter once it is delivered (RoomsLayer, as the room is laid).
static func fill(pieces: Array, progression: ProgressionState) -> void:
	var frames := pieces.filter(func(piece: Dictionary) -> bool: return piece["name"] == EMPTY)
	for i in frames.size():
		if delivered(i, progression):
			frames[i]["name"] = FRAMED


## Where the frames hang, two cells high as the wall is.
static func places() -> Array[Rect2i]:
	var out: Array[Rect2i] = []
	for laid: Array in RoomArt.layouts()[ROOM]["pieces"]:
		if laid[0] == EMPTY:
			var hung: Rect2i = RoomArt.piece(laid)["cells"]
			out.append(Rect2i(hung.position, Vector2i(hung.size.x, 2)))
	return out
