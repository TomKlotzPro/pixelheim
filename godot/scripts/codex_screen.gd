class_name CodexScreen
extends Screen
## areas: screen
## The codex (Codex.tsx): the trophy case. Masteries shows each monster
## family's kills, the Slayer tier earned and what the next teaches; the
## Bestiary shows every monster whose family the hero has met (and, once
## seen, its kind's trick in a line where its family stood: PIX-489), and of the rest only where
## they live. A/D switch tabs, B or Esc closes. The world
## holds still.

const TABS := ["Masteries", "Bestiary"]
## The card, laid out as the counter's pages are (PIX-388): under the
## title's line, the tabs on its top edge.
const CARD := Rect2(80, 136, 1120, 500)
## The bestiary a page at a time (PIX-213: 32 kinds ran off the screen),
## eleven rows (PIX-692: met far down the Kings' Deep, the tricks wrapping
## round the longer numbers, twelve ran a French page 49 px tall).
const PAGE_ROWS := 11
## A Bestiary row's columns (PIX-692: TIP_ROOM repeated them as bare
## numbers): the portrait's square, the name's and the numbers' widths, and
## the gap between each two.
const PORTRAIT := 28
const NAME_WIDTH := 220
const NUMBERS_WIDTH := 360
const ROW_GAP := 12
## What a met row leaves its trick: the card's inside less the portrait, the
## name and the numbers, and the gaps between them.
const TIP_ROOM := CARD.size.x - 2 * UiStyle.INSET - (PORTRAIT + NAME_WIDTH + NUMBERS_WIDTH + 3 * ROW_GAP)

var tab := 0
var page := 0
var body: VBoxContainer
var tabs_row: HBoxContainer


func _open() -> void:
	closing_actions = [&"codex"]
	layer = 5
	dim()
	add_child(UiStyle.title("Codex"))
	add_child(UiStyle.label("Every kill teaches. Families over faces.", 13, UiStyle.DUSK, Vector2(80, 66)))
	tabs_row = HBoxContainer.new()
	tabs_row.position = Vector2(CARD.position.x + UiStyle.INSET, CARD.position.y - 36)
	tabs_row.custom_minimum_size.y = 36
	tabs_row.add_theme_constant_override("separation", 4)
	add_child(tabs_row)
	var card := PanelContainer.new()
	card.position = CARD.position
	card.custom_minimum_size = CARD.size
	card.add_theme_stylebox_override("panel", UiStyle.window(UiStyle.INSET))
	add_child(card)
	body = VBoxContainer.new()
	body.add_theme_constant_override("separation", 4)
	card.add_child(body)
	add_child(UiStyle.screen_footer("{key:move_left}/{key:move_right}  tabs      {key:move_up}/{key:move_down}  page      {key:codex} / Esc  close"))
	_show()


func _show() -> void:
	Layout.clear(tabs_row)
	Layout.clear(body)
	for index in TABS.size():
		var chip := PanelContainer.new()
		chip.add_theme_stylebox_override("panel", UiStyle.tab(index == tab))
		chip.set_meta("chosen", index == tab)  # what play.py's `focus` reads (PlayBridge.chosen)
		chip.add_child(UiStyle.label(TABS[index], 16, UiStyle.plank_ink(index == tab)))
		tabs_row.add_child(chip)
	if tab == 0:
		_masteries()
	else:
		_bestiary()


## Each family: kills, the tier earned, a bar toward the next and its bonus.
func _masteries() -> void:
	var names := Bestiary.family_names()
	var tiers := Bestiary.mastery_tiers()
	var mastery: Variant = GameState.hero.mastery
	for family: String in names:
		var kills: int = (mastery as Dictionary).get(family, 0) if mastery is Dictionary else 0
		var tier := Bestiary.mastery_tier(mastery, family)
		var next: Dictionary = tiers[tier] if tier < tiers.size() else {}
		var line := HBoxContainer.new()
		# Its title once one is earned, in gold (PIX-657: « Beasts   Slayer I »).
		var name := UiStyle.label(Bestiary.slayer(family, tier) if tier > 0 else String(names[family]), 16, UiStyle.LAMP if tier > 0 else UiStyle.INK)
		name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(name)
		line.add_child(UiStyle.label(Text.t("%d slain") % kills, 15, UiStyle.FADED))
		body.add_child(line)
		var track := ColorRect.new()
		track.color = UiStyle.RIM
		track.custom_minimum_size = Vector2(CARD.size.x - 2 * UiStyle.INSET, 5)
		var fill := ColorRect.new()
		fill.color = UiStyle.LAMP
		var share := 1.0 if next.is_empty() else minf(1.0, float(kills) / int(next["kills"]))
		fill.size = Vector2((CARD.size.x - 2 * UiStyle.INSET) * share, 5)
		track.add_child(fill)
		body.add_child(track)
		var note := ""
		if tier > 0:
			note = Text.t("+%d%% damage against them. ") % roundi(float(tiers[tier - 1]["bonus"]) * 100)
		# Before the first tier the note says what the bonus is too (PIX-456).
		var more := Text.t("%d more for +%d%%.") if tier > 0 else Text.t("%d more for +%d%% damage against them.")
		note += Text.t("Nothing left to teach you.") if next.is_empty() else more % [
			int(next["kills"]) - kills, roundi(float(next["bonus"]) * 100),
		]
		body.add_child(UiStyle.label(note, 13, UiStyle.FADED))
		var gap := Control.new()
		gap.custom_minimum_size = Vector2(0, 8)
		body.add_child(gap)


static func pages() -> int:
	return ceili(Bestiary.monster_ids().size() / float(PAGE_ROWS))


## Every monster, in the bestiary's order, a page at a time: the met ones
## in full.
func _bestiary() -> void:
	var mastery: Variant = GameState.hero.mastery
	page = clampi(page, 0, pages() - 1)
	var count := pages()
	var turn := UiStyle.label(Text.t("Page %d of %d") % [page + 1, count], 13, UiStyle.FADED)
	turn.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	body.add_child(turn)
	for monster_id: String in Bestiary.monster_ids().slice(page * PAGE_ROWS, (page + 1) * PAGE_ROWS):
		var monster: Dictionary = Bestiary.monster(monster_id)
		var family: String = Bestiary.family_of(monster_id)
		# Met by its kind, not its family (PIX-188); a save from before keeps
		# the family's word for it.
		var met_at := int(GameState.progression.met.get(monster_id, 0))
		var met: bool = met_at > 0 or (GameState.progression.met.is_empty() and family != "" and mastery is Dictionary and int((mastery as Dictionary).get(family, 0)) > 0)
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", ROW_GAP)
		line.custom_minimum_size = Vector2(0, PORTRAIT)
		line.add_child(_portrait(monster_id, met))
		if met:
			var name := UiStyle.label(monster["name"], 15, UiStyle.INK)
			name.custom_minimum_size = Vector2(NAME_WIDTH, 0)
			line.add_child(name)
			# Its numbers where it was met: a floor slime as strong as the floor
			# made it; its XP what a kill pays this hero now (PIX-494).
			var level := maxi(int(monster["level"]), met_at)
			var seen: Dictionary = Bestiary.lifted(monster, level - int(monster["level"])) if level > int(monster["level"]) else monster
			var numbers := UiStyle.label(
				Text.t("Lv %d  HP %d  ATK %d  DEF %d  %d XP") % [level, roundi(float(seen["maxHp"]) * Bestiary.health_scale(level)), seen["attack"], seen["defense"], Bestiary.xp_shown(monster_id, seen, GameState.hero.level)],
				14, UiStyle.INK
			)
			numbers.custom_minimum_size = Vector2(NUMBERS_WIDTH, 0)
			line.add_child(numbers)
			# Its trick in a line, once the hero has seen it (PIX-489), where its
			# family stood: the row has room for one, and Masteries has the families.
			# A long one wraps in what the row leaves (PIX-690: the Goblin
			# Digger's French pushed the card to the screen's edge), less what
			# the numbers of a kind met deep down take past their column
			# (PIX-692: met at 99, the orc's French ran the card 49 px wide).
			if monster_id in GameState.progression.tricks:
				var room := TIP_ROOM - maxf(Layout.words_width(numbers) - NUMBERS_WIDTH, 0.0)
				line.add_child(Layout.narrowed(UiStyle.label(Tricks.says(monster_id), 14, UiStyle.INK), room))
			else:
				line.add_child(UiStyle.label(Bestiary.family_names()[family], 14, UiStyle.FADED))
		else:
			# Where it lives, not one sentence down the page (PIX-456); a foe of
			# no pack (a boss) keeps its secret. A verb every region's name
			# takes (PIX-689: « Found in the Saltmere coast »).
			var places := Bestiary.where_found(monster_id)
			line.add_child(UiStyle.label(Text.t("Roams %s.") % ", ".join(places.slice(0, 2)) if not places.is_empty() else "???", 14, UiStyle.FADED))
		body.add_child(line)


## The monster's first idle frame, or its silhouette while unmet.
func _portrait(monster_id: String, met: bool) -> Control:
	var spec := PunyArt.monster(monster_id)
	var frames := PunyArt.frames(spec)
	var icon := TextureRect.new()
	icon.texture = frames.get_frame_texture(PunyArt.pick(frames, "idle", "down"), 0)
	icon.custom_minimum_size = Vector2(PORTRAIT, PORTRAIT)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.modulate = Color(spec.get("tint", Color.WHITE)) if met else Color(0, 0, 0, 0.8)
	return icon


func _command(event: InputEvent) -> Callable:
	var command := Callable()
	if event.is_action_pressed("move_left") or event.is_action_pressed("move_right"):
		command = func() -> void:
			tab = 1 - tab
			Sound.play("ui_page")
			_show()
	elif tab == 1 and (event.is_action_pressed("move_up") or event.is_action_pressed("move_down")):
		var step := -1 if event.is_action_pressed("move_up") else 1
		if page + step >= 0 and page + step < pages():
			command = func() -> void:
				page += step
				Sound.play("ui_page")
				_show()
	return command
