class_name BenchScreen
extends GestureScreen
## areas: trade screen
## The bench one works at, and the wall behind it where what one knows how to make hangs (BenchWall).
## The arrows go from hook to hook, and the piece under the hand is on the bench, big, with what it
## takes. E takes it down: for a piece of gear the hand is then on what there is to choose, the grip
## (the stat it lends) and the bath (the quirk a superb one has), and E again is the trade's own
## gesture (trades.json's `gesture`). Once it was made well, one key makes the same again with no
## gesture. The piece is held up, and a superb one may be named. Drawn by tools/hand/bench.py.

const ART := "bench"
const STONE := preload("res://assets/world/bench_wall.png")
const PLANKS := preload("res://assets/world/bench_planks.png")
const TOP := preload("res://assets/world/bench_top.png")
const SIZE := Vector2(427, 240)
const HIGH := 118.0
## What is on the bench, by its middle or its corner.
const LAID := Vector2(47, 163)
const SLIP := Vector2(94, 121)
const SLATE := Vector2(94, 174)
const STUFF := Vector2(102, 180)
const GRIPS := Vector2(297, 131)
const BATHS := Vector2(297, 172)
const STEP := 28.0
## Where a piece is held up, and its card under it.
const HELD_AT := Vector2(213, 76)
const PLATE := Vector2(213, 189)
const CHALK := Color("ded6cc")
const CHALKED := Color("948c9a")
enum { WALL, GRIP, BATH, HELD }

## The recipe each bench was left at, while the game runs.
static var _left := {}
static var _chalked := {}
static var _twice := {}

## Whose pieces hang here, and whether the hands are at home.
var trades: Array[String] = ["smithing"]
var at_home := false
## The item under the hand as one comes, "" for none in particular.
var first := ""
var hooks: Array[Dictionary] = []
var at := 0
var row := WALL
var made := {}
var field: LineEdit
var stones: Stones
var picture: Picture
var lamp: Sprite2D
## A piece held up, and the light it is held in.
var halo: Sprite2D
var held: Sprite2D
var words: Control
## How far along the wall one looks, in its pixels.
var far := 0.0
var _slid: Tween


func _open() -> void:
	on_done = func(_grade: int) -> void: pass
	_lay(SIZE, Rect2())
	stones = Stones.new()
	stones.of = self
	picture = Picture.new()
	picture.of = self
	# The lamp falls on the stones, behind what hangs there and no lower than the bench.
	var lit := Control.new()
	lit.clip_contents = true
	lamp = Sprite2D.new()
	lamp.texture = WorldArt.texture(ART, "light")
	lamp.material = Lights.glow()
	lit.add_child(lamp)
	for part: Control in [stones, lit, picture]:
		_put_on(part)
	lit.size.y = HIGH
	halo = Sprite2D.new()
	halo.texture = WorldArt.texture(ART, "light")
	halo.material = Lights.glow()
	halo.position = HELD_AT
	halo.modulate = Color(1, 1, 1, 1.6)
	held = Sprite2D.new()
	stage.add_child(halo)
	stage.add_child(held)
	words = Control.new()
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(words)
	_hang()
	at = _first()
	far = _page() * BenchWall.SEEN * BenchWall.BAY
	_refresh()


func _hang() -> void:
	hooks = hangs(trades)


## What hangs at the bench of `of`. A brew is there once it is found, and never before: that is the cauldron's (BrewScreen).
static func hangs(of: Array[String]) -> Array[Dictionary]:
	return BenchWall.hooks(Economy.recipes_in_order(GameState.progression.story_seen).filter(func(entry: Dictionary) -> bool:
		return entry["job"]["id"] in of and (not Brewing.is_brew(entry) or Brewing.knows(entry["id"], GameState.hero))), GameState.hero)


## Where the hand is as one comes: what was come for, what somebody asked for, else where it was,
## else the first that can be made here and now.
func _first() -> int:
	for item_id: String in [first, wanted(), _left.get(trades[0], "")]:
		var hook := hooks.find_custom(func(one: Dictionary) -> bool: return item_id in [one["entry"]["id"], one["entry"]["itemId"]])
		if hook >= 0:
			return hook
	return maxi(0, hooks.find_custom(func(hook: Dictionary) -> bool: return hook["known"] and lacks(hook["entry"]).is_empty()))


## What a lesson or a quest taken still asks for and that hangs here, "" for nothing.
func wanted() -> String:
	for hook in hooks:
		if hook["entry"].has("lesson") and not GameState.pack.items.has(hook["entry"]["itemId"]):
			return hook["entry"]["itemId"]
	for quest: Dictionary in Quests.all():
		if BenchWall.waits(quest, GameState.progression) and hooks.any(func(hook: Dictionary) -> bool: return hook["entry"]["itemId"] == quest["objective"]["itemId"]):
			return quest["objective"]["itemId"]
	return ""


## The trades one works at home: those of the forge, the trestle and the loom, and the brews one knows.
static func at_home_trades() -> Array[String]:
	var out: Array[String] = ["smithing", "joinery", "sewing", "alchemy"]
	return out.filter(func(job: String) -> bool: return Economy.recipes().any(func(entry: Dictionary) -> bool: return entry["job"]["id"] == job))


# --- What is under the hand ---------------------------------------------------------

func recipe() -> Dictionary:
	return hooks[at]["entry"]


func item() -> Dictionary:
	return Catalog.item(recipe()["itemId"])


func job() -> String:
	return recipe()["job"]["id"]


## What `of` asks for that the pack hasn't.
static func lacks(of: Dictionary) -> Array:
	return of["needs"].keys().filter(func(need: String) -> bool: return Catalog.held(GameState.pack.items, need) < int(of["needs"][need]))


func can() -> bool:
	return _why_not() == ""


## What there is to choose: a stat for any piece of gear, a quirk where neither the piece nor its set
## has one.
func choices(of: int) -> Array:
	if not hooks[at]["known"] or not item().has("slot") or not Trades.is_open(job()) or Catalog.is_unique(recipe()["itemId"]):
		return []
	if of == GRIP:
		return Text.doc("trades")["grips"]
	if of != BATH:
		return []
	return [] if item().has("set") or item().has("quirk") else _baths()


func _baths() -> Array:
	return Trades.by_id(job()).get("baths", Text.doc("trades")["baths"])


## What is chosen of them: what was last, else the stat the hero has most of, or the first bath.
func chosen(of: int) -> String:
	var kept: String = GameState.hero.jobs[job()].get("grip" if of == GRIP else "bath", "")
	if kept != "" or of == BATH:
		return kept if kept != "" else String(_baths()[0]["id"])
	var stats: Dictionary = GameState.hero.stats
	return ["strength", "intelligence", "dexterity", "defense", "endurance"].reduce(func(a: String, b: String) -> String: return a if int(stats.get(a, 0)) >= int(stats.get(b, 0)) else b)


func binding() -> Dictionary:
	return Trades.picks(recipe(), chosen(GRIP) if not choices(GRIP).is_empty() else "", chosen(BATH) if not choices(BATH).is_empty() else "")


func _choose(of: int, what: String) -> void:
	GameState.hero.jobs[job()]["grip" if of == GRIP else "bath"] = what
	GameState.mark_dirty()
	row = of
	Sound.play("ui_tick", true, 1.0, -10.0)
	_refresh()


# --- The hands ------------------------------------------------------------------------

func _reads_at_once() -> bool:
	return false


func _command(event: InputEvent) -> Callable:
	if field != null:
		# The keys write; what reaches here (a pad's E, Esc) keeps the name.
		return _named if event.is_action_pressed("interact") or _closes_on(event) else Callable()
	if row == HELD:
		if event.is_action_pressed("interact"):
			return _put_it_on if _wearable() else _put_down
		return _put_down if _closes_on(event) else Callable()
	if event.is_action_pressed("interact"):
		return _take_it
	if row != WALL and _closes_on(event):
		return _to_row.bind(WALL)
	if event.is_action_pressed("attack") and _again():
		return craft.bind(Afternoons.MISSED)
	var turned := Controls.paged(event)
	if turned != 0:
		return _turn.bind(turned)
	for way: Array in [["move_left", Vector2i.LEFT], ["move_right", Vector2i.RIGHT], ["move_up", Vector2i.UP], ["move_down", Vector2i.DOWN]]:
		if event.is_action_pressed(way[0], true):
			return _go.bind(way[1])
	return Callable()


func _go(way: Vector2i) -> void:
	if row == WALL:
		var next := BenchWall.beside(hooks, at, way)
		if next >= 0:
			take_down(next)
		return
	if way.y != 0:
		if row + way.y == WALL or not choices(row + way.y).is_empty():
			_to_row(row + way.y)
		return
	var all := choices(row)
	var now := all.find_custom(func(one: Dictionary) -> bool: return one["id"] == chosen(row))
	_choose(row, all[wrapi(now + way.x, 0, all.size())]["id"])


## E: off its hook, the hand on its grip; then to work.
func _take_it() -> void:
	if row == WALL and can() and not choices(GRIP).is_empty():
		_to_row(GRIP)
	else:
		work()


func _to_row(to: int) -> void:
	row = to
	Sound.play("ui_tick", true, 1.0, -10.0)
	_refresh()


func take_down(hook: int) -> void:
	at = hook
	row = WALL
	_left[trades[0]] = recipe()["id"]
	Sound.play("ui_tick", true, 1.0, -10.0)
	_look_along()
	_refresh()


func _page() -> int:
	return int(hooks[at]["bay"]) / BenchWall.SEEN


func pages() -> int:
	return int(hooks[-1]["bay"]) / BenchWall.SEEN + 1


## A whole stretch of the wall further, `by` of them.
func _turn(by: int) -> void:
	var to := clampi(_page() + by, 0, pages() - 1)
	if to != _page():
		take_down(hooks.find_custom(func(hook: Dictionary) -> bool: return int(hook["bay"]) == to * BenchWall.SEEN))


func _look_along() -> void:
	var to := _page() * BenchWall.SEEN * BenchWall.BAY
	if to == far or _slid != null and _slid.is_running() and _slid.get_meta(&"to") == to:
		return
	if _slid != null:
		_slid.kill()
	if still:
		_walk(to)
		return
	_slid = create_tween()
	_slid.set_meta(&"to", to)
	_slid.tween_method(_walk, far, to, 0.32).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _walk(to: float) -> void:
	far = roundf(to)
	lamp.position = hooks[at]["at"] + Vector2(14 - far, 14)
	stones.queue_redraw()
	picture.queue_redraw()


func _touched(where: Vector2) -> void:
	if row == HELD:
		if field == null:
			_put_down()
		return
	if where.y < HIGH:
		for i in hooks.size():
			if Rect2(hooks[i]["at"] - Vector2(far + 2, 2), Vector2(32, 32)).has_point(where):
				if clicked_again(hooks[i]["entry"]["id"]) and i == at:
					_take_it()
				else:
					take_down(i)
				return
		if pages() > 1 and (where.x < 16.0 or where.x > SIZE.x - 16.0):
			_turn(-1 if where.x < 16.0 else 1)
		return
	for of: int in [GRIP, BATH]:
		var all := choices(of)
		for i in all.size():
			if Rect2(spot(of, i) - Vector2(14, 14), Vector2(28, 28)).has_point(where):
				_choose(of, all[i]["id"])
				return
	if Rect2(LAID - Vector2(40, 36), Vector2(80, 72)).has_point(where):
		work()


## The middle of the `i`th grip, or bath.
static func spot(of: int, i: int) -> Vector2:
	return (GRIPS if of == GRIP else BATHS) + Vector2(i * STEP, 0)


# --- The work ---------------------------------------------------------------------------

## The gesture of the trade, "" for none here: one that needs its own place (`only_there`: the fire)
## is played there alone, and at home what was made well is made again.
func gesture() -> String:
	var of := Trades.by_id(job())
	return "" if not Trades.is_open(job()) or at_home and of.get("only_there", false) else String(of.get("gesture", ""))


## Whether it was ever made well, and so can be made again with no gesture.
func _made_well() -> bool:
	return Trades.is_open(job()) and Trades.best(job(), recipe()["id"], GameState.hero) >= Afternoons.GOOD


func _again() -> bool:
	return can() and gesture() != "" and _made_well()


func work() -> void:
	if not can():
		Sound.play("ui_deny", true, 1.0, -6.0)
		return
	if gesture() == "":
		craft(Afternoons.MISSED)
		return
	# What a delivery taken needs is asked about before the iron is hot, not after.
	var ask := GameState.questing.ask_before_dip("craft:" + String(recipe()["id"]), recipe()["needs"])
	if ask != "":
		_says(ask)
		return
	var screen: GestureScreen = load(gesture()).new()
	screen.entry = recipe()
	screen.picks = binding()
	screen.bot = bot
	screen.on_done = func(grade: int) -> void:
		if grade != Afternoons.MISSED:
			craft(grade)
	open_over(screen)


func craft(grade: int) -> void:
	if grade == Afternoons.MISSED:
		var ask := GameState.questing.ask_before_dip("craft:" + String(recipe()["id"]), recipe()["needs"])
		if ask != "":
			_says(ask)
			return
	# A lesson's piece is for somebody, and judged: one that came out badly never leaves the bench.
	if grade == Afternoons.POOR and recipe().has("lesson"):
		_says(Trades.by_id(job())["spoilt"])
		return
	var result := GameState.trade.craft(recipe()["id"], grade, binding())
	if not result["made"]:
		_says(_why_not())
		Sound.play("ui_deny", true, 1.0, -6.0)
		return
	made = {"entry": recipe(), "count": result["count"], "piece": GameState.pack.gear[-1] if item().has("slot") else {}, "says": result["level_line"]}
	row = HELD
	Sound.play("craft")
	held.texture = twice(ItemIcons.large(recipe()["itemId"]))
	held.position = HELD_AT
	if not still:
		held.position = LAID
		create_tween().tween_property(held, "position", HELD_AT, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_refresh()
	if made["piece"].get("made", {}).get("grade", Afternoons.MISSED) == Afternoons.SUPERB:
		_ask_name()


## A superb one may have a name, and is as good without.
func _ask_name() -> void:
	field = PetsScreen.name_field("", Rect2((PLATE - Vector2(65, 7)) * PX, Vector2(130, 14) * PX))
	field.placeholder_text = Text.t("Does it have a name?")
	field.add_theme_color_override("font_placeholder_color", Color(UiStyle.INK, 0.72))
	for color: String in ["font_color", "font_selected_color", "caret_color"]:
		field.add_theme_color_override(color, UiStyle.INK)
	field.text_submitted.connect(func(_text: String) -> void:
		# The field is gone before it can keep its Enter, which put the piece on unasked.
		get_viewport().set_input_as_handled()
		_named())
	words.add_child(field)
	field.grab_focus()
	picture.queue_redraw()


func _named() -> void:
	var said := Pets.name_of(field.text)
	field = null
	if said != "":
		made["piece"]["made"]["name"] = said
		GameState.mark_dirty()
	_refresh()


func _wearable() -> bool:
	return not made["piece"].is_empty() and not GameState.pack.is_equipped(made["piece"]["uid"])


func _put_it_on() -> void:
	GameState.upkeep.equip(made["piece"]["uid"])
	Sound.play("equip")
	_put_down()


## Back to the bench, as it was: the hand on what was just made, wherever a level gained hangs it now.
func _put_down() -> void:
	var id: String = recipe()["id"]
	row = WALL
	made = {}
	_hang()
	at = hooks.find_custom(func(hook: Dictionary) -> bool: return hook["entry"]["id"] == id)
	_refresh()


## Of the bench, for the report.
func told() -> String:
	if row == HELD:
		var piece: Dictionary = made["piece"]
		var asked := Quests.all().filter(func(quest: Dictionary) -> bool: return quest["objective"].get("itemId", "") == made["entry"]["itemId"] and GameState.progression.quests.has(quest["id"]) and not BenchWall.waits(quest, GameState.progression))
		return " ".join(["held", made["entry"]["itemId"], piece.get("rarity", "x%d" % made["count"])] + asked.map(func(quest: Dictionary) -> String: return "for " + quest["giver"]))
	var known := hooks.filter(func(hook: Dictionary) -> bool: return hook["known"]).size()
	return "%s %s %s %d+%d" % [recipe()["id"], "can" if can() else "can't", " ".join([GRIP, BATH].filter(func(of: int) -> bool: return not choices(of).is_empty()).map(chosen)), known, hooks.size() - known]


# --- What it says -------------------------------------------------------------------------

func _why_not() -> String:
	var of := recipe()
	if not hooks[at]["known"]:
		match BenchWall.step_of(of):
			Trades.APPRENTICE:
				return Text.t("%s shows it once the first seal is yours.") % _teacher()
			Trades.COMPANION:
				return Text.t("%s shows it once the second seal is yours.") % _teacher()
		return Text.t("%s shows it once the third seal is yours.") % _teacher()
	if of.has("lesson") and GameState.pack.items.has(of["itemId"]):
		return Text.t("It's made. It only wants showing now.")
	for need: String in lacks(of):
		var lead := Economy.where_to_find(need, GameState.town_tier(), GameState.trade.stock_stage())
		return (lead if lead != "" else Catalog.item_name(need)) + "."
	if Trades.is_open(job()) and gesture() == "" and not _made_well():
		return Text.t("Make it well once where %s works. After that it can be made here.") % _teacher()
	return ""


func _teacher() -> String:
	return Npcs.by_id(Trades.by_id(job())["teacher"], [])["name"]


## The one line under what it is: why it can't be made, who waits for it, or what it does.
func _line() -> String:
	var why := _why_not()
	if why != "":
		return why
	for quest: Dictionary in Quests.all():
		if BenchWall.waits(quest, GameState.progression) and quest["objective"]["itemId"] == recipe()["itemId"]:
			return Text.t("%s is waiting for it.") % Npcs.by_id(quest["giver"], [])["name"]
	var quirk := InventoryState.quirk_line(recipe()["itemId"])
	return quirk if quirk != "" else String(item().get("description", ""))


## What is chosen of the grips or the baths, and what it gives.
func _gives(of: int) -> String:
	var one := Catalog.one(choices(of), chosen(of))
	if of == BATH:
		return Text.t("%s: %s, if it's superb") % [one["name"], Economy.quirks()["all"][one["id"]]["line"]]
	var lends: Dictionary = Economy.affix_table()
	return Text.t("%s: +%d %s, +%d if it's superb") % [one["name"], int(lends["fine"][1]), Text.t(CreateScreen.STAT_NAMES[one["id"]]), int(lends["epic"][1])]


## Said on the slip till the hand moves.
func _says(text: String) -> void:
	_refresh(text)


func _refresh(said := "") -> void:
	Layout.clear(words)
	lamp.visible = row != HELD
	halo.visible = row == HELD
	held.visible = row == HELD
	lamp.position = hooks[at]["at"] + Vector2(14 - far, 14)
	picture.queue_redraw()
	_keys = ""
	if row == HELD:
		_card()
		return
	_word(Catalog.item_name(recipe()["itemId"]), SLIP + Vector2(7, 9), 176, [26, 24, 22, 20], UiStyle.INK, true)
	var stats := InventoryScreen.stat_line(item(), 0)
	if stats != "":
		_word(stats, SLIP + Vector2(7, 19), 176, [20, 18, 16], UiStyle.FADED)
	if recipe()["needs"].is_empty():
		_word(Text.t("On the house, this once."), SLATE + Vector2(92, 17), 168, [20, 18, 16], CHALK, false, "center")
	var line := said if said != "" else _line()
	_lines(line, Rect2(SLIP + Vector2(7, 24 if stats != "" else 15), Vector2(176, 21 if stats != "" else 30)), UiStyle.LAMP if said != "" or not can() else UiStyle.INK)
	for of: int in [GRIP, BATH]:
		if not choices(of).is_empty():
			var label := _lines(_gives(of), Rect2(spot(of, 0) + Vector2(-14, 10 if of == GRIP else 13), Vector2(140, 20)), UiStyle.CREAM)
			TitleScreen.written(label)


## One line, its left end or its middle at `where`, in the picture's pixels.
func _word(text: String, where: Vector2, room: float, sizes: Array, color: Color, bold := false, align := "left") -> void:
	words.add_child(Book.line(text, where, Book.fitting(text, room * PX, _larger(sizes), bold), color, bold, align))


## `sizes`, largest first, with two above them where large text is asked for.
func _larger(sizes: Array) -> Array:
	return [sizes[0] + 4, sizes[0] + 2] + sizes if GameState.settings.large_text else sizes


func _lines(text: String, box: Rect2, color: Color) -> Label:
	var label := Book.ink("", 20, color)
	label.position = box.position * PX
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size = box.size * PX
	label.add_theme_constant_override("line_spacing", -2)
	words.add_child(label)
	Book.fitted(label, text, box.size * PX, _larger([20, 18, 17, 16]))
	label.text = text
	label.size = box.size * PX
	return label


## The piece held up, its slip under it: what it is called, who made it, what it is worth.
func _card() -> void:
	var piece: Dictionary = made["piece"]
	var middle := func(text: String, y: float, sizes: Array, color: Color, bold := false) -> void:
		_word(text, Vector2(213, y), 176, sizes, color, bold, "center")
	var id: String = made["entry"]["itemId"]
	if piece.is_empty():
		middle.call(Text.count(int(made["count"]), Catalog.item_name(id)) if int(made["count"]) > 1 else Catalog.item_name(id), 131, [26, 24, 22, 20], UiStyle.INK, true)
		middle.call(InventoryScreen.stat_line(Catalog.item(id), 0), 144, [20, 18, 16], UiStyle.FADED)
		middle.call(made["says"] if made["says"] != "" else Text.t("Made by you"), 153, [20, 18, 16], UiStyle.FADED)
		return
	middle.call(GameState.pack.gear_name(piece), 131, [26, 24, 22, 20], {"fine": UiStyle.FINE, "epic": UiStyle.EPIC}.get(piece["rarity"], UiStyle.INK), true)
	middle.call(InventoryScreen.stat_line(Catalog.item(id), int(piece["bonus"]), piece.get("affixes", {})), 143, [20, 18, 16], UiStyle.INK)
	var quirk := InventoryState.quirk_line(id, piece)
	if quirk != "":
		middle.call(quirk, 152, [20, 18, 16], UiStyle.EPIC)
	middle.call(Text.t("Forged by you") if job() == "smithing" else Text.t("Made by you"), 160 if quirk != "" else 154, [20, 18, 16], UiStyle.FADED)


func _keys_now() -> String:
	if field != null:
		return "Enter  go on"
	if row == HELD:
		return "{key:interact}  put it on      Esc  put it down" if _wearable() else "{key:interact}  go on"
	var pairs := ["{key:move_up}/{key:move_left}/{key:move_down}/{key:move_right}  choose"]
	if can():
		pairs.append("{key:interact}  make it" if row != WALL or choices(GRIP).is_empty() else "{key:interact}  take it down")
	if _again():
		pairs.append("{key:attack}  as last time")
	pairs.append("Esc  leave" if row == WALL else "Esc  hang it back")
	return "      ".join(pairs)


# --- Its pictures ---------------------------------------------------------------------------

## A piece one can't make yet: its outline alone, in chalk, `thin` where the chalk ran thin.
static func chalked(icon: Texture2D, chalk := CHALK, thin := CHALKED) -> Texture2D:
	var key := [icon, chalk]
	if not _chalked.has(key):
		var from := Ink.pixels(icon)
		var art := Image.create(from.get_width(), from.get_height(), false, Image.FORMAT_RGBA8)
		var whole := Rect2i(Vector2i.ZERO, from.get_size())
		for y in from.get_height():
			for x in from.get_width():
				if from.get_pixel(x, y).a >= 0.5 and [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].any(func(side: Vector2i) -> bool:
					return not whole.has_point(Vector2i(x, y) + side) or from.get_pixelv(Vector2i(x, y) + side).a < 0.5):
					art.set_pixel(x, y, thin if (x / 5 * 7 + y / 5 * 3) % 4 == 0 else chalk)
		_chalked[key] = ImageTexture.create_from_image(art)
	return _chalked[key]


## An icon twice as large, its slants kept: each pixel four, a corner taken by the two neighbours that agree.
static func twice(icon: Texture2D) -> Texture2D:
	if not _twice.has(icon):
		var from := Ink.pixels(icon)
		var size := from.get_size()
		var art := Image.create(size.x * 2, size.y * 2, false, Image.FORMAT_RGBA8)
		var of := func(x: int, y: int) -> Color:
			return from.get_pixel(x, y) if x >= 0 and y >= 0 and x < size.x and y < size.y else Color.TRANSPARENT
		for y in size.y:
			for x in size.x:
				var p: Color = of.call(x, y)
				var a: Color = of.call(x, y - 1)
				var b: Color = of.call(x + 1, y)
				var c: Color = of.call(x - 1, y)
				var d: Color = of.call(x, y + 1)
				art.set_pixel(x * 2, y * 2, a if c == a and c != d and a != b else p)
				art.set_pixel(x * 2 + 1, y * 2, b if a == b and a != c and b != d else p)
				art.set_pixel(x * 2, y * 2 + 1, c if d == c and d != b and c != a else p)
				art.set_pixel(x * 2 + 1, y * 2 + 1, d if b == d and b != a and d != c else p)
		_twice[icon] = ImageTexture.create_from_image(art)
	return _twice[icon]


## The wall itself: the forge's stones, or boards at home, at Gudrun's and at Hilda's stall.
class Stones:
	extends Control

	var of: BenchScreen


	func _draw() -> void:
		var wall: Texture2D = STONE if of.trades[0] == "smithing" and not of.at_home and ForgeScreen.stands() else PLANKS
		for x in range(int(-of.far) % wall.get_width(), int(SIZE.x), wall.get_width()):
			draw_texture(wall, Vector2(x, 0))


## All that is before it but the words.
class Picture:
	extends Control

	var of: BenchScreen


	func _put(what: String, foot: Vector2, tint := Color.WHITE) -> void:
		GestureScreen.piece_on(self, ART, what, 0, foot, tint)


	func _draw() -> void:
		_wall()
		draw_texture(TOP, Vector2(0, HIGH))
		_bench()


	func _wall() -> void:
		var bays := int(of.hooks[-1]["bay"]) + 1
		for bay in range(1, bays):
			_put("post", Vector2(bay * BenchWall.BAY - of.far, HIGH - 1))
		if bays % BenchWall.SEEN != 0:
			_put("post", Vector2(bays * BenchWall.BAY - of.far, HIGH - 1))
			if not of.at_home:
				_put("hers" if of.trades[0] == "smithing" else "hers_" + of.trades[0], Vector2((bays + 0.5) * BenchWall.BAY - of.far, 12))
		for i in of.hooks.size():
			var hook := of.hooks[i]
			var corner: Vector2 = hook["at"] - Vector2(of.far, 0)
			if corner.x < -32.0 or corner.x > SIZE.x:
				continue
			if not hook["stands"]:
				_put("nail", corner + Vector2(13, 0))
			elif i == 0 or of.hooks[i - 1]["at"].y != hook["at"].y:
				_put("shelf", Vector2(hook["bay"] * BenchWall.BAY + 53 - of.far, corner.y + 28))
			if i == of.at and of.row == WALL:
				_put("ring", corner + Vector2(14, 15))
			var icon := ItemIcons.large(hook["entry"]["itemId"])
			draw_texture(icon if hook["known"] else BenchScreen.chalked(icon), corner)
			if Trades.best(hook["entry"]["job"]["id"], hook["entry"]["id"], GameState.hero) == Afternoons.SUPERB:
				_put("mark", corner + Vector2(25, 25))
		if of.far > 0.0:
			_put("further_left", Vector2(7, 60))
		if of._page() < of.pages() - 1:
			_put("further_right", Vector2(SIZE.x - 7, 60))
		if of.row in [GRIP, BATH]:
			draw_rect(Rect2(0, 0, SIZE.x, HIGH), Color(UiStyle.NIGHT, 0.45))


	func _bench() -> void:
		if of.row == HELD:
			draw_rect(Rect2(Vector2.ZERO, SIZE), Color(UiStyle.NIGHT, 0.8))
			_put("slip", Vector2(119, 122))
			if of.field != null:
				_put("plate", PLATE)
			return
		_put("hide", LAID)
		_put("slip", SLIP)
		var icon := ItemIcons.large(of.recipe()["itemId"])
		var big := BenchScreen.twice(icon if of.hooks[of.at]["known"] else BenchScreen.chalked(icon))
		draw_texture(big, LAID - big.get_size() / 2.0)
		_stuff()
		for row: int in [GRIP, BATH]:
			var all := of.choices(row)
			for i in all.size():
				var on: bool = all[i]["id"] == of.chosen(row)
				if on and of.row == row:
					_put("ring_low", BenchScreen.spot(row, i) - Vector2(0, 1))
				_put(("grip_" if row == GRIP else "rub_" if Trades.by_id(of.job()).has("baths") else "bath_") + String(all[i]["id"]), BenchScreen.spot(row, i) - Vector2(0, 2 if on else 0), Color.WHITE if on else Color(0.72, 0.68, 0.74))


	## What it takes, each thing as many times as it takes it; what the pack lacks, in chalk.
	func _stuff() -> void:
		_put("slate", SLATE)
		var needs: Dictionary = of.recipe()["needs"]
		var many: int = needs.values().reduce(func(a: int, b: int) -> int: return a + b, 0)
		var step := minf(13.0, (168.0 - needs.size() * 8.0) / many)
		var x := STUFF.x
		for need: String in needs:
			var icon := ItemIcons.texture(need)
			var held := Catalog.held(GameState.pack.items, need)
			for i in int(needs[need]):
				draw_texture(icon if i < held else BenchScreen.chalked(icon), Vector2(x, STUFF.y + i % 2 * 5).round())
				x += step
			x += 8.0
