class_name JarScene
## areas: town story rooms
## The jar set on Sela's counter, the first time the hero comes in after somebody has
## laid a pebble for them: Pip's idea, Nell's counting, Sela's napkin. Three lines and
## ten seconds; E goes on, Esc skips, and either way it stands there.

const PIP := "kid_pip"
const NELL := "kid_nell"
const SELA := "innkeeper"
## Where the two wait at the counter, the cell before the jar left to the hero.
const WAIT := {PIP: [JarLayer.ROOM, Vector2i(5, 4), "up"], NELL: [JarLayer.ROOM, Vector2i(6, 4), "up"]}
## When they aren't in bed.
const UP := [7, 21]
## From how high it is set down, and how long that takes.
const LIFTED := 9.0
const DOWN_S := 0.7


## Whether it waits to be set there: not before Nell lives in the village, nor over
## somebody else's dinner.
static func due() -> bool:
	var hour := DayNight.minute_of(GameState.world.steps) / 60
	return not GameState.progression.pebbles.is_empty() and not GameState.has_seen(JarLayer.SET) and GameState.progression.prologue == Prologue.DONE \
			and GameState.progression.bells == Bells.NONE and hour >= UP[0] and hour < UP[1] \
			and GameState.settlement.town_tier >= int(Npcs.by_id(NELL, [])["minTownTier"]) and not SniktDinner.laid_now(GameState)


static func play(world: World) -> void:
	GameState.mark_seen(JarLayer.SET)
	var jar := JarLayer.refresh(world.view)
	if jar == null:
		return
	world.view.relight()
	jar.hide()
	_unmarked(world, true)
	# What one of them had just said would hang there for all of it.
	for said: Node in world.fx.get_children():
		if said.has_meta("word"):
			said.queue_free()
	var read := 1.5 if GameState.settings.large_text else 1.0
	var tour := preload("res://scripts/reveal_screen.gd").new()
	tour.world = world
	tour.stops.assign([
		{"at": jar.position, "line": Text.t("\"It's for YOU. People put a pebble in. White if it was nice. It was MY idea.\""), "play": _set_down.bind(world, tour, jar), "seconds": DOWN_S, "reads": 4.0 * read, "sound": ""},
		{"at": jar.position, "line": Text.t("\"Black if it wasn't. I do the counting. He's lost count twice, and we've only just started.\""), "play": _speaks.bind(world, jar, NELL), "seconds": 0.0, "reads": 4.0 * read, "sound": ""},
		{"at": jar.position, "line": Text.t("\"Well. It's on my good napkin, so it's staying.\""), "play": _speaks.bind(world, jar, SELA), "seconds": 0.0, "reads": 2.6 * read, "sound": ""}])
	tour.on_done = func() -> void:
		jar.show()
		_unmarked(world, false)
	world.add_child(tour)


## While they have the word nothing hangs over their heads; done, the world moves them again.
static func _unmarked(world: World, now: bool) -> void:
	for id: String in [PIP, NELL, SELA]:
		var who := _who(world, id)
		if who != null:
			who.unmarked = now
			who.sprite.process_mode = Node.PROCESS_MODE_INHERIT


static func _who(world: World, id: String) -> Npc:
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.data.get("id", "") == id:
			return villager
	return null


## Whoever has the word turns to the hero: a hop for the children, a nod for Sela. The
## jar is there from their first word, also when E went on before it was set down.
static func _speaks(world: World, jar: Node2D, id: String) -> void:
	jar.show()
	var who := _who(world, id)
	if who == null:
		return
	who.look_to(Vector2i(0, 1))
	if GameState.settings.reduce_motion:
		return
	# The world is held, they are not.
	who.sprite.process_mode = Node.PROCESS_MODE_ALWAYS
	if id == SELA:
		who.sprite.play("grave_down")
	else:
		RevealScreen.hop(who, 1)


## Down onto the counter, and the one pebble rings in it.
static func _set_down(world: World, tour: Node, jar: Node2D) -> void:
	_speaks(world, jar, PIP)
	var rings := Sound.play.bind("pebble", false, PebbleFlight.RINGS[Pebbles.WHITE])
	if GameState.settings.reduce_motion:
		rings.call()
		return
	var glass: Sprite2D = jar.get_node("jar")
	var rests := glass.position.y
	glass.position.y -= LIFTED
	var goes := tour.create_tween()
	goes.tween_property(glass, "position:y", rests, DOWN_S).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	goes.parallel().tween_callback(rings).set_delay(DOWN_S * 0.36)
	# Moved on before it is down, it is down.
	tour.tree_exiting.connect(func() -> void:
		if is_instance_valid(glass):
			glass.position.y = rests)
