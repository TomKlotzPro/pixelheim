extends GutTest
## What lies under everyone is drawn on the ground's own picture alone; a lamp's
## halo, hung from under them but over them all, stays in the world's view, and
## so does whoever stands (GroundPicture).

const WORLD := 1


func test_what_lies_under_everyone_goes_on_the_grounds_picture() -> void:
	var world: Node2D = autofree(Node2D.new())
	world.visibility_layer |= GroundPicture.GROUND
	var picture := GroundPicture.new()
	world.add_child(picture)
	var under := Node2D.new()
	under.visibility_layer |= GroundPicture.GROUND
	world.add_child(under)
	var tiles := TileMapLayer.new()
	var lamps := Node2D.new()
	var paints := Node2D.new()
	paints.draw.connect(func() -> void: pass)
	for part: Node2D in [tiles, lamps, paints]:
		under.add_child(part)
	var moss := Sprite2D.new()
	tiles.add_child(moss)
	var post := Sprite2D.new()
	lamps.add_child(post)
	var halo := Sprite2D.new()
	halo.z_index = 5
	lamps.add_child(halo)
	var actors := Node2D.new()
	world.add_child(actors)
	var hero := Sprite2D.new()
	actors.add_child(hero)
	for item: CanvasItem in [tiles, lamps, paints, moss, post, halo, actors, hero]:
		picture.sort(item)
	for item: CanvasItem in [tiles, paints, moss, post]:
		assert_eq(item.visibility_layer, GroundPicture.GROUND)
	for item: CanvasItem in [halo, actors, hero]:
		assert_eq(item.visibility_layer, WORLD)
	assert_eq(lamps.visibility_layer, WORLD | GroundPicture.GROUND, "it draws nothing itself, and holds both")
