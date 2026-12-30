extends HarnessFields
## areas: all
## What the report line says of the Pixelheim Post and Maren's letters: what
## is carried, where, and what the roads grew from it.


## Maren's letters taken: the four, and the fifth once she's given it.
func _letters() -> Array:
	var all: Array = Letters.all()
	all.append(Letters.fifth_quest())
	return all.filter(func(quest: Dictionary) -> bool: return GameState.progression.quests.has(quest["id"]))


func field_delivered() -> String:
	var letters := _letters()
	if letters.is_empty():
		return ""
	return str(letters.filter(func(quest: Dictionary) -> bool: return GameState.progression.quests[quest["id"]]["done"]).size())


## The journal on its Letters page, or null.
func _letters_page() -> JournalScreen:
	for node in world.get_children():
		var journal := node as JournalScreen
		if journal != null and journal.tab == "letters":
			return journal
	return null


func field_letteropen() -> String:
	var journal := _letters_page()
	if journal == null:
		return ""
	return "%s/%d" % ["" if journal.pages.is_empty() else str(journal.selected + 1), journal.pages.size()]


func field_letters() -> String:
	var letters := _letters()
	if letters.is_empty():
		return ""
	return str(letters.filter(func(quest: Dictionary) -> bool: return int(GameState.pack.items.get(quest["objective"]["itemId"], 0)) > 0).size())


func field_mapped() -> String:
	var screen := _map_screen()
	if screen == null:
		return ""
	var painting: MapPainting = screen.painting
	var roads := painting.places.mapped()
	# The crown's: its camps on the page, the roads they made safe, the country named across it.
	var crowned := "" if GameState.settlement.realm.is_empty() else ";camps:%d;safe:%d;%s" % [painting.places.camps().size(), painting.safe.size(), painting.country.called.replace(" ", ".")]
	return (",".join(roads) if not roads.is_empty() else "none") + crowned


func field_post() -> String:
	if not GameState.posting.is_open():
		return ""
	var counts := "box:%d,bag:%d,sent:%d" % [GameState.posting.in_box().size(), GameState.post.bag.size(), GameState.post.delivered.size()]
	var screen := _map_screen()
	if screen != null:
		counts += ",marked:%d" % screen.painting.places.post_cells().size()
	return ("standing," + counts) if world.view.post_box != null and is_instance_valid(world.view.post_box) else counts


func field_posthouse() -> String:
	return "standing" if world.view.post_house != null and is_instance_valid(world.view.post_house) else ""


func field_read() -> String:
	if _letters_page() == null:
		return ""
	return str(Letters.satchel(GameState.progression).filter(func(carried: Dictionary) -> bool: return carried["delivered"]).size())


func field_routes() -> String:
	var parts: PackedStringArray = []
	var built := Routes.built(GameState.settlement)
	for place: String in Routes.carried(GameState.post):
		var part := "%s:%d" % [place, Routes.count(GameState.post, place)]
		if Routes.signed(GameState.post, place):
			part += ":signs"
		if place in built:
			part += ":built"
		elif Routes.station_offered(GameState.post, place):
			part += ":offered"
		parts.append(part)
	return ",".join(parts)


func field_signposts() -> String:
	var forks: PackedStringArray = []
	for piece: Dictionary in world.view.routes["pieces"]:
		if piece["kind"] == "signpost":
			forks.append(String(piece["fork"]))
	return ",".join(forks)


func field_stamps() -> String:
	if not GameState.posting.is_open() or GameState.post.stamps.is_empty():
		return ""
	var out: Array[String] = []
	for page: Dictionary in Post.book():
		if GameState.post.stamps.has(page["place"]):
			out.append(String(page["place"]))
	return ",".join(out)


func field_tally() -> String:
	var marks: Variant = world.view.tally_marks
	return "fresh:%d" % marks.fresh if marks != null and is_instance_valid(marks) else ""


func field_waystations() -> String:
	var view: MapView = world.view
	var parts: PackedStringArray = []
	for place: String in view.waystations:
		var ember: Variant = view.ember_lamps.get(place)
		var lit: bool = ember != null and is_instance_valid(ember) and (ember as Node2D).visible
		parts.append("%s:%s" % [place, "lit" if lit else "cold"])
	return ",".join(parts)
