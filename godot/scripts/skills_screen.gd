class_name SkillsScreen
extends Screen
## areas: rank screen
## The skill tree (SkillTree.tsx): once the hero has ranked, the Path Graph on
## top (six identities, walked edges lit, a pending step to claim), then the
## role's three branches of six tiers (PIX-190 added the last two, open at
## 11 and 14 since PIX-233), one line a node, the selected one in full below.
## Arrows move across the grid, E learns a node or walks a path, 1-6 puts a
## known skill on that key of the dock, K or Esc closes. The world holds
## still meanwhile.

const TIER_BADGES := ["I", "II", "III", "IV", "V", "VI"]
## The page, between the title's margins and clear of the lines over it
## (PIX-388: its edges ran tight on the kit's frame); the tree stands its
## inset in, three columns a gap apart.
const PAGE := Rect2(80, 92, 1120, 556)
const TOP := PAGE.position.y + UiStyle.INSET
const COLUMN_X := [104, 467, 830]
const PATH_CARD := Vector2(346, 56)
const NODE_CARD := Vector2(346, 40)
## An icon's art across, in a node's row.
const ICON := 32.0

## Grid cell -> {kind: "path"|"node", entry}; cells (col, row): the path
## graph on rows 0-1 (branch a, b), the tree's tiers on rows 2-7.
var cells := {}
var selected := Vector2i(0, 2)
var view: Control
var details: Label
## Its window at the page's foot: two lines, paged past that (PIX-484: the
## description stayed small with Large reading text; the tree's rows then
## close up to leave two lines of the big type their room).
var reader: ScrollContainer
var footer: HBoxContainer
var status: Label


func _open() -> void:
	closing_actions = [&"skills"]
	layer = 5
	dim()
	# The paths are written on one page; the details read below it.
	add_child(UiStyle.page(PAGE))
	# The tree is drawn on the 1280x720 canvas the screen is laid out on
	# (PIX-230): anchored to the whole view instead, it ran past a phone's
	# view by the offset that centres the screen in it.
	view = Control.new()
	view.size = Touch.DESIGN
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(view)
	# The selected card in full, on the page under the tree (one line a node
	# leaves the room).
	details = UiStyle.label("", UiStyle.reading(13), UiStyle.INK)
	reader = Layout.reader(details, PAGE.size.x - 2 * UiStyle.INSET)
	reader.get_v_scroll_bar().changed.connect(_set_footer)
	add_child(reader)
	# Clear of the title's end in French (« Compétences »).
	status = UiStyle.label("", 14, UiStyle.GOLD, Vector2(330, 30))
	status.custom_minimum_size = Vector2(650, 0)
	add_child(status)
	_set_footer()
	var rule := UiStyle.label("A point each level, one more each rank.", 13, UiStyle.DUSK, Vector2(PAGE.end.x - 416, 6))
	rule.custom_minimum_size = Vector2(416, 0)
	rule.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(rule)
	# Start on the first pending path step, else the first learnable node.
	_layout()
	for cell: Vector2i in cells:
		if _claimable(cells[cell]):
			selected = cell
			break
	if not _claimable(cells.get(selected, {})):
		for cell: Vector2i in cells:
			if cells[cell]["kind"] == "node" and Skills.can_buy(GameState.hero, cells[cell]["entry"]):
				selected = cell
				break
	_layout()


func _layout() -> void:
	Layout.clear(view)
	cells = {}
	var hero := GameState.hero
	view.add_child(UiStyle.title("Skills"))
	var points := hero.skill_points
	var count := UiStyle.label(
		Text.t("%d skill point%s") % [points, Text.s(points)], 18, UiStyle.GOLD if points > 0 else UiStyle.DUSK,
		Vector2(PAGE.end.x - 400, 30)
	)
	count.custom_minimum_size = Vector2(400, 0)
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	view.add_child(count)
	# A whole tree's points go beyond it, in Stats (PIX-217); a point with
	# nothing to buy yet says when the next skills open (PIX-233). Right
	# under the count, over the page.
	var waiting := Skills.next_skills_note(hero)
	if Skills.beyond_open(hero):
		waiting = Text.t("The tree is whole: spend them beyond it, in Stats.")
	if waiting != "":
		var note := UiStyle.label(waiting, 14, UiStyle.DUSK, Vector2(PAGE.end.x - 640, 56))
		note.custom_minimum_size = Vector2(640, 0)
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		view.add_child(note)
	var top := TOP
	if HeroRules.rank_index(hero.level) >= 1:
		_path_graph(hero)
		top = TOP + 160
	var tree := Skills.tree(hero.role_id)
	for branch in 3:
		var nodes := tree.filter(func(entry: Dictionary) -> bool: return int(entry["branch"]) == branch)
		nodes.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["tier"] < b["tier"])
		var root: Dictionary = nodes[0]
		var head: String = root["skill"]["name"] if root.has("skill") else root["name"]
		view.add_child(UiStyle.label(Text.t("Path of %s") % head, 16, UiStyle.LAMP, Vector2(COLUMN_X[branch], top)))
		for entry: Dictionary in nodes:
			var cell := Vector2i(branch, 2 + int(entry["tier"]))
			cells[cell] = {"kind": "node", "entry": entry}
			var card := _node_card(entry, cell == selected)
			card.position = Vector2(COLUMN_X[branch], top + 24 + int(entry["tier"]) * (NODE_CARD.y + (1 if GameState.settings.large_text else 5)))
			view.add_child(card)
	_describe()


## The six identities: columns are ranks, edges are the ascensions allowed.
func _path_graph(hero: HeroState) -> void:
	var pending := Ranks.pending_tier(hero)
	var walked := HeroRules.walked(hero)
	var nodes: Array = Bestiary.path_nodes().filter(
		func(node: Dictionary) -> bool: return node["roleId"] == hero.role_id
	)
	view.add_child(UiStyle.label(
		"Your ascension demands a path" if pending > 0 else "The Path Graph", 16, UiStyle.LAMP, Vector2(COLUMN_X[0], TOP)
	))
	if not walked.is_empty():
		var identity := HeroRules.path_node(walked[-1])
		# Who they walk as, short enough for its one line in any language
		# (PIX-482: the path's whole blurb stood here, cut at the page's edge;
		# French's longest needs three lines of a row that has one). The
		# blurb is the card's, read under the tree when it's chosen. Wrapped,
		# so words that did run long would never be cut.
		var walking := UiStyle.label(Text.t("You walk the path of the %s.") % identity["name"], 13, UiStyle.FADED, Vector2(COLUMN_X[1], TOP + 2))
		view.add_child(Layout.wrapped(walking, COLUMN_X[2] + PATH_CARD.x - COLUMN_X[1]))
	var at := func(node: Dictionary) -> Vector2:
		return Vector2(COLUMN_X[int(node["tier"]) - 1], TOP + 24 + (0 if node["branch"] == "a" else PATH_CARD.y + 12))
	for node: Dictionary in nodes:
		for from_id: String in node["from"]:
			var from := HeroRules.path_node(from_id)
			var line := Line2D.new()
			line.width = 2
			var lit: bool = from_id in walked and node["id"] in walked and walked.find(node["id"]) == walked.find(from_id) + 1
			line.default_color = UiStyle.LAMP if lit else Color(UiStyle.RIM, 0.9)
			line.add_point(at.call(from) + Vector2(PATH_CARD.x, PATH_CARD.y / 2))
			line.add_point(at.call(node) + Vector2(0, PATH_CARD.y / 2))
			view.add_child(line)
	for node: Dictionary in nodes:
		var cell := Vector2i(int(node["tier"]) - 1, 0 if node["branch"] == "a" else 1)
		cells[cell] = {"kind": "path", "entry": node}
		var card := _path_card(node, walked, cell == selected)
		card.position = at.call(node)
		view.add_child(card)


func _path_card(node: Dictionary, walked: Array, chosen: bool) -> Control:
	var current: bool = not walked.is_empty() and walked[-1] == node["id"]
	# Whether this step waits to be walked now: decided apart from the words
	# shown, which are in the player's language.
	var claim: bool = not current and node["id"] not in walked and _claimable({"kind": "path", "entry": node})
	var state := Text.t("Current") if current else (Text.t("Walked") if node["id"] in walked else (Text.t("Walk this path") if claim else Text.t("Rank %d") % node["tier"]))
	if current and _key_of("path") > 0:
		state = Text.t("Current · key %d") % _key_of("path")
	var lit: bool = current or node["id"] in walked or claim
	var panel := _panel(PATH_CARD, chosen, lit)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 2)
	panel.add_child(lines)
	var head := HBoxContainer.new()
	var name := UiStyle.label(node["name"], 15, UiStyle.LAMP if current else (UiStyle.INK if lit else UiStyle.FADED))
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(name)
	head.add_child(UiStyle.label(TIER_BADGES[int(node["tier"]) - 1], 13, UiStyle.FADED))
	lines.add_child(head)
	lines.add_child(UiStyle.label(state, 12, UiStyle.LAMP if claim else UiStyle.FADED))
	return panel


## One line a node: its tier and name, and on the right what it is or what
## it waits for - its key once it's on the dock.
func _node_card(entry: Dictionary, chosen: bool) -> Control:
	var hero := GameState.hero
	var owned: bool = entry["id"] in hero.skill_nodes
	var buyable := Skills.can_buy(hero, entry)
	var panel := _panel(NODE_CARD, chosen, owned or buyable)
	# Two pixels of the right margin, for French's longest names (the left's
	# holds the icon's overhang).
	panel.get_theme_stylebox("panel").content_margin_right = 6
	var head := HBoxContainer.new()
	# A clear gap: a longer language's name clips before it meets the tag.
	head.add_theme_constant_override("separation", 6)
	panel.add_child(head)
	# The icon of a skill one can cast (PIX-442); upgrades and passives keep
	# the room empty, so every name stands on one edge.
	var icon := UiStyle.row_icon(ItemIcons.skill(entry["skill"]["name"]) if entry.has("skill") else null)
	# Out of reach, faded as its name is and as the dock fades a slot.
	icon.modulate.a = 1.0 if owned or buyable else 0.55
	# The art's whole width (PIX-543): overhanging its room, it met the row's
	# frame on one side and the numeral on the other.
	icon.custom_minimum_size.x = ICON
	(icon.get_child(0) as Control).position.x = 0
	head.add_child(icon)
	# One numeral a name (PIX-543): the row's says the tier, so an upgrade's
	# own ("Power Strike II" on row II) isn't said twice.
	var badge: String = TIER_BADGES[int(entry["tier"])]
	var name := UiStyle.label(
		"%s %s" % [badge, String(entry["name"]).trim_suffix(" " + badge)], 15,
		UiStyle.LAMP if owned else (UiStyle.INK if buyable else UiStyle.FADED)
	)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(Layout.ellipsis(name))
	if owned and _key_of(entry["id"]) > 0:
		# The key as the dock shows it, a digit on a tag: the word cut French names.
		var key := UiStyle.tag(str(_key_of(entry["id"])))
		key.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		head.add_child(key)
		return panel
	# In lower case like the card's other tags, and narrower for it.
	var tag := _kind_label(entry["kind"]).to_lower()
	if not owned:
		tag = Text.t("1 pt") if buyable else (Text.t("Lv %d") % Skills.tier_level(entry) if hero.level < Skills.tier_level(entry) else Text.t("locked"))
	head.add_child(UiStyle.label(tag, 12, UiStyle.LAMP if owned or buyable else UiStyle.FADED))
	return panel


## What a node is, as its tag says it.
static func _kind_label(kind: String) -> String:
	match kind:
		"active":
			return Text.t("SKILL")
		"upgrade":
			return Text.t("UPGRADE")
		"passive":
			return Text.t("PASSIVE")
	return kind.to_upper()


## The dock key (1-6) a skill sits on, 0 if none.
func _key_of(key: String) -> int:
	var index := Skills.dock_keys(GameState.hero).find(key)
	return index + 1 if index >= 0 and not Skills.docked(GameState.hero)[index].is_empty() else 0


## A skill's cost and punch, as the web prints it; a heal's, what it restores
## in this hero's hands, its upgrades in.
func _numbers(entry: Dictionary) -> String:
	if not entry.has("skill"):
		return ""
	var skill := Skills.priced(GameState.hero, (entry["skill"] as Dictionary).duplicate())
	if skill["kind"] == "heal":
		for known: Dictionary in Skills.hero_skills(GameState.hero):
			if known["key"] == entry["id"]:
				skill = known
		return "%s · %s %s" % [Text.t("heals %d") % Skills.heal_power(GameState.hero, GameState.pack, skill), skill["mpCost"], Skills.resource_label(GameState.hero.role_id)]
	var verb := "damage" if skill["kind"] == "damage" else ""
	if verb == "":
		return ""
	if skill.get("area", false):
		verb = "damage to every foe in reach"
	var cost := "%s %s" % [skill["mpCost"], Skills.resource_label(GameState.hero.role_id)]
	if skill.get("hpCost", 0) > 0:
		cost += Text.t(" + %d HP") % skill["hpCost"]
	return Text.t("%sx %s %s · %s") % [Text.decimal(float(skill["multiplier"])), Text.t(Skills.ABBR.get(skill["stat"], skill["stat"])), Text.t(verb), cost]


func _panel(size: Vector2, chosen: bool, lit: bool) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = size
	panel.size = size
	var fill := UiStyle.CARD if lit else Color(UiStyle.CARD, 0.55)
	panel.add_theme_stylebox_override("panel", UiStyle.box(fill, UiStyle.LAMP if chosen else UiStyle.RIM, 8))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return panel


func _claimable(cell: Dictionary) -> bool:
	if cell.is_empty() or cell["kind"] != "path":
		return false
	return Ranks.path_choices(GameState.hero).any(func(node: Dictionary) -> bool: return node["id"] == cell["entry"]["id"])


## The keys along the bottom, the description's page keys first while it
## runs long, in the caps of the hands on the game (PIX-487), and only
## those that act on the chosen card (PIX-484): E where it learns a skill
## or walks a path, 1-6 where a key can take it. Every card's keys and the
## page's ran a path's footer off the canvas in a long tongue, the big type.
func _set_footer() -> void:
	var cell: Dictionary = cells.get(selected, {})
	var acts := ""
	if _claimable(cell):
		acts = "{key:interact}  walk      "
	elif cell.get("kind", "") == "node" and Skills.can_buy(GameState.hero, cell["entry"]):
		acts = "{key:interact}  learn      "
	if _docked_as(cell) != "":
		acts += "1-6  set key      "
	footer = UiStyle.refooted(self, footer, Layout.footer_for(reader,
		"Arrows  choose      " + acts + "{key:forget}  forget      {key:skills} / Esc  close"))


func _hands_changed() -> void:
	_set_footer()


## The selected card in full at the foot of the page, its second line on
## the page's inset. A third of the small type still stands on the page, as
## it did (a path's card in a long tongue: paged, its keys ran the footer
## off the canvas); the big type pages past two.
func _describe() -> void:
	Layout.read(reader, _described(), 2 if GameState.settings.large_text else 3, 2)
	reader.position = Vector2(COLUMN_X[0], PAGE.end.y - UiStyle.INSET - 2 * Layout.line_of(reader))
	_set_footer()


func _described() -> String:
	var cell: Dictionary = cells.get(selected, {})
	if cell.is_empty():
		return ""
	var entry: Dictionary = cell["entry"]
	if cell["kind"] == "path":
		return Text.t("%s: %s  Signature: %s - %s") % [entry["name"], entry["blurb"], entry["signature"]["name"], entry["signature"]["description"]]
	var hero := GameState.hero
	var owned: bool = entry["id"] in hero.skill_nodes
	var parts: Array[String] = [Text.t("%s: %s") % [entry["name"], entry["description"]]]
	var numbers := _numbers(entry)
	if numbers != "":
		parts.append(numbers)
	if owned and entry["kind"] == "active":
		var key := _key_of(entry["id"])
		parts.append(Text.t("On key %d - press 1-6 to move it.") % key if key > 0 else Text.t("Not on the dock - press 1-6 to put it on that key."))
	elif not owned:
		parts.append(Text.t("Learn it for 1 point.") if Skills.can_buy(hero, entry) else _why_not(entry) + ".")
	return "  ".join(parts)


func _command(event: InputEvent) -> Callable:
	var command := Layout.paging(reader, event)
	if command.is_valid():
		return command
	if event.is_action_pressed("move_up"):
		command = _move.bind(Vector2i.UP)
	elif event.is_action_pressed("move_down"):
		command = _move.bind(Vector2i.DOWN)
	elif event.is_action_pressed("move_left"):
		command = _move.bind(Vector2i.LEFT)
	elif event.is_action_pressed("move_right"):
		command = _move.bind(Vector2i.RIGHT)
	elif event.is_action_pressed("interact"):
		command = _act
	elif Controls.own_pressed(event, "forget"):
		command = _forget
	else:
		for index in Skills.DOCK_SIZE:
			if event.is_action_pressed("skill_%d" % (index + 1)):
				command = _bind.bind(index)
	return command


## F: forgetting (PIX-86) is the shrine's keeper's to do since PIX-331, one
## way to do it: F says who and where.
func _forget() -> void:
	status.text = Text.t("To forget, see %s at Pixelheim's shrine.") % Text.mid(Npcs.by_id(Skills.FORGETTER, [])["name"])


## On a phone, the tap bar's own buttons (PIX-214): the next key for the
## chosen skill (1-6 by keyboard), and F's forgetting.
func _tap_actions() -> Array[Dictionary]:
	return [
		{"label": "Set key", "call": _bind_next},
		{"label": "Forget", "call": _forget},
	]


## The chosen skill onto the key after the one it's on (the first, if none).
func _bind_next() -> void:
	var cell: Dictionary = cells.get(selected, {})
	var key_id := "path" if cell.get("kind", "") == "path" else String(cell.get("entry", {}).get("id", ""))
	_bind(_key_of(key_id) % Skills.DOCK_SIZE)


## What `cell` goes on a key as: a known active skill's id, "path" for the
## signature of the path walked last, "" for a card no key takes.
func _docked_as(cell: Dictionary) -> String:
	var hero := GameState.hero
	if cell.get("kind", "") == "node" and cell["entry"]["kind"] == "active" and cell["entry"]["id"] in hero.skill_nodes:
		return cell["entry"]["id"]
	if cell.get("kind", "") == "path" and not HeroRules.walked(hero).is_empty() and HeroRules.walked(hero)[-1] == cell["entry"]["id"]:
		return "path"
	return ""


## 1-6: the selected known skill (or the walked path's signature) onto that key.
func _bind(index: int) -> void:
	var cell: Dictionary = cells.get(selected, {})
	var key := _docked_as(cell)
	var name: String = "" if key == "" else (cell["entry"]["signature"]["name"] if key == "path" else cell["entry"]["name"])
	if key == "":
		status.text = "Only a skill you know can go on a key."
		return
	if GameState.training.dock_skill(key, index):
		Sound.play("skill_docked")
		status.text = Text.t("%s is on key %d.") % [name, index + 1]
	_layout()


## To the next card that way: same column first, else the nearest one.
func _move(step: Vector2i) -> void:
	var probe := selected + step
	for i in 6:
		if cells.has(probe):
			selected = probe
			break
		if step.y != 0:
			probe += step
			continue
		# Sideways onto a shorter column: the nearest row there.
		var best := Vector2i(-1, -1)
		for cell: Vector2i in cells:
			if cell.x == probe.x and (best.x < 0 or absi(cell.y - selected.y) < absi(best.y - selected.y)):
				best = cell
		if best.x >= 0:
			selected = best
		break
	status.text = ""
	_layout()


func _act() -> void:
	var cell: Dictionary = cells.get(selected, {})
	if cell.is_empty():
		return
	var entry: Dictionary = cell["entry"]
	if cell["kind"] == "path":
		if GameState.training.choose_path(entry["id"]):
			Sound.play("path_chosen")
			# The line over the tree now says who they walk as: once is enough.
			status.text = ""
		else:
			status.text = "That path isn't yours to walk now."
	elif GameState.training.buy_skill_node(entry["id"]):
		Sound.play("skill_learned")
		status.text = Text.t("Learned: %s.") % entry["name"]
		# The first skill bought names who can make the hero forget it (PIX-331).
		var scene := get_tree().current_scene as World
		if scene != null and scene.hud != null:
			scene.hud.hint("forget")
	elif entry["id"] in GameState.hero.skill_nodes:
		status.text = "Already learned."
	else:
		status.text = _why_not(entry) + "."
	_layout()


## Why a node can't be learned yet, in the order the hero would fix it.
func _why_not(entry: Dictionary) -> String:
	var hero := GameState.hero
	if entry.has("requires") and entry["requires"] not in hero.skill_nodes:
		return Text.t("Requires the skill above")
	if hero.level < Skills.tier_level(entry):
		return Text.t("Needs level %d") % Skills.tier_level(entry)
	return Text.t("No skill points to spend")
