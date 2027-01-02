class_name Offing
## areas: travel
## The Offing: the sea one sees from Saltmere, right under it in the Reach's one
## plane, sailed (features/boat) and never walked. What lies on it: its isles, each
## a sketch of its own (maps-src/isle_<id>.txt) laid over the water where offing.txt
## says; where one goes ashore; and where a boat can go. Pure rules: the boat is
## Boat's, the water MapView's.

const MAP := "offing"
## The bay one sails out of, and where the boat is moored there: off the head of
## its jetty, whose near end one steps out on.
const BAY := "saltmere"
const MOORED := Vector2i(36, 31)
const JETTY := Vector2i(32, 31)
const WATER: Array[String] = ["shore", "sea", "deep_sea"]
## Its isles by id: `at` and `size` are the box of its sketch on the map, `name`
## what the chart and the plate call it, `landings` the dry cells one steps out on,
## the first of them where one is put who comes any other way. One line each, a line
## between them: eight hands write here.
const ISLES := {
	"letters": {"at": Vector2i(80, 14), "size": Vector2i(34, 26), "name": "The Isle of Lost Letters", "landings": [Vector2i(110, 27), Vector2i(84, 25)]},

	"pirates": {"at": Vector2i(4, 52), "size": Vector2i(34, 26), "name": "Port Slippers", "landings": [Vector2i(17, 76), Vector2i(20, 55)]},

	"drowned": {"at": Vector2i(62, 56), "size": Vector2i(34, 26), "name": "Undertow", "landings": [Vector2i(89, 73), Vector2i(92, 66)]},

	"gulls": {"at": Vector2i(130, 8), "size": Vector2i(34, 26), "name": "The Puffin Stacks", "landings": [Vector2i(135, 30)]},

	"smoke": {"at": Vector2i(124, 50), "size": Vector2i(34, 26), "name": "The Smoking Isle", "landings": [Vector2i(141, 73), Vector2i(128, 63)]},

	"lanterns": {"at": Vector2i(24, 96), "size": Vector2i(34, 26), "name": "The Isle of Lanterns", "landings": [Vector2i(40, 118), Vector2i(40, 100)]},

	"far": {"at": Vector2i(96, 98), "size": Vector2i(34, 26), "name": "The Far Isle", "landings": [Vector2i(112, 118), Vector2i(101, 111)]},
}


## The isle whose box holds `cell` of the Offing, "" on open water.
static func isle_at(cell: Vector2i) -> String:
	for id: String in ISLES:
		if box(id).has_point(cell):
			return id
	return Turtle.ID if Turtle.holds(cell, GameState) else ""


## Its name for the plate and the chart.
static func name_of(id: String) -> String:
	if id == Turtle.ID:
		# Once he has said it, and not over his head on the way to be told.
		return Text.t("Patience") if GameState.has_seen(Turtle.MAP_GIVEN) else Text.t("Anselm's Isle")
	return Text.t(ISLES[id]["name"])


## Where one may sail, this side of the haze; and the bay's mouth, where there is none.
static func open_sea() -> Rect2i:
	return Rect2i(Vector2i.ZERO, ReachPlane.size_of(MAP)).grow(-EDGE)


static func way_in() -> Rect2i:
	var bay := ReachPlane.rect_of(BAY)
	return Rect2i(bay.position - ReachPlane.origin(MAP), bay.size + Vector2i(0, EDGE * 2))


## The way back in from `cell`, (0, 0) where nothing is in the way: the haze has her
## from its edge until she is `deep` cells inside it.
static func back_in(cell: Vector2i, deep := 0) -> Vector2:
	if way_in().grow_individual(-1, 0, -1, 0).has_point(cell):
		return Vector2.ZERO
	var sea := open_sea().grow(-deep)
	var middle := sea.get_center()
	return Vector2(0 if cell.x >= sea.position.x and cell.x < sea.end.x else signi(middle.x - cell.x), 0 if cell.y >= sea.position.y and cell.y < sea.end.y else signi(middle.y - cell.y)).normalized()


## How much of a boat at `at` (in cells) the water still mirrors, 1 to 0 as the haze takes
## her: her sail stands in it first, and there'd be only the haze to mirror.
static func mirrored(at: Vector2) -> float:
	if Rect2(way_in()).has_point(at):
		return 1.0
	var clear := Rect2(open_sea()).grow_individual(-1, -2, -1, 0)
	return clampf(1.0 - at.distance_to(at.clamp(clear.position, clear.end)) / 4.0, 0.0, 1.0)


const EDGE := 5


## What the hero's chart knows of it, `here` being where they sail: the water at once,
## an isle once they have come near it, a blank in its own shape until then. Told by the
## cells it shows (Discovery).
static func charted(seen: Dictionary, here: Vector2i) -> void:
	if not seen.has(Vector2i.ZERO):
		var blank := {}
		for id: String in ISLES:
			blank.merge(_blank(id))
		for y in ReachPlane.size_of(MAP).y:
			for x in ReachPlane.size_of(MAP).x:
				if not blank.has(Vector2i(x, y)):
					seen[Vector2i(x, y)] = true
	# The one that is somewhere else tomorrow: where she was last seen.
	var hers := Turtle.middle(GameState) / 16.0
	if here != NOWHERE and hers.distance_to(here) < 20.0:
		GameState.settlement.turtle.merge({"sx": int(hers.x), "sy": int(hers.y)}, true)
	for id: String in ISLES:
		if box(id).grow(NEAR).has_point(here) and not is_charted(id, seen):
			for y in box(id).size.y:
				for x in box(id).size.x:
					seen[box(id).position + Vector2i(x, y)] = true


static func is_charted(id: String, seen: Dictionary) -> bool:
	return seen.has(box(id).get_center())


## An isle's land and two cells round it; its middle, whatever lies there.
static func _blank(id: String) -> Dictionary:
	var out := {box(id).get_center(): true}
	for y in box(id).size.y:
		for x in box(id).size.x:
			var cell := box(id).position + Vector2i(x, y)
			if MapData.tile_by_id(MAP, cell) in WATER:
				continue
			for i in 25:
				out[cell + Vector2i(i % 5 - 2, i / 5 - 2)] = true
	return out


const NEAR := 3


static func box(id: String) -> Rect2i:
	return Rect2i(ISLES[id]["at"], ISLES[id]["size"])


## Landing on it once marks it so (`seen` in MainQuest.holds): its chart, its name
## and whatever waits for a hero who has been there.
static func landed_mark(id: String) -> String:
	return "isle:" + id


## Whether a boat floats at `cell` of `map`.
static func floats(map: MapData, cell: Vector2i) -> bool:
	return map.tile_at(cell) in WATER and not map.covered.has(cell) and not map.afoot.has(cell)


## The dry cell one steps out on from a boat at `cell`, looking `ahead` of it first:
## a landing of the isle's, a sandy shore or a jetty within `reach` cells; NOWHERE
## where there is only water and rock.
static func ashore(map: MapData, cell: Vector2i, ahead := Vector2.ZERO, reach := 2) -> Vector2i:
	var best := NOWHERE
	var least := INF
	for y in range(-reach, reach + 1):
		for x in range(-reach, reach + 1):
			var at := cell + Vector2i(x, y)
			if not map.is_walkable(at) or map.portals.has(at):
				continue
			var away := Vector2(x, y).length() - Vector2(x, y).normalized().dot(ahead) * 0.5
			if away < least:
				least = away
				best = at
	return best


const NOWHERE := Vector2i(-1, -1)


## The sea lane out of `map_id` over the line it shares with the other water, as a
## road out of it is (Seam.roads_out), [] for a map with none: no portal lies there,
## so nobody finds it on foot.
static func lanes(map_id: String) -> Array[Dictionary]:
	var other: String = {BAY: MAP, MAP: BAY}.get(map_id, "")
	if other == "":
		return []
	var here := ReachPlane.rect_of(map_id)
	var there := ReachPlane.rect_of(other)
	var row := here.size.y - 1 if there.position.y >= here.end.y else 0
	var cells: Array[Vector2i] = []
	for x in range(maxi(here.position.x, there.position.x), mini(here.end.x, there.end.x), LANE_STEP):
		cells.append(Vector2i(x - here.position.x, row))
	var at := cells[cells.size() / 2]
	var beyond := at + here.position + Vector2i(0, 1 if row > 0 else -1) - there.position
	var way := {"cells": cells, "at": at, "kind": "edge", "to": {"mapId": other, "x": beyond.x, "y": beyond.y}}
	return [{"way": way, "to": other, "offset": there.position - here.position}]


## Its cells that far apart: near enough for Seam.near, and few to look through.
const LANE_STEP := 6
