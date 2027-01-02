class_name Questing
extends RefCounted
## areas: story quest
## Quests, conversations and the Night of Ash (PIX-261, out of
## game_state.gd): what a giver offers and what closing a conversation
## resolves, choices, escorts and timed runs, deliveries' progress and the ask
## before spending what one needs, deeds, and each beat of the prologue. It
## holds only what is never saved (each delivery's count at the last look,
## the ask before a dip); the quests are GameState's progression, reached
## through `owner`.

const GameStateScript := preload("res://scripts/state/game_state.gd")

## The GameState this works on, never the `GameState` autoload: tests build
## their own (GameStateScript.new()), and a module reaching the autoload
## would change the real game's state from inside one. Signals are its too.
var owner: GameStateScript
## Whether the talk that last closed was heard to its end (PIX-504), for
## whoever listens to `dialogue_closed`: a story left on its first line
## isn't told; one left on its last is (PIX-676, DialogueBox). Not saved.
var heard_out := true
## The quest whose thanks are the last line of the talk in hand (PIX-571;
## Talks.talk sets it, DialogueBox clears it when that line was never
## shown), so the plate at its close doesn't say them again; any other
## hand-in's plate has them. Not saved.
var thanked := ""
## The quest whose gold the hero has just told its giver to keep (KeepIt). Not saved.
var left := ""


## What each accepted delivery had at the last look (PIX-206), so a pickup
## that brings one closer can say so.
var _delivered := {}
## The spend ask_before_dip last asked about, and when: the same again
## within DIP_CONFIRM_SECONDS goes ahead.
var _dip_asked := ""
var _dip_asked_at := -10.0
const DIP_CONFIRM_SECONDS := 4.0


func _init(state: GameStateScript) -> void:
	owner = state


## The quest a giver is about to offer (PIX-202): their next one not done,
## if it's untaken and open; {} otherwise. Its "accepted" line is their ask.
func quest_on_offer(giver_id: String) -> Dictionary:
	for quest: Dictionary in Quests.for_giver(giver_id):
		var entry: Dictionary = owner.progression.quests.get(quest["id"], {})
		if entry.get("done", false):
			continue
		return quest if entry.is_empty() and quest_open(quest) else {}
	return {}


## The quest `giver_id` takes back as this talk closes (resolve_quests: the
## first not done, its goal met), or {}: one that ends in a choice asks it
## instead (PIX-192).
func quest_to_hand_in(giver_id: String) -> Dictionary:
	for quest: Dictionary in Quests.for_giver(giver_id):
		if owner.progression.quests.get(quest["id"], {}).get("done", false):
			continue
		if quest.has("choice"):
			return {}
		return quest if Quests.is_ready(quest, owner.progression.quests, owner.pack.items) or _found_first(quest) else {}
	return {}


## Whether the hero did what `quest` would send them for before its giver
## asked: its great foe is down (Garrick sent them after the Seam Warden they
## had just come up from), or they carry the thing, one there is one of (Pell's
## canary, met on the way to the Black Seam), never a good anyone sells. The
## first word hands it in.
func _found_first(quest: Dictionary) -> bool:
	var asked: Dictionary = quest["objective"]
	if owner.progression.quests.has(quest["id"]) or not quest_open(quest):
		return false
	if asked["kind"] == "hunt":
		return asked["named"] in owner.progression.hunted
	return asked["kind"] == "deliver" and Catalog.item(asked["itemId"]).get("quest", false) \
		and int(owner.pack.items.get(asked["itemId"], 0)) >= int(asked["count"])


## Whether the hero's first skill mends rather than strikes (a cleric's Mend):
## the night's lines say so (PIX-205).
func first_skill_heals() -> bool:
	var skills := Skills.hero_skills(owner.hero)
	return not skills.is_empty() and skills[0]["kind"] == "heal"


## Whether a quest may be offered yet (PIX-171): its "opensAfter" is met,
## and its giver isn't a recruit waiting on a grown town. The mark over a
## head asks this too, so nobody wears a "!" with nothing to give (PIX-561).
func quest_open(quest: Dictionary) -> bool:
	var giver := String(quest.get("giver", ""))
	var recruit := Town.recruit(giver)
	if not recruit.is_empty() and not owner.holdings.is_settled(giver) and Town.recruit_blocker(recruit, owner.town_tier()) == "tier":
		return false
	return Quests.is_open(quest, owner.progression, owner.settlement)


## The givers on a map with a word for the hero (PIX-171): a quest to offer
## or one to turn in. The map marks them.
func givers_waiting(npcs: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for npc: Dictionary in npcs:
		if Quests.awaits_word(npc["id"], owner.progression.quests, owner.pack.items, quest_open):
			out.append(npc)
	return out


## The floors the bounty board counts (PIX-170): the notices the relics
## won, or the town's age, have earned (PIX-257).
func board_floors() -> Array:
	return Hunts.board_floors(Relics.found(owner.progression), owner.settlement.town_tier)


## A conversation closed: recruits answer (resolveSettler), then the quest
## hooks (PIX-125) get their turn through dialogue_closed. A talk left
## before its end (`heard` false: Esc, a step away) takes no new quest
## (PIX-486): the giver's ask is its last line, and still waits; nor does it
## move the story on (PIX-671): the night's step, a letter, Maren's tin.
func finish_dialogue(npc_id: String, heard := true) -> void:
	heard_out = heard
	# On the night of the fire, talking is the night's next step (PIX-152),
	# heard out: left before (PIX-671: Esc on Maren's first line opened the
	# dawn, the letter never handed over), the step waits for the next word.
	if owner.progression.prologue != Prologue.DONE:
		if heard:
			_prologue_talk(npc_id)
		owner.dialogue_closed.emit(npc_id)
		return
	# On the Night of Bells everyone is at their job (PIX-253 step 9): the
	# shelter and Iva's tent heal, and nothing is asked or handed in.
	if owner.progression.bells != Bells.NONE:
		var helped := bells_talk(npc_id)
		owner.dialogue_closed.emit(npc_id)
		if helped != "":
			owner.message.emit(helped)
		return
	# The first word with Maren after the night is her tin (PIX-253): the
	# letters, and nothing else asked or handed in that time. Once the four
	# keepsakes are home, her confession gives the fifth (step 8).
	# Left before its end (Esc), the tin stays shut and her confession untold:
	# the next word with her is the same one (PIX-486).
	# What is ready for her is still handed in.
	var said := ""
	if npc_id == "elder" and heard:
		said = open_tin()
		if said == "":
			said = hear_out()
	# A letter carried to this villager is theirs as their answer ends,
	# heard out (PIX-671: left early, it stays in the satchel and the next
	# word is the answer again); then a piece of the Post's for them (PIX-320),
	# the same way (or Esc on a letter's answer handed one over unsaid).
	if said == "" and heard:
		said = deliver(npc_id)
	if said == "" and heard:
		said = owner.posting.deliver(npc_id)
	if said != "":
		owner.dialogue_closed.emit(npc_id)
		owner.message.emit(said)
		return
	# Settlers first (recruiting and services ride the close), then quests;
	# a settler with an ask of their arc to make or take back (PIX-157) says
	# it after their service.
	var text := owner.holdings.resolve_settler(npc_id)
	if text == "":
		text = resolve_quests(npc_id, heard)
	elif owner.holdings.is_settled(npc_id) and Quests.awaits_word(npc_id, owner.progression.quests, owner.pack.items, quest_open):
		text = (text + " " + resolve_quests(npc_id, heard)).strip_edges()
	owner.dialogue_closed.emit(npc_id)
	if text != "":
		owner.message.emit(text)


## Closing a conversation with a giver (resolveQuests): accept their first
## untaken quest, or turn in a finished one (deliveries leave the pack), or
## say how far along it stands. "" when they give no open quest.
func resolve_quests(giver_id: String, take := true) -> String:
	var entries := owner.progression.quests
	for quest: Dictionary in Quests.for_giver(giver_id):
		var entry: Dictionary = entries.get(quest["id"], {})
		if entry.get("done", false):
			continue
		# A side quest waits for the story to reach it (PIX-171).
		if entry.is_empty() and not (take and quest_open(quest)):
			return ""
		if entry.is_empty():
			# A hunt whose quarry already fell counts at once (PIX-165).
			var asked: Dictionary = quest["objective"]
			var already: bool = asked["kind"] == "hunt" and asked["named"] in owner.progression.hunted
			var progress := int(asked["count"]) if already else Keepsakes.handed(owner) if asked["kind"] == "relics" else 0
			# What the hero already made counts toward a crafting quest
			# (PIX-231): a potion brewed before Vex was asked.
			if asked["kind"] == "craft":
				progress = mini(int(asked["count"]), int(owner.progression.crafted.get(asked["itemId"], 0)))
				if progress >= int(asked["count"]):
					owner.noted.emit([progress_line(quest, progress)])
			# So does whoever of Greyhold's garrison was told already.
			elif asked.get("monsterId", "") == Garrison.GUARD:
				progress = mini(int(asked["count"]), Garrison.count(owner.progression))
				if progress > 0:
					owner.noted.emit([progress_line(quest, progress)])
			# And the foes of a pack that still lies beaten: Sela asked for three
			# slimes of a hero just back from the three there are, and their field
			# stood empty for five hundred steps.
			elif asked["kind"] == "kill":
				progress = mini(int(asked["count"]), _lying(asked))
				if progress > 0:
					owner.noted.emit([progress_line(quest, progress)])
			var in_hand := _found_first(quest)
			entry = {"progress": progress, "done": false}
			entries[quest["id"]] = entry
			# Led to them as somebody who needs the hero (Needs), one is led on by it.
			if owner.progression.tracked == Needs.KEY + quest["id"]:
				owner.progression.tracked = quest["id"]
			# What the giver hands over to work with, unless it's made already
			# (three errands asked for reeds, one after another).
			if progress < int(asked["count"]):
				for item_id: String in quest.get("gives", {}):
					owner.pack.add_item(item_id, int(quest["gives"][item_id]))
					owner.pack_changed()
			note_deliveries(false)
			# Carried already (Bram's cheese, bought before he asked), it is ready,
			# and the log says so as a brew's does: his plate said only « accepted ».
			if not in_hand and asked["kind"] == "deliver" and Quests.is_ready(quest, entries, owner.pack.items):
				owner.noted.emit([progress_line(quest, int(asked["count"]))])
			owner.save_now()
			# The giver's words were just said; the line names the task (PIX-194).
			if not in_hand:
				return Quests.accepted(quest, "journal" not in owner.settings.hints_seen)
		var objective: Dictionary = quest["objective"]
		# A quest that ends in a choice waits for the hero's answer (PIX-192).
		if quest.has("choice") and Quests.is_ready(quest, entries, owner.pack.items):
			return Text.t("%s: they wait on your answer.") % quest["name"]
		if Quests.is_ready(quest, entries, owner.pack.items):
			if objective["kind"] == "deliver":
				owner.pack.spend(objective["itemId"], int(objective["count"]))
			elif objective["kind"] == "relics":
				# They go into the mountain's gate (PIX-170).
				for item_id: String in objective["items"]:
					owner.pack.remove_item(item_id)
			entry["done"] = true
			# Handed in, it's no longer followed (PIX-239): the story leads.
			Journal.let_go(owner.progression)
			var reward: Dictionary = quest["reward"]
			var gold := owner.pack.earn(0 if left == quest["id"] else int(reward["gold"]))
			var level_line := owner.spoils.earn_xp(int(reward["xp"]))
			if reward.has("itemId"):
				_give(reward["itemId"])
			# A recruit's story ends with them moving to town (PIX-148).
			if quest.has("settles") and quest["settles"] not in owner.settlement.settlers:
				owner.settlement.settlers.append(quest["settles"])
				owner.last_deed = {"kind": "settler", "settler": String(Town.recruit(quest["settles"])["name"]).get_slice(" the ", 0)}
				owner.settlers_changed.emit()
			owner.pack_changed()
			owner.save_now()
			# Quests.pay's words, not the floats': French keeps a number with
			# its unit, a no-break space between them (PIX-471).
			var paid: Array[String] = []
			if gold > 0:
				paid.append("+" + Text.t("%d gold") % gold)
			paid.append("+" + Text.t("%d XP") % int(reward["xp"]))
			# The item the accept line promised (PIX-614: A First Brew's potion).
			if reward.has("itemId"):
				paid.append(Catalog.item_name(reward["itemId"]))
			# The thanks are the talk's (PIX-571: the plate alone had them, under
			# the giver's idle lines); the plate keeps them only when the talk
			# didn't show them (`thanked`: Maren's relic story, a settler's).
			var done := Text.t("Quest complete: %s. %s.") % [quest["name"], ", ".join(paid)]
			if thanked != quest["id"]:
				done = Text.t("Quest complete: %s. %s. \u201c%s\u201d") % [quest["name"], ", ".join(paid), Quests.thanks(quest, owner.progression.hunted)]
			return done + ("\n" + level_line if level_line != "" else "")
		# The label as written (PIX-567), right after the colon where its
		# capital reads (lower-cased it read "seam warden laid low"; after the
		# count it read "0/3 Slimes flattened"), the count last.
		return Text.t("%s: %s, %d/%d.") % [
			quest["name"], objective["label"], Quests.progress(quest, entries, owner.pack.items), objective["count"],
		]
	return ""


## Maren's tin is opened (PIX-253): the letters still to deliver go in the
## satchel (the pack), their quests taken; those whose keepsake is already won stay with
## her, answered. Her own ask comes with them - the relics home, the five's
## errands in the Reach open. The tin is kept in the story ledger. Returns
## what the pack holds now, "" when the tin was found already (or the night
## isn't over).
func open_tin() -> String:
	if not Letters.tin_waits(owner.progression):
		return ""
	owner.mark_seen(Letters.scene_id())
	var given: Array[String] = []
	for quest: Dictionary in Letters.all():
		if owner.progression.quests.has(quest["id"]) or Letters.delivered(quest, owner.progression):
			continue
		owner.progression.quests[quest["id"]] = {"progress": 0, "done": false}
		owner.pack.add_item(quest["objective"]["itemId"])
		given.append(quest["objective"]["itemId"])
	if tin_gives_relics():
		owner.progression.quests[Relics.quest_id()] = {"progress": Keepsakes.handed(owner), "done": false}
	owner.pack_changed()
	owner.save_now()
	# The satchel is the journal's main story (PIX-253 step 2): its key.
	return Controls.say(Letters.taken_line(given))


## Whether opening the tin gives Maren's own ask with the letters, the
## relics home (PIX-689: her talk over it then says so, or the journal's
## "Relics of the Five" came with no word of them).
func tin_gives_relics() -> bool:
	return not owner.progression.quests.has(Relics.quest_id()) and quest_open(Quests.by_id(Relics.quest_id()))


## Maren has told it all (PIX-253 step 8): her confession, at the shrine,
## the four keepsakes home. The fifth letter goes in the satchel, its quest
## taken, with her promise (once), and the mountain's gate opens
## (Relics.gate_open). Returns what the pack holds now, "" when she had
## nothing to give.
func hear_out() -> String:
	if not Letters.fifth_due(owner.progression, owner.settlement):
		return ""
	owner.mark_seen(Letters.confession_id())
	var quest := Letters.fifth_quest()
	owner.progression.quests[quest["id"]] = {"progress": 0, "done": false}
	owner.pack.add_item(quest["objective"]["itemId"])
	if int(owner.pack.items.get(Relics.promise_id(), 0)) <= 0:
		owner.pack.add_item(Relics.promise_id())
	Journal.let_go(owner.progression)
	owner.pack_changed()
	owner.save_now()
	return String(Letters.fifth()["given"])


## A keepsake searched out of a burnt stead's ash (PIX-448): in the pack,
## its quest taken, to carry home as a letter is (deliver). Returns what
## rises (Gains), none when it was found already.
func salvage(quest: Dictionary) -> Dictionary:
	var gains := Gains.none()
	if owner.progression.quests.has(quest["id"]):
		return gains
	owner.progression.quests[quest["id"]] = {"progress": 0, "done": false}
	owner.pack.add_item(quest["objective"]["itemId"])
	Gains.add_item(gains, quest["objective"]["itemId"], 1)
	owner.pack_changed()
	owner.save_now()
	return gains


## The letter `npc_id` is owed now (PIX-253): a deliverTo quest taken, not
## yet handed over, its letter in the pack; {} otherwise.
func letter_for(npc_id: String) -> Dictionary:
	for quest: Dictionary in Quests.for_recipient(npc_id):
		if Quests.is_ready(quest, owner.progression.quests, owner.pack.items):
			return quest
	return {}


## The letter handed over (PIX-253): out of the pack, the quest done, its
## postage paid (the recipient paid the post, then). Returns the line to
## show, "" when `npc_id` is owed none.
func deliver(npc_id: String) -> String:
	var quest := letter_for(npc_id)
	if quest.is_empty():
		return ""
	var objective: Dictionary = quest["objective"]
	var post_was_open := owner.posting.is_open()
	owner.pack.remove_item(objective["itemId"], int(objective["count"]))
	owner.progression.quests[quest["id"]] = {"progress": int(objective["count"]), "done": true}
	Journal.let_go(owner.progression)
	var reward: Dictionary = quest["reward"]
	var gold := owner.pack.earn(int(reward.get("gold", 0)))
	var level_line := owner.spoils.earn_xp(int(reward.get("xp", 0)))
	owner.pack_changed()
	owner.save_now()
	# Quests.pay's words: French keeps a number with its unit (PIX-471).
	var paid: Array[String] = []
	if gold > 0:
		paid.append("+" + Text.t("%d gold") % gold)
	if int(reward.get("xp", 0)) > 0:
		paid.append("+" + Text.t("%d XP") % int(reward["xp"]))
	var done := Text.t("Delivered: %s.") % quest["name"]
	if not paid.is_empty():
		done = Text.t("Delivered: %s. %s.") % [quest["name"], ", ".join(paid)]
	# What comes home with the answer (PIX-254: Wenna's rope for the river
	# bridge, mended at the board), a story beat in the log. Nothing where the
	# mayor's crew has mended it already.
	if quest.has("postscript") and not Gates.is_open(Gates.by_id("bridge"), owner.progression, owner.settlement, owner.world.discovered):
		owner.noted.emit([String(quest["postscript"])])
	# Maren's first letter in Wenna's hands: word goes round that Pixelheim
	# has a courier, and the post box goes up on the square (PIX-320).
	if not post_was_open and owner.posting.is_open():
		owner.noted.emit([Post.opened_line(owner.progression)])
	# The keepsake already home, the family comes too (PIX-255: Wenna).
	for line: String in owner.holdings.come_home():
		done += " " + line
	return done + ("\n" + level_line if level_line != "" else "")


## The hero's answer to a quest that ends in a choice (PIX-192): the
## option's reward instead of the quest's, and the choice kept (the giver
## remembers it). Returns the plate's line, the quest's name and that pay
## ("" if not ready): the option's words are the talk's (PIX-600).
func choose(quest_id: String, option_id: String) -> String:
	var quest := Quests.by_id(quest_id)
	var entry: Dictionary = owner.progression.quests.get(quest_id, {})
	if not quest.has("choice") or entry.is_empty() or entry["done"] or not Quests.is_ready(quest, owner.progression.quests, owner.pack.items):
		return ""
	var option: Dictionary = {}
	for each: Dictionary in quest["choice"]["options"]:
		if each["id"] == option_id:
			option = each
	if option.is_empty():
		return ""
	if quest["objective"]["kind"] == "deliver":
		owner.pack.spend(quest["objective"]["itemId"], int(quest["objective"]["count"]))
	entry["done"] = true
	entry["choice"] = option_id
	# The giver's "after" waits for the next day (Quests.after_choice).
	entry["chosenOn"] = Gathering.day_of(owner.world.steps)
	owner.last_deed = {"kind": "choice", "of": "%s:%s" % [quest_id, option_id]}
	Pebbles.did("%s:%s" % [quest_id, option_id], owner)
	Journal.let_go(owner.progression)
	var reward: Dictionary = option["reward"]
	var gold := owner.pack.earn(int(reward.get("gold", 0)))
	var level_line := owner.spoils.earn_xp(int(reward.get("xp", 0)))
	if reward.has("itemId"):
		_give(reward["itemId"])
	owner.pack_changed()
	owner.save_now()
	# Quests.pay's words: French keeps a number with its unit (PIX-471).
	var paid: Array[String] = []
	if gold > 0:
		paid.append("+" + Text.t("%d gold") % gold)
	paid.append("+" + Text.t("%d XP") % int(reward.get("xp", 0)))
	if reward.has("itemId"):
		paid.append(Catalog.item_name(reward["itemId"]))
	var done := Text.t("Quest complete: %s. %s.") % [quest["name"], ", ".join(paid)]
	return done + ("\n" + level_line if level_line != "" else "")


## What a tale pays as it ends (Tales.go_on): `reward`'s gold, XP and `item`, and
## the plate's line, what was paid after `line`.
func pay(reward: Dictionary, line: String) -> String:
	var paid: Array[String] = []
	var gold := owner.pack.earn(int(reward.get("gold", 0)))
	if gold > 0:
		paid.append("+" + Text.t("%d gold") % gold)
	var level_line := owner.spoils.earn_xp(int(reward.get("xp", 0)))
	if int(reward.get("xp", 0)) > 0:
		paid.append("+" + Text.t("%d XP") % int(reward["xp"]))
	if reward.get("item", "") != "":
		_give(reward["item"])
		paid.append(Catalog.item_name(reward["item"]))
	owner.pack_changed()
	owner.save_now()
	if not paid.is_empty():
		line += " " + ", ".join(paid) + "."
	return line + ("\n" + level_line if level_line != "" else "")


## A reward's thing into the pack: gear a piece of its own, anything else on
## its stack. One of a kind is shown as it comes (LootPop.keepsake).
func _give(item_id: String) -> void:
	if not Catalog.item(item_id).has("slot"):
		owner.pack.add_item(item_id)
		return
	owner.pack.gear.append(InventoryState.create_gear(item_id))
	if Catalog.is_unique(item_id):
		owner.unique_given.emit(item_id)


## The hero's answer to a wayside moment (PIX-625, WaysideMoments) on
## `map_id`: what the option pays (gold, XP, a thing, the courier's book
## stamped on that place's page if it wasn't), the moment kept as done today,
## and news for the village when it is some. Returns the plate's line, ""
## when it was done already.
func wayside(moment_id: String, option_id: String, map_id: String) -> String:
	var moment := WaysideMoments.moment(moment_id)
	var option := WaysideMoments.option(moment, option_id)
	if option.is_empty() or owner.world.wayside.has(moment_id):
		return ""
	owner.world.wayside[moment_id] = Gathering.day_of(owner.world.steps)
	Pebbles.did(WaysideMoments.deed(moment_id, option_id), owner)
	if moment.get("news", false):
		owner.last_deed = {"kind": "wayside", "of": moment_id}
	var reward: Dictionary = option["reward"]
	var paid: Array[String] = []
	var gold := owner.pack.earn(int(reward.get("gold", 0)))
	if gold > 0:
		paid.append("+" + Text.t("%d gold") % gold)
	var level_line := owner.spoils.earn_xp(int(reward.get("xp", 0)))
	if int(reward.get("xp", 0)) > 0:
		paid.append("+" + Text.t("%d XP") % int(reward["xp"]))
	if reward.has("itemId"):
		_give(reward["itemId"])
		paid.append(Catalog.item_name(reward["itemId"]))
	var place := Post.place_of(map_id) if reward.get("stamp", false) else ""
	var stamped := ""
	if place != "" and not owner.post.stamps.has(place):
		owner.post.stamps[place] = Gathering.day_of(owner.world.steps)
		stamped = Text.t("New postmark: %s.") % Text.mid(Catalog.place_name(place))
	owner.pack_changed()
	owner.save_now()
	var said := Text.t("By the wayside: %s.") % ", ".join(paid) if not paid.is_empty() else ""
	said = (said + " " + stamped).strip_edges()
	return said + ("\n" + level_line if level_line != "" else "")


## An escort under way on `map_id` (PIX-192): {quest, def} for a taken
## escort quest whose wagon hasn't come through yet, {} otherwise. By map:
## Mirelle's wagon and Gunnar's can both wait, each on its own road.
func escort_due(map_id: String) -> Dictionary:
	for quest: Dictionary in Quests.escorts():
		var objective: Dictionary = quest["objective"]
		var entry: Dictionary = owner.progression.quests.get(quest["id"], {})
		if not entry.is_empty() and not entry["done"] and int(entry["progress"]) < int(objective["count"]):
			var def := Bestiary.escort(objective["escort"])
			if def["mapId"] == map_id:
				return {"quest": quest, "def": def}
	return {}


## The wagon is down: the escort's goal is met, the giver waits.
func escort_arrived(quest_id: String) -> void:
	var entry: Dictionary = owner.progression.quests.get(quest_id, {})
	if entry.is_empty():
		return
	entry["progress"] = int(Quests.by_id(quest_id)["objective"]["count"])
	owner.save_now()


## A quest against the clock (PIX-192): {quest, left} while one runs, {}.
func timed_run() -> Dictionary:
	for quest: Dictionary in Quests.timed():
		var entry: Dictionary = owner.progression.quests.get(quest["id"], {})
		if entry.has("left") and not entry["done"]:
			return {"quest": quest, "left": float(entry["left"])}
	return {}


## The clocks run while the world does (PIX-192): a timed quest's clock
## starts once its goods are in the pack and it's taken, stops when they
## leave it, and at nought the goods go back where they were found (their
## chest closes again). Returns {message, rearmed: chest ids}.
func tick_runs(delta: float) -> Dictionary:
	for quest: Dictionary in Quests.timed():
		var entry: Dictionary = owner.progression.quests.get(quest["id"], {})
		if entry.is_empty() or entry["done"]:
			continue
		# Its giver gone to live in Pixelheim (PIX-255: Old Pell, with the
		# ingot won), there's no racing the goods across the Reach: no clock.
		if owner.holdings.is_settled(String(quest["giver"])):
			entry.erase("left")
			continue
		var item: String = quest["objective"]["itemId"]
		var carried := int(owner.pack.items.get(item, 0)) > 0
		if not entry.has("left"):
			if carried:
				entry["left"] = float(quest["timed"]["seconds"])
				return {"message": String(quest["timed"]["start"]) % quest["timed"]["seconds"], "rearmed": []}
			continue
		if not carried:
			entry.erase("left")
			continue
		entry["left"] = float(entry["left"]) - delta
		if float(entry["left"]) > 0.0:
			continue
		entry.erase("left")
		owner.pack.remove_item(item, int(owner.pack.items.get(item, 0)))
		var rearmed: Array[String] = []
		for chest: Dictionary in Interactables._data()["chests"]:
			if chest.get("loot", {}).get("itemId", "") == item and chest["id"] in owner.world.opened_chests:
				owner.world.opened_chests.erase(chest["id"])
				rearmed.append(chest["id"])
		owner.pack_changed()
		owner.save_now()
		return {"message": quest["timed"]["lapse"], "rearmed": rearmed}
	return {"message": "", "rearmed": []}


## Another hero was loaded (GameState.apply): the last one's deliveries are
## no measure of this one's.
func forget_deliveries() -> void:
	_delivered.clear()


## A quest's progress for the battle log: "Reeds: 2/3.", or once it's all
## there, ready and to whom it's handed in.
func progress_line(quest: Dictionary, have: int) -> String:
	var count := int(quest["objective"]["count"])
	if have >= count:
		return Text.t("%s: ready to hand in to %s.") % [quest["name"], Text.mid(String(Npcs.by_id(quest["giver"], owner.settlement.settlers).get("name", quest["giver"])))]
	return Text.t("%s: %d/%d.") % [quest["name"], have, count]


## How many of the kind `asked` hunts fell in the packs not home again yet.
func _lying(asked: Dictionary) -> int:
	var kinds: Array = [asked["monsterId"]] + asked.get("also", [])
	var felled := 0
	for kind: String in kinds:
		felled += int(owner.progression.felled.get(kind, 0))
	var down := Bestiary.all_spawns().filter(func(spawn: Dictionary) -> bool:
		return spawn.get("species", "") in kinds and Packs.is_down(owner.world, spawn["id"]))
	return mini(felled, down.size() * Packs.SIZE)


## The soldier `id` of Greyhold's garrison told that the watch is over: kept in
## the story ledger, and counted for whoever asked for the old guard's rest.
## The XP it taught, 0 told twice.
func relieve(id: String) -> int:
	if Garrison.relieved(id, owner.progression):
		return 0
	owner.mark_seen(Garrison.LEDGER + id)
	var lines := owner.spoils.count_for_quests({"id": Garrison.GUARD})
	var xp := Garrison.taught(owner.hero.level)
	var level_line := owner.spoils.earn_xp(xp)
	if level_line != "":
		lines.append(level_line)
	if not lines.is_empty():
		owner.noted.emit(lines)
	return xp


## Deliveries' progress as their items come and go: "Reeds: 2/3." in the
## battle log, and "ready" once all are there. `announce` false only takes
## the measure (after a load, or as a quest is taken).
func note_deliveries(announce := true) -> void:
	var lines: Array[String] = []
	for quest: Dictionary in Quests.all():
		var entry: Dictionary = owner.progression.quests.get(quest["id"], {})
		if quest["objective"]["kind"] != "deliver" or entry.is_empty() or entry["done"]:
			_delivered.erase(quest["id"])
			continue
		var have := Quests.progress(quest, owner.progression.quests, owner.pack.items)
		var had := int(_delivered.get(quest["id"], have))
		_delivered[quest["id"]] = have
		if not announce or have <= had:
			continue
		lines.append(progress_line(quest, have))
	if not lines.is_empty():
		owner.noted.emit(lines)


## Whether a delivery taken still lacks some of `item_id`.
func still_asked(item_id: String) -> bool:
	return Quests.all().any(func(quest: Dictionary) -> bool:
		var entry: Dictionary = owner.progression.quests.get(quest["id"], {})
		var objective: Dictionary = quest["objective"]
		return objective["kind"] == "deliver" and objective["itemId"] == item_id and not entry.is_empty() and not entry["done"] and Catalog.held(owner.pack.items, item_id) < int(objective["count"]))


## The errand in hand that spending `costs` (item id -> count) would set
## back (PIX-206): {quest, item}, or {} when none is touched.
func delivery_dip(costs: Dictionary) -> Dictionary:
	for quest: Dictionary in Quests.all():
		var kept := Quests.kept_for(quest, owner.progression.quests)
		for item_id: String in kept:
			if costs.has(item_id) and _dips(item_id, int(kept[item_id]), costs):
				return {"quest": quest["name"], "item": Catalog.item_name(item_id)}
	return {}


## Whether `what` is the very piece a giver handed the goods over for: then
## nothing else has a say (Hilda's own bench refused her three reeds, the inn
## wanting as many).
func _handed_for(what: String) -> bool:
	return Quests.all().any(func(quest: Dictionary) -> bool:
		return quest.has("gives") and not Quests.kept_for(quest, owner.progression.quests).is_empty() \
			and _story_bill({"kind": "questDone", "questId": quest["id"]}).get("what", "") == what)


## The step of the story's chapter that spending `costs` on `what` would
## leave short, {step, item}, or {}: what its roofs and brews still ask is
## added up. The first day's marsh holds the inn's reeds and the brew's, no
## more: Odo's roof mended first, the story waited for a lucky drop.
func story_dip(what: String, costs: Dictionary) -> Dictionary:
	var chapter: int = MainQuest.next_step(owner.progression, owner.settlement).get("chapter_number", 0)
	var asked := {}
	var dip := {}
	for step: Dictionary in MainQuest.steps():
		if int(step["chapter_number"]) != chapter or MainQuest.is_met(step, owner.progression, owner.settlement):
			continue
		var bill := _story_bill(step["when"])
		if bill.get("what", "") == what:
			return {}  # the story's own spend is what they are for
		for item_id: String in bill.get("needs", {}):
			asked[item_id] = int(asked.get(item_id, 0)) + int(bill["needs"][item_id])
			if dip.is_empty() and costs.has(item_id) and _dips(item_id, asked[item_id], costs):
				dip = {"step": step["text"], "item": Catalog.item_name(item_id)}
	return dip


## What a story step takes, {what, needs}: its project's cost, or what its
## quest's piece is made of until it is made; {} for any other.
func _story_bill(when: Dictionary) -> Dictionary:
	if when["kind"] == "project":
		return {"what": "project:" + String(when["projectId"]), "needs": Town.project(when["projectId"])["cost"]["items"]}
	if when["kind"] != "questDone":
		return {}
	var objective: Dictionary = Quests.by_id(when["questId"])["objective"]
	if objective["kind"] != "craft" or int(owner.progression.crafted.get(objective["itemId"], 0)) >= int(objective["count"]):
		return {}
	for recipe: Dictionary in Economy.recipes():
		if recipe["itemId"] == objective["itemId"]:
			return {"what": "craft:" + String(recipe["id"]), "needs": recipe["needs"]}
	return {}


## Whether spending `costs` leaves fewer of `count` asked than there are now.
func _dips(item_id: String, count: int, costs: Dictionary) -> bool:
	var have := Catalog.held(owner.pack.items, item_id)
	return mini(count, have - int(costs[item_id])) < mini(count, have)


## Before the board or a workbench takes what an accepted delivery needs
## (PIX-206), or a step of the story, it asks: the first try returns the
## question, the same again within a few seconds goes ahead (""). `what`
## names the spend.
func ask_before_dip(what: String, costs: Dictionary) -> String:
	if _handed_for(what):
		return ""
	var dip := delivery_dip(costs)
	var story := story_dip(what, costs) if dip.is_empty() else {}
	if dip.is_empty() and story.is_empty():
		return ""
	var now := GameClock.seconds()
	if _dip_asked == what and now - _dip_asked_at <= DIP_CONFIRM_SECONDS:
		_dip_asked = ""
		return ""
	_dip_asked = what
	_dip_asked_at = now
	if dip.is_empty():
		return Text.t("The story needs it: %s (%s). Do it again to go ahead.") % [story["item"], story["step"]]
	return Text.t("That uses what %s needs (%s). Do it again to go ahead.") % [dip["quest"], dip["item"]]


## A deed newly done (PIX-219): kept, its medal in the pack, the log told in
## one line (PIX-343: two lines of it stood over the screen; the medal is on
## the journal's Feats page).
func note_deeds() -> void:
	var lines: Array[String] = []
	for deed: Dictionary in Deeds.all():
		if deed["id"] in owner.progression.deeds or not Deeds.met(deed, owner.hero, owner.pack, owner.progression, owner.settlement, owner.post):
			continue
		owner.progression.deeds.append(deed["id"])
		owner.pack.add_item(deed["itemId"])
		lines.append(Text.t("Feat: %s") % Text.t(deed["name"]))
	if not lines.is_empty():
		owner.mark_dirty()
		Sound.play("feat")
		owner.noted.emit(lines)


## The Night of Ash moves on when the survivor whose turn it is has spoken:
## Bram freed, Sela's bandages (she heals), the letter in Maren's hands, and
## then the dawn (the world plays it, then calls finish_prologue).
func _prologue_talk(npc_id: String) -> void:
	# A hero waiting to wear a cap they no longer have (PIX-344: one let go
	# before it was kept) gets another from Sela.
	if owner.progression.prologue == Prologue.CAP and Prologue.step_of(npc_id) == Prologue.SELA \
			and not owner.pack.gear.any(func(piece: Dictionary) -> bool: return Catalog.item(piece["itemId"]).get("slot", "") == "head"):
		_give_cap()
		return
	if Prologue.step_of(npc_id) != owner.progression.prologue:
		return
	match owner.progression.prologue:
		Prologue.SELA:
			owner.make_whole()
			# And a cap to wear (PIX-197: the pack and worn gear, taught).
			_give_cap()
		Prologue.MAREN:
			owner.pack.remove_item("chancellors_letter")
			owner.pack_changed()
			owner.prologue_dawn.emit()
			return
	prologue_on()


func _give_cap() -> void:
	owner.pack.gear.append(InventoryState.create_gear(String(Prologue.data()["cap"]["itemId"])))
	owner.pack_changed()
	owner.message.emit(String(Prologue.data()["cap"]["given"]))


## The scavenger at the gate fell: its pouch, and on to the village.
func prologue_pouch() -> String:
	if owner.progression.prologue != Prologue.SCAVENGER:
		return ""
	owner.pack.add_item("potion_hp")
	owner.progression.prologue = Prologue.GATE
	owner.pack_changed()
	owner.save_now()
	return Controls.say(String(Prologue.data()["pouch"]))


## Through the gate into the burning village.
func prologue_reached_town() -> void:
	if owner.progression.prologue == Prologue.GATE:
		prologue_on()


## The night's next beat (Prologue.ORDER), saved.
func prologue_on() -> void:
	owner.progression.prologue = Prologue.next(owner.progression.prologue)
	owner.save_now()


## A wave of the night's foes is down (the hounds, the embers): on, with
## the line that says where to next.
func prologue_wave_cleared() -> String:
	var wave := Prologue.wave(owner.progression.prologue)
	if wave.is_empty():
		return ""
	prologue_on()
	return String(wave["cleared"])


## The hero did `action` with the night's wave up (PIX-506): when it is
## what the beat teaches (Prologue.teaches), on, with the line that says so
## and where to next; "" otherwise. The wave left standing says no more.
func prologue_did(action: String) -> String:
	if action == "" or Prologue.teaches(owner.progression.prologue) != action:
		return ""
	var wave := Prologue.wave(owner.progression.prologue)
	prologue_on()
	return String(wave["taught"])


## A burning home put out with the well's water (PIX-197); the line to say.
func prologue_douse(ruin: int) -> String:
	if owner.progression.prologue != Prologue.FIRES or ruin in owner.progression.prologue_doused:
		return ""
	owner.progression.prologue_doused.append(ruin)
	var fires: Dictionary = Prologue.data()["fires"]
	if owner.progression.prologue_doused.size() >= Prologue.fires_needed():
		prologue_on()
		return String(fires["done"])
	owner.save_now()
	return "%s (%d/%d)" % [fires["doused"], owner.progression.prologue_doused.size(), Prologue.fires_needed()]


## Dawn: the night is over and the game proper begins.
func finish_prologue() -> void:
	owner.progression.prologue = Prologue.DONE
	owner.progression.prologue_doused.clear()
	owner.world.steps = Prologue.dawn_steps()
	owner.pack.remove_item("chancellors_letter")
	owner.pack_changed()
	owner.save_now()


# ---- The Night of Bells (PIX-253 step 9) --------------------------------------

## Home after the run: the night begins. Its first beat, the clock to the
## middle of the night (it holds there: no time passes walking tonight),
## and Bram's imps asked of the hero if they weren't yet - the embers are
## imps, so the night finishes his errand. The night is saved as it goes
## (ProgressionState.bells, PIX-302 step 4): a save made tonight resumes at
## its beat, each beat a step of the story kept at once.
func bells_begin() -> void:
	var progress := owner.progression
	progress.bells = Bells.LANTERNS
	progress.bells_lit.clear()
	progress.bells_doused.clear()
	progress.bells_embers = 0
	owner.world.steps = Bells.night_start(owner.world.steps)
	var imps := String(Bells.embers().get("quest", ""))
	if imps != "" and not progress.quests.has(imps):
		progress.quests[imps] = {"progress": 0, "done": false}
	owner.mark_dirty()
	owner.save_now()


## The night's next beat: the lanterns lit, the embers and fires out.
func bells_on() -> void:
	if owner.progression.bells in [Bells.LANTERNS, Bells.EMBERS, Bells.HOLD]:
		owner.progression.bells += 1
		# The embers come over the roofs with their beat, all of them.
		if owner.progression.bells == Bells.EMBERS:
			owner.progression.bells_embers = Bells.ember_cells().size()
		owner.mark_dirty()
		owner.save_now()


## A word with someone out on the Night of Bells: the inn's shelter and
## Iva's tent make the hero whole again (their words for it); everyone
## else only talks. "" when nothing came of it.
func bells_talk(npc_id: String) -> String:
	if Ascent.running(owner.progression):
		return ""
	var job := Bells.job_of(npc_id, owner.settlement.settlers, owner.town_tier())
	if String(job.get("job", "")) in ["shelter", "heal"]:
		owner.make_whole()
		return String(job["said"])
	return ""


## Fafnyr stood down (PIX-253 step 9): the night is won, for good. The dawn
## and the collar go in the story ledger (the collar's is the night's end,
## Bells.over), holding the square earns its XP (banked now, its levels come
## with the day), and it's saved: a hero who quits while the scenes play
## wakes to the morning after. The world plays the scenes, then bells_day.
func bells_dawn() -> void:
	owner.progression.bells = Bells.DAWN
	owner.mark_seen(Bells.dawn_id())
	owner.mark_seen(Bells.collar_id())
	owner.mark_seen(Finale.WAY + Finale.HOLD)
	owner.hero.xp += int(Bells.fafnyr_spec()["xp"])
	owner.spoils.teach(int(Bells.fafnyr_spec()["xp"]))
	owner.save_now()


## The morning after the Night of Bells: the night over, the clock at its
## dawn, the song done, the levels the night earned, and the scale he left
## in the fountain, or the fountain it builds (only now: it came up behind him
## mid-scene). Returns what's said.
func bells_day() -> Array[String]:
	owner.progression.bells = Bells.NONE
	owner.mark_seen(Finale.HAND)
	owner.progression.bells_lit.clear()
	owner.progression.bells_doused.clear()
	owner.progression.bells_embers = 0
	owner.world.steps = Bells.morning(owner.world.steps)
	owner.settlement.bard_song = false
	# One that is only told pays nothing.
	if owner.told != "":
		return [Retell.doc()["kept"]]
	var line: String = (Ascent.words()["slept"] if Finale.way(owner.progression) == Finale.MARCH else Text.t("Pixelheim held: +%d XP.")) % int(Bells.fafnyr_spec()["xp"])
	if owner.spoils.grant_levels() > 0:
		line += " " + Text.t("Level up: you are now level %d.") % owner.hero.level
	var said: Array[String] = [line]
	var built := owner.holdings.scale_in_fountain()
	if built != "":
		said.append(built)
	else:
		owner.reveals.append("scale:")
	owner.pack_changed()
	owner.save_now()
	return said
