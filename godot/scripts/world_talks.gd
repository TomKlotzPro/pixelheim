class_name Talks
extends Node
## areas: town rooms trade story quest
## Who E speaks to and what they say: the villager beside the hero opens
## their counter, their bank or their bed for the night (`meet`), or says a
## word (`talk`) - the night's, the story's, a question of theirs, else their
## own lines with the day's news round them - and what hearing it out leads to.

## The bed a guest of the inn sleeps in.
const INN_BED := Vector2i(2, 2)
## The ledger's word for the shrine's keeper having said who she is.
const KEEPER_MET := "met:shrine_keeper"

var interaction: Interaction
var world: World:
	get:
		return interaction.world


## E on the villager beside the hero (Folk.beside; {} for nobody), turning to
## face them. Keepers trade instead of chatting: a shop's keeper opens its
## counter (unless they have a quest to offer or take back: then they talk, and
## the next word opens the counter), a settled Mirelle her bank (her arc's asks
## first). The mayor talks, then, heard out, opens the projects ledger
## (see _own_talk). A piece of the Post's for them is handed over in a word too,
## and a keepsake from the Ash (Hilda's hammer, at her
## counter).
func meet(beside: Dictionary) -> void:
	if beside.is_empty():
		return
	world.player.face(Vector2(beside["side"]))
	var npc: Dictionary = beside["npc"]
	var id: String = npc["id"]
	# One of the crowd has a word, not a talk.
	if npc.has("line"):
		(beside["who"] as Npc).look_to(-(beside["side"] as Vector2i))
		world.messages.flash(String(npc["line"]))
		return
	var quest_word: bool = Quests.awaits_word(id, GameState.progression.quests, GameState.pack.items, GameState.questing.quest_open) \
			or not GameState.posting.carried_for(id).is_empty() \
			or not GameState.questing.letter_for(id).is_empty() \
			or not LostLetters.carried_for(id, GameState).is_empty() \
			or Tales.word(id, GameState).get("kind", "") == "beat" or Pebbles.to_right(id, GameState) != ""
	var at_stall: bool = world.map.id == "town" and npc.has("stall") and npc["mapId"] == "town"
	# A trader out in the Reach sells from their own pack.
	var trader: String = npc.get("shop", "")
	if trader != "" and not quest_word:
		# They never reach talk(), so a beat met is said over the counter,
		# or else a choice made stays with them there (Brann's goblin,
		# till his camp's awning, the later news, takes the counter).
		var said: String = Npcs.lines_when(npc.get("linesWhen", []), [""], Folk.beats())[0]
		# The town's own (Perrine) has a word for the day first, as its keepers do.
		var word := counter_word(npc) if world.map.id == "town" else ""
		said = word if word != "" else said
		open_stall(trader, said if said != "" else Quests.after_choice(id, GameState.progression.quests, Gathering.day_of(GameState.world.steps)))
	elif at_stall and not quest_word:
		# A keeper on the burnt square: Sela's tent takes a
		# guest for the night, the others trade from their stalls.
		if id == "innkeeper":
			# Her price asked as an inn bed asks it (the same
			# night was bought with a second E here, a Sleep there).
			interaction.things.ask_night(Text.t("Sela's tent"), Town.ashes_tent(Town.done_projects(GameState.settlement)), npc)
		else:
			open_stall(Economy.shop_at(String(Npcs.by_id(id, []).get("mapId", ""))), counter_word(npc))
	elif GameState.trade.active_shop() != "" and not quest_word and id == Npcs.keeper_of(world.map.id).get("id", ""):
		open_shop("", counter_word(npc))
	elif npc.has("opens") and not quest_word and Npcs.once_line(npc, GameState.progression.story_seen, Folk.beats()).is_empty():
		# A keeper whose counter is a page of its own (Hortense's animals),
		# what she has to say once first.
		world.screens.open_screen(npc["opens"])
	elif id == "settler_mirelle" and GameState.holdings.is_settled("settler_mirelle") and not quest_word:
		interaction.things.open_bank()
	else:
		var towards := -(beside["side"] as Vector2i)
		world.player.moves.give_air(beside["who"])
		if changes_hands(id):
			world.player.drawing.hold_out()
			(beside["who"] as Npc).hold_out(towards)
		else:
			(beside["who"] as Npc).look_to(towards)
		talk(npc)


## Whether the next word with `id` hands something over: a letter, a piece of
## the Post's or what a quest, or a tale, asked for.
static func changes_hands(id: String) -> bool:
	return Tales.word(id, GameState).has("item") or not GameState.questing.letter_for(id).is_empty() or not GameState.posting.carried_for(id).is_empty() or not LostLetters.carried_for(id, GameState).is_empty() or not GameState.questing.quest_to_hand_in(id).is_empty()


## The keeper's counter, on `tab` when named (a station opens "Craft"), their
## word of the moment over it when they have one (counter_word).
func open_shop(tab := "", greeting := "") -> void:
	if shut(GameState.trade.active_shop()):
		return
	var screen := preload("res://scripts/shop_screen.gd").new()
	screen.start_tab = tab
	screen.greeting = greeting
	world.add_child(screen)


## A stall's counter: the shop as if in its building, until the screen closes.
func open_stall(shop_id: String, greeting := "") -> void:
	if shut(shop_id):
		return
	GameState.trade.stall_shop = shop_id
	var screen := preload("res://scripts/shop_screen.gd").new()
	screen.greeting = greeting
	screen.tree_exited.connect(func() -> void: GameState.trade.stall_shop = "")
	world.add_child(screen)


## Nobody behind it today: the note says so, and why (Leaning).
func shut(shop_id: String) -> bool:
	var away := Leaning.stands(shop_id, GameState) == "shut"
	if away:
		world.messages.flash(Leaning.of(shop_id)["note"])
	return away


# ---- A word with them -----------------------------------------------------------

## A word with `npc`, the first of these that has one: a night's, the story's,
## a relic's, a question to answer, else their own lines (_own_talk).
func talk(npc: Dictionary) -> void:
	var box := preload("res://scripts/dialogue_box.gd").new()
	GameState.questing.thanked = ""
	GameState.questing.left = ""
	if _night_talk(npc, box) or _story_talk(npc, box):
		return
	npc = _since_the_letters(npc)
	if _relic_talk(npc, box) or HorseFeature.lends(world, npc, box):
		return
	# Bram's goodbye, when the hero came home before he could say it on the
	# road, and his first word on coming along; asked again, it waits behind
	# whatever else he has for them (_own_talk).
	if npc["id"] == Company.data()["npc"]:
		if Company.leaving(GameState.progression):
			box.free()
			Companion.goodbye(world)
			return
		if _ask_along(npc, box, true):
			return
	if _tale_talk(npc, box) or _pebble_talk(npc, box) or _side_talk(npc, box):
		return
	# The shrine's keeper: what to forget, asked as a question,
	# after her word on the hero's latest deed (a fall, put down).
	if npc["id"] == Skills.FORGETTER:
		var heard := counter_word(npc)
		var own: Array = npc["lines"]
		# Who she is, she says once; then her news, or a word of hers a day.
		if GameState.has_seen(KEEPER_MET):
			var days: Array = npc["forgetting"]["days"]
			own = [] if heard != "" else [days[Gathering.day_of(GameState.world.steps) % days.size()]]
		GameState.mark_seen(KEEPER_MET)
		_ask_forgetting(_saying(npc, ([heard] if heard != "" else []) + own), box)
		return
	if not _ask_evening(npc, box) and not _ask_choice(npc, box) and not RetellFeature.asks(world, npc, box):
		_own_talk(npc, box)


## `npc` with `lines` to say, a copy: their own are the data's.
static func _saying(npc: Dictionary, lines: Array) -> Dictionary:
	return npc.merged({"lines": lines}, true)


func _open(box: DialogueBox, npc: Dictionary) -> void:
	box.npc = npc
	world.add_child(box)


## On the night of the fire the survivors say only the night's lines, their
## scene on their own step, and on the Night of Bells everyone
## theirs (PIX-253 step 9). False by day.
func _night_talk(npc: Dictionary, box: DialogueBox) -> bool:
	var step := GameState.progression.prologue
	if step == Prologue.DONE:
		if GameState.progression.bells == Bells.NONE:
			return false
	else:
		npc = _saying(npc, Prologue.lines_of(npc, step))
		npc["grave"] = npc["lines"]
		# The beam comes off the one pinned as the line that shifts it,
		# their first, is read. Left before, it stays on them
		# and the night waits; left after, they are up, and the
		# next word starts past that line.
		if Prologue.pinned(npc, step) and Prologue.step_of(npc["id"]) == step:
			if world.folk.risen(String(npc["id"])):
				npc["lines"] = Array(npc["lines"]).slice(1)
			else:
				box.turned.connect(world.folk.unpin.bind(String(npc["id"])))
	_open(box, npc)
	return true


## What the story has them say, and only that: false when it has nothing.
func _story_talk(npc: Dictionary, box: DialogueBox) -> bool:
	# The first word with Maren after the night is her tin: dug
	# out of her hearth together while her house is ash, a short word for a
	# hero who comes to her later, and her ask for the relics with them.
	# Closing it gives the letters (Questing).
	if npc["id"] == "elder" and Letters.tin_waits(GameState.progression):
		var done := Town.done_projects(GameState.settlement)
		# The stone lifted first, seen; her words after it.
		if Letters.dig_spot(done).x >= 0 and not GameState.has_seen("hearthstone"):
			box.free()
			world.stage.play_story("hearthstone", talk.bind(npc))
			return true
		npc = _saying(npc, Letters.tin_lines(done))
		# Her own ask comes with the letters: she says it.
		if GameState.questing.tin_gives_relics():
			npc["lines"] = npc["lines"] + [Quests.by_id(Relics.quest_id())["accepted"]]
		_open(box, npc)
		return true
	# Once the four keepsakes are home, Maren tells it all at the shrine
	# (PIX-253 step 8); closing it gives the fifth letter and her promise
	# (Questing.hear_out).
	if npc["id"] == "elder" and Letters.fifth_due(GameState.progression, GameState.settlement):
		npc = _saying(npc, Letters.confession_lines())
		# She tells it with nothing in her hand, until the letter.
		npc["grave"] = npc["lines"].slice(0, -1)
		_open(box, npc)
		return true
	# A letter carried to them: their answer, and as it closes,
	# heard out, the letter is theirs - and, for Morvax's, the mountain
	# shakes (step 8). Left before, the next word is the answer again.
	var letter := GameState.questing.letter_for(npc["id"])
	if not letter.is_empty():
		npc = _saying(npc, Letters.answer(letter))
		var then := Letters.then_lines(letter)
		if not then.is_empty():
			once_heard(world.stage.mountain_shakes.bind(npc, then))
		_open(box, npc)
		return true
	# A piece of the Post's carried to them: what they say to it,
	# and as the word ends it's theirs (Posting.deliver).
	var piece := GameState.posting.carried_for(npc["id"])
	if not piece.is_empty():
		# Handed over at a hub it makes grow, the place shows it.
		GameState.dialogue_closed.connect(func(_who: String) -> void: world.stage.after_post.call_deferred(), CONNECT_ONE_SHOT)
		_open(box, _saying(npc, piece["said"]))
		return true
	# One fifty years late, off the Isle of Lost Letters: theirs once it is heard out.
	var lost := LostLetters.carried_for(npc["id"], GameState)
	if not lost.is_empty():
		once_heard(LostLetters.deliver.bind(lost, GameState))
		_open(box, _saying(npc, LostLetters.said(lost, GameState)).merged({"id": "tale"}, true))
		return true
	# Morvax once the night is behind him (PIX-253 step 10): his question
	# while his choice waits - heard out, it opens the choice - and then his
	# own words wherever he is; his letter's are said.
	if npc["id"] == Homecoming.MORVAX:
		var day := Gathering.day_of(GameState.world.steps)
		var own := Homecoming.lines(GameState.progression, GameState.settlement, GameState.holdings.festival_on(), day)
		if not own.is_empty():
			if Homecoming.choice_due(GameState.progression, GameState.settlement):
				once_heard(world.stage.ask_morvax)
			_open(box, _saying(npc, own))
			return true
	return false


## `npc` with what the letters changed in their own lines.
func _since_the_letters(npc: Dictionary) -> Dictionary:
	# What they say once a letter carried to them is answered (Morvax).
	var after := Letters.after_lines(npc["id"], GameState.progression)
	if not after.is_empty():
		npc = _saying(npc, after)
	# Maren on Morvax, home or up the mountain (PIX-253 step 10): the day's
	# argument, or festival days.
	if npc["id"] == "elder":
		var word := Homecoming.maren_word(GameState.progression, Gathering.day_of(GameState.world.steps))
		if word != "":
			npc = _saying(npc, [word] + Array(npc["lines"]))
	return npc


## Maren tells each relic's story once its boss is down, once each,
## and again when the hero left before its end
## (Esc or a step on its first line marked it told for good).
func _relic_talk(npc: Dictionary, box: DialogueBox) -> bool:
	if npc["id"] != "elder":
		return false
	var told := Story.elder_story(GameState.progression.story_seen, GameState.progression.hunted)
	if told.is_empty():
		return false
	npc = _saying(npc, told["lines"])
	# What she takes back as this talk closes (the four relics, after
	# Liane's story) she thanks the hero for at its end (the
	# plate had dropped her thanks and this talk never said them).
	var due := GameState.questing.quest_to_hand_in("elder")
	if not due.is_empty():
		npc["lines"] = Array(told["lines"]) + [due["completed"]]
		GameState.questing.thanked = due["id"]
	once_heard(func() -> void:
		GameState.mark_seen(told["id"])
		# Then she sees it put up, once the talk's own ending is said.
		(func() -> void:
			if is_instance_valid(world):
				KeepsakeScene.play(world, told["id"])).call_deferred())
	_open(box, npc)
	return true


## The beat of a tale that waits on them (Tales.word): its lines, and its answers
## when it asks; heard out, the tale goes on. An errand they take back comes first.
## Not under their own id: a talk with them takes the quest they offer as it closes
## (Questing), and this one never said it.
func _tale_talk(npc: Dictionary, box: DialogueBox) -> bool:
	var said := Tales.word(npc["id"], GameState)
	if said.get("kind", "") != "beat" or not GameState.questing.quest_to_hand_in(npc["id"]).is_empty() \
			or not Quests.pending_choice(npc["id"], GameState.progression.quests, GameState.pack.items).is_empty():
		return false
	var options: Array = said.get("choices", [])
	if options.is_empty():
		once_heard(Tales.go_on.bind(said["tale"], GameState))
	box.choices = options.map(func(option: Dictionary) -> String: return option["label"])
	box.replies = options.map(func(option: Dictionary) -> String: return option["line"])
	# As their reply closes, not over it.
	box.on_choice = func(index: int) -> void:
		GameState.dialogue_closed.connect(func(_who: String) -> void:
			var had := GameState.pack.gold
			Tales.choose(said["tale"], said["id"], options[index]["id"], GameState)
			if options[index].has("gold"):
				world.fx.earned(GameState.pack.gold - had, box)
			# A guess that missed is asked again there and then, « let me think » another time.
			if said.has("again") and options[index].get("to", "") == said["id"]:
				talk.call_deferred(npc), CONNECT_ONE_SHOT)
	_open(box, _saying(npc, said["lines"]).merged({"id": "tale"}, true))
	return true


## `options` put to the hero at the end of what `box` says, each a `label`, the `line` they
## say to it, the `gold` it brings there and then and the `deed` it is (Pebbles).
func offer(box: DialogueBox, options: Array) -> void:
	box.choices = options.map(func(option: Dictionary) -> String: return option["label"])
	box.replies = options.map(func(option: Dictionary) -> String: return option["line"])
	box.on_choice = func(index: int) -> void:
		world.fx.earned(GameState.pack.earn(int(options[index].get("gold", 0))), box)
		GameState.pack_changed()
		Pebbles.did(options[index].get("deed", ""), GameState)


## `who` has paid `gold`, seen over the hero as `box` closes; but somebody with less than
## the hero may be told to keep it (KeepIt).
func paid(box: DialogueBox, who: String, gold: int) -> void:
	_may_keep(box, who, gold, func() -> void: GameState.pack.gold -= gold)
	world.fx.earned(gold, box)


## « Keep your money », at the end of what `box` says of the `gold` `who` pays: they say
## no, then yes, and it is theirs again (`back`).
func _may_keep(box: DialogueBox, who: String, gold: int, back: Callable) -> void:
	var deed := KeepIt.offered(who, gold, GameState)
	if deed == "":
		return
	box.choices = [Text.t("Thank you"), Text.t("Keep your money")]
	box.replies = ["", Pebbles.deed(deed)["no"]]
	box.on_choice = func(index: int) -> void:
		if index == 1:
			box.set_meta(KeepIt.KEPT, true)
			back.call()
			GameState.pack_changed()
			Pebbles.did(deed, GameState)


## The hard deed of the hero's they haven't got over (Pebbles.to_right), once a day:
## what they say of it, and, with what it costs on them, the hero may put it right.
## Not under their own id, as a tale's beat.
func _pebble_talk(npc: Dictionary, box: DialogueBox) -> bool:
	var id := Pebbles.to_right(npc["id"], GameState)
	if id == "":
		return false
	Pebbles.put_off(id, GameState)
	var asked: Dictionary = Pebbles.deed(id)["right"]
	if Pebbles.can_right(id, GameState):
		var cost := Text.coins(int(asked["gold"])) if asked.has("gold") else Text.count(int(asked.get("count", 1)), Catalog.item_name(asked["item"])) if asked.has("item") else ""
		box.choices = [asked["say"] if cost == "" else Text.t("%s (%s)") % [asked["say"], cost], Text.t("Not today")]
		box.replies = [asked["line"]]
		box.on_choice = func(index: int) -> void:
			if index == 0:
				Pebbles.right(id, GameState)
	_open(box, _saying(npc, [asked["asks"]]).merged({"id": "pebble"}, true))
	return true


## What they only say on one side of what people say of the hero (OneSide): Rook, of his
## back room, and Nell, her notebook out. An errand of theirs comes first.
func _side_talk(npc: Dictionary, box: DialogueBox) -> bool:
	var id: String = npc["id"]
	if not GameState.questing.quest_on_offer(id).is_empty() or not GameState.questing.quest_to_hand_in(id).is_empty() \
			or not Quests.pending_choice(id, GameState.progression.quests, GameState.pack.items).is_empty():
		return false
	var rook: Dictionary = OneSide.data()["rook"]
	var nell: Dictionary = OneSide.data()["nell"]
	var lines: Array = []
	if id == rook["who"] and world.map.id != OneSide.BACK and OneSide.back_room(GameState):
		lines = rook["cake" if GameState.has_seen(OneSide.CRATE) else "again" if GameState.has_seen(OneSide.ROOK) else "first"]
		offer(box, rook["offers"])
		box.on_choice = func(index: int) -> void:
			GameState.mark_seen(OneSide.ROOK)
			if index == 0:
				GameState.dialogue_closed.connect(func(_who: String) -> void: to_back_room(world), CONNECT_ONE_SHOT)
	elif id == nell["who"] and NellDay.notes > 0 and OneSide.nell_due(GameState):
		lines = nell["ends"] if NellDay.full() else [nell["busy"]]
		if NellDay.full():
			offer(box, nell["offers"])
			box.on_choice = func(_index: int) -> void: GameState.mark_seen(OneSide.NELL)
	if lines.is_empty():
		return false
	_open(box, _saying(npc, lines).merged({"id": "one_side"}, true))
	return true


static func to_back_room(world: World) -> void:
	var spawn := Homes.room(OneSide.BACK).spawn
	world.departure.use_portal({"kind": "map", "mapId": OneSide.BACK, "x": spawn.x, "y": spawn.y})


## A quest that ends in a choice asks it now: its question, an
## answer for each key; leaving without one keeps it waiting. False when
## there is none to make.
func _ask_choice(npc: Dictionary, box: DialogueBox) -> bool:
	var asking := Quests.pending_choice(npc["id"], GameState.progression.quests, GameState.pack.items)
	if asking.is_empty():
		return false
	# Each answer's row says what it pays (the playtests chose blind).
	box.choices = asking["choice"]["options"].map(func(option: Dictionary) -> String: return Text.t("%s (%s)") % [option["label"], Choices.pay(option["reward"])])
	box.replies = asking["choice"]["options"].map(func(option: Dictionary) -> String: return option["line"])
	box.on_choice = func(index: int) -> void:
		# The plate comes as their reply closes, not over it.
		var plate := GameState.questing.choose(asking["id"], asking["choice"]["options"][index]["id"])
		GameState.dialogue_closed.connect(func(_who: String) -> void: world.messages.flash(plate), CONNECT_ONE_SHOT)
	_open(box, _saying(npc, asking["choice"]["prompt"]))
	return true


## Their own lines, the day's news round them (_todays), and what hearing
## them out leads to: a screen of theirs, a quest taken or handed in.
func _own_talk(npc: Dictionary, box: DialogueBox) -> void:
	npc = _todays(npc)
	# What they say of a tale under way takes their own lines' place.
	var tale := Tales.word(npc["id"], GameState)
	if tale.get("kind", "") == "talk":
		npc = _saying(npc, tale["lines"])
	# Folk talk about what the hero carries, did, or the sky first, each once:
	# then their own lines again. Before any news, as it is
	# told once and counts as heard when the talk opens.
	var word := _word_of(npc)
	if not word.is_empty():
		npc = _saying(npc, [word["line"]] + ([] if word.get("alone", false) else npc["lines"]))
	# The festival's barker has his say, then the ring toss.
	if npc["id"] == "festival_barker":
		once_heard(func() -> void: world.add_child(preload("res://scripts/ring_toss_screen.gd").new()))
	# The mayor has his say, then opens the projects ledger.
	if npc["id"] == "mayor":
		once_heard(func() -> void: world.add_child(preload("res://scripts/town_hall_screen.gd").new()))
	# The giver asks it themselves before it's taken.
	var offer := GameState.questing.quest_on_offer(npc["id"])
	if offer.has("ask"):
		# One of the first errands, written as a whole word of two pages:
		# after their small talk it came fourth, and a newcomer had six such
		# talks before a first thing to do. The rest waits for the next word.
		npc = _saying(npc, offer["ask"])
		word = {}
	elif not offer.is_empty() and npc["id"] == "elder":
		# Her small talk waits for a day with nothing to ask. That the story can wait comes
		# after what it asks: before it, « bring me all four » took it straight back.
		var news: Array = [] if word.is_empty() else [word["line"]]
		npc = _saying(npc, [offer["accepted"]] + news if word.get("alone", false) else news + [offer["accepted"]])
	elif not offer.is_empty() and String(offer.get("accepted", "")) != "":
		npc = _saying(npc, npc["lines"] + [offer["accepted"]])
	# One handed their quest says their thanks, and only that (Sela
	# took the slimes' proof on « Ten gold for a bed... », Bram his cheese on
	# the wolf's tale, the thanks left to the plate).
	var handed := GameState.questing.quest_to_hand_in(npc["id"])
	if not handed.is_empty():
		# A thing found before it was asked for: the ask first, or their thanks
		# and the pay came for an errand nobody had heard of (Sela's rum).
		var ask: Array = [handed["accepted"]] if handed["objective"]["kind"] == "deliver" and not GameState.progression.quests.has(handed["id"]) else []
		npc = _saying(npc, ask + [Quests.thanks(handed, GameState.progression.hunted)])
		GameState.questing.thanked = handed["id"]
		_may_keep(box, npc["id"], int(handed["reward"]["gold"]), func() -> void: GameState.questing.left = handed["id"])
	elif not word.is_empty():
		word["heard"].call()
	elif offer.is_empty() and npc["id"] == Company.data()["npc"] and _ask_along(npc, box, false):
		return
	# What their place is short of, in passing, when they have nothing else to ask.
	var short := Wants.word(npc["id"], GameState)
	if not short.is_empty() and offer.is_empty() and handed.is_empty() and tale.is_empty():
		npc = _saying(npc, npc["lines"] + [short["line"]])
		short["heard"].call()
	if npc["id"] == "innkeeper" and world.map.id == "town_inn" and offer.is_empty() and handed.is_empty() and GameState.pack.gold >= GameState.upkeep.night_cost():
		# Heard out, the bed she names is offered, as her tent's is.
		once_heard(func() -> void: interaction.things.ask_night(Text.t("The bed"), INN_BED))
	# What comes next counts as told only if nothing took its place.
	if npc.has("next") and npc["next"] in npc["lines"]:
		GameState.sky_told[npc["id"] + npc["next"]] = true
	_open(box, npc)


## `npc` with what the hero's story and the day put round their own lines.
func _todays(npc: Dictionary) -> Dictionary:
	var day := Gathering.day_of(GameState.world.steps)
	# Word gets round while you stand there: a beat met since they
	# came out on this map, Pell's letter just read with Garrick standing by.
	# (Not while an answer has them on the square for the day: there
	# they say the bench's lines.)
	if npc.has("linesWhen") and not npc.get("seated", false):
		npc = _saying(npc, Npcs.lines_when(npc["linesWhen"], npc["lines"], Folk.beats()))
	# Out for the evening, what they say there, once they are (Evenings).
	npc = Evenings.at(npc, GameState.progression, GameState.settlement, GameState.world)
	# A choice made stays with the one who asked it.
	var remembered := Quests.after_choice(npc["id"], GameState.progression.quests, day)
	if remembered != "":
		npc = _saying(npc, [remembered] + npc["lines"])
	# Sela on paying for a bed, until the first night's (said on
	# waking, it made the night's plate three lines over the room).
	var room := Letters.room_line(GameState.progression) if npc["id"] == "innkeeper" else ""
	if room != "":
		npc = _saying(npc, Array(npc["lines"]).slice(0, -1) + [room])
	# The elder and the mayor always know what comes next, and say it once a step
	# (and once more to who comes back to the game), never to who has chosen to
	# follow something else: the story waits, and nobody nags.
	if npc["id"] in ["elder", "mayor"] and GameState.progression.tracked == "":
		var next := MainQuest.hint(GameState.progression, GameState.settlement, npc["id"])
		if next != "" and npc["id"] + next not in GameState.sky_told:
			# Maren's news before her small talk: it came last, every time.
			npc = _saying(npc, [next] + npc["lines"] if npc["id"] == "elder" else npc["lines"] + [next]).merged({"next": next})
	# The mayor says when market day is coming, or a feast, and when it has.
	var market := MarketDay.mayor_word(GameState.progression, GameState.settlement, day) if npc["id"] == "mayor" else ""
	if market == "" and npc["id"] == "mayor":
		market = Almanac.mayor_word(GameState.progression, GameState.settlement, day)
	if market != "":
		npc = _saying(npc, [market] + npc["lines"])
	return npc


## What `npc` says before their own lines, the first of: a wish on the new
## year's real night (NewYear), whose the piece in
## the hero's pack was, what they say once (Npcs.once_line), the name the
## crown has been given (Epithet), a tale of theirs that is told, a word on the
## hero's latest deed, the rain
## or the night, the season (Almanac). {"line", "heard"}: `heard` marks it said, called only once
## it is; {} for none, nor on the two nights whose lines are the story's, nor while the
## dragon lies there on a chain (Leash): it keeps till he doesn't.
func _word_of(npc: Dictionary) -> Dictionary:
	if GameState.progression.prologue != Prologue.DONE or GameState.progression.bells != Bells.NONE or Finale.leashed(GameState.progression):
		return {}
	var id := String(npc["id"])
	var wish := NewYear.word(npc, GameState.progression.story_seen, Time.get_date_dict_from_system()) if NewYear.now() else {}
	if not wish.is_empty():
		return {"line": wish["line"], "heard": GameState.mark_seen.bind(wish["id"])}
	var piece := Npcs.known_piece(npc, GameState.pack.gear, GameState.progression.story_seen)
	if piece != "":
		return {"line": npc["knows"][piece], "heard": GameState.mark_seen.bind(Npcs.known_id(piece))}
	var once := Npcs.once_line(npc, GameState.progression.story_seen, Folk.beats())
	if not once.is_empty():
		return {"line": once["line"], "heard": GameState.mark_seen.bind(Npcs.said_id(once["id"])), "alone": once.get("alone", false)}
	# Of what a trade may come upon, to somebody learning it.
	var known := Trades.word(id, GameState)
	if not known.is_empty():
		return known
	# Of a deed kind or hard that wasn't done to them.
	var seen := Pebbles.word(id, GameState)
	if not seen.is_empty():
		return seen
	# Of a tale told, the first word of the day.
	var tale := Tales.word(id, GameState)
	if tale.get("kind", "") == "after" and int(GameState.sky_told.get(Tales.KEY + id, -1)) != Gathering.day_of(GameState.world.steps):
		return {"line": tale["lines"][0], "heard": func() -> void: GameState.sky_told[Tales.KEY + id] = Gathering.day_of(GameState.world.steps)}
	# The name people have for the crown, new or changed (the first one asked says).
	var named := Epithet.word(npc, GameState)
	if not named.is_empty():
		return named
	var reaction := "" if id in GameState.deed_told else Npcs.reaction(npc, GameState.last_deed)
	if reaction != "":
		return {"line": reaction, "heard": GameState.deed_told.append.bind(id)}
	var feast := BanquetDay.word(id, GameState)
	if not feast.is_empty() and feast["key"] not in GameState.sky_told:
		return {"line": feast["line"], "heard": func() -> void: GameState.sky_told[feast["key"]] = true}
	var day := Gathering.day_of(GameState.world.steps)
	var raining: bool = world.soundscape != null and (world.soundscape.raining() or world.soundscape.rain_on_roof(world.map))
	var sky := Npcs.sky_line(npc, raining, DayNight.is_night(GameState.world.steps), day)
	if sky != "" and int(GameState.sky_told.get(id, -1)) != day:
		return {"line": sky, "heard": func() -> void: GameState.sky_told[id] = day}
	var season := Almanac.word(npc, day, GameState.town_tier())
	if not season.is_empty() and season["key"] not in GameState.sky_told:
		return {"line": season["line"], "heard": func() -> void: GameState.sky_told[season["key"]] = day}
	return {}


## The same over a counter, said as it opens, so it is no step before the
## shop: "" leaves the shop its own greeting.
func counter_word(npc: Dictionary) -> String:
	var word := _word_of(npc)
	if word.is_empty():
		word = Pebbles.counter(npc["id"], GameState)
	if word.is_empty():
		# What another place lacks now, at Odo's; over any other counter, their own.
		word = Wants.news(GameState) if npc["id"] == "shopkeeper" else Wants.word(npc["id"], GameState)
	if word.is_empty():
		var tale := Tales.word(npc["id"], GameState)
		return tale["lines"][0] if tale.get("kind", "") == "talk" else ""
	word["heard"].call()
	return word["line"]


## What a talk leads to (the ring toss, the ledger, Morvax's choice, Maren's
## story told, a page read, the mountain's quake), once the talk in hand is
## heard to its end. Left before (Esc, a step away), it opens nothing, as it
## takes no quest (Esc on Barker Jory's first line opened
## the ring toss).
func once_heard(then: Callable) -> void:
	GameState.dialogue_closed.connect(func(_who: String) -> void:
		if GameState.questing.heard_out:
			then.call(), CONNECT_ONE_SHOT)


# ---- What they ask --------------------------------------------------------------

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


## The evening of the four gifts, set with the mayor or the usher (FourGifts):
## false when they have nothing to ask. A no is no answer for good: the mayor
## opens his ledger as on any other day. Not under their own id, as Bram.
func _ask_evening(npc: Dictionary, box: DialogueBox) -> bool:
	var question := FourGifts.question(String(npc.get("who", npc["id"])), GameState)
	if question.is_empty():
		return false
	box.npc = {"id": "evening", "name": npc["name"], "sprite": npc["sprite"], "lines": question["lines"]}
	box.choices = [question["yes"], question["no"]]
	box.replies = [question["yesLine"], question["noLine"]]
	# One may say yes at once: Esc or the other is as near, and it costs nothing.
	box.choice_focus = 0
	box.on_choice = func(index: int) -> void:
		if index == 0:
			FourGifts.call_everybody(GameState)
		elif npc["id"] == "mayor":
			once_heard(func() -> void: world.add_child(preload("res://scripts/town_hall_screen.gd").new()))
	world.add_child(box)
	return true


## The shrine's keeper's question: her skills or her training, each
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
	box.choices = [forget_skills, forget_training, Text.t("Ask her about a plant"), Text.t("Not today")]
	# One riddle at a time (Herbs), the same again till the morning.
	var plant := Herbs.riddle(GameState)
	box.replies = ["", "", plant["riddle"] if not plant.is_empty() else String(Text.doc("herbs")["none"])]
	box.on_choice = func(index: int) -> void:
		if index < 2:
			world.messages.flash(_forget(index == 0))
		elif index == 2 and not plant.is_empty():
			Herbs.tell(plant["id"], GameState)
	world.add_child(box)


## The keeper's answer done, or why it can't be: nothing to forget,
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
