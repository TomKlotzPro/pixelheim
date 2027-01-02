class_name CouncilScreen
extends LedgerScreen
## areas: town rooms +town_house*
## The council table, in the town's hall and then in the castle's, under as many
## ribbons as the hero's name gives (Standing.may): the banquets a castle's owner
## can sign for (Banquet); the guard (Guard), who each is and the post they take,
## for the head of the council; the great works to order (Royal), for the boss of
## Pixelheim; and for whoever wears the crown the realm (Realm), its places, the
## promises still owed to them and, once there is a country, its flag (Country).
## It opens where something
## waits. Under each ribbon what the purse can do now comes first and what is
## done last, and a ribbon tells it without being turned to: a coin while
## something there can be paid for, a tick once all of it is done.

const TABLE := 0
const GUARD := 1
const WORKS := 2
const REALM := 3
const RIBBONS := ["The table", "The guard", "The great works", "The realm"]
## The strokes of the banquets' tally.
const STROKES := 5

## The crown's seal on what is signed, by the card's stamp: where its middle
## is from that one's, and how long it takes to come down, from so much larger.
const SEAL := "register/seal"
const SEAL_AT := Vector2(20, 18)
const PRESSED_S := 0.2
const FROM := 2.4
## Whoever is this near the table looks up as it is left.
const HEARS := 14.0 * MapView.TILE

## What lies under the open ribbon, in the order it lay as it was turned to:
## what is signed for stays where it was signed.
var _lie: Array = []
## Whose things the picture shows: what somebody new puts there comes up slowly.
var _left_there: Array = []
## The ribbons this hero has, in order; `tab` is the open one's place among RIBBONS.
var _ribbons := ribbons()


## How many things were signed this time, and whether the last is to be sealed.
var _signed := 0
var _presses := false


static func ribbons() -> Array:
	var has: Array = [Crowning.lives_in_castle(GameState.settlement)]
	for power: String in ["guard", "works", "places"]:
		has.append(Standing.may(power, GameState.progression, GameState.settlement))
	return range(RIBBONS.size()).filter(func(at: int) -> bool: return has[at])


func _open() -> void:
	tab = _waits()
	_left_there = Town.guard()["hires"].map(func(hire: Dictionary) -> String: return "council_" + String(hire["id"]))
	super()


func _title() -> String:
	return "The council table"


## The picture and the words under it lie as the great map's do (RealmScreen).
func _words_at() -> String:
	return "realm"


func _view() -> String:
	return "banquet" if tab == TABLE else "council"


## On it, what each of the guard who serves has left there (tools/ledgers/
## council.py): the watchman's lantern first, its light falls under the rest.
## Under the banquets' ribbon, the hall's table with the chosen one's dishes on it
## (tools/ledgers/banquet.py).
func _show_view() -> void:
	super()
	var there: Array = Guard.serving(GameState.progression.story_seen).map(func(hire: Dictionary) -> String: return "council_" + String(hire["id"]))
	there.reverse()
	if tab == TABLE:
		var next := Banquet.coming(GameState)
		var on := String(rows[selected]["id"]) if not resting else "" if next.is_empty() else String(next["menu"]["id"])
		there = [] if on == "" else ["banquet_" + on]
	for id: String in there:
		var left := Book.drawn(art("ledger/" + id), Vector2(marks["view"][0], marks["view"][1]))
		sheet("view").add_child(left)
		if id not in _left_there and not GameState.settings.reduce_motion:
			left.modulate.a = 0.0
			left.create_tween().tween_property(left, "modulate:a", 1.0, 0.4)
	_left_there = there


func _verb() -> String:
	return "" if resting or rows[selected].get("done", false) else String(rows[selected].get("verb", Text.t("sign")))


## The ribbons' keys before the one that leaves.
func _footer() -> String:
	return super() if _ribbons.size() == 1 else super().replace("Esc  close", "{key:move_left}/{key:move_right}  tabs      Esc  close")


func _info() -> String:
	var state := GameState.settlement
	match tab:
		TABLE:
			var next := Banquet.coming(GameState)
			if not next.is_empty():
				return Text.t("%s: %s. The cook would like to be left alone until then.") % [Banquet.when(next["day"], GameState), Text.mid(next["menu"]["name"])]
			if Banquet.rests(GameState) > 0:
				return Text.t("The cook is asleep, with her shoes on. Nobody has the heart to wake her before her three days are up.")
			return Text.t("%s, if you sign now: the whole village at one table, hungry since noon.") % Banquet.when(Banquet.evening(GameState), GameState)
		GUARD:
			if Guard.serving(GameState.progression.story_seen).is_empty():
				return Text.t("Two suits of armour stand by the throne. There's nobody in them.") if Crowning.lives_in_castle(state) \
					else Text.t("The village has never had a guard. It has had a goose.")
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
	for at: int in _ribbons:
		var left := _left(at)
		if left.is_empty():
			signs[_ribbons.find(at)] = "shared/can"
		elif left.any(func(row: Dictionary) -> bool: return row["enabled"]):
			signs[_ribbons.find(at)] = "shared/coin_small"
	if _ribbons.size() > 1:
		show_ribbons(marks["options"]["tabs"], _ribbons.map(func(at: int) -> String: return RIBBONS[at]), func(place: int) -> void: _switch(_ribbons[place]), signs, _ribbons.find(tab))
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
	elif tab == TABLE:
		all = STROKES
		with = Banquet.held(GameState)
	var m: Dictionary = marks["council"]
	for one in all:
		BookSheet.of("journal").stamp(on, "journal/tally_ink" if one < with else "journal/tally_pencil", [m["tally"][0] + one * int(m["step"]), m["tally"][1]], one)
	var says := Text.t("%d given so far") % with if tab == TABLE else Text.t(["", "%d of %d serving", "%d of %d done", "%d of %d with the crown"][tab]) % [with, all]
	# Past the last stroke, however many there are.
	var box: Array = m["count"]["box"].duplicate()
	box[0] = maxf(box[0], m["tally"][0] + all * int(m["step"]) + 4.0)
	word(on, m["count"].merged({"box": box}, true), says, UiStyle.FADED)


func _command(event: InputEvent) -> Callable:
	for by: int in [-1, 1]:
		if event.is_action_pressed("move_left" if by < 0 else "move_right"):
			return _switch.bind(_ribbons[wrapi(_ribbons.find(tab) + by, 0, _ribbons.size())])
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
## word given before a name to sign and a banquet last, or else where something
## is left to pay.
func _waits() -> int:
	for now: bool in [true, false]:
		for at: int in [REALM, GUARD, WORKS, TABLE]:
			if at in _ribbons and _left(at).any(func(row: Dictionary) -> bool: return row["enabled"] if now else row.has("cost")):
				return at
	return _ribbons[0]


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
	return Faces.drawn_as(String((who.get("hired", {"as": who})["as"] as Dictionary)["sprite"]))


## Their portrait, cut to a stamp's window.
static func _face(sprite: String) -> Texture2D:
	return Ink.part(Faces.of(sprite), Rect2(7, 8, 50, 56))


## Their head as the village sees it, for their row: the tallest of them is
## 33 pixels, and what is drawn higher is a spear.
static func _head(sprite: String) -> Texture2D:
	var frames := Figures.still(Figures.villager(sprite))
	var whole := frames.get_frame_texture(Figures.pick(frames, "idle", "down"), 0) as AtlasTexture
	var drawn := Rect2(Ink.used(whole))
	return Ink.part(whole, Rect2(whole.region.size.x / 2.0 - 8.0, maxf(drawn.end.y - 33.0, drawn.position.y), 16, 16))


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
	return _table() if at == TABLE else _guard() if at == GUARD else _works() if at == WORKS else _realm()


## The banquets of the season, the one signed for with its evening.
func _table() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var next := Banquet.coming(GameState)
	for entry: Dictionary in Banquet.menus(GameState):
		var id: String = entry["id"]
		var signed: bool = not next.is_empty() and next["menu"]["id"] == id
		var blocker := Banquet.blocker(entry, GameState)
		var good: String = entry["gives"]["words"]
		out.append({
			"id": id, "picture": picture_of("feast_" + id), "label": entry["name"], "note": Banquet.when(next["day"], GameState).to_upper() if signed else "", "done": signed,
			"cost": {"gold": entry["cost"]}, "enabled": blocker == "", "why": blocker,
			"line": Text.t("The day after: %s") % (good.left(1).to_lower() + good.substr(1)), "words": entry["words"],
			"action": _paid.bind(Banquet.order.bind(id, GameState)),
		})
	return out


func _guard() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for hire: Dictionary in Town.guard()["hires"]:
		var id: String = hire["id"]
		var sprite := sprite_of(hire)
		var serves := GameState.has_seen(Guard.key(id))
		var blocker := Guard.blocker(hire, GameState)
		out.append({
			"id": id, "who": sprite, "icon": _head(sprite), "label": hire["name"], "note": Text.t("SERVING") if serves else "", "done": serves,
			"cost": {"gold": hire["cost"]}, "enabled": blocker == "", "why": blocker, "line": Guard.post(hire, GameState.settlement), "words": hire["words"],
			"action": _paid.bind(Guard.sign_on.bind(id, GameState)),
		})
	return out


func _works() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for work: Dictionary in Town.royal()["works"].map(Royal.told):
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


## The crown's seal on whatever is signed, pressed there as it is: nothing waits
## for it, so ten signatures take ten presses of E.
func _show_choice() -> void:
	super()
	if resting or rows.is_empty() or not rows[selected].get("done", false):
		_presses = false
		return
	var middle: Array = marks["card"]["stamp"]
	var drawn := art(SEAL)
	var seal := Book.drawn(drawn, Vector2(middle[0], middle[1]) + SEAL_AT - drawn.get_size() / 2.0)
	sheet("card").add_child(seal)
	if _presses and not GameState.settings.reduce_motion:
		seal.pivot_offset = drawn.get_size() * Book.PX / 2.0
		seal.scale = Vector2.ONE * FROM
		seal.modulate.a = 0.0
		var falls := seal.create_tween().set_parallel()
		falls.tween_property(seal, "scale", Vector2.ONE, PRESSED_S).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		falls.tween_property(seal, "modulate:a", 1.0, PRESSED_S / 2.0)
		falls.chain().tween_callback(Sound.play.bind("postmark"))
	elif _presses:
		Sound.play("postmark")
	_presses = false


## Whoever is nearest in the hall has heard the seal come down, once however
## many there were.
func close() -> void:
	var world := get_parent() as World
	if _signed > 0 and world != null and world.player != null:
		var hero := world.player.position
		var near := get_tree().get_nodes_in_group("npcs").filter(func(who: Npc) -> bool: return who.at_leisure() and who.position.distance_to(hero) < HEARS)
		near.sort_custom(func(a: Npc, b: Npc) -> bool: return a.position.distance_squared_to(hero) < b.position.distance_squared_to(hero))
		if not near.is_empty():
			var who: Npc = near[0]
			who.greet(hero - who.position, true)
			world.fx.say(Text.t("Signed and sealed. I heard it land.") if _signed == 1 else Text.t("%d seals. I'll fetch more wax.") % _signed, who.position + Vector2(0, -34))
		elif world.pet != null and world.pet.global_position.distance_to(hero) < HEARS:
			world.pet.speak()
	super()


## `signs` done, with the sound of money well spent: the table's line.
func _paid(signs: Callable) -> String:
	var line: String = signs.call()
	if line != "":
		Sound.play("fund")
		_signed += 1
		_presses = true
	return line


## The middle of the flag's cloth, for its row.
static func _cloth() -> Texture2D:
	return Ink.part(WorldArt.texture("things", "standard_crown"), Rect2(4, 13, 16, 16))


## The table left for the standard beside it, and its two questions.
func _change_flag() -> String:
	var world := get_parent() as World
	close()
	world.stage.change_flag()
	return ""
