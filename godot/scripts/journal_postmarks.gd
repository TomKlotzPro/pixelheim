class_name JournalPostmarks
extends JournalPage
## areas: quest
## The journal's Postmarks, the courier's own book: nine to earn, three by
## three - struck in their ink the day a place's first piece came, or an empty
## ring for one still to be stamped, its name kept back until the hero has been
## there - and the chosen place's page: who had post there, what the courier
## kept, the biggest catch.

## The last pieces a page names, the rest counted.
const BOOK_LINES := 6

## The places shown this hero (Post.pages).
var places: Array[String] = []


## Once the Post is open.
func there() -> bool:
	return GameState.posting.is_open()


func count() -> int:
	return places.size()


func goes_to(by: int, _held: bool) -> int:
	return -1 if places.is_empty() else place_by(by)


func fill() -> void:
	var post := GameState.post
	var content := journal.content
	places = Post.pages(post, GameState.world.discovered)
	var mark: Dictionary = journal.art.marks["postmarks"]
	var all := Post.book()
	# Counted against the rings drawn, reached or not.
	var stamped := all.filter(func(page: Dictionary) -> bool: return post.stamps.has(page["place"])).size()
	journal.count_line(Text.t("%d of %d stamped") % [stamped, all.size()], mark["count"])
	for i in all.size():
		var place: String = all[i]["place"]
		var at := _ring_at(place)
		var known := place in places
		journal.art.stamp(content, "journal/album_" + (place if post.stamps.has(place) else "empty"), at)
		var corner := Vector2(at[0], at[1]) - Vector2(mark["mark"][0], mark["mark"][1])
		var name: Array = mark["name"]
		if not known:
			BookSheet.say(content, "?", Vector2(at[0] + 0.5, at[1]), 24, UiStyle.FADED, true, "center")
			continue
		BookSheet.write(content, Catalog.place_name(place), [corner.x + name[0], corner.y + name[1], name[2], name[3]], journal.sizes([18, 17, 16]) if not journal.large else [20, 18, 16], UiStyle.INK if post.stamps.has(place) else UiStyle.FADED, post.stamps.has(place), "center", 2, 6.4)
		journal.press_on(content, [corner.x, corner.y, mark["cell"][0] - 2, mark["cell"][1]], journal.choose.bind(places.find(place)))
	if places.is_empty():
		BookSheet.write(journal.about, Text.t("No pages yet. Deliver a piece of post and its place gets a page."), [230, 90, 170, 0], journal.sizes([20, 18]), UiStyle.FADED, false, "center", 4)
		return
	journal.choose(0)


func _ring_at(place: String) -> Array:
	var mark: Dictionary = journal.art.marks["postmarks"]
	var at := Post.book().find_custom(func(page: Dictionary) -> bool: return page["place"] == place)
	var columns := int(mark["columns"])
	return [mark["grid"][0] + (at % columns) * mark["cell"][0] + mark["mark"][0], mark["grid"][1] + (at / columns) * mark["cell"][1] + mark["mark"][1]]


## The place under or over the chosen one; from the foot of a column the
## next one's head, so W/S alone reach them all.
func place_by(by: int) -> int:
	var columns := int(journal.art.marks["postmarks"]["columns"])
	var order: Array[String] = []
	for column in columns:
		for at in range(column, Post.book().size(), columns):
			if Post.book()[at]["place"] in places:
				order.append(Post.book()[at]["place"])
	return places.find(order[wrapi(order.find(places[journal.selected]) + by, 0, order.size())])


## The known place to the left or right of the chosen one on its row, -1 past
## the last.
func place_beside(by: int) -> int:
	if places.is_empty():
		return -1
	var book := Post.book()
	var columns := int(journal.art.marks["postmarks"]["columns"])
	var at := book.find_custom(func(page: Dictionary) -> bool: return page["place"] == places[journal.selected])
	var to := at + by
	while to >= 0 and to < book.size() and to / columns == at / columns:
		if book[to]["place"] in places:
			return places.find(book[to]["place"])
		to += by
	return -1


## The chosen place's page: its postmark, the day it was first stamped, who
## had post there, what the courier kept from it, and what was delivered.
func show_chosen() -> void:
	Layout.clear(journal.lit)
	Layout.clear(journal.about)
	var place := places[journal.selected]
	var post := GameState.post
	var mark: Dictionary = journal.art.marks["postmarks"]
	journal.art.stamp(journal.lit, "journal/album_chosen", _ring_at(place))
	var leaf_page := Control.new()
	leaf_page.name = "book_page"
	leaf_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	journal.about.add_child(leaf_page)
	var stamped := post.stamps.has(place)
	journal.art.stamp(leaf_page, "journal/album_" + (place if stamped else "empty"), mark["mark_at"])
	var name: Array = mark["place"]
	var down := BookSheet.write(leaf_page, Catalog.place_name(place), name, [30, 27, 24, 22, 20], UiStyle.INK, true, "left", 1)
	var dated := Text.t("First stamped on day %d.") % (int(post.stamps[place]) + 1) if stamped else Text.t("Not stamped yet: no post delivered here.")
	BookSheet.write(leaf_page, dated, [mark["dated"][0], down + 1, mark["dated"][2], 0], journal.sizes([18]), UiStyle.FADED, false, "left", 2)
	var x := JournalScreen.RIGHT_BEGINS
	var wide := JournalScreen.RIGHT_ENDS - x
	var y: float = mark["post_for"][1]
	var px: int = journal.sizes([18])[0]
	# What it is to the crown, and what it is owed (Realm).
	var realm := Realm.said_of(place, GameState.settlement)
	if realm != "":
		y = BookSheet.write(leaf_page, realm, [x, y, wide, 0], [px, px - 1, px - 2], UiStyle.LAMP, false, "left", 2) + 3.0
	var ids := Post.delivered_at(post, place)
	var who: Array[String] = []
	var kept: Array[String] = []
	for id: String in ids:
		var entry := Post.piece(id)
		var person := String(Npcs.by_id(Post.addressee(entry), []).get("name", ""))
		if String(entry.get("to", "")) == "fafnyr":
			person = Text.t("Fafnyr, care of Hilda")
		# Inside the sentence: « le maire Aldric », not « Le maire ».
		person = Text.mid(person)
		if person != "" and person not in who:
			who.append(person)
		var things := Post.kept(entry)
		if things["gift"] != "":
			kept.append(Catalog.item_name(things["gift"]))
		if things["recipe"] != "":
			kept.append(_recipe_line(things["recipe"]))
	if not who.is_empty():
		y = BookSheet.write(leaf_page, Text.t("Post for: %s") % ", ".join(who), [x, y, wide, 0], journal.sizes([20, 18, 17, 16]), UiStyle.INK, false, "left", 2) + 3.0
	# The biggest catch at each of the place's fishing spots.
	for spot: Dictionary in Bestiary.fishing_spots():
		var best: Dictionary = GameState.world.fish_records.get(spot["id"], {})
		if spot["mapId"] == place and not best.is_empty():
			y = BookSheet.write(leaf_page, Text.t("Biggest catch, %s: %s, %d cm.") % [Text.mid(Text.t(spot["name"])), Text.t(Catalog.item_name(best["item"])), best["size"]], [x, y, wide, 0], [px, px - 1, px - 2], UiStyle.INK, false, "left", 2)
			leaf_page.get_child(-1).set_meta("fish_record", spot["id"])
	if ids.is_empty():
		return
	if not kept.is_empty():
		y = BookSheet.write(leaf_page, Text.t("Kept from here:"), [x, y + 2, wide, 0], [px], UiStyle.LAMP, true)
		for line in kept:
			y = BookSheet.write(leaf_page, line, [x, y, wide, 0], [px, px - 1, px - 2], UiStyle.INK, false, "left", 2)
	# The page's ledger: what was delivered here, newest first, the oldest
	# past what the page holds counted.
	y = BookSheet.write(leaf_page, Text.t("Delivered here: %d") % ids.size(), [x, y + 2, wide, 0], [px], UiStyle.LAMP, true)
	var lead := BookSheet.leading(px)
	var shown := 0
	while shown < mini(ids.size(), BOOK_LINES) and y + lead * (1 if shown == ids.size() - 1 else 2) <= 210.0:
		var entry := Post.piece(ids[ids.size() - 1 - shown])
		var title := String(Post.thread(Post.thread_of(String(entry["id"]))).get("title", ""))
		var line := Text.t("%s - %s") % [entry["addressed"], title]
		# A long one takes two lines while the page has them, else it goes
		# without its thread.
		var long := Book.wide(line, px - 2) > wide * Book.PX
		if long and y + lead * 3.0 > 210.0:
			line = entry["addressed"]
		y = BookSheet.write(leaf_page, line, [x, y, wide, 0], [px, px - 1, px - 2], UiStyle.FADED, false, "left", 2 if long else 1)
		shown += 1
	if ids.size() > shown:
		BookSheet.write(leaf_page, Text.t("and %s") % Text.more(ids.size() - shown), [x, y, wide, 0], [px], UiStyle.FADED)


## A recipe the post wrote into the book: what it makes, from what, where
## and at what trade's level.
func _recipe_line(recipe_id: String) -> String:
	var recipe := Economy.recipe(recipe_id)
	if recipe.is_empty():
		return ""
	var needs: Array[String] = []
	var wants: Dictionary = recipe["needs"]
	for item_id: String in wants:
		needs.append(Text.count(int(wants[item_id]), Catalog.item_name(item_id)))
	var job: Dictionary = recipe["job"]
	var station := Text.t("Hilda's forge, Smithing %d")
	match job["id"]:
		"alchemy":
			station = Text.t("Vex's cauldron, Alchemy %d")
		"joinery":
			station = Text.t("Gudrun's trestle, Joinery %d")
	return Text.t("Recipe: %s, from %s (%s)") % [Catalog.item_name(String(recipe["itemId"])), ", ".join(needs), station % int(job["level"])]
