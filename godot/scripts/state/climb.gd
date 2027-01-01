class_name Climb
## areas: field story save +frostgate*
## The climb of chapter 5: the Frostgate in a blizzard, once, with Maren's
## letter to Aske in the satchel. Gunnar gives a flame at the foot, six cairns
## wait on the road up, and the hero carries the fire from one to the next. Here
## are its cells and its rules: when the storm is on, what gives shelter, how
## long the flame lasts, when a gust comes. The storm itself is Blizzard's
## (features/climb/), what is drawn of it ClimbLayer's. Saved: how many cairns
## are lit (ProgressionState.cairns).

const MAP := "frostgate"
const LETTER := "letter_aske"
## Gunnar's fire has been taken (the story ledger).
const FIRE_GIVEN := "climb_fire"

## The cairns, from the foot of the pass up.
const CAIRNS: Array[Vector2i] = [
	Vector2i(26, 43), Vector2i(25, 34), Vector2i(21, 27), Vector2i(25, 21), Vector2i(32, 15), Vector2i(34, 9),
]
## Where Gunnar waits with it.
const GUNNAR := Vector2i(30, 43)
## The banks of snow the storm has thrown across the pass, each a line of cells
## from one corner to the next. What is left open between them is the way.
const BANKS: Array[Array] = [
	[Vector2i(3, 38), Vector2i(7, 37)],
	[Vector2i(19, 38), Vector2i(27, 38), Vector2i(33, 36), Vector2i(45, 34), Vector2i(57, 34)],
	[Vector2i(2, 32), Vector2i(12, 31), Vector2i(24, 32), Vector2i(40, 32)],
	[Vector2i(3, 25), Vector2i(12, 24), Vector2i(22, 24), Vector2i(31, 23), Vector2i(38, 23)],
	[Vector2i(12, 17), Vector2i(24, 17), Vector2i(34, 17), Vector2i(45, 18), Vector2i(56, 17)],
	[Vector2i(5, 13), Vector2i(24, 13), Vector2i(30, 13), Vector2i(38, 12)],
]

## How long a flame burns in the open, in seconds, and how much faster while
## a gust blows.
const FLAME_S := 25.0
const GUST_EATS := 3.0
## The hero's pace into the wind, and what the cold takes of it at its worst.
const PACE := 0.45
const COLD_PACE := 0.25
## Seconds in the open till the cold is whole, with a flame in hand and
## without; and in the lee till it is gone.
const COLD_S := 45.0
const COLD_DARK_S := 22.0
const WARM_S := 14.0
## What the cold at its worst takes each second, a share of their health.
const COLD_BITES := 0.012
## A gust: told for so long, blown for so long, and how far it carries whoever
## stands in the open, in cells. Told long enough to be seen coming, by
## somebody who plays without the sound, and a shelter reached.
const TOLD_S := 2.2
const BLOWS_S := 1.2
const CARRIES := 3.6
## The seconds of plain wind between two.
const LULL := Vector2(4.2, 6.8)
## How near a lit cairn is warmth, in cells.
const WARMTH := 2.4
## The pack that is out in it: the one place where something stands between
## two fires.
const PACK := "frost_2"


## Whether the storm is on: the letter to Aske in hand, the last cairn cold.
static func on(progression: ProgressionState) -> bool:
	return progression.quests.has(LETTER) and progression.cairns < CAIRNS.size() and not delivered(progression)


static func delivered(progression: ProgressionState) -> bool:
	return Letters.delivered(Quests.by_id(LETTER), progression)


## How many cairns have been lit: all of them for a hero the storm never met,
## Aske having done it.
static func lit(progression: ProgressionState) -> int:
	return CAIRNS.size() if delivered(progression) else progression.cairns


## The cells bank `i` lies on, column by column.
static func bank(i: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for n in BANKS[i].size() - 1:
		var from: Vector2i = BANKS[i][n]
		var to: Vector2i = BANKS[i][n + 1]
		for x in range(from.x + int(n > 0), to.x + 1):
			out.append(Vector2i(x, floori(lerpf(from.y, to.y, float(x - from.x) / (to.x - from.x)) + 0.5)))
	return out


## The cells all of them lie on.
static func banked() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for i in BANKS.size():
		out.append_array(bank(i))
	return out


## The ground of `map` as it is walked now, for the ways from fire to fire.
static func ground(map: MapData) -> AStarGrid2D:
	var out := AStarGrid2D.new()
	out.region = Rect2i(Vector2i.ZERO, map.size)
	out.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	out.update()
	for y in map.size.y:
		for x in map.size.x:
			out.set_point_solid(Vector2i(x, y), not map.is_walkable(Vector2i(x, y)))
	return out


## Whether a gust passes over whoever stands on `cell` of `map`: among firs, or
## under the south side of something tall. A bank of snow is no shelter, the
## wind comes over it with the snow it carries.
static func sheltered(map: MapData, cell: Vector2i) -> bool:
	if map.tile_at(cell) == "forest":
		return true
	for up: Vector2i in [Vector2i(0, -1), Vector2i(0, -2), Vector2i(-1, -1), Vector2i(1, -1)]:
		if stands_tall(map, cell + up):
			return true
	return false


static func stands_tall(map: MapData, cell: Vector2i) -> bool:
	var tile := map.tile_at(cell)
	return tile == "forest" or (not map.is_walkable(cell) and not map.shut.has(cell) and tile != "water" and tile != "")


## What is left of a flame (0 to 1) `delta` seconds on.
static func burn(left: float, delta: float, shelter: bool, gust: bool) -> float:
	return left if shelter else maxf(0.0, left - delta * (GUST_EATS if gust else 1.0) / FLAME_S)


## How far the cold has gone (0 to 1) `delta` seconds on, away from any fire.
static func chill(cold: float, delta: float, shelter: bool, flame: bool) -> float:
	if shelter:
		return maxf(0.0, cold - delta / WARM_S)
	return minf(1.0, cold + delta / (COLD_S if flame else COLD_DARK_S))


## The storm's `n`th gust, the same each time: the lull before it, in seconds,
## and the side it comes from (-1 the west, 1 the east).
static func gust(n: int) -> Dictionary:
	var h := absi(hash([MAP, n]))
	return {"lull": lerpf(LULL.x, LULL.y, (h % 1000) / 1000.0), "from": -1.0 if (h >> 12) % 2 == 0 else 1.0}


## Whether the storm keeps the pack of `spawn` in its den.
static func keeps_off(spawn: Dictionary, progression: ProgressionState) -> bool:
	return spawn.get("mapId", "") == MAP and spawn["id"] != PACK and on(progression)


## `folk` (Folk.on) of `map_id` while the storm is on: Gunnar at the foot of the
## pass with a light to give, and no shop in this; Aske behind his door.
static func placed(folk: Array, map_id: String, progression: ProgressionState) -> Array:
	if map_id != MAP or not on(progression):
		return folk
	var out := []
	for who: Dictionary in folk:
		if who["id"] == "frost_gunnar":
			who = who.merged({"x": GUNNAR.x, "y": GUNNAR.y}, true)
			who.erase("shop")
		if who["id"] != "frost_aske":
			out.append(who)
	return out


## Where a hero who fell in the storm comes to: under the last fire they lit,
## or by Gunnar's.
static func waking(progression: ProgressionState) -> Vector2i:
	return CAIRNS[maxi(progression.cairns - 1, 0)] + Vector2i.DOWN
