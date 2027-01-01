extends HarnessFields
## areas: all
## What the report line says of what stands over the world: the HUD's pieces,
## its lines and its messages, and what rises over the hero.


func field_bossbar() -> String:
	var bar: BossBar = world.hud.boss_bar
	if bar.showing():
		return bar.reading()
	return "none" if flags.has("fight") or not Depths.shortcut_on(world.map.id).is_empty() else ""


func field_card() -> String:
	var card: Variant = world.hud.cards.place_card
	return ((card as PanelContainer).find_children("*", "Label", true, false)[0] as Label).text if is_instance_valid(card) else ""


func field_dockmenu() -> String:
	var dock: HudDock = world.hud.dock
	if not dock.menu.visible:
		return ""
	var lines: PackedStringArray = []
	for at in dock.menu.menu_lines.size():
		var row: Dictionary = dock.menu.menu_lines[at]
		if (row["line"] as Control).visible:
			lines.append("[%s]" % row["id"] if at == dock.menu.menu_focus else String(row["id"]))
	var menu: Rect2 = dock.menu.get_global_rect()
	# Clear of the pieces it opens over.
	var fits: bool = Rect2(0, 0, 1280, 720).encloses(menu) and menu.end.y <= dock.menu_button.global_position.y
	return "%s %s" % [",".join(lines), "fits" if fits else "off"]


func field_floats() -> String:
	return Gains.summary(world.fx.floated) if not Gains.is_empty(world.fx.floated) else ""


func field_gather() -> String:
	var lead: Dictionary = world.hud.next.bearing
	if String(lead.get("gather", "")) == "":
		return ""
	var patch: Dictionary = world.view.patches.get(lead["cell"], {})
	var mark := "none" if lead["cell"] == Bearing.NOWHERE else "bare"
	if patch.get("item", "") == lead["gather"] and Gathering.is_ready(GameState.world, patch["id"]):
		mark = "patch"
	var screen := _map_screen()
	if screen != null:
		mark += " named" if String(lead["place"]) in screen.painting.names.written() else " unnamed"
	# The arrow standing over it on the screen.
	if world.hud.arrow != null and world.hud.arrow.modulate.a > 0.5 and world.hud.arrow.arrow_over:
		mark += " arrowed"
	return "%s @%s" % [Bearing.line(lead), mark]


func field_hint() -> String:
	var up: String = world.messages.hint_up()
	if up != "":
		return up
	var held: String = world.hud.hints.hint_held()
	return "held:" + held if held != "" else ""


func field_hudclash() -> String:
	var hud: Hud = world.hud
	var messages: Messages = world.messages
	var shown: Array = []
	if hud.cards.card_up():
		shown.append(["card", hud.cards.last_card.get_global_rect()])
	for rect: Rect2 in world.fx.shown():
		shown.append(["float", hud.to_screen(rect)])
	for chip: Control in messages.log_box.get_children():
		shown.append(["log", chip.get_global_rect()])
	if hud.arrow != null and hud.arrow.visible:
		shown.append(["arrow", hud.arrow.rect()])
	if hud.root.has_node("waiting"):
		shown.append(["lantern", (hud.root.get_node("waiting") as Loading).rect()])
	# The E prompt counts against what rises, the hero and the Next line.
	var prompt: Control = world.interaction.prompt.prompt_label
	if prompt != null and prompt.visible:
		shown.append(["prompt", hud.to_screen(prompt.get_global_rect())])
	if shown.is_empty():
		return ""
	if hud.boss_bar.showing():
		shown.append(["bar", hud.boss_bar.plate.get_global_rect()])
	# A message stands over the objective's line, both showing.
	if messages.message_box.modulate.a > 0.0:
		shown.append(["plate", messages.message_box.get_global_rect()])
	if hud.next.objective_box.modulate.a > 0.0:
		shown.append(["next", hud.next.objective_box.get_global_rect()])
	# A door's plate, while it can be read.
	if hud.nameplate.visible and hud.nameplate.modulate.a > 0.5:
		shown.append(["sign", hud.nameplate.get_global_rect()])
	# The corners' own pieces, against one another and the HUD's words.
	for piece in hud.dock.pieces():
		shown.append(["dock", piece])
	if hud.clock_plate != null and hud.clock_plate.is_visible_in_tree():
		shown.append(["clock", hud.clock_plate.get_global_rect()])
	shown.append(["hero", hud.hero_on_screen()])
	var clashes: PackedStringArray = []
	for i in shown.size():
		for j in range(i + 1, shown.size()):
			var pair: Array = [shown[i][0], shown[j][0]]
			# The hero counts under a card, the plate the HUD places, and
			# under the arrow and the E prompt: the rest stands where it
			# stands, the hero wherever the camera has them at a map's edge.
			if pair.has("hero") and not (pair.has("card") or pair.has("arrow") or pair.has("prompt")):
				continue
			if pair.has("prompt") and not (pair.has("hero") or pair.has("float") or pair.has("next") or pair.has("sign") or pair.has("dock")):
				continue
			# A door's plate counts against what rises, a title card, the E
			# cap and the Next line.
			if pair.has("sign") and not (pair.has("float") or pair.has("card") or pair.has("prompt") or pair.has("next")):
				continue
			# What rises over the world may rise by a corner.
			if pair.has("float") and (pair.has("dock") or pair.has("clock")):
				continue
			pair.sort()
			var said := "%s/%s" % pair
			# The arrow keeps ARROW_CLEAR off the hero, so nearer counts too.
			var clear := HudArrow.ARROW_CLEAR if said == "arrow/hero" else 0.0
			# The hero's box is wider than the figure: a prompt beside them
			# grazes its corner as they lean on the shore, so only 3 px of the
			# world into it counts.
			if said == "hero/prompt":
				clear = -3.0 * world.get_viewport().get_canvas_transform().get_scale().x
			if (shown[i][1] as Rect2).grow(clear).intersects(shown[j][1]) and not clashes.has(said):
				clashes.append(said)
	return ",".join(clashes) if not clashes.is_empty() else "none"


func field_log() -> String:
	var queue: TextBudget = world.messages._log
	var lines: Array = queue.showing.map(func(entry: Dictionary) -> String: return entry["text"])
	# A hint waiting is left out: it comes on real seconds, so a slow machine
	# queues it behind a line a fast one never shows. `hint=` reports the hints.
	for entry: Dictionary in queue.waiting:
		if not entry.has("hint"):
			lines.append("waiting: " + entry["text"])
	return " / ".join(lines)


func field_logged() -> String:
	return str(world.messages.logged) if not Gains.is_empty(world.fx.floated) else ""


func field_nextline() -> String:
	if world.messages.message_box.modulate.a <= 0.0 and not world.hud.boss_bar.showing():
		return ""
	var box: Control = world.hud.next.objective_box
	return "shown" if box.visible and box.get_meta("fading_to", 0.0) > 0.0 else "faded"


func field_nextsays() -> String:
	return world.hud.next.objective_label.text


func field_plate() -> String:
	var messages: Messages = world.messages
	if messages.message_box.modulate.a <= 0.0:
		return ""
	return messages.message_tag.text if messages.message_tag.visible else messages.message_label.text


func field_prompt() -> String:
	var prompt: Control = world.interaction.prompt.prompt_label
	if prompt == null or not prompt.visible:
		return ""
	var who: Npc = world.interaction.prompt.capped
	return "shown over %s" % who.data["id"] if is_instance_valid(who) else "shown"


func field_quill() -> String:
	var quill: SkyClock.Quill = world.hud.quill
	return "%d/%d%s" % [quill.writes, GameState.saves_made, " slept" if quill.slept else ""]


func field_skillfx() -> String:
	var fx: SkillFx = world.fx.skills
	return "%s drawn %d" % [",".join(fx.asked), fx.drawn] if not fx.asked.is_empty() else ""


func field_skillrow() -> String:
	var dock: HudDock = world.hud.dock
	if dock == null:
		return ""
	var alpha := dock.skills_row.modulate.a
	return "shown" if alpha >= 1.0 else "resting" if alpha <= 0.0 else "fading"


func field_toast() -> String:
	var messages: Messages = world.messages
	var hud: Hud = world.hud
	var chips: Array = messages.log_box.get_children().filter(func(chip: Node) -> bool: return not chip.is_queued_for_deletion())
	if chips.is_empty():
		return ""
	# Put away while a conversation or screen holds the world.
	if not messages.log_box.visible:
		return "hidden"
	var wrong: PackedStringArray = []
	var lines := 0
	for chip: Control in chips:
		var rect := chip.get_global_rect()
		lines += (chip.get_child(0) as Label).get_line_count()
		if not Rect2(0, 0, 1280, 720).encloses(rect):
			wrong.append("off")
		if hud.next.objective_box.modulate.a > 0.0 and rect.intersects(hud.next.objective_box.get_global_rect()):
			wrong.append("tracker")
		if rect.end.y > hud.dock.plate.corner_top():
			wrong.append("dock")
	if messages.message_box.modulate.a > 0.0:
		wrong.append("plate")
	if hud.arrow != null and hud.arrow.get_index() > messages.log_box.get_index():
		wrong.append("arrow")
	return "%d box, %d line, %s" % [chips.size(), lines, "fits" if wrong.is_empty() else ",".join(wrong)]
