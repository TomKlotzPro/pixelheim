class_name MarketDay
## areas: town trade +town-age*
## Market day's rules (PIX-619): every seventh day, from the Hamlet age on,
## visiting keepers set their stalls out on Pixelheim's square. The festival
## comes only when an age finishes, four times a whole game; a day is some
## six minutes of walking, so the market comes round every forty and is the
## small thing to look forward to between them. It counts days as Lantern
## Night does (Gathering.day_of) and saves nothing: the day says whether the
## stalls are out. Each stall is one of our own things (WorldArt)
## laid as Yards lays the market's: the first two on the pitches the draper
## and the baker lend them (Yards' `lent`), the others west along the south
## street (where Hortense's shop goes up: built, it has their room), its
## keeper behind the board, their face between the goods and the
## cloth, opening a counter of economy.json's with a thing or two sold nowhere
## else, a lantern hung out over it after dark (`lit`); a stall more with each
## age. Barker Jory calls it, the mayor says it is coming the day before, and
## the journal names it both days. The words and the keepers are town.json's
## `market`. Pure: Yards lays the stalls, Folk stands the keepers, the feature
## plays the rest.

## The stalls, each with the age it first comes at: its picture (what it
## sells lies on its counter), its left cell (two cells wide), where its keeper
## stands behind it (`lean`: from that cell's middle to where the cloth and the
## goods leave their face to be seen) and who (town.json's `market.keepers`);
## `east`, the column it moves to off Hortense's ground (stalls).
const STALLS := [
	{"art": "stall_fish_2", "cell": Vector2i(44, 32), "keeper": Vector2i(44, 31), "lean": Vector2i(8, 7), "who": "market_brenna", "age": 1},
	{"art": "stall_cloth_2", "cell": Vector2i(47, 32), "keeper": Vector2i(48, 31), "lean": Vector2i(-8, 7), "who": "market_tove", "age": 1},
	{"art": "stall_bread_2", "cell": Vector2i(28, 32), "keeper": Vector2i(28, 31), "lean": Vector2i(0, 7), "who": "market_odette", "age": 2, "east": 50},
	{"art": "stall_empty", "cell": Vector2i(24, 32), "keeper": Vector2i(24, 31), "lean": Vector2i(8, 10), "who": "market_ferrol", "age": 3, "east": 56},
	{"art": "stall_greens_2", "cell": Vector2i(20, 32), "keeper": Vector2i(20, 31), "lean": Vector2i(8, 8), "who": "market_sabra", "age": 4, "east": 53},
]
## Where the crown's other places set up once they have joined (Realm), two of
## them a market, each in its turn: further along the street south, that the
## roads come in by, and by the lane west. Who they are and what is on their boards is town.json's
## `market.guests`; they have a line for the hero and no counter, for a price
## there would send whoever wants a reed to a stall that isn't up yet.
const GUESTS := [
	{"cell": Vector2i(20, 28), "keeper": Vector2i(22, 28), "lean": Vector2i.ZERO},
	{"cell": Vector2i(24, 28), "keeper": Vector2i(26, 28), "lean": Vector2i.ZERO},
]
## What the visitors set down beside their stalls: the handcart they came
## with and their sacks, off the ways the square's folk walk and its spots
## (PIX-657: the cart at 32,26 lay across the street down the square's west
## side, the sacks at 38,26 on the way to the fountain), on the lawn.
const GOODS := [
	{"art": "handcart", "cell": Vector2i(28, 29), "age": 1},
	{"art": "sack", "cell": Vector2i(27, 29), "age": 3},
]
## The barker's cry: one every so many seconds, heard within so many cells.
const CRY_EVERY := 9
const CRY_REACH := 9.0
## Its words stand this far off his figure (cry_spot), but a pixel over his
## head (the City's fountain leaves 11 px there), rise at most as far as a
## big word does (WorldFx.float_text), and keep this much air either side
## (WorldFx.SIDE_AIR) and a pixel above and below of what they keep clear.
const CRY_CLEAR := 2.0
const CRY_RISE := 16.0
const CRY_AIR := Vector2(3.0, 1.0)
## The air more than that WorldFx's pass keeps a big word off the hero
## (keep_clear: SIDE_AIR either side, then BIG_MARGIN round), or it lifts
## the cry off them (hero_clear), and a pixel for its label's whole-pixel
## place (Ink.centred), which can draw it a fraction nearer.
const HERO_AIR := Vector2(WorldFx.SIDE_AIR + WorldFx.BIG_MARGIN, WorldFx.BIG_MARGIN) - CRY_AIR + Vector2.ONE


## Whether day `day` is market day at the town's `age`; the crown's `great`
## market comes round sooner (Royal).
static func on_day(age: int, day: int, great := false) -> bool:
	var every := _every(great)
	return age >= int(Town.market("fromAge")) and posmod(day, every) == every - 1


static func _every(great: bool) -> int:
	return int(Royal.work(Royal.MARKET)["every"] if great else Town.market("every"))


## Whether the stalls are out on day `day`: market day, no night of the
## story's (the Night of Ash, the Night of Bells) on the square, and the square
## not kept for a crown, a country or a festival: the carpet, or the tents,
## stand where the stalls would.
static func open(progression: ProgressionState, settlement: SettlementState, day: int) -> bool:
	return on_day(settlement.town_tier, day, Royal.stands(Royal.MARKET, settlement)) and progression.prologue == Prologue.DONE and progression.bells == Bells.NONE \
		and not Crowning.due(settlement, progression.story_seen) and not Country.has_square(settlement, day) \
		and day * DayNight.DAY_CYCLE_STEPS >= int(settlement.festival.get("until", 0))


## The stalls out at `age`. The three in the west have the ground Hortense's shop
## goes up on: with it `built` they stand on the lawn east of the others, and
## stay away once the Royal Gardens have that as well.
static func stalls(age: int, built: Array = []) -> Array:
	var out := STALLS.filter(func(stall: Dictionary) -> bool: return int(stall["age"]) <= age)
	if "pet_shop" not in built:
		return out
	if Royal.GARDENS in built:
		return out.filter(func(stall: Dictionary) -> bool: return not stall.has("east"))
	return out.map(func(stall: Dictionary) -> Dictionary:
		var by := Vector2i(int(stall.get("east", stall["cell"].x)) - stall["cell"].x, 0)
		return stall.merged({"cell": stall["cell"] + by, "keeper": stall["keeper"] + by}, true))


## The market's dressing at `age`, as Yards' pieces (Hamlet.plan's `grown`):
## the stalls, then what stands about; all on the paving, the stalls marked
## `market`.
static func pieces(age: int, built: Array = []) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for stall: Dictionary in stalls(age, built):
		out.append(_piece(stall))
	for entry: Dictionary in GOODS:
		if int(entry["age"]) <= age:
			out.append(entry.merged({"paved": true}))
	return out


static func _piece(stall: Dictionary) -> Dictionary:
	return {"art": stall["art"], "cell": stall["cell"], "age": stall.get("age", 0), "paved": true, "market": true, "lit": true}


## Which of the crown's other places have a stall out on market day `day`, and
## where each stands.
static func guests(settlement: SettlementState, day: int) -> Array:
	var joined: Array = Town.market("guests").filter(func(guest: Dictionary) -> bool: return Realm.has_joined(guest["id"], settlement))
	var turn := day / _every(Royal.stands(Royal.MARKET, settlement))
	return range(mini(GUESTS.size(), joined.size())).map(func(i: int) -> Dictionary: return joined[(turn + i) % joined.size()].merged(GUESTS[i]))


## Their stalls, as `pieces`.
static func guest_pieces(settlement: SettlementState, day: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	out.assign(guests(settlement, day).map(_piece))
	return out


## Who keeps them, as the crowd's nameless stand (Talks.meet): E gets their line.
static func guest_keepers(settlement: SettlementState, day: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for guest: Dictionary in guests(settlement, day):
		var at: Vector2i = guest["keeper"]
		var left: Vector2i = guest["cell"]
		var lean: Vector2i = guest["lean"]
		out.append({"id": "market_from_" + guest["id"], "name": "", "sprite": guest["sprite"], "mapId": "town", "x": at.x, "y": at.y, "lean": [lean.x, lean.y], "wander": false, "pose": "", "line": guest["line"], "counter": [[left.x, left.y], [left.x + 1, left.y]]})
	return out


## The keepers of the stalls at `age`, as villagers (Folk): each stands
## still and opens their counter (`shop`) to E.
static func keepers(age: int, built: Array = []) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for stall: Dictionary in stalls(age, built):
		var keeper := _keeper(String(stall["who"]))
		var at: Vector2i = stall["keeper"]
		var lean: Vector2i = stall["lean"]
		keeper.merge({"mapId": "town", "x": at.x, "y": at.y, "lean": [lean.x, lean.y], "wander": false, "lines": [Economy.shop(String(keeper["shop"]))["greeting"]]})
		out.append(keeper)
	return out


## Barker Jory on market day: the festival's man on his spot, with the
## market's words and no ring toss.
static func barker() -> Dictionary:
	var spot: Dictionary = Town.festival("barker")
	return Npcs.festival_barker().merged({"id": "market_barker", "x": int(spot["x"]), "y": int(spot["y"]), "lines": Town.market("barker")["great" if Royal.stands(Royal.MARKET, GameState.settlement) else "lines"]}, true)


## His cry at second `second`, "" between two.
static func cry(second: int) -> String:
	var cries: Array = Town.market("barker")["cries"]
	return String(cries[(second / CRY_EVERY) % cries.size()]) if second % CRY_EVERY == 0 else ""


## Where his cry stands, words `ink` big (WorldFx.ink_of) said by the
## barker drawn in `figure` (Npc.figure): float_text's `at` (the middle of
## its words, the top of its label) and how far it rises, as x, y and z.
## The first of over his head, beside him east and west (from his waist,
## so it rises to his head; then HERO_AIR further out, past the hero
## talking to him from his feet), and under his feet (rising to them) where its
## words keep clear of every one of `keep`, the other folk and their marks,
## the hero, E's plate and the fountain, as a named foe's words step aside (PIX-649;
## PIX-680: beside him west, the one place PIX-639 left it, it ran across
## Fishwife Brenna); and it rises no further than the room under what of
## them stands over it (TextBudget.room_under: in the City it stands still
## under the fountain, where rising it lay across the basin, PIX-639). With
## none clear, over his head.
static func cry_spot(ink: Rect2, figure: Rect2, keep: Array[Rect2]) -> Vector3:
	var mid := figure.get_center().x - ink.size.x / 2.0
	var waist := figure.end.y - CRY_CLEAR - ink.size.y
	var over := Vector2(mid, figure.position.y - CRY_AIR.y - ink.size.y)
	var spots: Array[Vector2] = [over]
	# Beside him, then out by the hero's air: past the hero at his feet.
	for off: float in [CRY_CLEAR, CRY_CLEAR + HERO_AIR.x]:
		spots.append_array([Vector2(figure.end.x + off, waist), Vector2(figure.position.x - off - ink.size.x, waist)])
	spots.append(Vector2(mid, figure.end.y + CRY_CLEAR + CRY_RISE))
	var at := over
	for spot: Vector2 in spots:
		var words := Rect2(spot, ink.size).grow_individual(CRY_AIR.x, CRY_AIR.y, CRY_AIR.x, CRY_AIR.y)
		if not keep.any(func(other: Rect2) -> bool: return other.intersects(words)):
			at = spot
			break
	var rise := clampf(TextBudget.room_under(keep, Rect2(at, ink.size).grow_individual(CRY_AIR.x, 0.0, CRY_AIR.x, 0.0), CRY_AIR.y), 0.0, CRY_RISE)
	return Vector3(at.x + ink.size.x / 2.0, at.y - ink.position.y, rise)


## The hero standing at `feet` as the cry keeps clear of them: their figure
## (Foes.HERO) and HERO_AIR round. Nearer, WorldFx's pass lifts the cry off
## them onto whoever stands over (PIX-680 review: east of Jory, by the hero
## talking to him, it rose across Odette).
static func hero_clear(feet: Vector2) -> Rect2:
	return Rect2(feet + Foes.HERO.position, Foes.HERO.size).grow_individual(HERO_AIR.x, HERO_AIR.y, HERO_AIR.x, HERO_AIR.y)


## The shop of the stall standing on `cell` at `age`, "" for none.
static func shop_on(cell: Vector2i, age: int) -> String:
	for stall: Dictionary in stalls(age):
		var left: Vector2i = stall["cell"]
		if cell == left or cell == left + Vector2i.RIGHT:
			return String(_keeper(String(stall["who"]))["shop"])
	return ""


## The mayor's word about the market on day `day`: that it comes tomorrow,
## or that it is today; "" any other day, and on the story's nights.
static func mayor_word(progression: ProgressionState, settlement: SettlementState, day: int) -> String:
	if open(progression, settlement, day):
		return Town.market("today")
	return String(Town.market("eve")) if open(progression, settlement, day + 1) else ""


## The journal's row on market day and the day before: {title, step,
## detail}, {} any other day.
static func notice(progression: ProgressionState, settlement: SettlementState, day: int) -> Dictionary:
	if open(progression, settlement, day):
		return {"title": Text.t("Market day"), "step": Text.t("Visit the stalls on the square"), "detail": Text.t("Visiting keepers have set out their stalls on the square, with things sold nowhere else. They pack up at dawn, and come back every third day.") if Royal.stands(Royal.MARKET, settlement) else Text.t("Visiting keepers have set out their stalls on the square, with things sold nowhere else. They pack up at dawn, and come back every seventh day.")}
	if open(progression, settlement, day + 1):
		return {"title": Text.t("Market day tomorrow"), "step": Text.t("Come back to the square tomorrow"), "detail": Text.t("The caravan's wagons reach Pixelheim in the morning: stalls on the square for one day, with things sold nowhere else.")}
	return {}


static func _keeper(id: String) -> Dictionary:
	for keeper: Dictionary in Town.market("keepers"):
		if keeper["id"] == id:
			return keeper.duplicate()
	return {}
