extends GutTest
## Nothing a map's drawing makes is left outside the tree (PIX-504): a
## healed ash-field floor made its sprite before deciding to draw nothing,
## one node leaked on every build, which `flows.sh` now fails a flow on.

static func _orphans() -> int:
	return int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))


func test_a_healed_ash_floor_leaves_no_sprite() -> void:
	var view := MapView.new(MapData.load_by_id(AshRuins.MAP), null)
	var before := _orphans()
	AshRuins._draw(view, {"kind": "floor", "cell": Vector2i(4, 4), "mended": true, "size": Vector2i(3, 3)})
	assert_eq(_orphans(), before, "nothing to draw, nothing made")
