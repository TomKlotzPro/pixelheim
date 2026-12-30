class_name Hunts
## areas: quest combat
## The named monsters (PIX-156): one notorious creature per wild region, each
## bigger and meaner than its kind, with a lair it keeps to and one move of
## its own. The bounty board on the square posts each once the hero has won
## enough relics, or the town has grown (PIX-170); the bounty is paid where it falls,
## with a drop nothing else gives, and Pixelheim talks about it. A named
## monster killed stays dead (ProgressionState.hunted). The Kings' Vault
## keeps its own (PIX-257: the Deep Hunt's four, and the Hollow King),
## each in its lair on its floor, no notice on the board. Pure, over
## combat.json's "named"; the world spawns them and enemy.gd fights them.


static func _named() -> Dictionary:
	return Bestiary.named_foes()


## Every named monster, in the order the board posts them, each with its "id".
static func all() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for named_id: String in _named():
		out.append(named(named_id))
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["postedAfter"]) < int(b["postedAfter"]))
	return out


static func named(named_id: String) -> Dictionary:
	var entry: Dictionary = _named().get(named_id, {}).duplicate()
	if not entry.is_empty():
		entry["id"] = named_id
	return entry


## On the board: its floor is cleared. A chapter's boss (postedAfter 0,
## PIX-165: the Tidecaller) is in its lair from the start.
static func is_posted(entry: Dictionary, cleared: Array) -> bool:
	return int(entry["postedAfter"]) == 0 or int(entry["postedAfter"]) in cleared


## The floors the board counts as cleared (PIX-170: a notice still names
## the old mountain's floor it was posted after, `postedAfter`): a notice's
## floor once enough relics are won ("postedRelics") or the town has grown
## to its age ("postedTier": Grandmother Gulp at the Town), so a hero out in
## the Reach gets the bounties.
static func board_floors(relics: int, town_tier := 0) -> Array:
	var out := []
	for entry in all():
		var relics_say := entry.has("postedRelics") and relics >= int(entry["postedRelics"])
		var town_says := entry.has("postedTier") and town_tier >= int(entry["postedTier"])
		if (relics_say or town_says) and int(entry["postedAfter"]) not in out:
			out.append(int(entry["postedAfter"]))
	return out


## Whether the bounty board lists it: a chapter's boss is a quest, not a bounty.
static func on_board(entry: Dictionary) -> bool:
	return entry.get("board", true)


## "wanted" (posted, alive), "slain", or "" (not posted yet).
static func status(entry: Dictionary, cleared: Array, hunted: Array) -> String:
	if entry["id"] in hunted:
		return "slain"
	return "wanted" if is_posted(entry, cleared) else ""


## The posted, living named monsters whose lairs are on `map_id`.
static func living_on(map_id: String, cleared: Array, hunted: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for entry in all():
		if entry["mapId"] == map_id and status(entry, cleared, hunted) == "wanted":
			out.append(entry)
	return out


## The board's notices: every posted one, wanted first, then the slain.
static func notices(cleared: Array, hunted: Array) -> Array[Dictionary]:
	var wanted: Array[Dictionary] = []
	var slain: Array[Dictionary] = []
	for entry in all():
		if not on_board(entry):
			continue
		match status(entry, cleared, hunted):
			"wanted":
				wanted.append(entry)
			"slain":
				slain.append(entry)
	wanted.append_array(slain)
	return wanted


## The next notice the board will post, or {} when all are up.
static func next_notice(cleared: Array) -> Dictionary:
	for entry in all():
		if on_board(entry) and not is_posted(entry, cleared):
			return entry
	return {}


## A named foe that stands down rather than falls (PIX-255): the Hollow
## Captain, once he's low enough to hear Maren's line read to him. The
## share of its health it yields at (`yieldsAt`), 0 for one that fights to
## the end.
static func yields_at(named_id: String) -> float:
	return float(named(named_id).get("yieldsAt", 0.0))


## The share of its health a fighter gives up at, 0 for one that fights to
## the end: its name's, or its own (the Night of Bells' Fafnyr, PIX-253 step 9).
static func gives_up_at(fighter: Dictionary) -> float:
	return float(fighter.get("yieldsAt", yields_at(String(fighter.get("named", "")))))


## Whether a fighter stands down now, with the health it has left.
static func yields(fighter: Dictionary) -> bool:
	var share := gives_up_at(fighter)
	return share > 0.0 and int(fighter["hp"]) <= ceili(int(fighter["maxHp"]) * share)


## What a named foe says as it stands down ({lines, card, line}: its
## words heard out, then the card over the world), {} for one that doesn't.
static func standing_down(named_id: String) -> Dictionary:
	return named(named_id).get("yields", {})


## Whether a named foe was settled rather than felled: what its standing down
## leaves in the story ledger (`yields`' `seen`: the Hollow King given his
## gold back) is in `ledger`.
static func settled(named_id: String, ledger: Array) -> bool:
	return standing_down(named_id).get("seen", "") in ledger


## What the town hears once a named foe is no more, as it ended.
static func homecoming(named_id: String, ledger: Array) -> String:
	return String((standing_down(named_id) if settled(named_id, ledger) else named(named_id))["homecoming"])


static func lair(entry: Dictionary) -> Vector2i:
	return Vector2i(int(entry["lair"]["x"]), int(entry["lair"]["y"]))


## A named monster of the wilds (PIX-288): its lair out in the open, not on
## a dungeon's floor. It keeps to its ground (Packs.strays) - Greymaw goes
## back to his corner of the forest - where a dungeon's boss fights the hero
## anywhere in its hall (PIX-232).
static func of_the_wilds(named_id: String) -> bool:
	var entry := named(named_id)
	return entry.has("lair") and entry.has("mapId") and Depths.floor_of(String(entry["mapId"])).is_empty()


## The open floor a named foe fights on, in pixels (its `hall`, in cells, to
## the middles of the outer ones; PIX-693), no area for one that roams.
static func hall(entry: Dictionary) -> Rect2:
	var cells: Dictionary = entry.get("hall", {})
	if cells.is_empty():
		return Rect2()
	return Rect2((Vector2(cells["x"], cells["y"]) + Vector2(0.5, 0.5)) * Packs.TILE, Vector2(int(cells["w"]) - 1, int(cells["h"]) - 1) * Packs.TILE)


## Its fighting record, as Bestiary.spawn makes one: its kind's sprite and
## family (its "id" is the kind's), its own name and numbers, and "named"
## for the bounty. It fights as an elite (its family's trick, gold bar), with
## a boss's health (Bestiary.boss_health_scale, PIX-377).
static func fighter(named_id: String) -> Dictionary:
	var entry := named(named_id)
	var kind := Bestiary.monster(entry["monsterId"])
	var hp := roundi(int(entry["maxHp"]) * Bestiary.boss_health_scale(int(entry["level"])))
	return {
		"id": entry["monsterId"],
		"named": named_id,
		"name": entry["name"],
		"elite": true,
		"hp": hp,
		"maxHp": hp,
		"attack": roundi(int(entry["attack"]) * Bestiary.BOSS_ATTACK_SCALE),
		"defense": int(entry["defense"]),
		"xp": int(entry["xp"]),
		"gold": int(entry["gold"]),
		"level": int(entry["level"]),
		"inflicts": kind.get("inflicts"),
	}


## What the town knows of one: where, what it pays, what it leaves.
static func reward_line(entry: Dictionary) -> String:
	return Text.t("Bounty %dg, and %s") % [int(entry["bounty"]), Catalog.item_name(entry["drop"])]
