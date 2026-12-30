class_name Prologue
## areas: story night
## The Night of Ash (PIX-152): the courier's first night, played. A new hero
## starts on the road with the Chancellor's letter; drives off a scavenger at
## the gate; walks into the burning village; frees Bram, is bandaged by Sela,
## gives Maren the letter; and at dawn the survivors decide to rebuild. The
## save holds the step (1-5) only while it runs; 0 is done (and every hero
## from before). Pure, over progression.json's "prologue" and the survivors'
## "prologue" entries in npcs.json; GameState and the world act on it.

const DONE := 0
const SCAVENGER := 1
const GATE := 2
const BRAM := 3
const SELA := 4
const MAREN := 5
## The night as the tutorial (PIX-197): beats added after the first five,
## numbered on so a save made mid-night still means what it meant.
const HOUNDS := 6
const CAP := 7
const FIRES := 8
const EMBERS := 9
## The order the night is played in; each beat teaches one thing: strike,
## enter, roll, help, rest, wear, carry, use a skill, deliver.
const ORDER := [SCAVENGER, GATE, HOUNDS, BRAM, SELA, CAP, FIRES, EMBERS, MAREN]


## What a wave's beat teaches (PIX-506: the hounds' line asked for a roll
## and the embers' for a skill, and both waited for the wave to die, so a
## newcomer rolled thirty times unanswered): the hero's first of it with the
## wave up finishes the beat, as the wave's fall still does.
const TEACHES := {HOUNDS: "dodge", EMBERS: "skill"}


## The action that finishes `step` the first time the hero does it, "" for
## a step that waits on something else.
static func teaches(step: int) -> String:
	return TEACHES.get(step, "")


## The Next line stays up through a fight that night (PIX-507:
## it names the key the fight teaches, and faded as every fight's does).
static func line_stays(step: int) -> bool:
	return step != DONE


## Hurt enough that night for the pack to open on a potion (PIX-508): under half.
static func hurt(step: int, hp: int, max_hp: int) -> bool:
	return step != DONE and hp > 0 and hp * 2 < max_hp


## The pack's row a hurt hero wants, among `rows` (InventoryState's
## listing), -1 for none: the first potion that mends, else the first thing
## that does. The pack opens on it for a hero `hurt` (PIX-508: it opened on
## the sword in hand, and the hint's E took it off mid-fight).
static func potion_row(rows: Array) -> int:
	var food := -1
	for index in rows.size():
		var item := Catalog.item(String(rows[index]["item_id"]))
		if rows[index]["kind"] != "stack" or not item.has("restoreHp"):
			continue
		if item["category"] == "potions":
			return index
		if food < 0:
			food = index
	return food


## The row the pack opens on for a hero `hurt`: the `potion_row`, else the
## first that is not gear, so E never takes off what is worn (the review of
## PIX-508: three potions and the food gone, I then E took the sword off).
## shortcut: a pack of nothing but gear opens on its first row, worn or
## not; ask the pack what is worn if a playtest finds it.
static func pack_row(rows: Array) -> int:
	var at := potion_row(rows)
	for index in rows.size():
		if at < 0 and rows[index]["kind"] != "gear":
			at = index
	return maxi(0, at)


## The row of Sela's cap, where its own beat opens the pack: an armour a hound
## left stood above it, and E put that on, then off again.
static func cap_row(rows: Array) -> int:
	return maxi(0, rows.find_custom(func(row: Dictionary) -> bool: return row["item_id"] == String(data()["cap"]["itemId"])))


## The beat after `step` (DONE after the last).
static func next(step: int) -> int:
	var at := ORDER.find(step)
	return ORDER[at + 1] if at >= 0 and at + 1 < ORDER.size() else DONE


## How many burning homes the hero puts out with the well's water.
static func fires_needed() -> int:
	return int(data()["fires"]["needed"])


static func data() -> Dictionary:
	return Text.doc("progression")["prologue"]


## Sela's cap stays in the pack while the night runs (PIX-344): its beat
## waits for head gear, and the night is saved waiting, so a cap dropped or
## sold left the night stuck for good.
static func keeps(step: int, item_id: String) -> bool:
	return step != DONE and item_id == String(data()["cap"]["itemId"])


## What the Next line says at a step, "" outside the prologue;
## `doused`: the fires out so far (the carrying beat counts them);
## `bucket`: the well's water in hand, which the carrying beat's line says
## (PIX-461: nothing on screen did).
static func objective(step: int, doused := 0, heals_first := false, bucket := false) -> String:
	var steps: Array = data()["steps"]
	if step < 1 or step > steps.size():
		return ""
	# A hero whose first skill mends hears how to fight without it (PIX-205).
	var line: String = steps[step - 1].get("textHeal", steps[step - 1]["text"]) if heals_first else steps[step - 1]["text"]
	if bucket:
		line = steps[step - 1].get("textBucket", line)
	var text := line.replace("{fires}", "%d/%d" % [doused, fires_needed()])
	return Controls.say(text)


## A wave of the night's foes (the hounds at the gate, the embers on the
## square): {monsterId, level, elite, name, cells}.
static func wave(step: int) -> Dictionary:
	match step:
		HOUNDS:
			return data()["hounds"]
		EMBERS:
			return data()["embers"]
	return {}


## Whether `fighter` is one of the night's own, a hound or an ember (they
## wear another kind's sheet and numbers, not its pockets: PIX-515).
## Whatever the night's beat, as a hound may outlive its own; never by day,
## when the mountain road's wolves are called Ash Hounds too.
static func of_ash(step: int, fighter: Dictionary) -> bool:
	if step == DONE:
		return false
	for beat: int in [HOUNDS, EMBERS]:
		var foes := wave(beat)
		if foes["monsterId"] == fighter.get("id", "") and foes["name"] == fighter.get("name", ""):
			return true
	return false


## The survivors on the square that night, where the fire put them, saying
## what they say then: [npc as for Npcs.on_map].
static func survivors() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for npc: Dictionary in Npcs.townsfolk():
		if not npc.has("prologue"):
			continue
		var at: Dictionary = npc["prologue"]
		var survivor := npc.duplicate()
		survivor.merge({"mapId": "town", "x": at["x"], "y": at["y"], "wander": false, "lines": at["lines"]}, true)
		survivor.erase("stall")
		out.append(survivor)
	return out


## Who is about on `map_id` that night (PIX-510): the survivors in the
## village, nobody anywhere else - the day's folk and their day's lines
## come with the dawn.
static func folk(map_id: String) -> Array[Dictionary]:
	return survivors() if map_id == "town" else ([] as Array[Dictionary])


## What a shut gate says that night (PIX-514): its own line tells the night
## as long past ("burned on the Night of Ash") and sends the hero off to
## places the story hasn't named yet.
static func gate_line() -> String:
	return String(data()["gate"])


## What the projects board, the ledgers and the hero's door say that night
## (PIX-510): the rebuilding is the dawn's to decide.
static func later_line() -> String:
	return String(data()["later"])


## The step a conversation with `npc_id` finishes, or DONE when it finishes none.
static func step_of(npc_id: String) -> int:
	for npc: Dictionary in Npcs.townsfolk():
		if npc["id"] == npc_id and npc.has("prologue"):
			return int(npc["prologue"]["step"])
	return DONE


## Where the night's `step` is done, the one place every guide points at
## (PIX-426: the map, the journal and Maren's "!" sent a newcomer to her
## while the line said Upper Street): {map_id, cell, who} - the survivor
## whose word finishes it where the fire put them, the first of its foes,
## the gate, the well; map_id "" for the cap, worn anywhere.
static func goal(step: int) -> Dictionary:
	for survivor: Dictionary in survivors():
		if int(survivor["prologue"]["step"]) == step:
			return {"map_id": "town", "cell": Vector2i(int(survivor["x"]), int(survivor["y"])), "who": survivor["id"]}
	var foes := wave(step)
	if not foes.is_empty():
		return {"map_id": "town", "cell": Vector2i(int(foes["cells"][0][0]), int(foes["cells"][0][1])), "who": ""}
	match step:
		SCAVENGER:
			var at: Dictionary = data()["scavenger"]
			return {"map_id": String(start()["mapId"]), "cell": Vector2i(int(at["x"]), int(at["y"])), "who": ""}
		GATE:
			return {"map_id": String(start()["mapId"]), "cell": Bearing.way_out(String(start()["mapId"]), "town"), "who": ""}
		FIRES:
			return {"map_id": "town", "cell": well(), "who": ""}
	return {"map_id": "", "cell": Vector2i(-1, -1), "who": ""}


static var _well := Vector2i(-1, -1)


## The well on the village's green the fires' water comes from.
static func well() -> Vector2i:
	if _well.x < 0:
		var town := MapData.load_by_id("town")
		for cell: Vector2i in town.grid:
			if town.grid[cell] == "well":
				_well = cell
				break
	return _well


## How far a pail is thrown, in cells: two, and one aside.
const THROW := 2.5


## What the fires' water meets beside a hero at `cell` facing `facing`
## (PIX-460: E took one exact cell and facing, and cost a newcomer fifteen
## tries): the well, drawn over `well_cells`, or a home still burning
## (`ruins`, Town.ruins'; `doused` out), on any side, the faced one first,
## or on a corner, as a villager beside the hero is, then a home a pail's
## throw off (THROW): {cell, ruin} (ruin -1 for the well), or {}.
static func water_beside(cell: Vector2i, facing: Vector2i, well_cells: Rect2i, ruins: Array[Dictionary], doused: Array[int]) -> Dictionary:
	for side: Vector2i in [facing] + Npcs.SIDES + Npcs.CORNERS:
		var at := cell + side
		if well_cells.has_point(at):
			return {"cell": at, "ruin": -1}
		for i in ruins.size():
			if i not in doused and (ruins[i]["rect"] as Rect2i).has_point(at):
				return {"cell": at, "ruin": i}
	for i in ruins.size():
		var rect: Rect2i = ruins[i]["rect"]
		var at := cell.clamp(rect.position, rect.end - Vector2i.ONE)
		if i not in doused and Vector2(at - cell).length() < THROW:
			return {"cell": at, "ruin": i}
	return {}


## Where a bucket of the well's water goes (PIX-461: the arrow kept pointing
## back at the well): the cell nearest `from` of the nearest home still
## burning (`ruins`, Town.ruins'; `doused` out); the well once none is.
static func nearest_fire(from: Vector2i, ruins: Array[Dictionary], doused: Array[int]) -> Vector2i:
	var best := well()
	var best_off := INF
	for i in ruins.size():
		var rect: Rect2i = ruins[i]["rect"]
		var at := from.clamp(rect.position, rect.end - Vector2i.ONE)
		var off := Vector2(at - from).length()
		if i not in doused and off < best_off:
			best = at
			best_off = off
	return best


## What a survivor says that night (PIX-426): their scene on their own
## step; before it or after, a word that sends the hero on without naming
## where (the Next line does), so Maren never takes the letter
## early and Bram never sends the hero back to Sela's tent.
static func lines_of(npc: Dictionary, step: int) -> Array:
	if not npc.has("prologue"):
		return npc["lines"]
	var at: Dictionary = npc["prologue"]
	var theirs := int(at["step"])
	if theirs == step:
		return at["lines"]
	return at.get("before" if ORDER.find(step) < ORDER.find(theirs) else "after", at["lines"])


## Whether the night has `npc` lying pinned under a burning beam at `step`
## (PIX-515: Bram's `pinned`; he stood in the street while his line said he
## lay under one): until the hero has been to them on their own step, when
## the beam comes off (Npc.unpin) and the night moves on.
static func pinned(npc: Dictionary, step: int) -> bool:
	var at: Dictionary = npc.get("prologue", {})
	return step != DONE and bool(at.get("pinned", false)) and ORDER.find(step) <= ORDER.find(int(at["step"]))


## Where a fresh hero stands when the night begins.
static func start() -> Dictionary:
	return data()["start"]


## The middle of the night on the day/night wheel, and the dawn after it.
static func night_steps() -> float:
	return 0.72 * DayNight.DAY_CYCLE_STEPS


static func dawn_steps() -> float:
	return 0.95 * DayNight.DAY_CYCLE_STEPS


## The dawn after the night (PIX-197), beat by beat: [{who, line, shadow?}],
## `who` a survivor's id (or the mayor's), "" for the telling.
static func dawn() -> Array:
	return data()["dawn"]


## Where each survivor stands on the square at dawn, round its heart: the
## elder before the hall, the mayor beside her, Bram and Sela either side.
static func dawn_places() -> Dictionary:
	var heart := Town.square()
	return {
		"elder": heart + Vector2i(0, -1), "mayor": heart + Vector2i(-2, 0),
		"villager_bram": heart + Vector2i(-3, 2), "innkeeper": heart + Vector2i(3, 2),
	}
