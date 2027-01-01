class_name Runaway
extends Sprite2D
## areas: travel town field
## What got out of its basket (a load that is alive, LoadRoad): it trots to what it
## saw and is happy there. Come near and it is off again, a few dashes, then it has had
## its walk and lets itself be caught: walked into, or E beside it. Left behind, it
## comes back by itself: nothing is ever lost.

signal caught

const TROT := 74.0
## Quicker than the hero, for as long as it lasts.
const DASH := 142.0
const SHY := 30.0
const HELD := 14.0
const DASHES := 3
## It catches its breath after each.
const BREATH_S := 0.55
const LOST := 15.0 * MapView.TILE
const STRIDE := 9.0
## Out of arm's reach before it can be caught, or it never leaves the basket.
const AWAY := 1.5 * MapView.TILE

var world: World
var thing := ""
var _to := Vector2.ZERO
var _pace := TROT
var _dashes := 0
var _breath := 0.0
var _ran := 0.0


static func off(at_world: World, what: String, to: Vector2i) -> Runaway:
	var out := Runaway.new()
	out.world = at_world
	out.thing = what + "_runs"
	out.centered = false
	out.material = Npc.rim_material()
	out.offset = -WorldArt.foot(OnBack.FAMILY, out.thing)
	out.position = feet(at_world.player)
	out._to = LoadsLayer.foot(to)
	var shade := Sprite2D.new()
	shade.texture = EnemyDrawing.shadow_texture(12)
	shade.material = EnemyDrawing.foot_shade()
	shade.show_behind_parent = true
	out.add_child(shade)
	at_world.view.actors.add_child(out)
	out._draw_as(0)
	return out


func _physics_process(delta: float) -> void:
	var hero := world.player
	var near := position.distance_to(feet(hero))
	if near > LOST or hero.aloft or (near < HELD and _ran > AWAY):
		hold()
		return
	var left := _to - position
	if left.length() > 1.0:
		var step := left.limit_length(_pace * delta)
		position += step
		_ran += step.length()
		if absf(left.x) > 1.0:
			flip_h = left.x < 0.0
		_draw_as(2 + int(_ran / STRIDE) % 2)
		_breath = BREATH_S
		return
	_breath = maxf(_breath - delta, 0.0)
	_draw_as(int(GameClock.played() * 1.6) % 2)
	if near < SHY and _dashes < DASHES and _breath <= 0.0:
		var next := _away(feet(hero))
		if next != position:
			_dashes += 1
			_to = next
			_pace = DASH
			Sound.play(Loads.row(Loads.on_back(GameState.post)).get("sound", ""))
			world.fx.dust(position)


static func feet(hero: Player) -> Vector2:
	return hero.position + Vector2(0, FigureArt.GROUND)


## In the hero's arms, and back in its basket.
func hold() -> void:
	caught.emit()
	queue_free()


## Somewhere two to four cells off and clear all the way, as far from the hero as it
## can; where it is when there is none (a corner: that is how one catches it).
func _away(from: Vector2) -> Vector2:
	var best := position
	var here := Packs.cell_of(position)
	for turn in 16:
		for cells in [4, 3, 2]:
			var cell := here + Vector2i((Vector2.RIGHT.rotated(TAU * turn / 16.0) * cells).round())
			var at := LoadsLayer.foot(cell)
			if at.distance_to(from) > maxf(best.distance_to(from), SHY) and clear(world.map, position, at):
				best = at
	return best


## Whether it can run from `from` to `to`, over open ground all the way.
static func clear(map: MapData, from: Vector2, to: Vector2) -> bool:
	for i in range(1, 9):
		if not Ways.open_ground(map, Packs.cell_of(from.lerp(to, i / 8.0))):
			return false
	return true


func _draw_as(frame: int) -> void:
	texture = WorldArt.texture(OnBack.FAMILY, thing, frame)
