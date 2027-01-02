extends GutTest
## The night market's rules (NightMarket): its hours, who stands where, and
## what a deed told to a seller is worth.

const GameStateScript := preload("res://scripts/state/game_state.gd")

var state: GameStateScript


func before_each() -> void:
	state = autofree(GameStateScript.new())


func _deed(id: String) -> Dictionary:
	return Catalog.one(NightMarket.data()["deeds"], id)


func test_from_eight_to_midnight() -> void:
	var at := func(minute: int) -> bool: return NightMarket.open(fposmod(minute - DayNight.minute_of(0.0), 1440.0))
	assert_eq([719, 1199, 1200, 1439, 0, 300].map(at), [false, false, true, true, false, false])


func test_everybody_is_reached_from_the_ring() -> void:
	var sea := MapData.load_by_id(Offing.MAP)
	for npc in NightMarket.folk():
		for cell: Array in npc.get("counter", []):
			assert_true(sea.is_walkable(Vector2i(int(cell[0]), int(cell[1]))), "%s from %s" % [npc["id"], cell])


func test_every_kind_asked_for_has_more_than_one_deed() -> void:
	for seller: Dictionary in NightMarket.data()["sellers"]:
		var fits: Array = NightMarket.data()["deeds"].filter(func(deed: Dictionary) -> bool: return seller["wants"] in deed["tags"])
		assert_gt(fits.size(), 1, seller["id"])


func test_nothing_lived_is_nothing_to_tell_not_even_a_lie() -> void:
	assert_eq(NightMarket.hand("carver", state), [] as Array[Dictionary])


func test_the_right_story_buys_at_once_and_only_once() -> void:
	state.progression.hunted.append("mossback")
	assert_eq(NightMarket.hand("carver", state).map(func(card: Dictionary) -> String: return card["id"]), ["mossback", "lie_kraken"])
	assert_eq(NightMarket.tell("carver", _deed("mossback"), state), "head_heron")
	assert_eq(NightMarket.tell("carver", _deed("mossback"), state), "")
	assert_eq(NightMarket.worn("head", state), "head_heron")
	assert_eq(NightMarket.hand("sails", state).size(), 2, "another has not heard it")


func test_two_others_make_one_and_a_lie_none() -> void:
	state.progression.hunted.append_array(["tidecaller", "mossback"])
	var lie: Dictionary = NightMarket.data()["lies"][0].merged({"lie": true})
	assert_eq(NightMarket.tell("tea", lie, state), "")
	assert_eq(NightMarket.tell("tea", _deed("tidecaller"), state), "")
	assert_eq(NightMarket.tell("tea", _deed("mossback"), state), "moon_tea")
	assert_eq(int(state.pack.items.get("moon_tea", 0)), 1)


func test_the_last_put_on_shows_and_the_other_is_spare() -> void:
	NightMarket.give("sail_lilac", state)
	NightMarket.give("sail_amber", state)
	assert_eq(NightMarket.worn("sail", state), "sail_amber")
	assert_eq(NightMarket.spare("sails", state), ["sail_lilac"])
	NightMarket.put_on("sail_lilac", state)
	assert_eq(NightMarket.worn("sail", state), "sail_lilac")


func test_the_tea_takes_the_clock_forward_to_the_other_side() -> void:
	for hour in 24:
		var steps := 2000.0 + hour * 60
		var after := NightGoods.after_tea(steps)
		assert_between(after - steps, 1.0, 1440.0, str(hour))
		assert_false(NightMarket.open(steps) and NightMarket.open(after), str(hour))


func test_the_tea_is_drunk_from_the_pack() -> void:
	state.pack.add_item("moon_tea")
	var drunk: Dictionary = state.upkeep.use_item("moon_tea")
	assert_true(drunk.get("used", false))
	assert_eq(int(state.pack.items.get("moon_tea", 0)), 0)
	assert_eq(NightGoods.opened, "moon_tea")
	NightGoods.opened = ""


## A hand as long as a life: every card of it that shows is whole on the screen and off
## the next one, at most five of them, in either size of letters.
func test_every_card_shown_is_whole() -> void:
	var was: bool = GameState.settings.large_text
	for large: bool in [false, true]:
		GameState.settings.large_text = large
		var hand := StoryCards.new()
		for i in 9:
			hand.cards.append({"id": str(i), "icon": "pearl", "card": "A word"})
			hand._rows.append(hand._card(hand.cards[i]))
			hand._hand.add_child(hand._rows[i])
		for at in 9:
			hand.at = at
			hand._glide = at
			hand._slid = hand._first()
			hand._lay()
			var shown := hand._rows.filter(func(row: Panel) -> bool: return row.visible)
			assert_eq(shown.size(), 3 if large else 5)
			assert_true(hand._rows[at].visible, "the one chosen is in sight")
			for i in shown.size():
				var card := Rect2(shown[i].position, shown[i].size)
				assert_true(Rect2(0, 0, 1280, 720).encloses(card), "%s at %d" % [card, at])
				assert_true(i == 0 or Rect2(shown[i - 1].position, shown[i - 1].size).end.x <= card.position.x)
		hand._hand.free()
		hand.free()
	GameState.settings.large_text = was


func test_the_market_waits_for_its_last_part() -> void:
	# The sea is drawn a little a frame beside the bay: a frame came between two parts.
	var boats := MarketBoats.new()
	boats.view = MapView.new(MapData.load_by_id(Offing.MAP), null)
	add_child_autofree(boats)
	for part in MarketBoats.PARTS:
		assert_false(boats.is_processing(), "before part %d" % part)
		boats.lay(part)
	assert_true(boats.is_processing())
	boats._process(0.1)


func test_nobody_sails_through_who_is_tied_up() -> void:
	var market: MarketBoats = autofree(MarketBoats.new())
	var one := MarketBoats.Moored.new()
	one.at = Vector2(200, 100)
	one.hull = Vector4(180, 100, 220, MapLayer.MIRRORED)
	var lamp := Node2D.new()
	market.add_child(lamp)
	lamp.set_meta("at", one.at)
	one.nodes.append(lamp)
	market.boats.append(one)
	var broadside := Vector2(30, 6)
	assert_null(market.against(one.at, broadside), "it is still out in the dark")
	one.set_meta("held", true)
	assert_eq(market.against(one.at, broadside), one)
	assert_eq(market.against(one.at + Vector2(40, 0), broadside), one, "nor her bow over its stern")
	assert_null(market.against(one.at + Vector2(40, 0), Vector2(12, 18)), "but past it, end on")
	market.rock(one, Vector2(3, 0))
	market._swing(one, 0.2)
	assert_gt(lamp.position.x, one.at.x, "bumped, it gives")
	market._swing(one, MarketBoats.ROCKS_S)
	assert_eq(lamp.position, one.at, "and comes to rest where it was")
