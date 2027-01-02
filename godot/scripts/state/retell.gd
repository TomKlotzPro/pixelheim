class_name Retell
extends RefCounted
## areas: story night save
## The last night told another way (retell.json). Once the story is over Maren asks for
## it again, any evening, at the shrine: the hero tells one of its three ways
## (Finale.WAYS), and plays it in their own village with their own people. It is only
## told: GameState.tell keeps the hero's own game aside, whole, and every save holds that
## one. All that comes of it is `told:<way>` in the story ledger, the way's picture in
## the journal, once it is told to its end. Pure; features/retell plays it.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const TOLD := "told:"
## The order she asks them in.
const ASKED: Array[String] = [Finale.MARCH, Finale.SIT, Finale.HOLD]
## What the ledger keeps of that night and of what came of it, by how each begins.
const SINCE: Array[String] = [Finale.WAY, "collar:", Sit.MARK, "march:"]


static func doc() -> Dictionary:
	return Text.doc("retell")


static func of(way: String) -> Dictionary:
	return doc()["ways"][way]


## Whether Maren asks for it now: the story is over, and it is an evening; never with him
## on a chain at the end of the road (Finale).
static func may(state: GameStateScript) -> bool:
	return state.told == "" and state.progression.bells == Bells.NONE and Homecoming.chosen(state.progression) != "" and is_evening(state.world.steps) \
			and not Finale.leashed(state.progression)


## From the hour the village comes out on the square to the hour it goes to bed.
static func is_evening(steps: float) -> bool:
	return DayNight.is_dusk(steps) or Evenings.hour(steps)


## What there is left to tell, as she asks it: each way neither lived nor told, and any
## of them once all are. A night from before the ways had only the village on the square:
## it can be told with everybody.
static func left(progression: ProgressionState) -> Array[String]:
	var new := ASKED.filter(is_new.bind(progression))
	return new if not new.is_empty() else ASKED


static func is_new(way: String, progression: ProgressionState) -> bool:
	return Finale.WAY + way not in progression.story_seen and TOLD + way not in progression.story_seen


## Whether there is still a way nobody has told her: her mark says so (Npc).
static func wants(state: GameStateScript) -> bool:
	return may(state) and is_new(left(state.progression)[0], state.progression)


## Whether `way` has its picture in the journal: lived, or told to its end.
static func has(way: String, progression: ProgressionState) -> bool:
	return Finale.way(progression) == way or TOLD + way in progression.story_seen


## Whether what is being told is over, and the morning after about to come (World.go).
static func is_over(state: GameStateScript) -> bool:
	return state.told != "" and state.progression.bells == Bells.NONE and Bells.over(state.progression)


## What Maren says to `way`, the row of it: how it begins, or, for a hero without all it
## wants, what they have of it tonight.
static func word(way: String, state: GameStateScript) -> String:
	var alone := Army.groups(state.progression, state.settlement).is_empty()
	match way:
		Finale.SIT:
			return "sets" if Sit.left(state.progression).is_empty() else "unread"
		Finale.MARCH when not state.has_seen(Crowning.CROWNED):
			return "nobody" if alone else "crown"
	return "alone" if alone else "sets"


## The ledger, the letters and the satchel in hand as they stood the evening he came, for
## the way being told, and in them what this hero never had of it (`word`).
static func set_out(state: GameStateScript) -> void:
	var lent := word(state.told, state)
	var seen := state.progression.story_seen
	var since: Array[String] = [Bells.dawn_id(), Bells.collar_id(), Story.ending_scene(Homecoming.HOME), Story.ending_scene(Homecoming.STAY)]
	seen.assign(seen.filter(func(id: String) -> bool:
		return id not in since and not SINCE.any(func(begins: String) -> bool: return id.begins_with(begins))))
	# Whatever they are carrying to somebody waits for the morning, and no chapter opens over it.
	state.post.loads.erase("out")
	for number in MainQuest.chapters().size():
		state.mark_seen(MainQuest.card_id(number + 1))
	if lent in ["crown", "nobody"]:
		state.mark_seen(Crowning.CROWNED)
		Crowning.put_on(state, Town.crowning()["item"])
	if lent in ["alone", "nobody"]:
		for group: Dictionary in Army.all():
			for when: Dictionary in group["when"]:
				if when["kind"] == "joined":
					state.settlement.realm.get_or_add("joined", {})[when["placeId"]] = {"day": Gathering.day_of(state.world.steps), "kept": true}
	match state.told:
		Finale.HOLD:
			# The bells are rung: Maren doesn't ask about the quiet evening first.
			state.mark_seen(Sit.RUNG)
		Finale.MARCH:
			var letter := Letters.fifth_quest()
			state.mark_seen(Letters.confession_id())
			state.progression.quests[letter["id"]] = {"progress": 0, "done": false}
			state.pack.items[letter["objective"]["itemId"]] = 1
		Finale.SIT:
			for id in Sit.left(state.progression):
				if Quests.by_id(id).is_empty():
					state.mark_seen(id)
				else:
					state.progression.quests[id] = {"progress": 1, "done": true}
	state.make_whole()


## The hero's own game taken up again as it was; `to_the_end`, with the way's picture.
static func close(state: GameStateScript, to_the_end := false) -> void:
	var way := state.told
	state.unstage()
	if to_the_end and way != "":
		state.mark_seen(TOLD + way)
