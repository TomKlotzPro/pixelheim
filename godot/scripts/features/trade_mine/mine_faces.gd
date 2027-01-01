class_name MineFaces
extends MapLayer
## areas: trade town dungeon
## The rock of each face where it stands (Mining.faces), three cells wide: bare at the places
## whose turn hasn't come, its ore out at the one that shows, its timbers in where one opened it.

const ART := "mine_places"
const GROUP := &"mine_faces"
const WIDE := 3
## By Hilda's wall in the village, where the cart tips out what came up.
const HEAP := Vector2(63.5, 18.9) * TILE


## The ground each takes, always: what grows and who walks goes round.
func plan(view: MapView, slices: Slicer) -> void:
	slices.add("plan_mine_faces", func() -> void:
		for row: Dictionary in _here(view.data):
			for index: int in row["at"].size():
				for cell in cells(row, index):
					view.data.covered[cell] = true)


func build(view: MapView, slices: Slicer) -> void:
	slices.add("mine_faces", func() -> void:
		dress(view)
		for row: Dictionary in _here(view.data):
			for index: int in row["at"].size():
				for cell in cells(row, index):
					block(view, cell))


static func _here(map: MapData) -> Array:
	return Mining.faces().filter(func(row: Dictionary) -> bool: return row["mapId"] == map.id)


## What each takes: as wide as it looks, and a row behind, where somebody would be lost to sight.
## A lesson's own stands in its gallery's wall.
static func cells(row: Dictionary, index: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var more := 0 if row.has("tale") else 1
	for x in range(-more, WIDE + more):
		for up in 1 + more:
			out.append(Vector2i(row["at"][index][0] + x, row["at"][index][1] - up))
	return out


## Each as it is today, over what was there.
static func dress(view: MapView) -> void:
	for old: Node in view.actors.get_children():
		if old.is_in_group(GROUP):
			view.actors.remove_child(old)
			old.queue_free()
	var day := Gathering.day_of(GameState.world.steps)
	for row: Dictionary in _here(view.data):
		for index: int in row["at"].size():
			var look: String = ("rock_" if Mining.shows(row["id"], day, GameState.hero) == index else "niche_" if Mining.is_niche(row["id"], index, day, GameState.hero) else "bare_") + row["rock"]
			if row.has("tale"):
				look = row["id"] + ("_open" if Mining.opened(row["id"], GameState.hero) > 0 else "")
			var foot := Vector2((row["at"][index][0] + WIDE / 2.0) * TILE, (row["at"][index][1] + 1.0) * TILE)
			_stand(view, look, foot)
			if Mining.cart_by(row["id"], index, GameState.world.steps, GameState.hero):
				_stand(view, "cart", foot + Vector2(-50, 6))
			if row["id"] == "heart" and Tales.told(row["tale"], GameState):
				_stand(view, "board", foot + Vector2(0, -60))
	if view.data.id == "town" and Mining.heap_lies(GameState.world.steps, GameState.hero):
		_stand(view, "heap", HEAP)


static func _stand(view: MapView, piece: String, foot: Vector2) -> void:
	var sprite := WorldArt.sprite(ART, piece)
	sprite.name = "mine_" + piece
	sprite.position = foot
	sprite.add_to_group("decor")
	sprite.add_to_group(GROUP)
	view.actors.add_child(sprite)


## The face that shows at `cell` of `map`, or that a lesson is asked of there, {} for none.
static func at(map: MapData, cell: Vector2i) -> Dictionary:
	var day := Gathering.day_of(GameState.world.steps)
	for row: Dictionary in _here(map):
		var index := Mining.shows(row["id"], day, GameState.hero)
		if Mining.lesson(row["id"], GameState) != "":
			index = maxi(index, 0)
		if index >= 0 and cell in cells(row, index):
			return row
	return {}
