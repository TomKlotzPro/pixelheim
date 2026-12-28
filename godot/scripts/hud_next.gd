class_name HudNext
extends RefCounted
## areas: screen
## Where the hero is headed, and the line at the top left that says it:
## "Next" on a red ribbon and the step on a strip of paper. The
## arrow (HudArrow) and the map's goal read the lead here too. Where the line
## stands is the HUD's (Hud._place_top).

var hud: Hud
## The line's ribbon and strip, and the step on it.
var objective_box: PanelContainer
var objective_label: Label
## Its "Next" tag, kept to size with its words (WorldScreens.apply_video).
var objective_tag: Label
## The line's fade, in or out (fade_line).
var _line_fade: Tween
## How wide the Next line's tag and words may run on one line: about half
## the screen, clear of the clock (a long French step in Large
## reading text ran off the screen). Past it they wrap (fit_line).
const NEXT_WIDTH := 790.0
## Where the hero is headed (Bearing): the Next line, the
## map's goal and the arrow at the view's edge read it; looked at again
## twice a second.
const BEARING_SECONDS := 0.5
var bearing := {}
## The main story's lead while a side quest or a bounty leads
## (Bearing.behind): the map keeps it as a hollow gold diamond. {} while the
## story leads itself.
var story := {}
## Whether the bearing is the main story's, or a thread that carries it:
## the arrow is gold then (Bearing.tells_story).
var leads_story := true
var _bearing_left := 0.0


func _init(of: Hud) -> void:
	hud = of


## The Next line: "Next" on a ribbon and the step on its strip in the
## top left corner, its words wrapping past NEXT_WIDTH (fit_line).
func build_line(layer: CanvasLayer) -> void:
	objective_tag = UiStyle.plate_tag("Next")
	objective_label = UiStyle.plate_text("")
	objective_box = UiStyle.told(objective_tag, objective_label)
	objective_box.modulate.a = 0.0
	objective_box.position = HudDock.EDGE
	layer.add_child(objective_box)


## The line's words as they stand this frame: the followed quest or the story's
## next step, with its place and count, looked at twice a second.
func update_line() -> void:
	_bearing_left -= hud.get_process_delta_time()
	if _bearing_left <= 0.0:
		_bearing_left = BEARING_SECONDS
		look_again()
	var text := next_line()
	if text != objective_label.text:
		objective_label.text = text
		fit_line()


## The line faded out in a fight unless it is kept (line_kept), and once the
## story is done; hidden while the world is paused (menus, conversations,
## cutscenes: the world's _notification).
func fade_line() -> void:
	var fought: bool = (hud.boss_bar.showing() or hud.world.foes.in_fight()) and not line_kept()
	var target := 1.0 if line_shows(objective_label.text, fought) else 0.0
	if objective_box.get_meta("fading_to", -1.0) != target:
		objective_box.set_meta("fading_to", target)
		# One fade at a time: two on the line fought over it.
		if _line_fade != null:
			_line_fade.kill()
		_line_fade = objective_box.create_tween()
		_line_fade.tween_property(objective_box, "modulate:a", target, 0.0 if GameState.settings.reduce_motion else 0.3 if target > 0.0 else 0.15)


## The Next line laid out round its words: one line as wide as
## they are up to NEXT_WIDTH; past it, wrapped onto as few lines as that
## width takes and no wider than those need, so no plate hangs empty past
## its words.
func fit_line() -> void:
	var font := objective_label.get_theme_font("font")
	var px := objective_label.get_theme_font_size("font_size")
	var tall := func(width: float) -> float:
		return font.get_multiline_string_size(objective_label.text, HORIZONTAL_ALIGNMENT_LEFT, width, px).y
	var width := ceilf(font.get_string_size(objective_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x) + 2
	# Less the ribbon.
	var room := NEXT_WIDTH - objective_tag.get_minimum_size().x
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
		return Prologue.objective(GameState.progression.prologue, GameState.progression.prologue_doused.size(), GameState.questing.first_skill_heals(), hud.world.interaction != null and hud.world.interaction.prologue_bucket)
	if GameState.progression.bells != Bells.NONE and hud.world.night != null:
		# The Night of Bells says how far each beat has got.
		return hud.world.night.objective()
	return Bearing.line(bearing)


## Whether the Next line shows: it has words and no fight fades it.
static func line_shows(text: String, fought: bool) -> bool:
	return text != "" and not fought


## Whether a fight leaves the Next line up: Options' HUD always shown, a lead
## of the fight's own, or the Night of Ash, whose line names the fight's key.
func line_kept() -> bool:
	return GameState.settings.hud_always or bearing.get("fight", false) or Prologue.line_stays(GameState.progression.prologue)


func talk_closed(_who: String) -> void:
	if hud.world != null and hud.world.map != null:
		look_again()


## Where the hero is headed, looked at again now: the active lead, and the
## main story's behind it while something else leads. On a night of fires a
## full pail leads to the nearest of them, not back to the well. What a
## feature leads to now goes before them all (Feature.lead).
func look_again() -> void:
	for feature in Features.all():
		bearing = feature.lead(hud.world)
		if not bearing.is_empty():
			story = {}
			leads_story = true
			return
	bearing = Bearing.active(GameState.progression, GameState.settlement, GameState.pack.items, GameState.world.discovered, GameState.post)
	if GameState.progression.prologue == Prologue.FIRES and hud.world.map.id == "town" and hud.world.interaction.prologue_bucket:
		bearing["cell"] = Prologue.nearest_fire(hud.world.player_cell, Town.ruins(Town.done_projects(GameState.settlement)), GameState.progression.prologue_doused)
	elif GameState.progression.bells == Bells.EMBERS and GameState.progression.bells_embers <= 0 and hud.world.map.id == "town" and hud.world.night.bucket:
		bearing["cell"] = Prologue.nearest_fire(hud.world.player_cell, Bells.fires(), GameState.progression.bells_doused)
	# A wagon under way: to where it has got to, not where it set off.
	var due := GameState.questing.escort_due(hud.world.map.id)
	if not due.is_empty() and bearing.get("quest_id", "") == due["quest"]["id"] and is_instance_valid(hud.world.stage.escort):
		bearing["cell"] = Vector2i(hud.world.stage.escort.position / MapView.TILE)
	# Something to gather: to today's nearest patch of it here.
	if String(bearing.get("gather", "")) != "" and bearing["map_id"] == hud.world.map.id:
		var today := Gathering.nearest_ready(hud.world.view.patches, bearing["gather"], GameState.world, hud.world.player_cell)
		if today["cell"] != Bearing.NOWHERE:
			bearing["cell"] = today["cell"]
		elif today["grew"] and hud.world.view.patch_day == Gathering.day_of(GameState.world.steps):
			# Today's are picked: say so and when more grows, and lead to no
			# empty spot. Not on a day this map grew none (a frost lily's two
			# homes take turns): the other home has today's.
			bearing["step"] = Text.t("%s: all picked today, more grows tomorrow") % Catalog.item_name(bearing["gather"])
			bearing["cell"] = Bearing.NOWHERE
	story = Bearing.behind(bearing, GameState.progression, GameState.settlement, GameState.pack.items, GameState.world.discovered)
	leads_story = Bearing.tells_story(bearing)
