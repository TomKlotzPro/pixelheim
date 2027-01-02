class_name SignsLayer
extends MapLayer
## areas: town rooms travel +town-age*
## What a map has to read: what each door's sign says as the hero walks up
## (its nameplate; the board itself hangs on the house, HouseArt.raise), and
## what the story leaves on a wall (mark_walls); MapView's `signs` and
## `set_pieces` units.

## The signs' root and what they say, a dungeon's stairs and ways out lit and
## signed with them.
func build(view: MapView, slices: Slicer) -> void:
	slices.add("signs", func() -> void:
		view.props = Node2D.new()
		view.under.add_child(view.props)
		_read_doors(view)
		DungeonLayer.light_stairs(view)
		# A dungeon's ways straight out, once its boss is down: lit.
		for cell: Vector2i in Depths.exits(view.data):
			DungeonLayer.light_way_out(view, cell))


## What each signed door says: the place's name and who keeps it; and at a home's,
## whose it is.
static func _read_doors(view: MapView) -> void:
	view.door_signs = []
	var ruins: Array[Dictionary] = []
	if view.data.id == "town":
		ruins = Town.ruins(Town.done_projects(GameState.settlement))
	for sign_def: Dictionary in ShopSign.standing(Interactables.signs_on(view.data.id, GameState.household.owns_house(), Crowning.lives_in_castle(GameState.settlement)), ruins):
		var door := Vector2i(int(sign_def["x"]), int(sign_def["y"]))
		var target: Dictionary = view.data.portals.get(door, {})
		var told := ShopSign.about(sign_def["label"], String(target.get("mapId", "")), GameState.household.owns_house(), int(GameState.settlement.house.get("tier", 1)))
		view.door_signs.append({"door": door, "name": told["name"], "about": told["about"], "label": sign_def["label"], "node": null})
	for id: String in Homes.all():
		var home := Homes.of(id)
		var door := Homes.at(home["door"])
		# Not what lies under a hatch: its plate stood on Hessa's head.
		if home["mapId"] == view.data.id and home.has("name") and not home.get("under", false) and (view.data.portals.has(door) or Homes.entered_by(view, door) != ""):
			view.door_signs.append({"door": door, "name": home["name"], "about": home.get("says", ""), "label": "", "node": null, "over": float(home.get("over", TILE))})


## A house whose deed was just signed: its plate stops asking for a buyer.
static func sold(view: MapView, door: Vector2i) -> void:
	for plate: Dictionary in view.door_signs:
		if plate["door"] == door:
			plate.merge(ShopSign.about("HOME", "", true), true)


## What the story leaves on a wall to be read (Letters.drawn_on): Morvax's
## tally marks over his forge's back wall, drawn here in code over the wall's
## face. E reads them (WorldInteraction's readings).
static func mark_walls(view: MapView) -> void:
	for piece: Dictionary in Letters.drawn_on(view.data.id):
		if piece["look"] == "tally":
			view.tally_marks = TallyMarks.new()
			view.tally_marks.rect = piece["rect"]
			# A red stroke for each of the courier's ember lamps.
			view.tally_marks.fresh = Routes.lamps(GameState.settlement).size()
			view.ground.add_child(view.tally_marks)


## Fifty years of tally marks scratched into a wall: rows of fives across
## `rect` (cells), four strokes and the fifth across them, in whole art
## pixels, pale where the stone is cut; the newest row runs out part-way (the
## counting isn't done), then a red stroke for each of the courier's lamps
## (`fresh`), in fives too.
class TallyMarks extends Node2D:
	const INK := Color(0.8, 0.78, 0.77, 0.9)
	const FRESH := Color(0.75, 0.27, 0.23, 0.95)
	var fresh := 0
	## A stroke's height, and the room a five takes with the gap after it.
	const STROKE := 4
	const GROUP := 9
	## Each row's top, in pixels down the wall cell: on the plaster, above
	## the wall's dark foot.
	const ROWS := [1, 6]
	## How many fives the newest row has before it stops.
	const LAST_ROW_GROUPS := 7
	var rect := Rect2i()

	func _draw() -> void:
		var left := rect.position.x * TILE + 3
		var groups := int((rect.size.x * TILE - 6) / GROUP)
		for row in ROWS.size():
			var top := rect.position.y * TILE + int(ROWS[row])
			var last := row == ROWS.size() - 1
			var count := LAST_ROW_GROUPS if last else groups
			for group in count:
				_five(left + group * GROUP, top, 5, INK)
			if last:
				# Two strokes of the next five: still counting.
				_five(left + count * GROUP, top, 2, INK)
				# As many as the wall has room for: "I've started on the door."
				for group in mini(ceili(fresh / 5.0), groups - count - 1):
					_five(left + (count + 1 + group) * GROUP, top, mini(fresh - group * 5, 5), FRESH)

	## `strokes` of a five at `x`: up to four upright, the fifth across them,
	## a pixel a step.
	func _five(x: int, top: int, strokes: int, ink: Color) -> void:
		for stroke in mini(strokes, 4):
			draw_rect(Rect2(x + stroke * 2, top, 1, STROKE), ink)
		if strokes == 5:
			for step in 8:
				draw_rect(Rect2(x - 1 + step, top + STROKE - 1 - int(step * STROKE / 8.0), 1, 1), ink)
