class_name ShopShelves
extends RefCounted
## areas: trade
## The left-hand page of a keeper's counter (ShopScreen): their goods on the
## boards with their prices, the shop cat, and the hero trying the chosen
## piece on. At a trade's tab the boards are the bench: what the chosen work
## takes on the first, and what it makes under it.

## What stands two deep on a shelf.
const PILED := ["bread", "cheese_wheel", "dried_meat"]
## Where the hero stands, on the shelves' foot before the last board: on it,
## they hid the label hanging over them.
const TRIES := 134.0
const TRIES_LARGE := 146.0
const FOOT := 203.0
## How far round the shelves' dots a press still turns them.
const DOTS := 20.0
const CAT_S := 0.45
const BREW_S := 0.18

var page: ShopScreen
## The goods on the shelves, and the shelves' page shown.
var wares: Array[Dictionary] = []
var shelf := 0
## The thread's way off the shelves: which board's, and from where across.
var off_shelf := Vector2.ZERO
## What the drawings made for Large reading text are called by.
var _large := "_large" if GameState.settings.large_text else ""

## How far down its picture an icon's lowest pixel is.
static var _feet := {}


func _init(of: ShopScreen) -> void:
	page = of


## The goods, ten to a page (eight with Large reading text), and the cat in
## the last places. A good is two or three layers, so a page is all that is
## ever built.
func lay() -> void:
	var on := page.sheet("shelves")
	Layout.clear(on)
	var m: Dictionary = page.marks["shelves"]
	var goods := int(m["goods"])
	var pages := maxi(1, ceili(float(wares.size()) / goods))
	var buying := page.tabs[page.tab] == "Buy"
	if buying and not page.rows.is_empty():
		shelf = page.selected / goods
	shelf = clampi(shelf, 0, pages - 1)
	# How many lines the strip hanging over each place takes, by its column.
	var hangs := {}
	for place in mini(goods, wares.size() - shelf * goods):
		var one := wares[shelf * goods + place]
		var at := place_of(place)
		var chosen := buying and not page.resting and shelf * goods + place == page.selected
		var free := int(one.get("cost", 0)) == 0
		var lines := _good(on, {
			"icon": one["icon"], "label": String(one["label"]) + (" \u00d7%d" % one["count"] if int(one.get("count", 1)) > 1 else ""),
			"words": String(one.get("price", "")) if free else Text.thousands(int(one["cost"])), "coin": not free,
			"kind": "owned" if free else "" if one["enabled"] else "dear", "sign": _sign(one), "better": _better(one), "rarity": InventoryState.rank(one.get("piece", {})), "under": hangs.get(at.x, 1),
		}, at.x, at.y, chosen)
		hangs[at.x] = lines
		if chosen:
			page.loop(on, "shop/loop_%s%d" % ["large_" if _large != "" else "", lines], at.x, at.y)
			off_shelf = Vector2(at.x + float(m["good"]["edge"]), _board_of(place) + 1)
	if pages > 1:
		var middle: Array = m["pips"]["middle"]
		for index in pages:
			on.add_child(page.stamp("shop/pip_on" if index == shelf else "shop/pip", float(middle[0]) + roundf((index - (pages - 1) / 2.0) * float(m["pips"]["step"])), middle[1]))
		on.add_child(page.stamp("shop/more", float(middle[0]) + roundf((pages + 1) / 2.0 * float(m["pips"]["step"])) + 2.0, middle[1]))
	_cat(on)
	if not page.resting and not page.rows.is_empty():
		var row := page.rows[page.selected]
		if row.has("piece"):
			_try_on(on, String(row.get("item_id", row["icon"])))


## Where the good at `place` of a page stands: its middle across, and its
## board's top.
func place_of(place: int) -> Vector2:
	var columns: Array = page.marks["shelves"]["columns"]
	return Vector2(columns[place % columns.size()], page.marks["shelves"]["boards"][_board_of(place)])


func _board_of(place: int) -> int:
	return place / (page.marks["shelves"]["columns"] as Array).size()


## Which of the goods the art pixel `at` of the page is on, -1 for none.
func good_at(at: Vector2) -> int:
	var goods := int(page.marks["shelves"]["goods"])
	var box: Array = page.marks["shelves"]["good"]["box"]
	for place in mini(goods, wares.size() - shelf * goods):
		if Rect2(place_of(place) + Vector2(box[0], box[1]), Vector2(box[2], box[3])).has_point(at):
			return shelf * goods + place
	return -1


## Whether the art pixel `at` is on the dots of shelves that have more pages.
func on_dots(at: Vector2) -> bool:
	var m: Dictionary = page.marks["shelves"]
	return wares.size() > int(m["goods"]) and Vector2(m["pips"]["middle"][0], m["pips"]["middle"][1]).distance_to(at) < DOTS


## The hero before the last board, by the cat, in the chosen piece.
func _try_on(on: Control, item_id: String) -> void:
	var slot := String(Catalog.item(item_id).get("slot", ""))
	if slot == "":
		return
	var look := GameState.upkeep.hero_art({slot: item_id})
	var at := Vector2(TRIES_LARGE if _large != "" else TRIES, FOOT)
	on.add_child(page.stamp("shop/shade", at.x, at.y))
	var hero := AnimatedSprite2D.new()
	hero.sprite_frames = Figures.frames(look)
	hero.scale = Vector2(Book.PX, Book.PX)
	hero.position = (at - Vector2(0, Figures.feet(look))) * Book.PX
	hero.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hero.animation = Figures.pick(hero.sprite_frames, "idle", "down")
	if not GameState.settings.reduce_motion:
		hero.play()
	on.add_child(hero)


## The cat asleep in the last places, whatever the shelves hold.
func _cat(on: Control) -> void:
	var cat := page.piece("shop/cat", 0)
	on.add_child(cat)
	page.flutter(cat, "shop/cat", CAT_S)


## A good's sign: the town's own, the owner's pick, or this visit's sale.
static func _sign(one: Dictionary) -> String:
	if String(one["key"]).begins_with("sold:"):
		return "again"
	match String(one.get("tag", "")):
		"Pixelheim's own":
			return "own"
		"Owner's pick":
			return "pick"
	return ""


## Whether a good is marked as the pack marks a piece better than what's worn:
## among swords, bows and staves a newcomer can't tell which are for them.
static func _better(one: Dictionary) -> bool:
	var piece: Dictionary = one.get("piece", {})
	return not piece.is_empty() and GameState.trade.verdict({"uid": ""}.merged(piece)) == "better"


# ---- the bench -------------------------------------------------------------------------

## The bench instead, for the chosen `row` of `tab` ({} for none): what it
## takes, an arrow, and what it makes, lit; the anvil or the cauldron under
## it.
func lay_bench(tab: CounterTab, row: Dictionary) -> void:
	var on := page.sheet("shelves")
	Layout.clear(on)
	var m: Dictionary = page.marks["bench"]
	if not row.is_empty():
		var takes := tab.takes(row)
		for index in mini(takes.size(), (m["takes"] as Array).size()):
			_good(on, takes[index], float(m["takes"][index][0]), float(m["takes"][index][1]), false)
			if index > 0:
				on.add_child(page.stamp("shop/plus", m["plus"][index - 1][0], m["plus"][index - 1][1]))
		var makes := tab.makes(row)
		if not makes.is_empty():
			on.add_child(page.piece("shop/makes"))
		for index in mini(makes.size(), (m["makes"] as Array).size()):
			_good(on, makes[index], float(m["makes"][index][0]), float(m["makes"][index][1]), true)
	match tab.bench():
		"shop/cauldron":
			var brew := page.piece("shop/cauldron", 1)
			on.add_child(brew)
			page.flutter(brew, "shop/cauldron", BREW_S)
		"shop/anvil":
			on.add_child(page.piece("shop/anvil"))
	_cat(on)


# ---- a thing on a board ----------------------------------------------------------------

## A thing standing on a board, `x` its middle and `y` the board's top: its
## "icon" (two deep where it comes in piles, but not "under" a strip of two
## lines, whose words it hid; pencilled when it can't be had: "kind" "dear" or
## "lack"), a tag with its "words" (after a coin, unless
## told), and its "label" on a strip under it, lit when `chosen`. Gives how
## many lines the strip took.
func _good(on: Control, one: Dictionary, x: float, y: float, chosen: bool) -> int:
	var g: Dictionary = page.marks["shelves"]["good"]
	var tag: Dictionary = g["tag"]
	var words := String(one.get("words", ""))
	var coin: bool = one.get("coin", false)
	var kind := String(one.get("kind", ""))
	var sketched := kind in ["dear", "lack"]
	var piled: bool = one["icon"] in PILED and not sketched and int(one.get("under", 1)) == 1
	var behind := Vector2(g["pile"][0], g["pile"][1]) if piled else Vector2.ZERO
	var long := roundf(Book.wide(words, int(tag["words"]["size"]), true) / Book.PX) + float(tag["paper"][0 if coin else 1])
	var full := 16.0 + (behind.x + float(tag["gap"]) + long if words != "" else 0.0)
	var left := maxf(float(g["least"]), roundf(x - full / 2.0))
	var picture := ItemIcons.texture(one["icon"])
	if chosen:
		on.add_child(page.stamp("shop/light" + _large, x, y))
	if sketched:
		on.add_child(page.stamp("shop/sketch", left, y + float(g["sketch"])))
		on.add_child(GoodsPage.icon(SkillsScreen.pencilled(picture, "far"), left + 8.0, y + float(g["sketch"]) + 8.0))
	else:
		on.add_child(page.stamp("shop/shade_pile" if piled else "shop/shade", left + 8.0, y))
		for deep: Vector2 in ([behind, Vector2.ZERO] if piled else [Vector2.ZERO]):
			var thing := GoodsPage.icon(picture, left + 8.0 + deep.x, 8.0)
			thing.position.y = (y - _foot_of(picture) + deep.y) * Book.PX
			on.add_child(thing)
	if words != "":
		var at := Vector2(left + 16.0 + behind.x + float(tag["gap"]), y + float(tag["top"]))
		var stands: Array = page.paper["stamps"]["shop/tag.png"]
		on.add_child(page.stretched("shop/tag", Rect2(at.x - float(stands[0]), at.y - float(stands[1]), long + float(tag["picture"]), page.art("shop/tag").get_height())))
		if coin:
			on.add_child(page.stamp("shared/coin_small", at.x + float(tag["coin"][0]), at.y + float(tag["coin"][1])))
		page.word(on, tag["words"], words, UiStyle.LAMP if sketched else UiStyle.GAIN if kind == "owned" else UiStyle.INK, true, at - Vector2(0.0 if coin else float(tag["words"]["box"][0]) - float(tag["plain"]), 0))
	var name: Dictionary = g["name"]
	var strip: Dictionary = g["strip"]
	var lines := _on_strip(String(one["label"]), int(name["size"]), float(name["box"][2]) * Book.PX, chosen)
	var half := roundf(Book.widest(lines, int(name["size"]), chosen) / Book.PX / 2.0) + float(strip["wider"]) / 2.0 - 1.0
	on.add_child(page.stretched("shared/label_on" if chosen else "shared/label", Rect2(x - half, y + float(strip["top"]), half * 2.0 + 2.0, strip["tall"][lines.size() - 1])))
	page.word(on, name, "\n".join(lines), UiStyle.LAMP if chosen else GoodsPage.tone(String(one.get("rarity", ""))), chosen, Vector2(x, y))
	var head := Vector2(x - half - 2.0, y + float(strip["top"]) + roundf(float(strip["tall"][lines.size() - 1]) / 2.0))
	if one.get("better", false):
		on.add_child(page.stamp("shared/better", head.x, head.y))
	elif one.get("sign", "") == "again":
		# At the strip's head: hung under it, it stood beside the next board's good.
		on.add_child(page.stamp("shop/again", head.x, head.y))
	elif String(one.get("sign", "")) != "":
		on.add_child(page.stamp("shop/" + String(one["sign"]), x - half + float(g["sign"][0]), y + float(g["sign"][1])))
	return lines.size()


static func _foot_of(picture: Texture2D) -> int:
	if picture == null:
		return 0
	if not _feet.has(picture):
		_feet[picture] = picture.get_image().get_used_rect().end.y
	return _feet[picture]


## `text` on a strip `room` wide: a line, or two, the second ending in an
## ellipsis when it runs longer (the card says it whole).
static func _on_strip(text: String, px: int, room: float, bold: bool) -> PackedStringArray:
	if Book.wide(text, px, bold) <= room:
		return [text]
	var halves := Book.broken(text, 2, px, bold)
	if Book.widest(halves, px, bold) <= room:
		return halves
	var words := text.split(" ")
	var line := words[0]
	var at := 1
	while at < words.size() and Book.wide(line + " " + words[at], px, bold) <= room:
		line += " " + words[at]
		at += 1
	return [_cut(line, px, room, bold), _cut(" ".join(words.slice(at)), px, room, bold)] if at < words.size() else [_cut(line, px, room, bold)]


static func _cut(text: String, px: int, room: float, bold: bool) -> String:
	if Book.wide(text, px, bold) <= room:
		return text
	while text != "" and Book.wide(text + "\u2026", px, bold) > room:
		text = text.left(-1)
	return text.strip_edges() + "\u2026"
