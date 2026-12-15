class_name StatsScreen
extends LedgerScreen
## areas: screen
## The stat sheet (WorldHud's sheet + statInfo): who the hero is, the pools
## and defenses, and the five stats with what each point would buy, spent
## here with E. C or Esc closes it. Over the sheet's words stand the pack's
## doll's attack, defence and weight, in its look (StatBlock, PIX-626).

## Attack, defence and the weight, built again as a point is spent.
var numbers: VBoxContainer


func _title() -> String:
	return "Stats"


func _intro() -> String:
	var points := GameState.hero.stat_points
	if Skills.beyond_open(GameState.hero):
		return Text.t("Your tree is whole: %d skill point%s to spend beyond it, below.") % [GameState.hero.skill_points, Text.s(GameState.hero.skill_points)]
	if points == 0:
		return Text.t("Every level brings %d stat points to spend.") % Bestiary.stat_points_per_level()
	# Only the shrine's keeper takes them back (PIX-331): free the first
	# time, then for gold, as the hint after the dawn says (PIX-571).
	return Text.t("%d stat point%s to spend. %s at the shrine can undo it: free once, then for gold.") % [points, Text.s(points), Npcs.by_id(Skills.FORGETTER, [])["name"]]


func _info() -> String:
	var hero := GameState.hero
	var pack := GameState.pack
	var path := HeroRules.walked(hero)
	var identity: String = HeroRules.path_node(path[-1])["name"] if not path.is_empty() else Catalog.role(hero.role_id)["name"]
	var resource := Skills.resource_label(hero.role_id)
	var lines: Array[String] = [
		"%s, %s" % [hero.hero_name, identity],
		Text.t("Lv %d %s") % [hero.level, Ranks.title(hero.role_id, hero.level)],
		"",
		Text.t("HP %d/%d    %s %d/%d") % [hero.hp, hero.stats["maxHp"], resource, hero.mp, hero.stats["maxMp"]],
	]
	# Armour sets worn (PIX-166): what each gives at the pieces worn.
	var sets := pack.set_counts()
	for set_id: String in sets:
		lines.append(Catalog.set_line(set_id, int(sets[set_id])))
	var about: Array[String] = []
	if selected < Skills.STATS.size():
		var stat: String = Skills.STATS[selected]
		var info := Skills.info(stat, hero, pack)
		about = [
			"%s %d" % [Text.t(Skills.ABBR[stat]), hero.stats[stat]], String(info["blurb"]),
			Text.t("Now: %s") % info["now"],
			# A point that changes nothing says so (PIX-639: DEX's card said
			# « powers bows, daggers and DEX skills » twice to a warrior).
			Text.t("With a point: %s") % info["next"] if info["next"] != info["now"] else Text.t("With a point: nothing for your weapon or skills yet"),
		]
	elif selected < rows.size():
		# A rank beyond the tree says what it buys before a point goes in
		# (PIX-631: Blood price said nothing until it was bought), in the
		# words its purchase says.
		var track: Dictionary = Skills.beyond_tracks()[selected - Skills.STATS.size()]
		about = [Text.t("%s: %s. %d/%d.") % [Text.t(track["name"]), Text.t(track["line"]), int(hero.beyond.get(track["id"], 0)), int(track["cap"])]]
	if about.is_empty():
		return "\n".join(lines)
	# Large text keeps who the hero is over the chosen row's words (PIX-442):
	# with the whole sheet they ran under the keys. On the row's own line,
	# as the numbers stand over them (PIX-626).
	if GameState.settings.large_text:
		about[0] = "%s, %s · %s" % [hero.hero_name, Text.t("Lv %d") % hero.level, about[0]]
		return "\n".join(about)
	lines.append("")
	lines.append_array(about)
	return "\n".join(lines)


## What E buys on the chosen row and how many points are left for it
## (PIX-484: "do it" said neither), "" with none to spend.
func _verb() -> String:
	var hero := GameState.hero
	if selected < Skills.STATS.size():
		# Its points named (PIX-639: the line over the sheet counted skill
		# points beyond the tree, and this the stat points, both « points »).
		return Text.t("spend a stat point (%d left)") % hero.stat_points if hero.stat_points > 0 else ""
	if selected < rows.size() and rows[selected]["enabled"]:
		return Text.t("spend a skill point (%d left)") % hero.skill_points
	return ""


## Its own key closes it too, and says so (PIX-388), as the pack's does.
func _footer() -> String:
	return super().replace("Esc  close", "{key:stats} / Esc  close")


func _rows() -> Array[Dictionary]:
	var hero := GameState.hero
	var rows_out: Array[Dictionary] = []
	# The stat the weapon in hand scales with is tagged; bare hands have none.
	var held := HeroRules.weapon_stat(GameState.pack) if not HeroRules.weapon(GameState.pack).is_empty() else ""
	for stat: String in Skills.STATS:
		rows_out.append({
			"icon": ItemIcons.stat(stat),
			"tag": Text.t("Weapon") if stat == held else "",
			"label": "%s  %d" % [Text.t(Skills.ABBR[stat]), hero.stats[stat]],
			# The gear's share after the value, in gold, as the doll shows it,
			# and a point to spend said in a word (PIX-639: a « +1 » here was
			# the point, and on the doll the gear's).
			"bonus": GameState.pack.granted_stat(stat),
			"note": Text.t("Raise") if hero.stat_points > 0 else "",
			"enabled": hero.stat_points > 0,
			"why": "No stat points to spend. Level up to earn more.",
			"action": _spend.bind(stat),
		})
	# Beyond a whole tree (PIX-217): its spare skill points buy ranks here.
	if Skills.tree_whole(hero):
		for track: Dictionary in Skills.beyond_tracks():
			var rank := int(hero.beyond.get(track["id"], 0))
			rows_out.append({
				"label": Text.t("Beyond the tree: %s") % Text.t(track["name"]),
				"note": "%d/%d" % [rank, int(track["cap"])],
				"enabled": Skills.can_buy_beyond(hero, track),
				"why": Text.t("Mastered.") if rank >= int(track["cap"]) else Text.t("No skill points to spend."),
				"action": _beyond.bind(track),
			})
	return rows_out


func _beyond(track: Dictionary) -> String:
	GameState.training.buy_beyond(track["id"])
	Sound.play("stat_point")
	return Text.t("%s: %s. %d/%d.") % [Text.t(track["name"]), Text.t(track["line"]), int(GameState.hero.beyond[track["id"]]), int(track["cap"])]


func _spend(stat: String) -> String:
	GameState.training.spend_stat_point(stat)
	Sound.play("stat_point")
	return Text.t("%s %d: %s") % [Text.t(Skills.ABBR[stat]), GameState.hero.stats[stat], Skills.readout(stat, GameState.hero, GameState.pack)]


func _open() -> void:
	closing_actions = [&"stats"]
	# On the stat the weapon asks for, whatever the role (PIX-442).
	selected = maxi(0, Skills.STATS.find(HeroRules.weapon_stat(GameState.pack)))
	# Opened by its own key, never by a talk's E: its row is chosen (PIX-486).
	resting = false
	super()
	# The numbers over the words, in the card but out of what scrolls, as
	# the counter keeps its Price and Gold (in the window, Large reading
	# text paged a mage's words).
	numbers = VBoxContainer.new()
	numbers.add_theme_constant_override("separation", StatBlock.GAP)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", UiStyle.GAP)
	info_card.add_child(column)
	var window := info_scroll.get_parent() as Control
	window.size_flags_vertical = Control.SIZE_EXPAND_FILL
	window.reparent(column)
	column.add_child(numbers)
	column.move_child(numbers, 0)
	_numbers()


func _refresh() -> void:
	super()
	_numbers()


func _numbers() -> void:
	if numbers == null:
		return
	Layout.clear(numbers)
	numbers.add_child(StatBlock.sheet(GameState.hero, GameState.pack))
