class_name WardenHall
extends Node2D
## areas: dungeon combat +shafts*
## The Seam Warden's hall as it changes under it (WardenRun says when): what
## lies loose broken, a wall giving way with the place behind it shown, the
## roof's stones, each place's own light. The floor is painted once as it will
## be with every wall down (WardenHallLayer); a wall gone, its part of that
## picture is laid over the hall's.

## How many cells round what gives way the picture changes with it.
const ROUND := 3
const FELLED := Color(0.62, 0.57, 0.52)

var view: MapView
## DungeonArt's work for the hall with every wall down, {} when they are.
var open_work := {}


func _init(of_view: MapView, work: Dictionary) -> void:
	view = of_view
	open_work = work
	name = "warden_hall"


static func of(on: MapView) -> WardenHall:
	return on.dungeon_objects.get_node_or_null("warden_hall") as WardenHall if on != null and is_instance_valid(on.dungeon_objects) else null


## What lay loose on `cell`, run over.
static func smash(world: World, cell: Vector2i) -> void:
	world.map.grid[cell] = "floor"
	BlockersLayer.reopen(world.view, cell)
	if world.view.prop_nodes.has(cell):
		world.view.prop_nodes[cell].queue_free()
		world.view.prop_nodes.erase(cell)
	Sound.play("ruin_falls")
	world.fx.dust(Packs.middle(cell))


## `wall` struck too soon: it gives a little, and holds.
static func holds(world: World, wall: Dictionary) -> void:
	world.messages.flash(Text.t("The rock shifts, and holds. There is weight on it yet, west and south."))
	for cell in WardenRun.cells_of(wall["plug"]):
		world.fx.dust(Packs.middle(cell))


## `wall` gone, for good: its cells and the place behind it as the map's own
## picture has them, walked from now on.
static func open(world: World, wall: Dictionary) -> void:
	var map: MapData = world.map
	# The way out is kept by the Warden's having gone by it (WardenLeaves): a
	# hero who left as it stood there would find nothing to set it running.
	if not wall.has("after"):
		GameState.mark_seen(WardenRun.seen_id(wall))
	var whole := MapData.load_by_id(map.id)
	var cells := WardenRun.cells_of(wall["plug"] + wall["room"])
	for cell in cells:
		map.grid[cell] = whole.grid[cell]
		for named: String in ["regions", "pieces", "notes"]:
			if (whole.get(named) as Dictionary).has(cell):
				(map.get(named) as Dictionary)[cell] = (whole.get(named) as Dictionary)[cell]
	_reblock(world.view, cells)
	var hall := of(world.view)
	if hall != null:
		hall.show_open(wall)
	for cell in WardenRun.cells_of(wall["plug"]):
		world.fx.dust(Packs.middle(cell))
	Sound.play("ruin_falls")
	world.camera_rig.shake(9.0, 0.7)
	for friend in world.friends():
		friend.ground_changed()
	for node: Node in world.get_tree().get_nodes_in_group("mobs"):
		if node is Enemy:
			(node as Enemy).route.ground_changed()


## What blocks a step on `cells` and round them, as the map now stands.
static func _reblock(view: MapView, cells: Array[Vector2i]) -> void:
	var round_them := {}
	for cell in cells:
		for step in WardenRun.cells_of([[cell.x - 1, cell.y - 1, 3, 3]]):
			round_them[step] = true
	for cell: Vector2i in round_them:
		if view.data.grid.has(cell):
			view.tile_layer.erase_cell(cell)
			BlockersLayer.lay(view.tile_layer, view.data, cell, not WorldTiles.is_walkable(view.data.grid[cell]))


## The picture of `wall` down laid over the hall's: ground, rock, and what the
## shader knows of the rock's depth.
func show_open(wall: Dictionary) -> void:
	if open_work.is_empty():
		return
	var part := Rect2i()
	for rect: Array in wall["plug"] + wall["room"]:
		part = WardenRun.rect_of(rect) if part.size == Vector2i.ZERO else part.merge(WardenRun.rect_of(rect))
	part = part.grow(ROUND)
	part.position += Vector2i.ONE * DungeonArt.EDGE
	part = part.intersection(Rect2i(Vector2i.ZERO, view.data.size + Vector2i.ONE * DungeonArt.EDGE * 2))
	var root := view.dungeon_objects.get_parent()
	var drawn: Dictionary = root.get_meta(&"painted")
	for named: String in ["ground", "rock"]:
		var picture: Image = drawn[named]
		var pixels := Rect2i(part.position * MapView.TILE, part.size * MapView.TILE)
		picture.blit_rect(open_work[named], pixels, pixels.position)
		var layer := root.get_child(1 if named == "ground" else 3) as TileMapLayer
		((layer.tile_set.get_source(0) as TileSetAtlasSource).texture as ImageTexture).update(picture)
	var buried: Image = drawn["buried"]
	buried.blit_rect(open_work["buried"], part, part.position)
	var rock := (root.get_child(3) as TileMapLayer).material as ShaderMaterial
	(rock.get_shader_parameter("buried") as ImageTexture).update(buried)


## A stone off the roof, in its circle.
static func stone_falls(world: World, shape: PackedVector2Array, share: float) -> void:
	var mid := Vector2.ZERO
	for point in shape:
		mid += point / shape.size()
	world.fx.dust(mid)
	world.camera_rig.shake(1.5, 0.12)
	Sound.play("strike")
	for who in Fought.caught(world, Fought.inside(shape)):
		WardenBrain.crush(world, who, share, mid)


## The way out onto the hill open to the hero too, once the Warden has gone by
## it.
static func lead_out(world: World) -> void:
	var whole := MapData.load_by_id(world.map.id)
	for cell: Vector2i in whole.portals:
		if whole.portals[cell].get("mapId", "") == "blackiron":
			world.map.portals[cell] = whole.portals[cell]
