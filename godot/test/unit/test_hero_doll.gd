extends GutTest
## The hero of the book's Stats page (HeroDoll): whatever is worn has its
## layers, chosen as the small hero of the world is dressed.


func _names(worn: Dictionary, hung := false) -> Array:
	return HeroDoll.layers(worn, hung).map(func(layer: Dictionary) -> String: return layer["name"])


func test_every_layer_that_is_named_is_drawn() -> void:
	for name: String in HeroDoll.doc()["at"]:
		assert_true(ResourceLoader.exists(Book.DIR + HeroDoll.DIR + name + ".png"), name)


## Every helmet and armour of the catalogue, and the plain clothes, has its
## big one.
func test_every_head_and_body_the_small_hero_wears_has_its_big_one() -> void:
	for kind: String in ["head", "body"]:
		var sheets: Dictionary = HeroDoll.HEADS if kind == "head" else HeroDoll.BODIES
		for item: String in Catalog._data()["items"]:
			if Catalog.item(item).get("slot", "") == kind:
				assert_has(sheets, item, "%s is drawn" % item)
		for item: String in sheets.keys() + [""]:
			var sheet := String(sheets.get(item, HeroDoll.PLAIN))
			assert_has(_names({kind: item}), "%s/%s" % [kind, sheet], "%s in %s" % [item, sheet])


## And the medallion in the corner has every one of them, under every cut of
## hair: with a new crown on, it showed a hero without a head.
func test_the_corner_shows_every_head_and_body() -> void:
	for name: String in HeroDoll.doc()["at"]:
		if name.begins_with("head/") or name.trim_prefix("body/") in HeroDoll.BODIES.values():
			assert_true(HudArt.doc()["hero"].has(name) or name.ends_with("_back"), name)


## Every weapon and off hand of the catalogue is held, and the page's notes
## know where to point at it.
func test_every_weapon_and_shield_of_the_catalogue_is_held() -> void:
	var held := 0
	for id: String in Catalog._data()["items"]:
		var item := Catalog.item(id)
		if item["category"] == "weapons":
			held += 1
			var names := _names({"weapon": id})
			assert_true(names.has("weapon/%s_metal" % item["sprite"]) or names.has("weapon/%s_rest" % item["sprite"]), "%s: a %s in hand" % [id, item["sprite"]])
			assert_has(HeroDoll.doc()["leads"]["attack"], item["sprite"], id)
		elif item.has("shape"):
			held += 1
			var names := _names({"offhand": id})
			assert_true(names.any(func(name: String) -> bool: return name.begins_with("shield/%s" % item["shape"])), "%s: a %s on the arm" % [id, item["shape"]])
			assert_has(HeroDoll.doc()["leads"]["armour"], item["shape"], id)
			# The same one in the world, on an armour stand and on a save's page.
			assert_has(HeroArt.layers({"offhand": id}), "shield", "%s: a %s in the world" % [id, item["shape"]])
			assert_has(FigureArt.table("hero/stands.json")["shield"], item["shape"], "%s: on a stand" % id)
			for name: String in names:
				assert_has(Book.doc()["small_hero"], name, "%s: on a save's page" % id)
	assert_gt(held, 40, "the whole catalogue looked through")


func test_bare_hands_hold_nothing_and_gloves_take_their_colour() -> void:
	var bare := _names({})
	assert_has(bare, "hands/bare")
	assert_has(bare, "feet/plain")
	assert_false(bare.any(func(name: String) -> bool: return name.begins_with("weapon/")))
	for layer in HeroDoll.layers({"hands": "blackiron_gauntlets"}):
		if layer["name"] == "hands/glove":
			assert_ne(layer["tint"], Color.WHITE, "dyed by the item")
			return
	fail_test("no glove drawn")


## On an armour stand all of the catalogue's gear is drawn too, and nothing of
## whoever wore it: no hair, no hands, no class's clothes, no eyelids, no breath.
func test_a_stand_wears_everything_and_is_nobody() -> void:
	for name: String in HeroDoll.doc()["stand"]["at"]:
		assert_true(ResourceLoader.exists(Book.DIR + HeroDoll.DIR + name + ".png"), name)
	var whose := {"role": "warrior", "cut": "braid", "skin": "tan", "hair": "straw"}
	assert_eq(_names(whose, true), ["stand/post"])
	for id: String in Catalog._data()["items"]:
		var slot := String(Catalog.item(id).get("slot", ""))
		if slot in ["head", "body", "hands", "feet", "weapon", "offhand"]:
			assert_gt(_names(whose.merged({slot: id}), true).size(), 1, "%s is hung up" % id)
	var doll := HeroDoll.new()
	doll.on_stand = true
	add_child_autofree(doll)
	doll.wear(whose)
	doll.breathe()
	assert_eq(doll.get_child_count(), 1, "the stand alone, no eyelids")
	assert_null(doll._breath)


## A breath leaves every piece where it was: nothing drifts off the page.
func test_a_breath_ends_where_it_began() -> void:
	var still: bool = GameState.settings.reduce_motion
	GameState.settings.reduce_motion = false
	var doll := HeroDoll.new()
	add_child_autofree(doll)
	doll.wear({"weapon": "iron_sword"})
	var places := doll.get_children().map(func(piece: Control) -> Vector2: return piece.position)
	for way: Vector2 in [Vector2.DOWN, Vector2.UP]:
		for pieces: Array[Control] in [doll._sinks, doll._head, doll._wind]:
			doll._shift(pieces, way)
	assert_eq(doll.get_children().map(func(piece: Control) -> Vector2: return piece.position), places)
	doll.breathe()
	var first := doll._breath
	doll.wear({"weapon": "iron_sword"})
	assert_false(first.is_valid(), "new gear, a new breath: none of it is left a pixel up")
	assert_true(doll._breath.is_valid())
	GameState.settings.reduce_motion = still
