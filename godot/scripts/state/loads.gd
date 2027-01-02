class_name Loads
extends RefCounted
## areas: town quest travel
## What doesn't fit in the satchel (Tom: "I find it hard to make money other than by
## fighting"). From the Hamlet on, three loads stand by the post box each morning, each
## with the word of whoever sends it; one goes on the hero's back, where its kind changes
## how they walk; whoever waits for it pays, more the further off they live and the
## better it comes, and never nothing. None comes twice before all the others have gone,
## none expires: what is taken waits as long as they like, on their back or set down.
## Words and numbers: loads.json. What is kept: the Post's `loads` (PostState). How it is
## seen and felt: features/loads.

const GameStateScript := preload("res://scripts/state/game_state.gd")
## What a need's id begins with (Needs).
const KEY := "load:"
## The age of the village it begins at, and the chips after which it is no worse.
const OPENS := 1
const MOST := 3
## What is hot pays this much more, straight there, than it says, and this much less
## once it is cold: by the shortest walk's cells, so many times over.
const HOT := 1.25
const COLD := 0.75
const STRAIGHT := 1.2
const COOLED := 2.4
## Who buys one that was opened and kept, and how many times the carriage he pays for it;
## what its pebble's id begins with.
const FENCE := "saltmere_rook"
const FENCED := 2
const PARCEL := "parcel:"

## The three a harness run asks for instead of the day's.
static var asked: Array[String] = []


static func doc() -> Dictionary:
	return Text.doc("loads")


static func all() -> Array:
	return doc()["loads"]


static func row(id: String) -> Dictionary:
	return Catalog.one(all(), id)


static func kind(id: String) -> Dictionary:
	return Catalog.one(doc()["kinds"], row(id)["kind"])


static func _kept(post: PostState, what: String) -> Dictionary:
	return post.loads.get_or_add(what, {})


## The loads under way, by id (PostState.loads' `out`).
static func out(post: PostState) -> Dictionary:
	return post.loads.get("out", {})


## The one on the hero's back, "" for none.
static func on_back(post: PostState) -> String:
	var under_way := out(post)
	for id: String in under_way:
		if not under_way[id].has("at"):
			return id
	return ""


# --- On the square, each morning ---------------------------------------------------

static func open(state: GameStateScript) -> bool:
	return state.settlement.town_tier >= OPENS and state.progression.prologue == Prologue.DONE and state.progression.bells == Bells.NONE


## Whether `each` can go now: both of them where they live, somewhere the hero has
## been, no gate between, the one it comes after brought, and nobody robbed of it still.
static func ready(each: Dictionary, state: GameStateScript) -> bool:
	var deed := PARCEL + String(each["id"])
	if state.progression.pebbles.has(deed) and Pebbles.colour(deed, state) == Pebbles.BLACK:
		return false
	var before := String(each.get("after", ""))
	if before != "" and (not state.post.loads.get("gone", {}).has(before) or out(state.post).has(before)):
		return false
	return [each["from"], each["to"]].all(func(who: String) -> bool: return Post.reachable(who, state.progression, state.settlement, state.world.discovered)) \
		and (each["far"] == "near" or not _has_moved_in(each["to"], state))


## Whether `who` lives in the village by now, far from where a load's words send it:
## Morvax come home, or Fenwick its captain.
static func _has_moved_in(who: String, state: GameStateScript) -> bool:
	return Catalog.place_name(String(Post.spot(who, state.progression, state.settlement)["mapId"])) == Catalog.place_name("town")


## The day's three: drawn at the morning's first look and kept (`today`, each with its
## day), so that a region found or an aunt brought at noon changes tomorrow's alone. Those
## taken since are among them, so the others keep their places.
static func today(state: GameStateScript) -> Array[String]:
	if not open(state):
		return []
	if not asked.is_empty():
		return asked
	var day := Gathering.day_of(state.world.steps)
	var kept := _kept(state.post, "today")
	if day not in kept.values():
		kept.clear()
		# A morning that brings none is drawn once as well.
		kept[""] = day
		for id in _draw(state):
			kept[id] = day
	var three: Array[String] = []
	three.assign(all().map(func(each: Dictionary) -> String: return each["id"]).filter(func(id: String) -> bool: return kept.has(id)))
	return three


## From what hasn't gone yet, then from what went the longest ago.
static func _draw(state: GameStateScript) -> Array[String]:
	var day := Gathering.day_of(state.world.steps)
	var count := int(doc()["count"])
	var gone: Dictionary = state.post.loads.get("gone", {})
	var fresh: Array[String] = []
	var again: Array[String] = []
	for each: Dictionary in all():
		var id := String(each["id"])
		if int(gone.get(id, day)) == day:
			if gone.has(id) or ready(each, state):
				fresh.append(id)
		elif not out(state.post).has(id) and ready(each, state):
			again.append(id)
	if fresh.size() < count:
		again.sort_custom(func(a: String, b: String) -> bool: return int(gone[a]) < int(gone[b]) or (gone[a] == gone[b] and a < b))
		fresh.append_array(again.slice(0, count - fresh.size()))
	return Post.pick(fresh, day, count)


## Those of them still standing there.
static func waiting(state: GameStateScript) -> Array[String]:
	var day := Gathering.day_of(state.world.steps)
	return today(state).filter(func(id: String) -> bool: return int(state.post.loads.get("gone", {}).get(id, -1)) != day)


## The cells by the post box they stand on, one each.
static func spots() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	cells.assign(doc()["spots"].map(func(at: Array) -> Vector2i: return Vector2i(int(at[0]), int(at[1]))))
	return cells


# --- Under way ---------------------------------------------------------------------

static func take(id: String, state: GameStateScript) -> void:
	_kept(state.post, "gone")[id] = Gathering.day_of(state.world.steps)
	_kept(state.post, "out")[id] = {"hurt": 0, "since": int(state.world.steps)}
	_kept(state.post, "stands").erase(id)
	state.progression.tracked = Needs.KEY + KEY + id
	state.mark_dirty()


static func set_down(id: String, map_id: String, cell: Vector2i, state: GameStateScript) -> void:
	out(state.post)[id]["at"] = {"mapId": map_id, "x": cell.x, "y": cell.y}
	state.mark_dirty()


static func take_up(id: String, state: GameStateScript) -> void:
	out(state.post)[id].erase("at")
	state.mark_dirty()


## `how` it was treated (a roll, a blow, a fall, a swing): whether it is the worse for it.
static func jolt(id: String, how: String, state: GameStateScript) -> bool:
	var entry: Dictionary = out(state.post)[id]
	if how not in kind(id)["breaks"] or int(entry["hurt"]) >= MOST:
		return false
	_worse(entry, state)
	return true


## It has been out of its basket, or its lid is up: what they will say of it.
static func mark(id: String, state: GameStateScript) -> void:
	_worse(out(state.post)[id], state)


static func _worse(entry: Dictionary, state: GameStateScript) -> void:
	entry["hurt"] = int(entry["hurt"]) + 1
	state.mark_dirty()


## Opened, and kept for the hero's own: Rook will have it now, if they don't think better
## of it on the way, and whoever waits for it waits.
static func keep(id: String, state: GameStateScript) -> void:
	take_up(id, state)
	out(state.post)[id]["kept"] = true


static func kept(id: String, post: PostState) -> bool:
	return out(post).get(id, {}).get("kept", false)


## Sold to him: what he paid.
static func sell(id: String, state: GameStateScript) -> int:
	var gold := pays(id, state)
	_off(id, state)
	state.pack.gold += gold
	Pebbles.did(PARCEL + id, state)
	return gold


## Out of the hero's hands, and off the Next line.
static func _off(id: String, state: GameStateScript) -> void:
	out(state.post).erase(id)
	if state.progression.tracked == Needs.KEY + KEY + id:
		state.progression.tracked = ""
	state.mark_dirty()


## The cells walked since it was taken, in shortest walks there.
static func _walks(id: String, state: GameStateScript) -> float:
	return (state.world.steps - float(out(state.post)[id]["since"])) / float(row(id)["walk"])


## How hot it still is, 1 to 0; 0 for what never was.
static func heat(id: String, state: GameStateScript) -> float:
	if not kind(id).has("cools"):
		return 0.0
	return 1.0 - clampf((_walks(id, state) - STRAIGHT) / (COOLED - STRAIGHT), 0.0, 1.0) if out(state.post).has(id) else 1.0


## Whether it comes the worse for the road: chipped, opened, walked about, cold.
static func hurt(id: String, state: GameStateScript) -> bool:
	return heat(id, state) <= 0.0 if kind(id).has("cools") else int(out(state.post).get(id, {}).get("hurt", 0)) > 0


## What it pays as it is now, at this age of the village.
static func pays(id: String, state: GameStateScript) -> int:
	var whole := float(row(id)["pays"]) * (1.0 + float(doc()["grows"]) * (clampi(state.settlement.town_tier, OPENS, Town.MAX_TIER) - OPENS))
	if kept(id, state.post):
		return roundi(whole * FENCED)
	if kind(id).has("cools"):
		return roundi(whole * (lerpf(COLD, HOT, heat(id, state)) if out(state.post).has(id) else 1.0))
	return roundi(whole * (1.0 - float(kind(id)["loses"]) * mini(int(out(state.post).get(id, {}).get("hurt", 0)), MOST)))


## The pace what is on their back leaves the hero: under 1 they don't roll either.
static func pace(post: PostState) -> float:
	var id := on_back(post)
	return float(kind(id).get("pace", 1.0)) if id != "" else 1.0


## Brought: paid, thanked for, and standing on `cell` of `map_id`. What it paid.
static func bring(id: String, map_id: String, cell: Vector2i, state: GameStateScript) -> int:
	out(state.post).get(id, {}).erase("kept")
	var gold := pays(id, state)
	_kept(state.post, "stands")[id] = {"day": Gathering.day_of(state.world.steps), "hurt": int(hurt(id, state)), "at": {"mapId": map_id, "x": cell.x, "y": cell.y}}
	_off(id, state)
	state.pack.gold += gold
	state.pack_changed()
	Thanks.give("load", state, 1, id)
	return gold


## What there is to see of them on `map_id`, by cell: {id, what, hurt}: `waits` for
## somebody to take it, `down` where the hero set it, or `brought`: where it was handed
## over that day, and from then on where it has its place, if it has one.
static func on_map(map_id: String, state: GameStateScript) -> Dictionary[Vector2i, Dictionary]:
	var found: Dictionary[Vector2i, Dictionary] = {}
	var stands: Dictionary = state.post.loads.get("stands", {})
	for id: String in stands:
		var place: Dictionary = stands[id]["at"] if int(stands[id]["day"]) == Gathering.day_of(state.world.steps) else row(id).get("stays", {})
		if place.get("mapId", "") == map_id:
			found[_cell(place)] = {"id": id, "what": "brought", "hurt": int(stands[id]["hurt"])}
	for id: String in out(state.post):
		var at: Dictionary = out(state.post)[id].get("at", {})
		if at.get("mapId", "") == map_id:
			found[_cell(at)] = {"id": id, "what": "down", "hurt": int(hurt(id, state))}
	if map_id == Post.box_map():
		var three := today(state)
		for id in waiting(state):
			found[spots()[three.find(id)]] = {"id": id, "what": "waits", "hurt": 0}
	return found


static func _cell(at: Dictionary) -> Vector2i:
	return Vector2i(int(at["x"]), int(at["y"]))


# --- What the book says ------------------------------------------------------------

static func needs(state: GameStateScript) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	for id: String in out(state.post):
		var need := _need(id, "to", true, state)
		if out(state.post)[id].has("at"):
			var at: Dictionary = out(state.post)[id]["at"]
			need.merge({"mapId": at["mapId"], "cell": _cell(at)})
		found.append(need)
	var three := today(state)
	for id in waiting(state):
		found.append(_need(id, "from", false, state).merged({"mapId": Post.box_map(), "cell": spots()[three.find(id)]}))
	return found


static func _need(id: String, whose: String, taken: bool, state: GameStateScript) -> Dictionary:
	var fenced := kept(id, state.post)
	return {"id": KEY + id, "kind": "load", "who": FENCE if fenced else row(id)[whose], "says": doc()["fenced"] if fenced else row(id)["says"], "pays": pays(id, state), "worth": Needs.worth("load"), "taken": taken}
