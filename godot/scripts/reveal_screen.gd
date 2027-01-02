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
## stands to hear them (map pixels), by whoever is at `at`, stays: whether that
## is where the tour leaves them, crowd: where
## whoever is about the town comes to stand round them (map pixels), view:
## where the camera looks, when it isn't `at`, called: who must be there and
## where ({id: map pixels}), first: ids of those who get the crowd's first
## places, kept: where of it nobody stands (map pixels), set: a node laid out in
## the town for the tour, low: whether its words are where the dock was,
## play: what happens there before the words, `seconds` long, hail: everybody
## hops for joy, far: whether the camera stands back to have it whole, the words
## lower under it, close: how many times nearer it comes than anywhere else,
## reads: how long short words stand, travel: how long it takes
## there at least, asks: the answers it waits for, [{label, shows: what changes
## in the world while it is the one lit, then: the stop that comes of it,
## verb: what E does when it is the only one}], lit: which of them first}]
var stops: Array[Dictionary] = []
## Where the caption's last line ends: just above the dock.
const CAPTION_FOOT := 594.0
## And under something seen from `far`: the dock is aside.
const FAR_FOOT := 688.0
## The camera goes from stop to stop in so long, or longer to one far off: so
## many of the world's pixels a second.
const TRAVEL := 0.9
const PACE := 850.0
## What it brings comes a breath after its name.
const DETAIL_DELAY := 0.35
## How high they hop for joy, and how often.
const HOP := 5.0
const HOPS := 4
## Between two answers.
const ANSWERS_APART := 24.0
## The town is still on the screen as it was before the board, and the one paid
## for is being drawn out of sight: it comes as the camera rests on the first
## stop, what is new in it kept down till its own moment (_change_town).
var redraws := false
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
	unasked = true
	# The tour has the whole canvas, as a cutscene does: its "E next" stood
	# on the HUD's clock and quill (PIX-370).
	_put_hud_aside()
	note = UiStyle.page(Rect2())
	note.hide()
	add_child(note)
	caption = _line(UiStyle.strong("", 24, UiStyle.INK))
	detail = _line(UiStyle.label("", 18, UiStyle.INK))
	_say_keys("{key:interact}  next      Esc  skip")
	world.camera_rig.follows = false
	# The camera answers to the tour while the world is held.
	world.camera_rig.camera.process_mode = Node.PROCESS_MODE_ALWAYS
	# And the light is the hour's, when the clock has moved on for it (a supper).
	world.lights.process_mode = Node.PROCESS_MODE_ALWAYS
	if not redraws:
		_find_room()
		_set_out()
	_next()


## Where people will stand, among all that stands or is about to: looked for
## before what rises is out of sight (one stood before the square's fire bowl,
## its flame on her head).
func _find_room() -> void:
	for stop in stops:
		if stop.has("crowd"):
			OpenGround.gather(world.view, stop)


## Every building on the tour shows its ruin until its stop: none is seen
## finished before it rises. And who its words are about, stood there.
func _set_out() -> void:
	for stop in stops:
		if stop.has("set"):
			world.actors.add_child(stop["set"])
	if world.map.id == "town":
		var view: MapView = world.view
		for i in stops.size():
			if not _rises.has(i) and (stops[i].has("project") or stops[i].has("grown_from")):
				var rise := RebuildRise.new()
				rise.world = world
				rise.project_id = stops[i].get("project", "")
				rise.grown_from = stops[i].get("grown_from", "")
				rise.raises = stops[i].get("raises", Rect2i())
				view.ground.add_child(rise)
				_rises[i] = rise
			for who: Dictionary in stops[i].get("folk", []):
				_folk.append(_stand_in(who))


## The town paid for takes the place of the one on the screen, with nothing of
## it to see: the old ground stays over the new, what is gone from it still
## stands and what is new waits. The first stop melts the old away; the rest of
## what an age brings comes a place at a time, its houses each at a stop of its
## own, then what stands on the square as it is named.
func _change_town() -> void:
	redraws = false
	var was := world.view
	var kept := MapView.new(was.data, null)
	kept.under = was.under
	kept.stand = was.stand
	kept.ground_tint = was.ground_tint
	# Not taken down with it (MapView.clear, Arrival._leave): the ruin's walls
	# and hearth stand till it gives way.
	for node in get_tree().get_nodes_in_group("decor"):
		if kept.stand.is_ancestor_of(node) or kept.under.is_ancestor_of(node):
			node.remove_from_group("decor")
	was.under = null
	was.stand = null
	world.arrival.finish_ahead()
	if not world.arrival.draw_again():
		was.under = kept.under
		was.stand = kept.stand
		return
	_find_room()
	var stood := {}
	for node: Node in kept.stand.get_children():
		if node is AnimatedSprite2D:
			(node as Node2D).hide()
		elif node is Node2D:
			stood[_likeness(node as Node2D)] = node
	var fresh: Array[Node2D] = []
	for node: Node in world.view.stand.get_children():
		if not node is Node2D or node is AnimatedSprite2D:
			continue
		var like := _likeness(node as Node2D)
		if stood.has(like):
			(stood[like] as Node2D).hide()
			stood.erase(like)
		else:
			fresh.append(node)
	var homes := was.homes.map(func(home: Dictionary) -> Rect2i: return home["rect"])
	var grows := stops.find_custom(func(stop: Dictionary) -> bool: return stop.has("age"))
	if grows > _index:
		for home: Dictionary in world.view.homes:
			var rect: Rect2i = home["rect"]
			if rect not in homes and rect not in Town.footprint(stops[_index].get("project", "")):
				stops.insert(grows, {"at": Vector2(rect.get_center() * MapView.TILE) + Stage.BUILDING_FRAMING, "line": "", "raises": rect})
				grows += 1
				# Its own stop has it down, no other.
				fresh.erase(world.view.houses.get(rect))
	# So has a wing's.
	for stop in stops:
		if stop.has("raises"):
			fresh.erase(world.view.houses.get(stop["raises"]))
	var seen := get_viewport().get_visible_rect().size / world.camera_rig.camera.zoom + Vector2.ONE * MapView.TILE * 2
	for i in range(_index, stops.size()):
		if i != _index and not stops[i].has("raises") and not stops[i].has("age"):
			continue
		var rise := RebuildRise.new()
		rise.world = world
		rise.project_id = stops[i].get("project", "")
		rise.grown_from = stops[i].get("grown_from", "")
		rise.raises = stops[i].get("raises", Rect2i())
		var middle: Vector2 = world.camera_rig.camera.get_screen_center_position() if i == _index else stops[i]["at"]
		rise.zone = Rect2(middle - seen / 2.0, seen)
		if i == _index:
			rise.left = kept
			rise.gone.assign(stood.values())
		rise.fresh.assign(fresh.filter(func(node: Node2D) -> bool: return rise.zone.has_point(node.position)))
		fresh = fresh.filter(func(node: Node2D) -> bool: return not rise.zone.has_point(node.position))
		world.view.ground.add_child(rise)
		_rises[i] = rise
	_set_out()


## What a thing that stands on the map is known by: where, and its picture.
static func _likeness(node: Node2D) -> Array:
	var art: Variant = null
	for one: Node in [node] + node.get_children():
		if one is Sprite2D:
			var cut := (one as Sprite2D).texture as AtlasTexture
			art = [cut.atlas, cut.region] if cut != null else (one as Sprite2D).texture
			break
	return [node.position, art]


## What the keys do here, on the plate at the top.
func _say_keys(text: String) -> void:
	if _keys != null:
		_keys.queue_free()
	_keys = UiStyle.plated_footer(text, Vector2(1256, 34))
	add_child(_keys)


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
	# Where they were before the first of them, when one stop after another has
	# them somewhere.
	if stop.get("stays", false):
		_hero_was.clear()
	elif _hero_was.is_empty():
		_hero_was.assign([world.player.position, world.player.facing])
	_stand_hero(stop["hero"], -to)
	for villager: Npc in get_tree().get_nodes_in_group("npcs"):
		if villager.position == stop["at"]:
			villager.look_to(Vector2i(to.sign()))


## Whoever is about the town, the nearest first, round the hero: glad, and
## turned to them.
func _gather(stop: Dictionary) -> void:
	var about: Array = get_tree().get_nodes_in_group("npcs").filter(func(villager: Npc) -> bool: return villager not in _folk and comes(villager))
	var first: Array = stop.get("first", [])
	about.sort_custom(func(a: Npc, b: Npc) -> bool:
		if (a.data["id"] in first) != (b.data["id"] in first):
			return a.data["id"] in first
		return a.position.distance_squared_to(stop["at"]) < b.position.distance_squared_to(stop["at"]))
	# Whoever must be there, out of their shop if they are in it.
	for id: String in stop.get("called", {}):
		var there := about.find_custom(func(villager: Npc) -> bool: return villager.data.get("id", "") == id)
		var known := Npcs.by_id(id, GameState.settlement.settlers) if there < 0 else {}
		if there >= 0:
			_come.append(about.pop_at(there))
			_listen(_come.back(), stop["called"][id], stop["hero"])
		elif not known.is_empty():
			_folk.append(_stand_in(known))
			_listen(_folk.back(), stop["called"][id], stop["hero"])
	# On open ground (OpenGround.gather), and not over one who stays.
	var staying := about.slice(stop["crowd"].size()).map(func(villager: Npc) -> Rect2: return villager.figure())
	var spots: Array = stop["crowd"].filter(func(at: Vector2) -> bool: return not staying.any(func(figure: Rect2) -> bool: return figure.intersects(Rect2(at + OpenGround.FIGURE.position, OpenGround.FIGURE.size))))
	for i in mini(about.size(), spots.size()):
		_come.append(about[i])
		_listen(about[i], spots[i], stop["hero"])


## Whether `villager` can come: not those of the town as it was, when it is
## drawn again this very frame (the country's supper). Gone at the frame's end,
## they left a tour that could never close.
static func comes(villager: Npc) -> bool:
	return not villager.is_queued_for_deletion() and not villager.away and not villager.seated() and not villager.lying()


## `villager` stood `at` a place round the hero, placed by hand as a stand-in is.
func _listen(villager: Npc, at: Vector2, hero: Vector2) -> void:
	villager.sync_to_physics = false
	villager.position = at
	villager.reset_physics_interpolation()
	villager.fete = true
	villager.unmarked = true
	villager.look_to(Vector2i((hero - at).sign()))


## Everybody hops for joy, no two together, and lands where they stood.
func _hail() -> void:
	for i in _come.size() + _folk.size():
		hop((_come + _folk)[i], HOPS, i * 0.37 - floorf(i * 0.37))


static func hop(who: Npc, times: int, after := 0.0) -> void:
	var stood := who.sprite.position.y
	var up := who.sprite.create_tween()
	up.tween_interval(after)
	for time in times:
		up.tween_property(who.sprite, "position:y", stood - HOP, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		up.tween_property(who.sprite, "position:y", stood, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


## The answers under a question, and the one lit.
var _answers: Array[Button] = []
var _lit := 0
var _keys: Control


## The answer lit, by its words ("" outside a question).
func lit() -> String:
	return "[%s]" % _answers[_lit].text if not _answers.is_empty() else ""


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
	if stops[_index].has("asks"):
		for step: Array in [["move_left", -1], ["move_right", 1]]:
			if event.is_action_pressed(step[0]) and not _answers.is_empty():
				return _light.bind(posmod(_lit + int(step[1]), _answers.size()))
		if (event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")) and not _answers.is_empty():
			return _answer.bind(_lit)
		# It waits: the one thing here that isn't skipped, nor answered before
		# it is read.
		return func() -> void: pass
	var question := stops.find_custom(func(stop: Dictionary) -> bool: return stop.has("asks"), _index + 1)
	if question > _index and _closes_on(event):
		return _skip_to.bind(question)
	if event.is_action_pressed("interact") or event.is_action_pressed("attack"):
		return _next
	return Callable()


func _skip_to(index: int) -> void:
	_index = index - 1
	_next()


## A question's answers, side by side under its words, the `first` lit.
func _ask(asks: Array, first: int) -> void:
	var wide := 0.0
	for i in asks.size():
		var button := UiStyle.button(asks[i]["label"], _answer.bind(i))
		add_child(button)
		_answers.append(button)
		button.reset_size()
		wide += button.size.x + (ANSWERS_APART if i > 0 else 0.0)
	var x := roundf(640 - wide / 2.0)
	for button in _answers:
		button.position = Vector2(x, _foot() - button.size.y)
		x += button.size.x + ANSWERS_APART
	caption.position.y = _answers[0].position.y - 14 - caption.get_minimum_size().y
	wide = maxf(wide, Layout.words_width(caption))
	note.position = Vector2(roundf(640 - wide / 2.0) - UiStyle.INSET, caption.position.y - 18)
	note.size = Vector2(ceilf(wide) + UiStyle.INSET * 2, _foot() + 20 - note.position.y)
	_light(first)
	_say_keys("{key:move_left}/{key:move_right}  choose      {key:interact}  answer" if asks.size() > 1 else "{key:interact}  give".replace("give", asks[0].get("verb", "give")))
	Screen.hush()


func _light(index: int) -> void:
	_lit = index
	for i in _answers.size():
		UiStyle.focus(_answers[i], i == _lit)
	var shows: Callable = stops[_index]["asks"][_lit].get("shows", Callable())
	if shows.is_valid():
		shows.call()


func _answer(index: int) -> void:
	for button in _answers:
		button.queue_free()
	_answers.clear()
	_say_keys("{key:interact}  next      Esc  skip")
	stops.insert(_index + 1, stops[_index]["asks"][index]["then"].call())
	_next()


## The next stop: the camera eases there, a building rises if one is
## raised there, and its line shows; past the last, back to the hero.
func _next() -> void:
	_index += 1
	for tween: Tween in [_tour, _detail_in]:
		if tween != null:
			tween.kill()
	# Moved on before the town had changed: it has now.
	if redraws and _index > 0:
		_index -= 1
		_change_town()
		_index += 1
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
	var camera := world.camera_rig.camera
	var to: Vector2 = stop.get("view", stop["at"])
	var takes := 0.0 if GameState.settings.reduce_motion else maxf(stop.get("travel", TRAVEL), camera.global_position.distance_to(to) / PACE)
	_tour = camera.create_tween()
	_tour.tween_property(camera, "global_position", to, takes).set_trans(Tween.TRANS_SINE)
	_tour.parallel().tween_property(camera, "zoom", world.camera_rig.far() if stop.get("far", false) else world.camera_rig.near(stop.get("close", 1.0)), takes).set_trans(Tween.TRANS_SINE)
	if redraws:
		_tour.tween_callback(_come_to_rest.bind(_index))
		return
	_play(stop)


## The camera is on the first stop: the town changes there, once it is drawn.
func _come_to_rest(index: int) -> void:
	while redraws and _index == index and is_inside_tree() and not world.arrival.drawn_ahead():
		await get_tree().process_frame
	if not redraws or _index != index or not is_inside_tree():
		return
	_change_town()
	_tour = world.camera_rig.camera.create_tween()
	_play(stops[_index])


## What happens at a stop once the camera is there, then its words.
func _play(stop: Dictionary) -> void:
	var rise: RebuildRise = _rises.get(_index)
	if rise != null:
		_tour.tween_callback(rise.play)
		_tour.tween_interval(RebuildRise.seconds(rise.castle()))
	if stop.has("play"):
		_tour.tween_callback(stop["play"])
		_tour.tween_interval(stop["seconds"] if not GameState.settings.reduce_motion else 0.0)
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
		if stop.get("hail", false) and not GameState.settings.reduce_motion:
			_hail()
		if stop.has("asks"):
			_ask(stop["asks"], stop.get("lit", 0))
	)
	if stop.has("asks"):
		return
	# Long enough to read the lines (the dawn's are long).
	_tour.tween_interval(stop.get("reads", UiStyle.reading_seconds(stop["line"] + " " + stop.get("detail", ""))) if stop["line"] != "" else 0.4)
	_tour.tween_callback(_next)


func _show(label: Label, text: String) -> void:
	label.text = text
	label.modulate.a = 1.0
	label.size = Vector2(1000, 0)


## How low this stop's words end.
func _foot() -> float:
	return FAR_FOOT if stops[_index].get("far", stops[_index].get("low", false)) else CAPTION_FOOT


## Standing on the dock's top edge however many lines they take: what it
## brings at the foot, its name over it.
func _lay_out() -> void:
	var lowest := _foot()
	var foot := lowest
	if detail.text != "":
		detail.position.y = foot - detail.get_minimum_size().y
		foot = detail.position.y - 4
	caption.position.y = foot - caption.get_minimum_size().y
	# The note as wide as the longer line, the lines' own width.
	var wide := minf(maxf(Layout.words_width(caption), Layout.words_width(detail)), caption.size.x)
	note.position = Vector2(roundf(640 - wide / 2.0) - UiStyle.INSET, caption.position.y - 18)
	note.size = Vector2(ceilf(wide) + UiStyle.INSET * 2, lowest + 20 - note.position.y)
	note.visible = caption.text != ""


## The building raised at stop `index`, standing now if it isn't yet.
func _stand(index: int) -> void:
	var rise: Variant = _rises.get(index)
	if rise != null and is_instance_valid(rise):
		(rise as RebuildRise).finish()


func close() -> void:
	if _tour != null:
		_tour.kill()
	if redraws:
		_change_town()
	# Skipped, every building on the tour stands.
	for index: int in _rises:
		_stand(index)
	for stop in stops:
		if stop.has("set"):
			stop["set"].queue_free()
	if not _hero_was.is_empty():
		_stand_hero(_hero_was[0], _hero_was[1])
	_part()
	world.camera_rig.camera.process_mode = Node.PROCESS_MODE_INHERIT
	world.lights.process_mode = Node.PROCESS_MODE_INHERIT
	# The camera eases back to the hero from the last thing it looked at.
	var camera := world.camera_rig.camera
	var seen := camera.global_position
	var stood := camera.zoom
	world.camera_rig.cut()
	if not GameState.settings.reduce_motion:
		camera.global_position = seen
		camera.zoom = stood
	world.camera_rig.take_back()
	super.close()
	if on_done.is_valid():
		on_done.call()


## A last look, the first of them so long and each after them a little longer; one in
## three has a word for it, just before they go.
const LAST_LOOK := 1.2
const APART := 0.45
const WORD_BEFORE := 0.8


## Everybody who came leaves as people do, each their own way; whoever came out of a house
## (or stood in for somebody in one) goes in at its door, last of all.
func _part() -> void:
	var leaving := _come.duplicate()
	for figure in _folk:
		var door := Bearing.way_out(world.map.id, String(Npcs.by_id(figure.data["id"], GameState.settlement.settlers).get("mapId", "")))
		if door == Bearing.NOWHERE:
			var gone := figure.create_tween()
			gone.tween_property(figure, "modulate:a", 0.0, TourScene.seconds(0.4))
			gone.tween_callback(figure.queue_free)
			continue
		figure.process_mode = Node.PROCESS_MODE_INHERIT
		figure.home = door + Vector2i.DOWN
		leaving.append(figure)
	var words: Array = Town.standings()["parting"].duplicate() if not _come.is_empty() else []
	for i in leaving.size():
		var villager: Npc = leaving[i]
		villager.fete = false
		villager.unmarked = false
		var stays := LAST_LOOK + i * APART
		villager.head_back(stays)
		villager.sync_to_physics = true
		# (Not the dog.)
		if i % 3 == 0 and not words.is_empty() and villager.sprite.sprite_frames.has_animation("grave_down"):
			var said := villager.create_tween()
			said.tween_interval(stays - WORD_BEFORE)
			said.tween_callback(world.fx.say.bind(words.pop_front(), villager.position + Player.OVER))
