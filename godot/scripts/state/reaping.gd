class_name Reaping
extends Object
## areas: trade field travel save
## The fields' rules (features/trade_fields/): when a swing of the scythe bites, what the beat
## becomes of whoever swings it, which tuft a quail asks for, what the row came to; and what
## grows there afterwards by the days alone, whoever is about. The table is fields.json; what
## was cut is the world's (WorldState.mown), by the field's id: {day, grade, nest (its tuft is
## still there)}.

const TRADE := "farming"
## The row, in swings; and how far from all the way back one still bites, in beats.
const ROW := 11
const NEAR := 0.16
## The beat one starts at, in seconds to and fro, and how slow and how quick one may make it.
const BEAT := 1.9
const BEATS := Vector2(1.2, 2.6)
## A row with no more swings lost than this was cut by somebody who knows how.
const LOST := 2
## What the third piece sowed, in WorldState.mown too: each handful by its number.
const SOWN := "strip_"
## For how many mornings its sheaves stand, its soil is bare and it is green; then it's gold.
const LOOKS: Array[Array] = [["stooks", 3], ["bare", 5], ["green", 9]]


static func all() -> Array:
	return Text.doc("fields")["fields"]


static func strip() -> Dictionary:
	return Text.doc("fields")["strip"]


## Which handful would fall about `cell`, -1 for none or one that has.
static func handful(cell: Vector2i, mown: Dictionary) -> int:
	for i: int in strip()["at"].size():
		if absi(cell.x - cell_of(strip()["at"][i]).x) <= 1 and cell.y == cell_of(strip()["at"][i]).y and not mown.has(SOWN + str(i)):
			return i
	return -1


static func on_map(map_id: String) -> Array:
	return all().filter(func(row: Dictionary) -> bool: return row["mapId"] == map_id)


static func area(row: Dictionary) -> Rect2i:
	var box: Array = row["area"]
	return Rect2i(int(box[0]), int(box[1]), int(box[2]), int(box[3]))


static func cells(row: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var box := area(row)
	for y in range(box.position.y, box.end.y):
		for x in range(box.position.x, box.end.x):
			out.append(Vector2i(x, y))
	return out


static func cell_of(at: Array) -> Vector2i:
	return Vector2i(int(at[0]), int(at[1]))


## What grows there `today`: gold, its stooks, bare, green, and gold again by itself.
static func look(id: String, mown: Dictionary, today: int) -> String:
	if mown.has(id):
		for stage: Array in LOOKS:
			if today - int(mown[id]["day"]) < stage[1]:
				return stage[0]
	return "gold"


## The tuft the quail sits in that year: never at the edge, nor where a stook will stand.
static func nest(row: Dictionary, today: int) -> Vector2i:
	var inner := area(row).grow(-1)
	var taken: Array = row["stooks"].map(cell_of)
	var free := cells(row).filter(func(cell: Vector2i) -> bool: return inner.has_point(cell) and cell not in taken)
	return free[absi(hash("%s %d" % [row["id"], today / 9])) % free.size()]


## How far a swing is from its moment, in beats, the blade `phase` of the way to and fro from
## all the way back (0 to 1): less than none is too early.
static func off(phase: float) -> float:
	return phase if phase < 0.5 else phase - 1.0


static func bites(phase: float) -> bool:
	return absf(off(phase)) <= NEAR


## The beat after a swing that bit: it goes the way of whoever swings, a little quicker for a
## swing that came early, a little slower for a late one.
static func beat_after(beat: float, phase: float) -> float:
	return clampf(beat * (1.0 + off(phase) * 0.8), BEATS.x, BEATS.y)


## Which swing of the row the quail lives under that day: never the first ones, nor the last,
## which have the village behind them.
static func tuft(today: int) -> int:
	return 3 + absi(hash("quail" + str(today))) % 4


static func grade(lost: int, nest_stands: bool) -> int:
	return Afternoons.POOR + int(nest_stands) + int(lost <= LOST)
