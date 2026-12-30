class_name ChestNeedle
extends Node2D
## areas: field
## The smuggler's compass at work (Uniques): a needle by the hero's feet that
## points at the nearest shut chest of the map, in no fight, and lies down
## once they stand by it. Nothing shut, no needle.

const OUT := 20.0
const NEAR := 2.0 * MapView.TILE
## Half its length and its width, and its two ends.
const LONG := 8
const WIDE := 4.0
const RED := Color("d8452e")
const PALE := Color("f4e6c0")

var hero: Player
var _looks_in := 0.0
## The way it points, an angle.
var _points := 0.0
## Where the chest stands, Vector2.INF for none.
var goal := Vector2.INF


func _ready() -> void:
	z_index = Foes.OVER_TAGS - 1
	material = Lights.unshaded()


func _process(delta: float) -> void:
	_looks_in -= delta
	if _looks_in <= 0.0:
		_looks_in = 0.5
		goal = nearest(hero.world.map.id, hero.global_position)
	visible = goal != Vector2.INF and goal.distance_to(hero.global_position) > NEAR and not hero.world.foes.in_fight()
	if visible:
		var way := hero.global_position.direction_to(goal)
		position = (way * OUT).round()
		var turned := snappedf(way.angle(), TAU / 32.0)
		if turned != _points:
			_points = turned
			queue_redraw()


## The middle of the nearest shut chest on `map_id` from `from`, Vector2.INF
## with none left: chests alone, never a find a quest asks for.
static func nearest(map_id: String, from: Vector2) -> Vector2:
	var out := Vector2.INF
	for chest: Dictionary in Interactables.chests_on(map_id):
		var at := MapView.center(Vector2i(int(chest["x"]), int(chest["y"])))
		if String(chest.get("look", "")) == "chest" and int(chest["x"]) >= 0 and not chest.has("quest") and not GameState.spoils.is_opened(chest) \
				and (out == Vector2.INF or at.distance_to(from) < out.distance_to(from)):
			out = at
	return out


## Laid on the art's own pixels, whichever way it points.
func _draw() -> void:
	for y in range(-LONG, LONG + 1):
		for x in range(-LONG, LONG + 1):
			var at := Vector2(x, y).rotated(-_points)
			var half := WIDE * (1.0 - absf(at.x) / LONG)
			if absf(at.y) <= half:
				draw_rect(Rect2(x, y, 1, 1), UiStyle.NIGHT if absf(at.y) > half - 1.3 else (RED if at.x > 0.0 else PALE))
