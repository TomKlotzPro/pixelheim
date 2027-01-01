class_name ForgeScreen
extends Screen
## areas: screen town quest
## One iron at Hilda's forge, seen from close by (the hand lent there): out of the fire when its
## colour is right, struck where her small hammer taps while it is hot, drowned once it is down to
## cherry. Forging says what comes of it; the picture is tools/hand/hands_forge.py's, drawn piece
## by piece on its own pixels: what is behind the iron (Under), the iron itself in its heat's
## colours (hot_iron.gdshader), what is before it (Over). Left with Esc, nothing of it is kept.

const ROOM := preload("res://assets/world/hands_forge_room.png")
const HEATS := preload("res://assets/world/hands_heats.png")
const ART := "hands_forge"
const IRONS := "hands_irons"
const PX := Book.PX
## Where the iron's middle is: in the fire, on the anvil, over the water. In the picture's pixels.
const IN_FIRE := Vector2(66, 117)
const ON_ANVIL := Vector2(230, 167)
const OVER_WATER := Vector2(364, 156)
const PLACES := [-34.0, 0.0, 34.0]
## The day's order on its slate, the first of the irons painted on their board, and the first of
## what was made, on the beam.
const SLATE := Vector2(353, 89)
const TAGS := Vector2(134, 60)
const TAG_STEP := 11.0
const NAILS := Vector2(168, 29)
const NAIL_STEP := 54.0
const HER := Vector2(168, 44)
const FRONT := Vector2(100, 140)
## Her faces: at the iron, at you, at the fire, a wince, pleased.
enum { LOW, CALM, ASIDE, WINCE, PLEASED }
enum { HEATING, STRIKING, BREATH, DROWNING, DROWNED }
## How often she taps where the blow goes, and how long her hammer is down.
const TAP_S := 0.95
const DOWN_S := 0.24
## The second hammer: drawn back, down, and up again.
const BACK_S := 0.07
const LAND_S := 0.12
const SWING_S := 0.2
## From the water to the slate, held to its drawing, to its nail, and out.
const SHOWN := [1.3, 1.9, 3.3, 3.8, 4.5]
## A run of blows rings up this scale.
const SCALE := [1.0, 1.125, 1.25, 1.5, 1.667]
const SAID_S := 1.8

## Told how it went (Afternoons' grades), MISSED when it was left.
var on_done: Callable
var piece := ""
var row: Dictionary
## The harness plays it.
var bot := false
var iron: Forging
var doing := HEATING
var moving := false
var at := IN_FIRE
var place := 1
## Since her last tap began, since the blow, since the water, since a false one: seconds.
var tapped := 0.0
var swung := 9.0
var since := 0.0
var winced := 9.0
var still := false
var shelf := {}
var under: Under
var over: Over
var iron_shown: Sprite2D
var glow: Sprite2D
var word: Label
var footer: Control
var _landing := false
var _again := false
var _tag := 0
var _word_left := 0.0
var _keys := ""
var _told := false


func _open() -> void:
	layer = 6
	still = GameState.settings.reduce_motion
	_put_hud_aside()
	_show_floats(false)
	iron = Forging.new(WorldArt.about(IRONS, piece)["blows"])
	for each in Forging.PIECES.slice(0, clampi(GameState.settlement.town_tier, 1, Town.MAX_TIER) + 1):
		shelf[each] = Forging.kept(each, GameState.settlement.hands)
	var behind := ColorRect.new()
	behind.color = UiStyle.NIGHT
	behind.position = -offset
	behind.size = Touch.view_size(self)
	add_child(behind)
	var stage := Control.new()
	stage.scale = Vector2.ONE * PX
	stage.size = ROOM.get_size()
	stage.clip_contents = true
	stage.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage.gui_input.connect(_clicked_on)
	add_child(stage)
	under = Under.new()
	under.of = self
	iron_shown = Sprite2D.new()
	iron_shown.centered = false
	iron_shown.material = ShaderMaterial.new()
	iron_shown.material.shader = preload("res://shaders/hot_iron.gdshader")
	iron_shown.material.set_shader_parameter("heats", HEATS)
	glow = Sprite2D.new()
	glow.texture = preload("res://assets/world/hands_forge_light.png")
	glow.material = Lights.glow()
	over = Over.new()
	over.of = self
	for part: CanvasItem in [under, glow, iron_shown, over]:
		if part is Control:
			part.mouse_filter = Control.MOUSE_FILTER_IGNORE
			part.size = stage.size
		stage.add_child(part)
	word = TitleScreen.written(UiStyle.label("", UiStyle.reading(24), UiStyle.CREAM))
	word.position.x = 299 * PX
	word.size = Vector2(122, 40) * PX
	word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	word.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	word.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	word.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(word)
	say(row["how"], 4.0)
	_show_iron()


## A word of hers, by her side; over her slate while the iron is held before it.
func say(text: String, seconds := SAID_S) -> void:
	word.text = text
	word.position.y = (18 if doing in [BREATH, DROWNING] else 125) * PX
	_word_left = maxf(seconds, UiStyle.reading_seconds(text))


func _says(what: String) -> void:
	say(row["words"][what])


# --- The hands ------------------------------------------------------------------

func _command(event: InputEvent) -> Callable:
	if event.is_action_pressed("interact") or event.is_action_pressed("attack"):
		return _act
	if doing == STRIKING:
		for way: String in ["move_left", "move_right"]:
			if event.is_action_pressed(way):
				return _reach.bind(-1 if way == "move_left" else 1)
	return Callable()


## A blow falls as it is struck.
func _reads_at_once() -> bool:
	return true


func _act() -> void:
	if moving:
		return
	match doing:
		HEATING:
			_take()
		STRIKING:
			_swing()
		DROWNING:
			_drown()
		DROWNED:
			if since > SHOWN[1]:
				close()


func _reach(by: int) -> void:
	place = clampi(place + by, 0, PLACES.size() - 1)
	Sound.play("ui_tick", true, 1.0, -12.0)


## A finger or the mouse: on the place itself, or anywhere for the fire and the water.
func _clicked_on(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT:
		return
	if doing == STRIKING and not moving:
		place = clampi(roundi((click.position.x - ON_ANVIL.x) / PLACES[2]) + 1, 0, 2)
	_act()


## Its way with the iron from where it is to `to`, over whatever is between.
func _carry(to: Vector2, then: Callable) -> void:
	moving = true
	var from := at
	var high := 0.0 if still else 26.0
	var way := create_tween()
	way.tween_method(func(far: float) -> void:
		at = from.lerp(to, far) - Vector2(0, sin(far * PI) * high), 0.0, 1.0, 0.25 if still else 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	way.tween_callback(func() -> void:
		moving = false
		then.call())


func _take() -> void:
	var burnt := iron.heat >= Forging.BURNT
	var worth := iron.take_out()
	Sound.play("forge_glow" if worth == 1.0 else "douse" if burnt else "pickup", true, 1.0, -6.0)
	_says("right" if worth == 1.0 else "burnt" if burnt else "soon" if iron.heat < Forging.RIPE.x else "late")
	if worth == 1.0:
		over.sparks(at, 10, 0.6)
	_carry(ON_ANVIL, func() -> void:
		doing = STRIKING
		tapped = 0.0
		Sound.play("hit_blunt", true, 1.0, -8.0))


func _swing() -> void:
	if swung < SWING_S:
		_again = true
		return
	swung = 0.0
	_landing = true


## The hammer is down: the metal gives, or it doesn't.
func _land() -> void:
	_landing = false
	var where := ON_ANVIL + Vector2(PLACES[place], -4)
	match iron.strike(place):
		Forging.HIT:
			# As its heat goes the ring goes up.
			Sound.play("forge_strike", false, 0.86 + 0.02 * iron.done, -3.0)
			Sound.play("crystal", false, SCALE[(iron.done - 1) % SCALE.size()] * (1.0 if iron.done <= SCALE.size() else 1.25), -15.0)
			over.struck(where + Vector2(0, 6), 10 + int(iron.heat * 5.0))
			tapped = -0.16
			if iron.shaped():
				Sound.play("forge_ring", false, 1.5, -14.0)
				_last_breath()
		Forging.AMISS:
			Sound.play("hit_blunt", true, 0.8, -3.0)
			over.sparks(where, 3, 0.4)
			winced = 0.0
		Forging.TOO_COLD:
			Sound.play("ui_deny", true, 1.0, -4.0)
			Sound.play("hit_blocked", true, 1.0, -4.0)
			winced = 0.0
			_back("cold")
	_show_iron()


func _back(says: String) -> void:
	_says(says)
	_carry(IN_FIRE, func() -> void:
		doing = HEATING)


## Shaped: the fire once more, by itself, so that there is a colour to wait for.
func _last_breath() -> void:
	_says("shaped")
	moving = true
	var wait := create_tween()
	wait.tween_interval(0.5)
	wait.tween_callback(func() -> void:
		_carry(IN_FIRE, func() -> void:
			doing = BREATH))


func _drown() -> void:
	var heat_then := iron.heat
	var worth := iron.drown()
	doing = DROWNED
	since = 0.0
	Sound.play("quench")
	if worth == 1.0:
		Sound.play("douse", true, 0.8, -4.0)
	elif heat_then > Forging.NEAR_CHERRY.y:
		Sound.play("hit_blocked", true, 0.7, -2.0)
		winced = 0.0
	over.cloud(heat_then)
	# Once one sees her through it.
	var wait := create_tween()
	wait.tween_interval(SHOWN[1])
	wait.tween_callback(_says.bind("drowned" if worth == 1.0 else "cracked" if heat_then > Forging.CHERRY.y else "plop"))


func close() -> void:
	super()
	if not _told:
		_told = true
		on_done.call(iron.grade() if doing == DROWNED else Afternoons.MISSED)


# --- The iron goes on by itself ---------------------------------------------------

func _process(delta: float) -> void:
	if _told:
		return
	tapped += delta
	winced += delta
	_swinging(delta)
	if _word_left > 0.0:
		_word_left -= delta
		if _word_left <= 0.0:
			word.text = ""
	if not moving:
		_going(delta)
	if bot and not moving:
		_plays_itself()
	_show_iron()
	_say_keys()
	under.queue_redraw()


func _swinging(delta: float) -> void:
	swung += delta
	if _landing and swung >= BACK_S:
		_land()
	if _again and swung >= SWING_S:
		_again = false
		if doing == STRIKING and not moving:
			_swing()


func _going(delta: float) -> void:
	match doing:
		HEATING:
			iron.warm(delta)
			if iron.heat >= Forging.BURNT:
				over.burning(delta)
			if iron.heat >= 6.0:
				_take()
			_tags_tick(4)
		STRIKING:
			iron.cool(delta)
			if tapped >= TAP_S:
				tapped = 0.0
			if tapped >= 0.16 and tapped - delta < 0.16 and iron.place() >= 0:
				Sound.play("forge_strike", false, 1.5, -16.0)
				over.sparks(ON_ANVIL + Vector2(PLACES[iron.place()], -6), 2, 0.3)
			if iron.heat < Forging.COLD - 0.2 and not iron.shaped():
				_back("again")
		BREATH:
			iron.warm(delta * 4.0)
			if iron.heat >= Forging.LAST:
				iron.heat = Forging.LAST
				_carry(OVER_WATER, func() -> void:
					_says("water")
					doing = DROWNING)
		DROWNING:
			iron.cool(delta, Forging.DRAUGHT)
			_tags_tick(2)
			if iron.heat <= 0.3:
				_drown()
		DROWNED:
			since += delta
			if since >= SHOWN[3]:
				if shelf[piece] != iron.grade() or not over.hung:
					over.hung = true
					shelf[piece] = iron.grade()
					Sound.play("equip", true, 1.0, -6.0)
			if since >= SHOWN[4]:
				close()


## Another of the board's colours: heard low, and the one that is waited for a little more.
func _tags_tick(waited: int) -> void:
	var now := tag()
	if now == _tag:
		return
	_tag = now
	Sound.play("forge_glow" if now == waited else "ui_tick", true, 1.0, -14.0)


## Which of the painted irons this one is like now.
func tag() -> int:
	return clampi(roundi(iron.heat), 0, 5)


func _show_iron() -> void:
	iron_shown.texture = WorldArt.texture(IRONS, piece, iron.done)
	iron_shown.position = (at - WorldArt.foot(IRONS, piece) + Vector2(0, minf(since * 60.0, 15.0) if doing == DROWNED else 0.0)).round()
	iron_shown.material.set_shader_parameter("heat", iron.heat)
	iron_shown.visible = doing != DROWNED or since < 0.25
	glow.position = at.round()
	glow.visible = iron_shown.visible and at.x > IN_FIRE.x + 40.0
	glow.modulate.a = snappedf(clampf(iron.heat / 4.0, 0.0, 1.0), 0.125) * (1.7 if over.flashes() else 1.0)


func _plays_itself() -> void:
	if doing == HEATING and iron.heat >= 4.0 or doing == DROWNING and iron.heat <= 2.0:
		_act()
	elif doing == STRIKING and tapped >= 0.3 and swung >= SWING_S and iron.place() >= 0:
		place = iron.place()
		_act()


func _say_keys() -> void:
	var says := "Esc  leave"
	if doing == DROWNED:
		says = "{key:interact}  go on"
	elif doing == HEATING and not moving:
		says = "{key:interact}  out of the fire      Esc  leave"
	elif doing == STRIKING and not moving:
		says = "{key:move_left}/{key:move_right}  where she taps      {key:interact}  strike"
	elif doing == DROWNING and not moving:
		says = "{key:interact}  into the water"
	if says == _keys:
		return
	_keys = says
	if footer != null:
		footer.queue_free()
	footer = UiStyle.plated_footer(says, Vector2(1264, 660))
	add_child(footer)


func _hands_changed() -> void:
	_keys = ""


## Her hammer arm: 0 at rest, then over each place, lifted and on the iron.
func arm() -> int:
	if doing != STRIKING or moving or iron.place() < 0 or tapped <= 0.0:
		return 0
	return 1 + 2 * iron.place() + int(tapped >= 0.16 and tapped < 0.16 + DOWN_S)


## Hilda, or her arm, and over it what the iron throws on her, in steps.
func her_part(onto: CanvasItem, what: String, frame: int) -> void:
	put(onto, what, frame, HER)
	var near := 1.0 - clampf(absf(at.x - ON_ANVIL.x) / 190.0, 0.0, 0.85)
	var warm := snappedf(clampf(iron.heat / 4.0, 0.0, 1.0) * near, 0.125) if doing != DROWNED else 0.0
	if warm > 0.0:
		put(onto, what + "_lit", frame, HER, Color(1, 1, 1, warm))


## `what`'s frame drawn on `onto` with its foot on `foot`.
static func put(onto: CanvasItem, what: String, frame: int, foot: Vector2, tint := Color.WHITE) -> void:
	onto.draw_texture(WorldArt.texture(ART, what, frame), (foot - WorldArt.foot(ART, what)).round(), tint)


## All that is behind the iron.
class Under:
	extends Control

	var of: ForgeScreen
	var _t := 0.0


	func _process(delta: float) -> void:
		_t += delta


	func _draw() -> void:
		draw_texture(ForgeScreen.ROOM, Vector2.ZERO)
		for i in of.shelf.size():
			var name: String = Forging.PIECES[i]
			var made: int = of.shelf[name]
			if name == of.piece and of.doing == ForgeScreen.DROWNED and of.since < ForgeScreen.SHOWN[3]:
				made = -1
			ForgeScreen.put(self, name + ("_hung" if made >= 0 else "_want"), maxi(made, 0), ForgeScreen.NAILS + Vector2(i * ForgeScreen.NAIL_STEP, 0), Color.WHITE if made >= 0 else Color(1, 1, 1, 0.45))
		ForgeScreen.put(self, of.piece + "_chalk", 0, ForgeScreen.SLATE)
		ForgeScreen.put(self, "ring", 0, ForgeScreen.TAGS + Vector2(of.tag() * ForgeScreen.TAG_STEP, 0))
		ForgeScreen.put(self, "fire", 0 if of.still else int(_t * 9.0) % 8, Vector2(4, 74))
		_her()
		ForgeScreen.put(self, "front", 0, ForgeScreen.FRONT)


	func _her() -> void:
		var look := ForgeScreen.LOW
		if of.winced < 0.35:
			look = ForgeScreen.WINCE
		elif of.doing == ForgeScreen.DROWNED and of.since > ForgeScreen.SHOWN[1]:
			look = ForgeScreen.PLEASED if of.iron.grade() == Afternoons.SUPERB else ForgeScreen.CALM
		elif of.doing in [ForgeScreen.HEATING, ForgeScreen.BREATH]:
			look = ForgeScreen.CALM if of._word_left > 0.0 and of.iron.fires.is_empty() else ForgeScreen.ASIDE
		of.her_part(self, "hilda", look)
		if of.arm() == 0:
			of.her_part(self, "arm", 0)


## All that is before it: the coals' edge, the tongs, the second hammer, sparks and steam.
class Over:
	extends Control

	const HOT: Array[Color] = [Color("fffbe0"), Color("ffe08a"), Color("ffae42"), Color("ee6a2c"), Color("8a2f30")]
	var of: ForgeScreen
	var hung := false
	var _t := 0.0
	var _sparks: Array[Dictionary] = []
	var _puffs: Array[Dictionary] = []
	var _shaken := 9.0
	var _x := 0.0


	func sparks(from: Vector2, many: int, strong: float, wide := 3.0) -> void:
		for i in many:
			var turned := randf_range(-1.45, 1.45)
			var way := Vector2.UP.rotated(turned)
			_sparks.append({"at": from + Vector2(signf(turned) * wide, 0) + way * randf_range(1, 6), "by": way * randf_range(60, 190) * strong, "left": randf_range(0.2, 0.62) * (0.3 if of.still else 1.0)})


	func burning(delta: float) -> void:
		if randf() < delta * 26.0:
			sparks(of.at + Vector2(randf_range(-40, 40), -4), 2, 0.7)


	## A blow that told: what flies from under the hammer, either side of it.
	func struck(from: Vector2, many: int) -> void:
		_shaken = 0.0
		sparks(from, many, 1.0, 15.0)


	func flashes() -> bool:
		return _shaken < 0.07


	## The cloud off the trough: big for a hot iron, a breath for a cold one.
	func cloud(heat: float) -> void:
		var many := 5 + int(heat * 9.0)
		for i in many:
			var late := 0.0 if of.still or i % 2 == 0 else randf() * (0.3 + heat * 0.28)
			_puffs.append({"at": ForgeScreen.OVER_WATER + Vector2(randf_range(-40, 46), randf_range(12, 20)), "by": Vector2(randf_range(-16, 10), randf_range(-46, -20)) * (0.0 if of.still else 1.0), "age": -late, "life": randf_range(1.0, 1.9)})
			if of.still:
				_puffs[-1]["at"] -= Vector2(0, randf() * 46.0)


	func _process(delta: float) -> void:
		_t += delta
		_shaken += delta
		_x = move_toward(_x, ForgeScreen.PLACES[of.place], delta * 520.0)
		for spark in _sparks.duplicate():
			spark["left"] -= delta
			if spark["left"] <= 0.0:
				_sparks.erase(spark)
			elif not of.still:
				spark["at"] += spark["by"] * delta
				spark["by"] += Vector2(0, 320) * delta
		for puff in _puffs.duplicate():
			puff["age"] += delta
			if puff["age"] > puff["life"]:
				_puffs.erase(puff)
			elif puff["age"] > 0.0:
				puff["at"] += puff["by"] * delta
				puff["by"] *= 1.0 - delta * 0.9
		# A blow is felt: the whole of it, a pixel down and back.
		(get_parent() as Control).position = Vector2(0, ForgeScreen.PX if _shaken < 0.05 and not of.still else 0)
		queue_redraw()


	func _draw() -> void:
		ForgeScreen.put(self, "embers", 0 if of.still else int(_t * 4.0) % 4, Vector2(4, 110))
		if of.iron_shown.visible:
			var grip: Array = WorldArt.about(ForgeScreen.IRONS, of.piece)["grips"][of.iron.done]
			ForgeScreen.put(self, "tongs", 0, of.iron_shown.position + Vector2(grip[0], grip[1]))
		if of.arm() > 0:
			of.her_part(self, "arm", of.arm())
		if of.doing == ForgeScreen.STRIKING and not of.moving:
			_hammer()
		for spark in _sparks:
			var old := clampi(int((0.5 - float(spark["left"])) * 9.0), 0, HOT.size() - 1)
			# As long as it is fast, whole pixels one after the other.
			var trail: Vector2 = (spark["by"] as Vector2) * 0.016
			for i in maxi(1, int(maxf(absf(trail.x), absf(trail.y)))):
				draw_rect(Rect2((spark["at"] - trail.normalized() * i).round(), Vector2.ONE), HOT[mini(old + i, HOT.size() - 1)])
		if of.doing == ForgeScreen.DROWNED:
			_held()
		for puff in _puffs:
			if puff["age"] > 0.0:
				var far: float = puff["age"] / puff["life"]
				ForgeScreen.put(self, "puff_%d" % mini(int(far * 5.0) + 1, 3), 0, puff["at"], Color(1, 1, 1, snappedf(minf(1.0, (1.0 - far) * 2.4), 0.2)))


	func _hammer() -> void:
		var on := ForgeScreen.ON_ANVIL + Vector2(_x, 0)
		var swung := of.swung
		# Its shadow says where it will fall.
		if swung >= ForgeScreen.LAND_S + ForgeScreen.BACK_S or swung < ForgeScreen.BACK_S:
			for band: Array in [[-3, 11], [-2, 15], [-1, 17], [0, 17], [1, 17], [2, 15], [3, 11]]:
				draw_rect(Rect2((on + Vector2(-band[1], 2 + band[0])).round(), Vector2(band[1] * 2, 1)), Color(0.11, 0.05, 0.2, 0.42))
		if swung < ForgeScreen.BACK_S:
			ForgeScreen.put(self, "sledge", 1, on + Vector2(30, -18))
		elif swung < ForgeScreen.LAND_S + ForgeScreen.BACK_S:
			ForgeScreen.put(self, "sledge", 2, on)
		else:
			var up := clampf((swung - 0.19) / 0.12, 0.0, 1.0)
			# To the side meanwhile: her small hammer is what one reads.
			ForgeScreen.put(self, "sledge", 0, on + Vector2(3.0 + 27.0 * up, -6.0 - 13.0 * up))


	## What came out of the water, held to its drawing, then hung.
	func _held() -> void:
		var when := ForgeScreen.SHOWN
		if of.since < when[0] or of.since >= when[3]:
			return
		var grade := of.iron.grade()
		if of.since < when[2]:
			var far := 1.0 if of.still else ease(clampf((of.since - when[0]) / (when[1] - when[0]), 0.0, 1.0), 0.4)
			ForgeScreen.put(self, of.piece, grade, ForgeScreen.OVER_WATER.lerp(ForgeScreen.SLATE, far))
			# Its drawing over it: one sees whether it fits.
			if far >= 1.0:
				ForgeScreen.put(self, of.piece + "_chalk", 0, ForgeScreen.SLATE, Color(1, 1, 1, 0.5))
			return
		var home := 1.0 if of.still else smoothstep(when[2], when[3], of.since)
		ForgeScreen.put(self, of.piece + "_hung", grade, ForgeScreen.SLATE.lerp(ForgeScreen.NAILS + Vector2(Forging.PIECES.find(of.piece) * ForgeScreen.NAIL_STEP, 0), home))
