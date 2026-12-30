extends Feature
## areas: combat
## Those a skill calls (Summoned), plugged in: a story's night sends them off,
## and the harness's summoned=, summonedhelped= and behind=. PlayerLasting calls them.


func every_second(world: World) -> void:
	Summoned.keep(world)


# --- The harness ----------------------------------------------------------------

## `--behind 40`, with cast: the hero stands there still, whoever they called
## about them and the foes on the hunt, that long or until they fall.
func step_behind(h: Harness) -> void:
	var hero := h.world.player
	var since := GameClock.played()
	hero.health.invulnerable = false
	while not hero.dead and GameClock.played() - since < float(h.flags.value("--behind")):
		for foe: Enemy in h.get_tree().get_nodes_in_group("mobs"):
			if not foe.dying and not foe.hunting and foe.global_position.distance_to(hero.global_position) < 6.0 * MapView.TILE:
				foe.notice()
		await h.get_tree().physics_frame
	h.report.note("behind", "%s after %.0fs" % ["fell" if hero.dead else "stood", GameClock.played() - since])


## `--dock call_of_the_wolf,the_great_bear`: those skills on the dock's keys, in
## that order, and nothing on the others: what `skilled` fights with.
func step_dock(h: Harness) -> void:
	var keys: Array[String] = []
	for said in h.flags.list("--dock"):
		keys.append(Harness.key_of(said))
	keys.resize(Skills.DOCK_SIZE)
	GameState.hero.skill_dock = keys
	h.world.hud.dock.refresh()


func field_behind(report: HarnessReport) -> String:
	return report.noted("behind")


## Who is there, how many of them, how much longer, and what the first does:
## wolf:3:12.4s:attack,bear:1:18.0s:walk.
func field_summoned(report: HarnessReport) -> String:
	var who := {}
	for one in report.world.player.lasting.called:
		var told: Array = who.get_or_add(one.id, [0, one.until - GameClock.played(), one.doing()])
		told[0] += 1
	return ",".join(who.keys().map(func(id: String) -> String: return "%s:%d:%.1fs:%s" % [id, who[id][0], who[id][1], who[id][2]]))


## Their share of what they and the hero took off foes while they were there, as
## the companion's helped= has his: 24%.
func field_summonedhelped(report: HarnessReport) -> String:
	var lasting := report.world.player.lasting
	if lasting.helped + lasting.beside == 0:
		return ""
	return "%d%%" % roundi(100.0 * lasting.helped / (lasting.helped + lasting.beside))
