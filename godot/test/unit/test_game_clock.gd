extends GutTest
## The game's clock (PIX-276): the world's time in physics ticks, which every
## "how long since" in play reads, so a stepped harness run (tools/flows.sh,
## --fixed-fps) lives the same seconds however fast the machine draws it.
## The machine's clock is for measuring the machine alone.

## The scripts that time the machine itself, and may read its clock: what a
## frame costs, what a map's build costs, what entering a map costs, and the
## milliseconds a frame of drawing the map beside the hero may take (One
## Reach, PIX-269: Slicer's budget is the machine's work); the harness's
## steps that measure, and its walk's frame clock (`crossing`, PIX-357).
const MEASURES := ["monkey_watch.gd", "perf_probe.gd", "map_view.gd", "harness.gd", "slicer.gd", "harness_steps/measure.gd", "harness_steps/travel.gd"]

## The scripts whose timers run on behind a screen (PIX-694): a screen's own
## waits, a build's hush, and a blow's stopped moment, which counts real time
## or the engine would stay slowed; the stars that fall while a tour holds the
## world (night_watch). The harness's and the look book's too.
const RUN_ON := ["saves_screen.gd", "screen.gd", "sound.gd", "world_camera.gd", "lookbook.gd", "harness.gd", "night_watch.gd"]
## What a fight is timed in: they read `played` alone.
const FIGHT := [
	"player.gd", "player_drawing.gd", "player_swing.gd", "player_skills.gd", "player_health.gd", "player_moves.gd",
	"enemy.gd", "enemy_attack.gd", "enemy_flight.gd", "enemy_peace.gd", "enemy_route.gd", "enemy_stance.gd", "enemy_wounds.gd", "trick_brain.gd", "elite_brain.gd", "boss_brain.gd", "telegraph.gd", "firebolt.gd", "world_foes.gd",
	"world_bells.gd", "world_soundscape.gd", "escort.gd", "weapon_craft.gd", "upkeep.gd", "fishing_line.gd",
]


func test_it_counts_the_physics_ticks() -> void:
	var before := GameClock.msec()
	var seconds := GameClock.seconds()
	for tick in 6:
		await get_tree().physics_frame
	assert_eq(GameClock.msec() - before, 6 * 1000 / Engine.physics_ticks_per_second, "six ticks, a tenth of a second")
	assert_almost_eq(GameClock.seconds() - seconds, 0.1, 0.0001)


func test_play_reads_the_game_clock_not_the_machines() -> void:
	var machine := RegEx.create_from_string("Time\\.get_ticks_(msec|usec)")
	var scripts := _scripts("res://scripts")
	assert_gt(scripts.size(), 50)
	for path: String in scripts:
		if MEASURES.any(func(measure: String) -> bool: return path.ends_with("/" + measure)):
			continue
		var found := machine.search(scripts[path])
		assert_null(found, "%s reads GameClock (%s is the machine's clock)" % [path, found.get_string() if found else ""])


func test_played_stands_still_while_a_screen_holds_the_world() -> void:
	await get_tree().physics_frame
	var played := GameClock.played()
	var seconds := GameClock.seconds()
	get_tree().paused = true
	for tick in 30:
		await get_tree().physics_frame
	var held := GameClock.played()
	get_tree().paused = false
	assert_almost_eq(held - played, 0.0, 0.034, "no cooldown runs out behind the pack")
	assert_almost_eq(GameClock.seconds() - seconds, 0.5, 0.001)
	for tick in 6:
		await get_tree().physics_frame
	assert_almost_eq(GameClock.played() - held, 0.1, 0.034, "on again as it closes")


## A timer started in play waits with the game (PIX-694: the pack opened
## mid-fight readied the roll, the swing and the skills): create_timer runs on
## through a pause unless told `false`. One that must run on goes in RUN_ON,
## or says `true` on the save's line in world_hand_over.gd.
func test_a_timer_in_play_waits_with_the_game() -> void:
	var timer := RegEx.create_from_string("[^\\n]*create_timer\\([^\\n]*")
	var seen := 0
	var scripts := _scripts("res://scripts")
	for path: String in scripts:
		if path.get_file() in RUN_ON or path.contains("/harness_steps/"):
			continue
		for found in timer.search_all(scripts[path]):
			var line := found.get_string()
			if line.contains("h.get_tree()"):
				continue  # a feature's harness step
			seen += 1
			assert_true(line.contains(", false)") or line.contains("SAVE_AFTER_S, true)"), "%s: %s" % [path, line.strip_edges()])
	assert_gt(seen, 10)


func test_a_fight_is_timed_by_the_clock_that_waits() -> void:
	var scripts := _scripts("res://scripts")
	var seen := 0
	for path: String in scripts:
		if path.get_file() in FIGHT:
			seen += 1
			assert_false(scripts[path].contains("GameClock.seconds()") or scripts[path].contains("GameClock.msec()"), "%s reads GameClock.played()" % path)
	assert_eq(seen, FIGHT.size())


## `since` counts by `played`: a stamp `seconds` took is ahead of it once any screen has
## been open, and reads as long ago at every frame (Snikt, left behind, said his
## « Wait » sixty times a second).
func test_what_since_reads_was_stamped_by_the_same_clock() -> void:
	var asked := RegEx.create_from_string("GameClock\\.since\\((\\w+)\\)")
	var scripts := _scripts("res://scripts")
	var seen := 0
	for path: String in scripts:
		for found in asked.search_all(scripts[path]):
			seen += 1
			assert_false(scripts[path].contains(found.get_string(1) + " = GameClock.seconds()"), "%s: %s" % [path, found.get_string(1)])
	assert_gt(seen, 3)


func test_a_harness_run_throws_the_same_dice() -> void:
	var source := FileAccess.get_file_as_string("res://scripts/harness_boot.gd")
	assert_string_contains(source, "seed(GameState.HARNESS_SEED +")
	seed(GameState.HARNESS_SEED)
	var first := [randf(), randi(), [1, 2, 3, 4, 5].pick_random()]
	seed(GameState.HARNESS_SEED)
	assert_eq([randf(), randi(), [1, 2, 3, 4, 5].pick_random()], first)
	randomize()


## path -> source of every script under `folder`.
func _scripts(folder: String) -> Dictionary:
	var out := {}
	for file in DirAccess.get_files_at(folder):
		if file.ends_with(".gd"):
			out[folder + "/" + file] = FileAccess.get_file_as_string(folder + "/" + file)
	for sub in DirAccess.get_directories_at(folder):
		out.merge(_scripts(folder + "/" + sub))
	return out
