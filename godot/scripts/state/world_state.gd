class_name WorldState
extends Resource
## areas: travel
## Where the hero stands and what they have explored (web WorldState plus the
## top-level worldSteps). Discovery is kept as map_id -> {Vector2i: true} for
## fast lookups, and packed a bit per cell for the save (PIX-302).

const FACINGS := {"up": Vector2.UP, "down": Vector2.DOWN, "left": Vector2.LEFT, "right": Vector2.RIGHT}

var map_id := "town"
var cell := Vector2i.ZERO
var facing := "down"
var discovered := {}
var opened_chests: Array[String] = []
## Visible-spawn ids whose packs are cleared, on any map (PIX-142: no longer
## reset at every door). A pack comes back after Packs' respawnSteps or a
## night at the inn.
var slain: Array[String] = []
## Spawn id -> the step it was cleared on (saved as slainAt, only when kept).
var slain_at := {}
## Gathering spot id -> the step it was picked on (saved as gatheredAt, only
## when kept; PIX-143).
var gathered_at := {}
## The biggest catch landed at each fishing spot (PIX-620), by the spot's id:
## {item, size} in centimetres. Saved only once there is one.
var fish_records := {}
## The foes holding gold a fall cost (PIX-622, Grudge): {spawn, kind, name,
## gold} each, the last the grudge. Saved only while one holds any.
var grudges: Array = []
## The wayside moments the hero has taken part in (PIX-625), by the moment's
## id: the day it was done (Gathering.day_of). The rest is dealt from the day.
var wayside := {}
## The deepest floor of the Kings' Deep reached (PIX-643, Depths): all a
## day's floors leave in the save. Saved only once there is one.
var deepest := 0
## The hero's best time down the glass mountain (SledgeWay), in seconds. Saved
## only once there is one.
var sledge_best := 0.0
## The local legend's last fall (PIX-641, Legends): {fell (its week), slain,
## next (the one dealt for the week after)}. The rest is dealt from the week.
var legend := {}
## The marked trees felled (Felling), by the tree's id: {way, at, grade, planted,
## over}. Saved only once there is one.
var timber := {}
## The fields cut (Reaping), by the field's id: {day, grade, nest}. Saved only once there is one.
var mown := {}
## Where Tomorrow stands and how often he has come (Horseback.stands), {} while he has
## yet to leave his first place by the gate.
var horse := {}
## Tiles walked: turns the day/night wheel. Fractional in play, whole in saves.
var steps := 0.0
## Those about on the hero's map who have an evening (Evenings), by id:
## whether they are at it. Nobody goes in sight, so the hour alone doesn't
## say: Folk does, each second. Whoever isn't here goes by the hour. Not saved.
var evenings := {}
## Per map, its fog as last packed for a save (`packed_fog`): {seen, count, fog}.
var _packed := {}


static func facing_name(direction: Vector2) -> String:
	for name: String in FACINGS:
		if FACINGS[name] == direction:
			return name
	return "down"


## A map's seen cells as a save holds them (PIX-302): the box they lie in
## and a bit per cell of it, row by row from its top left, in base64 (all
## 40,000 cells of every map on disk take some 7 KB, where "x,y" strings
## took 290). A map with nothing seen keeps an empty box.
static func pack_fog(seen: Dictionary) -> Dictionary:
	if seen.is_empty():
		return {"x": 0, "y": 0, "w": 0, "h": 0, "bits": ""}
	var low := Vector2i(1 << 30, 1 << 30)
	var high := -low
	for cell: Vector2i in seen:
		low = low.min(cell)
		high = high.max(cell)
	var size := high - low + Vector2i.ONE
	var bits := PackedByteArray()
	bits.resize((size.x * size.y + 7) / 8)
	for cell: Vector2i in seen:
		var at := (cell.y - low.y) * size.x + cell.x - low.x
		bits[at >> 3] |= 1 << (at & 7)
	return {"x": low.x, "y": low.y, "w": size.x, "h": size.y, "bits": Marshalls.raw_to_base64(bits)}


## The seen cells a packed map holds ({Vector2i: true}).
static func unpack_fog(packed: Variant) -> Dictionary:
	var seen := {}
	if not packed is Dictionary or not packed.get("bits") is String or packed["bits"] == "":
		return seen
	var origin := Vector2i(int(packed.get("x", 0)), int(packed.get("y", 0)))
	var width := int(packed.get("w", 0))
	var cells := width * int(packed.get("h", 0))
	var bits := Marshalls.base64_to_raw(packed["bits"])
	for index in mini(bits.size(), (cells + 7) / 8):
		var byte := bits[index]
		if byte == 0:
			continue
		for bit in 8:
			var at := index * 8 + bit
			if byte & (1 << bit) and at < cells:
				seen[origin + Vector2i(at % width, at / width)] = true
	return seen


## Every map's fog packed (a fresh world's).
static func pack_all(discovered: Dictionary) -> Dictionary:
	var out := {}
	for id: String in discovered:
		out[id] = pack_fog(discovered[id])
	return out


## The fog as the save holds it, each map packed again only when more of it
## was seen since its last save (cells are only ever added): walking saves
## every few seconds, and a well-explored hero's other maps cost nothing.
## A deep floor's only while Depths.kept on day `today` (PIX-643).
func packed_fog(today: int) -> Dictionary:
	var out := {}
	for id: String in discovered:
		if not Depths.kept(id, today):
			continue
		var seen: Dictionary = discovered[id]
		var kept: Dictionary = _packed.get(id, {})
		if kept.is_empty() or not is_same(kept["seen"], seen) or int(kept["count"]) != seen.size():
			kept = {"seen": seen, "count": seen.size(), "fog": pack_fog(seen)}
			_packed[id] = kept
		out[id] = kept["fog"].duplicate()
	return out


static func from_dict(data: Dictionary) -> WorldState:
	var world := WorldState.new()
	var world_data: Dictionary = data["world"]
	var position: Dictionary = world_data["position"]
	world.map_id = position["mapId"]
	world.cell = Vector2i(position["x"], position["y"])
	world.facing = position.get("facing", "down")
	var fog: Variant = world_data.get("discovered", {})
	if fog is Dictionary:
		for id: String in fog:
			var seen := unpack_fog(fog[id])
			world.discovered[id] = seen
			# What was loaded is what a save writes, until more is seen.
			var packed: Dictionary = fog[id] if fog[id] is Dictionary else pack_fog(seen)
			world._packed[id] = {"seen": seen, "count": seen.size(), "fog": packed}
	world.opened_chests.assign(world_data.get("openedChests", []))
	world.slain.assign(world_data.get("slain", []))
	var cleared: Dictionary = world_data.get("slainAt", {})
	for spawn_id: String in cleared:
		world.slain_at[spawn_id] = int(cleared[spawn_id])
	var picked: Dictionary = world_data.get("gatheredAt", {})
	for spot_id: String in picked:
		world.gathered_at[spot_id] = int(picked[spot_id])
	var records: Dictionary = world_data.get("fishRecords", {})
	for spot_id: String in records:
		world.fish_records[spot_id] = {"item": String(records[spot_id]["item"]), "size": int(records[spot_id]["size"])}
	for held: Dictionary in world_data.get("grudges", []):
		world.grudges.append({"spawn": String(held["spawn"]), "kind": String(held["kind"]), "name": String(held["name"]), "gold": int(held["gold"])})
	var done: Dictionary = world_data.get("wayside", {})
	for moment_id: String in done:
		world.wayside[moment_id] = int(done[moment_id])
	world.deepest = int(world_data.get("deepest", 0))
	world.sledge_best = float(world_data.get("sledgeBest", 0.0))
	var fall: Dictionary = world_data.get("legend", {})
	if not fall.is_empty():
		world.legend = {"fell": int(fall["fell"]), "slain": String(fall["slain"]), "next": String(fall["next"])}
	var felled: Dictionary = world_data.get("timber", {})
	for tree_id: String in felled:
		var was: Dictionary = (felled[tree_id] as Dictionary).duplicate()
		for count: String in ["at", "grade", "planted"]:
			if was.has(count):
				was[count] = int(was[count])
		world.timber[tree_id] = was
	world.horse = world_data.get("horse", {}).duplicate()
	var cut: Dictionary = world_data.get("mown", {})
	for field_id: String in cut:
		world.mown[field_id] = {"day": int(cut[field_id]["day"]), "grade": int(cut[field_id]["grade"]), "nest": bool(cut[field_id]["nest"])}
	world.steps = data.get("worldSteps", 0)
	return world


func write_into(state: Dictionary) -> void:
	# Yesterday's deep floors are gone (PIX-643): their fog and finds go too.
	var today := Gathering.day_of(steps)
	state["world"] = {
		"position": {"mapId": map_id, "x": cell.x, "y": cell.y, "facing": facing},
		"discovered": packed_fog(today),
		"openedChests": opened_chests.filter(func(id: String) -> bool: return Depths.kept(id, today)),
		"slain": slain.duplicate(),
	}
	if not slain_at.is_empty():
		state["world"]["slainAt"] = slain_at.duplicate()
	if not gathered_at.is_empty():
		state["world"]["gatheredAt"] = gathered_at.duplicate()
	if not fish_records.is_empty():
		state["world"]["fishRecords"] = fish_records.duplicate(true)
	if not grudges.is_empty():
		state["world"]["grudges"] = grudges.duplicate(true)
	if not wayside.is_empty():
		state["world"]["wayside"] = wayside.duplicate()
	if deepest > 0:
		state["world"]["deepest"] = deepest
	if sledge_best > 0.0:
		state["world"]["sledgeBest"] = sledge_best
	if not legend.is_empty():
		state["world"]["legend"] = legend.duplicate()
	if not horse.is_empty():
		state["world"]["horse"] = horse.duplicate()
	if not timber.is_empty():
		state["world"]["timber"] = timber.duplicate(true)
	if not mown.is_empty():
		state["world"]["mown"] = mown.duplicate(true)
	state["worldSteps"] = int(steps)
