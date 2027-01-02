class_name Finale
extends RefCounted
## areas: story
## How the dragon's night came out, in the story ledger beside its end
## (Bells.over): the way the hero went about it (`finale:<way>`), and what became of
## his collar: in the hero's hands from that morning (HAND), then thrown away for good
## (THROWN), or kept on him (LEASH) until they take it off (OFF). Nobody kills him,
## whichever it is. A night from before the ways was held, and he went free.

const HOLD := "hold"
const MARCH := "march"
const SIT := "sit"
const WAYS: Array[String] = [HOLD, MARCH, SIT]
const WAY := "finale:"
const HAND := "collar:hand"
const THROWN := "collar:thrown"
const LEASH := "collar:leash"
const OFF := "collar:off"


## The way it went, "" before it is over.
static func way(progression: ProgressionState) -> String:
	if not Bells.over(progression):
		return ""
	for one in [SIT, MARCH]:
		if WAY + one in progression.story_seen:
			return one
	return HOLD


## Whether Fafnyr goes where he likes: the night over, and no chain kept.
static func is_free(progression: ProgressionState) -> bool:
	return Bells.over(progression) and not leashed(progression)


static func leashed(progression: ProgressionState) -> bool:
	return LEASH in progression.story_seen and OFF not in progression.story_seen


## Whether the collar is in the hero's hands, and it's theirs to say. Never in a game
## whose night was over before anybody could be asked: he has been free since.
static func in_hand(progression: ProgressionState) -> bool:
	return HAND in progression.story_seen and THROWN not in progression.story_seen and LEASH not in progression.story_seen
