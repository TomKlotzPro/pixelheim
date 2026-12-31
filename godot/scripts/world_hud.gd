class_name Hud
extends Node
## areas: screen
## The HUD over the world: its layer, its pieces, and where each stands on the
## screen so that none covers another, which is asked here alone. What a piece
## says, and when, is its own script's: the first-time hints (HudHints), the
## title cards (HudCards), a door's nameplate (HudNameplate), the Next line and
## its lead (HudNext), the arrow toward it (HudArrow), the clock and its quill
## (SkyClock), the hero's dock (HudDock), the boss bar (BossBar). The message
## plate and the battle log stand on its layer too (Messages builds them).
## Which of GameState's signals reach it is the world's wiring.

var world: World
## The HUD's layer (over the glow's).
var root: CanvasLayer
var hints := HudHints.new(self)
var cards := HudCards.new(self)
var next := HudNext.new(self)
## Day/night tint, under the HUD widgets and over the world.
var sky_overlay: ColorRect
## A hurt's faint red at the screen's edges, over the tint.
var hurt_edge: HurtEdge
var arrow: HudArrow
## The hero's dock: health, resource, xp, gold, the screens.
var dock: HudDock
var boss_bar: BossBar
var nameplate: HudNameplate
## The boss slayer's edge while it lasts: a small plate at the top
## left, its time running down.
var edge_plate: PanelContainer
## The companion's name and health while he walks with the hero, and their
## animal's.
var companion_plate: CompanionPlate
var pet_plate: CompanionPlate
## The hour at the top right: a window on the sky and the time. A
## quest's run clock and a scene's keys stand under it (UNDER_CLOCK).
var clock_plate: SkyClock
const UNDER_CLOCK := 104.0
## The quill beside the clock: it writes as a moment is
## saved.
var quill: SkyClock.Quill
## Where a title card stands when nothing's in its way (stand_clear).
const CARD_TOP := 140.0
## The hero's figure about their feet, in the world's pixels: what a title
## card never stands on.
const HERO_BODY := Rect2(-8, -22, 16, 26)
## The gap a plate standing by another keeps.
const LINE_GAP := 6.0


## The Next line looks again as a talk closes: a quest handed in or taken
## moves it on with its plate (« Hand it in to Innkeeper Sela »
## stood under « Quest complete » until the next look, up to half a second).
func _ready() -> void:
	GameState.dialogue_closed.connect(next.talk_closed)


## The layer and its widgets, in the order they stand: the sky's tint, a
## hurt's red at the edges, the arrow, the dock, the boss bar, the battle log,
## the nameplate, the message plate, the objective line and the quill. Placed
## at once, and again as the window changes.
func build() -> void:
	var hud := CanvasLayer.new()
	# Over the glow's layer (LightRig.GLOW_LAYER), so it never blooms.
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
	# Under the HUD's words, just over the sky's tint and a hurt's red
	# (it stood on the battle log's line), and not before there is
	# somewhere to point.
	arrow = HudArrow.new()
	arrow.hud = self
	arrow.hide()
	hud.add_child(arrow)
	# The hero's dock along the bottom; the battle log floats above its left.
	dock = preload("res://scripts/hud_dock.gd").new()
	dock.world = world
	hud.add_child(dock)
	boss_bar = preload("res://scripts/boss_bar.gd").new()
	hud.add_child(boss_bar)
	world.messages.build_log(hud)
	nameplate = HudNameplate.new()
	nameplate.hud = self
	hud.add_child(nameplate)
	world.messages.build_plate(hud)
	next.build_line(hud)
	quill = SkyClock.Quill.new()
	hud.add_child(quill)
	root = hud
	place()
	get_tree().root.size_changed.connect(place)


## A first-time hint (HudHints.hint), asked for all over the game.
func hint(id: String, values := {}, key := "") -> void:
	hints.hint(id, values, key)


## The HUD's 1280x720 layout on the screen as it is: along the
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
	# (it ran under it).
	if Touch.enabled():
		world.messages.log_box.position.x = Touch.log_left(Touch.view_size(world), Touch.css(world, 1.0)) - root.offset.x
	_place_top()


## The Next line, the clock and its quill along the screen's own top, which on
## a screen taller than the layout (a tablet, a phone upright) is over it. A
## line kept through a boss's fight stands under the boss's bar, never on it.
func _place_top() -> void:
	var top := HudDock.EDGE.y - root.offset.y
	if next.objective_box != null:
		next.objective_box.position.y = top
		var bar := boss_bar.plate.get_rect()
		if boss_bar.showing() and next.line_kept() and next.objective_box.get_rect().intersects(bar):
			next.objective_box.position.y = bar.end.y + LINE_GAP
	if clock_plate != null:
		clock_plate.position = Vector2(1280 - HudDock.EDGE.x - clock_plate.size.x, top - 4.0)
		# The quill just left of it, on its middle.
		quill.position = Vector2(clock_plate.position.x - 4 - quill.size.x, top + roundf((clock_plate.size.y - quill.size.y) / 4.0) * 2.0)


## The words over the world this frame: the Next line's, where a message, the
## log and the pieces along the top stand now, then the line's fade.
func update_objective() -> void:
	next.update_line()
	_place_words()
	_place_top()
	next.fade_line()


## A message and the log stand over the dock, never on it.
func _place_words() -> void:
	var messages: Messages = world.messages
	# A message stands over the dock and grows upward, so a long one (a
	# barred gate, a quest's words) never runs under it. Fitted from the
	# moment it is up, before it shows (the first of a session, not
	# laid out yet, stood a screen high as it faded in).
	var under: float = world.camera_rig.dock_top()
	if messages.up():
		messages.fit()
	# And over a companion's line, or their animal's, where it runs that far.
	if dock != null and dock.plate.company.visible and messages.message_box.position.x < dock.plate.company.get_global_rect().end.x + LINE_GAP:
		under = minf(under, dock.plate.corner_top())
	messages.message_box.position.y = under - LINE_GAP - messages.message_box.size.y
	# The battle log stands on the dock, or on a message, and grows
	# upward, so a long kill never runs into either.
	if messages.message_box.modulate.a > 0.0:
		under = messages.message_box.position.y
	if dock != null:
		under = minf(under, dock.plate.corner_top())
	messages.log_box.reset_size()
	messages.log_box.position.y = under - LINE_GAP - messages.log_box.size.y


## A card at CARD_TOP, or as near as it stands clear (_card_clear_of).
func stand_clear(card: Control) -> void:
	var at := Rect2(Vector2(card.position.x, CARD_TOP), card.size)
	card.position.y = TextBudget.spot(_card_clear_of(), at, 14.0, words_top() - 6.0, 6.0)


## The card up keeps off the hero (« Pixelheim », placed as the
## town was entered and before the camera had come to the hero, stood on
## them at the gate): each frame, moved only once the hero's figure meets
## it, or a foe's label does, so it never drifts about.
func update_card() -> void:
	cards.give_way_to_a_fight()
	if not cards.card_up():
		return
	var plate := cards.last_card.get_rect().grow(6.0)
	# Off a foe's label too, but only out of a fight: in one the
	# foes run about, and the card would be moved about by them. A villager's
	# mark counts where it is placed, not here: on the square it never stood still.
	var on_label := world.foes != null and not world.foes.in_fight() and _foe_labels().any(func(label: Rect2) -> bool: return plate.intersects(label))
	if on_label or (world.player != null and plate.intersects(hero_on_screen())) or _door_plate().intersects(plate) or _on_the_bar().intersects(plate):
		stand_clear(cards.last_card)


## What a title card stands clear of, on the screen: the boss bar while it
## shows, how far what rises over the world may yet go (WorldFx.reach), the
## hero, the foes' level tags and names (« The Whispering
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
	taken.append_array(folk_marked())
	if _on_the_bar().has_area():
		taken.append(_on_the_bar())
	# What lies down under it: a boss's fall says so while its body dissolves.
	for foe: Enemy in get_tree().get_nodes_in_group("mobs"):
		if (foe.dying or foe.stood_down) and Bestiary.fights_like_boss(foe.fighter):
			taken.append(to_screen(foe.drawing.figure()))
	# A door's plate (« The Old Kings' Hoard » stood on the way
	# out's « Up to the mountain road »).
	if _door_plate().has_area():
		taken.append(_door_plate())
	if next_rect().has_area():
		taken.append(next_rect())
	return taken


## The boss on the bar as it stands on the screen, or nothing: Fafnyr lands
## under his own name, and the card hid his first wind-up.
func _on_the_bar() -> Rect2:
	var foe: Enemy = boss_bar.target as Enemy if boss_bar.following() and is_instance_valid(boss_bar.target) else null
	return to_screen(foe.drawing.figure()) if foe != null and foe.drawing != null else Rect2()


## Where the Next line stands while it shows, or nothing.
func next_rect() -> Rect2:
	return next.objective_box.get_rect() if next.objective_box != null and next.objective_box.visible and next.objective_box.modulate.a > 0.0 else Rect2()


## Where the plate of the door the hero stands by is, or nothing.
func _door_plate() -> Rect2:
	return nameplate.get_global_rect() if nameplate != null and nameplate.visible and nameplate.nameplate_door != Vector2i(-1, -1) else Rect2()


## The villagers wearing a mark, with it (Npc.marked), on the screen.
func folk_marked() -> Array[Rect2]:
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
## rises there to stay under (WorldFx.keep_clear): the boss bar
## while it shows, a title card, the Next line, the clock and the quill (a
## long name won ran under them); and the screen's own top (a cloak won
## there had its name cut).
func plates_over() -> Array[Rect2]:
	var plates: Array[Rect2] = []
	if root == null:
		return plates
	plates.append(to_world(Rect2(0.0, 0.0, get_viewport().get_visible_rect().size.x, 0.0)))
	if boss_bar.following():
		plates.append(to_world(boss_bar.plate.get_global_rect()))
	if cards.card_up():
		plates.append(to_world(cards.last_card.get_global_rect()))
	if next_rect().has_area():
		plates.append(to_world(next_rect()))
	for piece: Control in [clock_plate, quill]:
		if piece != null and piece.is_visible_in_tree():
			plates.append(to_world(piece.get_global_rect()))
	return plates


## A rect in the world where it shows on the HUD's layer, and back.
func to_screen(rect: Rect2) -> Rect2:
	var shown := get_viewport().get_canvas_transform() * rect
	return Rect2(shown.position - root.offset, shown.size)


func to_world(rect: Rect2) -> Rect2:
	return get_viewport().get_canvas_transform().affine_inverse() * Rect2(rect.position + root.offset, rect.size)


## Whether `rect`, in the world, stands behind the door's plate up now
## (the E cap over a signpost or the house door's sign, under it).
func behind_plate(rect: Rect2) -> bool:
	return _door_plate().has_area() and to_screen(rect).intersects(_door_plate())


## The foot of that plate in the world.
func plate_foot() -> float:
	return to_world(_door_plate()).end.y


## The hero's figure on the HUD's layer (HERO_BODY about their feet).
func hero_on_screen() -> Rect2:
	return to_screen(Rect2(world.player.global_position + HERO_BODY.position, HERO_BODY.size))


## Where the HUD's words begin (`words_top`) in the world, for what stands
## in the world and must stay out of them (the E prompt).
func words_top_in_world() -> float:
	return to_world(Rect2(0.0, words_top(), 0.0, 0.0)).position.y


## The top of the HUD's words over the dock, or the dock's: a
## message's plate while it shows, the battle log while it holds a line (the
## floor's name on entering it, which the arrow stood on). Only a plate laid
## out on the screen counts (one not laid out yet, its wrapping
## words measured at no width, stood far over the top and the arrow's area
## came out negative).
func words_top() -> float:
	var top: float = world.camera_rig.dock_top() if world.camera_rig != null else 720.0
	var messages: Messages = world.messages
	if messages != null and messages.message_box.modulate.a > 0.0 and messages.message_box.position.y >= 0.0:
		top = minf(top, messages.message_box.position.y)
	if messages != null and messages.log_box.size.y > 0.0 and messages.log_box.position.y >= 0.0:
		top = minf(top, messages.log_box.position.y)
	return top


## Where the dock, the clock and the quill stand while the HUD shows:
## what a screen's words keep off (Layout.over). The quill's
## place counts while it waits, since any moment's save writes there.
func shown() -> Array[Rect2]:
	var out: Array[Rect2] = []
	if root == null or not root.visible:
		return out
	out = dock.pieces()
	for piece: Control in [clock_plate, quill]:
		if piece != null and (piece == quill or piece.is_visible_in_tree()):
			out.append(piece.get_global_rect())
	for at in out.size():
		out[at].position += root.offset
	return out


## The boss slayer's edge at the top left while it lasts, its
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
	edge_plate.position = Vector2(HudDock.EDGE.x, next.objective_box.get_rect().end.y + LINE_GAP)


## The companion's name and health, over the hero's own bars, and their
## animal's; gone with them.
func update_companion() -> void:
	companion_plate = _line_of(world.companion, companion_plate)
	pet_plate = _line_of(world.pet, pet_plate)
	if pet_plate != null:
		# It rests with the skills in calm play, but hurt.
		pet_plate.modulate.a = 1.0 if world.pet.share() < 1.0 else dock.skills_row.modulate.a


func _line_of(who: Companion, plate: CompanionPlate) -> CompanionPlate:
	if root == null:
		return plate
	var company := dock.plate.company
	if who == null:
		if plate != null:
			plate.free()
			company.visible = company.get_child_count() > 0
			dock.plate.reset_size()
		return null
	if plate == null:
		plate = CompanionPlate.new()
		company.add_child(plate)
		company.show()
	plate.show_of(who)
	return plate


## The clock as the steps stand, or at `steps` (the dawn's);
## redrawn only when the minute turns.
func update_clock(steps := -1.0) -> void:
	if root == null:
		return
	if steps < 0.0:
		steps = GameState.world.steps
	if clock_plate == null:
		clock_plate = SkyClock.new()
		root.add_child(clock_plate)
		_place_top()
	clock_plate.show_hour(DayNight.clock(steps), DayNight.is_night(steps), Seasons.now(GameState))


func on_hp_changed(hp: int, max_hp: int) -> void:
	dock.refresh()
	# Hurt with a potion on them, on the first night or after: the key that
	# drinks it, once.
	if hints.hint_there("heal"):
		hint("heal")


## A save made (GameState.saved): a moment's has the quill
## write, a night's sleep's with "Saved" under it; the quiet ones, every
## few seconds as the hero walks, show nothing, or it would never stop.
func on_saved(how: int) -> void:
	if how != GameState.QUIET and quill != null:
		quill.write(how == GameState.SLEPT)
