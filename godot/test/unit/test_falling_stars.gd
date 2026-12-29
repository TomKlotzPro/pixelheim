extends GutTest
## The stars that fall in the water (FallingStar): across open water in sight,
## and nowhere without any.


func test_one_crosses_open_water_or_none_falls() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 5
	for map: String in ["saltmere", "town", "blackiron"]:
		var data := MapData.load_by_id(map)
		var pond := Rect2(Vector2(60, 24) * MapView.TILE, Vector2(420, 236))
		var from := FallingStar.over(data.grid, pond if map == "town" else Rect2(Vector2.ZERO, Vector2(data.size) * MapView.TILE), dice)
		if map == "blackiron":
			assert_eq(from, Vector2.INF, "no water there")
			continue
		for part: float in FallingStar.SEEN:
			assert_has(PunyTerrain.WATER_GROUNDS, PunyTerrain.ground_of(str(data.grid.get(Packs.cell_of(from + FallingStar.WAY * part), ""))), "%s, %s of its way" % [map, part])
