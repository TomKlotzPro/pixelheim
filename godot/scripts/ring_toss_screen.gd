class_name RingTossScreen
extends GestureScreen
## areas: town
## The festival's ring toss (PIX-159), at Jory's stall, by lamplight once it is dusk: a ring
## hangs from a wheel that runs along the cord, back and forth, quicker each throw; E lets it
## go, and it lands if it's over the peg's foot. Three throws, two on the peg wins the
## festival's prize (once per festival; after that it's just for fun). Free to play, as often
## as you like. Esc leaves. The pictures are tools/hand/hands_rings.py's.

const ROOM := preload("res://assets/world/hands_rings_room.png")
const BY_DAY := preload("res://assets/world/hands_rings_day.png")
const ART := "hands_rings"
## The painter's own numbers, in the picture's pixels: the cord from post to post, how high
## it is tied, how far it sags, and how far under it a ring hangs.
const CORD := Vector2(108, 388)
const TIED := 33.0
const SAG := 5.0
const HANGS := 17.0
## A ring's middle runs from here to there, and lands so far from the peg's own at most.
const RUN := Vector2(121, 376)
const FOOT := 35.0 / PX
const PEG_Y := 160.0
const HIM := Vector2(238, 117)
const PRIZE := Vector2(134, 98)
## The rings still to throw are on this wrist.
const WRIST := Vector2(290, 104)
const SAID := Rect2(112, 60, 122, 44)
const PAGE := Rect2(39, 560, 880, 148)
const FALL_S := 0.34
const LOOK_S := 0.6
const MOVE_S := 0.34
enum { SLIDING, FALLING, LYING, OVER }
## Jory's looks: elsewhere, up at the ring, pleased for you.
enum { ASIDE, UP, GLAD }
const NOWHERE := Vector2.INF

var throws := 0
var hits := 0
## Where along the cord the wheel is (0..1), which way it's going, and where the peg stands.
var at := 0.0
var going := 1.0
var speed := 0.55
var peg_at := 0.5
var doing := LYING
## The middle of the ring in play, NOWHERE between two; which way the last one down tips; how he looks.
var ring := NOWHERE
var tips := 0
var look := ASIDE
## Where each one thrown came to lie, NOWHERE for on the peg.
var lie: Array[Vector2] = []
var score: Label
var status: Label
var _stall: Stall
var _words: Dictionary = Npcs.festival_barker()["toss"]


func _open() -> void:
	on_done = func(_grade: int) -> void: pass
	_lay(ROOM.get_size(), SAID)
	_stall = Stall.new()
	_stall.of = self
	_put_on(_stall)
	add_child(UiStyle.page(PAGE))
	var inside := PAGE.grow(-UiStyle.INSET)
	# The score and the throw's word at the reading size (PIX-672), a prize's lines of it
	# inside the page.
	score = UiStyle.strong("", UiStyle.reading(20), UiStyle.INK, inside.position)
	score.size = Vector2(210, inside.size.y)
	score.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	score.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(score)
	status = UiStyle.label("", UiStyle.reading(20), UiStyle.INK, inside.position + Vector2(226, 0))
	status.size = Vector2(inside.size.x - 226, inside.size.y)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(status)
	_new_round()


func _command(event: InputEvent) -> Callable:
	if event.is_action_pressed("interact") or event.is_action_pressed("attack"):
		return throw
	return Callable()


func _touched(_at: Vector2) -> void:
	throw()


func _keys_now() -> String:
	return "{key:interact}  throw      Esc  close"


func _going(delta: float) -> void:
	at += going * speed * delta
	if at > 1.0 or at < 0.0:
		going = -going
		at = clampf(at, 0.0, 1.0)
	if doing == SLIDING:
		ring = hung()
	_stall.queue_redraw()


## The cord under the wheel, and the middle of a ring that hangs from it.
func wheel() -> Vector2:
	var x := lerpf(RUN.x, RUN.y, at)
	var along := (x - CORD.x) / (CORD.y - CORD.x)
	return Vector2(x, TIED + SAG * 4.0 * along * (1.0 - along))


func hung() -> Vector2:
	return wheel() + Vector2(0, HANGS)


func peg() -> Vector2:
	return Vector2(lerpf(RUN.x, RUN.y, peg_at), PEG_Y)


func over_the_peg() -> bool:
	return absf(wheel().x - peg().x) <= FOOT


## The ring let go: down the peg, or off its knob and onto the boards.
func throw() -> void:
	if doing == OVER:
		_new_round()
		return
	if doing != SLIDING:
		return
	doing = FALLING
	look = UP
	Sound.play("whiff", true, 1.2, -10.0)
	var on := over_the_peg()
	var from := hung()
	var to := peg() - Vector2(0, 3 + 4 * hits)
	if not on:
		to = Vector2(peg().x + signf(from.x - peg().x) * maxf(absf(from.x - peg().x), 20.0), PEG_Y + 8 + 4 * throws)
	var way := create_tween()
	way.tween_method(func(far: float) -> void: ring = Vector2(lerpf(from.x, to.x, smoothstep(0.3, 0.78, far)), lerpf(from.y, to.y, far * far)), 0.0, 1.0, FALL_S)
	way.tween_callback(_landed.bind(on, to))


func _landed(on: bool, to: Vector2) -> void:
	doing = LYING
	ring = NOWHERE
	lie.append(NOWHERE if on else to)
	throws += 1
	hits += int(on)
	look = GLAD if on else ASIDE
	Sound.play("ring_hit" if on else "ring_miss")
	_score()
	# Each throw the ring slides quicker.
	speed += 0.25
	var rest := create_tween()
	for tip: int in [0] if still else [1, 2, 1, 2, 0]:
		rest.tween_callback(func() -> void: tips = tip)
		rest.tween_interval(0.06)
	rest.tween_interval(LOOK_S)
	if throws >= int(Town.festival("throws")):
		rest.tween_callback(_finish)
		return
	say(_words["hit" if on else "miss"][throws % 2])
	rest.tween_callback(_next.bind(randf_range(0.12, 0.88)))


## The peg moves, he looks elsewhere, and the next ring goes up from his wrist.
func _next(to: float) -> void:
	look = ASIDE
	var way := create_tween().set_parallel()
	if still:
		peg_at = to
	else:
		way.tween_property(self, "peg_at", to, MOVE_S).set_trans(Tween.TRANS_SINE)
	way.tween_method(func(far: float) -> void: ring = WRIST.lerp(hung(), far), 0.0, 1.0, MOVE_S)
	way.chain().tween_callback(func() -> void: doing = SLIDING)


func _finish() -> void:
	doing = OVER
	if hits >= int(Town.festival("hitsToWin")):
		var prize := GameState.holdings.win_ring_toss()
		Sound.play("ring_prize" if prize != "" else "ring_done")
		status.text = prize if prize != "" else Controls.say(Text.t("On the peg again! The prize is already yours this festival. Press {key:interact} to throw again."))
		if prize != "":
			status.text += Controls.say(Text.t(" Press {key:interact} to throw again."))
			say(_words["won"])
	else:
		status.text = Controls.say(Text.t("Not this time. Press {key:interact} to throw again."))
		say(_words["lost"])


func _new_round() -> void:
	throws = 0
	hits = 0
	speed = 0.55
	at = 0.0
	going = 1.0
	lie.clear()
	status.text = Text.t("Throw when the ring is over the peg. Two of three wins the prize.")
	word.text = ""
	_score()
	doing = LYING
	_next(randf_range(0.22, 0.78))


## Rings on the peg of the round's throws (PIX-665: of those thrown, a
## round opened on « 0 of 0 »).
func _score() -> void:
	score.text = Text.t("On the peg: %d of %d") % [hits, int(Town.festival("throws"))]


## The stall and he in it, the wheel, the peg and every ring, whose near half is before the
## peg and whose far half is behind it.
class Stall:
	extends Control

	var of: RingTossScreen
	var _room := RingTossScreen.ROOM if DayNight.is_dusk(GameState.world.steps) or DayNight.is_night(GameState.world.steps) else RingTossScreen.BY_DAY


	func _draw() -> void:
		draw_texture(_room, Vector2.ZERO)
		var given := of.throws + int(of.ring != NOWHERE)
		GestureScreen.piece_on(self, ART, "jory", of.look * 3 + clampi(3 - given, 0, 2), HIM)
		if not GameState.settlement.festival.get("won", false):
			GestureScreen.piece_on(self, ART, "prize", 0, PRIZE)
		var foot := of.peg()
		if of.doing == LYING and of.ring != NOWHERE:
			draw_line(foot, Vector2(WRIST.x, 118), Color("e8d8b0", 0.5))    # (and that is how it moves)
		var hangs := of.doing == SLIDING
		if hangs or of.doing == FALLING:
			draw_set_transform(Vector2(of.ring.x, PEG_Y + 1), 0.0, Vector2(1, 0.4))
			draw_circle(Vector2.ZERO, 11.0, Color(UiStyle.NIGHT, 0.35))
			draw_set_transform(Vector2.ZERO)
		GestureScreen.piece_on(self, ART, "runner", 0 if hangs else 1, of.wheel())
		for half: String in ["far", "near"]:
			var high := 0
			for i in of.lie.size():
				var last := of.tips if i == of.lie.size() - 1 else 0
				if of.lie[i] == NOWHERE:
					_ring(i, half, foot - Vector2(0, 3 + 4 * high), last)
					high += 1
				elif half == "near":
					_ring(i, "far", of.lie[i], last)
					_ring(i, "near", of.lie[i], last)
			if of.ring != NOWHERE:
				_ring(of.throws, half, of.ring, 0)
			if half == "far":
				GestureScreen.piece_on(self, ART, "peg", 0, foot)


	func _ring(i: int, half: String, middle: Vector2, tipped: int) -> void:
		GestureScreen.piece_on(self, ART, "ring_%s_%d" % [half, i % 3], tipped, middle)
