class_name ThroneSeat
extends Node2D
## areas: rooms +town_house*
## The hero sitting, face on: their own drawing in what they wear, less their
## thighs, which one doesn't see from the front. They are there until they do
## anything at all; the hero that walks waits before the throne, unseen.

## Where the coat ends in a person's cell (FigureArt's rig), and the rows of leg
## under it that sitting hides.
const HIPS := 32
const THIGHS := 3
## The throne's foot under the soles: they hang.
const HANG := 6

var hero: Player
var _halves: Array[Sprite2D] = []
## The way they walked in: held on, it only pushes them deeper in.
var _into: String


## Who sits in `world`'s hall, null for nobody.
static func taken(world: World) -> ThroneSeat:
	for node in world.view.actors.get_children():
		if node is ThroneSeat and not node.is_queued_for_deletion():
			return node
	return null


## The foot of what stands on `cell`.
static func foot(cell: Vector2i) -> Vector2:
	return Vector2(MapView.center(cell).x, (cell.y + 1) * MapView.TILE)


func _ready() -> void:
	var ground := int(FigureArt.table(FigureArt.RIG)["ground"])
	for half: Vector2i in [Vector2i(0, HIPS), Vector2i(HIPS + THIGHS, HeroArt.CELL)]:
		var part := Sprite2D.new()
		part.region_enabled = true
		part.region_rect = Rect2(0, half.x, HeroArt.CELL, half.y - half.x)
		part.centered = false
		part.position = Vector2(-HeroArt.CELL / 2.0, half.x - ground - HANG + (THIGHS if half.x == 0 else 0))
		part.material = Npc.rim_material()
		add_child(part)
		_halves.append(part)
	_dress()
	# Mira's mantle is put on them sitting.
	GameState.inventory_changed.connect(_dress)
	_breathe()
	_into = hero.gait.heading
	hero.drawing.show_shadow(false)
	hero.sprite.hide()


func _process(_delta: float) -> void:
	if String(hero.sprite.animation).begins_with("idle"):
		_breathe()
	elif not hero.gait.walking or hero.gait.heading != _into:
		queue_free()


func _dress() -> void:
	for part in _halves:
		part.texture = HeroArt.texture(GameState.upkeep.hero_clad())


## The hero's own breath, turned to the hall.
func _breathe() -> void:
	for part in _halves:
		part.region_rect.position.x = FigureArt.drawn("idle", hero.sprite.frame) * HeroArt.CELL


func _exit_tree() -> void:
	if is_instance_valid(hero):
		hero.drawing.show_shadow(not hero.dead)
		hero.sprite.show()
