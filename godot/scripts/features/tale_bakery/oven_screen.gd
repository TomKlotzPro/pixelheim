class_name OvenScreen
extends Screen
## areas: screen story town
## A night at the bakery's ovens (One Night Off), seen as whoever runs them: three
## batches off the board. The dough breathes, and is pushed when it is full; a
## shape is chosen and goes into the first oven free; each fire bakes at its own
## pace, and a loaf is out when E says so, whatever it has become. Nothing fails:
## the village eats it. The rules are BakeryNight's, the picture
## tools/hand/tale_bakery.py's, drawn here piece by piece on its own pixels
## (Picture). Left with Esc, nothing of the night is kept. A morning's second bake
## (`by_day`, a hand lent: features/hands/jobs/ovens.gd) is the same with fewer
## `batches`, the sun in the window.

const NIGHT := preload("res://assets/world/bakery_night.png")
const ART := "bakery_bread"
const PX := Book.PX
## The mouths' middles and their floor, the table's middle, the shelves' first
## place and the way to the next, where the shapes lie: in the picture's pixels.
const MOUTHS := [162, 234, 306]
const FLOOR := 124
const DOUGH_AT := Vector2(234, 214)
## Where each push sets its ball down, one beside the other.
const BALLS := Vector2(112, 209)
const SHELF := Vector2(369, 122)
const SHELF_STEP := Vector2(18, 17)
const SHAPES_AT := Vector2(112, 212)
const SHAPE_STEP := 53.0
const BOARD := Rect2(15, 18, 92, 124)
const GLASS := Rect2(363, 17, 51, 41)
const CLOCK := Vector2(387, 84)
## What is done now: pushing the dough, or shaping it and minding the ovens.
enum { KNEAD, TEND, DONE }
## Where the hand is when it is at no oven.
const TABLE := -1
const ORDER_OF_OVENS := [0, 2, 1]
const SLIDE_S := 0.3
## After the last push the dough is cut: one push too many, in the swing of it, put
## the first loaf in the oven by itself.
const CUTS_S := 0.6
const SAID_S := 2.2
## The sky in the window from two o'clock to five: its top, and over the roofs. Then a
## morning's, and what its clock says from beginning to end.
const SKY := [[Color("0f1330"), Color("161c44")], [Color("131a42"), Color("22306a")], [Color("23407a"), Color("5b78ac")], [Color("5b86b8"), Color("f0b98c")]]
const DAY_SKY := [Color("5d9fd0"), Color("b5dbe6")]
const NIGHT_HOURS := Vector2(2, 5)
const DAY_HOURS := Vector2(9, 10.5)
const CHALK := Color("e6ded0")

## Told what was baked: the loaves, and which batches were light.
var on_done: Callable
var night := 0
var batches := BakeryNight.BATCHES
var by_day := false
## The harness plays it.
var bot := false
var orders: Array = []
var batch := 0
var phase := KNEAD
var pushes := 0
var good := 0
## How each push of this batch went (Picture._ball).
var deep: Array[bool] = []
var since_push := 0.0
var shape := 0
var hand := TABLE
## The loaves of this batch: {order, shape, oven, far, out}, in the board's order.
var trays: Array[Dictionary] = []
var loaves: Array = []
var light: Array = []
var picture: Picture
var still := false
var lines: Array[Label] = []
var heading: Label
var word: Label
var footer: Control
var _word_left := 0.0
var _keys := ""
var _steps := 0.0


func _is_scene() -> bool:
	return false


func _open() -> void:
	layer = 6
	still = GameState.settings.reduce_motion
	_put_hud_aside()
	_show_floats(false)
	orders = BakeryNight.orders(night, batches)
	var behind := ColorRect.new()
	behind.color = UiStyle.NIGHT
	behind.position = -offset
	behind.size = Touch.view_size(self)
	add_child(behind)
	picture = Picture.new()
	picture.of = self
	picture.scale = Vector2.ONE * PX
	picture.size = NIGHT.get_size()
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	picture.gui_input.connect(_clicked_on)
	add_child(picture)
	heading = _chalk(20)
	for i in BakeryNight.TRAYS:
		lines.append(_chalk(20))
	word = TitleScreen.written(UiStyle.label("", UiStyle.reading(24), UiStyle.CREAM))
	word.position = Vector2(118, 140) * PX
	word.size = Vector2(232, 24) * PX
	word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	word.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	word.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	word.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(word)
	_new_batch()


func _chalk(size: int) -> Label:
	var out := UiStyle.label("", size, CHALK)
	out.add_theme_font_override("font", Book.hand())
	out.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(out)
	return out


func _new_batch() -> void:
	phase = KNEAD
	hand = TABLE
	pushes = 0
	good = 0
	deep.clear()
	shape = 0
	since_push = 0.0
	trays.clear()
	_write_board()
	if batch == 0:
		say(_told("hints", 0), 6.0)


static func _told(list: String, at: int) -> String:
	return Tales.by_id(BakeryNight.TALE)[list][at]


## A word over the bricks under the ovens.
func say(text: String, seconds := SAID_S) -> void:
	word.text = text
	_word_left = maxf(seconds, UiStyle.reading_seconds(text))


## The orders of this batch in chalk: the one at hand bright, those done dim.
func _write_board() -> void:
	var at := BOARD.position * PX
	var wide := BOARD.size.x * PX
	heading.text = Text.t("Batch %d of %d") % [batch + 1, batches]
	heading.position = at
	heading.size = Vector2(wide, 0)
	heading.modulate.a = 0.6
	var top := 34.0
	var room := (BOARD.size.y * PX - top) / lines.size()
	var place := Vector2(wide, room - 8)
	for i in lines.size():
		var order: Dictionary = orders[batch * BakeryNight.TRAYS + i]
		lines[i].text = Text.t("%s: %s") % [order["by"], order["line"]]
	# One chalk for the three: the largest they all fit in.
	for px: int in [UiStyle.reading(22), 22, 20, 18, 16]:
		if lines.all(func(line: Label) -> bool: return Book.fitted(line, line.text, place, [px])):
			break
	for i in lines.size():
		lines[i].size = place
		lines[i].position = at + Vector2(0, top + room * i)
		lines[i].modulate.a = 1.0 if i == trays.size() and phase == TEND else 0.8 if phase == KNEAD else 0.55


# --- The hands ------------------------------------------------------------------

func _command(event: InputEvent) -> Callable:
	# Five o'clock has struck: no key loses the night any more, each goes on.
	if baked():
		return _finish if event.is_action_pressed("interact") or _closes_on(event) else Callable()
	if event.is_action_pressed("interact") or event.is_action_pressed("attack"):
		return _act
	for way: String in ["move_left", "move_right", "move_up", "move_down"]:
		if event.is_action_pressed(way):
			return _reach.bind(way)
	return Callable()


## A push is as fast as it is pressed.
func _reads_at_once() -> bool:
	return true


func _act() -> void:
	match phase:
		KNEAD:
			_push()
		TEND:
			if hand == TABLE and since_push > CUTS_S:
				_slide_in()
			elif hand == TABLE:
				return
			else:
				_pull(hand)


func _reach(way: String) -> void:
	if phase != TEND:
		return
	var by := -1 if way == "move_left" else 1
	if way == "move_up":
		hand = _ripest() if hand == TABLE else hand
	elif way == "move_down":
		hand = TABLE if trays.size() < BakeryNight.TRAYS else hand
	elif hand == TABLE:
		shape = posmod(shape + by, BakeryNight.SHAPES.size())
	else:
		hand = posmod(hand + by, MOUTHS.size())
	Sound.play("ui_tick")


## A push: a good one goes deep, one too soon only slaps.
func _push() -> void:
	var full := BakeryNight.breath(since_push) >= BakeryNight.FULL
	good += int(full)
	deep.append(full)
	pushes += 1
	since_push = 0.0
	picture.pushed(full)
	Sound.play("cheese_thud" if full else "whiff", true, 1.0, -8.0)
	if pushes < BakeryNight.PUSHES:
		return
	light.append(good * 2 > BakeryNight.PUSHES)
	phase = TEND
	_write_board()
	say(_told("hints", 1) if batch == 0 else "")


func _slide_in() -> void:
	var order: Dictionary = orders[batch * BakeryNight.TRAYS + trays.size()]
	var oven: int = ORDER_OF_OVENS[trays.size()]
	trays.append({"order": order["id"], "shape": BakeryNight.SHAPES[shape], "oven": oven, "far": 0.0, "out": false, "moved": 0.0})
	Sound.play("shutter", true, 1.0, -6.0)
	shape = 0
	_write_board()
	if trays.size() == BakeryNight.TRAYS:
		hand = _ripest()
		if batch == 0:
			say(_told("hints", 2), 4.0)


func _in_oven(oven: int) -> Dictionary:
	for tray in trays:
		if tray["oven"] == oven and not tray["out"]:
			return tray
	return {}


## The oven whose loaf is the furthest on, the first when none has one.
func _ripest() -> int:
	var out := 0
	var far := -1.0
	for tray in trays:
		if not tray["out"] and float(tray["far"]) > far:
			far = tray["far"]
			out = tray["oven"]
	return out


func _pull(oven: int) -> void:
	var tray := _in_oven(oven)
	if tray.is_empty():
		Sound.play("ui_deny")
		return
	tray["out"] = true
	tray["moved"] = 0.0
	var crust := BakeryNight.crust(tray["far"])
	tray["crust"] = crust
	say(_told("crusts", crust))
	Sound.play("crystal" if crust == BakeryNight.GOLD else "pickup", true, 1.0, -6.0)
	if trays.size() < BakeryNight.TRAYS:
		hand = TABLE
	elif trays.all(func(other: Dictionary) -> bool: return other["out"]):
		_batch_done()
	else:
		hand = _ripest()


func _batch_done() -> void:
	for tray in trays:
		loaves.append({"order": tray["order"], "shape": tray["shape"], "crust": tray["crust"]})
	phase = DONE
	hand = TABLE
	var wait := create_tween()
	wait.tween_interval(1.2)
	if batch + 1 < batches:
		wait.tween_callback(func() -> void:
			batch += 1
			_new_batch())
		return
	if by_day:
		# It is theirs to say how it went.
		wait.tween_callback(_finish)
		return
	wait.tween_callback(func() -> void:
		var won := BakeryNight.score(loaves, light)
		Sound.play("bell_ring", true, 1.0, -6.0)
		say(Text.t("Five o'clock, nine orders, %d out of %d.") % [won, BakeryNight.best()], 3.0))
	wait.tween_interval(3.2)
	wait.tween_callback(_finish)


## The nine are out of the ovens.
func baked() -> bool:
	return loaves.size() == orders.size()


func _finish() -> void:
	if is_queued_for_deletion():
		return
	close()
	on_done.call(loaves, light)


func _clicked_on(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT:
		return
	picture.accept_event()
	var at := click.position
	if phase == KNEAD:
		_push()
	elif phase == TEND:
		for i in MOUTHS.size():
			if Rect2(MOUTHS[i] - 33, 60, 66, 78).has_point(at):
				_pull(i)
				return
		if trays.size() < BakeryNight.TRAYS and at.y > 172:
			var chosen := int(floorf((at.x - SHAPES_AT.x) / SHAPE_STEP + 0.5))
			if chosen >= 0 and chosen < BakeryNight.SHAPES.size():
				hand = TABLE
				shape = chosen
				_slide_in()


# --- The night goes by ------------------------------------------------------------

func _process(delta: float) -> void:
	since_push += delta
	_steps += delta
	if _word_left > 0.0:
		_word_left -= delta
		if _word_left <= 0.0:
			word.text = ""
	for tray in trays:
		tray["moved"] = float(tray["moved"]) + delta
		if tray["out"]:
			continue
		var was := BakeryNight.crust(tray["far"])
		tray["far"] = float(tray["far"]) + delta * BakeryNight.heat(tray["oven"], batch)
		var now := BakeryNight.crust(tray["far"])
		if now != was and now in [BakeryNight.GOLD, BakeryNight.DARK]:
			Sound.play("ui_tick" if now == BakeryNight.GOLD else "douse", true, 1.0, -8.0)
	if bot:
		_plays_itself()
	_say_keys()
	picture.queue_redraw()


## How far the night has gone, two o'clock to five, 0 to 1.
func hour() -> float:
	var done := loaves.size() if phase == DONE else loaves.size() + trays.filter(func(tray: Dictionary) -> bool: return tray["out"]).size()
	return float(done) / orders.size()


## The harness's hands: a push as the dough is full, each shape as it was asked for, and out as
## it turns gold.
func _plays_itself() -> void:
	if phase == KNEAD and since_push >= BakeryNight.BREATH / 2.0:
		_push()
	elif phase == TEND and trays.size() < BakeryNight.TRAYS:
		if since_push > CUTS_S and (trays.is_empty() or float(trays[-1]["moved"]) > CUTS_S):
			shape = BakeryNight.SHAPES.find(orders[batch * BakeryNight.TRAYS + trays.size()]["wants"])
			_slide_in()
	elif phase == TEND:
		for tray in trays:
			if not tray["out"] and BakeryNight.crust(tray["far"]) == BakeryNight.GOLD:
				_pull(tray["oven"])
				return


func _say_keys() -> void:
	var says := "{key:interact}  go on" if baked() else "Esc  leave"
	if phase == KNEAD:
		says = "{key:interact}  push      Esc  leave"
	elif phase == TEND and hand == TABLE:
		says = "{key:move_left}/{key:move_right}  shape      {key:interact}  into the oven      {key:move_up}  the ovens"
	elif phase == TEND and trays.size() < BakeryNight.TRAYS:
		says = "{key:move_left}/{key:move_right}  oven      {key:interact}  out with it      {key:move_down}  the table"
	elif phase == TEND:
		says = "{key:move_left}/{key:move_right}  oven      {key:interact}  out with it"
	if says == _keys:
		return
	_keys = says
	if footer != null:
		footer.queue_free()
	footer = UiStyle.plated_footer(says, Vector2(1264, 660))
	add_child(footer)


func _hands_changed() -> void:
	_keys = ""


## The room as it is now, drawn whole at each frame on the picture's own pixels.
class Picture:
	extends Control

	var of: OvenScreen
	var _puffs: Array[Dictionary] = []
	var _pressed := 0.0
	var _deep := false
	var _hour := 0.0


	## The dough was pushed: it shows, and a good push lifts the flour.
	func pushed(deep: bool) -> void:
		_pressed = 0.24
		_deep = deep
		if of.still:
			return
		for i in 14 if deep else 4:
			_puffs.append({"at": OvenScreen.DOUGH_AT + Vector2(randf_range(-46, 46), -4), "by": Vector2(randf_range(-26, 26), randf_range(-34, -8)), "left": randf_range(0.5, 1.1)})


	func _process(delta: float) -> void:
		_pressed -= delta
		_hour = move_toward(_hour, of.hour(), delta * (10.0 if of.still else 0.08))
		if not of.still and randf() < delta * 3.0:
			_puffs.append({"at": Vector2(randf_range(120, 350), 236), "by": Vector2(randf_range(-4, 4), randf_range(-12, -6)), "left": randf_range(4.0, 8.0)})
		for puff in _puffs.duplicate():
			puff["at"] += puff["by"] * delta
			puff["by"] *= 1.0 - delta * (1.6 if puff["left"] < 1.2 else 0.1)
			puff["left"] -= delta
			if puff["left"] <= 0.0:
				_puffs.erase(puff)


	## `piece`'s frame with its foot on `foot`.
	func _put(piece: String, frame: int, foot: Vector2, tint := Color.WHITE) -> void:
		draw_texture(WorldArt.texture(OvenScreen.ART, piece, frame), (foot - WorldArt.foot(OvenScreen.ART, piece)).round(), tint)


	func _draw() -> void:
		var t := of._steps
		_sky()
		# Before dawn only the fires light the room; by five the window does too.
		var room := Color(0.90, 0.82, 0.84).lerp(Color.WHITE, 1.0 if of.by_day else _hour)
		draw_texture(OvenScreen.NIGHT, Vector2.ZERO, room)
		_clock()
		for oven in OvenScreen.MOUTHS.size():
			_oven(oven, t)
		for i in of.loaves.size() if of.phase != OvenScreen.DONE else of.loaves.size() - BakeryNight.TRAYS:
			_shelve(i, of.loaves[i])
		_table(t)
		# Beside each order, what it got.
		for i in of.trays.size():
			_put("tiny_" + of.trays[i]["shape"], of.trays[i].get("crust", BakeryNight.DOUGH), OvenScreen.BOARD.position + Vector2(82, 44 + i * 37.5))
		for tray in of.trays:
			if tray["out"]:
				_carry(tray)
		for puff in _puffs:
			draw_rect(Rect2((puff["at"] as Vector2).round(), Vector2.ONE), Color(OvenScreen.CHALK, clampf(puff["left"], 0.0, 0.7)))


	func _sky() -> void:
		var along := _hour * (OvenScreen.SKY.size() - 1)
		var from: Array = OvenScreen.SKY[int(along)]
		var to: Array = OvenScreen.SKY[mini(int(along) + 1, OvenScreen.SKY.size() - 1)]
		var high: Color = (from[0] as Color).lerp(to[0], fposmod(along, 1.0)) if not of.by_day else OvenScreen.DAY_SKY[0]
		var low: Color = (from[1] as Color).lerp(to[1], fposmod(along, 1.0)) if not of.by_day else OvenScreen.DAY_SKY[1]
		for band in 4:
			draw_rect(Rect2(OvenScreen.GLASS.position + Vector2(0, band * 10), Vector2(OvenScreen.GLASS.size.x, 11)), high.lerp(low, band / 3.0))
		for star: Vector2 in [Vector2(6, 5), Vector2(19, 12), Vector2(33, 4), Vector2(44, 9), Vector2(12, 17)] if not of.by_day else []:
			draw_rect(Rect2(OvenScreen.GLASS.position + star, Vector2.ONE), Color(OvenScreen.CHALK, clampf(1.0 - _hour * 1.6, 0.0, 1.0)))
		_put("roofs", 0, OvenScreen.GLASS.position + Vector2(25, 40), Color(3.0, 2.8, 1.5) if of.by_day else Color.WHITE.lerp(Color(1.5, 1.4, 1.5), _hour))


	func _clock() -> void:
		var between := OvenScreen.DAY_HOURS if of.by_day else OvenScreen.NIGHT_HOURS
		var hours := lerpf(between.x, between.y, _hour)
		for needle: Array in [[hours / 12.0, 6.0], [fposmod(hours, 1.0), 9.0]]:
			var way := Vector2.UP.rotated(float(needle[0]) * TAU)
			for i in int(needle[1]) + 1:
				draw_rect(Rect2((OvenScreen.CLOCK + way * i).round(), Vector2.ONE), Color("431a3a"))


	## An oven: its fire, and before it what it has been given, going from one crust
	## to the next.
	func _oven(oven: int, t: float) -> void:
		var foot := Vector2(OvenScreen.MOUTHS[oven], OvenScreen.FLOOR)
		var kind := BakeryNight.fire(oven, of.batch)
		_put("fire_%d" % kind, 0 if of.still else int(t * 9.0 + oven * 2) % 6, foot + Vector2(0, -5))
		if of.phase == OvenScreen.TEND and of.hand == oven:
			_put("peel", 0, foot + Vector2(0, 74))
		var tray := of._in_oven(oven)
		if tray.is_empty():
			return
		var slid := clampf(float(tray["moved"]) / OvenScreen.SLIDE_S, 0.0, 1.0)
		var at := foot + Vector2(0, (1.0 - slid) * 40.0 * (0.0 if of.still else 1.0))
		var crust := BakeryNight.crust(tray["far"])
		_put(tray["shape"], crust, at)
		if crust < BakeryNight.COAL:
			var from: float = BakeryNight.CRUSTS[crust]
			var share := (float(tray["far"]) - from) / (float(BakeryNight.CRUSTS[crust + 1]) - from)
			# In steps, as all its light is.
			var next := floorf(clampf((share - 0.55) / 0.45, 0.0, 1.0) * 4.0) / 4.0
			if next > 0.0:
				_put(tray["shape"], crust + 1, at, Color(1, 1, 1, next * 0.8))
		if crust >= BakeryNight.BROWN:
			_put("smoke", 0 if of.still else int(t * 7.0 + oven * 4) % 11, at + Vector2(0, -20), Color(1, 1, 1, 0.9) if crust < BakeryNight.DARK else Color(0.55, 0.5, 0.6))


	## The table: the dough, then the shapes it may take.
	func _table(t: float) -> void:
		if of.phase == OvenScreen.KNEAD:
			var frame := int(roundf(BakeryNight.breath(of.since_push) * 4.0))
			if _pressed > 0.0:
				frame = (5 if _deep else 6) if _pressed > 0.1 else 6
			_put("dough", frame, OvenScreen.DOUGH_AT + Vector2(0, 8))
			for i in BakeryNight.PUSHES:
				_ball(OvenScreen.BALLS + Vector2(i * 14, i % 2 * 2), i)
		elif of.phase == OvenScreen.TEND and of.trays.size() < BakeryNight.TRAYS:
			for i in BakeryNight.SHAPES.size():
				var foot := OvenScreen.SHAPES_AT + Vector2(i * OvenScreen.SHAPE_STEP, 0)
				var chosen := of.hand == OvenScreen.TABLE and i == of.shape
				if chosen:
					_put("ring", 0, foot + Vector2(0, 5))
				var up := 0.0 if not chosen else 4.0 if of.still else 4.0 + roundf(sin(t * 5.0))
				_put(BakeryNight.SHAPES[i], BakeryNight.DOUGH, foot - Vector2(0, up), Color.WHITE if chosen else Color(0.86, 0.82, 0.84))


	## What a push is worth, set beside the dough: a ball if it went deep, flat if it
	## only slapped; a ring of flour for each still to come.
	func _ball(at: Vector2, i: int) -> void:
		const INK := Color("2e2036")
		var rows: Array = []
		if i >= of.deep.size():
			for dot: Vector2 in [Vector2(4, 0), Vector2(1, 1), Vector2(7, 1), Vector2(0, 3), Vector2(8, 3), Vector2(1, 5), Vector2(7, 5), Vector2(4, 6)]:
				draw_rect(Rect2(at + dot, Vector2.ONE), Color("fff6e4"))
		elif of.deep[i]:
			rows = [[2, 0, 5, INK], [1, 1, 7, INK], [0, 2, 9, INK], [0, 3, 9, INK], [0, 4, 9, INK], [1, 5, 7, INK], [2, 6, 5, INK], [2, 1, 5, "fff6e4"], [1, 2, 7, "fff6e4"], [1, 3, 6, "fff6e4"], [1, 4, 5, "fff6e4"], [7, 3, 1, "d9c8bf"], [6, 4, 2, "d9c8bf"], [2, 5, 5, "b9a8b0"]]
		else:
			rows = [[0, 3, 9, INK], [-1, 4, 11, INK], [-1, 5, 11, INK], [0, 6, 9, INK], [0, 4, 7, "fff6e4"], [7, 4, 2, "d9c8bf"], [0, 5, 9, "b9a8b0"]]
		for row: Array in rows:
			draw_rect(Rect2(at + Vector2(row[0], row[1]), Vector2(row[2], 1)), Color(row[3]))


	func _place_of(i: int) -> Vector2:
		return OvenScreen.SHELF + Vector2(i % 3, i / 3) * OvenScreen.SHELF_STEP


	func _shelve(i: int, loaf: Dictionary) -> void:
		_put("tiny_" + loaf["shape"], loaf["crust"], _place_of(i))


	## A loaf on its way from the oven to its place on the shelves.
	func _carry(tray: Dictionary) -> void:
		var i := (of.batch * BakeryNight.TRAYS) + of.trays.find(tray)
		var share := clampf((float(tray["moved"]) - 0.35) / 0.45, 0.0, 1.0)
		if share >= 1.0 or of.still:
			_shelve(i, tray)
			return
		var from := Vector2(OvenScreen.MOUTHS[tray["oven"]], OvenScreen.FLOOR + 14)
		_put(tray["shape"], tray["crust"], from.lerp(_place_of(i), share * share) - Vector2(0, sin(share * PI) * 20.0))
