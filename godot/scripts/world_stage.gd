class_name Stage
extends Node
## areas: story travel
## The story played over the world (Solid Ground, PIX-260: moved out of
## world.gd as it was): story moments and dreams, the ascension, the Night
## of Ash's beats and its dawn, the ending with its festival or lanterns,
## the town's reveals after the board, an escort's wagon and the clock of a
## quest against time. The screens and scenes it plays stand on the world.

var world: World
## An escort under way on this map (PIX-192): its wagon waits at the start
## of the route, or comes back there a few breaths after it was lost.
var escort: Escort
var escort_lost_at := -100.0
## A quest against the clock (PIX-192): its time ticks while the world runs,
## shown top right, red in its last half minute; a lapse closes the chest the
## goods went back to.
var run_clock: PanelContainer
## The title just reached, its scene still to come (ascend); "" for none.
var _reached := ""


## How long the world must have been free before a chapter card comes
## (PIX-253 step 2): not over a word just said, a fight, a message.
const CARD_WAIT := 1.2
## Full as a world begins: the first morning stood there a second, between the
## chapter's painting under the loading lamp and the same one on its page.
var _card_wait := CARD_WAIT
## Whether chapter cards come: always in play; in a harness run only once
## the run asks (its `chapter` step), so no other run's shot is a card and
## a run that sets the story up first shows the card of where it set it.
var cards := true


## A chapter card as a chapter of the main story opens (PIX-253 step 2):
## once the world has run a moment with no fight on and nothing on the
## message plate, the card of the chapter the story is in, if it hasn't been
## shown (MainQuest.card_due). The world runs only while no screen holds it,
## so a conversation, a menu or the dawn always comes first.
func watch_chapters(delta: float) -> void:
	_play_rank()
	if not cards:
		return
	_card_wait = 0.0 if _is_busy() else _card_wait + delta
	if _card_wait < CARD_WAIT:
		return
	_card_wait = 0.0
	var number := MainQuest.card_due(GameState.progression, GameState.settlement)
	if number > 0:
		show_chapter(number)
		return
	watch_continued()


## A fight on, or something still to read on the message plate.
func _is_busy() -> bool:
	return world.foes.in_fight() or world.messages.message_box.modulate.a > 0.05


## Chapter `number`'s card over the world, kept in the story ledger as shown.
func show_chapter(number: int) -> void:
	GameState.mark_seen(MainQuest.card_id(number))
	var card := preload("res://scripts/chapter_screen.gd").new()
	card.number = number
	world.add_child(card)


## Arriving home with the story run out (PIX-253 step 8: "To be continued:
## the Night of Bells.", until step 9 writes it): the honest card, once a
## session, while the hero is in town. Asked with the chapter cards, once
## the world has been free a moment.
var _continued_shown := false


func watch_continued() -> void:
	if _continued_shown or world.map == null or world.map.id != "town":
		return
	var title := MainQuest.continued(GameState.progression, GameState.settlement)
	if title == "":
		return
	_continued_shown = true
	var card := preload("res://scripts/chapter_screen.gd").new()
	card.number = MainQuest.chapters().map(func(chapter: Dictionary) -> String: return chapter["title"]).find(title) + 1
	card.continued = true
	world.add_child(card)


## Morvax reads his letter, and the mountain shakes (PIX-253 step 8): the
## ground jumps under the forge and something roars far above; after a
## breath he says what it means (`lines`, his).
func mountain_shakes(npc: Dictionary, lines: Array) -> void:
	world.camera_rig.shake(8.0, 1.4)
	Sound.play("rumble")
	Sound.play("distant_roar")
	GameState.world.steps = Bells.dusk(GameState.world.steps)
	await get_tree().create_timer(1.0, false).timeout
	if not is_inside_tree():
		return
	var said := npc.duplicate()
	said["lines"] = lines
	var box := preload("res://scripts/dialogue_box.gd").new()
	box.npc = said
	# Said once, as the letter goes (PIX-671).
	box.must_hear = true
	world.add_child(box)


## A story moment over the world (Cutscene, PIX-32), once per hero; "" or a
## moment already seen plays nothing.
func play_story(scene_id: String, then := Callable()) -> void:
	if scene_id == "" or GameState.has_seen(scene_id):
		if then.is_valid():
			then.call()
		return
	GameState.mark_seen(scene_id)
	var scene := Cutscene.new()
	scene.scene_id = scene_id
	# What comes after it, skipped or not (the Vault's door, PIX-257).
	if then.is_valid():
		scene.on_done = then
	world.add_child(scene)


## The ascension scene: a new title, and at a fork the path cards.
func ascend(title: String) -> void:
	_reached = title
	_play_rank()


## It waits out a fight: its page asked for a path, for good, between two blows.
func _play_rank() -> void:
	if _reached == "" or world.foes.in_fight(Foes.CALM_S):
		return
	Sound.play("ascension")
	var scene := preload("res://scripts/rankup_screen.gd").new()
	scene.title = _reached
	_reached = ""
	world.add_child(scene)


## A night under Sela's roof (or canvas) brings Morvax's voice, once per
## dream, in the order the story earns them (PIX-154).
func dream() -> void:
	if GameState.progression.prologue != Prologue.DONE:
		return
	play_story(Story.next_dream(GameState.progression.story_seen, GameState.settlement.settlers))


## The Night of Ash on arriving somewhere (PIX-152): on the road, the
## scavenger feeding at the gate (and the night's first words); through the
## gate, the village is the next step.
func arrive(next: MapData) -> void:
	match GameState.progression.prologue:
		Prologue.SCAVENGER:
			if next.id == "overworld":
				var at: Dictionary = Prologue.data()["scavenger"]
				var foes: Foes = world.foes
				var scavenger := foes.spawn_enemy(at["monsterId"], Vector2i(at["x"], at["y"]), "forest", "", false, true)
				scavenger.set_meta("prologue", true)
				scavenger.plain()
				# It keeps to its meal until the hero walks up or strikes:
				# the night's first fight is the hero's to start.
				scavenger.peace.feeding = true
				# The night's first words, once: not again over waking from a fall (PIX-347).
				if not world.player.dead:
					world.messages.flash.call_deferred(String(Prologue.data()["arrival"]))
		Prologue.GATE:
			if next.id == "town":
				GameState.questing.prologue_reached_town()
				prologue_wave.call_deferred()
		Prologue.HOUNDS, Prologue.EMBERS:
			if next.id == "town":
				prologue_wave.call_deferred()


## The night's foes for this beat (PIX-197): the ash hounds inside the gate,
## the embers on the square - below their kind's level, one told lunge
## among the hounds for the roll.
func prologue_wave() -> void:
	var wave := Prologue.wave(GameState.progression.prologue)
	if wave.is_empty() or world.map.id != "town":
		return
	var foes: Foes = world.foes
	var kind := Bestiary.monster(wave["monsterId"])
	for at: Array in wave["cells"]:
		var cell := Vector2i(int(at[0]), int(at[1]))
		var foe := foes.spawn_enemy(wave["monsterId"], cell, "", "", bool(wave.get("elite", false)), false, cell, int(wave["level"]) - int(kind["level"]))
		foe.fighter["name"] = wave["name"]
		# Tagged with its beat: hounds left standing are not the embers' wave.
		foe.set_meta("prologue_wave", GameState.progression.prologue)
		foe.plain()
		world.fx.appear(foe)


## The foes of `step`'s own wave still up among `mobs`, `but` one (PIX-506:
## the hounds can outlive their beat, gone home to the gate, and counted as
## the embers' wave: felling the embers finished nothing, and a skill cast
## with the embers dead did).
static func wave_left(mobs: Array[Node], step: int, but: Node = null) -> Array[Node]:
	return mobs.filter(func(mob: Node) -> bool:
		return mob != but and mob.get_meta("prologue_wave", -1) == step and not mob.get("dying"))


## The hero rolled or cast a skill (PIX-506): with the beat's wave up, the
## beat that teaches it is done (Questing.prologue_did).
func prologue_did(action: String) -> void:
	var step := GameState.progression.prologue
	if Prologue.teaches(step) != action:
		return
	var left := wave_left(get_tree().get_nodes_in_group("mobs"), step)
	# A roll with every hound still asleep by its fire teaches nothing.
	if action == "dodge":
		left = left.filter(func(mob: Node) -> bool: return (mob as Enemy).hunting)
	if not left.is_empty():
		world.messages.flash(GameState.questing.prologue_did(action))


## Dawn after the Night of Ash (PIX-197): played on the town itself - the
## fires going out, the survivors on the square, the letter read, Fafnyr's
## shadow - and then the day.
func play_dawn() -> void:
	# The embers still up (PIX-506: their beat no longer waits for them to
	# fall) go out with the night, not into the dawn's square.
	for mob: Node in get_tree().get_nodes_in_group("mobs"):
		if mob.has_meta("prologue_wave"):
			mob.queue_free()
	var dawn := preload("res://scripts/dawn_screen.gd").new()
	dawn.world = world
	dawn.on_done = func() -> void:
		GameState.questing.finish_prologue()
		await world.hushed_build(true)
		# The day begins on the square, below the hall, whether the dawn
		# was watched or skipped: the night's foes gone, the day saved.
		world.go(world.load_map("town"), Town.square() + Vector2i(0, 2), Passage.CUT)
	world.add_child(dawn)


## Morvax's choice (PIX-253 step 10): his question said, the courier
## answers (throne_screen.gd, re-aimed), and the ending plays.
func ask_morvax() -> void:
	if not Homecoming.choice_due(GameState.progression, GameState.settlement):
		return
	var choice := preload("res://scripts/throne_screen.gd").new()
	choice.on_choice = play_ending
	world.add_child(choice)


## The ending (PIX-150; since PIX-253 step 10, Morvax's choice): home to
## the square, Morvax's answer, the camera touring each age's landmark the
## hero built, the square, Hilda's forge and Maren - and then the story's
## ending and credits. The answer sets the evening: a festival with
## confetti for "Come home.", five lanterns for the five who climbed for
## "Stay with them.".
func play_ending(choice := Homecoming.HOME) -> void:
	await world.hushed_build(true)
	var scene_id := Story.ending_scene(choice)
	GameState.mark_seen(scene_id)
	GameState.reveals.clear()
	# Below the fountain, facing the hall.
	var square := Town.square() + Vector2i(0, 3)
	world.go(world.load_map("town"), square, Passage.CUT)
	var lanterns := choice == Homecoming.STAY
	if lanterns:
		set_lanterns()
	else:
		festival()
	Sound.play_track("victory")
	var stops: Array[Dictionary] = []
	var reply := Homecoming.reply(choice)
	if reply != "":
		var stop := {"at": MapView.center(Homecoming.bench()), "line": reply}
		# Off to his forge as soon as he's answered, he left his last words
		# over an empty gate: he sits there as on a festival day till the tour's done.
		if lanterns:
			stop["folk"] = Homecoming.placed([], "town", GameState.progression, GameState.settlement, true, 0)
		stops.append(stop)
	var done := Town.done_projects(GameState.settlement)
	for entry: Dictionary in Town.ages():
		var built: Array = entry["projects"].filter(func(project_entry: Dictionary) -> bool: return project_entry["id"] in done)
		if built.is_empty():
			continue
		var landmark: Dictionary = built[-1]
		stops.append({
			"at": MapView.center(Town.project_center(landmark["id"])),
			# The blurb as written: lower-cased, its names lost their capitals (PIX-567).
			"line": "%s - %s" % [landmark["name"], landmark["blurb"]],
		})
	var town_name := String(Town.tier(GameState.town_tier())["name"]).to_lower()
	stops.append({
		"at": MapView.center(square),
		"line": (Text.t("Five lanterns on the square, one for each of the five who climbed. Today the %s remembers them - and %s.")
			if lanterns else Text.t("Pixelheim, a %s raised from the ashes. Today it celebrates %s.")) % [town_name, GameState.hero.hero_name],
	})
	# Hilda's forge, Fafnyr on its roof, then Maren at her shrine.
	var forge := Homecoming.forge_words()
	# Up there whatever the hour, for the tour (Remembers has his mornings).
	Remembers.show_dragon(world.view, true)
	stops.append({"at": MapView.center(Homecoming.dragon_cell()) + BUILDING_FRAMING, "line": forge["line"], "detail": forge["detail"]})
	var maren := Npcs.by_id("elder", GameState.settlement.settlers, done)
	var shrine := MapView.center(Vector2i(int(maren["x"]), int(maren["y"])))
	stops.append({"at": shrine, "line": Homecoming.maren_line(), "hero": shrine + BESIDE_MAREN})
	var tour := preload("res://scripts/reveal_screen.gd").new()
	tour.world = world
	tour.stops = stops
	tour.on_done = func() -> void:
		var ending := Cutscene.new()
		ending.scene_id = scene_id
		world.add_child(ending)
	world.add_child(tour)


## Where the hero stands by Maren for her last word: on her shrine's side, a
## letter's length off.
const BESIDE_MAREN := Vector2(-22, 0)


## The group the lanterns below stand in.
const LANTERN_ROW := "lantern_row"


## The five lanterns on the square (PIX-157), for Maren, Oskar, Liane, Tam
## and Morvax, unless the square has them already: they stay there once
## the story is told (Remembers).
func set_lanterns() -> void:
	if get_tree().get_nodes_in_group(LANTERN_ROW).any(func(node: Node) -> bool: return not node.is_queued_for_deletion()):
		return
	for i in Town.lanterns().size():
		world.actors.add_child(lantern(i))


## Lantern `i` of the row, lit, its light reaching `reach` pixels (0: a flame
## and no light): each lights the square about it once it is dark (PIX-577).
static func lantern(i: int, reach := 40.0) -> Node2D:
	var root := LampArt.five(i, true)
	root.add_to_group(LANTERN_ROW)
	LampArt.five_lit(root, i, reach, Lights.LANTERN, Lights.LANTERN_ENERGY)
	return root


## The festival's petals, and what falls on a building as it stands (PIX-264):
## apple blossom, dog rose, poppy and buttercup.
const PETALS: Array[Color] = [Color("f3e4d3"), Color("dfa09c"), Color("bd5d55"), Color("dcb964")]
## A building's stop on the tour looks a little below its middle (PIX-264),
## so it stands above its name and what it brings rather than behind them.
const BUILDING_FRAMING := Vector2(0, 24)
## Where those who came to say thank you stand round the hero, in cells, before
## the board.
const THANKFUL: Array[Vector2i] = [
	Vector2i(-2, 0), Vector2i(2, 0), Vector2i(-3, 1), Vector2i(3, 1), Vector2i(-1, 2), Vector2i(1, 2), Vector2i(-2, 1), Vector2i(2, 1),
]
## A tall house's top is this far over the middle of the view.
const TOWERS_SEEN := 128.0
## The castle's foot is this far under the middle of the view, seen from far.
const CASTLE_OVER := 112.0


## How long a burst of confetti falls.
const CONFETTI_SECONDS := 1.8


## A burst of the festival's confetti up from the top of `over` (map pixels):
## over a building as it stands, and over the hero as the village names them.
static func confetti_over(over: Rect2) -> CPUParticles2D:
	var colors := Gradient.new()
	colors.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	colors.offsets = PackedFloat32Array([0.0, 0.25, 0.5, 0.75])
	colors.colors = PackedColorArray(PETALS)
	var burst := CPUParticles2D.new()
	burst.position = Vector2(over.get_center().x, over.position.y)
	burst.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	burst.emission_rect_extents = Vector2(over.size.x / 2.0, 4)
	burst.amount = clampi(roundi(over.size.x / MapView.TILE) * 6, 12, 64)
	burst.lifetime = CONFETTI_SECONDS
	burst.one_shot = true
	burst.explosiveness = 0.85
	burst.direction = Vector2.UP
	burst.spread = 60.0
	burst.gravity = Vector2(0, 70)
	burst.initial_velocity_min = 30.0
	burst.initial_velocity_max = 60.0
	burst.damping_min = 10.0
	burst.damping_max = 20.0
	burst.scale_amount_min = 1.0
	burst.scale_amount_max = 2.0
	burst.color_initial_ramp = colors
	burst.z_index = 7
	burst.emitting = true
	return burst


## Petals over the square: the town's festival, until the hero leaves. Someone
## empties a basket from the balcony now and then, and the wind has the rest.
func festival() -> void:
	if GameState.settings.reduce_motion:
		return
	for i in PETALS.size():
		var petals := Motes.over_view(9, 9.0, Vector2(0.5, 1.0), 20.0, Vector2(5, 11), Vector2(1, 1))
		petals.position = MapView.center(Town.square() + Vector2i(-3, -5))
		petals.emission_rect_extents = Vector2(14 * MapView.TILE, 2 * MapView.TILE)
		Motes.tumble(petals, Motes.SCRAP, 2, Vector2(1.5, 3.0))
		petals.tangential_accel_min = -3.0
		petals.tangential_accel_max = 3.0
		petals.color = PETALS[i]
		petals.z_index = 7
		petals.add_to_group("decor")
		# Falling on under the ending's scene, which holds the world (PIX-577).
		petals.process_mode = Node.PROCESS_MODE_ALWAYS
		world.add_child(petals)


## Back from the board with something built: the town is drawn again round the
## hero with nothing of it to see, and its tour opens in that same frame, what
## is new kept down till its own moment (RebuildRise).
func after_board() -> void:
	# The game quit with the board open (PIX-504): the ledger leaves a tree
	# the world has left already, and there is no town to draw.
	if not world.is_inside_tree():
		return
	note_wings()
	if GameState.reveals.is_empty() or world.map.id != "town":
		return
	# The tour opens over the town as it was, and changes it stop by stop.
	var first := GameState.reveals[0].get_slice(":", 0)
	if first in ["project", "house", "wing"] and world.crossing.walks_on():
		world.arrival.begin_grown()
		play_reveals(true)
	elif await world.arrival.draw_grown():
		play_reveals()


## Back from Mirelle's book: in her own bank the room is drawn again, if what stands in
## it isn't as it was `before` (BankScreen.laid).
func after_bank(before: Dictionary) -> void:
	if world.is_inside_tree() and BankScreen.laid(world.map.id) != before:
		world.arrival.draw_grown()
	else:
		after_board()


## A piece of post handed over at a hub that it made grow (PIX-324): the
## place is drawn again the same way, then has its tour.
func after_post() -> void:
	if world.map == null or Hubs.news(GameState.post, world.map.id).is_empty() or not await world.arrival.draw_grown():
		return
	play_hub_tour()


## A hub's tour of its own (PIX-324, Hubs): the first time the hero is at a
## place whose hub has grown since its last tour, the camera walks to what
## stood up (Hubs.stops), dust rising round it, what's new and what's said
## under it, then hands back. Harness runs skip it unless `hubtour`.
func play_hub_tour() -> void:
	if world.map == null or not world.is_inside_tree():
		return
	var place: String = world.map.id
	var news := Hubs.stops(GameState.post, place)
	if news.is_empty() or (world.harness and not HarnessFlags.given().has("hubtour")):
		return
	Hubs.toured(GameState.post, place)
	GameState.mark_dirty()
	var stops: Array[Dictionary] = []
	for grown: Dictionary in news:
		# The middle of what stood up, which rises from its foot.
		var art: String = grown["art"]
		var size := Vector2(HouseArt.cells_wide(art) * MapView.TILE, HouseArt.rise(art) + MapView.TILE) if HouseArt.family_of(art) != "" else Vector2(HamletArt.size(art))
		stops.append({
			"at": MapView.center(grown["cell"]) + Vector2(size.x / 2.0 - MapView.TILE / 2.0, (MapView.TILE - size.y) / 2.0),
			"line": grown["news"], "detail": grown["line"], "dust": true,
		})
	var tour := preload("res://scripts/reveal_screen.gd").new()
	tour.world = world
	tour.stops = stops
	world.add_child(tour)


## The town risen (PIX-147): what was built since the hero last saw the town,
## the age it reached, a homecoming - the camera tours them, then hands back.
## A project's stop raises it out of its ruin (PIX-264) and says what it
## brings; an age's names who moved in with it.
## A harness run plays one only where it stages it, or what it has just brought
## about itself (`asked`).
func play_reveals(redraws := false, asked := false) -> void:
	if world.map.id != "town" or not world.is_inside_tree():
		return
	if not world.harness:
		if _square_is_free():
			GameState.holdings.note_age_open()
		note_wings()
		note_standing()
		note_crowning()
		note_country()
		note_egg()
		note_key()
		if Country.supper_due(GameState):
			_sit_down()
			return
	if GameState.reveals.is_empty():
		return
	# The box the new name puts up is drawn before the tour gets to it.
	if "post:" in GameState.reveals and not world.view.camps.has(Post.box_cell()) and not await world.arrival.draw_grown():
		return
	var stops: Array[Dictionary] = []
	var done := Callable()
	var handed: NameScene
	for entry: String in GameState.reveals:
		var key := entry.get_slice(":", 1)
		match entry.get_slice(":", 0):
			"project":
				stops.append({
					"at": MapView.center(Town.project_center(key)) + BUILDING_FRAMING,
					"line": Text.t("%s: built.") % Town.built(key)["name"],
					"detail": "\n".join(Town.brings(key)), "project": key,
				})
			"house":
				# However many deeds were signed before they came to look, it is one house
				# that grows, out of what stood before the first into what the last one says.
				var deeds := GameState.reveals.filter(func(other: String) -> bool: return other.begins_with("house:"))
				if entry != deeds.back():
					continue
				var own := HouseArt.own_rect(world.view)
				var size := Town.house_size(int(key))
				var seen := Vector2(own.get_center() * MapView.TILE) + BUILDING_FRAMING
				var stop := {"at": seen, "line": String(size["line"]), "detail": String(size["detail"])}
				if int(key) == Crowning.CASTLE:
					# Up the hill, whole, whatever stood on Hearth Lane.
					stop.merge({"at": HouseArt.foot_of(own) - Vector2(0, CASTLE_OVER), "far": true, "grown_from": RebuildRise.CASTLE_RUIN, "sound": "town_grows"}, true)
				else:
					# As high as its towers want, its door still over the plate.
					stop["at"].y = minf(seen.y, HouseArt.foot_of(own).y - WorldArt.size("houses_hero", HouseArt.OWN[int(key)]).y + TOWERS_SEEN)
					stop["grown_from"] = HouseArt.OWN[int(String(deeds.front()).get_slice(":", 1)) - 1]
				stops.append(stop)
			"wing":
				var ground := Town.footprint(key)[0]
				var shop: Dictionary = world.view.homes.filter(func(home: Dictionary) -> bool: return ground.encloses(home["rect"]))[0]
				stops.append({
					"at": Vector2(ground.get_center() * MapView.TILE) + BUILDING_FRAMING,
					"line": Text.t("%s: one wing bigger.") % Town.deeds()[key]["name"],
					"detail": "%s\n%s" % [Town.deeds()[key]["wing"]["said"], Text.t("It brings in %d gold a day now.") % Town.daily_rent(key, true, GameState.town_tier())],
					"project": key, "grown_from": String(shop["piece"]).trim_suffix(HouseArt.GROWN), "raises": ground,
				})
			"age":
				var newcomers := Npcs.newcomers(int(key))
				stops.append({
					"at": MapView.center(Town.square()),
					"line": Text.t("Pixelheim is a %s now.") % String(Town.tier(int(key))["name"]).to_lower(),
					"detail": Text.t("New in town: %s.") % ", ".join(newcomers.map(Text.mid)) if not newcomers.is_empty() else "",
					"sound": "town_grows", "dust": true, "age": int(key),
				})
				if GameState.holdings.festival_on():
					stops.append({
						"at": MapView.center(Vector2i(int(Town.festival("barker")["x"]), int(Town.festival("barker")["y"]))),
						"line": Text.t("And today it celebrates: stalls on the square, and a ring toss with a prize for the best throw."),
					})
			"home":
				stops.append({"at": MapView.center(Town.square()), "line": Town.homecoming(int(key))})
			"standing":
				stops.append(Standing.stop(int(key)))
			"late":
				stops.append(Standing.late())
			"given":
				# In the mayor's hand since he came out to speak.
				if handed == null:
					handed = NameScene.new(world, String(Standing.all()[int(key)]["art"]))
					stops[-1]["set"] = handed
				stops.append(Standing.given(int(key), handed))
			"key":
				stops.append_array(Standing.handed(OneSide.data()["key"], NameScene.new(world, "key")))
			"road":
				stops.append(Standing.road(key))
			"post":
				stops.append(Post.named())
			"scale":
				var sunk: Dictionary = Bells.data()["sunk"]
				stops.append({"at": MapView.center(Town.square()), "line": String(sunk["line"]), "detail": String(sunk["detail"])})
			"crown":
				var crown := CrownScene.new(world)
				var egg := EggScene.new(world)
				egg.after = crown.settle
				stops.append_array(Crowning.stops(GameState, crown) + Brood.stops(GameState, egg))
			"egg":
				stops.append_array(Brood.stops(GameState, EggScene.new(world), true))
			"country":
				stops.append_array(Country.stops(GameState, CountryScene.new(world)))
				done = _sit_down
			"supper":
				stops.append(Country.supper(GameState.settlement))
			"hunt":
				stops.append({"at": MapView.center(Town.bounty_board() + Vector2i(0, 3)), "line": Hunts.homecoming(key, GameState.progression.story_seen)})
			"settler":
				# Someone the story brought home, at their door (PIX-255: Wenna
				# at Sela's inn, and Maren in the doorway).
				var home: Dictionary = Town.recruit(key).get("homecoming", {})
				if not home.is_empty():
					stops.append({
						"at": MapView.center(Vector2i(int(home["x"]), int(home["y"]))) + BUILDING_FRAMING,
						"line": String(home["line"]), "detail": String(home.get("detail", "")),
						"folk": home.get("folk", []),
					})
					# Beside them: one just come out of that door stood
					# right before Maren.
					if home.has("hero"):
						stops[-1]["hero"] = MapView.center(Vector2i(int(home["hero"]["x"]), int(home["hero"]["y"])))
			"opens":
				# The next age stands open: whoever came to say thank you is
				# round the board, which says what it asks.
				var opens: Dictionary = Town.age(int(key)).get("opens", {})
				if not opens.is_empty():
					GameState.mark_seen(entry)
					var before := MapView.center(Town.project_board() + Vector2i(0, 2))
					stops.append({
						"at": MapView.center(Town.project_board()), "line": String(opens["line"]),
						"detail": String(opens.get("detail", "")), "hero": before, "view": before + Vector2(0, MapView.TILE), "hail": true,
						"crowd": THANKFUL.map(func(off: Vector2i) -> Vector2: return before + Vector2(off * MapView.TILE)),
					})
	GameState.reveals.clear()
	var flags := HarnessFlags.given()
	var staged := asked or flags.has("reveal") or flags.has("rebuilt") or flags.has("--rise") or flags.has("--own") or flags.has("standing") or flags.has("crowning") or flags.has("country") or flags.has("brought") or flags.has("lookbook")
	if stops.is_empty() or (world.harness and not staged):
		# No tour to change the town: it is drawn again all the same.
		if redraws:
			world.arrival.draw_grown()
		return
	var tour := preload("res://scripts/reveal_screen.gd").new()
	tour.world = world
	tour.stops = stops
	tour.redraws = redraws
	tour.on_done = done
	world.add_child(tour)


## The village's next age, opened by what the hero has just done in it (a letter
## handed over), is told there and then: once the talk is over, by day, with
## nothing after them. Done anywhere else, it waits for them to walk in.
func tell_age_open() -> void:
	if world.map.id != "town" or world.crossing.passing or world.player.aloft or _is_busy() or not _square_is_free():
		return
	GameState.holdings.note_age_open()
	if GameState.reveals.any(func(entry: String) -> bool: return entry.begins_with("opens:")):
		play_reveals(false, true)


## A business's wing goes up as its owner first stands in the village to see it, and
## Mirelle's bank as somebody does.
func note_wings() -> void:
	if world.map.id == "town" and GameState.progression.bells == Bells.NONE:
		GameState.reveals.append_array(GameState.holdings.unseen_wings(true).map(func(map_id: String) -> String: return ("project:" if map_id == Town.BANK else "wing:") + map_id))


## The village has a new name for the courier (Standing): told last on the
## tour, by day, when there are people about to hear it; then what comes with it
## (and with any before it that came empty-handed: Standing.owed), each road it
## opens that the story hadn't (Gates), and the post box (Post).
func note_standing() -> void:
	var earned := Standing.earned(GameState.settlement)
	var told := Standing.told(GameState.progression.story_seen)
	var owed := Standing.owed(maxi(earned, told), GameState.progression.story_seen)
	if (earned <= told and owed.is_empty()) or not _square_is_free():
		return
	var shut := Gates.all().filter(_is_shut)
	var posted := GameState.posting.is_open()
	for step in range(1, earned + 1):
		GameState.mark_seen(Standing.seen_id(step))
	GameState.reveals.append("standing:%d" % earned if earned > told else "late:")
	for step: int in owed:
		GameState.mark_seen(Standing.given_id(step))
		GameState.reveals.append("given:%d" % step)
	for gate: Dictionary in shut:
		if not _is_shut(gate):
			GameState.reveals.append("road:%s" % gate["id"])
	if not posted and GameState.posting.is_open():
		GameState.reveals.append("post:")


func _is_shut(gate: Dictionary) -> bool:
	return not Gates.is_open(gate, GameState.progression, GameState.settlement, GameState.world.discovered)


## Everybody waits before their door with a crown (Crowning), last on the tour
## too.
func note_crowning() -> void:
	if Crowning.due(GameState.settlement, GameState.progression.story_seen) and _square_is_free():
		GameState.reveals.append("crown:")


## All five places have joined (Country): the square waits with their envoys.
func note_country() -> void:
	if Country.due(GameState) and _square_is_free():
		GameState.reveals.append("country:")


## A hero crowned before anybody thought of an egg (Brood) has it on their own
## step as they come out of the castle, on a day with nothing else to tell.
func note_egg() -> void:
	if not GameState.reveals.is_empty() or not Brood.due(GameState) or not _square_is_free():
		return
	if world.player.position.distance_to(MapView.center(CrownScene.HERO)) < 3 * MapView.TILE:
		GameState.reveals.append("egg:")


## The key of the village, for whom it loves (OneSide), on a day with nothing else to tell.
func note_key() -> void:
	if GameState.reveals.is_empty() and OneSide.key_due(GameState) and _square_is_free():
		GameState.mark_seen(OneSide.KEY)
		GameState.reveals.append("key:")


## The country's flag chosen again, by the castle's council table.
func change_flag() -> void:
	var scene := CountryScene.new(world, CountryScene.BY_THE_TABLE)
	var view := MapView.center(CountryScene.BY_THE_TABLE)
	var asked := Country.flag_asked(scene, view, func(cloth: String, device: Dictionary) -> Dictionary:
		Country.fly(GameState, cloth, device["id"])
		return {"at": view, "sound": "fund", "line": String(Realm.birth()["drawn"])})
	asked.merge({"set": scene, "line": String(Realm.birth()["again"])}, true)
	var tour := preload("res://scripts/reveal_screen.gd").new()
	tour.world = world
	tour.stops.assign([asked])
	world.add_child(tour)


## Its flag up, that evening's feast: hours on, so out of the dark, the town
## drawn again as it is dressed for one, then shown.
func _sit_down() -> void:
	Country.sit_down(GameState)
	GameState.reveals.append("supper:")
	if world.map.id == "town" and await world.hushed_build():
		world.go(world.load_map("town"), world.player_cell, Passage.REDRAW)


## By day, with no bell rung: there are people about.
func _square_is_free() -> bool:
	return not DayNight.is_night(GameState.world.steps) and GameState.progression.bells == Bells.NONE and not Bells.due(GameState.progression, GameState.settlement)


## The escort's wagon on its map, unless it's there already or was lost a
## moment ago.
func tend_escort() -> void:
	var due := GameState.questing.escort_due(world.map.id)
	if due.is_empty():
		return
	if escort != null and is_instance_valid(escort):
		return
	if GameClock.played() - escort_lost_at < 4.0:
		return
	var quest_id: String = due["quest"]["id"]
	escort = preload("res://scripts/escort.gd").new()
	escort.world = world
	escort.def = due["def"]
	escort.add_to_group("decor")
	escort.arrived.connect(func() -> void:
		GameState.questing.escort_arrived(quest_id)
		world.messages.flash(due["def"]["arrived"]))
	escort.lost.connect(func() -> void:
		world.messages.flash(due["def"]["lost"])
		escort_lost_at = GameClock.played()
		var gone := escort
		gone.create_tween().tween_property(gone, "modulate:a", 0.0, 1.0).finished.connect(gone.queue_free))
	world.actors.add_child(escort)


## The clocks of the quests against time tick, and the one running shows.
func run_clocks(delta: float) -> void:
	var ticked := GameState.questing.tick_runs(delta)
	if ticked["message"] != "":
		world.messages.flash(ticked["message"])
	for chest_id: String in ticked["rearmed"]:
		if world.view.chest_sprites.has(chest_id):
			for chest: Dictionary in Interactables._data()["chests"]:
				if chest["id"] == chest_id:
					ChestsLayer.show_chest(world.view.chest_sprites[chest_id], false)
	# A find picked off the ground here (Pike's wisp, PIX-584) lies there again.
	if not ticked["rearmed"].is_empty():
		ChestsLayer.show_finds(world.view)
	var running := GameState.questing.timed_run()
	if running.is_empty() or world.hud.root == null:
		if run_clock != null:
			run_clock.queue_free()
			run_clock = null
		return
	if run_clock == null:
		run_clock = PanelContainer.new()
		run_clock.add_theme_stylebox_override("panel", UiStyle.plate(12))
		run_clock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		run_clock.add_child(UiStyle.strong("", 16, UiStyle.INK))
		world.hud.root.add_child(run_clock)
	var left := ceili(float(running["left"]))
	var shown: Label = run_clock.get_child(0)
	shown.text = Text.t("%s  %d:%02d") % [running["quest"]["timed"]["clock"], left / 60, left % 60]
	shown.add_theme_color_override("font_color", UiStyle.LAMP if left <= 30 else UiStyle.INK)
	run_clock.reset_size()
	# Under the clock of the day (PIX-246).
	run_clock.position = Vector2(1280 - 24 - run_clock.size.x, Hud.UNDER_CLOCK)
