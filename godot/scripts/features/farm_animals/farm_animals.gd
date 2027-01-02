class_name FarmAnimals
extends MapLayer
## areas: town night travel field +overworld*
## Pixelheim's farm animals by its age (PIX-387, the village's step 2): hens
## and chicks pecking round the farmhouses and kitchen gardens, sheep on the
## meadow by the river, pigs in the sty by the east field, cows and the bull
## in the field along the river's bank. A few hens in the Hamlet, more
## of everything in the Village, the whole farmyard in the Town and the
## City; none in the Ashes. Each animal has a small patch of the town by
## hand (`HERD`) and wanders it a cell at a time (Herd), never onto a road,
## a door or its step, a villager's place or pacing, a stall, wherever the
## story stands someone (Yards.kept) or what the yards lay. The hero bumps
## into them and they step aside from him (Herd, PIX-389); they're no
## foes. On the Reach (PIX-397) a few graze the farmland round the walls
## (Farmland): sheep in the pasture by the north road from the Village,
## hens in the farmstead's yard, cows under the orchard's trees in the City;
## and Wren's horse, wherever Wren is. Drawn by our own hand (assets/world/beasts/). The
## plan is pure (`plan_herd`).

## Each sheet's kind, as the report counts them.
const KINDS := {"hen_white": "hen", "hen_brown": "hen", "chick": "chick", "sheep": "sheep", "pig": "pig", "cow": "cow", "bull": "bull", "horse": "horse"}

## Their patches: Maren's back yard; inside the sty fenced between the east
## field, the road and the wall (the town map's, its gate on the road); the
## lane between the two cottages and their gardens; the yard behind the
## house by the inn; the meadow by the east lawn's garden; the field between
## Mirelle's bank and the river, below where one practises (PracticeGround), a row
## clear of the straw man there (Yards.DUMMY) and a column short of the water (a cow
## is wider than its cell: on the last column its tail stood in the river).
const MARENS_YARD := Rect2i(18, 4, 8, 2)
const STY := Rect2i(78, 18, 4, 2)
const COTTAGES := Rect2i(9, 28, 6, 5)
const UPPER_YARD := Rect2i(57, 4, 7, 2)
const MEADOW := Rect2i(50, 28, 8, 5)
const RIVER_FIELD := Rect2i(62, 30, 3, 3)
## Where the sheep graze once the Royal Gardens have their meadow: along the river,
## below the south street's west end (further on they hid the lava's stones, LavaCourse).
const SOUTH_BANK := Rect2i(3, 35, 11, 1)
## The guardhouse and the crown's butt (Yards): with either there the cattle
## have no field left but people to stand on, and are out in the orchard (REACH).
const FIELD_TAKEN: Array[Vector2i] = [Vector2i(62, 31), Vector2i(60, 35)]

## Each animal by hand: its sheet, its patch and the age it comes at.
const HERD := [
	# The Hamlet: a few hens about Maren's and the sty by the east field.
	{"sheet": "hen_white", "pen": MARENS_YARD, "age": 1},
	{"sheet": "hen_brown", "pen": MARENS_YARD, "age": 1},
	{"sheet": "hen_brown", "pen": STY, "age": 1},
	# The Village: chicks, the cottages' hens, sheep, pigs and a cow.
	{"sheet": "chick", "pen": MARENS_YARD, "age": 2},
	{"sheet": "chick", "pen": MARENS_YARD, "age": 2},
	{"sheet": "hen_white", "pen": COTTAGES, "age": 2},
	{"sheet": "hen_brown", "pen": COTTAGES, "age": 2},
	{"sheet": "chick", "pen": COTTAGES, "age": 2},
	{"sheet": "sheep", "pen": MEADOW, "age": 2},
	{"sheet": "sheep", "pen": MEADOW, "age": 2},
	{"sheet": "sheep", "pen": MEADOW, "age": 2},
	{"sheet": "pig", "pen": STY, "age": 2},
	{"sheet": "pig", "pen": STY, "age": 2},
	{"sheet": "cow", "pen": RIVER_FIELD, "age": 2},
	# The Town, and the City after it: the whole farmyard.
	{"sheet": "hen_white", "pen": UPPER_YARD, "age": 3},
	{"sheet": "hen_brown", "pen": UPPER_YARD, "age": 3},
	{"sheet": "chick", "pen": UPPER_YARD, "age": 3},
	{"sheet": "chick", "pen": UPPER_YARD, "age": 3},
	{"sheet": "chick", "pen": COTTAGES, "age": 3},
	{"sheet": "sheep", "pen": MEADOW, "age": 3},
	{"sheet": "sheep", "pen": MEADOW, "age": 3},
	{"sheet": "pig", "pen": STY, "age": 3},
	{"sheet": "cow", "pen": RIVER_FIELD, "age": 3},
	{"sheet": "bull", "pen": RIVER_FIELD, "age": 3},
]
## On the Reach (PIX-397): inside the fences of the pasture by the north
## road (Farmland.PASTURES), under the trees of the orchard below the south
## wall, loose (a fence there closed the way round the town), and in the
## farmstead's yard.
const NORTH_PASTURE := Rect2i(57, 36, 3, 4)
const ORCHARD := Rect2i(37, 58, 9, 4)
const FARMYARD := Rect2i(57, 59, 5, 1)
const REACH := [
	{"sheet": "sheep", "pen": NORTH_PASTURE, "age": 2},
	{"sheet": "sheep", "pen": NORTH_PASTURE, "age": 2},
	{"sheet": "sheep", "pen": NORTH_PASTURE, "age": 3},
	{"sheet": "hen_white", "pen": FARMYARD, "age": 3},
	{"sheet": "hen_brown", "pen": FARMYARD, "age": 3},
	{"sheet": "cow", "pen": ORCHARD, "age": 4},
	{"sheet": "cow", "pen": ORCHARD, "age": 4},
	{"sheet": "cow", "pen": ORCHARD, "age": 4},
]
## Each map's herd.
const HERDS := {"town": HERD, "overworld": REACH}
## Wren's horse, at every age: beside Wren on the Reach until they move in
## (npcs.json), then by their post in the town.
const WREN := "settler_wren"
const WRENS_HORSE := {"overworld": Rect2i(52, 37, 2, 3), "town": Rect2i(42, 8, 2, 2)}


## The town's animals at `age` (GameState.town_tier) on `map`, clear of
## `kept` (`kept_on`), with those who've moved in (`settlers`): {sheet, kind, cell (where it starts), area (the cells
## it may stand on)}, each on a cell of its own. `wary`, with a dragon on a chain up by
## the castle, every hen lives at the other end of the village, in Maren's yard.
static func plan_herd(map: MapData, age: int, kept: Dictionary, settlers: Array = [], wary := false) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not HERDS.has(map.id):
		return out
	var herd: Array = HERDS[map.id]
	if map.id == ("town" if WREN in settlers else "overworld"):
		herd = herd + [{"sheet": "horse", "pen": WRENS_HORSE[map.id], "age": 0}]
	var taken := {}
	for index in herd.size():
		var entry: Dictionary = herd[index]
		if int(entry["age"]) > age:
			continue
		var pen: Rect2i = MARENS_YARD if wary and KINDS[entry["sheet"]] in ["hen", "chick"] else entry["pen"]
		var area := _grazing(map, kept, pen)
		if area.is_empty() and pen == MEADOW:
			area = _grazing(map, kept, SOUTH_BANK)
		elif pen == RIVER_FIELD and FIELD_TAKEN.any(func(cell: Vector2i) -> bool: return kept.has(cell)):
			continue
		# Its first cell spread from its pen-mates': the first free one from
		# a place of its own in the patch, with elbow room if there is any.
		var kind: String = KINDS[entry["sheet"]]
		var free: Array[Vector2i] = []
		for step in area.size():
			var cell := area[(index * 11 + step) % area.size()]
			if not taken.has(cell):
				free.append(cell)
		var roomy := free.filter(func(cell: Vector2i) -> bool: return not elbowed(kind, cell, taken))
		if not free.is_empty():
			var cell: Vector2i = (free if roomy.is_empty() else roomy)[0]
			taken[cell] = true
			out.append({"sheet": entry["sheet"], "kind": kind, "cell": cell, "area": area})
	return out


## The cells of `pen` an animal may stand on.
static func _grazing(map: MapData, kept: Dictionary, pen: Rect2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in range(pen.position.y, pen.end.y):
		for x in range(pen.position.x, pen.end.x):
			if grazes(map, kept, Vector2i(x, y)):
				out.append(Vector2i(x, y))
	return out


## Whether one of `kind` on `cell` would lie across a mate in its row
## (`taken`, but for its `own` cell): all but the hens and chicks are two
## cells long.
static func elbowed(kind: String, cell: Vector2i, taken: Dictionary, own := Vector2i.MIN) -> bool:
	return kind not in ["hen", "chick"] and [cell + Vector2i.LEFT, cell + Vector2i.RIGHT].any(
		func(beside: Vector2i) -> bool: return beside != own and taken.has(beside))


## Whether an animal may stand on `cell`: open ground, no road or square,
## no door nor the step before one, nothing `kept` clear.
static func grazes(map: MapData, kept: Dictionary, cell: Vector2i) -> bool:
	var tile := map.tile_at(cell)
	return map.is_walkable(cell) and tile not in Hamlet.WAYS and not tile.begins_with("door") \
		and not map.portals.has(cell) and not map.tile_at(cell + Vector2i.UP).begins_with("door") and not kept.has(cell)


## What the animals keep clear of on `map`: what a settlement's dressing
## does (Hamlet.kept_on, its patches `decks`), every villager's place and
## pacing and the story's spots at every age (Yards.kept), and the cells of
## what the yards lay (`pieces`, Hamlet.plan's: a hen in the cabbages).
static func kept_on(map: MapData, decks: Variant, pieces: Array) -> Dictionary:
	var out := Hamlet.kept_on(map, decks)
	if map.id == "town":
		out.merge(Yards.kept())
		out.merge(PracticeGround.cells())
	for piece: Dictionary in pieces:
		for cell: Vector2i in piece["cells"]:
			out[cell] = true
			# The children's thing of the season (YearSquare), and the child by it.
			for i in 25 if piece.has("year") else 0:
				out[cell + Vector2i(i % 5 - 2, i / 5 - 2)] = true
	return out


## Where an animal on `cell` steps next in its `area`: a cell beside it no
## other stands on or is bound for (`taken`), by its own `dice`; its own
## cell when there's none.
static func step(area: Array[Vector2i], cell: Vector2i, taken: Dictionary, dice: RandomNumberGenerator) -> Vector2i:
	var open: Array[Vector2i] = []
	for way: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if area.has(cell + way) and not taken.has(cell + way):
			open.append(cell + way)
	return cell if open.is_empty() else open[dice.randi() % open.size()]


## An animal of `sheet` standing on its node, facing `way`: idling, its feet
## on the node's own spot, which it is sorted by.
static func stand(sheet: String, way: String) -> AnimatedSprite2D:
	var spec := {"sheet": "beasts/" + sheet, "family": FigureArt.FAMILY}
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = Figures.frames(spec)
	sprite.offset.y = -FigureArt.feet(spec)
	sprite.material = Npc.rim_material()
	sprite.play("idle_" + way)
	var shadow := EnemyDrawing.ground_shadow(sprite, 1.0, sprite.offset.y)
	shadow.show_behind_parent = true
	sprite.add_child(shadow)
	return sprite


## The herd, wandering among the actors once the yards are laid.
func build(view: MapView, slices: Slicer) -> void:
	if not HERDS.has(view.data.id):
		return
	slices.add("decor_animals", func() -> void:
		var kept := kept_on(view.data, view.patch_decks, view.hamlet["pieces"])
		if GameState.town_tier() >= Sparrows.AGE:
			var flocks := Sparrows.new(view.data, kept, view.actors)
			view.actors.add_child(flocks)
			view.set_meta("sparrows", flocks)
		var herd := plan_herd(view.data, GameState.town_tier(), kept, GameState.settlement.settlers, Finale.leashed(GameState.progression))
		# Put in by the hero today (the hand lent to Bram), they stay in.
		if view.data.id == "town" and Hands.lent("flock", GameState):
			herd = herd.filter(func(one: Dictionary) -> bool: return one["kind"] != "sheep")
		if herd.is_empty():
			return
		var node := Herd.new(herd, view.actors)
		view.actors.add_child(node)
		view.set_meta("herd", node)
		if view.data.id == "overworld":
			GameState.settlers_changed.connect(node.see_off_horse.bind(view.data)))


## Asleep where they stand from dusk's end to dawn, the sparrows gone to
## roost.
func set_night(view: MapView, night: bool) -> void:
	for who: String in ["herd", "sparrows"]:
		# get_meta's default can't be null: a missing key with it is an error.
		var them: Variant = view.get_meta(who) if view.has_meta(who) else null
		if is_instance_valid(them):
			them.sleep(night)
