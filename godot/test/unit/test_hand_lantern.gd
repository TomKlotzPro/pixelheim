extends GutTest
## The light comes from its sources (PIX-530): no light follows a hero
## without one, the Tin Lantern they carry brings it back (Odo sells it, the
## pack keeps it in the save), Aske keeps it trimmed, and it hangs lit at
## their belt where the frame has it.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var _items := {}
var _settlers: Array[String] = []
var _steps := 0.0


func before_each() -> void:
	_items = GameState.pack.items.duplicate()
	_settlers = GameState.settlement.settlers.duplicate()
	_steps = GameState.world.steps
	for id: String in Lights.LANTERNS:
		GameState.pack.items.erase(id)
	GameState.settlement.settlers.erase("frost_aske")


func after_each() -> void:
	GameState.pack.items = _items
	GameState.settlement.settlers.assign(_settlers)
	GameState.world.steps = _steps


# --- The item ---------------------------------------------------------------

func test_the_lantern_is_carried_only_when_the_pack_holds_one() -> void:
	assert_false(Lights.carried({}), "no light without one")
	assert_true(Lights.carried({Lights.HAND_LANTERN: 1}))
	assert_false(Lights.carried({Lights.HAND_LANTERN: 0}))
	assert_true(Lights.carried({"lianes_lantern": 1}), "Liane's lights the way too (PIX-535)")


func test_the_tin_lantern_is_a_carried_thing_odo_sells() -> void:
	var item := Catalog.item(Lights.HAND_LANTERN)
	assert_eq(item.get("category", ""), "misc", "carried, not worn: no fight with the shield")
	assert_false(item.get("quest", false), "sold, stored or dropped, its light goes with it")
	assert_eq(Trade.junk_count(Lights.HAND_LANTERN, 1), 0, "\"Sell all junk\" never sells it")
	assert_eq(ItemIcons.source(Lights.HAND_LANTERN), "drawn@lantern", "drawn as the lantern in hand")
	assert_has(Economy.shop_stock("odo", 1), Lights.HAND_LANTERN, "on Odo's shelf from the first stage")


# --- The LightRig -----------------------------------------------------------

func _rig() -> LightRig:
	var hero: Player = autofree(preload("res://test/bare_hero.gd").new())
	var rig: LightRig = autofree(preload("res://scripts/light_rig.gd").new())
	rig.give_lantern(hero)
	return rig


func test_no_light_follows_a_hero_with_none_and_the_lantern_brings_it() -> void:
	var rig := _rig()
	assert_eq(float(rig.lantern.get_meta("energy")), 0.0, "no light follows a hero with none")
	GameState.pack.add_item(Lights.HAND_LANTERN)
	GameState.pack_changed()
	assert_eq(float(rig.lantern.get_meta("energy")), Lights.LANTERN_ENERGY, "bought, it burns as the lantern always did")
	GameState.settlement.settlers.append("frost_aske")
	GameState.settlers_changed.emit()
	assert_almost_eq(rig.lantern.texture_scale, LightRig.lantern_reach(0.33) * 2.0 / Lights.TEXTURE_PX, 0.0001, "Aske keeps it trimmed")
	GameState.pack.remove_item(Lights.HAND_LANTERN)
	GameState.pack_changed()
	assert_eq(float(rig.lantern.get_meta("energy")), 0.0, "sold, its light goes")
	GameState.pack.add_item("lianes_lantern")
	GameState.pack_changed()
	assert_eq(float(rig.lantern.get_meta("energy")), Lights.LANTERN_ENERGY, "Liane's Lantern burns as Odo's does (PIX-535)")
	assert_almost_eq(rig.lantern.texture_scale, LightRig.lantern_reach(0.33) * 2.0 / Lights.TEXTURE_PX, 0.0001, "trimmed by Aske the same")


## A rig lighting a world on `map`, the hero carrying the lantern.
func _lit_rig(map: String) -> LightRig:
	var world: World = preload("res://test/bare_world.gd").new()
	add_child_autofree(world)
	world.map = MapData.load_by_id(map)
	var hero: Player = preload("res://test/bare_hero.gd").new()
	world.add_child(hero)
	var rig: LightRig = preload("res://scripts/light_rig.gd").new()
	rig.world = world
	world.add_child(rig)
	rig.give_lantern(hero)
	GameState.pack.add_item(Lights.HAND_LANTERN)
	GameState.pack_changed()
	return rig


## The pool burns only with its source in sight (the review: the hero fell
## and lay dead, the lantern put away, the pool still round them).
func test_the_fallen_hero_puts_the_lantern_out() -> void:
	var rig := _lit_rig("seacave")
	var hero := rig.lantern.get_parent() as Player
	rig._process(1.0 / 60.0)
	assert_true(rig.lantern.visible, "carried underground, it burns")
	hero.dead = true
	rig._process(1.0 / 60.0)
	assert_false(rig.lantern.visible, "put away as the hero falls, it goes out")
	hero.dead = false
	rig._process(1.0 / 60.0)
	assert_true(rig.lantern.visible, "back in hand, it burns again")


## Lit only in the real dark (the review: a room's dim day burnt a faint
## pool round a cold glass, the glass in hand reads lantern.visible).
func test_the_lantern_is_out_in_a_room_by_day_and_lit_there_at_night() -> void:
	var rig := _lit_rig("town_shop")
	GameState.world.steps = 0.2 * DayNight.DAY_CYCLE_STEPS
	rig._process(1.0 / 60.0)
	assert_gt(rig.dark, 0.1, "a room is dim by day")
	assert_false(rig.lantern.visible, "but no lantern is lit by day")
	GameState.world.steps = Prologue.night_steps()
	rig._process(1.0 / 60.0)
	assert_true(rig.lantern.visible, "lit in the room at night")


## PIX-559: it lit in one frame, a pop (and on the web a hitch). It fades
## in over a second as the dark passes LANTERN_DARK and out as it lifts, at
## once with Reduce motion.
func test_the_lantern_fades_in_and_out() -> void:
	var dark := Lights.LANTERN_DARK
	assert_eq(LightRig.lantern_fade(0.0, dark - 0.01, 0.5, false), 0.0, "not dark enough yet")
	assert_almost_eq(LightRig.lantern_fade(0.0, dark, 0.5, false), 0.5, 0.0001, "half lit half a second in")
	assert_eq(LightRig.lantern_fade(0.5, dark, 0.5, false), 1.0, "whole a second in")
	assert_almost_eq(LightRig.lantern_fade(1.0, dark - 0.01, 0.25, false), 0.75, 0.0001, "going out as the dark lifts")
	assert_eq(LightRig.lantern_fade(0.0, dark, 1.0 / 60.0, true), 1.0, "at once with Reduce motion")


## The rig: as lit as the dark says at once while a map is drawn (a door
## into the night opens on it burning), then fading, its pool's energy
## and the glass in hand with it.
func test_the_rig_fades_the_lantern_after_the_map_is_drawn() -> void:
	var still: bool = GameState.settings.reduce_motion
	GameState.settings.reduce_motion = false
	var rig := _lit_rig("seacave")
	rig._process(1.0 / 60.0)
	assert_eq(rig.lantern_lit, 1.0, "burning from the map's first frame")
	for i in LightRig.WARM_FRAMES:
		rig._process(1.0 / 60.0)
	rig.lantern_lit = 0.0
	for i in 30:
		rig._process(1.0 / 60.0)
	assert_almost_eq(rig.lantern_lit, 0.5, 0.01, "half lit half a second after the dark came")
	assert_true(rig.lantern.visible)
	assert_lt(rig.lantern.energy, Lights.LANTERN_ENERGY_UNDER * 0.6, "its pool at half, flicker and all")
	for i in 31:
		rig._process(1.0 / 60.0)
	assert_eq(rig.lantern_lit, 1.0, "whole a second after")
	GameState.settings.reduce_motion = still


# --- The save ---------------------------------------------------------------

func test_the_lantern_is_kept_in_the_save() -> void:
	var state: Node = autofree(GameStateScript.new())
	state.new_game("Robin", "warrior")
	state.pack.add_item(Lights.HAND_LANTERN)
	var reloaded: Node = autofree(GameStateScript.new())
	reloaded.apply(SaveCodec.reread(state.to_dict()))
	assert_true(Lights.carried(reloaded.pack.items), "in the pack, no field of its own")


# --- The art ----------------------------------------------------------------

## At their belt in every frame they stand in, touching them (a pixel off as
## a blow swings it) and never under their feet; gone once they lie down.
func test_the_lantern_hangs_from_the_hero_in_every_frame() -> void:
	var rig := FigureArt.table(FigureArt.RIG)
	var body := HeroArt._image("body_plain")
	var lantern := HeroArt.lantern().get_image().get_region(Rect2i(0, 0, HeroArt.LANTERN_CELL, HeroArt.LANTERN_CELL))
	for action: String in ["idle", "walk", "give", "sword", "bow", "staff", "drink", "hurt", "death"]:
		for way: String in ["down", "right", "up"]:
			for frame in int(rig[action]["frames"]):
				var ring: Variant = HeroArt.ring("%s_%s" % [action, way], frame)
				var said := "%s %s %d" % [action, way, frame]
				if ring == null:
					assert_true(action == "death" and frame > 0, said + ": only gone when they are down")
					continue
				var corner := Vector2i(ring - HeroArt.LANTERN_RING) + Vector2i.ONE * (HeroArt.CELL / 2)
				var cell := Vector2i(int(rig[action]["at"]) + frame, ["down", "right", "up"].find(way)) * HeroArt.CELL
				var touching := false
				for y in HeroArt.LANTERN_CELL:
					for x in HeroArt.LANTERN_CELL:
						var at := corner + Vector2i(x, y)
						if lantern.get_pixel(x, y).a > 0.0:
							touching = touching or not body.get_region(Rect2i(cell + at - Vector2i.ONE, Vector2i.ONE * 3)).is_invisible()
							assert_lt(at.y, int(rig["ground"]), said + ": never below the feet")
				assert_true(touching, said + ": on them, not beside them")


func test_the_glass_lights_only_where_the_glass_is() -> void:
	var cold := HeroArt.lantern().get_image()
	var glass := HeroArt.lantern_glass().get_image()
	assert_eq(glass.get_size(), cold.get_size())
	assert_eq(cold.get_width(), HeroArt.LANTERN_CELL * HeroArt.LANTERN_FRAMES)
	var lit := 0
	for y in glass.get_height():
		for x in glass.get_width():
			if glass.get_pixel(x, y).a > 0.0:
				lit += 1
				assert_gt(cold.get_pixel(x, y).a, 0.0, "the light at (%d, %d) lies on the glass" % [x, y])
				assert_does_not_have(HeroArt.FLAME, cold.get_pixel(x, y).to_html(false), "put out, no flame is left")
	assert_gt(lit, 0)


## PIX-535: Shade's tile for it read as a small brazier, half the size of
## its neighbours in Odo's list. Drawn in his palette at an icon's size:
## iron round blue glass, a flame in it, most of the cell filled.
func test_the_shop_icon_is_the_lantern_in_hand_at_icon_size() -> void:
	var icon := ItemIcons.texture(Lights.HAND_LANTERN)
	assert_not_null(icon, "drawn in code")
	assert_eq(icon.get_size(), Vector2(16, 16))
	var inked := icon.get_image().get_used_rect()
	assert_gte(inked.size.x, 12, "as wide as its neighbours")
	assert_gte(inked.size.y, 13, "and as tall")
	var keys := "".join(PackedStringArray(LampArt.ICON))
	for key: String in keys.replace(".", ""):
		assert_true(LampArt.PALETTE.has(key), "%s is Shade's" % key)
