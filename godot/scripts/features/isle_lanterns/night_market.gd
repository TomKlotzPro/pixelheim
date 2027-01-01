class_name NightMarket
## areas: travel night trade story
## The night market on the water, its rules: when it lies at the ring of old
## posts in the Offing, who sells there and where their boats are, and the one
## money it takes, the hero's own deeds (assets/data/isle_lanterns.json). Each
## deed is told once to each seller: of the kind they ask for it pays a thing
## whole, any other true one half of it. A lie buys nothing. All that is kept is
## the story's ledger: what was told to whom, and what was had for it. Pure.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const ISLE := "lanterns"
## It ties up at eight in the evening and lets go at midnight.
const OPENS := 20 * 60
## A thing costs two halves of a story.
const COSTS := 2
const TOLD := "lanterns:told:%s:%s"
const GOT := "lanterns:got:%s"
## Where each seller's boat lies: the middle of its waterline in the isle's own
## pixels, and the cells of the ring E reaches them from.
const STALLS := {
	"carver": {"at": Vector2i(159, 115), "from": [Vector2i(9, 7), Vector2i(10, 7), Vector2i(8, 7), Vector2i(11, 7)]},
	"sails": {"at": Vector2i(224, 115), "from": [Vector2i(13, 7), Vector2i(14, 7), Vector2i(12, 7), Vector2i(15, 7)]},
	"carpets": {"at": Vector2i(321, 115), "from": [Vector2i(19, 7), Vector2i(20, 7), Vector2i(18, 7), Vector2i(21, 7)]},
	"moths": {"at": Vector2i(386, 115), "from": [Vector2i(23, 7), Vector2i(24, 7), Vector2i(22, 7), Vector2i(25, 7)]},
	"tea": {"at": Vector2i(198, 292), "from": [Vector2i(12, 18), Vector2i(11, 18), Vector2i(13, 18), Vector2i(14, 18)]},
	"hats": {"at": Vector2i(272, 292), "from": [Vector2i(16, 18), Vector2i(17, 18), Vector2i(15, 18), Vector2i(18, 18)]},
	"jars": {"at": Vector2i(346, 292),
			"from": [Vector2i(21, 18), Vector2i(22, 18), Vector2i(20, 18), Vector2i(19, 18), Vector2i(23, 18)]},
	"echoes": {"at": Vector2i(90, 190), "from": [Vector2i(8, 11), Vector2i(8, 10)]},
	"rumours": {"at": Vector2i(454, 190), "from": [Vector2i(25, 11), Vector2i(25, 10)]},
	"gloves": {"at": Vector2i(454, 282), "from": [Vector2i(25, 17), Vector2i(25, 16)]},
}
## The child with the crab sits on the ring itself, and the old man who buys
## only silence has a boat with no cloth and no lamp.
const CRAB := Vector2i(24, 12)
const SILENT := {"at": Vector2i(94, 272), "from": [Vector2i(8, 16), Vector2i(8, 15)]}
## So many seconds of it.
const SILENCE_S := 8


static func data() -> Dictionary:
	return Text.doc("isle_lanterns")


static func word(key: String) -> String:
	return data()["words"][key]


static func open(steps: float) -> bool:
	return DayNight.minute_of(steps) >= OPENS


## Whether the hours go by there as they do at sea: an evening at the market is
## longer than a walk round it.
static func lingers(map_id: String, cell: Vector2i) -> bool:
	return map_id == Offing.MAP and Offing.box(ISLE).has_point(cell) and open(GameState.world.steps)


static func origin() -> Vector2i:
	return Offing.ISLES[ISLE]["at"]


static func seller(id: String) -> Dictionary:
	return Catalog.one(data()["sellers"], id)


## Every one of them as Folk stands a villager: behind their goods, E reaching
## them over the gunwale.
static func folk() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for who: Dictionary in data()["sellers"] + data()["others"]:
		var id: String = who["id"]
		var npc := {"id": "lanterns_" + id, "market": id, "name": who["name"], "sprite": who["sprite"], "mapId": Offing.MAP,
				"wander": false, "lines": who.get("lines", [who.get("hail", "")])}
		if id == "crab":
			var sits := origin() + CRAB
			npc.merge({"x": sits.x, "y": sits.y})
		else:
			var lies: Dictionary = SILENT if id == "silence" else STALLS[id]
			# On their feet in the boat, behind its near side.
			var feet: Vector2i = lies["at"] - Vector2i(0, 4 if id == "silence" else 10)
			var cell := feet / MapView.TILE
			var lean := feet - cell * MapView.TILE - Vector2i.ONE * (MapView.TILE / 2)
			npc.merge({"x": origin().x + cell.x, "y": origin().y + cell.y, "lean": [lean.x, lean.y],
				"counter": lies["from"].map(func(at: Vector2i) -> Array: return [origin().x + at.x, origin().y + at.y])})
		out.append(npc)
	return out


# --- The purse ------------------------------------------------------------------

## What the hero has done and can tell, as cards: {id, icon, tags, card, said,
## great}; the tales lived with the villagers and the other isles among them.
static func lived(state: GameStateScript) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for deed: Dictionary in data()["deeds"]:
		if deed["when"].all(func(when: Dictionary) -> bool: return _holds(when, state)):
			out.append(deed)
	for tale: Dictionary in Tales.all():
		if Tales.told(tale["id"], state):
			out.append(_of("tale", "tale_" + tale["id"], "oak_letter", ["well", "secret"], Text.t(tale["title"])))
	for isle: String in Offing.ISLES:
		if isle != ISLE and Offing.landed_mark(isle) in state.progression.story_seen:
			out.append(_of("isle", "isle_" + isle, "pearl", ["road"], Text.mid(Offing.name_of(isle))))
	return out


static func _of(kind: String, id: String, icon: String, tags: Array, name: String) -> Dictionary:
	var words: Dictionary = data()["words"][kind]
	return {"id": id, "icon": icon, "tags": tags, "card": String(words["card"]) % name, "said": words["said"]}


static func _holds(when: Dictionary, state: GameStateScript) -> bool:
	if when.has("any"):
		return when["any"].any(_holds.bind(state))
	return MainQuest.holds(when, state.progression, state.settlement)


## The cards in the hero's hand before `who`: what they haven't told them, the
## kind asked for anywhere among the rest, and the day's lie.
static func hand(who: String, state: GameStateScript) -> Array[Dictionary]:
	var out := lived(state).filter(func(deed: Dictionary) -> bool:
		return TOLD % [who, deed["id"]] not in state.progression.story_seen)
	if out.is_empty():
		return out
	var lies: Array = data()["lies"]
	var lie: Dictionary = lies[Gathering.day_of(state.world.steps) % lies.size()]
	out.insert(mini(out.size(), 2), lie.merged({"lie": true}))
	return out


## Halves of a story `who` has been paid in all.
static func paid(who: String, state: GameStateScript) -> int:
	var sum := 0
	for deed: Dictionary in lived(state):
		if TOLD % [who, deed["id"]] in state.progression.story_seen:
			sum += worth(who, deed)
	return sum


static func worth(who: String, deed: Dictionary) -> int:
	return COSTS if seller(who)["wants"] in deed["tags"] else 1


## What `who` still has for the hero, in the order they part with it.
static func left(who: String, state: GameStateScript) -> Array:
	var sells: Array = seller(who)["sells"]
	return sells if seller(who).get("again", false) else sells.filter(func(good: String) -> bool: return not has(good, state))


static func has(good: String, state: GameStateScript) -> bool:
	return GOT % good in state.progression.story_seen


## `deed` told to `who`: the good it buys, "" while it is half paid, they have
## nothing left or it is a lie.
static func tell(who: String, deed: Dictionary, state: GameStateScript) -> String:
	if deed.get("lie", false) or TOLD % [who, deed["id"]] in state.progression.story_seen:
		return ""
	var before := paid(who, state)
	state.mark_seen(TOLD % [who, deed["id"]])
	var goods := left(who, state)
	if goods.is_empty() or paid(who, state) / COSTS == before / COSTS:
		return ""
	give(goods[0], state)
	return goods[0]


static func give(good: String, state: GameStateScript) -> void:
	if good in ["moon_tea", "jar"]:
		state.pack.add_item({"moon_tea": "moon_tea", "jar": "weather_jar"}[good])
	elif good != "rumour":
		put_on(good, state)


## `good` had and worn: the last of its kind written in the ledger is the one
## that shows.
static func put_on(good: String, state: GameStateScript) -> void:
	state.progression.story_seen.erase(GOT % good)
	state.mark_seen(GOT % good)


## Which of a `kind` ("head", "sail", "hat") shows, "" for none.
static func worn(kind: String, state: GameStateScript) -> String:
	var start := GOT % (kind + "_")
	for i in range(state.progression.story_seen.size() - 1, -1, -1):
		var mark: String = state.progression.story_seen[i]
		if mark.begins_with(start):
			return mark.trim_prefix(GOT % "")
	return ""


## What of the same kinds the hero has and isn't wearing: `who` puts it back on.
static func spare(who: String, state: GameStateScript) -> Array:
	var kinds: Array = seller(who)["sells"] + (["head_moon"] if who == "carver" else [])
	return kinds.filter(func(good: String) -> bool:
		return has(good, state) and "_" in good and worn(good.get_slice("_", 0), state) not in [good, ""])


## Tomorrow, from somebody who has been.
static func rumour(state: GameStateScript) -> String:
	var day := Gathering.day_of(state.world.steps) + 1
	var said := word({"": "dry", "shower": "rain", "thick": "snow"}.get(Weather.falls(day), Weather.falls(day)))
	return said + (" " + word("market") if MarketDay.open(state.progression, state.settlement, day) else "")
