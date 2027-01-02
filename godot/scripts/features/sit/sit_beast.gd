class_name SitBeast
extends SummitBeast
## areas: story night travel +summit*
## Fafnyr when nobody strikes a blow. At his place he is the summit's own, looking
## at the lights with his back to us; as soon as he moves he is drawn by this
## scene's hand (tools/hand/fafnyr_sit.py): any way round as he walks, and close to
## whoever sits still a picture between every two of his poses. His chains go with
## him. With motion reduced he is simply there, a pose after another.

const DIR := "res://assets/sit/"
## Seconds a picture of a play stays; how far he goes in a second, and for a
## picture of his walk; and how long a sixteenth of a turn takes on the spot.
const PACE := 0.14
const WALKS := 21.0
const STRIDE := 4.7
const TURNS_S := 0.19
## Of the sixteen ways round, those drawn: away, by the right, towards us.
const DRAWN: Array[int] = [12, 13, 14, 15, 0, 1, 2, 3, 4]
const AWAY := 12
const SHADE := Color(0.02, 0.02, 0.07, 0.34)
## Where whoever rides him sits as he beats his wings, from his feet, as he looks right.
const RIDES := Vector2(2, -52)
## A foot of his comes down.
signal trod

static var _about := {}

## His light at night over him, as the summit's own has it.
var skin := Sprite2D.new()
var night := Sprite2D.new()
var turned := false
var rider: Sprite2D
## Where his collar lies once it is off, across the map, and his chains by it.
var _off := INF
var _irons: Array[SummitChain] = []
## Whether the kings' chains are on him (not any more, once he is home).
var tied := true
## What he is playing.
var play := ""
var way := AWAY
var _shown := -1
var _moves: Tween
var _foot := -1


func _init() -> void:
	super()
	if _about.is_empty():
		_about = JSON.parse_string(FileAccess.get_file_as_string(DIR + "fafnyr.json"))


func _ready() -> void:
	super()
	# The chains' own frame first (SummitChain._process), then which of them he hides.
	process_priority = 1
	_irons.assign(chains.values())
	if not tied:
		for hold: String in chains.keys():
			(chains[hold] as SummitChain).queue_free()
		chains.clear()
	skin.texture = load(DIR + "fafnyr.png")
	skin.material = Juice.fighter_material()
	night.texture = load(DIR + "fafnyr_lit.png")
	night.material = Lights.unshaded()
	for part: Sprite2D in [skin, night]:
		part.centered = false
		part.region_enabled = true
		part.hide()
		add_child(part)


## The chain to the winch goes up behind him from where he lies, not over his back; and
## they all lie under him when nothing holds him.
func _process(delta: float) -> void:
	super(delta)
	for chain in _irons:
		if is_instance_valid(chain) and (_off != INF or chain.hold == "winch"):
			chain.position.y = position.y - 1.0


## The collar off him: it stays where it fell, `beside` him, with what hung on it.
func let_go(beside: float) -> void:
	_off = position.x + beside
	freed()


func _draw() -> void:
	# What he stands on is darker for it.
	for row in 9:
		var half := roundf(46.0 * sqrt(1.0 - pow((row - 4.0) / 4.6, 2.0)))
		draw_rect(Rect2(-half + (4.0 if not turned else -8.0), row - 4.0, half * 2.0, 1.0), SHADE)


## Picture `frame` of the sheet, looking left as it is turned over.
func show_frame(frame: int, left: bool) -> void:
	if frame == _shown and left == turned and skin.visible:
		return
	_shown = frame
	if left != turned:
		turned = left
		queue_redraw()
	var cell := Vector2(_about["cell"][0], _about["cell"][1])
	var foot := Vector2(_about["foot"][0], _about["foot"][1])
	var columns := int(_about["columns"])
	for part: Sprite2D in [skin, night]:
		part.region_rect = Rect2(Vector2(frame % columns, frame / columns) * cell, cell)
		part.flip_h = left
		part.offset = -Vector2(cell.x - foot.x if left else foot.x, foot.y)
		part.show()
	body.hide()
	lit.hide()


## `name` played once, `back`wards when asked; awaited, it is over.
func plays_out(name: String, left: bool, pace := PACE, back := false) -> void:
	_begin(name)
	var at := int(_about["plays"][name]["at"])
	var n := int(_about["plays"][name]["frames"])
	_moves = create_tween()
	if SitStage.still():
		show_frame(at if back else at + n - 1, left)
		_moves.tween_interval(0.5)
	else:
		_moves.tween_method(func(k: float) -> void:
			var i := mini(int(k), n - 1)
			show_frame(at + (n - 1 - i if back else i), left), 0.0, float(n), n * pace)
	await _moves.finished


## `name` over and over: he breathes in it.
func rests(name: String, left: bool, pace := 0.24) -> void:
	_begin(name)
	var at := int(_about["plays"][name]["at"])
	var n := int(_about["plays"][name]["frames"])
	show_frame(at, left)
	if SitStage.still():
		return
	_moves = create_tween().set_loops()
	_moves.tween_method(func(k: float) -> void: show_frame(at + mini(int(k), n - 1), left), 0.0, float(n), n * pace)


## Along `curve`, in the map's pixels, a foot before the other.
func walks(curve: Curve2D) -> void:
	_begin("walk")
	var long := curve.get_baked_length()
	_moves = create_tween()
	if SitStage.still():
		position = curve.sample_baked(long)
		_moves.tween_interval(0.4)
	else:
		_moves.tween_method(func(d: float) -> void:
			position = curve.sample_baked(d, true).round()
			var to := curve.sample_baked(minf(long, d + 5.0), true) - curve.sample_baked(maxf(0.0, d - 5.0), true)
			_step(wrapi(roundi(to.angle() / TAU * 16.0), 0, 16), int(d / STRIDE)), 0.0, long, long / WALKS)
	await _moves.finished


## Round on the spot until he looks `to`, one of the sixteen ways, the short way or
## the way `by` says (1 by his right).
func turns(to: int, by := 0) -> void:
	_begin("walk")
	var from := way
	var round_ := wrapi(to - from, -8, 8) if by == 0 else (posmod(to - from, 16) if by > 0 else -posmod(from - to, 16))
	_moves = create_tween()
	if SitStage.still() or round_ == 0:
		_step(to, 0)
		_moves.tween_interval(0.05)
	else:
		_moves.tween_method(func(k: float) -> void:
			var gone := mini(int(k), absi(round_))
			_step(wrapi(from + signi(round_) * gone, 0, 16), gone), 0.0, absi(round_) + 0.99, absi(round_) * TURNS_S)
	await _moves.finished


## Somebody moved: up off the floor, `high`, and back down at his own place, looking
## at the lights.
func startled(high: float) -> void:
	_begin("gone")
	var left := position.x < AT.x
	if SitStage.still():
		position = AT
	else:
		skin.hide()
		night.hide()
		body.show()
		lit.show()
		_shown = -1
		plays("fly", "left" if position.x > AT.x else "right", 1.2)
		Sound.play("dodge", false, 0.5, -6.0)
		var from := position
		_moves = create_tween()
		_moves.tween_method(func(k: float) -> void:
			up = high * sin(PI * minf(1.0, k * 1.15 + 0.06)) if k < 0.82 else high * maxf(0.0, sin(PI * minf(1.0, k * 1.15 + 0.06)))
			pull = sin(PI * k)
			position = from.lerp(AT, smoothstep(0.1, 0.85, k)).round(), 0.0, 1.0, 1.9)
		await _moves.finished
		Sound.play("rumble", false, 0.9, -16.0)
	up = 0.0
	pull = 0.0
	way = AWAY
	skin.hide()
	night.hide()
	body.show()
	lit.show()
	_shown = -1
	plays("idle", "up_left" if left else "up")


## `hero` on his back from now on, drawn from the hips up.
func takes(hero: Player) -> void:
	rider = Sprite2D.new()
	rider.texture = HeroArt.texture(GameState.upkeep.hero_clad())
	rider.material = hero.sprite.material
	rider.region_enabled = true
	rider.centered = false
	rider.region_rect = Rect2(FigureArt.drawn("idle", 0) * HeroArt.CELL, int((FigureArt.PERSON["left"] as Array)[0]) * HeroArt.CELL, HeroArt.CELL, SitSeat.HIPS)
	rider.flip_h = turned
	add_child(rider)
	_carries()


func _carries() -> void:
	if rider != null:
		rider.position = (Vector2(-RIDES.x if turned else RIDES.x, RIDES.y - up) - Vector2(HeroArt.CELL / 2.0, SitSeat.HIPS)).round()


## Up and away from where he stands, `high`, with nothing on him to stop him.
func flies_off(high: float, seconds: float) -> void:
	_begin("gone")
	body.sprite_frames = Figures.frames(FREE)
	lit.sprite_frames = FigureArt.lit(FREE)
	skin.hide()
	night.hide()
	body.show()
	lit.show()
	plays("fly", "left" if turned else "right", 1.3)
	Sound.play("dodge", false, 0.45, -4.0)
	_moves = create_tween().set_parallel()
	_moves.tween_property(self, "up", high, seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_moves.tween_property(self, "position:x", position.x + (-150.0 if turned else 150.0), seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_moves.tween_method(func(_k: float) -> void: _carries(), 0.0, 1.0, seconds)
	await _moves.finished
	hide()


## Down out of the sky to where he stands, from `off` it: in under his own wings.
func comes_down(off: Vector2, seconds: float) -> void:
	_begin("lands")
	body.sprite_frames = Figures.frames(FREE)
	lit.sprite_frames = FigureArt.lit(FREE)
	turned = true
	plays("fly", "left", 1.15)
	var there := position
	_moves = create_tween()
	_moves.tween_method(func(k: float) -> void:
		up = -off.y * (1.0 - k)
		position.x = there.x + roundf(off.x * (1.0 - k))
		_carries(), 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await _moves.finished
	up = 0.0
	if rider != null:
		rider.queue_free()
		rider = null


## A picture of his walk, his `beat`th, as he goes `to`.
func _step(to: int, beat: int) -> void:
	way = to
	var left := to not in DRAWN
	show_frame(DRAWN.find(wrapi(8 - to, 0, 16) if left else to) * 6 + beat % 6, left)
	if beat != _foot and beat % 3 == 0:
		trod.emit()
	_foot = beat


func _begin(name: String) -> void:
	play = name
	if _moves != null:
		_moves.kill()


## The collar hangs where this hand drew it.
func collar() -> Vector2:
	if _off != INF:
		return Vector2(_off - position.x, 0.0)
	if not skin.visible:
		return super()
	var said: Array = _about["collar"][_shown]
	return Vector2(-float(said[0]) if turned else float(said[0]), float(said[1]) - up)
