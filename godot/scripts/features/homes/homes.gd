class_name Homes
## areas: rooms town travel +town-age*
## The houses of the folk: behind every door of the village and of the places
## beyond it, a room to walk into (assets/data/homes_<group>.json, a row a
## house; its `about` says what a row holds). There is no file of its map: it is
## made from the row (`room`), and its door is opened on the map it stands on
## (`open_doors`), so a house not built yet, or burnt, has none. RoomArt and
## RoomsLayer draw it as any room, Folk stands who is home in it, and the
## feature beside this one answers E. Pure.

const GROUPS := ["maren", "lane", "fields", "farm", "pets", "bank", "avenue", "baths", "quarter", "saltmere", "blackiron", "greyhold", "frostgate", "wilds", "cellar", "den", "one_side"]
## A room's size and the column of its door when its row says nothing.
const SIZE := [20, 12]
const WAY := 8
## What the story's ledger keeps of a home the hero has been in.
const BEEN := "home:%s"

static var _rows := {}
## Who has a bed in one of them, id -> the maps its door is on: the captain's at
## Greyhold, and the one that comes with the post.
static var _beds := {}


## Every house by its room's id.
static func all() -> Dictionary:
	if _rows.is_empty():
		for group: String in GROUPS:
			for row: Dictionary in Text.doc("homes_" + group)["homes"]:
				_rows[row["id"]] = row
				for who: Dictionary in row.get("folk", []):
					if who.has("bed"):
						_beds.get_or_add(who.get("who", ""), []).append(row["mapId"])
	return _rows


## Those with a door to knock at: not what lies `under` something, nor a `secret`
## one, which only its tale opens.
static func fronts() -> Array:
	return all().keys().filter(func(id: String) -> bool: return not of(id).has("under") and not of(id).get("secret", false))


static func has(map_id: String) -> bool:
	return all().has(map_id)


static func of(map_id: String) -> Dictionary:
	return all().get(map_id, {})


## The map a home stands on; any other map is itself.
static func outside(map_id: String) -> String:
	return of(map_id).get("mapId", map_id)


## The cells of a home's door outside: one, or `across` as many where its picture
## has it between two.
static func doorway(map_id: String) -> Rect2i:
	return Rect2i(at(of(map_id)["door"]), Vector2i(int(of(map_id).get("across", 1)), 1))


## The home on `view` gone into by E on `cell`, for want of a door to walk
## through (`enter`: a hut, a lighthouse, whatever is stood on open ground), ""
## for none. It is there once something covers its door: any picture, or one of
## those `enter` names.
static func entered_by(view: MapView, cell: Vector2i) -> String:
	for id: String in all():
		var home: Dictionary = all()[id]
		if home["mapId"] == view.data.id and home.has("enter") and doorway(id).has_point(cell) and view.data.covered.has(cell) \
				and (home["enter"] is bool or view.hamlet["pieces"].any(func(piece: Dictionary) -> bool: return piece.get("art", "") in home["enter"])):
			return id
	return ""


## A home's room as a map: a floor between walls two cells thick, its door in the
## front one, and the way out through it, two cells under its door outside unless
## it says another (`out`).
static func room(map_id: String) -> MapData:
	var home := of(map_id)
	var map := MapData.new()
	map.id = map_id
	map.size = at(home.get("size", SIZE))
	var inside := Rect2i(Vector2i.ZERO, map.size).grow(-2)
	var cut := int(home.get("corners", 0))
	for y in map.size.y:
		for x in map.size.x:
			var deep := mini(x - 2, map.size.x - 3 - x) + mini(y - 2, map.size.y - 3 - y)
			map.grid[Vector2i(x, y)] = "floor" if inside.has_point(Vector2i(x, y)) and deep >= cut else "wall"
	var way := Vector2i(int(home.get("way", WAY)), map.size.y - 2)
	map.grid[way] = "door"
	map.spawn = way + Vector2i.UP * 2
	var out := at(home["out"]) if home.has("out") else at(home["door"]) + Vector2i.DOWN * 2
	map.portals[way] = {"kind": "map", "mapId": home["mapId"], "x": out.x, "y": out.y}
	return map


## `map` with the doors of its homes open: where one is a house's shut door. One
## gone since (the village burnt) leads nowhere. `house_tier`: the hero's own
## house's, for the one that waits for it (`houseTier`: the school); `settlers`,
## who lives in Pixelheim, for the one whose `settler` hasn't come yet (a City
## may stand before the Frostgate's letter), null where nobody asks.
static func open_doors(map: MapData, house_tier := 1, settlers: Variant = null) -> MapData:
	for id: String in all():
		var home: Dictionary = all()[id]
		if home["mapId"] != map.id or home.has("enter"):
			continue
		var door := at(home["door"])
		var away: bool = settlers != null and home.has("settler") and home["settler"] not in settlers
		if not map.tile_at(door).begins_with("door") or house_tier < int(home.get("houseTier", 0)) or away:
			map.portals.erase(door)
			continue
		var spawn := room(id).spawn
		map.grid[door] = "door"
		map.portals[door] = {"kind": "map", "mapId": id, "x": spawn.x, "y": spawn.y}
	return map


## Whether `id` has a bed in a home whose door is on `map_id`: whoever is on
## another map now (Fenwick, hired for the castle's gate) isn't expected there.
static func has_bed(id: String, map_id: String) -> bool:
	return not all().is_empty() and map_id in _beds.get(id, [])


## Who is in the home `map_id` at `minute` of the day: those of `gone_in` (the
## folk of the map it stands on who are home for the night) it has a row for, and
## its own nameless ones, each at their `hours`, or past them for those `waited` on.
## In a room nobody speaks of the sky.
static func folk(map_id: String, gone_in: Array, minute: int, waited: Array = []) -> Array:
	var out: Array = []
	for row: Dictionary in of(map_id).get("folk", []):
		if row.has("hours") and not Crowd.about(row, minute) and row.get("who", "") not in waited:
			continue
		var here := row.merged({"mapId": map_id, "wander": false})
		if row.has("bed"):
			here.merge(_abed(map_id, at(row["bed"])))
		if not row.has("who"):
			out.append(here.merged({"name": "", "lines": [row["line"]]}))
			continue
		for npc: Dictionary in gone_in:
			if npc["id"] == row["who"]:
				var known := npc.duplicate()
				for elsewhere: String in ["linesWhen", "skyLines", "evening", "stall", "opens", "shop", "hours"]:
					known.erase(elsewhere)
				out.append(known.merged(here, true))
	return out


## Somebody in the bed on `cell` of the home `map_id`: lying in it (Npc), and met
## from anywhere beside it.
static func _abed(map_id: String, cell: Vector2i) -> Dictionary:
	for laid: Array in of(map_id)["pieces"]:
		var bed := RoomArt.piece(laid, of(map_id).get("sheet", ""))
		if String(bed["name"]).begins_with("bed_") and (bed["cells"] as Rect2i).has_point(cell):
			var cells: Rect2i = bed["cells"]
			var reached := []
			for y in range(cells.position.y, cells.end.y):
				for x in range(cells.position.x, cells.end.x):
					reached.append([x, y])
			var foot: Vector2 = bed["foot"]
			return {"x": cells.position.x, "y": cells.position.y, "counter": reached, "lies_in": bed, "seat": [foot.x, foot.y - RoomArt.TILE]}
	return {}


## What E reads on the piece `name` of the home `map_id`: its row's `reads`, or the
## line it has `since` something in `seen`: the story ledger's, or a deed not put right (Pebbles).
static func read(map_id: String, name: String, seen: Array[String]) -> String:
	var home := of(map_id)
	for what: String in home.get("since", {}):
		if what in seen and home["since"][what].has(name):
			return home["since"][what][name]
	return home["reads"][name]


## The cells where E meets `piece` of a room's plan: a hung one's on the wall's foot.
static func met(piece: Dictionary) -> Rect2i:
	var cells: Rect2i = piece["cells"]
	return Rect2i(cells.position.x, 1, cells.size.x, 1) if piece["way"] == "hung" else cells


static func at(pair: Array) -> Vector2i:
	return Vector2i(int(pair[0]), int(pair[1]))
