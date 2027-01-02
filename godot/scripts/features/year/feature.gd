extends Feature
## areas: town field travel +new-day*
## The year going by (Almanac): each day's banner, the date and its feast; a
## season's first morning (SeasonLook), once each; the square drawn again when a
## day changes what is out on it (YearSquare); and at a feast's table, one of
## what everybody brought, for the hero too.

## The seasons the hero has been told of (story_seen), by how many had begun
## before; and the first of them, that Vex speaks of after (npcs.json).
const TOLD := "season:%d"
const FIRST := "season"
## How long a banner stays.
const BANNER_S := 1.5
## The last day the banner was up for, and the last the square was drawn for.
var _day := -1
var _redrawn := -1
## The map the hero was last on, a second ago.
var _on := ""


func every_second(world: World) -> void:
	var day := Gathering.day_of(GameState.world.steps)
	var out := YearSquare.pieces(world.map.id, GameState.progression, GameState.settlement, day)
	if world.map.id == "town" and _redrawn != day and Screen.holds() == 0 and not GameState.staged() and YearSquare.said(world.view.hamlet.get("pieces", [])) != YearSquare.said(out):
		_redrawn = day
		if await world.hushed_build():
			world.go(world.load_map(world.map.id), world.player_cell, Passage.REDRAW)
		return
	# A second after the hero has come, never in the frame a map is built in: a
	# card's tween ignores the time scale, so it is handed the whole of the
	# build's time and would be over before it showed.
	if _on != world.map.id:
		_on = world.map.id
		return
	if Seasons.held != "" or GameState.staged() or GameState.told != "" or not Weather.village_rains() or not world.camera_rig.follows \
			or Screen.holds() > 0 or world.foes.in_fight() or world.hud.cards.card_up():
		return
	var feast := Almanac.feast(GameState.progression, GameState.settlement, day)
	var turns := Almanac.turns(day)
	# A season is told where it is seen, by daylight, as the hero first stands
	# still in it.
	if turns > 0 and world.map.id in Seasons.LANDS and not DayNight.is_night(GameState.world.steps) and not GameState.has_seen(TOLD % turns):
		if world.player.velocity != Vector2.ZERO:
			return
		if feast == "":
			_day = day
		GameState.mark_seen(TOLD % turns)
		GameState.mark_seen(FIRST)
		world.add_child(SeasonLook.new(world, Almanac.season(day)))
	elif day != _day:
		_day = day
		# The first morning has a card of its own (DawnScreen).
		if feast != "":
			world.hud.cards.title_card(Almanac.date(day), Text.t("%s, on the square this evening") % Almanac.data()["seasons"][feast]["feast"]["name"], BANNER_S * 2.0)
		elif day > 1:
			world.hud.cards.title_card(Almanac.date(day), "", BANNER_S)


## Whether the table on `cell` still has something for the hero this evening.
func _served(world: World, cell: Vector2i) -> bool:
	var day := Gathering.day_of(GameState.world.steps)
	return world.map.id == "town" and YearSquare.TABLE.has_point(cell) and Almanac.feast(GameState.progression, GameState.settlement, day) != "" \
		and DayNight.minute_of(GameState.world.steps) >= YearSquare.SERVED and int(GameState.settlement.house.get("feast", -1)) != day


func prompt_at(world: World, cell: Vector2i) -> Variant:
	return Rect2(Vector2(cell * MapView.TILE), Vector2.ONE * MapView.TILE).grow_side(SIDE_TOP, MapView.TILE / 2.0) if _served(world, cell) else null


func interact(world: World, cell: Vector2i) -> bool:
	if not _served(world, cell):
		return false
	var day := Gathering.day_of(GameState.world.steps)
	var season := Almanac.season(day)
	var treat: String = Almanac.data()["seasons"][season]["feast"]["treat"]
	GameState.mark_seen(Almanac.EATEN % season)
	GameState.settlement.house["feast"] = day
	GameState.pack.add_item(treat)
	var gains := Gains.none()
	Gains.add_item(gains, treat)
	world.fx.show_gains(gains, MapView.center(cell))
	return true


# --- The report's fields, by name ---------------------------------------------

func field_date(report: HarnessReport) -> String:
	if not Almanac.runs():
		return ""
	var look := report.world.get_node_or_null("season_look")
	return Almanac.date(Gathering.day_of(GameState.world.steps)).replace(" ", "_") + (",looking" if look != null else ",told" if GameState.has_seen(TOLD % Almanac.turns(Gathering.day_of(GameState.world.steps))) else "")


func field_year(report: HarnessReport) -> String:
	if report.world.view == null:
		return ""
	var out: Array = report.world.view.hamlet.get("pieces", []).filter(func(piece: Dictionary) -> bool: return piece.has("year"))
	return "+".join(out.map(func(piece: Dictionary) -> String: return piece["art"])) + ("+had" if int(GameState.settlement.house.get("feast", -1)) == Gathering.day_of(GameState.world.steps) else "")
