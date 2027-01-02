class_name BowlsGame
extends Node2D
## areas: travel town
## A game of bowls under way on its ground: whose turn it is, the chalk mark the hero
## moves and the arm they swing (the longer held, the higher, and down again), the balls
## as they fly and roll, the pig when it has had enough, the others' throws, and their
## cheating, which E catches while it lasts. Bowls has the rules, BowlsGround the place.
## Nothing of it is kept: left in the middle, it was never played.

enum { ASKS, WAITS, ROLLS, CHEATS, MOVES, COUNTS, DONE }
enum { COUGHED = -3, SEEN = -2, QUIET = -1 }

## Where each throws from, on the ground: the hero, the partner, the other side.
const SPOT := Vector2(18.0, 42.0)
const MATE := Vector2(18.0, 72.0)
const RIVAL := Vector2(18.0, 10.0)
## A swing of the arm, from low to high (and as long back down), in seconds.
const SWING := 0.95
## The mark's pace, and how far a hand strays from it by the ground's far end.
const MARKS := 104.0
const STRAY := 5.0
const THINKS := 1.1
const CHEATING := 1.9
## Whose island it is, and who has the last word on it.
const CAPTAIN := {"id": "pirate_agatha"}
const PIG_PACE := 26.0
## What one scratches in the shell with a stick, and theirs.
const CHALK := Color(0.36, 0.2, 0.2, 0.95)
const THEIRS := Color(0.72, 0.25, 0.14, 0.95)

var ground: BowlsGround
var world: World
var against := {}
var mate := {}
var bowls: Bowls
var phase := WAITS
## Where the hero would have it come down, and how long they have held it (-1: not).
var mark := Vector2(150, 40)
var held := -1.0
## The harness: every throw of the hero's made for them.
var plays_itself := false
var dice := RandomNumberGenerator.new()
## How often the other side cheats, of the times it may.
var sly := 0.45
var _left := 0.0
var _then := Callable()
var _shown: Array[Node2D] = []
var _cheat := {}
## The cough: the seconds until it, or QUIET, COUGHED, SEEN.
var _jolt := float(QUIET)
var _pig_to := Vector2.ZERO
var _asked_out := 0.0
var _after_pig := Callable()
var _rolled := 0.0
var _ends := 0
var _guest: Npc = null
var _waits_for: Npc = null


func _ready() -> void:
	dice.randomize()
	# After the world's: E is the game's now, and no cap says otherwise.
	process_priority = 100
	mate = Text.doc(BowlsGround.ART)["partner"] if ground.rows.size() > 3 else {}
	bowls.met.connect(_heard)
	bowls.new_end(ground.bed)
	ground.score = bowls.score
	ground.slate.queue_redraw()
	# Theirs for the length of the game: no walk, no screen, no blow.
	world.player.face(Vector2.RIGHT)
	_hold_still.call_deferred()
	create_tween().tween_property(world.player, "position", ground.position + SPOT + Vector2(-4, -6), 0.45)
	_come(against, RIVAL)
	_come(mate, MATE)
	var middle := ground.position + ground.size() / 2.0
	world.camera_rig.ahead = middle - (ground.position + SPOT)
	world.messages.log_here(Controls.say(Text.t("Move the mark, hold {key:interact}, let go: early it rolls, late it drops.")))
	_wait(1.2, _begins)


## Once whoever had to come is there.
func _begins() -> void:
	_late += 1
	if _waits_for != null and is_instance_valid(_waits_for) and _waits_for.cell != _waits_for.gather_at and _late < 12:
		if _late == 2:
			_says(against, Text.t("Coming! Coming!"))
		_wait(0.7, _begins)
		return
	_next()


var _late := 0


## Once they are drawn turned to the ground.
func _hold_still() -> void:
	for _frame in 2:
		await get_tree().process_frame
	if is_inside_tree():
		world.player.process_mode = Node.PROCESS_MODE_DISABLED
		world.player.velocity = Vector2.ZERO


func _exit_tree() -> void:
	if is_instance_valid(world) and is_instance_valid(world.player):
		world.player.process_mode = Node.PROCESS_MODE_INHERIT
		world.camera_rig.ahead = Vector2.ZERO
		for row: Dictionary in [against, mate]:
			var who := _npc(row)
			if who != null and who != _guest:
				who.gather_at = Npc.NOWHERE
				if who.cell != who.home:
					who.head_back()
		if _guest != null and is_instance_valid(_guest):
			# Off the way they came, and gone once out of sight.
			_guest.gather_at = Packs.cell_of(ground.position) + Vector2i(-COMES, -1)
			_guest.get_tree().create_timer(9.0, false).timeout.connect(_guest.queue_free)


## Left in the middle, or over.
func leave() -> void:
	phase = DONE
	ground.bed = bowls.pig
	queue_free()
	# Played out, it stays on the slate until the next.
	if bowls.won_by() < 0:
		ground.score = [0, 0]
	ground.over()


# --- Those who play --------------------------------------------------------------

func _npc(row: Dictionary) -> Npc:
	for node in get_tree().get_nodes_in_group("npcs") if is_inside_tree() and not row.is_empty() else []:
		if (node as Npc).data.get("id", "") == row.get("id", "nobody"):
			return node as Npc
	return null


## `row`'s player to their place: from where they stand; at home, from round the corner,
## wherever the day had them.
func _come(row: Dictionary, to: Vector2) -> void:
	var who := _npc(row)
	var place := Packs.cell_of(ground.position + to)
	if row.is_empty() or (who != null and who.cell.distance_to(place) < COMES * 2):
		if who != null:
			who.gather_at = place
		return
	var corner := world.player_cell + Vector2i.LEFT * COMES
	while not world.map.is_walkable(corner) or world.map.covered.has(corner):
		corner += Vector2i.UP
	if who == null:
		who = world.folk.walk_in(Npcs.by_id(row["id"], []).merged({"x": corner.x, "y": corner.y, "wander": false}, true))
		_guest = who
	else:
		who.place_at(corner)
	who.gather_at = place
	_waits_for = who


const COMES := 15


var _said: Label


## `words` over the head of who plays `row`, the last that were said taken back: they stand
## too near each other to speak at once.
func _says(row: Dictionary, words: String) -> void:
	var who := _npc(row)
	if words != "" and who != null:
		if is_instance_valid(_said):
			_said.queue_free()
		_said = world.fx.say(words, Vector2(clampf(who.position.x, ground.position.x + 40.0, INF), who.position.y - 34.0))


func _one_of(lines: Array) -> String:
	return lines[dice.randi() % lines.size()]


# --- Turn by turn ------------------------------------------------------------------

func _wait(seconds: float, then: Callable) -> void:
	phase = WAITS
	_left = seconds
	_then = then


func _next() -> void:
	ground.chalk.queue_redraw()
	var side := bowls.turn()
	if side < 0:
		_measure()
	elif side == Bowls.OURS and (bowls.left(side) > 1 or mate.is_empty()):
		if plays_itself:
			_jolt = COUGHED if against["cheat"] == "cough" and dice.randf() < sly else QUIET
			_wait(0.3, _throws.bind({"high": 0.5, "sure": 14, "shoots": 0.0}, side, SPOT))
			return
		phase = ASKS
		held = -1.0
		_jolt = QUIET
		mark = mark.clamp(_least(), _most())
	else:
		_wait(THINKS, _throws.bind(against if side == Bowls.THEIRS else mate, side, RIVAL if side == Bowls.THEIRS else MATE))


func _throws(row: Dictionary, side: int, from: Vector2) -> void:
	var how := bowls.aim(row, side, from, Vector3(dice.randf_range(-1, 1), dice.randf_range(-1, 1), dice.randf()))
	_off(side, from, how["down"], how["high"])
	var who := _npc(row)
	if who != null:
		who.hold_out(Vector2i.RIGHT)


## The hero's: to `down` of the ground, so `high`, their hand straying a little.
func throw_to(down: Vector2, high: float) -> void:
	var far := SPOT.distance_to(down) / ground.size().x
	var stray := Vector2(dice.randf_range(-1, 1), dice.randf_range(-1, 1)) * STRAY * far
	world.player.drawing.hold_out("reach")
	_off(Bowls.OURS, SPOT, down + stray, high)


func _off(side: int, from: Vector2, down: Vector2, high: float) -> void:
	bowls.throw(side, from, down, high)
	var ball := Node2D.new()
	var shade := Node2D.new()
	shade.draw.connect(func() -> void:
		shade.draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
		shade.draw_circle(Vector2.ZERO, 5.0, Color(0.16, 0.1, 0.2, 0.34)))
	ball.add_child(shade)
	var moving := AnimatedSprite2D.new()
	moving.sprite_frames = WorldArt.frames(BowlsGround.ART, "ball_ours" if side == Bowls.OURS else "ball_theirs", 12.0)
	moving.centered = false
	moving.offset = -WorldArt.foot(BowlsGround.ART, "ball_ours") + Vector2(0, 2)
	ball.add_child(moving)
	ball.position = from
	add_child(ball)
	_shown.append(ball)
	_rolled = 0.0
	phase = ROLLS
	ground.chalk.queue_redraw()
	Sound.play("whiff", true, 0.8, -6.0)


func _still() -> void:
	var seen := _jolt == SEEN
	_jolt = QUIET
	if seen:
		_fined(_still)
		return
	var last := bowls.balls[-1]
	var side: int = last["side"]
	var close := bowls.away(last) < 12.0
	ground.chalk.queue_redraw()
	if side == Bowls.THEIRS:
		_says(against, _one_of(against["says"]["good" if close else "bad"]))
	elif bowls.left(side) == 0 and not mate.is_empty():
		_says(mate, _one_of(mate["says"]["good" if close else "bad"]))
	if last.get("woke", false) and dice.randf() < 0.6:
		_gets_up(_cheats)
	else:
		_cheats()


# --- The pig ------------------------------------------------------------------------

## It gets up, goes and lies down elsewhere. Nobody may say a thing.
func _gets_up(then: Callable) -> void:
	_after_pig = then
	_pig_to = bowls.bed(Vector2(dice.randf(), dice.randf()))
	phase = MOVES
	Sound.play("animal_pig", true)
	ground.chalk.queue_redraw()


func _walks(delta: float) -> void:
	var way := "right" if _pig_to.x > bowls.pig.x else "left"
	if ground.pig.animation != "walk_" + way:
		ground.pig.play("walk_" + way)
	bowls.pig = bowls.pig.move_toward(_pig_to, PIG_PACE * delta)
	for ball in bowls.balls:
		var off: Vector2 = ball["at"] - bowls.pig
		if off.length() < Bowls.PIG + Bowls.HALF:
			# A snout's push, no more.
			ball["at"] = bowls.pig + off.normalized() * (Bowls.PIG + Bowls.HALF)
	ground.pig.position = bowls.pig
	if bowls.pig == _pig_to:
		ground.pig.play("sleep_" + way)
		ground.bed = bowls.pig
		_says(against, _one_of(Text.doc(BowlsGround.ART)["hushed"]))
		var then := _after_pig
		_wait(0.9, then)


# --- Their little ways -----------------------------------------------------------

## With the point lost to them, a foot moves our ball, or a string theirs.
func _cheats() -> void:
	var kind: String = against["cheat"]
	var tries := bowls.holds() == Bowls.OURS and bowls.left(Bowls.OURS) + bowls.left(Bowls.THEIRS) > 0 and dice.randf() < sly
	if not tries or kind not in ["foot", "string"] or bowls.best(Bowls.OURS if kind == "foot" else Bowls.THEIRS).is_empty():
		_wait(0.5, _next)
		return
	var ball := bowls.best(Bowls.OURS if kind == "foot" else Bowls.THEIRS)
	var way := ((ball["at"] as Vector2) - bowls.pig).normalized() * (1.0 if kind == "foot" else -1.0)
	_cheat = {"kind": kind, "ball": ball, "from": ball["at"], "to": (ball["at"] as Vector2) + way * 20.0}
	_sly()


func _sly() -> void:
	phase = CHEATS
	_left = CHEATING
	ground.squawk(against["cry"])
	_quick()


## Until somebody was caught once: what to do about it.
func _quick() -> void:
	if not GameState.has_seen("bowls:caught"):
		world.messages.log_here(Controls.say(Text.t("Somebody is cheating. {key:interact}, quick!")))


## Whether E would catch them: while a foot, a string or a ruler is at it, and while the ball
## a cough spoilt still rolls.
func at_it() -> bool:
	return phase == CHEATS or (phase == ROLLS and _jolt == COUGHED)


## Seen. The parrot has it at once, whoever did it has an answer, and the captain has the
## last word.
func caught() -> void:
	GameState.mark_seen("bowls:caught")
	Sound.play("ring_done", false, 1.0, -4.0)
	ground.squawk(Text.doc(BowlsGround.ART)["seen"]["cry"])
	_says(against, against["says"]["caught"])
	if phase == ROLLS:
		_jolt = SEEN
		return
	var then := _counts.bind(-1) if _cheat["kind"] == "ruler" else _next
	_cheat["ball"]["at"] = _cheat["from"]
	_cheat = {}
	_wait(1.7, _fined.bind(then))


## It costs them a ball, which rolls back to where they stand.
func _fined(then: Callable) -> void:
	var at := bowls.fine(Bowls.THEIRS)
	if at >= 0:
		var ball := _shown[at]
		_shown.remove_at(at)
		(ball.get_child(1) as AnimatedSprite2D).play()
		var rolls := ball.create_tween()
		rolls.tween_property(ball, "position", RIVAL, 0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		rolls.tween_callback(ball.queue_free)
	ground.chalk.queue_redraw()
	Sound.play("hit_blocked", true, 0.9, -8.0)
	var hers := _npc(CAPTAIN) != null
	_says(CAPTAIN if hers else against, Text.doc(BowlsGround.ART)["seen"]["captain" if hers else "home"])
	_wait(2.0, then)


func _gets_away() -> void:
	var ruler: bool = _cheat["kind"] == "ruler"
	_cheat = {}
	if ruler:
		_counts(Bowls.THEIRS)
	else:
		_next()


# --- The count ------------------------------------------------------------------------

func _measure() -> void:
	var ours := bowls.best(Bowls.OURS)
	var theirs := bowls.best(Bowls.THEIRS)
	if against["cheat"] == "ruler" and bowls.holds() == Bowls.OURS and bowls.away(theirs) - bowls.away(ours) < 11.0:
		_cheat = {"kind": "ruler", "ball": theirs, "from": theirs["at"], "to": theirs["at"]}
		_says(against, Text.t("Closer. I'll measure. Nobody look."))
		_sly()
		return
	_wait(0.7, _counts.bind(-1))


func _counts(side: int) -> void:
	var was := bowls.score.duplicate()
	var won := bowls.count(side)
	_ends += 1
	ground.score = bowls.score
	ground.slate.queue_redraw()
	world.fx.float_text("+%d" % (bowls.score[won] - int(was[won])), ground.position + bowls.pig + Vector2(0, -24), Color("bcd9f2") if won == Bowls.OURS else Color("f0b08a"), true)
	Sound.play("ring_done" if won == Bowls.OURS else "hit_blocked", true, 1.0, -4.0)
	phase = COUNTS
	_left = 1.9


func _new_end() -> void:
	for ball in _shown:
		ball.queue_free()
	_shown = []
	if bowls.won_by() >= 0:
		_finishes()
		return
	bowls.new_end(bowls.pig)
	ground.chalk.queue_redraw()
	if dice.randf() < 0.5:
		_gets_up(_next)
	else:
		_next()


## Over: the doubloon, the cup the first time, and a word.
func _finishes() -> void:
	var won := bowls.won_by() == Bowls.OURS
	GameState.mark_seen("bowls:played")
	var name_of := ground.name_of(against["id"])
	var said: String = against["says"]["won" if won else "lost"]
	if won:
		var gold := GameState.pack.earn(BowlsGround.STAKE)
		Sound.play("ring_prize")
		if int(against["cup"]) >= 0 and not GameState.has_seen("bowls:won:" + against["id"]):
			GameState.mark_seen("bowls:won:" + against["id"])
			world.messages.flash(Text.t("%s, beaten: %d gold, and their cup goes on the shelf.") % [name_of, gold])
		else:
			world.messages.flash(Text.t("%s, beaten: %d gold.") % [name_of, gold])
	else:
		GameState.pack.gold -= mini(BowlsGround.STAKE, GameState.pack.gold)
		Sound.play("coin_gain", true, 0.8)
		world.messages.flash(Text.t("%s wins, and has your doubloon.") % name_of)
	GameState.pack_changed()
	GameState.save_now()
	_says(against, said)
	leave()


# --- Each frame ------------------------------------------------------------------------

func _process(delta: float) -> void:
	_asked_out -= delta
	match phase:
		ASKS:
			_aims(delta)
		WAITS, COUNTS:
			_left -= delta
			if _left <= 0.0:
				if phase == COUNTS:
					_new_end()
				else:
					_then.call()
		ROLLS:
			bowls.step(delta)
			_rolled += delta
			if bowls.still() or _rolled > 9.0:
				_still()
		MOVES:
			_walks(delta)
		CHEATS:
			_left -= delta
			if _cheat["kind"] != "ruler":
				_cheat["ball"]["at"] = (_cheat["from"] as Vector2).lerp(_cheat["to"], 1.0 - maxf(_left, 0.0) / CHEATING)
			ground.chalk.queue_redraw()
			if _left <= 0.0:
				_gets_away()
	_draw_balls()
	world.interaction.prompt.prompt_label.visible = false


func _draw_balls() -> void:
	for i in mini(_shown.size(), bowls.balls.size()):
		var ball := bowls.balls[i]
		_shown[i].position = ball["at"]
		var moving := _shown[i].get_child(1) as AnimatedSprite2D
		moving.position.y = -roundf(ball["z"])
		var pace := (ball["v"] as Vector2).length()
		if pace > 4.0:
			moving.play()
			moving.speed_scale = pace / 60.0 * (1.0 if ball["v"].x >= 0.0 else -1.0)
		else:
			moving.pause()


func _aims(delta: float) -> void:
	var push := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	mark = (mark + push * MARKS * (0.45 if held >= 0.0 else 1.0) * delta).clamp(_least(), _most())
	if held >= 0.0:
		held += delta
		# The cough: heard coming, and then the hand jumps.
		if against["cheat"] == "cough":
			if _jolt < 0.0 and held - delta <= 0.0 and dice.randf() < sly:
				_jolt = 0.6
				_says(against, Text.t("Ah... ah..."))
				ground.squawk(against["cry"])
			elif _jolt > 0.0:
				_jolt -= delta
				if _jolt <= 0.0:
					_jolt = COUGHED
					_quick()
					_says(against, Text.t("AHEM!"))
					mark = (mark + Vector2(dice.randf_range(-26, 26), dice.randf_range(-20, 20))).clamp(_least(), _most())
					world.camera_rig.shake(1.0, 0.15)
	ground.chalk.queue_redraw()


func _least() -> Vector2:
	return Vector2(SPOT.x + Bowls.NEAREST, Bowls.EDGE + Bowls.HALF)


func _most() -> Vector2:
	return ground.size() - Vector2.ONE * (Bowls.EDGE + Bowls.HALF)


## How high the arm is now, 0 to 1.
func high() -> float:
	return pingpong(maxf(held, 0.0) / SWING, 1.0)


## The game has every key while it lasts, before the world's.
func _input(event: InputEvent) -> void:
	if phase == DONE or Screen.holds() > 0:
		return
	var moved := event as InputEventMouseMotion
	if moved != null:
		if phase == ASKS and moved.relative.length() > 0.5:
			mark = (get_global_mouse_position() - ground.position).clamp(_least(), _most())
		return
	var click := event as InputEventMouseButton
	if not (event is InputEventKey or event is InputEventJoypadButton or click != null):
		return
	var hand := event.is_action("interact") or event.is_action("attack") or event.is_action("ui_accept") or (click != null and click.button_index == MOUSE_BUTTON_LEFT)
	if hand and event.is_pressed() and not event.is_echo():
		if phase == ASKS and held < 0.0:
			held = 0.0
		elif at_it():
			caught()
	elif hand and not event.is_pressed() and phase == ASKS and held >= 0.0:
		var up := high()
		held = -1.0
		throw_to(mark, up)
	elif event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu"):
		if _asked_out > 0.0:
			leave()
		else:
			_asked_out = 3.0
			world.messages.log_here(Text.t("Once more to leave the game as it stands."))
	# Released, a key goes on to whoever polls it.
	if event.is_pressed():
		get_viewport().set_input_as_handled()


func asked(tree: SceneTree) -> void:
	while is_instance_valid(self) and phase != ASKS and phase != DONE:
		await tree.physics_frame


# --- Heard, and the chalk ---------------------------------------------------------------

func _heard(what: String, where: Vector2, hard: float) -> void:
	match what:
		"thud":
			Sound.play("cheese_thud", true, 1.1 - hard * 0.3, -14.0 + hard * 12.0)
			world.camera_rig.shake(0.6 + hard * 1.2, 0.12)
			_dust(where, 3 + roundi(hard * 7.0))
		"clack":
			if hard > 0.06:
				Sound.play("hit_blocked", true, 1.25, -14.0 + hard * 12.0)
				_dust(where, 3)
		"pig":
			bowls.balls[-1]["woke"] = hard > 0.25
			Sound.play("animal_pig", true, 1.0, -6.0)
		"wood":
			Sound.play("hit_blunt", true, 1.1, -12.0 + hard * 6.0)


func _dust(where: Vector2, many: int) -> void:
	var puff := CPUParticles2D.new()
	puff.position = where
	puff.one_shot = true
	puff.explosiveness = 0.95
	puff.amount = many
	puff.lifetime = 0.5
	puff.direction = Vector2.UP
	puff.spread = 75.0
	puff.initial_velocity_min = 12.0
	puff.initial_velocity_max = 34.0
	puff.gravity = Vector2(0, 50)
	puff.scale_amount_min = 1.0
	puff.scale_amount_max = 2.0
	puff.color = Color("f6e3b4")
	puff.finished.connect(puff.queue_free)
	add_child(puff)
	puff.emitting = true


## On the shell, in chalk: the ring round the ball that has the point; and for a throw,
## the mark, the way the ball will fly and how far it runs on.
func draw_chalk(on: Node2D) -> void:
	if phase != MOVES and phase != ROLLS and bowls.holds() >= 0:
		var ball := bowls.best(bowls.holds())
		on.draw_arc(ball["at"], 9.0, 0.0, TAU, 20, CHALK if ball["side"] == Bowls.OURS else THEIRS, 1.0)
		if phase == COUNTS or phase == CHEATS:
			on.draw_dashed_line(bowls.pig, ball["at"], CHALK, 1.0, 3.0)
	if phase == CHEATS and _cheat["kind"] == "string":
		on.draw_line(_cheat["ball"]["at"], RIVAL, Color(0.97, 0.94, 0.86, 0.9), 1.0)
	if phase != ASKS:
		return
	on.draw_line(mark - Vector2(4, 4), mark + Vector2(4, 4), CHALK, 1.0)
	on.draw_line(mark - Vector2(4, -4), mark + Vector2(4, -4), CHALK, 1.0)
	var up := high()
	var rise := Bowls.GRAVITY * Bowls.flight(up) * Bowls.flight(up) / 8.0
	for i in range(1, 14):
		var f := i / 14.0
		var dot := SPOT.lerp(mark, f) - Vector2(0, 4.0 * rise * f * (1.0 - f))
		on.draw_rect(Rect2(dot.round(), Vector2(2, 2)), Color(CHALK, 0.95 if held >= 0.0 else 0.6))
	var on_by := (mark - SPOT).normalized() * Bowls.runs(SPOT.distance_to(mark), up)
	on.draw_dashed_line(mark, mark + on_by, Color(CHALK, 0.9 if held >= 0.0 else 0.5), 1.0, 3.0)
	on.draw_arc(mark + on_by, 4.0, 0.0, TAU, 12, Color(CHALK, 0.9 if held >= 0.0 else 0.5), 1.0)
