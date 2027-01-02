class_name CounterTab
extends RefCounted
## areas: trade
## One tab of a keeper's counter (ShopScreen), in a script of its own: which
## keeper has it, its rows, what each says and costs, and what E does to it.
## A new tab is its script in this folder and its line in
## ShopScreen.counters; a question it leaves alone is answered as Hilda's
## trades do. The screen draws the answers and keeps what is chosen.
##
## A row has its `key` (what names the thing, whatever its place in the
## list), its `label` and `icon`, its `verb` (what E does, on the card),
## `enabled`, its `action` and, where a no can say more, `why_of`. In the
## last column stands its `cost` in gold, or a `price` in words (owned, max,
## done); by its name its `tag` (worn, junk) and its `note` (a gem, a level).
## At Buy and Sell it also has the `item_id` and the `piece` its card
## measures, and the `count` of a stack; one that only borrows an item's icon says
## `no_thing`, and has no weight.

## The counter it is a tab of.
var counter: ShopScreen


func _init(of: ShopScreen) -> void:
	counter = of


## Whether this keeper has it.
func offered() -> bool:
	return true


## What E does here, for the footer: a verb (a tab's name is a noun in
## French: « Forge », « Artisanat »).
func verb() -> String:
	return ""


## Its colour (tab_<kind>) and the thing drawn on it ("" for the satchel).
func look() -> Array[String]:
	return ["misc", ""]


func rows() -> Array[Dictionary]:
	return []


## What the list says when it has no row.
func nothing() -> String:
	return "Nothing here yet."


## The trade whose standing is told over the list, "" for none.
func job() -> String:
	return "smithing"


## Whether the last column counts gold, and so has a coin over it.
func in_gold() -> bool:
	return true


## The hero's pieces, worn ones first: a junk sword stood over the hammer in
## hand, and the first E tempered it.
static func worn_first() -> Array[Dictionary]:
	var pack := GameState.pack
	var out := pack.gear.filter(func(piece: Dictionary) -> bool: return pack.is_equipped(piece["uid"]))
	out.append_array(pack.gear.filter(func(piece: Dictionary) -> bool: return not pack.is_equipped(piece["uid"])))
	return out


# ---- its card --------------------------------------------------------------------------

## The piece `row` is about, {} for none.
func piece_of(row: Dictionary) -> Dictionary:
	return GameState.pack.gear_by_uid(row["key"])


## What the card says of `row`, a piece or an `item`, before what each says
## of itself anywhere (ShopScreen._card): its "line", "numbers" and "words".
func card(_row: Dictionary, item: Dictionary, piece: Dictionary) -> Dictionary:
	var numbers: Array[Dictionary] = []
	return {
		"line": InventoryScreen.row_line({"kind": "gear", "item_id": piece["itemId"], "piece": piece}) if not piece.is_empty() else "",
		"numbers": numbers, "words": PackedStringArray([String(item.get("description", ""))]),
	}


# ---- its bench -------------------------------------------------------------------------

## What stands under the bench ("" for nothing).
func bench() -> String:
	return "shop/anvil"


## What the work on `row` takes, each as ShopShelves._good draws it: the
## piece and the gold.
func takes(row: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var piece := piece_of(row)
	if not piece.is_empty():
		out.append({"icon": piece["itemId"], "label": gear_label(piece), "rarity": InventoryState.rank(piece)})
	if row.has("cost"):
		out.append({"icon": "gold_pile", "label": Catalog.item_name("gold_pile"), "words": Text.thousands(int(row["cost"])), "coin": true, "kind": "" if GameState.pack.gold >= int(row["cost"]) else "lack"})
	return out


## What it makes.
func makes(row: Dictionary) -> Array[Dictionary]:
	return [{"icon": row["icon"], "label": row["label"]}]


## The gem a work of `rule` takes (Economy.forge_rules).
static func gem_taken(rule: String) -> Dictionary:
	var gem := String(Economy.forge_rules(rule)["gem"])
	var have := mini(1, int(GameState.household.stock().get(gem, 0)))
	return {"icon": gem, "label": Catalog.item_name(gem), "words": "%d/1" % have, "kind": "" if have > 0 else "lack"}


# ---- words -----------------------------------------------------------------------------

## What came of a deal, said by the keeper: coin for one done, a no for a
## refusal.
func _after(ok: bool, done: String, refused: String) -> void:
	counter.status.text = done if ok else refused
	Sound.play("buy" if ok else "ui_deny")


static func gear_label(instance: Dictionary) -> String:
	var bonus: int = instance["bonus"]
	return InventoryState.gear_name(instance) + (" +%d" % bonus if bonus > 0 else "")


## The tag of a piece the hero wears.
static func worn_tag(uid: String) -> String:
	return Text.t("  (worn)").strip_edges() if GameState.pack.is_equipped(uid) else ""


static func joined(one: String, other: String) -> String:
	return other if one == "" else one if other == "" else "%s. %s" % [one, other]


## What `piece` is set against at Buy and Sell: what's worn in its place.
static func worn_line(worn: Dictionary) -> String:
	return Text.t("Worn: %s") % InventoryState.gear_name(worn) if not worn.is_empty() else Text.t("Worn: nothing there")
