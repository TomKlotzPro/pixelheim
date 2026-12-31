class_name Crowning
extends RefCounted
## areas: town story
## The crown Pixelheim gives the boss it made (Tom: "that I become king, with
## my court"). The morning after their first night in the castle everybody is
## before its door, by the red carpet; the courier says whether it's a king or a
## queen, and the crown is theirs to wear: town.json's `crowning`. The story
## ledger keeps the night (NIGHT), that it's done (CROWNED) and which it was
## ("crown:queen").

const GameStateScript := preload("res://scripts/state/game_state.gd")
const NIGHT := "castle_night"
const CROWNED := "crowned"
## The house's size (town.json's houseTiers) that wants one.
const CASTLE := 4


## Whether everybody is waiting for them: a night slept in the castle, and
## no crown yet.
static func due(settlement: SettlementState, seen: Array[String]) -> bool:
	return NIGHT in seen and CROWNED not in seen and lives_in_castle(settlement)


static func lives_in_castle(settlement: SettlementState) -> bool:
	return Town.house_tier(settlement.house.get("owned", false), int(settlement.house.get("tier", 1))) >= CASTLE


## Its steps as a waypoint (Routes.every_waypoint), none said of before it stands.
static func waypoints(settlement: SettlementState) -> Array:
	if not lives_in_castle(settlement):
		return []
	return [{
		"id": "castle", "name": Text.t("Your castle"), "mapId": "town",
		"at": {"x": Yards.CASTLE.x, "y": Yards.CASTLE.y}, "arrival": {"x": Yards.CASTLE.x, "y": Yards.CASTLE.y + 2},
	}]


## The answer they gave, one of `answers`; {} before the crown.
static func answer(seen: Array[String]) -> Dictionary:
	for one: Dictionary in Town.crowning()["answers"]:
		if "crown:" + String(one["id"]) in seen:
			return one
	return {}


## Theirs from now on, and on their head.
static func crown(state: GameStateScript, id: String) -> void:
	state.mark_seen(CROWNED)
	state.mark_seen("crown:" + id)
	state.settlement.realm["crowned"] = Gathering.day_of(state.world.steps)
	put_on(state, Town.crowning()["item"])


## `item`, made for them: theirs, and worn there and then.
static func put_on(state: GameStateScript, item: String) -> void:
	var piece := InventoryState.create_gear(item)
	state.pack.gear.append(piece)
	state.upkeep.equip(piece["uid"])


## `cells` ({id: cell}) as a stop's `called` wants them.
static func placed(cells: Dictionary) -> Dictionary:
	var out := {}
	for id: String in cells:
		out[id] = MapView.center(cells[id])
	return out


## Its stops on the town's tour (RevealScreen), before the castle: everyone
## there, the hero come down to them; who put what in the crown, brought up the
## carpet; the question, and, answered, the crown on.
static func stops(state: GameStateScript, scene: CrownScene) -> Array[Dictionary]:
	var said := Town.crowning()
	var hero := MapView.center(CrownScene.HERO)
	var wide := {"at": hero, "view": CrownScene.ALL, "far": true}
	var near := {"at": hero, "view": CrownScene.NEAR, "low": true}
	var first := {
		"hero": hero + CrownScene.DOOR, "stays": true, "called": placed(CrownScene.CALLED), "crowd": CrownScene.CROWD.map(MapView.center),
		"first": CrownScene.CHILDREN, "kept": CrownScene.CARPET, "set": scene, "sound": "bell_ring", "line": String(said["gather"]["line"]), "detail": String(said["gather"]["detail"]),
		"folk": [{"id": "mayor", "sprite": "mayor", "x": CrownScene.MAYOR.x, "y": CrownScene.MAYOR.y, "face": "right"}],
		"play": scene.come_down, "seconds": CrownScene.SEEN_S + CrownScene.DOWN_S,
	}.merged(wide)
	var made := {"sound": "ui_page", "line": String(said["made"]["line"]), "detail": String(said["made"]["detail"]), "play": scene.bring_up, "seconds": CrownScene.UP_S}.merged(near)
	var asked := {"sound": "ui_page", "line": String(said["ask"]), "asks": [], "play": scene.hurry_up, "seconds": 0.0}.merged(near)
	for one: Dictionary in said["answers"]:
		asked["asks"].append({"label": String(one["label"]), "then": func() -> Dictionary:
			scene.owed = crown.bind(state, String(one["id"]))
			return {
				"sound": "town_grows", "line": String(one["line"]), "detail": String(one["detail"]),
				"play": scene.put_on, "seconds": CrownScene.FLIGHT_S, "hail": true,
			}.merged(near)})
	return [first, made, asked]
