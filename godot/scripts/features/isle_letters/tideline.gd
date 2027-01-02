class_name Tideline
extends Node2D
## areas: travel
## The waves on the beach of lost letters. Each runs up the sand with a few of them on
## its foam, puts them down and goes; the next that reaches as far takes them back.
## Between two one runs down and picks them up, by walking over them. Caught with
## wet feet low on the beach, the hero loses one off the top. How far a wave goes and
## what it brings is worked out from its number: no dice, nothing saved.

## Where the water ends between two waves, in the map's pixels, and from where to where.
const LINE := 32 * 16
const FROM := 87 * 16 - 4
const TO := 107 * 16 + 12
## A wave's seconds: up, still, back, and until the next.
const UP := 1.5
const STILL := 0.35
const BACK := 2.3
const PERIOD := 5.0
## How near the hero's foot a letter is picked up, in pixels.
const PICKS := Vector2(11, 8)
## A wave this deep over the hero's foot has one back.
const DEEP := 13.0
const KINDS: Array[String] = ["plain", "sealed", "bottle", "sealed", "paper_boat", "plain", "parcel", "shoe"]
const WATER := Color("2a7a92")
const SHALLOW := Color("5fc9bd")
const LACE := Color("c6efd0")
const FOAM := Color("fbffff")
const WET := Color("7d5c60")
const PRINT := Color("5f4658")
const STEP := 2
## Seconds a footprint takes to fill, and stays.
const FILLS := 1.6
const PRINT_S := 9.0

enum { RIDES, LIES, GOES }

## The hero's world; null until they are on this map.
var world: World
var seconds := 0.0
## Letters in their arms.
var arms := 0
## On the water or the sand: {kind, x, up (pixels over LINE), is, wave, from}.
var letters: Array[Dictionary] = []
var _sprites: Array[Sprite2D] = []
var _prints: Array[Dictionary] = []
var _wave := -1
var _robbed := -1
var _stack: Sprite2D
var _told_full := false
var _last_print := Vector2.ZERO
var _left_foot := false


## How far up the sand wave `n` runs at its middle: every fourth is a big one.
static func reach(n: int) -> float:
	return 58.0 if n % 4 == 3 else 28.0 + absi(hash(n * 7 + 3)) % 15


## How much of its reach a wave has, `since` seconds after it began.
static func share(since: float) -> float:
	if since < UP:
		return 1.0 - pow(1.0 - since / UP, 2.2)
	if since < UP + STILL:
		return 1.0
	return 1.0 - smoothstep(0.0, 1.0, clampf((since - UP - STILL) / BACK, 0.0, 1.0))


## Its edge at `x`, so many pixels over LINE: bays and tongues, never a ruled line,
## and nothing at either end of the beach.
static func edge(n: int, since: float, x: float) -> float:
	var bays := 0.8 + 0.14 * sin(x * 0.019 + n * 2.1) + 0.06 * sin(x * 0.067 + n * 1.3)
	var ends := smoothstep(0.0, 84.0, minf(x - FROM, TO - x))
	return reach(n) * share(since) * bays * ends


## What wave `n` brings: where along the beach, and how far up it is put down.
static func brings(n: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var many := 3 if n % 4 == 3 else 2
	for i in many:
		var deal := absi(hash(Vector2i(n, i)))
		var x := lerpf(FROM + 44.0, TO - 44.0, (i + deal % 100 / 100.0) / many)
		out.append({"kind": KINDS[(deal / 100) % KINDS.size()], "x": x, "up": edge(n, UP, x) * (0.5 + (deal / 1000) % 40 / 100.0)})
	return out


func wave() -> int:
	return int(seconds / PERIOD)


func since() -> float:
	return fmod(seconds, PERIOD)


func _ready() -> void:
	light_mask = 0


func _process(delta: float) -> void:
	if world == null or not _near():
		return
	seconds += delta
	if wave() != _wave:
		_wave = wave()
		_robbed = -1
		_bring()
	_ride()
	if not world.player.aloft and world.player.visible:
		_walk()
	_carry()
	_place()
	queue_redraw()


## Whether the hero is where the beach can be seen.
func _near() -> bool:
	return world.map != null and world.map.id == Offing.MAP and Offing.box("letters").grow(12).has_point(Packs.cell_of(world.player.position))


func _bring() -> void:
	for one in brings(_wave):
		# Never so many that the beach is a carpet.
		if letters.size() < 9:
			letters.append(one.merged({"is": RIDES}))
	var near := 1.0 - clampf(absf(world.player.position.y - LINE) / 260.0, 0.0, 1.0)
	if near > 0.0:
		Sound.play("douse", true, 0.55, lerpf(-26.0, -15.0, near))


func _ride() -> void:
	var now := since()
	for one in letters:
		var at := edge(_wave, now, one["x"])
		match int(one["is"]):
			RIDES:
				if now >= UP or at - 3.0 >= float(one["up"]):
					one["is"] = LIES
					one["wave"] = _wave
			LIES:
				# The next wave that comes over it has it back.
				if one["wave"] != _wave and now > UP + STILL and edge(_wave, UP, one["x"]) > float(one["up"]) + 5.0:
					one["is"] = GOES
					one["from"] = one["up"]
			GOES:
				one["up"] = minf(one["up"], at - 3.0)
	letters = letters.filter(func(one: Dictionary) -> bool: return not (one["is"] == GOES and float(one["up"]) < -2.0))


## The hero on the sand: what is under their feet is theirs; their prints; the water.
func _walk() -> void:
	var foot := _foot()
	var up := LINE - foot.y
	if arms < LostLetters.WANTS:
		for one in letters:
			if absf(float(one["x"]) - foot.x) < PICKS.x and absf(_up(one) - up) < PICKS.y:
				letters.erase(one)
				_pick(foot)
				break
	elif not _told_full:
		_told_full = true
		world.messages.log_now(Text.t("Your arms are full. Constance has a scale."), func() -> bool: return arms >= LostLetters.WANTS)
	var over := edge(_wave, since(), foot.x) - up
	if over > DEEP and up > -24.0 and foot.x > FROM and foot.x < TO and since() < UP + STILL and _robbed != _wave:
		_robbed = _wave
		if arms > 0:
			arms -= 1
			_told_full = false
			letters.append({"kind": "plain", "x": foot.x + 7.0, "up": up + 4.0, "from": up, "is": GOES})
			# On the water, clear of the count over their head.
			world.fx.float_text(Text.t("The sea has one back"), foot + Vector2(0, 16), UiStyle.CREAM)
			Sound.play("whiff", true, 0.8, -8.0)
	if up > -4.0 and up < 70.0 and foot.distance_to(_last_print) > 8.0 and foot.x > FROM and foot.x < TO and over < 0.0:
		_left_foot = not _left_foot
		var way := (foot - _last_print).normalized()
		_last_print = foot
		_prints.append({"at": (foot + way.orthogonal() * (2.5 if _left_foot else -2.5)).round(), "born": seconds, "tall": absf(way.y) > absf(way.x)})
		if _prints.size() > 40:
			_prints.pop_front()


func _foot() -> Vector2:
	return world.player.position + Vector2(0, 5)


func _pick(foot: Vector2) -> void:
	arms += 1
	Sound.play("ui_page" if arms < LostLetters.WANTS else "pickup")
	world.fx.float_text("%d/%d" % [arms, LostLetters.WANTS], foot - Vector2(0, 40), UiStyle.CREAM)


## All six handed over, or left behind with the isle.
func empty() -> void:
	arms = 0
	_told_full = false


func _exit_tree() -> void:
	if is_instance_valid(_stack):
		_stack.queue_free()


## The pile in the hero's arms, hidden by their back when they walk away from us.
func _carry() -> void:
	if world.player.aloft:
		empty()
	if not is_instance_valid(_stack):
		_stack = Sprite2D.new()
		_stack.centered = false
		world.player.add_child(_stack)
	_stack.visible = arms > 0 and world.player.visible and world.player.facing.y > -0.5
	if _stack.visible:
		_stack.modulate = _lit(Color.WHITE, _pale())
		var art := "stack_%d" % mini(arms, 6)
		_stack.texture = WorldArt.texture(IsleLettersLayer.FAMILY, art)
		_stack.offset = -WorldArt.foot(IsleLettersLayer.FAMILY, art)
		_stack.position = Vector2(signf(world.player.facing.x) * 5.0 if absf(world.player.facing.x) > 0.5 else 0.0, 1.0)


## Where a letter is now: riding, it keeps by the edge until it is put down.
func _up(one: Dictionary) -> float:
	return minf(one["up"], edge(_wave, since(), one["x"]) - 3.0) if one["is"] == RIDES else float(one["up"])


## Paper and foam keep some light of their own once the lamps are lit.
func _pale() -> float:
	return 2.0 if Weather.lamps_lit(world.map, GameState.world.steps) else 1.0


static func _lit(ink: Color, by: float, alpha := 1.0) -> Color:
	return Color(ink.r * by, ink.g * by, ink.b * by, alpha)


func _place() -> void:
	while _sprites.size() < letters.size():
		var sprite := Sprite2D.new()
		sprite.centered = false
		add_child(sprite)
		_sprites.append(sprite)
	var calm: bool = GameState.settings.reduce_motion
	for i in _sprites.size():
		var sprite := _sprites[i]
		sprite.visible = i < letters.size()
		if not sprite.visible:
			continue
		var one := letters[i]
		var afloat: bool = one["is"] != LIES or edge(_wave, since(), one["x"]) > _up(one) + 2.0
		var art: String = one["kind"] + ("_wet" if afloat else "")
		sprite.texture = WorldArt.texture(IsleLettersLayer.FAMILY, art)
		sprite.offset = -WorldArt.foot(IsleLettersLayer.FAMILY, art)
		var bob := 0.0 if calm or not afloat else roundf(sin(seconds * 4.0 + i * 2.0))
		sprite.position = Vector2(one["x"], LINE - _up(one) + bob).round()
		sprite.modulate = _lit(Color.WHITE, _pale())
		sprite.modulate.a = clampf((_up(one) + 4.0) / 10.0, 0.0, 1.0)


# --- Drawn: a pixel at a time, in the sea's own inks ------------------------------

func _draw() -> void:
	if world == null:
		return
	var n := wave()
	var now := since()
	# The sand the last one wetted, drying.
	for x in range(FROM, TO, STEP):
		var last := edge(n - 1, UP, x) if n > 0 else 0.0
		var high := maxf(last * (1.0 if now < UP else 0.0), edge(n, UP, x) if now > UP else 0.0)
		var dries := clampf((now + PERIOD - UP) / PERIOD, 0.0, 1.0) if now < UP else (now - UP) / PERIOD
		if high > 1.0:
			draw_rect(Rect2(x, LINE - roundf(high), STEP, roundf(high) + 2.0), Color(WET, 0.3 * (1.0 - dries * 0.7)))
	for one in _prints:
		_print(one, n, now)
	var pale := _pale()
	for x in range(FROM, TO, STEP):
		_column(x, n, now, pale)


func _print(one: Dictionary, n: int, now: float) -> void:
	var at: Vector2 = one["at"]
	var age := seconds - float(one["born"])
	if age > PRINT_S or edge(n, now, at.x) > LINE - at.y:
		one["born"] = -99.0
		return
	var size := Vector2(2, 4) if one["tall"] else Vector2(4, 2)
	var fades := 1.0 - smoothstep(PRINT_S * 0.7, PRINT_S, age)
	draw_rect(Rect2(at - size / 2.0, size), Color(PRINT, 0.55 * fades))
	# Water comes up in it, and the sky with the water.
	var fills := clampf((age - 0.4) / FILLS, 0.0, 1.0)
	if fills > 0.0:
		draw_rect(Rect2(at - size / 2.0 + Vector2(0, 1), size - Vector2(0, 1)), Color(LACE, 0.75 * fills * fades))


## The deeper water's own edge, loose behind the foam.
static func rag_in(x: int, n: int) -> float:
	return roundf(3.0 * sin(x * 0.05 + n) + 1.5 * sin(x * 0.17))


func _column(x: int, n: int, now: float, pale: float) -> void:
	var high := roundf(edge(n, now, x))
	if high < 1.0:
		return
	var back := now > UP + STILL
	var top := LINE - high
	draw_rect(Rect2(x, top, STEP, high + 2.0), _lit(SHALLOW, sqrt(pale), 0.74))
	draw_rect(Rect2(x, LINE + 2.0, STEP, 3), _lit(SHALLOW, sqrt(pale), 0.3))
	if high > 14.0:
		draw_rect(Rect2(x, top + 12.0 + rag_in(x, n), STEP, high - 10.0 - rag_in(x, n)), Color(WATER, 0.34))
	var rag := absi(hash(Vector2i(x / 4, n))) % 10
	# The edge: thick and white going up, a thread coming back.
	if not back:
		draw_rect(Rect2(x, top - 1.0, STEP, 3.0 + rag % 2), _lit(FOAM, pale))
		draw_rect(Rect2(x, top + 2.0 + rag % 2, STEP, 1 + rag % 3), _lit(LACE, pale, 0.8))
	elif rag < 8:
		draw_rect(Rect2(x, top, STEP, 1), _lit(FOAM, pale, 0.9))
	# Lace behind it, two broken lines that lag as it goes.
	for k in 2:
		var lag := (10.0 + k * 12.0) * (1.0 if not back else 1.5) + 2.0 * sin(x * 0.09 + k * 2.0 + n)
		if high > lag + 2.0 and absi(hash(Vector2i(x / 6, n * 3 + k))) % 10 < 6 - k * 2:
			draw_rect(Rect2(x, roundf(top + lag), STEP, 1), _lit(LACE, pale, 0.8 - k * 0.25))
