class_name MonkeyWatch
extends RefCounted
## areas: all
## What must never be, whatever is pressed, looked at while Monkey plays: an
## error; a screen no key shuts; the world held with nothing open; a hero who
## can't move, or stands where nobody can; a number under nought, or that is
## none; words with a hole in them, or in English in a French game; nodes that
## pile up; a save that says something else once read back. Each is told once a
## run, by its cause, as a MONKEY line.

## So many ticks the hero may be held still with the arrows down.
const STUCK := 420
## The same with a scene's hold on them: one may play so long without a word.
const IN_A_SCENE := 1800
## So many presses a screen may outlast once they want out of it.
const PRESSES := 30
## What a save may hold under nought: a place at sea, a day or an hour before the first, nobody's turn.
const BELOW := ["x", "y", "at", "since", "taken"]
const HOLES := "%[-+0-9.]*[sdf]\\b|\\{[a-z_]*:?[a-z_]*\\}|<null>|<Object|(?<!\\p{L})(null|nan|inf)(?!\\p{L})|res://|\\[/?(b|i|color|url)\\b"
const ENGLISH := "(?<![\\p{L}'’])([Tt]he|[Aa]nd|[Yy]ou|[Yy]our|[Ww]ith|[Tt]his|[Tt]hat|[Tt]hey|[Ww]hat|of|isn't|don't|for|is)(?![\\p{L}'’])"
## What only a run without a screen is told.
const UNSEEN := "Clipboard is not supported"

var hand: Monkey
var ear := Ear.new()
## kind and cause -> times seen.
var found := {}
var _known := {}
var maps := {}
var screens := {}
var _seen_screen := 0
var _says := 0
var _says_at := 0
var _next_error := 0
var _quiet := false
## What is wrong now -> for how many ticks.
var _wrong := {}
var _moved_at := 0
var _was := Vector2.INF
var _ways := {}
var _reads := 0
var _read_times := 0
var _numbered := RegEx.create_from_string("@\\d+|\\d+")
var _holes := RegEx.create_from_string(HOLES)
var _english := RegEx.create_from_string(ENGLISH)
## Map, with those drawn beside it -> what each calm look at it counted: [nodes, objects, ms a frame].
var _counts := {}
var _calm := 0
var _last_frame := 0
var _frames: Array[float] = []


func _init(of: Monkey) -> void:
	hand = of
	OS.add_logger(ear)


static func name_of(screen: Screen) -> String:
	var script: Script = screen.get_script()
	return script.resource_path.get_file().get_basename()


## Whether `screen` is another than the last one pressed.
func newly(screen: Screen) -> bool:
	if screen.get_instance_id() == _seen_screen:
		return false
	_seen_screen = screen.get_instance_id()
	screens[name_of(screen)] = int(screens.get(name_of(screen), 0)) + 1
	return true


## `screen` still up, and still saying the same, after so many presses to be
## out of it (or saying this and that for ten times as many): told, and shut by hand.
func stays(screen: Screen, after: int) -> bool:
	var says := hash(_words(screen))
	if after == 1 or says != _says:
		_says = says
		_says_at = after
	if after - _says_at < PRESSES and after < PRESSES * 10:
		return false
	tell("no key shuts it", name_of(screen), " / ".join(_words(screen)).left(200))
	screen.close()
	return true


func look() -> void:
	for said in ear.taken():
		# What falls with the first is the first's: half a second's errors are one thing found.
		if not said[0].contains(UNSEEN) and hand.tick >= _next_error:
			_next_error = hand.tick + 30
			tell("error", said[0], said[1])
	var world := hand.world()
	var screen := Monkey.top()
	if hand.tick % 20 == 0:
		_read(world, screen)
	if hand.tick % 120 == 0:
		numbers(GameState.to_dict(), "")
	if hand.tick % 900 == 0:
		save_and_load()
	_lasts("no world and no page", world == null and screen == null, 1200, "since the last press")
	_lasts("a page that takes no key", screen != null and not screen.can_process(), 2400, name_of(screen) if screen != null else "")
	if world == null:
		_moved_at = hand.tick
		return
	maps[world.map.id] = true
	_lasts("a way between places that never ends", world.crossing.passing and screen == null, 1200, world.map.id)
	_lasts("nobody gets them up", world.player.dead and screen == null, 1200, world.map.id)
	# A page opened from another is its child (Screen.open_over).
	var side_by_side := world.get_children().filter(func(node: Node) -> bool: return node is Screen and not node.is_queued_for_deletion())
	_lasts("two pages at once", side_by_side.size() > 1, 30, " and ".join(side_by_side.map(name_of)))
	if screen != null or _between(world) or world.player.dead:
		_moved_at = hand.tick
		_ways = {}
		_calm = 0
		return
	if _lasts("held with nothing open", hand.get_tree().paused, 180, "%d holds" % Screen.holds()):
		hand.get_tree().paused = false
	_lasts("a clock that runs slow", Engine.time_scale != 1.0, 300, str(Engine.time_scale))
	_where(world)
	_count(world)


## Told once `wrong` has been so for so many ticks of play, whatever was opened between.
func _lasts(kind: String, wrong: bool, ticks: int, cause: String, more := "") -> bool:
	_wrong[kind] = int(_wrong.get(kind, 0)) + 1 if wrong else 0
	if _wrong[kind] != ticks:
		return false
	tell(kind, cause, more)
	return true


## On the way from a place to the next, or a scene's own hold on the hero.
func _between(world: World) -> bool:
	return world.crossing.passing or not world.hud.root.get_children().filter(func(node: Node) -> bool: return node is Iris).is_empty()


func _where(world: World) -> void:
	var hero := world.player
	if hero.position.distance_to(_was) > 1.0:
		_was = hero.position
		_moved_at = hand.tick
		_ways = {}
	elif hero.heading() != Vector2.ZERO:
		_ways[hero.heading().round()] = true
	var held := Monkey.held(hero)
	if hand.tick - _moved_at > (IN_A_SCENE if held else STUCK) and _ways.size() >= 3:
		tell("can't move", "%s %s%s" % [world.map.id, Packs.cell_of(hero.position), ", held by %s" % _holder(world) if held else ""], "ways tried %s" % [_ways.keys()])
		_moved_at = hand.tick
		_ways = {}
		hero.set_physics_process(true)
		hero.process_mode = Node.PROCESS_MODE_INHERIT
		hero.position = MapView.center(world.map.spawn)
	if hero.aloft or hero.stepping or held:
		return
	var cell := Ways.underfoot(world.map, hero.position)
	_lasts("stands where nobody can", not world.map.is_walkable(cell) and not world.map.portals.has(cell), 90, "%s %s" % [world.map.id, cell], "on %s" % [world.map.tile_at(cell)])
	var hud := world.hud
	_lasts("nothing of the HUD shows", not hud.root.visible or not hud.dock.visible or hud.dock.modulate.a < 0.5 or not world.fx.visible, 600, world.map.id)
	if hand.tick % 60 == 0 and world.map.style != "cave" and PunyTerrain.is_outdoor(world.map.grid) and not Boat.under_way():
		var goal := hud.arrow.goal()
		var there := Packs.cell_of(goal) if goal != Vector2.INF else cell
		# The thing itself may fill its cell (the fountain): beside it will do.
		var beside := [there, there + Vector2i.DOWN, there + Vector2i.UP, there + Vector2i.LEFT, there + Vector2i.RIGHT]
		_lasts("the arrow leads where no way goes", there.distance_to(cell) > 2.0 and beside.all(func(at: Vector2i) -> bool: return hud.arrow.way_to(at).is_empty()), 5, "%s %s" % [world.map.id, there], "from %s, %s" % [cell, hud.next.bearing])
	_lasts("nobody sees the hero", not hero.is_visible_in_tree() or hero.sprite.modulate.a < 0.1 or not hero.sprite.visible or not world.camera_rig.in_view(hero.position, MapView.TILE), 600, world.map.id)


## Whoever seems to hold the hero: what the world has gained that isn't always there.
func _holder(world: World) -> String:
	var names := PackedStringArray()
	for node in world.get_children() + world.actors.get_children():
		var script := node.get_script() as Script
		if script != null and script.resource_path.contains("/features/"):
			names.append(script.resource_path.get_file())
	return ",".join(names)


# ---- Words ------------------------------------------------------------------------

func _words(node: Node) -> PackedStringArray:
	var out := PackedStringArray()
	PlayBridge.words(node, out)
	return out


func _read(world: World, screen: Screen) -> void:
	var all := PackedStringArray()
	if screen != null:
		all = _words(screen)
	elif world != null and world.hud.root != null:
		all = _words(world.hud.root)
		all.append_array(_words(world.fx))
	if screen != null and hand.flags.has("overflow"):
		_fits(all, screen)
	var french := TranslationServer.get_locale().begins_with("fr")
	for words in all:
		if _holes.search(words) != null:
			tell("a hole in the words", words.left(90), name_of(screen) if screen != null else "over the world")
		elif french and _english.search(words) != null:
			tell("English in French", words.left(90), name_of(screen) if screen != null else "over the world")


## With `overflow`: every word of a page whole and on the canvas, looked at once
## it has said the same for a second and stopped moving.
func _fits(all: PackedStringArray, screen: Screen) -> void:
	var says := hash([all, screen.get_instance_id()])
	_read_times = _read_times + 1 if says == _reads else 0
	_reads = says
	if _read_times != 3:
		return
	for line in Layout.overflows(hand.get_tree().root, Vector2(1280, 720)):
		tell("doesn't fit", _numbered.sub(line.get_slice(" [P", 0), "", true), "%s %s" % [name_of(screen), line])


# ---- Numbers ----------------------------------------------------------------------

## Every number of `value`, a save or a piece of one: none under nought where there is none, none that is no number.
func numbers(value: Variant, where: String) -> void:
	if value is Dictionary:
		for key: Variant in value:
			numbers(value[key], "%s.%s" % [where, key])
	elif value is Array:
		for one: Variant in value:
			numbers(one, where + "[]")
	elif value is float and (is_nan(value) or is_inf(value)):
		tell("not a number", where)
	elif (value is int or value is float) and value < 0 and not where.get_slice(".", where.get_slice_count(".") - 1) in BELOW:
		tell("under nought", where, str(value))


# ---- The save ---------------------------------------------------------------------

## The hero the run began with, put together by its flags: what loading them
## sets right is no find, nor a day before the first.
func begin() -> void:
	_quiet = true
	save_and_load()
	numbers(GameState.to_dict(), "")
	_quiet = false
	_known = found
	found = {}
	# Set down on a roof or in the rock by a picture's flags, they begin where the map does.
	var world := hand.world()
	if world != null and not world.map.is_walkable(Packs.cell_of(world.player.position)):
		world.player.position = MapView.center(world.map.spawn)


## The hero saved, loaded and saved again says the same thing; a fallen one,
## who wakes at home, aside.
func save_and_load() -> void:
	if GameState.hero.hp <= 0:
		return
	var first := SaveCodec.reread(GameState.to_dict())
	if first.is_empty():
		tell("save", "it doesn't load")
		return
	var other: Node = (GameState.get_script() as Script).new()
	other.apply(SaveCodec.reread(GameState.to_dict()))
	var second := SaveCodec.reread(other.to_dict())
	other.free()
	_differ(first, second, "")


func _differ(was: Variant, now: Variant, where: String) -> void:
	if was is Dictionary and now is Dictionary:
		for key: Variant in was:
			if not now.has(key):
				tell("save", "%s.%s goes" % [where, key], str(was[key]).left(120))
			else:
				_differ(was[key], now[key], "%s.%s" % [where, key])
		for key: Variant in now:
			if not was.has(key):
				tell("save", "%s.%s comes" % [where, key], str(now[key]).left(120))
	elif was is Array and now is Array and was.size() == now.size():
		for at in was.size():
			_differ(was[at], now[at], where + "[]")
	elif typeof(was) != typeof(now) or was != now:
		tell("save", "%s changes" % where, "%s -> %s" % [str(was).left(80), str(now).left(80)])


# ---- What piles up ----------------------------------------------------------------

func _count(world: World) -> void:
	_calm += 1
	var now := Time.get_ticks_usec()
	_frames.append((now - _last_frame) / 1000.0)
	_last_frame = now
	if _frames.size() > 60:
		_frames.pop_front()
	if _calm != 150:
		return
	var sorted := _frames.duplicate()
	sorted.sort()
	# Like with like: a map, and the ones next to it that stand drawn beside it just then.
	var beside: Array = world.neighbours.drawn.keys()
	beside.sort()
	(_counts.get_or_add("+".join([world.map.id] + beside), []) as Array).append([hand.get_tree().get_node_count(), int(Performance.get_monitor(Performance.OBJECT_COUNT)), sorted[sorted.size() / 2]])


## What the run found, for the report's line, each map's first and last look at what it holds.
func sum_up() -> void:
	save_and_load()
	numbers(GameState.to_dict(), "")
	for map: String in _counts:
		var looks: Array = _counts[map]
		if looks.size() < 4:
			continue
		var early := _least(looks.slice(0, looks.size() / 2))
		var late := _least(looks.slice(looks.size() / 2))
		print("MONKEY-COUNT %s %d looks, nodes %d then %d, objects %d then %d, ms a frame %.2f then %.2f" % [map, looks.size(), early[0], late[0], early[1], late[1], early[2], late[2]])
		if looks.size() >= 12 and (late[0] > early[0] * 1.25 or late[1] > early[1] * 1.25):
			tell("it piles up", map, "nodes %d then %d, objects %d then %d" % [early[0], late[0], early[1], late[1]])
	var orphans := _orphans()
	if orphans.values().reduce(func(sum: int, one: int) -> int: return sum + one, 0) > 60:
		tell("orphans", "nodes in no tree: %s" % ", ".join(orphans.keys()), str(orphans))
	OS.remove_logger(ear)
	Monkey.said = "%d found, %d presses, %d maps, %d screens" % [found.size(), hand.presses, maps.size(), screens.size()]
	print("MONKEY-END %s, trail %d, %s%s, been to %s, opened %s" % [Monkey.said, hand.trail, GameState.world.map_id, GameState.world.cell, " ".join(maps.keys()), str(screens)])


## The least counted of each, in some of the looks.
func _least(looks: Array) -> Array:
	return range(3).map(func(what: int) -> float: return looks.map(func(look: Array) -> float: return look[what]).min())


## What stands in no tree, by its kind; what goes with this frame aside.
func _orphans() -> Dictionary:
	var kinds := {}
	for id in Node.get_orphan_node_ids():
		var node := instance_from_id(id) as Node
		var top := node
		while top != null and top.get_parent() != null:
			top = top.get_parent()
		if top == null or top.is_queued_for_deletion():
			continue
		var script := node.get_script() as Script
		var kind := script.resource_path.get_file() if script != null else node.get_class()
		kinds[kind] = int(kinds.get(kind, 0)) + 1
	return kinds


# ---- Telling ----------------------------------------------------------------------

func tell(kind: String, cause: String, more := "") -> void:
	var key := "%s :: %s" % [kind, cause]
	if _known.has(key):
		return
	found[key] = int(found.get(key, 0)) + 1
	if found[key] > 1 or _quiet:
		return
	var at := GameState.world
	var open := PackedStringArray()
	for screen: Variant in Screen._shown:
		if is_instance_valid(screen):
			open.append(name_of(screen))
	print("MONKEY %s :: %s :: at %.1f s, %s%s, open %s, pressed %s :: %s" % [key, more.replace("\n", " / "), hand.tick / 60.0, at.map_id, at.cell, ",".join(open) if not open.is_empty() else "nothing", ",".join(hand.pressed), hand.flags.line()])


## Hears every error the engine tells, from any of its threads.
class Ear extends Logger:
	var _heard: Array = []
	var _guard := Mutex.new()

	func _log_error(function: String, file: String, number: int, code: String, rationale: String, _to_editor: bool, kind: int, traces: Array[ScriptBacktrace]) -> void:
		if kind == ERROR_TYPE_WARNING:
			return
		var steps := PackedStringArray()
		for trace in traces:
			for at in mini(trace.get_frame_count(), 8):
				steps.append("%s:%d %s" % [trace.get_frame_file(at).get_file(), trace.get_frame_line(at), trace.get_frame_function(at)])
		_guard.lock()
		_heard.append(["%s (%s)" % [(rationale if rationale != "" else code).left(140), steps[0] if not steps.is_empty() else "%s:%d %s" % [file.get_file(), number, function]], " < ".join(steps)])
		_guard.unlock()

	func taken() -> Array:
		_guard.lock()
		var out := _heard
		_heard = []
		_guard.unlock()
		return out
