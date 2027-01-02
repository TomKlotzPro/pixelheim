class_name MapData
## areas: town rooms travel +town-age*
## A world map loaded from its JSON (assets/maps/<id>.json, drawn as a sketch
## in maps-src that tools/mapgen.py writes it from): tile ids
## row by row, regions, spawn and portals. test_map_files keeps every file
## whole (known tiles, the spawn and every landing on open ground). Pure data,
## no scene nodes, unit-testable.

var id := ""
var grid := {}  # Vector2i -> tile id
var size := Vector2i.ZERO
var spawn := Vector2i.ZERO
var portals := {}  # Vector2i -> target Dictionary ({kind, ...})
var regions := {}  # Vector2i -> encounter region id (forest, marsh, ash, ...)
## Cells something drawn stands on although the map's tile is open ground
## (a fountain's basin, a well's second half, a statue): they block too.
var covered := {}
## Open ground shut for now: a channel the tide has filled, a raft's place
## while it is away (Tide). Nobody walks there, but they see across it.
var shut := {}
## What is no ground of the map's and lies on it for now (Turtle, on the sea): true for a
## cell to stand on, false for one something fills.
var afoot := {}
## Cells a feature draws as shallow water over open ground (PIX-548: the
## strips beside the Mirefen's boardwalks): walked as before, their water
## drawn ankle-deep (PunyTerrain.WATER_SHALLOWS), and whoever crosses them
## wades (Wading). The sea cave's pools are its shallows too (PIX-614),
## its waterline in their foam (`shallows_lip`).
var shallows := {}
var shallows_lip := Wading.LIP
## Water that slows whoever wades it (Flood): cell -> the share of their pace
## it leaves them.
var drag := {}
## Which drawing of the map this is: "@2", "@3" for the bigger houses.
var variant := ""
## How a map is drawn when it isn't the open air: "cave" draws it in dungeon
## stone (the sea cave, PIX-165).
var style := ""
## A region dungeon's floor (PIX-255): its own dark under the ground (alpha
## 0: the usual), what stands on a cell besides what its tile says (a wreck's
## hull, a door in the rock: cell -> the piece's name on its dungeon's sheet,
## "" under its neighbour's), and the words E reads facing a cell.
var light := Color(0, 0, 0, 0)
var pieces := {}
var notes := {}


## A map by its id: its JSON with the doors of its homes open, a home's room
## (Homes), or a region dungeon's planned floor laid out (PIX-255); a floor of a
## dungeon dressed with its stairs (Depths).
static func load_by_id(map_id: String) -> MapData:
	if Homes.has(map_id):
		return Homes.room(map_id)
	if Depths.is_planned(map_id):
		return Depths.dress(Depths.generate(map_id))
	return Homes.open_doors(Depths.dress(load_from("res://assets/maps/%s.json" % map_id)))


## The map as the town has grown: the village is its base map with every
## finished project's cells laid over it (PIX-145), the house redraws per
## house tier (its variants export as town_house@tier), and so does a business
## that has its wing (`projects` are Town.raised's), once its bigger room is
## drawn. `settlers`: who has come to live there, for a house that waits for
## its own (Homes.open_doors).
static func load_tiered(map_id: String, projects: Array, house_tier: int, settlers: Variant = null) -> MapData:
	if map_id == "town":
		var town := load_by_id(map_id)
		var patches := Town.town_patches(projects)
		for cell: Vector2i in patches:
			town.grid[cell] = patches[cell]
		Homes.open_doors(town, house_tier, settlers)
		# A burnt house has no way in (PIX-146).
		for ruin: Dictionary in Town.ruins(projects):
			town.portals.erase(ruin["door"])
		return town
	var drawing := house_tier if map_id == "town_house" else 2 if map_id in projects else 1
	var path := "res://assets/maps/%s@%d.json" % [map_id, drawing]
	if drawing <= 1 or not FileAccess.file_exists(path):
		return load_by_id(map_id)
	var data := load_from(path)
	data.id = map_id
	data.variant = "@%d" % drawing
	return data


## Each map file as parsed, once a session (One Reach, PIX-269): the maps
## under the Reach's sky are loaded again each time one is drawn beside the
## hero, and parsing the Ashenreach's file was most of its load. Only read.
static var _docs := {}


static func load_from(path: String) -> MapData:
	var data := MapData.new()
	var doc := _doc(path)
	data.id = doc["id"]
	data.size = Vector2i(int(doc["width"]), int(doc["height"]))
	data.spawn = Vector2i(int(doc["spawn"]["x"]), int(doc["spawn"]["y"]))
	data.style = String(doc.get("style", ""))
	var tiles: Array = doc["tiles"]
	for y in tiles.size():
		var row: Array = tiles[y]
		for x in row.size():
			data.grid[Vector2i(x, y)] = row[x]
	for portal: Dictionary in doc["portals"]:
		data.portals[Vector2i(int(portal["x"]), int(portal["y"]))] = (portal["to"] as Dictionary).duplicate(true)
	var region_rows: Array = doc.get("regions", [])
	for y in region_rows.size():
		var row: Array = region_rows[y]
		for x in row.size():
			if row[x] != null:
				data.regions[Vector2i(x, y)] = row[x]
	return data


## A map file, parsed once a session.
static func _doc(path: String) -> Dictionary:
	if not _docs.has(path):
		_docs[path] = JSON.parse_string(FileAccess.get_file_as_string(path))
	return _docs[path]


## How big map `map_id` is, read from its file without building it.
static func size_by_id(map_id: String) -> Vector2i:
	var doc := _doc("res://assets/maps/%s.json" % map_id)
	return Vector2i(int(doc["width"]), int(doc["height"]))


## The tile at `cell` of map `map_id` as its file has it, without building
## the map: what a map under the Reach's sky draws past its edges where the
## map beside it lies (KeptGround, PIX-269). "" off the map.
static func tile_by_id(map_id: String, cell: Vector2i) -> String:
	var tiles: Array = _doc("res://assets/maps/%s.json" % map_id)["tiles"]
	if cell.y < 0 or cell.y >= tiles.size() or cell.x < 0 or cell.x >= (tiles[cell.y] as Array).size():
		return ""
	return tiles[cell.y][cell.x]


## The region at `cell` of map `map_id` as its file has it, the same way:
## what the burn reads across a line of the Reach (AshLand, PIX-602). ""
## where none is named, and off the map.
static func region_by_id(map_id: String, cell: Vector2i) -> String:
	var rows: Array = _doc("res://assets/maps/%s.json" % map_id).get("regions", [])
	if cell.y < 0 or cell.y >= rows.size() or cell.x < 0 or cell.x >= (rows[cell.y] as Array).size() or rows[cell.y][cell.x] == null:
		return ""
	return rows[cell.y][cell.x]


## Whether `cells` already run row by row, west to east (a map's grid and
## regions are read from its file that way): sorting them through a script
## comparison was most of what planning the Reach's props and patches cost,
## a slice of drawing the map beside the hero (PIX-269).
static func in_rows(cells: Array) -> bool:
	for i in range(1, cells.size()):
		var a: Vector2i = cells[i - 1]
		var b: Vector2i = cells[i]
		if a.y > b.y or (a.y == b.y and a.x >= b.x):
			return false
	return true


func tile_at(cell: Vector2i) -> String:
	return grid.get(cell, "")


## Where monsters lurk and which kind (regionAt); "" on safe ground.
func region_at(cell: Vector2i) -> String:
	return regions.get(cell, "")


func is_walkable(cell: Vector2i) -> bool:
	return (afoot[cell] if afoot.has(cell) else WorldTiles.is_walkable(tile_at(cell))) and not covered.has(cell) and not shut.has(cell)
