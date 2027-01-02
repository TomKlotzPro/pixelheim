class_name Messages
extends Node
## areas: combat story
## What the world tells the hero in words (Solid Ground, PIX-260: moved out
## of world.gd as it was): the message plate over the objective, where a
## quest taken or done, a level gained and the like wait their turn and hold
## long enough to read (PIX-194, PIX-211); and the battle log, a line at a
## time bottom-left, fading (PIX-343). The HUD calls build_log and build_plate
## where these always stood among its pieces; world.gd calls update() each
## frame.

var world: World
## The battle log's lines (bottom-left, over the dock).
var log_box: VBoxContainer
## The message's plate and its tag (PIX-194): "Quest accepted", "Level up"...
var message_box: PanelContainer
var message_tag: Label
var message_label: Label
var message_fade: Tween
## How many lines the battle log shows at once (PIX-343: one, the rest wait
## their turn, TextBudget; four at once read as a wall of text), and the
## widest one runs before it wraps (French runs longer: a boss's words went
## off the screen). Each stays as long as it takes to read
## (UiStyle.reading_seconds).
const LOG_LINES := 1
const LOG_WIDTH := 700.0
## Where it begins, clear of the hero's medallion.
const LOG_LEFT := 134.0
## A line of the moment (log_now: an ailment landed) shows within this long
## or not at all (PIX-476: poison's line came up 3 s on, its orc dead); or
## NOW_MARGIN_S after the line of the log it landed behind has been read (a
## boss's roar, a named foe's « seen » line hold 2.5 s at least: every
## ailment behind one was dropped unshown).
const NOW_S := 2.0
const NOW_MARGIN_S := 0.5
## The roll's hint, cut short by a line of the fight, has been read once it
## stood this long; cut sooner, it comes back after the line (PIX-476). Any
## other hint always comes back, for its full time (PIX-433).
const HINT_READ_S := 1.5
## A first-time hint shows once: this long at least, or a short one is gone
## before it is read (PIX-433: the log's own floor of 2.5 s was too short
## for something shown once). Not the roll's, said as a fight starts
## (PIX-476): it reads as long as any line.
const HINT_SECONDS := 5.0
## The first-time hints of use at once (_first): a dungeon's own ways as the hero
## comes in, the potion's key as they stand half dead.
const AT_ONCE := ["tide", "cart", "heal"]
## Tags a message may open with, set on the ribbon at its head.
const MESSAGE_TAGS := ["Quest accepted", "Quest complete", "Level up", "Mastery", "Story told"]
## A plain message gives way to the next after this long; a tagged one
## (a quest, a level) is always read to its end (PIX-211).
const PLAIN_MESSAGE_S := 1.2
## How long a message holds the plate: its reading time at a reader's pace,
## PLATE_MOST_S at most (PIX-571: at the log's 15 letters a second, 12 s at
## most, the banker's two lines and a level's stood 7 to 8 s, long after
## their moment). The plate is two lines at most (PIX-471), read in that.
const PLATE_PACE := 22.0
const PLATE_LEAST_S := 2.0
const PLATE_MOST_S := 4.5
## The widest a message's words run before they wrap.
const MESSAGE_WIDTH := 860.0
## Lines the battle log has shown on this visit (the harness reports it: a
## kill's XP and gold float over the foe and add none, PIX-245).
var logged := 0
## The log's lines and the plate's messages, showing and waiting their turn
## (PIX-334): the log one at a time (PIX-343), the plate one.
var _log := TextBudget.new(LOG_LINES)
var _plate := TextBudget.new(1)


## The battle log, among the HUD's pieces where it always stood.
func build_log(hud: CanvasLayer) -> void:
	log_box = VBoxContainer.new()
	log_box.add_theme_constant_override("separation", 3)
	log_box.position = Vector2(LOG_LEFT, 506)
	log_box.custom_minimum_size = Vector2(700, 0)
	log_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(log_box)
	# Gone while a conversation or screen holds the world (PIX-484: the
	# journal's hint stayed half hidden behind Vex's words, only "Press Q"
	# sticking out); update() shows it again once the world runs. The
	# plate too (PIX-614: with Large reading text « Quest accepted » stood
	# out over Bram's talk, cut by it).
	if world != null:
		world.child_entered_tree.connect(func(node: Node) -> void:
			if node is Screen:
				log_box.visible = false
				if message_box != null:
					message_box.visible = false
			# The level's plate asks for these pages: opened, it is answered
			# (PIX-571: it stood on after the points were spent).
			if node is StatsScreen or node is SkillsScreen:
				_answered(Text.t("Level up")))


## The message's plate, among the HUD's pieces where it always stood.
func build_plate(hud: CanvasLayer) -> void:
	# A message stands on a strip as the objective's does, its tag on the ribbon
	# (PIX-194).
	message_tag = UiStyle.plate_tag("")
	message_label = UiStyle.plate_text("")
	message_box = UiStyle.told(message_tag, message_label)
	message_box.modulate.a = 0.0
	message_box.resized.connect(func() -> void: message_box.position.x = roundf((1280 - message_box.size.x) / 2.0))
	hud.add_child(message_box)


## Words and plates cleared away at once (the look book, between shots).
func clear() -> void:
	Layout.clear(log_box)
	_log = TextBudget.new(LOG_LINES)
	_plate = TextBudget.new(1)
	_shown = {}
	_message_now = ""
	if message_fade != null:
		message_fade.kill()
	message_box.modulate.a = 0.0


## A line of the fight (PIX-633, PIX-634): a named foe's « seen » line, a
## boss's roar, the gold a grudge paid back. It shows as it is said, never
## behind what was said before: an older line of the fight or of the moment
## gives it the place, a hint or any other line steps aside to come back
## after it (the Seam Warden's roar waited 10 s behind the floor's line and
## its « seen » line, its roof long fallen). A line of the moment landing
## after it waits it out (log_now). It is about the fight on this map: gone
## with the map, and once the hero falls (the Hollow King's words read on
## the village square, a grudge's gold-back line under the waking one).
## Said `along` the line of the fight before it, it waits that one out
## instead (PIX-650: the Hollow King's fall opens two stairs, and the one
## down waited 22 s behind the floor's name, his crown and the one up).
func log_fight(line: String, along := false) -> void:
	var entry := _log.add(line)
	entry["map"] = world.map.id
	entry["fight"] = true
	_roll_hint_after(entry)
	for other: Dictionary in _log.showing + _log.waiting:
		if is_same(other, entry) or (along and other.has("fight")):
			continue
		if other.has("fight") or other.has("at"):
			_drop(other)
		elif other.has("chip"):
			_step_aside([other])
	if entry.has("chip"):
		_say(entry)
	else:
		_ahead(entry, "fight" if along else "")
	update()


## A line of the moment (PIX-476: « Orc Raider is afflicted by burn! » first
## showed behind the roll's hint, its orc dead, and came back 10 s later):
## it shows as it lands, a first-time hint stepping aside for it and an
## older line of the moment giving it the place, and only while `holds`
## says its moment lasts (its foe alive) and within NOW_S of landing, or
## until the line it landed behind has been read; past that it is dropped,
## never shown late (_drop_past). Only the roll's hint, once read, is gone
## for good: any other shows once, so it comes back after the line with its
## full time (PIX-433: the potion's, cut by a stun's line, was never read).
func log_now(line: String, holds := Callable()) -> void:
	var entry := _log.add(line)
	var now := GameClock.seconds()
	entry["at"] = now
	entry["holds"] = holds
	# Whose moment it is, by id (PIX-503): a lambda keeps a bare pointer to
	# the node that made it, so once that foe is freed `holds` can't even be
	# asked whether it is valid (_drop_past).
	entry["owner"] = holds.get_object_id() if not holds.is_null() else 0
	entry["wait"] = NOW_S
	for other: Dictionary in _log.showing.duplicate():
		if is_same(other, entry):
			continue
		if other.has("hint") and (other["hint"] != "dodge" or now - float(other["since"]) < HINT_READ_S):
			_step_aside([other])
		elif other.has("hint") or other.has("at"):
			_drop(other)
		else:
			entry["wait"] = maxf(entry["wait"], float(other["ends"]) - now + NOW_MARGIN_S)
	if entry.has("chip"):
		_say(entry)
	else:
		# Never ahead of a line of the fight waiting out the plate (log_fight).
		_ahead(entry, "fight")
	update()


## `entry` to the head of the log's queue, behind only the lines there that
## carry `behind`.
func _ahead(entry: Dictionary, behind := "") -> void:
	_log.waiting.erase(entry)
	var at := 0
	while at < _log.waiting.size() and _log.waiting[at].has(behind):
		at += 1
	_log.waiting.insert(at, entry)


## `entry` is about the place the hero has just come to (its name, its tide's
## hint): ahead of all that was said before they came, the plate's message too,
## which comes back in full after it (the sea's warning waited 22 s behind a
## letter's thanks, the tide long crossed). _log_first holds the plate for it.
func _first(entry: Dictionary) -> void:
	if entry.has("chip"):
		return
	entry["first"] = true
	if _message_now != "":
		_put_back()
	for said in _plate.waiting:
		said["before"] = true
	_step_aside(_log.showing.filter(func(other: Dictionary) -> bool: return not other.has("first")))
	_ahead(entry, "first")


## Whether the plate waits for a line about the place: with nothing on it but
## what was said before the hero came.
func _log_first() -> bool:
	return (_plate.waiting.is_empty() or _plate.waiting[0].has("before")) \
			and (_log.showing + _log.waiting).any(func(line: Dictionary) -> bool: return line.has("first"))


## What is said since they came, an answer to E among it, goes ahead of what
## was said before (_first): the Hollow Captain's « hears the bell, not you »
## waited out his floor's name.
func _ahead_of_before(entry: Dictionary) -> void:
	entry.erase("before")
	for i in _plate.waiting.size():
		if is_same(_plate.waiting[i], entry):
			return
		if _plate.waiting[i].has("before"):
			_plate.waiting.erase(entry)
			_plate.waiting.insert(i, entry)
			return


## A line about the map the hero stands on (a dungeon floor's name): gone
## with the map, showing or waiting (PIX-571: « The Greyhold Cellars, floor
## 1 of 3 » read on over the keep's hall, the hero back up the stair).
## The map left's goes first: « floor 2 of 3 », of one shape with « floor 1
## of 3 », folded into its entry, still showing, and its plate kept the old
## words on floor 2 (PIX-639). `arrived`: said as they come in, before all
## that followed them there (_first); what they find there later cuts nothing
## off, an answer to E least of all.
func log_here(line: String, arrived := false) -> void:
	_drop_past()
	var entry := _log.add(line)
	entry["map"] = world.map.id
	if arrived:
		_first(entry)
	elif not entry.has("chip"):
		_ahead(entry, "first")
	update()


## A first-time hint as a line of the log (PIX-433), by the id it's seen
## by: one short line at a time, stepping aside for the plate and coming
## back in full (one box at a time), while its moment lasts (PIX-462:
## _drop_past). Seen once it shows, not before. It holds no line of the
## fight back (PIX-476: log_now, log_lines), and stays HINT_SECONDS at
## least, but the roll's, which reads as long as any line.
## Its `words` are asked again each time it is said (PIX-638, _say).
func hint_line(id: String, words: Callable) -> void:
	var entry := _log.add(words.call())
	entry["hint"] = id
	entry["words"] = words
	if id in AT_ONCE:
		_first(entry)
	update()


## A first-time hint gone from the log for good, showing or waiting
## (HudHints.hint_learnt).
func drop_hint(id: String) -> void:
	for entry: Dictionary in _log.showing + _log.waiting:
		if entry.get("hint", "") == id:
			_drop(entry)


## The hint on the log, showing or waiting its turn, by its id, or "".
func hint_up() -> String:
	for entry: Dictionary in _log.showing + _log.waiting:
		if entry.has("hint"):
			return entry["hint"]
	return ""


## The battle log: a line at a time, bottom-left, fading. Only what the
## world doesn't show comes here (PIX-245): story beats, quests, levels, the
## boss slayer's edge, a pack scattered; what's won floats up where it was
## won (WorldFx.show_gains). One at a time, the rest in their turn, the
## same line again folded into one (PIX-334: TextBudget); `later` lines (a
## kill's count, the Post) wait out a fight; `here` lines are about the map
## the hero stands on, as log_here's (PIX-608: a kill's « Mastery: Beasts
## Slayer I » waited out a fall and showed 41 s on, outside the town's wall).
func log_lines(lines: Array, later := false, here := false) -> void:
	for line: String in lines:
		# A level gained goes on the plate, not among the kills (PIX-211).
		if tag_of(line, [Text.t("Level up")]) != "":
			flash(line)
			continue
		var counted := _counted(line)
		if not counted.is_empty():
			_drop_counts(String(counted["name"]), TextBudget.shape_of(line))
		var entry := _log.add(line, later)
		if here:
			entry["map"] = world.map.id
		# What can be handed in goes before a mastery or a pack scattered.
		if not counted.is_empty() and Quests.is_ready(counted, GameState.progression.quests, GameState.pack.items):
			entry["ready"] = counted
			if not entry.has("chip"):
				_ahead(entry, "fight")
		if not later:
			_roll_hint_after(entry)
		# Folded into one already up: its new words, and its time again.
		if entry.has("chip"):
			_say(entry)
	update()


## The quest in hand whose count `line` says (Questing.progress_line), {} for
## any other line.
static func _counted(line: String) -> Dictionary:
	for id: String in GameState.progression.quests:
		var quest := Quests.by_id(id)
		if not quest.is_empty() and tag_of(line, [quest["name"]]) != "":
			return quest
	return {}


## What the log still says of the count of the quest called `named` in other
## words: « Hides: 1/2 » came up with both in the pack, the line that it was
## ready behind it.
func _drop_counts(named: String, shape: String) -> void:
	for line: Dictionary in _log.showing + _log.waiting:
		if line["shape"] != shape and tag_of(line["text"], [named]) != "":
			_drop(line)


## The roll's hint holds no line of the fight back (PIX-476: a named foe's
## « seen » line, said with it, waited 3 s behind it): read (HINT_READ_S),
## it goes; unread, it takes its turn after `line`.
func _roll_hint_after(line: Dictionary) -> void:
	for entry: Dictionary in _log.showing + _log.waiting:
		if entry.get("hint", "") != "dodge" or is_same(entry, line):
			continue
		var read := entry.has("chip") and GameClock.seconds() - float(entry["since"]) >= HINT_READ_S
		if entry.has("chip"):
			_step_aside([entry])
		_log.waiting.erase(entry)
		if not read:
			_log.waiting.append(entry)


## A line of the log on its own small plate, like the objective's (PIX-194),
## up as long as it takes to read; said again (folded), its words and its
## time anew.
func _say(entry: Dictionary) -> void:
	# A hint's words as they are now (PIX-638); none: what it named is gone.
	if entry.has("words"):
		entry["text"] = (entry["words"] as Callable).call()
		if entry["text"] == "":
			_drop(entry)
			return
	var chip: PanelContainer = entry.get("chip")
	if chip == null:
		# Counted once, though it may show again after the plate (_step_aside);
		# a first-time hint is no line of the fight's.
		if not entry.has("logged") and not entry.has("hint"):
			logged += 1
			entry["logged"] = true
		if entry.has("hint") and not entry["hint"] in GameState.settings.hints_seen:
			GameState.settings.hints_seen.append(entry["hint"])
			GameState.settings.save_file()
		entry["since"] = GameClock.seconds()
		# How many foes had fallen when the roll's tip was first said (_drop_past).
		if entry.get("hint", "") == "dodge" and not entry.has("fallen"):
			entry["fallen"] = _fallen()
		chip = PanelContainer.new()
		chip.add_theme_stylebox_override("panel", UiStyle.plate())
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chip.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		var words := UiStyle.label("", UiStyle.reading(12), UiStyle.INK)
		words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		chip.add_child(words)
		log_box.add_child(chip)
		entry["chip"] = chip
	var words: Label = chip.get_child(0)
	var text: String = entry["text"]
	# Things are counted, a sentence is only said anew (« Pack scattered: ... x3 »).
	if int(entry["count"]) > 1 and not text.ends_with("."):
		text = Text.t("%s x%d") % [text, int(entry["count"])]
	words.text = text
	# Wraps at LOG_WIDTH, never wider than it needs.
	var wide := UiStyle.body_font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, words.get_theme_font_size("font_size")).x
	words.custom_minimum_size.x = minf(ceilf(wide) + 2, LOG_WIDTH)
	chip.modulate.a = 1.0
	if chip.has_meta("fade") and (chip.get_meta("fade") as Tween).is_valid():
		(chip.get_meta("fade") as Tween).kill()
	var fade := chip.create_tween()
	var seconds := UiStyle.reading_seconds(text)
	if entry.has("hint") and entry["hint"] != "dodge":
		seconds = maxf(seconds, HINT_SECONDS)
	# When it leaves the log: a line of the moment behind it waits that long.
	entry["ends"] = GameClock.seconds() + seconds + 0.6
	fade.tween_interval(seconds)
	fade.tween_property(chip, "modulate:a", 0.0, 0.6)
	fade.tween_callback(func() -> void:
		_log.gone(entry)
		chip.queue_free()
		update()
	)
	chip.set_meta("fade", fade)


## Whether the words that can wait still do: a fight on, or only just over
## (Foes.CALM_S), or a title card up (PIX-378: a boss's fall ends the fight,
## and the level's plate came up under its Victory card, LEVEL UP rising
## over the hero already said it). No world (a test's): never.
func _fighting() -> bool:
	if world == null or world.foes == null:
		return false
	return world.foes.in_fight(Foes.CALM_S) or _card_up()


## Running after something, they read nothing (Player.chasing): it all waits.
func chasing() -> bool:
	return world != null and world.player != null and world.player.chasing != null


func _card_up() -> bool:
	return world != null and world.hud != null and world.hud.cards.card_up()


## The message's plate, shrunk round its words (a container only grows).
func fit() -> void:
	message_box.size = Vector2.ZERO
	message_box.reset_size()


## The message showing on the plate (its entry in _plate, PIX-334; the
## rest wait their turn there, PIX-211), its words, whether it carries a
## tag, and since when it shows.
var _shown := {}
var _message_now := ""
## The last question asked (ask), for drop_question.
var _question := ""
var _message_tagged := false
var _message_since := 0.0
## The Night of Ash's step as update() last saw it (_old_news).
var _step := Prologue.DONE


## Whether a message has the plate.
func up() -> bool:
	return _message_now != ""


## A message for the objective's plate (PIX-211): it waits behind the one
## showing instead of cutting it off. A quest's end and the level it brings
## go up one after the other; the same words twice are said once (two
## levels in one fight, once, at the higher: TextBudget.fold). A tagged one
## (a level, a quest) waits out a fight (PIX-334: the plate over the fight
## read « NIVEAU SUPÉRIEUR » as the pack's last fell). No words is no
## message (a chest whose loot floats up says nothing, PIX-245). A refusal
## says why while `holds` says it still stands, and goes, showing or
## waiting, once it doesn't (PIX-656: « Too heavy to carry » stood on over
## the chest it had refused, opened once the pack was lightened: the pack's
## screen held its time).
func flash(text: String, holds := Callable()) -> void:
	if text == "":
		return
	for part: String in split_messages(text, _tags()):
		if tag_of(part, [Text.t("Quest complete")]) != "":
			_quest_done(part)
		var entry := _plate.add(part, tag_of(part, _tags()) != "")
		_ahead_of_before(entry)
		if not holds.is_null():
			entry["holds"] = holds
			entry["owner"] = holds.get_object_id()
		# Folded into the one showing: its new words.
		if is_same(entry, _shown) and entry["text"] != _message_now:
			_show_message(entry["text"])
	update()


## A question E must answer again ("press E again", PIX-486): on the plate
## at once and for its whole reading time, ahead of what shows, which goes
## back to wait its turn in full. Queued behind "Quest accepted" after
## Sela's talk, the price showed after the E that paid it.
func ask(text: String) -> void:
	_question = text
	if text == _message_now:
		return
	if _message_now != "":
		_plate.gone(_shown)
		_plate.waiting.push_front(_shown)
	_step_aside()
	_shown = _plate.add(text)
	_plate.waiting.erase(_shown)
	_plate.showing.append(_shown)
	_show_message(_shown["text"])
	# Read to its end, as a tagged one is: nothing waiting cuts it short.
	_message_tagged = true


func _tags() -> Array:
	return MESSAGE_TAGS.map(func(known: String) -> String: return Text.t(known))


## A quest done: its "Quest accepted" leaves the plate at once, or never
## shows if it still waits (PIX-476: The Cheese Run's stayed 8 s after the
## cheese was handed over, « Quest complete » waiting behind it). Both
## start with the quest's name after their tag, the taken one's maybe with
## the journal's key after it (Quests.accepted). Its count's lines in the
## log start with its name too (Questing.progress_line), and go with it.
func _quest_done(done: String) -> void:
	var taken := Text.t("Quest accepted")
	var quest := _untagged(done, tag_of(done, _tags())).get_slice(".", 0)
	for entry: Dictionary in _plate.showing + _plate.waiting:
		var text: String = entry["text"]
		var named := _untagged(text, taken)
		if tag_of(text, [taken]) != "" and (named.begins_with(quest + ".") or named.begins_with(quest + " (")):
			_plate.waiting.erase(entry)
			if is_same(entry, _shown):
				_take_down()
	# And what the log still says of its count (PIX-608: « A First Brew:
	# ready to hand in to Alchemist Vex. », stepped aside for this plate,
	# came back after it, the brew handed in).
	_drop_counts(quest, "")


## A message's words without its tag and the colon after it.
static func _untagged(text: String, tag: String) -> String:
	return text.substr(tag.length()).lstrip(" \u202f:")


## A tagged message its reader has answered leaves the plate, or never
## shows if it still waits.
func _answered(tag: String) -> void:
	for entry: Dictionary in _plate.waiting.duplicate():
		if tag_of(entry["text"], [tag]) != "":
			_plate.waiting.erase(entry)
	if _message_now != "" and tag_of(_message_now, [tag]) != "":
		_take_down()


## Whether `text` only says what the Next line says (PIX-571: on
## the Night of Ash « Carry water from the well... » stood on the plate right
## over the same words after "Next"), the place it is in aside.
func _says_the_line(text: String) -> bool:
	return world != null and world.hud != null and world.hud.next.next_line().begins_with(text.trim_suffix("."))


## How long a message holds the plate (PLATE_PACE).
static func plate_seconds(text: String) -> float:
	return clampf(text.length() / PLATE_PACE, PLATE_LEAST_S, PLATE_MOST_S) * (1.5 if GameState.settings.large_text else 1.0)


## The plate's message gone at once, its room free.
func _take_down() -> void:
	_plate.gone(_shown)
	_shown = {}
	_message_now = ""
	message_fade.kill()
	message_box.modulate.a = 0.0


## A line that starts with a known tag begins a message of its own; any
## other line belongs to the message before it.
static func split_messages(text: String, tags: Array) -> Array[String]:
	var parts: Array[String] = []
	for line: String in text.split("\n"):
		if parts.is_empty() or tag_of(line, tags) != "":
			parts.append(line)
		else:
			parts[-1] += "\n" + line
	return parts


## The tag a message starts with ("Quest accepted: ..."), or "". In the
## player's language, French setting a narrow space before the colon.
static func tag_of(text: String, tags: Array) -> String:
	for said: String in tags:
		for colon: String in [": ", "\u202f: ", " : "]:
			if text.begins_with(said + colon):
				return said
	return ""


## The next message, once the one showing is done with: a tagged one when
## it has faded, a plain one after PLAIN_MESSAGE_S; and the log's lines
## waiting their turn. One box at a time (PIX-343, Tom's « trop d'infos
## qui pop d'un coup »): the plate goes first, the log's line stepping
## aside for it, and the log's next waits until the plate has faded.
func update() -> void:
	# Back only once no conversation or screen holds the world (PIX-484).
	var back := not log_box.visible and Screen.holds() == 0
	log_box.visible = Screen.holds() == 0
	message_box.visible = log_box.visible
	# A hint up behind the screen whose words have changed says them again
	# (PIX-638: Ignite moved to key 1 on the Skills page, its hint still
	# said 2).
	if back:
		for entry: Dictionary in _log.showing.duplicate():
			if entry.has("words") and (entry["words"] as Callable).call() != entry["text"]:
				_say(entry)
	_drop_past()
	_hold_hint_for_card()
	_old_news()
	if chasing():
		_step_aside()
		return
	var fighting := _fighting()
	if fighting:
		# What can wait and stands there as one starts waits it out: Wenna's
		# rope and the post box's word stood over a pack's first blows.
		_step_aside(_log.showing.filter(func(entry: Dictionary) -> bool: return entry["later"]))
	if _message_now != "" and not _message_tagged and GameClock.seconds() - _message_since >= PLAIN_MESSAGE_S:
		# A plain message gives way to whatever comes next.
		_plate.gone(_shown)
	# Never the Next line's own words, waiting or showing, nor a refusal
	# that no longer holds (flash).
	for said: Dictionary in _plate.waiting.duplicate():
		if _says_the_line(said["text"]) or not _holds(said):
			_plate.waiting.erase(said)
	if _message_now != "" and (_says_the_line(_message_now) or not _holds(_shown)):
		_take_down()
	var entry := {} if _log_first() else _plate.next(fighting)
	if not entry.is_empty():
		_step_aside()
		_shown = entry
		_show_message(entry["text"])
	if _message_now != "":
		return
	var line := _log.next(fighting)
	while not line.is_empty():
		_say(line)
		line = _log.next(fighting)


## The Night of Ash moved on a step: a plain message from before it is old
## news and fades out now, once it has had a plain one's time (PIX-537:
## « The hounds fall back to ash » stood on after Bram's talk, the pouch's
## line into the village and its hounds). One said with the step stays.
func _old_news() -> void:
	var step := GameState.progression.prologue
	if step == _step:
		return
	_step = step
	if _message_now != "" and not _message_tagged and GameClock.seconds() - _message_since >= PLAIN_MESSAGE_S:
		message_fade.kill()
		message_fade = create_tween()
		_fade_away()


## The plate fades out, and the next has its turn.
func _fade_away() -> void:
	message_fade.tween_property(message_box, "modulate:a", 0.0, 0.4)
	var shown := _shown
	message_fade.tween_callback(func() -> void:
		_plate.gone(shown)
		_message_now = ""
		update()
	)


## A boss's fall, its card up: what can wait and already shows on the plate
## (the level its spoils brought, said as it fell, a fight or not) goes back
## to wait its turn after the card, in full (PIX-378).
func make_way() -> void:
	if not _shown.is_empty() and _shown["later"]:
		_put_back()


## The plate's message goes back to wait its turn, in full.
func _put_back() -> void:
	var shown := _shown
	_take_down()
	_plate.waiting.push_front(shown)


## The question asked goes with the place it was asked in (PIX-689).
func drop_question() -> void:
	withdraw(_question)
	_question = ""


## Words the hero has just proved wrong leave the plate at once, or never
## show if they still wait (PIX-444: « No foe in reach for Shadowstep. »
## held on over the next cast, which struck).
func withdraw(text: String) -> void:
	for entry: Dictionary in _plate.waiting.duplicate():
		if entry["text"] == text:
			_plate.waiting.erase(entry)
	if text == "" or _message_now != text:
		return
	_take_down()
	update()


## A line whose moment has gone leaves the log, showing or waiting, never
## shown late. A first-time hint (PIX-462: the roll's came up after the
## hounds were dead, the board's in the town hall, back after its card): one
## never shown stays unseen, for the next time (HudHints.hint_there); no world (a
## test's): kept. A line about a map (log_here, `here`): once the hero is
## elsewhere; a line of the fight (log_fight) once they fall too, as the
## Night of Bells wakes them on the square it was fought on. A line of the
## moment (PIX-476, log_now): once what it is about is gone (its foe dead),
## or still waiting past its wait (NOW_S, or the line it landed behind:
## log_now) after it landed. A line that an errand is ready: once it isn't
## (Wren's hides spent on a roof at the board it waited behind).
func _drop_past() -> void:
	for entry: Dictionary in _log.showing + _log.waiting:
		var past := false
		if entry.has("hint"):
			past = world != null and world.hud != null and not world.hud.hints.hint_there(entry["hint"])
			# The roll's, cut short, came back over the slime it was about, dead.
			past = past or (not entry.has("chip") and entry.get("fallen", _fallen()) < _fallen())
			# A fight's that the fight never let show is for the next one, unseen:
			# behind « Not enough MP » the roll's came up over the Tidecaller's
			# empty hall, what he left and the way out waiting behind it.
			if entry["hint"] in HudHints.OF_A_FIGHT and not entry.has("since") and world != null and world.foes != null:
				if world.foes.in_fight(Foes.CALM_S):
					entry["fought"] = true
				else:
					past = past or entry.has("fought")
		elif entry.has("map"):
			past = world.map.id != entry["map"] or (entry.has("fight") and world.player != null and world.player.dead)
		elif entry.has("at"):
			past = not _holds(entry) \
				or (not entry.has("chip") and GameClock.seconds() - float(entry["at"]) > float(entry["wait"]))
		elif entry.has("ready"):
			past = not Quests.is_ready(entry["ready"], GameState.progression.quests, GameState.pack.items)
		if past:
			_drop(entry)


func _fallen() -> int:
	return world.foes.kills if world != null and world.foes != null else 0


## Whether a line of the moment's moment lasts, or a refusal still stands
## (flash): always for one without `holds`. Its foe freed without dying
## (a door, a fall, a pack sent home: PIX-503), it doesn't, and `holds` is
## let go untouched: asking a freed foe's lambda anything read freed memory.
func _holds(entry: Dictionary) -> bool:
	var owner_id := int(entry.get("owner", 0))
	if owner_id == 0:
		return true
	if not is_instance_id_valid(owner_id):
		entry["holds"] = Callable()
		entry["owner"] = 0
		return false
	var holds: Callable = entry["holds"]
	return holds.is_valid() and holds.call()


## A line of the log gone for good, showing or waiting.
func _drop(entry: Dictionary) -> void:
	var chip: Node = entry.get("chip")
	if is_instance_valid(chip):
		chip.queue_free()
	_log.gone(entry)
	_log.waiting.erase(entry)


## A title card up: a first-time hint's line waits it out, one box at a time
## (PIX-433; `later` is what waits while a card is up, _fighting), and one
## already up steps aside to come back in full.
func _hold_hint_for_card() -> void:
	var card := _card_up()
	for entry: Dictionary in _log.showing + _log.waiting:
		if entry.has("hint"):
			entry["later"] = card
			if card and entry.has("chip"):
				_step_aside([entry])


## The log's lines showing, or just those given, go back to the head of the
## queue, to show again in full once the plate or the card is done. One up for
## half its time has been read, and goes (but the roll's hint, _roll_hint_after):
## Wenna's rope was handed over anew after each talk in Saltmere, and in the Sea
## Cave, and « Dark out? » behind every door.
func _step_aside(entries := _log.showing.duplicate()) -> void:
	for entry: Dictionary in entries:
		var chip: Node = entry.get("chip")
		if is_instance_valid(chip) and entry.get("hint", "") != "dodge" \
				and (chip.get_meta("fade") as Tween).get_total_elapsed_time() >= (HINT_SECONDS if entry.has("hint") else UiStyle.reading_seconds(entry["text"])) / 2.0:
			_drop(entry)
			continue
		entry.erase("chip")
		if is_instance_valid(chip):
			chip.queue_free()
		_log.gone(entry)
		_log.waiting.push_front(entry)


## On a strip like the objective's (PIX-194): a known tag before its first colon
## ("Quest accepted: ...") is set on a ribbon, the rest wraps beside it. It holds
## long enough to read (plate_seconds).
func _show_message(text: String) -> void:
	_message_now = text
	_message_since = GameClock.seconds()
	var tag := tag_of(text, _tags())
	_message_tagged = tag != ""
	if tag != "":
		text = _untagged(text, tag)
		text = text[0].to_upper() + text.substr(1)
	message_tag.text = tag
	message_tag.visible = tag != ""
	# The first quest taken introduces the journal (PIX-202).
	if tag == Text.t("Quest accepted"):
		world.hud.hint("journal")
	# A quest done is a victory, heard (PIX-211); one taken, a yes (PIX-212).
	if tag == Text.t("Quest complete"):
		Sound.play("quest_done")
	elif tag == Text.t("Quest accepted"):
		Sound.play("quest_taken")
	# Wraps at a reading width, never wider than it needs.
	var width := Layout.even_width(message_label, text, MESSAGE_WIDTH - (message_tag.get_minimum_size().x if tag != "" else 0.0))
	# A wrapping label measures its height at the width it has: give it the
	# width first, then its words, and fit the plate round it.
	message_label.custom_minimum_size.x = width
	message_label.size = Vector2(width, 0)
	message_label.text = text
	fit()
	if message_fade != null:
		message_fade.kill()
	message_fade = create_tween()
	message_fade.tween_property(message_box, "modulate:a", 1.0, 0.15)
	message_fade.tween_interval(plate_seconds(text))
	_fade_away()
