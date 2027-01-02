extends RefCounted
## areas: all
## The harness's story steps (PIX-357): story scenes, the Night of Bells,
## quests, the Post, conversations, the town's tours, the ending.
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


## `--story <id>`: a story scene from assets/data/story.json, over the world.
func step_story() -> void:
	world.stage.play_story(flags.value("--story"))
	# `credits` (PIX-253 step 10): the scene moved on to its credits'
	# roll, before it begins to play.
	if flags.has("credits"):
		for node in world.get_children():
			if node is Cutscene:
				(node as Cutscene).from_kind = "credits"
	await h.get_tree().create_timer(0.3).timeout


## `--bells N` (PIX-253 step 9): the Night of Bells, begun as the hero
## came home, moved on to beat N.
func step_bells() -> void:
	# Nothing bites the throwaway hero tonight unless `hurt` says so.
	world.player.health.invulnerable = not flags.has("hurt")
	world.night.jump_to(int(flags.value("--bells")))
	# What the beats skipped said isn't the shot's to show.
	world.messages.clear()
	await h.get_tree().create_timer(0.3).timeout


func step_light() -> void:
	world.night.light_all()
	await h.get_tree().create_timer(0.3).timeout


func step_douse() -> void:
	# On the Night of Ash, the first ruin's fire put out as a bucket does
	# (world_interaction's _carry_water), and left to burn down and free its
	# flames: the fire stays in the view's list, as it does at the real dawn.
	if GameState.progression.prologue != Prologue.DONE:
		CampsLayer.douse_ruin(world.view, 0, 1.2, MapView.center(Town.ruins([])[0]["door"] + Vector2i.UP))
		await h.get_tree().create_timer(1.6).timeout
		return
	world.night.douse_all()
	await h.get_tree().create_timer(0.3).timeout


func step_daybreak() -> void:
	# The dawn clock run out: Fafnyr stands down, and after a breath the
	# dawn's scene opens over the square.
	world.night.daybreak()
	await h.get_tree().create_timer(2.2).timeout


func step_quest() -> void:
	# A conversation with the elder closes: a new hero's first is her
	# tin, its letters and her quest taken (PIX-253).
	GameState.questing.finish_dialogue("elder")
	await h.get_tree().create_timer(0.3).timeout


func step_brew() -> void:
	# A First Brew (PIX-231): a potion brewed before Vex's quest is taken;
	# then a word with her takes it, and another hands it in. Where she
	# stands now (PIX-283): in her room, brewed at its cauldron, or on the
	# square while her house is rubble, brewed at her stall's counter. The
	# words are had as a hero has them, facing her, so a Vex who isn't
	# there gives nothing.
	GameState.pack.add_item("forest_herb")
	GameState.pack.add_item("marsh_reed")
	var vex: Node = h.villager("alchemist_vex")
	if vex != null and world.map.id == "town":
		GameState.trade.stall_shop = Economy.station_shop("alchemy")
	GameState.trade.craft("brew_potion_hp", Afternoons.GOOD)
	GameState.trade.stall_shop = ""
	if vex != null:
		await _word_with(vex)
		await _word_with(vex)
	await h.get_tree().create_timer(0.3).timeout


func step_post() -> void:
	await _post(flags.value("--post"))


## `newcomer` (PIX-592): chapter 1 as a new hero plays it, from the dawn to
## the second quest outside the village handed in, nothing given and every
## foe free to bite. Maren's tin, Sela's slimes taken, three slimes felled
## in the fields and handed in, Vex's first brew taken, then the Reach
## again: the reed the arrow leads to walked up to and picked with E, a
## herb the same, the potion brewed at her stall and handed in. The report's
## newcomer= says how far it got, what the hero was at the reed and the
## highest level of the foes in sight of it there.
func step_newcomer() -> void:
	var did: PackedStringArray = []
	GameState.questing.finish_dialogue("elder")
	await _word_with(h.villager("innkeeper"))
	await world.go(world.load_map("overworld"), world.load_map("overworld").spawn, Passage.CUT)
	if await _fell("slime", "slime_trouble"):
		did.append("slimes hp%d/%d" % [GameState.hero.hp, int(GameState.hero.stats["maxHp"])])
		await world.go(world.load_map("town"), world.load_map("town").spawn, Passage.CUT)
		await _word_with(h.villager("innkeeper"))
		await _word_with(h.villager("alchemist_vex"))
		await world.go(world.load_map("overworld"), world.load_map("overworld").spawn, Passage.CUT)
		world.hud.next.look_again()
		# The reed is the one the arrow stands on, today's nearest.
		var led: Vector2i = world.hud.next.bearing["cell"] if world.hud.next.bearing.get("gather", "") == "marsh_reed" else Bearing.NOWHERE
		if await _pick(led):
			# What stands in sight of the hero picking it: its highest level.
			var near := 0
			for mob: Enemy in h.get_tree().get_nodes_in_group("mobs"):
				if not mob.dying and mob.position.distance_to(world.player.position) <= Packs.tiles("wanderTiles") + Packs.tiles("noticeTiles"):
					near = maxi(near, Bestiary.level_of(mob.fighter))
			did.append("reed %d,%d lv%d hp%d/%d foes lv%d" % [led.x, led.y, GameState.hero.level, GameState.hero.hp, int(GameState.hero.stats["maxHp"]), near])
			if await _pick(Gathering.nearest_ready(world.view.patches, "forest_herb", GameState.world, world.player_cell)["cell"]):
				did.append("herb")
				await world.go(world.load_map("town"), world.load_map("town").spawn, Passage.CUT)
				GameState.trade.stall_shop = Economy.station_shop("alchemy")
				GameState.trade.craft("brew_potion_hp", Afternoons.GOOD)
				GameState.trade.stall_shop = ""
				await _word_with(h.villager("alchemist_vex"))
	for quest_id: String in ["slime_trouble", "herbs_for_vex"]:
		if GameState.progression.quests.get(quest_id, {}).get("done", false):
			did.append(quest_id)
	if world.player.dead:
		did.append("fell")
	report.note("newcomer", " ".join(did))


## The hero walks cell by cell to `cell` over the map's open ground, as held
## keys would, whatever hunts them; false when they fell or no way led there.
func _walk_to(cell: Vector2i) -> bool:
	var grid := Packs.route_grid(world.map, Rect2i(Vector2i.ZERO, world.map.size))
	# Round the folk standing on the way, and the row their head rises into,
	# as a player goes (PIX-690: from the reeds in the marsh's east, the way
	# to the herbs ran through Wren).
	for villager: Npc in h.get_tree().get_nodes_in_group("npcs"):
		for at: Vector2i in [villager.cell, villager.cell + Vector2i.UP]:
			if not villager.away and grid.is_in_boundsv(at):
				grid.set_point_solid(at)
	for step: Vector2i in Packs.route(grid, world.player_cell, cell):
		var since := GameClock.seconds()
		while world.player.position.distance_to(MapView.center(step)) > 2.0:
			if world.player.dead or GameClock.seconds() - since > 3.0:
				world.player.scripted_dir = Vector2.ZERO
				return false
			world.player.scripted_dir = world.player.position.direction_to(MapView.center(step))
			await h.get_tree().physics_frame
	world.player.scripted_dir = Vector2.ZERO
	return world.player_cell == cell


## The patch on `cell` walked up to from the hero's side, faced and picked
## with E, never stepped on; whether the pack has more of it for that.
func _pick(cell: Vector2i) -> bool:
	var patch: Dictionary = world.view.patches.get(cell, {})
	if patch.is_empty():
		return false
	var sides: Array = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].map(func(side: Vector2i) -> Vector2i: return cell + side)
	sides.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return (a - world.player_cell).length_squared() < (b - world.player_cell).length_squared())
	var had := Catalog.held(GameState.pack.items, patch["item"])
	# Again from where they stand if a villager out on the road walked into
	# the way since it was found (PIX-693), as a player goes round.
	for attempt in 3:
		if await _walk_to(sides[0]) or world.player.dead:
			break
	if world.player_cell != sides[0]:
		return false
	world.player.face(Vector2(cell - world.player_cell))
	await h.tap(KEY_E)
	return Catalog.held(GameState.pack.items, patch["item"]) > had


## The hero fights the map's `species` as a new player does, walking up to
## the nearest and swinging, until `quest_id`'s count is met (true) or they
## fall or two minutes pass.
func _fell(species: String, quest_id: String) -> bool:
	var since := GameClock.seconds()
	var quest := Quests.by_id(quest_id)
	while not world.player.dead and GameClock.seconds() - since < 120.0:
		if int(GameState.progression.quests.get(quest_id, {}).get("progress", 0)) >= int(quest["objective"]["count"]):
			world.player.scripted_dir = Vector2.ZERO
			return true
		var hero: Vector2 = world.player.position
		var foes := h.get_tree().get_nodes_in_group("mobs").filter(func(mob: Enemy) -> bool: return not mob.dying and mob.fighter["id"] == species)
		if foes.is_empty():
			break
		foes.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.position.distance_to(hero) < b.position.distance_to(hero))
		var foe: Enemy = foes[0]
		if foe.position.distance_to(hero) > MapView.TILE * 1.25:
			world.player.scripted_dir = hero.direction_to(foe.position)
			await h.get_tree().physics_frame
			continue
		world.player.scripted_dir = Vector2.ZERO
		world.player.face(foe.position - hero)
		world.player.swing.attack()
		await h.get_tree().create_timer(0.45).timeout
	world.player.scripted_dir = Vector2.ZERO
	return false


func step_ready() -> void:
	# A quest accepted and its goal met (PIX-192): `--ready fenwick_locket`.
	var quest := Quests.by_id(flags.value("--ready"))
	var objective: Dictionary = quest["objective"]
	GameState.progression.quests[quest["id"]] = {"progress": int(objective["count"]), "done": false}
	# What's carried, in the pack: goods for a delivery, one of Maren's
	# letters for its recipient (PIX-253).
	if objective["kind"] in ["deliver", "deliverTo"]:
		GameState.pack.add_item(objective["itemId"], int(objective["count"]))


func step_talk_to() -> void:
	# A conversation with one villager by id, wherever they stand.
	var npc := Npcs.by_id(flags.value("--talk-to"), GameState.settlement.settlers)
	if npc.is_empty():
		push_error("--talk-to: no villager %s (assets/data/npcs.json)" % flags.value("--talk-to"))
		return
	world.interaction.talks.talk(npc)
	await h.get_tree().create_timer(0.3).timeout
	await h.keys(flags)


func step_talk() -> void:
	await _below_first_villager()


## With `talk` too, that step has stood there.
func step_near() -> void:
	if not flags.has("talk"):
		await _below_first_villager()


func step_hunted() -> void:
	# `--hunted greymaw,cinderjaw`: named monsters already slain (PIX-156;
	# the world slays them before it draws the first map, PIX-254).
	for named_id: String in flags.list("--hunted"):
		if named_id not in GameState.progression.hunted:
			GameState.progression.hunted.append(named_id)


func step_reveal() -> void:
	# The town risen (PIX-147): pair with `--map town --town-tier 2`; the
	# lamps' stop, then the age's. With `--hunted`, the first one's
	# homecoming instead (PIX-156).
	if flags.has("--hunted"):
		var first := GameState.progression.hunted[0]
		GameState.reveals.assign(["hunt:" + first])
		# A keepsake that brings someone home (PIX-255: the Tidecaller,
		# Wenna) tours to their door instead.
		if not Hunts.named(first).has("homecoming"):
			GameState.reveals.assign(Npcs.recruits().filter(func(recruit: Dictionary) -> bool:
				return recruit.get("comesHome", {}).get("named", "") == first).map(func(recruit: Dictionary) -> String: return "settler:" + String(recruit["id"])))
	else:
		GameState.reveals.assign(["project:street_lamps", "age:2"])
	world.stage.play_reveals()
	await h.get_tree().create_timer(1.4).timeout


func step_rebuilt() -> void:
	# Back from the board with something built, the real way (PIX-238):
	# its tour over the town as it was, which changes a stop at a time,
	# with no dark. Pair with `--map town --town-tier 2 fades`.
	GameState.reveals.assign(["project:street_lamps", "age:2"])
	world.stage.after_board()
	await h.get_tree().create_timer(1.4).timeout


func step_standing() -> void:
	# A new name for the courier, told as they walk in by day.
	world.stage.note_standing()
	world.stage.play_reveals()
	await h.get_tree().create_timer(1.6).timeout


func step_crowning() -> void:
	# Out of the castle's door after a night in it, every name told before.
	for step in range(1, Standing.earned(GameState.settlement) + 1):
		GameState.mark_seen(Standing.seen_id(step))
	GameState.mark_seen(Crowning.NIGHT)
	world.stage.note_crowning()
	world.stage.play_reveals()
	await h.get_tree().create_timer(1.6).timeout


func step_country() -> void:
	# All five places joined, and out of the castle's door the next morning.
	for step in range(1, Standing.earned(GameState.settlement) + 1):
		GameState.mark_seen(Standing.seen_id(step))
	var with: Dictionary = GameState.settlement.realm.get_or_add("joined", {})
	for place: Dictionary in Realm.places():
		with.get_or_add(place["id"], {"day": 1, "kept": true})
	world.stage.note_country()
	world.stage.play_reveals()
	await h.get_tree().create_timer(1.6).timeout


func step_rise() -> void:
	# `--rise odos_store`: back from the board with that project built
	# (PIX-264), whatever age the run's town stands at: the town redrawn,
	# then its stop on the tour, the building rising out of its ruin.
	# `--rise house`: out of Odo's with the deed of `--house-tier`, the town
	# drawn with it already; `--rise houses`: with every deed up to it, signed
	# at once, the town still on the screen as it was.
	# `--rise town_shop,town_smith`: the bank just shut on those wings; with
	# `--expanded town_shop` too, a game saved when one was only more rent.
	# The run waits for the camera to get there, so `--wait` counts from
	# the rise (the fight step's 0.2 s comes first).
	var project_id := flags.value("--rise")
	if Town.deeds().has(project_id.get_slice(",", 0)):
		var old := not GameState.holdings.unseen_wings().is_empty()
		for map_id in project_id.split(","):
			if map_id not in GameState.settlement.properties:
				GameState.settlement.properties.append(map_id)
			GameState.pack.gold = maxi(GameState.pack.gold, int(Town.bank("expansionCost")))
			GameState.holdings.expand_property(map_id)
		if old:
			world.stage.note_wings()
			world.stage.play_reveals()
		else:
			world.stage.after_board()
		await _till_it_rises()
	elif Town.built(project_id).is_empty() and project_id not in ["house", "houses"]:
		push_error("--rise: no village project %s (assets/data/town.json)" % project_id)
	else:
		if project_id in ["house", "houses"]:
			var tier := int(GameState.settlement.house["tier"])
			var first := tier if project_id == "house" else 2
			if project_id == "houses":
				# The town as it stood before the first of them.
				GameState.settlement.house["tier"] = first - 1
				world.go(world.load_map("town"), world.player_cell, Passage.UNSEEN)
				GameState.settlement.house["tier"] = tier
			GameState.reveals.assign(range(first, tier + 1).map(func(deed: int) -> String: return "house:%d" % deed))
		else:
			# The town as it stood before it, its age with it if it is the last.
			var age := Town.age_of(project_id)
			var stood := GameState.settlement.town_tier
			var done := Town.projects_through(age)
			done.erase(project_id)
			GameState.settlement.town_tier = mini(stood, age - 1)
			GameState.settlement.projects.assign(done)
			world.go(world.load_map("town"), world.player_cell, Passage.UNSEEN)
			done.append(project_id)
			GameState.settlement.town_tier = maxi(stood, age)
			GameState.settlement.projects.assign(done)
			GameState.reveals.assign(["project:" + project_id, "age:%d" % age])
		if project_id == "house":
			world.stage.play_reveals()
		else:
			world.stage.after_board()
		await _till_it_rises()


func _till_it_rises() -> void:
	for frame in 300:
		var rise: RebuildRise = h.rise()
		if rise != null and rise.phase != "ruin":
			break
		await h.get_tree().process_frame


func step_ending() -> void:
	# The ending (PIX-150; PIX-253 step 10, Morvax's choice): "Come
	# home.", to the festival and the tour's first stop, his answer;
	# `stay` the lanterns ending, his going back up to the three.
	world.stage.play_ending(Homecoming.STAY if flags.has("stay") else Homecoming.HOME)
	await h.get_tree().create_timer(1.4).timeout


func step_seen() -> void:
	# `--seen maren_confession`: stories already told this hero.
	for story_id: String in flags.list("--seen"):
		GameState.mark_seen(story_id)


func step_choice() -> void:
	# Morvax's choice (PIX-253 step 10; the old throne's, PIX-157):
	# the courier's last word, asked outright.
	var choice := preload("res://scripts/throne_screen.gd").new()
	choice.on_choice = world.stage.play_ending
	world.add_child(choice)
	await h.get_tree().create_timer(0.3).timeout


## `chapter` (PIX-253 step 2): chapter cards turned on now that the story
## stands where the run set it, and the one it's at waited for as the
## world shows it - once it has been free a moment - until its page is
## whole; the report shows chapter= and rose=.
func step_chapter() -> void:
	world.stage.cards = true
	var waited := 0.0
	while waited < 8.0 and not world.get_children().any(func(node: Node) -> bool: return node is ChapterScreen):
		await h.get_tree().create_timer(0.1).timeout
		waited += 0.1
	await h.get_tree().create_timer(ChapterScreen.WHOLE_S + 0.2).timeout


## `--dawn-beat N`: the Night of Ash's dawn (PIX-197) jumped to beat N.
func step_dawn_beat() -> void:
	for node in world.get_children():
		if node.has_method("jump_to"):
			node.jump_to(int(flags.value("--dawn-beat")))
	await h.get_tree().create_timer(0.6).timeout


## Stand below `villager`, facing them.
func _face(villager: Npc) -> void:
	world.player.position = MapView.center(villager.cell + Vector2i.DOWN)
	world.camera_rig.cut()
	world.player_cell = villager.cell + Vector2i.DOWN
	world.player.face(Vector2.UP)


## A word with `villager`, as a hero has one (PIX-283): below them, facing
## them, E, and E again till the conversation closes.
func _word_with(villager: Npc) -> void:
	_face(villager)
	world.interaction.interact()
	await h.get_tree().create_timer(0.3).timeout
	for press in 12:
		if not world.get_children().any(func(node: Node) -> bool: return node is DialogueBox):
			return
		await h.tap(KEY_E)


## The Pixelheim Post's step (PIX-320; world.gd opened the Post before the
## first map was drawn): `open` does nothing more (PIX-322: the run walks
## up to a waystation's box itself); `box` faces the post box on the square and presses
## E; `read` takes the day's post and hands the first piece over by the
## rules (the journal's Post tab then has both kinds to show); `book` takes
## it and delivers it all, replies too, stamping the courier's book
## (PIX-321); a piece's id
## delivers every piece before it in its thread by the rules, puts it in
## the satchel and has a word with its addressee where they stand on this
## map (`--keys` close it, and it's handed over).
func _post(step: String) -> void:
	var post := GameState.post
	match step:
		"open":
			pass
		"box":
			var cell := Post.box_cell() + Vector2i.DOWN
			world.player.position = MapView.center(cell)
			world.camera_rig.cut()
			world.player_cell = cell
			world.player.face(Vector2.UP)
			world.interaction.interact()
		"read":
			Post.take(post, GameState.posting.in_box(), GameState.posting.today())
			if not post.bag.is_empty():
				Post.hand_over(post, post.bag[0])
		"book":
			# PIX-321: the day's post taken and every piece handed over as a
			# word with its addressee would (Posting.deliver: tips, things
			# kept, the courier's book stamped), each reply carried back too.
			Post.take(post, GameState.posting.in_box(), GameState.posting.today())
			var handed := true
			while handed:
				handed = false
				for id: String in post.bag.duplicate():
					if GameState.posting.deliver(Post.addressee(Post.piece(id))) != "":
						handed = true
		_:
			var entry := Post.piece(step)
			if entry.is_empty():
				push_error("--post: no piece of the post is called %s (assets/data/post.json)" % step)
				return
			for before: Dictionary in Post.thread(Post.thread_of(step))["pieces"]:
				if before["id"] == step:
					break
				if String(before["id"]) not in post.bag:
					post.bag.append(String(before["id"]))
				Post.hand_over(post, String(before["id"]))
			if step not in post.bag:
				post.bag.append(step)
			var villager: Npc = h.villager(Post.addressee(entry))
			if villager != null:
				_face(villager)
				world.interaction.interact()
	PatchesLayer.show_post_box(world.view)
	await h.get_tree().create_timer(0.3).timeout


## Stand below the map's first villager facing up; `talk` also presses E.
func _below_first_villager() -> void:
	var villager: Npc = h.get_tree().get_first_node_in_group("npcs")
	world.player.position = MapView.center(villager.cell + Vector2i.DOWN)
	world.camera_rig.cut()
	world.player_cell = villager.cell + Vector2i.DOWN
	world.player.face(Vector2.UP)
	if flags.has("talk"):
		world.interaction.interact()
	await h.get_tree().create_timer(0.3).timeout
	# The way a player leaves it (the report lists what stays open).
	await h.keys(flags)
