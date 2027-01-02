class_name MainQuest
## areas: story quest
## The main quest (PIX-144): chapters of steps read from the save, so the
## game can always say what comes next - on the Next line, in the
## journal, from the elder and the mayor. Since PIX-253 it is the story of
## Maren's letters in eight chapters: the tin, a letter and its region's
## relic for each of the four, then the fifth letter up the mountain road
## (step 8), the Night of Bells (step 9: its beats, `bells` steps met while
## the night runs past them or once it's over) and home (step 10: Morvax's
## choice, a `chosen` step met once an ending is in the story ledger); then,
## after the credits, a short last chapter: the first lamp (FirstLamp). A
## step the story hasn't written yet would be `unbuilt`, never met, with
## the honest card (`continued`) where it waits.
## A step is met by the save's own records (a quest taken or kept, a letter
## delivered, a project, a settler, a scene seen, a named foe down); the
## next step is the first unmet one after the furthest met, so a hero who
## runs ahead is never sent back for a side errand. Optional steps (errands
## and village projects) never count as the furthest: a town grown before
## its hero went deep doesn't skip the mountain. Pure, over
## progression.json's "mainQuest"; Phase 2's village projects slot in as
## more kinds of step. (The old mountain's floors, which met steps by an
## `or` and skipped a chapter for a hero who slew Fafnyr there, left with
## the old saves, PIX-319.)


static func _doc() -> Dictionary:
	return Text.doc("progression")["mainQuest"]


static func chapters() -> Array:
	return _doc()["chapters"]


## Every step in order, each with its chapter's title and number.
static func steps() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for index in chapters().size():
		var chapter: Dictionary = chapters()[index]
		for step: Dictionary in chapter["steps"]:
			var entry := step.duplicate()
			if chapter.has("opens"):
				entry["opens"] = chapter["opens"]
			entry["any_order"] = chapter.get("anyOrder", false) and not step.get("inOrder", false)
			entry["chapter"] = chapter["title"]
			entry["chapter_number"] = index + 1
			out.append(entry)
	return out


## A step by its id, {} if there is none.
static func step(step_id: String) -> Dictionary:
	return Catalog.one(steps(), step_id)


## Whether the save has met a step: its condition, and its chapter's `opens`
## first (a hero down the Vault before Morvax has his answer still owes it).
static func is_met(step: Dictionary, progression: ProgressionState, settlement: SettlementState) -> bool:
	return (not step.has("opens") or _holds(step["opens"], progression, settlement)) and _holds(step["when"], progression, settlement)


## Whether a condition written as a step's is met by the save (the Kings'
## Vault's door asks this way, PIX-257).
static func holds(when: Dictionary, progression: ProgressionState, settlement: SettlementState) -> bool:
	return _holds(when, progression, settlement)


## Whether every step of chapter `number` (from 1) is met, its optional
## errands aside: the chapter is done. A chapter with no step yet isn't.
static func chapter_done(number: int, progression: ProgressionState, settlement: SettlementState) -> bool:
	var asked: Array = chapters()[number - 1]["steps"].filter(func(step: Dictionary) -> bool: return not step.get("optional", false))
	return not asked.is_empty() and asked.all(func(step: Dictionary) -> bool: return is_met(step, progression, settlement))


## Whether a step's condition holds for the save (`when`).
static func _holds(when: Dictionary, progression: ProgressionState, settlement: SettlementState) -> bool:
	match String(when["kind"]):
		"questTaken":
			return progression.quests.has(when["questId"])
		"questDone":
			return progression.quests.get(when["questId"], {}).get("done", false)
		"townTier":
			return settlement.town_tier >= int(when["tier"])
		"settler":
			return when["settlerId"] in settlement.settlers
		"settlers":
			return settlement.settlers.size() >= int(when["count"])
		"animal":
			# One of Hortense's walks with the hero (Pets).
			return Pets.beside(settlement) != ""
		"project":
			return when["projectId"] in Town.done_projects(settlement)
		"seen":
			return when["sceneId"] in progression.story_seen
		"hunted":
			# A relic's chapter boss laid low (PIX-170).
			return when["named"] in progression.hunted
		"relieved":
			# Greyhold's last watch told that it's over; or its captain
			# beaten in a save from before anybody could be told.
			return Garrison.over(progression)
		"delivered":
			# One of Maren's letters handed over, or its keepsake already
			# won: a hero who ran ahead is never sent back with it (PIX-253).
			return Letters.delivered(Quests.by_id(when["questId"]), progression)
		"bells":
			# A beat of the Night of Bells (PIX-253 step 9): met while the
			# night runs past it, or once the collar is off.
			return Bells.step_met(when, progression)
		"choice":
			# A side story's answer given (PIX-623): what it put in the
			# world, a villager's lines, a thread of the Post.
			return String(progression.quests.get(when["questId"], {}).get("choice", "")) == String(when["option"])
		"leashed":
			# The old kings' collar kept on him, for now (Finale); `not`, and he is where he likes.
			return Finale.leashed(progression) != bool(when.get("not", false))
		"chosen":
			# Morvax's choice made (PIX-253 step 10): one of his two
			# endings in the story ledger, or the `ending` named.
			var ending := Story.ending_of(progression.story_seen)
			return ending == String(when["ending"]) if when.has("ending") else ending != ""
		"posted":
			# Pieces of the Post, every one delivered.
			return when["pieces"].all(func(id: String) -> bool: return id in progression.post.delivered)
		"guards":
			# That many names signed at the crown's council table (Guard).
			return Guard.serving(progression.story_seen).size() >= int(when["count"])
		"freed":
			# A foe's camp the crown's troops have freed (Realm).
			return Realm.is_free(when["campId"], settlement)
		"joined":
			# A place of the realm.
			return Realm.has_joined(when["placeId"], settlement)
		"kept":
			# What that place was promised, done.
			return Realm.has_joined(when["placeId"], settlement) and not Realm.owed(when["placeId"], settlement)
		"owed":
			# Or not yet, `days` later at least.
			return Realm.owed(when["placeId"], settlement) and Gathering.day_of(GameState.world.steps) >= int(settlement.realm["joined"][when["placeId"]]["day"]) + int(when.get("days", 0))
		"feast":
			# The evening of it is today: a season's feast on the square (Almanac).
			return Almanac.feast(progression, settlement, Gathering.day_of(GameState.world.steps)) != ""
		"unbuilt":
			# A step the story hasn't written yet (PIX-253 steps 8 and 9
			# had home waiting so, until step 10 wrote it): never met.
			return false
		"road":
			# A gate open to this hero, by the story or by their name (Gates).
			return Gates.is_open(Gates.by_id(when["gateId"]), progression, settlement, GameState.world.discovered)
		"chapterDone":
			# A whole chapter told (PIX-257: the Night of Bells, the dragon
			# freed, opens the Kings' Vault).
			return chapter_done(int(when["chapter"]), progression, settlement)
	push_warning("MainQuest: unknown step kind %s" % when["kind"])
	return false


## The step to do next, or {} when the story is done; without `errands`, the
## next the story can't go on without. Of Maren's letters the first still to
## carry, but a road begun is gone down to its end before another's. A step put
## off may have other words by then (`late`: Maren's house stands again, and her
## tin is still to come out of it).
static func next_step(progression: ProgressionState, settlement: SettlementState, errands := true) -> Dictionary:
	var all := steps()
	var reach := _reach(all, progression, settlement)
	var next := {}
	for index in all.size():
		var step := all[index]
		if _is_past(index, step, reach) or is_met(step, progression, settlement) or step.get("optional", false) and (not errands or _too_soon(step, progression, settlement)):
			continue
		var begun: bool = step["any_order"] and reach.has(step["chapter_number"])
		if next.is_empty() or begun:
			next = step
		if begun or not step["any_order"]:
			break
	var late: Dictionary = next.get("late", {})
	return next.merged(late, true) if not late.is_empty() and _holds(late["once"], progression, settlement) else next


## Whether an errand asks for a work that isn't on the board yet: the village's
## age comes when it comes, and the story goes on without.
static func _too_soon(step: Dictionary, progression: ProgressionState, settlement: SettlementState) -> bool:
	if step["when"]["kind"] != "project":
		return false
	var age := Town.age_of(step["when"]["projectId"])
	return age > Town.current_age(settlement) or not Town.age_blockers(age, progression, settlement).is_empty()


## The chapter a hero is in: 0 on the Night of Ash, one past the last once the
## story is told.
static func chapter_at(progression: ProgressionState, settlement: SettlementState) -> int:
	if progression.prologue != Prologue.DONE:
		return 0
	var next := next_step(progression, settlement)
	return int(next["chapter_number"]) if not next.is_empty() else chapters().size() + 1


## The number a chapter is told by. Maren's letters go out in any order, so their
## chapters are counted as they were begun (their pages lie in the ledger in that
## order; one begun before there were pages goes by its place): nobody reads
## « Chapter 3 » before a 2.
static func told_as(number: int, progression: ProgressionState, settlement: SettlementState) -> int:
	var roads := range(1, chapters().size() + 1).filter(func(at: int) -> bool: return chapters()[at - 1].get("anyOrder", false))
	if number not in roads:
		return number
	var reach := _reach(steps(), progression, settlement)
	var own := progression.story_seen.find(card_id(number))
	var before := roads.filter(func(at: int) -> bool:
		var page := progression.story_seen.find(card_id(at))
		return at != number and (page < own or own < 0 if page >= 0 else at < number and reach.has(at)))
	return int(roads[0]) + before.size()


## How far the story has gone: the place of the last step met that is no errand
## (`optional`), of them all (0), of those told in the story's order (-1), and of
## each chapter by its number.
static func _reach(all: Array[Dictionary], progression: ProgressionState, settlement: SettlementState) -> Dictionary:
	var reach := {}
	for index in all.size():
		if not all[index].get("optional", false) and is_met(all[index], progression, settlement):
			reach[0] = index
			reach[int(all[index]["chapter_number"])] = index
			if not all[index]["any_order"]:
				reach[-1] = index
	return reach


## Whether the story has gone on past `step`, met or not. An errand left behind
## (the first brew) holds back nobody. Maren's four letters go out in any order
## (`anyOrder`, their chapters'): one carried to the Frostgate first leaves the
## others to carry, until their keepsakes are home.
static func _is_past(index: int, step: Dictionary, reach: Dictionary) -> bool:
	if step["any_order"] and not step.get("optional", false):
		return index < maxi(reach.get(-1, -1), reach.get(step["chapter_number"], -1))
	return index < reach.get(0, -1)


## The same of a step by its id.
static func passed(step_id: String, progression: ProgressionState, settlement: SettlementState) -> bool:
	var all := steps()
	var index := all.find_custom(func(entry: Dictionary) -> bool: return entry["id"] == step_id)
	return _is_past(index, all[index], _reach(all, progression, settlement))


## The honest card's chapter (PIX-253 step 8: "To be continued: the Night
## of Bells.", then "...: Coming Home." until step 10 wrote it, and none
## since): once the fifth letter is delivered, the title of the
## chapter where the story runs out for this hero - the one its next step
## waits in while that step isn't written (`unbuilt`), or, with no step
## left, the first chapter that has none yet; "" while there's a step to
## take, or before the fifth letter.
static func continued(progression: ProgressionState, settlement: SettlementState) -> String:
	if not progression.quests.get(Letters.fifth_quest()["id"], {}).get("done", false):
		return ""
	var step := next_step(progression, settlement)
	if not step.is_empty():
		return String(step["chapter"]) if step["when"]["kind"] == "unbuilt" else ""
	for number in range(1, chapters().size() + 1):
		if chapters()[number - 1]["steps"].is_empty():
			return title_of(number)
	return ""


## The card's word over the chapter's title: "To be continued".
static func continued_word() -> String:
	return String(_doc()["continued"])


## The chapter whose card is due (PIX-253 step 2: a card like the dawn's
## "Day one" as a chapter opens): the one the next step is in, once the
## Night of Ash is over, until its card has been shown; 0 when none is. Each
## is shown once, and the story ledger keeps it ("chapter_3"). A hero who runs ahead past a chapter, or loads a save from
## before the cards, sees only the card of the chapter they're in.
static func card_due(progression: ProgressionState, settlement: SettlementState) -> int:
	if progression.prologue != Prologue.DONE:
		return 0
	var step := next_step(progression, settlement)
	if step.is_empty():
		return 0
	var number := int(step["chapter_number"])
	return 0 if card_id(number) in progression.story_seen else number


## A chapter card's id in the story ledger.
static func card_id(number: int) -> String:
	return "chapter_%d" % number


## A chapter's title by its number, from 1.
static func title_of(number: int) -> String:
	return String(chapters()[number - 1]["title"])


## What its road asks, in the courier's own hand, under the title.
static func line_of(number: int) -> String:
	return String(chapters()[number - 1]["line"])


## The place whose postmark its page is struck with.
static func place_of(number: int) -> String:
	return String(chapters()[number - 1]["place"])


## What comes next, said: "Next: ...", or "" once the story is done.
static func objective(progression: ProgressionState, settlement: SettlementState) -> String:
	var step := next_step(progression, settlement)
	return Text.t("Next: %s") % step["text"] if not step.is_empty() else ""


## What the elder and the mayor say about it. Maren says it in her own
## words where the step names her (PIX-204), or nothing rather than "ask
## Maren" to her face.
static func hint(progression: ProgressionState, settlement: SettlementState, speaker := "") -> String:
	var step := next_step(progression, settlement)
	if step.is_empty():
		return String(_doc()["done"])
	if speaker == "elder":
		if step.has("elderHint"):
			return String(step["elderHint"])
		if "Maren" in String(step["hint"]):
			return ""
	return String(step["hint"])
