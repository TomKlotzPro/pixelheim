class_name Firework
extends MeshInstance2D
## areas: town night story +fireworks*
## One rocket over the village and the burst it goes up to, drawn by
## shaders/fireworks.gdshader: here are only the kinds there are, their colours
## and how bright each is on what stands under it (FireworkShow keeps them).

## Seconds going up; with Reduce motion none does, and it opens at once.
const RISES := 1.5
## The kinds, in the shader's order: how many sparks, how far and how they are
## thrown, how they fall, how long their tails are and how long they last.
const KINDS: Dictionary[String, Dictionary] = {
	"chrysanthemum": {"sparks": 88.0, "tail": 20.0, "reach": 70.0, "drag": 1.9, "fall": 5.0, "trail": 0.55, "lasts": 2.9},
	"willow": {"sparks": 56.0, "tail": 31.0, "reach": 62.0, "drag": 1.4, "fall": 13.0, "trail": 1.5, "lasts": 4.8},
	"ring": {"sparks": 80.0, "tail": 12.0, "reach": 68.0, "drag": 2.1, "fall": 4.0, "trail": 0.3, "lasts": 2.5},
	"crossette": {"sparks": 48.0, "tail": 20.0, "reach": 64.0, "drag": 1.6, "fall": 5.0, "trail": 0.45, "lasts": 2.9},
	"double": {"sparks": 100.0, "tail": 17.0, "reach": 72.0, "drag": 1.9, "fall": 4.5, "trail": 0.42, "lasts": 2.8},
	"palm": {"sparks": 13.0, "tail": 70.0, "reach": 72.0, "drag": 1.4, "fall": 14.0, "trail": 1.2, "lasts": 3.6},
	"glitter": {"sparks": 96.0, "tail": 16.0, "reach": 64.0, "drag": 1.8, "fall": 6.0, "trail": 0.45, "lasts": 4.2},
}
## From white-hot to nearly out: the crown's red and gold, and each cloth a
## country's flag can have (realm.json's `cloths`); teal and cream are the title
## painting's (TitleRockets).
const TONES: Dictionary[String, Array] = {
	"gold": ["fff0b8", "f8c65c", "cf8428", "74421f"],
	"red": ["ffd8b8", "ff6e50", "d42c38", "701c30"],
	"blue": ["d2f0ff", "62aeff", "2f68dc", "223a86"],
	"green": ["ecffc4", "8cd860", "3a9c4a", "1d5340"],
	"plum": ["f6d6ff", "c47cf0", "8640c0", "44246e"],
	"teal": ["e2fff0", "7ee0cc", "2f9a9a", "1c4c5e"],
	"cream": ["fffdf2", "ffeccc", "dcab8c", "7c4c5c"],
}
const CORNERS: Array[Vector2] = [Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN]
const TURNS: Array[int] = [0, 1, 2, 0, 2, 3]
## Quads enough for the kind that has the most (its sparks by its tail).
const QUADS := 1760
## Its light comes up as it opens and goes down, slowly: never a flash. With
## Reduce motion it takes its time.
const LIGHT_UP := 0.25
const LIGHT_SLOW := 0.9
const LIGHT_DOWN := 2.0

static var _quads: ArrayMesh

var kind := ""
var colour := ""
var seconds := 0.0
var lasts := 0.0
var water: MeshInstance2D
var _still := false


## `shot` is one of FireworkNight.programme's, opening at `at`, lit at `from`;
## its `made`, when it has one, says how its kind is made otherwise.
func _init(shot: Dictionary, at: Vector2, from: Vector2, still: bool) -> void:
	_still = still
	kind = shot["kind"]
	colour = shot["colour"]
	var made: Dictionary = KINDS[kind].merged(shot.get("made", {}), true)
	lasts = made["lasts"] * shot.get("slow", 1.0)
	position = at.round()
	z_index = 9
	light_mask = 0
	mesh = _sparks()
	var look := ShaderMaterial.new()
	look.shader = preload("res://shaders/fireworks.gdshader")
	for says: String in made:
		look.set_shader_parameter(says, made[says])
	look.set_shader_parameter("reach", made["reach"] * shot.get("big", 1.0))
	look.set_shader_parameter("lasts", lasts)
	look.set_shader_parameter("kind", KINDS.keys().find(kind))
	look.set_shader_parameter("seed", shot["seed"])
	look.set_shader_parameter("lit_at", (from - at).round())
	look.set_shader_parameter("still", still)
	look.set_shader_parameter("tones", _tones(colour))
	look.set_shader_parameter("others", _tones(shot["other"]))
	material = look
	seconds = RISES if still else 0.0


## The same in the water at `at`, for the one who adds it under the ground.
func mirrored(at: Vector2) -> MeshInstance2D:
	water = MeshInstance2D.new()
	water.mesh = mesh
	water.light_mask = 0
	water.position = at.round()
	water.material = material.duplicate()
	(water.material as ShaderMaterial).set_shader_parameter("mirrored", true)
	return water


static func _tones(of: String) -> PackedVector3Array:
	var out := PackedVector3Array()
	for hex: String in TONES[of]:
		var tone := Color(hex)
		out.append(Vector3(tone.r, tone.g, tone.b))
	return out


## The tone it throws on the village.
func tint() -> Color:
	return Color(TONES[colour][1])


## How much light it gives now, 0..1.
func shine() -> float:
	var open := seconds - RISES
	var up := LIGHT_SLOW if _still else LIGHT_UP
	return smoothstep(0.0, up, open) * (1.0 - smoothstep(up, LIGHT_DOWN, open))


func opened() -> bool:
	return seconds >= RISES


func over() -> bool:
	return seconds >= RISES + lasts


func burn(delta: float) -> void:
	seconds += delta
	var now := seconds - RISES if _still else seconds
	(material as ShaderMaterial).set_shader_parameter("seconds", now)
	if is_instance_valid(water):
		(water.material as ShaderMaterial).set_shader_parameter("seconds", now)


func _exit_tree() -> void:
	if is_instance_valid(water):
		water.queue_free()


## So many quads, each its number: the same for every rocket.
static func _sparks() -> ArrayMesh:
	if _quads != null:
		return _quads
	# Filled in place: it is made as the first goes up, in the middle of play.
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	points.resize(QUADS * 4)
	uvs.resize(QUADS * 4)
	indices.resize(QUADS * 6)
	for i in QUADS:
		for corner in 4:
			points[i * 4 + corner] = Vector2(i, 0)
			uvs[i * 4 + corner] = CORNERS[corner]
		for at in 6:
			indices[i * 6 + at] = i * 4 + TURNS[at]
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	_quads = ArrayMesh.new()
	_quads.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_quads.custom_aabb = AABB(Vector3(-240, -240, -1), Vector3(480, 480, 2))
	return _quads
