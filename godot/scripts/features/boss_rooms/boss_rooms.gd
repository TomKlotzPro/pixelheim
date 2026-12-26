class_name BossRooms
extends MapLayer
## areas: dungeon combat +seacave* +shafts* +cellars* +icecave* +vault*
## Each story boss's room says whose it is: one centrepiece by our own hand
## (DungeonArt's sheets) and a light of its own.
## - the Tidecaller's: a font cut from the reef on its steps, the sea turning
##   in it, and coming in over the hall's rim in its second half (Flood);
## - the Seam Warden's: a heart of black ore kept warm on a bed of embers;
## - the Hollow Captain's: the garrison's long table, laid and never sat at,
##   his chair at its head under their standards;
## - Rimefang's: a mammoth it dragged in, Liane's lantern in its ribs, a ring
##   of ice (the hall's six columns), and what its fight makes of the floor
##   (GlassHall);
## - the Hollow King's: his throne between two heaps of gold.
## What stands here has its foot on cells the map itself blocks (`wreck` in
## three of the maps, the ice hall's columns, the hoard's set piece in the
## Vault) and stands among the actors; nothing is shut from here, and the
## rest lies flat, walked over, under the marks on the ground and everyone in
## the fight (test_boss_acts).

const MORE := DungeonArt.MORE
const FONT_FPS := 6.0

const SEA := Color(0.35, 0.95, 0.9)
const COALS := Color(1.0, 0.45, 0.2)
const GHOST := Color(0.62, 0.8, 1.0)
const GOLD := Color(1.0, 0.88, 0.6)

## What the sea left on the font's steps, and what somebody still leaves there.
const LEFT := {Vector2i(30, 11): "starfish", Vector2i(31, 11): "shells", Vector2i(33, 11): "starfish", Vector2i(30, 8): "shells"}
## Where the garrison's standards hang in its hall, on the north wall's face.
const STANDARDS: Array[Vector2i] = [Vector2i(16, 3), Vector2i(20, 3), Vector2i(26, 3), Vector2i(28, 3)]
const LANTERN := "lianes_lantern"
const ROOMS := ["seacave_grotto", "shafts_blackseam", "cellars_hall", "icecave_glass", "vault_5"]


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id in ROOMS:
		slices.add("boss_room", func() -> void: _furnish(view))


static func _furnish(view: MapView) -> void:
	var room := Node2D.new()
	room.name = "boss_room"
	# Over the floor's own things, under the marks and the actors.
	view.dungeon_objects.get_parent().add_child(room)
	match view.data.id:
		"seacave_grotto":
			_font(view, room)
		"shafts_blackseam":
			DungeonLayer.stand(view, "heart", Vector2(26, 9) * TILE)
			_light(room, Vector2(26, 7.5), 130.0, COALS, 0.9)
		"cellars_hall":
			_table(view, room)
		"icecave_glass":
			_nest(view, room)
		"vault_5":
			_hoard(view, room)


## The drowned caller's font, against the grotto's east wall.
static func _font(view: MapView, room: Node2D) -> void:
	_flat(view.dungeon_ground, MORE, "font_steps", Vector2(32, 12))
	for cell: Vector2i in LEFT:
		_flat(view.dungeon_ground, "dungeon_sea", LEFT[cell], Vector2(cell) + Vector2(0.5, 1))
	var still: bool = GameState.settings.reduce_motion
	var bowl := AnimatedSprite2D.new()
	for lit: bool in [false, true]:
		var turning := bowl if not lit else AnimatedSprite2D.new()
		turning.sprite_frames = WorldArt.frames(MORE, "font", FONT_FPS, lit)
		turning.centered = false
		turning.offset = -WorldArt.foot(MORE, "font")
		if lit:
			turning.material = Lights.unshaded()
			bowl.add_child(turning)
		if not still:
			turning.play()
	bowl.position = Vector2(32.5, 11) * TILE
	bowl.material = see_through_material()
	bowl.add_to_group("decor")
	view.actors.add_child(bowl)
	DungeonLayer.stand(view, "candles", DungeonLayer.foot_of(Vector2i(30, 9)))
	_light(room, Vector2(32, 10.5), 120.0, SEA, 0.9)
	room.add_child(Flood.new(view))


## The garrison's table under the hall's north wall, the Captain's chair at
## its head.
static func _table(view: MapView, room: Node2D) -> void:
	for cell in STANDARDS:
		_flat(room, "dungeon_crypt", "banner", Vector2(cell) + Vector2(0.5, 1))
	DungeonLayer.stand(view, "table", Vector2(21, 6) * TILE)
	DungeonLayer.stand(view, "chair", Vector2(27.5, 6) * TILE)
	_light(room, Vector2(27.5, 6), 90.0, GHOST, 0.8)


## Rimefang's nest on the ice, and the six columns round it ice too.
static func _nest(view: MapView, room: Node2D) -> void:
	_flat(room, "dungeon_ice", "bones", Vector2(28.5, 14))
	for cell: Vector2i in view.data.grid:
		if String(view.data.grid[cell]) == "wall" and view.data.tile_at(cell + Vector2i.LEFT) == "ice" and view.data.tile_at(cell + Vector2i.RIGHT) == "ice":
			DungeonLayer.stand(view, "crystal", DungeonLayer.foot_of(cell))
	if _still_there(view.data.id):
		var lantern := Sprite2D.new()
		lantern.name = LANTERN
		lantern.texture = ItemIcons.texture(LANTERN)
		lantern.position = Vector2(28.5, 12.5) * TILE
		room.add_child(lantern)
		_light(lantern, Vector2.ZERO, 80.0, Lights.FIRE, 0.4)
		# The only warm thing down there, and ice turns any light on it white:
		# the lantern glows for itself too.
		var glow := Sprite2D.new()
		glow.texture = Lights.glow_texture(34, Lights.FIRE, 0.4, 6, true)
		glow.material = Lights.glow()
		lantern.add_child(glow)
	room.add_child(GlassHall.new(view))


## The King's throne where the hoard's set piece has a king in stone, its urns
## and strongboxes in two heaps of gold.
static func _hoard(view: MapView, room: Node2D) -> void:
	var seat := Vector2i(46, 12)
	_flat(view.dungeon_ground, MORE, "dais", Vector2(46.5, 14))
	(view.prop_nodes[seat] as Node).queue_free()
	view.prop_nodes[seat] = DungeonLayer.stand(view, "throne", DungeonLayer.foot_of(seat))
	_flat(room, "dungeon_vault", "gold_heap", Vector2(43, 15))
	_flat(room, "dungeon_vault", "gold_heap", Vector2(50, 15)).flip_h = true
	_light(room, Vector2(46.5, 12.5), 130.0, GOLD, 0.6)


## Rimefang's lantern goes with the hero who won it.
static func put_out(view: MapView) -> void:
	if view == null or view.data.id not in ROOMS or _still_there(view.data.id):
		return
	var lantern := view.dungeon_objects.get_parent().get_node_or_null("boss_room/" + LANTERN) as Node
	if lantern != null:
		lantern.queue_free()


static func _still_there(map_id: String) -> bool:
	return not Hunts.living_on(map_id, [], GameState.progression.hunted).is_empty()


## `piece` of `art` under everyone, the middle of its foot `at` (in cells): lit
## as the floor and the walls round it are.
static func _flat(on: Node2D, art: String, piece: String, at: Vector2) -> Sprite2D:
	var sprite := WorldArt.sprite(art, piece)
	sprite.position = at * TILE
	sprite.material = Relief.material(Relief.PLAIN, false)
	sprite.light_mask |= Lights.FLOOR
	on.add_child(sprite)
	return sprite


## The room's own light, breathing, `at` in cells.
static func _light(on: Node2D, at: Vector2, radius: float, color: Color, energy: float) -> void:
	var light := Lights.make(at * TILE, radius, color, energy)
	light.set_meta("pulse", true)
	on.add_child(light)
