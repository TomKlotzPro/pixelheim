class_name Tracks
## areas: town travel story field +overworld*
## Hortense's story, which nothing announces: no arrow, no mark over a head, no
## Next line. Somebody small takes a sausage from Sela every night; Hortense,
## who sells animals, sits by a cart that lost its wheel, round the corner of the
## village's wall. From the Hamlet on, once the inn stands, its clues lie about to
## be met in any order, or never: small prints by the inn's back wall each morning,
## a dropped sausage on the path, Sela's grumbling, yaps by the cart at night. The
## journal writes its page once one of them is found. She waits by the cart until
## her shop is built (her row in npcs.json, its `until`). Pure rules; the words
## are story.json's `hortense`, what is drawn is TracksLayer's.

## Her row in npcs.json by the cart; at her counter she has her own, `hortense`.
const ID := "reach_hortense"
## What the story ledger keeps: the prints followed, the sausage picked up,
## Sela overheard, the yaps heard, Hortense spoken to; and Hortense won over, which
## puts her shop on the projects board.
const PRINTS := "tracks_prints"
const SAUSAGE := "tracks_sausage"
const GRUMBLE := "tracks_grumble"
const YAPS := "tracks_yaps"
const FOUND := "tracks_cart"
const MET := "hortense_met"
const CLUES: Array[String] = [PRINTS, SAUSAGE, GRUMBLE, YAPS, FOUND, MET]
## The hours the prints lie there, in minutes: from first light to noon.
const FROM := 5 * 60
const NOON := 12 * 60


static func words() -> Dictionary:
	return Text.doc("story")["hortense"]


## Whether she is by her cart: the inn stands, her shop doesn't.
static func waiting(progression: ProgressionState, settlement: SettlementState) -> bool:
	var her := Npcs.by_id(ID, [])
	return progression.prologue == Prologue.DONE and settlement.town_tier >= int(her["minTownTier"]) \
			and MainQuest.holds(her["when"], progression, settlement) and not MainQuest.holds(her["until"], progression, settlement)


## Whether last night's prints lie on the ground at `minute` of the day: each
## morning till somebody has followed them, or has found who left them.
static func printed(progression: ProgressionState, settlement: SettlementState, minute: int) -> bool:
	return minute >= FROM and minute < NOON and unsolved(progression, settlement) and PRINTS not in progression.story_seen


## Whether the dropped sausage still lies on the path.
static func dropped(progression: ProgressionState, settlement: SettlementState) -> bool:
	return waiting(progression, settlement) and SAUSAGE not in progression.story_seen and MET not in progression.story_seen


## Whether it is still a puzzle, for Sela to grumble about and the dark to yap in:
## she waits, and nobody has spoken to her.
static func unsolved(progression: ProgressionState, settlement: SettlementState) -> bool:
	return waiting(progression, settlement) and FOUND not in progression.story_seen and MET not in progression.story_seen


## Its page in the journal, {title, step, detail}: {} before anything is found
## and once her shop stands. Once she has been spoken to it is no riddle any
## more, and it says where to look.
static func page(progression: ProgressionState, settlement: SettlementState) -> Dictionary:
	if not CLUES.any(func(clue: String) -> bool: return clue in progression.story_seen) or not waiting(progression, settlement):
		return {}
	var part := "met" if MET in progression.story_seen else "clue"
	if part == "clue" and FOUND in progression.story_seen:
		part = "carried" if SAUSAGE in progression.story_seen else "cart"
	return {"title": words()["title"]}.merged(words()[part])
