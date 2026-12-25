class_name Hud
extends Node
## areas: screen
## The HUD over the world (Solid Ground, PIX-260: moved out of world.gd as
## it was): its layer and widgets - the sky's tint, the hero's dock, the
## boss bar, the nameplate over a signed door, the main quest's next step,
## the card naming where the hero has come to - laid out on the screen as it
## is; and the first-time hints. The message
## plate and the battle log stand on its layer too (Messages builds them).
## Which of GameState's signals reach it is still the world's wiring.

var world: World
## The HUD's layer (over the glow's, PIX-222).
var root: CanvasLayer
## Day/night tint, under the HUD widgets and over the world.
var sky_overlay: ColorRect
## A hurt's faint red at the screen's edges (PIX-447), over the tint.
var hurt_edge: HurtEdge
## The hero panel: health, resource, xp, gold, the screens (HudPanel).
var dock: HudDock
var boss_bar: BossBar
## The first-time hints waiting their turn ([id, values, the id it's seen
## by], PIX-341: hints_wait).
var _held_hints: Array[Array] = []
static var _hint_doc := {}
static var _hint_generation := 0
## A boss's entrance holds the hints this long after it sees the hero
## (PIX-341): its rise, its bar, its words, the fight's first blows.
const BOSS_HINT_S := 6.0
## The title card up last (title_card): a hint waits for it.
var _card: PanelContainer
## Where a title card stands when nothing's in its way (title_card).
const CARD_TOP := 140.0
## The hero's figure about their feet, in the world's pixels: what a title
## card never stands on.
const HERO_BODY := Rect2(-8, -16, 16, 22)
## The main quest's next step, quietly at the top left (PIX-144): a dark
## pill holding "Next" and the step.
var objective_box: PanelContainer
## The line's fade, in or out (update_objective), and the gap a plate
## standing by another keeps (PIX-537).
var _line_fade: Tween
const LINE_GAP := 6.0
var objective_label: Label
## Its "Next" tag, kept to size with its words (World.apply_video).
var objective_tag: Label
## How wide the Next line's tag and words may run on one line: about half
## the screen, clear of the clock (PIX-683: a long French step in Large
## reading text ran off the screen). Past it they wrap (fit_line).
const NEXT_WIDTH := 740.0
## The nameplate over the signed door the hero walks up to (ShopSign).
var nameplate: PanelContainer
var nameplate_door := Vector2i(-1, -1)
## How far over its door's cell the nameplate stands, in world pixels: over
## a sign's board, or just over a way out (PIX-292: an entry's `over`).
var nameplate_over := 0.0
## How long the nameplate takes to fade in or out, in seconds.
const PLATE_FADE_S := 0.15
## Where the hero has come to (PlaceTitle, PIX-269): the place and region
## named last, when each name was last shown, and the card showing it now.
var place_was := {}
var place_shown := {}
var place_card: PanelContainer
## The name the card up shows (its title).
var _place_named := ""
## What was noted before the card up was shown, [place_was, place_shown]:
## a fight that begins under it takes it down and puts them back (PIX-601).
var _place_before: Array = []
var _place_map: MapData
var _place_regions := false
## The boss slayer's edge while it lasts (PIX-232): a small plate at the top
## left, its time running down.
var edge_plate: PanelContainer
## The companion's name and health while he walks with the hero.
var companion_plate: CompanionPlate
## Where the hero is headed (Bearing, PIX-239): the Next line, the
## map's goal and the arrow at the view's edge read it; looked at again
## twice a second.
const BEARING_SECONDS := 0.5
var bearing := {}
## The main story's lead while a side quest or a bounty leads (Bearing.behind,
## PIX-253 step 2): the map keeps it as a hollow gold diamond. {} while the
## story leads itself.
var story := {}
## Whether the bearing is the main story's, or a thread that carries it:
## the arrow is gold then (Bearing.tells_story).
var leads_story := true
var _bearing_left := 0.0
## The arrow at the view's edge (PIX-240): toward where the hero is headed
## while that's off screen; how far in from the edge it stands.
var arrow: Arrow
## The hour (PIX-246): a small plate at the top right, a dial (the sun by day,
## the moon by night) and the time. A quest's run clock stands under it.
var clock_plate: PanelContainer
var _clock_text: Label
var _clock_dial: Dial
## The quill beside the clock (PIX-302 step 4): it writes as a moment is
## saved.
var quill: Quill
const ARROW_INSET := 26.0
## How far the arrow keeps from the hero's figure, on the screen (PIX-462:
## against their side at the Blackiron Shafts' first step, it read as theirs).
const ARROW_CLEAR := 24.0
## The least between a door's plate and the canvas's edge (PIX-543).
const PLATE_EDGE := 8.0


## The layer and its widgets, in the order they stand: the sky's tint, a
## hurt's red at the edges, the dock, the boss bar, the battle log, the
## nameplate, the message plate and the objective line. Placed at once, and
## again as the window changes.
func build() -> void:
	var hud := CanvasLayer.new()
	# Over the glow's layer (PIX-222: LightRig.GLOW_LAYER), so it never blooms.
	hud.layer = 2
	world.add_child(hud)
	# Day/night tint sits under the HUD widgets, over the world.
	sky_overlay = ColorRect.new()
	sky_overlay.color = Color(0, 0, 0, 0)
	sky_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(sky_overlay)
	hurt_edge = preload("res://scripts/hurt_edge.gd").new()
	hurt_edge.world = world
	hud.add_child(hurt_edge)
	# The hero's dock along the bottom; the battle log floats above its left.
	dock = preload("res://scripts/hud_dock.gd").new()
	dock.world = world
	hud.add_child(dock)
	boss_bar = preload("res://scripts/boss_bar.gd").new()
	hud.add_child(boss_bar)
	world.messages.build_log(hud)
	nameplate = PanelContainer.new()
	nameplate.add_theme_stylebox_override("panel", UiStyle.window(8))
	nameplate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nameplate.visible = false
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 0)
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nameplate.add_child(lines)
	var title := UiStyle.strong("", 16, UiStyle.LAMP)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lines.add_child(title)
	var keeper := UiStyle.label("", 12, UiStyle.INK)
	keeper.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lines.add_child(keeper)
	hud.add_child(nameplate)
	world.messages.build_plate(hud)
	build_line(hud)
	quill = Quill.new()
	hud.add_child(quill)
	root = hud
	place()
	get_tree().root.size_changed.connect(place)


## The Next line (PIX-144): "Next" and the step on a dark plate in the top
## left corner, its words wrapping past NEXT_WIDTH (fit_line).
func build_line(hud: CanvasLayer) -> void:
	objective_box = PanelContainer.new()
	objective_box.add_theme_stylebox_override("panel", UiStyle.plate())
	objective_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	objective_box.modulate.a = 0.0
	var objective_row := HBoxContainer.new()
	objective_row.add_theme_constant_override("separation", 8)
	objective_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	objective_box.add_child(objective_row)
	objective_tag = UiStyle.plate_tag("Next")
	# On the first line of a step that wraps (PIX-683).
	objective_tag.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	objective_row.add_child(objective_tag)
	objective_label = UiStyle.plate_text("")
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective_row.add_child(objective_label)
	objective_box.position = HudDock.EDGE
	hud.add_child(objective_box)


## The HUD's 1280x720 layout on the screen as it is (PIX-162): along the
## bottom, centred across, its top pieces along the top, with the sky's tint
## edge to edge. On a desktop the canvas is 1280x720 and nothing moves.
func place() -> void:
	if root == null:
		return
	root.offset = Touch.hud_offset(world)
	sky_overlay.position = -root.offset
	sky_overlay.size = Touch.view_size(world)
	hurt_edge.position = sky_overlay.position
	hurt_edge.size = sky_overlay.size
	# On a phone the log's line, a tip among them, starts past the thumbstick
	# (PIX-433: it ran under it).
	if Touch.enabled():
		world.messages.log_box.position.x = Touch.log_left(Touch.view_size(world), Touch.css(world, 1.0)) - root.offset.x
	_place_top()


## The Next line, the clock and its quill along the screen's own top, which on
## a screen taller than the layout (a tablet, a phone upright) is over it. A
## line kept through a boss's fight stands under the boss's bar, never on it.
func _place_top() -> void:
	var top := HudDock.EDGE.y - root.offset.y
	if objective_box != null:
		objective_box.position.y = top
		var bar := boss_bar.plate.get_rect()
		if boss_bar.showing() and _line_kept() and objective_box.get_rect().intersects(bar):
			objective_box.position.y = bar.end.y + LINE_GAP
	if clock_plate != null:
		clock_plate.position = Vector2(1280 - HudDock.EDGE.x - clock_plate.size.x, top)
		# The quill just left of it, on its middle.
		quill.position = Vector2(clock_plate.position.x - 4 - quill.size.x, top + roundf((clock_plate.size.y - quill.size.y) / 4.0) * 2.0)


## A first-time hint (PIX-160): one short line on the battle log's place
## (PIX-433: a big box over the view is what Tom can't stand, and two boxes
## at once still less), saying what something is, once per player
## (GameSettings.hints_seen, `key` when one hint has many, a skill each) and
## never with hints off. It waits its turn among the log's lines and behind
## the plate (Messages.hint_line), and never comes over a boss's entrance or
## a title card (hints_wait); and only while what it is about is there
## (hint_there), seen once it has shown.
func hint(id: String, values := {}, key := "") -> void:
	var settings := GameState.settings
	var seen_id := key if key != "" else id
	if not settings.hints or seen_id in settings.hints_seen or root == null:
		return
	if world.messages.hint_up() == seen_id or _held_hints.any(func(held: Array) -> bool: return held[2] == seen_id):
		return
	if hints_wait():
		_held_hints.append([id, values, seen_id])
		return
	# Its moment gone (held past it): no hint, still unseen (PIX-462).
	if not hint_there(seen_id):
		return
	world.messages.hint_line(seen_id, _hint_words.bind(id, values))


## A hint's words, put together each time its line is said (PIX-638: a
## skill's key, written as it was learned, was the old one once the skill
## moved on the Skills page before it closed): the player's keys as they
## are, and a value that is a Callable asked then. One that says "" (what it
## named is gone) leaves the hint with no words, and unsaid.
func _hint_words(id: String, values: Dictionary) -> String:
	if _hint_doc.is_empty() or _hint_generation != Text.generation:
		_hint_doc = Text.localize(JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/hints.json")))
		_hint_generation = Text.generation
	# A phone has no keys to name (PIX-436): the line for what it has on screen.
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
## shows, not when it was learned (PIX-638), or the Skills page's way to put
## it on one when every key was taken.
func skill_learned(entry: Dictionary, key: int) -> void:
	var id := String(entry["id"])
	var slot := func() -> String:
		var at := GameState.hero.skill_dock.find(id)
		return Controls.say("{key:skill_%d}" % (at + 1)) if at >= 0 else ""
	hint("skill" if key > 0 else "skill_full", {"skill": entry["name"], "slot": slot}, "skill:" + id)


## The hint of the weapon's rhythm, then the last-instant roll's (PIX-693):
## each on a fight after the one before was read, once the Night of Ash
## (which teaches the roll) is over.
func hint_craft() -> void:
	var seen := GameState.settings.hints_seen
	if GameState.progression.prologue != Prologue.DONE or "dodge" not in seen:
		return
	var rhythm := String(HeroRules.craft(GameState.hero, GameState.pack).get("hint", "last_instant"))
	hint(rhythm if rhythm not in seen else "last_instant")


## What a hint teaches, done before it was said (PIX-484: the journal's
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
	world.messages.drop_hint(seen_id)


## A hint held back shows once nothing holds it.
func next_hint() -> void:
	if not _held_hints.is_empty() and not hints_wait():
		var held: Array = _held_hints.pop_front()
		hint(held[0], held[1], held[2])


## Whether a first-time hint waits its turn (PIX-341: the dodge's card
## opened over L'Appelle-Marée's bar, his name and his first words): while
## another is up or a title card is (a place's name, a boss's fall), and
## while a boss makes its entrance - the BOSS_HINT_S after it sees the hero,
## as long as it hunts them. Once it falls, the hero gets away or the fight
## has gone on a while, the hint shows, if its moment lasts (hint_there).
func hints_wait() -> bool:
	if world.messages.hint_up() != "" or card_up():
		return true
	return world.foes.boss_hunting() != null and GameClock.played() - world.foes.boss_noticed_at < BOSS_HINT_S


## Whether what a first-time hint is about is there, by the id it's seen by
## (PIX-462: the roll's tip came up after the hounds were dead, the board's
## in the town hall): a foe for the roll, the board in sight for the board.
## A hint shows while it is, or not at all, left unseen for the next time.
func hint_there(seen_id: String) -> bool:
	match seen_id:
		"dodge", "fright", "chain", "smite", "daggers", "draw", "burst", "leap", "pierce", "last_instant":
			return world.foes.about()
		"board":
			return _in_sight(Town.project_board())
		"bounty":
			return _in_sight(Town.bounty_board())
		"post":
			return _in_sight(Post.box_cell())
		"house":
			return world.map.id == "town_house"
		"heal":
			return GameState.hero.hp > 0 and GameState.hero.hp * 2 < int(GameState.hero.stats["maxHp"]) and GameState.upkeep.potions_left() > 0
		"lantern":
			# Bought while it waited, the dawn come, or under the ground (PIX-530);
			# only once the lamps are lit (PIX-543: the evening's rose passes
			# LANTERN_DARK half an hour before them, and it said "Dark out?" in
			# daylight); and never on a story night (PIX-535: over the Night of Bells'
			# « Light the five lanterns » it pointed another way, as on the Ash).
			var story := GameState.progression
			return not Lights.carried(GameState.pack.items) and world.lights.dark > Lights.LANTERN_DARK and DayNight.is_night(GameState.world.steps) and Lights.under_sky(world.map) \
				and story.prologue == Prologue.DONE and story.bells == Bells.NONE
	return true


## A cell of the square on the screen, the hero in town.
func _in_sight(cell: Vector2i) -> bool:
	return world.map.id == "town" and world.camera_rig.in_view(MapView.center(cell))


## Whether a title card is up (title_card).
func card_up() -> bool:
	return is_instance_valid(_card) and not _card.is_queued_for_deletion()


## The hint waiting its turn, by the id it's seen by, or "" (the harness's
## `hint`).
func hint_held() -> String:
	return String(_held_hints[0][2]) if not _held_hints.is_empty() else ""


## A title over the world for a moment (PIX-232: a boss's fall): the big
## word and a line under it on a dark plate, held a beat, then faded. It runs
## on the real clock, so the boss's slow motion doesn't hold it. An empty
## line leaves the title alone on its plate. It stands at CARD_TOP, or as
## near as it can clear of what rises over the world, of the hero and of the
## boss bar (PIX-345: the Victory card stood on what the boss's fall won,
## its gold, its drops and LEVEL UP rising through its plate): under the
## hero, mostly, at a boss's fall.
func title_card(title: String, line: String) -> PanelContainer:
	if root == null:
		return null
	var card := card_plate(title, line)
	root.add_child(card)
	_card = card
	card.reset_size()
	card.position.x = roundf((1280 - card.size.x) / 2.0)
	_stand_clear(card)
	card.modulate.a = 0.0
	var show := card.create_tween().set_ignore_time_scale(true)
	show.tween_property(card, "modulate:a", 1.0, 0.3)
	show.tween_interval(2.4)
	show.tween_property(card, "modulate:a", 0.0, 0.6)
	show.tween_callback(card.queue_free)
	return card


## A title card's plate, its words on it (a boss's entrance shows its own:
## BossEntrance).
static func card_plate(title: String, line: String) -> PanelContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiStyle.plate(16))
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 2)
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(lines)
	var big := UiStyle.strong(title, 36, UiStyle.LAMP)
	big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lines.add_child(big)
	var small := UiStyle.label(line, UiStyle.reading(16), UiStyle.CREAM)
	small.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	small.visible = line != ""
	lines.add_child(small)
	return card


## A card at CARD_TOP, or as near as it stands clear (_card_clear_of).
func _stand_clear(card: Control) -> void:
	var at := Rect2(Vector2(card.position.x, CARD_TOP), card.size)
	card.position.y = TextBudget.spot(_card_clear_of(), at, 14.0, _words_top() - 6.0, 6.0)


## The card up keeps off the hero (PIX-571: « Pixelheim », placed as the
## town was entered and before the camera had come to the hero, stood on
## them at the gate): each frame, moved only once the hero's figure meets
## it, or a foe's label does, so it never drifts about.
func update_card() -> void:
	# A fight begun under a place's card takes it down, unnoted, so the first
	# step once it is over names the place (PIX-601: « The Whispering Forest »
	# opened as Old Greymaw rose, and his name showed through it).
	if is_instance_valid(place_card) and not place_card.is_queued_for_deletion() and not _place_before.is_empty() and world.foes != null and world.foes.in_fight():
		place_was = _place_before[0]
		place_shown = _place_before[1]
		_drop_place_card()
	if not card_up():
		return
	var plate := _card.get_rect().grow(6.0)
	# Off a foe's label too (PIX-602), but only out of a fight: in one the
	# foes run about, and the card would be moved about by them.
	var on_label := world.foes != null and not world.foes.in_fight() and (_foe_labels() + _folk_marked()).any(func(label: Rect2) -> bool: return plate.intersects(label))
	if on_label or (world.player != null and plate.intersects(hero_on_screen())) or _door_plate().intersects(plate):
		_stand_clear(_card)


## What a title card stands clear of, on the screen: the boss bar while it
## shows, how far what rises over the world may yet go (WorldFx.reach), the
## hero, the foes' level tags and names (PIX-602: « The Whispering
## Forest » stood on Old Greymaw's name, idle in his lair, for its three
## seconds, and on a pack's tags by its camp), a boss as it falls (the
## Victory card hid half of the Tidecaller's), and a villager with a mark.
func _card_clear_of() -> Array[Rect2]:
	var taken: Array[Rect2] = []
	if boss_bar.following():
		taken.append(boss_bar.plate.get_global_rect())
	if world.fx != null:
		for rect: Rect2 in world.fx.reach():
			taken.append(to_screen(rect))
	if world.player != null:
		taken.append(hero_on_screen())
	taken.append_array(_foe_labels())
	taken.append_array(_folk_marked())
	# What lies down under it: a boss's fall says so while its body dissolves.
	for foe: Enemy in get_tree().get_nodes_in_group("mobs"):
		if (foe.dying or foe.stood_down) and Bestiary.fights_like_boss(foe.fighter):
			taken.append(to_screen(foe.drawing.figure()))
	# A door's plate (PIX-689: « The Old Kings' Hoard » stood on the way
	# out's « Up to the mountain road »).
	if _door_plate().has_area():
		taken.append(_door_plate())
	if next_rect().has_area():
		taken.append(next_rect())
	return taken


## Where the Next line stands while it shows, or nothing.
func next_rect() -> Rect2:
	return objective_box.get_rect() if objective_box != null and objective_box.visible and objective_box.modulate.a > 0.0 else Rect2()


## Where the plate of the door the hero stands by is, or nothing.
func _door_plate() -> Rect2:
	return nameplate.get_global_rect() if nameplate != null and nameplate.visible and nameplate_door != Vector2i(-1, -1) else Rect2()


## The villagers wearing a mark, with it (Npc.marked), on the screen.
func _folk_marked() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		var marked := villager.marked()
		if marked.has_area():
			out.append(to_screen(marked))
	return out


## The foes' labels showing (Foes.labels), on the screen.
func _foe_labels() -> Array[Rect2]:
	var out: Array[Rect2] = []
	if world.foes != null:
		for label: Rect2 in world.foes.labels():
			out.append(to_screen(label))
	return out


## The HUD's plates at the top where they stand over the world, for what
## rises there to stay under (WorldFx.keep_clear, PIX-345): the boss bar
## while it shows, a title card, the Next line.
func plates_over() -> Array[Rect2]:
	var plates: Array[Rect2] = []
	if root == null:
		return plates
	if boss_bar.following():
		plates.append(to_world(boss_bar.plate.get_global_rect()))
	if card_up():
		plates.append(to_world(_card.get_global_rect()))
	if next_rect().has_area():
		plates.append(to_world(next_rect()))
	return plates


## A rect in the world where it shows on the HUD's layer, and back.
func to_screen(rect: Rect2) -> Rect2:
	var shown := get_viewport().get_canvas_transform() * rect
	return Rect2(shown.position - root.offset, shown.size)


## Whether `rect`, in the world, stands behind the door's plate up now
## (PIX-692: the E cap over a signpost or the house door's sign, under it).
func behind_plate(rect: Rect2) -> bool:
	return nameplate.visible and nameplate_door != Vector2i(-1, -1) and to_screen(rect).intersects(nameplate.get_global_rect())


func to_world(rect: Rect2) -> Rect2:
	return get_viewport().get_canvas_transform().affine_inverse() * Rect2(rect.position + root.offset, rect.size)


## The hero's figure on the HUD's layer (HERO_BODY about their feet).
func hero_on_screen() -> Rect2:
	return to_screen(Rect2(world.player.global_position + HERO_BODY.position, HERO_BODY.size))


## Where the HUD's words begin (`_words_top`) in the world, for what stands
## in the world and must stay out of them (the E prompt, PIX-590).
func words_top_in_world() -> float:
	return to_world(Rect2(0.0, _words_top(), 0.0, 0.0)).position.y


## The top of the HUD's words over the dock (PIX-345), or the dock's: a
## message's plate while it shows, the battle log while it holds a line (the
## floor's name on entering it, which the arrow stood on). Only a plate laid
## out on the screen counts (PIX-378: one not laid out yet, its wrapping
## words measured at no width, stood far over the top and the arrow's area
## came out negative).
func _words_top() -> float:
	var top: float = world.camera_rig.dock_top() if world.camera_rig != null else 720.0
	var messages: Messages = world.messages
	if messages != null and messages.message_box.modulate.a > 0.0 and messages.message_box.position.y >= 0.0:
		top = minf(top, messages.message_box.position.y)
	if messages != null and messages.log_box.size.y > 0.0 and messages.log_box.position.y >= 0.0:
		top = minf(top, messages.log_box.position.y)
	return top


## Names where the hero has come to (PIX-269: the way between maps is the
## land itself, and the place says its name once you're there): the map's
## place on entering it, a region of the Ashenreach on walking into it, as
## a title card (PlaceTitle decides). `quiet` notes where they are without
## a card (the map the game opens on). A new card takes the last one's place.
func name_place(map: MapData, cell: Vector2i, quiet := false) -> void:
	# Whether the map names its regions, learned once a visit, not each step.
	if map != _place_map:
		_place_map = map
		_place_regions = Atlas.names_regions(map)
	var here := PlaceTitle.at(map, cell, _place_regions)
	# A room names nothing, and no card stands over it (PIX-571: up out of
	# the cellars, « The Greyhold Cellars » stood on over the keep's hall,
	# place_was still naming them: PIX-371's rule, kept in a room too).
	if here.is_empty():
		_drop_place_card()
		return
	# Never opened over a fight (PIX-571: the forest's, mid-fight over the
	# camp): unnoted, so the first step once it is over names the place.
	if world.foes != null and world.foes.in_fight():
		return
	var before := [place_was.duplicate(), place_shown.duplicate()]
	var card := PlaceTitle.next(here, place_was, place_shown, GameClock.msec(), quiet)
	if card.is_empty():
		# A name shown lately stays quiet, but the card still up goes if it
		# names where the hero no longer is (PIX-371: back over a line).
		if _place_named not in [place_was.get("place", ""), place_was.get("region", "")]:
			_drop_place_card()
		return
	_drop_place_card()
	_place_before = before
	place_card = title_card(card[0], card[1])
	# Silent until a take fits (PIX-414: no short clean one in the packs).
	Sound.play("place_card")
	_place_named = card[0]


## Forgets where the hero has been named and takes its card down at once
## (the look book, between shots: a card over every scene would hide it).
func forget_places() -> void:
	place_was.clear()
	place_shown.clear()
	_drop_place_card()


func _drop_place_card() -> void:
	if is_instance_valid(place_card):
		place_card.queue_free()
	place_card = null
	_place_before = []


## The boss slayer's edge (PIX-232) at the top left while it lasts, its
## minutes and seconds running down; gone with it.
func update_edge() -> void:
	var left: float = GameState.spoils.slayer_left
	if left <= 0.0 or root == null:
		if edge_plate != null:
			edge_plate.queue_free()
			edge_plate = null
		return
	if edge_plate == null:
		edge_plate = PanelContainer.new()
		edge_plate.add_theme_stylebox_override("panel", UiStyle.plate(12))
		edge_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		edge_plate.add_child(UiStyle.strong("", 16, UiStyle.LAMP))
		root.add_child(edge_plate)
	var seconds := ceili(left)
	var shown: Label = edge_plate.get_child(0)
	shown.text = Text.t("Boss slayer +%d%%  %d:%02d") % [roundi(Spoils.SLAYER_DAMAGE * 100), seconds / 60, seconds % 60]
	edge_plate.reset_size()
	# Under the Next line's place, whether it shows or not.
	edge_plate.position = Vector2(HudDock.EDGE.x, objective_box.get_rect().end.y + LINE_GAP)


## The companion's name and health, over the hero's own bars; gone with him.
func update_companion() -> void:
	if world.companion == null or root == null:
		if companion_plate != null:
			companion_plate.free()
			companion_plate = null
			dock.company.hide()
			dock.plate.reset_size()
		return
	if companion_plate == null:
		companion_plate = CompanionPlate.new()
		dock.company.add_child(companion_plate)
		dock.company.show()
	companion_plate.show_of(world.companion)


## The boards on the square, explained the first time the hero walks up.
func hint_boards() -> void:
	if world.map.id != "town" or GameState.progression.prologue != Prologue.DONE:
		return
	var cell := Vector2(world.player_cell)
	if cell.distance_to(Vector2(Town.project_board())) <= 3.0:
		hint("board")
	if cell.distance_to(Vector2(Town.bounty_board())) <= 2.0 \
			and not Hunts.notices(GameState.questing.board_floors(), GameState.progression.hunted).is_empty():
		hint("bounty")
	# The post box past it, once it stands (PIX-320).
	if cell.distance_to(Vector2(Post.box_cell())) <= 2.0 and GameState.posting.is_open():
		hint("post")


func on_hp_changed(hp: int, max_hp: int) -> void:
	dock.refresh()
	# Hurt with a potion on them, on the first night or after: the key that
	# drinks it, once (PIX-197, PIX-694).
	if hint_there("heal"):
		hint("heal")


## The line at the top left (PIX-144): the main quest's next step, faded out
## in a fight unless it is kept (_line_kept), and once the story is done;
## hidden while the world is paused (menus, conversations, cutscenes: the
## world's _notification). Messages and the log stand over the dock, never on
## it (PIX-571).
func update_objective() -> void:
	var messages: Messages = world.messages
	# Where the hero is headed (PIX-239): the followed quest or the story's
	# next step, with its place and count; looked at twice a second.
	_bearing_left -= get_process_delta_time()
	if _bearing_left <= 0.0:
		_bearing_left = BEARING_SECONDS
		look_again()
	var text := next_line()
	if text != objective_label.text:
		objective_label.text = text
		fit_line()
	# A message stands over the dock and grows upward, so a long one (a
	# barred gate, a quest's words) never runs under it. Fitted from the
	# moment it is up, before it shows (PIX-543: the first of a session, not
	# laid out yet, stood a screen high as it faded in).
	var under: float = world.camera_rig.dock_top()
	if messages.up():
		messages.fit()
	messages.message_box.position.y = under - LINE_GAP - messages.message_box.size.y
	# The battle log stands on the dock, or on a message (PIX-211), and grows
	# upward, so a long kill never runs into either.
	if messages.message_box.modulate.a > 0.0:
		under = messages.message_box.position.y
	messages.log_box.reset_size()
	messages.log_box.position.y = under - LINE_GAP - messages.log_box.size.y
	_place_top()
	var fought: bool = (boss_bar.showing() or world.foes.in_fight()) and not _line_kept()
	var target := 1.0 if line_shows(text, fought) else 0.0
	if objective_box.get_meta("fading_to", -1.0) != target:
		objective_box.set_meta("fading_to", target)
		# One fade at a time: two on the line fought over it.
		if _line_fade != null:
			_line_fade.kill()
		_line_fade = objective_box.create_tween()
		_line_fade.tween_property(objective_box, "modulate:a", target, 0.0 if GameState.settings.reduce_motion else 0.3 if target > 0.0 else 0.15)


## The Next line laid out round its words (PIX-683): one line as wide as
## they are up to NEXT_WIDTH; past it, wrapped onto as few lines as that
## width takes and no wider than those need, so no plate hangs empty past
## its words.
func fit_line() -> void:
	var font := objective_label.get_theme_font("font")
	var px := objective_label.get_theme_font_size("font_size")
	var tall := func(width: float) -> float:
		return font.get_multiline_string_size(objective_label.text, HORIZONTAL_ALIGNMENT_LEFT, width, px).y
	var width := ceilf(font.get_string_size(objective_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x) + 2
	# Less the tag and the row's gap.
	var room := NEXT_WIDTH - objective_tag.get_minimum_size().x - 8
	if width > room:
		width = ceilf(width / ceilf(width / room))
		while width < room and tall.call(width) > tall.call(room):
			width = minf(width + 8, room)
	# A wrapping label measures its height at the width it has: give it the
	# width, then its height there (set to the width, it is held to the
	# height its words took at the old one, and keeps that as its least
	# until asked again), then fit the plate round it.
	objective_label.custom_minimum_size.x = width
	objective_label.size = Vector2(width, 0)
	objective_label.update_minimum_size()
	objective_label.reset_size()
	objective_box.size = Vector2.ZERO
	objective_box.reset_size()


## The words after "Next" as they stand now: the Night of Ash's step, the
## Night of Bells' beat, or where the hero is headed. A message that says
## the same is never shown (Messages.update).
func next_line() -> String:
	if GameState.progression.prologue != Prologue.DONE:
		return Prologue.objective(GameState.progression.prologue, GameState.progression.prologue_doused.size(), GameState.questing.first_skill_heals(), world.interaction != null and world.interaction.prologue_bucket)
	if GameState.progression.bells != Bells.NONE and world.night != null:
		# The Night of Bells says how far each beat has got (PIX-253 step 9).
		return world.night.objective()
	return Bearing.line(bearing)


## Whether the Next line shows: it has words and no fight fades it.
static func line_shows(text: String, fought: bool) -> bool:
	return text != "" and not fought


## Whether a fight leaves the Next line up: Options' HUD always shown, or the
## Night of Ash, whose line names the fight's key (PIX-507).
func _line_kept() -> bool:
	return GameState.settings.hud_always or Prologue.line_stays(GameState.progression.prologue)


## The Next line looks again as a talk closes: a quest handed in or taken
## moves it on with its plate (PIX-657: « Hand it in to Innkeeper Sela »
## stood under « Quest complete » until the next look, up to half a second).
func _ready() -> void:
	GameState.dialogue_closed.connect(_talk_closed)


func _talk_closed(_who: String) -> void:
	if world != null and world.map != null:
		look_again()


## Where the hero is headed, looked at again now: the active lead, and the
## main story's behind it while something else leads. On the Night of Ash a
## bucket in hand leads to the nearest fire, not back to the well (PIX-461).
func look_again() -> void:
	bearing = Bearing.active(GameState.progression, GameState.settlement, GameState.pack.items, GameState.world.discovered, GameState.post)
	if GameState.progression.prologue == Prologue.FIRES and world.map.id == "town" and world.interaction.prologue_bucket:
		bearing["cell"] = Prologue.nearest_fire(world.player_cell, Town.ruins(Town.done_projects(GameState.settlement)), GameState.progression.prologue_doused)
	# A wagon under way (PIX-192): to where it has got to, not where it set off.
	var due := GameState.questing.escort_due(world.map.id)
	if not due.is_empty() and bearing.get("quest_id", "") == due["quest"]["id"] and is_instance_valid(world.stage.escort):
		bearing["cell"] = Vector2i(world.stage.escort.position / MapView.TILE)
	# Something to gather (PIX-560): to today's nearest patch of it here.
	if String(bearing.get("gather", "")) != "" and bearing["map_id"] == world.map.id:
		var today := Gathering.nearest_ready(world.view.patches, bearing["gather"], GameState.world, world.player_cell)
		if today["cell"] != Bearing.NOWHERE:
			bearing["cell"] = today["cell"]
		elif today["grew"] and world.view.patch_day == Gathering.day_of(GameState.world.steps):
			# Today's are picked: say so and when more grows, and lead to no
			# empty spot. Not on a day this map grew none (a frost lily's two
			# homes take turns): the other home has today's.
			bearing["step"] = Text.t("%s: all picked today, more grows tomorrow") % Catalog.item_name(bearing["gather"])
			bearing["cell"] = Bearing.NOWHERE
	story = Bearing.behind(bearing, GameState.progression, GameState.settlement, GameState.pack.items, GameState.world.discovered)
	leads_story = Bearing.tells_story(bearing)


## The clock as the steps stand (PIX-246), or at `steps` (the dawn's, PIX-346);
## redrawn only when the minute turns.
func update_clock(steps := -1.0) -> void:
	if root == null:
		return
	if steps < 0.0:
		steps = GameState.world.steps
	if clock_plate == null:
		clock_plate = PanelContainer.new()
		clock_plate.add_theme_stylebox_override("panel", UiStyle.plate(10))
		clock_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_clock_dial = Dial.new()
		row.add_child(_clock_dial)
		_clock_text = UiStyle.strong("", 16, UiStyle.CREAM)
		row.add_child(_clock_text)
		clock_plate.add_child(row)
		root.add_child(clock_plate)
	var time := DayNight.clock(steps)
	var text := "%02d:%02d" % [time.x, time.y]
	if _clock_text.text == text:
		return
	_clock_text.text = text
	_clock_dial.night = DayNight.is_night(steps)
	_clock_dial.queue_redraw()
	clock_plate.reset_size()
	_place_top()


## Where the dock, the clock and the quill stand while the HUD shows
## (PIX-346): what a screen's words keep off (Layout.over). The quill's
## place counts while it waits, since any moment's save writes there.
func shown() -> Array[Rect2]:
	var out: Array[Rect2] = []
	if root == null or not root.visible:
		return out
	var standing: Array[Control] = dock.pieces()
	standing.append_array([clock_plate, quill])
	for piece in standing:
		if piece != null and (piece == quill or piece.is_visible_in_tree()):
			out.append(Rect2(piece.get_global_rect().position + root.offset, piece.size))
	return out


## A save made (GameState.saved, PIX-302 step 4): a moment's has the quill
## write, a night's sleep's with "Saved" under it; the quiet ones, every
## few seconds as the hero walks, show nothing, or it would never stop.
func on_saved(how: int) -> void:
	if how != GameState.QUIET and quill != null:
		quill.write(how == GameState.SLEPT)


## Whether the arrow stands over something to gather on the screen
## (update_arrow), not at the view's edge.
var arrow_over := false


## The arrow at the view's edge (PIX-240): toward the bearing's spot on this
## map, or the door that starts the way to its map, while it's off screen or
## behind the Next line; gone once it's in view (but over something to
## gather, PIX-689), with nowhere to head for, with the quest marks
## turned off, or where it would stand on the hero (PIX-462); on the first
## night, to its step's place (PIX-426). Gold while it leads the main story,
## cream for a side quest or a bounty (PIX-253 step 2).
func update_arrow() -> void:
	if root == null:
		return
	if arrow == null:
		arrow = Arrow.new()
		root.add_child(arrow)
		# Under the HUD's words, just over the sky's tint and a hurt's red
		# (PIX-343: it stood on the battle log's line).
		root.move_child(arrow, hurt_edge.get_index() + 1)
	arrow.main = leads_story
	var target := _bearing_point()
	# Above the words over the dock too (a message, the battle log's line:
	# PIX-345, it stood on a dungeon floor's name), never on them.
	var area := arrow_area()
	var on_screen := Vector2.ZERO
	if target != Vector2.INF:
		on_screen = to_screen(Rect2(target, Vector2.ZERO)).position
	var behind := next_rect().has_point(on_screen)
	# Something to gather is a small tuft on the ground, its E cap only
	# beside it (PIX-689: on screen, the reed patch read as nothing): the
	# arrow stands over it, pointing down, till the hero is a cell from it.
	var gathering: bool = String(bearing.get("gather", "")) != "" and bearing["map_id"] == world.map.id
	if gathering:
		# Only over a patch ready there (PIX-690: on a day the map grew none,
		# a frost lily's two homes taking turns, the lead's cell is bare).
		var patch: Dictionary = world.view.patches.get(bearing["cell"], {})
		gathering = patch.get("item", "") == bearing["gather"] and Gathering.is_ready(GameState.world, patch["id"])
	var off: Vector2i = bearing.get("cell", Bearing.NOWHERE) - world.player_cell
	var seen := area.has_point(on_screen) and not behind
	arrow_over = target != Vector2.INF and seen and gathering and maxi(absi(off.x), absi(off.y)) > 1
	arrow.visible = target != Vector2.INF and (arrow_over or not seen)
	if not arrow.visible:
		return
	if arrow_over:
		var over := to_screen(Rect2(target - Vector2(0, MapView.TILE), Vector2.ZERO)).position
		arrow.position = Vector2(over.x, maxf(over.y, area.position.y + Marks.arrow_middle().y)).round()
		arrow.way = Marks.way_of(Vector2.DOWN)
	elif behind:
		# Out from under the line below, right under the goal, pointing up at it.
		arrow.position = on_screen.round()
		arrow.way = Marks.way_of(Vector2.UP)
	else:
		var from := area.get_center()
		var heading := (on_screen - from).normalized()
		arrow.position = Arrow.edge_point(area, from, heading).round()
		# Drawn for the nearest of eight ways, never turned (PIX-284): its
		# pixels stay square, and where it stands on the edge says the rest.
		arrow.way = Marks.way_of(heading)
	# Never on the clock or its quill (PIX-614: it stood on the clock's
	# plate), nor on the Next line or the plate under it.
	for piece: Control in [clock_plate, quill, objective_box, edge_plate]:
		if piece != null and piece.is_visible_in_tree() and piece.modulate.a > 0.0:
			arrow.position += Arrow.clear_of(arrow.rect(), piece.get_rect().grow(4.0))
	# Nor on a villager's mark: under the Next line it stands among them.
	for marked in _folk_marked():
		arrow.position += Arrow.clear_of(arrow.rect(), marked)
	# Never on the hero (PIX-462: at a floor's first step the words over the
	# dock brought the edge down to them, the way out just past): standing
	# there, the goal is a step or two off and the arrow has nothing to say.
	arrow.visible = not arrow.rect().grow(ARROW_CLEAR).intersects(hero_on_screen())


## Where the arrow keeps to: the screen itself (a phone's is wider than the
## layout, a tablet's taller) inside its inset, above the words over the
## dock, never of a negative size (PIX-378).
func arrow_area() -> Rect2:
	var area := Rect2(-root.offset, Touch.view_size(world)).grow(-ARROW_INSET)
	area.end.y = maxf(area.position.y, _words_top() - 4.0 - ARROW_INSET)
	return area


## Where the arrow points in the world, or Vector2.INF for nowhere.
func _bearing_point() -> Vector2:
	if bearing.is_empty() or not GameState.settings.quest_marks:
		return Vector2.INF
	# A person is wherever they stand now: a keeper's tent on the square
	# before the inn is rebuilt, a wanderer on their round.
	if String(bearing["who"]) != "":
		for villager: Npc in get_tree().get_nodes_in_group("npcs"):
			if not villager.away and String(villager.data.get("id", "")) == bearing["who"]:
				return villager.global_position
	var here: String = world.map.id
	if bearing["map_id"] == here:
		return MapView.center(bearing["cell"]) if bearing["cell"] != Bearing.NOWHERE else Vector2.INF
	# A dungeon's boss down (PIX-292): out by the nearest way straight out,
	# not back up its floors' stairs.
	var out := Depths.way_out_toward(world.map, String(bearing["map_id"]), world.player_cell)
	if out != Depths.NOWHERE:
		return MapView.center(out)
	var door := Bearing.way_out(here, String(bearing["map_id"]))
	return MapView.center(door) if door != Bearing.NOWHERE else Vector2.INF


## The nameplate of the sign the hero stands near (two tiles or so): the
## place's name and who keeps it, over the board, in the UI's window style.
func update_nameplate() -> void:
	const TILE := MapView.TILE
	var near := {}
	var best := 2.6 * TILE
	for entry: Dictionary in world.view.door_signs:
		var at := Vector2(entry["door"] * TILE) + Vector2(TILE / 2.0, TILE / 2.0)
		var distance: float = world.player.position.distance_to(at)
		if distance < best:
			best = distance
			near = entry
	if near.is_empty():
		if nameplate.visible and nameplate_door != Vector2i(-1, -1):
			nameplate_door = Vector2i(-1, -1)
			var fade := nameplate.create_tween()
			fade.tween_property(nameplate, "modulate:a", 0.0, PLATE_FADE_S)
			fade.tween_callback(nameplate.hide)
		return
	if near["door"] != nameplate_door:
		nameplate_door = near["door"]
		nameplate_over = float(near.get("over", ShopSign.HIGH + 2))
		(nameplate.get_child(0).get_child(0) as Label).text = near["name"]
		(nameplate.get_child(0).get_child(1) as Label).text = near["about"]
		(nameplate.get_child(0).get_child(1) as Label).visible = near["about"] != ""
		nameplate.reset_size()
		nameplate.show()
		nameplate.modulate.a = 0.0
	# Over the board, wherever the camera has the door on screen.
	var top := Vector2(nameplate_door.x * TILE + TILE / 2.0, nameplate_door.y * TILE - nameplate_over)
	var canvas := get_viewport().get_canvas_transform()
	var screen := canvas * top
	# A hanging sign's half width on the screen (its bracket's); a signpost,
	# a hut and a way out have no board to keep clear of.
	var board := ShopSign.WIDE / 2.0 * canvas.get_scale().x if near.get("node") != null else 0.0
	var view := get_viewport().get_visible_rect().size
	# From the screen to the layout, which stands in from the edges of a phone's
	# or a tablet's (the plate stood as far off its door).
	nameplate.position = plate_spot(screen, nameplate.size, view, board) - root.offset
	# Under the Next line, never on it.
	if nameplate.get_rect().intersects(next_rect()):
		nameplate.position = plate_spot(screen, nameplate.size, view, board, next_rect().end.y + root.offset.y + LINE_GAP) - root.offset
	# Faded in, and out again while what rises over the world is behind it
	# (PIX-669: the Hollow King's « +219 XP » and his crown's row went up
	# behind the way out's plate): a win reads once, the plate stays.
	var rect := nameplate.get_global_rect()
	var behind := world.fx != null and world.fx.shown().any(func(risen: Rect2) -> bool: return to_screen(risen).intersects(rect))
	var alpha := 0.0 if behind else 1.0
	nameplate.modulate.a = alpha if GameState.settings.reduce_motion else move_toward(nameplate.modulate.a, alpha, get_process_delta_time() / PLATE_FADE_S)


## The nameplate gone at once, with the place its door was in.
func drop_nameplate() -> void:
	nameplate_door = Vector2i(-1, -1)
	if nameplate != null:
		nameplate.hide()


## Where a door's plate stands: its foot's middle on `foot`, and the whole of
## it `PLATE_EDGE` inside a `view`-sized canvas (PIX-543: under a door near
## the top of the screen the plate's first line was cut by the edge).
## Pushed down by the top edge it would lie over the sign it names (PIX-571:
## the Inn's two lines covered its bracket and the top of its board): it
## stands beside the sign then, `board` (the sign's half width) off the
## door's middle, to the east unless only the west has room. `top` is how
## high it may stand: lower where the Next line is over it.
static func plate_spot(foot: Vector2, plate: Vector2, view: Vector2, board := 0.0, top := PLATE_EDGE) -> Vector2:
	var spot := (foot - Vector2(plate.x / 2.0, plate.y)).round()
	if spot.y < top and board > 0.0:
		spot.x = roundf(foot.x + board)
		if spot.x + plate.x + PLATE_EDGE > view.x:
			spot.x = roundf(foot.x - board - plate.x)
	return Vector2(clampf(spot.x, PLATE_EDGE, maxf(PLATE_EDGE, view.x - plate.x - PLATE_EDGE)), clampf(spot.y, top, maxf(top, view.y - plate.y - PLATE_EDGE)))


## The arrow itself (Marks, PIX-284): a bevelled arrow in the UI's brass,
## ringed in the night so it reads on any ground, standing on its middle and
## pointing one of eight ways; gold for the main story, cream for anything
## else followed (PIX-253 step 2).
class Arrow extends Control:
	## Whether it leads the main story.
	var main := true:
		set(value):
			if value != main:
				main = value
				queue_redraw()
	## Which of the eight ways it points (Marks.way_of).
	var way := 0:
		set(value):
			if value != way:
				way = value
				queue_redraw()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	## Where it is drawn, on the HUD's layer.
	func rect() -> Rect2:
		return Rect2(position - Marks.arrow_middle(), Marks.arrow(way, main).get_size())

	## Its colour: the main story's gold, or cream.
	func ink() -> Color:
		return UiStyle.GOLD if main else UiStyle.CREAM

	func _draw() -> void:
		draw_texture(Marks.arrow(way, main), -Marks.arrow_middle())

	## The least slide, down or left, that takes the arrow at `at` off
	## `corner` (a plate's at the top, PIX-614), nothing when it is clear of it.
	static func clear_of(at: Rect2, corner: Rect2) -> Vector2:
		if not at.intersects(corner):
			return Vector2.ZERO
		var down := corner.end.y - at.position.y
		var left := at.end.x - corner.position.x
		# Never off the screen's left edge, from a plate standing by it.
		return Vector2(0.0, down) if down <= left or left > at.position.x else Vector2(-left, 0.0)

	## Where a ray from `from` (inside `area`) along `heading` leaves it.
	static func edge_point(area: Rect2, from: Vector2, heading: Vector2) -> Vector2:
		var half := area.size / 2.0
		var reach := INF
		if absf(heading.x) > 0.0001:
			reach = minf(reach, half.x / absf(heading.x))
		if absf(heading.y) > 0.0001:
			reach = minf(reach, half.y / absf(heading.y))
		return from + heading * reach


## The clock's dial (PIX-246): a gold sun with four short rays by day, a pale
## crescent moon by night, rimmed in the night like the arrow.
class Dial extends Control:
	var night := false

	func _init() -> void:
		custom_minimum_size = Vector2(14, 14)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var middle := size / 2.0
		if night:
			draw_circle(middle, 6.0, UiStyle.NIGHT)
			draw_circle(middle, 5.0, Color("e8e4d0"))
			draw_circle(middle + Vector2(2.5, -1.5), 4.0, UiStyle.NIGHT)
			return
		for ray: Vector2 in [Vector2(0, -7), Vector2(7, 0), Vector2(0, 7), Vector2(-7, 0)]:
			draw_line(middle, middle + ray, UiStyle.NIGHT, 3.0)
			draw_line(middle, middle + ray * 0.85, Color("f2c14e"), 1.0)
		draw_circle(middle, 4.5, UiStyle.NIGHT)
		draw_circle(middle, 3.5, Color("f2c14e"))


## The quill by the clock (PIX-302 step 4): after a save that keeps a
## moment (a door, a chest, a step of a quest, buying, a screen left after
## a change) it writes a short line for about a second, cream ringed in the
## night like the marks (Marks.QUILL), then fades; after a night's sleep,
## "Saved" on a plate under it. With Reduce motion it simply appears, line
## written, and goes. It keeps the world's time: under a screen it waits,
## and writes as the screen lets the world go.
class Quill extends Control:
	## How long it writes, then how long it stays (fading) after.
	const WRITES := 0.9
	const STAYS := 0.4
	## How long it stays after a night's sleep, the word under it.
	const STAYS_SLEPT := 1.6
	## The line it writes, a pixel a step at 1x from where it begins: a
	## small wave, the nib on each in turn.
	const LINE := [
		Vector2i(0, 0), Vector2i(1, -1), Vector2i(2, -1), Vector2i(3, 0), Vector2i(4, 1),
		Vector2i(5, 1), Vector2i(6, 0), Vector2i(7, -1), Vector2i(8, -1), Vector2i(9, 0),
	]
	## Where the line begins at 1x: room for the quill above it and its ring.
	const START := Vector2i(1, 14)
	## Times it has written this session, and whether the last said "Saved"
	## (the harness's report).
	var writes := 0
	var slept := false
	## Seconds since it began writing; -1 while it's away.
	var age := -1.0
	var _still := false
	var _step := -1
	var _word: PanelContainer

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size = Vector2(24, 17) * UiStyle.UI_SCALE
		visible = false
		_word = PanelContainer.new()
		_word.add_theme_stylebox_override("panel", UiStyle.plate(8))
		_word.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_word.add_child(UiStyle.strong("Saved", 16, UiStyle.CREAM))
		_word.visible = false
		add_child(_word)

	## A moment saved: write (again, from the start); `with_word` for a
	## night's sleep.
	func write(with_word: bool) -> void:
		writes += 1
		slept = with_word
		age = 0.0
		_step = -1
		_still = GameState.settings.reduce_motion
		_word.visible = with_word
		if with_word:
			_word.reset_size()
			# Under the quill as it stands when the line is written, kept
			# on the screen.
			var middle := float(START.x + LINE[-1].x - Marks.QUILL_NIB.x) * UiStyle.UI_SCALE + Marks.quill().get_width() / 2.0
			var x := roundf(middle - _word.size.x / 2.0)
			_word.position = Vector2(minf(x, 1280.0 - 24.0 - position.x - _word.size.x), size.y + 2.0)
		visible = true
		modulate.a = 1.0
		_process(0.0)

	## Whether it's showing now.
	func writing() -> bool:
		return age >= 0.0

	func _process(delta: float) -> void:
		if age < 0.0:
			return
		age += delta
		var stays := STAYS_SLEPT if slept else STAYS
		if age >= WRITES + stays:
			age = -1.0
			visible = false
			return
		# Fading once the line is written; with Reduce motion it simply goes.
		modulate.a = 1.0 if _still or age <= WRITES else clampf((WRITES + stays - age) / stays, 0.0, 1.0)
		var step := LINE.size() - 1 if _still else mini(int(age / WRITES * LINE.size()), LINE.size() - 1)
		if step != _step:
			_step = step
			queue_redraw()

	func _draw() -> void:
		if _step < 0:
			return
		var unit := float(UiStyle.UI_SCALE)
		var pixel := Vector2.ONE * unit
		# The line so far, ringed in the night, then the cream over it.
		for i in _step + 1:
			var at := Vector2(START + LINE[i])
			for side: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
				draw_rect(Rect2((at + side) * unit, pixel), UiStyle.NIGHT)
		for i in _step + 1:
			draw_rect(Rect2(Vector2(START + LINE[i]) * unit, pixel), UiStyle.CREAM)
		# The quill with its nib on the line's end.
		draw_texture(Marks.quill(), Vector2(START + LINE[_step] - Marks.QUILL_NIB) * unit)
