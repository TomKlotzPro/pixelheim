class_name BossRooms
extends MapLayer
## areas: dungeon combat +seacave* +shafts* +cellars* +icecave* +vault*
## Each story boss's room says whose it is: one centrepiece from Shade's
## packs (BossRoomArt, what he has no piece for) and a light of its own.
## - the Tidecaller's: a stone font on its steps, the sea turning in it, and
##   coming in over the hall's rim in its second half (Flood);
## - the Seam Warden's: a heart of black ore kept warm on a bed of embers;
## - the Hollow Captain's: the garrison's long table, laid and never sat at,
##   his chair at its head under their standards;
## - Rimefang's: a mammoth it dragged in, Liane's lantern in its ribs, a ring
##   of ice (the hall's six columns), and what its fight makes of the floor
##   (GlassHall);
## - the Hollow King's: his throne between two heaps of gold.
## What stands here has its foot on cells the map itself blocks (`wreck` in
## three of the maps, the ice hall's columns, the hoard's set piece in the
## Vault): nothing is shut from here, and the rest lies flat, walked over.
## All of it is drawn under the marks on the ground and everyone in the
## fight (test_boss_acts).

## Shade's pieces (the Medieval Age pack): a stone step's nine parts, and
## its middle; the big basin; a bed of embers' nine parts; the long table's
## six.
const STEPS := [1808, 1809, 1810, 2028, 1784, 2030, 2248, 2249, 2250]
const BASIN := [3225, 3226, 3445, 3446]
const EMBERS := [2342, 2343, 2344, 2562, 2563, 2564, 2782, 2783, 2784]
const TABLE := [1887, 1888, 1890, 2547, 2548, 2550]
const BLACK_ORE := 1746
const CANDLES := 808
const STOOL := 1003
const PLATES := [579, 581]
const MUG := 2122
const STANDARD := [11792, 12012]
const CAPTAINS_CHAIR := [3880, 4100]
const THRONE := [3881, 4101]
## The font's steps, wet through.
const WET := Color(0.7, 0.86, 0.88)
## The sea turning in the font: the CC0 dungeon sheet's blue ring.
const WHIRL := [250, 251, 252, 253]
const WHIRL_FPS := 6.0

const SEA := Color(0.35, 0.95, 0.9)
const COALS := Color(1.0, 0.45, 0.2)
const GHOST := Color(0.62, 0.8, 1.0)
const GOLD := Color(1.0, 0.88, 0.6)

## Weed on the font's steps.
const WEEDS := {Vector2i(30, 8): "weed_b", Vector2i(30, 11): "weed_a", Vector2i(32, 11): "weed_b", Vector2i(33, 11): "weed_a"}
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
			_heart(room)
		"cellars_hall":
			_table(room)
		"icecave_glass":
			_nest(view, room)
		"vault_5":
			_hoard(view, room)


## The drowned caller's font, against the grotto's east wall.
static func _font(view: MapView, room: Node2D) -> void:
	var steps := _nine(Rect2i(30, 8, 4, 4), STEPS)
	for cell: Vector2i in steps.keys():
		if view.data.tile_at(cell) == "wall":
			steps.erase(cell)
	_pave(view, steps).modulate = WET
	var weeds := MapView.tile_layer_of(DungeonArt.tileset())
	for cell: Vector2i in WEEDS:
		DungeonArt.place(weeds, cell, WEEDS[cell])
	room.add_child(weeds)
	_stand(room, {
		Vector2i(31, 9): BASIN[0], Vector2i(32, 9): BASIN[1], Vector2i(31, 10): BASIN[2], Vector2i(32, 10): BASIN[3],
		Vector2i(30, 9): CANDLES, Vector2i(33, 9): CANDLES,
	})
	# One of the village's own, brought it like all the rest.
	var pot := Sprite2D.new()
	pot.texture = PunyDungeon.sheet().tile_texture(PunyDungeon.POT)
	pot.position = MapView.center(Vector2i(33, 10))
	room.add_child(pot)
	var whirl := AnimatedSprite2D.new()
	whirl.sprite_frames = SpriteFrames.new()
	whirl.sprite_frames.set_animation_speed("default", WHIRL_FPS)
	for tile: int in WHIRL:
		whirl.sprite_frames.add_frame("default", PunyDungeon.sheet().tile_texture(tile))
	whirl.position = Vector2(32, 9.9) * TILE
	whirl.material = Lights.unshaded()
	room.add_child(whirl)
	if not GameState.settings.reduce_motion:
		whirl.play()
	_light(room, Vector2(32, 10.5), 120.0, SEA, 0.9)
	room.add_child(Flood.new(view))


## The heart of black ore on its bed of embers, behind the Warden's lair.
static func _heart(room: Node2D) -> void:
	_stand(room, _nine(Rect2i(24, 5, 4, 4), EMBERS))
	_stand(room, {Vector2i(24, 5): BLACK_ORE, Vector2i(24, 8): BLACK_ORE, Vector2i(27, 8): BLACK_ORE})
	_art(room, "heart", Vector2(26, 8.3))
	_light(room, Vector2(26, 7.5), 130.0, COALS, 0.9)


## The garrison's table under the hall's north wall, the Captain's chair at
## its head.
static func _table(room: Node2D) -> void:
	var table := {}
	for x in range(15, 27):
		var part := 0 if x == 15 else (2 if x == 26 else 1)
		table[Vector2i(x, 4)] = TABLE[part]
		table[Vector2i(x, 5)] = TABLE[3 + part]
	_stand(room, table)
	var laid := {}
	for x in range(15, 27):
		laid[Vector2i(x, 4)] = CANDLES if x % 4 == 0 else PLATES[x % 2]
		laid[Vector2i(x, 5)] = MUG if x % 4 == 2 else PLATES[(x + 1) % 2]
	_stand(room, laid)
	var stools := {}
	for x in range(16, 27, 2):
		stools[Vector2i(x, 5)] = STOOL
	_stand(room, stools, Vector2(0, 9))
	var hung := {}
	for x: int in [16, 20, 26, 28]:
		hung[Vector2i(x, 2)] = STANDARD[0]
		hung[Vector2i(x, 3)] = STANDARD[1]
	_stand(room, hung)
	_stand(room, {Vector2i(27, 4): CAPTAINS_CHAIR[0], Vector2i(27, 5): CAPTAINS_CHAIR[1]})
	_light(room, Vector2(27.5, 6), 90.0, GHOST, 0.8)


## Rimefang's nest on the ice, and the six columns round it ice too.
static func _nest(view: MapView, room: Node2D) -> void:
	_art(room, "ribs", Vector2(28.5, 14))
	for cell: Vector2i in view.data.grid:
		if String(view.data.grid[cell]) == "wall" and view.data.tile_at(cell + Vector2i.LEFT) == "ice" and view.data.tile_at(cell + Vector2i.RIGHT) == "ice":
			_art(room, "spire", Vector2(cell.x + 0.5, cell.y + 1.2))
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


## The King's throne in the hoard's set piece, its urns and strongboxes
## under two heaps of gold.
static func _hoard(view: MapView, room: Node2D) -> void:
	view.dungeon_objects.erase_cell(Vector2i(46, 12))
	_pave(view, _nine(Rect2i(44, 11, 5, 3), STEPS))
	_stand(room, {Vector2i(46, 11): THRONE[0], Vector2i(46, 12): THRONE[1]})
	_art(room, "hoard", Vector2(43, 15))
	_art(room, "hoard", Vector2(50, 15)).flip_h = true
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


## `rect` in a piece's nine parts, row by row: its corners, its sides, its
## middle.
static func _nine(rect: Rect2i, parts: Array) -> Dictionary:
	var out := {}
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			var column := 0 if x == rect.position.x else (2 if x == rect.end.x - 1 else 1)
			var row := 0 if y == rect.position.y else (2 if y == rect.end.y - 1 else 1)
			out[Vector2i(x, y)] = parts[row * 3 + column]
	return out


## `tiles` (cell -> the Medieval Age's) in a layer on `under`.
static func _lay(under: Node, tiles: Dictionary) -> TileMapLayer:
	var layer := MapView.tile_layer_of(PunyTown.tileset())
	for cell: Vector2i in tiles:
		PunyTown.place(layer, cell, int(tiles[cell]))
	under.add_child(layer)
	return layer


## `tiles` as floor: under all that stands on the map already (hidden, it
## would still block), and lit by a boss's glow as the floor round it is.
static func _pave(view: MapView, tiles: Dictionary) -> TileMapLayer:
	var layer := _lay(view.dungeon_objects.get_parent(), tiles)
	layer.light_mask |= Lights.FLOOR
	layer.get_parent().move_child(layer, view.dungeon_objects.get_index())
	return layer


## `tiles` standing on it, domed in Light relief as a room's furniture.
static func _stand(room: Node2D, tiles: Dictionary, off := Vector2.ZERO) -> void:
	var layer := _lay(room, tiles)
	layer.position = off
	layer.material = Relief.material(Relief.DOMED, true)


## One of BossRoomArt's pieces, the middle of its foot `at` (in cells).
static func _art(room: Node2D, piece: String, at: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = BossRoomArt.texture(piece)
	sprite.position = (at * TILE - Vector2(0, sprite.texture.get_height() / 2.0)).round()
	sprite.material = Relief.material(Relief.DOMED, false)
	room.add_child(sprite)
	return sprite


## The room's own light, breathing, `at` in cells.
static func _light(on: Node2D, at: Vector2, radius: float, color: Color, energy: float) -> void:
	var light := Lights.make(at * TILE, radius, color, energy)
	light.set_meta("pulse", true)
	on.add_child(light)
