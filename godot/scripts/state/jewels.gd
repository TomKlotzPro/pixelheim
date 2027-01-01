class_name Jewels
## areas: rooms save +town_house*
## The case the hero's jewels lie in at home (assets/data/jewels.json): every
## ring and every necklace there is, five to a row, each with a bed that is its
## own. Pure: what lies there is Household's (`jewels`), its page JewelScreen
## and how the room shows it JewelCase.


static func rows() -> Array:
	return Text.doc("jewels")["rows"]


## Every jewel there is, as they lie, row after row.
static func all() -> Array[String]:
	var out: Array[String] = []
	for row: Dictionary in rows():
		out.append_array(row["holds"])
	return out


## All of them, as a row is told.
static func whole() -> Dictionary:
	return {"id": "all", "holds": all(), "whole": Text.doc("jewels")["whole"]}


## Whether the piece of gear `piece` has a bed in it.
static func is_one(piece: Dictionary) -> bool:
	return String(Catalog.item(String(piece.get("itemId", ""))).get("slot", "")) in ["ring", "neck"]


## The row `id` lies in.
static func row_of(id: String) -> Dictionary:
	return rows()[rows().find_custom(func(row: Dictionary) -> bool: return id in row["holds"])]


## Where one still to find may be, and no more: the riddle of one of a kind, or
## the case's own word.
static func hint(id: String) -> String:
	return String(Catalog.item(id).get("riddle", Text.doc("jewels")["hints"].get(id, "")))
