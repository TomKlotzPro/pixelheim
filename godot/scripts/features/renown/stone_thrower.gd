class_name StoneThrower
extends Passer
## areas: combat field travel
## Somebody come by a road to throw one stone at the hero's foe (Renown): in along the road,
## the stone, a word, and off the way they came. It stings, and no more.

const PACE := 46.0
## How long they stand there, and when in it the stone goes.
const STANDS_S := 2.4
const THROWS_S := 0.45
const FLIES_S := 0.45
const ARC := 26.0
## The biggest of the white ones among the jar's (pebbles.json).
const STONE := 2

var world: World
var row: Dictionary
var foe: Enemy
## Told whether it hit.
var told: Callable
var _threw := false


func _init(into: World, who: Dictionary, at_foe: Enemy, cell: Vector2i, tell: Callable) -> void:
	world = into
	row = who
	foe = at_foe
	told = tell
	var towards := foe.global_position - MapView.center(cell)
	var from := _back(cell, towards)
	super({"look": [Npcs.by_id(who["who"], [who["who"]])["sprite"]], "pace": PACE, "way": [[from.x, from.y], [cell.x, cell.y, STANDS_S, Gait.dir_of(towards)], [from.x, from.y]]})
	# The world held, so are they.
	process_mode = Node.PROCESS_MODE_INHERIT


## Where they come from and go to: two cells back from the fight, over open ground if any is.
func _back(cell: Vector2i, towards: Vector2) -> Vector2i:
	var sides := Npcs.SIDES.duplicate()
	sides.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return Vector2(a).dot(towards) < Vector2(b).dot(towards))
	for side: Vector2i in sides:
		if Ways.open_ground(world.map, cell + side) and Ways.open_ground(world.map, cell + side * 2):
			return cell + side * 2
	return cell + sides[0] * 2


func _process(delta: float) -> void:
	advance(delta)
	if _at == 2 and _stood >= THROWS_S and not _threw:
		_throw()
	if done:
		queue_free()


func _throw() -> void:
	_threw = true
	var sprite := _walkers[0].sprite
	var size := sprite.scale
	var goes := create_tween()
	if not GameState.settings.reduce_motion:
		goes.tween_property(sprite, "scale", size * Juice.LAND, 0.08)
		goes.tween_property(sprite, "scale", size, 0.16)
	Sound.play("dodge")
	world.fx.say(row["line"], global_position + Vector2(0, -34))
	var stone := Sprite2D.new()
	stone.texture = WorldArt.texture("pebbles", "pebbles", STONE)
	stone.z_index = 1
	get_parent().add_child(stone)
	var from := global_position + Vector2(0, -14)
	var lands := foe.global_position + foe.chest if is_instance_valid(foe) else from
	var flies := stone.create_tween()
	flies.tween_method(func(share: float) -> void: stone.global_position = (from.lerp(lands, share) - Vector2(0, sin(share * PI) * ARC)).round(), 0.0, 1.0, FLIES_S)
	flies.tween_callback(stone.queue_free)
	flies.tween_callback(_lands)


func _lands() -> void:
	var stings := is_instance_valid(foe) and not foe.dying and foe.state != EnemyState.YIELD and int(foe.fighter["hp"]) > 1
	if stings:
		foe.wounds.chip(1, Color.WHITE)
		foe.wounds.daze(1)
		if Mercy.talks(foe.fighter["id"]):
			var ows: Array = Renown.data()["stone"]["ows"]
			world.fx.say(ows.pick_random(), foe.global_position + Vector2(0, foe.drawing.bar_at - 12.0))
	told.call(stings)
