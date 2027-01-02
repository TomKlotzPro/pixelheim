class_name PracticeGround
extends MapLayer
## areas: town combat
## What stands on the practice ground all day (Practice), between the last house and the river:
## three posts and a rope, and what each way of swinging a weapon is practised on. It gets
## better with the village's age; once the crown has its muster yard there, the straw is the
## crown's.

const FAMILY := "practice"
const CANDLE := "stone_2"
## The ropes' middle, and what one faces to begin: {cell: its picture}. The crown's own dummy
## stands in for the first. None stands behind another (the lid hid the candle), and the candle
## is put away while one plays (PracticePlay): it is no eighth of the seven.
const ROPES := Vector2(1038, 364)
const THINGS := {Yards.DUMMY: "rest_straw", Vector2i(66, 29): "rest_lid", Vector2i(66, 27): CANDLE}
## Where one practises, and where whoever teaches stands (PracticePlay.STANDS): the herd
## keeps off both.
const GROUND := Rect2i(62, 21, 5, 7)
const BESIDE := Rect2i(59, 26, 3, 2)


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id != "town" or not Practice.there(GameState):
		return
	slices.add("practice", func() -> void:
		var age := GameState.settlement.town_tier
		if age > 1:
			var worn := WorldArt.sprite(FAMILY, "ground")
			worn.position = PracticePlay.MIDDLE
			worn.add_to_group("decor")
			view.under.add_child(worn)
		_stand(view, "ropes_%d" % (1 if age < 2 else 2 if age < Town.MAX_TIER else 3), ROPES)
		for x in [64, 65]:
			block(view, Vector2i(x, 22))
		for cell: Vector2i in things():
			if things()[cell] != "":
				_stand(view, things()[cell], Vector2((cell.x + 0.5) * TILE, (cell.y + 1.0) * TILE - 2.0))
				block(view, cell))


static func cells() -> Dictionary:
	var out := {}
	for patch: Rect2i in [GROUND, BESIDE]:
		for i in patch.get_area():
			out[patch.position + Vector2i(i % patch.size.x, i / patch.size.x)] = true
	for cell: Vector2i in THINGS:
		out[cell] = true
	return out


static func _stand(view: MapView, piece: String, foot: Vector2) -> void:
	var sprite := WorldArt.sprite(FAMILY, piece)
	sprite.name = "practice_" + piece
	sprite.position = foot
	sprite.material = see_through_material()
	sprite.add_to_group("decor")
	view.actors.add_child(sprite)
	cast(view, foot, WorldArt.size(FAMILY, piece).x * 0.6, WorldArt.size(FAMILY, piece).y * 0.6)


## What may be faced there now: {cell: its picture, "" for the crown's own}. No straw
## once the guardhouse stands on its ground (Yards).
static func things() -> Dictionary:
	var out := THINGS.duplicate()
	if GameState.has_seen(Guard.HOUSE) and Yards.PIECES.any(func(piece: Dictionary) -> bool: return piece.get("needs", "") == Guard.HOUSE and int(piece["age"]) <= GameState.settlement.town_tier):
		out.erase(Yards.DUMMY)
	elif Royal.stands(Royal.YARD, GameState.settlement):
		out[Yards.DUMMY] = ""
	return out
