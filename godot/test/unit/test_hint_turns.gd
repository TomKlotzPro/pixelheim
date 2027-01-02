extends GutTest
## The dodge's card opened over L'Appelle-Marée's entrance (PIX-341): over
## his bar, his name and his first words. A first-time hint waits while a
## boss makes its entrance, and shows once it falls (or the hero gets away,
## or the fight has gone on a while); and one hint at a time, the next in
## its turn, nothing lost. PIX-433: a hint is one short line on the battle
## log's place, never a box over the view, never two boxes at once. PIX-345:
## a title card stands clear of what rises over the world. PIX-462: a hint
## shows while what it is about is there, or not at all, left unseen.


## The tallest a "Quest accepted" plate may stand (a line more in large
## reading text, French's longest): past that it is the big box over the
## view Tom can't stand (PIX-446, PIX-471: four lines with the quest's
## story, now its name and its pay).
const PLATE_LINES := 2
## How far the layout stands in from the edges of a desktop's screen, a
## phone's and a tablet's (Touch.hud_offset).
const SCREENS: Array[Vector2] = [Vector2.ZERO, Vector2(140, 0), Vector2(0, 240)]


## Foes as the HUD asks them: the boss hunting the hero, and since when.
class FakeFoes extends Foes:
	var boss: Node = null
	## A foe still on the map (Foes.about).
	var left := true

	func boss_hunting() -> Node:
		return boss

	func about() -> bool:
		return left

	var fighting := false

	func in_fight(_calm := 0.0) -> bool:
		return fighting

	## The foes' labels showing, in the world (Foes.labels).
	var tags: Array[Rect2] = []

	func labels() -> Array[Rect2]:
		return tags

	func to_go_round() -> Array[Vector2i]:
		return []


## What rises over the world, as far as it may yet go (WorldFx.reach).
class FakeFx extends WorldFx:
	var rising: Array[Rect2] = []

	func reach() -> Array[Rect2]:
		return rising


## What the camera has on the screen, all or nothing, the dock at the foot.
class FakeCamera extends CameraRig:
	var sees := true

	func in_view(_at: Vector2, _margin := 0.0) -> bool:
		return sees

	func dock_top() -> float:
		return 720.0


## Its foes, its floats and its camera stand nowhere in the tree: the bare
## world frees them with itself. The map the hero is on is read by its id.
class FakeWorld extends "res://test/bare_world.gd":
	func _init() -> void:
		foes = FakeFoes.new()
		fx = FakeFx.new()
		map = MapData.new()
		map.id = "town"
		camera_rig = FakeCamera.new()


var world: FakeWorld
var hud: Hud
var kept: GameSettings


func before_each() -> void:
	# A new player's hints, never written over the real settings.
	kept = GameState.settings
	GameState.settings = GameSettings.new("user://test_hint_turns.cfg")
	GameState.settings.read_only = true
	world = add_child_autofree(FakeWorld.new())
	hud = Hud.new()
	hud.world = world
	world.add_child(hud)
	hud.root = CanvasLayer.new()
	world.add_child(hud.root)
	hud.boss_bar = preload("res://scripts/boss_bar.gd").new()
	hud.root.add_child(hud.boss_bar)
	world.hud = hud
	world.messages = Messages.new()
	world.messages.world = world
	world.add_child(world.messages)
	world.messages.build_log(hud.root)
	world.messages.build_plate(hud.root)


func after_each() -> void:
	GameState.settings = kept


func _up() -> String:
	return world.messages.hint_up()


func _give_arrow() -> void:
	hud.arrow = HudArrow.new()
	hud.arrow.hud = hud
	hud.root.add_child(hud.arrow)


func test_a_hint_waits_out_a_boss_entrance_and_shows_once_it_falls() -> void:
	world.foes.boss = autofree(Node.new())
	world.foes.boss_noticed_at = GameClock.played()
	hud.hint("dodge")
	assert_eq([_up(), hud.hints.hint_held()], ["", "dodge"], "held, not over the entrance")
	hud.hints.next_hint()
	assert_eq(hud.hints.hint_held(), "dodge", "still held while the entrance plays")
	assert_false("dodge" in GameState.settings.hints_seen, "not seen until it shows")
	world.foes.boss = null
	hud.hints.next_hint()
	assert_eq([_up(), hud.hints.hint_held()], ["dodge", ""], "the boss down: it shows")
	assert_true("dodge" in GameState.settings.hints_seen)


func test_a_long_boss_fight_lets_the_hint_show() -> void:
	world.foes.boss = autofree(Node.new())
	world.foes.boss_noticed_at = GameClock.played() - HudHints.BOSS_HINT_S - 0.1
	hud.hint("dodge")
	assert_eq(_up(), "dodge", "past the entrance, in a calm moment")


func test_one_hint_at_a_time_the_next_in_its_turn() -> void:
	hud.hint("dodge")
	hud.hint("fright")
	hud.hint("fright")
	assert_eq([_up(), hud.hints.hint_held()], ["dodge", "fright"], "the second waits, once")
	world.messages.clear()
	hud.hints.next_hint()
	assert_eq(_up(), "fright", "its turn")


## A new mage fell to three skeletons with two potions on them, the roll's line
## up all the while.
func test_the_potions_key_waits_behind_no_other_hint() -> void:
	var hp := GameState.hero.hp
	GameState.pack.items["potion_hp"] = 1
	hud.hint("dodge")
	GameState.hero.hp = int(GameState.hero.stats["maxHp"]) / 2 - 1
	hud.hint("heal")
	assert_eq([_up(), hud.hints.hint_held()], ["heal", ""], "half dead: at once")
	GameState.hero.hp = hp


func test_a_hint_waits_for_a_title_card() -> void:
	var card := hud.cards.title_card("La Grotte marine", "")
	hud.hint("dodge")
	assert_eq(hud.hints.hint_held(), "dodge", "not over the place's name")
	card.free()
	hud.hints.next_hint()
	assert_eq(_up(), "dodge")


func test_a_title_card_holds_a_hint_already_up() -> void:
	var chips := world.messages.log_box
	hud.hint("dodge")
	var first: Node = chips.get_child(0)
	var card := hud.cards.title_card("Saltmere", "")
	world.messages.update()
	assert_true(first.is_queued_for_deletion(), "not beside the card")
	assert_eq(_up(), "dodge", "waiting, not lost")
	card.free()
	world.messages.update()
	var back := chips.get_children().filter(func(chip: Node) -> bool: return not chip.is_queued_for_deletion())
	assert_eq(back.size(), 1, "back as the card goes")


## PIX-462: the roll's tip came up after the hounds were dead, behind the
## plate all the fight. Its moment gone, it never shows and stays unseen,
## held or waiting; the next foe brings it.
func test_a_hint_past_its_moment_is_not_shown_and_stays_unseen() -> void:
	var chips := world.messages.log_box
	world.messages.flash("The slime was carrying a traveller's pouch.")
	hud.hint("dodge")
	assert_eq([_up(), chips.get_child_count()], ["dodge", 0], "behind the plate")
	world.foes.left = false
	world.messages.update()
	world.messages.message_fade.custom_step(30.0)
	assert_eq([_up(), chips.get_child_count()], ["", 0], "gone with the hounds")
	var card := hud.cards.title_card("Pixelheim", "")
	world.foes.left = true
	hud.hint("dodge")
	world.foes.left = false
	card.free()
	hud.hints.next_hint()
	assert_eq([_up(), hud.hints.hint_held()], ["", ""], "held past its moment: gone")
	assert_false("dodge" in GameState.settings.hints_seen, "unseen, for the next time")
	world.foes.left = true
	hud.hint("dodge")
	assert_eq([_up(), chips.get_child_count()], ["dodge", 1], "the next foe brings it")
	assert_true("dodge" in GameState.settings.hints_seen)


## The Seam Warden can't be hurt: « your next strike hits much harder » came up
## in the middle of its charges, and said to go on striking.
func test_no_hint_of_a_harder_blow_while_nothing_counts() -> void:
	var great: Enemy = autofree(Enemy.new())
	great.named = Hunts.named("seam_warden")
	world.foes.boss = great
	hud.hint("last_instant")
	hud.hint("dodge")
	assert_eq(_up(), "dodge", "how to roll is what it takes")
	assert_false("last_instant" in GameState.settings.hints_seen, "left for a foe that can be hurt")
	great.named = Hunts.named("greymaw")
	assert_true(hud.hints.hint_there("last_instant"))


## The roll's tip, cut short by a level's plate, came back over the road's slime,
## dead since. Nothing fallen, it still comes back in full.
func test_the_rolls_tip_does_not_come_back_over_the_fallen() -> void:
	for fell: int in [0, 1]:
		world.messages.clear()
		GameState.settings.hints_seen.erase("dodge")
		hud.hint("dodge")
		world.messages.flash("The slime was carrying a traveller's pouch.")
		world.foes.kills += fell
		world.messages.message_fade.custom_step(30.0)
		assert_eq(_up(), "" if fell else "dodge", "%d fallen since" % fell)


## The roll's tip, kept off the screen a whole fight by « Not enough MP », came up
## over the Tidecaller's empty hall. Said before any fight (the road's edge) it
## still has its turn, and one cut short comes back in full.
func test_a_tip_the_fight_never_let_show_goes_with_it() -> void:
	for fought: bool in [true, false]:
		world.messages.clear()
		world.messages.flash("Not enough MP.")
		world.foes.fighting = fought
		hud.hint("dodge")
		world.messages.update()
		world.foes.fighting = false
		world.messages.message_fade.custom_step(30.0)
		assert_eq([_up(), "dodge" in GameState.settings.hints_seen], ["", false] if fought else ["dodge", true], "fought: %s" % fought)
	world.messages.clear()
	world.foes.fighting = true
	hud.hint("last_instant")
	world.messages.log_fight("Greymaw has seen you.")
	world.foes.fighting = false
	(world.messages.log_box.get_child(-1).get_meta("fade") as Tween).custom_step(30.0)
	assert_eq(_up(), "last_instant", "shown already, cut short: in full after it")


## PIX-462: the board's tip, up as the hero walked past to the hall door,
## came back after the hall's card, inside, where there is no board.
func test_the_board_tip_stays_by_the_board() -> void:
	var chips := world.messages.log_box
	hud.hint("board")
	assert_eq([_up(), chips.get_child_count()], ["board", 1], "the board in sight")
	var card := hud.cards.title_card("Town Hall", "")
	world.messages.update()
	world.map.id = "town_hall"
	world.messages.update()
	card.free()
	world.messages.update()
	var back := chips.get_children().filter(func(chip: Node) -> bool: return not chip.is_queued_for_deletion())
	assert_eq([_up(), back.size()], ["", 0], "not in the hall")
	world.map.id = "town"
	world.camera_rig.sees = false
	assert_false(hud.hints.hint_there("board"), "nor off the screen")


## Each said only where it is of use: the way back from the inn the hero wakes
## in, the wait for the tide on a floor the sea comes into.
func test_the_way_back_and_the_tide_are_told_where_they_are_true() -> void:
	for seen: Array in [["way_back", "town_inn", "seacave"], ["tide", "seacave_galleries", "shafts"]]:
		world.map.id = seen[1]
		assert_true(hud.hints.hint_there(seen[0]), "%s in %s" % [seen[0], seen[1]])
		world.map.id = seen[2]
		assert_false(hud.hints.hint_there(seen[0]), "%s in %s" % [seen[0], seen[2]])


## PIX-433: "Quest accepted" and the journal's hint stood as two boxes at
## once. The plate goes first and the hint's line waits until it has gone.
func test_a_hint_is_a_line_of_the_log_and_waits_behind_the_plate() -> void:
	var chips := world.messages.log_box
	world.messages.flash(Text.t("Quest accepted") + ": A letter.")
	assert_eq(_up(), "journal", "the first quest brings the journal's hint")
	assert_eq(chips.get_child_count(), 0, "not beside the plate")
	world.messages.message_fade.custom_step(30.0)
	assert_eq(chips.get_child_count(), 1, "its turn, the plate gone")
	var line: String = (chips.get_child(0).get_child(0) as Label).text
	assert_string_contains(line, Controls.say("{key:journal}"), "the player's own key")


## What a place says of itself goes ahead of what was said before the hero came
## in (the sea cave's warning waited 22 s behind a letter's thanks, its tide
## long crossed), and what it put back is said in full after it.
func test_a_place_speaks_before_what_followed_the_hero_in() -> void:
	var said := func() -> String:
		var lines := world.messages.log_box.get_children().filter(func(chip: Node) -> bool: return not chip.is_queued_for_deletion())
		return ((lines[0] as Node).get_child(0) as Label).text if not lines.is_empty() else ""
	world.messages.flash("Old Wenna sends Brin's best rope.")
	world.messages.flash("A post box goes up on the square.")
	world.map.id = "seacave"
	world.messages.log_here("The Sea Cave, floor 1 of 3", true)
	hud.hint("tide")
	assert_false(world.messages.up(), "the thanks step aside")
	assert_eq(said.call(), "The Sea Cave, floor 1 of 3")
	var name_chip: Node = world.messages.log_box.get_child(0)
	(name_chip.get_meta("fade") as Tween).custom_step(30.0)
	assert_string_contains(said.call(), "sea comes and goes", "then what to do there")
	assert_false(world.messages.up())
	for chip: Node in world.messages.log_box.get_children():
		if not chip.is_queued_for_deletion():
			(chip.get_meta("fade") as Tween).custom_step(30.0)
	assert_string_contains(world.messages.message_label.text, "Brin's best rope", "and the first of them again")
	# What is said once they are there is an answer to something: at once.
	world.messages.log_here("The Sea Cave, floor 2 of 3", true)
	assert_false(world.messages.up())
	world.messages.flash("The Hollow Captain hears the bell, not you.")
	assert_string_contains(world.messages.message_label.text, "hears the bell", "E is answered at once")
	assert_true(world.messages.up())
	world.messages.log_here("The roof fell in here, long ago.")
	assert_true(world.messages.up(), "and what they find there cuts no answer off")


## PIX-446: the "Quest accepted" plate says what a quest pays in full.
## PIX-471: and not the quest's story, which the journal holds. The longest,
## the journal's key after its name, fits the plate in English and French,
## in large reading text too, its tag the size of its words.
func test_every_quest_accepted_plate_is_its_name_and_its_pay() -> void:
	for large: bool in [false, true]:
		GameState.settings.large_text = large
		world.messages.message_box.free()
		world.messages.build_plate(hud.root)
		for lang: String in ["en", "fr"]:
			Text.apply(lang)
			var most := 0
			for quest: Dictionary in Quests.all():
				var said := Quests.accepted(quest, true)
				assert_false(String(quest["brief"]) in said, "%s (%s): its story is the journal's" % [quest["id"], lang])
				assert_string_contains(said, String(quest["name"]) + " " + Controls.say(Text.t("(press {key:journal})")) + ".", "where it went, hints off or on")
				assert_false(Controls.say(Text.t("(press {key:journal})")) in Quests.accepted(quest), "the hint seen: the name alone")
				if Quests.pay(quest) != "":
					assert_string_contains(said, Quests.pay(quest), "%s (%s): its pay in full" % [quest["id"], lang])
				var lines := _plate_lines(said)
				assert_lte(lines, PLATE_LINES + int(large), "%s (%s, large %s): %s" % [quest["id"], lang, large, said])
				most = maxi(most, lines)
			gut.p("%s, large text %s: the longest plate %d lines" % [lang, large, most])
		assert_eq(world.messages.message_tag.get_theme_font_size("font_size"), world.messages.message_label.get_theme_font_size("font_size"),
			"the tag as big as the words")
	Text.apply("en")
	Text.apply("fr")
	assert_string_contains(Quests.pay({"reward": {"gold": 70, "xp": 25}}), "70\u202for, 25\u202fXP", "a no-break space between a number and its unit")
	Text.apply("en")
	# The space alone proves no wrap: this binary has ICU's line-break rules
	# built in, an export only with this setting (without it « Rapporte 70 »
	# / « or » parted again on the web build, in large text).
	assert_true(ProjectSettings.get_setting("internationalization/locale/include_text_server_data"), "the export ships the rules that keep them together")


## PIX-471: Maren's tin said who each letter is for and where Bram's crew
## was, four lines over the village. One short line with the journal's key;
## the journal's satchel names them.
func test_marens_letters_are_one_short_line() -> void:
	var given: Array[String] = []
	for quest: Dictionary in Letters.all():
		given.append(quest["objective"]["itemId"])
	for lang: String in ["en", "fr"]:
		Text.apply(lang)
		var said := Controls.say(Letters.taken_line(given))
		assert_eq(_plate_lines(said), 1, "%s: %s" % [lang, said])
		assert_string_contains(said, Controls.say("{key:journal}"), "where they are read")
		assert_lte(said.length(), 60, said)
	Text.apply("en")


## PIX-672: the first night at the inn ended on a three-line plate over the
## room, Sela's word on it, still up after the dream was skipped. Her word
## is her talk's now, and a night's line is one line: in her tent, at the
## inn rested, and with Tam's stew for the most fights, in either language.
func test_a_nights_line_is_one_line() -> void:
	var state: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	state.new_game("Robin", "warrior")
	for lang: String in ["en", "fr"]:
		Text.apply(lang)
		for night: Array in [[0, []], [3, []], [3, ["saltmere_wenna"]]]:
			state.pack.gold = 1000
			state.settlement.town_tier = night[0]
			state.settlement.settlers.assign(night[1])
			var said: String = state.upkeep.rest_at_inn()
			assert_false(Letters.room_line(state.progression) in said, "%s: her word is her talk's" % lang)
			assert_eq(_plate_lines(said), 1, "%s: %s" % [lang, said])
	Text.apply("en")


# ---- A line shows at its moment or not at all (PIX-476) -------------------

## The log's lines on the screen.
func _lines() -> Array:
	var chips := world.messages.log_box.get_children().filter(func(chip: Node) -> bool: return not chip.is_queued_for_deletion())
	return chips.map(func(chip: Node) -> String: return (chip.get_child(0) as Label).text)


## Poison landed at 2.97 s and its line came up at 6.32 s, behind the roll's
## hint, the orc dead. An ailment's line shows as it lands, the hint stepping
## aside; and goes with its foe.
func test_an_ailment_shows_as_it_lands_and_goes_with_its_foe() -> void:
	var alive := [true]
	hud.hint("dodge")
	assert_eq(_lines().size(), 1, "the roll's hint up")
	world.messages.log_now("Orc Raider is afflicted by burn!", func() -> bool: return alive[0])
	assert_eq(_lines(), ["Orc Raider is afflicted by burn!"], "at once, the hint out of its way")
	assert_eq(_up(), "dodge", "the hint barely shown: back after it")
	world.messages.log_now("Orc Raider is afflicted by poison!", func() -> bool: return alive[0])
	assert_eq(_lines(), ["Orc Raider is afflicted by poison!"], "the newest news has the line")
	alive[0] = false
	world.foes.left = false
	world.messages.update()
	assert_eq([_lines(), _up()], [[], ""], "the orc dead: nothing said of it, no hint for no foe")
	assert_eq(world.messages._log.waiting.size(), 0, "and nothing waits to come back")


## The roll's hint held the log for 5 to 7 s of every fight. Read (up
## HINT_READ_S), it is gone for good when a line of the fight comes; and it
## stays no longer than any line, when every other hint keeps its 5 s.
func test_a_hint_read_gives_its_place_to_the_fight() -> void:
	hud.hint("dodge")
	world.messages._log.showing[0]["since"] -= Messages.HINT_READ_S
	world.messages.log_now("Orc Raider is afflicted by burn!")
	assert_eq([_lines(), _up()], [["Orc Raider is afflicted by burn!"], ""])
	assert_true("dodge" in GameState.settings.hints_seen, "shown once")
	world.messages.clear()
	hud.hint("fright")
	var said: String = _lines()[0]
	var chip: Node = world.messages.log_box.get_child(-1)
	(chip.get_meta("fade") as Tween).custom_step(Messages.HINT_SECONDS - 0.1)
	assert_eq(_up(), "fright", "any hint but the roll's stays HINT_SECONDS at least (PIX-433): %s" % said)
	(chip.get_meta("fade") as Tween).custom_step(0.8)
	assert_eq(_up(), "", "and no longer")
	# The roll's reads as long as a line.
	world.messages.clear()
	GameState.settings.hints_seen.erase("dodge")
	hud.hint("dodge")
	said = _lines()[0]
	chip = world.messages.log_box.get_child(-1)
	(chip.get_meta("fade") as Tween).custom_step(UiStyle.reading_seconds(said) + 0.7)
	assert_eq(_up(), "", "the roll's: as long as a line, no longer: %s" % said)


## « Dark out? » came back whole after each door, three times in a minute: up for half
## its time, a hint was read.
func test_a_hint_half_read_is_not_said_again() -> void:
	hud.hint("fright")
	(world.messages.log_box.get_child(0).get_meta("fade") as Tween).custom_step(Messages.HINT_SECONDS / 2.0 + 0.01)
	hud.cards.title_card("Saltmere", "")
	world.messages.update()
	assert_eq(_up(), "", "gone behind the place's name")


## Wenna's rope and the post box's word, said on the road's edge, stood over the
## pack that came next: what can wait steps aside as a fight starts, a line of
## the fight stays, and it is said in full once it is over.
func test_what_can_wait_steps_aside_as_a_fight_starts() -> void:
	world.messages.log_lines(["Old Wenna sends Brin's best rope."], true)
	assert_eq(_lines(), ["Old Wenna sends Brin's best rope."])
	world.foes.fighting = true
	world.messages.log_fight("Orc Raider roars!")
	world.messages.update()
	assert_eq(_lines(), ["Orc Raider roars!"], "the fight has the screen")
	world.foes.fighting = false
	(world.messages.log_box.get_child(-1).get_meta("fade") as Tween).custom_step(30.0)
	assert_eq(_lines(), ["Old Wenna sends Brin's best rope."], "in full, after it")


## The potion's hint, up 1.5 s, was cut by Shield Slam's stun line and never
## shown again, already seen. Only the roll's is gone once read: any other
## steps aside and comes back after the line, for its full time (PIX-433).
func test_a_hint_but_the_rolls_comes_back_after_a_line_of_the_moment() -> void:
	hud.hint("fright")
	world.messages._log.showing[0]["since"] -= Messages.HINT_READ_S
	world.messages.log_now("Orc Raider is afflicted by stun!")
	assert_eq([_lines(), _up()], [["Orc Raider is afflicted by stun!"], "fright"], "out of the line's way, not lost")
	(world.messages.log_box.get_child(-1).get_meta("fade") as Tween).custom_step(30.0)
	assert_eq(_lines().size(), 1, "back after the line")
	var chip: Node = world.messages.log_box.get_child(-1)
	assert_eq(world.messages._log.showing[0].get("hint", ""), "fright")
	(chip.get_meta("fade") as Tween).custom_step(Messages.HINT_SECONDS - 0.1)
	assert_eq(_up(), "fright", "for its full time")


## A boss's roar or a named foe's « seen » line holds the log 2.5 s at least,
## longer than NOW_S: every ailment landing behind one was dropped unshown.
## It waits out the line in front, and a little more; no longer, and not if
## its foe dies first.
func test_an_ailment_waits_out_the_line_in_front() -> void:
	var alive := [true]
	var messages := world.messages
	messages.log_fight("Greymaw has seen you.")
	var front: Dictionary = messages._log.showing[0]
	messages.log_now("Greymaw is afflicted by burn!", func() -> bool: return alive[0])
	assert_eq(_lines(), ["Greymaw has seen you."], "the line in front is read out")
	# The line's reading time on, past NOW_S.
	var read: float = float(front["ends"]) - GameClock.seconds()
	assert_gt(read, Messages.NOW_S)
	messages._log.waiting[0]["at"] -= read
	# A hair past the fade's end: `ends - now` can come out a rounding short
	# of the fade's own length, and the line in front would stay (it failed
	# that way on CI, where the clock stood elsewhere when the test ran).
	(messages.log_box.get_child(-1).get_meta("fade") as Tween).custom_step(read + 0.01)
	assert_eq(_lines(), ["Greymaw is afflicted by burn!"], "its turn, still news")
	# Later than that (the plate up meanwhile): dropped.
	messages.clear()
	messages.log_fight("Greymaw has seen you.")
	messages.log_now("Greymaw is afflicted by burn!")
	messages._log.waiting[0]["at"] -= read + Messages.NOW_MARGIN_S + 0.1
	messages.update()
	assert_eq(messages._log.waiting.size(), 0, "never shown late")
	# Its foe dead while it waited: dropped.
	messages.clear()
	messages.log_fight("Greymaw has seen you.")
	messages.log_now("Greymaw is afflicted by burn!", func() -> bool: return alive[0])
	alive[0] = false
	messages.update()
	assert_eq(messages._log.waiting.size(), 0, "nothing said of the dead")


## A named foe's first notice says the roll's hint, then its « seen » line,
## which waited 3 s behind the hint: the line goes first, the hint unread
## after it; a hint already read goes.
func test_the_rolls_hint_holds_no_line_of_the_fight_back() -> void:
	hud.hint("dodge")
	world.messages.log_fight("Greymaw has seen you.")
	assert_eq([_lines(), _up()], [["Greymaw has seen you."], "dodge"])
	world.messages.clear()
	GameState.settings.hints_seen.erase("dodge")
	hud.hint("dodge")
	world.messages._log.showing[0]["since"] -= Messages.HINT_READ_S
	world.messages.log_fight("Greymaw has seen you.")
	assert_eq([_lines(), _up()], [["Greymaw has seen you."], ""])


## The burn's line stepped aside for « Not enough MP » and came back 10 s
## after the orc died. A line of the moment the plate kept off the screen
## past NOW_S is dropped, not shown late; any other line still has its turn.
func test_a_line_of_the_moment_is_never_shown_late() -> void:
	world.messages.flash("Not enough MP for Absolution.")
	world.messages.log_now("Orc Raider is afflicted by burn!")
	world.messages.log_lines(["Slime Trouble: 2/3."])
	assert_eq(_lines(), [], "one box at a time: the plate")
	world.messages._log.waiting[0]["at"] -= Messages.NOW_S + 0.1
	world.messages.message_fade.custom_step(30.0)
	assert_eq(_lines(), ["Slime Trouble: 2/3."], "the burn's moment went; what a player needs is kept")
	# Up when the plate came: it steps aside, and is not back after it.
	world.messages.clear()
	world.messages.log_now("Orc Raider is afflicted by stun!")
	world.messages.flash("No skill on that key yet.")
	world.messages._log.waiting[0]["at"] -= Messages.NOW_S + 0.1
	world.messages.message_fade.custom_step(30.0)
	assert_eq(_lines(), [], "not back 10 s on")


# ---- A line of the fight at its moment (PIX-633, PIX-634) ------------------

## The log's lines waiting their turn, in order.
func _waiting() -> Array:
	return world.messages._log.waiting.map(func(entry: Dictionary) -> String: return entry["text"])


## The Seam Warden's roar showed 10 s after its act began, its roof long
## fallen, behind the floor's line and its « seen » line. A line of the fight
## shows as it is said: an older one, or a line of the moment, gives it the
## place; the floor's line steps aside and comes back after it; a line of the
## moment said after it waits it out.
func test_a_roar_shows_as_its_act_begins() -> void:
	var messages := world.messages
	messages.log_here("The Blackiron Shafts, floor 3 of 3", true)
	messages.log_fight("The Seam Warden heaves itself up.")
	assert_eq(_lines(), ["The Seam Warden heaves itself up."], "seen, ahead of the floor's line")
	messages.log_now("The Seam Warden is afflicted by burn!")
	messages.log_fight("The Seam Warden strikes the pillars!")
	assert_eq(_lines(), ["The Seam Warden strikes the pillars!"], "the roar at once")
	assert_eq(_waiting(), ["The Blackiron Shafts, floor 3 of 3"], "the « seen » line and the burn gone, the floor's line back after it")
	messages.log_now("The Seam Warden is afflicted by poison!")
	assert_eq(_lines(), ["The Seam Warden strikes the pillars!"], "read out before what comes after it")


## The plate up, a roar waits it out; an ailment said meanwhile never goes
## ahead of it (log_now puts its own first).
func test_a_roar_behind_the_plate_still_goes_first() -> void:
	var messages := world.messages
	messages.flash("Not enough MP for Absolution.")
	messages.log_fight("Greymaw rears up - now it springs!")
	messages.log_now("Greymaw is afflicted by burn!")
	assert_eq(_waiting(), ["Greymaw rears up - now it springs!", "Greymaw is afflicted by burn!"])
	messages.message_fade.custom_step(30.0)
	assert_eq(_lines(), ["Greymaw rears up - now it springs!"])


## The Hollow King's words read on the village square after the hero fell to
## him, and a grudge's gold-back line under the waking one. A line of the
## fight goes as the hero falls (the Night of Bells wakes them on the square
## it was fought on), waiting or showing, and with its map; any other line
## still has its turn.
func test_a_fights_lines_go_with_a_fall_or_the_map() -> void:
	var messages := world.messages
	world.player = preload("res://test/bare_hero.gd").new()
	messages.flash("Not enough MP for Absolution.")
	messages.log_fight("The Hollow King rises off the hoard.")
	messages.log_lines(["Slime Trouble: 2/3."])
	world.player.dead = true
	messages.message_fade.custom_step(30.0)
	assert_eq(_lines(), ["Slime Trouble: 2/3."], "fallen while it waited: never said")
	messages.clear()
	world.player.dead = false
	messages.log_fight("Gerald had your gold. It's yours again.")
	assert_eq(_lines(), ["Gerald had your gold. It's yours again."], "said as it is slain")
	world.player.dead = true
	messages.update()
	assert_eq(_lines(), [], "the pack fells the hero: gone")
	world.player.dead = false
	messages.log_fight("The Hollow King rises off the hoard.")
	world.map.id = "town_inn"
	messages.update()
	assert_eq(_lines(), [], "the hero elsewhere: gone")


## PIX-650: the Hollow King fell and the stair down under his throne was
## said 22 s on, behind his roar, the floor's name, his crown and the long
## line of the way up. What his fall opens shows at once, the stair down
## then the way up said along it, ahead of the rest; a line of the fight
## said later still takes the place.
func test_lines_said_along_show_in_turn_ahead_of_the_rest() -> void:
	var messages := world.messages
	messages.log_here("The Kings' Vault, floor 5 of 5", true)
	messages.log_fight("The Hollow King flings his hoard!")
	messages.log_lines(["The Hollow King leaves you Old King's Crown!"], true, true)
	messages.log_fight("Under the throne, a stair going down.")
	messages.log_fight("Behind the throne, the bars swing open.", true)
	assert_eq(_lines(), ["Under the throne, a stair going down."], "the stair down at once, the roar's moment gone")
	assert_eq(_waiting(), ["Behind the throne, the bars swing open.", "The Kings' Vault, floor 5 of 5", "The Hollow King leaves you Old King's Crown!"], "the way up next, then the rest")
	messages.log_fight("A Bone Knight has seen you.")
	assert_eq(_lines(), ["A Bone Knight has seen you."], "said later, it takes the place")
	assert_eq(_waiting(), ["The Kings' Vault, floor 5 of 5", "The Hollow King leaves you Old King's Crown!"])


## PIX-689: Sela's « Press E again to sleep » was still up in the town
## hall (her tent asks in a box since PIX-690; the deed still asks so). A
## question goes with the place it was asked in (Arrival.enter_map drops it
## with the door's nameplate); anything else on the plate stays.
func test_a_question_goes_with_its_place() -> void:
	var messages := world.messages
	var question := "The deed costs 500 gold. Press E again to sign it."
	messages.ask(question)
	assert_eq(messages.message_label.text, question)
	messages.drop_question()
	assert_eq(messages.message_box.modulate.a, 0.0, "gone through the door")
	messages.flash("Slime Trouble: 2/3.")
	messages.drop_question()
	assert_eq(messages.message_label.text, "Slime Trouble: 2/3.", "only the question goes")


## PIX-690 (PIX-689's review): the quest arrow points down over the
## bearing's cell on the screen only while a patch of what it leads to
## grows ready there; on a day the map grew none (a frost lily's two homes
## take turns) the cell is bare ground, and the arrow has nothing to show.
func test_the_arrow_points_down_only_over_a_ready_patch() -> void:
	world.map.id = "overworld"
	world.view = MapView.new(world.map, null)
	world.player = autofree(preload("res://test/bare_hero.gd").new())
	world.player_cell = Vector2i(30, 30)
	world.player.position = MapView.center(world.player_cell)
	_give_arrow()
	var cell := Vector2i(10, 10)
	hud.next.bearing = {"gather": "marsh_reed", "map_id": "overworld", "cell": cell, "who": ""}
	world.view.patches = {cell: {"id": "marsh_patch_1", "item": "marsh_reed"}}
	var spots: Array[Vector2] = []
	for offset in SCREENS:
		hud.root.offset = offset
		hud.arrow.update_arrow()
		assert_true(hud.arrow.arrow_over and hud.arrow.visible, "over a reed ready to pick")
		spots.append(hud.arrow.position + offset)
	assert_eq([spots[1], spots[2]], [spots[0], spots[0]], "over it on a phone's screen and a tablet's too")
	hud.root.offset = Vector2.ZERO
	GameState.world.gathered_at["marsh_patch_1"] = GameState.world.steps
	hud.arrow.update_arrow()
	assert_false(hud.arrow.arrow_over or hud.arrow.visible, "picked: nothing to point at")
	GameState.world.gathered_at.erase("marsh_patch_1")
	world.view.patches = {}
	hud.arrow.update_arrow()
	assert_false(hud.arrow.arrow_over or hud.arrow.visible, "a day that grew none here: bare ground")


## A goal behind the Next line, at the top left of the view, was neither seen
## nor pointed at: the arrow stands right under the line then, pointing up at
## it, and goes once the goal is in view, wherever on the screen that is.
func test_the_arrow_points_at_a_goal_behind_the_next_line() -> void:
	hud.next.build_line(hud.root)
	hud.next.objective_label.text = "Help Maren search what is left of her house - Pixelheim"
	hud.next.fit_line()
	hud.next.objective_box.modulate.a = 1.0
	_give_arrow()
	world.player = autofree(preload("res://test/bare_hero.gd").new())
	world.player.position = Vector2(640, 400)
	for offset in SCREENS:
		hud.root.offset = offset
		hud._place_top()
		var line := hud.next_rect()
		var cell := Vector2i(((Vector2(line.get_center().x, line.end.y - 8.0) + offset) / MapView.TILE).floor())
		assert_true(hud.arrow.arrow_area().has_point(MapView.center(cell) - offset), "on the screen, so no arrow but for the line")
		hud.next.bearing = {"map_id": "town", "cell": cell, "who": ""}
		hud.arrow.update_arrow()
		assert_true(hud.arrow.visible, "%s: behind the line" % offset)
		assert_eq(hud.arrow.position.x + offset.x, MapView.center(cell).x, "right under the goal")
		assert_between(hud.arrow.rect().position.y, line.end.y, line.end.y + 8.0, "and under the line")
		assert_eq(hud.arrow.way, Marks.way_of(Vector2.UP), "pointing up at it")
		for seen: Vector2i in [cell + Vector2i(0, 2), Vector2i(60, 2), Vector2i(40, 41)]:
			hud.next.bearing["cell"] = seen
			hud.arrow.update_arrow()
			assert_false(hud.arrow.visible, "%s: %s in view" % [offset, seen])
	hud.next.objective_box.modulate.a = 0.0
	hud.root.offset = Vector2.ZERO
	hud.next.bearing["cell"] = Vector2i(10, 2)
	hud.arrow.update_arrow()
	assert_false(hud.arrow.visible, "the line gone for a fight: nothing hides it")


## The Seam Warden up and charging, the arrow led to the heap it had left, and
## stood on its name on the bar.
func test_the_arrow_leads_to_no_empty_lair_and_keeps_off_a_bosss_bar() -> void:
	_give_arrow()
	world.player = autofree(preload("res://test/bare_hero.gd").new())
	world.player.position = Vector2(640, 400)
	var great: Enemy = autofree(Enemy.new())
	great.named = Hunts.named("seam_warden")
	var lair := Hunts.lair(great.named)
	hud.next.bearing = {"map_id": "town", "cell": lair, "who": ""}
	assert_eq(hud.arrow.goal(), MapView.center(lair), "asleep there")
	world.foes.boss = great
	assert_eq(hud.arrow.goal(), Vector2.INF, "up, and after the hero")
	hud.next.bearing["cell"] = Vector2i(13, -40)
	hud.arrow.update_arrow()
	var bar := hud.boss_bar.plate.get_rect()
	assert_true(hud.arrow.visible and hud.arrow.rect().intersects(bar), "elsewhere it leads on, up where the bar comes")
	hud.boss_bar.modulate.a = 1.0
	hud.arrow.update_arrow()
	assert_true(hud.arrow.visible and not hud.arrow.rect().intersects(bar), "and stands clear of it: %s" % hud.arrow.rect())


## Outdoors the arrow leads the way one walks: at the village's gate, off to
## Blackiron, it pointed along the river and past the one bridge.
func test_the_arrow_leads_over_the_bridge() -> void:
	world.map = MapData.load_tiered("overworld", ["river_bridge"], 0)
	world.player = autofree(preload("res://test/bare_hero.gd").new())
	world.player_cell = Vector2i(48, 35)
	world.player.position = MapView.center(world.player_cell)
	_give_arrow()
	var door := Bearing.way_out("overworld", "blackiron")
	var way: Array[Vector2i] = hud.arrow.way_to(door)
	assert_eq([way[0], way[-1]], [world.player_cell, door], "the whole way")
	assert_true(way.any(func(cell: Vector2i) -> bool: return world.map.tile_at(cell) == "bridge"), "over the bridge")
	hud.next.bearing = {"map_id": "blackiron", "cell": Bearing.NOWHERE, "who": ""}
	var view := get_viewport()
	var before := view.canvas_transform
	view.canvas_transform = Transform2D(0.0, Vector2.ONE * 3.0, 0.0, Vector2(640, 360) - world.player.position * 3.0)
	hud.arrow.update_arrow()
	view.canvas_transform = before
	assert_true(hud.arrow.visible)
	assert_eq(hud.arrow.way, Marks.way_of(Vector2.UP), "up, onto it")
	world.player_cell += Vector2i.UP
	assert_eq(hud.arrow.way_to(door), way.slice(1), "a step on, the same way")
	world.map = MapData.load_tiered("vault_1", [], 0)
	assert_eq(hud.arrow.way_to(Vector2i(5, 5)), [] as Array[Vector2i], "under the ground it is the hero's to find")


## « elle tremble trop »: it aimed at the walk's first cell past the view's
## edge, so it leapt a cell at every step. Along the road to Blackiron it goes
## a few pixels at a time, one way, and turns no more than a step of its ways.
func test_the_arrow_glides_as_the_hero_walks() -> void:
	world.map = MapData.load_tiered("overworld", ["river_bridge"], 0)
	world.player = autofree(preload("res://test/bare_hero.gd").new())
	world.player_cell = Vector2i(48, 35)
	world.player.position = MapView.center(world.player_cell)
	_give_arrow()
	hud.next.bearing = {"map_id": "blackiron", "cell": Bearing.NOWHERE, "who": ""}
	var road: Array[Vector2i] = hud.arrow.way_to(Bearing.way_out("overworld", "blackiron")).duplicate()
	var view := get_viewport()
	var before := view.canvas_transform
	var beat := 1.0 / 60.0
	var last := Vector2.INF
	var back := 0
	var went := Vector2.ZERO
	var furthest := 0.0
	var turned := 0
	for tick in 300:
		var along := tick * beat * 5.9
		world.player.position = MapView.center(road[floori(along)]).lerp(MapView.center(road[floori(along) + 1]), fmod(along, 1.0))
		world.player_cell = road[roundi(along)]
		view.canvas_transform = Transform2D(0.0, Vector2.ONE * 3.0, 0.0, Vector2(640, 360) - world.player.position * 3.0)
		var way: int = hud.arrow.way
		hud.arrow.update_arrow(beat)
		if last != Vector2.INF:
			var step := hud.arrow.position - last
			furthest = maxf(furthest, step.length())
			turned = maxi(turned, absi(posmod(hud.arrow.way - way + Marks.ARROW_WAYS / 2, Marks.ARROW_WAYS) - Marks.ARROW_WAYS / 2))
			if step.length() >= 1.0:
				back += 1 if step.dot(went) < 0.0 else 0
				went = step
		last = hud.arrow.position
	view.canvas_transform = before
	assert_true(hud.arrow.pointing)
	assert_lt(furthest, 24.0, "a few pixels at a time, round the bend by the bridge too")
	assert_lte(turned, 2, "and a little at a time")
	assert_lte(back, 6, "not to and fro")


## The Cheese Run handed in 2.4 s after it was taken: the plate kept « Quest
## accepted » 8 s more, the reward unseen. « Quest complete » takes its
## place at once; another quest's stays, and a level is still read.
func test_quest_complete_replaces_its_quest_accepted_at_once() -> void:
	var messages := world.messages
	var taken := Text.t("Quest accepted")
	# With the journal's key after its name, as a first quest's has it.
	messages.flash(taken + ": The Cheese Run (Q). Pays 25 gold, 10 XP.")
	messages.flash(taken + ": Slime Trouble. Pays 40 gold.")
	assert_eq(messages.message_label.text, "The Cheese Run (Q). Pays 25 gold, 10 XP.")
	messages.flash(Text.t("Quest complete") + ": The Cheese Run. +25 gold, +10 XP. \u201cGood.\u201d\n" + Text.t("Level up") + ": you reached level 2.")
	assert_eq(messages.message_tag.text, taken, "another quest's is read out")
	assert_eq(messages.message_label.text, "Slime Trouble. Pays 40 gold.", "the done quest's is gone at once")
	messages.message_fade.custom_step(30.0)
	assert_eq(messages.message_tag.text, Text.t("Quest complete"))
	messages.message_fade.custom_step(30.0)
	assert_eq(messages.message_tag.text, Text.t("Level up"), "what a player needs to read is kept")
	# Still waiting its turn when its quest is done: never shown.
	messages.clear()
	messages.flash(Text.t("Level up") + ": you reached level 3.")
	messages.flash(taken + ": The Cheese Run. Pays 25 gold, 10 XP.")
	messages.flash(Text.t("Quest complete") + ": The Cheese Run. +25 gold, +10 XP.")
	messages.message_fade.custom_step(30.0)
	assert_eq(messages.message_tag.text, Text.t("Quest complete"), "straight to the reward")


## How many lines a message takes on the plate.
func _plate_lines(text: String) -> int:
	world.messages.clear()
	world.messages.flash(text)
	return world.messages.message_label.get_line_count()


## PIX-433: on a phone the log's line ran under the thumbstick.
func test_on_a_phone_the_log_starts_past_the_stick() -> void:
	hud.sky_overlay = ColorRect.new()
	hud.root.add_child(hud.sky_overlay)
	hud.hurt_edge = HurtEdge.new()
	hud.root.add_child(hud.hurt_edge)
	Touch.forced = true
	hud.place()
	Touch.forced = false
	assert_eq(world.messages.log_box.position.x + hud.root.offset.x, Touch.log_left(Touch.view_size(world), Touch.css(world, 1.0)))
	var size := Vector2(1280, 720)
	var pad := Touch.pad_plan(size, 1.0)
	assert_gt(Touch.log_left(size, 1.0), pad["stick_center"].x + pad["stick_radius"], "past the stick")
	# A headless window's unit is 5: the stick's edge alone is past the middle.
	assert_lte(Touch.log_left(size, 5.0) + Messages.LOG_WIDTH + 16.0, size.x, "a whole line on the canvas")


func _wide(line: String, font_size: int) -> float:
	return UiStyle.body_font().get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x


## Every hint as the game says it, a skill's by the longest name there is.
func _hints() -> Array[String]:
	var trees: Dictionary = Text.localize(JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/combat.json")))["skillTrees"]
	var longest := ""
	for tree: Array in trees.values():
		for node: Dictionary in tree:
			if String(node.get("name", "")).length() > longest.length():
				longest = node["name"]
	var doc: Dictionary = Text.localize(JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/hints.json")))
	var out: Array[String] = []
	for id: String in doc:
		for line: String in doc[id].values():
			out.append(Controls.say(line).replace("{skill}", longest).replace("{slot}", "1"))
	return out


## A newcomer looked for the walking keys in vain: told to one who still stands
## where the first night set them down, never to one who has walked.
func test_how_to_walk_is_told_to_who_stands_still() -> void:
	var start := Prologue.start()
	var done := GameState.progression.prologue
	GameState.progression.prologue = Prologue.SCAVENGER
	world.player_cell = Vector2i(start["x"], start["y"])
	for second in HudHints.WALK_AFTER - 1:
		hud.hints.hint_walk()
	assert_eq(_up(), "", "not at once")
	hud.hints.hint_walk()
	assert_eq(_up(), "walk", "still there a few seconds in")
	world.player_cell += Vector2i(0, 1)
	hud.hints.hint_walk()
	assert_eq(_up(), "", "they know: it goes")
	assert_false(hud.hints.hint_there("forget"), "no Hessa at the shrine on that night")
	GameState.progression.prologue = Prologue.DONE
	assert_true(hud.hints.hint_there("forget"))
	GameState.progression.prologue = done


## PIX-433: one short line. English and French fit the log's width at the
## game's size; a phone's large type and a language a third longer than
## English (--pseudo) wrap to two lines at most (the log's chip wraps).
func test_every_hint_is_one_short_line() -> void:
	var locale := TranslationServer.get_locale()
	for lang: String in ["en", "fr"]:
		TranslationServer.set_locale(lang)
		for line: String in _hints():
			assert_lte(_wide(line, UiStyle.TEXT), Messages.LOG_WIDTH, "one line: %s" % line)
			assert_lte(_wide(line, UiStyle.BIG), Messages.LOG_WIDTH * 2.0, "two in large type: %s" % line)
	TranslationServer.set_locale("en")
	var ratio := "internationalization/pseudolocalization/expansion_ratio"
	var kept_ratio: Variant = ProjectSettings.get_setting(ratio)
	ProjectSettings.set_setting(ratio, 0.35)
	TranslationServer.pseudolocalization_enabled = true
	for line: String in _hints():
		assert_lte(_wide(line, UiStyle.TEXT), Messages.LOG_WIDTH * 2.0, "two stretched: %s" % line)
	TranslationServer.pseudolocalization_enabled = false
	ProjectSettings.set_setting(ratio, kept_ratio)
	TranslationServer.set_locale(locale)


## PIX-436: « Appuyez sur Shift » on a phone, which has no Shift. Every hint
## that names a key has a line for what the phone has on screen, naming none.
func test_on_a_phone_a_hint_names_what_is_on_the_screen() -> void:
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/hints.json"))
	for id: String in doc:
		if "{key:" in String(doc[id]["text"]) or "{slot}" in String(doc[id]["text"]):
			assert_true(doc[id].has("touch"), "a phone's line: %s" % id)
			assert_false("{key:" in String(doc[id].get("touch", "")) or "{slot}" in String(doc[id].get("touch", "")), "names no key: %s" % id)
	Touch.forced = true
	hud.hint("dodge")
	Touch.forced = false
	var words: String = (world.messages.log_box.get_child(0).get_child(0) as Label).text
	assert_eq(words, Text.t(doc["dodge"]["touch"]))


## PIX-345: at a boss's fall the Victory card stood where its gold, its
## drops and LEVEL UP rose. A title card stands at its height with nothing
## in the way, and clear of what rises otherwise.
func test_a_title_card_stands_clear_of_what_rises() -> void:
	var alone := hud.cards.title_card("Victoire", "L'Appelle-Marée n'est plus.")
	assert_eq(alone.position.y, Hud.CARD_TOP, "nothing in the way: where it stands")
	alone.free()
	var win := Rect2(500, 20, 280, 180)
	world.fx.rising = [win] as Array[Rect2]
	var card := hud.cards.title_card("Victoire", "L'Appelle-Marée n'est plus.")
	assert_false(card.get_rect().intersects(win), "clear of the win and LEVEL UP")
	assert_gt(card.position.y, win.end.y, "under them")


## A newcomer saw the Victory card over half of the Tidecaller as it dissolved.
func test_a_title_card_stands_clear_of_a_boss_as_it_falls() -> void:
	var boss: Enemy = autofree(Enemy.new())
	boss.world = world
	boss.fighter = Hunts.fighter("tidecaller")
	world.add_child(boss)
	boss.add_to_group("mobs")
	boss.global_position = hud.get_viewport().get_canvas_transform().affine_inverse() * Vector2(640, Hud.CARD_TOP + 60)
	var body := hud.to_screen(boss.drawing.figure())
	boss.dying = true
	var card := hud.cards.title_card("Victory", "The Tidecaller is no more.")
	assert_false(card.get_rect().intersects(body), "the card %s, the body %s" % [card.get_rect(), body])


## Fafnyr lands under his own name: the card hid his first wind-up.
func test_a_title_card_stands_clear_of_the_boss_on_the_bar() -> void:
	var boss: Enemy = autofree(Enemy.new())
	boss.world = world
	boss.fighter = Bells.fafnyr()
	world.add_child(boss)
	boss.global_position = hud.get_viewport().get_canvas_transform().affine_inverse() * Vector2(640, Hud.CARD_TOP + 60)
	boss.hunting = true
	hud.boss_bar.follow(boss)
	var card := hud.cards.title_card("Fafnyr the Ashen", "He came for the lights. He found the village.")
	var body := hud.to_screen(boss.drawing.figure())
	assert_false(card.get_rect().intersects(body), "the card %s, the body %s" % [card.get_rect(), body])


## PIX-378: « Rect2 size is negative » at the start of fights. A message's
## plate not laid out yet (Messages.fit sets it to no size, and its wrapping
## words measure at no width, a letter a line) stood far over the top of the
## screen, and the arrow's area under it came out of a negative height. Only
## a plate on the screen counts, and the area is never negative.
func test_a_plate_not_laid_out_leaves_the_arrow_room() -> void:
	_give_arrow()
	world.messages.message_label.text = "Le Roi Creux se dresse sur son trône et tire son épée de cendre."
	world.messages.message_label.size = Vector2.ZERO
	world.messages.message_box.modulate.a = 1.0
	world.messages.fit()
	# Where Hud.update_objective stands it: grown upward from the line.
	world.messages.message_box.position.y = 682.0 - world.messages.message_box.size.y
	assert_gte(hud.words_top(), 0.0, "on the screen")
	assert_gte(hud.arrow.arrow_area().size.y, 0.0, "never negative")
	# Measured before its wrapping words are, a log stands a hand from the top: nor is what lies in sight.
	world.messages.message_box.position.y = 20.0
	assert_gte(hud.arrow.arrow_area().grow(-HudArrow.SEEN).size.y, 0.0, "nor what is inside its edge")


## PIX-484: talking to Vex, « Press Q to open your journal. » stayed half
## hidden behind her words. The log is put away while a conversation or a
## screen holds the world, and back, its line in full, once the world runs.
func test_the_log_is_put_away_while_a_conversation_is_open() -> void:
	hud.hint("journal")
	assert_eq(_lines().size(), 1, "the journal's hint up")
	world.child_entered_tree.emit(autofree(Screen.new()))
	assert_false(world.messages.log_box.visible, "a conversation opens: put away")
	world.messages.update()
	assert_true(world.messages.log_box.visible, "the world runs again: back")
	assert_eq(_up(), "journal", "the same line")
	var fade: Tween = world.messages.log_box.get_child(-1).get_meta("fade")
	world.child_entered_tree.emit(autofree(Screen.new()))
	world.messages.update()
	assert_true(fade.is_valid(), "for the time it had left, not all of it again after each talk")
	world.child_entered_tree.emit(autofree(Node.new()))
	assert_true(world.messages.log_box.visible, "anything else joining the world leaves it")


## PIX-638: Ignite learned onto key 2 on the Skills page, Fireball moved to
## 2 before it closed, and the hint still said « press 2 ». It names the key
## the skill is on as its line is said, again as the world runs once more,
## and nothing once the skill is off the bar.
func test_a_skills_hint_names_the_key_it_is_on_now() -> void:
	var hero := GameState.hero
	var dock := hero.skill_dock.duplicate()
	hero.skill_dock.assign(["fireball", "ignite", "", "", "", ""])
	# The Skills page holds the world while the skill is learned and moved.
	Screen._holds += 1
	world.child_entered_tree.emit(autofree(Screen.new()))
	hud.hints.skill_learned({"id": "ignite", "name": "Ignite"}, 2)
	assert_eq(_up(), "skill:ignite")
	hero.skill_dock.assign(["ignite", "fireball", "", "", "", ""])
	Screen._holds -= 1
	world.messages.update()
	assert_eq(_lines(), [Controls.say("Ignite: press {key:skill_1} to use it.")], "the key it moved to")
	Screen._holds += 1
	world.child_entered_tree.emit(autofree(Screen.new()))
	hero.skill_dock.assign(["frost_nova", "fireball", "", "", "", ""])
	Screen._holds -= 1
	world.messages.update()
	assert_eq([_up(), _lines()], ["", []], "off the bar: no key to name")
	hero.skill_dock.assign(dock)


## PIX-614: with Large reading text, « Quest accepted » stood out over the
## next talk's box, cut by it. The plate is put away with the log.
func test_the_plate_is_put_away_while_a_conversation_is_open() -> void:
	world.messages.flash("Quest accepted")
	world.messages.update()
	assert_true(world.messages.message_box.visible, "up")
	world.child_entered_tree.emit(autofree(Screen.new()))
	assert_false(world.messages.message_box.visible, "a conversation opens: put away")
	world.messages.update()
	assert_true(world.messages.message_box.visible, "the world runs again: back")


## PIX-657: « Hand it in to Innkeeper Sela » stood under « Quest complete »
## until the Next line's next look, up to half a second on: a talk closing
## looks again at once.
func test_the_next_line_looks_again_as_a_talk_closes() -> void:
	hud.next.bearing = {"step": "Hand it in", "place": "Pixelheim", "progress": "3/3"}
	GameState.dialogue_closed.emit("innkeeper")
	assert_ne(hud.next.bearing.get("step", ""), "Hand it in", "looked at again")


## PIX-484: the journal's hint came up after the journal had been opened.
## Opening it is the lesson learnt: the hint goes, showing or held back, and
## never comes.
func test_the_journals_hint_stops_once_the_journal_was_opened() -> void:
	hud.hint("journal")
	assert_eq(_up(), "journal")
	hud.hints.hint_learnt("journal")
	assert_eq([_up(), _lines()], ["", []], "gone from the log")
	assert_has(GameState.settings.hints_seen, "journal")
	hud.hint("journal")
	assert_eq(_up(), "", "and never said again")
	hud.hints._held_hints.append(["bank", {}, "bank"])
	hud.hints.hint_learnt("bank")
	assert_eq(hud.hints.hint_held(), "", "one held back goes too")
	GameState.settings.hints = false
	hud.hints.hint_learnt("board")
	assert_does_not_have(GameState.settings.hints_seen, "board", "hints off: nothing kept")


## PIX-535: the lantern's hint stood over the Night of Bells' « Light the
## five lanterns », two lantern lines pointing different ways. Held on a
## story night, the Bells as the Ash; and held behind a title card, it
## never shows later in a cave.
func test_the_lanterns_hint_keeps_off_story_nights_and_out_of_caves() -> void:
	var story := GameState.progression
	var was := [story.prologue, story.bells, GameState.pack.items.duplicate(), GameState.world.steps]
	for id: String in Lights.LANTERNS:
		GameState.pack.items.erase(id)
	world.lights = autofree(LightRig.new())
	world.lights.dark = 1.0
	GameState.world.steps = 0.75 * DayNight.DAY_CYCLE_STEPS
	world.map.style = "overworld"
	story.prologue = Prologue.DONE
	story.bells = Bells.LANTERNS
	assert_false(hud.hints.hint_there("lantern"), "not on the Night of Bells")
	story.bells = Bells.NONE
	story.prologue = 6
	assert_false(hud.hints.hint_there("lantern"), "nor on the Night of Ash")
	story.prologue = Prologue.DONE
	assert_true(hud.hints.hint_there("lantern"), "any other night under the sky")
	GameState.settlement.house["storage"][Lights.HAND_LANTERN] = 1
	assert_false(hud.hints.hint_there("lantern"), "but to who has one, at home in the barrel")
	GameState.settlement.house["storage"].erase(Lights.HAND_LANTERN)
	# PIX-543: the evening's rose is past LANTERN_DARK half an hour before
	# the lamps light, and it said "Dark out?" in daylight.
	world.lights.dark = 0.6
	GameState.world.steps = 0.57 * DayNight.DAY_CYCLE_STEPS
	assert_false(hud.hints.hint_there("lantern"), "not in the evening, the lamps still cold")
	GameState.world.steps = 0.58 * DayNight.DAY_CYCLE_STEPS
	assert_true(hud.hints.hint_there("lantern"), "from the minute they light")
	world.lights.dark = 1.0
	var card := hud.cards.title_card("The Sea Cave", "")
	hud.hint("lantern")
	assert_eq([_up(), hud.hints.hint_held()], ["", "lantern"], "held behind the card")
	world.map.style = "cave"
	card.free()
	hud.hints.next_hint()
	assert_eq([_up(), hud.hints.hint_held()], ["", ""], "under the ground by then: not shown")
	assert_does_not_have(GameState.settings.hints_seen, "lantern", "unseen, for the next night out")
	story.prologue = was[0]
	story.bells = was[1]
	GameState.pack.items = was[2]
	GameState.world.steps = was[3]


## PIX-571: a message stood in the Next line's place for 6 to 8 s (the
## banker's, a quest done, a level). It stands over the line, which only a
## fight fades, holds a reader's time and no more, never says the line's own
## words, and a level's is answered by opening the page it asks for.
func test_a_message_stands_over_the_line_and_is_short() -> void:
	assert_true(HudNext.line_shows("Find Sela's tent", false))
	assert_false(HudNext.line_shows("Find Sela's tent", true), "a fight fades it")
	assert_false(HudNext.line_shows("", false), "no words, no line")
	var banker := "Mirelle the Banker: A bank needs streets and lamps, not a few roofs and a lot of hope. Grow Pixelheim into a village and we will talk."
	assert_lte(Messages.plate_seconds(banker), Messages.PLATE_MOST_S, "two lines, read in a reader's time")
	assert_eq(Messages.plate_seconds("No."), Messages.PLATE_LEAST_S)
	var messages := world.messages
	messages.flash("The gate is barred.")
	assert_true(messages.up())
	messages.message_fade.custom_step(30.0)
	assert_false(messages.up(), "gone")
	var was := GameState.progression.prologue
	GameState.progression.prologue = Prologue.FIRES
	assert_ne(hud.next.next_line(), "")
	messages.flash(hud.next.next_line())
	assert_false(messages.up(), "the line's own words are never said twice")
	GameState.progression.prologue = was
	messages.flash("Level up: you are now level 2. +3 stat points and +1 skill point to spend.")
	assert_true(messages.up())
	# As the stats or the skills opening does (build_log).
	messages._answered(Text.t("Level up"))
	assert_false(messages.up(), "the stats opened: the level's plate is answered")


## A tablet's screen is taller than the layout, which stands at its foot: the
## Next line, the clock and its quill stand at the screen's top all the same
## (they floated a third of the way down it).
func test_a_tall_screen_keeps_the_line_and_the_clock_at_its_top() -> void:
	hud.next.build_line(hud.root)
	hud.quill = SkyClock.Quill.new()
	hud.root.add_child(hud.quill)
	hud.update_clock(0.0)
	var pieces: Array[Control] = [hud.next.objective_box, hud.clock_plate, hud.quill]
	var seen: Array = []
	for over: float in [0.0, 240.0]:
		hud.root.offset.y = over
		hud._place_top()
		seen.append(pieces.map(func(piece: Control) -> Vector2: return piece.position + hud.root.offset))
	assert_eq(seen[0][0], HudDock.EDGE)
	assert_eq(seen[1], seen[0], "where a desktop's canvas has them")


## A door's plate stands by its door on a phone (the layout stands in from
## its sides) and on a tablet (from its top) as it does on a desktop.
func test_a_doors_plate_stands_by_its_door_on_any_screen() -> void:
	hud.nameplate = HudNameplate.new()
	hud.nameplate.hud = hud
	hud.root.add_child(hud.nameplate)
	world.view = autofree(MapView.new(world.map, null))
	world.view.door_signs = [{"door": Vector2i(20, 12), "name": "Vex's Workshop", "about": "Alchemist Vex"}]
	world.player = Player.new()
	world.player.position = Vector2(20, 13) * MapView.TILE
	var seen: Array[Vector2] = []
	for offset in SCREENS:
		hud.root.offset = offset
		hud.nameplate.update_nameplate()
		seen.append(hud.nameplate.position + offset)
	assert_true(hud.nameplate.visible)
	assert_eq([seen[1], seen[2]], [seen[0], seen[0]], "a phone's, a tablet's")


## The deed signed, the plate over one's head stops asking for a buyer.
func test_a_sold_houses_plate_says_whose_it_is_at_once() -> void:
	hud.nameplate = HudNameplate.new()
	hud.nameplate.hud = hud
	hud.root.add_child(hud.nameplate)
	world.view = autofree(MapView.new(world.map, null))
	var door := Vector2i(20, 12)
	world.view.door_signs = [ShopSign.about("FOR SALE", "", false).merged({"door": door})]
	world.player = Player.new()
	world.player.position = Vector2(20, 13) * MapView.TILE
	hud.nameplate.update_nameplate()
	var asked: String = hud.nameplate._title.text
	SignsLayer.sold(world.view, door)
	hud.nameplate.update_nameplate()
	assert_eq([asked, hud.nameplate._title.text], ["For sale", "Cosy Hut"])


## The Next line steps aside for a fight and a boss's bar, unless Options
## keeps all the HUD shown: then it stands under the bar while that is up.
func test_a_fight_fades_the_line_unless_the_hud_is_kept() -> void:
	var was := GameState.progression.prologue
	GameState.progression.prologue = Prologue.DONE
	hud.next.build_line(hud.root)
	hud.next.bearing = {"step": "Help Maren search what is left of her house", "place": "Pixelheim", "progress": ""}
	hud.next._bearing_left = 100.0
	var stands := func() -> bool:
		hud.update_objective()
		return hud.next.objective_box.get_meta("fading_to") > 0.0
	assert_true(stands.call(), "calm")
	(world.foes as FakeFoes).fighting = true
	assert_false(stands.call(), "a fight")
	hud.boss_bar.modulate.a = 1.0
	assert_false(stands.call(), "a boss's bar")
	assert_eq(hud.next.objective_box.position, HudDock.EDGE, "fading where it stood")
	GameState.settings.hud_always = true
	assert_true(stands.call(), "Options: HUD always shown")
	assert_eq(hud.next.objective_box.position, Vector2(HudDock.EDGE.x, hud.boss_bar.plate.get_rect().end.y + Hud.LINE_GAP), "under the bar")
	hud.boss_bar.modulate.a = 0.0
	assert_true(stands.call(), "the boss gone, the fight not over")
	assert_eq(hud.next.objective_box.position, HudDock.EDGE, "back in its corner")
	GameState.progression.prologue = was


## PIX-571: « Pixelheim » stood on the hero at the town's gate (placed as
## they came in, they walked under it), the forest's card opened mid-fight
## over the camp, and the cellars' stood on over the keep's hall, the hero
## back up the stair (a room names nothing, so nothing took it down).
func test_a_places_card_keeps_off_the_hero_a_fight_and_a_room() -> void:
	world.player = preload("res://test/bare_hero.gd").new()
	world.add_child(world.player)
	world.player.global_position = Vector2(640, 600)
	var card := hud.cards.title_card("Victory", "")
	world.player.global_position = hud.to_world(card.get_rect()).get_center() + Vector2(0, 8)
	assert_true(card.get_rect().intersects(hud.hero_on_screen()), "the hero walked under it")
	hud.update_card()
	assert_false(card.get_rect().grow(6.0).intersects(hud.hero_on_screen()), "it stands clear of them again")
	card.free()
	world.player.global_position = Vector2(640, 600)
	var town := MapData.new()
	town.id = "town"
	town.grid = {Vector2i.ZERO: "grass"}
	world.foes.fighting = true
	hud.cards.name_place(town, Vector2i.ZERO)
	assert_null(hud.cards.place_card, "no card opens over a fight")
	world.foes.fighting = false
	hud.cards.name_place(town, Vector2i.ZERO)
	assert_not_null(hud.cards.place_card, "the first step after it names the place")
	var room := MapData.new()
	room.id = "town_inn"
	hud.cards.name_place(room, Vector2i.ZERO)
	assert_true(hud.cards.place_card == null or hud.cards.place_card.is_queued_for_deletion(), "no card stands on over a room")


## PIX-601: the Whispering Forest's card opened a step before Old Greymaw
## rose and stayed over his name (« The Ashenreachymaw »). A fight begun
## under a place's card takes it down, unnoted: the first step once the
## fight is over shows it again, the region over the place as before.
func test_a_fight_begun_under_a_places_card_takes_it_down_till_after() -> void:
	var reach := MapData.new()
	reach.id = "overworld"
	reach.grid = {Vector2i.ZERO: "grass"}
	hud.cards._place_regions = false
	hud.cards._place_map = reach
	hud.cards.name_place(reach, Vector2i.ZERO, true)
	var town := MapData.new()
	town.id = "town"
	town.grid = {Vector2i.ZERO: "grass"}
	hud.cards.name_place(town, Vector2i.ZERO)
	var card := hud.cards.place_card
	assert_not_null(card, "the place named")
	world.foes.fighting = true
	hud.update_card()
	assert_true(hud.cards.place_card == null and card.is_queued_for_deletion(), "a fight takes it down")
	hud.cards.name_place(town, Vector2i.ZERO)
	assert_null(hud.cards.place_card, "none over the fight")
	world.foes.fighting = false
	hud.cards.name_place(town, Vector2i.ZERO)
	assert_not_null(hud.cards.place_card, "the first step after it names the place again")
	assert_eq(hud.cards._place_named, Catalog.place_name("town"))
	hud.cards.give_way()
	assert_null(hud.cards.place_card, "nor does it stand over somebody who speaks")
	hud.cards.name_place(town, Vector2i.ZERO)
	assert_not_null(hud.cards.place_card, "who is heard first")
	var dated := hud.cards.title_card("Summer, day 4", "")
	hud.cards.step_aside(true)
	assert_false(dated.visible, "nor the day's, held with the world for as long as they speak")
	hud.cards.step_aside(false)
	assert_true(dated.visible, "which is read after them")


## PIX-602: the forest's card stood over Old Greymaw's level and name, idle
## in his lair, for its three seconds (« The Ashenreachymaw »), and over a
## pack's tags by its camp. A card opens clear of the foes' labels, and one
## a foe walks its label under stands clear again; not in a fight, where the
## foes run about (a place's card is down then, a title's stays put).
func test_a_card_stands_clear_of_the_foes_labels() -> void:
	var first := hud.cards.title_card("The Whispering Forest", "The Ashenreach")
	var at := first.get_rect()
	first.free()
	var tag := hud.to_world(Rect2(at.position + Vector2(40, 10), Vector2(36, 16)))
	world.foes.tags = [tag] as Array[Rect2]
	var card := hud.cards.title_card("The Whispering Forest", "The Ashenreach")
	assert_false(card.get_rect().grow(6.0).intersects(hud.to_screen(tag)), "it opens clear of a foe's label")
	var walked := hud.to_world(Rect2(card.get_rect().position + Vector2(40, 10), Vector2(36, 16)))
	world.foes.tags = [walked] as Array[Rect2]
	world.foes.fighting = true
	var held := card.position.y
	hud.update_card()
	assert_eq(card.position.y, held, "in a fight it stays put")
	world.foes.fighting = false
	hud.update_card()
	assert_false(card.get_rect().grow(6.0).intersects(hud.to_screen(walked)), "a label come under it: it stands clear again")
	world.foes.tags = [] as Array[Rect2]
	held = card.position.y
	hud.update_card()
	assert_eq(card.position.y, held, "and stays where it stands: no drifting back")


## PIX-639: down the sea cave's stair within moments of arriving, the plate
## read « The Sea Cave, floor 1 of 3 » on floor 2: the second floor's line,
## of the same shape, folded into the first's, still showing, which kept its
## words. The map left's line goes, and the new floor's shows.
func test_a_floors_line_is_its_own_floors() -> void:
	world.map.id = "seacave"
	world.messages.log_here("The Sea Cave, floor 1 of 3", true)
	var words := func() -> Array: return world.messages.log_box.get_children().filter(func(chip: Node) -> bool: return not chip.is_queued_for_deletion()).map(func(chip: Node) -> String: return (chip.get_child(0) as Label).text)
	assert_eq(words.call(), ["The Sea Cave, floor 1 of 3"])
	world.map.id = "seacave_galleries"
	world.messages.log_here("The Sea Cave, floor 2 of 3", true)
	assert_eq(words.call(), ["The Sea Cave, floor 2 of 3"], "the floor come to, the one left gone")


## PIX-639: « The Ash Fields » stood over Grizzle by the road and half his
## « ! ». A card opens clear of a villager wearing a mark.
func test_a_card_stands_clear_of_a_villager_with_a_mark() -> void:
	var first := hud.cards.title_card("The Ash Fields", "The Ashenreach")
	var at := first.get_rect()
	first.free()
	var villager: Npc = add_child_autofree(StandingFolk.new())
	villager.add_to_group("npcs")
	villager.position = hud.to_world(Rect2(at.get_center(), Vector2.ONE)).position
	villager._mark = Npc.mark_sprite("offer", false)
	villager.add_child(villager._mark)
	assert_true(villager.marked().has_area(), "him and his mark")
	var card := hud.cards.title_card("The Ash Fields", "The Ashenreach")
	assert_false(card.get_rect().grow(6.0).intersects(hud.to_screen(villager.marked())), "it opens clear of him")


## A villager standing where a test puts them: nothing of the world read.
class StandingFolk extends Npc:
	func _ready() -> void:
		pass


## PIX-571: the dawn's and the town tour's "E next / Esc skip" stood bare
## on the fire, the river and the yellow flowers. They stand on a plate, its
## top right corner where it is put, whatever the keys' words.
func test_a_scenes_keys_stand_on_a_plate() -> void:
	var keys := UiStyle.plated_footer("{key:interact}  next      Esc  skip", Vector2(1256, 56))
	hud.root.add_child(keys)
	await wait_process_frames(2)
	assert_eq(keys.get_theme_stylebox("panel").get_class(), "StyleBoxTexture", "the HUD's plate")
	assert_almost_eq(keys.get_rect().end.x, 1256.0, 1.0, "ending where it is put")
	assert_eq(keys.position.y, 56.0)
	assert_gt(keys.size.x, 100.0, "round its keys and their words")
	for screen: String in ["dawn_screen", "reveal_screen"]:
		var source := FileAccess.get_file_as_string("res://scripts/%s.gd" % screen)
		assert_false(source.contains("UiStyle.footer("), "%s: no bare footer over the world" % screen)


## PIX-537: « The hounds fall back to ash. Someone is calling from Upper
## Street. » stood on over « Find Sela's tent » after Bram's talk. A plain
## message from before the night's step is old news once the step moves on;
## one said with the step, and a tagged one, are read to their end.
func test_a_message_from_before_the_nights_step_gives_way() -> void:
	var story := GameState.progression
	var was := story.prologue
	var messages := world.messages
	story.prologue = Prologue.HOUNDS
	messages.update()
	messages.flash("The hounds fall back to ash. Someone is calling from Upper Street.")
	story.prologue = Prologue.BRAM
	messages.update()
	messages.message_fade.custom_step(1.0)
	assert_true(messages.up(), "said with its step: it stays")
	messages._message_since -= Messages.PLAIN_MESSAGE_S + 0.1
	story.prologue = Prologue.SELA
	messages.update()
	messages.message_fade.custom_step(0.5)
	assert_false(messages.up(), "the step moved on: old news, faded out")
	messages.flash("Quest accepted: The Cheese Run.")
	messages._message_since -= Messages.PLAIN_MESSAGE_S + 0.1
	story.prologue = Prologue.CAP
	messages.update()
	messages.message_fade.custom_step(1.0)
	assert_true(messages.up(), "a tagged one is read to its end")
	story.prologue = was


## PIX-543: the session's first message, its words not laid out when it was
## flashed, stood a screen high as it faded in (the pale band on the Night of
## Ash's first frame): the plate was fitted only once it showed. It is fitted
## before its first frame shows.
func test_a_message_is_laid_out_before_it_shows() -> void:
	var story := GameState.progression
	var was := story.prologue
	story.prologue = Prologue.DONE
	hud.next.build_line(hud.root)
	var messages := world.messages
	messages.flash("The hounds fall back to ash. Someone is calling from Upper Street.")
	# A frame for the words to lay out, the wait held where it is.
	messages.message_fade.pause()
	await wait_process_frames(1)
	hud.update_objective()
	story.prologue = was
	var plate := messages.message_box
	var line := messages.message_label.get_line_height()
	var pad := plate.get_theme_stylebox("panel").get_minimum_size()
	assert_between(plate.size.y, line, 2 * line + pad.y + 4, "a line or two high")
	assert_lte(plate.size.x, Messages.MESSAGE_WIDTH + pad.x, "no wider than a message")
	assert_gte(plate.position.y, 0.0, "its top on the screen")


const RHYTHMS := {"warrior": "chain", "paladin": "smite", "rogue": "daggers", "ranger": "draw", "mage": "burst", "necromancer": "leap", "cleric": "pierce"}


## The weapon's rhythm, then the last-instant roll (PIX-693), each on a
## fight after the one before was read; every class has its own.
func test_the_crafts_hints_come_one_a_fight_and_each_class_has_its_own() -> void:
	var lent: Node = autofree(preload("res://scripts/state/game_state.gd").new())
	var own := [GameState.hero, GameState.pack, GameState.progression.prologue]
	var given := {}
	for role: String in RHYTHMS:
		lent.new_game("Robin", role)
		GameState.hero = lent.hero
		GameState.pack = lent.pack
		GameState.progression.prologue = Prologue.DONE
		# Held rather than shown: a boss's entrance plays.
		world.foes.boss = autofree(Node.new())
		world.foes.boss_noticed_at = GameClock.played()
		var asked: Array[String] = []
		for seen: String in ["", "dodge", RHYTHMS[role]]:
			if seen != "":
				GameState.settings.hints_seen.append(seen)
			hud.hints._held_hints.clear()
			hud.hints.hint_craft()
			asked.append(hud.hints.hint_held())
		given[role] = asked
		GameState.settings.hints_seen.clear()
	GameState.hero = own[0]
	GameState.pack = own[1]
	GameState.progression.prologue = own[2]
	for role: String in RHYTHMS:
		assert_eq(given[role], ["", RHYTHMS[role], "last_instant"] as Array[String], role)
		assert_true(hud.hints.hint_there(RHYTHMS[role]) == hud.hints.hint_there("dodge"), "%s: said only by a foe" % role)
		assert_ne(hud.hints._hint_words(RHYTHMS[role], {}), "", role)
