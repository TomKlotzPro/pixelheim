class_name Starlings
extends MeshInstance2D
## areas: travel field +greyhold*
## One flight of the starlings over Greyhold: some seven hundred that turn as
## one, high over the roofs, their shadows running over the ground a little way
## off; then they pour down behind the keep, a few late ones after. Where each
## is at each second is shaders/starlings.gdshader's to work out: the flock
## follows a few slow curves, each bird by its own delay. They keep near
## whoever watches. With Reduce motion fewer come, and slower.

const COUNT := 720
## How long a flight lasts, when all have come, and when the first go down.
const LASTS := 67.0
const COME := 9.0
const ROOST := 50.0
## Where they fly round: this much of the way from the city's heart, over the
## keep, to a little above the middle of what the player sees, their shadows
## then on the ground before them; and how fast that follows.
const HEART := Vector2(592, 190)
const NEAR := 0.88
const ABOVE := Vector2(0, -38)
## The city: they never follow anyone out of it.
const CITY := Rect2(170, 110, 620, 420)
const FOLLOWS := 0.3
## With Reduce motion, how many of them come and how fast time goes for them.
const FEW := 0.35
const SLOW := 0.5

var seconds := 0.0
var _home := Vector2.INF


## The flock over `view`, null while there is none.
static func of(view: MapView) -> Starlings:
	return view.props.get_node_or_null("starlings") as Starlings if view != null and is_instance_valid(view.props) else null


## A flight begins, `from` so many seconds into it.
static func come_over(view: MapView, from := 0.0) -> void:
	var flock := Starlings.new()
	flock.name = "starlings"
	flock.seconds = from
	view.props.add_child(flock)


## A quad a bird, after one for each one's shadow: its number at all four
## corners, and in their UV which of the two it is.
func _init() -> void:
	z_index = 9
	light_mask = 0
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	for shadow: int in [1, 0]:
		for i in COUNT:
			var first := points.size()
			var number := Vector2(i, 0)
			var says := Vector2(2 * shadow, 0)
			points.append_array([number, number, number, number])
			uvs.append_array([says, says + Vector2.RIGHT, says + Vector2.ONE, says + Vector2.DOWN])
			indices.append_array([first, first + 1, first + 2, first, first + 2, first + 3])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var laid := ArrayMesh.new()
	laid.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	laid.custom_aabb = AABB(Vector3(-600, -600, -1), Vector3(2200, 1900, 2))
	mesh = laid
	var look := ShaderMaterial.new()
	look.shader = preload("res://shaders/starlings.gdshader")
	material = look


func _process(delta: float) -> void:
	var still: bool = GameState.settings.reduce_motion
	seconds += delta * (SLOW if still else 1.0)
	if seconds > LASTS:
		queue_free()
		return
	var world := get_tree().current_scene as World
	if world == null:
		return
	var seen := world.lights.world_view()
	var want := HEART.lerp(to_local(seen[0] + seen[1] / 2.0) + ABOVE, NEAR).clamp(CITY.position, CITY.end)
	_home = want if _home == Vector2.INF else _home.lerp(want, 1.0 - exp(-delta * FOLLOWS))
	var look := material as ShaderMaterial
	look.set_shader_parameter("seconds", seconds)
	look.set_shader_parameter("home", _home)
	look.set_shader_parameter("share", FEW if still else 1.0)


## The report's starlings=: what they do, and the second of it.
func describe() -> String:
	return "%s %d" % ["come" if seconds < COME else ("turn" if seconds < ROOST else "roost"), int(seconds)]
