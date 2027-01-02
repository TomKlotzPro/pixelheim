class_name TaleBoat
## areas: travel story
## « Return to Sender » by its rules: the boat at the end of Saltmere's jetty from
## the day the Tidecaller is beaten, bare, and nobody's; what of her is there at each
## beat of her story (Tales, assets/data/tale_boat.json); when one may get in; and the
## patch the hero chose for her sail. Her sailing is Boat's.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const ID := "boat"
## The patches of her sail (tools/hand/boat.py): the first is in her own picture.
const PATCHES: Array[String] = ["blue", "yellow", "check"]
## Who comes down to the sea, and when he sits by it once he has been.
const PIKE := "mire_pike"


## Whether the hero has a boat: her story told, or a save whose boat had put them
## ashore on an isle before there was one.
static func owned(state: GameStateScript) -> bool:
	return Tales.told(ID, state) or state.progression.story_seen.any(func(entry: String) -> bool: return entry.begins_with(Offing.landed_mark("")))


## Whether she lies at the jetty at all.
static func lies(state: GameStateScript) -> bool:
	return owned(state) or Tales.begun(ID, state) or Tales.held == ID \
		or MainQuest.holds({"kind": "hunted", "named": "tidecaller"}, state.progression, state.settlement)


## Whether she has her mast and her sail.
static func rigged(state: GameStateScript) -> bool:
	return owned(state) or Tales.beat(ID, state).get("id", "") in ["river", "lesson", "ledger"]


## Whether one may get into her now: hers to sail, or a beat that is played in her.
static func boards(state: GameStateScript) -> bool:
	return owned(state) or Tales.beat(ID, state).get("id", "") == "ledger" or Tales.at(ID, "sit", state) or Tales.at(ID, "lesson", state)


static func patch(state: GameStateScript) -> String:
	var chosen := Tales.answer(ID, "sail", state)
	return chosen if chosen in PATCHES else PATCHES[0]


## Whether Old Pike is down at Saltmere, and so not in the fen.
static func pike_is_down(state: GameStateScript) -> bool:
	return Tales.at(ID, "lesson", state) or Tales.told(ID, state) and evening(state)


static func evening(state: GameStateScript) -> bool:
	return Crowd.about({"hours": [16, 19]}, DayNight.minute_of(state.world.steps))
