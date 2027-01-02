class_name TradesScreen
extends BookPage
## areas: screen trade
## The trades, in the courier's book: two pages each, leafed through by the ribbons. On the left
## whoever teaches it, what they think of one's hands, the three seals and the tool one works with; on
## the right what was made and how well, what was found, and who waits for something one makes. What is
## still to come is in pencil, and a trade nobody has taught yet is a face in pencil and a place. The
## card at the foot tells of what is under the hand. Nothing is made here: that is the bench's
## (BenchScreen). A seal just earned (Trades.fresh) comes down on its page as the book opens. Drawn by
## tools/hand/notebook.py.

const ART := "notebook"
## Where things lie, in the art's pixels.
const FACE := Vector2(20, 29)
const WORDS := Rect2(99, 33, 109, 68)
const SEALS := [Vector2(45, 126), Vector2(112, 126), Vector2(179, 126)]
const SEAL_NAME := 27.0
const TOOL := Vector2(112, 178)
const RIBBON := Vector2(234, 2)
const RIBBON_STEP := 18.6
const RIGHT := Rect2(224, 32, 186, 124)
const PIECES := 10
const PIECE := 18.6
const FINDS := 6
const FIND := 31.0
const FACES := 40.0
const FACE_TALL := 37.0
## How long a seal takes to come down, and from how high it does.
const FALLS_S := 0.32
const HIGH := 2.4

## The trade the book is open at, kept while the game runs.
static var at := ""

var trades: Array = Trades.all()
## Over the pack, leafing past the first page or the last goes on to its next ribbon: told which way.
var beyond: Callable
## What can be looked at on these pages: {at, ring, name, words, foot}, its middle and how far round it
## the pen goes.
var rows: Array[Dictionary] = []
var selected := 0
var page: Control
var card: Control


func _open() -> void:
	open_book("", [19, 11, 190, 14])
	page = sheet("page")
	card = sheet("card")
	if not Trades.fresh.is_empty():
		unasked = true
		at = Trades.fresh["id"]
	elif Trades.by_id(at).is_empty():
		at = trades[maxi(0, trades.find_custom(func(one: Dictionary) -> bool: return taught(one)))]["id"]
	_draw()
	if not Trades.fresh.is_empty():
		Trades.fresh = {}
		_comes_down()


func trade() -> Dictionary:
	return Trades.by_id(at)


static func _step(one: Dictionary) -> int:
	return Trades.step(one["id"], GameState.hero)


## Whether there is anything of `one` to write down yet.
static func taught(one: Dictionary) -> bool:
	return _step(one) > Trades.UNTAUGHT or not Trades.finds(one["id"], GameState.hero).is_empty() \
		or pieces_of(one).any(func(piece: Dictionary) -> bool: return (Trades.is_open(one["id"]) and piece["item"] != "") or piece["grade"] > Afternoons.MISSED)


## What one knows how to make of `one`, each with how well it was ever made: what its recipes give, or
## for a trade without any what it names itself (`pieces`). One that isn't open yet keeps no grades.
static func pieces_of(one: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var id: String = one["id"]
	for entry: Dictionary in Economy.recipes_in_order(GameState.progression.story_seen):
		if entry["job"]["id"] == id and BenchWall.knows(entry, GameState.hero) and (not Brewing.is_brew(entry) or Brewing.knows(entry["id"], GameState.hero)):
			out.append({"name": Catalog.item_name(entry["itemId"]), "icon": ItemIcons.texture(entry["itemId"]), "needs": entry["needs"], "item": entry["itemId"],
				"grade": Trades.best(id, entry["id"], GameState.hero) if Trades.is_open(id) else Afternoons.GOOD})
	for piece: Dictionary in one.get("pieces", []):
		out.append({"name": piece["name"], "icon": WorldArt.texture(piece["art"][0], piece["art"][1]), "needs": {}, "item": "", "grade": Trades.best(id, piece["id"], GameState.hero)})
	return out


## Who waits today for something `one` makes: {who, says, at}, those who have asked already first.
static func waiting(one: Dictionary) -> Array[Dictionary]:
	var items := Economy.recipes().filter(func(entry: Dictionary) -> bool: return entry["job"]["id"] == one["id"]).map(func(entry: Dictionary) -> String: return entry["itemId"])
	var out: Array[Dictionary] = []
	for quest: Dictionary in Quests.all():
		if BenchWall.waits(quest, GameState.progression) and quest["objective"]["itemId"] in items:
			out.append({"who": quest["giver"], "says": quest["brief"]})
	for need in Needs.today(GameState):
		var quest := Quests.by_id(need["id"])
		var item: String = need.get("item", quest["objective"].get("itemId", "") if not quest.is_empty() and quest["objective"]["kind"] == "craft" else "")
		if need.get("trade", "") == one["id"] or item in items:
			out.append({"who": need["who"], "says": need.get("brief", need["says"])})
	return out


# ---- the pages -------------------------------------------------------------------------

func _draw() -> void:
	Layout.clear(page)
	rows = []
	var one := trade()
	var known := taught(one)
	var title := book.get_node(^"title") as Label
	title.text = one["name"]
	title.add_theme_color_override("font_color", UiStyle.INK if known else UiStyle.FADED)
	_ribbons()
	_teacher(one, known)
	if known:
		_seals(one)
		_tool(one)
		_right(one)
	selected = clampi(selected, 0, maxi(0, rows.size() - 1))
	for index in rows.size():
		var reach := Vector2.ONE * (float(rows[index]["ring"]) - 2.0)
		page.add_child(_press(Rect2(rows[index]["at"] - reach, reach * 2.0), _select.bind(index)))
	_tell()


func _ribbons() -> void:
	for index in trades.size():
		var one: Dictionary = trades[index]
		var here: bool = one["id"] == at
		var spot := RIBBON + Vector2(RIBBON_STEP * index, 0)
		_put("ribbon_on" if here else "ribbon", spot)
		_put(("lit_" if here else "mark_" if taught(one) else "pale_") + one["id"], spot + Vector2(0, 11 if here else 8))
		page.add_child(_press(Rect2(spot - Vector2(9, 2), Vector2(18, 26)), _leaf_to.bind(index)))


## Their face, where they are, and what they think of one's hands today.
func _teacher(one: Dictionary, known: bool) -> void:
	var who := Npcs.by_id(one["teacher"], GameState.settlement.settlers)
	_put("frame", FACE)
	var step := _step(one)
	var said: String = one["says"][step - 1] if known and step > 0 and one.has("says") else ""
	var face := Faces.of(who.get("sprite", ""), said)
	if face != null:
		page.add_child(Book.drawn(face if known else SkillsScreen.pencilled(face, "far"), FACE + Vector2(3, 3)))
	var faded := UiStyle.FADED
	_say(who.get("name", ""), Rect2(WORDS.position, Vector2(WORDS.size.x, 9)), "left", UiStyle.TEXT, UiStyle.INK if known else faded, true)
	_say(Catalog.place_name(who.get("mapId", "town")), Rect2(WORDS.position + Vector2(0, 10), Vector2(WORDS.size.x, 8)), "left", 16, faded)
	if not known:
		said = ""
	elif said == "":
		said = Text.t("Nothing said yet. Only a look.")
	var words := Book.ink("", 18, UiStyle.INK)
	page.add_child(words)
	var room := Rect2(WORDS.position + Vector2(0, 22), WORDS.size - Vector2(0, 22))
	Book.fitted(words, said, room.size * Book.PX, [26, 24, 22, 20, 18] if GameState.settings.large_text else [20, 18, 17, 16])
	Book.write(words, [room.position.x, room.position.y, room.size.x, room.size.y])
	words.text = said


func _seals(one: Dictionary) -> void:
	var step := _step(one)
	var due := _lesson(one)
	for nth in [Trades.APPRENTICE, Trades.COMPANION, Trades.MASTER]:
		var spot: Vector2 = SEALS[nth - 1]
		var has: bool = step >= nth
		var drawn := _put("seal_%s_%d" % [at, nth] if has else "seal_none", spot)
		drawn.name = "seal_%d" % nth
		var called := Trades.step_name(nth)
		_say(called, Rect2(spot + Vector2(-32, SEAL_NAME), Vector2(64, 8)), "center", 18, UiStyle.INK if has else UiStyle.FADED, has)
		_row(spot, 17, called, _of_seal(one, nth, step, due))


## What is said of seal `nth`: whose it is, what it takes, or that it can wait.
func _of_seal(one: Dictionary, nth: int, step: int, due: Dictionary) -> String:
	var who: String = Npcs.by_id(one["teacher"], [])["name"]
	if step >= nth:
		return Text.t("%s put it there.") % who
	if step + 1 < nth:
		return Text.t("One thing at a time.")
	return due.get("says", Text.t("%s will ask, one of these days.") % who)


## The piece this trade's teacher asks for now: under way, or about to be: {says}, {} for none.
func _lesson(one: Dictionary) -> Dictionary:
	for tale: Dictionary in Tales.all():
		if tale.get("trade", {}).get("id", "") == one["id"] and Tales.begun(tale["id"], GameState) and not Tales.told(tale["id"], GameState):
			return {"says": "%s. %s" % [tale["title"], Tales.beat(tale["id"], GameState).get("text", "")]}
	var next := Tales.lesson(one["teacher"], GameState)
	return {} if next == "" or Tales.by_id(next)["trade"]["id"] != one["id"] else {"says": Text.t("%s has a piece in mind for you.") % Npcs.by_id(one["teacher"], [])["name"]}


## What one works with, and its name.
func _tool(one: Dictionary) -> void:
	var step := _step(one)
	if step == Trades.UNTAUGHT or not one.has("tool"):
		return
	if WorldArt.has(ART, "tool_%s_%d" % [at, step]):
		_put("tool_%s_%d" % [at, step], TOOL).name = "tool"
	_say(one["tool"][step - 1], Rect2(TOOL + Vector2(-92, 17), Vector2(184, 9)), "center", 18, UiStyle.INK).name = "tool_name"


func _right(one: Dictionary) -> void:
	var y := RIGHT.position.y
	var pieces := pieces_of(one)
	var finds: Array = one.get("finds", [])
	var who_waits := waiting(one)
	# Closer together where it is too much for one page.
	var lines := ceilf(pieces.size() / float(PIECES))
	var tight := lines * PIECE + ceilf(finds.size() / float(FINDS)) * FIND + 12.0 + (FACE_TALL if who_waits else 0.0) > RIGHT.size.y
	var line := 16.5 if tight else PIECE
	var deep := 28.0 if tight else FIND
	for nth in pieces.size():
		var piece := pieces[nth]
		var made: bool = piece["grade"] > Afternoons.MISSED
		var corner := Vector2(RIGHT.position.x + PIECE * (nth % PIECES) + 1, y + line * (nth / PIECES))
		var icon: Texture2D = piece["icon"]
		page.add_child(Book.drawn(icon if made else SkillsScreen.pencilled(icon, "far"), corner + ((Vector2(16, 16) - icon.get_size()) / 2.0).round()))
		if Trades.is_open(at) and piece["grade"] >= Afternoons.SUPERB:
			page.add_child(Book.drawn(WorldArt.texture("bench", "mark"), corner + Vector2(10, 9)))
		_row(corner + Vector2(8, 8), 11, piece["name"], _takes(piece["needs"]), _how_well(piece["grade"]) if Trades.is_open(at) else "")
	y = _under(y, line * lines, tight)
	var found := Trades.finds(at, GameState.hero)
	for nth in finds.size():
		var find: Dictionary = finds[nth]
		var has: bool = find["id"] in found
		var picture := WorldArt.texture(find["art"][0], find["art"][1])
		var middle := Vector2(RIGHT.position.x + FIND * (nth % FINDS + 0.5), y + deep * (nth / FINDS + 0.5) - 1)
		page.add_child(Book.drawn(picture if has else BenchScreen.chalked(picture, SkillsScreen.PENCIL["far"], SkillsScreen.PENCIL_PALE), (middle - picture.get_size() / 2.0).round()))
		if not has and Trades.has_heard(at, find["id"], GameState):
			_row(middle, 17, find["name"], find["said"], Npcs.by_id(find["who"], GameState.settlement.settlers).get("name", ""))
		else:
			_row(middle, 17, find["name"] if has else Text.t("Not found yet"), find["line"] if has else _half_told(find["id"]))
		if has and at == Herbs.TRADE:
			rows[-1]["sheet"] = find["id"]
	var last := y + deep * (ceilf(finds.size() / float(FINDS)) - 1.0)
	y = _under(y, deep * ceilf(finds.size() / float(FINDS)), tight)
	var faces := Vector2(RIGHT.position.x + 4, y + (0 if tight else 2))
	var many := mini(who_waits.size(), 4)
	# No room under it all: beside the last of the finds.
	if many > 0 and y + FACE_TALL > RIGHT.end.y + 1.0:
		many = mini(many, int(FIND * (FINDS - 1 - (finds.size() - 1) % FINDS) / FACES))
		faces = Vector2(RIGHT.end.x - FACES * many, last)
	for nth in many:
		var who := Npcs.by_id(who_waits[nth]["who"], GameState.settlement.settlers)
		var corner := faces + Vector2(FACES * nth, 0)
		_stamped(who, corner)
		_row(corner + Vector2(16, 16), 22, who.get("name", ""), who_waits[nth]["says"], Text.t("Waiting for it."))


## What is known of a find before it is one: the riddle Hessa told of a plant (Herbs).
static func _half_told(id: String) -> String:
	var heard := Herbs.heard(id, GameState.hero)
	return heard if heard != "" else Text.t("You'll know it when you see it.")


## What follows `tall` of things begun at `y` begins here, past a rule in pencil.
func _under(y: float, tall: float, tight := false) -> float:
	if tall <= 0.0:
		return y
	var rule := ColorRect.new()
	rule.color = Color(SkillsScreen.PENCIL_PALE, 0.7)
	rule.position = Vector2(RIGHT.position.x, y + tall + (1 if tight else 2)).round() * Book.PX
	rule.size = Vector2(RIGHT.size.x, 1) * Book.PX
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.add_child(rule)
	return y + tall + (4 if tight else 6)


## A face on the stamp of where they live, as the journal's People have them.
func _stamped(who: Dictionary, corner: Vector2) -> void:
	var art := BookSheet.of("journal")
	var people: Dictionary = art.marks["people"]
	art.stamp(page, "journal/face_" + people["skies"].get(who.get("mapId", ""), "town"), [corner.x, corner.y])
	var sprite: String = who.get("sprite", "")
	var face := Faces.of(sprite)
	if face != null:
		var room: Array = people["face"]
		page.add_child(Book.drawn(Ink.part(face, Rect2(room[0], people["hats"].get(sprite, room[1]), room[2], room[3])), corner))


static func _takes(needs: Dictionary) -> String:
	return "" if needs.is_empty() else Text.t("It takes %s.") % Text.listed(needs.keys().map(func(need: String) -> String: return Text.count(int(needs[need]), Catalog.item_name(need))))


static func _how_well(grade: int) -> String:
	match grade:
		Afternoons.MISSED:
			return Text.t("Not made yet.")
		Afternoons.POOR:
			return Text.t("Made, more or less.")
		Afternoons.GOOD:
			return Text.t("Well made.")
	return Text.t("Superbly made, once. Once is enough.")


func _row(middle: Vector2, ring: int, called: String, words: String, foot := "") -> void:
	rows.append({"at": middle, "ring": ring, "name": called, "words": words, "foot": foot})


# ---- what is under the hand --------------------------------------------------------------

func _tell() -> void:
	Layout.clear(card)
	var mark: Dictionary = Book.marks("animal")["card"]
	card.add_child(Book.piece("animal/card"))
	if not rows.is_empty():
		_put("loop_%d" % rows[selected]["ring"], rows[selected]["at"], card)
	var one := trade()
	var row: Dictionary = rows[selected] if not rows.is_empty() else {
		"name": one["name"], "words": Text.t("Nobody has taught you yet. They say %s knows how.") % Text.mid(Npcs.by_id(one["teacher"], GameState.settlement.settlers).get("name", "")), "foot": ""}
	var large := GameState.settings.large_text
	_say(row["name"], Rect2(mark["name"][0], mark["name"][1], 158, mark["name"][3]), "left", UiStyle.BIG, UiStyle.INK, true, card)
	var box: Array = mark["words"]
	var said: String = row["words"] + (" " + row["foot"] if row["foot"] != "" else "") if large else row["words"]
	var words := Book.ink("", 18, UiStyle.INK)
	card.add_child(words)
	var room := Vector2(box[2], 28 if large or row["foot"] == "" else box[3]) * Book.PX
	Book.fitted(words, said, room, [26, 24, 22, 20, 18] if large else [18, 17, 16])
	Book.write(words, [box[0], box[1], box[2], room.y / Book.PX])
	words.text = said
	if not large and row["foot"] != "":
		_say(row["foot"], Rect2(mark["foot"][0], mark["foot"][1], mark["foot"][2], mark["foot"][3]), "left", 18, UiStyle.FADED, false, card)
	var keys := "{key:move_left}/{key:move_right}  tabs      " + ("{key:move_up}/{key:move_down}  choose      " if rows.size() > 1 else "")
	say_keys(keys + ("{key:interact}  look closer      " if row.has("sheet") else "") + "Esc  close")


## Piece `what` of the notebook's, its foot on `spot`.
func _put(what: String, spot: Vector2, onto := page) -> TextureRect:
	var out := Book.drawn(WorldArt.texture(ART, what), (spot - WorldArt.foot(ART, what)).round())
	onto.add_child(out)
	return out


func _say(text: String, box: Rect2, align: String, px: int, color: Color, bold := false, on := page) -> Label:
	var sizes := [30, 26, 23, 20, 18, 17, 16].filter(func(size: int) -> bool: return size <= (roundi(px * 1.35) if GameState.settings.large_text else px))
	var line := Book.line(text, box.position + Vector2(box.size.x * {"left": 0.0, "center": 0.5, "right": 1.0}[align], box.size.y / 2.0), Book.fitting(text, box.size.x * Book.PX, sizes, bold), color, bold, align)
	on.add_child(line)
	return line


func _press(room: Rect2, does: Callable) -> Control:
	var out := Control.new()
	out.position = room.position * Book.PX
	out.size = room.size * Book.PX
	out.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	UiStyle.clicks(out, does)
	return out


## Of the harness's report: how many there are to look at, and the one that is.
func told() -> String:
	return "%d %s" % [rows.size(), rows[selected]["name"] if not rows.is_empty() else "nobody"]


# ---- the hands -------------------------------------------------------------------------

func _command(event: InputEvent) -> Callable:
	for way: Array in [["move_left", -1], ["move_right", 1]]:
		if event.is_action_pressed(way[0]):
			return _leaf.bind(way[1])
	for way: Array in [["move_up", -1], ["move_down", 1]]:
		if event.is_action_pressed(way[0]) and rows.size() > 1:
			return _select.bind(wrapi(selected + way[1], 0, rows.size()))
	if event.is_action_pressed("interact") and not rows.is_empty() and rows[selected].has("sheet"):
		return _look_closer
	var by := Controls.paged(event)
	return _leaf.bind(by) if by != 0 else Callable()


## The sheet of the herbarium under the hand, over the book.
func _look_closer() -> void:
	var sheet := HerbSheet.new()
	sheet.at = rows[selected]["sheet"]
	Sound.play("ui_page")
	open_over(sheet)


func _leaf(by: int) -> void:
	var to := trades.find_custom(func(one: Dictionary) -> bool: return one["id"] == at) + by
	if beyond.is_valid() and to != clampi(to, 0, trades.size() - 1):
		close()
		beyond.call(by)
		return
	_leaf_to(wrapi(to, 0, trades.size()))


func _leaf_to(index: int) -> void:
	if trades[index]["id"] == at:
		return
	at = trades[index]["id"]
	selected = 0
	Sound.play("ui_page")
	_draw()


func _select(index: int) -> void:
	if index == selected:
		if rows[index].has("sheet"):
			_look_closer()
		return
	selected = index
	Sound.play("ui_tick", true, 1.0, -10.0)
	_tell()


# ---- a seal given ------------------------------------------------------------------------

## The seal just earned comes down on the page, and the tool that goes with it is there when it has.
func _comes_down() -> void:
	selected = _step(trade()) - 1
	_tell()
	var seal := page.get_node_or_null("seal_%d" % _step(trade())) as Control
	if seal == null:
		return
	if GameState.settings.reduce_motion:
		Sound.play("postmark")
		return
	var with_it: Array = [page.get_node_or_null(^"tool"), page.get_node_or_null(^"tool_name")].filter(func(node: Node) -> bool: return node != null)
	for node: Control in with_it:
		node.modulate.a = 0.0
	seal.pivot_offset = WorldArt.foot(ART, "seal_%s_1" % at) * Book.PX
	seal.scale = Vector2.ONE * HIGH
	seal.modulate.a = 0.0
	var tween := seal.create_tween()
	tween.tween_interval(RISE_S + 0.45)
	tween.tween_property(seal, "modulate:a", 1.0, 0.08)
	tween.parallel().tween_property(seal, "scale", Vector2.ONE, FALLS_S).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(Sound.play.bind("postmark"))
	tween.tween_property(book, "position:y", 5.0, 0.04)
	tween.tween_property(book, "position:y", 0.0, 0.16).set_trans(Tween.TRANS_BACK)
	for node: Control in with_it:
		tween.tween_property(node, "modulate:a", 1.0, 0.35)
