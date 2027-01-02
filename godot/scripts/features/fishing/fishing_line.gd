class_name FishingLine
extends Node2D
## areas: gathering
## A line out on the water (PIX-620): the float sits, then dips, and E on
## the dip lands the catch. A cast used to be E and a catch at once, with
## nothing to do; now it is one press to time: too early or too late and it
## slips off with a splash, and the spot is still biting. There is no reel
## and no rod to buy: a cut stick, in the hand they hold out. Walking off or
## turning away reels it in quietly. With reduce motion the float never
## moves: the dip is its colour alone, red to gold (and the plop). The rules
## are Gathering's (`bite`, by night and in a storm), the catch Spoils'
## (`fish`).

## The line as it stands: out and still, bitten, or done with (its splash
## playing out before it goes).
enum {SITTING, DIPPED, OVER}

const NAME := "fishing_line"
const RED := Color("d8443c")
const WHITE := Color("f4efe6")
## The dip's colour: what reduce motion reads it by.
const GOLD := Color(1.0, 0.9, 0.3)
const CORD := Color(0.96, 0.94, 0.9, 0.55)
## A dark rim, so the float reads on bright water and at night.
const RIM := Color(0.11, 0.07, 0.04, 0.85)
## How far the float sinks on the dip, and how long what it leaves (the
## rings, a slip's drops) plays out, in seconds.
const SINK := 2.0
const RINGS_S := 0.45
## The hand the hero holds out ("reach"), from where they stand, and from it
## the tip of their rod, by the way they face; the left is the right's mirror.
const HAND := {"down": Vector2(-10, -8), "right": Vector2(8, -8), "up": Vector2(10, -8)}
const TIP := {"down": Vector2(-5, -10), "right": Vector2(9, -10), "up": Vector2(4, -14)}
const ROD := Color("b07d4c")
const ASIDE := 15.0

signal dipped
## How it ended: "landed", "early" or "late".
signal ended(how: String)

var world: World
var spot: Dictionary
## Where the hero cast from, and the water they faced.
var from: Vector2i
var cell: Vector2i
var state := SITTING
## GameClock's second the float dips at, how long the dip lasts, and when
## the line was done with.
var dip_at := 0.0
var window := 0.0
var over_at := 0.0
var night := false
var storm := false
var still := false


## The line out on `world`'s water, if one is: not one already done with.
static func of(world: World) -> FishingLine:
	return world.view.actors.get_node_or_null(NAME) as FishingLine


## Casts from the spot the hero stands on at the water faced.
static func cast(world: World, spot: Dictionary) -> FishingLine:
	var line := FishingLine.new()
	line.name = NAME
	line.world = world
	line.spot = spot
	line.from = world.player_cell
	line.cell = world.interaction.facing_cell()
	line.position = MapView.center(line.cell)
	# Cast north, it lies to one side: the hero's back hid the float and its dip.
	if line.cell.y < line.from.y:
		var east := world.map.tile_at(line.cell + Vector2i.RIGHT) in PunyTerrain.WATERS
		line.position.x += ASIDE if east else -ASIDE
	# Bright at night too, as the words over the world (PIX-221): the dip is
	# read by the float's colour, which the dark dulled to nothing.
	line.material = Lights.unshaded()
	line.night = DayNight.is_night(GameState.world.steps)
	line.storm = Weather.storm_at(GameState.world.steps) > 0.0
	line.still = GameState.settings.reduce_motion
	var bite := Gathering.bite(randf(), line.night, line.storm)
	line.dip_at = GameClock.played() + float(bite["wait"])
	# A hand Pike has taught feels it a little longer.
	line.window = float(bite["window"]) * (1.0 + 0.15 * Trades.step(Angling.ID, GameState.hero))
	world.view.actors.add_child(line)
	Sound.play("fish_cast")
	return line


## E while the line is out: on the dip it lands the catch, before it the
## fish never came.
func pull() -> void:
	world.player.drawing.spring_from(Juice.SET_OFF)
	if state == DIPPED:
		_land()
	elif state == SITTING:
		_slip("early")


func _process(_delta: float) -> void:
	var now := GameClock.played()
	if state == OVER:
		if now - over_at >= RINGS_S:
			queue_free()
	elif world.player_cell != from or world.interaction.facing_cell() != cell:
		# Walked off or turned away: reeled in, nothing lost.
		queue_free()
		return
	elif state == SITTING and now >= dip_at:
		state = DIPPED
		Sound.play("fish_bite")
		dipped.emit()
	elif state == DIPPED and now >= dip_at + window:
		_slip("late")
	var pose := world.player.sprite.animation
	if state != OVER and (pose.begins_with("idle") or pose.begins_with("reach")):
		world.player.drawing.hold_out("reach")
	queue_redraw()


func _land() -> void:
	var won := GameState.spoils.fish(spot["id"], night, storm)
	world.messages.log_lines(won["lines"])
	var at := position + WorldFx.OVER_THING
	world.fx.show_find(won["gains"], position, WorldFx.OVER_THING)
	if won["message"] != "":
		world.messages.flash(won["message"])
	var said := Text.t("Record: %d cm") if won["record"] else Text.t("%d cm")
	# A record pops and stays to be read; a plain size rises and goes.
	world.fx.float_text(said % won["size"], at + Vector2(0, -10), GOLD if won["record"] else WHITE, won["record"])
	Sound.play("fish_catch")
	_end("landed")


func _slip(how: String) -> void:
	world.fx.float_text(Text.t("Too soon") if how == "early" else Text.t("Too late"), position + WorldFx.OVER_THING, WHITE)
	Sound.play("fish_nothing")
	_end(how)


## Done with: another cast may go out while this one's splash plays out.
func _end(how: String) -> void:
	state = OVER
	over_at = GameClock.played()
	name = NAME + "_over"
	ended.emit(how)


func _draw() -> void:
	var now := GameClock.played()
	if state == OVER:
		if not still:
			_splash((now - over_at) / RINGS_S)
			_rod(-4.0)
		return
	var sunk := 0.0
	if not still:
		# A slow, small bob while it sits; pulled under on the dip, with rings.
		sunk = SINK if state == DIPPED else roundf(sin(now * 2.6) * 0.6)
		if state == DIPPED:
			_rings(clampf((now - dip_at) / RINGS_S, 0.0, 1.0))
	draw_line(_rod(3.0 if state == DIPPED and not still else 0.0), Vector2(0, sunk - 6.0), CORD, 1.0)
	_float(sunk)


## The float, a pixel a square: a quill, a red cap, a white belly lit from the
## left; gold all over on the dip. Under the water line nothing shows: the
## belly is what sinks.
func _float(sunk: float) -> void:
	var bitten := state == DIPPED
	var cap := GOLD if bitten else RED
	var belly := GOLD.lightened(0.5) if bitten else WHITE
	var white := 3.0 - sunk
	draw_rect(Rect2(-1, sunk - 6.0, 2, 1), RIM)
	draw_rect(Rect2(-2, sunk - 5.0, 4, 3.0 + white), RIM)
	draw_rect(Rect2(-3, sunk - 4.0, 6, 1.0 + white), RIM)
	draw_rect(Rect2(-1, sunk - 5.0, 2, 1), cap.lightened(0.35))
	draw_rect(Rect2(-2, sunk - 4.0, 4, 1), cap)
	draw_rect(Rect2(-2, sunk - 3.0, 4, white), belly)
	draw_rect(Rect2(1, sunk - 3.0, 1, white), belly.darkened(0.25))


## The rod in the hero's hand, a pixel at a time, its end `bent` down so far
## by what pulls on it; gives its tip.
func _rod(bent: float) -> Vector2:
	var way := world.player.dir_name()
	var side := Vector2(-1.0 if way == "left" else 1.0, 1.0)
	var drawn := "right" if way == "left" else way
	var hand: Vector2 = to_local(world.player.global_position) + HAND[drawn] * side
	var out: Vector2 = TIP[drawn] * side
	var tip := hand
	# Its dark side first, whole, then the wood.
	for tone: Color in [RIM, ROD]:
		for i in 15:
			var along := i / 14.0
			tip = (hand + out * along + Vector2(0, bent * along * along)).round()
			draw_rect(Rect2(tip, Vector2.ONE * (2.0 if tone == RIM else 1.0)), tone)
	return tip


## The water's rings round a float pulled under, opening as they fade: flat,
## as the water lies under the camera.
func _rings(t: float) -> void:
	draw_set_transform(Vector2(0, 1), 0.0, Vector2(1.0, 0.5))
	draw_arc(Vector2.ZERO, 3.0 + 6.0 * t, 0.0, TAU, 16, Color(WHITE, 0.8 * (1.0 - t)), 1.0)
	draw_set_transform(Vector2.ZERO)


## A slip's splash (and a catch's, as it leaves the water): a ring and a
## few drops thrown up and falling back.
func _splash(t: float) -> void:
	_rings(t)
	for side: float in [-1.0, -0.35, 0.4, 1.0]:
		var drop := Vector2(side * 6.0 * t, -absf(sin(t * PI)) * (7.0 - 2.0 * absf(side)))
		draw_rect(Rect2(drop - Vector2(0.5, 0.5), Vector2.ONE), Color(WHITE, 1.0 - t))
