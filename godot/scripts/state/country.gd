class_name Country
extends RefCounted
## areas: town story rooms travel +town_house*
## The country the crown's realm becomes (Tom: "free the villages and become a
## country"). The morning after the fifth place has joined (Realm), everybody
## is on the square and five envoys with them: the courier gives it a name and
## a flag, and that evening it sits down to supper together (realm.json's
## `country`). From then on its name is under every place's, its ruler is
## called by it, and its flag hangs wherever the crown's did (Realm.flag); the
## council table can change that (CouncilScreen).

const GameStateScript := preload("res://scripts/state/game_state.gd")
## The table is laid at this hour, the same day.
const SUPPER := 19 * 60 + 35
## The maps of it, beside the five places': Pixelheim, and the land between.
const HEART: Array[String] = ["town", "overworld"]


## Whether the square is waiting for them: all five joined, a night slept on
## it, and no country yet.
static func due(state: GameStateScript) -> bool:
	return Realm.country(state.settlement).is_empty() and has_square(state.settlement, Gathering.day_of(state.world.steps))


## Whether the square is the country's on `day`: from the morning it is waited
## for to the evening of its birth.
static func has_square(settlement: SettlementState, day: int) -> bool:
	if not Realm.country(settlement).is_empty():
		return int(Realm.country(settlement).get("day", -1)) == day
	return Realm.joined(settlement).size() == Realm.places().size() \
		and settlement.realm["joined"].values().all(func(joined: Dictionary) -> bool: return int(joined["day"]) < day)


## Whether it was born with its supper still to come, the page shut between
## the two: that evening isn't yet, on the day of its birth.
static func supper_due(state: GameStateScript) -> bool:
	return not Realm.country(state.settlement).is_empty() and state.world.steps < _supper(int(Realm.country(state.settlement).get("day", -1)))


## The steps of `day`'s supper.
static func _supper(day: int) -> float:
	return day * DayNight.DAY_CYCLE_STEPS + SUPPER - DayNight.MORNING_MINUTE


## The name it was given, one of `names`; {} before.
static func born(settlement: SettlementState) -> Dictionary:
	return Realm.one(Realm.birth()["names"], "id", Realm.country(settlement).get("name", ""))


## What it lays out in the village (Yards.plan's `wishes`).
static func laid(settlement: SettlementState) -> Array[String]:
	return ([] as Array[String]) if Realm.country(settlement).is_empty() else (["country"] as Array[String])


## Its name on `map_id`, "" where it isn't, or before there is one.
static func over(map_id: String, settlement: SettlementState) -> String:
	if map_id not in HEART and Realm.one(Realm.places(), "mapId", map_id).is_empty():
		return ""
	return born(settlement).get("name", "")


static func found(state: GameStateScript, id: String, cloth: String, device: String) -> void:
	state.settlement.realm["country"] = {"name": id, "cloth": cloth, "device": device, "day": Gathering.day_of(state.world.steps)}
	state.last_deed = {"kind": "country", "of": id}
	state.save_now()


## Another flag for it.
static func fly(state: GameStateScript, cloth: String, device: String) -> void:
	Realm.country(state.settlement).merge({"cloth": cloth, "device": device}, true)
	state.save_now()


## That evening, and the feast laid out.
static func sit_down(state: GameStateScript) -> void:
	state.world.steps = maxf(state.world.steps, _supper(Gathering.day_of(state.world.steps)))
	state.holdings.start_festival(state.settlement.town_tier)
	state.save_now()


## Its stops on the town's tour (RevealScreen): Maren before everybody, the
## mayor's list, the name; then the flag, and it goes up on the walls.
static func stops(state: GameStateScript, scene: CountryScene) -> Array[Dictionary]:
	var said := Realm.birth()
	var mayor := MapView.center(CountryScene.MAYOR)
	var first := {
		"at": mayor, "hero": MapView.center(CountryScene.HERO), "called": _placed(CountryScene.called()), "crowd": CountryScene.CROWD.map(MapView.center),
		"view": CountryScene.view(), "set": scene, "sound": "bell_ring", "line": String(said["gather"]["line"]), "detail": String(said["gather"]["detail"]),
		"folk": [{"id": "mayor", "sprite": "mayor", "x": CountryScene.MAYOR.x, "y": CountryScene.MAYOR.y, "face": "down"}],
	}
	var listed := {"at": mayor, "view": CountryScene.view(), "sound": "ui_page", "line": String(said["list"]["line"]), "detail": String(said["list"]["detail"])}
	var given := {}
	var asked := {"at": mayor, "view": CountryScene.view(), "sound": "ui_page", "line": String(said["ask"]), "asks": []}
	for one: Dictionary in said["names"]:
		asked["asks"].append({"label": String(one["name"]), "then": func() -> Dictionary:
			given["name"] = one["id"]
			return {"at": mayor, "view": CountryScene.view(), "sound": "town_grows", "line": String(one["line"]), "detail": String(one["detail"]), "hail": true}})
	var flown := func(cloth: String, device: Dictionary) -> Dictionary:
		found(state, given["name"], cloth, device["id"])
		return {
			"at": CountryScene.WALL, "sound": "town_grows", "line": String(said["flown"]), "detail": String(device["detail"]),
			"play": scene.unfurl, "seconds": CountryScene.UNFURL_S,
		}
	return [first, listed, asked, flag_asked(scene, CountryScene.view(), flown)]


## The two questions of a flag, the cloth then what goes on it, `scene`'s
## standards changing with the answer lit, the one they have first; `then` is
## given both, and says the stop that comes of them.
static func flag_asked(scene: CountryScene, view: Vector2, then: Callable) -> Dictionary:
	var said := Realm.birth()
	var now := func(list: Array, id: String) -> int: return list.find_custom(func(one: Dictionary) -> bool: return one["id"] == id)
	var asked := {"at": view, "sound": "ui_page", "line": String(said["cloth"]), "asks": [], "lit": now.call(said["cloths"], scene.cloth)}
	for cloth: Dictionary in said["cloths"]:
		asked["asks"].append({"label": String(cloth["name"]), "shows": scene.dye.bind(cloth["id"]), "then": func() -> Dictionary:
			var next := {"at": view, "sound": "ui_page", "line": String(said["device"]), "asks": [], "lit": now.call(said["devices"], scene.device)}
			for device: Dictionary in said["devices"]:
				next["asks"].append({"label": String(device["name"]), "shows": scene.bear.bind(device["id"]), "then": then.bind(cloth["id"], device)})
			return next})
	return asked


## Everybody at the long table, that evening; the hero is there still once it
## has been told.
static func supper(settlement: SettlementState) -> Dictionary:
	return {
		"at": MapView.center(CountryScene.FOOT), "view": CountryScene.SUPPER, "sound": "ring_prize",
		"hero": MapView.center(CountryScene.HEAD), "stays": true, "called": _placed(CountryScene.SEATS), "crowd": CountryScene.ROUND.map(MapView.center),
		"folk": [{"id": "mayor", "sprite": "mayor", "x": CountryScene.FOOT.x, "y": CountryScene.FOOT.y, "face": "right"}],
		"line": String(born(settlement)["feast"]), "detail": String(Realm.birth()["table"]), "hail": true,
	}


## `cells` ({id: cell}) as a stop's `called` wants them.
static func _placed(cells: Dictionary) -> Dictionary:
	var out := {}
	for id: String in cells:
		out[id] = MapView.center(cells[id])
	return out
