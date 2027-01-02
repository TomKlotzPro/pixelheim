extends GutTest
## Nothing is set down on another thing. A signpost stood in a pot's fire, the
## kings' gate over a camp, a hedge across the post house's door: each was laid
## by its own hand, right by itself, and the player found them one at a time
## (Tom, 2027-01-02). So every map is drawn here as a new hero finds it and as
## they leave it, everything built, asked and brought home, and the ground each
## thing takes is read off its picture (Footing), whoever laid it; what one reads,
## opens or picks up is not lost behind another either (a chest under the shafts'
## black rock). What else hides or crowds is for the eye: tools/footing.py points.

## Two things may lean on each other, a pile against a wall: by a quarter of the
## narrower one's ground.
const LEANS := 0.25
## Less than this in depth, in pixels, and one stands behind the other.
const DEEP := 3.0
## What nobody sets down: who walks, and what grows.
const WALKS: Array[String] = ["folk/", "beasts/", "foes/", "bosses/", "great/", "hero/", "pets/", "figure", "player"]
const GROWS := "nature/"
## What one has to see to read it, open it or pick it up, and how much of it may be hidden.
const TOLD := "/(chest|slate|stand$|notice|signpost|pouch|letter|find_|board)"
const HALF := 0.5
## Where things may stand on the village's stones: the square, the shrine's court, the
## bank's and the king's. Anywhere else a stone is for walking on, but for what is set
## against a wall, its foot no further from it than this.
const COURTS: Array[Rect2i] = [Rect2i(31, 20, 20, 14), Rect2i(6, 3, 11, 8), Rect2i(50, 26, 12, 2), Rect2i(111, 18, 41, 13)]
const AGAINST := 11.0
## Lengths of one run, each drawn to meet the next, and what is hung along them.
const RUN := "fence|hedge|garden|rope|rail|wall|red_wool"

static var _run := RegEx.create_from_string(RUN)
static var _told := RegEx.create_from_string(TOLD)


## Before the first as well: another file's hero had built by the south road.
func before_each() -> void:
	after_each()


func after_each() -> void:
	GameState.new_game("Robin", "warrior")
	KeptGround.forget()


func test_as_a_new_hero_finds_it() -> void:
	for file in DirAccess.get_files_at("res://assets/maps"):
		var id := file.get_basename()
		if not file.ends_with(".json") or "@" in id or id in ["interactables", "demo", "demo_hut"]:
			continue
		_alone(id, "at first")


## The floors laid out by their plan, and the rooms behind the village's doors.
func test_under_the_ground_and_behind_the_doors() -> void:
	for dungeon: String in Depths.dungeons():
		for level: Dictionary in Depths.floors(dungeon):
			if Depths.is_planned(level["mapId"]):
				_alone(level["mapId"], "at first")
	for id: String in Homes.all():
		_alone(id, "at first")


func test_in_the_village_at_every_age() -> void:
	for age in Town.MAX_TIER + 1:
		GameState.settlement.town_tier = age
		GameState.settlement.projects.assign(Town.projects_through(age))
		_alone("town", "at age %d" % age)


## Everything there is to build, to ask, to answer and to bring home, with the
## first answer to each question, then the second, then the third, the shops
## grown by then.
func test_with_everything_done() -> void:
	for nth in 3:
		for age: int in [2, 3, Town.MAX_TIER] if nth == 0 else [Town.MAX_TIER]:
			_all_done(age, nth)
			_alone("town", "at age %d, everything done, answer %d" % [age, nth])
		if nth == 0:
			for id: String in Hubs.places() + ["overworld", "mirefen", "mountain_road", "deepwood"]:
				_alone(id, "everything done")


func _all_done(age: int, nth: int) -> void:
	GameState.new_game("Robin", "warrior")
	var town := GameState.settlement
	var seen: Array = Keepsakes.ALL + Town.share()["bought"] + [Guard.HOUSE]
	for hearing: Dictionary in Town.court()["hearings"] if age == Town.MAX_TIER else []:
		seen.append(Court.key(hearing["id"], _nth(hearing["options"], nth)["id"]))
	for case: Dictionary in Desk.data()["cases"]:
		seen.append(Desk.key(case["id"], _nth(case["options"], nth)["id"]))
	for tale in Tales.all():
		seen.append(Tales.KEY + tale["id"])
	for quest: Dictionary in Quests.all():
		GameState.progression.quests[quest["id"]] = {"progress": 1, "done": true}
		if quest.has("choice"):
			GameState.progression.quests[quest["id"]]["choice"] = _nth(quest["choice"]["options"], nth)["id"]
	for id: String in seen:
		GameState.mark_seen(id)
	var works := Town.works().map(func(work: Dictionary) -> String: return work["id"])
	if age == Town.MAX_TIER:
		works += [Royal.ROAD, Royal.MARKET, Royal.WALLS, Royal.YARD, Royal.GARDENS, "statue_of_the_five"]
		for place: Dictionary in Realm.places():
			(town.realm.get_or_add("joined", {}) as Dictionary)[place["id"]] = {"day": 1, "kept": true}
		for shop: String in ["town_shop", "town_smith", "town_alchemist"] if nth > 0 else []:
			town.properties.append(shop)
			GameState.holdings.investments()["expansions"].append(shop)
		for place: String in Routes.places():
			Routes.tally(GameState.post, place, "bram", 9)
		Routes.raise_signs(GameState.post)
	town.town_tier = age
	town.house["tier"] = age
	town.projects.assign(Town.projects_through(age) + works)
	town.settlers.assign(Npcs.recruits().map(func(one: Dictionary) -> String: return one["id"]))


func _nth(options: Array, nth: int) -> Dictionary:
	return options[mini(nth, options.size() - 1)]


## No two things set down on map `id` stand on the same ground, and what one has
## to see there is seen.
func _alone(id: String, when: String) -> void:
	KeptGround.forget()
	var town := GameState.settlement
	var root := Node2D.new()
	add_child(root)
	var standing := Node2D.new()
	root.add_child(standing)
	var view := MapView.new(MapData.load_tiered(id, Town.raised(town), int(town.house.get("tier", 1)), town.settlers), standing)
	view.plan(view.data.spawn)
	view.build(root)
	var all := Footing.of(standing)
	root.free()
	var houses := all.filter(func(thing: Dictionary) -> bool: return _piece(thing).begins_with("houses"))
	var down := all.filter(func(thing: Dictionary) -> bool:
		return (thing["foot"] as Rect2).has_area() and not (WALKS + [GROWS]).any(func(kind: String) -> bool: return _piece(thing).begins_with(kind)) \
				and not houses.any(func(house: Dictionary) -> bool: return house != thing and _on_face(house, thing)))
	down.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["foot"].position.x < b["foot"].position.x)
	var on := PackedStringArray()
	for i in down.size():
		for j in range(i + 1, down.size()):
			if down[j]["foot"].position.x >= down[i]["foot"].end.x:
				break
			var both: Rect2 = down[i]["foot"].intersection(down[j]["foot"])
			var share: float = both.size.x / minf(down[i]["foot"].size.x, down[j]["foot"].size.x)
			if share > LEANS and both.size.y >= DEEP and not _of_one(down[i], down[j]):
				on.append("%s on %s at %s (%d%%)" % [down[i]["name"], down[j]["name"], Vector2i(both.get_center() / MapView.TILE), roundi(share * 100)])
	assert_true(on.is_empty(), "%s %s: %s" % [id, when, "; ".join(on)])
	if id == "town":
		var in_the_way := down.filter(func(thing: Dictionary) -> bool: return _in_the_street(view.data, thing, houses))
		assert_eq(in_the_way.map(func(thing: Dictionary) -> String: return "%s at %s" % [thing["name"], Vector2i((thing["foot"] as Rect2).get_center() / MapView.TILE)]), [], "%s: in the middle of a street" % when)
	var still := all.filter(func(thing: Dictionary) -> bool: return not WALKS.any(func(kind: String) -> bool: return _piece(thing).begins_with(kind)))
	for thing in still:
		if _told.search(_piece(thing)) != null:
			var lost := Footing.hidden(thing, still)
			assert_lt(lost[0], HALF, "%s %s: %s at %s lost behind %s" % [id, when, thing["name"], Vector2i((thing["box"] as Rect2).get_center() / MapView.TILE), lost[1]])


## A black tree grew in the middle of Upper Street, a slate stood in Hearth Lane, three
## parcels at the crossroads (Tom, 2027-01-02: "y'a un arbre au milieu de la route").
func _in_the_street(map: MapData, thing: Dictionary, houses: Array) -> bool:
	var foot: Rect2 = thing["foot"]
	var cell := Vector2i(foot.get_center() / MapView.TILE)
	if map.tile_at(cell) != "path" or COURTS.any(func(court: Rect2i) -> bool: return court.has_point(cell)) or _piece(thing).begins_with("places/gate"):
		return false
	return not houses.any(func(house: Dictionary) -> bool:
		var wall: Rect2 = house["foot"]
		return foot.position.x < wall.end.x and foot.end.x > wall.position.x and absf(foot.position.y - wall.end.y) < AGAINST)


## Whether `one` was drawn to stand against `other`: pieces of one family (a
## fire and its log, a cave's boulders; "things" is everybody's and a house is
## its own), or lengths of a run.
func _of_one(one: Dictionary, other: Dictionary) -> bool:
	var family := _piece(one).get_slice("/", 0).get_slice("_", 0)
	return (family not in ["things", "houses"] and family == _piece(other).get_slice("/", 0).get_slice("_", 0)) \
			or (_run.search(one["name"]) != null and _run.search(other["name"]) != null)


## Whether `thing` hangs on `house`'s face: drawn before it, wholly within it.
func _on_face(house: Dictionary, thing: Dictionary) -> bool:
	return (house["box"] as Rect2).encloses(thing["box"]) and thing["y"] >= house["y"] - DEEP


## A thing's picture, without its node's own name.
func _piece(thing: Dictionary) -> String:
	return (thing["name"] as String).get_slice(":", thing["name"].get_slice_count(":") - 1)
