class_name Things
extends Node
## areas: town rooms trade story quest gathering
## What E takes on the cell the hero faces, told in one place: a row for each
## kind of thing the maps hold (`rows`), in the order E asks them - how it is
## found there, what E does with it, where its cap stands - and under them what
## the rows call. E (Interaction.interact), its cap (Prompt) and what counts as
## faced (`meant`) all read the rows, so they never part, and a new thing on
## the maps is one new row. A feature's things are its own (Feature.prompt_at
## and Feature.interact), asked after these.

## What the hero bends to take as E does.
const TAKEN_BY_HAND: Array[StringName] = [&"lantern", &"chest", &"find", &"patch", &"post_box", &"way_out"]

## How far they reach for it on a side they don't face, from their feet to the
## middle of its cell.
const REACH := 26.0
const NOWHERE := Bearing.NOWHERE

var interaction: Interaction
var world: World:
	get:
		return interaction.world
## The kinds of thing E takes ahead of the folk beside the hero: the first row
## found on the cell has it. A row is
## - on: whether one stands on a cell;
## - use: what E does with it there;
## - cap: the pixels E's cap stands over, an empty rect for no cap; a row
##   without one wears it over its cell as drawn (as_drawn);
## - later: it waits for morning on the Night of Ash, the rebuilding not begun
##   or spoken of: E says so, and no cap is worn;
## - wide: drawn three cells wide, and faced at either side too (`meant`).
var rows: Dictionary[StringName, Dictionary] = {
	# The Night of Bells' lanterns (its well and roofs are the water beside the
	# hero, before all of this).
	&"lantern": {
		"on": func(cell: Vector2i) -> bool: return world.night.lights(cell),
		"use": func(cell: Vector2i) -> void: world.night.interact(cell),
		"cap": _over_lantern,
	},
	&"chest": {
		"on": func(cell: Vector2i) -> bool: return _shut_at(cell).get("look", "") == "chest",
		"use": func(cell: Vector2i) -> void: open_chest(_shut_at(cell)),
		"cap": _over_hoard,
	},
	# Any other find on the ground is taken by E too, faced (Odile's
	# letter was only taken by stepping on its one cell; sixty E's along the
	# wood's edge never found it).
	&"find": {
		"on": func(cell: Vector2i) -> bool: return not _shut_at(cell).is_empty(),
		"use": collect_ground_treasure,
	},
	# A letter's answer that waits where it was written (Captain
	# Hale's order book, on his table).
	&"reading": {
		"on": func(cell: Vector2i) -> bool: return not Letters.reading_at(world.map.id, cell).is_empty(),
		"use": func(cell: Vector2i) -> void: read(Letters.reading_at(world.map.id, cell)),
		"cap": _over_reading,
	},
	# What a region dungeon's set piece says (the wreck).
	&"note": {
		"on": func(cell: Vector2i) -> bool: return world.map.notes.has(cell),
		"use": func(cell: Vector2i) -> void: world.messages.flash(String(world.map.notes[cell])),
	},
	&"house_door": {
		"on": func(cell: Vector2i) -> bool: return world.map.id == "town" and cell == GameState.household.door(),
		"use": _house_door,
		"later": true,
	},
	&"fixture": {
		"on": func(cell: Vector2i) -> bool: return RoomArt.at_home(world.map.id) and _tile_in_hand(cell) in Household.FIXTURES and not _served_over(cell),
		"use": _house_interact,
	},
	&"inn_bed": {
		"on": func(cell: Vector2i) -> bool: return world.map.id == "town_inn" and _tile_in_hand(cell) == "bed",
		"use": func(cell: Vector2i) -> void: ask_night(Text.t("The bed"), cell),
	},
	&"station": {
		"on": func(cell: Vector2i) -> bool: return _station_at(cell) != "",
		"use": _station,
	},
	# A stair down is walked onto, or E takes it; a boss's way out is E's alone.
	&"down": {
		"on": func(cell: Vector2i) -> bool: return Ways.goes_down(world.map, cell),
		"use": _take_stair,
	},
	&"way_out": {
		"on": func(cell: Vector2i) -> bool: return Depths.risen_at(world.map, cell),
		"use": _take_stair,
	},
	&"project_board": {
		"on": func(cell: Vector2i) -> bool: return world.map.id == "town" and cell == Town.project_board(),
		"use": _open_projects,
		"later": true,
		"wide": true,
	},
	# The bounties on the named monsters.
	&"bounty_board": {
		# With nothing on it, whoever stands by it has E (it took Hilda's).
		"on": func(cell: Vector2i) -> bool: return world.map.id == "town" and cell == Town.bounty_board() \
			and (world.folk.beside().is_empty() or not Hunts.notices(GameState.questing.board_floors(), GameState.progression.hunted).is_empty()),
		"use": func(_cell: Vector2i) -> void: world.add_child(preload("res://scripts/bounty_screen.gd").new()),
		"later": true,
		"wide": true,
	},
	# The ledgers lying open on their tables.
	&"ledger": {
		"on": func(cell: Vector2i) -> bool: return _ledger_at(cell) != "",
		"use": _open_ledger,
		"cap": _over_ledger,
		"later": true,
	},
	# Once Maren's first letter is delivered, the square's post box
	# and a waystation's hold the day's post.
	&"post_box": {
		"on": func(cell: Vector2i) -> bool: return _post_box_at(cell) and GameState.posting.is_open(),
		"use": _take_post,
		"cap": as_drawn.bind("post_box"),
	},
	# On a post road a waystation's bench mends, and a signpost says its name.
	&"bench": {
		"on": func(cell: Vector2i) -> bool: return Routes.station_with("bench", world.map.id, cell, GameState.settlement) != "",
		"use": _rest,
		"cap": as_drawn.bind("bench"),
	},
	&"signpost": {
		"on": func(cell: Vector2i) -> bool: return Routes.signpost_at(world.map.id, cell, GameState.post) != "",
		"use": _read_signpost,
		"cap": as_drawn.bind("signpost"),
	},
	# A gate the story keeps shut says again what opens it.
	&"gate": {
		"on": func(cell: Vector2i) -> bool: return not _gate_at(cell).is_empty(),
		"use": func(cell: Vector2i) -> void: interaction.say_gate(_gate_at(cell)),
	},
	# A wild patch faced is picked as one walked onto is (a newcomer
	# pressed E six times at the reed the arrow led to).
	&"patch": {
		"on": _patch_ready,
		"use": gather_at.bind(WorldFx.OVER_THING),
	},
}


## What E takes facing `cell` ahead of the folk beside, or &"" for nothing of
## the core's.
func takes(cell: Vector2i) -> StringName:
	# With both hands full (KingsCount), nothing: his hoard's words took E
	# where his things go back. Nor what a tale has the hero look at just now
	# (features/tales/), nor what four children may be behind: the well, a board, a
	# door are themselves again after. Nor by a banner that glows tonight (Muster).
	if (world.night.muster != null and world.night.muster.at_hand() != null) or world.player.carrying != null or Tales.looked_at(world.map.id, cell, GameState) != "" or HideAndSeek.looks_behind(cell):
		return &""
	for kind in rows:
		if rows[kind]["on"].call(cell):
			return kind
	return &""


## Whether somebody behind the table on `cell` is spoken to over it: they come
## before what lies on it (the castle's cook at work).
func _served_over(cell: Vector2i) -> bool:
	return is_inside_tree() and get_tree().get_nodes_in_group("npcs").any(func(villager: Npc) -> bool: return not villager.away and cell in Crowd.reached_on(villager.data))


## The cell of what lies at the hero's hand on another side than they face (a
## chest was opened from in front of it alone), or NOWHERE.
func at_hand() -> Vector2i:
	if world.player.carrying != null:
		return NOWHERE
	return near(func(cell: Vector2i) -> bool: return TAKEN_BY_HAND.any(func(kind: StringName) -> bool: return rows[kind]["on"].call(cell)))


## The nearest cell within REACH of the hero that `holds` something, or
## NOWHERE; never past the corner of two walls.
func near(holds: Callable) -> Vector2i:
	var here := world.player_cell
	var found := NOWHERE
	var least := REACH
	for y in range(-1, 2):
		for x in range(-1, 2):
			var off := world.player.position.distance_to(MapView.center(here + Vector2i(x, y)))
			if off < least and (x == 0 or y == 0 or world.map.is_walkable(here + Vector2i(x, 0)) or world.map.is_walkable(here + Vector2i(0, y))) and holds.call(here + Vector2i(x, y)):
				least = off
				found = here + Vector2i(x, y)
	return found


## E on the `kind` of thing on `cell`.
func use(kind: StringName, cell: Vector2i) -> void:
	if not (rows[kind].has("later") and _not_tonight()):
		if kind in TAKEN_BY_HAND:
			world.player.drawing.reach()
		rows[kind]["use"].call(cell)


## The pixels E's cap stands over for the `kind` of thing on `cell`, an empty rect for no cap.
func cap_over(kind: StringName, cell: Vector2i) -> Rect2:
	if rows[kind].has("later") and GameState.progression.prologue != Prologue.DONE:
		return Rect2()
	return rows[kind].get("cap", as_drawn).call(cell)


## The cell of the thing meant by facing `cell`: its own, or the middle of one
## drawn three cells wide (`wide`) faced at either side (E answered under the
## middle alone), with the hero up against one of its posts, or hiding them,
## who stand behind it in its own cell (the hint said E, and E did nothing),
## unless what stands there answers for itself: the post box, by the bounty
## board, the first of the morning's loads (E opened the board), or somebody
## (Vex on the first morning, a step from the works' board at the hero's back).
func meant(cell: Vector2i) -> Vector2i:
	for kind in rows:
		if rows[kind].has("wide"):
			for by: Vector2i in [cell + Vector2i.LEFT, cell + Vector2i.RIGHT, world.player_cell, world.player_cell + Vector2i.LEFT, world.player_cell + Vector2i.RIGHT]:
				if rows[kind]["on"].call(by) and takes(cell) == &"" and LoadsLayer.at(world.view, cell).get("what", "brought") == "brought" and not _somebody_on(cell):
					return by
	return cell


func _somebody_on(cell: Vector2i) -> bool:
	return is_inside_tree() and get_tree().get_nodes_in_group("npcs").any(func(villager: Npc) -> bool: return not villager.away and villager.cell == cell)


## On the Night of Ash the rebuilding isn't begun, or spoken of: the dawn
## decides it. True that night, the night's line said.
func _not_tonight() -> bool:
	if GameState.progression.prologue == Prologue.DONE:
		return false
	world.messages.flash(Prologue.later_line())
	return true


# ---- Where the cap stands -------------------------------------------------------

## A lantern's post and flame (by its cell, faced from above, the cap hung
## 8 px under the post's foot), and no cap once it's lit.
func _over_lantern(cell: Vector2i) -> Rect2:
	if world.night.is_lit(cell):
		return Rect2()
	return Rect2(MapView.center(cell) + Night.LANTERN_DRAWN.position, Night.LANTERN_DRAWN.size)


## A boss stands before its hoard: the cap sat on the boss all through the fight.
func _over_hoard(cell: Vector2i) -> Rect2:
	return Rect2() if world.hud.boss_bar.following() else as_drawn(cell)


## The book drawn on its table, else all a reading is read from: a wall's
## tally marks.
func _over_reading(cell: Vector2i) -> Rect2:
	var read_from := Letters.reading_rect(Letters.reading_at(world.map.id, cell))
	var book: Rect2 = world.view.drawn_in(read_from)
	return book if book.has_area() else Prompt.pixels(read_from)


## A ledger's desk: the hall's by its drawing, Mirelle's in town with her at
## its head, the cap over her as when she's spoken to.
func _over_ledger(cell: Vector2i) -> Rect2:
	var desk: Rect2i = _ledgers()[_ledger_at(cell)]
	var drawn: Rect2 = world.view.drawn_in(desk)
	return drawn if drawn.has_area() else Prompt.pixels(desk.grow_side(SIDE_TOP, 1))


## `cell` with the furniture over the cells above it (a forge's chimney, a
## bed's head), or as tall as its `art` out of doors (HamletArt: a post box, a
## waystation's bench, a signpost).
func as_drawn(cell: Vector2i, art := "") -> Rect2:
	# A room's furniture stands taller than its cell: all of it, but never
	# past the wall's own top, where the prompt would leave the room.
	var stands: Rect2 = world.view.drawn_in(Rect2i(cell, Vector2i.ONE))
	if stands.has_area():
		return stands.grow_side(SIDE_TOP, minf(0.0, stands.position.y - MapView.TILE))
	var rise: float = HamletArt.size(art).y - MapView.TILE if art != "" else 0.0
	var rect := Prompt.pixels(Rect2i(cell, Vector2i.ONE)).grow_side(SIDE_TOP, maxf(rise, 0.0))
	# A house's door stands taller than its cell (HouseArt): all of it, so the
	# cap clears it.
	for house in world.view.homes:
		if house["door"] == cell:
			return rect.merge(HouseArt.door_of(house))
	return rect


# ---- Chests, finds and patches --------------------------------------------------

## The chest or find lying shut on `cell`, or {}.
func _shut_at(cell: Vector2i) -> Dictionary:
	for chest: Dictionary in Interactables.chests_on(world.map.id):
		if int(chest["x"]) == cell.x and int(chest["y"]) == cell.y and Interactables.lies_out(chest, GameState.progression.quests):
			return {} if GameState.spoils.is_opened(chest) else chest
	return {}


## A shut chest opened, its find and what it says shown; public for the
## features that stand a chest of their own (camp_stashes).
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
	ChestsLayer.spring_open(sprite)
	Sound.play("chest_open")
	# What it held rises out of it.
	world.fx.show_find(result["gains"], MapView.center(Vector2i(int(chest["x"]), int(chest["y"]))), WorldFx.OVER_THING, true)


## What a find says as it's opened, or why it stays shut: only while the
## pack is still too heavy for it (Messages.flash's `holds`).
func _say_of(chest: Dictionary, result: Dictionary) -> void:
	if result["opened"]:
		world.messages.flash(result["message"])
	else:
		world.messages.flash(result["message"], func() -> bool: return not GameState.spoils.is_opened(chest) and GameState.spoils.too_heavy(chest))


## Treasure underfoot (a glint on the road, herbs): picked up, and what it
## was rises over the hero.
func collect_ground_treasure(cell: Vector2i, over := WorldFx.OVER_HERO) -> void:
	var chest := _shut_at(cell)
	if chest.is_empty() or chest["look"] == "chest":
		return
	var result := GameState.spoils.open_chest(chest)
	_say_of(chest, result)
	if result["opened"]:
		# Picked up as a gathered find is.
		Sound.play("pickup")
		if world.view.chest_sprites.has(chest["id"]):
			world.view.chest_sprites[chest["id"]].queue_free()
		world.view.chest_sprites.erase(chest["id"])
		world.fx.show_find(result["gains"], MapView.center(cell), over)


## Whether a patch ready to pick today grows on `cell`.
func _patch_ready(cell: Vector2i) -> bool:
	var patch: Dictionary = world.view.patches.get(cell, {})
	return not patch.is_empty() and Gathering.is_ready(GameState.world, patch["id"])


## A patch underfoot is picked; what it gave rises over the hero
## standing in it, or `over` the patch picked from beside it.
func gather_at(cell: Vector2i, over := WorldFx.OVER_HERO) -> void:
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


# ---- What is read ---------------------------------------------------------------

## A letter's answer read where it was written (chapter 4: Captain
## Hale's order book, the last page he wrote). Shut until its letter is
## delivered; the first time, its page in a conversation, kept in the story
## ledger as it closes, read to its end (a main quest step: Esc on
## its first line kept it read); a short word after.
func read(reading: Dictionary) -> void:
	var lines := Letters.reading_lines(reading, GameState.progression, Routes.lamps(GameState.settlement).size())
	if not Letters.reads_now(reading, GameState.progression):
		world.messages.flash(String(lines[0]))
		return
	var scene_id := String(reading["sceneId"])
	interaction.talks.once_heard(GameState.mark_seen.bind(scene_id))
	var box := preload("res://scripts/dialogue_box.gd").new()
	box.npc = {"id": scene_id, "name": String(reading["name"]), "lines": lines}
	world.add_child(box)
	Sound.play("letter_read")


## A signpost says its fork's name, and what lies that way.
func _read_signpost(cell: Vector2i) -> void:
	var signpost := Routes.signpost_at(world.map.id, cell, GameState.post)
	world.messages.flash("%s. %s." % [Routes.fork_name(signpost, GameState.post), Routes.fork_about(signpost, GameState.post)])


# ---- The house, the inn and the stations ----------------------------------------

## The house's door: its cinders, the way in, or the deed to buy.
func _house_door(cell: Vector2i) -> void:
	if Town.ashes_tent(Town.done_projects(GameState.settlement)).x >= 0:
		world.messages.flash("Only cinders where the house stood. The board on the square can change that.")
	elif GameState.household.owns_house():
		world.departure.enter_house()
	elif GameState.pack.gold >= Town.deed_cost() and not _asked_twice("deed"):
		# A big buy asks first.
		world.messages.flash(Controls.say(Text.sum(Text.t("The deed costs %d gold. Press {key:interact} again to sign it."), Town.deed_cost())))
	else:
		world.messages.flash(GameState.household.buy_house())
		if GameState.household.owns_house():
			SignsLayer.sold(world.view, cell)


## The house's fixtures.
func _house_interact(cell: Vector2i) -> void:
	# Your own bed: a sleep, till when they say.
	if _tile_in_hand(cell) == "bed":
		_ask_when(cell)
		return
	if _tile_in_hand(cell) == "hearth" and Cooking.taught(GameState):
		PanScreen.at_fire(world, false)
		return
	# The workbench is a big buy: it asks first.
	var cost := Town.workbench_cost()
	if _tile_in_hand(cell) == "shelf" and not GameState.settlement.house.get("workbench", false) \
			and GameState.pack.gold >= cost and not _asked_twice("workbench"):
		world.messages.flash(Controls.say(Text.t("A workbench for this shelf: %d gold. What you made well once, you can make again here. Press {key:interact} again to buy it.") % cost))
		return
	var result := GameState.household.house_interact(cell, _tile_in_hand(cell))
	if result.has("text"):
		world.messages.flash(result["text"])
	if result.get("panel", "") == "workbench":
		world.screens.open_bench(BenchScreen.at_home_trades())
	elif result.has("panel"):
		var screen := preload("res://scripts/home_screen.gd").new()
		screen.mode = result["panel"]
		world.add_child(screen)


## A big buy asked twice: true when this is the second E on the
## same thing within a few seconds, else it remembers this one.
var _asked := {}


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


## What the hero's hands meet on a cell: the furniture drawn over it (a
## bed's foot is the bed: E rests there, nothing can be set on it), else the
## web's tile.
func _tile_in_hand(cell: Vector2i) -> String:
	return world.view.room.get("over", {}).get(cell, world.map.tile_at(cell))


## Their own bed asks one thing, when to be woken; but on the morning the
## village comes for them, which wakes them itself.
func _ask_when(cell: Vector2i) -> void:
	var sleep := func(until: int) -> void:
		world.crossing.sleep_through(func() -> String: return GameState.household.house_interact(cell, "bed", until)["text"], cell, Callable(), until)
	if Crowning.lives_in_castle(GameState.settlement) and not GameState.has_seen(Crowning.CROWNED):
		sleep.call(0)
		return
	var box := preload("res://scripts/dialogue_box.gd").new()
	box.npc = {"id": "own_bed", "name": Text.t("Your bed"), "lines": [Text.t("When would you like to wake?")]}
	box.choices = _wakes()
	box.on_choice = func(index: int) -> void: sleep.call(Upkeep.WAKES[index])
	world.add_child(box)


## When a bed can wake the hero (Upkeep.WAKES), as its answers say it.
static func _wakes() -> Array:
	return [Text.t("Sleep till morning"), Text.t("Sleep till noon"), Text.t("Sleep till evening"), Text.t("Sleep till nightfall")]


## A night's price, asked before it is taken (one E took the
## gold, where the deed asks), at an inn bed or Sela's tent, named
## `where`: a question with no face, as the stairs down ask, its answers
## sleeping or not (tonight, or by day today), Esc leaving the gold where it
## is. Short of the price, it is said and nothing asked. A `keeper` there says
## their word of the moment on the same page, over the price. The inn rebuilt has
## beds, and one asks to be woken when one likes; a tent wakes with the sun.
func ask_night(where: String, cell: Vector2i, keeper := {}) -> void:
	var cost := GameState.upkeep.night_cost()
	if GameState.pack.gold < cost:
		_sleep_at_inn(cell)
		return
	var box := preload("res://scripts/dialogue_box.gd").new()
	var said := interaction.talks.counter_word(keeper) if not keeper.is_empty() else ""
	box.npc = {"id": "inn_bed", "name": where, "lines": [(said + "\n" if said != "" else "") + Text.t("A night here costs %d gold.") % cost]}
	var late := DayNight.is_dusk(GameState.world.steps) or DayNight.is_night(GameState.world.steps)
	var beds := GameState.holdings.project_built("the_inn")
	box.choices = (_wakes() if beds else [Text.t("Sleep")]) + [Text.t("Not tonight") if late else Text.t("Not today")]
	box.on_choice = func(index: int) -> void:
		if index < box.choices.size() - 1:
			_sleep_at_inn(cell, Upkeep.WAKES[index])
	world.add_child(box)


## A night at the inn: in the bed on `cell`, or in Sela's tent before it's
## rebuilt. With the coin, the night passes and Morvax may speak in a dream;
## without it, Sela says the price.
func _sleep_at_inn(cell: Vector2i, until := 0) -> void:
	if GameState.pack.gold < GameState.upkeep.night_cost():
		world.messages.flash(GameState.upkeep.rest_at_inn())
		return
	world.crossing.sleep_through(GameState.upkeep.rest_at_inn.bind(until), cell, world.stage.dream, until)


## A station faced: a forge or an anvil is its trade's bench; the cauldron,
## from close by, where one tries (BrewScreen); the inn's
## hearth, a pan for whoever Sela has shown.
func _station(cell: Vector2i) -> void:
	var job := _station_at(cell)
	if job == "hearth":
		if Cooking.taught(GameState):
			PanScreen.at_fire(world, false)
		else:
			world.messages.flash(Text.t("Sela's stew simmers over the fire. She'd show you how, if you asked her."))
	elif job == "alchemy":
		if not interaction.talks.shut(GameState.trade.active_shop()):
			world.screens.open_brew()
	else:
		world.screens.open_bench([job])


## What a cell is to E as a station: its trade ("smithing", "alchemy"),
## "hearth" for the inn's, else "". Read through the furniture drawn over
## it, so the forge's right half is the forge too.
func _station_at(cell: Vector2i) -> String:
	var tile := _tile_in_hand(cell)
	if world.map.id == "town_inn" and tile == "hearth":
		return "hearth"
	return Economy.station_job(world.map.id, tile)


## E on a stair: down it, or out by the one risen where a boss fell. Not while
## a boss hunts them.
func _take_stair(cell: Vector2i) -> void:
	var boss := world.foes.boss_hunting()
	if boss != null:
		world.departure.say_barred(boss)
	else:
		world.departure.take(cell)


# ---- The square and the roads ---------------------------------------------------

## The village's ledger; what it built, the town shows off as it
## closes.
func _open_projects(_cell: Vector2i) -> void:
	var ledger := preload("res://scripts/town_hall_screen.gd").new()
	ledger.tree_exited.connect(world.stage.after_board)
	world.hud.hints.hint_learnt("board")
	world.add_child(ledger)


## The ledgers lying open on a desk, by what E opens there: the
## village's on its table in the hall ("hall"), and Mirelle's on her
## counting table by it once she's settled, then on her counter ("bank");
## their cells.
func _ledgers() -> Dictionary:
	if world.map.id == "town_hall":
		return {"hall": RoomArt.placed(world.map.id + world.map.variant, "desk")}
	if world.map.id == Town.BANK:
		return {"bank": RoomArt.placed(Town.BANK, "counter_bank")}
	if world.map.id == "town" and GameState.holdings.bank_at_table():
		return {"bank": Town.bank_desk()}
	return {}


## Which ledger E meets facing `cell`, "" for none: over the counter from Mirelle it is
## her they speak to, and she opens it herself when she has no other word for them (Talks.meet).
func _ledger_at(cell: Vector2i) -> String:
	if _served_over(cell):
		return ""
	var ledgers := _ledgers()
	for kind: String in ledgers:
		if (ledgers[kind] as Rect2i).has_point(cell):
			return kind
	return ""


## The village's in the hall opens as the mayor's word does, Mirelle's her bank.
func _open_ledger(cell: Vector2i) -> void:
	if _ledger_at(cell) == "hall":
		world.add_child(preload("res://scripts/town_hall_screen.gd").new())
	else:
		open_bank()


## Mirelle's bank, from her table, her counter or a word with her: a wing paid for goes up as
## it closes.
func open_bank() -> void:
	var bank := preload("res://scripts/bank_screen.gd").new()
	bank.tree_exited.connect(world.stage.after_bank.bind(BankScreen.laid(world.map.id)))
	world.add_child(bank)
	world.hud.hint("bank")


## Whether a post box stands on `cell`: the square's, or a waystation's.
func _post_box_at(cell: Vector2i) -> bool:
	return (world.map.id == Post.box_map() and cell == Post.box_cell()) or Routes.station_with("box", world.map.id, cell, GameState.settlement) != ""


## The day's post out of the box on the square, its line said,
## the box drawn empty.
func _take_post(_cell: Vector2i) -> void:
	var said := GameState.posting.take_bag()
	if said == "":
		return
	Sound.play("post_taken")
	world.messages.flash(said)
	PatchesLayer.show_post_box(world.view)


func _rest(_cell: Vector2i) -> void:
	Sound.play("bench_rest")
	world.messages.flash(GameState.upkeep.rest_on_bench())


## The shut gate on `cell` of this visit, or {}.
func _gate_at(cell: Vector2i) -> Dictionary:
	for gate: Dictionary in world.view.gates:
		if cell in Gates.cells_of(gate):
			return gate
	return {}
