class_name Standing
extends RefCounted
## areas: town story
## What Pixelheim calls the courier (Tom: "become the big boss of the village
## as I improve it"): a name the village gives, never taken, one of town.json's
## `standings`. It rises with the village's age and the size of the hero's
## house, both, and each is told once, on the square, before whoever is about
## (Stage.play_reveals). The story ledger keeps those told (`standing:2`), and
## the villagers' `once` lines wait for them there.

const GameStateScript := preload("res://scripts/state/game_state.gd")


static func all() -> Array:
	return Town.standings()["list"]


## The highest whose village and house the hero has.
static func earned(settlement: SettlementState) -> int:
	var house := Town.house_tier(settlement.house.get("owned", false), int(settlement.house.get("tier", 1)))
	return all().rfind_custom(func(asked: Dictionary) -> bool:
		return settlement.town_tier >= int(asked["town"]) and house >= int(asked["house"]))


## The one the village last said; 0, the courier, before any.
static func told(seen: Array[String]) -> int:
	return maxi(0, range(all().size()).rfind_custom(func(step: int) -> bool: return seen_id(step) in seen))


## What the village calls the courier now, said mid-sentence: of the whole
## country once it is one (Country); "" for the courier they came as.
static func called(seen: Array[String], settlement: SettlementState) -> String:
	var crown := Crowning.answer(seen)
	if not crown.is_empty():
		return Country.born(settlement).get(crown["id"], crown["name"])
	return all()[told(seen)]["name"] if told(seen) > 0 else ""


## How high the hero stands for what comes with it: the names told, then the crown,
## then a country.
static func rank(progression: ProgressionState, settlement: SettlementState) -> int:
	if not Realm.country(settlement).is_empty():
		return all().size() + 1
	return all().size() if Crowning.CROWNED in progression.story_seen else told(progression.story_seen)


## Whether what the village lets them do by now has `power` in it (town.json's
## `powers`).
static func may(power: String, progression: ProgressionState, settlement: SettlementState) -> bool:
	return rank(progression, settlement) >= int(Catalog.one(powers(), power)["rank"])


## Every name there is to climb to, the courier's first: the village's, then the
## crown's and the country's, as they will be while nobody has said them.
static func names(state: GameStateScript) -> Array[String]:
	var crown := Crowning.answer(state.progression.story_seen)
	var out: Array[String] = []
	out.assign(all().map(func(name: Dictionary) -> String: return name["name"]))
	out.append(crown.get("name", Text.t("king, or queen")))
	out.append(Country.born(state.settlement).get(crown.get("id", ""), Text.t("and of a whole country")))
	return out


## What hangs on the rung at `step` once it is climbed, in a line.
static func kept(step: int, state: GameStateScript) -> String:
	if step > all().size():
		return String(Country.born(state.settlement).get("line", ""))
	return String(Town.crowning()["made"]["line"]) if step == all().size() else String(all()[step].get("thing", ""))


## What the name at `step` asks, each {what, left}: what is missing, in a few words,
## "" for nothing.
static func asks(step: int, state: GameStateScript) -> Array[Dictionary]:
	var settlement := state.settlement
	var out: Array[Dictionary] = []
	if step > all().size():
		var joined := Realm.joined(settlement).size()
		out.append({"what": Text.t("Places that join you"), "left": "" if joined >= Realm.places().size() else "%d/%d" % [joined, Realm.places().size()]})
		return out
	var crown := step == all().size()
	var age := 0 if crown else int(all()[step]["town"])
	if age > 0:
		var left := ""
		if settlement.town_tier < age:
			var missing := Town.still_missing(age, state.progression, settlement)
			left = missing[0] if not missing.is_empty() else Text.t("%d/%d built") % Town.built_of(age, settlement)
		out.append({"what": Text.t("Pixelheim: %s") % Town.tier(age)["name"], "left": left})
	var size := Crowning.CASTLE if crown else int(all()[step]["house"])
	if size > 0:
		var lives := Town.house_tier(settlement.house.get("owned", false), int(settlement.house.get("tier", 1))) >= size
		out.append({"what": Text.t("Your house: %s") % Town.house_tier_name(size), "left": "" if lives else Text.coins(Town.deed_cost() if size == 1 else int(Town.house_size(size)["cost"]))})
	if crown:
		out.append({"what": Text.t("One night in it"), "left": "" if state.has_seen(Crowning.NIGHT) else Text.t("still to come")})
	return out


## What the hero's names lay in a room (interiors.json's `improved`): in the town's
## hall their desk and, while the council has no castle to put it in, the great map;
## at home, on a nail each, what the mayor handed over with them.
static func laid(map_id: String, state: GameStateScript) -> Dictionary:
	if map_id == RoomArt.HOME:
		return {"named": told(state.progression.story_seen)}
	var out := {}
	if map_id == RoomArt.WAR_ROOM:
		out["guard"] = Guard.serving(state.progression.story_seen).size()
		for place: Dictionary in Realm.joined(state.settlement):
			out[place["id"]] = 1
		return out
	if map_id != RoomArt.TOWN_HALL:
		return {}
	if may("quarrels", state.progression, state.settlement):
		out["desk"] = 1
	if may("guard", state.progression, state.settlement) and not Crowning.lives_in_castle(state.settlement):
		out["council"] = 1
	return out


static var _majesty := RegEx.create_from_string(",\\sMajest(?:y|é)|^Majest(?:y|é)\\x{202F}?!\\s")


## `line` as the hero is spoken to: nobody says Majesty to a head without a crown.
static func addressed(line: String) -> String:
	if GameState.has_seen(Crowning.CROWNED):
		return line
	return _majesty.sub(line, "", true)


static func powers() -> Array:
	return Town.standings()["powers"]


static func seen_id(step: int) -> String:
	return "standing:%d" % step


static func given_id(step: int) -> String:
	return "given:%d" % step


## The names up to `top` whose thing was never handed over: two climbed in one go,
## or named before there was anything to hand over. Nobody with a desk needs telling
## they may have a house, nor a crowned head that they may hire a captain.
static func owed(top: int, seen: Array[String]) -> Array:
	return range(mini(top, 2), (2 if Crowning.CROWNED in seen else top) + 1).filter(func(step: int) -> bool: return step > 0 and given_id(step) not in seen)


## Where `who` stands on the square as it is told ("mayor", "hero"), in map pixels.
static func at(who: String) -> Vector2:
	var cell: Array = Town.standings()["square"][who]
	return MapView.center(Vector2i(int(cell[0]), int(cell[1])))


## Its stop on the town's tour (RevealScreen): the mayor come out to say it,
## the hero before him, and whoever is about round them.
static func stop(step: int) -> Dictionary:
	return _told(all()[step])


static func _told(name: Dictionary) -> Dictionary:
	var square: Dictionary = Town.standings()["square"]
	return {
		"at": at("mayor"), "hero": at("hero"), "stays": true, "crowd": square["crowd"].map(func(cell: Array) -> Vector2: return MapView.center(Vector2i(int(cell[0]), int(cell[1])))),
		"view": _view(),
		"folk": [{"id": "mayor", "sprite": "mayor", "x": square["mayor"][0], "y": square["mayor"][1], "face": "down"}],
		"line": String(name["said"]), "sound": "town_grows",
		"detail": String(name["housed"] if name.has("housed") and Crowning.lives_in_castle(GameState.settlement) else name["word"]),
	}


## The stop after it, everybody still there: a road the new name opens (Gates).
static func road(gate_id: String) -> Dictionary:
	var there := stop(1)
	var named: Dictionary = Gates.by_id(gate_id)["named"]
	return {"at": there["at"], "view": there["view"], "line": String(named["line"]), "detail": String(named["detail"])}


## What is owed to somebody named before there was anything to hand over: the mayor
## comes out to say so, and hands it all over there.
static func late() -> Dictionary:
	var words: Dictionary = Town.standings()["late"]
	return stop(1).merged({"line": String(words["said"]), "detail": String(words["word"])}, true)


## And then what comes with the name, handed over in `scene`.
static func given(step: int, scene: NameScene) -> Dictionary:
	return _gives(all()[step], scene)


## Anything else the village gives (OneSide's key), its row as a name's: both stops.
static func handed(name: Dictionary, scene: NameScene) -> Array[Dictionary]:
	return [_told(name).merged({"set": scene}), _gives(name, scene)]


static func _gives(name: Dictionary, scene: NameScene) -> Dictionary:
	return {
		"at": at("mayor"), "view": _view(), "play": scene.give.bind(String(name["art"])), "seconds": NameScene.GIVEN_S, "hail": true, "sound": "quest_done",
		"line": String(name["thing"]), "detail": String(name["lets"]),
	}


## Low enough that the plate stands under the last of them.
static func _view() -> Vector2:
	return at("hero") + Vector2(0, MapView.TILE)
