class_name RevealScreen
extends Screen
## areas: town story
## The town risen (PIX-147): after a project is funded, the camera walks the
## town to what was built - "Street lamps: built." under each - and when an
## age is complete it says what Pixelheim is now; a homecoming after a boss
## falls says how the town took the news. The world holds still meanwhile;
## E moves on, Esc skips to the end.
##
## A project's stop raises it (PIX-264): its ruin stands from the moment the
## tour opens, gives way in dust as the camera arrives, and the building goes
## up out of it (RebuildRise); its name shows as it lands, what it brings
## under it. An age's stop names who moved in.

## [{at: Vector2 (map pixels), line: String, detail: String (smaller, under
## the line), project: id (raised at its stop), folk: who its words are about,
## stood there for the tour ({id, sprite, x, y, face}), hero: where the hero
## stands to hear them (map pixels), by whoever is at `at`, crowd: where
## whoever is about the town comes to stand round them (map pixels), view:
## where the camera looks, when it isn't `at`}]
var stops: Array[Dictionary] = []
## Where the caption's last line ends: just above the dock.
const CAPTION_FOOT := 594.0
## What it brings comes a breath after its name.
const DETAIL_DELAY := 0.35
var world: World
## What comes after the last stop (the ending's credits).
var on_done := Callable()
var caption: Label
var detail: Label
## The note both are written on.
var note: Panel
var _index := -1
var _tour: Tween
var _detail_in: Tween
## Stop index -> the building rising there.
var _rises := {}
var _folk: Array[Npc] = []
## Where the hero stood and faced before a stop had them elsewhere (`hero`).
var _hero_was: Array[Vector2] = []
## Who came to stand in a stop's `crowd`.
var _come: Array[Npc] = []


func _open() -> void:
	layer = 4
	# The tour has the whole canvas, as a cutscene does: its "E next" stood
	# on the HUD's clock and quill (PIX-370).
	_put_hud_aside()
	note = UiStyle.page(Rect2())
	note.hide()
	add_child(note)
	caption = _line(UiStyle.strong("", 24, UiStyle.INK))
	detail = _line(UiStyle.label("", 18, UiStyle.INK))
	add_child(UiStyle.plated_footer("{key:interact}  next      Esc  skip", Vector2(1256, 34)))
	world.camera_rig.follows = false
	# The camera answers to the tour while the world is held.
	world.camera_rig.camera.process_mode = Node.PROCESS_MODE_ALWAYS
	# Every building on the tour shows its ruin until its stop: none is seen
	# finished before it rises.
	if world.map.id == "town":
		var view: MapView = world.view
		for i in stops.size():
			if stops[i].has("project") or stops[i].has("grown_from"):
				var rise := RebuildRise.new()
				rise.world = world
				rise.project_id = stops[i].get("project", "")
				rise.grown_from = stops[i].get("grown_from", "")
				view.ground.add_child(rise)
				_rises[i] = rise
			for who: Dictionary in stops[i].get("folk", []):
				_folk.append(_stand_in(who))
	_next()


## One of a stop's folk, stood there (Wenna and Maren at the inn's door:
## the words told of them over an empty street).
func _stand_in(who: Dictionary) -> Npc:
	var figure: Npc = preload("res://scripts/npc.gd").new()
	figure.world = world
	figure.data = who.merged({"mapId": world.map.id, "wander": false, "lines": []})
	# The world's physics is held: placed by hand, as the dawn's are.
	figure.sync_to_physics = false
	figure.process_mode = Node.PROCESS_MODE_ALWAYS
	figure.add_to_group("decor")
	world.actors.add_child(figure)
	return figure


## The hero at a stop's `hero`, they and whoever says its line turned to each
## other (Maren told a courier who wasn't there they were one of hers).
func _bring_hero(stop: Dictionary) -> void:
	var to: Vector2 = stop["hero"] - stop["at"]
	_hero_was = [world.player.position, world.player.facing]
	_stand_hero(stop["hero"], -to)
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if villager.position == stop["at"]:
			villager.look_to(Vector2i(to.sign()))


## Whoever is about the town, the nearest first, round the hero: glad, and
## turned to them.
func _gather(stop: Dictionary) -> void:
	var about: Array = get_tree().get_nodes_in_group("npcs").filter(func(villager: Npc) -> bool:
		return villager not in _folk and not villager.away and not villager.seated() and not villager.lying())
	about.sort_custom(func(a: Npc, b: Npc) -> bool: return a.position.distance_squared_to(stop["at"]) < b.position.distance_squared_to(stop["at"]))
	for i in mini(about.size(), stop["crowd"].size()):
		var villager: Npc = about[i]
		_come.append(villager)
		# Placed by hand, as a stand-in is.
		villager.sync_to_physics = false
		villager.position = stop["crowd"][i]
		villager.reset_physics_interpolation()
		villager.fete = true
		villager.unmarked = true
		villager.look_to(Vector2i((stop["hero"] - villager.position).sign()))


## How many came (the harness reports it).
func heard_by() -> int:
	return _come.size()


func _stand_hero(at: Vector2, face: Vector2) -> void:
	world.player.position = at
	world.player.reset_physics_interpolation()
	world.player.face(face)
	world.player.drawing.play("idle")


## A centred line of the note's.
func _line(label: Label) -> Label:
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = Vector2(140, 520)
	label.size = Vector2(1000, 0)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(label)
	return label


func _is_scene() -> bool:
	return true


func _command(event: InputEvent) -> Callable:
	if event.is_action_pressed("interact") or event.is_action_pressed("attack"):
		return _next
	return Callable()


## The next stop: the camera eases there, a building rises if one is
## raised there, and its line shows; past the last, back to the hero.
func _next() -> void:
	_index += 1
	for tween: Tween in [_tour, _detail_in]:
		if tween != null:
			tween.kill()
	# Moved on mid-rise, the last stop's building stands at once.
	_stand(_index - 1)
	if _index >= stops.size():
		close()
		return
	var stop: Dictionary = stops[_index]
	caption.text = ""
	detail.text = ""
	note.hide()
	if stop.has("hero"):
		_bring_hero(stop)
	if stop.has("crowd"):
		_gather(stop)
	_tour = world.camera_rig.camera.create_tween()
	_tour.tween_property(world.camera_rig.camera, "global_position", stop.get("view", stop["at"]), 0.0 if GameState.settings.reduce_motion else 0.9).set_trans(Tween.TRANS_SINE)
	var rise: RebuildRise = _rises.get(_index)
	if rise != null:
		_tour.tween_callback(rise.play)
		_tour.tween_interval(RebuildRise.seconds())
	_tour.tween_callback(func() -> void:
		_show(caption, stop["line"])
		_show(detail, stop.get("detail", ""))
		_lay_out()
		if not GameState.settings.reduce_motion and detail.text != "":
			detail.modulate.a = 0.0
			_detail_in = detail.create_tween()
			_detail_in.tween_property(detail, "modulate:a", 1.0, 0.3).set_delay(DETAIL_DELAY)
		# A new age is bigger news than a building (PIX-211): it evolves,
		# raising dust on the square.
		Sound.play(stop.get("sound", "reveal_built"))
		if stop.get("dust", false):
			for spot: Vector2 in [Vector2(-20, 6), Vector2(18, -4), Vector2(0, 14), Vector2(-6, -12)]:
				world.fx.dust(stop["at"] + spot, true)
		if stop.has("crowd") and not GameState.settings.reduce_motion:
			var burst := Stage.confetti_over(Rect2(stop["hero"] - Vector2(56, 24), Vector2(112, 8)))
			burst.process_mode = Node.PROCESS_MODE_ALWAYS
			burst.finished.connect(burst.queue_free)
			world.actors.add_child(burst)
	)
	# Long enough to read the lines (the dawn's are long).
	_tour.tween_interval(UiStyle.reading_seconds(stop["line"] + " " + stop.get("detail", "")))
	_tour.tween_callback(_next)


func _show(label: Label, text: String) -> void:
	label.text = text
	label.modulate.a = 1.0
	label.size = Vector2(1000, 0)


## Standing on the dock's top edge however many lines they take: what it
## brings at the foot, its name over it.
func _lay_out() -> void:
	var foot := CAPTION_FOOT
	if detail.text != "":
		detail.position.y = foot - detail.get_minimum_size().y
		foot = detail.position.y - 4
	caption.position.y = foot - caption.get_minimum_size().y
	# The note as wide as the longer line, the lines' own width.
	var wide := minf(maxf(Layout.words_width(caption), Layout.words_width(detail)), caption.size.x)
	note.position = Vector2(roundf(640 - wide / 2.0) - UiStyle.INSET, caption.position.y - 18)
	note.size = Vector2(ceilf(wide) + UiStyle.INSET * 2, CAPTION_FOOT + 20 - note.position.y)
	note.visible = caption.text != ""


## The building raised at stop `index`, standing now if it isn't yet.
func _stand(index: int) -> void:
	var rise: Variant = _rises.get(index)
	if rise != null and is_instance_valid(rise):
		(rise as RebuildRise).finish()


func close() -> void:
	if _tour != null:
		_tour.kill()
	# Skipped, every building on the tour stands.
	for index: int in _rises:
		_stand(index)
	for figure in _folk:
		figure.queue_free()
	for villager in _come:
		villager.fete = false
		villager.unmarked = false
		villager.place_at(villager.cell)
		villager.sync_to_physics = true
	if not _hero_was.is_empty():
		_stand_hero(_hero_was[0], _hero_was[1])
	world.camera_rig.camera.process_mode = Node.PROCESS_MODE_INHERIT
	world.camera_rig.follows = true
	world.camera_rig.cut()
	super.close()
	if on_done.is_valid():
		on_done.call()
