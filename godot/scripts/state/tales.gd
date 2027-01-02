class_name Tales
extends RefCounted
## areas: story town quest
## The villagers' tales: each a story with one of them, a few beats over a few
## days, one file a tale (assets/data/tale_<id>.json, the first of them says how
## to read one). It begins by a talk, never expires, and the game never holds the
## hero for it; at the most one new one is offered a morning. The rules are here;
## who says what is Talks', the marks Npc's, the page Journal's, and what the
## world does of itself (a place reached, a thing looked at) features/tales/.
## Saved in the settlement's `tales`: {id: {beat, day, begun, answers, kept}}; the
## story ledger gets `tale:<id>:begun`, `tale:<id>:<answer>` and `tale:<id>` once
## told, so any `when` of kind `seen` can wait on them.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## Every tale, sorted. One whose file isn't there yet is simply not a tale.
const IDS := [
	"alchemy_1",
	"alchemy_2",
	"alchemy_3",
	"back_pay",
	"bakery",
	"boat",
	"cheese",
	"cooking_1",
	"cooking_2",
	"cooking_3",
	"dance",
	"den",
	"dinner",
	"dog",
	"duet",
	"farming_1",
	"farming_2",
	"farming_3",
	"fishing_1",
	"fishing_2",
	"fishing_3",
	"foraging_1",
	"foraging_2",
	"foraging_3",
	"geraniums",
	"hessa",
	"isle_gulls",
	"isle_letters",
	"joinery_1",
	"joinery_2",
	"joinery_3",
	"lamp",
	"last_bucket",
	"leaning_house",
	"mining_1",
	"mining_2",
	"mining_3",
	"pirates",
	"play",
	"sewing_1",
	"sewing_2",
	"sewing_3",
	"smithing_1",
	"smithing_2",
	"smithing_3",
	"woodcutting_1",
	"woodcutting_2",
	"woodcutting_3",
]
## What the story ledger, and the journal's thread, call a tale.
const KEY := "tale:"
## In a harness run, the one tale `--tale` names, its conditions taken as met, or
## NONE: no flow is about a tale it didn't ask for. "" in play.
const NONE := "-"
static var held := ""

## What a beat played in code says of itself as it goes (`with`, `text`), by the
## tale's id: a callable given the beat and the state (Duet.step).
static var tells: Dictionary[String, Callable] = {}

static var _rows: Array[Dictionary] = []
## Whoever a beat of a tale is with: the only heads worth asking for a mark.
static var _with := {}


static func all() -> Array[Dictionary]:
	if _rows.is_empty():
		for id: String in IDS:
			if FileAccess.file_exists("res://assets/data/tale_%s.json" % id):
				var tale := Text.doc("tale_" + id)
				_rows.append(tale)
				for beat: Dictionary in tale["beats"]:
					_with[beat.get("with", "")] = true
					_with.merge(beat.get("asks", {}))
				for who: String in tale.get("people", []):
					_with[who] = true
	return _rows


## The tables read again, in the language spoken (Text.forget).
static func forget() -> void:
	_rows = []


static func by_id(id: String) -> Dictionary:
	return Catalog.one(all(), id)


# --- Where a tale stands -------------------------------------------------------

## The beat tale `id` stands at; {} for one not begun, or told. A save that stands at
## one the story no longer has takes it up from its first.
static func beat(id: String, state: GameStateScript) -> Dictionary:
	var stands: String = _record(id, state).get("beat", "")
	var beats: Array = [] if stands == "" else by_id(id).get("beats", [])
	if beats.is_empty():
		return {}
	var now := Catalog.one(beats, stands)
	if now.get("do", "") == "own" and tells.has(id):
		return now.merged(tells[id].call(now, state), true)
	return now if not now.is_empty() else beats[0]


static func begun(id: String, state: GameStateScript) -> bool:
	return _record(id, state).has("beat")


static func told(id: String, state: GameStateScript) -> bool:
	return state.has_seen(KEY + id)


static func told_today(id: String, state: GameStateScript) -> bool:
	return told(id, state) and int(_record(id, state).get("day", -1)) == _today(state)


## Whether tale `id` stands at beat `beat_id` and it can be done now.
static func at(id: String, beat_id: String, state: GameStateScript) -> bool:
	return due(id, state).get("id", "") == beat_id


## The beat tale `id` stands at if it can be done now: its `days` gone by, in its
## `hours`, its `when` met, what it takes in the pack; else {}.
static func due(id: String, state: GameStateScript) -> Dictionary:
	var now := beat(id, state)
	return now if not now.is_empty() and mornings(id, state) == 0 and _open(id, now, state) else {}


## How many mornings are still to come before the beat `id` stands at.
static func mornings(id: String, state: GameStateScript) -> int:
	var tale := _record(id, state)
	var today := _today(state)
	if int(tale.get("asked", -1)) == today:
		return 1
	return maxi(0, int(tale.get("day", 0)) + int(beat(id, state).get("days", 0)) - today)


## The answer given at beat `beat_id`, "" for none.
static func answer(id: String, beat_id: String, state: GameStateScript) -> String:
	return _record(id, state).get("answers", {}).get(beat_id, "")


## A small fact of the tale's own.
static func kept(id: String, key: String, state: GameStateScript, default: Variant = null) -> Variant:
	return _record(id, state).get("kept", {}).get(key, default)


## The one tale offered today, "" for none: of those not begun whose `when` holds,
## the first by `order`, the ones already put off behind the others. None on the
## day one was begun or put off, nor on the story's two nights. Whoever lives out at
## sea (`afar`) has no turn to wait for: once sailed to, and spoken `to`, they ask.
static func offered(state: GameStateScript, to := "") -> String:
	if state.progression.prologue != Prologue.DONE or state.progression.bells != Bells.NONE:
		return ""
	var waiting := all().filter(func(tale: Dictionary) -> bool:
		return held in ["", tale["id"]] and not tale.has("trade") and not begun(tale["id"], state) and _met(tale["id"], tale.get("when", []), state))
	for tale: Dictionary in waiting:
		if tale.get("afar", false) and tale["who"] == to and int(_record(tale["id"], state).get("asked", -1)) < _today(state):
			return tale["id"]
	for tale: Dictionary in state.settlement.tales.values():
		if int(tale.get("begun", tale.get("asked", -1))) >= _today(state):
			return ""
	waiting = waiting.filter(func(tale: Dictionary) -> bool: return not tale.get("afar", false))
	var turn := func(tale: Dictionary) -> Array: return [_record(tale["id"], state).get("asked", -1), tale["order"], tale["id"]]
	waiting.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return turn.call(a) < turn.call(b))
	return waiting[0]["id"] if not waiting.is_empty() else ""


## The next piece whoever teaches a trade would have the hero make (a tale's `trade`:
## {id, step}), "" for none: the one that is `_due`, at any time, beside the one tale of
## the day, and not asked twice of a day.
static func lesson(npc_id: String, state: GameStateScript) -> String:
	if state.progression.prologue != Prologue.DONE or state.progression.bells != Bells.NONE:
		return ""
	for tale: Dictionary in all().filter(func(one: Dictionary) -> bool: return held in ["", one["id"]]):
		if tale.has("trade") and tale["who"] == npc_id and not begun(tale["id"], state) and int(_record(tale["id"], state).get("asked", -1)) < _today(state) \
				and Trades.is_open(tale["trade"]["id"]) and _due(tale["trade"], state) and _met(tale["id"], tale.get("when", []), state):
			return tale["id"]
	return ""


## Whether the piece that gives this step is the hero's next: the one of the step after
## theirs. A trade a save of before knew as well as another (Trades' `from`) has all of
## its own still to show, in their order: nobody ever asked for them.
static func _due(gives: Dictionary, state: GameStateScript) -> bool:
	var after := int(gives["step"]) - 1 - Trades.step(gives["id"], state.hero)
	if not Trades.by_id(gives["id"]).has("from"):
		return after == 0
	return after <= 0 and all().all(func(tale: Dictionary) -> bool:
		var other: Dictionary = tale.get("trade", {})
		return other.get("id", "") != gives["id"] or int(other["step"]) >= int(gives["step"]) or told(tale["id"], state))


## Whoever a tale under way may have need of today: those its beat is with, its
## teller and its people. Nothing else has them stand elsewhere (Afternoons).
static func wanted(state: GameStateScript) -> Array:
	var out: Array = []
	for tale: Dictionary in all():
		var now := beat(tale["id"], state)
		if not now.is_empty() and mornings(tale["id"], state) == 0:
			out.append_array([now.get("with", ""), tale.get("who", "")] + now.get("asks", {}).keys() + tale.get("people", []))
	return out


# --- What changes it -----------------------------------------------------------

## On to the next beat, or to the one `to` names, past those whose `needs` don't
## hold. What the beat left takes is taken. Past the last one the tale is told:
## its reward is paid and the plate says so.
static func go_on(id: String, state: GameStateScript, to := "") -> void:
	if told(id, state):
		return
	var beats: Array = by_id(id)["beats"]
	var tale := _record(id, state)
	var from: Dictionary = beat(id, state) if tale.has("beat") else beats[0]
	var next: int = beats.find(_named(id, to)) if to != "" else beats.find(_named(id, from["id"])) + 1
	if next < 0:
		push_error("tale_%s.json has no beat %s" % [id, to])
		return
	if from["do"] == "give":
		state.pack.spend(from["item"], int(from.get("count", 1)))
		state.pack_changed()
	while next < beats.size() and not _needed(id, beats[next], state):
		next += 1
	if not tale.has("beat"):
		tale["begun"] = _today(state)
		state.mark_seen(KEY + id + ":begun")
		# Said yes to, the Next line leads there: a quest the hero follows keeps it.
		if state.progression.tracked in ["", Needs.KEY + KEY + id] or state.progression.tracked.begins_with(KEY):
			state.progression.tracked = KEY + id
	tale.erase("asked")
	tale["day"] = _today(state)
	tale["beat"] = beats[next]["id"] if next < beats.size() else ""
	state.settlement.tales[id] = tale
	state.mark_dirty()
	if next >= beats.size():
		state.mark_seen(KEY + id)
		if state.progression.tracked == KEY + id:
			state.progression.tracked = ""
		var lifts: Dictionary = by_id(id).get("trade", {})
		if not lifts.is_empty() and int(lifts["step"]) <= Trades.step(lifts["id"], state.hero):
			# Theirs already, from a save of before: a story, and no seal.
			lifts = {}
		if not lifts.is_empty():
			Trades.lift(lifts["id"], int(lifts["step"]), state.hero)
			Trades.fresh = lifts
		state.message.emit(state.questing.pay(by_id(id).get("reward", {}), Text.t("Story told: %s.") % by_id(id)["title"] if lifts.is_empty() else Trades.raised(lifts)))


## The `answer` given at beat `beat_id`: kept, and on to where it leads. One whose
## `to` is "" is only « not now »: nothing is kept, and it is asked again another day.
## One with `gold` is paid it there and then.
static func choose(id: String, beat_id: String, answer: String, state: GameStateScript) -> void:
	var option := Catalog.one(options(_named(id, beat_id)), answer)
	var tale := _record(id, state)
	state.settlement.tales[id] = tale
	if option.get("to", beat_id) == "":
		tale["asked"] = _today(state)
		state.mark_dirty()
		return
	(tale.get_or_add("answers", {}) as Dictionary)[beat_id] = answer
	state.mark_seen(KEY + id + ":" + answer)
	Pebbles.did(KEY + id + ":" + answer, state)
	state.pack.earn(int(option.get("gold", 0)))
	state.pack_changed()
	go_on(id, state, option.get("to", ""))


## Every answer beat `beat` may be given, whoever of those it `asks` is asked.
static func options(beat: Dictionary) -> Array:
	return beat.get("asks", {}).values().reduce(func(all_of: Array, one: Dictionary) -> Array: return all_of + one.get("choices", []), beat.get("choices", []))


## The beat `now` as it is with `npc_id`: its own, or theirs of those it `asks`; {}
## for somebody it isn't with.
static func _with_them(now: Dictionary, npc_id: String) -> Dictionary:
	if now.get("with", "") == npc_id:
		return now
	var theirs: Dictionary = now.get("asks", {}).get(npc_id, {})
	return {} if theirs.is_empty() else now.merged(theirs, true).merged({"with": npc_id}, true)


## Keeps a small fact of the tale's own: a number, a word, a list of them.
static func keep(id: String, key: String, value: Variant, state: GameStateScript) -> void:
	var tale := _record(id, state)
	(tale.get_or_add("kept", {}) as Dictionary)[key] = value
	state.settlement.tales[id] = tale
	state.mark_dirty()


# --- What is said, and where it leads --------------------------------------------

## What `npc_id` says for a tale now, {} for nothing: {tale, kind, lines}, `kind` a
## "beat" (theirs, with its `choices` and what it takes, `item`; `fresh` for a tale
## only offered), else "talk" (what they say of one meanwhile), else "after" (of one
## that is told: one of its lines a day, in turn).
static func word(npc_id: String, state: GameStateScript) -> Dictionary:
	var own := all().filter(func(tale: Dictionary) -> bool: return not _with_them(due(tale["id"], state), npc_id).is_empty())
	# A lesson can wait: what one has come to them about can't.
	var fresh := lesson(npc_id, state) if own.is_empty() else ""
	if fresh == "":
		fresh = offered(state, npc_id)
	if fresh != "" and by_id(fresh)["beats"][0]["with"] == npc_id and _open(fresh, by_id(fresh)["beats"][0], state):
		own.append(by_id(fresh))
	for tale: Dictionary in own:
		var now: Dictionary = tale["beats"][0] if tale["id"] == fresh else _with_them(due(tale["id"], state), npc_id)
		if now["do"] in ["talk", "give"]:
			# Asked once more after an answer that led nowhere, in fewer words.
			if now.has("again") and answer(tale["id"], now["id"], state) != "":
				now = now.merged({"lines": now["again"]}, true)
			return now.merged({"tale": tale["id"], "kind": "beat", "fresh": tale["id"] == fresh})
	for tale: Dictionary in all():
		var lines: Array = tale.get("talk", {}).get(beat(tale["id"], state).get("id", ""), {}).get(npc_id, [])
		if not lines.is_empty():
			return {"tale": tale["id"], "kind": "talk", "lines": lines}
	var after: Array = []
	for tale: Dictionary in all():
		# What its own feature had them think of today (`said`: who -> a key of theirs).
		if int(kept(tale["id"], "said_day", state, -1)) == _today(state) and kept(tale["id"], "said", state, {}).has(npc_id):
			return {"tale": "", "kind": "after", "lines": [tale["said"][npc_id][kept(tale["id"], "said", state)[npc_id]]]}
		if told(tale["id"], state):
			after.append_array(tale.get("after", {}).get(npc_id, []))
	return {} if after.is_empty() else {"tale": "", "kind": "after", "lines": [after[_today(state) % after.size()]]}


## What hangs over `npc_id`'s head for a tale (Quests.mark_for's words): "offer" for
## the one offered today, "ready" for a beat that waits for them, else "".
static func mark_for(npc_id: String, state: GameStateScript) -> String:
	all()
	if not _with.has(npc_id):
		return ""
	var said := word(npc_id, state)
	if said.get("fresh", false):
		# A lesson put off once is no longer waved about: they still have it.
		return "offer" if not by_id(said["tale"]).has("trade") or not _record(said["tale"], state).has("asked") else ""
	return "ready" if all().any(func(tale: Dictionary) -> bool: return not _with_them(due(tale["id"], state), npc_id).is_empty()) else ""


## Where tale `id` leads (Bearing's form): to the beat's place, or to whoever it is
## with, wherever they are at that hour; to what it takes while the pack lacks it.
## Nowhere until its morning comes.
static func lead(id: String, state: GameStateScript) -> Dictionary:
	var now := beat(id, state)
	if now.is_empty():
		return {}
	if id == LostLetters.TALE:
		now = LostLetters.lead(now, state)
	var title: String = by_id(id)["title"]
	var step: String = now.get("text", title)
	# What was to be made first is made: only the way there is left.
	if now.has("made") and _in_hand(now, state):
		step = now["made"]
	var out := {}
	var wait := mornings(id, state)
	if wait > 0 or now["do"] == "wait":
		step = Text.t("%s: tomorrow") % step if wait == 1 else Text.t("%s: in %d days") % [step, wait] if wait > 1 else step
		out = Bearing.at_place(title, step, "", Bearing.NOWHERE)
	elif now["do"] == "give" and not _in_hand(now, state):
		out = Bearing.at_goods(title, step, now["item"], int(now.get("count", 1)), state.progression, state.settlement, state.pack.items)
	elif (now.has("with") or kept(id, "seek", state, "") != "") and not now.has("at"):
		# Or to whoever its own feature has the hero look for (`seek`).
		out = Bearing.at_person(title, step, now.get("with", kept(id, "seek", state, "")), state.progression, state.settlement)
	else:
		out = Bearing.at_place(title, step, now.get("at", {}).get("mapId", ""), cell(now, state))
	# How far along it is, for a beat that counts (`progress`, as Bearing's).
	return out.merged({"row": KEY + id, "teller": by_id(id)["who"], "hint": " ".join([now.get("hint", ""), _left(id, now, state)]).strip_edges()}).merged({"progress": now.get("progress", out["progress"])}, true)


## Of a beat with `left`, whose envelopes are still to be handed over (the tale's
## `letters`, less those its `done` keeps), for the journal.
static func _left(id: String, beat: Dictionary, state: GameStateScript) -> String:
	if not beat.get("left", false):
		return ""
	var still: Array = by_id(id)["letters"].filter(func(one: Dictionary) -> bool: return one["id"] not in kept(id, "done", state, []))
	return Text.t("Still in the bag: %s.") % ", ".join(still.map(func(one: Dictionary) -> String: return Text.t("\"%s\"") % one["nick"]))


## Every tale under way, as the journal lists them: their leads.
static func leads(state: GameStateScript) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for tale: Dictionary in all():
		if not beat(tale["id"], state).is_empty():
			out.append(lead(tale["id"], state))
	return out


## The cell a beat is at, Bearing.NOWHERE for one that is at none; where it is instead
## once a work stands on its ground (its `once`: {work: cell}).
static func cell(beat: Dictionary, state: GameStateScript = null) -> Vector2i:
	var at: Dictionary = beat.get("at", {})
	var pair: Array = at.get("cell", [-1, -1])
	for work: String in at.get("once", {}) if state != null else {}:
		if work in state.settlement.projects:
			pair = at["once"][work]
	return Vector2i(int(pair[0]), int(pair[1]))


## The tale whose thing to look at now is on `at` of map `map_id`, "" for none.
static func looked_at(map_id: String, at: Vector2i, state: GameStateScript) -> String:
	for tale: Dictionary in all():
		var now := due(tale["id"], state)
		if now.get("do", "") == "look" and now["at"]["mapId"] == map_id \
				and (cell(now) == at or now["at"].get("cells", []).any(func(pair: Array) -> bool: return Vector2i(int(pair[0]), int(pair[1])) == at)):
			return tale["id"]
	return ""


## What the ledger `seen` holds of the tales, for the tables that wait on ids: the
## crowd's rows and the yards' pieces (`needs`, `till`).
static func ledger(seen: Array[String]) -> Array[String]:
	return seen.filter(func(entry: String) -> bool: return entry.begins_with(KEY))


## The same for a room's own table (RoomArt's `improved`): what a tale leaves there stands in the
## place of what stood there before it.
static func laid(seen: Array[String]) -> Dictionary:
	var out := {}
	for entry in ledger(seen):
		out[entry] = 1
	return out


# --- The rest ---------------------------------------------------------------------

## What the save keeps of tale `id`: a new record while it has none.
static func _record(id: String, state: GameStateScript) -> Dictionary:
	return state.settlement.tales.get(id, {})


static func _today(state: GameStateScript) -> int:
	return Gathering.day_of(state.world.steps)


static func _named(id: String, beat_id: String) -> Dictionary:
	return Catalog.one(by_id(id).get("beats", []), beat_id)


static func _open(id: String, beat: Dictionary, state: GameStateScript) -> bool:
	return (not beat.has("hours") or Crowd.about(beat, DayNight.minute_of(state.world.steps))) and _met(id, beat.get("when", []), state) \
		and (beat["do"] != "give" or _in_hand(beat, state))


static func _in_hand(beat: Dictionary, state: GameStateScript) -> bool:
	return Catalog.held(state.pack.items, beat["item"]) >= int(beat.get("count", 1))


## Whether every condition of `when`, one or a list, holds.
static func _met(id: String, when: Variant, state: GameStateScript) -> bool:
	return held == id or (when if when is Array else [when]).all(func(each: Dictionary) -> bool: return Npcs.beat_met(each, state.progression, state.settlement, state.post))


## Whether a beat is one of this hero's: the answer it `needs` was given.
static func _needed(id: String, beat: Dictionary, state: GameStateScript) -> bool:
	return not beat.has("needs") or answer(id, beat["needs"]["beat"], state) == beat["needs"]["answer"]
