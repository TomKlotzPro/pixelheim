class_name World
extends Node2D
## areas: all
## World orchestration: what the world is made of and who owns it (`build`),
## the keys, and the frame's order (`_process`). Its pieces do the rest
## (world_*.gd). Changing place: what takes the hero elsewhere (Departure),
## how they go (Crossing, `go`), what coming there does (Arrival), the walk
## over a line of the Reach (HandOver, Neighbours). In the world: the camera
## (CameraRig), what floats over it (WorldFx), words (Messages), sound
## (Soundscape), villagers (Folk), what E does (Interaction), monsters
## (Foes), dungeon floors (Delve), the story (Stage, Night) and the HUD
## (Hud). Round it: how a launch starts (WorldBoot) and what opens over the
## game (WorldScreens). Tile tables live in WorldTiles; map data in MapData;
## everything that persists (position, discovery, chests, loot) in the
## GameState autoload.

const TILE := 16

var map: MapData
## The map as drawn on this visit (MapView): ground, houses, props, chests,
## door signs, furniture.
var view: MapView
var actors: Node2D
var player: Player
## Whoever walks and fights beside the hero now, or null (Companion.keep),
## and the hero's own animal (Pet.keep).
var companion: Companion
var pet: Pet
## The camera (Solid Ground: its own node, CameraRig).
var camera_rig: CameraRig
## What flashes and floats over the world (WorldFx).
var fx: WorldFx
## What the world says in words: the message plate and the battle log (Messages).
var messages: Messages
## What the hero hears: the music, the ambience and the world's sounds (Soundscape).
var soundscape: Soundscape
## The villagers: who stands where, and the village's hours (Folk).
var folk: Folk
## What E does, what the hero steps on, and the prompt (Interaction).
var interaction: Interaction
## The maps drawn beside the hero's under the Reach's sky (Neighbours).
var neighbours: Neighbours
## The walk over a line of the Reach, onto the map drawn beside it (HandOver).
var hand_over: HandOver
## What takes the hero elsewhere: a way out, fast travel, home, a fall
## (Departure).
var departure: Departure
## How they go from one place to the next (Crossing), and the place they come
## to, drawn and entered (Arrival).
var crossing: Crossing
var arrival: Arrival
## What opens over the game: the title, the menus, the scanlines (WorldScreens).
var screens: WorldScreens
## The monsters and the fight's clock (Foes), and the dungeon floors (Delve).
var foes: Foes
var delve: Delve
## The story over the world: moments, the night, the ending, reveals (Stage).
var stage: Stage
## The Night of Bells on the town map (Night, PIX-253 step 9).
var night: Night
## The HUD: its layer and widgets, hints, the objective, the nameplate (Hud).
var hud: Hud
var player_cell := Vector2i.ZERO
var last_player_position := Vector2.ZERO
## Seconds until the next look for packs due to come home.
var respawn_check := 0.0
## The world's light and darkness (PIX-221, light_rig.gd).
var lights: LightRig
## Each region's air and the weather (PIX-224).
var atmosphere: Atmosphere
## A thunderstorm's lightning, thunder and what the rain leaves (PIX-491).
var storm: Storm
## A `--screenshot` run: the harness drives, nobody else.
var harness := false

func _ready() -> void:
	# The command line's flags, parsed once against the harness's table.
	var flags := HarnessFlags.given()
	if WorldBoot.refused(self, flags):
		return
	# Only what physics moves is interpolated between ticks (the actors and
	# the camera riding the hero); the ground and the UI hold still.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	harness = flags.has("--screenshot")
	screens = WorldScreens.new()
	screens.world = self
	add_child(screens)
	WorldBoot.open_window(self, flags)
	WorldBoot.wake(self, flags)
	# The title greets a launch (not a slot switch or a reload, and not the
	# harness): a painting, no world behind it, so none is built until one is
	# played in (TitleScreen).
	if not GameState.title_seen and (not harness or flags.has("title")):
		screens.open_title()
		# Back from the pause menu, under a world left's dark.
		var cover := Loading.over(get_tree())
		if cover != null:
			cover.lift()
	else:
		await build()
		if GameState.slot_note != "":
			# What the title would have said (this hero is the save before, its
			# last unreadable), on the plate.
			messages.flash(GameState.slot_note)
			GameState.slot_note = ""
		elif preload("res://scripts/options_screen.gd").back_at >= 0:
			# Rebuilt in a language chosen in Options: the pause menu they were
			# over opens again, and they over it.
			screens.back_to_options()
	while ShaderWarm.warming:
		await get_tree().process_frame
		# Left already, for the world the title starts.
		if not is_inside_tree():
			return
	WorldBoot.shown()
	WorldBoot.drive(self, flags)


## The world itself: its pieces, its HUD and its first map, where the save in
## hand stands. Under a launch's title it isn't built yet (`view` null).
func build() -> void:
	var flags := HarnessFlags.given()
	# Resume where the save stands; `--map <id>` (harness) boots at that map's spawn.
	var override := flags.has("--map")
	# A save on a floor of a region's dungeon wakes at the top of that floor.
	var woke := Depths.waking(GameState.world.map_id, GameState.world.cell)
	map = load_map(flags.value("--map", woke["mapId"]))
	# A save standing in a doorway wakes on the open ground beside it, not in
	# the way through.
	var at: Vector2i = map.spawn if override else Ways.standing(map, woke["cell"])
	# Hero, mobs, and decor share one y-sorted layer so the hero walks in
	# front of trunks and behind canopies.
	actors = Node2D.new()
	actors.y_sort_enabled = true
	actors.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	add_child(actors)
	GroundPicture.lay(self)
	_spawn_player()
	player.face(WorldState.FACINGS.get(GameState.world.facing, Vector2.DOWN))
	messages = Messages.new()
	messages.world = self
	add_child(messages)
	soundscape = Soundscape.new()
	soundscape.world = self
	add_child(soundscape)
	folk = Folk.new()
	folk.world = self
	add_child(folk)
	interaction = Interaction.new()
	interaction.world = self
	add_child(interaction)
	foes = Foes.new()
	foes.world = self
	add_child(foes)
	add_child(SeenThrough.new(self))
	delve = Delve.new()
	delve.world = self
	add_child(delve)
	stage = Stage.new()
	stage.world = self
	stage.cards = not harness
	add_child(stage)
	night = Night.new()
	night.world = self
	add_child(night)
	hud = Hud.new()
	hud.world = self
	add_child(hud)
	neighbours = Neighbours.new()
	neighbours.world = self
	add_child(neighbours)
	hand_over = HandOver.new()
	hand_over.world = self
	add_child(hand_over)
	departure = Departure.new()
	departure.world = self
	add_child(departure)
	crossing = Crossing.new()
	crossing.world = self
	add_child(crossing)
	arrival = Arrival.new()
	arrival.world = self
	add_child(arrival)
	_build_hud()
	interaction.prompt.build_prompt()
	await crossing.first(at)


## Keys arrive as events, never polled: a key a conversation or a menu
## already took (E on the last line, Esc to leave, I to close the pack) stops
## there, instead of reopening the talk or the pause menu behind it in the
## same frame. A paused world hears nothing.
func _unhandled_input(event: InputEvent) -> void:
	if player == null or player.dead:
		return
	var command := Callable()
	if event.is_action_pressed("menu"):
		command = screens.open_pause
	elif event.is_action_pressed("interact"):
		command = interaction.interact
	else:
		for screen: String in WorldScreens.PAGES + ["photo"]:
			if event.is_action_pressed(screen):
				command = screens.open_screen.bind(screen)
				break
	if command.is_valid():
		get_viewport().set_input_as_handled()
		# The E that ended a talk, pressed again at once, opens nothing; and a
		# screen E opens takes no E for a moment.
		if command == interaction.interact and Screen.hushed(event):
			return
		command.call()
		if command == interaction.interact and Screen.holds() > 0:
			Screen.hush()

func _process(delta: float) -> void:
	# Under a launch's title, not built yet.
	if camera_rig == null:
		return
	camera_rig.update(delta)
	if player == null or player.dead:
		return
	# Held by a game of its own (the lava's stones), the hero meets nothing with E.
	if player.is_physics_processing():
		interaction.prompt.update_prompt(delta)
	else:
		interaction.prompt.prompt_label.hide()
	hud.nameplate.update_nameplate()
	stage.run_clocks(delta)
	messages.update()
	hud.hints.next_hint()
	# The boss slayer's edge (PIX-232) wears down while the world runs.
	GameState.spoils.tick_slayer(delta)
	hud.update_edge()
	hud.update_companion()
	stage.tend_escort()
	GameState.walk(player.position.distance_to(last_player_position) / TILE * (Ride.HOURS if player.aloft or NightMarket.lingers(map.id, player_cell) else Horseback.HOURS if player.mount != null else 1.0))
	last_player_position = player.position
	# The dark is the world's own now (PIX-221: the LightRig), not a veil
	# over it; the veil is left for the dawn's own fades.
	hud.sky_overlay.color = Color(0, 0, 0, 0)
	soundscape.refresh()
	respawn_check -= delta
	if respawn_check <= 0:
		respawn_check = 1.0
		foes.keep_hours()
		PatchesLayer.refresh_patches(view)
		# The post box's pennant goes up with the morning's post (PIX-320).
		PatchesLayer.show_post_box(view)
		folk.keep_hours()
		hud.hints.hint_boards()
		hud.hints.hint_walk()
		for feature in Features.all():
			feature.every_second(self)
	hud.update_objective()
	hud.update_card()
	hud.arrow.update_arrow(delta)
	hud.update_clock()
	# In the air nothing is underfoot, and no chapter begins (Ride).
	if player.aloft:
		player_cell = Packs.cell_of(player.position)
		return
	stage.watch_chapters(delta)
	var cell := Ways.underfoot(map, player.position)
	# In a feature's shallows the hero wades (PIX-548): by where they stand
	# now, an arrival in them too.
	Wading.tread(player, player.sprite if player.mount == null else player.mount.body, view.data.shallows.has(cell), view.data.shallows_lip)
	if cell == player_cell:
		# Turned to it from its own step, along the street.
		if player.heading().y < 0 and not crossing.passing and _at_own_door(cell):
			departure.enter_house()
		return
	# A gatehouse's door opens once the hero is in under its arch (PIX-425);
	# the village's is walked through (Passage.GATE).
	if map.portals.has(cell) and not (Rampart.entered(map.grid, cell, player.position) or crossing.gate_at(cell)):
		return
	player_cell = cell
	# A step (step_at), and dust off dry ground, a splash in a bog (PIX-225); the hooves
	# under them make their own (Tomorrow).
	if player.mount == null:
		Sound.play(step_at(cell))
		var under: String = view.drawn_as.get(cell, map.tile_at(cell))
		atmosphere.footfall(player.global_position + Vector2(0, 2), under)
	GameState.move_to(map, cell, player.facing)
	# Into a region of the Reach: its name, once (PIX-269).
	hud.cards.name_place(map, cell)
	arrival.look_ahead(cell)
	if _at_own_door(cell):
		departure.enter_house()
		return
	interaction.step_on(cell)
	for feature in Features.all():
		feature.stepped(self)
	# The way out risen where a boss fell waits for E: right beside the hero, it
	# took them out at a touch, past the chest they had yet to open.
	if map.portals.has(cell) and not neighbours.seamless(cell) and not Depths.risen_at(map, cell):
		# A road out to a map drawn beside this one walks on into it (the
		# hand-over at the line, Neighbours); every other way is a door.
		departure.take(cell)


## Walking into the bought house's shut door walks you in.
func _at_own_door(cell: Vector2i) -> bool:
	return map.id == "town" and cell + Vector2i(player.facing) == GameState.household.door() and GameState.household.owns_house()


## The step a foot makes on `cell`: by the ground under it and what's laid
## over it, a street's paving or a cave's rock (PIX-411). A stone room's
## floor is its flags (RoomArt.is_stone), not boards. The ground as
## a feature draws it first: the Mirefen's walks are planks, its shallows
## water (MapView.drawn_as, PIX-519).
func step_at(cell: Vector2i) -> String:
	var under: String = view.drawn_as.get(cell, map.tile_at(cell))
	var over: String = view.streets.get(cell, "stone" if RoomArt.is_stone(map, cell) else map.style)
	return soundscape.step_on(under, over)

## Maps as the town has grown: the village and the house redraw per tier.
func load_map(map_id: String) -> MapData:
	var loaded := MapData.load_tiered(map_id, Town.raised(GameState.settlement), int(GameState.settlement.house.get("tier", 1)), GameState.settlement.settlers)
	# Rock still over what the Seam Warden has yet to run through.
	WardenRun.shut(loaded)
	# What the hero felled across a stream.
	Felling.lay(loaded, GameState.world.timber)
	# A region dungeon's shortcut stands open once its boss is down (PIX-255),
	# and under the Hollow King the lower stair to today's deep (PIX-643).
	if Depths.open_shortcut(loaded, GameState.progression.hunted):
		Depths.open_way_out(loaded, Depths.way_out_cell(loaded, Hunts.lair(Hunts.named(Depths.shortcut_on(map_id)["boss"]))))
	open_lower(loaded)
	Turtle.lay(loaded, GameState)
	return loaded


## The lower stair under the Hollow King on `on` (PIX-643), to the deep as
## today lays it and as deep as the hero has been: its cell, or
## Depths.NOWHERE where none opens.
func open_lower(on: MapData) -> Vector2i:
	return Depths.open_lower(on, GameState.progression.hunted, Gathering.day_of(GameState.world.steps), GameState.world.deepest)

func is_walkable(cell: Vector2i) -> bool:
	return map.is_walkable(cell)


## Who walks with the hero now: whoever is in his chapter, their animal, and
## those their skills have called.
func friends() -> Array[Companion]:
	var out: Array[Companion] = []
	for one: Companion in [companion, pet]:
		if one != null:
			out.append(one)
	if player != null:
		for one in player.lasting.called:
			out.append(one)
	return out


## One way to change place: the hero comes to `place` at `at` the way `how`
## says (Crossing.go). After a night that was only told there is no morning to come to:
## they are where they told it.
func go(place: MapData, at: Vector2i, how: int, turning := Callable()) -> bool:
	if Retell.is_over(GameState):
		return await RetellFeature.back(self)
	return await crossing.go(place, at, how, turning)


## Awaited before a map built where no door is (Crossing.hushed_build).
func hushed_build(must := false) -> bool:
	return await crossing.hushed_build(must)


## Where the hero's map lies in the plane, for the shaders (the wind, the
## ground's slow noise, the water's light run on unbroken across a line, and
## the town's lawns lie past its gate as the Reach shows them there).
func set_plane() -> void:
	RenderingServer.global_shader_parameter_set("plane_origin", plane_px())


## The same, in pixels: zero off the plane.
func plane_px() -> Vector2:
	return Vector2(ReachPlane.ground_at(map.id) * TILE) if map != null else Vector2.ZERO


## The objective line hides while the world is paused (menus,
## conversations, cutscenes), and what waits on the Menu is counted again after.
func _notification(what: int) -> void:
	if hud == null or hud.next.objective_box == null:
		return
	if what == NOTIFICATION_PAUSED:
		hud.next.objective_box.visible = false
	elif what == NOTIFICATION_UNPAUSED:
		hud.next.objective_box.visible = true
		# What was spent or given on the page just left is no longer waiting.
		hud.dock.refresh()


func _spawn_player() -> void:
	player = preload("res://scripts/player.gd").new()
	player.world = self
	actors.add_child(player)
	# Light and darkness (PIX-221): the world's light for the hour, and the
	# lantern the hero carries for when it's dark (PIX-530: none without one).
	lights = preload("res://scripts/light_rig.gd").new()
	lights.world = self
	add_child(lights)
	lights.give_lantern(player)
	atmosphere = preload("res://scripts/atmosphere.gd").new()
	atmosphere.world = self
	add_child(atmosphere)
	# After the LightRig, whose windows' light it flashes (PIX-491).
	storm = preload("res://scripts/storm.gd").new()
	storm.world = self
	add_child(storm)

	camera_rig = CameraRig.new()
	camera_rig.world = self
	add_child(camera_rig)
	fx = WorldFx.new()
	fx.world = self
	add_child(fx)
	camera_rig.attach(player)

## The HUD (Hud builds its widgets), and which of GameState's signals reach
## what: the dock and the hints, the messages, the sounds, the story.
func _build_hud() -> void:
	hud.build()
	GameState.hp_changed.connect(hud.on_hp_changed)
	soundscape.listen()
	GameState.leveled_up.connect(func(_level: int, ranked: bool) -> void:
		Sound.play("level_up")
		soundscape.heard_hp = GameState.hero.hp
		# The ascension opens in the same tick, unless a fight is on, and holds the
		# world still: a burst begun now froze half-popped behind it (PIX-536).
		if not ranked or foes.in_fight(Foes.CALM_S):
			fx.level_up_burst()
	)
	GameState.gold_changed.connect(func(_gold: int) -> void: hud.dock.refresh())
	GameState.inventory_changed.connect(hud.dock.refresh)
	GameState.inventory_changed.connect(hud.hints.hint_wear)
	GameState.healed.connect(hud.dock.refresh)
	GameState.message.connect(messages.flash)
	# A quest's count, the Post's words: they wait out a fight (PIX-334).
	GameState.noted.connect(messages.log_lines.bind(true))
	GameState.healed.connect(func() -> void: player.health.heal())
	GameState.ranked_up.connect(stage.ascend)
	GameState.prologue_dawn.connect(stage.play_dawn)
	GameState.skill_learned.connect(hud.hints.skill_learned)
	# Thumbs instead of keys on a phone (PIX-162), and a word for whoever
	# holds it upright: the game reads best sideways.
	if Touch.enabled():
		add_child(preload("res://scripts/touch_controls.gd").new())
		var size := Touch.view_size(self)
		if size.y > size.x:
			hud.hint.call_deferred("turn")
	GameState.settlers_changed.connect(folk.respawn)
	# A find kept for a quest lies out once its giver's ask is taken (PIX-584).
	# shortcut: only the hero's own map draws it now, a map drawn beside it on
	# its next drawing; upgrade when a giver asks for a find over the line.
	GameState.dialogue_closed.connect(func(_who: String) -> void:
		if view != null:
			ChestsLayer.show_finds(view))
	# The quill by the clock writes as a moment is saved (PIX-302 step 4).
	GameState.saved.connect(hud.on_saved)
