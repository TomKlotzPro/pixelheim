class_name SummitBeast
extends Node2D
## areas: travel story combat +summit*
## Fafnyr at the top of his mountain: he isn't guarding it, he is tied to it.
## A chain goes from his collar to each of three things the old kings left
## (HOLDS): the foot of their throne, their winch, and a stone in the middle of
## their floor. Nobody there, he looks at the lights.
## Whoever plays him says what he does (`plays`), which way he looks (`way`),
## how hard he pulls (`pull`) and what has let go of him (`lets_go`).

## Where he stands, his feet, in the map's pixels.
const AT := Vector2(272, 262)
const SPEC := {"sheet": "bosses/fafnyr", "family": "ours"}
const FREE := {"sheet": "bosses/fafnyr_free", "family": "ours"}
## What holds him: each work (SummitView.WORKS), and where its ring is from its
## foot.
const HOLDS: Array[String] = ["throne", "winch", "ringstone"]
## The cells he takes up, whichever way he looks: nobody walks through him.
const TAKES_UP := Rect2i(14, 15, 6, 2)
const CELL := Vector2i(208, 144)
const LINE := 14

var body := AnimatedSprite2D.new()
var lit := AnimatedSprite2D.new()
## Each hold's chain, until it has let go.
var chains := {}
## How hard he pulls on them, 0 (they lie on the floor) to 1.
var pull := 0.0
## How far off the ground he is, for a beat of his wings.
var up := 0.0:
	set(value):
		up = value
		body.position.y = -roundf(value)
		lit.position.y = body.position.y

static var _collars: Array = []


func _init() -> void:
	name = "summit_beast"
	position = AT
	if _collars.is_empty():
		_collars = JSON.parse_string(FileAccess.get_file_as_string(SummitView.DIR + "collar.json"))


func _ready() -> void:
	body.sprite_frames = Figures.frames(SPEC)
	lit.sprite_frames = FigureArt.lit(SPEC)
	body.material = Juice.fighter_material()
	lit.material = Lights.unshaded()
	var foot: Array = FigureArt.about(SPEC["sheet"])["foot"]
	for part: AnimatedSprite2D in [body, lit]:
		part.centered = false
		part.offset = -Vector2(foot[0], foot[1])
		add_child(part)
	var solid := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	var floor_of := Rect2(Vector2(TAKES_UP.position) * 16.0 - AT, Vector2(TAKES_UP.size) * 16.0)
	capsule.radius = floor_of.size.y / 2.0
	capsule.height = floor_of.size.x
	shape.shape = capsule
	shape.rotation = PI / 2.0
	shape.position = floor_of.get_center()
	solid.add_child(shape)
	add_child(solid)
	for hold in HOLDS:
		var chain := SummitChain.new(self, hold)
		chains[hold] = chain
		add_sibling.call_deferred(chain)
	plays("idle", "up")


## What he does (a boss's own: idle, walk, windup, attack, hurt, roar, death)
## and which way he looks: "right" or "left" towards us, "up" or "up_left" away.
func plays(what: String, way := "right", speed := 1.0) -> void:
	var anim := "%s_%s" % [what, way]
	for part: AnimatedSprite2D in [body, lit]:
		if part.sprite_frames != null and part.sprite_frames.has_animation(anim):
			part.play(anim, speed)


func _process(_delta: float) -> void:
	if lit.sprite_frames != null and lit.animation == body.animation and lit.frame != body.frame:
		lit.frame = body.frame


## Where the chain hangs from his collar now, from his feet.
func collar() -> Vector2:
	var frame := body.sprite_frames.get_frame_texture(body.animation, body.frame) as AtlasTexture
	var at := Vector2i(frame.region.position) / CELL
	var turned := String(body.animation).contains("left")
	var column := (LINE - 1 - at.x if turned else at.x) + at.y / 2 * LINE
	var row: Array = _collars[at.y % 2]
	var said: Array = row[mini(column, row.size() - 1)]
	return Vector2(-float(said[0]) if turned else float(said[0]), float(said[1]) - up)


## `hold` has let go of him: its chain falls where it lies.
func lets_go(hold: String) -> void:
	if chains.has(hold):
		(chains[hold] as SummitChain).fall()
		chains.erase(hold)


## The collar off him: he is drawn without it from now on.
func freed() -> void:
	for hold: String in chains.keys():
		lets_go(hold)
	body.sprite_frames = Figures.frames(FREE)
	lit.sprite_frames = FigureArt.lit(FREE)
