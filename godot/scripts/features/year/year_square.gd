class_name YearSquare
## areas: town field +town-age* +new-day*
## What the year sets out: on Pixelheim's square the children's thing of the
## season, and on the evening of its feast the festival's table and garlands
## with one new thing in the middle of the ring; by the fields and the doors,
## the harvest and the winter's wood. Pieces as Yards', laid by
## SettlementsLayer and left out where they don't fit; who is about by them
## are the crowd's rows with `seasons` or a `feast` (crowd.json). Pure.

## By season, the piece, its map, and the season's day it comes with
## (`from`): a snowman wants a night's snow.
const THINGS := {
	"spring": [
		{"map": "town", "art": "year_kite", "cell": Vector2i(53, 30), "shift": Vector2i(-11, -11)},
	],
	"summer": [],
	"autumn": [
		{"map": "town", "art": "year_leaves", "cell": Vector2i(51, 30), "from": 2},
		{"map": "overworld", "art": "cart", "cell": Vector2i(53, 38), "from": 2},
		{"map": "overworld", "art": "barrel_apples", "cell": Vector2i(52, 38), "from": 2},
		{"map": "overworld", "art": "sacks", "cell": Vector2i(55, 38), "from": 2},
	],
	"winter": [
		{"map": "town", "art": "year_snowman", "cell": Vector2i(52, 30), "from": 2},
		{"map": "town", "art": "woodpile", "cell": Vector2i(29, 28)},
		{"map": "town", "art": "chopping_block", "cell": Vector2i(28, 28)},
	],
}
## The one new thing at each feast: in the middle of the ring, where a
## festival has its fire. Snow lanterns are easily made, so there are three.
const RING := Vector2i(46, 28)
const FEASTS := {
	"spring": [{"art": "year_flowers", "cell": RING}],
	"summer": [{"art": "year_cask", "cell": RING}],
	"autumn": [{"art": "year_harvest", "cell": RING}],
	"winter": [
		{"art": "year_lantern", "cell": RING, "candle": true},
		{"art": "year_lantern", "cell": Vector2i(37, 30), "candle": true},
		{"art": "year_lantern", "cell": Vector2i(42, 30), "candle": true},
	],
}
## The table everybody has brought something to, and the minute of the day it
## is served from, until midnight.
const TABLE := Rect2i(33, 27, 3, 1)
const SERVED := 990


## What is out on `map_id` on `day`, each piece saying what it is there for
## (`year`: the season's name, or "feast").
static func pieces(map_id: String, progression: ProgressionState, settlement: SettlementState, day: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not Almanac.out(progression, settlement):
		return out
	var season := Almanac.season(day)
	for entry: Dictionary in THINGS[season]:
		if entry["map"] == map_id and Almanac.day_in(day) >= int(entry.get("from", 1)):
			out.append(entry.merged({"paved": true, "year": season}))
	if map_id == "town" and Almanac.feast(progression, settlement, day) != "":
		for entry: Dictionary in Yards.FESTIVAL:
			if entry["cell"] != RING and int(entry["age"]) <= settlement.town_tier and int(entry.get("until", 9)) >= settlement.town_tier:
				out.append(entry.merged({"year": "feast"}))
		for entry: Dictionary in FEASTS[season]:
			out.append(entry.merged({"paved": true, "year": "feast"}))
	return out


## What of the year stands in `laid`, a map's pieces, as `pieces` says it: to
## be drawn again when the day says otherwise.
static func said(laid: Array) -> Array:
	var out := {}
	for piece: Dictionary in laid:
		if piece.has("year"):
			out[piece["year"]] = true
	return out.keys()
