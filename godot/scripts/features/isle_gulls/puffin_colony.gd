class_name PuffinColony
extends Node2D
## areas: travel
## The puffins of the Stacks by day. They stand about, and bow to whoever stops before
## them; a bow given back (E) goes round all of them. Some queue for a burrow: whoever
## stands at the end of it, as anyone would, is moved up with the rest. On the far
## stack sits one who never has. At night they are at sea.

## Who stands about, in cells and parts of one, and which way they look.
const STAND: Array = [
	[Vector2(8.4, 7.6), 1], [Vector2(9.9, 9.8), -1], [Vector2(13.6, 9.4), 1], [Vector2(20.2, 7.4), -1], [Vector2(6.6, 10.4), 1], [Vector2(20.4, 11.6), -1],
	[Vector2(19.3, 11.2), 1], [Vector2(5.4, 15.4), 1], [Vector2(6.3, 16.2), -1], [Vector2(28.5, 8.3), 1], [Vector2(29.2, 11.2), -1], [Vector2(28.1, 11.6), 1],
	[Vector2(17.6, 12.6), -1], [Vector2(7.5, 13.2), 1],
]
const ELDER := Vector2i(30, 8)
## The queue: the burrow it is for, the first one's place, and the next ones' beyond.
const DOOR := Vector2(10.5, 11.7)
const FIRST := Vector2(11.5, 11.9)
const APART := 15.0
const MANY := 6
## How near their place the hero stands in it, and the seconds between two goings in.
const IN_LINE := 9.0
const MOVES := 1.5
const BOWS := 30.0
const DONE := "queued:puffins"
## The wheeling ones over the cliffs: how many, and their wings' two beats.
const WHEEL := 26

var world: World
## Each of the queue, the front one first, and the hero's place in it, -1 out of it.
var line: Array[AnimatedSprite2D] = []
var place := -1
var _stood: Array[AnimatedSprite2D] = []
var _elder: AnimatedSprite2D
var _next := 0.0
var _sky := Node2D.new()
var _said := 0


func _ready() -> void:
	name = "puffin_colony"
	y_sort_enabled = true
	for one: Array in STAND:
		_stood.append(_puffin((one[0] as Vector2) * MapView.TILE, one[1] < 0))
	for i in MANY:
		line.append(_puffin(slot(i), true))
	_elder = _figure({"idle": ["elder", 0.5]})
	_elder.position = _px(Vector2(ELDER) + Vector2(0.5, 0.8))
	add_child(_elder)
	_sky.z_index = 30
	_sky.light_mask = 0
	_sky.draw.connect(_draw_sky)
	add_child(_sky)
	keep(true)


func _puffin(at: Vector2, left: bool) -> AnimatedSprite2D:
	var one := _figure({"idle": ["puffin", 1.3], "bow": ["puffin_bow", 5.0], "walk": ["puffin_walk", 9.0]})
	one.sprite_frames.set_animation_loop("bow", false)
	one.animation_finished.connect(one.play.bind("idle"))
	one.position = Vector2(Offing.ISLES[GullRockLayer.ISLE]["at"] * MapView.TILE) + at
	one.flip_h = left
	one.frame = int(at.x) % 4
	add_child(one)
	return one


func _figure(acts: Dictionary) -> AnimatedSprite2D:
	var one := AnimatedSprite2D.new()
	one.sprite_frames = SpriteFrames.new()
	for act: String in acts:
		one.sprite_frames.add_animation(act)
		one.sprite_frames.set_animation_speed(act, acts[act][1])
		for frame in int(WorldArt.about(GullRockLayer.ART, acts[act][0])["frames"]):
			one.sprite_frames.add_frame(act, WorldArt.texture(GullRockLayer.ART, acts[act][0], frame))
	one.centered = false
	one.offset = -WorldArt.foot(GullRockLayer.ART, (acts["idle"] as Array)[0])
	one.material = Npc.rim_material()
	one.play("idle")
	return one


static func _px(cells: Vector2) -> Vector2:
	return Vector2(Offing.ISLES[GullRockLayer.ISLE]["at"] * MapView.TILE) + cells * MapView.TILE


## Where the `i`th stands, in the isle's own pixels.
static func slot(i: int) -> Vector2:
	return FIRST * MapView.TILE + Vector2(APART * i, 0)


## Each second: out by day, at sea by night (but for one).
func keep(_arriving := false) -> void:
	var day := not DayNight.is_night(GameState.world.steps)
	for one: Node2D in _stood + line + [_sky]:
		one.visible = day


func _process(delta: float) -> void:
	if world == null or world.player.aloft or DayNight.is_night(GameState.world.steps):
		place = -1
		_sky.queue_redraw()
		return
	_sky.queue_redraw()
	_queue(delta)
	if world.player.velocity.length() > 5.0:
		return
	for one in _stood:
		var off := world.player.position - one.position
		if off.length() < BOWS and not one.has_meta("bowed"):
			one.set_meta("bowed", true)
			one.flip_h = off.x < 0.0
			one.play("bow")
		elif off.length() > BOWS * 2.0 and one.has_meta("bowed"):
			one.remove_meta("bowed")


## The hero where the next of the queue would stand is one of it: each time somebody
## goes in all move up, and whoever came out is behind them.
func _queue(delta: float) -> void:
	var hero := world.player.position - _px(Vector2.ZERO)
	if place < 0:
		if hero.distance_to(slot(MANY)) < IN_LINE:
			place = MANY
			_next = MOVES
		return
	# They are given the time to step up.
	if hero.distance_to(slot(place)) > IN_LINE + APART * 1.3:
		place = -1
		_settle()
		return
	_next -= delta * float(hero.distance_to(slot(place)) < IN_LINE)
	if _next > 0.0:
		return
	_next = MOVES
	if place == 0:
		place = -1
		_settle()
		_served()
		return
	var gone: AnimatedSprite2D = line.pop_front()
	line.append(gone)
	place = Pufflings.moved_up(place)
	_settle(gone)
	Sound.play("step_grass", true, 1.4, -8.0)


## Everyone to their place, the hero's own left free; `gone` by way of the burrow.
func _settle(gone: AnimatedSprite2D = null) -> void:
	for i in line.size():
		var one := line[i]
		var to := _px(Vector2.ZERO) + slot(i + int(place >= 0 and i >= place))
		var tween := one.create_tween()
		one.play("walk")
		if one == gone:
			tween.tween_property(one, "position", _px(DOOR), 0.35)
			tween.tween_callback(one.hide)
			tween.tween_interval(0.5)
			tween.tween_callback(func() -> void:
				one.position = to
				one.show())
		else:
			tween.tween_property(one, "position", to, 0.4)
		tween.tween_callback(one.play.bind("idle"))


func _served() -> void:
	var lines: Array = Text.doc("tale_isle_gulls")["queue"]
	world.player.drawing.reach()
	Sound.play("pickup")
	if GameState.has_seen(DONE):
		world.messages.flash(lines[1])
		return
	GameState.mark_seen(DONE)
	GameState.pack.add_item("pearl")
	world.messages.flash(lines[0])


# --- E ----------------------------------------------------------------------------

## Who E meets: the old one, or the nearest of those standing by, null for nobody.
func beside() -> AnimatedSprite2D:
	var best: AnimatedSprite2D = null
	if not DayNight.is_night(GameState.world.steps):
		for one in _stood:
			if one.position.distance_to(world.player.position) < BOWS and (best == null or one.position.distance_to(world.player.position) < best.position.distance_to(world.player.position)):
				best = one
	return _elder if _elder.position.distance_to(world.player.position) < BOWS else best


func figure(one: Node2D) -> Rect2:
	return Rect2(one.position + Vector2(-8, -17), Vector2(16, 17))


## The hero bows: all of them do, the nearest first.
func bow(to: AnimatedSprite2D) -> void:
	world.player.drawing.reach()
	if to == _elder:
		var lines: Array = Text.doc("tale_isle_gulls")["elder"]
		world.messages.flash(lines[_said % lines.size()])
		_said += 1
		return
	for one in _stood + line:
		var far := one.position.distance_to(to.position)
		if far < 200.0:
			var tween := one.create_tween()
			tween.tween_interval(0.25 + far / 260.0)
			tween.tween_callback(one.play.bind("bow"))


# --- The sky ------------------------------------------------------------------------

## Those who are coming back from the sea, or going: small, round the cliffs' edge.
func _draw_sky() -> void:
	var time := 0.0 if GameState.settings.reduce_motion else GameClock.played()
	var middle := _px(Vector2(15, 14))
	for i in WHEEL:
		var turn := time * (0.28 + 0.05 * (i % 4)) + i * 2.4
		var at := (middle + Vector2(cos(turn) * (170 + 22 * (i % 5)), sin(turn) * (62 + 9 * (i % 4)) + 20 * sin(i * 1.7))).round()
		if sin(turn) < -0.35:
			continue
		var up := int(time * 11.0 + i) % 2
		var ahead := signf(-sin(turn))
		_sky.draw_rect(Rect2(at + Vector2(-2, 0), Vector2(5, 2)), DARK)
		_sky.draw_rect(Rect2(at + Vector2(-1, 2), Vector2(3, 1)), PALE)
		_sky.draw_rect(Rect2(at + Vector2(3 * ahead, 0), Vector2(1, 1)), BEAK)
		_sky.draw_rect(Rect2(at + Vector2(-1, -2 if up else 2), Vector2(2, 2)), DARK)


const DARK := Color("2c2740")
const PALE := Color("fffbec")
const BEAK := Color("e67a34")
