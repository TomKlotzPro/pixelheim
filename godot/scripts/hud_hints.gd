class_name HudHints
extends RefCounted
## areas: screen
## The first-time hints: what each says and when it is said, once per
## player, on the battle log's place (Messages.hint_line). One waits its turn
## here while a title card or a boss's entrance has the screen, and shows only
## while what it is about is there.

var hud: Hud
## The first-time hints waiting their turn ([id, values, the id it's seen
## by], hints_wait).
var _held_hints: Array[Array] = []
static var _hint_doc := {}
static var _hint_generation := 0
## A boss's entrance holds the hints this long after it sees the hero: its
## rise, its bar, its words, the fight's first blows.
const BOSS_HINT_S := 6.0
const WALK_AFTER := 4
## The tips about a foe: how to get out of its way, how to strike harder.
const OF_A_FIGHT := ["dodge", "fright", "chain", "smite", "daggers", "draw", "burst", "leap", "pierce", "last_instant"]
## Seconds a new hero has stood where they were set down (hint_walk).
var _stood := 0


func _init(of: Hud) -> void:
	hud = of


## A first-time hint: one short line on the battle log's place
## (a big box over the view is what Tom can't stand, and two boxes
## at once still less), saying what something is, once per player
## (GameSettings.hints_seen, `key` when one hint has many, a skill each) and
## never with hints off. It waits its turn among the log's lines and behind
## the plate (Messages.hint_line), and never comes over a boss's entrance or
## a title card (hints_wait); and only while what it is about is there
## (hint_there), seen once it has shown.
func hint(id: String, values := {}, key := "") -> void:
	var settings := GameState.settings
	var seen_id := key if key != "" else id
	if not settings.hints or seen_id in settings.hints_seen or hud.root == null:
		return
	if hud.world.messages.hint_up() == seen_id or _held_hints.any(func(held: Array) -> bool: return held[2] == seen_id):
		return
	# Half dead with a potion on them, no other hint goes before its key: a new
	# mage fell to three skeletons, the roll's line still up.
	var other := hud.world.messages.hint_up()
	if id == "heal" and other != "":
		hud.world.messages.drop_hint(other)
	if hints_wait():
		_held_hints.append([id, values, seen_id])
		return
	# Its moment gone (held past it): no hint, still unseen.
	if not hint_there(seen_id):
		return
	hud.world.messages.hint_line(seen_id, _hint_words.bind(id, values))


## A hint's words, put together each time its line is said (a
## skill's key, written as it was learned, was the old one once the skill
## moved on the Skills page before it closed): the player's keys as they
## are, and a value that is a Callable asked then. One that says "" (what it
## named is gone) leaves the hint with no words, and unsaid.
func _hint_words(id: String, values: Dictionary) -> String:
	if _hint_doc.is_empty() or _hint_generation != Text.generation:
		_hint_doc = Text.localize(JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/hints.json")))
		_hint_generation = Text.generation
	# A phone has no keys to name: the line for what it has on screen.
	var text := Controls.say(String(_hint_doc[id].get("touch", _hint_doc[id]["text"]) if Touch.enabled() else _hint_doc[id]["text"]))
	for name: String in values:
		if not "{%s}" % name in text:
			continue
		var value: Variant = values[name]
		var said := str((value as Callable).call() if value is Callable else value)
		if said == "":
			return ""
		text = text.replace("{%s}" % name, said)
	return text


## A skill learned (GameState.skill_learned): the key it is on when its hint
## shows, not when it was learned, or the Skills page's way to put
## it on one when every key was taken.
func skill_learned(entry: Dictionary, key: int) -> void:
	var id := String(entry["id"])
	var slot := func() -> String:
		var at := GameState.hero.skill_dock.find(id)
		return Controls.say("{key:skill_%d}" % (at + 1)) if at >= 0 else ""
	hint("skill" if key > 0 else "skill_full", {"skill": entry["name"], "slot": slot}, "skill:" + id)


## The hint of the weapon's rhythm, then the last-instant roll's:
## each on a fight after the one before was read, once the Night of Ash
## (which teaches the roll) is over.
func hint_craft() -> void:
	var seen := GameState.settings.hints_seen
	if GameState.progression.prologue != Prologue.DONE or "dodge" not in seen:
		return
	var rhythm := String(HeroRules.craft(GameState.hero, GameState.pack).get("hint", "last_instant"))
	hint(rhythm if rhythm not in seen else "last_instant")


## How to walk, told only to a new hero who still stands, WALK_AFTER seconds
## in, where the first night set them down.
func hint_walk() -> void:
	if GameState.progression.prologue != Prologue.SCAVENGER:
		return
	if not hint_there("walk"):
		hint_learnt("walk")
		return
	_stood += 1
	if _stood == WALK_AFTER:
		hint("walk")


## The first find better than what the hero wears: it lay in the pack unseen.
func hint_wear() -> void:
	if hint_there("wear"):
		hint("wear")
	elif hud.world.messages.hint_up() == "wear":
		hint_learnt("wear")


## The boards on the square, explained the first time the hero walks up.
func hint_boards() -> void:
	if hud.world.map.id != "town" or GameState.progression.prologue != Prologue.DONE:
		return
	var cell := Vector2(hud.world.player_cell)
	if cell.distance_to(Vector2(Town.project_board())) <= 3.0:
		hint("board")
	if cell.distance_to(Vector2(Town.bounty_board())) <= 2.0 \
			and not Hunts.notices(GameState.questing.board_floors(), GameState.progression.hunted).is_empty():
		hint("bounty")
	# The post box past it, once it stands.
	if cell.distance_to(Vector2(Post.box_cell())) <= 2.0 and GameState.posting.is_open():
		hint("post")


## What a hint teaches, done before it was said (the journal's
## came up after the journal had been opened): seen, and gone from the log
## and from those held back.
func hint_learnt(seen_id: String) -> void:
	var settings := GameState.settings
	if not settings.hints:
		return
	if seen_id not in settings.hints_seen:
		settings.hints_seen.append(seen_id)
		settings.save_file()
	_held_hints = _held_hints.filter(func(held: Array) -> bool: return held[2] != seen_id)
	hud.world.messages.drop_hint(seen_id)


## A hint held back shows once nothing holds it.
func next_hint() -> void:
	if not _held_hints.is_empty() and not hints_wait():
		var held: Array = _held_hints.pop_front()
		hint(held[0], held[1], held[2])


## Whether a first-time hint waits its turn (the dodge's card
## opened over L'Appelle-Marée's bar, his name and his first words): while
## another is up or a title card is (a place's name, a boss's fall), and
## while a boss makes its entrance - the BOSS_HINT_S after it sees the hero,
## as long as it hunts them. Once it falls, the hero gets away or the fight
## has gone on a while, the hint shows, if its moment lasts (hint_there).
func hints_wait() -> bool:
	if hud.world.messages.hint_up() != "" or hud.cards.card_up() or hud.world.messages.chasing():
		return true
	return hud.world.foes.boss_hunting() != null and GameClock.played() - hud.world.foes.boss_noticed_at < BOSS_HINT_S


## Whether what a first-time hint is about is there, by the id it's seen by
## (the roll's tip came up after the hounds were dead, the board's
## in the town hall): a foe for the roll, the board in sight for the board.
## A hint shows while it is, or not at all, left unseen for the next time.
func hint_there(seen_id: String) -> bool:
	if seen_id in OF_A_FIGHT:
		# How to strike harder, but never while the one no blow counts on
		# hunts the hero: it sent them back to striking the Seam Warden.
		var great := hud.world.foes.boss_hunting() as Enemy
		return hud.world.foes.about() and (seen_id in ["dodge", "fright"] or great == null or not great.named.has("runs"))
	match seen_id:
		"walk":
			var start := Prologue.start()
			return GameState.progression.prologue == Prologue.SCAVENGER and hud.world.player_cell == Vector2i(start["x"], start["y"])
		"forget":
			# On the Night of Ash Hessa isn't at the shrine yet.
			return GameState.progression.prologue == Prologue.DONE
		"board":
			return _in_sight(Town.project_board())
		"bounty":
			return _in_sight(Town.bounty_board())
		"post":
			return _in_sight(Post.box_cell())
		"wear":
			return GameState.progression.prologue == Prologue.DONE and not GameState.trade.better_waiting().is_empty()
		"ride":
			return hud.world.player.aloft
		"horse":
			return Horseback.lent(GameState) and Horseback.goes(hud.world.map.id) and hud.world.player.mount == null
		"way_back":
			return hud.world.map.id in ["town", "town_inn"]
		"tide":
			return Depths.idea(hud.world.map.id).get("kind", "") == "tide"
		"house":
			return RoomArt.at_home(hud.world.map.id)
		"cart":
			return hud.world.map.grid.values().has(MineCarts.CART)
		"heal":
			return GameState.hero.hp > 0 and GameState.hero.hp * 2 < int(GameState.hero.stats["maxHp"]) and GameState.upkeep.potions_left() > 0
		"lantern":
			# Bought while it waited (or at home in the barrel), the dawn come, or under
			# the ground;
			# only once the lamps are lit (the evening's rose passes
			# LANTERN_DARK half an hour before them, and it said "Dark out?" in
			# daylight); and never on a story night (over the Night of Bells'
			# « Light the five lanterns » it pointed another way, as on the Ash);
			# nor at sea, a day's sail from Odo and over the isles' own nights, nor in
			# the boat coming home, who has a lamp of her own.
			var story := GameState.progression
			return not Lights.owned(GameState.pack, GameState.settlement.house) and hud.world.map.id != Offing.MAP and not Boat.under_way() and hud.world.lights.dark > Lights.LANTERN_DARK and DayNight.is_night(GameState.world.steps) and Lights.under_sky(hud.world.map) \
				and story.prologue == Prologue.DONE and story.bells == Bells.NONE
	return true


## A cell of the square on the screen, the hero in town.
func _in_sight(cell: Vector2i) -> bool:
	return hud.world.map.id == "town" and hud.world.camera_rig.in_view(MapView.center(cell))


## The hint waiting its turn, by the id it's seen by, or "" (the harness's
## `hint`).
func hint_held() -> String:
	return String(_held_hints[0][2]) if not _held_hints.is_empty() else ""
