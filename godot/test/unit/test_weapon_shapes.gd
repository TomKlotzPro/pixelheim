extends GutTest
## A shape reaches everything that asks for a weapon or a shield by its name:
## a table that hasn't heard of one draws nothing, or swings and sounds as a
## sword.


func test_every_weapon_shape_is_drawn_swings_sounds_and_hangs() -> void:
	const HEARD := {"sword": ["swing", ["hit_blade", "hit_blunt"]], "bow": ["shoot", ["hit_arrow"]], "staff": ["bolt", ["hit_spell"]]}
	var seen: Array[String] = []
	for item_id: String in _of("weapons", "weapon"):
		var shape: String = Catalog.item(item_id)["sprite"]
		assert_not_null(ItemIcons.texture(item_id), "%s on its peg at home" % item_id)
		if shape in seen:
			continue
		seen.append(shape)
		var worn := {"weapon": item_id}
		assert_true(HeroArt.layers(worn).has("weapon"), "%s in the hero's hand" % shape)
		assert_true(HeroArt.ON_END.has(shape) and HeroArt.on_end(worn).get_height() > 12, "%s by the bed" % shape)
		for layer: String in ["metal", "rest"]:
			assert_true(HeroDoll.doc()["at"].has("weapon/%s_%s" % [shape, layer]), "%s in the book" % shape)
		assert_true(Figures.WEAPON_ATTACKS.has(shape), "%s has a blow" % shape)
		var blow: String = Figures.WEAPON_ATTACKS.get(shape, "sword")
		assert_true(blow == "bow" or Sweep.TIPS.has(shape), "%s has its sweep" % shape)
		assert_ne(Bestiary.craft("warrior", shape), Bestiary.craft("warrior", ""), "%s has a rhythm" % shape)
		assert_eq(Sound.swing_for(item_id), HEARD[blow][0], "%s, heard as it goes" % shape)
		assert_has(HEARD[blow][1], Sound.blow_for(item_id), "%s, heard as it lands" % shape)
	assert_gt(seen.size(), 12)


func test_every_shield_shape_is_drawn() -> void:
	for item_id: String in _of("apparel", "offhand"):
		var shape: String = Catalog.item(item_id)["shape"]
		assert_true(HeroArt.layers({"offhand": item_id}).has("shield"), "%s on the hero's arm" % shape)
		assert_true(HeroDoll.doc()["at"].has("shield/" + shape) or HeroDoll.doc()["at"].has("shield/%s_held" % shape) or shape == "reed" and HeroDoll.doc()["at"].has("shield/reed_mark"), "%s in the book" % shape)
		assert_not_null(ItemIcons.texture(item_id), item_id)


func _of(category: String, slot: String) -> Array:
	return Catalog._data()["items"].keys().filter(func(id: String) -> bool: return Catalog.item(id)["category"] == category and Catalog.item(id).get("slot", "") == slot)
