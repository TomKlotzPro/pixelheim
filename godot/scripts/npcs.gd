class_name Npcs
## areas: town story
## Villagers (assets/data/npcs.json): the fixed townsfolk, tier-gated
## settlers included, and the recruits who wait in the wilds until they move
## to town. Pure rules - who stands on which map, where a wanderer paces, who
## is beside the hero - so the scene code only draws and moves them.

## The pacing loop, clockwise around home (LOOP in npcs.ts).
const LOOP: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]
## Up, down, left, right: the order npcBeside tries after the faced side.
const SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
const CORNERS: Array[Vector2i] = [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]


static func _data() -> Dictionary:
	return Text.doc("npcs")


## The fixed townsfolk, every map's, whatever the town's age (on_map says
## who stands where now).
static func townsfolk() -> Array:
	return _data()["npcs"]


## The recruits, waiting in the wilds or settled in town.
static func recruits() -> Array:
	return _data()["recruits"]


## The festival's barker, before the square gives him his cell.
static func festival_barker() -> Dictionary:
	return _data()["festivalBarker"]


## Who is on a map right now (npcsOn): Pixelheim's townsfolk the town has
## grown enough for, the other places' people (PIX-328: the town's age is
## Pixelheim's alone), and recruits where they wait — or at home in town
## once settled.
## While a keeper's building is still rubble (PIX-146, `done` the projects
## built; null skips it), they trade from a stall on the town square, and
## once it stands they are in it, whatever the town's age (PIX-283: Sela's
## inn rebuilt first left her nowhere until the whole Hamlet stood); in the
## Ashes the elder and the mayor say their Ashes lines. While her tin waits
## (`tin_waits`, PIX-253) and her house is still ash, Maren stands digging
## in front of it rather than at the shrine. `met` (Folk.beats) says which of
## a villager's `linesWhen` hold now (PIX-443); without it, their `lines`;
## and whether one with a `when` of their own is there at all (PIX-623).
static func on_map(map_id: String, town_tier: int, settlers: Array, done: Variant = null, gate_open := true, tin_waits := false, met := Callable()) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for npc: Dictionary in _data()["npcs"].map(hired):
		# Where they take the air once it stands (Serra, the Royal Gardens).
		if done != null and npc.has("strolls") and npc["strolls"]["project"] in done:
			npc = npc.merged(npc["strolls"]["as"], true)
		if at_stall(npc, done):
			if map_id == "town":
				out.append(standing(npc, done))
			continue
		if npc["mapId"] == map_id and _age_needed(npc, done) <= town_tier:
			# Someone an answer brought (PIX-623: Snikt hired, a red cloak
			# home) is there once it's given; a caller that asks no `met`
			# (where they'd stand, who can be written to) gets them anyway.
			if npc.has("when") and met.is_valid() and not met.call(npc["when"]):
				continue
			# Or until then: Hortense by her cart, till her shop is built.
			if npc.has("until") and met.is_valid() and met.call(npc["until"]):
				continue
			if town_tier == 0 and npc.has("ashesLines"):
				npc = npc.duplicate()
				npc["lines"] = npc["ashesLines"]
			elif not gate_open and npc.has("gateLines"):
				# Maren keeps the barred gate's lines till it opens (PIX-204).
				npc = npc.duplicate()
				npc["lines"] = npc["gateLines"]
			elif npc.has("linesWhen") and met.is_valid():
				npc = npc.duplicate()
				npc["lines"] = lines_when(npc["linesWhen"], npc["lines"], met)
			elif npc.has("linesByTier"):
				npc = npc.duplicate()
				npc["lines"] = lines_for_tier(npc["linesByTier"], town_tier, npc["lines"])
			if npc["id"] == "elder" and tin_waits and done != null:
				var dig := Letters.dig_spot(done)
				if dig.x >= 0:
					npc = npc.duplicate()
					npc.merge({"x": dig.x, "y": dig.y}, true)
			out.append(npc)
	for recruit: Dictionary in _data()["recruits"]:
		var npc := as_npc(recruit, recruit["id"] in settlers, town_tier, done)
		if npc["mapId"] == map_id:
			out.append(npc)
	# Builders at the village's construction sites (PIX-147).
	if done != null and map_id == "town":
		out.append_array(Town.site_workers(done))
	return out


## `npc` as they are once they have been hired away (Guard: Fenwick, Greyhold's
## water carrier, its captain): their `hired`'s place, cloth and lines; and until
## there is a castle, `village`: where the guard stand without one, and what
## they say there. Else as they are.
static func hired(npc: Dictionary) -> Dictionary:
	if npc.has("hired") and GameState.has_seen("guard:" + String(npc["hired"]["id"])):
		npc = npc.merged(npc["hired"]["as"], true)
	return npc.merged(npc["village"], true) if npc.has("village") and not Crowning.lives_in_castle(GameState.settlement) else npc


## Whether a keeper trades from their stall on the square now: their
## building (the stall's project) not yet built. `done` null skips it.
static func at_stall(npc: Dictionary, done: Variant) -> bool:
	var stall: Dictionary = npc.get("stall", {})
	return done != null and not stall.is_empty() and stall["project"] not in done


## A townsperson where they stand now: a keeper at their stall on the square
## while their building is rubble, else where the data has them.
static func standing(npc: Dictionary, done: Variant) -> Dictionary:
	if not at_stall(npc, done):
		return npc
	var stall: Dictionary = npc["stall"]
	var out := npc.duplicate()
	out.merge({"mapId": "town", "x": stall["x"], "y": stall["y"], "wander": false}, true)
	return out


## The keeper of a building in town (`town_alchemist`: Vex), the one who
## trades from a stall while it's rubble; {} for a room without one.
static func keeper_of(map_id: String) -> Dictionary:
	for npc: Dictionary in _data()["npcs"]:
		if npc["mapId"] == map_id and npc.has("stall"):
			return npc
	return {}


## The town's age a townsperson waits for (minTownTier; when unsaid, 1 for
## Pixelheim's own people and 0 for anyone else's: the other villages never
## burned, so Saltmere's folk are home while Pixelheim is still ash, PIX-328).
## A keeper with a stall waits for their building, not the age (PIX-283):
## the Hamlet's four can be rebuilt one at a time in the Ashes. Without
## `done` (callers that skip the buildings), the age as before.
static func _age_needed(npc: Dictionary, done: Variant) -> int:
	if done != null and npc.has("stall"):
		return 0
	var pixelheims := Catalog.place_name(npc["mapId"]) == Catalog.place_name("town")
	return int(npc.get("minTownTier", 1 if pixelheims else 0))


## The townsfolk who move in as the town reaches `town_tier` (PIX-264), by
## on_map's rule (an age of 1 for those who don't say): the age's stop on
## the town's tour names them. Not one who waits for something else (`when`):
## it gave Hortense away, whom nothing announces, and guards nobody had hired.
static func newcomers(town_tier: int) -> Array[String]:
	var out: Array[String] = []
	for npc: Dictionary in _data()["npcs"]:
		if npc["mapId"] == "town" and not npc.has("stall") and not npc.has("when") and int(npc.get("minTownTier", 1)) == town_tier:
			out.append(String(npc["name"]))
	return out


## What a villager says about the hero's latest deed (PIX-149), or "".
## Their own line for it first, wherever they stand (PIX-618: `deedLines`,
## by "kind:of" - "choice:odile_letters:tell", "fall:marsh" - else by kind;
## a keeper's is said over their counter); else only the town's own folk (not
## keepers, builders, animals or the feast's barker, who has his rings to cry)
## gossip, each picking one of the deed's lines by who they are.
static func reaction(npc: Dictionary, deed: Dictionary) -> String:
	if deed.is_empty():
		return ""
	if deed["kind"] == "afternoon":
		return Afternoons.word(npc["id"], deed["of"])
	var own: Dictionary = npc.get("deedLines", {})
	# This very deed's words before its kind's: nobody says Rimefang was killed.
	var line := ""
	var tried: Array[String] = ["%s:%s" % [deed["kind"], deed.get("of", "")], deed["kind"]]
	# Who was beside the hero for it was there (Bram: "I'd have come along").
	if deed.get("with", "") == npc["id"]:
		tried.push_front("with")
		tried.push_front("with:%s" % deed.get("of", ""))
	for told in tried:
		if line == "":
			line = own.get(told, _gossip(npc, told))
	for key: String in deed:
		line = line.replace("{%s}" % key, str(deed[key]))
	return line


## The open-air chests' pieces each have one villager who knows whose it was
## (npcs.json `knows`, item id -> line): the first one `npc` knows among the
## hero's `gear`, worn or carried, not spoken of yet (`seen`, the saved
## story_seen, holds its known_id), or "".
static func known_piece(npc: Dictionary, gear: Array[Dictionary], seen: Array[String]) -> String:
	var known: Dictionary = npc.get("knows", {})
	for piece in gear:
		if known.has(piece["itemId"]) and known_id(piece["itemId"]) not in seen:
			return piece["itemId"]
	return ""


## What `npc` has yet to say once (npcs.json `once`, in its order): the first
## entry not said (`seen`, the story ledger, holds its said_id) whose every
## `when` is `met` and whose `until` isn't - Bram on what he saw under the
## beam, and everyone's word on what the hero did once the story is told. One said
## `alone` has nothing after it (Maren on her letters, which can wait).
static func once_line(npc: Dictionary, seen: Array[String], met: Callable) -> Dictionary:
	for entry: Dictionary in npc.get("once", []):
		if said_id(entry["id"]) not in seen and entry["when"].all(met) and not (entry.has("until") and met.call(entry["until"])):
			return entry
	return {}


static func said_id(entry_id: String) -> String:
	return "said:" + entry_id


static func known_id(item_id: String) -> String:
	return "known:" + item_id


## What `npc` says of the sky on day `day` (npcs.json `skyLines`), or "": of
## the rain while it falls, else of the night, and that only every other
## night, each villager on their own.
static func sky_line(npc: Dictionary, raining: bool, night: bool, day: int) -> String:
	var own: Dictionary = npc.get("skyLines", {})
	if raining:
		return own.get("rain", "")
	return own.get("night", "") if night and (day + id_hash(npc["id"])) % 2 == 0 else ""


static func _gossip(npc: Dictionary, told: String) -> String:
	if npc.get("mapId", "") != "town" or npc.has("stall"):
		return ""
	var id: String = npc["id"]
	if id.begins_with("worker_") or id.begins_with("town_") or id in ["elder", "mayor", "festival_barker"]:
		return ""
	var lines: Array = _data()["reactions"].get(told, [])
	if lines.is_empty():
		return ""
	return lines[id_hash(id) % lines.size()]


## The lines for the town's age (PIX-148): the latest age's at or below it,
## else `fallback`.
static func lines_for_tier(by_tier: Dictionary, town_tier: int, fallback: Array) -> Array:
	var best := -1
	for key: String in by_tier:
		if int(key) <= town_tier and int(key) > best:
			best = int(key)
	return by_tier[str(best)] if best >= 0 else fallback


## What a villager says now (PIX-443): the lines of the first `linesWhen`
## entry whose `when` is `met`, else `fallback`.
static func lines_when(entries: Array, fallback: Array, met: Callable) -> Array:
	for entry: Dictionary in entries:
		if met.call(entry["when"]):
			return entry["lines"]
	return fallback


## Whether a `linesWhen` condition holds: a main quest step's kinds
## (MainQuest.holds), `hub`, a place grown to `step` (Hubs.step), `carries`,
## an `itemId` in the hero's pack, or `righted`, a hard `deed` put right (Pebbles); or
## else the condition it has under `or`.
static func beat_met(when: Dictionary, progression: ProgressionState, settlement: SettlementState, post: PostState) -> bool:
	if when.has("or") and beat_met(when["or"], progression, settlement, post):
		return true
	if when["kind"] == "righted":
		return progression.pebbles.get(when["deed"], {}).has("righted")
	if when["kind"] == "carries":
		return GameState.pack.items.has(when["itemId"])
	if when["kind"] == "hub":
		return Hubs.step(post, String(when["place"])) >= int(when["step"])
	return MainQuest.holds(when, progression, settlement)


## Everyone who talks: their name, sprite and look (Figures.look_of), and
## the maps they can stand on - their own, the square while their trade has
## no roof, a settler where they were found and the town, a builder by their
## site in town.
static func people() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for npc: Dictionary in _data()["npcs"]:
		var maps: Array = [npc["mapId"]]
		if npc.has("stall"):
			maps.append("town")
		# Where the story takes them too (PIX-253 step 10: Morvax home, by
		# the fountain): not Maren's face beside hers.
		maps.append_array(npc.get("alsoOn", []))
		out.append(_person(npc, maps))
	for recruit: Dictionary in _data()["recruits"]:
		out.append(_person(recruit, [recruit["found"]["mapId"], String(recruit["home"].get("mapId", "town"))]))
	out.append(_person(_data()["festivalBarker"], ["town"]))
	for age: Dictionary in Town.ages():
		for project: Dictionary in age["projects"]:
			if project.has("worker"):
				out.append(_person({"id": "worker_%s" % project["id"]}.merged(project["worker"]), ["town"]))
	return out


static func _person(who: Dictionary, maps: Array) -> Dictionary:
	return {"id": who["id"], "name": who["name"], "sprite": who["sprite"], "look": _look(who["sprite"]), "maps": maps}


static func _look(sprite: String) -> String:
	var art := Figures.villager(sprite)
	return "%s@%s" % [Figures.look_of(art), art.get("scale", 1.0)]


## A recruit as a walking villager: where they wait, or where they live once
## settled (recruitNpc), saying what the town's age has them say.
## A settler may make their home in a room of the town (PIX-255: Wenna at
## Sela's inn, `home.mapId`), and stand on the square by its keeper's stall
## while that building is still ash (`homeRuined`, with `done` the projects
## built; null skips it); or move, once something of their own stands
## (`homeBuilt`: Mirelle, from her table to her bank).
static func as_npc(recruit: Dictionary, settled: bool, town_tier := 1, done: Variant = null) -> Dictionary:
	var spot: Dictionary = recruit["home"] if settled else recruit["found"]
	if settled and done != null and recruit.has("homeRuined") and recruit["homeRuined"]["project"] not in done:
		spot = recruit["homeRuined"]
	if settled and done != null and recruit.has("homeBuilt") and recruit["homeBuilt"]["project"] in done:
		spot = recruit["homeBuilt"]
	return {
		"id": recruit["id"],
		"mapId": String(spot.get("mapId", "town")) if settled else spot["mapId"],
		"x": spot["x"],
		"y": spot["y"],
		"settled": settled,
		"sprite": recruit["sprite"],
		"name": recruit["name"],
		"lines": lines_for_tier(recruit.get("townLinesByTier", {}), town_tier, recruit["townLines"]) if settled else recruit["meetLines"],
		"wander": spot["wander"],
		"deedLines": recruit.get("deedLines", {}),
		"knows": recruit.get("knows", {}),
		"skyLines": recruit.get("skyLines", {}) if settled else {},
		"seasonLines": recruit.get("seasonLines", {}) if settled else {},
		"once": recruit.get("once", []) if settled else [],
		"evening": recruit.get("evening", {}) if settled else {},
	}


## Any speaking villager by id, recruits included (npcById); {} if unknown.
## With `done` (the projects built), where they stand now: a keeper at their
## stall while their building is rubble, a settler at home in a room (Wenna
## at the inn) beside its keeper's stall then (PIX-283: a quest's lead
## pointed into the ruin).
static func by_id(id: String, settlers: Array, done: Variant = null) -> Dictionary:
	for npc: Dictionary in _data()["npcs"]:
		if npc["id"] == id:
			return standing(hired(npc), done)
	for recruit: Dictionary in _data()["recruits"]:
		if recruit["id"] == id:
			return as_npc(recruit, id in settlers, 1, done)
	return {}


## Pacing offsets that are walkable, portal-free and clear of anything set
## out on the villager's map, computed on demand because homes move as the
## town grows (offsetsFor); and a cell clear of anyone standing put there
## (`keep_off`, cell -> anything: PIX-627, Aske paced into the fishwife's
## elbow on market day).
static func offsets_for(npc: Dictionary, map: MapData, keep_off := {}) -> Array[Vector2i]:
	var home := Vector2i(npc["x"], npc["y"])
	var out: Array[Vector2i] = []
	for offset in LOOP:
		var at := home + offset
		if map.is_walkable(at) and not map.portals.has(at) and not map.covered.has(at) and not near(at, keep_off):
			out.append(offset)
	if out.is_empty():
		out.append(Vector2i.ZERO)
	return out


## Whether anyone in `standing` (cell -> anything) stands on `cell` or a
## cell beside it, corners too (PIX-627: no two folk within a cell).
static func near(cell: Vector2i, standing: Dictionary) -> bool:
	for y in range(-1, 2):
		for x in range(-1, 2):
			if standing.has(cell + Vector2i(x, y)):
				return true
	return false


static func id_hash(id: String) -> int:
	var value := 0
	for code in id.to_utf8_buffer():
		value = (value * 31 + code) % 997
	return value


## Where a wanderer stands at `beat` (npcPosition): one pace every four beats,
## phase-shifted per villager so the village never marches in step. The web
## counts beats in hero steps; real-time Godot counts them on a clock.
static func pace_offset(npc: Dictionary, offsets: Array[Vector2i], beat: int) -> Vector2i:
	if not npc["wander"]:
		return Vector2i.ZERO
	return offsets[floori((beat + id_hash(npc["id"])) / 4.0) % offsets.size()]


## The villager beside `cell` (npcBeside): the faced side wins, any other
## side follows, then whoever else `occupied` (cell -> villager in reach) has,
## those ahead first, then the nearest: one on a corner (a hero a hand from Sela,
## one step short of level with her, had no E), or a cell off (Bram's arm all
## but touched theirs, and E said nothing). Returns {npc, cell, side} or {};
## on a corner the side is left or right.
static func beside(occupied: Dictionary, cell: Vector2i, facing: Vector2i) -> Dictionary:
	var order: Array[Vector2i] = [facing]
	for side in SIDES:
		if side != facing:
			order.append(side)
	for side in order:
		if occupied.has(cell + side):
			return {"npc": occupied[cell + side], "cell": cell + side, "side": side}
	var others := occupied.keys().filter(func(at: Vector2i) -> bool: return at != cell)
	if others.is_empty():
		return {}
	var rank := func(at: Vector2i) -> Array:
		var off := at - cell
		return [0 if off.x * facing.x + off.y * facing.y > 0 else 1, off.length_squared(), at.y, at.x]
	others.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return rank.call(a) < rank.call(b))
	var way: Vector2i = others[0] - cell
	return {"npc": occupied[others[0]], "cell": others[0], "side": Vector2i(signi(way.x), 0) if absi(way.x) >= absi(way.y) else Vector2i(0, signi(way.y))}
