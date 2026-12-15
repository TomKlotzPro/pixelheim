extends Feature
## areas: town +town-age*
## The townsfolk's small wishes in the world (PIX-642): the morning one
## stands, the village hears of it (GameState.last_deed: its owner says
## their line, the others gossip), and with the hero in town as that day
## begins, the town is drawn again round them with it; `--wish` and the
## report's wishes=, their flows in tools/flows.d/town_wishes.txt. The rules
## are Town's (town.json's works with a `wish`, built overnight), the board
## the projects ledger's and the pieces Yards.WISHES'.

## The day the watch last looked (-1: not yet, so a save loaded is no news),
## the wishes standing then, and the day the town was last drawn again for.
var _day := -1
var _standing: Array[String] = []
var _redrawn := -1


## After `--deed`, the village's other news.
func flags_after() -> String:
	return "--deed"


## `--wish wish_bram_fence:0` (PIX-642): that wish funded so many mornings
## ago (1 without: yesterday, so it stands this morning, and as that
## morning made it, its news is the hero's latest deed).
func before_first_map(flags: HarnessFlags) -> void:
	var today := Gathering.day_of(GameState.world.steps)
	for spec: String in flags.list("--wish"):
		var wish := spec.split(":")
		var funded := today - (int(wish[1]) if wish.size() > 1 else 1)
		GameState.settlement.wishes[wish[0]] = funded
		if funded < today:
			GameState.last_deed = Town.wish_news(wish[0])


## A night passed in play brings the wishes funded the day before: each is
## the hero's latest deed as it stands (only the day turning by one, so a
## save loaded tells nothing), and the town drawn again round a hero in it,
## once that day (as market day's stalls go up).
func every_second(world: World) -> void:
	var day := Gathering.day_of(GameState.world.steps)
	var standing := Town.wishes_standing(GameState.settlement, day)
	if _day == day - 1:
		for wish_id in standing:
			if wish_id not in _standing:
				GameState.last_deed = Town.wish_news(wish_id)
	_day = day
	_standing = standing
	if world.map.id != "town" or _redrawn == day or Screen.holds() > 0:
		return
	var drawn := _drawn(world)
	if standing.any(func(wish_id: String) -> bool: return not drawn.has(wish_id)):
		_redrawn = day
		if await world.hushed_build():
			world.go(world.load_map("town"), world.player_cell, Passage.REDRAW)


## The wishes whose pieces the town drawn now lays.
static func _drawn(world: World) -> Dictionary:
	var out := {}
	if world.map != null and world.map.id == "town" and world.view != null:
		for piece: Dictionary in world.view.hamlet["pieces"]:
			if piece.has("wish"):
				out[piece["wish"]] = true
	return out


# --- The report's fields, by name ---------------------------------------------

func field_wishes(report: HarnessReport) -> String:
	var world := report.world
	for node in world.get_children():
		var hall := node as TownHallScreen
		if hall != null:
			var offered: PackedStringArray = []
			for row: Dictionary in hall.rows:
				# Offered: not one funded, up TONIGHT (PIX-657).
				if Town.work(String(row.get("project", ""))).has("wish") and not GameState.settlement.wishes.has(row["project"]):
					offered.append(String(row["project"]))
			return ",".join(offered) if not offered.is_empty() else "none"
	var standing := Town.wishes_standing(GameState.settlement, Gathering.day_of(GameState.world.steps))
	var drawn := _drawn(world)
	var out: PackedStringArray = []
	for wish_id: String in GameState.settlement.wishes:
		var said := "drawn" if drawn.has(wish_id) else "standing" if wish_id in standing else "tonight"
		if GameState.last_deed.get("kind", "") == "wish" and GameState.last_deed.get("of", "") == wish_id:
			said += ":news"
		out.append("%s:%s" % [wish_id, said])
	out.sort()
	return ",".join(out)
