extends GutTest
## Everyone who talks has a look of their own (PIX-405): thirty-eight people
## shared sixteen sheets, Mini World's faceless farmers among them, and Odo
## was the hero's twin. No two people who can meet look alike, none wears the
## hero's starting clothes, and the conversation's portrait holds the face.
## PIX-409 gave the last six theirs: Pip and Nell child-sized on the grid,
## Morvax, Rook, Teo and Aske in 32 px beside the rest.

const DialogueBoxScript := preload("res://scripts/dialogue_box.gd")


func test_everyone_who_talks_resolves_to_a_look() -> void:
	for person: Dictionary in Npcs.people():
		assert_true(PunyArt.VILLAGERS.has(person["sprite"]), "%s's %s would fall back to a farmer" % [person["id"], person["sprite"]])
		var frames := PunyArt.frames(PunyArt.villager(person["sprite"]))
		assert_true(frames.get_frame_texture("idle_down", 0).get_image().get_used_rect().has_area(), "%s is drawn" % person["id"])


func test_no_two_people_who_meet_look_alike() -> void:
	var seen := {}
	for person: Dictionary in Npcs.people():
		var art := PunyArt.villager(person["sprite"])
		for map_id: String in person["maps"]:
			var key := "%s|%s@%s" % [map_id, PunyArt.look_of(art), art.get("scale", 1.0)]
			assert_false(seen.has(key), "%s and %s look alike on %s" % [person["id"], seen.get(key, ""), map_id])
			seen[key] = person["id"]


## PIX-409: Morvax in 16 px stood beside a 32 px Maren in the collar's scene.
func test_everyone_who_talks_is_drawn_in_32_px_at_1x() -> void:
	for person: Dictionary in Npcs.people():
		var art := PunyArt.villager(person["sprite"])
		if art["family"] == "beast":
			continue
		assert_eq(PunyArt.frame_size(art), 32, "%s in 32 px" % person["id"])
		assert_eq(float(art.get("scale", 1.0)), 1.0, "%s on the world's grid" % person["id"])


## Pip and Nell: a grown-up's figure with CHILD's rows and column cut out,
## their feet where everyone's stand.
func test_the_children_are_child_sized_on_the_grid() -> void:
	var grown := _drawn({"sheet": PunyArt.WORKER, "family": "puny"})
	for sprite: String in ["child", "child_alt"]:
		var drawn := _drawn(PunyArt.villager(sprite))
		assert_eq(drawn.size.y, grown.size.y - PunyArt.CHILD["rows"].size(), "%s a few rows shorter" % sprite)
		assert_eq(drawn.size.x, grown.size.x - 1, "%s a column narrower" % sprite)
		assert_eq(drawn.end.y, grown.end.y, "%s stands where a grown-up does" % sprite)


func _drawn(art: Dictionary) -> Rect2i:
	return PunyArt.frames(art).get_frame_texture("idle_down", 0).get_image().get_used_rect()


func test_no_one_wears_the_heros_starting_clothes() -> void:
	var plain := PunyArt.look_of(PunyArt.plain("warrior"))
	for person: Dictionary in Npcs.people():
		var art := PunyArt.villager(person["sprite"])
		assert_ne(PunyArt.look_of(art), plain, "%s is the hero's twin" % person["id"])
		if art["sheet"] == PunyArt.PLAIN:
			assert_true(art.get("dye", {}).has("cloth"), "%s: the hero's red shirt" % person["id"])


func test_a_dye_names_shades_its_sheet_takes() -> void:
	# The bestiary's too (PIX-669: the frost wolf's coat).
	for kinds: Dictionary in [PunyArt.VILLAGERS, PunyArt.MONSTERS]:
		for sprite: String in kinds:
			var entry: Dictionary = kinds[sprite]
			for part: String in entry.get("dye", {}):
				assert_true(PunyArt.SHADES.has(entry["dye"][part]), "%s's %s" % [sprite, part])
				var takes: bool = PunyArt.DYED.get(entry["sheet"], {}).has(part)
				assert_true(takes, "%s's %s isn't dyed on its sheet" % [sprite, part])


func test_a_dye_recolours_only_its_part() -> void:
	var image := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	# A figure: hair at its top, the same brown as trousers at its feet, a shirt between.
	image.set_pixel(10, 4, Color("a66e46"))
	image.set_pixel(10, 20, Color("a66e46"))
	image.set_pixel(10, 14, Color("e1c48b"))
	var parts := {"head": 8, "hair": ["a66e46"], "dress": ["a66e46"], "cloth": ["e1c48b"]}
	var out := PunyArt.dyed(image, 32, parts, {"hair": "blonde", "cloth": "green"})
	assert_ne(out.get_pixel(10, 4), Color("a66e46"), "the hair dyed")
	assert_eq(out.get_pixel(10, 20), Color("a66e46"), "the trousers below the head left brown")
	assert_ne(out.get_pixel(10, 14), Color("e1c48b"), "the shirt dyed")
	assert_eq(out.get_pixel(0, 0).a, 0.0, "clear stays clear")


func test_the_portrait_holds_the_face() -> void:
	for person: Dictionary in Npcs.people():
		var art := PunyArt.villager(person["sprite"])
		var frames := PunyArt.frames(art)
		var bust: Rect2 = DialogueBoxScript.bust(art)
		if art["family"] == "beast":
			# The dog and cat whole, as before: Ink.head is a pet's ears.
			for index in frames.get_frame_count("idle_down"):
				var frame := frames.get_frame_texture("idle_down", index)
				var drawn := Rect2(frame.get_image().get_used_rect())
				drawn.position -= frame.get_size() / 2.0
				assert_true(bust.encloses(drawn), "%s drawn %s in the portrait %s" % [person["id"], drawn, bust])
			continue
		var head := Ink.head(frames, "idle_down")
		# Ink.head is the top seven rows: under a plumed helmet that is all
		# helmet, and this test passed while Hilda's face fell below her
		# bust (PIX-639). So the bust reaches as near the feet as a bare
		# head's does, whatever is worn on top, and only a tall hat's top
		# may go to keep the face.
		var frame := frames.get_frame_texture("idle_down", 0)
		var feet := Ink.used(frame).end.y - frame.get_size().y / 2.0
		assert_gte(bust.end.y, feet - DialogueBoxScript.SHOULDERS, "%s's face and shoulders in the portrait %s, feet at %d" % [person["id"], bust, feet])
		assert_true(bust.encloses(head) or bust.end.y == feet - DialogueBoxScript.SHOULDERS, "%s's head %s in the portrait %s" % [person["id"], head, bust])
		assert_gt(bust.end.y, head.end.y + 2, "%s: and their shoulders" % person["id"])


## Everyone the talk box can show, sprite -> name: the folk, the settlers,
## the barker and the builders (Npcs.people), market day's keepers, the
## roadside's people, whoever comes along, the foes who stand down with
## something to say, by their id, and Fafnyr overhead (FirstLamp).
func _speakers() -> Dictionary:
	var out := {}
	for person: Dictionary in Npcs.people() + Array(Town.market("keepers")):
		out[person["sprite"]] = person["name"]
	for moment: Dictionary in WaysideMoments.moments():
		if moment.has("look"):
			out[moment["look"]] = moment["name"]
	var along := Npcs.by_id(String(Company.data()["npc"]), [])
	out[along["sprite"]] = along["name"]
	for foe: Dictionary in Hunts.all():
		if not Array(Hunts.standing_down(foe["id"]).get("lines", [])).is_empty():
			out[foe["id"]] = foe["name"]
	out["fafnyr"] = Story.lamp()["name"]
	return out


## A picture per speaker (assets/ui/faces, tools/portraits): a new one goes on
## talking from the slot, with nobody the wiser, without this.
func test_everyone_who_talks_has_a_face() -> void:
	var speakers := _speakers()
	assert_gt(speakers.size(), 50)
	for sprite: String in speakers:
		var face := Faces.of(sprite)
		assert_not_null(face, "%s has no face: assets/ui/faces/%s.png" % [speakers[sprite], sprite])
		if face != null:
			assert_eq(face.get_size(), Vector2(64, 64), "%s's face" % speakers[sprite])


func test_a_line_that_laughs_or_shouts_has_its_own_face() -> void:
	assert_eq(Faces.of("bram", "I lean.").resource_path.get_file(), "bram.png")
	assert_eq(Faces.of("bram", "You brought cheese!").resource_path.get_file(), "bram-2.png")
	assert_eq(Faces.of("joss", "Mind the plank!").resource_path.get_file(), "joss.png", "one mood drawn: that one")
	assert_null(Faces.of("nobody", "Boo!"))


## Only one of Maren's lines has a « ! »: the teasing ones are picked by hand
## (npcs.json `smiles`), each still a line of hers, and in French too.
func test_maren_smiles_on_the_lines_picked_for_it() -> void:
	for language: String in ["en", "fr"]:
		Text.apply(language)
		var maren := Npcs.by_id("elder", [])
		var hers: Array = maren["skyLines"].values() + maren["deedLines"].values() + Homecoming.data()["argument"].map(func(pair: Array) -> String: return pair[1])
		assert_between(maren["smiles"].size(), 4, 6)
		for line: String in maren["smiles"]:
			assert_has(hers, line, "%s: she never says it" % language)
		var box := DialogueBoxScript.new()
		box.npc = maren.merged({"lines": maren["smiles"] + maren["lines"]}, true)
		add_child_autofree(box)
		var shown: Array[String] = []
		for page in box.npc["lines"].size():
			box.page = page
			box._show()
			shown.append(box.face.texture.resource_path.get_file())
		assert_eq(shown.count("maren-2.png"), maren["smiles"].size(), "%s: %s" % [language, shown])
		assert_eq(shown[-1], "maren.png", "and not on the rest")
		box.queue_free()
	Text.apply("en")
	get_tree().paused = false


## He tells the hero his canary is down the shafts with her in his hair.
func test_old_pells_canary_is_there_once_she_is_found() -> void:
	var quests := GameState.progression.quests.duplicate(true)
	GameState.progression.quests.erase("pell_canary")
	assert_eq(Faces.of("pell").resource_path.get_file(), "pell-alone.png")
	GameState.progression.quests["pell_canary"] = {"progress": 0, "done": false}
	assert_eq(Faces.of("pell").resource_path.get_file(), "pell-alone.png", "still looking")
	GameState.questing.thanked = "pell_canary"
	assert_eq(Faces.of("pell").resource_path.get_file(), "pell.png", "\"There's my girl!\"")
	GameState.questing.thanked = ""
	GameState.progression.quests["pell_canary"] = {"progress": 1, "done": true}
	assert_eq(Faces.of("pell").resource_path.get_file(), "pell.png")
	GameState.progression.quests = quests


## A talk with `sprite` ("" for a narrator) at its last page, a question.
func _asked(sprite: String, line: String, choices: Array) -> DialogueBox:
	var box := DialogueBox.new()
	box.npc = {"id": "somebody", "name": Text.t("Quartermaster Brann"), "lines": [line]}
	if sprite != "":
		box.npc["sprite"] = sprite
	box.choices = choices
	add_child(box)
	return box


## A face is wider than the slot was, and the window with it: the words keep
## the width they had, and a window grown tall under a question's answers
## (French, Large reading text) keeps the face off its name, its words, its
## answers and its keys, all of it on the canvas.
func test_a_face_stands_clear_of_the_words() -> void:
	var before := [GameState.settings.large_text, GameState.settings.reduce_motion]
	GameState.settings.reduce_motion = true
	var brann := Quests.by_id("brann_goblin")
	for language: String in ["en", "fr"]:
		Text.apply(language)
		var line := Text.t(String(brann["choice"]["prompt"][-1]))
		var choices := Array(brann["choice"]["options"]).map(func(option: Dictionary) -> String: return Text.t(option["label"]))
		choices.append(choices[0] + " " + choices[1])
		for large: bool in [false, true]:
			GameState.settings.large_text = large
			var said := "%s%s" % [language, " large" if large else ""]
			var slot := _asked("villager", line, choices)
			var box := _asked("bram", line, choices)
			await wait_process_frames(4)
			assert_null(slot.face, "%s: nobody drew them" % said)
			assert_eq(box.text.size.x, slot.text.size.x, "%s: the words' width" % said)
			assert_eq(box.panel.size.y, slot.panel.size.y, "%s: the window's height" % said)
			var face := (box.face.get_parent() as Control).get_global_rect()
			for piece: Control in [box.tab, box.text, box.answers, box.counter, box.hints]:
				assert_false(face.intersects(piece.get_global_rect()), "%s: %s clear of %s" % [said, face, piece.get_global_rect()])
			assert_eq(box.panel.get_global_rect().get_center().x, 640.0, "%s: the window in the middle" % said)
			assert_eq(Layout.overflows(self, Touch.DESIGN), [] as Array[String], said)
			slot.close()
			box.close()
			await get_tree().process_frame
	GameState.settings.large_text = before[0]
	GameState.settings.reduce_motion = before[1]
	Text.apply("en")


## Up as the talk opens, a hop of one art pixel as a page turns, then still;
## none of it moves a word, and none of it plays with Reduce motion.
func test_a_face_moves_once_and_no_word_with_it() -> void:
	var before: bool = GameState.settings.reduce_motion
	for still: bool in [true, false]:
		GameState.settings.reduce_motion = still
		var box := DialogueBox.new()
		box.npc = {"id": "villager_bram", "name": "Bram", "sprite": "bram", "lines": ["I lean.", "I lean on it."]}
		add_child(box)
		# A talk holds the world, and wait_seconds with it.
		await get_tree().create_timer(0.4).timeout
		var rest := box.face.position
		var words := box.text.get_global_rect()
		box._advance()
		if still:
			assert_null(box._move, "still with Reduce motion")
		else:
			box._move.custom_step(0.01)
			assert_between(box.face.position.y, rest.y - DialogueBox.FACE_PX, rest.y - 1.0, "a hop of an art pixel")
			box._move.custom_step(1.0)
		await wait_process_frames(1)
		assert_eq(box.text.get_global_rect(), words, "the words stay")
		assert_eq(box.face.position, rest, "back where it stood")
		box.close()
		await get_tree().process_frame
	GameState.settings.reduce_motion = before


## Whoever keeps a counter stands behind it, left of their name: what they say
## there moved right by a face, and the longest (Vex's, in French) ran off the
## screen. It takes a second row, clear of the purse and the tabs.
func test_a_keeper_behind_the_counter_leaves_their_words_room() -> void:
	var kept_stall: String = GameState.trade.stall_shop
	var shops: Dictionary = Economy._data()["shops"]
	var longest := 0
	for language: String in ["en", "fr"]:
		Text.apply(language)
		for shop_id: String in shops:
			var counter := ShopScreen.new()
			counter.greeting = _longest_word(shops[shop_id])
			GameState.trade.stall_shop = shop_id
			add_child_autofree(counter)
			await wait_process_frames(2)
			var said: Label = counter.get_children().filter(func(child: Node) -> bool: return child is Label)[1]
			var spot := said.get_global_rect()
			var at := "%s in %s: %s" % [shop_id, language, spot]
			var face: Array = counter.get_children().filter(func(child: Node) -> bool: return child is TextureRect)
			assert_eq(face.size(), 1, at + " has a face")
			assert_false(face.is_empty() or face[0].get_global_rect().intersects(spot), at + ", clear of the face")
			assert_lte(spot.end.x, ShopScreen.PACK.end.x, at + ", inside the pages")
			assert_lte(spot.end.y, counter.tab_buttons[0].get_global_rect().position.y, at + ", over the tabs")
			assert_false(spot.intersects(counter.purse.get_global_rect()), at + ", clear of the purse")
			longest = maxi(longest, said.get_line_count())
			counter.close()
	assert_eq(longest, 2, "one of them takes the second row")
	Text.apply("en")
	GameState.trade.stall_shop = kept_stall


## The longest thing the keeper of `shop` can say over the counter, as it's
## said in the language now (Interaction._counter_word).
func _longest_word(shop: Dictionary) -> String:
	var said: Array = [shop["greeting"]]
	for person: Dictionary in Npcs.people():
		if person["sprite"] != shop["sprite"]:
			continue
		var npc := Npcs.by_id(person["id"], [])
		said.append_array(npc.get("once", []).map(func(once: Dictionary) -> String: return once["line"]))
		for lines: String in ["deedLines", "skyLines", "knows"]:
			said.append_array(npc.get(lines, {}).values())
	said.sort_custom(func(a: String, b: String) -> bool: return Text.t(a).length() > Text.t(b).length())
	return said[0]
