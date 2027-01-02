extends RefCounted
## areas: all
## Somebody who presses everything, let loose where the run's other flags have
## set the hero down (`--monkey SEED:SECONDS`, Monkey).

var h: Harness
var world: World
var flags: HarnessFlags
var report: HarnessReport


func step_monkey() -> void:
	var asked := flags.value("--monkey").split(":")
	seed(GameState.HARNESS_SEED + int(asked[0]))
	# From here on a player's game: its fades, its cards, its seasons, and its title when they leave.
	GameState.title_seen = true
	Seasons.held = ""
	Slicer.each_look = 0.25
	# Without a screen the window is 64 pixels wide: no click lands, and the
	# camera sees three cells.
	h.get_tree().root.size = Vector2i(1280, 720)
	HarnessFlags.put_away()
	world.harness = false
	# Under the title no world is built yet.
	if world.stage != null:
		world.stage.cards = true
	# Nobody's keys are dropped: a footer clicked presses its own.
	h.flags = HarnessFlags.new(PackedStringArray(["play"]))
	var monkey := Monkey.new(int(asked[0]), float(asked[1]), flags)
	h.get_tree().root.add_child(monkey)
	# Where the world is started over, this goes with it and Monkey.report ends the run.
	await monkey.done
	h.flags = flags
