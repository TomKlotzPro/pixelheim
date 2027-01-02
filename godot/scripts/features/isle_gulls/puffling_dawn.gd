class_name PufflingDawn
extends Screen
## areas: travel night story
## The morning on the cliff: the box at the hero's feet, Signe beside them, and the sun
## coming up out of the sea by as much as each young one that goes (Pufflings.fly). E
## throws the next. They all fall first; on the wind they open high and climb, off it
## they skim the water, and go all the same. The pictures are isle_gulls_dawn.py's,
## laid one over the next; all that moves is drawn here, in their own pixels.

const DRAWN := "res://assets/world/isle_gulls_dawn/%s.png"
const SCALE := 3.0
const SIZE := Vector2(440, 248)
const LINE := 146.0
const SUN := Vector2(318, 146)
const SUN_R := 17
## Where the hero and Signe stand, and the hands one is let go from.
const HERO := Vector2(139, 105)
const SIGNE := Vector2(100, 104)
const BOX := Vector2(120, 104)
const HANDS := Vector2(150, 88)
## Where the surf is, where one opens its wings, off the wind and on it, and where
## they gather over the sea.
const WATER := 221.0
const OPENS := 207.0
const OPENS_HIGH := 168.0
const FAR := Vector2(290, 92)
## Pixels a second each second, the throw, and the seconds from wings to far away.
const FALLS := 190.0
const THROW := Vector2(44, -58)
const GLIDES := 6.5
## The wind's own round, in seconds, and how much of it must blow to lift one.
const GUST := 4.4
const LIFTS := 0.55
const AGAIN := 1.0
const ENDS := 6.0
const SKY_S := 2.6

enum { IN_HAND, FALLING, FLYING, HOME }

var world: World
var on_done := Callable()
## Those thrown: {at, speed, since, state, high, from, wet, far}.
var flown: Array[Dictionary] = []
var many := 0
## Whether the last of them will come back.
var stays := false
var _time := 0.0
var _light := 0.0
var _last := -9.0
var _ends := -1.0
var _said_wet := false
var _out := 0.0
var _art := Node2D.new()
var _words: Label
var _plate: PanelContainer
var _keys: HBoxContainer
var _cover: ColorRect
var _pictures := {}
var _hero: Texture2D
var _signe: Texture2D
var _drops: Array[Dictionary] = []


func _open() -> void:
	layer = 6
	dim()
	many = Pufflings.boxed(GameState).size()
	stays = Pufflings.stays_now(GameState)
	for name_: String in ["sky_0", "sky_1", "sky_2", "sky_3", "sea_0", "sea_1", "sea_2", "sea_3", "rock_0", "rock_1", "stack_0", "stack_1", "young"]:
		_pictures[name_] = load(DRAWN % name_)
	_hero = HeroArt.texture(GameState.upkeep.hero_clad())
	_signe = load("res://assets/world/folk/signe.png")
	var frame := Control.new()
	frame.size = Touch.DESIGN
	frame.clip_contents = true
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(frame)
	_art.scale = Vector2.ONE * SCALE
	_art.position = (Touch.DESIGN - SIZE * SCALE) / 2.0
	_art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_art.draw.connect(_paint)
	frame.add_child(_art)
	_plate = PanelContainer.new()
	_plate.add_theme_stylebox_override("panel", UiStyle.plate(18))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	_words = UiStyle.plate_text("")
	row.add_child(_words)
	_keys = UiStyle.keys("{key:interact}")
	row.add_child(_keys)
	_plate.add_child(row)
	add_child(_plate)
	_cover = ColorRect.new()
	_cover.color = Color(0.03, 0.03, 0.08)
	_cover.size = Touch.DESIGN
	_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_cover)
	Sound.play_theme("dawn")
	_say("0")


func _eases_in() -> bool:
	return false


func _is_scene() -> bool:
	return true


func _say(which: String) -> void:
	var said: Dictionary = Text.doc("tale_isle_gulls")["dawn"]
	if said.has(which):
		_words.text = said[which]
	_keys.visible = flown.size() < many
	_plate.reset_size()
	# Below the water line, where one that touched it swims off.
	_plate.position = Vector2(roundf((Touch.DESIGN.x - _plate.get_combined_minimum_size().x) / 2.0), 662)


func _command(event: InputEvent) -> Callable:
	var click := event as InputEventMouseButton
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or event.is_action_pressed("attack") or (click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT):
		return throw
	return Callable()


## Esc: the rest go together, and the morning with them.
func close() -> void:
	if _out > 0.0:
		return
	_out = 0.001


func _gone() -> void:
	Sound.end_theme()
	var mine := Pufflings.fly(GameState)
	super.close()
	if on_done.is_valid():
		on_done.call(mine)


## The wind now, 0 to 1: it comes and goes, and one can see it come.
func wind() -> float:
	return pow(0.5 - 0.5 * cos(_time / GUST * TAU), 1.6)


func throw() -> void:
	if flown.size() >= many:
		# E skips the end, though not the one who is coming back.
		if _ends > ENDS * 0.5 and not flown.any(func(one: Dictionary) -> bool: return one["back"] and one["state"] != HOME):
			close()
		return
	if _time - _last < AGAIN or _time < 1.2:
		return
	_last = _time
	var high := wind() > LIFTS
	var back := stays and flown.size() == many - 1
	flown.append({"at": HANDS, "speed": THROW * (1.25 if high else 1.0), "since": 0.0, "state": FALLING, "high": high, "wet": false, "back": back,
			"far": FAR + Vector2(sin(flown.size() * 2.4) * 46.0, cos(flown.size() * 1.7) * 20.0)})
	Sound.play("whiff", true, 1.3, -6.0)
	_say(str(flown.size()))
	if flown.size() == many:
		_ends = 0.0


func _process(delta: float) -> void:
	_time += delta
	_cover.color.a = maxf(0.0, 1.0 - _time / 1.1) if _out == 0.0 else minf(1.0, _out / 0.9)
	if _out > 0.0:
		_out += delta
		if _out > 1.0:
			set_process(false)
			_gone()
			return
	_light = move_toward(_light, 3.0 * flown.size() / maxf(1.0, many), delta / SKY_S)
	for one in flown:
		_fly(one, delta)
	for drop in _drops:
		drop["at"] += drop["speed"] * delta
		drop["speed"] += Vector2(0, 160) * delta
	_drops = _drops.filter(func(drop: Dictionary) -> bool: return (drop["at"] as Vector2).y < WATER + 2.0)
	if _ends >= 0.0:
		_ends += delta
		if _ends > ENDS + (7.0 if stays else 0.0):
			close()
	_art.queue_redraw()


func _fly(one: Dictionary, delta: float) -> void:
	one["since"] += delta
	match int(one["state"]):
		FALLING:
			one["speed"] += Vector2(-6, FALLS) * delta
			one["at"] += one["speed"] * delta
			if (one["at"] as Vector2).y >= (OPENS_HIGH if one["high"] else OPENS):
				one["state"] = FLYING
				one["since"] = 0.0
				one["from"] = one["at"]
				Sound.play("duck", true, 1.9, -12.0)
		FLYING:
			var by := clampf(one["since"] / GLIDES, 0.0, 1.0)
			var from: Vector2 = one["from"]
			# On along the water first, or up on the wind; then out.
			var by_way := from + (Vector2(118, -58) if one["high"] else Vector2(104, 22))
			var to: Vector2 = perch(_hero) if one["back"] else one["far"]
			one["at"] = from.bezier_interpolate(by_way, by_way + Vector2(70, -50), to, by)
			if not one["high"] and not one["wet"] and (one["at"] as Vector2).y > WATER - 8.0:
				one["wet"] = true
				_splash(one["at"])
				# Said once: after that it is only how they go.
				if not one["back"] and not _said_wet:
					_said_wet = true
					_say("wet")
			if by >= 1.0:
				one["state"] = HOME
				if one["back"]:
					Sound.play("quest_done")
					_say("stays")


## Where the one who comes back sits down: on top of what the hero has on their head,
## whatever it is, its feet under it. Lower, it sat on their face.
static func perch(hero: Texture2D) -> Vector2:
	var head := Rect2i(FigureArt.drawn("idle", 0) * HeroArt.CELL + HeroArt.CELL / 2 - 4, HeroArt.CELL, 8, HeroArt.CELL)
	return HERO + Vector2(0, hero.get_image().get_region(head).get_used_rect().position.y - 41 - 3)


func _splash(at: Vector2) -> void:
	Sound.play("fish_cast", true, 1.3, -6.0)
	for i in 9:
		_drops.append({"at": Vector2(at.x, WATER - 4.0), "speed": Vector2((i - 4) * 9.0, -34.0 - 13.0 * (4 - absi(i - 4)))})


# --- Drawn ---------------------------------------------------------------------------

## The pictures of `of` for the light there is, one fading over the next.
func _layered(of: String, at: Vector2, last: int) -> void:
	var now := _light / 3.0 * last
	var k := mini(int(now), last)
	_art.draw_texture(_pictures["%s_%d" % [of, k]], at)
	if k < last and now > k:
		_art.draw_texture(_pictures["%s_%d" % [of, k + 1]], at, Color(1, 1, 1, now - k))


func _paint() -> void:
	var calm: bool = GameState.settings.reduce_motion
	_layered("sky", Vector2.ZERO, 3)
	_sun()
	_layered("sea", Vector2(0, LINE), 3)
	_glitter(calm)
	_layered("stack", Vector2(352, LINE - 50), 1)
	_white(Vector2(360, 408), LINE + 14, calm, 2.0)
	for one in flown:
		if one["state"] == HOME and not one["back"] or one["state"] == FLYING and one["since"] > GLIDES * 0.62 and not one["back"]:
			_bird(one)
	_layered("rock", Vector2.ZERO, 1)
	_white(Vector2(0, 196), WATER + 6.0, calm, 5.0)
	if not calm:
		_gust()
	_people()
	for one in flown:
		if one["state"] == FALLING or one["state"] == FLYING and (one["since"] <= GLIDES * 0.62 or one["back"]) or one["state"] == HOME and one["back"]:
			_bird(one)
	for drop in _drops:
		_art.draw_rect(Rect2((drop["at"] as Vector2).round(), Vector2(2, 2)), FOAM)


const FOAM := Color("fbffff")
const DISC: Array[Color] = [Color("f08a5c"), Color("ffcf7a"), Color("fff4c0"), Color("fffbe4")]


## Up out of the sea by as much as have gone, round and flat as it is drawn.
func _sun() -> void:
	var up := lerpf(-20.0, 48.0, _light / 3.0)
	var tint := DISC[mini(int(_light), 2)].lerp(DISC[mini(int(_light), 2) + 1], _light - mini(int(_light), 2))
	for ring: Array in [[9, 0.14], [4, 0.22], [0, 1.0]]:
		var r: int = SUN_R + ring[0]
		for y in range(-r, r + 1):
			var half := floorf(sqrt(r * r - y * y + 0.5))
			var row := roundf(SUN.y - up) + y
			if row < LINE:
				_art.draw_rect(Rect2(SUN.x - half, row, half * 2 + 1, 1), Color(tint, ring[1]))


## The sun on the water under it: short strokes, wider as they come.
func _glitter(calm: bool) -> void:
	var strong := clampf(_light * 1.3, 0.0, 1.0)
	var tint := DISC[clampi(int(_light) + 1, 1, 3)]
	for i in 64:
		var deep := i / 64.0
		var y := LINE + 1 + roundf(deep * deep * 92.0)
		var t := (0.0 if calm else _time) * (0.9 + 0.2 * (i % 3)) + i * 1.9
		var long := roundf((3.0 + deep * 20.0) * (0.55 + 0.45 * sin(t)))
		if long < 2.0:
			continue
		var x := SUN.x + sin(i * 2.7 + t * 0.25) * (5.0 + deep * 34.0)
		_art.draw_rect(Rect2(roundf(x - long / 2.0), y, long, 1.0 + roundf(deep)), Color(tint, strong * (0.85 - deep * 0.35)))


## White water along `run` (from x to x) about `at`.
func _white(run: Vector2, at: float, calm: bool, high: float) -> void:
	var t := 0.0 if calm else floorf(_time * 5.0) / 5.0
	var shade := Color("a9b6d4").lerp(FOAM, _light / 3.0)
	for x in range(int(run.x), int(run.y), 2):
		var off := minf(1.0, (run.y - x) / 22.0)
		var up := high * off * (0.9 + 0.5 * sin(x * 0.11 + t * 1.3) + 0.4 * sin(x * 0.31 - t * 2.1))
		_art.draw_rect(Rect2(x, roundf(at - up), 2, roundf(maxf(1.0, up + 2.0))), shade)
		if sin(x * 0.23 + t) > 0.5:
			_art.draw_rect(Rect2(x, roundf(at + 5 + sin(x * 0.07 + t) * 2.0), 2, 1), Color(shade, 0.7))


## The wind one can see: what it carries off the cliff, and the grass's tips going over.
func _gust() -> void:
	var blows := wind()
	if blows < 0.15:
		return
	for i in 11:
		var by := fmod(_time * (0.42 + 0.06 * (i % 3)) + i * 0.37, 1.0)
		var at := Vector2(20 + by * 330, 96 - 9 * (i % 5) - sin(by * PI) * 26 + 6 * sin(by * 9.0 + i))
		_art.draw_rect(Rect2(at.round(), Vector2(roundf(7 + 9 * blows), 1)), Color(1, 1, 0.94, 0.5 * blows * sin(by * PI)))
	for i in 24:
		_art.draw_rect(Rect2(6 + i * 6, roundf(100.0 + (i * 7) % 3), roundf(1 + 3 * blows), 1), Color("dfe88a", 0.6 * blows))


func _people() -> void:
	var dark := Color(0.62, 0.64, 0.86).lerp(Color.WHITE, _light / 3.0)
	var breath := int(_time * 2.0) % 3
	var cell := float(HeroArt.CELL)
	_art.draw_texture_rect_region(_signe, Rect2(SIGNE - Vector2(24, 41), Vector2(48, 48)), Rect2(0, 48, 48, 48), dark)
	var left := many - flown.size()
	var in_hand := left > 0 and _time - _last > 0.55
	_art.draw_texture(WorldArt.texture(GullRockLayer.ART, "box", clampi(left - int(in_hand), 0, 10)), BOX - WorldArt.foot(GullRockLayer.ART, "box"), dark)
	var column := FigureArt.drawn("idle", breath)
	if _time - _last < 0.4:
		column = FigureArt.drawn("throw", mini(3, int((_time - _last) * 10.0)))
	elif in_hand:
		column = FigureArt.drawn("give", 1)
	_art.draw_texture_rect_region(_hero, Rect2(HERO - Vector2(cell / 2.0, 41), Vector2(cell, cell)), Rect2(column * cell, cell, cell, cell), dark)
	if in_hand:
		_young(0, HANDS + Vector2(-1, 2), dark)


func _young(frame: int, at: Vector2, tint := Color.WHITE, flip := false) -> void:
	_art.draw_texture_rect_region(_pictures["young"], Rect2((at - Vector2(10, 8)).round(), Vector2(-20 if flip else 20, 16)), Rect2(frame * 20, 0, 20, 16), tint)


## One of them: head over heels, on its wings, then a mark with two, over the sea.
func _bird(one: Dictionary) -> void:
	var dark := Color(0.7, 0.7, 0.9).lerp(Color.WHITE, _light / 3.0)
	var at: Vector2 = one["at"]
	if one["state"] == FALLING:
		_young(int(one["since"] * 9.0) % 4, at, dark)
		return
	if one["back"] and one["state"] == HOME:
		_young(0, at, dark)
		return
	var by: float = one["since"] / GLIDES
	var beat := int(one["since"] * 10.0)
	if by < 0.4 or one["back"]:
		_young(5 if by < 0.08 else 4 + [0, 1, 2, 1][beat % 4], at, dark, one["back"] and by > 0.62)
		return
	if one["state"] == HOME:
		at += Vector2(sin(one["since"] * 0.5 + one["far"].x) * 16.0, sin(one["since"] * 0.9 + one["far"].y) * 5.0)
	at = at.round()
	var wide := 4 if by < 0.62 else 3
	var up: float = [-2, -1, 1, -1][beat % 4]
	for side: int in [-1, 1]:
		for k in range(1, wide + 1):
			_art.draw_rect(Rect2(at + Vector2(side * k, roundf(up * k / wide)), Vector2.ONE), INK)
	_art.draw_rect(Rect2(at - Vector2(1, 0), Vector2(3, 2 if wide == 4 else 1)), INK)


const INK := Color("2c2740")
