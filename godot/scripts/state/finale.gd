class_name Finale
extends RefCounted
## areas: story
## How the dragon's night came out, in the story ledger beside its end
## (Bells.over): the way the hero went about it (`finale:<way>`), and what became of
## his collar (`collar:leash` while the crown keeps the old kings' chain on him).
## Nobody kills him, whichever it is. A night from before the ways was held, and he
## went free.

const HOLD := "hold"
const MARCH := "march"
const SIT := "sit"
const WAYS: Array[String] = [HOLD, MARCH, SIT]
const WAY := "finale:"
const LEASH := "collar:leash"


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
	return LEASH in progression.story_seen
