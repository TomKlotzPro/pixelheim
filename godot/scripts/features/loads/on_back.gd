class_name OnBack
extends Sprite2D
## areas: town travel combat
## What the hero carries on their back (Loads), on a courier's small frame of ash
## (tools/hand/loads.py): drawn behind them or over them by the way they face, going
## with their back at every step, its straps over their shoulders. It hangs from the
## hero's own sprite, which it follows; on their dragon it sits with the rider (Ride).

const FAMILY := "loads"
## The pictures of each look, one for each of the rig's ways.
const WAYS: Array[String] = ["front", "side", "back", "quarter", "away"]
## From the middle of the hero's cell: the ground under them, and what a roll turns round.
const GROUND := 16.0
const MIDDLE := Vector2(0, 5)
## Fallen, it stands on the ground beside them.
const FALLEN := Vector2(-17, 0)
## What breathes looks about it, so many seconds each way.
const LOOKS_S := 2.6

## It got down, and its basket is empty (Runaway).
static var gone := false
## How high a knock has sent it, in pixels (LoadRoad).
static var knocked := 0.0

## Whether it is over the hero now, or behind them.
var over := false
var straps := Sprite2D.new()
var _steam := LoadSteam.new()


static func hang(on: Node2D) -> OnBack:
	var carried := OnBack.new()
	carried.name = "on_back"
	on.add_child(carried)
	on.add_child(carried.straps)
	return carried


func _init() -> void:
	centered = false
	straps.centered = false
	# Lit at night as whoever carries it.
	material = Npc.rim_material()
	straps.material = material
	add_child(_steam)


func _ready() -> void:
	var hero := get_parent() as AnimatedSprite2D
	if hero != null:
		hero.frame_changed.connect(follow)
		hero.animation_changed.connect(follow)


func _physics_process(_delta: float) -> void:
	follow()


## As the hero stands now (on their dragon, Ride says how): asked too as it changes
## hands, the world held by what is said of it.
func follow() -> void:
	var hero := get_parent() as AnimatedSprite2D
	if hero == null:
		return
	var id := Loads.on_back(GameState.post)
	var action := String(hero.animation).get_slice("_", 0)
	if id != "" and action == "death":
		visible = true
		straps.visible = false
		_lay(self, Loads.row(id)["thing"], look(id, Loads.hurt(id, GameState)), [0, 0, 0], false, FALLEN)
		return
	wear(id, String(hero.animation).trim_prefix(action + "_"), FigureArt.drawn(action, hero.frame), Vector2(0, Wading.sunk(hero)))
	show_behind_parent = not over


## Load `id` ("" for none) on a back facing `way` (one of Gait's eight) in the rig's
## `column`, the middle of whose cell is `at`.
func wear(id: String, way: String, column: int, at: Vector2) -> void:
	visible = id != ""
	straps.visible = visible
	if not visible:
		return
	var piece: String = Loads.row(id)["thing"] + "_back"
	var facing: String = HeroArt.FACINGS[way]
	var said := WorldArt.about(FAMILY, "straps")
	var moved: Array = said["bob"][facing][column]
	var mirrored := way.ends_with("left")
	over = facing in said["over"] or WorldArt.about(FAMILY, piece).has("shoulder")
	straps.visible = not over
	_lay(self, piece, (2 if gone else look(id, Loads.hurt(id, GameState))) * WAYS.size() + WAYS.find(facing), moved, mirrored, at - Vector2(0, roundf(knocked)))
	_lay(straps, "straps", WAYS.find(facing), moved, mirrored, at)
	_steam.rises(Loads.heat(id, GameState), offset.y)


## Which of its pictures load `id` shows, `hurt` or not: broken, opened, or looking
## about it. The last of one that breathes is its empty basket (`gone`).
static func look(id: String, hurt: bool) -> int:
	if Loads.row(id)["kind"] in ["alive", "somebody"]:
		return int(GameClock.played() / LOOKS_S) % 2
	return mini(int(hurt), int(WorldArt.about(FAMILY, Loads.row(id)["thing"])["frames"]) - 1)


static func _lay(sprite: Sprite2D, piece: String, frame: int, moved: Array, mirrored: bool, at: Vector2) -> void:
	var foot := WorldArt.foot(FAMILY, piece)
	var side := -1.0 if mirrored else 1.0
	sprite.texture = WorldArt.texture(FAMILY, piece, frame)
	sprite.flip_h = mirrored
	sprite.offset = Vector2(foot.x - WorldArt.size(FAMILY, piece).x if mirrored else -foot.x, GROUND - foot.y)
	sprite.rotation = float(moved[2]) * PI / 2.0 * side
	sprite.position = at + MIDDLE + (Vector2(float(moved[0]) * side, float(moved[1])) - MIDDLE).rotated(sprite.rotation)
