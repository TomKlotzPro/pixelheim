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
const SUPPER := 19 * 60 + 15
## The maps of it, beside the five places': Pixelheim, and the land between.
const HEART: Array[String] = ["town", "overworld"]


## Whether the square is waiting for them: all five joined, a night slept on
## it, and no country yet.
static func due(state: GameStateScript) -> bool:
	var with: Dictionary = state.settlement.realm.get("joined", {})
	return born(state.settlement).is_empty() and Realm.joined(state.settlement).size() == Realm.places().size() \
		and with.values().all(func(joined: Dictionary) -> bool: return int(joined["day"]) < Gathering.day_of(state.world.steps))


## The name it was given, one of `names`; {} before.
static func born(settlement: SettlementState) -> Dictionary:
	return Realm._one(Realm.birth()["names"], "id", Realm.country(settlement).get("name", ""))


## Its name on `map_id`, "" where it isn't, or before there is one.
static func over(map_id: String, settlement: SettlementState) -> String:
	if map_id not in HEART and Realm._one(Realm.places(), "mapId", map_id).is_empty():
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
	state.world.steps = maxf(state.world.steps, Gathering.day_of(state.world.steps) * DayNight.DAY_CYCLE_STEPS + SUPPER - DayNight.MORNING_MINUTE)
	state.holdings.start_festival(state.settlement.town_tier)
	state.save_now()


## Its stops on the town's tour (RevealScreen): Maren before everybody, the
## mayor's list, the name; then the flag, and it goes up on the walls.
static func stops(state: GameStateScript, scene: CountryScene) -> Array[Dictionary]:
	var said := Realm.birth()
	var mayor := MapView.center(CountryScene.MAYOR)
	var called := {}
	for id: String in CountryScene.called():
		called[id] = MapView.center(CountryScene.called()[id])
	var first := {
		"at": mayor, "hero": MapView.center(CountryScene.HERO), "called": called, "crowd": CountryScene.CROWD.map(MapView.center),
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
## standards changing with the answer lit; `then` is given both, and says the
## stop that comes of them.
static func flag_asked(scene: CountryScene, view: Vector2, then: Callable) -> Dictionary:
	var said := Realm.birth()
	var asked := {"at": view, "sound": "ui_page", "line": String(said["cloth"]), "asks": []}
	for cloth: Dictionary in said["cloths"]:
		asked["asks"].append({"label": String(cloth["name"]), "shows": scene.dye.bind(cloth["id"]), "then": func() -> Dictionary:
			var next := {"at": view, "sound": "ui_page", "line": String(said["device"]), "asks": []}
			for device: Dictionary in said["devices"]:
				next["asks"].append({"label": String(device["name"]), "shows": scene.bear.bind(device["id"]), "then": then.bind(cloth["id"], device)})
			return next})
	return asked


## Everybody at the long table, that evening.
static func supper(settlement: SettlementState) -> Dictionary:
	return {
		"at": CountryScene.TABLE, "sound": "ring_prize", "hero": MapView.center(CountryScene.HERO), "crowd": [],
		"line": String(born(settlement)["feast"]), "detail": String(Realm.birth()["table"]), "hail": true,
	}
