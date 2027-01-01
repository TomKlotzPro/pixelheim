class_name CarriedPot
extends Sprite2D
## areas: town story
## A geranium in the hero's arms (Geraniums): held against them whichever way they
## face, its leaves swinging as they run, and hanging when it has been told no.

const FAMILY := "tale_geraniums"
## Its pictures (tools/hand/tale_geraniums.py).
enum { STANDS, LEFT, RIGHT, DROOPS, FLOWERS }
## Where the pot's foot is from the hero's middle, by the way they face: on an arm,
## never before their own face.
const HELD := {"down": Vector2(7, 5), "up": Vector2(7, 4), "left": Vector2(-9, 4), "right": Vector2(9, 4)}
## A swing of its leaves, and how long it sulks, in seconds.
const SWING_S := 0.16
const SULKS_S := 2.6

var who := ""
var hero: Player
var _sulks_until := -1.0


static func give(of: Player, id: String) -> CarriedPot:
	var pot := CarriedPot.new()
	pot.who = id
	pot.hero = of
	pot.centered = false
	pot.offset = -WorldArt.foot(FAMILY, id)
	of.add_child(pot)
	of.carrying = pot
	of.carry_pace = 1.0
	pot._process(0.0)
	return pot


func droop() -> void:
	_sulks_until = GameClock.played() + SULKS_S


func _process(_delta: float) -> void:
	var way := Gait.dir_of(hero.facing)
	position = HELD[way]
	var frame_now := STANDS
	if GameClock.played() < _sulks_until:
		frame_now = DROOPS
	elif hero.gait.walking and not GameState.settings.reduce_motion:
		var step := int(GameClock.played() / SWING_S) % 4
		frame_now = [STANDS, LEFT, STANDS, RIGHT][step]
		position.y -= step % 2
	texture = WorldArt.texture(FAMILY, who, frame_now)
