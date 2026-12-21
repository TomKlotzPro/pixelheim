extends GutTest
## The rims' woods in rows hidden off the screen (PIX-673, RimWoods): PIX-663
## stood 12,409 trees on the nine maps with rock, each a sprite the engine
## y-sorted and culled every frame though nearly all lay past the screen.
## Their rows keep the y-sort as it was (the trees in the order they stood),
## show what the screen covers, and never hide a tree that casts at night.


func before_all() -> void:
	KeptGround.forget()


func after_all() -> void:
	KeptGround.forget()


func _draw(id: String) -> MapView:
	var data := MapData.load_by_id(id)
	var root := Node2D.new()
	add_child_autofree(root)
	var standing := Node2D.new()
	root.add_child(standing)
	var view := MapView.new(data, standing)
	view.plan(data.spawn)
	view.build(root)
	return view


## Every tree of the rims' woods stands in a row, the rows in the order their
## cells were stood (row by row, west to east): what the y-sort draws on one
## y it draws in that order, so the rows and the actors overlap as when each
## tree stood among them on its own. A tree with a night foot is in a row
## always shown (NightShadowsLayer.footless said it might cast).
func test_every_rim_tree_stands_in_its_row_in_the_order_stood() -> void:
	for id: String in ["frostgate", "deepwood", "overworld", "mountain_road"]:
		var view := _draw(id)
		assert_not_null(view.rim_rows, "%s: its rims' woods" % id)
		var stood := view.stood()
		var rims := stood.filter(func(node: Node) -> bool: return node.has_meta("rim"))
		assert_gt(rims.size(), 400, "%s: its rims' trees (%d)" % [id, rims.size()])
		assert_true(view.actors.get_children().all(func(node: Node) -> bool: return not node.has_meta("rim")), "%s: none among the actors on its own" % id)
		assert_true(rims.all(func(node: Node) -> bool: return node.get_parent().get_parent() == view.rim_rows), "%s: each in a row" % id)
		var keys: Array = view.rim_rows._rows.keys()
		var sorted := keys.duplicate()
		sorted.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
		assert_eq(keys, sorted, "%s: the rows stood row by row, west to east" % id)
		assert_eq(view.rim_rows.get_children(), keys.map(func(key: Vector2i) -> Node: return view.rim_rows._rows[key]), "%s: and drawn so" % id)
		var footed := rims.filter(func(node: Node) -> bool: return not node.find_children("*", "LightOccluder2D", false, false).is_empty())
		assert_true(footed.all(func(node: Node) -> bool: return view.rim_rows._kept.has(node.get_parent())), "%s: a tree with a night foot is always shown (%d)" % [id, footed.size()])
		var casting := view.rim_rows.casting()
		assert_eq(rims.filter(func(node: Node) -> bool: return view.rim_rows._kept.has(node.get_parent())).size(), casting.size(), "%s: and handed to the night's feet with the rest of its row" % id)
	# What NightShadowsLayer._foot lays a rim's tree no foot for, whatever
	# the lights: on rock, past the map; on open ground it may.
	var view := _draw("frostgate")
	var tree := Vector2(16, 32)
	var foot := func(cell: Vector2i) -> Vector2: return Vector2(cell * MapView.TILE) + Woods.FOOT
	assert_true(NightShadowsLayer.footless(view, foot.call(Vector2i(0, 47)), tree, true), "on the rim's rock")
	assert_true(NightShadowsLayer.footless(view, foot.call(Vector2i(-3, 20)), tree, true), "past the map's edge")
	assert_false(NightShadowsLayer.footless(view, foot.call(view.data.spawn), tree, true), "on open ground")
	assert_true(NightShadowsLayer.footless(view, foot.call(view.data.spawn), Vector2(16, 16), false), "too low to cast")


## A row is shown where its trees' pictures (and the wind's lean) reach the
## screen, the screen taken out to whole cells; a row holding a tree that
## may cast a night foot whatever the screen.
func test_a_row_shows_only_on_the_screen() -> void:
	var rows := RimWoods.new()
	add_child_autofree(rows)
	var near := _tree(Vector2(24, 29))
	var far := _tree(Vector2(24 + 40 * MapView.TILE, 29))
	var lit := _tree(Vector2(24, 29 + 40 * MapView.TILE))
	rows.stand(near, Vector2i(1, 1), false)
	rows.stand(far, Vector2i(41, 1), false)
	rows.stand(lit, Vector2i(1, 41), true)
	rows.show_within(Rect2(0, 0, 320, 180))
	assert_true(near.is_visible_in_tree(), "on the screen")
	assert_false(far.is_visible_in_tree(), "a screen and more east of it")
	assert_true(lit.is_visible_in_tree(), "south of it, but it may cast")
	assert_eq(rows.casting(), [lit] as Array[Node], "and it alone goes to the night's feet")
	# Its crown a cell past the screen's west edge, the lean and the cell more
	# keep it.
	rows.show_within(Rect2(48, 0, 320, 180))
	assert_true(near.is_visible_in_tree(), "its crown just off the screen")
	rows.show_within(Rect2(24 + 30 * MapView.TILE, 0, 320, 180))
	assert_false(near.is_visible_in_tree(), "gone west")
	assert_true(far.is_visible_in_tree(), "come into the screen")


## Neighbours._drop frees a drawing's nodes deepest first, a few hundred a
## frame, so a row can be freed while RimWoods is still in the tree: the rows
## left are still shown or hidden as the view moves, and the freed one is let
## go (a typed loop over it was a script error that left the rest unset).
func test_a_row_freed_while_its_drawing_is_let_go() -> void:
	var rows := RimWoods.new()
	add_child_autofree(rows)
	var gone := _tree(Vector2(24, 29))
	var near := _tree(Vector2(24, 29 + 2 * MapView.TILE))
	var far := _tree(Vector2(24 + 40 * MapView.TILE, 29 + 4 * MapView.TILE))
	rows.stand(gone, Vector2i(1, 1), false)
	rows.stand(near, Vector2i(1, 3), false)
	rows.stand(far, Vector2i(41, 5), false)
	rows.show_within(Rect2(0, 0, 320, 180))
	assert_true(near.is_visible_in_tree(), "on the screen")
	assert_false(far.is_visible_in_tree(), "a screen and more east of it")
	var row := gone.get_parent()
	gone.free()
	row.free()
	rows.show_within(Rect2(24 + 30 * MapView.TILE, 0, 320, 180))
	assert_engine_error_count(0, "no freed row looked at")
	assert_false(near.is_visible_in_tree(), "gone west")
	assert_true(far.is_visible_in_tree(), "come into the screen")
	assert_eq(rows._covers.size(), 2, "the freed row let go")


## A tree of the woods as MapView stands it: its foot at `at`, its 16x32
## picture over it.
func _tree(at: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = PlaceholderTexture2D.new()
	(sprite.texture as PlaceholderTexture2D).size = Vector2(16, 32)
	sprite.position = at
	sprite.offset = Vector2(0, -16)
	return sprite
