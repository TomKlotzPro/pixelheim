class_name HarnessBoot
## areas: all
## The screenshot harness's boot: a `--screenshot` run's throwaway hero and
## settings, and the presets its flows ask for before the first map is drawn
## (`--town-tier`, `--built`, `--bells`...). WorldBoot.wake calls `boot` in
## GameState.boot's place, then `before_first_map`, and only in a harness run.

## The level a harness run's hero comes home to the Night of Bells at
## (`--bells`, PIX-253 step 9): the story's, about 13.
const BELLS_LEVEL := 13
## `--level`'s kit by the level it's worn from (PIX-379, playtest 4's): the
## weapon for the role's own stat, then the armour.
const KITS := {
	5: {"strength": "iron_sword", "intelligence": "moon_wand", "dexterity": "hunting_bow", "armour": ["leather_armor", "leather_cap", "steel_shield"]},
	10: {"strength": "war_hammer", "intelligence": "arch_staff", "dexterity": "longbow", "armour": ["runic_armor", "wyrm_visor", "runed_grips", "tower_shield"]},
	20: {"strength": "obsidian_blade", "intelligence": "starfall_staff", "dexterity": "gale_longbow", "armour": ["city_plate", "blackiron_helm", "blackiron_gauntlets", "blackiron_sabatons", "blackiron_bulwark"]},
}
## A rogue's own weapon in each band: a dagger, not the bow their stat names.
const DAGGERS := {5: "shadow_dagger", 10: "tidecutter", 20: "moonsteel_dagger"}


## Whether one of `scripts` failed to load (PIX-372): a stale import's
## "Could not find type" left a harness run with nothing to drive it, idling
## at full CPU forever. The run quits, failed, and says which.
static func failed_to_load(tree: SceneTree, scripts: Array) -> bool:
	for script: Script in scripts:
		if not script.can_instantiate():
			push_error("harness: %s failed to load (a stale import? godot --headless --import)" % script.resource_path)
			tree.quit(1)
			return true
	return false


## A harness run's GameState.boot: `state` (GameState) plays a fresh
## throwaway hero, seeded, with a new player's settings, none written,
## unless `--slot N` names a slot (then the player's own); once per session,
## as GameState.boot.
static func boot(flags: HarnessFlags, state: Node) -> void:
	if not state.begin_boot():
		return
	# A harness run throws the same dice every run (PIX-276): what a kill
	# drops, a crit, where a foe wanders, a sound's pitch (it draws from the
	# same dice), all as the run before; unseeded, a flow whose loot rolled
	# another way read differently on every run. With GameClock and the
	# stepped frames (tools/flows.sh), a flow is the same run each time.
	# `--dice N` throws others: a balance pass measures a fight over several.
	seed(GameState.HARNESS_SEED + int(flags.value("--dice", "0")))
	# `--season winter:0.4`, or the day's own with `--calendar`; else the summer
	# every flow was written for.
	var season := flags.value("--season", "" if flags.has("--calendar") else Seasons.PLAIN)
	Seasons.held = season.get_slice(":", 0)
	Seasons.held_share = float(season.get_slice(":", 1)) if ":" in season else 1.0
	if Seasons.held != "" and Seasons.held not in Seasons.NAMES:
		push_error("--season: no season %s" % Seasons.held)
		Seasons.held = Seasons.PLAIN
	var own := flags.has("--slot")
	if not own:
		state.settings.path = "user://no-settings.cfg"
	state.settings.load_file()
	# `--lang xx` picks the run's language (PIX-195).
	Text.apply(flags.value("--lang", state.settings.language if own else "en"))
	# `--pseudo`: every string stretched a third longer and accented, to see
	# where a longer language would overflow (PIX-195).
	if flags.has("--pseudo"):
		ProjectSettings.set_setting("internationalization/pseudolocalization/expansion_ratio", 0.35)
		TranslationServer.pseudolocalization_enabled = true
		TranslationServer.set_locale("fr")
		Text.forget()
	var loaded := {}
	if own:
		state.slot = clampi(int(flags.value("--slot")), 1, SaveSlots.SLOT_COUNT)
	else:
		state.slot = GameState.NO_SLOT
		state.settings.read_only = true
		# `still`: the run with Reduce motion on, as a player can set it.
		if flags.has("still"):
			state.settings.reduce_motion = true
		# `large`: the run with Large reading text on (PIX-477).
		if flags.has("large"):
			state.settings.large_text = true
		# `shadows`: the night's shadows on, as a player can set them.
		if flags.has("shadows"):
			state.settings.shadows = true
		# `hints`: a new player's first-time hints, none seen (PIX-341).
		if flags.has("hints"):
			state.settings.hints = true
			state.settings.hints_seen.clear()
		# `--slots <dir>`: the slots read from a folder of fixtures, never
		# written (PIX-230); `launch` opens its first slot as a plain launch
		# opens the last one played (PIX-303: one it can't read).
		if flags.has("--slots"):
			state.slots = SaveSlots.new(flags.value("--slots"), true)
			if flags.has("launch"):
				state.slot = 1
		else:
			# The player's own slots, read at most: no key a run presses (a
			# saves screen's, creation's Begin) writes or clears one.
			state.slots.read_only = true
		# `--load <file>`: a save played as it loads from a slot (a code or
		# a v5 file: the fixtures in test/fixtures), nothing written back
		# (PIX-302: where a save wakes). A code itself is taken as given: the
		# web build has no file of a player's to read (PIX-627, play.py).
		if state.slot == GameState.NO_SLOT and flags.has("--load"):
			var given := flags.value("--load")
			loaded = SaveCodec.parse_any(given if given.begins_with("PXH2.") else FileAccess.get_file_as_string(given))
	state.wake(flags.has("--slot"), loaded)


## Whether a batch (`--batch`, PIX-360) has a flow left, which then runs in
## this Godot: at the next physics tick, the scene is freed, everything a
## boot sets but a scene's reload doesn't is as a boot left it, and the main
## scene is ready again, as at a launch, before the tick's work.
static func next_flow(tree: SceneTree) -> bool:
	if HarnessFlags.batch.is_empty():
		return false
	tree.physics_frame.connect(_reboot.bind(tree), CONNECT_ONE_SHOT)
	return true


static func _reboot(tree: SceneTree) -> void:
	var main := tree.current_scene.scene_file_path
	tree.current_scene.free()
	HarnessFlags.next_in_batch()
	tree.paused = false
	Engine.time_scale = 1.0
	# The game's clock at nought as the scene is ready, as at a launch.
	GameClock.origin = Engine.get_physics_frames()
	GameClock.held = 0
	# The statics that hold a run's state, not what the data or the art
	# work out the same each time (those stay): the kept ground (its woods
	# too), the healed count, the screens open, the keys learned.
	KeptGround.forget()
	Lamps._counted = {}
	InventoryState._uid_counter = 0
	Dissolve.held_at = -1.0
	# The shader warm-up's list, fresh for each flow (a harness world doesn't
	# warm, WorldBoot.wake; a test that makes a ShaderWarm does).
	ShaderWarm.done = false
	preload("res://scripts/title_screen.gd")._risen = false
	preload("res://scripts/options_screen.gd").back_at = -1
	Controls.pad = false
	Controls.learned = {}
	Screen._holds = 0
	Screen._changes_at = 0
	Screen._shown.clear()
	Screen._asides = 0
	Screen._dims = 0
	Screen._hud_layer = null
	Screen._hud_showed = true
	# A launch has no tween running (the scene's went with it).
	for tween in tree.get_processed_tweens():
		tween.kill()
	# The autoloads (GameState, Sound) made again from their scripts: every
	# variable as its _init and _ready leave it, Sound's players new.
	for autoload: Node in [GameState, Sound]:
		var script: Script = autoload.get_script()
		for child in autoload.get_children():
			child.free()
		autoload.set_script(null)
		autoload.set_script(script)
		autoload.call("_ready")
	var scene: Node = load(main).instantiate()
	tree.root.add_child(scene)
	tree.current_scene = scene
	# This tick is the launch's first: a tick on.
	GameClock.origin -= 1


## The presets, set before the first map is drawn so it's drawn with them.
static func before_first_map(flags: HarnessFlags) -> void:
	# `--role mage` (PIX-379): a new hero of that role, its starting weapon in
	# hand, before the presets after it (not again on a scene's reload).
	var role := flags.value("--role", GameState.hero.role_id)
	if Catalog.role(role).is_empty():
		push_error("--role: no role %s" % role)
	elif role != GameState.hero.role_id:
		GameState.new_game("", role)
	# `--hero-look braid,jet,umber`: their hair's cut, its colour, their skin.
	var named := flags.list("--hero-look")
	for index in named.size():
		var line: String = HeroArt.CHOICES.keys()[index]
		var at: int = HeroArt.CHOICES[line].find(named[index])
		if at < 0:
			push_error("--hero-look: no %s %s" % [line, named[index]])
		elif at > 0:
			GameState.hero.look[line] = named[index]
	if flags.has("--level"):
		_level_up(int(flags.value("--level")), flags)
	# `--town-tier N` previews the village at another age; without it
	# a run shows the Hamlet its flows were written for (`--town-tier 0` is a
	# new hero's Ashes).
	if flags.has("--town-tier"):
		GameState.settlement.town_tier = int(flags.value("--town-tier"))
	elif GameState.settlement.projects.is_empty():
		GameState.settlement.town_tier = maxi(1, GameState.settlement.town_tier)
	# `--built the_inn`: those projects standing too, whatever the age
	# (PIX-283: a keeper is in their building as soon as it stands).
	if flags.has("--built"):
		var done := Town.done_projects(GameState.settlement)
		for project_id: String in flags.list("--built"):
			if project_id not in done:
				done.append(project_id)
		GameState.settlement.projects.assign(done)
	# `--expanded town_shop`: those businesses the hero's, their wing built.
	for map_id: String in flags.list("--expanded"):
		if map_id not in GameState.settlement.properties:
			GameState.settlement.properties.append(map_id)
		if not GameState.holdings.grown(map_id):
			GameState.holdings.investments()["expansions"].append(map_id)
	# The crown's realm (Realm): camps free, the company sent out on the first day
	# (`goblins:today`: just now), places joined (`saltmere:owed` for a promise
	# not yet kept).
	for id: String in flags.list("--freed"):
		(GameState.settlement.realm.get_or_add("freed", {}) as Dictionary)[id] = 1
	if flags.has("--sent"):
		GameState.settlement.realm["out"] = {"camp": flags.value("--sent").get_slice(":", 0), "since": 0}
	for said: String in flags.list("--joined"):
		(GameState.settlement.realm.get_or_add("joined", {}) as Dictionary)[said.get_slice(":", 0)] = {"day": 1, "kept": not said.ends_with(":owed")}
	if flags.has("--purse"):
		GameState.pack.gold = int(flags.value("--purse"))
	# The country it became (Country): its name, its cloth and its device.
	if flags.has("--country"):
		var born := flags.value("--country").split(":")
		GameState.settlement.realm["country"] = {"name": born[0], "cloth": born[1], "device": born[2], "day": 2}
	# `--settlers iva,wren`: recruits already living in town, before the
	# first map is drawn (PIX-338: Mirelle's table stands by the hall).
	for short: String in flags.list("--settlers"):
		var id := "settler_" + short
		if id not in GameState.settlement.settlers:
			GameState.settlement.settlers.append(id)
	# Harness runs skip the Night of Ash (their flows were written for the
	# town by day) unless `--prologue N` puts them at its step N.
	if flags.has("--prologue"):
		GameState.progression.prologue = int(flags.value("--prologue"))
		GameState.settlement.town_tier = 0
		GameState.world.steps = Prologue.night_steps()
		if GameState.progression.prologue == Prologue.SCAVENGER:
			var start := Prologue.start()
			GameState.world.map_id = start["mapId"]
			GameState.world.cell = Vector2i(start["x"], start["y"])
	elif GameState.progression.prologue != Prologue.DONE:
		# A slot from a real run (--slot N) mid-night: start it by day.
		GameState.progression.prologue = Prologue.DONE
		GameState.world.steps = 0.0
		GameState.world.map_id = "town"
		var spawn: Dictionary = Catalog.town_spawn()
		GameState.world.cell = Vector2i(int(spawn["x"]), int(spawn["y"]))
		GameState.pack.remove_item("chancellors_letter")
	if flags.has("--house-tier"):
		GameState.settlement.house["owned"] = true
		GameState.settlement.house["tier"] = int(flags.value("--house-tier"))
	# `--day N`: the morning of day N, its patches grown (PIX-250).
	if flags.has("--day"):
		GameState.world.steps = float(int(flags.value("--day")) * DayNight.DAY_CYCLE_STEPS)
	# `--hour HH:MM` (PIX-526): that hour of the run's day, a day running from six to six.
	if flags.has("--hour"):
		var hour := flags.value("--hour").split(":")
		var minute := int(hour[0]) * 60 + int(hour[1])
		GameState.world.steps = Gathering.day_of(GameState.world.steps) * DayNight.DAY_CYCLE_STEPS \
			+ fposmod(float(minute - DayNight.MORNING_MINUTE), float(DayNight.DAY_CYCLE_STEPS))
	# `--own town_shop,town_smith:1`: those deeds held, four days of rent in each
	# till, or so many (PIX-178).
	for deed: String in flags.list("--own"):
		GameState.settlement.properties.append(deed.get_slice(":", 0))
		var days := int(deed.get_slice(":", 1)) if ":" in deed else 4
		(GameState.holdings.investments().get_or_add("tills", {}) as Dictionary)[deed.get_slice(":", 0)] = {"gold": 0, "earned": 900, "at": GameState.holdings.steps_now() - int(Town.bank("daySteps")) * days}
	# `--savings 6000`: so much put in the bank today; `--caravan 300`: one sent out so
	# many steps ago.
	if flags.has("--savings"):
		GameState.holdings.investments()["savings"] = {"principal": int(flags.value("--savings")), "earned": 0, "at": GameState.holdings.steps_now()}
	if flags.has("--caravan"):
		GameState.holdings.investments()["venture"] = {"stake": int(Town.bank("ventureCost")), "at": GameState.holdings.steps_now() - int(flags.value("--caravan"))}
	if flags.value("--sent").ends_with(":today"):
		GameState.settlement.realm["out"]["since"] = int(GameState.world.steps)
	# `--folk-at villager_ana@16,26` (PIX-692): that villager still on that
	# cell, so a flow has someone beside what it faces (no one stands by the
	# house door).
	if flags.has("--folk-at"):
		var spec := flags.value("--folk-at")
		var at := spec.get_slice("@", 1).split(",")
		for npc: Dictionary in Npcs.townsfolk():
			if npc["id"] == spec.get_slice("@", 0):
				npc.merge({"x": int(at[0]), "y": int(at[1]), "wander": false}, true)
	# `--seen` and `--hunted`: stories told and named monsters slain before
	# the first map is drawn, so the gates they open stand open (PIX-254).
	for story_id: String in flags.list("--seen"):
		GameState.mark_seen(story_id)
	for named_id: String in flags.list("--hunted"):
		if named_id not in GameState.progression.hunted:
			GameState.progression.hunted.append(named_id)
	# `--delivered letter_hale`: one of Maren's letters handed over and
	# answered (PIX-255), before the first map is drawn, so Hale's order
	# book lies open on his table (PIX-348); or any quest handed in
	# (PIX-399: `--delivered ulla_turncoats`, Greyhold's fort the garrison's),
	# several with commas (PIX-584: Gunnar's two before his third).
	for quest_id: String in flags.list("--delivered"):
		GameState.progression.quests[quest_id] = {"progress": 1, "done": true}
	# `--post` (PIX-320): the Pixelheim Post open before the first map is
	# drawn, so its box stands on the square: Maren's tin found, her first
	# letter in Wenna's hands, and Saltmere walked, where it went, and the
	# Reach on the way (PIX-321: Mirelle and Wren write from its road).
	if flags.has("--post"):
		var first: Dictionary = Letters.all()[0]
		GameState.mark_seen(Letters.scene_id())
		GameState.progression.quests[first["id"]] = {"progress": 1, "done": true}
		var wenna := Npcs.by_id(String(first["objective"]["to"]), GameState.settlement.settlers)
		Discovery.discover_around(GameState.world.discovered, MapData.load_by_id(String(wenna["mapId"])), Vector2i(int(wenna["x"]), int(wenna["y"])))
		var reach := MapData.load_by_id("overworld")
		Discovery.discover_around(GameState.world.discovered, reach, reach.spawn)
	# `--routes saltmere:6,blackiron:3:dagny` or `all` (PIX-322): the Post's
	# roads carried along before the first map is drawn, so the signposts
	# their forks earn stand on it (a waystation with `--built`).
	if flags.has("--routes"):
		var specs := flags.list("--routes")
		if flags.value("--routes") == "all":
			specs = PackedStringArray()
			for place: String in Routes.places():
				specs.append("%s:%d" % [place, Routes.station_at(place) if not Routes.station(place).is_empty() else Routes.signs_at(place)])
		for spec: String in specs:
			var parts := spec.split(":")
			Routes.tally(GameState.post, parts[0], parts[2] if parts.size() > 2 else "bram", int(parts[1]))
		Routes.raise_signs(GameState.post)
	# `--bells N` (PIX-253 step 9): the story at the Night of Bells - the tin
	# found, the four keepsakes and their families home, Maren heard out,
	# the fifth letter delivered - in a Village building its Town (unless
	# `--town-tier` says otherwise); arriving home begins the night, and the
	# harness moves it on to beat N.
	if flags.has("--bells"):
		GameState.mark_seen(Letters.scene_id())
		GameState.mark_seen(Letters.confession_id())
		GameState.progression.quests[Relics.quest_id()] = {"progress": Relics.all().size(), "done": true}
		GameState.progression.quests[Letters.fifth_quest()["id"]] = {"progress": 1, "done": true}
		for relic: Dictionary in Relics.all():
			if relic["named"] not in GameState.progression.hunted:
				GameState.progression.hunted.append(relic["named"])
		if not flags.has("--town-tier"):
			GameState.settlement.town_tier = 2
		# A hero of the night's level, grown as levels grow them.
		while GameState.hero.level < BELLS_LEVEL:
			GameState.hero.xp = GameState.hero.xp_to_next
			HeroRules.apply_level_ups(GameState.hero)
		GameState.hero.xp = 0
		GameState.hero.hp = int(GameState.hero.stats["maxHp"])
	# The family a keepsake brings home is home already (PIX-255).
	if flags.has("--hunted") or flags.has("--bells"):
		GameState.holdings.come_home(true)
	# Every feature's presets, after the core's (PIX-361).
	for feature in Features.all():
		feature.before_first_map(flags)


## `--level N` (PIX-379, from playtest 4's driver): a hero of that level as
## the game makes one, each level-up's growth and points; on the path
## `--path` names, or the class's first as far as their rank goes; the stat
## points two to one on the role's own stat and endurance, its tree bought in
## order while points last, the band's kit worn, then healed whole. Before
## the first map, so it's drawn in the kit and no skill's first-time hint
## shows.
static func _level_up(level: int, flags: HarnessFlags) -> void:
	var hero := GameState.hero
	while hero.level < level:
		hero.xp = hero.xp_to_next
		HeroRules.apply_level_ups(hero)
	if flags.has("--path"):
		hero.path = flags.path()
	while not flags.has("--path") and Ranks.pending_tier(hero) > 0:
		GameState.training.choose_path(Ranks.path_choices(hero)[0]["id"])
	# The role's own stat: its starting weapon's.
	var stat: String = Catalog.item(GameState.starter_weapon(hero.role_id))["scaling"]
	var band := 0
	for at: int in KITS:
		if level >= at:
			band = at
	if band > 0:
		for item_id: String in [DAGGERS[band] if hero.role_id == "rogue" else KITS[band][stat]] + KITS[band]["armour"]:
			var piece := InventoryState.create_gear(item_id)
			GameState.pack.gear.append(piece)
			GameState.upkeep.equip(piece["uid"])
	var to_stat := hero.stat_points * 2 / 3
	Skills.apply_stat_point(hero, stat, to_stat)
	Skills.apply_stat_point(hero, "endurance", hero.stat_points - to_stat)
	hero.stat_points = 0
	var bought := true
	while bought:
		bought = false
		for entry: Dictionary in Skills.own(hero):
			bought = GameState.training.buy_skill_node(entry["id"]) or bought
	hero.hp = int(hero.stats["maxHp"])
	hero.mp = int(hero.stats["maxMp"])
