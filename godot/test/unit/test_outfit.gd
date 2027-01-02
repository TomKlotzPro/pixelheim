extends GutTest
## Worn gear drawn on the hero (PIX-129): a layer a piece on the shared body
## (HeroArt), each on the rig's cells, in the order hero.json gives.


## The cells of `sheet` where it differs from `other`, by column.
func _changed(sheet: Image, other: Image) -> Dictionary:
	var out := {}
	for column in sheet.get_width() / HeroArt.CELL:
		for row in sheet.get_height() / HeroArt.CELL:
			var cell := Rect2i(column * HeroArt.CELL, row * HeroArt.CELL, HeroArt.CELL, HeroArt.CELL)
			if sheet.get_region(cell).get_data() != other.get_region(cell).get_data():
				out[column] = true
	return out


func _sheet(worn: Dictionary) -> Image:
	return HeroArt.texture(worn).get_image()


## The items worn in `slot`, all of the catalogue's.
func _worn_in(slot: String) -> Array:
	return Catalog._data()["items"].keys().filter(func(id: String) -> bool: return Catalog.item(id).get("slot", "") == slot)


func test_nothing_drawable_worn_keeps_the_look() -> void:
	assert_eq(Figures.dressed("warrior", {"ring1": "band_of_grit"})["sheet"], Figures.plain("warrior")["sheet"])


func test_the_weapon_in_hand_is_the_weapon_swung() -> void:
	# PIX-172: the attack follows the weapon, not the role.
	assert_eq(Figures.dressed("warrior", {"weapon": "hunting_bow"})["attack"], "bow")
	assert_eq(Figures.dressed("mage", {"weapon": "war_hammer"})["attack"], "sword")
	assert_eq(Figures.dressed("ranger", {"weapon": "shadow_dagger"})["attack"], "sword", "a dagger slashes")
	assert_eq(Figures.dressed("ranger", {"weapon": "arch_staff"})["attack"], "staff")
	assert_eq(Figures.dressed("cleric", {})["attack"], "staff", "bare hands keep the role's own")
	for item_id: String in Catalog._data()["items"]:
		var item: Dictionary = Catalog.item(item_id)
		if item.get("slot", "") == "weapon":
			assert_true(Figures.WEAPON_ATTACKS.has(item["sprite"]), "%s swings something" % item_id)


func test_casters_start_with_a_staff() -> void:
	var state: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	for role_id: String in ["mage", "cleric", "necromancer"]:
		state.new_game("Robin", role_id)
		assert_eq(state.pack.worn_items().get("weapon", ""), "apprentice_staff", role_id)


func test_every_piece_is_drawn_and_no_two_helms_or_bodies_look_alike() -> void:
	for slot: String in ["head", "body"]:
		var seen := {}
		for id: String in _worn_in(slot):
			var layer: String = HeroArt.layers({slot: id})[slot][0]
			assert_eq(layer, "%s_%s" % [slot, id], "%s is drawn" % id)
			var data := HeroArt._image(layer).get_data().hex_encode().hash()
			assert_false(seen.has(data), "%s and %s share a look" % [id, seen.get(data, "")])
			seen[data] = id
	for id: String in _worn_in("weapon"):
		assert_true(HeroArt.layers({"weapon": id}).has("weapon"), "%s is drawn" % id)
	for id: String in _worn_in("offhand"):
		assert_true(HeroArt.layers({"offhand": id}).has("shield"), "%s is drawn" % id)
	for slot: String in ["hands", "feet", "offhand"]:
		for id: String in _worn_in(slot):
			# What is woven of reeds keeps theirs.
			assert_true(Catalog.item(id).has("tint") or Catalog.item(id).get("shape", "") == "reed", "%s has a colour" % id)
			assert_ne(Figures.dressed("warrior", {slot: id})["sheet"], Figures.plain("warrior")["sheet"], "%s shows" % id)


func test_every_layer_lies_on_the_rigs_cells() -> void:
	var said := FigureArt.table("hero/hero.json")
	var size := Vector2i(int(FigureArt.table(FigureArt.RIG)["columns"]), 5) * HeroArt.CELL
	for kind: String in ["bodies", "heads", "weapons", "shields"]:
		for layer: String in said[kind]:
			assert_eq(HeroArt._image(layer).get_size(), size, layer)
	# By a painter of its own (tools/hand/hero_beard.py), to be run again with the rig's.
	assert_eq(HeroArt._image("beard").get_size(), size, "beard")


## Tom: walking to a side and up or down at once, the hero slid, drawn from
## the front or the side. Three quarters on, every piece is drawn standing,
## walking and in the saddle, and nothing else is: the rest of those rows weighs
## nothing.
func test_every_piece_is_drawn_on_the_diagonals_standing_and_walking() -> void:
	var said := FigureArt.table("hero/hero.json")
	var rig := FigureArt.table(FigureArt.RIG)
	var frames := Figures.frames(Figures.plain("warrior"))
	for way: String in Gait.EIGHT:
		for action: String in ["idle", "walk", "ride"]:
			assert_eq(frames.get_frame_count("%s_%s" % [action, way]), frames.get_frame_count(action + "_down"), "%s %s" % [action, way])
	var wanted := {}
	for action: String in ["idle", "walk", "ride"]:
		for beat in int(rig[action]["frames"]):
			wanted[int(rig[action]["at"]) + beat] = true
	for kind: String in ["bodies", "heads", "weapons", "shields"]:
		for layer: String in said[kind]:
			for row: int in [FigureArt.HERO["down_right"][0], FigureArt.HERO["up_right"][0]]:
				for column in int(rig["columns"]):
					var cell := HeroArt._image(layer).get_region(Rect2i(column * HeroArt.CELL, row * HeroArt.CELL, HeroArt.CELL, HeroArt.CELL))
					# The night's shirt has its waking there, in the ways between (HeroArt.NIGHT).
					var waking := layer == "body_night" and HeroArt.NIGHT.any(func(one: Array) -> bool: return one[0] == Vector2i(column, row))
					if cell.is_invisible() == (wanted.has(column) or waking):
						fail_test("%s, row %d, column %d" % [layer, row, column])


func test_a_coloured_weapon_recolours_the_blade_and_nothing_else() -> void:
	var sword := _sheet({"weapon": "iron_sword"})
	var fire := _sheet({"weapon": "dragonbane"})
	var layer := HeroArt._image("weapon_sword")
	var touched := 0
	for y in fire.get_height():
		for x in fire.get_width():
			if fire.get_pixel(x, y) != sword.get_pixel(x, y):
				touched += 1
				if layer.get_pixel(x, y).a == 0.0:
					fail_test("%d,%d is no part of the sword" % [x, y])
					return
	assert_gt(touched, 200, "the blade takes the colour")


func test_a_bow_takes_its_colour_whole_and_an_axe_keeps_its_wooden_haft() -> void:
	# Laid over brown wood, a pale bow stayed brown on the map.
	for row: Array in [["weapon_bow", false], ["weapon_axe", true]]:
		var dyed := HeroArt._dyed(row[0], Color(0.78, 0.86, 0.92))
		var wood := 0
		for i in dyed.get_width() * dyed.get_height():
			var pixel := dyed.get_pixel(i % dyed.get_width(), i / dyed.get_width())
			wood += int(pixel.a > 0.0 and pixel.to_html(false) in HeroArt.WOOD)
		assert_eq(wood > 0, row[1], "%s: %d pixels of plain wood" % [row[0], wood])


func test_gloves_cover_the_hands_and_boots_the_boots() -> void:
	var worn := HeroArt._gear_dyes({"hands": "blackiron_gauntlets", "feet": "frost_boots"})
	var body := Figures.dyed(HeroArt._image("body_plain"), HeroArt.CELL, worn)
	var left := {}
	for y in body.get_height():
		for x in body.get_width():
			var tone := body.get_pixel(x, y).to_html(false)
			# Their darkest tones may be another ramp's too (a line).
			if body.get_pixel(x, y).a > 0.0 and tone in HeroArt.SKIN.slice(0, 4) + HeroArt.BOOT.slice(0, 4):
				left[tone] = true
	assert_eq(left.keys(), [], "no bare hand, no plain leather")
	assert_ne(_sheet({"hands": "blackiron_gauntlets"}).get_data(), _sheet({}).get_data())


## A wand is held in one hand: only the bow and a staff put the shield away.
func test_both_hands_on_a_weapon_put_the_shield_away() -> void:
	var said := FigureArt.table(FigureArt.RIG)
	for weapon: String in ["moon_wand", "apprentice_staff"]:
		var shown := _changed(_sheet({"offhand": "warden_kite", "weapon": weapon}), _sheet({"weapon": weapon}))
		for action: String in ["idle", "walk", "sword", "bow", "staff"]:
			var at := int(said[action]["at"])
			var away := action == "bow" or (action == "staff" and weapon == "apprentice_staff")
			assert_eq(shown.has(at), not away, "%s, %s: on the arm or away" % [weapon, action])


## Swung with the arm, it went behind their back in half the run's pictures.
func test_a_shield_seen_from_the_side_stays_before_them() -> void:
	var said := FigureArt.table(FigureArt.RIG)
	var bare := _sheet({})
	var shapes := {}
	for id: String in _worn_in("offhand"):
		shapes[Catalog.item(id).get("shape", "")] = id
	for id: String in shapes.values():
		var held := _sheet({"offhand": id})
		for action: String in ["idle", "walk"]:
			for frame in int(said[action]["frames"]):
				var from := Vector2i(int(said[action]["at"]) + frame, 1) * HeroArt.CELL
				var seen := 0
				for i in HeroArt.CELL * HeroArt.CELL:
					var at := from + Vector2i(i % HeroArt.CELL, i / HeroArt.CELL)
					seen += int(held.get_pixelv(at) != bare.get_pixelv(at))
				assert_gt(seen, 20, "%s, %s %d" % [id, action, frame])


func test_the_pack_says_what_is_worn_where() -> void:
	var pack := InventoryState.new()
	var helm := InventoryState.create_gear("iron_helm")
	var robe := InventoryState.create_gear("mage_robe")
	pack.gear.append_array([helm, robe])
	pack.equipped = {"head": helm["uid"], "body": robe["uid"], "feet": "gone"}
	assert_eq(pack.worn_items(), {"head": "iron_helm", "body": "mage_robe"})


func test_every_hero_starts_in_their_own_plain_clothes() -> void:
	# A survivor, not a soldier (PIX-242), in what someone of their class would
	# leave home in, on the map as in the book.
	var on_map := {}
	var in_book := {}
	for role_id: String in Figures.ROLE_ATTACKS:
		var worn: Dictionary = Figures.plain(role_id)["worn"]
		var body: String = HeroArt.layers(worn)["body"][0]
		assert_true(ResourceLoader.exists(HeroArt.FOLDER + body + ".png"), body)
		on_map[body] = true
		in_book[HeroDoll.shapes(worn)["body"]] = true
		assert_eq(HeroArt.layers(Figures.clad(role_id, {"body": "mage_robe"}))["body"][0], "body_mage_robe", "%s in a robe looks like anyone in it" % role_id)
	assert_eq([on_map.size(), in_book.size()], [7, 7], "no two alike")
	assert_eq(Figures.plain("mage")["attack"], "staff", "the role still casts")


func test_a_glow_stops_where_another_piece_covers_it() -> void:
	assert_null(HeroArt.shining({"body": "leather_armor"}), "leather has none")
	var worn := {"body": "emberforged_plate", "head": "emberforged_helm", "offhand": "tower_shield"}
	var shines := HeroArt.shining(worn).get_image()
	var glow := HeroArt._image("body_emberforged_plate_lit")
	var layers := HeroArt.layers(worn)
	layers.erase("body")
	var over := layers.values().map(func(layer: Array) -> Image: return HeroArt._image(layer[0]))
	var count := {"shown": 0, "covered": 0, "wrong": 0}
	# The front row, where everything else lies over the plate.
	for y in HeroArt.CELL:
		for x in glow.get_width():
			if glow.get_pixel(x, y).a > 0.0:
				var covered: bool = over.any(func(piece: Image) -> bool: return piece.get_pixel(x, y).a > 0.0)
				count["covered" if covered else "shown"] += 1
				count["wrong"] += int(covered == (shines.get_pixel(x, y).a > 0.0))
	assert_gt(count["shown"], 0, "the seams shine")
	assert_gt(count["covered"], 0, "some lie under the helm, a hand or the shield")
	assert_eq(count["wrong"], 0, "and none of those shine through")


## Only what changes is dyed again: whatever was drawn before it, an outfit
## comes out the same.
func test_a_piece_kept_is_the_piece_drawn() -> void:
	var plain := {"hair": "jet", "skin": "umber", "body": "iron_armor", "feet": "leather_boots"}
	var crowned := plain.merged({"head": "village_crown"})
	HeroArt._kept = {}
	var fresh := HeroArt._dress(crowned).get_data()
	HeroArt._dress(plain.merged({"skin": "cocoa"}, true))
	HeroArt._dress(plain)
	assert_eq(hash(HeroArt._dress(crowned).get_data()), hash(fresh))
	assert_ne(hash(HeroArt._dress(plain).get_data()), hash(fresh))
