class_name CrownDay
extends RefCounted
## areas: quest town story rooms +town_house*
## What the castle has waiting for the hero, told where they look for what to
## do, as market day is (MarketDay.notice): the night to spend in it and the
## crown on the square (Crowning), who stands before the throne this morning
## (Court), the captain's report (Guard), and what the council table can sign
## next. The journal has a row for each; the Next line leads to the first
## that is due once nothing else is asked (Bearing.after).

const GameStateScript := preload("res://scripts/state/game_state.gd")


## Each a lead of Bearing's with its `row` in the journal, that row's
## `detail`, and whether it is `due`: the table can wait, once the hero has
## signed at it.
static func waiting(state: GameStateScript) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not Crowning.lives_in_castle(state.settlement):
		return out
	var seen := state.progression.story_seen
	if Crowning.CROWNED not in seen:
		var slept := Crowning.NIGHT in seen
		var step := Text.t("Go and see who is whispering outside") if slept else Text.t("Sleep in your castle tonight")
		out.append(_told("crowning", Text.t("Your castle"), step, Text.t("The village is up to something. Nobody will say what. Pip nearly did."), "" if slept else "bed_straw"))
		return out
	var hearing := Court.waiting(state)
	if not hearing.is_empty():
		var step := String(Town.court()["waits"]) % Npcs.by_id(hearing["npc"], [])["name"]
		out.append(_told("court", Text.t("The morning's audience"), step, Text.t("Each morning until noon, somebody brings you their troubles. Sit on the throne to hear them."), "throne").merged({"who": hearing["npc"]}, true))
	if not Guard.report(state).is_empty():
		var hire := Guard.one(Guard.CAPTAIN)
		var captain: Dictionary = Npcs.by_id(hire["who"][0], [])
		var post: Dictionary = captain["hired"]["as"]
		var report := Bearing.at_place(Text.t("The night's round"), Text.t("Ask %s what the night's round found") % post["name"], post["mapId"], Vector2i(int(post["x"]), int(post["y"])))
		out.append(report.merged({"row": "report", "who": captain["id"], "place": hire["post"], "detail": Text.t("Each morning the captain hands over whatever was found."), "due": true}, true))
	var next := _to_sign(state)
	if not next.is_empty():
		var step := Text.t("Next at the council table: %s (%d gold)") % [next["name"], int(next["cost"])]
		out.append(_told("table", Text.t("The council table"), step, Text.t("To the right of the throne: people to hire, great works to order."), "table_council").merged({"due": Guard.serving(seen).is_empty()}, true))
	return out


## Where the Next line leads for the crown, {} for nowhere.
static func lead(state: GameStateScript) -> Dictionary:
	for one in waiting(state):
		if one["due"]:
			return one
	return {}


## The first hire not serving, then the first work not ordered.
static func _to_sign(state: GameStateScript) -> Dictionary:
	for hire: Dictionary in Town.guard()["hires"]:
		if not state.has_seen(Guard.key(hire["id"])):
			return hire
	for work: Dictionary in Town.royal()["works"]:
		if not Royal.stands(work["id"], state.settlement):
			return work
	return {}


## At `piece` of the castle's hall, "" for the square.
static func _told(row: String, title: String, step: String, detail: String, piece: String) -> Dictionary:
	var out := Bearing.at_place(title, step, "town", Town.square())
	if piece != "":
		var stands := RoomArt.placed("%s@%d" % [RoomArt.HOME, Crowning.CASTLE], piece)
		out = Bearing.at_place(title, step, RoomArt.HOME, Vector2i(stands.get_center().x, stands.end.y))
		out["place"] = Text.t("Your castle")
	return out.merged({"row": row, "detail": detail, "due": true})
