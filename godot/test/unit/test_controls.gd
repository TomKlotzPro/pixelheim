extends GutTest
## Keys and device settings (src/app/settings.ts bindings, Options.tsx):
## one rebindable primary per action, fixed alternates, no shared keys.

const DIR := "user://test_controls"


func after_all() -> void:
	for file in DirAccess.get_files_at(DIR):
		DirAccess.remove_absolute("%s/%s" % [DIR, file])
	DirAccess.remove_absolute(DIR)
	Controls.apply({})


func test_defaults_until_the_player_rebinds() -> void:
	assert_eq(Controls.key_for("move_up", {}), KEY_W)
	assert_eq(Controls.key_for("move_up", {"move_up": KEY_Z}), KEY_Z)


func test_a_taken_key_swaps_rather_than_doubles() -> void:
	var bindings := Controls.rebind({}, "attack", KEY_E)
	assert_eq(Controls.key_for("attack", bindings), KEY_E)
	assert_eq(Controls.key_for("interact", bindings), KEY_J, "interact takes attack's old key")
	var again := Controls.rebind(bindings, "journal", KEY_L)
	assert_eq(Controls.key_for("journal", again), KEY_L)
	assert_eq(again.size(), 3, "a free key moves nobody else")


## PIX-694: a player with the map already on H, set before the heal key was.
func test_a_new_actions_default_gives_way_to_a_key_already_given() -> void:
	assert_eq(Controls.key_for("heal", {}), KEY_H)
	assert_eq(Controls.key_for("heal", {"map": KEY_H}), KEY_M, "the key the map left")
	assert_eq(Controls.key_for("heal", {"map": KEY_H, "journal": KEY_M}), KEY_Q, "and on, while that is taken")
	assert_eq(Controls.key_for("map", Controls.rebind({"map": KEY_H}, "heal", KEY_H)), KEY_M, "swapped back")


## No button or trigger of the pad does two things.
func test_each_pad_button_does_one_thing() -> void:
	var buttons := Controls.PAD_BUTTONS.values()
	for button: int in buttons:
		assert_eq(buttons.count(button), 1)


func test_a_swap_names_the_action_it_takes_the_key_from() -> void:
	assert_eq(Controls.taken_from({}, "move_left", KEY_D), "move_right", "D moves the other way")
	assert_eq(Controls.taken_from({}, "move_left", KEY_L), "", "a free key moves nobody")
	assert_eq(Controls.taken_from({}, "move_left", KEY_A), "", "its own key is no swap")


## PIX-569: Talk / interact bound to R took the pack's sort, a raw R with no
## other key (the footer read "R equip / use ... R sort"). A screen's own key
## moves to the key the action left, as two actions swap, and on again while
## that one is taken too.
func test_a_screens_own_key_moves_when_a_rebind_takes_it() -> void:
	assert_eq(Controls.own_key("sort", {}), KEY_R)
	var bound := Controls.rebind({}, "interact", KEY_R)
	assert_eq(Controls.own_key("sort", bound), KEY_E, "sort takes the key interact left")
	assert_eq(Controls.say("{key:interact} / {key:sort}", bound), "R / E", "and a footer names both")
	assert_eq(Controls.own_key("restore", bound), KEY_E, "the Saves' R the same")
	assert_eq(Controls.own_key("sort", Controls.rebind(bound, "move_up", KEY_E)), KEY_W, "on to the next key left")
	assert_eq(Controls.own_key("sort", Controls.rebind({}, "inventory", KEY_R)), KEY_I, "the pack's own closing key counts")
	# D and C are Move right's and Stats': the Saves take neither action,
	# so their D and C stay until one of the Saves' own actions takes them.
	assert_eq(Controls.own_key("duplicate", {}), KEY_D)
	assert_eq(Controls.own_key("copy", {}), KEY_C)
	assert_eq(Controls.own_key("duplicate", Controls.rebind({}, "interact", KEY_D)), KEY_E)
	assert_eq(Controls.own_key("copy", Controls.rebind({}, "move_down", KEY_C)), KEY_S)
	# Options say so in their swap line.
	assert_eq(Array(Controls.own_moves({}, bound)), ["The pack's sort moves to E.", "The Saves' bring back moves to E.", "The captain's register moves to E.", "The postcard's near and far moves to E."])
	assert_eq(Array(Controls.own_moves(bound, {})), ["The pack's sort moves to R.", "The Saves' bring back moves to R.", "The captain's register moves to R.", "The postcard's near and far moves to R."])
	assert_eq(Controls.own_moves({}, Controls.rebind({}, "attack", KEY_L)).size(), 0, "an ordinary rebind moves none")


## What own_key leans on: it ends on a key the screen has free only if no own
## key is a default of the actions beside it; and an own key is one a
## rebind can take (a fixed one, X, needs no moving).
func test_no_own_key_is_a_default_of_the_actions_beside_it() -> void:
	for name: String in Controls.OWN:
		var key: int = Controls.OWN[name][0]
		assert_eq(Controls.fixed_use(key), "", "%s: a key a rebind can take" % name)
		for action: String in Controls.OWN[name][1]:
			assert_ne(int(Controls.BINDABLE[action][1]), key, "%s beside %s" % [name, action])


func test_the_input_map_holds_primaries_alternates_and_the_pad() -> void:
	Controls.apply({"move_up": KEY_Z})
	var keys := InputMap.action_get_events("move_up").filter(func(e: InputEvent) -> bool: return e is InputEventKey).map(
		func(e: InputEventKey) -> int: return e.physical_keycode
	)
	assert_eq(keys, [KEY_Z, KEY_UP], "the rebound key, and the arrow still works")
	assert_true(InputMap.action_get_events("attack").any(func(e: InputEvent) -> bool: return e is InputEventJoypadButton))
	assert_true(InputMap.has_action("menu"))
	Controls.apply({})
	assert_eq((InputMap.action_get_events("move_up")[0] as InputEventKey).physical_keycode, KEY_W, "rebuilt, not stacked")


func test_settings_keep_keys_and_video_outside_the_save() -> void:
	var settings := GameSettings.new(DIR + "/settings.cfg")
	settings.scanlines = true
	settings.fullscreen = true
	settings.bindings = {"attack": KEY_K, "nonsense": KEY_P}
	settings.save_file()
	var reread := GameSettings.new(DIR + "/settings.cfg")
	reread.load_file()
	assert_true(reread.scanlines)
	assert_true(reread.fullscreen)
	assert_eq(reread.bindings, {"attack": KEY_K}, "only real actions come back")
