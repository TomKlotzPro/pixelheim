extends RefCounted
## areas: all
## The harness's screens (PIX-357): the sheets, the title and its menus, the
## pack, the codex, the journal, the counters and ledgers, the saves, and
## keys pressed at whatever opened.
##
## Each `step_<name>()` is the step a flag names in scripts/harness_flags.txt
## (`flag | takes | does | step | order`); harness.gd runs the steps of the
## flags it was given in their order, awaiting each.

## The harness (harness.gd): its tree, its key presses and what's open.
var h: Harness
var world: World
var flags: HarnessFlags
## The report line's fields; a value known only part-way through is noted
## as it's known.
var report: HarnessReport


func step_rankup() -> void:
	# Enough XP to cross into the next rank: the ascension plays.
	var hero := GameState.hero
	# With `--path` the steps already walked are, so no fork holds the moment.
	if flags.has("--path"):
		hero.path = flags.path()
	hero.level = (HeroRules.rank_index(hero.level) + 1) * 5 - 1
	hero.xp_to_next = HeroState.xp_to_next_for(hero.level)
	hero.xp = hero.xp_to_next
	GameState.spoils.grant_levels()
	if flags.has("--rank-beat"):
		# `--rank-beat flare` (PIX-244): the moment held at that beat.
		await _hold_rank_beat(flags.value("--rank-beat"))
	else:
		await h.get_tree().create_timer(1.6).timeout
	if flags.has("walk-path"):
		h.ascension()._walk()
		await h.get_tree().create_timer(0.3).timeout


func step_path() -> void:
	# A path already walked: `--path juggernaut,bastion`.
	GameState.hero.path = flags.path()
	if not GameState.hero.path.is_empty():
		Skills.place_on_dock(GameState.hero, "path")


func step_stats() -> void:
	await _sheet("stats_screen")


## With `stats` too, its sheet is the one shown.
func step_skills() -> void:
	if not flags.has("stats"):
		await _sheet("skills_screen")


## The animal's page; `--pick 3`: the third thing on it chosen.
func step_animal() -> void:
	var page := AnimalScreen.new()
	world.add_child(page)
	if flags.has("--pick"):
		page.select(int(flags.value("--pick")))
	await h.get_tree().create_timer(0.3).timeout


func step_create() -> void:
	# Hero creation over the title, a role picked (`--role`, else the
	# ranger) and a name typed.
	var creation := preload("res://scripts/create_screen.gd").new()
	creation.world = world
	creation.role_index = maxi(0, creation.ROLES.find(flags.value("--role", "ranger")))
	creation.look = GameState.hero.look.duplicate()
	world.add_child(creation)
	await h.get_tree().create_timer(0.1).timeout
	creation.name_field.text = flags.value("--name", "Robin")
	creation.name_field.caret_column = creation.name_field.text.length()
	creation.refresh()
	await h.get_tree().create_timer(0.4).timeout


## `title --keys s,s,s`: walk the title's menu (with `talk`, the keys are
## the conversation's). `--title-at 3`: the launch's entrance held 3 s in
## (PIX-392), before any keys.
func step_title() -> void:
	if flags.has("--title-at"):
		var title := _title()
		var at := float(flags.value("--title-at"))
		while title.entrance != null and title.entrance.t < at:
			await h.get_tree().process_frame
		if title.entrance != null:
			title.entrance.hold(at)
	if not flags.has("talk"):
		await h.keys(flags)


func step_whatsnew() -> void:
	if not flags.has("title"):
		return
	# What's new over the title, as the version line opens it.
	_title()._whats_new()
	await h.get_tree().create_timer(0.3).timeout


## The pause menu; with `options`, that step opens it (or the title's).
func step_pause() -> void:
	if not flags.has("options"):
		await _pause_menu()


func step_options() -> void:
	if flags.has("title"):
		# Options over the title, before any hero is made.
		_title()._options()
		await h.get_tree().create_timer(0.3).timeout
	else:
		await _pause_menu()


## `overloaded` (PIX-679): the pack past what the hero can carry before they
## take a step, so they walk slower.
func step_overloaded() -> void:
	_overload()


## Over the limit (PIX-626): pelts, 3 each, until the pack is a good third
## over what the hero can carry.
func _overload() -> void:
	var over := ceili(Skills.carry_capacity(GameState.hero, GameState.pack) * 1.4) - GameState.pack.carried_weight()
	GameState.pack.add_item("wolf_pelt", maxi(0, ceili(over / float(Catalog.item("wolf_pelt")["weight"]))))


func step_inventory() -> void:
	# A pack worth reading: a fine sword, armor worn, potions and an antidote.
	var sword := InventoryState.create_gear("iron_sword", "fine")
	var armor := InventoryState.create_gear("leather_armor")
	var ring := InventoryState.create_gear("band_of_grit")
	GameState.pack.gear.append_array([sword, armor, ring])
	GameState.upkeep.equip(armor["uid"])
	GameState.upkeep.equip(ring["uid"])
	GameState.pack.items.merge({"potion_hp": 3, "antidote": 1, "wolf_pelt": 2})
	if flags.value("--tab") == "quest":
		GameState.pack.items.merge({"letter_hale": 1, "oskars_shield": 1, "biscuit_tin": 1, "wisp_jar": 1})
	if flags.has("heavy"):
		_overload()
	world.screens.open_inventory()
	# `--tab <name>` opens another tab by its key (craft, potions...): by name,
	# so a tab removed later fails the flow instead of wrapping it to All.
	if flags.has("--tab"):
		var index := InventoryScreen.TABS.map(func(tab: Array) -> Variant: return tab[0]).find(flags.value("--tab"))
		if index < 0:
			push_error("--tab: the pack has no tab %s (InventoryScreen.TABS)" % flags.value("--tab"))
		else:
			(world.get_children().filter(func(node: Node) -> bool: return node is InventoryScreen)[-1] as InventoryScreen)._switch(index)
	await h.get_tree().create_timer(0.3).timeout


func step_codex() -> void:
	# A record to read: a hero halfway, three kinds in five met, two of them
	# with a trick still to see, every family's seal at a point of its own;
	# with `bestiary`, all of them met and seen through, most named foes down.
	# `--foe <species>` chooses one, met or not.
	var progression := GameState.progression
	progression.felled = {"slime": 7, "wolf": 21, "crab": 8, "king_slime": 1, "goblin": 13, "goblin_digger": 2, "goblin_spear": 1, "orc": 2, "troll": 1, "skeleton": 5, "ghost": 2, "hollow_guard": 1, "golem": 3, "wyvern": 1, "pirate": 6, "pirate_gunner": 3, "cutthroat": 2, "turncoat": 1}
	progression.hunted.assign(["tidecaller"])
	if flags.has("bestiary"):
		progression.hunted.assign(["greymaw", "tidecaller", "seam_warden", "bone_abbot"])
		for index in Bestiary.monster_ids().size():
			var kind: String = Bestiary.monster_ids()[index]
			progression.felled[kind] = 1 if Bestiary.is_boss(kind) else 3 + index * 7 % 23
	GameState.hero.mastery = {}
	for kind: String in progression.felled:
		var family := Bestiary.family_of(kind)
		GameState.hero.mastery[family] = int(GameState.hero.mastery.get(family, 0)) + int(progression.felled[kind])
		progression.met[kind] = int(Bestiary.monster(kind)["level"])
		if flags.has("bestiary") or kind not in ["goblin_spear", "wyvern"]:
			progression.tricks.append(kind)
	var codex := CodexScreen.new()
	world.add_child(codex)
	if flags.has("--foe"):
		codex.choose(flags.value("--foe"))
	await h.get_tree().create_timer(0.3).timeout


func step_journal() -> void:
	# A few promises in hand: slimes half done, the cheese ready, the troll
	# kept; Maren's relics asked for, the ladle won, the iron still out
	# there (PIX-171). Her tin opened, and the satchel's letters: Wenna's
	# answered with the ladle home, Pell's handed over, two still to
	# deliver (PIX-253 step 2). `--tab letters|feats` opens that page
	# (PIX-239); `--hunted seam_warden`, a second relic, posts the next
	# notice on the board for its bounties (PIX-170).
	GameState.progression.quests.merge({
		"slime_trouble": {"progress": 2, "done": false},
		"cheese_run": {"progress": 0, "done": false},
		"loras_lute": {"progress": 1, "done": true},
		"maren_relics": {"progress": 0, "done": false},
		"garrick_crew": {"progress": 4, "done": true},
		"garrick_seam": {"progress": 0, "done": false},
		"sela_rum": {"progress": 0, "done": false},
	})
	if "tidecaller" not in GameState.progression.hunted:
		GameState.progression.hunted.append("tidecaller")
	GameState.pack.add_item("cheese_wheel")
	GameState.pack.add_item("tams_ladle")
	GameState.questing.open_tin()
	GameState.questing.deliver("mines_pell")
	GameState.progression.deeds.append_array(["all_bounties", "bestiary", "postmaster", "full_house"])
	var journal := preload("res://scripts/journal_screen.gd").new()
	if flags.has("--tab"):
		journal.tab = flags.value("--tab")
	world.add_child(journal)
	await h.get_tree().create_timer(0.3).timeout


func step_dockmenu() -> void:
	# The dock's menu of screens, opened as its button would.
	world.hud.dock.menu.toggle_menu()
	await h.get_tree().create_timer(0.2).timeout


func step_shop() -> void:
	# Pair with `--map town_shop|town_smith|town_alchemist`; `--tab N` picks a tab.
	# A pack to sell (PIX-336): pelts, and junk - herbs past what crafting
	# keeps, old boots (`--wear iron_sword` leaves the rusty one as junk).
	GameState.pack.gold = 500
	# Told, as every change of gold is, so the dock shows it (2026-12-14 playtest).
	GameState.gold_changed.emit(GameState.pack.gold)
	GameState.pack.items.merge({"wolf_pelt": 3, "forest_herb": 10, "old_boot": 2})
	var screen := ShopScreen.new()
	world.add_child(screen)
	if flags.has("--tab"):
		screen.switch(int(flags.value("--tab")))
	await h.get_tree().create_timer(0.3).timeout


func step_home() -> void:
	# Pair with `--map town_house`; `--mode storage|workbench|trophies|nook|stand`.
	GameState.settlement.house["owned"] = true
	var mode: String = flags.value("--mode", "storage")
	if mode == "stand":
		var page := StandScreen.new()
		page.world = world
		world.add_child(page)
		await h.get_tree().create_timer(0.3).timeout
		return
	# The workbench fitted, as the shelf's E does: without it a craft is refused (trade.at_station).
	if mode == "workbench":
		GameState.settlement.house["workbench"] = true
	GameState.pack.items.merge({"potion_hp": 4, "gem": 1, "letter_hale": 1})
	var screen := preload("res://scripts/home_screen.gd").new()
	screen.mode = mode
	world.add_child(screen)
	await h.get_tree().create_timer(0.3).timeout


## The mouse, as a hand moves it: pressed, a few steps to each point, let go.
func step_drag() -> void:
	var path := Array(flags.value("--drag").split("/", false))
	var at := Vector2.ZERO
	for index in path.size():
		if path[index] == "hold":
			return
		var pair := String(path[index]).split_floats(",")
		var to := Vector2(pair[0], pair[1])
		if index == 0:
			at = to
			_mouse(at, true)
		for step in 6 if index > 0 else 0:
			_mouse(at.lerp(to, (step + 1) / 6.0))
			await h.get_tree().process_frame
		at = to
	_mouse(at, false)
	await h.get_tree().create_timer(0.4).timeout


func _mouse(at: Vector2, down: Variant = null) -> void:
	var event: InputEventMouse = InputEventMouseMotion.new() if down == null else InputEventMouseButton.new()
	event.device = h.DEVICE
	event.position = at
	event.global_position = at
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if down != false else 0
	if event is InputEventMouseButton:
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
	h.get_viewport().push_input(event, true)


func step_hall() -> void:
	await _ledger("town_hall_screen")


## With `hall` too, the hall's ledger is the one shown.
func step_bank() -> void:
	if not flags.has("hall"):
		await _ledger("bank_screen")


func step_saves() -> void:
	# With `--slots <dir>`, GameState.boot has read the slots from that
	# folder (PIX-230: the cards' lines widened the window off the screen
	# only once heroes filled them; PIX-303: the cards of saves it can't
	# read), instead of the player's own.
	world.screens.open_saves()
	await h.get_tree().create_timer(0.3).timeout


func step_loading() -> void:
	GameState.title_seen = true
	Loading.cover(h.get_tree(), 0.0)
	await h.get_tree().create_timer(0.3).timeout


## The lantern of a long wait over the world, as it stands.
func step_waiting() -> void:
	Loading.touch(world).name = "waiting"
	await h.get_tree().create_timer(Loading.AFTER_S + Loading.RISE_S + 0.1).timeout


## `--keys` at whatever screen the run opened (talk, --talk-to and title
## press theirs earlier; --talk-to's were pressed twice until PIX-253):
## `inventory --keys esc` checks it closes and lets the world go.
func step_keys() -> void:
	if not flags.has("talk") and not flags.has("--talk-to") and not flags.has("title"):
		await h.keys(flags)


## How far into each of the ascension's beats `--rank-beat` holds it: the
## light up and the hero lifted, the hero half back out of the flare's
## white, the name landed, the lines shown, the hero down.
const RANK_BEAT_INTO := {"hush": 0.5, "lift": 0.8, "flare": 0.3, "named": 0.45, "unlocks": 0.7, "settled": 0.7}


## Stops the ascension at `beat`, waits for it and a moment into it (its own
## motion playing on), then holds it there for the picture. Asked as the
## moment opens, before its first beat.
func _hold_rank_beat(beat: String) -> void:
	var opened := h.ascension()
	if opened == null:
		return
	opened.hold_at(beat)
	# In the game's time, a twentieth of a second at a time (PIX-276: every
	# wait here is, the run stepped by tools/flows.sh).
	for tick in 200:
		if not is_instance_valid(opened) or opened.phase == beat:
			break
		await h.get_tree().create_timer(0.05).timeout
	await h.get_tree().create_timer(float(RANK_BEAT_INTO.get(beat, 0.3))).timeout
	if is_instance_valid(opened):
		opened.hold_still()


## Points to spend, a few of each, and `sheet` (stats_screen,
## skills_screen) to spend them on.
func _sheet(sheet: String) -> void:
	# Points to spend: a few of each.
	GameState.hero.stat_points = 5
	GameState.hero.skill_points = 3
	world.add_child(load("res://scripts/%s.gd" % sheet).new())
	await h.get_tree().create_timer(0.3).timeout


## The pause menu (`scanlines` on first), its options open with `options`.
func _pause_menu() -> void:
	if flags.has("scanlines"):
		GameState.settings.scanlines = true
		world.screens.apply_video()
	var pause := preload("res://scripts/pause_screen.gd").new()
	pause.world = world
	world.add_child(pause)
	if flags.has("options"):
		pause.open_options()
	await h.get_tree().create_timer(0.3).timeout


## `ledger` (town_hall_screen, bank_screen) with 20000g in hand.
func _ledger(ledger: String) -> void:
	GameState.pack.gold = 20000
	GameState.gold_changed.emit(GameState.pack.gold)
	# `--own town_shop,town_smith`: deeds held, four days of rent waiting (PIX-178).
	if flags.has("--own"):
		for map_id in flags.list("--own"):
			GameState.settlement.properties.append(map_id)
			GameState.holdings.investments()["tills"] = GameState.holdings.investments().get("tills", {})
			GameState.holdings.investments()["tills"][map_id] = {"gold": 0, "earned": 900, "at": GameState.holdings.steps_now() - 480 * 4}
	if ledger == "bank_screen":
		world.interaction.things.open_bank()
	else:
		world.add_child(load("res://scripts/%s.gd" % ledger).new())
	await h.get_tree().create_timer(0.3).timeout


## The title.
func _title() -> TitleScreen:
	return world.get_children().filter(func(node: Node) -> bool: return node is TitleScreen)[0]
