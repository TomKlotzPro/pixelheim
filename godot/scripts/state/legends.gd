class_name Legends
## areas: combat quest
## Local legends on the bounty board (PIX-641). Each week the board posts
## one, an elite of ground the hero has beaten, lifted to the hero's level as the Kings'
## Vault lifts its floors, under a name and a line in the village's words
## ("Old Biscuit: the goblin who ate Sela's pie off the windowsill"). It leads its pack at
## the pack's home, marked on the map as a hunt's lair is, so beaten ground
## is worth a walk again, one notice at a time. Nothing expires: an unslain
## legend waits however many weeks go by, and the next goes up the week
## after it falls. The first is of the ground the hero beat first;
## each after is dealt at a fall from the week after it and the seed, among
## the legends of the ground beaten by then, never the one just slain, so
## only the fall is saved (WorldState.legend: {fell, slain, next}). Slain,
## it pays its prize, a trophy for the house's shelf or a piece with a quirk
## at its level (PIX-621), and the village talks (deed "legend"). Pure, over
## economy.json's "legends"; Spoils settles one, Foes dresses it.

## A prize that is a piece of gear with a quirk, not a trophy.
const PIECE := "piece"


static func all() -> Array:
	return Economy.legend_rules()["list"]


static func by_id(legend_id: String) -> Dictionary:
	for legend: Dictionary in all():
		if legend["id"] == legend_id:
			return legend
	return {}


## The week `steps` falls in: seven of Gathering's days, as Choices counts.
static func week_of(steps: float) -> int:
	return floori(Gathering.day_of(steps) / float(Choices.WEEK))


## The legends whose ground is beaten, in the list's order.
static func beaten(progression: ProgressionState, settlement: SettlementState) -> Array:
	return all().filter(func(legend: Dictionary) -> bool: return MainQuest.holds(legend["when"], progression, settlement))


## The legend wanted in `week` after `fall` (WorldState.legend, {} before a
## first fall), {} for none: the next one from the week after a fall; before
## any, the one of the ground beaten first, in the order its keepers fell
## (ProgressionState.hunted: every `when` is a named monster slain), so one
## listed before it but beaten after never swaps in.
static func wanted(fall: Dictionary, week: int, progression: ProgressionState, settlement: SettlementState) -> Dictionary:
	if not fall.is_empty() and week <= int(fall["fell"]):
		return {}
	var next := by_id(String(fall.get("next", "")))
	if not next.is_empty():
		return next
	var open := beaten(progression, settlement)
	for named: String in progression.hunted:
		for legend: Dictionary in open:
			if legend["when"]["named"] == named:
				return legend
	return {}


## The one that fell in `week`, its notice up until the next goes up; {}
## otherwise.
static func just_slain(fall: Dictionary, week: int) -> Dictionary:
	return by_id(String(fall["slain"])) if not fall.is_empty() and week <= int(fall["fell"]) else {}


## What is saved of `legend_id`'s fall in `week`: the week, who, and the one
## dealt for the week after from the week and the seed, among those beaten
## now but it (it alone when no other is).
static func after_fall(legend_id: String, week: int, progression: ProgressionState, settlement: SettlementState) -> Dictionary:
	var pool := beaten(progression, settlement).filter(func(legend: Dictionary) -> bool: return legend["id"] != legend_id)
	var next := legend_id
	if not pool.is_empty():
		next = pool[posmod(hash("%d:legend:%d" % [int(Economy.legend_rules()["seed"]), week + 1]), pool.size())]["id"]
	return {"fell": week, "slain": legend_id, "next": next}


## Its kind: its pack's own, the kind the pack's home names.
static func kind(legend: Dictionary) -> String:
	return String(Grudge.home(legend).get("species", ""))


## How far above its kind it stands for a hero of `level`: to their level.
static func lift(legend: Dictionary, level: int) -> int:
	return Bestiary.lift_to(kind(legend), level)


## A piece with a quirk at `level`: an epic one off that level's drops, of
## the pieces without a set or a quirk of their own, so it rolls one.
static func piece(level: int, roll: Callable) -> Dictionary:
	var ids: Array = Bestiary.drop_pool(level)["gearIds"].filter(func(item_id: String) -> bool:
		return not Catalog.item(item_id).has("set") and not Catalog.item(item_id).has("quirk"))
	return InventoryState.create_gear(ids[mini(ids.size() - 1, floori(float(roll.call()) * ids.size()))], "epic", roll)


## What it pays (`prize`, Spoils.legend_prize), as the notice says it.
static func prize_line(prize: String) -> String:
	if prize == PIECE:
		return Text.t("an epic piece of gear with a quirk")
	return Text.t("%s, a trophy for your shelf") % Text.mid(Catalog.item_name(prize))
