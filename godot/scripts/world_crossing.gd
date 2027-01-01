class_name Crossing
extends Node
## areas: all
## Going from one place to the next: the one way to change place (`go`), how
## the change looks (a door's dissolve, the dark, a cut) and what it waits
## on, the map being drawn ahead (Arrival) and the web's music hushed. What
## takes the hero elsewhere is Departure's, what coming to a place does
## Arrival's, and walking on over a line of the Reach HandOver's. One change
## at a time: a door asked while one is under way is dropped, a story's
## build waits it out (hushed_build).

## How long the dark takes to fall over the place left.
const DOOR_FADE := 0.15
## The longest the hero is walked for, in and out of the village's gate.
const WALK_TICKS := 60

var world: World
## A change of place is under way.
var passing := false
## How the last change of scene looked: "dissolve", "dark", "seamless" (over
## a line), "gate" (on through the village's), or "cut" (with reduced
## motion); the harness reports it (`fades`).
var scene_change := ""
## The place last left through the gate, while any of it still shows.
var _behind: PlaceLeft
## Whether something covers the whole screen for the arrival about to come
## (a dissolve's held picture, a door's dark, Loading's): that arrival takes
## it and its four frames (Arrival.enter_map).
var _covered := false


## The first map, come to at `arrival` as the world is built. A world started
## over is built under Loading's dark (Screen.reload_world), its first map a
## few units a frame, and the dark lifts off it.
func first(arrival: Vector2i) -> void:
	var cover := Loading.over(get_tree())
	if cover != null:
		await _draw_first(arrival)
	await go(world.map, arrival, Passage.CUT)
	if cover != null:
		passing = false
		cover.lift()


## The first map of a world started over, drawn ahead under Loading's dark
## with the world held still: it has no map to live on yet. Held and
## covered still as it returns: the arrival ends both (Arrival.enter_map).
func _draw_first(arrival: Vector2i) -> void:
	world.arrival.draw_ahead(world.map, arrival)
	passing = true
	_covered = true
	world.process_mode = Node.PROCESS_MODE_DISABLED
	while not world.arrival.drawn_ahead():
		await get_tree().process_frame


## One way to change place: the hero comes to `place` at `arrival` the way
## `how` says (Passage: DOOR, DARK, CUT, SEAMLESS, REDRAW, GATE, UNSEEN, FLOWN), and that
## way decides what arriving does (Passage.DOES) - so a map drawn again round
## the hero is no door. `place` is a map read as the town has grown
## (World.load_map); a hand-over's is the map drawn beside the hero's
## (Neighbours), a redraw's the hero's own map read again, `arrival` their
## cell. `turning` runs as the place changes, before it is drawn (a door
## turns the hero to face into the new map).
## A door and the dark hush the web's music themselves; a cut and a redraw
## are built at once, so off a door their caller awaits `hushed_build`
## first. True once the hero is there, false when a change of place already
## under way dropped this one: a cut, a redraw and a hand-over never wait,
## and never drop.
func go(place: MapData, arrival: Vector2i, how: int, turning := Callable()) -> bool:
	if how == Passage.SEAMLESS:
		var beside: Dictionary = world.neighbours.drawn[place.id]
		world.hand_over.to(beside, arrival)
		return true
	# Only the hero's own map is drawn again: any other is come to. And a
	# night sets its scene out as the town is come to, its foes with it
	# (Stage.arrive, Night.arrive), and has no other way to put its fires
	# and lanterns back: under one, the town drawn again is come to again.
	if how in [Passage.REDRAW, Passage.UNSEEN] and (world.map == null or place.id != world.map.id or GameState.progression.prologue != Prologue.DONE or world.night.running()):
		how = Passage.CUT
	if how == Passage.GATE:
		if walks_through():
			place = world.arrival.past_the_gate(place)
		else:
			how = Passage.DOOR
	var there := [false]
	var arrive := func() -> void:
		if turning.is_valid():
			turning.call()
		world.map = place
		# The cover is this arrival's alone, whatever is asked while it waits.
		var staged := _covered
		_covered = false
		await world.arrival.enter_map(place, arrival, how, staged)
		there[0] = true
	match how:
		Passage.DOOR, Passage.DARK:
			# Drawn ahead while the door's fade runs: the fade waits on it
			# (Arrival.ahead_whole), and `arrive` shows it.
			world.arrival.draw_ahead(place, arrival)
			await _through_door(arrive, how == Passage.DARK)
		Passage.GATE:
			world.arrival.draw_ahead(place, arrival, true)
			await _through_gate(arrive, place, arrival)
		Passage.FLOWN:
			# The flight's own clouds are shut over it (Ride).
			world.arrival.draw_ahead(place, arrival)
			if await _hushed(true):
				scene_change = "clouds"
				await _under_cover(arrive)
		_:
			# At once, but for a world started over under Loading's dark.
			await arrive.call()
	return there[0]


## Through a door the old place dissolves into the new one (Tom found
## crossing a cut): the town's gate, a house's or a shop's door, a cave's
## mouth and the stairs back up are short changes of scene, the screen as it
## stood fading out over the new map in a quarter of a second (Dissolve),
## with no black between. Going under the ground (into a cave, a cellar, a
## dungeon's floor: Ways.goes_under) keeps a brief dark, the mood down
## there: the world fades to the dark first, then the new map fades in
## (fade_in). At once with reduced motion, and in harness runs unless they
## ask (`fades`).
func _through_door(then: Callable, down := false) -> void:
	if down or not _fades():
		await _through_dark(then)
		return
	if not passing:
		_hero_goes_in()
	if not await _hushed(true):
		return
	scene_change = "dissolve"
	# The picture held whole until the hero is there, then it eases out.
	var picture := Dissolve.hold(world)
	if picture != null:
		picture.set_process(false)
	await _under_cover(then)
	if picture != null:
		picture.set_process(true)
	if world.player != null:
		world.player.modulate.a = 1.0


## Whether the village's gate is walked through with nothing changed for the
## eye: not where nothing fades (a cut), nor on the story's two nights, which
## set their own scene as the village is come to.
func walks_through() -> bool:
	return _fades() and GameState.progression.prologue == Prologue.DONE and not world.night.running()


## Whether the hero's own map can be drawn again round them: not on the story's
## two nights, which set their own scene as it is come to (`go`).
func walks_on() -> bool:
	return GameState.progression.prologue == Prologue.DONE and not world.night.running() and not passing


## Whether `cell` of the hero's map is the village's gate, and it is walked
## through.
func gate_at(cell: Vector2i) -> bool:
	return Skyline.moved(world.map.id, String(world.map.portals.get(cell, {}).get("mapId", ""))) != Vector2.ZERO and walks_through()


## On through the village's gate to `place`. What stands either side of it is
## drawn on both maps, where it stands (Skyline), so there is nothing to hide:
## the hero walks on, the place left melts into the new one (PlaceLeft) and
## the view goes on after them (CameraRig.walk_over). Their steps through are
## made for them, out to the row they arrive on: whoever let go of the keys
## under the arch would stand in a door.
func _through_gate(then: Callable, place: MapData, arrival: Vector2i) -> void:
	if passing:
		return
	passing = true
	scene_change = "gate"
	var hero := world.player
	var by := Skyline.moved(world.map.id, place.id)
	var way := Vector2(0.0, -signf(by.y))
	# Whole in under the arch first, their feet clear of either map's walls.
	var arch := Rect2(Vector2(world.player_cell * World.TILE), Vector2.ONE * World.TILE)
	await _walk_until(way, func() -> bool:
		var foot := hero.position.y + Player.BODY_AT.y
		return foot - Player.BODY.y / 2.0 >= arch.position.y and foot + Player.BODY.y / 2.0 <= arch.end.y)
	if not world.arrival.drawn_ahead():
		hero.set_physics_process(false)
		hero.drawing.play("idle")
		await world.arrival.ahead_whole()
		hero.set_physics_process(true)
	hero.scripted_dir = way
	var left := PlaceLeft.hold(world)
	if left != null:
		await get_tree().process_frame
		await get_tree().process_frame
		if is_instance_valid(_behind):
			_behind.queue_free()
		_behind = left
		left.lay(by, Rect2(Vector2.ZERO, Vector2(place.size * World.TILE)))
	await _under_cover(then)
	passing = true
	await _walk_until(way, func() -> bool: return (MapView.center(arrival).y - hero.position.y) * way.y <= 0.0)
	hero.scripted_dir = Vector2.ZERO
	passing = false


## The hero walked `way`, whatever the keys say, until `there` or as long as
## WALK_TICKS.
func _walk_until(way: Vector2, there: Callable) -> void:
	for _tick in WALK_TICKS:
		if there.call() or world.player.dead:
			return
		world.player.scripted_dir = way
		await get_tree().physics_frame


## The hero out of the picture the dissolve holds (or they are seen standing
## in the door as the place changes): faded over the web's hush, gone in a
## frame elsewhere. (A test's world may have no hero.)
func _hero_goes_in() -> void:
	var player := world.player
	if player == null:
		return
	if Sound.hushes_builds:
		player.create_tween().tween_property(player, "modulate:a", 0.0, Sound.HUSH_S)
	else:
		player.modulate.a = 0.0


## Through the dark: the screen fades to it, `then` changes the scene, and
## whatever comes next fades in from it. Once at a time; at once (a cut)
## with no fades. It returns once `then` has run, or at once when dropped.
func _through_dark(then: Callable) -> void:
	if not _fades():
		if not await _hushed():
			return
		scene_change = "cut"
		then.call()
		return
	if passing:
		return
	passing = true
	scene_change = "dark"
	# The music hushes as the screen darkens (the web): the fade is the
	# hush's HUSH_S.
	Sound.hush()
	var dark := _fade_rect(Color(UiStyle.NIGHT, 0.0))
	var fade := dark.create_tween()
	fade.tween_property(dark, "color:a", 1.0, DOOR_FADE).set_ease(Tween.EASE_OUT)
	await fade.finished
	# The dark holds until the map drawn ahead is whole.
	await world.arrival.ahead_whole()
	await _under_cover(then)
	dark.queue_free()


## `then` (an arrival) run under what covers the screen, a change of place
## under way till it is done.
func _under_cover(then: Callable) -> void:
	passing = true
	_covered = world.arrival.sliced()
	await then.call()
	_covered = false
	passing = false


## On the web the music hushed before a map is built under a dissolve or a
## cut (Sound.hush_first); at once elsewhere. False while a change of place
## already waits on it. `draw_first`: a dissolve's picture wants a frame
## drawn first, off the web too.
func _hushed(draw_first := false) -> bool:
	var drawn := world.arrival.drawn_ahead()
	if not Sound.hushes_builds and not draw_first and drawn:
		return true
	if passing:
		return false
	passing = true
	# The hero waits on the door meanwhile, as on the desktop: walking on,
	# they were over the town's wall when the place changed. (A test's world
	# may have no hero.)
	if world.player != null:
		world.player.set_physics_process(false)
	await Sound.hush_first()
	# With no hush to wait on, a frame drawn as things now stand, for the
	# dissolve's picture (a quiet run draws none).
	if draw_first and not Sound.hushes_builds and DisplayServer.get_name() != "headless":
		await get_tree().process_frame
		await get_tree().process_frame
	# And the map drawn ahead whole, the place left alive till then.
	await world.arrival.ahead_whole()
	if world.player != null:
		world.player.set_physics_process(true)
	passing = false
	return true


## Before a map built where no door is: a scene's place (the dawn, the
## ending, the morning after the Night of Bells), Lantern Night's stalls, a
## place grown round the hero. On the web it waits on the music's hush as a
## door's build does (_hushed), in the dark the new map fades in from
## (fade_in), so the place left isn't seen again; at once elsewhere. False
## while a change of place already waits on it, unless `must`: a story's
## build, asked once the story has moved on, waits for that change to end
## instead (a dark fade's too, off the web), then builds: never dropped.
func hushed_build(must := false) -> bool:
	while must and passing:
		await get_tree().process_frame
	var dark: ColorRect = _fade_rect(UiStyle.NIGHT) if Sound.hushes_builds and _fades() else null
	var clear: bool = await _hushed()
	if dark != null:
		# Freed after this frame's build, under the fade-in's own dark.
		dark.queue_free()
	return clear


## A night's sleep in the bed on `cell`, seen from the lights going out to the
## morning (SleepScene). `night` lets it pass in the game and gives the line it
## is told by; `dream` tells what comes in it. Where it can't be seen the screen
## goes dark and fades in again; with no fades (reduced motion, a harness run)
## it simply happens. They wake at `until` (Upkeep.WAKES).
func sleep_through(night: Callable, cell: Vector2i, dream := Callable(), until := 0) -> void:
	# What was said before the night is yesterday's (« Quest accepted », set
	# back to wait by the tent's question, stood on the plate again on
	# waking, ahead of the night's own line).
	world.messages.clear()
	if passing:
		return
	if (_fades() or HarnessFlags.given().has("--sleep-at")) and SleepScene.of(world, cell, night, dream, until) != null:
		return
	_through_dark(func() -> void:
		world.messages.flash(night.call())
		if dream.is_valid():
			dream.call()
		world.folk.keep_hours(true)
		fade_in()
	)


## A new map fades in from the dark instead of cutting.
func fade_in() -> void:
	if not _fades():
		return
	var dark := _fade_rect(UiStyle.NIGHT)
	var fade := dark.create_tween()
	fade.tween_property(dark, "color:a", 0.0, 0.35).set_ease(Tween.EASE_IN)
	fade.tween_callback(dark.queue_free)


## Whether the screen fades through the dark: not with reduced motion, nor in
## harness runs, whose pictures are taken at once, unless one asks (`fades`).
func _fades() -> bool:
	if GameState.settings.reduce_motion or world.hud.root == null:
		return false
	return not world.harness or HarnessFlags.given().has("fades")


## The dark a fade runs on, over the world and under the HUD's widgets. It
## runs on while the world is paused: the town's tour pauses the world a
## frame after it's redrawn, and the fade froze at full black over the whole
## tour.
func _fade_rect(color: Color) -> ColorRect:
	var dark := ColorRect.new()
	dark.color = color
	dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dark.position = -world.hud.root.offset
	dark.size = Touch.view_size(world)
	dark.process_mode = Node.PROCESS_MODE_ALWAYS
	dark.set_meta("fade", true)
	world.hud.root.add_child(dark)
	return dark
