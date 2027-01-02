extends GutTest
## The huts at the houses' scale (PIX-557): the waystations' huts, the
## Mirefen's stilt huts and Gunnar's lodge were smaller than the houses, their
## doors 9 or 10 pixels and the hero 14. Each stands on three cells (HouseArt),
## its door one the hero fits, and blocks the open ground behind it its roof
## stands over (PIX-557's reviews: a hero there was lost behind it, a barrel
## hidden under Gunnar's).


func test_each_hut_stands_on_three_cells() -> void:
	var post := PostState.new()
	var settlement := SettlementState.new()
	for place: String in Routes.places():
		Routes.tally(post, place, "bram", Routes.station_at(place) if not Routes.station(place).is_empty() else Routes.signs_at(place))
		var work := String(Routes.station(place).get("work", ""))
		if work != "":
			settlement.projects.append(work)
	var reach := MapData.load_by_id(Routes.MAP)
	var huts: Array = Routes.plan(reach, post, settlement, Hamlet.kept_on(reach, {}))["pieces"].filter(func(piece: Dictionary) -> bool: return piece["kind"] == "hut")
	assert_eq(huts.size(), 4, "every waystation's hut stands")
	for hut: Dictionary in huts:
		var cell: Vector2i = hut["cell"]
		var wall := [cell, cell + Vector2i.RIGHT, cell + Vector2i(2, 0)]
		assert_eq(hut["cells"].slice(-3), wall, "%s's hut on three cells" % hut["place"])
		for x in 3:
			for y in [1, 2]:
				var behind := cell + Vector2i(x, -y)
				assert_eq(behind in hut["cells"], reach.is_walkable(behind), "%s's hut blocks the open ground under its roof at %s" % [hut["place"], behind])
	var fen := MapData.load_by_id(MireDressing.MAP)
	var laid := MireDressing.lay(fen, Hamlet.kept_on(fen, {}))
	assert_eq(laid["huts"], MireDressing.HUTS, "every stilt hut stands")
	for hut: Vector2i in laid["huts"]:
		assert_eq(MireDressing.hut_cells(hut).size(), 3 * MireDressing.HUT_DEEP, "the stilt hut at %s three cells wide, blocking the rows its raised house stands over" % hut)
		assert_eq(MireDressing.hut_cells(hut).slice(-3), [hut, hut + Vector2i.RIGHT, hut + Vector2i(2, 0)], "its wall's row last")
		for cell in MireDressing.hut_cells(hut):
			assert_has(laid["blocks"], cell, "and blocks %s" % cell)
	for art: String in ["lodge_down", "lodge_half", "lodge_up"]:
		assert_eq(Hamlet.cells_of({"art": art, "cell": Vector2i.ZERO}).size(), 3, "Gunnar's %s on three cells" % art)


## Gunnar's lodge (walls up, then open) blocks all
## the ground under its roof, and nothing of the Frostgate's stands there
## (PIX-557's review: it blocked its wall's row alone, the hero walked in
## behind its roof and was lost, and the camp's barrel stood hidden).
func test_a_built_lodge_leaves_nothing_under_its_roof() -> void:
	var map := MapData.load_by_id("frostgate")
	for step: int in [1, 2]:
		var post := PostState.new()
		Routes.tally(post, "frostgate", "bram", int(Hubs.marks()[step]))
		var lodges: Array = Hamlet.plan(map, Hamlet.kept_on(map), Hubs.dressing(map.id, post))["pieces"].filter(func(piece: Dictionary) -> bool:
			return piece.get("art", "") in ["lodge_half", "lodge_up"])
		assert_eq(lodges.size(), 1, "the lodge stands at step %d" % (step + 1))
		var foot: Vector2i = lodges[0]["cell"]
		for y in range(foot.y - Routes.HUT.y + 1, foot.y + 1):
			for x in range(foot.x, foot.x + Routes.HUT.x):
				var cell := Vector2i(x, y)
				assert_true(map.is_walkable(cell), "nothing of the map's under its roof at %s" % cell)
				assert_has(lodges[0]["cells"], cell, "and the lodge blocks %s" % cell)


func test_the_hero_fits_each_door() -> void:
	var hero: int = Figures.frames(Figures.plain("warrior")).get_frame_texture("idle_down", 0).get_image().get_used_rect().size.y
	for piece: String in ["waystation", "stilt_hut", "lodge_half", "lodge_up"]:
		var facts := HouseArt.about(piece)
		assert_gte(int(facts["cells"][0]), 3, "%s three cells wide" % piece)
		var door: Array = facts["door"]
		assert_gte(int(door[2]) - int(door[0]) + 1, 12, "%s's door 12 wide" % piece)
		# But for the tuft on the top of their head, and its outline.
		assert_gte(int(door[3]) - int(door[1]) + 1, maxi(18, hero - 2), "%s's door as tall as the hero" % piece)
