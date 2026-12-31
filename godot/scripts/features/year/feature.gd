extends Feature
## areas: town field travel +new-day*
## The year going by (Almanac): each day's banner, the date, and the feast it is
## held on; and a season's first morning (SeasonLook), once each.

## The seasons the hero has been told of (story_seen), by how many had begun
## before; and the first of them, that Vex speaks of after (npcs.json).
const TOLD := "season:%d"
const FIRST := "season"
## How long a banner stays.
const BANNER_S := 1.5
## The last day the banner was up for.
var _day := -1


func every_second(world: World) -> void:
	var day := Gathering.day_of(GameState.world.steps)
	if Seasons.held != "" or day == _day or GameState.staged() or not Weather.village_rains() or not world.camera_rig.follows \
			or Screen.holds() > 0 or world.foes.in_fight() or world.hud.cards.card_up():
		return
	var turns := Almanac.turns(day)
	if turns > 0 and not GameState.has_seen(TOLD % turns):
		# Told where it is seen: under a roof, the day keeps its banner.
		if world.map.id not in Seasons.LANDS:
			return
		_day = day
		GameState.mark_seen(TOLD % turns)
		GameState.mark_seen(FIRST)
		world.add_child(SeasonLook.new(world, Almanac.season(day)))
		return
	_day = day
	# The first morning has a card of its own (DawnScreen).
	if day > 1:
		world.hud.cards.title_card(Almanac.date(day), "", BANNER_S)


# --- The report's fields, by name ---------------------------------------------

func field_date(report: HarnessReport) -> String:
	if not Almanac.runs():
		return ""
	var look := report.world.get_node_or_null("season_look")
	return Almanac.date(Gathering.day_of(GameState.world.steps)).replace(" ", "_") + (",looking" if look != null else "")
