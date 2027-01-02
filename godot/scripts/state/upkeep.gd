class_name Upkeep
extends RefCounted
## areas: combat screen
## The hero's body and kit (PIX-261, out of game_state.gd): hits, heals and
## what comes back at rest, what the pack can carry, what is worn and how the
## hero is drawn in it, dropping and using items, and the inn's bed, paid for
## or woken in after a fall. It saves nothing of its own: the hero and the
## pack are GameState's, reached through `owner`.

const GameStateScript := preload("res://scripts/state/game_state.gd")

## The GameState this works on, never the `GameState` autoload: tests build
## their own (GameStateScript.new()), and a module reaching the autoload
## would change the real game's state from inside one. Signals are its too.
var owner: GameStateScript
## When the last blow came at the hero, warded or not (GameClock.played):
## the Aegis of the Ash's fight starts after a calm (PIX-376).
var _last_blow_at := -INF
## What a fight has seen of the uniques worn: the hat's one shot gone by, the
## thimble's one mending; and when the mittens last froze anybody.
var _missed := false
var _sewn := false
var _froze_at := -INF
## Whether the last blow would have felled the hero, and the ferryman's coin
## paid for it, or their cat lent them a life.
var spared := false
var lent := false

## A blow after this long without one is a fight's first (PIX-376).
const CALM_SECONDS := 10.0
## The mittens freeze no more than one foe in so long.
const FREEZE_SECONDS := 6.0
## Beside the bed in the castle's chamber, whichever bed it is by now.
const CASTLE_BED := {"mapId": "castle_chamber", "x": 16, "y": 3, "facing": "down"}


func _init(state: GameStateScript) -> void:
	owner = state


## A monster's blow lands on the hero; returns true when it was the last.
func hurt(amount: int) -> bool:
	var last := owner.hero.hp > 0 and amount >= owner.hero.hp
	lent = last and Pets.knows(owner.settlement, "nine_lives") and _todays("nine_lives")
	spared = lent or (last and _once_today("paysTheFerryman"))
	owner.hero.hp = 1 if spared else maxi(0, owner.hero.hp - amount)
	owner.mark_dirty()
	owner.hp_changed.emit(owner.hero.hp, int(owner.hero.stats["maxHp"]))
	return owner.hero.hp == 0


## Whether a worn `passive` that works once a day has its turn left, taken now.
func _once_today(passive: String) -> bool:
	return HeroRules.passives(owner.hero, owner.pack)[passive] and _todays(passive)


## Whether `thing` still has the day's turn, taken now: kept with what was picked
## today (Gathering.is_ready).
func _todays(thing: String) -> bool:
	if not Gathering.is_ready(owner.world, thing):
		return false
	owner.world.gathered_at[thing] = int(owner.world.steps)
	return true


## A blow comes at the hero at `now`, a `shot` or not: true when the Aegis of
## the Ash (or the Warden's whole set, PIX-621) takes it whole (PIX-376), the
## first of a fight, after CALM_SECONDS without one; or when it is a fight's
## first shot, and goes through the hat it has been through before.
func wards(now: float, shot := false) -> bool:
	var first := now - _last_blow_at >= CALM_SECONDS
	_last_blow_at = now
	if first:
		_missed = false
		_sewn = false
	var worn := HeroRules.passives(owner.hero, owner.pack)
	if first and worn["blocksFirstBlow"]:
		return true
	if not shot or _missed or not worn["missesFirstShot"]:
		return false
	_missed = true
	return true


## Struck to under a third of their health, once a fight, a hero with the
## thimble on is sewn up by a quarter of it; how much took.
func sews_up() -> int:
	var most := int(owner.hero.stats["maxHp"])
	if _sewn or owner.hero.hp <= 0 or owner.hero.hp * 3 >= most or not HeroRules.passives(owner.hero, owner.pack)["sewsUp"]:
		return 0
	_sewn = true
	return heal_hero(ceili(most / 4.0))


## Whether the foe that just bit the hero at `now` freezes for it (the
## snowman's mittens).
func freezes_back(now: float) -> bool:
	if now - _froze_at < FREEZE_SECONDS or not HeroRules.passives(owner.hero, owner.pack)["freezesBack"]:
		return false
	_froze_at = now
	return true


## A heal that lands, up to the cap; returns how much took.
func heal_hero(amount: int) -> int:
	var healed_by := mini(int(owner.hero.stats["maxHp"]), owner.hero.hp + amount) - owner.hero.hp
	owner.hero.hp += healed_by
	owner.mark_dirty()
	owner.healed.emit()
	owner.hp_changed.emit(owner.hero.hp, int(owner.hero.stats["maxHp"]))
	return healed_by


## The rest ticks that fill an empty hero's mana or energy, whatever the
## level: twelve seconds of them (PlayerHealth.REST_TICK). At a twentieth a
## tick a mage stood 35 seconds between two fights.
const REST_TICKS := 6


## Out of a fight every hero's mana or stamina comes back (PIX-187), whole
## in REST_TICKS. Returns what came back.
func regen_resting() -> int:
	# Candles at home bring it back a point faster (PIX-179).
	var step := ceili(float(owner.hero.stats["maxMp"]) / REST_TICKS) + roundi(owner.household.home_buff("regen"))
	var back := mini(int(owner.hero.stats["maxMp"]), owner.hero.mp + step) - owner.hero.mp
	# Health trickles back too (PIX-206), slowly: a bed or a potion is quicker.
	var mended := 0
	if owner.hero.hp > 0:
		mended = mini(int(owner.hero.stats["maxHp"]), owner.hero.hp + rest_mend()) - owner.hero.hp
	if back > 0 or mended > 0:
		owner.hero.mp += back
		owner.hero.hp += mended
		owner.mark_dirty()
		owner.hp_changed.emit(owner.hero.hp, int(owner.hero.stats["maxHp"]))
	return back


## The health a quiet moment gives back (PIX-206): a hundredth, at least one.
func rest_mend() -> int:
	return maxi(1, floori(int(owner.hero.stats["maxHp"]) * 0.01))


## A fighter's stamina comes back each turn of a fight (staminaRegen, from
## monsterTurn); casters' mana does not. Returns what came back.
func regen_stamina() -> int:
	var back := mini(int(owner.hero.stats["maxMp"]), owner.hero.mp + Skills.stamina_regen(owner.hero)) - owner.hero.mp
	if back > 0:
		owner.hero.mp += back
		owner.mark_dirty()
		owner.hp_changed.emit(owner.hero.hp, int(owner.hero.stats["maxHp"]))
	return back


## Energy a landed blow gives back (PIX-693), up to the cap.
func gain_energy(amount: int) -> void:
	var back := mini(int(owner.hero.stats["maxMp"]) - owner.hero.mp, amount)
	if back > 0:
		owner.hero.mp += back
		owner.mark_dirty()
		owner.hp_changed.emit(owner.hero.hp, int(owner.hero.stats["maxHp"]))


## The health a potion gives back (PIX-217): its own, or a share of the
## hero's whole health where it has one, whichever is more.
func hp_restore(item: Dictionary) -> int:
	return maxi(int(item.get("restoreHp", 0)), roundi(float(item.get("restoreHpShare", 0.0)) * int(owner.hero.stats["maxHp"])))


## What drinking or eating `item` mends now, the Healers' Hall and the
## home's herbs counted (PIX-180).
func mends(item: Dictionary) -> int:
	var more := float(HeroRules.passives(owner.hero, owner.pack)["foodBonus"]) if item.get("category", "") == "food" else 0.0
	return roundi(hp_restore(item) * _potency() * (1.0 + more))


## The mana or energy it gives back now, as `mends`.
func fills(item: Dictionary) -> int:
	return roundi(int(item.get("restoreMp", 0)) * _potency())


func _potency() -> float:
	return 1.0 + owner.holdings.commission_buff("potion") + owner.household.home_buff("potion")


## Whether `item` is taken for its health, so waits on the drink's cooldown
## in a fight (PIX-694): a cure mends a little too, but goes for the cure.
static func is_mending(item: Dictionary) -> bool:
	return item.has("restoreHp") and not item.has("cures")


## Whether `item` is drunk or eaten at all.
static func is_taken(item: Dictionary) -> bool:
	return item.has("restoreHp") or item.has("restoreMp") or item.has("cures") or item.has("opens") or item.has("drunk")


## The potions carried that give `what` ("restoreHp", what the heal key
## drinks, or "restoreMp"), by id. One for mana given a slot of its own is
## left to it; the heal key passes over none.
func _potions(what: String) -> Array:
	return owner.pack.items.keys().filter(func(id: String) -> bool:
		var item := Catalog.item(id)
		return int(owner.pack.items[id]) > 0 and item.get("category", "") == "potions" and item.has(what) and not item.has("cures") \
			and (what == "restoreHp" or id not in owner.pack.quick))


## How many of them there are: health potions, what the heal key can still
## drink.
func potions_left(what := "restoreHp") -> int:
	return _potions(what).reduce(func(sum: int, id: String) -> int: return sum + int(owner.pack.items[id]), 0)


## The potion that fits what is missing of the hero's health (PIX-694), or of
## their mana: the smallest that fills it, else the largest; between two alike
## the one that refills itself (the Everflask), then the cheaper. For mana, one
## that mends too is kept for last. "" with none.
func best_potion(what := "restoreHp") -> String:
	var health := what == "restoreHp"
	var missing := int(owner.hero.stats["maxHp"]) - owner.hero.hp if health else int(owner.hero.stats["maxMp"]) - owner.hero.mp
	var best := ""
	var rank: Array = []
	for id: String in _potions(what):
		var item := Catalog.item(id)
		var gives := mends(item) if health else fills(item)
		var enough := gives >= missing
		var its := [int(not health and item.has("restoreHp")), 0 if enough else 1, gives if enough else -gives, 0 if item.has("emptiesTo") else 1, int(item["value"])]
		if best == "" or its < rank:
			best = id
			rank = its
	return best


# ---- the quick slots -------------------------------------------------------------------

## What each quick slot drinks for until the player puts something in it
## (InventoryState.quick): health, then mana or energy; the last is empty.
const PICKS: Array[String] = ["restoreHp", "restoreMp", ""]


## What quick slot `slot` holds: {"id", "left", "for"}. What the player put
## there while there is some; else the potion that fits what the slot is "for"
## (PICKS), of all that are left; else what they put there, none left. "id" is
## "" when it is empty, "for" when it holds the player's own choice.
func quick(slot: int) -> Dictionary:
	var chosen := owner.pack.quick[slot]
	var own := {"id": chosen, "left": int(owner.pack.items.get(chosen, 0)), "for": ""}
	if own["left"] > 0 or PICKS[slot] == "":
		return own
	var best := best_potion(PICKS[slot])
	return own if best == "" and chosen != "" else {"id": best, "left": potions_left(PICKS[slot]), "for": PICKS[slot]}


## The quick slot `item_id` is in now, -1 for none: the player's choice before
## what a slot picks.
func quick_slot(item_id: String) -> int:
	var put := owner.pack.quick.find(item_id)
	return put if put >= 0 else range(PICKS.size()).map(func(slot: int) -> String: return quick(slot)["id"]).find(item_id)


## Puts `item_id` in quick slot `slot`; what was there goes where this one
## was, as on the skills' keys. Put again where it already is, it comes out
## and the slot picks by itself: false then.
func put_quick(item_id: String, slot: int) -> bool:
	var quick := owner.pack.quick
	var stays := quick[slot] != item_id
	var was := quick.find(item_id)
	if was >= 0:
		quick[was] = quick[slot] if stays else ""
	if stays:
		quick[slot] = item_id
	owner.pack_changed()
	return stays


## Why `item` would do nothing for the hero now, in words: what it fills is
## full, and it cures nothing of theirs (`ailing`). "" when it would.
func needless(item: Dictionary, ailing: Array) -> String:
	if item.has("opens"):
		return NightGoods.refuses(item["opens"])
	if item.has("drunk"):
		return Text.t("One at a time. The last one is still at work.") if Brewing.under(item["drunk"], owner.hero, owner.world.steps) else ""
	var hurt: bool = item.has("restoreHp") and owner.hero.hp < int(owner.hero.stats["maxHp"])
	var spent: bool = item.has("restoreMp") and owner.hero.mp < int(owner.hero.stats["maxMp"])
	if hurt or spent or item.get("cures", "") in ailing:
		return ""
	if item.has("cures") or item.has("restoreHp") == item.has("restoreMp"):
		return Text.t("You have no need of that right now.")
	return Text.t("You're already at full health.") if item.has("restoreHp") else Text.t("Your %s is already full.") % Skills.resource_label(owner.hero.role_id)


## 60 + 3 per point of strength (worn grants included) + carry passives + their
## animal's bags.
func carry_capacity() -> int:
	var strength: int = owner.hero.stats.get("strength", 0) + owner.pack.granted_stat("strength")
	return 60 + strength * 3 + int(HeroRules.passives(owner.hero, owner.pack)["carryBonus"]) + Pets.bags(owner.settlement)


## The hero as drawn on the map: plain clothes under whatever is worn
## (Figures.dressed), with `trying` (slot -> item id) on instead: the counter's
## card (PIX-336).
func hero_art(trying := {}) -> Dictionary:
	var beard := {"beard": "borrowed"} if Brewing.under("beard", owner.hero, owner.world.steps) else {}
	return Figures.dressed(owner.hero.role_id, owner.pack.worn_items().merged(trying, true), owner.hero.look.merged(beard))


## And in the book (HeroDoll.wear).
func hero_clad(trying := {}) -> Dictionary:
	return Figures.clad(owner.hero.role_id, owner.pack.worn_items().merged(trying, true), owner.hero.look)


## Puts on a gear piece (EQUIP): into its slot, a ring onto the empty finger
## (else the first). Whatever was there goes back to the pack.
func equip(uid: String) -> bool:
	var instance := owner.pack.gear_by_uid(uid)
	if instance.is_empty() or owner.pack.is_equipped(uid):
		return false
	var slot: String = Catalog.item(instance["itemId"]).get("slot", "")
	if slot == "":
		return false
	if slot == "ring":
		slot = "ring1" if not owner.pack.equipped.has("ring1") else ("ring2" if not owner.pack.equipped.has("ring2") else "ring1")
	owner.pack.equipped[slot] = uid
	# The last piece of a set on (PIX-623): the village has something to say.
	var set_id := String(Catalog.item(instance["itemId"]).get("set", ""))
	var whole: Dictionary = Catalog.armour_set(set_id)
	if set_id != "" and int(owner.pack.set_counts().get(set_id, 0)) == (whole["pieces"] as Array).size():
		owner.last_deed = {"kind": "outfit", "of": set_id, "set": Text.mid(String(whole["name"]))}
	owner.pack_changed()
	owner.hp_changed.emit(owner.hero.hp, int(owner.hero.stats["maxHp"]))
	# Sela's cap on (PIX-197): the night moves on to the fires.
	if owner.progression.prologue == Prologue.CAP and slot == "head":
		owner.questing.prologue_on()
	return true


## Takes off whatever fills a slot (UNEQUIP).
func unequip(slot: String) -> bool:
	if not owner.pack.equipped.has(slot):
		return false
	owner.pack.equipped.erase(slot)
	owner.pack_changed()
	return true


## Leaves items on the road (DROP): one, or `count` of them.
func drop_item(item_id: String, count := 1) -> bool:
	if owner.pack.items.get(item_id, 0) <= 0:
		return false
	owner.pack.remove_item(item_id, count)
	owner.pack_changed()
	return true


## Leaves a gear piece behind (DROP_GEAR); never one being worn, what there is
## only one of, nor Sela's cap on the Night of Ash (PIX-344).
func drop_gear(uid: String) -> bool:
	var piece := owner.pack.gear_by_uid(uid)
	if owner.pack.is_equipped(uid) or piece.is_empty() or Catalog.is_unique(piece["itemId"]) or Prologue.keeps(owner.progression.prologue, piece["itemId"]):
		return false
	owner.pack.gear.assign(owner.pack.gear.filter(func(piece: Dictionary) -> bool: return piece["uid"] != uid))
	owner.pack_changed()
	return true


## Drinks or eats something (USE_ITEM): health and mana up to their caps.
## The cure, if any, is for the world to apply to the hero's live ailments
## (`ailing`, their kinds). One that would do nothing now (the bar it fills
## is full, nothing of its to cure) is kept, and `text` says why (PIX-472:
## a 25 g potion went for "Restored 0 HP"). Returns {used, text, cures}.
func use_item(item_id: String, ailing: Array = []) -> Dictionary:
	var item := Catalog.item(item_id)
	if owner.pack.items.get(item_id, 0) <= 0 or not is_taken(item):
		return {"used": false, "text": "", "cures": ""}
	var why := needless(item, ailing)
	if why != "":
		return {"used": false, "text": why, "cures": ""}
	# The day's first bottle is on the house (the refill ring).
	var refilled: bool = item["category"] == "potions" and _once_today("sparesPotion")
	if not refilled:
		owner.pack.remove_item(item_id)
		# The Everflask stays in the pack, empty, till a night's sleep (PIX-376).
		if item.has("emptiesTo"):
			owner.pack.add_item(item["emptiesTo"])
	if item.has("opens"):
		owner.pack_changed()
		return {"used": true, "text": NightGoods.open(item["opens"]), "cures": ""}
	if item.has("drunk"):
		Brewing.drink(item["drunk"], owner.hero, owner.world.steps)
		owner.pack_changed()
		return {"used": true, "text": Text.doc("brewing")["tastes"][item["drunk"]], "cures": ""}
	var parts: Array[String] = []
	if item.has("restoreHp"):
		var healed := mini(int(owner.hero.stats["maxHp"]), owner.hero.hp + mends(item)) - owner.hero.hp
		owner.hero.hp += healed
		parts.append(Text.t("%d HP") % healed)
	if item.has("restoreMp"):
		var restored := mini(int(owner.hero.stats["maxMp"]), owner.hero.mp + fills(item)) - owner.hero.mp
		owner.hero.mp += restored
		parts.append("%d %s" % [restored, Skills.resource_label(owner.hero.role_id)])
	owner.pack_changed()
	owner.healed.emit()
	owner.hp_changed.emit(owner.hero.hp, int(owner.hero.stats["maxHp"]))
	var text := Text.t("You use %s.") % item["name"]
	if not parts.is_empty():
		text += Text.t(" Restored %s.") % ", ".join(parts)
	if refilled:
		text += " " + Text.t("The bottle is full again.")
	return {"used": true, "text": text, "cures": item.get("cures", "")}


## What a night at the inn costs, or in Sela's tent before it's rebuilt:
## the price a bed asks before it takes it (PIX-687), and takes.
func night_cost() -> int:
	return Town.rest_cost_for(owner.town_tier())


## The inn, or Sela's tent before it's rebuilt: a bed for coin, half price
## in a town (restAtInn). Returns the night's line: one line on the plate
## (PIX-672: with Sela's word on the first night it was three, over the
## room; her word is her talk's now, Letters.room_line).
func rest_at_inn(until := 0) -> String:
	var cost := night_cost()
	if owner.pack.gold < cost:
		return Text.t("No coin, no bed: a night costs %d gold.") % cost
	owner.pack.gold -= cost
	owner.make_whole()
	owner.spoils.wake_the_wilds()
	# A night in a bed is a night (PIX-246): the hero wakes when they asked to,
	# whole or not when they lay down - skipping the dark is reason enough.
	sleep_till(until)
	# While the inn is ash the bed is Sela's tent, as her offer says (PIX-595).
	var inn := owner.holdings.project_built("the_inn")
	var line := (Text.t("You wake at the inn, whole again. -%d gold.") if inn else Text.t("You wake in Sela's tent, whole again. -%d gold.")) % cost
	# The inn rebuilt (PIX-206): a real bed leaves the hero rested a while.
	if inn:
		# Tam's stew back on the menu (PIX-255): longer, with a word for it.
		var stew := owner.holdings.inn_rested()
		var fights := int(Town.rested_terms("innFights")) + int(stew["fights"])
		owner.settlement.house["rested"] = maxi(int(owner.settlement.house.get("rested", 0)), fights)
		var rested := String(stew["line"]) if String(stew["line"]) != "" else Text.t("Rested: more XP for %d fights.")
		line += " " + rested % fights
	owner.pack_changed()
	# Saved as they wake, rested too: the quill and "Saved" (PIX-302 step 4).
	owner.save_now(owner.SLEPT)
	return line


## The night that was in a bottle (Brewing): wherever one is, whole by the morning. Its line.
func sleep_it_off() -> String:
	owner.make_whole()
	owner.spoils.wake_the_wilds()
	sleep_till()
	owner.pack_changed()
	return Text.t("It's morning. You slept standing up, and nobody heard you snore.")


## A moment on a waystation's bench by its ember lamp (PIX-322): whole
## again, health and mana or stamina both, for nothing and no time; the
## line to show.
func rest_on_bench() -> String:
	owner.make_whole()
	return Text.t("You sit a while on the bench by the ember lamp. Its warmth mends you.")


## On the bench in the Royal Gardens, once a day: whole, and rested as the inn
## leaves one (rest_at_inn), for nothing; the line to show.
func rest_in_gardens() -> String:
	if not Gathering.is_ready(owner.world, Royal.GARDENS):
		return Text.t("You sit a little longer. The kingdom seems to manage.")
	owner.world.gathered_at[Royal.GARDENS] = int(owner.world.steps)
	owner.make_whole()
	var fights := int(Town.rested_terms("innFights"))
	owner.settlement.house["rested"] = maxi(int(owner.settlement.house.get("rested", 0)), fights)
	owner.pack_changed()
	owner.save_now()
	return Text.t("You sit among the roses, and nobody asks you for anything.") + " " + Text.t("Rested: more XP for %d fights.") % fights


## When a bed can be told to wake the hero, in steps from six in the morning:
## the morning itself, noon, the evening the square fills, the night well fallen.
const WAKES: Array[int] = [0, 360, 720, 960]


## A sleep (PIX-246): the clock runs on to `until` (WAKES), the next morning if
## nothing was asked. True when it went through a night, which is when what a
## night brings comes: an empty Everflask fills itself again (PIX-376); a nap
## brings none of it.
## The bed saves once the night has done all it does (`save_now(SLEPT)`: the
## quill with "Saved" under it, PIX-302 step 4).
func sleep_till(until := 0) -> bool:
	var day := Gathering.day_of(owner.world.steps)
	owner.world.steps = DayNight.next_at(owner.world.steps, until)
	owner.mark_dirty()
	if Gathering.day_of(owner.world.steps) == day:
		return false
	for item_id: String in owner.pack.items.keys():
		var full := String(Catalog.item(item_id).get("fillsTo", ""))
		if full != "":
			var count := int(owner.pack.items[item_id])
			owner.pack.remove_item(item_id, count)
			owner.pack.add_item(full, count)
			owner.pack_changed()
	return true


## Defeat is forgiving (RETURN_TO_WORLD after a loss): wake healed, purse
## intact but for the toll. Returns where to wake (`waking`). The fall is
## the village's news (PIX-618), by the `region` it was in (MapData's).
## The foe that did it keeps the toll (PIX-622: `by`, Foes.feller's {spawn,
## kind}), and the waking line names it, with its kind (Grudge.called).
## Fallen `among_ours`, in a battle of the realm's, they lose none: the
## soldiers who bring them back don't go through pockets. One whose `level`
## stood Bearing.OVER above theirs is told as such: the sea cave's master had
## a hero of level 4 down in eight seconds, and nothing said why.
func wake_at_inn(region := "", by := {}, among_ours := false, level := 0) -> Dictionary:
	owner.last_deed = {"kind": "fall", "of": region}
	var inn := fall(among_ours)
	# Fallen in the dark, they wake with the morning: the same night's road
	# had them down again within the minute.
	if not among_ours and DayNight.is_night(owner.world.steps):
		sleep_till()
	Hessa.felled(String(by.get("kind", "")), owner)
	var keeper := owner.spoils.hold_grudge(String(by.get("spawn", "")), String(by.get("kind", "")), int(inn["lost"]))
	owner.save_now()
	var said := wake_line(inn["woke"], inn["lost"], "" if keeper.is_empty() else Grudge.called(keeper))
	if Keepsakes.purse_safe(owner) and owner.pack.gold > 0:
		var still := {"inn": Text.t("You wake at the inn, every coin still yours."), "castle": Text.t("You wake in your own bed, every coin still yours.")}
		said = still.get(inn["woke"], Text.t("You wake beside Sela's tent, every coin still yours.")) \
				+ " " + Text.t("Nobody goes home from here with an empty purse.")
	if level >= owner.hero.level + Bearing.OVER:
		# In the second sentence's place: the bank can wait, and the board. Four
		# falls in a row to guards two levels up said who had the gold, never why.
		var why := Text.t("That foe was level %d and you are level %d: win some smaller fights first.") % [level, owner.hero.level]
		if not keeper.is_empty():
			why = Text.t("%s has it, level %d to your %d: win some smaller fights first.") % [Grudge.called(keeper), level, owner.hero.level]
		said = "%s. %s" % [said.get_slice(". ", 0), why]
	owner.message.emit(said)
	return inn


## What a fall does to the hero, unsaved and unsaid (a save loaded at 0 HP
## falls so too, PIX-504): where to wake (`waking`) and the gold `lost`.
func fall(among_ours := false) -> Dictionary:
	owner.settlement.bard_song = false
	var inn := waking(owner.progression.prologue, Town.done_projects(owner.settlement), Crowning.lives_in_castle(owner.settlement))
	owner.make_whole()
	# A fall doesn't wake the wilds (PIX-206): what was cleared stays cleared,
	# and what was not is still out there. A night's rest wakes them.
	# It costs a tenth of the gold carried (PIX-192), never what's banked;
	# the night of the fire is a lesson, not a toll.
	var lost := 0 if among_ours else owner.spoils.death_toll()
	owner.pack.gold -= lost
	owner.pack_changed()
	return inn.merged({"lost": lost})


## Where a fall wakes (PIX-347): {mapId, x, y, facing, woke}. On the Night
## of Ash before the gate, on the road where the night began (the courier
## hasn't come in yet); while the inn is rubble, beside Sela's tent on the
## square, not on it; else their own bed in the `castle` once it is theirs, or
## the inn.
static func waking(prologue: int, done: Array, castle := false) -> Dictionary:
	if prologue == Prologue.SCAVENGER or prologue == Prologue.GATE:
		return Prologue.start().merged({"woke": "road"})
	if Town.ashes_tent(done).x >= 0:
		return Town.ashes_wake().merged({"mapId": "town", "woke": "tent"})
	if castle:
		return CASTLE_BED.merged({"woke": "castle"})
	return Catalog._data()["innRest"].merged({"woke": "inn"})


## What waking says, by where (`waking`) and the gold the fall cost.
static func wake_line(woke: String, lost: int, keeper := "") -> String:
	match woke:
		"road":
			return Text.t("You come to on the road. Pixelheim is still burning ahead.")
		"tent":
			if keeper != "":
				return Text.t("You wake beside Sela's tent, %d gold lighter. %s has it: see the bounty board.") % [lost, keeper]
			if lost > 0:
				return Text.t("You wake beside Sela's tent, %d gold lighter. What isn't banked is a fallen hero's to lose.") % lost
			return Text.t("You wake beside Sela's tent, your cuts bound. She has patched up worse.")
		"castle":
			if keeper != "":
				return Text.t("You wake in your own bed, %d gold lighter. %s has it: see the bounty board.") % [lost, keeper]
			if lost > 0:
				return Text.t("You wake in your own bed, %d gold lighter. What isn't banked is a fallen hero's to lose.") % lost
			return Text.t("You wake in your own bed. Several people carried you here. None of them will say who dropped you.")
	if keeper != "":
		return Text.t("You wake at the inn, %d gold lighter. %s has it: see the bounty board.") % [lost, keeper]
	if lost > 0:
		return Text.t("You wake at the inn, %d gold lighter. What isn't banked is a fallen hero's to lose.") % lost
	return Text.t("You wake at the inn. The innkeeper says nothing. Kind of her.")
