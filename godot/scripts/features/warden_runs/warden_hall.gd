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
const TILE := MapView.TILE
const ART := "warden_ways"
## What each wall shows while it stands, in cells: its crack and what light is
## behind it, the props that lean on it and what has come off it, the light and
## the draught it lets into the hall (where, which way).
const CRACKS := {
	"rest": {"crack": Vector2(18.2, 9.1), "props": [["prop_left", Vector2(20.4, 9.3)], ["prop_left", Vector2(19.9, 11.6)]], "crumbs": Vector2(20.4, 10.2), "blows": Vector2.RIGHT},
	"gallery": {"crack": Vector2(24.0, 24.2), "props": [["prop_right", Vector2(22.3, 23.6)], ["prop_left", Vector2(25.8, 23.6)]], "crumbs": Vector2(24.2, 22.2), "blows": Vector2.UP},
	"out": {"crack": Vector2(40.6, 11.7), "props": [["prop_right", Vector2(38.0, 11.0)], ["prop_right", Vector2(37.6, 13.9)]], "crumbs": Vector2(37.9, 12.4), "blows": Vector2.LEFT},
}
const CRYSTAL := Color(0.42, 0.72, 1.0)
const CRACK_REACH := 78.0
const FAINT := 0.3
const DIM := Color(0.42, 0.38, 0.36)
## The rest room, in cells: what stands in it, [family, piece, where]; it was
## left as it was for supper, five places.
const REST := [
	["furniture", "bed_straw", Vector2(10.75, 7.0)], ["furniture", "bed_plain", Vector2(12.2, 7.0)], ["furniture", "bed_straw", Vector2(13.6, 7.0)],
	["furniture", "bed_plain", Vector2(15.0, 7.0)], ["furniture", "bed_straw", Vector2(16.35, 7.0)],
	["furniture", "stool", Vector2(11.9, 9.9)], ["furniture", "stool", Vector2(13.8, 9.9)], ["furniture", "table_long", Vector2(13.0, 12.0)],
	["furniture", "stool", Vector2(10.4, 11.4)], ["furniture", "stool", Vector2(15.8, 11.6)], ["furniture", "stool", Vector2(16.3, 10.3)],
]
## The cells those take, and the crystals after them, as [x, y, wide, high].
const TAKES := {
	"rest": [[10, 5, 7, 2], [11, 10, 4, 2]],
	"gallery": [[16, 27, 3, 1], [29, 27, 3, 1], [15, 29, 1, 1], [32, 28, 2, 1], [20, 31, 1, 1], [28, 31, 1, 1]],
}
const REST_LAMPS: Array[Vector2i] = [Vector2i(12, 4), Vector2i(15, 4)]
## The gallery's crystals, in cells: [piece, where, its light's reach].
const CRYSTALS := [
	["singer_1", Vector2(17.5, 28.0), 120.0], ["singer_3", Vector2(30.5, 28.0), 96.0], ["singer_5", Vector2(15.5, 30.0), 56.0], ["singer_2", Vector2(33.4, 29.4), 70.0],
	["singer_6", Vector2(20.5, 31.8), 48.0], ["singer_5", Vector2(28.5, 31.8), 52.0],
]
const CRYSTAL_LIGHTS := {"singer_1": CRYSTAL, "singer_2": Color(0.62, 0.5, 1.0), "singer_3": Color(0.35, 0.85, 0.85), "singer_5": Color(0.5, 0.95, 0.6), "singer_6": Color(1.0, 0.82, 0.45)}
## The hillside's picture (tools/hand/warden_ways.py), its first cell; what
## grows on it; and the day that comes in: where it falls, how far.
const HILL_FROM := Vector2(38, 0)
const GROWS := [
	["tuft_1", Vector2(43.4, 9.3)], ["grass_tall_1", Vector2(44.6, 14.9)], ["tuft_3", Vector2(46.9, 14.1)], ["grass_tall_2", Vector2(47.8, 9.4)], ["flower_white_1", Vector2(45.6, 13.3)],
	["tuft_2", Vector2(42.7, 14.2)], ["flower_yellow_1", Vector2(48.6, 13.6)], ["dead_small_1", Vector2(54.6, 14.8)], ["stone_1", Vector2(51.8, 7.6)], ["tuft_4", Vector2(50.2, 15.6)], ["dead_small_2", Vector2(56.2, 6.9)],
]
const DAYS := [[Vector2(49, 11.5), 250.0, 1.5], [Vector2(39, 11.5), 190.0, 1.0]]
## By night the moon's, that much of the day's.
const MOON := Color(0.55, 0.68, 1.0)
const MOON_SHARE := 0.42

var view: MapView
## DungeonArt's work for the hall with every wall down, {} when they are.
var open_work := {}
## What each standing wall shows, by its id; what takes the hour's light.
var _shown := {}
var _hill: Node2D
## How the meeting went, for the report, once the Warden is gone.
var told := ""
var _days: Array[PointLight2D] = []


func _init(of_view: MapView, work: Dictionary) -> void:
	view = of_view
	open_work = work
	name = "warden_hall"


func _ready() -> void:
	var id := String(view.data.id)
	for wall: Dictionary in WardenRun.walls(id):
		if WardenRun.is_down(id, wall):
			_dress(wall)
		else:
			_crack(wall)
	keep_hour()


## `wall` as it stands: cracked, and the light of what is behind it in the
## crack and on the floor before it. What is behind waits out of sight.
func _crack(wall: Dictionary) -> void:
	var told: Dictionary = CRACKS[wall["id"]]
	var out := Node2D.new()
	add_child(out)
	_shown[wall["id"]] = out
	var blows: Vector2 = told["blows"]
	var glows := []
	for lit: bool in [false, true]:
		var crack := WorldArt.sprite(ART, "crack_" + String(wall["id"]), lit)
		crack.position = (told["crack"] as Vector2) * TILE
		if blows == Vector2.LEFT:
			crack.scale.x = -1.0
		if lit:
			crack.material = Lights.unshaded()
			glows.append(crack)
		out.add_child(crack)
	for prop: Array in [["crumbs_1", told["crumbs"]], ["crumbs_2", (told["crumbs"] as Vector2) + Vector2(0.7, 0.9)]] + told["props"]:
		var stands := WorldArt.sprite(ART, prop[0])
		stands.position = (prop[1] as Vector2) * TILE
		out.add_child(stands)
	var tint: Color = {"rest": Lights.LAMP, "gallery": CRYSTAL, "out": Lights.SUN}[wall["id"]]
	var light := Lights.make((told["crack"] as Vector2) * TILE + blows * 26.0, CRACK_REACH, tint, 0.7, wall["id"] == "rest")
	light.set_meta("pulse", wall["id"] == "gallery")
	out.add_child(light)
	if wall["id"] == "out":
		_days.append(light)
		light.set_meta("most", 0.8)
		_hill = glows[0]
	out.set_meta("glows", [glows[0], light, light.get_meta("most", light.get_meta("energy")), out.get_child(0)])
	_glow_in_turn(wall)
	if not GameState.settings.reduce_motion:
		out.add_child(_blown((told["crack"] as Vector2) * TILE + blows * 18.0, blows, Color(0.86, 0.78, 0.68, 0.7), 5, 4.0))
	for chest: Dictionary in Interactables.chests_on(view.data.id):
		if view.chest_sprites.has(chest["id"]) and _behind(wall).has_point(Vector2i(int(chest["x"]), int(chest["y"]))):
			view.chest_sprites[chest["id"]].visible = false


## `wall`'s cracks glow little till its turn has come: the run to call is at
## the others.
func _glow_in_turn(wall: Dictionary) -> void:
	var glows: Array = _shown[wall["id"]].get_meta("glows")
	var share := 1.0 if WardenRun.gives(view.data.id, wall) else FAINT
	(glows[0] as CanvasItem).self_modulate.a = share
	(glows[3] as CanvasItem).self_modulate = Color.WHITE if share == 1.0 else DIM
	for named: String in ["most", "energy"]:
		(glows[1] as Node).set_meta(named, float(glows[2]) * share)


static func _behind(wall: Dictionary) -> Rect2i:
	return WardenRun.rect_of(wall["room"][0])


## Specks on a draught from `at`, along `way`.
static func _blown(at: Vector2, way: Vector2, colour: Color, many: int, wide: float) -> CPUParticles2D:
	var out := CPUParticles2D.new()
	out.position = at
	out.amount = many
	out.lifetime = 2.4
	out.preprocess = 2.4
	out.direction = way
	out.spread = 14.0
	out.gravity = Vector2(0, 3)
	out.initial_velocity_min = 16.0
	out.initial_velocity_max = 34.0
	out.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	out.emission_rect_extents = way.orthogonal().abs() * wide + Vector2.ONE
	out.scale_amount_min = 1.0
	out.scale_amount_max = 2.0
	out.color = colour
	return out


## The place behind `wall`, standing open: its own things and its own light.
func _dress(wall: Dictionary) -> void:
	if _shown.has(wall["id"]):
		_shown[wall["id"]].queue_free()
		_shown.erase(wall["id"])
	for chest: Dictionary in Interactables.chests_on(view.data.id):
		if view.chest_sprites.has(chest["id"]) and _behind(wall).has_point(Vector2i(int(chest["x"]), int(chest["y"]))):
			view.chest_sprites[chest["id"]].visible = true
	for cell in WardenRun.cells_of(TAKES.get(wall["id"], [])):
		view.data.covered[cell] = true
		BlockersLayer.lay(view.tile_layer, view.data, cell, true)
	match String(wall["id"]):
		"rest":
			for told: Array in REST:
				_stand(told[0], told[1], told[2])
			for cell in REST_LAMPS:
				if cell not in view.wall_torches:
					DungeonLayer.light_lamps(view, self, [cell] as Array[Vector2i])
		"gallery":
			for told: Array in CRYSTALS:
				var body := _stand(DungeonArt.MORE, told[0], told[1])
				body.texture = WorldArt.texture(DungeonArt.MORE, told[0], 1)
				body.material = Lights.unshaded()
				var light := Lights.make((told[1] as Vector2) * TILE - Vector2(0, 14), told[2], CRYSTAL_LIGHTS[told[0]], 0.95)
				light.set_meta("pulse", true)
				add_child(light)
		"out":
			_open_hill()


func _stand(family: String, piece: String, at: Vector2) -> Sprite2D:
	var out := WorldArt.sprite(family, piece)
	out.position = at * TILE
	out.add_to_group("decor")
	view.actors.add_child(out)
	return out


## The hillside, in the light of the hour and not the mine's; and that light
## come in on whoever stands there, with the wind.
func _open_hill() -> void:
	_days.clear()
	_hill = Node2D.new()
	add_child(_hill)
	var ground := Sprite2D.new()
	ground.texture = preload("res://assets/world/warden_hill.png")
	ground.centered = false
	ground.position = HILL_FROM * TILE
	ground.material = Lights.unshaded()
	_hill.add_child(ground)
	for told: Array in GROWS:
		var grown := WorldArt.sprite("nature", told[0])
		grown.position = (told[1] as Vector2) * TILE
		grown.material = Lights.unshaded()
		_hill.add_child(grown)
	for told: Array in DAYS:
		var light := Lights.make((told[0] as Vector2) * TILE, told[1], Lights.SUN, 0.0)
		light.set_meta("most", told[2])
		add_child(light)
		_days.append(light)
	if not GameState.settings.reduce_motion:
		add_child(_blown(Vector2(46, 11.5) * TILE, Vector2(-1, 0.06), Color("84b94b"), 9, 40.0))
	keep_hour()


## The light outside, by the hour: on the hill, in the crack, on the floor.
func keep_hour() -> void:
	var sky := Lights.outdoor(GameState.world.steps)
	var dark := Lights.darkness(sky)
	if is_instance_valid(_hill):
		_hill.modulate = sky
	for light in _days:
		if is_instance_valid(light):
			light.set_meta("tint", Lights.SUN.lerp(MOON, dark))
			light.set_meta("energy", float(light.get_meta("most")) * lerpf(1.0, MOON_SHARE, dark))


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
	var left := WardenRun.standing(world.map.id).map(func(one: Dictionary) -> String: return one["id"])
	world.messages.flash(Text.t("The rock shifts, and holds. There is weight on it yet, west and south.") if "rest" in left and "gallery" in left
		else Text.t("The rock shifts, and holds. There is weight on it yet, to the west.") if "rest" in left
		else Text.t("The rock shifts, and holds. There is weight on it yet, to the south."))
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
		hall._dress(wall)
		for left: Dictionary in WardenRun.standing(map.id):
			if hall._shown.has(left["id"]):
				hall._glow_in_turn(left)
		hall.keep_hour()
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
