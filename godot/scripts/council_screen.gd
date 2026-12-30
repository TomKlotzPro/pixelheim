class_name CouncilScreen
extends LedgerScreen
## areas: town rooms +town_house*
## The council table in the castle's hall, for whoever wears the crown, under
## three ribbons: the guard to sign for (Guard), who each is and the post they
## take; the great works to order (Royal); and the realm (Realm), its places,
## the promises still owed to them and, once there is a country, its flag
## (Country). It opens where something waits. Under each ribbon what the purse
## can do now comes first and what is done last, and a ribbon tells it without
## being turned to: a coin while something there can be paid for, a tick once
## all of it is done.

const GUARD := 0
const WORKS := 1
const REALM := 2
const RIBBONS := ["The guard", "The great works", "The realm"]

## What lies under the open ribbon, in the order it lay as it was turned to:
## what is signed for stays where it was signed.
var _lie: Array = []
## Whose things the picture shows: what somebody new puts there comes up slowly.
var _left_there: Array = []


func _open() -> void:
	tab = _waits()
	_left_there = Town.guard()["hires"].map(func(hire: Dictionary) -> String: return hire["id"])
	super()


func _title() -> String:
	return "The council table"


## The picture and the words under it lie as the great map's do (RealmScreen).
func _lay() -> void:
	marks["news"] = marks["realm_news"]
	super()


func _words_at() -> String:
	return "realm"


func _view() -> String:
	return "council"


## On it, what each of the guard who serves has left there (tools/ledgers/
## council.py): the watchman's lantern first, its light falls under the rest.
func _show_view() -> void:
	super()
	var serving := Guard.serving(GameState.progression.story_seen).map(func(hire: Dictionary) -> String: return hire["id"])
	serving.reverse()
	for id: String in serving:
		var left := Book.drawn(art("ledger/council_" + id), Vector2(marks["view"][0], marks["view"][1]))
		sheet("view").add_child(left)
		if id not in _left_there and not GameState.settings.reduce_motion:
			left.modulate.a = 0.0
			left.create_tween().tween_property(left, "modulate:a", 1.0, 0.4)
	_left_there = serving


func _verb() -> String:
	return "" if resting or rows[selected].get("done", false) else String(rows[selected].get("verb", Text.t("sign")))


## The ribbons' keys before the one that leaves.
func _footer() -> String:
	return super().replace("Esc  close", "{key:move_left}/{key:move_right}  tabs      Esc  close")


func _info() -> String:
	var state := GameState.settlement
	match tab:
		GUARD:
			if Guard.serving(GameState.progression.story_seen).is_empty():
				return Text.t("Two suits of armour stand by the throne. There's nobody in them.")
			return Text.t("Each morning the captain tells you what the night's round found: %s for every name signed here, and whatever else was lying about.") % Text.coins(Guard.each(GameState))
		WORKS:
			return Text.t("All of it stands. The mayor has run out of ribbon.") if _left(WORKS).is_empty() else Text.t("Paid once, there for good. The mayor has a speech ready for each.")
	if not Realm.country(state).is_empty():
		return Text.t("Five villages, one table. Nobody has agreed on the seating yet.")
	if Realm.joined(state).is_empty():
		return Text.t("Free a place's road, and it sends somebody to your throne. The great map is on the wall, behind the table.")
	return Text.t("A word you gave waits here until it's kept. They've written it down too. Twice.")


func _refresh() -> void:
	super()
	var signs := {}
	for at in RIBBONS.size():
		var left := _left(at)
		if left.is_empty():
			signs[at] = "shared/can"
		elif left.any(func(row: Dictionary) -> bool: return row["enabled"]):
			signs[at] = "shared/coin_small"
	show_ribbons(marks["options"]["tabs"], RIBBONS, _switch, signs)
	_count()


## How far along the open ribbon is: a stroke for each, the journal's tally,
## and the same in words.
func _count() -> void:
	var on := sheet("head")
	Layout.clear(on)
	var all := _of(tab).filter(func(row: Dictionary) -> bool: return not row.has("flag")).size()
	var with := all - _left(tab).size()
	if tab == REALM:
		with = Realm.joined(GameState.settlement).size()
	var m: Dictionary = marks["council"]
	for one in all:
		BookSheet.of("journal").stamp(on, "journal/tally_ink" if one < with else "journal/tally_pencil", [m["tally"][0] + one * int(m["step"]), m["tally"][1]], one)
	word(on, m["count"], Text.t(["%d of %d serving", "%d of %d done", "%d of %d with the crown"][tab]) % [with, all], UiStyle.FADED)


func _command(event: InputEvent) -> Callable:
	for by: int in [-1, 1]:
		if event.is_action_pressed("move_left" if by < 0 else "move_right"):
			return _switch.bind(wrapi(tab + by, 0, RIBBONS.size()))
	return super(event)


## Another ribbon, on the first thing under it.
func _switch(index: int) -> void:
	if index == tab:
		return
	tab = index
	_lie.clear()
	_kept = ""
	first = 0
	selected = 0
	resting = false
	status.text = ""
	Sound.play("ui_page")
	_refresh()
	draw_choice()


## The ribbon the table opens on: where the purse can do something now, a
## word given before a name to sign, or else where something is left to pay.
func _waits() -> int:
	for now: bool in [true, false]:
		for at: int in [REALM, GUARD, WORKS]:
			if _left(at).any(func(row: Dictionary) -> bool: return row["enabled"] if now else row.has("cost")):
				return at
	return GUARD


## What is still to do under the ribbon `at`: the flag can change for ever.
func _left(at: int) -> Array[Dictionary]:
	return _of(at).filter(func(row: Dictionary) -> bool: return not row.get("done", false) and not row.has("flag"))


func _card(row: Dictionary) -> Dictionary:
	if row.get("who", "") == "":
		return super(row)
	return super(row).merged({"face": _face(row["who"])}, true)


## Whose picture somebody the crown can hire goes by.
static func sprite_of(hire: Dictionary) -> String:
	var who := Npcs.by_id(String(hire["who"][0]), [])
	return String((who.get("hired", {"as": who})["as"] as Dictionary)["sprite"])


## Their portrait, cut to a stamp's window.
static func _face(sprite: String) -> Texture2D:
	var cut := AtlasTexture.new()
	cut.atlas = Faces.of(sprite)
	cut.region = Rect2(7, 8, 50, 56)
	return cut


## Their head as the village sees it, for their row: the tallest of them is
## 33 pixels, and what is drawn higher is a spear.
static func _head(sprite: String) -> Texture2D:
	var frames := Figures.still(Figures.villager(sprite))
	var whole := frames.get_frame_texture(Figures.pick(frames, "idle", "down"), 0) as AtlasTexture
	var drawn := Rect2(Ink.used(whole))
	var cut := AtlasTexture.new()
	cut.atlas = whole.atlas
	cut.region = Rect2(whole.region.position + Vector2(whole.region.size.x / 2.0 - 8.0, maxf(drawn.end.y - 33.0, drawn.position.y)), Vector2(16, 16))
	return cut


func _rows() -> Array[Dictionary]:
	var out := _of(tab)
	if _lie.is_empty():
		for place in 3:
			for row in out:
				if place == (0 if row["enabled"] else 2 if row.get("done", false) else 1):
					_lie.append(row["id"])
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _lie.find(a["id"]) < _lie.find(b["id"]))
	return out


## All that lies under the ribbon `at`, each with its `id`.
func _of(at: int) -> Array[Dictionary]:
	return _guard() if at == GUARD else _works() if at == WORKS else _realm()


func _guard() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for hire: Dictionary in Town.guard()["hires"]:
		var id: String = hire["id"]
		var sprite := sprite_of(hire)
		var serves := GameState.has_seen(Guard.key(id))
		var blocker := Guard.blocker(hire, GameState)
		out.append({
			"id": id, "who": sprite, "icon": _head(sprite), "label": hire["name"], "note": Text.t("SERVING") if serves else "", "done": serves,
			"cost": {"gold": hire["cost"]}, "enabled": blocker == "", "why": blocker, "line": hire["post"], "words": hire["words"],
			"action": _paid.bind(Guard.sign_on.bind(id, GameState)),
		})
	return out


func _works() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for work: Dictionary in Town.royal()["works"]:
		var id: String = work["id"]
		var stands := Royal.stands(id, GameState.settlement)
		var blocker := Royal.blocker(work, GameState)
		out.append({
			"id": id, "picture": picture_of(id), "label": work["name"], "note": Text.t("DONE") if stands else "", "done": stands,
			"cost": {"gold": work["cost"]}, "enabled": blocker == "", "why": blocker, "line": work["where"], "words": work["words"],
			"action": _paid.bind(Royal.order.bind(id, GameState)),
		})
	return out


## Each place: the word it was given and what that costs, that it is with the
## crown, or its envoy, still at home; and the country's flag.
func _realm() -> Array[Dictionary]:
	var state := GameState.settlement
	var owed: Array[Dictionary] = []
	var others: Array[Dictionary] = []
	for place: Dictionary in Realm.places():
		var id: String = place["id"]
		var asked: Dictionary = place["promise"]
		if Realm.owed(id, state):
			owed.append({
				"id": id, "verb": Text.t("keep it"), "picture": picture_of(asked["piece"]["art"]), "label": Text.t("Your word to %s") % Text.mid(place["name"]),
				"cost": {"gold": asked["cost"]}, "enabled": GameState.pack.gold >= int(asked["cost"]), "why": Text.t("Not enough gold."), "line": asked["where"], "words": asked["words"],
				"action": _paid.bind(Realm.keep.bind(id, GameState)),
			})
		elif Realm.has_joined(id, state):
			others.append({
				"id": id, "picture": picture_of(asked["piece"]["art"]), "label": place["name"], "note": Text.t("WITH THE CROWN"), "done": true,
				"enabled": false, "why": Text.t("Your word is kept."), "line": asked["where"], "words": asked["line"],
			})
		else:
			var envoy := Npcs.by_id(place["envoy"], [])
			var sprite: String = envoy["sprite"]
			var says := Text.t("Their envoy is on the way to your throne, rehearsing.") if Realm.is_free(place["camp"], state) \
				else Text.t("Their road isn't safe yet. Send the company, from the great map.")
			others.append({
				"id": id, "who": sprite, "icon": _head(sprite), "label": place["name"], "note": Text.t("NOT YET"), "verb": "",
				"enabled": false, "why": says, "line": envoy["name"], "words": says,
			})
	if not Realm.country(state).is_empty():
		var flag: Dictionary = Realm.birth()["row"]
		owed.append({"id": "flag", "flag": true, "icon": _cloth(), "label": flag["name"], "note": "", "verb": Text.t("change"), "enabled": true, "line": flag["where"], "words": flag["words"], "action": _change_flag})
	return owed + others


## `signs` done, with the sound of money well spent: the table's line.
func _paid(signs: Callable) -> String:
	var line: String = signs.call()
	if line != "":
		Sound.play("fund")
	return line


## The middle of the flag's cloth, for its row.
static func _cloth() -> Texture2D:
	var whole := WorldArt.texture("things", "standard_crown")
	var cut := AtlasTexture.new()
	cut.atlas = whole.atlas
	cut.region = Rect2(whole.region.position + Vector2(4, 13), Vector2(16, 16))
	return cut


## The table left for the standard beside it, and its two questions.
func _change_flag() -> String:
	var world := get_parent() as World
	close()
	world.stage.change_flag()
	return ""
