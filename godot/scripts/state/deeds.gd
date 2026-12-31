class_name Deeds
## areas: quest screen
## Deeds (PIX-219): long goals for a hero who has done the rest, read off
## what the save already knows - every bounty, every family's mastery, a
## whole set worn, the whole bestiary met, every letter delivered, every
## settler home; and the Post's (PIX-326): every thread tied, fifty pieces
## delivered, every waystation's lamp lit; and the burnt steads' five
## keepsakes carried home (PIX-448); every home been in, a banquet and a feast
## in each season, every camp freed, an animal grown up. Each one done stays done
## (ProgressionState.deeds) and brings a medal home for the trophy shelf.
## (Ten Below and Thirty Below,
## the Deep Hunt's, left with the old saves that could hold them, PIX-319.)
## Pure, over progression.json's "deeds".


static func all() -> Array:
	return Text.doc("progression")["deeds"]


## Whether `deed` is done for this hero now.
static func met(deed: Dictionary, hero: HeroState, pack: InventoryState, progression: ProgressionState, settlement: SettlementState = null, post: PostState = null) -> bool:
	var counted := count(deed, hero, pack, progression, settlement, post)
	return counted[0] >= counted[1]


## How far along a deed is: [have, need].
static func count(deed: Dictionary, hero: HeroState, pack: InventoryState, progression: ProgressionState, settlement: SettlementState = null, post: PostState = null) -> Array:
	var kept := PostState.new() if post == null else post
	match String(deed["kind"]):
		"hunts":
			var named := Hunts.all()
			return [named.filter(func(entry: Dictionary) -> bool: return entry["id"] in progression.hunted).size(), named.size()]
		"masteries":
			var families: Array = Bestiary.family_names().keys()
			var top: int = Bestiary.mastery_tiers().size()
			return [families.filter(func(family: String) -> bool: return Bestiary.mastery_tier(hero.mastery, family) >= top).size(), families.size()]
		"set":
			# The most of any one set worn, against that set's whole.
			var best := [0, 1]
			var worn := pack.set_counts()
			for set_id: String in Catalog._data()["sets"]:
				var whole: int = Catalog._data()["sets"][set_id]["pieces"].size()
				var have := int(worn.get(set_id, 0))
				if float(have) / whole > float(best[0]) / best[1]:
					best = [have, whole]
			if best[0] == 0:
				best = [0, Catalog._data()["sets"].values()[0]["pieces"].size()]
			return best
		"bestiary":
			var kinds: Array = Bestiary.monster_ids()
			return [kinds.filter(func(kind: String) -> bool: return progression.met.has(kind)).size(), kinds.size()]
		"letters":
			# Every one of Maren's letters handed over (PIX-257): the main
			# story's delivery steps met (a keepsake already won counts).
			var steps := MainQuest.steps().filter(func(step: Dictionary) -> bool: return step["when"]["kind"] == "delivered")
			var empty := SettlementState.new() if settlement == null else settlement
			return [steps.filter(func(step: Dictionary) -> bool: return MainQuest.is_met(step, progression, empty)).size(), steps.size()]
		"settlers":
			# Every settler home (PIX-257): the four the Reach's errands
			# bring and the families the letters bring.
			var recruits: Array = Npcs.recruits().map(func(recruit: Dictionary) -> String: return recruit["id"])
			var home: Array = settlement.settlers if settlement != null else []
			return [recruits.filter(func(id: String) -> bool: return id in home).size(), recruits.size()]
		"threads":
			# Every Thread Tied (PIX-326): every thread of the Post this
			# hero's story has, told to its last piece.
			var mine := Post.threads().filter(func(thread: Dictionary) -> bool: return Post.for_hero(thread, progression))
			return [mine.filter(func(thread: Dictionary) -> bool: return Post.told(thread["id"], kept)).size(), mine.size()]
		"post":
			# Postmaster of the Reach (PIX-326): that many pieces delivered.
			return [kept.delivered.size(), int(deed["count"])]
		"lamps":
			# The Reach Lit (PIX-326): every post road's waystation built,
			# its ember lamp lit.
			var roads := Routes.places().filter(func(place: String) -> bool: return not Routes.station(place).is_empty())
			var empty := SettlementState.new() if settlement == null else settlement
			return [Routes.built(empty).size(), roads.size()]
		"keepsakes":
			# What the Fire Missed (PIX-448): the burnt steads' keepsakes home.
			var keepsakes := Quests.keepsakes()
			return [keepsakes.filter(func(quest: Dictionary) -> bool: return progression.quests.get(quest["id"], {}).get("done", false)).size(), keepsakes.size()]
		"homes":
			# Knock, Knock: every home been in (Homes).
			return _had(Homes.all().keys(), Homes.BEEN, progression)
		"banquets":
			# Four Suppers: a banquet given in each season.
			return _had(Banquet.data()["menus"].filter(func(menu: Dictionary) -> bool: return menu.has("season")).map(func(menu: Dictionary) -> String: return menu["season"]), Banquet.GIVEN, progression)
		"feasts":
			# All Year Round: a bite at the square's feast of each season.
			return _had(Almanac.data()["seasons"].keys(), Almanac.EATEN, progression)
		"camps":
			# The Reach, Free: every camp of the realm freed.
			var reach := SettlementState.new() if settlement == null else settlement
			return [Realm.camps().filter(func(camp: Dictionary) -> bool: return Realm.is_free(camp["id"], reach)).size(), Realm.camps().size()]
		"grown":
			# How They Grow: the age of the hero's oldest animal, of the five.
			var ages: Array = [] if settlement == null else Pets.data()["kinds"].filter(func(kind: Dictionary) -> bool: return Pets.owns(settlement, kind["id"])).map(func(kind: Dictionary) -> int: return Pets.age(settlement, kind["id"]) + 1)
			return [0 if ages.is_empty() else ages.max(), Pets.AGES]
	return [0, 1]


## How many of `ids` the story's ledger holds, each written there as `mark`.
static func _had(ids: Array, mark: String, progression: ProgressionState) -> Array:
	return [ids.filter(func(id: String) -> bool: return mark % id in progression.story_seen).size(), ids.size()]


## What the journal says under `deed`: what it asks, or, once some of the homes
## have been in, where the next doors are and how many wait elsewhere.
static func line(deed: Dictionary, progression: ProgressionState) -> String:
	var homes: Array = Homes.all().keys() if deed["kind"] == "homes" else []
	var left := homes.filter(func(id: String) -> bool: return Homes.BEEN % id not in progression.story_seen)
	if left.is_empty() or left.size() == homes.size():
		return Text.t(deed["line"])
	var place := Catalog.place_name(left[0])
	var here := left.filter(func(id: String) -> bool: return Catalog.place_name(id) == place).size()
	if here == left.size():
		return Text.t("Doors left: %s %d.") % [place, here]
	return Text.t("Doors left: %s %d, elsewhere %d.") % [place, here, left.size() - here]
