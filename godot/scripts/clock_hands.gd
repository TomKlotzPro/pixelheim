class_name ClockHands
extends Node2D
## areas: town +town-age*
## The hands of the town hall's clock, at the hour the sky says, five minutes
## at a time. They stopped on the Night of Ash, and stand at its hour until
## the village has begun to mend (its first age).

const INK := Color("2e2036")
const HOUR_HAND := 3.0
const MINUTE_HAND := 4.4
const TICK := 5

var _shown := -1


## The hands round `at`, the middle pixel of the face, from the house's foot.
static func make(at: Vector2) -> ClockHands:
	var hands := ClockHands.new()
	hands.position = at
	return hands


## The minute of the day the clock says, 0 at midnight.
static func says() -> int:
	var steps: float = Prologue.night_steps() if GameState.settlement.town_tier < 1 else GameState.world.steps
	return DayNight.minute_of(steps) / TICK * TICK


## The pixels of a hand `reach` long that has gone `share` of the way round,
## from the middle out.
static func hand(share: float, reach: float) -> Array[Vector2i]:
	var tip := Vector2i((Vector2.UP.rotated(TAU * share) * reach).round())
	var out: Array[Vector2i] = []
	var far := maxi(absi(tip.x), absi(tip.y))
	for step in far + 1:
		out.append(Vector2i((Vector2(tip) * step / far).round()))
	return out


func _process(_delta: float) -> void:
	if says() != _shown:
		_shown = says()
		queue_redraw()


func _draw() -> void:
	for pixel: Vector2i in hand(_shown / 720.0, HOUR_HAND) + hand(_shown % 60 / 60.0, MINUTE_HAND):
		draw_rect(Rect2(pixel, Vector2.ONE), INK)
