class_name Interaction
extends Node
## areas: town rooms trade story quest gathering
## What E does in the world (Solid Ground, PIX-260: moved out of world.gd as
## it was), in the web's INTERACT order: the well's water on the Night of
## Ash, a faced chest, a letter's answer waiting to be read and a dungeon's
## set piece's words (PIX-255), the house's door and fixtures, a trade's
## station (a
## forge, an anvil, a cauldron: PIX-234), the stairs down to a cellar
## (PIX-256), a fishing spot, the square's boards, the ledgers open on
## their desks (PIX-338) and the square's post box (PIX-320), a
## waystation's bench, its post box and a signpost on a post
## road (PIX-322), then the villager beside the hero (a keeper's counter, a
## stall, the bank, or a talk; a piece of the post for them first). What the
## hero steps on is picked up (ground treasure, patches), and the prompt
## floats over whatever E would meet, read off E's own list (takes, PIX-692).
## The screens it opens, and the prompt, stand on the world as before.

## How far the prompt's foot stands over what it's for (PIX-338): the bob
## takes a pixel of it at most, so it never touches.
const PROMPT_CLEAR := 2.0
## What E takes (takes) that waits for morning on the Night of Ash, the
## rebuilding not begun or spoken of (PIX-510): E says so, and no cap is worn.
const LATER: Array[StringName] = [&"house_door", &"project_board", &"bounty_board", &"ledger"]

var world: World
## A bucket of the well's water in hand, on the Night of Ash (PIX-197).
var prologue_bucket := false
## What floats over a faced villager, chest, station or fishing spot: the
## interact key as a keycap (PIX-193), or "!" on a phone, which has its Use
## button.
var prompt_label: Control
## A big buy asked twice (PIX-179): true when this is the second E on the
## same thing within a few seconds, else it remembers this one.
var _asked := {}


## The prompt, hidden until there's something to meet.
func build_prompt() -> void:
	if Touch.enabled():
		var mark := Label.new()
		mark.text = "!"
		# A world label the camera enlarges: pixel type, as the floats (PIX-533).
		mark.add_theme_font_override("font", UiStyle.pixel_font())
		mark.add_theme_font_size_override("font_size", 10)
		mark.add_theme_color_override("font_color", Color(1, 0.9, 0.3))
		mark.add_theme_color_override("font_outline_color", Color(0.1, 0.08, 0.12))
		mark.add_theme_constant_override("outline_size", 3)
		prompt_label = mark
	else:
		prompt_label = UiStyle.world_keycap(_interact_key())
	prompt_label.visible = false
	# Over the world, past the light's passes, under the HUD: the water's
	# reflections read the world drawn under them, and mirrored the key cap
	# (PIX-601: Bertil's E in the Deepwood's pond). Its layer follows the
	# camera, so it stands where it did, and the dark never reaches it.
	var over := CanvasLayer.new()
	over.name = "prompt_layer"
	over.layer = LightRig.GLOW_LAYER
	over.follow_viewport_enabled = true
	world.add_child(over)
	over.add_child(prompt_label)
	# Gone while a conversation or screen holds the world (PIX-348: it hung
	# over the speaker all through the talk); the world shows it again after.
	world.child_entered_tree.connect(func(node: Node) -> void:
		if node is Screen:
			prompt_label.visible = false)


func _chest_at(cell: Vector2i) -> Dictionary:
	for chest: Dictionary in Interactables.chests_on(world.map.id):
		if int(chest["x"]) == cell.x and int(chest["y"]) == cell.y and Interactables.lies_out(chest, GameState.progression.quests):
			return chest
	return {}


func facing_cell() -> Vector2i:
	var cell := world.player_cell + Vector2i(world.player.facing)
	# The square's boards are drawn three cells wide: faced at either post,
	# they are faced (v0.484: E answered under the middle alone), but for the
	# post box, which stands by one.
	if world.map.id == "town" and takes(cell) == &"":
		for board: Vector2i in [Town.project_board(), Town.bounty_board()]:
			if cell.y == board.y and absi(cell.x - board.x) == 1:
				return board
	return cell


## What the cap stands over ([what E takes faced, the pixels it's drawn in]),
## kept LOOK_TICKS while the hero stands facing the same way: every feature
## and the day's post are asked for it, a quarter of the frame at sixty times
## a second.
const LOOK_TICKS := 6
var _look := []
var _look_from := []
var _look_until := 0


func _look_ahead(faced: Vector2i) -> Array:
	var from := [world.map, world.player_cell, faced]
	if from != _look_from or Engine.get_physics_frames() >= _look_until:
		var kind := takes(faced)
		_look = [kind, _prompt_target(faced, kind)]
		_look_from = from
		_look_until = Engine.get_physics_frames() + LOOK_TICKS
	return _look


## E in the web's INTERACT order: the water beside the hero on a night of
## fires, what the hero faces (takes, the list the cap reads too), what a
## feature put there, then the villager beside the hero (turning to face them).
func interact() -> void:
	# What E does shows at once: the cap looks again.
	_look_from = []
	var faced := facing_cell()
	var water := _water_beside()
	if not water.is_empty():
		_carry_water(water)
		return
	var map: MapData = world.map
	var kind := takes(faced)
	match kind:
		&"lantern":
			world.night.interact(faced)
		&"chest":
			open_chest(_chest_at(faced))
		&"find":
			_collect_ground_treasure(faced)
		&"reading":
			read(Letters.reading_at(map.id, faced))
		&"note":
			world.messages.flash(String(map.notes[faced]))
		&"house_door":
			if _not_tonight():
				pass
			elif Town.ashes_tent(Town.done_projects(GameState.settlement)).x >= 0:
				world.messages.flash("Only cinders where the house stood. The board on the square can change that.")
			elif GameState.household.owns_house():
				world.departure.enter_house()
			elif GameState.pack.gold >= Town.deed_cost() and not _asked_twice("deed"):
				# A big buy asks first (PIX-179).
				world.messages.flash(Controls.say(Text.t("The deed costs %d gold. Press {key:interact} again to sign it.") % Town.deed_cost()))
			else:
				world.messages.flash(GameState.household.buy_house())
		&"fixture":
			_house_interact(faced)
		&"inn_bed":
			# A night's sleep for coin (PIX-246), its price asked first (PIX-687:
			# one E took the gold).
			ask_night(Text.t("The bed"))
		&"station":
			_station(faced)
		&"down":
			ask_down(faced)
		&"project_board":
			# The village's ledger (PIX-145); what it built, the town shows off
			# as it closes (PIX-147).
			if not _not_tonight():
				var ledger := preload("res://scripts/town_hall_screen.gd").new()
				ledger.tree_exited.connect(world.stage.after_board)
				world.add_child(ledger)
		&"bounty_board":
			# The bounties on the named monsters (PIX-156); they wait for
			# morning on the Night of Ash, as the board beside does (PIX-692:
			# capless that night, it opened all the same).
			if not _not_tonight():
				world.add_child(preload("res://scripts/bounty_screen.gd").new())
		&"ledger":
			# The village's in the hall opens as the mayor's word does,
			# Mirelle's her bank.
			if _not_tonight():
				pass
			elif _ledger_at(faced) == "hall":
				world.add_child(preload("res://scripts/town_hall_screen.gd").new())
			else:
				world.add_child(preload("res://scripts/bank_screen.gd").new())
				world.hud.hint("bank")
		&"post_box":
			take_post()
		&"bench":
			Sound.play("bench_rest")
			world.messages.flash(GameState.upkeep.rest_on_bench())
		&"signpost":
			var signpost := Routes.signpost_at(map.id, faced, GameState.post)
			world.messages.flash("%s. %s." % [Routes.fork_name(signpost, GameState.post), Routes.fork_about(signpost, GameState.post)])
		&"gate":
			_say_gate(_gate_at(faced))
		&"patch":
			_gather_at(faced, WorldFx.OVER_THING)
	if kind != &"":
		return
	# What a feature put on the cell (PIX-369: the lookout's spyglass), before
	# the folk beside, as the spyglass always took E over a villager by.
	for feature in Features.all():
		if feature.interact(world, faced):
			return
	var beside: Dictionary = world.folk.beside()
	if not beside.is_empty():
		world.player.face(Vector2(beside["side"]))
		# Keepers trade instead of chatting: a shop's keeper opens its counter
		# (unless they have a quest to offer or take back: then they talk, and
		# the next word opens the counter), a settled Mirelle her bank (her
		# arc's asks first, PIX-157). The
		# mayor talks, then, heard out, opens the projects ledger (see talk).
		# A piece of the Post's for them is handed over in a word too (PIX-320),
		# and a keepsake from the Ash (PIX-448: Hilda's hammer, at her counter).
		var quest_word := Quests.awaits_word(beside["npc"]["id"], GameState.progression.quests, GameState.pack.items, GameState.questing.quest_open) \
				or not GameState.posting.carried_for(beside["npc"]["id"]).is_empty() \
				or not GameState.questing.letter_for(beside["npc"]["id"]).is_empty()
		var at_stall: bool = world.map.id == "town" and beside["npc"].has("stall") and beside["npc"]["mapId"] == "town"
		# A trader out in the Reach (PIX-176) sells from their own pack.
		var trader: String = beside["npc"].get("shop", "")
		if trader != "" and not quest_word:
			# They never reach talk(), so a beat met is said over the counter (PIX-443),
			# or else a choice made stays with them there (PIX-584: Brann's goblin,
			# till his camp's awning, the later news, takes the counter).
			var said: String = Npcs.lines_when(beside["npc"].get("linesWhen", []), [""], Folk.beats())[0]
			_open_stall(trader, said if said != "" else Quests.after_choice(beside["npc"]["id"], GameState.progression.quests, Gathering.day_of(GameState.world.steps)))
		elif at_stall and not quest_word:
			# A keeper on the burnt square (PIX-146): Sela's tent takes a
			# guest for the night, the others trade from their stalls.
			if beside["npc"]["id"] == "innkeeper":
				# Her price asked as an inn bed asks it (PIX-690: the same
				# night was bought with a second E here, a Sleep there).
				ask_night(Text.t("Sela's tent"), beside["npc"])
			else:
				_open_stall(Economy.shop_at(String(Npcs.by_id(beside["npc"]["id"], []).get("mapId", ""))), _counter_word(beside["npc"]))
		elif GameState.trade.active_shop() != "" and not quest_word and beside["npc"]["id"] == Npcs.keeper_of(world.map.id).get("id", ""):
			_open_shop("", _counter_word(beside["npc"]))
		elif beside["npc"]["id"] == "settler_mirelle" and GameState.holdings.is_settled("settler_mirelle") and not quest_word:
			world.add_child(preload("res://scripts/bank_screen.gd").new())
			world.hud.hint("bank")
		else:
			var towards := -(beside["side"] as Vector2i)
			if _changes_hands(beside["npc"]["id"]):
				world.player.hold_out()
				(beside["who"] as Npc).hold_out(towards)
			else:
				(beside["who"] as Npc).look_to(towards)
			talk(beside["npc"])
		return


## Whether the next word with `id` hands something over: a letter, a piece of
## the Post's or what a quest asked for.
static func _changes_hands(id: String) -> bool:
	return not GameState.questing.letter_for(id).is_empty() or not GameState.posting.carried_for(id).is_empty() or not GameState.questing.quest_to_hand_in(id).is_empty()


## What E takes facing `cell` ahead of the folk beside, in E's order, or &""
## for nothing of the core's: the one list E (interact) and its cap
## (update_prompt) read, so they never part (PIX-690: facing the board, the
## cap stood over Pip while E opened it; PIX-692: over the villager beside
## while E entered the house, read a signpost, spoke a gate or lit a lantern).
func takes(cell: Vector2i) -> StringName:
	var map: MapData = world.map
	# The Night of Bells' lanterns (PIX-253 step 9; its well and roofs are the
	# water beside the hero, before all of this).
	if world.night.lights(cell):
		return &"lantern"
	# A find on the ground is taken by E too, faced (PIX-604: Odile's letter
	# was only taken by stepping on its one cell; sixty E's along the wood's
	# edge never found it).
	var chest := _chest_at(cell)
	if not chest.is_empty() and not GameState.spoils.is_opened(chest):
		return &"chest" if chest["look"] == "chest" else &"find"
	# A letter's answer that waits where it was written (PIX-255: Captain
	# Hale's order book, on his table).
	if not Letters.reading_at(map.id, cell).is_empty():
		return &"reading"
	# What a region dungeon's set piece says (PIX-255: the wreck).
	if map.notes.has(cell):
		return &"note"
	if map.id == "town" and cell == Town.house_door():
		return &"house_door"
	if map.id == "town_house" and _tile_in_hand(cell) in Household.FIXTURES:
		return &"fixture"
	# The house's own bed is one of its fixtures, so this is the inn's.
	if _bed_at(cell):
		return &"inn_bed"
	if _station_at(cell) != "":
		return &"station"
	# The stairs down to the cellar (PIX-256) ask whether to go, as a boss's
	# way out does.
	if Ways.asks(map, cell):
		return &"down"
	if map.id == "town" and cell == Town.project_board():
		return &"project_board"
	if map.id == "town" and cell == Town.bounty_board():
		return &"bounty_board"
	# The ledgers lying open on their tables (PIX-338).
	if _ledger_at(cell) != "":
		return &"ledger"
	# Once Maren's first letter is delivered, the square's post box (PIX-320)
	# and a waystation's (PIX-322) hold the day's post.
	if ((map.id == Post.box_map() and cell == Post.box_cell()) or Routes.station_with("box", map.id, cell, GameState.settlement) != "") \
			and GameState.posting.is_open():
		return &"post_box"
	# On a post road a waystation's bench mends, and a signpost says its name.
	if Routes.station_with("bench", map.id, cell, GameState.settlement) != "":
		return &"bench"
	if Routes.signpost_at(map.id, cell, GameState.post) != "":
		return &"signpost"
	# A gate the story keeps shut says again what opens it (PIX-254).
	if not _gate_at(cell).is_empty():
		return &"gate"
	# A wild patch faced is picked as one walked onto is (PIX-592: a newcomer
	# pressed E six times at the reed the arrow led to).
	if _patch_ready(cell):
		return &"patch"
	return &""


## The day's post out of the box on the square (PIX-320), its line said,
## the box drawn empty.
func take_post() -> void:
	var said := GameState.posting.take_bag()
	if said == "":
		return
	Sound.play("post_taken")
	world.messages.flash(said)
	PatchesLayer.show_post_box(world.view)


## What the hero's hands meet on a cell: the furniture drawn over it (a
## bed's foot is the bed: E rests there, nothing can be set on it), else the
## web's tile.
func _tile_in_hand(cell: Vector2i) -> String:
	return world.view.room.get("over", {}).get(cell, world.map.tile_at(cell))


## Every question asked forgotten (Arrival.enter_map: they go with the
## place), so the next E asks again.
func forget_asks() -> void:
	_asked.clear()


func _asked_twice(key: String) -> bool:
	var now := GameClock.seconds()
	if _asked.has(key) and now - float(_asked[key]) < 6.0:
		_asked.erase(key)
		return true
	_asked[key] = now
	return false


## The house's fixtures; true when E meant one of them.
func _house_interact(cell: Vector2i) -> bool:
	# Your own bed: a night's sleep, till morning (PIX-246).
	if _tile_in_hand(cell) == "bed":
		world.crossing.sleep_through(func() -> void:
			world.messages.flash(GameState.household.house_interact(cell, "bed")["text"]))
		return true
	# The workbench is a big buy: it asks first (PIX-179).
	var cost := Town.workbench_cost()
	if _tile_in_hand(cell) == "shelf" and not GameState.settlement.house.get("workbench", false) \
			and GameState.pack.gold >= cost and not _asked_twice("workbench"):
		world.messages.flash(Controls.say(Text.t("A workbench for this shelf: %d gold. It counts as a trade level more when you craft at home. Press {key:interact} again to buy it.") % cost))
		return true
	var result := GameState.household.house_interact(cell, _tile_in_hand(cell))
	if result.is_empty():
		return false
	if result.has("text"):
		world.messages.flash(result["text"])
	if result.has("panel"):
		var screen := preload("res://scripts/home_screen.gd").new()
		screen.mode = result["panel"]
		world.add_child(screen)
	return true


## A station faced (PIX-234: E at them was silent, and nothing in the room
## said crafting is at the counter): a forge, an anvil or a cauldron opens
## its keeper's counter on the Craft tab, that trade's recipes; the inn's
## hearth, which cooks nothing a hero can, says where the stew is brewed.
## True when E meant one.
func _station(cell: Vector2i) -> bool:
	match _station_at(cell):
		"":
			return false
		"hearth":
			world.messages.flash(Text.t("Sela's stew simmers over the fire. Hunter's Stew is brewed at Vex's cauldron, behind the BREWS door."))
		_:
			_open_shop("Craft")
	return true


## A letter's answer read where it was written (PIX-255, chapter 4: Captain
## Hale's order book, the last page he wrote). Shut until its letter is
## delivered; the first time, its page in a conversation, kept in the story
## ledger as it closes, read to its end (a main quest step: PIX-671, Esc on
## its first line kept it read); a short word after.
func read(reading: Dictionary) -> void:
	var lines := Letters.reading_lines(reading, GameState.progression, Routes.lamps(GameState.settlement).size())
	if not Letters.reads_now(reading, GameState.progression):
		world.messages.flash(String(lines[0]))
		return
	var scene_id := String(reading["sceneId"])
	_once_heard(GameState.mark_seen.bind(scene_id))
	var box := preload("res://scripts/dialogue_box.gd").new()
	box.npc = {"id": scene_id, "name": String(reading["name"]), "lines": lines}
	world.add_child(box)
	Sound.play("letter_read")


## The stairs down from a room to the cellar under it (PIX-256: a house
## opened straight onto a dungeon): where they go, asked as a question with
## no face; going down takes them, staying (or Esc) leaves the hero at the
## top.
func ask_down(cell: Vector2i) -> void:
	var map: MapData = world.map
	# The lower stair to the deep as the day lays it now (PIX-643): the day
	# may have turned since the map was drawn.
	world.open_lower(map)
	var question := Ways.going_down(map, cell)
	var target: Dictionary = map.portals[cell]
	var box := preload("res://scripts/dialogue_box.gd").new()
	box.npc = {"id": question["id"], "name": question["name"], "lines": question["lines"]}
	box.choices = question["choices"]
	box.on_choice = func(index: int) -> void:
		if index == 0:
			world.departure.use_portal(target)
	world.add_child(box)


## A night's price, asked before it is taken (PIX-687: one E took the
## gold, where the deed asks), at an inn bed or Sela's tent (PIX-690), named
## `where`: a question with no face, as the stairs down ask, its answers
## sleeping or not tonight, Esc leaving the gold where it is. Short of the
## price, it is said and nothing asked. A `keeper` there says their word of
## the moment on the same page, over the price.
func ask_night(where: String, keeper := {}) -> void:
	var cost := GameState.upkeep.night_cost()
	if GameState.pack.gold < cost:
		_sleep_at_inn()
		return
	var box := preload("res://scripts/dialogue_box.gd").new()
	var said := _counter_word(keeper) if not keeper.is_empty() else ""
	box.npc = {"id": "inn_bed", "name": where, "lines": [(said + "\n" if said != "" else "") + Text.t("A night here costs %d gold.") % cost]}
	box.choices = [Text.t("Sleep"), Text.t("Not tonight")]
	box.on_choice = func(index: int) -> void:
		if index == 0:
			_sleep_at_inn()
	world.add_child(box)


## A night at the inn (PIX-246): in one of its beds, or in Sela's tent before
## it's rebuilt. With the coin, the screen goes dark, the night passes and
## Morvax may speak in a dream (PIX-154); without it, Sela says the price.
func _sleep_at_inn() -> void:
	if GameState.pack.gold < GameState.upkeep.night_cost():
		world.messages.flash(GameState.upkeep.rest_at_inn())
		return
	world.crossing.sleep_through(func() -> void:
		world.messages.flash(GameState.upkeep.rest_at_inn())
		world.stage.dream())


## A bed E can sleep in (PIX-246): the inn's, or your own.
func _bed_at(cell: Vector2i) -> bool:
	return world.map.id in ["town_inn", "town_house"] and _tile_in_hand(cell) == "bed"


## What a cell is to E as a station: its trade ("smithing", "alchemy"),
## "hearth" for the inn's, else "". Read through the furniture drawn over
## it, so the forge's right half is the forge too.
func _station_at(cell: Vector2i) -> String:
	var tile := _tile_in_hand(cell)
	if world.map.id == "town_inn" and tile == "hearth":
		return "hearth"
	return Economy.station_job(world.map.id, tile)


## On a fishing spot, facing the water (PIX-165): E casts there, and pulls
## the line once it's out (PIX-620, features/fishing/).
func fishing_here() -> bool:
	if Gathering.fishing_spot_at(world.map.id, world.player_cell, facing_cell()).is_empty():
		return false
	return world.map.tile_at(facing_cell()) in PunyTerrain.WATERS


## The keeper's counter, on `tab` when named (a station opens "Craft"), their
## word of the moment over it when they have one (_counter_word).
func _open_shop(tab := "", greeting := "") -> void:
	var screen := preload("res://scripts/shop_screen.gd").new()
	screen.start_tab = tab
	screen.greeting = greeting
	world.add_child(screen)


## A stall's counter: the shop as if in its building, until the screen closes.
func _open_stall(shop_id: String, greeting := "") -> void:
	GameState.trade.stall_shop = shop_id
	var screen := preload("res://scripts/shop_screen.gd").new()
	screen.greeting = greeting
	screen.tree_exited.connect(func() -> void: GameState.trade.stall_shop = "")
	world.add_child(screen)


## What `npc` says before their own lines, the first of: whose the piece in
## the hero's pack was, what they say once (Npcs.once_line), a word on the
## hero's latest deed (PIX-149), the rain
## or the night. {"line", "heard"}: `heard` marks it said, called only once
## it is; {} for none, nor on the two nights whose lines are the story's.
func _word_of(npc: Dictionary) -> Dictionary:
	if GameState.progression.prologue != Prologue.DONE or GameState.progression.bells != Bells.NONE:
		return {}
	var id := String(npc["id"])
	var piece := Npcs.known_piece(npc, GameState.pack.gear, GameState.progression.story_seen)
	if piece != "":
		return {"line": npc["knows"][piece], "heard": GameState.mark_seen.bind(Npcs.known_id(piece))}
	var once := Npcs.once_line(npc, GameState.progression.story_seen, Folk.beats())
	if not once.is_empty():
		return {"line": once["line"], "heard": GameState.mark_seen.bind(Npcs.said_id(once["id"]))}
	var reaction := "" if id in GameState.deed_told else Npcs.reaction(npc, GameState.last_deed)
	if reaction != "":
		return {"line": reaction, "heard": GameState.deed_told.append.bind(id)}
	var day := Gathering.day_of(GameState.world.steps)
	var raining: bool = world.soundscape != null and (world.soundscape.raining() or world.soundscape.rain_on_roof(world.map))
	var sky := Npcs.sky_line(npc, raining, DayNight.is_night(GameState.world.steps), day)
	if sky != "" and int(GameState.sky_told.get(id, -1)) != day:
		return {"line": sky, "heard": func() -> void: GameState.sky_told[id] = day}
	return {}


## The same over a counter, said as it opens, so it is no step before the
## shop: "" leaves the shop its own greeting.
func _counter_word(npc: Dictionary) -> String:
	var word := _word_of(npc)
	if word.is_empty():
		return ""
	word["heard"].call()
	return word["line"]


func talk(npc: Dictionary) -> void:
	var box := preload("res://scripts/dialogue_box.gd").new()
	GameState.questing.thanked = ""
	# On the night of the fire the survivors say only the night's lines, their
	# scene on their own step (PIX-426), and on the Night of Bells everyone
	# theirs (PIX-253 step 9).
	if GameState.progression.prologue != Prologue.DONE or GameState.progression.bells != Bells.NONE:
		if GameState.progression.prologue != Prologue.DONE:
			npc = npc.duplicate()
			npc["lines"] = Prologue.lines_of(npc, GameState.progression.prologue)
			npc["grave"] = npc["lines"]
			# The beam comes off the one pinned as the line that shifts it,
			# their first, is read (PIX-515). Left before, it stays on them
			# and the night waits (PIX-671); left after, they are up, and the
			# next word starts past that line.
			if Prologue.pinned(npc, GameState.progression.prologue) and Prologue.step_of(npc["id"]) == GameState.progression.prologue:
				if world.folk.risen(String(npc["id"])):
					npc["lines"] = Array(npc["lines"]).slice(1)
				else:
					box.turned.connect(world.folk.unpin.bind(String(npc["id"])))
		box.npc = npc
		world.add_child(box)
		return
	# The first word with Maren after the night is her tin (PIX-253): dug
	# out of her hearth together while her house is ash, a short word for a
	# hero who comes to her later, and her ask for the relics with them.
	# Closing it gives the letters (Questing).
	if npc["id"] == "elder" and Letters.tin_waits(GameState.progression):
		npc = npc.duplicate()
		npc["lines"] = Letters.tin_lines(Town.done_projects(GameState.settlement))
		# Her own ask comes with the letters: she says it (PIX-689).
		if GameState.questing.tin_gives_relics():
			npc["lines"] = npc["lines"] + [Quests.by_id(Relics.quest_id())["accepted"]]
		box.npc = npc
		world.add_child(box)
		return
	# Once the four keepsakes are home, Maren tells it all at the shrine
	# (PIX-253 step 8); closing it gives the fifth letter and her promise
	# (Questing.hear_out).
	if npc["id"] == "elder" and Letters.fifth_due(GameState.progression, GameState.settlement):
		npc = npc.duplicate()
		npc["lines"] = Letters.confession_lines()
		# She tells it with nothing in her hand, until the letter.
		npc["grave"] = npc["lines"].slice(0, -1)
		box.npc = npc
		world.add_child(box)
		return
	# A letter carried to them (PIX-253): their answer, and as it closes,
	# heard out, the letter is theirs - and, for Morvax's, the mountain
	# shakes (step 8). Left before, the next word is the answer again
	# (PIX-671).
	var letter := GameState.questing.letter_for(npc["id"])
	if not letter.is_empty():
		npc = npc.duplicate()
		npc["lines"] = Letters.answer(letter)
		var then := Letters.then_lines(letter)
		if not then.is_empty():
			_once_heard(world.stage.mountain_shakes.bind(npc, then))
		box.npc = npc
		world.add_child(box)
		return
	# A piece of the Post's carried to them (PIX-320): what they say to it,
	# and as the word ends it's theirs (Posting.deliver).
	var piece := GameState.posting.carried_for(npc["id"])
	if not piece.is_empty():
		npc = npc.duplicate()
		npc["lines"] = piece["said"]
		# Handed over at a hub it makes grow, the place shows it (PIX-324).
		GameState.dialogue_closed.connect(func(_who: String) -> void: world.stage.after_post.call_deferred(), CONNECT_ONE_SHOT)
		box.npc = npc
		world.add_child(box)
		return
	# Morvax once the night is behind him (PIX-253 step 10): his question
	# while his choice waits - heard out, it opens the choice - and then his
	# own words wherever he is; his letter's are said.
	if npc["id"] == Homecoming.MORVAX:
		var day := Gathering.day_of(GameState.world.steps)
		var own := Homecoming.lines(GameState.progression, GameState.settlement, GameState.holdings.festival_on(), day)
		if not own.is_empty():
			npc = npc.duplicate()
			npc["lines"] = own
			if Homecoming.choice_due(GameState.progression, GameState.settlement):
				_once_heard(world.stage.ask_morvax)
			box.npc = npc
			world.add_child(box)
			return
	# What they say once a letter carried to them is answered (Morvax).
	var after := Letters.after_lines(npc["id"], GameState.progression)
	if not after.is_empty():
		npc = npc.duplicate()
		npc["lines"] = after
	# Maren on Morvax, home or up the mountain (PIX-253 step 10): the day's
	# argument, or festival days.
	if npc["id"] == "elder":
		var word := Homecoming.maren_word(GameState.progression, Gathering.day_of(GameState.world.steps))
		if word != "":
			npc = npc.duplicate()
			npc["lines"] = [word] + Array(npc["lines"])
	# Maren tells each relic's story once its boss is down, once each
	# (PIX-153, PIX-170), and again when the hero left before its end
	# (PIX-504: Esc or a step on its first line marked it told for good).
	if npc["id"] == "elder":
		var told := Story.elder_story(GameState.progression.story_seen, GameState.progression.hunted)
		if not told.is_empty():
			npc = npc.duplicate()
			npc["lines"] = told["lines"]
			# What she takes back as this talk closes (the four relics, after
			# Liane's story) she thanks the hero for at its end (PIX-571: the
			# plate had dropped her thanks and this talk never said them).
			var due := GameState.questing.quest_to_hand_in("elder")
			if not due.is_empty():
				npc["lines"] = Array(told["lines"]) + [due["completed"]]
				GameState.questing.thanked = due["id"]
			_once_heard(GameState.mark_seen.bind(told["id"]))
			box.npc = npc
			world.add_child(box)
			return
	# The shrine's keeper (PIX-331): what to forget, asked as a question,
	# after her word on the hero's latest deed (PIX-618: a fall, put down).
	if npc["id"] == Skills.FORGETTER:
		var heard := _counter_word(npc)
		if heard != "":
			npc = npc.duplicate()
			npc["lines"] = [heard] + npc["lines"]
		_ask_forgetting(npc, box)
		return
	# Bram's goodbye, when the hero came home before he could say it on the
	# road, and his first word on coming along; asked again, it waits behind
	# whatever else he has for them (below).
	if npc["id"] == Company.data()["npc"]:
		if Company.leaving(GameState.progression):
			box.free()
			Companion.goodbye(world)
			return
		if _ask_along(npc, box, true):
			return
	# A quest that ends in a choice asks it now (PIX-192): its question, an
	# answer for each key; leaving without one keeps it waiting.
	var asking := Quests.pending_choice(npc["id"], GameState.progression.quests, GameState.pack.items)
	if not asking.is_empty():
		npc = npc.duplicate()
		npc["lines"] = asking["choice"]["prompt"]
		# Each answer's row says what it pays (PIX-623: the playtests chose blind).
		box.choices = asking["choice"]["options"].map(func(option: Dictionary) -> String: return Text.t("%s (%s)") % [option["label"], Choices.pay(option["reward"])])
		box.replies = asking["choice"]["options"].map(func(option: Dictionary) -> String: return option["line"])
		box.on_choice = func(index: int) -> void:
			# The plate comes as their reply closes (PIX-600), not over it.
			var plate := GameState.questing.choose(asking["id"], asking["choice"]["options"][index]["id"])
			GameState.dialogue_closed.connect(func(_who: String) -> void: world.messages.flash(plate), CONNECT_ONE_SHOT)
		box.npc = npc
		world.add_child(box)
		return
	# Word gets round while you stand there (PIX-443): a beat met since they
	# came out on this map, Pell's letter just read with Garrick standing by.
	# (Not while an answer has them on the square for the day, PIX-623: there
	# they say the bench's lines.)
	if npc.has("linesWhen") and not npc.get("seated", false):
		npc = npc.duplicate()
		npc["lines"] = Npcs.lines_when(npc["linesWhen"], npc["lines"], Folk.beats())
	# Out for the evening, what they say there, once they are (Evenings).
	npc = Evenings.at(npc, GameState.progression, GameState.settlement, GameState.world)
	# A choice made stays with the one who asked it (PIX-192).
	var remembered := Quests.after_choice(npc["id"], GameState.progression.quests, Gathering.day_of(GameState.world.steps))
	if remembered != "":
		npc = npc.duplicate()
		npc["lines"] = [remembered] + npc["lines"]
	# And about the letters going out (PIX-253: Bram's crew and the road).
	var news := Letters.news_for(npc["id"], GameState.progression)
	if news != "":
		npc = npc.duplicate()
		npc["lines"] = [news] + npc["lines"]
	# Sela on paying for a bed, until the first night's (PIX-672: said on
	# waking, it made the night's plate three lines over the room).
	var room := Letters.room_line(GameState.progression) if npc["id"] == "innkeeper" else ""
	if room != "":
		npc = npc.duplicate()
		npc["lines"] = npc["lines"] + [room]
	# The elder and the mayor always know what comes next (PIX-144).
	if npc["id"] in ["elder", "mayor"]:
		var next := MainQuest.hint(GameState.progression, GameState.settlement, npc["id"])
		if next != "":
			npc = npc.duplicate()
			npc["lines"] = npc["lines"] + [next]
	# The festival's barker has his say, then the ring toss (PIX-159).
	if npc["id"] == "festival_barker":
		_once_heard(func() -> void: world.add_child(preload("res://scripts/ring_toss_screen.gd").new()))
	# The mayor says when market day is coming, and when it has (PIX-619).
	var market := MarketDay.mayor_word(GameState.progression, GameState.settlement, Gathering.day_of(GameState.world.steps)) if npc["id"] == "mayor" else ""
	if market != "":
		npc = npc.duplicate()
		npc["lines"] = [market] + npc["lines"]
	# Folk talk about what the hero carries, did, or the sky first, each once
	# (PIX-149, PIX-618): then their own lines again. Before any news, as it is
	# told once and counts as heard when the talk opens.
	var word := _word_of(npc)
	if not word.is_empty():
		npc = npc.duplicate()
		npc["lines"] = [word["line"]] + npc["lines"]
	# The mayor has his say, then opens the projects ledger (PIX-145).
	if npc["id"] == "mayor":
		_once_heard(func() -> void: world.add_child(preload("res://scripts/town_hall_screen.gd").new()))
	# The giver asks it themselves before it's taken (PIX-202).
	var offer := GameState.questing.quest_on_offer(npc["id"])
	if offer.has("ask"):
		# One of the first errands, written as a whole word of two pages:
		# after their small talk it came fourth, and a newcomer had six such
		# talks before a first thing to do. The rest waits for the next word.
		npc = npc.duplicate()
		npc["lines"] = offer["ask"]
		word = {}
	elif not offer.is_empty() and String(offer.get("accepted", "")) != "":
		npc = npc.duplicate()
		npc["lines"] = npc["lines"] + [offer["accepted"]]
	# One handed their quest says their thanks, and only that (PIX-571: Sela
	# took the slimes' proof on « Ten gold for a bed... », Bram his cheese on
	# the wolf's tale, the thanks left to the plate).
	var handed := GameState.questing.quest_to_hand_in(npc["id"])
	if not handed.is_empty():
		npc = npc.duplicate()
		npc["lines"] = [handed["completed"]]
		GameState.questing.thanked = handed["id"]
	elif not word.is_empty():
		word["heard"].call()
	elif offer.is_empty() and npc["id"] == Company.data()["npc"] and _ask_along(npc, box, false):
		return
	box.npc = npc
	world.add_child(box)


## Bram asking to come along, or whether he still should (Company.question):
## false when he has nothing to ask. Either answer costs nothing and may be
## changed at his wall; Esc leaves it as it was. Not under his own id: a talk
## with him takes the quest he offers as it closes (Questing), and this one
## never said it.
func _ask_along(npc: Dictionary, box: DialogueBox, first: bool) -> bool:
	var question := Company.question(GameState.progression, GameState.settlement, first)
	if question.is_empty():
		return false
	box.npc = {"id": "companion", "name": npc["name"], "sprite": npc["sprite"], "lines": question["lines"]}
	box.choices = [question["yes"], question["no"]]
	box.replies = [question["yesLine"], question["noLine"]]
	box.on_choice = func(index: int) -> void:
		GameState.progression.companion = Company.WITH if index == 0 else Company.ALONE
		GameState.save_now()
	world.add_child(box)
	return true


## What a talk leads to (the ring toss, the ledger, Morvax's choice, Maren's
## story told, a page read, the mountain's quake), once the talk in hand is
## heard to its end. Left before (Esc, a step away), it opens nothing, as it
## takes no quest (PIX-486, PIX-665: Esc on Barker Jory's first line opened
## the ring toss; PIX-671).
func _once_heard(then: Callable) -> void:
	GameState.dialogue_closed.connect(func(_who: String) -> void:
		if GameState.questing.heard_out:
			then.call(), CONNECT_ONE_SHOT)


## The shrine's keeper's question (PIX-331): her skills or her training, each
## answer saying what comes back and what it costs (free the first time),
## or not today.
func _ask_forgetting(npc: Dictionary, box: DialogueBox) -> void:
	var hero := GameState.hero
	var skills := Skills.forgettable(hero).size()
	var spent := Skills.spent_stats(hero, GameState.household.trophies())
	var price := func(cost: int) -> String: return Text.coins(cost) if cost > 0 else Text.t("free")
	var forget_skills := Text.t("Forget my skills: none learned yet")
	if skills > 0:
		var learned := Text.t("1 skill") if skills == 1 else Text.t("%d skills") % skills
		forget_skills = Text.t("Forget my skills: %s, %s, %s") % [learned, _points(Skills.forgotten_points(hero)), price.call(Skills.forget_cost(hero))]
	var forget_training := Text.t("Forget my training: no points spent yet")
	if not spent.is_empty():
		forget_training = Text.t("Forget my training: %s, %s") % [_points(Skills.spent_points(spent)), price.call(Skills.forget_training_cost(hero, spent))]
	var forgetting: Dictionary = npc["forgetting"]
	npc = npc.duplicate()
	var paid := Skills.FORGOT_SKILLS in hero.forgot and Skills.FORGOT_TRAINING in hero.forgot
	npc["lines"] = npc["lines"] + [forgetting["ask"] if paid else forgetting["askFree"]]
	box.npc = npc
	box.choices = [forget_skills, forget_training, Text.t("Not today")]
	box.on_choice = func(index: int) -> void:
		if index < 2:
			world.messages.flash(_forget(index == 0))
	world.add_child(box)


## The keeper's answer done (PIX-331), or why it can't be: nothing to forget,
## or not the gold.
func _forget(skills: bool) -> String:
	var hero := GameState.hero
	var spent := Skills.spent_stats(hero, GameState.household.trophies())
	var points := Skills.forgotten_points(hero) if skills else Skills.spent_points(spent)
	var cost := Skills.forget_cost(hero) if skills else Skills.forget_training_cost(hero, spent)
	if (Skills.forgettable(hero).is_empty() if skills else spent.is_empty()):
		return Text.t("Nothing learned to forget yet.") if skills else Text.t("No stat points spent to forget yet.")
	if GameState.pack.gold < cost:
		return Text.t("Forgetting that costs %s. You have %s.") % [Text.coins(cost), Text.coins(GameState.pack.gold)]
	if not (GameState.training.forget_skills() if skills else GameState.training.forget_training()):
		return ""
	Sound.play("forget")
	if skills:
		return Text.t("Forgotten: %d skill point%s to spend again.") % [points, Text.s(points)]
	return Text.t("Forgotten: %d stat point%s to spend again.") % [points, Text.s(points)]


func _points(count: int) -> String:
	return Text.t("1 point") if count == 1 else Text.t("%d points") % count


## A shut chest opened, its find and what it says shown; public for the
## features that stand a chest of their own (camp_stashes, PIX-453).
func open_chest(chest: Dictionary) -> void:
	var result := GameState.spoils.open_chest(chest)
	_say_of(chest, result)
	if not result["opened"]:
		return
	var sprite: Sprite2D = world.view.chest_sprites[chest["id"]]
	if result["mimic"]:
		world.foes.mimic_wakes(sprite, chest)
		return
	ChestsLayer.show_chest(sprite, true)
	Sound.play("chest_open")
	# What it held rises out of it (PIX-245).
	world.fx.show_gains(result["gains"], MapView.center(Vector2i(int(chest["x"]), int(chest["y"]))) + WorldFx.OVER_THING, true, true)


## What a find says as it's opened, or why it stays shut: only while the
## pack is still too heavy for it (PIX-656, Messages.flash's `holds`).
func _say_of(chest: Dictionary, result: Dictionary) -> void:
	if result["opened"]:
		world.messages.flash(result["message"])
	else:
		world.messages.flash(result["message"], func() -> bool: return not GameState.spoils.is_opened(chest) and GameState.spoils.too_heavy(chest))


## The fires beat (PIX-197): the well fills a bucket; a burning home beside
## the hero with one puts that fire out; on the Night of Bells, the night's
## own bucket and roofs (PIX-464). `water`: _water_beside's.
func _carry_water(water: Dictionary) -> void:
	var ruin: int = water["ruin"]
	if GameState.progression.prologue != Prologue.FIRES:
		world.night.water(ruin)
		return
	var fires: Dictionary = Prologue.data()["fires"]
	if ruin < 0:
		prologue_bucket = true
		Sound.play("bucket_fill")
		world.messages.flash(String(fires["well"]))
		return
	if not prologue_bucket:
		world.messages.flash(String(fires["empty"]))
		return
	prologue_bucket = false
	CampsLayer.douse_ruin(world.view, ruin)
	Sound.play("douse")
	world.messages.flash(GameState.questing.prologue_douse(ruin))
	if GameState.progression.prologue == Prologue.EMBERS:
		world.stage.prologue_wave.call_deferred()


## On the Night of Ash's fires beat, the well or a burning home beside the
## hero (Prologue.water_beside: {cell, ruin}), else {}; on the Night of
## Bells' embers, the well or a burning roof, by the same rule (PIX-464: E
## took one faced cell there). A villager beside the hero keeps E unless
## the water is on the side faced.
func _water_beside() -> Dictionary:
	if world.map.id != "town":
		return {}
	var fires: Array[Dictionary] = []
	var doused := GameState.progression.prologue_doused
	if GameState.progression.prologue == Prologue.FIRES:
		fires = Town.ruins(Town.done_projects(GameState.settlement))
	elif world.night.running() and world.night.beat() == Bells.EMBERS:
		for roof in Bells.roofs():
			fires.append({"rect": roof})
		doused = GameState.progression.bells_doused
	else:
		return {}
	var water := Prologue.water_beside(world.player_cell, Vector2i(world.player.facing), _well_cells(), fires, doused)
	# Any other well tile beside the hero gives water too: the fountain, once
	# built, as the old faced-cell rule allowed (PIX-464's review).
	if water.is_empty():
		for side: Vector2i in [Vector2i(world.player.facing)] + Npcs.SIDES:
			if _gives_water(world.player_cell + side):
				water = {"cell": world.player_cell + side, "ruin": -1}
				break
	if not water.is_empty() and water["cell"] != facing_cell() and not world.folk.beside().is_empty():
		return {}
	return water


## Whether `cell` is a well's, or one the fountain's steps lie on.
func _gives_water(cell: Vector2i) -> bool:
	return world.map.tile_at(cell) == "well" or world.view.outdoor_props["props"].any(func(prop: Dictionary) -> bool: return prop["kind"] == "fountain" and cell in prop["covers"])


## The night's bucket is full: the Night of Ash's, or the Night of Bells'.
func _bucket_full() -> bool:
	return prologue_bucket if GameState.progression.prologue == Prologue.FIRES else world.night.bucket


## The cells the well is drawn over (PIX-460: it stands two wide under its
## roof, and E took only its one cell).
func _well_cells() -> Rect2i:
	var cell := Prologue.well()
	var drawn := Rect2i(cell, Vector2i.ONE)
	for prop: Dictionary in world.view.outdoor_props["props"]:
		if prop["cell"] == cell:
			for own: Vector2i in prop["covers"]:
				drawn = drawn.merge(Rect2i(own, Vector2i.ONE))
	return drawn


## The hero stepped onto `cell`: ground treasure there is picked up, a
## patch is gathered, and a gate the story keeps shut says what opens it.
func step_on(cell: Vector2i) -> void:
	_collect_ground_treasure(cell)
	_gather_at(cell)
	_near_gate(cell)


## The gate that spoke last, while the hero is still near it, and the last
## one that spoke on this run (the harness reports it).
var _gate_near := ""
var gate_said := ""


## Walking up to a gate still shut (PIX-254): its line, once, until the hero
## has gone a few steps away from it.
func _near_gate(cell: Vector2i) -> void:
	var beside := ""
	var still_near := false
	for gate: Dictionary in world.view.gates:
		var off := 1 << 20
		for at: Vector2i in Gates.cells_of(gate):
			off = mini(off, maxi(absi(at.x - cell.x), absi(at.y - cell.y)))
		if off <= 1 and beside == "":
			beside = gate["id"]
		if gate["id"] == _gate_near and off < 4:
			still_near = true
	if not still_near:
		_gate_near = ""
	if beside != "" and beside != _gate_near:
		_gate_near = beside
		_say_gate(Gates.by_id(beside))


## A shut gate's line, on the message plate.
func _say_gate(gate: Dictionary) -> void:
	gate_said = gate["id"]
	world.messages.flash(Gates.line(gate, GameState.progression, GameState.settlement))


## The shut gate on `cell` of this visit, or {}.
func _gate_at(cell: Vector2i) -> Dictionary:
	for gate: Dictionary in world.view.gates:
		if cell in Gates.cells_of(gate):
			return gate
	return {}


## Whether a patch ready to pick today grows on `cell`.
func _patch_ready(cell: Vector2i) -> bool:
	var patch: Dictionary = world.view.patches.get(cell, {})
	return not patch.is_empty() and Gathering.is_ready(GameState.world, patch["id"])


## A patch underfoot is picked (PIX-143); what it gave rises over the hero
## standing in it (PIX-245), or `over` the patch E picked from beside it.
func _gather_at(cell: Vector2i, over := WorldFx.OVER_HERO) -> void:
	var patch: Dictionary = world.view.patches.get(cell, {})
	if patch.is_empty():
		return
	var picked := GameState.spoils.gather(patch["id"], patch["item"])
	if Gains.is_empty(picked["gains"]):
		return
	Sound.play(Sound.gather_for(String(patch["item"])))
	world.messages.log_lines(picked["lines"])
	world.fx.show_gains(picked["gains"], MapView.center(cell) + over)
	PatchesLayer.refresh_patches(world.view)


## Treasure underfoot (a glint on the road, herbs): picked up, and what it
## was rises over the hero (PIX-245).
func _collect_ground_treasure(cell: Vector2i) -> void:
	var chest := _chest_at(cell)
	if chest.is_empty() or chest["look"] == "chest" or GameState.spoils.is_opened(chest):
		return
	var result := GameState.spoils.open_chest(chest)
	_say_of(chest, result)
	if result["opened"]:
		# Picked up as a gathered find is.
		Sound.play("pickup")
		if world.view.chest_sprites.has(chest["id"]):
			world.view.chest_sprites[chest["id"]].queue_free()
		world.view.chest_sprites.erase(chest["id"])
		world.fx.show_gains(result["gains"], MapView.center(cell) + WorldFx.OVER_HERO)


## The one interaction-prompt rule (interactionPrompt.ts): on the Night of
## Ash's fires, the well or a burning home beside the hero, over all of the
## well or the burning cell (PIX-460: there was none; the Night of Bells'
## embers likewise, PIX-464); then what E takes faced, off E's own list
## (takes: PIX-690, the board's cap stood over Pip; PIX-692, the house door's,
## a signpost's, a gate's and a lantern's over the villager beside), what a
## feature put there (Feature.prompt_at, PIX-369), and only then a villager
## beside the hero, whom E reaches last; the prompt floats over them.
func update_prompt() -> void:
	var water := _water_beside()
	# The well with the bucket full has no more to give (PIX-505: its prompt stayed).
	if not water.is_empty() and not (water["ruin"] < 0 and _bucket_full()):
		_prompt_on(null)
		_show_prompt(_pixels(_well_cells() if water["ruin"] < 0 else Rect2i(water["cell"], Vector2i.ONE)), water["cell"], water["ruin"] < 0)
		return
	var faced := facing_cell()
	var ahead := _look_ahead(faced)
	var kind: StringName = ahead[0]
	var target: Rect2 = ahead[1]
	# Something E takes wearing no cap (a board on the Night of Ash) still
	# keeps E off the folk: no cap at all then.
	var beside: Dictionary = {} if kind != &"" or target.has_area() else world.folk.beside()
	_prompt_on(beside.get("who"))
	if not beside.is_empty():
		# By the one standing there, not their cell (folk_spot).
		_fresh_key()
		var npc := beside["who"] as Npc
		var west := world.map.covered.has(npc.cell + Vector2i.RIGHT) and not world.map.covered.has(npc.cell + Vector2i.LEFT)
		_show_at(folk_spot(npc.figure(), prompt_label.size, beside["side"] == Vector2i.DOWN, _hero_drawn(), west))
		# Their mark back while a word rising there hides the plate.
		(beside["who"] as Npc).prompted = prompt_label.visible
		return
	if world.companion != null and target == world.companion.figure():
		# Over Bram where he sits, as over a villager, whatever cell is faced.
		_fresh_key()
		_show_at(folk_spot(target, prompt_label.size, false, _hero_drawn()))
	elif target.has_area():
		# A feature's within reach beside the faced cell (the King's things):
		# the cap over it, not over the cell.
		_show_prompt(target, faced if kind != &"" or target.intersects(_pixels(Rect2i(faced, Vector2i.ONE))) else Packs.cell_of(target.get_center()))
	else:
		prompt_label.visible = false


## The hero as drawn, a villager's width (their figure's).
func _hero_drawn() -> Rect2:
	return Rect2(world.player.global_position + Vector2(-Npc.FIGURE_WIDE / 2.0, Hud.HERO_BODY.position.y), Vector2(Npc.FIGURE_WIDE, Hud.HERO_BODY.size.y))


## What E meets facing `cell`, `kind` of it (takes), as the pixels it's
## drawn in, for the prompt to stand over (PIX-338: it sat on Hale's order
## book); an empty rect for nothing, or for what waits for morning on the
## Night of Ash (LATER). A letter's answer is the book drawn on its table
## (else all it's read from: a wall's tally marks), a ledger its desk (and
## Mirelle at the head of hers: the prompt over her, as when she's spoken
## to), a lantern its post and flame (by its cell, faced from above, the cap
## hung 8 px under the post's foot); anything else its cell, with the furniture
## over the cells above it (a forge's chimney, a bed's head) and what's drawn
## taller than its cell (a post box, a waystation's bench, a signpost). With
## none of the core's, what a feature put there.
func _prompt_target(cell: Vector2i, kind: StringName) -> Rect2:
	var map: MapData = world.map
	if kind == &"":
		for feature in Features.all():
			var target: Variant = feature.prompt_at(world, cell)
			if target != null:
				return target
		return Rect2()
	if kind in LATER and GameState.progression.prologue != Prologue.DONE:
		return Rect2()
	# A boss stands before its hoard: the cap sat on the boss all through the fight.
	if kind == &"chest" and world.hud.boss_bar.following():
		return Rect2()
	if kind == &"reading":
		var reading := Letters.reading_at(map.id, cell)
		var book: Rect2 = world.view.drawn_in(Letters.reading_rect(reading))
		return book if book.has_area() else _pixels(Letters.reading_rect(reading))
	if kind == &"ledger":
		var ledger := _ledger_at(cell)
		var desk: Rect2i = _ledgers()[ledger]
		# The hall's by its drawing; Mirelle's in town, over her at its head.
		var drawn: Rect2 = world.view.drawn_in(desk)
		return drawn if drawn.has_area() else _pixels(desk.grow_side(SIDE_TOP, 1))
	if kind == &"lantern":
		if world.night.is_lit(cell):
			return Rect2()
		return Rect2(MapView.center(cell) + Night.LANTERN_DRAWN.position, Night.LANTERN_DRAWN.size)
	# A room's furniture stands taller than its cell: all of it, but never
	# past the wall's own top, where the prompt would leave the room.
	var stands: Rect2 = world.view.drawn_in(Rect2i(cell, Vector2i.ONE))
	if stands.has_area():
		return stands.grow_side(SIDE_TOP, minf(0.0, stands.position.y - MapView.TILE))
	var rise: float = {
		&"post_box": HamletArt.size("post_box").y - MapView.TILE,
		&"bench": HamletArt.size("bench").y - MapView.TILE,
		&"signpost": HamletArt.size("signpost").y - MapView.TILE,
	}.get(kind, 0.0)
	var rect := _pixels(Rect2i(cell, Vector2i.ONE)).grow_side(SIDE_TOP, maxf(rise, 0.0))
	# A house's door stands taller than its cell (HouseArt): all of it, so the
	# cap clears it.
	for house in world.view.homes:
		if house["door"] == cell:
			return rect.merge(HouseArt.door_of(house))
	return rect


## Where the prompt `size` big stands so it never hides what it's for
## (PIX-338): over the faced `cell`'s column, its foot PROMPT_CLEAR pixels
## above the top of `target`, the pixels what E meets is drawn in. Facing
## down (`below`), the hero stands right there (PIX-465: it covered them
## whole), so its head is PROMPT_CLEAR under the target's foot instead.
static func prompt_spot(target: Rect2, cell: Vector2i, size: Vector2, below := false) -> Vector2:
	var y := target.end.y + PROMPT_CLEAR if below else target.position.y - PROMPT_CLEAR - size.y
	return Vector2(cell.x * MapView.TILE + roundf((MapView.TILE - size.x) / 2.0), y)


## Where the prompt `size` big stands for a villager drawn in `figure`
## (PIX-515): over their head, PROMPT_CLEAR off, in their mark's place
## (Npc.prompted; over their cell it covered their head). With the hero in
## the cell `above` them the hero has that place, and under their feet the
## plate belonged to the ground (Sela's; Bram's on the fence behind him):
## it stands at their side, head high. Never on the `hero` drawn there
## (PIX-590: Bram, a step from the cell under the hero's and still drawn
## beside them, had the plate at his side, over the hero whole): the other
## of the two places then. Their side is the west one when something stands
## east of them (PIX-639: by a wayside pedlar's handcart, it read as « press
## E on the cart »).
static func folk_spot(figure: Rect2, size: Vector2, above: bool, hero := Rect2(), west := false) -> Vector2:
	var side := Vector2(figure.position.x - PROMPT_CLEAR - size.x if west else figure.end.x + PROMPT_CLEAR, figure.position.y).round()
	var over := Vector2(figure.get_center().x - size.x / 2.0, figure.position.y - PROMPT_CLEAR - size.y).round()
	var first := side if above else over
	# A pixel round it for its bob.
	if hero.has_area() and Rect2(first, size).grow(1.0).intersects(hero):
		return over if above else side
	return first


## The villager E's plate stands on, or none: their mark waits meanwhile
## (the report's prompt= names them).
var capped: Npc


func _prompt_on(who: Variant) -> void:
	if is_instance_valid(capped) and capped != who:
		capped.prompted = false
	capped = who
	if who != null:
		(who as Npc).prompted = true


## Where the well's prompt stands (PIX-505): Shade's well wears it in the
## middle of its roof, the cells of `target` above its rim, from every side
## (over it stood three cells from a hero below, and under it, facing down,
## on bare ground two cells from the hero); a well of one cell as anything
## else (prompt_spot).
static func well_spot(target: Rect2, cell: Vector2i, size: Vector2, below := false) -> Vector2:
	if target.size.y <= MapView.TILE:
		return prompt_spot(target, cell, size, below)
	return (Vector2(target.get_center().x, target.position.y + (target.size.y - MapView.TILE) / 2.0) - size / 2.0).round()


static func _pixels(cells: Rect2i) -> Rect2:
	return Rect2(Vector2(cells.position * MapView.TILE), Vector2(cells.size * MapView.TILE))


## The prompt over `target` (prompt_spot); the key read fresh (it may have
## been rebound).
func _show_prompt(target: Rect2, cell: Vector2i, well := false) -> void:
	_fresh_key()
	var below: bool = cell.y > world.player_cell.y
	var spot := well_spot(target, cell, prompt_label.size, below) if well else prompt_spot(target, cell, prompt_label.size, below)
	# Under the target, at a map's south edge, is under the HUD's words; over
	# it, behind a door's plate (PIX-692: a signpost's hid it whole, and over
	# its sign the house door's would). At its side then, away from a villager
	# at the hero's right.
	if world.hud != null and (under_words(spot, prompt_label.size, world.hud.words_top_in_world()) if below else world.hud.behind_plate(Rect2(spot, prompt_label.size))):
		spot = side_spot(target, prompt_label.size, world.folk.beside().get("side") == Vector2i.RIGHT)
	_show_at(spot)


## Whether the prompt `size` big at `spot` would stand in the HUD's words,
## which begin at `top` in the world (PIX-590: at Saltmere's jetty head,
## the camera held at the map's south edge, the fishing spot's cap stood
## behind the Next line, only its rim showing): its foot, a pixel lower as
## it bobs, under their top.
static func under_words(spot: Vector2, size: Vector2, top: float) -> bool:
	return spot.y + size.y + 1.0 > top


## Where the prompt stands then: at the side of `target`, PROMPT_CLEAR off,
## half way up it, as it stands by a villager the hero is above (folk_spot);
## the east side, or the `west` one (PIX-692: east, it stood on Ana's mark).
static func side_spot(target: Rect2, size: Vector2, west := false) -> Vector2:
	var x := target.position.x - PROMPT_CLEAR - size.x if west else target.end.x + PROMPT_CLEAR
	return Vector2(x, target.get_center().y - size.y / 2.0).round()


func _fresh_key() -> void:
	if prompt_label is Keycap and not prompt_label.visible:
		(prompt_label as Keycap).show_key(_interact_key())
		prompt_label.reset_size()


## The prompt at `spot`, bobbing a pixel. It waits while anything rises
## through where it stands (PIX-465: a catch read "Sm[E] Pike").
func _show_at(spot: Vector2) -> void:
	var bob := roundf(sin(GameClock.msec() / 260.0)) if not GameState.settings.reduce_motion else 0.0
	prompt_label.position = spot + Vector2(0, bob)
	# Every place the bob takes it (a pixel up or down), so the bob doesn't
	# blink it in and out while a word stops at its edge.
	var stands := Rect2(spot, prompt_label.size).grow(1.0)
	prompt_label.visible = not world.fx.shown().any(func(word: Rect2) -> bool: return word.intersects(stands))


## The ledgers lying open on a desk (PIX-338), by what E opens there: the
## village's on its table in the hall ("hall"), and Mirelle's on her
## counting table by it once she's settled ("bank"); their cells.
func _ledgers() -> Dictionary:
	if world.map.id == "town_hall":
		return {"hall": RoomArt.placed(world.map.id + world.map.variant, "desk")}
	if world.map.id == "town" and GameState.holdings.is_settled("settler_mirelle"):
		return {"bank": Town.bank_desk()}
	return {}


## On the Night of Ash the rebuilding isn't begun, or spoken of: the dawn
## decides it (PIX-510). True that night, the night's line said.
func _not_tonight() -> bool:
	if GameState.progression.prologue == Prologue.DONE:
		return false
	world.messages.flash(Prologue.later_line())
	return true


## Which ledger E meets facing `cell`, "" for none.
func _ledger_at(cell: Vector2i) -> String:
	var ledgers := _ledgers()
	for kind: String in ledgers:
		if (ledgers[kind] as Rect2i).has_point(cell):
			return kind
	return ""


func _interact_key() -> String:
	return Controls.key_label(Controls.key_for("interact", GameState.settings.bindings))
