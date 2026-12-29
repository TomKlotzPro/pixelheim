class_name Whale
extends Node2D
## areas: travel field night +saltmere*
## One pass of the old whale off Saltmere, as WhalePass tells it. What of her
## lies under the sea is on the ground's picture and darkens the water itself
## (shaders/whale.gdshader), so the swell and the moon go on over her; what
## stands over it is drawn among the actors, on her own line of the water. She
## blocks nothing and nobody is told of her. With Reduce motion she passes as
## calmly, and no spray flies.

## Her sheets (tools/hand/whale.py): in each, how many drawings, how many to a
## row, and the spot of the water it hangs from.
const FOLDER := "res://assets/whale/"
## Seconds to a beat of her tail, and of her calf's; the drawing her swimming
## begins and ends on, her tail level, as it is while she comes up.
const BEAT := 3.6
const CALF_BEAT := 1.7
const LEVEL := 6
## Seconds she takes to come into sight, and into the deep.
const COMES := 3.0
const GOES := 5.0
## Drawings a second of a breath.
const BREATH_FPS := 5.0
## Her tail's 24 drawings: up in so many seconds, long in the air, then down.
const RISES := 2.8
const STANDS := 3.0
const STANDS_FROM := 10
const STANDS_TO := 15
## How loud her breath and her tail are close by, and how much softer for each
## pixel off.
const NEAR_DB := -7.0
const FAR_DB := -0.06

static var _says: Dictionary
## Those read, by name: let go as another map is drawn (WhaleLayer).
static var _sheets := {}

var view: MapView
var way := ""
var seconds := 0.0
## Each part of the picture, by name.
var _parts := {}
var _heard := {}
## breaths() of her way.
var _breaths: Array[Dictionary] = []


## Her sheets' names.
static func sheets() -> Array:
	if _says.is_empty():
		_says = SaveCodec.parse_json(FileAccess.get_file_as_string(FOLDER + "whale.json"))
	return _says.keys()


## One of them, read once.
static func sheet(of_name: String) -> Texture2D:
	if not _sheets.has(of_name):
		_sheets[of_name] = load(FOLDER + of_name + ".png")
	return _sheets[of_name]


static func forget() -> void:
	_sheets.clear()


## The one off `of_view`'s shore, null while the sea is empty.
static func of(of_view: MapView) -> Whale:
	return of_view.ground.get_node_or_null("whale") as Whale if of_view != null and is_instance_valid(of_view.ground) else null


## A pass begins, `from` so many seconds into it.
static func pass_by(of_view: MapView, by: String, from := 0.0) -> Whale:
	sheets()
	var whale := Whale.new()
	whale.name = "whale"
	whale.view = of_view
	whale.way = by
	whale.seconds = from
	of_view.ground.add_child(whale)
	return whale


func _ready() -> void:
	var dark := ShaderMaterial.new()
	dark.shader = preload("res://shaders/whale.gdshader")
	for part: String in ["ring", "calf_under", "under"]:
		_add(self, part)
		if part != "ring":
			_parts[part].material = dark.duplicate()
	for part: String in ["over", "calf_over", "breath", "calf_breath"]:
		_add(view.actors, part)
		if part != "over":
			# Lit by its hour, but never rimmed: a low sun set fire to a breath and
			# made a little boat of the calf.
			_parts[part].material = Relief.material(Relief.PLAIN, false)
	_breaths = breaths(way)
	_show()


func _add(to: Node2D, part: String) -> void:
	var sprite := Sprite2D.new()
	sprite.centered = false
	sprite.visible = false
	sprite.add_to_group("decor")
	_parts[part] = sprite
	to.add_child(sprite)


func _exit_tree() -> void:
	for part: Variant in _parts.values():
		if is_instance_valid(part):
			(part as Node).queue_free()


func _physics_process(delta: float) -> void:
	seconds += delta
	_show()


func _show() -> void:
	var her := WhalePass.now(way, seconds)
	if her.is_empty():
		queue_free()
		return
	var act: String = her["act"]
	var of: float = her["of"]
	var at: Vector2 = her["at"]
	var seen := minf(seconds / COMES, 1.0)
	for part: Sprite2D in _parts.values():
		part.hide()
	match act:
		"swim", "sink":
			if act == "sink":
				seen = 1.0 - of / WhalePass.SINKS
			elif way == "far":
				seen *= clampf((WhalePass.FAR - of) / GOES, 0.0, 1.0)
			_draw_part("under", "north_under" if way == "far" else "swim_under", _beat(of, BEAT) + LEVEL + (4 if act == "swim" else 0), at, seen)
		"roll":
			_draw_part("under", "roll_under", int(of * WhalePass.FPS), at)
			_draw_part("over", "roll_over", int(of * WhalePass.FPS), at)
		"dive":
			var frame := dives(of)
			_draw_part("under", "dive_under", frame, at, minf(of, 1.0))
			_draw_part("over", "dive_over", frame, at)
			if frame >= 18:
				_sound("tail", "bucket_fill", 0.5, at)
		"ring":
			_draw_part("ring", "ring", int(of / WhalePass.RING * 10.0), at)
	var calf := WhalePass.calf(way, seconds)
	if not calf.is_empty():
		if calf["act"] == "roll":
			var frame := int(float(calf["of"]) * WhalePass.FPS)
			_draw_part("calf_under", "calf_roll_under", frame, calf["at"])
			_draw_part("calf_over", "calf_roll_over", frame, calf["at"])
		else:
			_draw_part("calf_under", "calf_swim_under", _beat(calf["of"], CALF_BEAT, 6), calf["at"], seen)
	_breathe()


## Which of the `count` drawings of a beat, `of` seconds into the swim.
static func _beat(of: float, lasts: float, count := 8) -> int:
	return int(of / lasts * count) % count


## Which drawing of her tail, `of` seconds into the dive.
static func dives(of: float) -> int:
	if of < RISES:
		return int(of / RISES * STANDS_FROM)
	if of < RISES + STANDS:
		return STANDS_FROM + int((of - RISES) / STANDS * (STANDS_TO - STANDS_FROM))
	return mini(STANDS_TO + int((of - RISES - STANDS) / (WhalePass.TAIL - RISES - STANDS) * (24 - STANDS_TO)), 23)


## Her breath, and her calf's: each stands where it was breathed, the wind's.
func _breathe() -> void:
	for each: Dictionary in _breaths:
		var into := seconds - float(each["when"])
		var small: bool = each["calf"]
		var part := "calf_breath" if small else "breath"
		if into < 0.0 or into >= int(_says[part]["frames"]) / BREATH_FPS:
			continue
		if not GameState.settings.reduce_motion:
			_draw_part(part, part, int(into * BREATH_FPS), each["at"])
			# In front of whoever breathed it.
			_parts[part].position.y += 1.0
			_parts[part].offset.y -= 1.0
		_sound("breath %s" % each["when"], "douse", 1.0 if small else 0.62, each["at"], -8.0 if small else 0.0)
	if way == "far":
		# Where she only breathes, the sea opens a little.
		for each: Dictionary in _breaths:
			var into := seconds - float(each["when"])
			if into >= 0.0 and into < WhalePass.RING:
				_draw_part("ring", "ring", int(into / WhalePass.RING * 10.0), each["at"])


## Every breath of a pass by `by`: {"when", "at", "calf" whether it is the
## calf's}.
static func breaths(by: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for when: float in WhalePass.BREATHS[by]:
		out.append({"when": when, "at": Vector2(WhalePass.now(by, when)["at"]) + WhalePass.BLOWHOLE[by], "calf": false})
	if by == "bay":
		for from: float in WhalePass.CALF_ROLLS:
			out.append({"when": from + 1.0, "at": Vector2(WhalePass.calf(by, from + 1.0)["at"]) + WhalePass.BLOWHOLE[by] * 0.3, "calf": true})
	return out


## `part` shows drawing `frame` of `sheet_name`, hung on the water `at`.
func _draw_part(part: String, sheet_name: String, frame: int, at: Vector2, seen := 1.0) -> void:
	var sprite: Sprite2D = _parts[part]
	var says: Dictionary = _says[sheet_name]
	var count := int(says["frames"])
	var per := mini(int(says["per"]), count)
	sprite.texture = sheet(sheet_name)
	sprite.hframes = per
	sprite.vframes = ceili(count / float(per))
	sprite.frame = frame % count
	sprite.offset = -Vector2(says["foot"][0], says["foot"][1])
	sprite.position = at
	if part.ends_with("under"):
		(sprite.material as ShaderMaterial).set_shader_parameter("seen", seen)
	sprite.show()


## Heard once a pass, softer the further off the hero is.
func _sound(once: String, event: String, tuned: float, at: Vector2, db := 0.0) -> void:
	if _heard.has(once):
		return
	_heard[once] = true
	# Without the packs these are the game's own chime and thud: rather nothing.
	if String(Sound.takes_of(event)[0]).begins_with("sfx/"):
		return
	var world := get_tree().current_scene as World
	if world != null and world.view == view:
		Sound.play(event, false, tuned, NEAR_DB + FAR_DB * world.player.global_position.distance_to(to_global(at)) + db)


## The report's whale=: the way, what she does and the second of it, and her
## calf: bay roll 12 calf swim.
func describe() -> String:
	var calf := WhalePass.calf(way, seconds)
	return "%s %s %d%s" % [way, WhalePass.now(way, seconds).get("act", "gone"), int(seconds), " calf " + calf["act"] if not calf.is_empty() else ""]
