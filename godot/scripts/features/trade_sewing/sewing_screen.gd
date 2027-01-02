class_name SewingScreen
extends GestureScreen
## areas: trade screen
## Sewing at Mira's table (Trades), the table seen from above: the scissors led along the chalk in one go,
## then the needle, in and out, as fast as one likes and always as fast. One's own cloak is tried on after
## that: a cloth, another for its lining, an emblem, and it is on one's back at once. The rules are
## Tailoring's, her words tailoring.json's. Drawn by tools/hand/sewing.py.

const ART := "sewing"
const WALL := preload("res://assets/world/sewing_wall.png")
const TABLE := preload("res://assets/world/sewing_table.png")
const ROOM := preload("res://assets/world/sewing_room.png")
const SIZE := Vector2(427, 240)
const BACK := 84.0
const LAID := Vector2(92, 105)
const HER := Vector2(4, 20)
## The scissors' rings, and the needle's eye, from their foot.
const RINGS := 22.0
const EYE := Vector2(-16, -12)
const LINE := Color("1c1228")
const THROUGH := Color("4a3038")
const THREAD := [Color("fdf0ca"), Color("c35357")]
## The chalk is blue on a pale cloth and white on any other.
const CHALKS := {"wool": Color("3f66a0"), "fur": Color("3f66a0"), "quilt": Color("1c1228")}
const WHITE := Color("fffaf0")
const TICK := 1.0 / 60.0
const SNIP_S := 0.14
const FALLS_S := 1.1
const FOUND_S := 4.0
## Where one stands to be looked at, and her cupboard: a row's first thing, and how far apart they are.
const STOOL := Vector2(168, 214)
const SHELVES: Array[float] = [92.0, 134.0, 175.0]
const FIRST := 291.0
const WIDE := 99.0
const MODEL := Vector2(342, 57)
enum { CUTTING, FALLS, SEWING, SHOWN, FITTING, WORN }
## Mira: at the cloth, at you, listening, a wince, pleased.
enum { LOW, YOU, LISTENS, WINCE, PLEASED }

var work: Tailoring
var words: Dictionary
var doing := CUTTING
## Only another colour for the cloak there is (the stand): neither scissors nor needle.
var only_fitted := false
var pointed := false
var pointer := Vector2.ZERO
var since := 0.0
var winced := 9.0
## Seconds since the needle went through, and since the blades last met.
var pricked := 9.0
var chosen := {}
var was := {}
var row := 0
var picture: Picture
var doll: HeroDoll
var model: AnimatedSprite2D
## The cloth as it lies, chalked; once cut, what is kept and what isn't.
var whole: Texture2D
var keeps: Texture2D
var leaves: Texture2D
## What there is in it, {} for nothing: {id, says}.
var found := {}
var _snipped := 0.0
var _bot_waits := 0.6
var _heard_even := false


func _open() -> void:
	_lay(SIZE, Rect2(70, 12, 174, 64))
	words = Text.doc("tailoring")["says"]
	work = Tailoring.new(entry["itemId"])
	picture = Picture.new()
	picture.of = self
	picture.material = arms()
	_put_on(picture)
	if only_fitted:
		_fits()
		return
	whole = ImageTexture.create_from_image(_chalked())
	found = Text.doc("tailoring")["finds"].get(entry["itemId"], {})
	if Trades.finds("sewing", GameState.hero).has(found.get("id", "")):
		found = {}
	says("cut", 3.5)


func says(what: String, seconds := SAID_S) -> void:
	say(words[what], seconds)


func _becomes(what: int) -> void:
	doing = what
	since = 0.0


func _own() -> bool:
	return entry["itemId"] == Tailoring.OWN


## A cloak of one's own can't be spoilt: she mends what one did to it.
func _grade() -> int:
	return Afternoons.MISSED if doing < SHOWN else maxi(work.grade(), Afternoons.GOOD) if _own() else work.grade()


# --- The cloth ------------------------------------------------------------------

## The cloth with the chalk on it: two pixels thick, a gap now and then, as chalk goes.
func _chalked() -> Image:
	var art := Ink.pixels(WorldArt.texture(ART, "cloth_" + work.cloth)).duplicate() as Image
	art.convert(Image.FORMAT_RGBA8)
	var chalk: Color = CHALKS.get(work.cloth, WHITE)
	var bounds := Rect2i(Vector2i.ONE, Tailoring.CLOTH)
	for i in work.chalk.size():
		if i % 9 < 7:
			for beside: Vector2i in [Vector2i.ZERO, Vector2i.DOWN]:
				var to := Vector2i(work.chalk[i]) + Vector2i.ONE + beside
				if bounds.has_point(to):
					art.set_pixelv(to, chalk)
	return art


## The cloth in two, along where the scissors went: `above` it, or what is under it.
func _half(from: Image, above: bool) -> Texture2D:
	var art := from.duplicate() as Image
	var size := Tailoring.CLOTH
	var edge := PackedVector2Array([Vector2(-1, size.y + 1) if work.path[0].x < 1.0 or work.path[0].y >= size.y - 1 else Vector2(-1, work.path[0].y)])
	edge.append(Vector2(-1, work.path[0].y) if work.path[0].x < 1.0 else Vector2(work.path[0].x, size.y + 1))
	edge.append_array(work.path)
	edge.append(Vector2(size.x + 1, work.path[-1].y) if work.path[-1].x > size.x - 3.0 else Vector2(work.path[-1].x, size.y + 1))
	edge.append(Vector2(size.x + 1, size.y + 1) if work.path[-1].x > size.x - 3.0 else Vector2(work.path[-1].x, size.y + 1))
	for x in size.x:
		var crossings := PackedFloat32Array()
		for i in edge.size():
			var a := edge[i]
			var b := edge[(i + 1) % edge.size()]
			if (a.x <= x + 0.5) != (b.x <= x + 0.5):
				crossings.append(lerpf(a.y, b.y, (x + 0.5 - a.x) / (b.x - a.x)))
		crossings.sort()
		var from_y := 0
		for i in range(0, crossings.size() - 1, 2):
			var top := clampi(roundi(crossings[i]), 0, size.y)
			var foot := clampi(roundi(crossings[i + 1]), 0, size.y)
			if above:
				art.fill_rect(Rect2i(x + 1, top + 1, 1, foot - top), Color.TRANSPARENT)
			elif top > from_y:
				art.fill_rect(Rect2i(x + 1, from_y + 1, 1, top - from_y), Color.TRANSPARENT)
			from_y = foot
		if not above and from_y < size.y:
			art.fill_rect(Rect2i(x + 1, from_y + 1, 1, size.y - from_y), Color.TRANSPARENT)
	return ImageTexture.create_from_image(art)


# --- The hands ------------------------------------------------------------------

func _command(event: InputEvent) -> Callable:
	var acts := event.is_action_pressed("interact") or event.is_action_pressed("attack")
	match doing:
		SEWING:
			if acts:
				return _prick
		SHOWN, WORN:
			if acts:
				return _enough
		FITTING:
			if acts:
				return _wears
			if _closes_on(event):
				return _leaves_it
			for way: Array in [["move_left", _next.bind(-1)], ["move_right", _next.bind(1)], ["move_up", _to_row.bind(-1)], ["move_down", _to_row.bind(1)]]:
				if event.is_action_pressed(way[0], true):
					return way[1]
	return Callable()


func _clicked_on(event: InputEvent) -> void:
	var move := event as InputEventMouse
	if move != null:
		pointer = move.position
	var click := event as InputEventMouseButton
	if click == null or click.button_index != MOUSE_BUTTON_LEFT:
		return
	pointed = click.pressed
	if not click.pressed:
		return
	match doing:
		SEWING:
			_prick()
		SHOWN, WORN:
			_enough()
		FITTING:
			for shelf in Tailoring.ROWS.size():
				var all := Tailoring.choices(Tailoring.ROWS[shelf], GameState)
				for i in all.size():
					if Rect2(spot(shelf, i) - Vector2(15, 17), Vector2(30, 32)).has_point(click.position):
						row = shelf
						_choose(all[i])
			if Rect2(STOOL - Vector2(50, 150), Vector2(100, 160)).has_point(click.position):
				_wears()


## Where the scissors are asked to go: by the keys or the stick, or to the pointer held down.
func _led() -> Vector2:
	if pointed:
		var way := pointer - LAID - work.path[-1]
		return way if way.length() > 4.0 else Vector2.ZERO
	return Input.get_vector("move_left", "move_right", "move_up", "move_down")


func _prick() -> void:
	if not work.prick():
		return
	pricked = 0.0
	Sound.play("ui_tick", false, 1.15 if work.pricks.size() % 2 == 1 else 0.9, -9.0)
	var last := work.stitches()
	if last.size() > 3 and last[-1] >= Tailoring.MOST:
		winced = 0.0
		says("long")
	elif last.size() == 9 and work.even() > 0.85 and not _heard_even:
		_heard_even = true
		says("even", 2.4)


func _enough() -> void:
	if since < 0.5:
		return
	if doing == SHOWN and _own():
		_fits()
	else:
		close()


# --- The fitting ----------------------------------------------------------------

func _fits() -> void:
	_becomes(FITTING)
	word.position = Vector2(10, 14) * PX
	word.size = Vector2(246, 40) * PX
	chosen = Tailoring.cloak(GameState)
	was = GameState.hero.look.duplicate()
	# It is theirs from here on, whatever they leave it as.
	if not Tailoring.has_cloak(GameState):
		Tailoring.fit(GameState, chosen)
		was = GameState.hero.look.duplicate()
	doll = HeroDoll.new()
	doll.position = (STOOL - Vector2(HeroDoll.ROOM.size.x / 2.0, HeroDoll.ROOM.size.y - 4)) * PX
	add_child(doll)
	model = AnimatedSprite2D.new()
	model.position = MODEL
	stage.add_child(model)
	_tries_on()
	doll.breathe()
	say(Text.doc("tailoring")["fitting"]["start"], 3.0)


## Where the `i`th thing of a shelf is, as many as there are spread along it.
func spot(shelf: int, i: int) -> Vector2:
	var many := Tailoring.choices(Tailoring.ROWS[shelf], GameState).size()
	return Vector2(roundf(FIRST + WIDE * i / maxf(1.0, many - 1)), SHELVES[shelf])


func _to_row(by: int) -> void:
	row = clampi(row + by, 0, Tailoring.ROWS.size() - 1)
	Sound.play("ui_tick", true, 1.0, -10.0)


func _next(by: int) -> void:
	var all := Tailoring.choices(Tailoring.ROWS[row], GameState)
	_choose(all[wrapi(all.find(chosen[Tailoring.ROWS[row]]) + by, 0, all.size())])


func _choose(what: String) -> void:
	chosen[Tailoring.ROWS[row]] = what
	Sound.play("equip", true, 1.2, -8.0)
	_tries_on()
	say(Text.doc("tailoring")["fitting"][Tailoring.ROWS[row]][what], 3.0)


## On the one who stands there, large, and on her little model, which turns round.
func _tries_on() -> void:
	var worn := GameState.upkeep.hero_clad().merged(chosen, true)
	doll.wear(worn)
	var sheet := HeroArt.texture(worn)
	model.sprite_frames = FigureArt.cut(sheet, Figures.mirrored(sheet), FigureArt.about("hero/plain"))
	_turns()


func _turns() -> void:
	if doing != FITTING:
		return
	var way: String = ["up", "up", "left", "down", "right"][int(since / 0.9) % 5] if not still else "up"
	if model.animation != StringName("idle_" + way) or not model.is_playing():
		model.play("idle_" + way)
		model.offset.y = -model.sprite_frames.get_frame_texture(model.animation, 0).get_height() / 2.0 + 6.0


func _wears() -> void:
	Tailoring.fit(GameState, chosen)
	_becomes(WORN)
	model.play("idle_up")
	Sound.play("quest_done", false, 1.0, -6.0)
	say(Text.doc("tailoring")["fitting"]["done"], 9.0)


## Left as it was.
func _leaves_it() -> void:
	Tailoring.fit(GameState, {"cloth": was.get("cloth", "red"), "hem": was["hem"], "emblem": was["emblem"]})
	close()


# --- It goes on by itself ---------------------------------------------------------

func _going(delta: float) -> void:
	winced += delta
	pricked += delta
	var steps := maxi(1, ceili(delta / TICK))
	for i in steps:
		_step(delta / steps)
	picture.queue_redraw()


func _step(delta: float) -> void:
	since += delta
	_bot_waits -= delta
	match doing:
		CUTTING:
			_cuts(delta)
		FALLS:
			if not found.is_empty() and since - delta <= FALLS_S and since > FALLS_S:
				Trades.find("sewing", found["id"], GameState.hero)
				Sound.play("pickup", false, 1.0, -6.0)
				say(found["says"], FOUND_S)
			if since > FALLS_S + (0.0 if found.is_empty() else FOUND_S):
				_becomes(SEWING)
				says("needle", 3.5)
		SEWING:
			if bot and _bot_waits <= 0.0 and (work.pricks.is_empty() or work.thread - work.pricks[-1] >= 15.0):
				_prick()
			if work.sew(delta) == Tailoring.DONE:
				_becomes(SHOWN)
				Sound.play("equip", false, 1.1, -4.0)
				says(["poor", "good", "superb"][work.grade()], 9.0)
				if work.grade() == Afternoons.SUPERB:
					Sound.play("crystal", false, 1.0, -10.0)
		SHOWN:
			if bot and since > 1.6:
				_enough()
		FITTING:
			_turns()
			if bot and since > 2.0:
				_wears()
		WORN:
			if bot and since > 1.4:
				close()


func _cuts(delta: float) -> void:
	var to := Vector2.ZERO
	if bot:
		var ahead := mini(work.at + 9, work.chalk.size() - 1)
		to = work.chalk[ahead] + work.way(ahead) * 4.0 - work.path[-1]
	elif pointed or since > 0.25:
		to = _led()
	match work.cut(to, delta):
		Tailoring.STOPPED:
			winced = 0.0
			says("stopped")
		Tailoring.DONE:
			pointed = false
			var chalked := whole.get_image()
			keeps = _half(chalked, false)
			leaves = _half(chalked, true)
			_becomes(FALLS)
			Sound.play("ui_page", false, 0.9, -4.0)
			says("kept" if work.kept() > 0.75 else "ragged", 2.4)
			return
	if to == Vector2.ZERO:
		return
	var before := _snipped
	_snipped += delta
	if int(_snipped / SNIP_S) != int(before / SNIP_S):
		var shut := int(_snipped / SNIP_S) % 2 == 0
		Sound.play("step_sand", false, 2.1 if shut else 1.7, -6.0 if shut else -11.0)
	if _word_left <= 0.0 and work.path[-1].distance_to(work.chalk[work.at]) > 9.0:
		winced = 0.0
		says("strays")


# --- What it says of itself ----------------------------------------------------------------

func _keys_now() -> String:
	match doing:
		CUTTING, FALLS:
			return "{key:move_up}/{key:move_left}/{key:move_down}/{key:move_right}  lead the scissors      Esc  leave"
		SEWING:
			return "{key:interact}  in, out      Esc  leave"
		SHOWN:
			return "{key:interact}  go on"
		FITTING:
			return "{key:move_left}/{key:move_right}  another      {key:move_up}/{key:move_down}  what      {key:interact}  wear it      Esc  as it was"
	return "{key:interact}  go on"


func looks() -> int:
	if winced < 0.8:
		return WINCE
	if doing in [SHOWN, WORN]:
		return PLEASED if doing == WORN or work.grade() > Afternoons.POOR else YOU
	if doing == FITTING:
		return YOU
	if doing == SEWING and _heard_even or doing == FALLS and since > FALLS_S:
		return LISTENS
	return YOU if doing in [CUTTING, SEWING] and since < 1.5 else LOW


# --- Its picture -----------------------------------------------------------------------------

class Picture:
	extends Control

	var of: SewingScreen


	func _put(what: String, frame: int, foot: Vector2, tint := Color.WHITE) -> void:
		GestureScreen.piece_on(self, ART, what, frame, foot, tint)


	func _dot(at: Vector2, color: Color, size := 1) -> void:
		draw_rect(Rect2((LAID + at).floor(), Vector2(size, size)), color)


	func _draw() -> void:
		if of.doing >= FITTING:
			_fitting()
			return
		draw_texture(TABLE, Vector2(0, BACK))
		if of.keeps == null:
			draw_texture(of.whole, LAID - Vector2.ONE)
			_slit()
		else:
			draw_texture(of.keeps, LAID - Vector2.ONE)
			if of.doing == FALLS:
				# Hers, for a patch one day: it goes back over the table to her.
				var gone := maxf(0.0, of.since - 0.3) / (FALLS_S - 0.3)
				if gone <= 1.0:
					draw_texture(of.leaves, LAID - Vector2.ONE - Vector2(18.0 * gone, 126.0 * gone * gone + 2.0).round())
				elif not of.found.is_empty():
					_put("find_" + String(of.found["id"]), 0, LAID + Vector2(160, 62))
		if of.doing in [SEWING, SHOWN]:
			_seam()
		draw_texture(WALL, Vector2.ZERO)
		_put("mira", of.looks(), HER)
		if of.doing == CUTTING:
			var at := LAID + of.work.path[-1]
			var apart := int(of._snipped / SNIP_S) % 2 == 1 or of._snipped == 0.0
			_put("scissors_open" if apart else "scissors", wrapi(roundi(of.work.heading / (TAU / 16.0)), 0, 16), at)
			_put("arm", 0, at - Vector2.from_angle(roundf(of.work.heading / (TAU / 16.0)) * (TAU / 16.0)) * RINGS)
		elif of.doing == SEWING:
			var under := of.work.pricks.size() % 2 == 0
			var point := LAID + of.work.seam[int(of.work.thread)]
			_put("needle", 2 if under else 0 if of.pricked > 0.09 else 1, point)
			_put("arm", 0, point + (EYE * 0.55 if under else EYE) + Vector2(0, 2))


	## Where the scissors have been: the table seen through it, wider the longer ago it was cut.
	func _slit() -> void:
		var path := of.work.path
		for i in path.size():
			var wide := 1 + int(i < path.size() - 24) + int(i < path.size() - 110)
			_dot(path[i] - Vector2(0, wide / 2), THROUGH, wide)


	## The stitches, and where the next would fall if it were like the others.
	func _seam() -> void:
		var work := of.work
		for i in work.pricks.size():
			if i % 2 == 0:
				var to := int(work.pricks[i + 1] if i + 1 < work.pricks.size() else work.thread)
				for k in range(int(work.pricks[i]), to + 1):
					_dot(work.seam[k] + Vector2(0, 1), Color(LINE, 0.55), 2)
				for k in range(int(work.pricks[i]), to + 1):
					_dot(work.seam[k] - Vector2(0, 1), THREAD[int(work.cloth in ["wool", "fur"])], 2)
		for prick in work.pricks:
			_dot(work.seam[int(prick)] + Vector2(0, 1), LINE)
		var own := work.pace()
		if of.doing == SEWING and own > 0.0:
			for k in range(1, 4):
				var there := work.pricks[-1] + own * k
				if there > work.thread - 3.0 and there < work.seam.size():
					var chalk: Color = CHALKS.get(work.cloth, WHITE)
					_dot(work.seam[int(there)] - Vector2(1, 1), Color(chalk, 1.1 - 0.3 * k), 3 if k == 1 else 2)


	func _fitting() -> void:
		draw_texture(ROOM, Vector2.ZERO)
		_put("plinth", 0, STOOL)
		_put("mira", of.looks(), Vector2(4, 176))
		for shelf in Tailoring.ROWS.size():
			var row: String = Tailoring.ROWS[shelf]
			var all := Tailoring.choices(row, GameState)
			for i in all.size():
				var at := of.spot(shelf, i)
				_put({"cloth": "folded_", "hem": "spool_", "emblem": "emblem_"}[row] + all[i], 0, at)
				if all[i] == of.chosen[row]:
					_put("ring" if shelf == of.row and of.doing == FITTING else "ring_dim", 0, at)
