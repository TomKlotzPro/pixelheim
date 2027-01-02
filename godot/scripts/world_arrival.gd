class_name Arrival
extends Node
## areas: all
## The place the hero comes to: its map drawn, ahead of a door while its fade
## runs or all at once, and what coming there does, by the way they came
## (enter_map, Passage.does). A new thing a door does goes here, with its row
## in Passage: in `_tell`, or in `_wake` if it is deferred to the frame's end,
## unless it has to be seen with the map.

var world: World
## How many frames the last map drawn ahead and shown took to draw (the
## harness reports it: `ahead`).
var ahead_frames := 0
## The map a door leads to, being drawn ahead (MapAhead), until it is shown
## (_draw_map) or the world goes elsewhere.
var _ahead: MapAhead
## The world is being left for good (Screen.reload_world): nobody arrives in it
## any more. The game may have another hero in hand by now, and a door the last
## one had opened brought them through it, and saved them there.
var over := false
## The drawing of the place left, hidden, for a frame of an arrival under
## cover.
var _left: MapView


## Starts drawing `place` ahead for a hero arriving at `arrival`: hidden, a
## few units a frame while the fade runs and the place left lives on. Not
## while a change of place is under way (this one will be dropped). A
## harness run nobody plays draws it whole at once: stepped, it lives the
## same frames on any machine, a door's map built in the frame it is asked;
## or, with `ahead`, so many units a frame. `waits`: for the village's gate,
## walked up to and through meanwhile.
func draw_ahead(place: MapData, arrival: Vector2i, waits := false) -> void:
	if world.crossing.passing:
		return
	if _ahead != null:
		if not _ahead.waits:
			return
		# Come to the gate, or gone in at another door near it.
		if _ahead.view.data == place:
			_ahead.budget = MapAhead.BUDGET_MS
			return
		drop_ahead()
	_ahead = MapAhead.new()
	_ahead.draw(world, place, arrival)
	# Who will stand there has their frames cut and measured ahead too, one a
	# unit (each kind's are kept): done as they came, a kind's sheet was read
	# back off the graphics card in the frame its first villager or foe
	# arrived in, 9-13 ms a sheet in a browser.
	for npc: Dictionary in world.folk.folk_of(place):
		_ahead.also("art_folk", func() -> void: Npc.look_over(npc["sprite"]))
	for spawn: Dictionary in Bestiary.spawns_on(place.id):
		var kind := Bestiary.species_of(spawn, place.region_at(Vector2i(spawn["x"], spawn["y"])))
		for look in Figures.coats(kind):
			_ahead.also("art_foes", func() -> void: EnemyDrawing.look_over(look))
	# Its named ones too.
	for entry in Hunts.living_on(place.id, GameState.questing.board_floors(), GameState.progression.hunted):
		var look := Figures.fighter(Hunts.fighter(entry["id"]))
		_ahead.also("art_foes", func() -> void: EnemyDrawing.look_over(look))
	world.add_child(_ahead)
	_ahead.waits = waits
	if not sliced():
		_ahead.finish()
	elif world.harness and HarnessFlags.given().has("ahead"):
		_ahead.counted = MapAhead.UNITS_A_FRAME


## How near the village's gate, in cells to its sides and along its road, the
## place past it is drawn ahead: some four seconds' walk, what the Reach takes
## a browser its first time. In the nearer half whichever way the hero faces:
## out of the shop or the inn there, they turn to it only as they go.
const GATE_NEAR := Vector2i(16, 22)


## The hero on `cell`: on their way to the village's gate, the place past it
## drawn ahead to walk through into (Passage.GATE), a little of each frame.
func look_ahead(cell: Vector2i) -> void:
	if world.crossing.passing or not sliced() or not world.crossing.walks_through():
		return
	if _ahead != null:
		if not _ahead.waits or _ahead.drawn_from[0] == _as_it_stands():
			return
		# A job taken on at the inn meanwhile: drawn anew now, not under the arch.
		drop_ahead()
	var gate := Skyline.gate(world.map)
	if gate.is_empty():
		return
	var off: Vector2i = gate["at"] - cell
	if absi(off.x) > GATE_NEAR.x or absi(off.y) > GATE_NEAR.y:
		return
	if absi(off.y) * 2 > GATE_NEAR.y and Vector2(off).dot(world.player.facing) <= 0.0:
		return
	var place := world.load_map(gate["to"]["mapId"])
	var arrival := Vector2i(int(gate["to"]["x"]), int(gate["to"]["y"]))
	draw_ahead(place, arrival, true)
	_ahead.budget = MapAhead.WALKING_MS
	_ahead.heard(world.soundscape.place_at(place, arrival))
	_ahead.drawn_from = [_as_it_stands(), place.grid.hash()]


## The hero's own map drawn again while they walk it, a little of each frame;
## asked again once it is whole, it takes the old one's place with nothing of
## it to see (Passage.UNSEEN): whoever asks sees to it that what changed is out
## of sight. True once it has.
func draw_again() -> bool:
	if not draw_again_begun():
		return false
	if _ahead.view.data.id != world.map.id or not drawn_ahead():
		return false
	# They have walked on since it was begun.
	_ahead.view.arrival = world.player_cell
	world.go(_ahead.view.data, world.player_cell, Passage.UNSEEN)
	return true


## Whether the hero's own map is being drawn again: begun now if nothing is.
func draw_again_begun() -> bool:
	if world.crossing.passing:
		return false
	if _ahead == null:
		var place := world.load_map(world.map.id)
		draw_ahead(place, world.player_cell, true)
		_ahead.budget = MapAhead.WALKING_MS
		_ahead.drawn_from = [_as_it_stands(), place.grid.hash()]
	return true


## The hero's own map begun again with what has just been built on it, out of
## sight, a little of each frame.
func begin_grown() -> void:
	# Begun for the gate near by, or before this was built.
	drop_ahead()
	if draw_again_begun():
		_ahead.budget = MapAhead.BUDGET_MS


## All that is left of the map being drawn ahead, at once.
func finish_ahead() -> void:
	if _ahead != null:
		_ahead.finish()


## The hero's own map drawn again with what has just been built or has grown
## there (Stage.after_board): hidden, a little of each frame, then in the old
## one's place with nothing of it to see, for its tour to open in that same
## frame, once whatever page they opened meanwhile is shut. True once it is;
## false when the hero went elsewhere meanwhile: it is told as they come back.
func draw_grown() -> bool:
	# Begun for the gate near by, or before this was built.
	drop_ahead()
	var place := world.map.id
	var here := func() -> bool: return world.is_inside_tree() and world.map.id == place and not world.crossing.passing
	while here.call() and (Screen.holds() > 0 or not draw_again()):
		if _ahead != null:
			_ahead.budget = MapAhead.BUDGET_MS
		await get_tree().process_frame
	return here.call()


## `place` as it was drawn ahead of the gate, if that is still how it stands
## (minutes can pass before the hero walks through); else `place` itself, to
## be drawn anew.
func past_the_gate(place: MapData) -> MapData:
	if _ahead == null or not _ahead.waits or _ahead.view.data.id != place.id:
		return place
	if _ahead.drawn_from != [_as_it_stands(), place.grid.hash()]:
		drop_ahead()
		return place
	return _ahead.view.data


## What a place's drawing hangs on besides its cells, but for the hour
## (MapView.set_night): the day, the story and the village as they stand.
static func _as_it_stands() -> int:
	var state := {}
	GameState.progression.write_into(state)
	GameState.settlement.write_into(state)
	return hash([Gathering.day_of(GameState.world.steps), state])


## Whether a change of place is spread over frames (a map drawn ahead, an
## arrival under cover): for a player, for tools/play.py's session and for
## a harness run that asks (`ahead`); any other harness run does it all in
## the frame it is asked.
func sliced() -> bool:
	var flags := HarnessFlags.given()
	return not world.harness or flags.has("play") or flags.has("ahead")


## Whether the map being drawn ahead is whole, or there is none to wait for.
func drawn_ahead() -> bool:
	return _ahead == null or _ahead.whole()


## Waits for the map being drawn ahead, the loading touch up meanwhile (it
## shows only on a long wait: Loading.AFTER_S).
func ahead_whole() -> void:
	if drawn_ahead():
		return
	var touch := Loading.touch(world) if world.hud != null and world.hud.root != null else null
	while not drawn_ahead():
		await get_tree().process_frame
	if touch != null:
		touch.queue_free()


## The map being drawn ahead given up: the world goes elsewhere (a story's
## cut under a door's fade); the door then builds its own at once.
func drop_ahead() -> void:
	if _ahead != null:
		_ahead.drop()
		_ahead = null


## A story's place with no hero come to it (the opening's mountain road, and
## the village again): `place` drawn and its folk stood where the hour has
## them, and nothing else a coming does (Passage): no foes, no save, no
## name, no night set out, the hero's own place in the save left as it is.
## The scene that asks stands under a held world, moves the camera itself,
## and puts the hero's map back the same way, or by World.go.
func set_scene(place: MapData) -> void:
	world.neighbours.forget()
	drop_ahead()
	for node: Node in get_tree().get_nodes_in_group("decor") + get_tree().get_nodes_in_group("mobs"):
		node.queue_free()
	world.map = place
	_draw_map(place, place.spawn)
	world.folk.spawn_for(place)
	world.folk.keep_hours(true)


## The hero's map drawn for this visit (MapView) at `arrival`; the cell they
## arrive on, the map's spawn when that one is built over now.
func _draw_map(next: MapData, arrival: Vector2i) -> Vector2i:
	if world.view != null:
		world.view.clear()
	if _ahead != null and _ahead.view.data == next:
		# Drawn ahead of the door: shown in the old one's place.
		ahead_frames = _ahead.frames
		world.view = _ahead.take()
		arrival = world.view.arrival
	else:
		drop_ahead()
		world.view = MapView.new(next, world.actors)
		arrival = world.view.plan(arrival)
		world.view.build(world)
	_ahead = null
	world.set_plane()
	# Its lit shaders compiled now, under the build, not as a light first
	# reaches them.
	world.lights.warm()
	return arrival


## `next` built and the hero in it at `arrival`, come the way `how` says:
## each thing a door does only where that way does it (Passage.does). Only
## `Crossing.go` calls it. The first map of a session (no view yet) is come
## to quietly: no sound, no card, a quiet save, no fade.
## Under cover (`staged`) it takes four frames, the world held still between
## them, where it was one long one: the new place is shown, the place left
## hidden under it; then its folk come, the hero is stood in it and the
## place left is taken down; then the save, the name and the story's
## arrivals; then its foes, and what the hero's back brings.
func enter_map(next: MapData, arrival: Vector2i, how: int, staged: bool) -> void:
	var changing := world.view != null
	var from := world.view.data.id if changing else ""
	var leaving := Passage.does(how, Passage.FOES)
	# The guildhall's, once it is the hero's own, hasn't a sound in it (tale_joinery_3).
	if changing and Passage.does(how, Passage.SOUND) and not ("town_guildhall" in [from, next.id] and GameState.has_seen("tale:joinery_3")):
		Sound.play("door")
	# Through a door every map drawn beside the hero's goes at once; and
	# drawn again, the hero's map has to be stitched to them anew.
	world.neighbours.forget()
	world.soundscape.listen_again()
	if _ahead != null and _ahead.view.data != next:
		drop_ahead()
	_leave(leaving)
	var asked := arrival
	if staged and world.view != null:
		_hide_left()
	arrival = _draw_map(next, arrival)
	if how == Passage.GATE:
		_walk_over(next, Skyline.moved(from, next.id))
	if staged:
		await _held_frame(how)
	if how == Passage.GATE:
		await world.folk.all_in(world.hand_over.come)
	else:
		world.folk.spawn_for(next)
	# Stood on the arrival and the camera cut there; a map drawn again leaves
	# the hero where they stand, but for one whose cell was built over.
	if Passage.does(how, Passage.PLACED) or arrival != asked:
		world.player.position = MapView.center(arrival)
		world.camera_rig.cut()
	if Passage.does(how, Passage.AILMENTS):
		world.player.ailments.clear()
	world.last_player_position = world.player.position
	# Through the gate they are still in it, a cell short.
	world.player_cell = Vector2i((world.player.position / World.TILE).floor()) if how == Passage.GATE else arrival
	# Before the hero's first look round it (Fafnyr's word on a deep floor,
	# once).
	var first_visit := not GameState.world.discovered.has(next.id)
	GameState.move_to(next, arrival, world.player.facing)
	if staged:
		if _left != null:
			_left.clear()
			_left = null
		await _held_frame(how)
	_tell(next, arrival, how, changing, first_visit)
	if staged:
		await _held_frame(how)
	_wake(next, how, changing, leaving)
	if staged:
		world.process_mode = Node.PROCESS_MODE_INHERIT


## What goes with the place left; never the new one's, drawn ahead. With
## `leaving`, its foes too, and what was said and shown of it.
func _leave(leaving: bool) -> void:
	world.folk.leave()
	var stale: Array = get_tree().get_nodes_in_group("decor").filter(func(node: Node) -> bool:
		return _ahead == null or not _ahead.holds(node))
	if leaving:
		world.foes.hunted_at = -100.0
		world.foes.arrived_at = GameClock.played()
		stale += get_tree().get_nodes_in_group("mobs")
		# A boss's bar goes with the place it was fought in (a hero felled
		# mid-fight wakes at the inn, not under it).
		if world.hud.boss_bar != null:
			world.hud.boss_bar.let_go()
		# And a door's nameplate with its door (Home's stood over the house's
		# back wall on the way in), and a question asked there (Sela's « Press
		# E again to sleep » followed into the town hall).
		if world.hud.nameplate != null:
			world.hud.nameplate.drop_nameplate()
		if world.messages != null:
			world.messages.drop_question()
		if world.interaction != null:
			world.interaction.things.forget_asks()
	for node: Node in stale:
		# Drawn again, a map keeps who walks it: its foes (not among these),
		# and the wagon the hero is seeing home (Stage.tend_escort), which
		# is among the decor only to go with the place.
		if leaving or node != world.stage.escort:
			node.queue_free()


## The drawing of the place left hidden under the new one, to be taken down
## a frame on; asleep, or its walls would stand in the new one's way.
func _hide_left() -> void:
	if _left != null:
		_left.clear()
	_left = world.view
	_left.sleep(true)
	for root: Node2D in [world.view.under, world.view.stand]:
		if root != null:
			root.visible = false
	world.view = null


## The next frame, the world held still till then (and till the arrival
## under way ends): between an arrival's frames the place left is gone and
## the new one half come, which nothing should live through. Only through the
## village's gate the hero walks on, as over a line of the Reach.
func _held_frame(how: int) -> void:
	if how != Passage.GATE:
		world.process_mode = Node.PROCESS_MODE_DISABLED
	await get_tree().process_frame
	if over or not is_inside_tree():
		await tree_entered  # It never is again: what is left of the arrival goes with the world.


## Walked through the village's gate onto `next`: the hero, who walks with
## them and the camera moved `by`, to where they stand on it.
func _walk_over(next: MapData, by: Vector2) -> void:
	world.fx.loot.settle()
	# Moved, not walked: no hours go by (GameState.walk).
	world.last_player_position += by
	HandOver.shift(world.player, by)
	for friend in world.friends():
		HandOver.shift(friend, by)
	world.camera_rig.walk_over(by, _bounds_of(next))
	world.fx.shift(by)


## The coming told: the save, the place's name, the story's arrivals, its
## folk at their hour and the camera held to it.
func _tell(next: MapData, arrival: Vector2i, how: int, changing: bool, first_visit: bool) -> void:
	# Crossing into a map is a moment worth keeping: save at once, and the
	# quill says so; the map the game opens on is saved quietly, nothing
	# having happened yet.
	if how == Passage.GATE:
		get_tree().create_timer(HandOver.SAVE_AFTER_S, true).timeout.connect(GameState.save_now)
	elif Passage.does(how, Passage.SAVE):
		GameState.save_now(GameState.MOMENT if changing else GameState.QUIET)
	# The place's name once the hero is there, not on a post by the way out;
	# the map the game opens on is only noted, and so is one drawn again.
	world.hud.cards.name_place(next, arrival, not changing or not Passage.does(how, Passage.NAME))
	if Passage.does(how, Passage.ARRIVAL):
		world.stage.arrive(next)
		# Home after the run, the Night of Bells.
		world.night.arrive(next)
		# A floor of a region's dungeon says which.
		world.delve.arrive(next, first_visit)
	# A festival day: confetti over the square.
	if next.id == "town" and GameState.holdings.festival_on():
		world.stage.festival()
	world.folk.keep_hours(true)
	# Held to the map at once, or eased back to it where nothing cuts (the
	# maps beside a map drawn again come back in a moment).
	if how != Passage.GATE:
		world.camera_rig.set_bounds(_bounds_of(next), Passage.does(how, Passage.PLACED))


## What was built since, and a hub grown since the hero was last there: each has
## its tour. Through the village's gate, once they have walked in: it holds the
## world, and them under the arch with it. Nor over a page they opened on the
## way: from the great map they flew off, and the tour stayed up where they landed.
func _tell_news() -> void:
	while world.crossing.passing or Screen.holds() > 0:
		await get_tree().process_frame
		if not world.is_inside_tree():
			return
	world.stage.play_reveals()
	world.stage.play_hub_tour()


## What the camera is held in on `map`: a room is drawn a row over its cells,
## its back wall's coping, and its last row is the yard past its door; so it
## stands between the Next line and the dock, which cover neither its windows
## nor the mark over whoever keeps it.
func _bounds_of(map: MapData) -> Rect2:
	return HazeLayer.seen(map, Rect2(Vector2(0, -World.TILE if RoomArt.is_room(map.id) else 0), Vector2(map.size * World.TILE)))


## The place wakes to the hero: its foes, what their back brings, its sounds,
## and the picture in from the dark.
func _wake(next: MapData, how: int, changing: bool, leaving: bool) -> void:
	# What the hero's back brings (a frame's end from now: an arrival under
	# cover is still on its way before this, and they would be dropped).
	if Passage.does(how, Passage.NEWS):
		_tell_news.call_deferred()
	# Not where a story's arrival has already set another place (staged, it
	# had a frame to): the scene's end brings the foes back (Cutscene).
	if leaving and world.map == next:
		if how == Passage.GATE:
			world.foes.come_in()
			world.foes.spawn_lairs(true)
		else:
			world.foes.spawn_for(next)
	# The dodge taught on the way out to where packs roam, after the first
	# night, so no boss is the first to charge (L'Appelle-Marée was); it waits
	# for the place's card, the packs out (a hint shows while what it is about
	# is there).
	if changing and Passage.does(how, Passage.ARRIVAL) and GameState.progression.prologue == Prologue.DONE and not Bestiary.spawns_on(next.id).is_empty():
		world.hud.hint("dodge")
	Companion.keep(world, Passage.does(how, Passage.PLACED))
	Pet.keep(world, Passage.does(how, Passage.PLACED))
	Tomorrow.keep(world, Passage.does(how, Passage.PLACED))
	Lodger.house(world)
	Summoned.keep(world, Passage.does(how, Passage.PLACED))
	# The packs looked at again at once, but where they are on their way.
	world.respawn_check = 1.0 if how == Passage.GATE else 0.0
	world.soundscape.refresh()
	# The long loops made ready once this map is shown, one a frame, never
	# under its build, and before each is first heard.
	Sound.warm_soon()
	# Through a door that dissolves, the old picture is already fading out
	# over this one; otherwise (a dungeon's floors, waking at the inn, the
	# story's moments, a map drawn again) the new map comes in from the dark.
	if changing and Passage.does(how, Passage.FADE):
		world.crossing.fade_in()
