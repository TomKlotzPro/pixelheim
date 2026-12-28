extends GutTest
## The Kings' Vault's floor throws back what stands over it (PolishedFloor):
## each wall from its own foot out, nothing on a carpet, no more than the
## ground there is.


## A picture five cells high: a wall's foot at row 30 over its first cells,
## ground down to row 50 there and to the end beside it.
func _work() -> Dictionary:
	return {
		"rock": Image.create(96, 96, false, Image.FORMAT_RGBA8),
		"runs": [[0, 32, 0, 30, 50, false], [32, 64, 0, 30, 96, false]],
		"plan": {"flats": {Vector2i(3, 2): "carpet_5", Vector2i(0, 2): "crack"}},
	}


func test_each_row_knows_how_far_out_it_lies() -> void:
	var feet := PolishedFloor._feet(_work())
	var out_from := func(x: int, y: int) -> int:
		return roundi(feet.get_pixel(x, y).r * 255.0)
	assert_eq([out_from.call(4, 29), out_from.call(4, 30), out_from.call(4, 49)], [0, 1, 20], "from the first row under the wall")
	assert_eq(out_from.call(4, 50), 0, "never past the ground's end")
	assert_eq([out_from.call(40, 30 + PolishedFloor.HIGH - 1), out_from.call(40, 30 + PolishedFloor.HIGH)], [PolishedFloor.HIGH, 0], "no further than HIGH")


func test_a_carpet_throws_nothing_back() -> void:
	var feet := PolishedFloor._feet(_work())
	var corner := Vector2i(3, 2) * MapView.TILE + Vector2i.ONE * PolishedFloor.EDGE
	assert_eq(feet.get_pixelv(corner), Color(0, 0, 0))
	assert_eq(feet.get_pixelv(corner - Vector2i(1, 0)).g, 1.0, "bare stone beside it")
	assert_eq(feet.get_pixelv(Vector2i(4, 2 * MapView.TILE + PolishedFloor.EDGE + 2)).g, 1.0, "and over a crack")
