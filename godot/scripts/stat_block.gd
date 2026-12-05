class_name StatBlock
## areas: screen
## The hero's numbers in the kit's look (PIX-626: a bare list of lines read
## as cheap under the framed slots). Attack and defence are the headline,
## each its icon in the kit's slot and its value in the big type; strength,
## intelligence and dexterity a row under them, the gear's share a gold tag
## after each value; the weight a framed bar, calm under what the hero can
## carry, red and marked overloaded past it with what that costs. The pack's
## paper doll wears it whole, the Stats sheet its headline and weight on one
## line (`sheet`), and the counter's card the same icons on its numbers.

## The stats in the row under the headline, as the doll always showed them.
const ROW := ["strength", "intelligence", "dexterity"]
## Between the block's rows and cards: the doll has 178 px under its slots,
## and overloaded the block takes them all.
const GAP := 4


## What a swing hits for, as the doll always said it: the weapon's stat
## (worn grants in) and the weapon's damage, bare hands 2.
static func attack(hero: HeroState, pack: InventoryState) -> int:
	var weapon := HeroRules.weapon(pack)
	return HeroRules.effective_stat(hero, pack, HeroRules.weapon_stat(pack)) + (HeroRules.gear_damage(weapon) if not weapon.is_empty() else 2)


## The whole block, `width` wide: the headline, the row, the weight.
static func whole(hero: HeroState, pack: InventoryState, width: float) -> VBoxContainer:
	var block := _column(GAP)
	block.custom_minimum_size.x = width
	block.add_child(headline(hero, pack))
	block.add_child(row(hero, pack))
	block.add_child(weight(hero, pack))
	return block


## Attack and defence, side by side, each half the width.
static func headline(hero: HeroState, pack: InventoryState) -> HBoxContainer:
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override("separation", UiStyle.GAP)
	line.add_child(_headline("attack", "ATK", attack(hero, pack)))
	# Armour's own icon: the defence stat's shield is one share of it (the
	# Stats sheet showed the two numbers under one shield).
	line.add_child(_headline("armor", "DEF", HeroRules.total_defense(hero, pack)))
	return line


## One headline: its icon in the kit's plain slot (the gear slots' frame),
## its short name over its value in the big type.
static func _headline(icon_name: String, short: String, value: int) -> HBoxContainer:
	var cell := HBoxContainer.new()
	cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.add_theme_constant_override("separation", 8)
	var slot := PanelContainer.new()
	slot.add_theme_stylebox_override("panel", UiStyle.slot())
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(icon(icon_name))
	cell.add_child(slot)
	var words := _column(0)
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	words.add_child(UiStyle.strong(Text.t(short), UiStyle.TEXT, UiStyle.FADED))
	words.add_child(UiStyle.strong(str(value), UiStyle.BIG, UiStyle.INK))
	cell.add_child(words)
	return cell


## Strength, intelligence and dexterity, a third of the width each, on a
## card inked on the page as the pack's rows are: the stat's icon and its
## short name, faded, over its value in ink, the gear's share a gold tag
## after it (PIX-626's review: on the icon's corner it hid a third of the
## fist and stood over the card's rim). A third of the doll is 88 px: the
## icon beside a value and its tag is 105, so they stand a line apart.
static func row(hero: HeroState, pack: InventoryState) -> HBoxContainer:
	var line := HBoxContainer.new()
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override("separation", GAP)
	for stat: String in ROW:
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# Closer than a card's least margin (its rim and 2): the icon and the
		# words' line boxes have room of their own over the rim.
		var plate := UiStyle.box(UiStyle.CARD, UiStyle.RIM)
		plate.set_content_margin_all(4)
		plate.content_margin_top = 2
		plate.content_margin_bottom = 2
		card.add_theme_stylebox_override("panel", plate)
		# Its name in full and what it does under the mouse, as hero
		# creation says them; its tooltip samples crisp (PIX-384). The wheel
		# passes on to the Stats card's window.
		card.mouse_filter = Control.MOUSE_FILTER_PASS
		card.tooltip_text = Text.t(CreateScreen.STAT_NAMES[stat]) + "\n" + Text.t(Skills.BLURBS[stat])
		card.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var lines := _column(0)
		card.add_child(lines)
		var named := _centred(lines)
		named.add_child(icon(stat))
		var short := UiStyle.label(Text.t(Skills.ABBR[stat]), UiStyle.TEXT, UiStyle.FADED)
		short.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		named.add_child(short)
		var valued := _centred(lines)
		valued.add_child(UiStyle.strong(str(hero.stats[stat]), UiStyle.TEXT, UiStyle.INK))
		var granted := pack.granted_stat(stat)
		if granted > 0:
			valued.add_child(bonus(granted))
		line.add_child(card)
	return line


## The gear's share of a stat: "+1" in gold on the kit's dark tag (the tabs'
## counts'), after the value it adds to, on its line.
static func bonus(amount: int) -> Panel:
	var tag := UiStyle.tag("+%d" % amount)
	(tag.get_node("words") as Label).add_theme_color_override("font_color", UiStyle.GOLD)
	tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return tag


## The Stats card's numbers: attack, defence and the weight on one line
## (PIX-626's review: on two, a mage's words in Large reading text paged),
## the overloaded words under it.
static func sheet(hero: HeroState, pack: InventoryState) -> VBoxContainer:
	var block := weight(hero, pack)
	block.add_theme_constant_override("separation", GAP)
	var line := headline(hero, pack)
	var carried := block.get_child(0) as Control
	# The headline's halves keep what they need; the bar takes the rest.
	carried.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	carried.size_flags_stretch_ratio = 4
	block.remove_child(carried)
	line.add_child(carried)
	block.add_child(line)
	block.move_child(line, 0)
	return block


## What the pack weighs against what the hero can carry: the pack's icon, the
## kit's framed bar and the sum; past the limit the bar and the sum red and
## a line saying so and what it costs (Spoils: a chest with something in it
## stays shut). Its `said` meta is the report's carry=.
static func weight(hero: HeroState, pack: InventoryState) -> VBoxContainer:
	var carried := pack.carried_weight()
	var most := Skills.carry_capacity(hero, pack)
	var over := carried > most
	var block := _column(2)
	block.name = "carry"
	block.set_meta("said", "%d/%d%s" % [carried, most, " over" if over else ""])
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 8)
	line.mouse_filter = Control.MOUSE_FILTER_PASS
	line.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	line.tooltip_text = Text.t("Too heavy: a chest with something in it won't open until the pack is lighter. Each point of strength carries 3 more.") if over else Text.t("What the pack weighs, and what you can carry: each point of strength carries 3 more.")
	block.add_child(line)
	var art := icon("weight")
	art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(art)
	# The dock's XP gold while the pack is carried, its health red past it.
	var bar := _bar(float(carried) / maxi(1, most), HudDock.BARS["hp"] if over else HudDock.BARS["xp"])
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(bar)
	var sum := UiStyle.strong("%d/%d" % [carried, most], UiStyle.TEXT, UiStyle.LAMP if over else UiStyle.INK)
	sum.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(sum)
	if over:
		block.add_child(UiStyle.strong(Text.t("Overloaded: chests stay shut"), UiStyle.TEXT, UiStyle.LAMP))
	return block


## The kit's bar frame (the dock's), a dark trough and the fill lit along
## its top, `share` of it full, on whole art pixels.
static func _bar(share: float, colors: Array) -> Panel:
	var style := UiStyle.bar_frame()
	var frame := Panel.new()
	frame.add_theme_stylebox_override("panel", style)
	frame.custom_minimum_size = Vector2(0, HudDock.BAR.y)
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var trough := ColorRect.new()
	trough.color = UiStyle.WOOD_DARK
	trough.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(trough)
	var fill := ColorRect.new()
	fill.color = colors[0]
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(fill)
	var shine := ColorRect.new()
	shine.color = colors[1]
	shine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fill.add_child(shine)
	# Laid out once the row gives the frame its width.
	frame.resized.connect(func() -> void:
		var inset := Vector2(style.content_margin_left, style.content_margin_top)
		var inner := frame.size - inset - Vector2(style.content_margin_right, style.content_margin_bottom)
		trough.position = inset
		trough.size = inner
		fill.position = inset
		fill.size = Vector2(floorf(inner.x * clampf(share, 0.0, 1.0) / 2.0) * 2.0, inner.y)
		shine.size = Vector2(fill.size.x, 2)
	)
	return frame


## A stat's icon (Shade's, icons.json's `stats`), twice life size.
static func icon(stat: String) -> TextureRect:
	var art := TextureRect.new()
	art.texture = ItemIcons.stat(stat)
	art.custom_minimum_size = Vector2(32, 32)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return art


## A line of `lines`, its pieces side by side in its middle.
static func _centred(lines: VBoxContainer) -> HBoxContainer:
	var line := HBoxContainer.new()
	line.alignment = BoxContainer.ALIGNMENT_CENTER
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.add_theme_constant_override("separation", 4)
	lines.add_child(line)
	return line


static func _column(separation: int) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", separation)
	return column
