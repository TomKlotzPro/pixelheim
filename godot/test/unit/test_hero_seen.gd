extends GutTest
## A player always sees their hero (PIX-429, PIX-430: the first agent
## playtest lost the hero under the village well's roof and in the west
## garden's grove). Whatever stands over a cell the hero can stand on - a
## tree's canopy, the well's roof, the mire's reeds - shows them through it
## (SeenThrough, shaders/see_through.gdshaderinc), so on every outdoor map no
## walkable cell leaves the hero hidden by something that doesn't. The arch over a gate's passage is meant to be
## walked under (PIX-425): it covers the hero's middle, never their head.

const MAPS := ["town@0", "town@4", "overworld", "deepwood", "saltmere", "greyhold", "frostgate", "blackiron", "mirefen", "mountain_road", "morvax_forge",
	"town_inn", "town_shop", "town_smith", "town_alchemist", "town_hall", "observatory", "keep", "pet_room", "town_house@1", "town_house@2", "town_house@3", "town_house@4",
	"castle_chamber", "castle_kitchen", "castle_garden", "castle_library", "castle_armoury", "castle_war"]
## More of the hero than this hidden is lost (the gate's arch: about 0.8).
const LOST := 0.9
## And of a villager.
const OUT_OF_SIGHT := 0.7


## Every opaque pixel of the hero's figure as it stands, from their feet:
## the idle frame facing the player, centred on them and lifted as Player
## draws it.
func _figure() -> Array[Vector2]:
	var art := GameState.upkeep.hero_art()
	var frames := Figures.frames(art)
	var texture := frames.get_frame_texture(Figures.pick(frames, "idle", "down"), 0)
	var image := texture.get_image()
	var corner := Vector2(0, Figures.lift(art)) - texture.get_size() / 2.0
	var out: Array[Vector2] = []
	for y in image.get_height():
		for x in image.get_width():
			if image.get_pixel(x, y).a > 0.5:
				out.append(corner + Vector2(x, y) + Vector2(0.5, 0.5))
	return out


## Whether `item` draws an opaque pixel at `local` (its own coordinates).
func _opaque(item: CanvasItem, local: Vector2) -> bool:
	if item is Sprite2D:
		var sprite := item as Sprite2D
		return sprite.get_rect().has_point(local) and sprite.is_pixel_opaque(local)
	var shown := item as AnimatedSprite2D
	var texture := shown.sprite_frames.get_frame_texture(shown.animation, shown.frame)
	var size := texture.get_size()
	var at := local - shown.offset + (size / 2.0 if shown.centered else Vector2.ZERO)
	if not Rect2(Vector2.ZERO, size).has_point(at):
		return false
	return texture.get_image().get_pixelv(Vector2i(at)).a > 0.5


## Whether `item` shows the hero through it: a prop's own material,
## a tent's (swaying cloth told to `see`), or what grows (tree.gdshader).
func _sees_through(item: CanvasItem) -> bool:
	var material := item.material as ShaderMaterial
	if material == null:
		return false
	if material.shader.resource_path == "res://shaders/see_through.gdshader" or material.get_shader_parameter("see") == true:
		return true
	return material.shader.resource_path == "res://shaders/tree.gdshader"


## What the view draws among the actors: [the y it is sorted on, the item,
## from the stand to the item, sees through], bucketed by the cells its
## drawing covers.
func _drawn(view: MapView) -> Dictionary:
	var stand := view.actors
	var buckets := {}
	for sorted: Node in WoodsLayer.stood(view):
		if not sorted is Node2D or not sorted.is_in_group("decor"):
			continue
		for item: Node in [sorted] + sorted.find_children("*", "", true, false):
			if not (item is Sprite2D or item is AnimatedSprite2D) or not (item as CanvasItem).is_visible_in_tree():
				continue
			var to_item: Transform2D = ((item as Node2D).get_global_transform().affine_inverse() * stand.get_global_transform())
			var rect: Rect2 = to_item.affine_inverse() * _local_rect(item)
			var entry := [(sorted as Node2D).position.y, item, to_item, _sees_through(item)]
			for cy in range(floori(rect.position.y / 16.0), floori(rect.end.y / 16.0) + 1):
				for cx in range(floori(rect.position.x / 16.0), floori(rect.end.x / 16.0) + 1):
					var cell := Vector2i(cx, cy)
					if not buckets.has(cell):
						buckets[cell] = []
					buckets[cell].append(entry)
	return buckets


func _local_rect(item: Node) -> Rect2:
	if item is Sprite2D:
		return (item as Sprite2D).get_rect()
	var shown := item as AnimatedSprite2D
	var size := shown.sprite_frames.get_frame_texture(shown.animation, shown.frame).get_size()
	return Rect2(shown.offset - (size / 2.0 if shown.centered else Vector2.ZERO), size)


## How much of the hero standing in the middle of `cell` is hidden: by
## what doesn't see through (`solid`), or by anything at all.
func _hidden(buckets: Dictionary, figure: Array[Vector2], cell: Vector2i, solid := true) -> float:
	var hero := MapView.center(cell)
	var near: Array = []
	for at: Vector2i in [cell, cell + Vector2i.UP, cell + Vector2i.LEFT, cell + Vector2i.RIGHT, cell + Vector2i(-1, -1), cell + Vector2i(1, -1)]:
		for entry: Array in buckets.get(at, []):
			if entry[0] > hero.y and not (solid and entry[3]) and not near.has(entry):
				near.append(entry)
	if near.is_empty():
		return 0.0
	var hidden := 0
	for pixel: Vector2 in figure:
		for entry: Array in near:
			if _opaque(entry[1], (entry[2] as Transform2D) * (hero + pixel)):
				hidden += 1
				break
	return hidden / float(figure.size())


func _view(map_id: String, root: Node2D) -> MapView:
	var actors := Node2D.new()
	actors.y_sort_enabled = true
	root.add_child(actors)
	# The town as it stood after the fire and as it stands grown, the house at each of its sizes.
	var tier := int(map_id.get_slice("@", 1))
	var map := MapData.load_tiered("town", Town.projects_through(tier), 1) if map_id.begins_with("town@") else MapData.load_tiered(map_id.get_slice("@", 0), [], tier)
	var view := MapView.new(map, actors)
	view.plan(map.spawn)
	view.build(root)
	return view


func test_no_walkable_cell_hides_the_hero() -> void:
	var figure := _figure()
	assert_gt(figure.size(), 50, "the hero's figure read from their frame")
	for map_id: String in MAPS:
		var root := Node2D.new()
		add_child_autofree(root)
		var view := _view(map_id, root)
		var buckets := _drawn(view)
		var lost := []
		# An animal bars the cell it stands on (Wren's horse, on the Reach).
		var herd: Array = view.get_meta("herd").animals.map(func(animal: Dictionary) -> Vector2i: return animal["cell"]) if view.has_meta("herd") else []
		# And a slate by a counter, its own.
		for place: Dictionary in Slates.here(view.data.id):
			herd.append(Slates.cell_of(place["slate"]))
		for cell: Vector2i in view.data.grid:
			# A gate or a door takes the hero on before they stand in it.
			if view.data.is_walkable(cell) and not view.data.portals.has(cell) and not herd.has(cell) and _hidden(buckets, figure, cell) >= LOST:
				lost.append(cell)
		assert_eq(lost, [], "%s: the hero lost there" % map_id)
		# Nobody one talks to is out of sight where they stand (Dagny stood
		# behind her chimney, only her hair in view), settled ones included.
		var tier := int(map_id.get_slice("@", 1)) if "@" in map_id else 4
		var settled := Npcs.recruits().map(func(recruit: Dictionary) -> String: return recruit["id"]) if tier > 0 else []
		for npc: Dictionary in Npcs.on_map(map_id.get_slice("@", 0), tier, settled):
			var stands := Vector2i(int(npc["x"]), int(npc["y"]))
			assert_lt(_hidden(buckets, figure, stands), OUT_OF_SIGHT, "%s: %s at %s" % [map_id, npc["id"], stands])
		if map_id == "town@0":
			# The grove the playtest lost the hero under: there still,
			# seen through. The well's roof is stood beside (PIX-505).
			assert_gt(_hidden(buckets, figure, Vector2i(9, 16), false), 0.45, "the hero under the grove")
			for cell: Vector2i in [Vector2i(34, 29), Vector2i(35, 30)]:
				assert_true(view.data.covered.has(cell), "no hero under the well's roof at %s" % cell)
		root.free()


## The hero alone at the middle of a bare land, its foes and companion the test's own.
class StubWorld extends "res://test/bare_world.gd":
	func _init() -> void:
		foes = Foes.new()
		foes.set_process(false)
		add_child(foes)
		player = preload("res://test/bare_hero.gd").new()
		add_child(player)
		player.sprite = AnimatedSprite2D.new()
		player.add_child(player.sprite)


func _foe(id: String, at: Vector2) -> Enemy:
	var foe := Enemy.new()
	foe.fighter = Bestiary.spawn(id)
	add_child_autofree(foe)
	foe.set_physics_process(false)
	foe.global_position = at
	return foe


## PIX-601: two trolls at the hero's side in the Deepwood, and only the
## nearest one showed through the crowns. Whoever is in the fight does, those
## in front last; a great foe, that shows who is behind it through its own body,
## under them all (a pack of wolves was lost whole behind an oak); a boss is
## never lost; and nobody while the hero is out of sight (a story over the
## world).
func test_the_picture_holds_the_hero_and_every_foe_in_the_fight() -> void:
	var world := StubWorld.new()
	add_child_autofree(world)
	world.player.global_position = Vector2(100, 100)
	var near := _foe("skeleton", Vector2(116, 90))
	var far := _foe("skeleton", Vector2(84, 116))
	var great := _foe("troll", Vector2(90, 140))
	assert_true(great.drawing.shows_hero)
	var boss := _foe("troll", Vector2(60, 90))
	boss.boss_like = true
	world.foes.in_sight = [far, great, boss, near] as Array[Enemy]
	var picture := SeenThrough.new(world)
	picture.set_process(false)
	world.add_child(picture)
	assert_eq(picture.figures().map(func(one: Array) -> Node: return one[0]), [great, near, world.player, far], "the great one, then the hero and both, from behind to in front")
	assert_eq(picture.figures().map(func(one: Array) -> float: return one[2]), [SeenThrough.FOE, SeenThrough.FOE, SeenThrough.HERO, SeenThrough.FOE], "whose each is")
	var other := _foe("troll", Vector2(30, 90))
	assert_ne(great.drawing.number, other.drawing.number, "each its own number")
	assert_eq(float((great.sprite.material as ShaderMaterial).get_shader_parameter("seen_as")), roundf(SeenThrough.said(140.0, 0.0, SeenThrough.FOE, great.drawing.number).b * 255.0), "the one its body knows itself by")
	world.player.visible = false
	assert_eq(picture.figures(), [] as Array[Array], "nobody while the hero is out of sight")


## The hearing opens the moment they sit down, and holds the world: their shape,
## drawn a frame before, stood on behind the throne all through it.
func test_who_sits_down_as_a_screen_opens_is_not_left_standing() -> void:
	var world := StubWorld.new()
	add_child_autofree(world)
	world.camera_rig = CameraRig.new()
	world.camera_rig.world = world
	world.camera_rig.camera = autofree(Camera2D.new())
	var picture := SeenThrough.new(world)
	world.add_child(picture)
	await get_tree().process_frame
	var laid: Array[bool] = []
	picture._pen.draw.connect(func() -> void: laid.append(world.player.sprite.visible))
	world.player.sprite.hide()
	get_tree().paused = true
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().paused = false
	assert_eq(laid, [false] as Array[bool], "drawn once more, without them")


## A great foe leans and hops before a blow, and the line it hides the hero by
## stays at its feet: carried with its body, a hero beside it was lost.
func test_a_great_foe_that_leans_still_shows_the_hero_from_its_feet() -> void:
	var world := StubWorld.new()
	add_child_autofree(world)
	var great := _foe("troll", Vector2(90, 140))
	great.world = world
	great.drawing.show_hero()
	great.sprite.position += Vector2(2, -5)
	great.drawing.tick()
	assert_eq(float((great.sprite.material as ShaderMaterial).get_shader_parameter("stands")) + great.sprite.global_position.y, great.global_position.y)


## The shader tells who is behind a piece by the feet the picture says: read
## back as the shader reads them, they are right to a hair for a figure
## anywhere on it, and over its edges.
func test_the_shader_reads_the_feet_the_picture_says() -> void:
	var code := FileAccess.get_file_as_string("res://shaders/see_through.gdshaderinc")
	assert_string_contains(code, "const float SEEN_FEET = %.1f;" % SeenThrough.FEET)
	assert_string_contains(code, "const float SEEN_FINE = %.1f;" % SeenThrough.FINE)
	for whose: float in [SeenThrough.HERO, SeenThrough.FOE, SeenThrough.FRIEND]:
		for foot: float in [-60.0, 0.0, 17.37, 203.5, 480.0]:
			var said := SeenThrough.said(1000.0 + foot, 1000.0, whose)
			var read := 1000.0 - SeenThrough.FEET + (roundf(said.g * 255.0) * 256.0 + roundf(said.r * 255.0)) / SeenThrough.FINE
			assert_almost_eq(read, 1000.0 + foot, 1.0 / SeenThrough.FINE, "%s" % foot)
			assert_eq(said.a, whose)
