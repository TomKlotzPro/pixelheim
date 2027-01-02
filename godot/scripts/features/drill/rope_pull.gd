class_name RopePull
extends Exercise
## areas: travel
## The rope, and Hortense's mule on the other end of it. She leans on it, her ears
## flat and the rope tight; then she gets her breath, her ears up and the rope
## slack. E held while she breathes, the animal hauls; held while she leans, it is
## dragged across the grass. Four breaths of hers, and the ribbon is over the line
## of flour, on their side, or it isn't. She never loses: when it is, she sits down.

enum {GATHER, LEANS, BREATHES, SITS}

## The row it goes along and its middle, in the map's pixels.
const ROW := 60.8 * TILE
const MIDDLE := 29.5 * TILE
## From the ribbon to either mouth.
const HALF := 25.0
## Where the hero stands meanwhile, behind the rope, between the two.
const HERO := Vector2(MIDDLE + 12.0, ROW - 18.0)
## How far the ribbon is from the line, on their side, and as far as she drags it.
const LINE := 24.0
const DRAGGED := -16.0
## The ribbon's pace in pixels a second: hauled while she breathes, given while she
## leans, and dragged while it is hauled against her.
const HAULS := 11.5
const GIVES := -2.0
const DRAGS := -17.0
## How long she leans, and breathes, a little less each time; and how soon E must
## be let go once she leans.
const LEAN_S := Vector2(0.9, 1.7)
const BREATH_S := 1.3
const QUICKER := 0.93
const LATE := 0.35
const SAT_S := 2.2
const HEMP: Array[Color] = [Color("d8b878"), Color("8a6a40")]
const RIBBON: Array[Color] = [Color("c8506a"), Color("8a3048")]
const FLOUR := Color(0.98, 0.96, 0.9, 0.6)

var state := GATHER
var _mule: DrillMule
var _held := false
## How far the ribbon has come.
var _won := 0.0
var _t := 0.0
var _lasts := 0.0
## How long E was held in this breath, and against her before it.
var _hauled := 0.0
var _against := 0.0
var _line: Node2D


static func begin(on: World) -> RopePull:
	var out := RopePull.new()
	out.world = on
	out.pet = on.pet
	on.view.actors.add_child(out)
	return out


func _ready() -> void:
	super()
	_mule = world.get_tree().get_first_node_in_group(DrillMule.GROUP)
	# The rope before both of them, its line of flour on the grass.
	position = Vector2(0, ROW + 2.0)
	_line = Node2D.new()
	_line.draw.connect(func() -> void:
		for y in range(-9, 8):
			_line.draw_rect(Rect2(MIDDLE + LINE - float(y) * 0.25, ROW + y, 2 if y % 3 else 3, 1), FLOUR))
	world.view.ground.add_child(_line)
	_mule.go([DrillMule.ROUND, Vector2(_mule_x(), ROW)])


func _exit_tree() -> void:
	super()
	if is_instance_valid(_mule):
		_mule.act = ""
		_mule.go([DrillMule.ROUND, DrillMule.HOME])
	if is_instance_valid(_line):
		_line.queue_free()


func _mule_x() -> float:
	return MIDDLE + _won - HALF - 18.0


func _pet_x() -> float:
	pet.facing = "left"
	return MIDDLE + _won + HALF + absf(_mouth().x)


func cap() -> Variant:
	# Shown twice; then it is her ears that say when.
	return pet.figure() if state == BREATHES and not _held and done < 2 else null


func press() -> void:
	_held = true


func let_go() -> void:
	_held = false


func played(how: String) -> bool:
	if state == LEANS or state == BREATHES:
		_held = (state == BREATHES) != (how == "badly")
	return (how == "leans" and state == LEANS and _t > 0.5 and done > 0) or (how == "hauls" and state == BREATHES and _t > 0.5 and done > 1) or (how == "sits" and state == SITS and _t > 0.6)


func _go_on(delta: float) -> void:
	_t += delta
	var here := _step_hero(HERO, Vector2.RIGHT, delta)
	if here and _walks_off():
		end("left")
		return
	match state:
		GATHER:
			_gather(here, delta)
		LEANS, BREATHES:
			_pull(delta)
		SITS:
			if _t >= SAT_S:
				end("done")
	queue_redraw()


## Everybody to their end of it.
func _gather(hero_here: bool, delta: float) -> void:
	var there := _step_pet(Vector2(_pet_x(), ROW), Pet.PACE, delta)
	if there:
		pet.facing = "left"
		pet.play("idle")
	if there and hero_here and _mule.arrived():
		_lean()


func _lean() -> void:
	state = LEANS
	_t = 0.0
	_against = 0.0
	_lasts = randf_range(LEAN_S.x, LEAN_S.y)
	_mule.act = "lean"


func _breathe() -> void:
	state = BREATHES
	_t = 0.0
	_hauled = 0.0
	_lasts = BREATH_S * pow(QUICKER, done)
	_mule.act = "breath"


func _pull(delta: float) -> void:
	var by := 0.0
	if state == LEANS:
		by = DRAGS if _held and _t > 0.1 else GIVES
		_against += delta * float(_held)
	elif _held:
		by = HAULS * (1.0 + 0.6 * sin(minf(_t * 5.0, PI)))
		_hauled += delta
	_won = clampf(_won + by * delta, DRAGGED, LINE + 6.0)
	_mule.position = Vector2(_mule_x(), ROW)
	_stand(by, delta)
	_urge(_held)
	if _t < _lasts:
		return
	if state == LEANS:
		_breathe()
		return
	_passed(_hauled > _lasts * 0.5 and _against < LATE)
	if done < passes:
		_lean()
	elif _won >= LINE * 0.9 or clean >= passes:
		_sit()
	else:
		end("done")


## Hauling, its weight back and its feet going; else holding its own.
func _stand(by: float, delta: float) -> void:
	var was := pet.global_position
	pet.global_position = Vector2(_pet_x(), ROW)
	pet.facing = "left"
	if _held and state == BREATHES:
		pet.gait.walk("left", pet.global_position.distance_to(was) + 0.35, delta)
	else:
		pet.play("windup")
	if by == DRAGS and int(_t * 8.0) != int((_t - delta) * 8.0):
		world.fx.dust(pet.global_position)


## Their hands out to it, and back.
func _urge(on: bool) -> void:
	world.player.face(Vector2.RIGHT)
	if on:
		world.player.drawing.hold_out()
	else:
		world.player.drawing.play("idle")


## She thinks it over, sitting down.
func _sit() -> void:
	state = SITS
	_t = 0.0
	_mule.act = "sit"
	Sound.play("hit_blunt", true, 0.6, -8.0)
	world.fx.dust(_mule.position)
	_urge(false)
	pet.play("joy")


func _draw() -> void:
	if state == GATHER or pet != world.pet:
		return
	var from := _mule.mouth() - position
	var mouth := _mouth()
	var to := pet.global_position + mouth + Vector2(1, 0) - position
	# Tight while anybody pulls; lying in the grass once she has sat down.
	var sag := 1.0 if state == LEANS or (_held and state == BREATHES) else 7.0
	if state == SITS:
		to = Vector2(from.x + HALF * 2.0, -1.0)
	var many := int(absf(to.x - from.x))
	for i in many + 1:
		var far := float(i) / maxf(1.0, many)
		var at := from.lerp(to, far)
		at.y = minf(at.y + sag * 4.0 * far * (1.0 - far), -1.0)
		at = at.round()
		draw_rect(Rect2(at, Vector2(1, 1)), HEMP[0] if i % 4 else HEMP[1])
		draw_rect(Rect2(at + Vector2(0, 1), Vector2(1, 1)), HEMP[1])
		if i == many / 2:
			for k in 2:
				draw_rect(Rect2(at + Vector2(-1 + k * 2, 0), Vector2(2, 3)), RIBBON[0])
				draw_rect(Rect2(at + Vector2(-2 + k * 4, 3), Vector2(2, 3)), RIBBON[k])
