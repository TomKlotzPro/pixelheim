class_name CrownDay
extends RefCounted
## areas: quest town story rooms +town_house*
## What the castle has waiting for the hero, told where they look for what to
## do, as market day is (MarketDay.notice), after the evening of the four gifts
## (FourGifts) and with the council's own business (`_council`), which need no
## castle: the banquet signed for or the plate kept
## from it (Banquet), the night to spend in it and the
## crown before its door (Crowning), who stands before the throne this morning
## (Court), the captain's report (Guard), the country about to be born
## (Country), the crown's word still owed to a place and the camp to send the
## company to next (Realm), and what the council table can sign. The journal
## has a row for each; the Next line leads to the first that is due once
## nothing else is asked (Bearing.after).

const GameStateScript := preload("res://scripts/state/game_state.gd")


## Each a lead of Bearing's with its `row` in the journal, that row's
## `detail`, and whether it is `due`: what costs more than the purse holds can
## wait, and so can the table, once the hero has signed at it and while there
## is somebody to lead the company.
static func waiting(state: GameStateScript) -> Array[Dictionary]:
	var out := FourGifts.waiting(state)
	if not Crowning.lives_in_castle(state.settlement):
		return out + _council(state)
	var feast := Banquet.coming(state)
	# At table, the evening is all there is: the captain sits there too, his
	# report by the gate waits till he is back at it.
	var at_table := not Banquet.on(state).is_empty()
	if at_table:
		out.append(_told("banquet", Banquet.on(state)["name"], Text.t("At table until eleven: they'd all like a word with you"), Banquet.on(state)["words"], "throne"))
	elif not feast.is_empty():
		var open := Banquet.due(state)
		var step := Text.t("The great hall is open, and they're waiting for you") if open else Text.t("%s: a banquet in the great hall") % Banquet.when(feast["day"], state)
		out.append(_told("banquet", feast["menu"]["name"], step, feast["menu"]["words"], "throne").merged({"due": feast["day"] == Banquet.today(state)}, true))
	elif not Banquet.plate(state).is_empty():
		out.append(_told("plate", Text.t("A plate kept for you"), Text.t("Take it from the castle's kitchen table"), Text.t("They ate without you, and very well. Somebody put a plate under a cover."), "counter_long"))
	var seen := state.progression.story_seen
	if Crowning.CROWNED not in seen:
		var slept := Crowning.NIGHT in seen
		var step := Text.t("Go and see who is whispering outside") if slept else Text.t("Sleep in your castle tonight")
		out.append(_told("crowning", Text.t("Your castle"), step, Text.t("The village is up to something. Nobody will say what. Pip nearly did."), "" if slept else "bed_straw", CrownScene.HERO))
		return out + _council(state) + _first_banquet(state)
	if Country.due(state):
		out.append(_told("country", Text.t("Five villages, one crown"), Text.t("Go and see who has come to the square"), Text.t("The mayor has a list of names. He won't say for what."), ""))
	var hearing := Court.waiting(state)
	if not hearing.is_empty():
		var step := String(Town.court()["waits"]) % Npcs.by_id(hearing["npc"], [])["name"]
		out.append(_told("court", Text.t("The morning's audience"), step, Text.t("Each morning until noon, somebody brings you their troubles. Sit on the throne to hear them."), "throne").merged({"who": hearing["npc"]}, true))
	var afternoon := Afternoons.waits(state)
	if afternoon != "":
		var row := Afternoons.about(afternoon)
		out.append(_told("afternoon", row["title"], row["step"], Text.t("What you answered at court is going on in the village. They'd like you there, until seven."), "", Vector2i(int(row["at"][0]), int(row["at"][1]))).merged({"who": row["folk"][0]["who"]}, true))
	out.append_array(_report(state, at_table))
	if Realm.joined(state.settlement).size() == Realm.places().size() and Realm.country(state.settlement).is_empty() and not Country.due(state):
		out.append(_told("country", Text.t("Five villages, one crown"), Text.t("Sleep on it: all five have joined you"), Text.t("The mayor is writing a list of names. He won't say for what."), "bed_straw"))
	for place: Dictionary in Realm.joined(state.settlement):
		if Realm.owed(place["id"], state.settlement):
			var cost := int(place["promise"]["cost"])
			var step := Text.t("Keep your word to %s (%d gold)") % [Text.mid(place["name"]), cost]
			out.append(_told("word_" + place["id"], Text.t("Your word to %s") % Text.mid(place["name"]), step, place["promise"]["words"], "table_council").merged({"due": state.pack.gold >= cost}, true))
	return out + _council(state).filter(func(one: Dictionary) -> bool: return one["row"] != "report") + _first_banquet(state)


## The captain's report at their post, [] for none.
static func _report(state: GameStateScript, at_table := false) -> Array[Dictionary]:
	if Guard.report(state).is_empty():
		return []
	var hire := Guard.one(Guard.CAPTAIN)
	var who: Dictionary = Npcs.by_id(hire["who"][0], [])
	var post: Dictionary = who["hired"]["as"]
	post = post if Crowning.lives_in_castle(state.settlement) else post.merged(post["village"], true)
	var report := Bearing.at_place(Text.t("The night's round"), Text.t("%s has a report for you") % post["name"], post["mapId"], Vector2i(int(post["x"]), int(post["y"])))
	return [report.merged({"row": "report", "who": who["id"], "place": Guard.post(hire, state.settlement), "detail": Text.t("Each morning the captain hands over whatever was found."), "due": not at_table}, true)]


## What the council has for the hero, whose name lets them sit at it
## (Standing.may), in the town's hall or the castle's: the captain's report, the
## camp to send the company to next, and what the table can sign.
static func _council(state: GameStateScript) -> Array[Dictionary]:
	if not Standing.may("guard", state.progression, state.settlement):
		return []
	var out := _report(state)
	var castle := Crowning.lives_in_castle(state.settlement)
	var camp := _to_free(state)
	if not camp.is_empty():
		var step := Text.t("Send the company out: %s (%d gold)") % [camp["land"], int(camp["cost"])]
		out.append(_told("map", Text.t("The great map"), step, Text.t("In the war room, behind the council table. Clear the camp by a village, and the village may want to join you.") if castle else Text.t("By the council table, in the town hall: a pin for every camp on the roads."), "map_realm", Town.square(), castle).merged({"due": state.pack.gold >= int(camp["cost"])}, true))
	var next := _to_sign(state)
	if not next.is_empty():
		var step := Text.t("Next at the council table: %s (%d gold)") % [next["name"], int(next["cost"])]
		var leaderless := camp.is_empty() and Realm.out(state.settlement).is_empty() and state.pack.gold >= int(next["cost"]) \
			and Realm.camps().any(func(entry: Dictionary) -> bool: return not Realm.is_free(entry["id"], state.settlement))
		out.append(_told("table", Text.t("The council table"), step, Text.t("The war room, by the arch to the right of the throne: people to hire, great works to order.") if castle else Text.t("In the town hall, before the mayor's desk."), "table_council", Town.square(), castle).merged({
			"due": (Guard.serving(state.progression.story_seen).is_empty() and (castle or state.pack.gold >= int(next["cost"]))) or leaderless}, true))
	return out


## The great hall, until its first banquet is signed for.
static func _first_banquet(state: GameStateScript) -> Array[Dictionary]:
	if not (Banquet.coming(state).is_empty() and Banquet.last(state).is_empty()):
		return []
	return [_told("banquet", Text.t("The great hall"), Text.t("Sign for a banquet at the council table"), Text.t("It seats the whole village. Nobody has asked it to yet."), "table_council").merged({"due": false}, true)]


## Where the Next line leads for the crown, {} for nowhere.
static func lead(state: GameStateScript) -> Dictionary:
	for one in waiting(state):
		if one["due"]:
			return one
	return {}


## The camp the company can be sent to next: the first it can be paid for, else
## the first with somebody to lead it; {} while it is out, with none left or with
## none the hero's name lets them send to.
static func _to_free(state: GameStateScript) -> Dictionary:
	if not Realm.out(state.settlement).is_empty():
		return {}
	var led := Realm.camps().filter(func(entry: Dictionary) -> bool: return not Realm.is_free(entry["id"], state.settlement) and state.has_seen(Guard.key(entry["lead"])) \
		and (entry["alone"] or Standing.may("company", state.progression, state.settlement)))
	for entry: Dictionary in led:
		if state.pack.gold >= int(entry["cost"]):
			return entry
	return {} if led.is_empty() else led[0]


## The first hire not serving, then the first work not ordered, of those the
## hero's name lets them sign for.
static func _to_sign(state: GameStateScript) -> Dictionary:
	for hire: Dictionary in Town.guard()["hires"]:
		if not state.has_seen(Guard.key(hire["id"])) and Standing.may(hire.get("needs", "guard"), state.progression, state.settlement) and Guard.trained(hire, state):
			return hire
	for work: Dictionary in Town.royal()["works"]:
		if not Royal.stands(work["id"], state.settlement) and Standing.may("works", state.progression, state.settlement):
			return Royal.told(work)
	return {}


## At `piece`, in whichever room of the castle it stands, or the council's in the
## town's hall until there is one; "" for `outside`, in the village.
static func _told(row: String, title: String, step: String, detail: String, piece: String, outside := Town.square(), castle := true) -> Dictionary:
	var out := Bearing.at_place(title, step, "town", outside)
	if not castle:
		var hall := RoomArt.in_town_hall(piece)
		return Bearing.at_place(title, step, RoomArt.TOWN_HALL, Vector2i(hall.get_center().x, hall.end.y)).merged({"row": row, "detail": detail, "due": true})
	for room: String in ["%s@%d" % [RoomArt.HOME, Crowning.CASTLE]] + RoomArt.WINGS:
		var stands := RoomArt.placed(room, piece)
		if stands.has_area():
			out = Bearing.at_place(title, step, room.get_slice("@", 0), Vector2i(stands.get_center().x, stands.end.y))
			out["place"] = Text.t("Your castle")
	return out.merged({"row": row, "detail": detail, "due": true})
