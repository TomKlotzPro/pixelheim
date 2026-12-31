extends GutTest
## areas: town story night
## The people over the river (npcs.json's perrine, auberon, gudrun, tilly,
## osmund and prudence): the coin that runs through them, and the lamps
## Tilly lights (features/lamplighter).

const Lamplighter := preload("res://scripts/features/lamplighter/feature.gd")
const WHO: Array[String] = ["perrine", "auberon", "gudrun", "tilly", "osmund", "prudence"]


## Asked round and round, each says their own once and the coin is found:
## the stage leans, the wedge, what the wedge is, and the clerk's last line.
func test_the_coin_is_found_by_asking_round() -> void:
	var folk := Npcs.townsfolk().filter(func(npc: Dictionary) -> bool: return npc["id"] in WHO)
	assert_eq(folk.size(), WHO.size())
	var seen: Array[String] = []
	var met := func(when: Dictionary) -> bool: return when["kind"] == "seen" and when["sceneId"] in seen
	for turn in 40:
		var line := Npcs.once_line(folk[turn % folk.size()], seen, met)
		if not line.is_empty():
			seen.append(Npcs.said_id(line["id"]))
	var chain: Array = ["stage_leans", "stage_wedge", "stage_under", "coin_found"].map(func(id: String) -> int: return seen.find(Npcs.said_id(id)))
	assert_does_not_have(chain, -1, "the coin is found: %s" % [seen])
	var in_order := chain.duplicate()
	in_order.sort()
	assert_eq(chain, in_order, "one hears it from the other")
	for npc: Dictionary in folk:
		assert_true(npc["linesWhen"].any(func(entry: Dictionary) -> bool: return entry["when"].get("sceneId", "") == Npcs.said_id("coin_found")), "%s has heard" % npc["id"])


func test_tilly_lights_the_nearest_first_and_goes_home() -> void:
	var map := MapData.load_by_id("town")
	var home := Vector2i(92, 23)
	var lamps: Array[Dictionary] = []
	for cell: Vector2i in [Vector2i(94, 38), Vector2i(94, 12), Vector2i(98, 32)]:
		lamps.append({"cell": cell})
	var at := home
	var order: Array[Vector2i] = []
	for turn in lamps.size():
		var next := Lamplighter.next_of(lamps, at)
		at = Lamplighter.beside(next, map, home)
		assert_true(map.is_walkable(at) and Npcs.near(next["cell"], {at: true}), "beside %s" % next["cell"])
		next["lit"] = true
		order.append(next["cell"])
	assert_eq(order, [Vector2i(98, 32), Vector2i(94, 38), Vector2i(94, 12)] as Array[Vector2i])
	assert_eq(Lamplighter.beside(Lamplighter.next_of(lamps, at), map, home), home, "none left: home")
