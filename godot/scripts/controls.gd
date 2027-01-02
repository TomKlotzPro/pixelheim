class_name Controls
## areas: screen
## The keys (src/app/settings.ts bindings, grown for real-time play): every
## action has one primary key the options screen can rebind, plus fixed
## alternates that always work (arrows, Enter, Space, Tab) and gamepad
## buttons. Bindings live in GameSettings, outside the save.

## Rebindable actions, in the options screen's order: action -> [label, default key].
const BINDABLE := {
	"move_up": ["Move up", KEY_W],
	"move_down": ["Move down", KEY_S],
	"move_left": ["Move left", KEY_A],
	"move_right": ["Move right", KEY_D],
	"attack": ["Attack", KEY_J],
	"dodge": ["Dodge roll", KEY_SHIFT],
	"heal": ["Potion 1", KEY_H],
	"quick_2": ["Potion 2", KEY_G],
	"quick_3": ["Potion 3", KEY_N],
	"interact": ["Talk / interact", KEY_E],
	"whistle": ["Your horse", KEY_F],
	"inventory": ["Pack", KEY_I],
	"map": ["World map", KEY_M],
	"journal": ["Journal", KEY_Q],
	"stats": ["Stats", KEY_C],
	"skills": ["Skills", KEY_K],
	"animal": ["Your animal", KEY_V],
	"codex": ["Codex", KEY_B],
	"photo": ["Postcard", KEY_P],
}
## Keys that always work beside the primary one.
const ALTERNATES := {
	"move_up": [KEY_UP], "move_down": [KEY_DOWN], "move_left": [KEY_LEFT], "move_right": [KEY_RIGHT],
	"attack": [KEY_SPACE], "interact": [KEY_ENTER], "map": [KEY_TAB], "dodge": [KEY_L],
	"drop": [KEY_X], "drop_all": [KEY_Z], "menu": [KEY_ESCAPE],
}
## The three quick slots' keys, in their order: the heal key is the first's.
const QUICK: Array[String] = ["heal", "quick_2", "quick_3"]
## Skills by their place in the hero's list: the number row, fixed.
const SKILL_KEYS := [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6]
## InputMap's "any device" (Godot's InputMap::ALL_DEVICES).
const ALL_DEVICES := -1
## The pad (PIX-215): A answers and confirms, B only goes back (Godot's
## ui_cancel), X swings, Y opens the pack, RB rolls, LB the first skill,
## Back the dock's menu (the other screens, skills 4-6), Start the pause
## menu; the D-pad walks like the stick. The right stick's click drinks a
## potion (PIX-694): of the buttons left it is the one no hand has a use for
## yet (B only ever goes back, so one press too many out of a menu would
## drink one), and it is hard to press by accident. The left stick's click,
## the last one free, is the second quick slot's; the third is in the dock's
## menu.
const PAD_BUTTONS := {
	"interact": JOY_BUTTON_A, "attack": JOY_BUTTON_X, "inventory": JOY_BUTTON_Y, "menu": JOY_BUTTON_START,
	"dodge": JOY_BUTTON_RIGHT_SHOULDER, "skill_1": JOY_BUTTON_LEFT_SHOULDER, "dock_menu": JOY_BUTTON_BACK,
	"heal": JOY_BUTTON_RIGHT_STICK, "quick_2": JOY_BUTTON_LEFT_STICK, "whistle": JOY_BUTTON_B,
	"move_up": JOY_BUTTON_DPAD_UP, "move_down": JOY_BUTTON_DPAD_DOWN,
	"move_left": JOY_BUTTON_DPAD_LEFT, "move_right": JOY_BUTTON_DPAD_RIGHT,
}
## The triggers, pulled: skills 2 and 3.
const PAD_TRIGGERS := {"skill_2": JOY_AXIS_TRIGGER_LEFT, "skill_3": JOY_AXIS_TRIGGER_RIGHT}
## What a keycap reads for an action while the player plays by pad.
const PAD_NAMES := {
	"interact": "A", "attack": "X", "inventory": "Y", "menu": "Start", "dodge": "RB",
	"heal": "R3", "quick_2": "L3", "quick_3": "Back", "skill_1": "LB", "skill_2": "LT", "skill_3": "RT", "dock_menu": "Back", "whistle": "B",
	"move_up": "↑", "move_down": "↓", "move_left": "←", "move_right": "→",
	"map": "Back", "journal": "Back", "stats": "Back", "skills": "Back", "animal": "Back", "codex": "Back", "photo": "Back",
	"skill_4": "Back", "skill_5": "Back", "skill_6": "Back",
	"page_up": "R↑", "page_down": "R↓",
}
## A card that runs long pages by these (PIX-487): Page Up and Page Down by
## their key codes (fixed, as a footer names them), and on a pad the right
## stick pushed up or down, one page a push. The one rule on every screen:
## the shoulders are the fight's (the roll, the first skill) and the left
## stick and the D-pad are the rows' and the tabs'.
const PAGE_KEYS := {"page_up": KEY_PAGEUP, "page_down": KEY_PAGEDOWN}
const PAD_PAGE_AXIS := JOY_AXIS_RIGHT_Y
## How far the stick is pushed before it pages (as note_device counts a hand),
## and how far back it comes before that push is over: lower, so a slow push
## trembling about the first turns one page, not two.
const PAD_PUSH := 0.5
const PAD_LET_GO := 0.3
## Which way the right stick is held: a page a push, not a page an event.
## `note_device` sees it let go wherever the game is, so a push held as a
## screen closed and let go in the world isn't still held at the next one.
static var _page_held := 0
## Keys named outright in footers, as the pad has them.
const PAD_FOR_KEYS := {"Esc": "B", "Enter": "A"}
## The keys with a word for a name, said in the player's language (PIX-571:
## French read « Shift », « Esc » and « Enter » for Maj, Échap and Entrée).
## Every name a screen shows comes through `key_label` or `shown`, so here
## is the one place. The page keys too (PIX-590: « Pg préc », « Pg suiv »).
const NAMED := ["Shift", "Esc", "Enter", "Space", "PgUp", "PgDn"]
## Whether the last thing the player touched was a pad (PIX-215): keycaps
## then show its buttons.
static var pad := false
const PAD_STICK := {
	"move_up": [JOY_AXIS_LEFT_Y, -1.0], "move_down": [JOY_AXIS_LEFT_Y, 1.0],
	"move_left": [JOY_AXIS_LEFT_X, -1.0], "move_right": [JOY_AXIS_LEFT_X, 1.0],
}


## The key an action answers to first: the player's choice or the default,
## or, once another action was given that default before this one was in the
## game (PIX-694: the map on H), the key that one left, as in a swap.
static func key_for(action: String, bindings: Dictionary) -> int:
	var key := int(bindings.get(action, BINDABLE[action][1]))
	if bindings.has(action):
		return key
	for _step in BINDABLE.size():
		var holder: Variant = bindings.find_key(key)
		if holder == null or not BINDABLE.has(holder):
			break
		key = BINDABLE[holder][1]
	return key


## The action holding `key` that a rebinding of `action` would swap with (it
## takes `action`'s old key), "" when no other holds it (PIX-434: Options name it).
static func taken_from(bindings: Dictionary, action: String, key: int) -> String:
	for other: String in BINDABLE:
		if other != action and key_for(other, bindings) == key:
			return other
	return ""


## Binds `key` to `action`; an action already holding that key takes the
## old key in exchange, so no two actions ever share one.
static func rebind(bindings: Dictionary, action: String, key: int) -> Dictionary:
	var next := bindings.duplicate()
	var old := key_for(action, bindings)
	for other: String in BINDABLE:
		if other != action and key_for(other, bindings) == key:
			next[other] = old
	next[action] = key
	return next


## The keys a screen takes for an action of its own, by name (PIX-569):
## [its key, the bindable actions that screen takes too]. A footer names
## one as "{key:sort}". Talk / interact bound to R took the pack's sort,
## which had no other key.
const PACK_ACTIONS := ["move_up", "move_down", "move_left", "move_right", "interact", "inventory", "heal", "quick_2", "quick_3"]
const SKILLS_ACTIONS := ["move_up", "move_down", "move_left", "move_right", "interact", "skills"]
const SAVES_ACTIONS := ["move_up", "move_down", "interact"]
## The captain's register opens in the field (GarrisonPosts), where every
## bindable key is in use.
const FIELD_ACTIONS := ["move_up", "move_down", "move_left", "move_right", "attack", "dodge", "heal", "quick_2", "quick_3", "interact", "inventory", "map",
	"journal", "stats", "skills", "animal", "codex", "photo", "whistle"]
const PHOTO_ACTIONS := ["move_up", "move_down", "move_left", "move_right", "interact", "photo"]
const CARD_ACTIONS := ["move_left", "move_right", "interact"]
const OWN := {
	"sort": [KEY_R, PACK_ACTIONS], "forget": [KEY_F, SKILLS_ACTIONS],
	"duplicate": [KEY_D, SAVES_ACTIONS], "restore": [KEY_R, SAVES_ACTIONS],
	"copy": [KEY_C, SAVES_ACTIONS], "paste": [KEY_V, SAVES_ACTIONS],
	"register": [KEY_R, FIELD_ACTIONS],
	"stand_back": [KEY_R, PHOTO_ACTIONS], "step_out": [KEY_H, PHOTO_ACTIONS], "write": [KEY_T, CARD_ACTIONS],
}


## The key a screen's own action answers to: its own, or, once one of the
## screen's bindable actions has taken that, the key that action left (its
## default), as a taken key swaps between two actions (`rebind`). Followed
## on while that one is taken too: it ends on a key the screen has free,
## since no own key is a default of the actions beside it (test_controls).
static func own_key(name: String, bindings: Variant = null) -> int:
	var bound: Dictionary = bindings if bindings is Dictionary else GameState.settings.bindings
	var key: int = OWN[name][0]
	var beside: Array = OWN[name][1]
	for _step in beside.size():
		var holders := beside.filter(func(action: String) -> bool: return key_for(action, bound) == key)
		if holders.is_empty():
			break
		key = BINDABLE[holders[0]][1]
	return key


## Whether `event` presses a screen's own key (OWN).
static func own_pressed(event: InputEvent, name: String) -> bool:
	var key := event as InputEventKey
	return key != null and key.pressed and not key.echo and key.physical_keycode == own_key(name)


## The screens' own keys a rebind moved, each a sentence for Options' swap
## line (PIX-569, as it names a swap, PIX-434): only that screen's footer
## said its sort had gone to E.
static func own_moves(before: Dictionary, after: Dictionary) -> PackedStringArray:
	var said := {
		"sort": Text.t("The pack's sort moves to %s."), "forget": Text.t("The Skills' forget moves to %s."),
		"duplicate": Text.t("The Saves' duplicate moves to %s."), "restore": Text.t("The Saves' bring back moves to %s."),
		"copy": Text.t("The Saves' copy moves to %s."), "paste": Text.t("The Saves' paste moves to %s."),
		"register": Text.t("The captain's register moves to %s."),
		"stand_back": Text.t("The postcard's near and far moves to %s."), "step_out": Text.t("The postcard's hero in or out moves to %s."),
		"write": Text.t("The postcard's writing moves to %s."),
	}
	var out: PackedStringArray = []
	for name: String in OWN:
		var key := own_key(name, after)
		if key != own_key(name, before):
			out.append(said[name] % key_label(key))
	return out


## What the player's own keyboard calls each physical key (PIX-201): an
## AZERTY board's "Z" where a QWERTY board has "W". Learned from the keys
## pressed (a browser may not say), else asked of the system.
static var learned := {}


static func learn(event: InputEventKey) -> void:
	if event.physical_keycode != KEY_NONE and event.key_label != KEY_NONE:
		learned[event.physical_keycode] = event.key_label


## The board's letters as a browser that knows them tells the page
## (shell.html: Chrome and Edge), {"KeyW": "z"}: a French board read W A S D
## until its keys were pressed.
static func learn_board(letters: Dictionary) -> void:
	for code: String in letters:
		var letter := String(letters[code]).to_upper()
		# A letter key's code alone is four long.
		if code.length() == 4 and letter.length() == 1:
			learned.get_or_add(code.unicode_at(3), letter.unicode_at(0))


## Notes which hands are on the game (PIX-215): a key or a click, or a pad's
## button or a firm push of its stick.
static func note_device(event: InputEvent) -> void:
	if event is InputEventKey or event is InputEventMouseButton:
		pad = false
	elif event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > 0.5):
		pad = true
	var push := event as InputEventJoypadMotion
	if push != null and push.axis == PAD_PAGE_AXIS and absf(push.axis_value) < PAD_LET_GO:
		_page_held = 0


## The pages `event` turns a card that runs long: 1 on, -1 back, 0 when it
## isn't a paging key or the right stick's push (PIX-487).
static func paged(event: InputEvent) -> int:
	var key := event as InputEventKey
	if key != null:
		return (int(key.keycode == KEY_PAGEDOWN) - int(key.keycode == KEY_PAGEUP)) if key.pressed else 0
	var push := event as InputEventJoypadMotion
	if push == null or push.axis != PAD_PAGE_AXIS:
		return 0
	var far := absf(push.axis_value)
	var way := int(signf(push.axis_value))
	if far < PAD_LET_GO or (far <= PAD_PUSH and way != _page_held):
		_page_held = 0
		return 0
	if way == _page_held or far <= PAD_PUSH:
		return 0
	_page_held = way
	return way


## A physical key's name for the screen, on the player's layout ("W", "Space",
## "Esc"): short where a cap is small (Keycap.SHORT).
static func key_label(key: int) -> String:
	# The number row reads as its digits on every board: an AZERTY's 1 key
	# types "&" unshifted, but the cap and the dock say 1.
	if key >= KEY_0 and key <= KEY_9:
		return char(key)
	var shown: int = learned.get(key, KEY_NONE)
	# The web's display server has no layouts to ask (it warns on every call):
	# the keys a player pressed (learned), else the key's own name.
	if shown == KEY_NONE and DisplayServer.get_name() not in ["headless", "web"]:
		shown = DisplayServer.keyboard_get_label_from_physical(key)
	if shown == KEY_NONE:
		shown = key
	var name := OS.get_keycode_string(shown)
	return named(String(Keycap.SHORT.get(name, name)))


## A key's name in the player's language: a named key's word, a letter as it is.
static func named(name: String) -> String:
	return Text.t(name) if name in NAMED else name


## A key as the code names it ("{key:interact}", or a QWERTY letter for a
## screen's own physical key, "X"), as the player's keyboard shows it.
## Digits and named keys (Esc, Tab, Enter...) read the same everywhere.
static func shown(name: String) -> String:
	if name.begins_with("{key:"):
		return say(name)
	if pad and PAD_FOR_KEYS.has(name):
		return PAD_FOR_KEYS[name]
	if name.length() == 1 and name.to_upper() != name.to_lower():
		return key_label(OS.find_keycode_from_string(name.to_upper()))
	return named(name)


## What a key already does for good, in the player's words, "" if nothing
## (PIX-201): binding `action` onto it would make one key do two things.
## An action's own alternates are its own (Up for moving up).
const FIXED_NAMES := {"drop": "Drop", "drop_all": "Drop all", "menu": "Menu"}


static func fixed_use(key: int, action := "") -> String:
	if key == KEY_ESCAPE:
		return Text.t("Menu")
	for other: String in ALTERNATES:
		if other != action and key in ALTERNATES[other]:
			return Text.t(String(BINDABLE[other][0]) if BINDABLE.has(other) else String(FIXED_NAMES.get(other, other)))
	if key in SKILL_KEYS:
		return Text.t("skill %d") % (SKILL_KEYS.find(key) + 1)
	return ""


## Text that names keys by action (PIX-194): "{key:interact} to help" reads
## "E to help", or whatever the player bound, so no line names a key the
## player has moved. `bindings` defaults to the player's.
static func say(text: String, bindings: Variant = null) -> String:
	if not "{key:" in text:
		return text
	var bound: Dictionary = bindings if bindings is Dictionary else GameState.settings.bindings
	var out := text
	for found in RegEx.create_from_string("\\{key:([a-z_0-9]+)\\}").search_all(text):
		var action := found.get_string(1)
		if pad and PAD_NAMES.has(action):
			out = out.replace(found.get_string(), PAD_NAMES[action])
		elif BINDABLE.has(action):
			out = out.replace(found.get_string(), key_label(key_for(action, bound)))
		elif OWN.has(action):
			out = out.replace(found.get_string(), key_label(own_key(action, bound)))
		elif PAGE_KEYS.has(action):
			out = out.replace(found.get_string(), key_label(PAGE_KEYS[action]))
		elif action.begins_with("skill_") and int(action.substr(6)) in range(1, SKILL_KEYS.size() + 1):
			out = out.replace(found.get_string(), key_label(SKILL_KEYS[int(action.substr(6)) - 1]))
	return out


## The key a footer's name stands for (as `shown` reads it); KEY_NONE for one
## that names no single key ("1-6").
static func code_of(name: String) -> int:
	if not name.begins_with("{key:"):
		return OS.find_keycode_from_string(Keycap.long_name(name))
	var action := name.trim_prefix("{key:").trim_suffix("}")
	if BINDABLE.has(action):
		return key_for(action, GameState.settings.bindings)
	return own_key(action) if OWN.has(action) else int(PAGE_KEYS.get(action, KEY_NONE))


## `key` pressed and let go, as a hand would: what a click on its cap does.
static func press(key: int) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = key as Key
		event.keycode = learned.get(key, key)
		event.pressed = down
		Input.parse_input_event(event)


## The key that puts a thing of the pack in quick slot `slot`, as `say` reads
## it: the slot's own, or on a pad, where the third has none, the shoulder and
## the triggers its first three skills are on.
static func puts(slot: int) -> String:
	return "{key:skill_%d}" % (slot + 1) if pad else "{key:%s}" % QUICK[slot]


## Rebuilds the InputMap from scratch: primaries, alternates, the pad.
static func apply(bindings: Dictionary) -> void:
	var actions := {}
	for action: String in BINDABLE:
		actions[action] = true
	for action: String in ALTERNATES:
		actions[action] = true
	for index in SKILL_KEYS.size():
		actions["skill_%d" % (index + 1)] = true
	for action: String in PAD_BUTTONS:
		actions[action] = true
	for action: String in actions:
		if InputMap.has_action(action):
			InputMap.action_erase_events(action)
		else:
			InputMap.add_action(action)
		var keys: Array = ALTERNATES.get(action, []).duplicate()
		if action.begins_with("skill_"):
			keys = [SKILL_KEYS[int(action.substr(6)) - 1]]
		if BINDABLE.has(action):
			keys.push_front(key_for(action, bindings))
		# Every binding answers any keyboard or pad (device -1), not only the
		# first one plugged in.
		for key: int in keys:
			var event := InputEventKey.new()
			event.physical_keycode = key
			event.device = ALL_DEVICES
			InputMap.action_add_event(action, event)
		if PAD_BUTTONS.has(action):
			var button := InputEventJoypadButton.new()
			button.button_index = PAD_BUTTONS[action]
			button.device = ALL_DEVICES
			InputMap.action_add_event(action, button)
		if PAD_TRIGGERS.has(action):
			var pull := InputEventJoypadMotion.new()
			pull.axis = PAD_TRIGGERS[action]
			pull.axis_value = 1.0
			pull.device = ALL_DEVICES
			InputMap.action_add_event(action, pull)
		if PAD_STICK.has(action):
			var motion := InputEventJoypadMotion.new()
			motion.axis = PAD_STICK[action][0]
			motion.axis_value = PAD_STICK[action][1]
			motion.device = ALL_DEVICES
			InputMap.action_add_event(action, motion)

	# The pad's A and B in Godot's own confirm and back (PIX-215): screens
	# close on ui_cancel, so B goes back everywhere.
	for pair: Array in [["ui_accept", JOY_BUTTON_A], ["ui_cancel", JOY_BUTTON_B]]:
		var has := InputMap.action_get_events(pair[0]).any(func(event: InputEvent) -> bool: return event is InputEventJoypadButton and event.button_index == pair[1])
		if not has:
			var button := InputEventJoypadButton.new()
			button.button_index = pair[1]
			button.device = ALL_DEVICES
			InputMap.action_add_event(pair[0], button)