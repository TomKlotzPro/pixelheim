extends GutTest
## Nothing a map's drawing makes is left outside the tree (PIX-504): a
## healed ash-field floor made its sprite before deciding to draw nothing,
## one node leaked on every build, which `flows.sh` now fails a flow on.

static func _orphans() -> int:
	return int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))


func test_a_burnt_farm_and_a_green_one_leave_no_sprite() -> void:
	var root := Node2D.new()
	add_child_autofree(root)
	var actors := Node2D.new()
	root.add_child(actors)
	var map := MapData.load_by_id(AshRuins.MAP)
	var view := MapView.new(map, actors)
	view.plan(map.spawn)
	view.build(root)
	var before := _orphans()
	for mended: bool in [false, true]:
		for piece: Dictionary in view.get_meta("ash_ruins")["pieces"]:
			AshRuins._draw(view, piece.merged({"mended": mended}, true), mended)
	assert_eq(_orphans(), before, "whatever is made is in the tree")
