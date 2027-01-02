class_name Hands
extends RefCounted
## areas: town quest
## A hand lent for pay (Tom: "I find it hard to make money other than by fighting"):
## somebody at their work could use a second pair of hands, once a day each, in any
## order, and never owed. How well it went is paid, and somebody was thankful
## (Thanks). Whose, when and what is said: hands.json; how each is played:
## features/hands. The village's ledger keeps the last day each was lent (`hands`).

const GameStateScript := preload("res://scripts/state/game_state.gd")
const JOBS := "res://scripts/features/hands/jobs/%s.gd"


static func jobs() -> Array:
	return Text.doc("hands")["jobs"]


static func job(id: String) -> Dictionary:
	return Catalog.one(jobs(), id)


## Whether there is such work at all by now: its `when` met, its ground not given to
## something else, and whoever it is for at it. One that has the square to itself waits
## for a day with nothing else on.
static func there(id: String, state: GameStateScript) -> bool:
	var row := job(id)
	return not row.is_empty() and ResourceLoader.exists(JOBS % id) and state.progression.prologue == Prologue.DONE and state.progression.bells == Bells.NONE \
		and row["when"].all(func(when: Dictionary) -> bool: return MainQuest.holds(when, state.progression, state.settlement)) \
		and not row.get("unless", []).any(func(work: String) -> bool: return work in Town.done_projects(state.settlement)) \
		and Post.present(row["who"], state.progression, state.settlement) and (not row.has("stands") or Duet.quiet(state))


static func lent(id: String, state: GameStateScript) -> bool:
	return int(state.settlement.hands.get(id, -1)) == Gathering.day_of(state.world.steps)


## What it pays for a grade (Afternoons.POOR, GOOD, SUPERB) at this age of the village.
static func pays(id: String, grade: int, state: GameStateScript) -> int:
	return int(job(id)["pays"][clampi(state.settlement.town_tier, 1, Town.MAX_TIER) - 1][grade])


## Lent, this well: paid, thanked for, and enough for today. What it paid.
static func lend(id: String, grade: int, state: GameStateScript) -> int:
	var gold := pays(id, grade, state)
	state.settlement.hands[id] = Gathering.day_of(state.world.steps)
	state.pack.gold += gold
	state.pack_changed()
	Thanks.give("hand", state, 1, id)
	return gold
