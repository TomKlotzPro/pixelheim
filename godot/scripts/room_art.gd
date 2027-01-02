class_name RoomArt
## areas: rooms +town_house*
## The rooms one can enter, drawn by our own hand (tools/hand/rooms.py and
## furniture.py): each an empty shell, one picture of its walls and its worn
## floor, and the pieces of its layout (assets/data/interiors.json) standing on
## their cells, hung on the wall or laid on the floor. Pure: what is where and
## what it blocks; RoomsLayer draws it.

## Every room behind a door: the town's, Liane's over the ice cave and Captain
## Hale's over the cellars (PIX-256), Morvax's at the top of the mountain road, the
## animals' off the castle's hall (PetHome).
const ROOMS := ["town_inn", "town_shop", "town_smith", "town_alchemist", "town_hall", "town_house", "observatory", "keep", "morvax_forge", "pet_room"]
## Those with a floor of flags, for the feet on it (World.step_at).
const STONE_ROOMS := ["town_smith", "keep", "morvax_forge", "castle_kitchen", "castle_garden"]
## Rooms with no window to the day: Morvax's forge is cut into the rock, the war room
## is the castle's innermost.
const WINDOWLESS := ["morvax_forge", "castle_war", "town_cellar", "town_den", "home_back_room"]
## The hero's house: its improvements are laid in it.
const HOME := "town_house"
const TOWN_HALL := "town_hall"
## The castle's rooms off its hall, as much home as the hall is (`at_home`).
const WINGS: Array[String] = ["castle_chamber", "castle_kitchen", "castle_garden", "castle_library", "castle_armoury", WAR_ROOM]
## The council sits in this one: its table, the great map, the guard's arms.
const WAR_ROOM := "castle_war"
## Fixtures an improvement brings (PIX-628): the manor's cauldron is the herb
## rack's last step, its cell open floor until then.
const HOME_FIXTURES := {"cauldron": ["herbs", 3]}
## The sheets a layout's names are looked up in, in this order.
const FAMILIES := ["furniture", "jewels", "rooms", "things", "tale_dinner"]
const TILE := 16
## A piece set aside of its cells blocks the next one once this much of it
## stands there, in pixels.
const STANDS_ON := 6

static var _layouts := {}


static func is_room(map_id: String) -> bool:
	return map_id in ROOMS or map_id in WINGS or Homes.has(map_id)


## Whether `map_id` is a room under the village's sky, its rain on the roof and its
## hour at the windows.
static func in_village(map_id: String) -> bool:
	return map_id.begins_with("town_") or map_id == PetHome.ROOM or map_id in WINGS


## Whether a foot on `cell` of the room `map` finds flags under it, not boards: the
## whole room's, or those of a wing that has its own (`flags_from`, its first column).
static func is_stone(map: MapData, cell: Vector2i) -> bool:
	return map.id in STONE_ROOMS or Homes.of(map.id).get("floor", "") == "stone" or cell.x >= int(layouts().get(map.id + map.variant, {}).get("flags_from", map.size.x))


## Whether `map_id` is under the hero's own roof: E on its furniture, its
## workbench and its improvements are the house's in every room of it.
static func at_home(map_id: String) -> bool:
	return map_id == HOME or map_id in WINGS


## interiors.json, a room by its key (a map's id and its variant, the house's
## tier): its `shell`, its `pieces` ([name, x, y, dx, dy]: the upper left of
## its cells and how many pixels it stands off them; a hung one's y is the
## wall's), and what each improvement of the house stands there (`improved`,
## "<id>:<step>"). A shop with its wing says the room it was (`grown_from`): all
## that stood there stands there still, before its own pieces. The folk's homes
## are laid out in their own rows (Homes), out of pictures of their own besides
## (`sheet`).
static func layouts() -> Dictionary:
	if _layouts.is_empty():
		_layouts = SaveCodec.parse_json(FileAccess.get_file_as_string("res://assets/data/interiors.json"))
		for room: Dictionary in _layouts.values():
			if room.has("grown_from"):
				room["pieces"] = (_layouts[room["grown_from"]]["pieces"] as Array) + (room["pieces"] as Array)
		_layouts.merge(Homes.all())
	return _layouts


## Where a room's furniture may not stand: the keepers and the cells about
## them, the way in from each door, in the front wall or a side one, and the spawn, a stairwell and the floor
## round it.
static func reserved(data: MapData) -> Dictionary:
	var out := {data.spawn: true}
	for cell: Vector2i in data.portals:
		for step: Vector2i in [Vector2i.ZERO, Vector2i.UP, Vector2i.UP * 2, Vector2i.LEFT, Vector2i.RIGHT]:
			out[cell + step] = true
	for npc: Dictionary in Npcs.townsfolk():
		if npc.get("mapId", "") == data.id:
			var at := Vector2i(int(npc["x"]), int(npc["y"]))
			for step: Vector2i in [Vector2i.ZERO, Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				out[at + step] = true
	for cell: Vector2i in data.grid:
		if data.grid[cell] == "stairwell":
			for dy: int in [-1, 0, 1, 2]:
				for dx: int in [-1, 0, 1]:
					out[cell + Vector2i(dx, dy)] = true
	return out


## The house's cells for a fixture no improvement has brought yet
## (HOME_FIXTURES) left as open floor in `grid`; `steps` the improvements'
## ({id: step}).
static func unbuilt(grid: Dictionary, steps: Dictionary) -> void:
	for cell: Vector2i in grid:
		var needs: Array = HOME_FIXTURES.get(grid[cell], [])
		if not needs.is_empty() and int(steps.get(needs[0], 0)) < int(needs[1]):
			grid[cell] = "floor"


## What each improvement bought stands in `room_key` (PIX-628), {id: pieces}:
## its step's own, or the last step's before it that the room lays.
static func improved(room_key: String, steps: Dictionary) -> Dictionary:
	var laid: Dictionary = layouts().get(room_key, {}).get("improved", {})
	var out := {}
	for id: String in steps:
		for step in range(int(steps[id]), 0, -1):
			if laid.has("%s:%d" % [id, step]):
				out[id] = laid["%s:%d" % [id, step]]
				break
	return out


## The cells the layout of `room_key` gives `name` (PIX-338: E reads the
## village's ledger on its desk in the hall); empty when the room has none.
static func placed(room_key: String, name: String) -> Rect2i:
	return standing(room_key, name).get("cells", Rect2i())


## The piece (piece's) `name` is in the layout of `room_key`; empty when it has none.
static func standing(room_key: String, name: String) -> Dictionary:
	for laid: Array in layouts().get(room_key, {}).get("pieces", []):
		if laid[0] == name:
			return piece(laid, layouts()[room_key].get("sheet", ""))
	return {}


## The sheet the shell of `room` (a layout, a plan) is drawn on.
static func shells(room: Dictionary) -> String:
	return room["sheet"] if room.get("sheet", "") != "" and WorldArt.has(room["sheet"], room["shell"]) else "shells"


## Where `name` stands in the castle's hall as the hero has it; empty on any
## other map.
static func in_hall(world: World, name: String) -> Rect2i:
	return placed(HOME + world.map.variant, name) if world.map != null and world.map.id == HOME else Rect2i()


## Where the council's `name` stands on this map: in the castle's war room, or in
## the town's hall until there is one.
static func at_council(world: World, name: String) -> Rect2i:
	if world.map == null or world.map.id != TOWN_HALL:
		return placed(WAR_ROOM, name) if world.map != null and world.map.id == WAR_ROOM else Rect2i()
	return Rect2i() if Crowning.lives_in_castle(GameState.settlement) else in_town_hall(name)


## The same in the town's hall: there already, or laid for the council or the right
## hand there.
static func in_town_hall(name: String) -> Rect2i:
	var room: Dictionary = layouts()[TOWN_HALL]
	for laid: Array in room["pieces"] + room["improved"]["council:1"] + room["improved"]["desk:1"]:
		if laid[0] == name:
			return piece(laid)["cells"]
	return Rect2i()


## A layout's line as a piece: its name and family (the room's `own` sheet first),
## how it is there ("stands", "hung" or "flat"), the cells it takes and its foot,
## in the room's pixels. A hung one's foot is the wall's, where it meets the floor.
static func piece(laid: Array, own := "") -> Dictionary:
	var name: String = laid[0]
	var family: String = own if own != "" and WorldArt.has(own, name) else FAMILIES.filter(func(sheet: String) -> bool: return WorldArt.has(sheet, name))[0]
	var said := WorldArt.about(family, name)
	var cells: Array = said.get("cells", [1, 1])
	var size := Vector2i(int(cells[0]), maxi(1, int(cells[1])))
	var way := "hung" if said.get("hung", false) else ("flat" if said.get("flat", false) else "stands")
	var at := Vector2i(int(laid[1]), int(laid[2]))
	var off := Vector2i(int(laid[3]) if laid.size() > 3 else 0, int(laid[4]) if laid.size() > 4 else 0)
	var left := floori((at.x * TILE + off.x + STANDS_ON) / float(TILE))
	var right := ceili(((at.x + size.x) * TILE + off.x - STANDS_ON) / float(TILE))
	return {
		"name": name, "family": family, "way": way, "cells": Rect2i(left, at.y, right - left, size.y),
		"foot": Vector2(at.x * TILE + size.x * TILE / 2.0 + off.x, 2 * TILE if way == "hung" else (at.y + size.y) * TILE + off.y),
	}


## A room laid out over its `grid`, the house's improvements first (`steps`):
## each takes the place of the room's own piece where it stands, hangs or
## lies. `shut`: the readings closed since (Letters.shut_on), their book's
## table drawn so.
## {"shell", "pieces" (piece's), "blocked": [floor cells they stand on],
## "over": {cell: web tile} (the fixture a piece is, over the rest of its
## cells: a bed's foot, a hearth's other half), "corners": {improvement id:
## [the cells it took]}, "shows": how many arms the weapon rack holds}.
static func plan(room_key: String, grid: Dictionary, steps := {}, shut: Array[Rect2i] = []) -> Dictionary:
	var layout: Dictionary = layouts()[room_key]
	var own: String = layout.get("sheet", "")
	var out := {"shell": layout["shell"], "sheet": own, "yard": layout.get("yard", {}), "pieces": [], "blocked": [], "over": {}, "corners": {}, "shows": 0}
	var bought := improved(room_key, steps)
	var laid: Array = []
	for id: String in bought:
		out["corners"][id] = []
		laid.append_array((bought[id] as Array).map(func(line: Array) -> Array: return [line, id]))
	laid.append_array((layout["pieces"] as Array).map(func(line: Array) -> Array: return [line, ""]))
	var taken := {}
	for one: Array in laid:
		# A line with no name is floor an evening wants clear: whatever of the room's own stands there is put away.
		if one[0][0] == "":
			for y in range(int(one[0][2]), int(one[0][2]) + int(one[0][4])):
				for x in range(int(one[0][1]), int(one[0][1]) + int(one[0][3])):
					taken[["stands", Vector2i(x, y)]] = true
			continue
		var set_down := piece(one[0], own)
		var id: String = one[1]
		set_down["of"] = id
		var cells: Array[Vector2i] = []
		for y in range(set_down["cells"].position.y, set_down["cells"].end.y):
			for x in range(set_down["cells"].position.x, set_down["cells"].end.x):
				cells.append(Vector2i(x, y))
		var stands: bool = set_down["way"] == "stands"
		if id == "" and cells.any(func(cell: Vector2i) -> bool: return taken.has([set_down["way"], cell])):
			continue
		if shut.any(func(rect: Rect2i) -> bool: return stands and rect.intersects(set_down["cells"])) and WorldArt.has(set_down["family"], set_down["name"] + "_shut"):
			set_down["name"] += "_shut"
		out["pieces"].append(set_down)
		if id != "":
			(out["corners"][id] as Array).append_array(cells)
			# A case that reaches up the wall hides what hung there, all but a candle's tip over its top.
			var high: bool = set_down["foot"].y - WorldArt.foot(set_down["family"], set_down["name"]).y < TILE
			for cell in cells:
				taken[[set_down["way"], cell]] = true
				if high:
					taken[["hung", Vector2i(cell.x, 0)]] = true
		out["shows"] += (WorldArt.about(set_down["family"], set_down["name"]).get("places", []) as Array).size() if set_down["way"] == "hung" else 0
		if not stands:
			continue
		var fixture := ""
		for cell in cells:
			if grid.get(cell, "floor") not in ["floor", "wall"]:
				fixture = grid[cell]
		for cell in cells:
			if grid.get(cell, "") != "floor":
				continue
			if fixture != "":
				out["over"][cell] = fixture
			out["blocked"].append(cell)
	return out
