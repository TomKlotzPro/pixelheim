class_name StatBlock
## areas: screen
## The gear's share of a stat, as a ledger's rows say it (PIX-626).


## The gear's share of a stat: "+1" in gold on the kit's dark tag (the tabs'
## counts'), after the value it adds to, on its line.
static func bonus(amount: int) -> Panel:
	var tag := UiStyle.tag("+%d" % amount)
	(tag.get_node("words") as Label).add_theme_color_override("font_color", UiStyle.GOLD)
	tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return tag
