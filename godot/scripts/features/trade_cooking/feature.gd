extends Feature
## areas: trade town field rooms
## Cooking (Cooking, Sela's trade): E at a fire with something in the bag is a pan over it (PanScreen): her
## hearth and one's own are the core's to open, the fires of the camps are opened here. A plate in the
## hero's hands (CarriedPlate) is set down before whoever E is pressed at, if they have a taste of their
## own, and one sees their face (FaceScreen); their own animal eats it too. Her three pieces are its tales
## (tale_cooking_1..3.json), and what they leave: a plate by Perrine's bread, a bowl where Wenna sits, seven
## round one table.

## The seven round Sela's long table: where each is talked to, where they sit (in the room's pixels), and
## the way they look.
const SEVEN := {
	"villager_bram": {"x": 13, "y": 7, "seat": [218, 114], "face": "down"},
	"saltmere_ola": {"x": 14, "y": 7, "seat": [236, 114], "face": "down"},
	"mines_garrick": {"x": 15, "y": 7, "seat": [254, 114], "face": "down"},
	"deep_bertil": {"x": 12, "y": 7, "face": "right"},
	"frost_gunnar": {"x": 17, "y": 7, "face": "left"},
	"mire_pike": {"x": 13, "y": 9, "face": "up"},
	"greyhold_ulla": {"x": 15, "y": 9, "face": "up"},
}
## The table, for whoever else would have sat there.
const TABLE := Rect2i(12, 6, 6, 4)
## They come back to it by themselves, every so many days, for the evening.
const AGAIN_DAYS := 7
const EVENING := [1080, 1350]
const INN := "town_inn"
## Wenna of an evening, on the bench, with her bowl.
const SITS := {"x": 16, "y": 2, "seat": [262, 48], "face": "down"}
## What a piece leaves behind it: of what tale, where its foot is (in cells), and how far `up` off the floor (px).
const LEFT := [
	{"map": "town", "tale": "cooking_1", "what": "plate_done", "at": Vector2(88, 30)},
	{"map": INN, "tale": "cooking_2", "what": "bowl_done", "at": Vector2(17.3, 3.5), "up": 9},
]
## What somebody gives for a plate they asked for, and it is over what the shop would.
const PAYS := 45


func flags_after() -> String:
	return "--hand"


func every_second(world: World) -> void:
	CarriedPlate.keep(world.player)
	for row: Dictionary in LEFT:
		var called := "left_" + String(row["tale"])
		if row["map"] != world.map.id or not Tales.told(row["tale"], GameState) or world.view.actors.has_node(called):
			continue
		var thing := WorldArt.sprite(PanScreen.ART, row["what"])
		thing.name = called
		thing.position = row["at"] * MapView.TILE
		thing.offset.y -= int(row.get("up", 0))
		thing.add_to_group("decor")
		world.view.actors.add_child(thing)


## The seven at Sela's table, while there is a pan to bring them, and now and then ever since.
static func _supper() -> bool:
	return Cooking.lesson(Cooking.CARRY, GameState) == "cooking_3" \
			or Tales.told("cooking_3", GameState) and Gathering.day_of(GameState.world.steps) % AGAIN_DAYS == 2 and _evening()


static func _evening() -> bool:
	var minute := DayNight.minute_of(GameState.world.steps)
	return minute >= EVENING[0] and minute < EVENING[1]


func placed(folk: Array, map_id: String) -> Array:
	if map_id != INN:
		return folk
	if _supper():
		folk = folk.filter(func(who: Dictionary) -> bool: return not SEVEN.has(who["id"]) and not TABLE.has_point(Vector2i(int(who["x"]), int(who["y"]))))
		for id: String in SEVEN:
			folk.append(Npcs.by_id(id, GameState.settlement.settlers).merged({"wander": false, "evening": {}, "hours": [0, 24]}, true).merged(SEVEN[id], true))
	if Tales.told("cooking_2", GameState) and _evening():
		# She sits down for hers, now.
		folk = folk.map(func(who: Dictionary) -> Dictionary: return who.merged(SITS, true) if who["id"] == "saltmere_wenna" else who)
	return folk


## Whoever E would set the plate down before: somebody with a taste, or a whole table.
static func _eaters(world: World) -> Array:
	if Cooking.plate(GameState.hero).is_empty():
		return []
	var beside: Dictionary = world.folk.beside()
	if beside.is_empty():
		return []
	var id: String = beside["npc"]["id"]
	if Cooking.lesson(Cooking.CARRY, GameState) == "cooking_3" and world.map.id == INN and SEVEN.has(id):
		return Cooking.LESSONS["cooking_3"]
	return [id] if not Cooking.eater(id).is_empty() else []


## Its own animal, near enough to have smelt it.
static func _beast(world: World) -> String:
	if Cooking.plate(GameState.hero).is_empty() or world.pet == null or not world.pet.in_reach() or Cooking.lesson(Cooking.CARRY, GameState) != "":
		return ""
	return Pets.beside(GameState.settlement)


static func _camp_fire(world: World, cell: Vector2i) -> bool:
	return world.view.camps.get(cell, {}).get("kind", "") == "fire" and Cooking.taught(GameState)


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if not _eaters(world).is_empty():
		return null
	return Rect2(Vector2(cell * MapView.TILE), Vector2.ONE * MapView.TILE) if _camp_fire(world, cell) else null


func interact(world: World, cell: Vector2i) -> bool:
	var ids := _eaters(world)
	if not ids.is_empty():
		_serve(world, ids)
		return true
	if _camp_fire(world, cell):
		PanScreen.at_fire(world, true)
		return true
	var beast := _beast(world)
	if beast != "":
		_feeds(world, beast)
		return true
	return false


## For the last piece, a pinch of anything is one person's supper and six people's opinion.
static func _serve(world: World, ids: Array) -> void:
	var dish := Cooking.plate(GameState.hero)
	if ids.size() > 1:
		var wrong: String = "fish" if dish["things"].any(func(id: String) -> bool: return Cooking.stuff(id)["cut"] == "fish") else dish["pinch"]
		var minds: Dictionary = Cooking.data()["minds"].get(wrong, {})
		if not minds.is_empty():
			FaceScreen.serve(world, [minds["id"]], minds["says"])
			return
	FaceScreen.serve(world, ids)


## Its own animal has its own opinion, and no napkin.
static func _feeds(world: World, beast: String) -> void:
	var taste: Dictionary = Cooking.data()["beasts"][beast]
	var loves: bool = Cooking.notes(Cooking.plate(GameState.hero)).has(taste["likes"])
	if not loves:
		world.messages.flash(Cooking.data()["says"]["beast"])
		return
	Cooking.set_down(GameState.hero)
	CarriedPlate.keep(world.player)
	world.pet.stroke()
	world.messages.flash(taste["love"])


# --- Who would like something -------------------------------------------------------

## Somebody one has heard of and never fed, one at a time and another every day: {} for nobody.
static func hungry(state: Node) -> Dictionary:
	if Trades.step(Cooking.ID, state.hero) == Trades.UNTAUGHT:
		return {}
	var waiting: Array = Cooking.data()["eaters"].filter(func(them: Dictionary) -> bool:
		return Trades.has_heard(Cooking.ID, them["id"], state) and them["id"] not in Trades.finds(Cooking.ID, state.hero))
	return waiting[Gathering.day_of(state.world.steps) % waiting.size()] if not waiting.is_empty() else {}


func needs(state: Node) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var them := hungry(state)
	if them.is_empty():
		return out
	var who := Npcs.by_id(them["id"], state.settlement.settlers)
	var says := Text.t("Take a plate of something to %s") % Text.mid(who["name"])
	out.append({"id": "plate:" + them["id"], "kind": "want", "who": them["id"], "says": says, "mapId": who["mapId"], "cell": Vector2i(int(who["x"]), int(who["y"])),
		"pays": PAYS, "worth": Needs.worth("want"), "taken": not Cooking.plate(state.hero).is_empty(), "trade": Cooking.ID})
	return out


# --- The harness ------------------------------------------------------------------

func before_first_map(_flags: HarnessFlags) -> void:
	PanScreen.went = ""
	FaceScreen.went = ""


const FULL := ["forest_herb", "apple", "cheese_wheel", "fresh_fish", "dried_meat", "bread", "trade_lemons", "trade_honey", "spiced_sausage"]


## `--pan hearth:play`, or `camp`: the pan there, its bag full, for the keys; `:bot` to its end by itself,
## `:bot:9` for its nine first seconds, `:bot:poor` with a hand that looks elsewhere.
func step_pan(h: Harness) -> void:
	var said := h.flags.value("--pan").split(":")
	var wants: Array = {"cooking_1": ["forest_herb", "apple", "forest_herb"], "cooking_2": ["spiced_sausage", "cheese_wheel", "dried_meat"], "cooking_3": ["cheese_wheel", "forest_herb", "bread"]}.get(Cooking.lesson(Cooking.COOK, GameState), FULL)
	for id: String in wants:
		GameState.pack.items[id] = int(GameState.pack.items.get(id, 0)) + (1 if wants != FULL else 2)
	var how := said[1] if said.size() > 1 else "play"
	var screen := PanScreen.play(h.world, said[0] == "camp", how == "bot", Afternoons.POOR if said[-1] == "poor" else Afternoons.SUPERB)
	if how != "bot":
		return
	var ends := GameClock.seconds() + (float(said[2]) if said.size() > 2 and said[2].is_valid_float() else 60.0)
	while is_instance_valid(screen) and GameClock.seconds() < ends:
		await h.get_tree().physics_frame


## `--dish apple,forest_herb,bread:lemon`: that dish in the hero's hands, made as well as can be.
func step_dish(h: Harness) -> void:
	var said := h.flags.value("--dish").split(":")
	Cooking.carry({"things": Array(said[0].split(",")), "pinch": said[1] if said.size() > 1 else "none", "grade": int(said[2]) if said.size() > 2 else Afternoons.SUPERB}, GameState.hero)
	CarriedPlate.keep(h.world.player)


## `--face perrine`, or `seven`: the plate in the hero's hands before them, by itself; `:2.5`, that many seconds of it.
func step_face(h: Harness) -> void:
	var said := h.flags.value("--face").split(":")
	var screen := FaceScreen.serve(h.world, Cooking.LESSONS["cooking_3"] if said[0] == "seven" else [said[0]])
	screen.bot = said.size() < 2
	var ends := GameClock.seconds() + (float(said[1]) if said.size() > 1 else 40.0)
	while is_instance_valid(screen) and GameClock.seconds() < ends:
		await h.get_tree().physics_frame


# --- The report's fields, by name ---------------------------------------------

func field_pan(report: HarnessReport) -> String:
	var screen := PanScreen.playing(report.world)
	return screen.told() if screen != null else PanScreen.went


func field_face(report: HarnessReport) -> String:
	var screen := FaceScreen.playing(report.world)
	return screen.told() if screen != null else FaceScreen.went


func field_dish(_report: HarnessReport) -> String:
	var dish := Cooking.plate(GameState.hero)
	return Cooking.name_of(dish) if not dish.is_empty() else ""
