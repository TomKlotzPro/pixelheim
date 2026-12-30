class_name Firebolt
extends Node2D
## areas: combat field
## A foe's shot in flight: a fireborn elite's firebolt (PIX-155), or a
## shooter's arrow, ball or flame (PIX-410, Reach.shot). It flies straight,
## strikes the hero it meets, and is spent against a wall or once it has
## flown its distance (eight tiles for a firebolt). It strikes a companion on
## its way and flies on: nobody is a wall for the hero to stand behind.

## It took health from the hero: not when a roll or a ward took it.
signal hurt

const TILE := 16.0
const RANGE := 8.0 * TILE
## It strikes a hero whose chest it passes this close to (the width of the
## way an elite marks for it: elite_brain.gd).
const REACH := 9.0
## A gun's ball.
const BALL := Color(0.95, 0.92, 0.8)
## The dark line round every figure: a shot reads on the pale
## path as on the grass (PIX-470: the ball was one cream pixel on the sand).
const RIM := Color("1a1410")
## A gun's flash, aimed the way its ball goes, and how long it shows.
const FLASH := Color("fff3c4")
const FLASH_S := 0.12
## How far a flame in flight lights the dark, in pixels.
const SHINES := 48.0

var world: World
var caster: Dictionary
var power := 1.0
var heading := Vector2.RIGHT
var speed := 120.0
var flown := 0.0
## How far it flies, and what it looks like (flame, arrow or ball).
var flies := RANGE
var look := "flame"
## Whether a ball leaves a flash behind it (_flash): for a shooter whose
## sheet draws none of its own.
var flash := false
## Through the companion already: struck once.
var _through := false


func _ready() -> void:
	# Over the foes' level tags: a shot is seen all the way (PIX-470).
	z_index = Foes.OVER_TAGS
	match look:
		"arrow":
			_fly("arrow")
		"ball":
			add_child(ball(heading))
			if flash:
				_flash()
		_:
			# The mage's own ball of fire, its tail behind it (a candle's
			# flame slid through the air upright), bright in the dark, which
			# it lights as it passes.
			_fly("fireball").material = Lights.unshaded()
			add_child(Lights.make(Vector2.ZERO, SHINES, Lights.FIRE, Lights.FIRE_ENERGY, true))


## The spell sheet's `strip` in flight: drawn pointing up, turned by quarter
## turns, as the hero's (SkillFx).
func _fly(strip: String) -> AnimatedSprite2D:
	var shot := AnimatedSprite2D.new()
	shot.sprite_frames = ItemIcons.effect(strip)
	shot.offset = ItemIcons.effect_off(strip)
	shot.rotation = snappedf(heading.angle() + PI / 2.0, PI / 2.0)
	shot.play()
	add_child(shot)
	return shot


## A gun's ball, drawn here, flying `along` a way: in a
## dark rim with its smoke behind it, a few pixels long, on the grid, so it
## stays crisp whichever way it flies.
static func ball(along: Vector2) -> CanvasItem:
	var shot := Node2D.new()
	for puff in 3:
		shot.add_child(_dot(Color(RIM, 0.55 - 0.15 * puff), Vector2(2, 2), (-along * (4.0 + 2.5 * puff)).round()))
	shot.add_child(_dot(RIM, Vector2(5, 3), Vector2.ZERO))
	shot.add_child(_dot(RIM, Vector2(3, 5), Vector2.ZERO))
	shot.add_child(_dot(BALL, Vector2(3, 3), Vector2.ZERO))
	return shot


## A block of one colour, its middle `at`.
static func _dot(color: Color, size: Vector2, at: Vector2) -> ColorRect:
	var dot := ColorRect.new()
	dot.color = color
	dot.size = size
	dot.position = at - (size / 2.0).floor()
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return dot


## A gun's flash where the ball leaves it, pointing the way the ball goes
## (PIX-470), left behind as the ball flies and gone in a moment. Only for
## a shooter with no attack drawn (`flash`): the gunner's sheet has its own.
func _flash() -> void:
	var flash := Polygon2D.new()
	flash.polygon = PackedVector2Array([Vector2(3, 0), Vector2(5, -3), Vector2(12, 0), Vector2(5, 3)])
	flash.color = FLASH
	flash.rotation = heading.angle()
	flash.top_level = true
	flash.position = position
	add_child(flash)
	flash.create_tween().tween_property(flash, "modulate:a", 0.0, FLASH_S)


## Whether it strikes a hero standing at `spot`, where it is now.
func _strikes(spot: Vector2) -> bool:
	return position.distance_to(spot + Vector2(0, -6)) < REACH


func _physics_process(delta: float) -> void:
	var step := heading * speed * delta
	position += step
	flown += step.length()
	# A roll out of its way at the last instant is judged there (PIX-693).
	for who in Fought.caught(world, _strikes, [get_instance_id()]):
		if who != world.player and _through:
			continue
		var took := Fought.hurt(world, who, caster, power, position, caster.get("inflicts"), true, true)
		# Dodged or warded, take_hit has its own sound: the strike only lands.
		if took > 0:
			var fire := look == "flame"
			Sound.play("firebolt_hit" if fire else "hit_arrow")
			if fire:
				world.fx.skills.play("fire_land", who)
		if who != world.player:
			_through = true
			continue
		if took > 0:
			hurt.emit()
		queue_free()
		return
	if flown > flies or not world.map.is_walkable(Vector2i((position / TILE).floor())):
		queue_free()
