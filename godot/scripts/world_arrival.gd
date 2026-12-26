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
## The drawing of the place left, hidden, for a frame of an arrival under
## cover.
var _left: MapView


## Starts drawing `place` ahead for a hero arriving at `arrival`: hidden, a
## few units a frame while the fade runs and the place left lives on. Not
## while a change of place is under way (this one will be dropped). A
## harness run nobody plays draws it whole at once: stepped, it lives the
## same frames on any machine, a door's map built in the frame it is asked;
## or, with `ahead`, so many units a frame.
func draw_ahead(place: MapData, arrival: Vector2i) -> void:
	if world.crossing.passing or _ahead != null:
		return
	_ahead = MapAhead.new()
	_ahead.draw(world, place, arrival)
	# Who will stand there has their frames cut ahead too, one a unit
	# (Figures.frames keeps each kind's): cut as they came, a kind's sheet
	# was read back off the graphics card in the frame its first villager
	# or foe arrived in, 9-13 ms a sheet in a browser.
	for npc: Dictionary in world.folk.folk_of(place):
		_ahead.also("art_folk", func() -> void: Figures.frames(Figures.villager(npc["sprite"])))
	for spawn: Dictionary in Bestiary.spawns_on(place.id):
		var kind := Bestiary.species_of(spawn, place.region_at(Vector2i(spawn["x"], spawn["y"])))
		_ahead.also("art_foes", func() -> void: Figures.frames(Figures.monster(kind)))
	# Its named ones too, and what shines of them.
	for entry in Hunts.living_on(place.id, GameState.questing.board_floors(), GameState.progression.hunted):
		var look := Figures.fighter(Hunts.fighter(entry["id"]))
		_ahead.also("art_foes", func() -> void: Figures.frames(look))
		_ahead.also("art_foes", func() -> void: FigureArt.lit(look))
	world.add_child(_ahead)
	if not sliced():
		_ahead.finish()
	elif world.harness and HarnessFlags.given().has("ahead"):
		_ahead.counted = MapAhead.UNITS_A_FRAME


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
	var leaving := Passage.does(how, Passage.FOES)
	if changing and Passage.does(how, Passage.SOUND):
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
	if staged:
		await _held_frame()
	world.folk.spawn_for(next)
	# Stood on the arrival and the camera cut there; a map drawn again leaves
	# the hero where they stand, but for one whose cell was built over.
	if Passage.does(how, Passage.PLACED) or arrival != asked:
		world.player.position = MapView.center(arrival)
		world.camera_rig.cut()
	if Passage.does(how, Passage.AILMENTS):
		world.player.ailments.clear()
	world.last_player_position = world.player.position
	world.player_cell = arrival
	# Before the hero's first look round it (Fafnyr's word on a deep floor,
	# once).
	var first_visit := not GameState.world.discovered.has(next.id)
	GameState.move_to(next, arrival, world.player.facing)
	if staged:
		if _left != null:
			_left.clear()
			_left = null
		await _held_frame()
	_tell(next, arrival, how, changing, first_visit)
	if staged:
		await _held_frame()
	_wake(next, how, changing, leaving)
	if staged:
		world.process_mode = Node.PROCESS_MODE_INHERIT


## What goes with the place left; never the new one's, drawn ahead. With
## `leaving`, its foes too, and what was said and shown of it.
func _leave(leaving: bool) -> void:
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
## a frame on.
func _hide_left() -> void:
	if _left != null:
		_left.clear()
	_left = world.view
	for root: Node2D in [world.view.under, world.view.stand]:
		if root != null:
			root.visible = false
	world.view = null


## The next frame, the world held still till then (and till the arrival
## under way ends): between an arrival's frames the place left is gone and
## the new one half come, which nothing should live through.
func _held_frame() -> void:
	world.process_mode = Node.PROCESS_MODE_DISABLED
	await get_tree().process_frame


## The coming told: the save, the place's name, the story's arrivals, its
## folk at their hour and the camera held to it.
func _tell(next: MapData, arrival: Vector2i, how: int, changing: bool, first_visit: bool) -> void:
	# Crossing into a map is a moment worth keeping: save at once, and the
	# quill says so; the map the game opens on is saved quietly, nothing
	# having happened yet.
	if Passage.does(how, Passage.SAVE):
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
	# A room is drawn a row over its cells, its back wall's coping.
	var bounds := Rect2(Vector2.ZERO, Vector2(next.size * World.TILE)).grow_side(SIDE_TOP, World.TILE if RoomArt.is_room(next.id) else 0)
	world.camera_rig.set_bounds(bounds, Passage.does(how, Passage.PLACED))


## The place wakes to the hero: its foes, what their back brings, its sounds,
## and the picture in from the dark.
func _wake(next: MapData, how: int, changing: bool, leaving: bool) -> void:
	# What the hero's back brings (a frame's end from now: an arrival under
	# cover is still on its way before this, and they would be dropped).
	if Passage.does(how, Passage.NEWS):
		world.stage.play_reveals.call_deferred()
		# A hub grown since the hero was last there has its tour.
		world.stage.play_hub_tour.call_deferred()
	# Not where a story's arrival has already set another place (staged, it
	# had a frame to): the scene's end brings the foes back (Cutscene).
	if leaving and world.map == next:
		world.foes.spawn_for(next)
	# The dodge taught on the way out to where packs roam, after the first
	# night, so no boss is the first to charge (L'Appelle-Marée was); it waits
	# for the place's card, the packs out (a hint shows while what it is about
	# is there).
	if changing and Passage.does(how, Passage.ARRIVAL) and GameState.progression.prologue == Prologue.DONE and not Bestiary.spawns_on(next.id).is_empty():
		world.hud.hint("dodge")
	Companion.keep(world, Passage.does(how, Passage.PLACED))
	world.respawn_check = 0.0
	world.soundscape.refresh()
	# The long loops made ready once this map is shown, one a frame, never
	# under its build, and before each is first heard.
	Sound.warm_soon()
	# Through a door that dissolves, the old picture is already fading out
	# over this one; otherwise (a dungeon's floors, waking at the inn, the
	# story's moments, a map drawn again) the new map comes in from the dark.
	if changing and Passage.does(how, Passage.FADE):
		world.crossing.fade_in()
