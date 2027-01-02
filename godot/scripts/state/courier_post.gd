class_name CourierPost
extends RefCounted
## areas: story quest
## The one morning the post is for the courier: a sack at their own door, the day after
## Morvax had his answer, or the one after they come back to a story long over. Who
## writes goes by what this hero lived (courier_post.json), and is settled as the sack
## is opened: the story ledger keeps the cards in the order they were read
## (`mail:<id>`), and the journal has them from then on.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const CARD := "mail:"
## The day it was sent for (`sack:12`), and that it has been emptied.
const SENT := "sack:"
const EMPTIED := "sack:empty"
## The fewest cards a sack holds.
const LEAST := 6


static func data() -> Dictionary:
	return Text.doc("courier_post")


## Once the story is over the sack is sent for: true the one time.
static func send(state: GameStateScript) -> bool:
	if Homecoming.chosen(state.progression) == "" or _sent(state.progression) != "":
		return false
	state.mark_seen(SENT + str(Gathering.day_of(state.world.steps)))
	return true


static func _sent(progression: ProgressionState) -> String:
	for mark in progression.story_seen:
		if mark.begins_with(SENT):
			return mark
	return ""


static func waits(state: GameStateScript) -> bool:
	var sent := _sent(state.progression)
	return sent != "" and EMPTIED not in state.progression.story_seen and Gathering.day_of(state.world.steps) > int(sent.trim_prefix(SENT))


## The sack emptied: what was in it, kept for good.
static func empty(state: GameStateScript) -> Array[Dictionary]:
	var cards := pick(state, hash([state.hero.role_id, state.hero.hero_name, state.world.steps]))
	for card: Dictionary in cards:
		state.mark_seen(CARD + card["id"])
	state.mark_seen(EMPTIED)
	return cards


## The cards this hero has had, in the order they were read.
static func kept(progression: ProgressionState) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for mark in progression.story_seen:
		if mark.begins_with(CARD):
			out.append(Catalog.one(data()["cards"], mark.trim_prefix(CARD)))
	return out.filter(func(card: Dictionary) -> bool: return not card.is_empty())


## Who signed it, in a list of them.
static func signed(card: Dictionary) -> String:
	return card["signs"] if card["signs"] != "" else data()["nobody"]


## What there is to write to this hero about, by what a card may go by.
static func lived(state: GameStateScript) -> Dictionary:
	var progression := state.progression
	var seen := progression.story_seen
	return {
		"way": [Finale.way(progression)],
		"collar": ["kept" if Finale.leashed(progression) else "off" if Finale.OFF in seen else "thrown" if Finale.THROWN in seen else "free"],
		"answer": [Homecoming.chosen(progression)],
		"name": [Standing.rank(progression, state.settlement)],
		"tale": seen.filter(func(mark: String) -> bool: return mark.begins_with(Tales.KEY)).map(func(mark: String) -> String: return mark.trim_prefix(Tales.KEY)),
		"place": Realm.places().map(func(place: Dictionary) -> String: return place["id"]).filter(func(id: String) -> bool: return Realm.has_joined(id, state.settlement)),
		"mark": seen,
		"beast": Pets.data()["kinds"].map(func(kind: Dictionary) -> String: return kind["id"]).filter(func(id: String) -> bool: return Pets.owns(state.settlement, id)),
	}


## Every card somebody could write this hero.
static func could(state: GameStateScript) -> Array:
	var has := lived(state)
	return data()["cards"].filter(func(card: Dictionary) -> bool:
		for by: String in has:
			var asked: Array = card.get(by) if card.get(by) is Array else [card.get(by)]
			if card.has(by) and not asked.any(func(one: Variant) -> bool: return one in has[by]):
				return false
		return _lives(card["who"], state.settlement) and card.get("when", []).all(func(when: Dictionary) -> bool: return MainQuest.holds(when, state.progression, state.settlement)))


## Whether `who` is there to write: a villager once the village has them. Whoever isn't
## in the villagers' book at all (Fafnyr, the isles') goes by their card's own terms.
static func _lives(who: String, settlement: SettlementState) -> bool:
	return Npcs.by_id(who, []).is_empty() or not Bells.person({"who": who}, settlement.settlers, settlement.town_tier).is_empty()


## The sack's cards in the order they come out. What everybody lived one way or another
## is settled first, whoever has the fewest to choose from before the rest, so it is
## never missed for want of a writer; then what this hero alone did, another kind of
## thing each time while there is one. Nobody writes twice, and no picture is seen twice.
static func pick(state: GameStateScript, luck: int) -> Array[Dictionary]:
	var chance := RandomNumberGenerator.new()
	chance.seed = luck
	var from := could(state)
	var order: Array = data()["order"]
	var out := {}
	var can := func(slot: String) -> Array:
		return from.filter(func(card: Dictionary) -> bool:
			return card["slot"] == slot and not out.values().any(func(had: Dictionary) -> bool: return had["who"] == card["who"] or had["art"] == card["art"]))
	var draw := func(at: int, those: Array) -> void:
		if not those.is_empty():
			out[at] = those[chance.randi() % those.size()]
	var left := range(order.size()).filter(func(at: int) -> bool: return order[at] not in ["lived", "anyone"])
	while not left.is_empty():
		left.sort_custom(func(a: int, b: int) -> bool: return can.call(order[a]).size() < can.call(order[b]).size())
		var at: int = left.pop_front()
		draw.call(at, can.call(order[at]))
	for at in order.size():
		if order[at] == "lived":
			var those: Array = can.call("lived")
			var told := out.values().map(_kind)
			var other := those.filter(func(card: Dictionary) -> bool: return _kind(card) not in told)
			draw.call(at, other if not other.is_empty() else those)
	for at in order.size():
		if order[at] == "anyone" or (out.size() < LEAST and not out.has(at)):
			draw.call(at, can.call("anyone"))
	var cards: Array[Dictionary] = []
	for at in order.size():
		if out.has(at):
			cards.append(out[at])
	return cards


## What a card tells of: a tale, a place, a beast, or something seen to.
static func _kind(card: Dictionary) -> String:
	return "tale" if card.has("tale") else "place" if card.has("place") else "beast" if card.has("beast") else "mark"
