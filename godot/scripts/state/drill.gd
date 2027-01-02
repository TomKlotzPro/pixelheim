class_name Drill
## areas: travel save +overworld*
## What an animal learns in Hortense's meadow without a fight (features/drill):
## the one beside the hero alone, a share of its present level by how well an
## exercise went, never past the hero's own level, and so many a day, then it has
## had enough. An exercise goes in passes, each taught as it is done, so that it
## is seen to learn. Kept in its own row of the save's `settlement.pets`:
## `drilled` {day, times}. Pure rules.

## Her meadow, at the corner of the village's wall where the paths meet, on the
## Reach: the cells nothing of the country's grows on, nor any day's patch.
const MAP := "overworld"
const MEADOW := Rect2i(25, 57, 10, 5)
const A_DAY := 3
## What a whole exercise is worth, in its present level: more for one a long way
## behind the hero.
const WORTH := 0.5
const WORTH_BEHIND := 1.0
const BEHIND := 5
## What a pass that went wrong still teaches: three good ones of three are the
## whole of it, half of them two thirds, none a third.
const POOR := 1.0 / 3.0
## Why it learns nothing now.
const TIRED := "tired"
const KNOWS := "knows"


## Whether her meadow is set out: Hortense met, or her shop built. By the cart's
## wheel before that, they have other things to talk about.
static func open(progression: ProgressionState, settlement: SettlementState) -> bool:
	return progression.prologue == Prologue.DONE and progression.bells == Bells.NONE and (Tracks.MET in progression.story_seen or shop(settlement))


## Whether her shop is built: her cart stands in the meadow, and she by it.
static func shop(settlement: SettlementState) -> bool:
	return "pet_shop" in Town.done_projects(settlement)


## How many exercises it has done on `day`.
static func done(town: SettlementState, id: String, day: int) -> int:
	var drilled: Dictionary = Pets.kept(town, id).get("drilled", {})
	return int(drilled.get("times", 0)) if int(drilled.get("day", -1)) == day else 0


## Why `id` learns nothing on `day` beside a hero of `hero_level`: TIRED, or
## KNOWS as much as they do; "" when it learns.
static func refuses(town: SettlementState, id: String, hero_level: int, day: int) -> String:
	if done(town, id, day) >= A_DAY:
		return TIRED
	return KNOWS if Pets.level(town, id) >= hero_level else ""


## The XP a whole exercise is worth to one at `level` beside a hero of
## `hero_level`, nothing to one that knows as much as they do.
static func worth(level: int, hero_level: int) -> int:
	if level >= hero_level:
		return 0
	return roundi(HeroState.xp_to_next_for(level) * (WORTH_BEHIND if hero_level - level > BEHIND else WORTH))


## The XP of one pass of `passes` in an exercise worth `whole`, `well` done or not.
static func of_pass(whole: int, passes: int, well: bool) -> int:
	return ceili(float(whole) / passes * (1.0 if well else POOR))


## One more exercise on `day`, whatever came of it.
static func begin(town: SettlementState, id: String, day: int) -> void:
	Pets.kept(town, id)["drilled"] = {"day": day, "times": done(town, id, day) + 1}


## `xp` to `id` alone, and no more than takes it to the hero's own level; what
## it was given.
static func teach(town: SettlementState, id: String, xp: int, hero_level: int) -> int:
	if Pets.level(town, id) >= hero_level:
		return 0
	Pets.kept(town, id)["xp"] += xp
	return xp
