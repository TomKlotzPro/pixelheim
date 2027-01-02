class_name Monkey
extends Node
## areas: all
## Somebody who presses everything (`--monkey SEED:SECONDS`): they walk, strike,
## roll, cast, talk, answer anything, open every page and press what is on it,
## buy, sell, craft, sleep, go through doors and over lines, leave and come back,
## with dice of their own and no purpose but what they have pressed least
## (`_tried`), while MonkeyWatch looks at what it does to the game.
## They stand on the root, so a world started over (a language, the title, a
## hero taken up) doesn't end them, and what they play is a player's game: the
## run's flags are put away as they begin, and what a harness run leaves out
## (fades, cards, tours, the title) comes by itself. Nothing they do reads the
## machine's clock: a seed is the same run each time.

signal done

## How long a key is held, and let go before the next, in ticks.
const TAP := 3
const REST := 4
## The keys of a page, and how often each comes up before it has been tried there.
const ON_A_SCREEN := {
	"up": 5.0, "down": 8.0, "left": 4.0, "right": 6.0, "e": 12.0, "enter": 2.0, "space": 1.0, "esc": 1.5, "click": 5.0, "again": 3.0,
	"right_click": 0.3, "drag": 0.5, "wheel": 0.5, "tab": 0.3, "pageup": 0.4, "pagedown": 0.6, "shift": 0.1, "backspace": 0.2,
	"i": 0.5, "q": 0.5, "c": 0.5, "k": 0.5, "v": 0.5, "b": 0.5, "m": 0.5, "p": 0.3, "j": 0.3, "h": 0.5, "g": 0.4, "n": 0.4,
	"r": 1.0, "f": 0.8, "x": 0.8, "z": 0.4, "t": 0.6, "d": 0.5, "1": 0.5, "2": 0.3, "3": 0.3, "4": 0.2, "5": 0.2, "6": 0.2,
}
## The same out in the world, a hand on the arrows meanwhile.
const IN_THE_WORLD := {
	"e": 6.0, "j": 5.0, "shift": 3.0, "1": 2.0, "2": 1.5, "3": 1.5, "4": 1.0, "5": 1.0, "6": 1.0, "h": 0.7, "g": 0.5, "n": 0.5,
	"i": 1.0, "q": 1.0, "c": 0.8, "k": 0.8, "v": 0.8, "b": 0.6, "m": 1.0, "p": 0.6, "esc": 0.8, "click": 0.3,
}
## What shuts a page, a talk, a question or a scene, one after the other.
const WAYS_OUT: Array[String] = ["esc", "e", "esc", "down", "e", "esc", "right", "e", "enter", "esc"]
const ARROWS := {"up": Vector2.UP, "down": Vector2.DOWN, "left": Vector2.LEFT, "right": Vector2.RIGHT}
## The world is left and come back to, as a tab closed and opened again, about so often, in seconds; twice in a short run.
const COMES_BACK := 90.0

## What was found, for the report's line.
static var said := ""

## The run's own flags, put away while they play.
var flags: HarnessFlags
var dice := RandomNumberGenerator.new()
var watch: MonkeyWatch
var tick := 0
var ends := 0
## The last presses, newest last.
var pressed := PackedStringArray()
var presses := 0
## All of them in one number: two runs of a seed have the same.
var trail := 0
## The screen on top, what has been pressed on it, and how much they'll press before they want out.
var on_it := 0
var _patience := 0
## "where|key" -> how often.
var _tried := {}
## The keys down for a tap, till when, and when the next may come.
var _down: Array[InputEvent] = []
var _until := 0
var _free := 0
## The arrows held to walk, the way still to go and what it leads to.
var _held := {}
var _way: Array[Vector2i] = []
var _to := Vector2i.ZERO
var _stood := Vector2.INF
var _still := 0
var _straight := 0
var _ground: AStarGrid2D
var _ground_of: MapData
## Every third seed has a pad in hand.
var _pad := false
var _back_at := 0
## Whether that will be in the middle of a page: a talk, a scene, a choice.
var _back_on_a_page := false


func _init(seeded: int, seconds: float, given: HarnessFlags) -> void:
	name = "monkey"
	process_mode = Node.PROCESS_MODE_ALWAYS
	dice.seed = seeded
	_pad = seeded % 3 == 0
	ends = roundi(seconds * Engine.physics_ticks_per_second)
	flags = given
	watch = MonkeyWatch.new(self)
	_back_at = _next_leave()


func world() -> World:
	var scene := get_tree().current_scene as World
	return scene if scene != null and scene.camera_rig != null and scene.view != null else null


## The screen the keys go to, or null.
static func top() -> Screen:
	for screen: Variant in Screen._shown:
		if is_instance_valid(screen) and (screen as Screen).is_inside_tree() and not (screen as Screen).is_queued_for_deletion() and (screen as Screen).on_top():
			return screen
	return null


func _ready() -> void:
	watch.begin()


func _physics_process(_delta: float) -> void:
	tick += 1
	watch.look()
	if tick >= ends:
		_lift()
		_walk_to([])
		set_physics_process(false)
		watch.sum_up()
		report()
		return
	var screen := top()
	if screen != null or world() == null:
		_walk_to([])
	else:
		_go_on()
	if tick < _until:
		return
	if not _down.is_empty():
		_lift()
		_free = tick + REST
	if tick < _free:
		return
	if screen != null:
		_at(screen)
	elif world() != null:
		_about()


## The run over: the harness goes on to its report, or another does, where a world started over took it along.
func report() -> void:
	if not done.get_connections().is_empty():
		done.emit()
		return
	while get_tree().current_scene == null or not get_tree().current_scene.is_node_ready():
		await get_tree().process_frame
	HarnessFlags.put_away(PackedStringArray(["--screenshot", "--shot", flags.value("--shot", "res://screenshot.png")]))
	var stands := get_tree().current_scene as World
	stands.harness = true
	WorldBoot.drive(stands, HarnessFlags.given())


func _next_leave() -> int:
	_back_on_a_page = dice.randf() < 0.5
	return tick + roundi(dice.randf_range(0.5, 1.5) * minf(COMES_BACK * Engine.physics_ticks_per_second, ends / 2.5))


# ---- On a screen ------------------------------------------------------------------

func _at(screen: Screen) -> void:
	# The title while the world is built for its opening: it takes no key.
	if not screen.can_process():
		_wait(30)
		return
	if watch.newly(screen):
		on_it = 0
		_patience = dice.randi_range(3, 50)
	on_it += 1
	# The window shut in the middle of a talk or a scene, whatever it had done by then.
	if _back_on_a_page and tick >= _back_at and world() != null and not GameState.standing_in:
		_come_back()
		return
	if on_it > _patience:
		if watch.stays(screen, on_it - _patience):
			return
		_tap(WAYS_OUT[(on_it - _patience - 1) % WAYS_OUT.size()])
		return
	var words := []
	PlayBridge.chosen(screen, words)
	_tap(_least(MonkeyWatch.name_of(screen) + str(words).left(60), ON_A_SCREEN))


## One of `keys`, the likelier the less it was pressed `where`.
func _least(where: String, keys: Dictionary) -> String:
	var shares: Array[float] = []
	for key: String in keys:
		shares.append(float(keys[key]) / pow(1.0 + float(_tried.get(where + "|" + key, 0)), 2.0))
	var key: String = keys.keys()[dice.rand_weighted(PackedFloat32Array(shares))]
	_tried[where + "|" + key] = int(_tried.get(where + "|" + key, 0)) + 1
	return key


# ---- In the world -----------------------------------------------------------------

func _about() -> void:
	var at := world()
	if not _back_on_a_page and tick >= _back_at and not at.crossing.passing:
		_come_back()
		return
	if at.player.dead:
		_wait(20)
		return
	if held(at.player):
		_walk_to([])
		_tap(_least("%s held" % at.map.id, ON_A_SCREEN))
		_until += dice.randi_range(0, 40)
		return
	var cap := at.interaction.prompt.prompt_label
	if cap != null and cap.is_visible_in_tree():
		var what := "%s%s E" % [at.map.id, at.interaction.facing_cell()]
		if dice.randf() < 1.0 / (1.0 + float(_tried.get(what, 0))):
			_tried[what] = int(_tried.get(what, 0)) + 1
			_tap("e")
			return
	var foe := _foe_near(at)
	if foe != null and dice.randf() < 0.7:
		_walk_at(foe.position - at.player.position)
		_tap(["j", "j", "j", "shift", "1", "2", "3", "4", "5", "6", "h"][dice.randi() % 11])
		return
	if _way.is_empty() and _straight <= 0:
		_set_out(at)
	if dice.randf() < 0.12:
		_tap(_least("%s world" % at.map.id, IN_THE_WORLD))
	else:
		_wait(dice.randi_range(6, 24))


## Whether a scene or a game of its own has the hero: no key walks them.
static func held(hero: Player) -> bool:
	return not hero.is_physics_processing() or not hero.can_process()


func _foe_near(at: World) -> Enemy:
	for mob: Node in get_tree().get_nodes_in_group("mobs"):
		var foe := mob as Enemy
		if foe != null and not foe.dying and foe.hunting and foe.position.distance_to(at.player.position) < 70.0:
			return foe
	return null


## Somewhere to go: where the arrow leads, somebody, a way out, a chest, anything E takes near by, or just a way held.
func _set_out(at: World) -> void:
	if at.player.aloft or dice.randf() < 0.15:
		_straight = dice.randi_range(15, 120)
		_walk_at(Vector2.from_angle(dice.randi_range(0, 7) * PI / 4.0))
		return
	var goals := {}
	var led := at.hud.arrow.goal()
	if led != Vector2.INF:
		goals[Packs.cell_of(led)] = 5.0
	for npc: Npc in get_tree().get_nodes_in_group("npcs"):
		if not npc.away and npc.visible:
			goals[npc.cell] = 2.0
	for way in Ways.on(at.map):
		goals[way["from"]] = 2.0
	for cell: Vector2i in at.map.portals:
		goals[cell] = 1.5
	for chest: Dictionary in Interactables.chests_on(at.map.id):
		goals[Vector2i(int(chest["x"]), int(chest["y"]))] = 1.0
	for _try in 24:
		var cell := at.player_cell + Vector2i(dice.randi_range(-9, 9), dice.randi_range(-7, 7))
		if at.map.grid.has(cell) and at.interaction.minds(cell):
			goals[cell] = 3.0
		elif at.map.is_walkable(cell):
			goals[cell] = 0.3
	if _ground_of != at.map:
		_ground_of = at.map
		_ground = HudArrow.ground_of(at.map)
	for _try in 4:
		var shares: Array[float] = []
		for cell: Vector2i in goals:
			shares.append(float(goals[cell]) / pow(1.0 + float(_tried.get("%s%s" % [at.map.id, cell], 0)), 2.0) / (1.0 + at.player_cell.distance_to(cell) / 20.0))
		_to = goals.keys()[dice.rand_weighted(PackedFloat32Array(shares))]
		_tried["%s%s" % [at.map.id, _to]] = int(_tried.get("%s%s" % [at.map.id, _to], 0)) + 1
		_way = Packs.route(_ground, at.player_cell, _to)
		if not _way.is_empty():
			return


## On along the way, a tick at a time; given up where something holds them.
func _go_on() -> void:
	var hero := world().player
	if held(hero):
		_way = []
		return
	if _straight > 0:
		_straight -= 1
		if _straight == 0:
			_walk_to([])
		return
	if _way.is_empty():
		return
	while not _way.is_empty() and hero.position.distance_to(MapView.center(_way[0])) < 5.0:
		_way.pop_front()
	_still = _still + 1 if hero.position.distance_to(_stood) < 0.2 else 0
	_stood = hero.position
	if _way.is_empty() or _still > 45 or not world().map.grid.has(_way[0]) or hero.position.distance_to(MapView.center(_way[0])) > 64.0:
		_still = 0
		_way = []
		_walk_at(MapView.center(_to) - hero.position)
		_straight = 8
		return
	_walk_at(MapView.center(_way[0]) - hero.position)


func _walk_at(way: Vector2) -> void:
	var keys: Array[String] = []
	var most := maxf(absf(way.x), absf(way.y))
	for key: String in ARROWS:
		if way.dot(ARROWS[key]) > maxf(1.5, most * 0.4):
			keys.append(key)
	_walk_to(keys)


func _walk_to(keys: Array[String]) -> void:
	for key: String in _held.keys():
		if key not in keys:
			_land(_held[key], false)
			_held.erase(key)
	for key in keys:
		if not _held.has(key):
			_held[key] = _key(key)
			_land(_held[key], true)
	if keys.is_empty():
		_straight = 0


## The tab closed and opened again: the hero read back from their save, and the world started over round them.
func _come_back() -> void:
	_back_at = _next_leave()
	# A night told is kept nowhere: what comes back is the game from before it.
	if GameState.told != "":
		return
	_note("comes back")
	_way = []
	if GameState.progression.prologue == Prologue.DONE and GameState.progression.bells == Bells.NONE and not GameState.staged():
		for _day in dice.randi_range(0, 4):
			_a_day_goes_by()
	watch.save_and_load()
	GameState.apply(SaveCodec.reread(GameState.to_dict()))
	get_tree().paused = false
	get_tree().reload_current_scene()


## A day nobody played, by what the game itself does with one: a night slept, coin
## and XP come in, a quest asked for and handed in, the next thing built. So a run
## sees the village and the story a long way on.
func _a_day_goes_by() -> void:
	GameState.pack.gold += 400
	GameState.spoils.earn_xp(40 * int(GameState.hero.level))
	GameState.upkeep.rest_at_inn()
	var open := Quests.all().filter(func(quest: Dictionary) -> bool:
		return quest["objective"]["kind"] not in ["deliverTo", "relics", "escort"] and not quest.has("timed") \
			and not GameState.progression.quests.get(quest["id"], {}).get("done", false) and GameState.questing.quest_open(quest))
	if not open.is_empty():
		_hands_in(open[dice.randi() % open.size()])
	for age: Dictionary in Town.ages():
		for project: Dictionary in age["projects"]:
			var needs: Dictionary = project["cost"]["items"]
			if Town.project_blocker(project["id"], GameState.progression, GameState.settlement, 1 << 30, needs) == "" and dice.randf() < 0.3:
				GameState.pack.gold += int(project["cost"]["gold"])
				for item_id: String in needs:
					GameState.pack.add_item(item_id, int(needs[item_id]))
				GameState.holdings.fund_project(project["id"])


func _hands_in(quest: Dictionary) -> void:
	GameState.questing.resolve_quests(quest["giver"])
	# They had another to give first.
	if not GameState.progression.quests.has(quest["id"]):
		return
	var asked: Dictionary = quest["objective"]
	GameState.progression.quests[quest["id"]]["progress"] = int(asked["count"])
	if asked["kind"] == "deliver":
		GameState.pack.add_item(asked["itemId"], int(asked["count"]))
	elif asked["kind"] == "hunt" and asked["named"] not in GameState.progression.hunted:
		GameState.progression.hunted.append(asked["named"])
		GameState.holdings.come_home()
	if quest.has("choice"):
		var options: Array = quest["choice"]["options"]
		GameState.questing.choose(quest["id"], options[dice.randi() % options.size()]["id"])
	else:
		GameState.questing.resolve_quests(quest["giver"])


# ---- The hand ---------------------------------------------------------------------

func _wait(ticks: int) -> void:
	_until = tick + ticks


func _note(what: String) -> void:
	presses += 1
	trail = hash([trail, what, tick])
	pressed.append(what)
	if pressed.size() > 20:
		pressed = pressed.slice(-20)


func _tap(key: String) -> void:
	_until = tick + TAP
	match key:
		"click", "again", "right_click", "wheel", "drag":
			_mouse(key)
		_:
			_note(key)
			_down = [_key(key)]
			_land(_down[0], true)


func _key(key: String) -> InputEvent:
	var event := InputEventKey.new()
	event.keycode = {"e": KEY_E, "esc": KEY_ESCAPE}.get(key, OS.find_keycode_from_string(key))
	event.physical_keycode = event.keycode
	if key.length() == 1:
		event.unicode = key.unicode_at(0)
	return _on_a_pad(event) if _pad else event


## The button that does the same on a pad, or the trigger; the key itself where it has none.
static func _on_a_pad(event: InputEventKey) -> InputEvent:
	for action in InputMap.get_actions():
		if event.is_action(action, true):
			for other in InputMap.action_get_events(action):
				if other is InputEventJoypadButton or other is InputEventJoypadMotion and (other as InputEventJoypadMotion).axis_value > 0.0:
					return other
	return event


func _lift() -> void:
	for event in _down:
		_land(event, false)
	_down = []


## A press as the keyboard's or the mouse's own: what is typed in a field takes no other.
func _land(event: InputEvent, down: bool) -> void:
	var now := event.duplicate() as InputEvent
	if now is InputEventJoypadMotion:
		(now as InputEventJoypadMotion).axis_value *= float(down)
	else:
		now.set("pressed", down)
	Harness.land(get_viewport(), now, InputEvent.DEVICE_ID_KEYBOARD if now is InputEventKey else 0)


var _clicked := Vector2(640, 360)


func _mouse(what: String) -> void:
	if what != "again":
		var spots: Array[Vector2] = []
		var screen := top()
		if screen != null:
			_spots(screen, screen.offset, spots)
		_clicked = spots[dice.randi() % spots.size()] if not spots.is_empty() and dice.randf() < 0.9 else Vector2(dice.randi_range(0, 1279), dice.randi_range(0, 719))
	_note("%s %d,%d" % [what, _clicked.x, _clicked.y])
	var event := InputEventMouseButton.new()
	event.button_index = {"right_click": MOUSE_BUTTON_RIGHT, "wheel": [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN][dice.randi() % 2]}.get(what, MOUSE_BUTTON_LEFT)
	event.position = _clicked
	event.global_position = _clicked
	event.button_mask = MOUSE_BUTTON_MASK_LEFT if event.button_index == MOUSE_BUTTON_LEFT else 0
	_land(event, true)
	if what == "drag":
		_clicked += Vector2(dice.randi_range(-400, 400), dice.randi_range(-250, 250))
		for _step in 3:
			var moved := InputEventMouseMotion.new()
			moved.position = event.position.lerp(_clicked, (_step + 1) / 3.0)
			moved.global_position = moved.position
			moved.button_mask = MOUSE_BUTTON_MASK_LEFT
			get_viewport().push_input(moved)
		event = event.duplicate()
		event.position = _clicked
		event.global_position = _clicked
	_down = [event]


## The middle of everything under `node` that a click is for.
func _spots(node: Node, offset: Vector2, out: Array[Vector2]) -> void:
	for child in node.get_children():
		if child is Screen or (child is CanvasItem and not (child as CanvasItem).visible):
			continue
		var thing := child as Control
		if thing != null and thing.mouse_filter != Control.MOUSE_FILTER_IGNORE and (thing is BaseButton or thing is LineEdit or not thing.gui_input.get_connections().is_empty()):
			out.append(thing.get_global_rect().get_center() + offset)
		_spots(child, offset, out)
