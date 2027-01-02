class_name LastNight
extends RefCounted
## areas: story night combat town
## The last night with everybody the hero brought together (last_night.json, over
## army.json's groups): who comes, what Fafnyr does before each of his collar's five
## rivets is in reach, and whose banner glows then. Pure; Muster plays it on the
## square. With nobody there the night is the one Bells tells.

const RIVETS := 5


static func data() -> Dictionary:
	return Text.doc("last_night")


static func number(name: String) -> float:
	return float(data()["numbers"][name])


## Who comes for this hero, in the order they line up: army.json's row and the
## night's own in one.
static func groups(progression: ProgressionState, settlement: SettlementState) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for group: Dictionary in Army.groups(progression, settlement):
		out.append(Catalog.one(data()["groups"], group["id"]).merged(group))
	return out


## Who stands by `group`'s banner: of the guard, those who serve.
static func people(group: Dictionary, seen: Array[String]) -> Array:
	var serving := []
	for hire: Dictionary in Guard.serving(seen):
		serving.append_array(hire["who"])
	return group["people"].filter(func(one: Dictionary) -> bool: return not one.has("hire") or one["hire"] in serving)


## The moves he tries before each rivet, by what answers them (`does`): one, and two
## before the last ones where more came than there are rivets, so that everybody is
## called once.
static func asks(came: Array) -> Array[Array]:
	var out: Array[Array] = []
	var next := 0
	for rivet in RIVETS:
		var moves := []
		for nth in 2 if rivet >= 2 * RIVETS - came.size() else 1:
			moves.append(came[next % came.size()]["does"])
			next += 1
		out.append(moves)
	return out


## What he tries next with so many `rivets` off: what nobody has answered yet of what he
## was at (`left`), so that a banner called late costs its own turn and no other.
static func tries(left: Array, came: Array, rivets: int) -> Array:
	return left if not left.is_empty() else asks(came)[mini(rivets, RIVETS - 1)]


## Whose banners glow for `moves`, never more than two: theirs, and beside a single
## one, once the hero has seen how it goes, somebody who would waste their turn.
static func glowing(moves: Array, came: Array, rivet: int) -> Array:
	var out := moves.duplicate()
	if out.size() == 1 and rivet > 0 and came.size() > 1:
		var at := came.find_custom(func(group: Dictionary) -> bool: return group["does"] == out[0])
		out.append(came[(at + 1 + rivet % (came.size() - 1)) % came.size()]["does"])
	return out


## What is left of his fury, and of the night, with so many rivets off.
static func left(rivets: int) -> float:
	return 1.0 - float(rivets) / RIVETS
