extends Feature
## areas: town story quest rooms +homes*
## Old Hessa's tale in the world (Hessa): the small cloud over whoever is cross, what
## they say and what the hero answers, the grudge's flight from one to the next and
## then onto the hero, and, once the tale is told, the jar in the cellar that takes one
## of the hero's own. What stands there is HessaLayer's. The
## report's sulks= and jar=; the flows are in tools/flows.d/tale_hessa.txt.

const SULK := "sulk"
const BUCKET := "bucket_red"
## What the hero's hand carries, by its foot.
const HAND := Vector2(-9, 8)
## It hangs there a moment, seen off, then is gone, so far.
const HANGS_S := 0.7
const FLIGHT_S := 1.9
const FLIES := 210.0
## The hero it has settled on grumbles so often.
const GRUMBLES_S := 9

## Whom the hero came to for something else than their temper, till a step away.
var _aside := ""
var _grumbled := 0


func layers() -> Dictionary[String, MapLayer]:
	return {"hessa": HessaLayer.new()}


## `--hessa-felled slime`: that kind felled the hero last.
func before_first_map(flags: HarnessFlags) -> void:
	Hessa.felled(flags.value("--hessa-felled"), GameState)


func flags_after() -> String:
	return "--tale"


func every_second(world: World) -> void:
	_dress(world)
	if not Hessa.on_hero(GameState) or world.foes.in_fight() or Screen.holds() > 0:
		return
	_grumbled += 1
	if _grumbled % GRUMBLES_S == 0:
		var grumbles: Array = Tales.by_id(Hessa.ID)["grumbles"]
		world.fx.say(grumbles[_grumbled / GRUMBLES_S % grumbles.size()], world.player.position + Player.OVER - Vector2(0, 14))


func stepped(world: World) -> void:
	_aside = ""
	_dress(world)


## The grey on everybody it is on now, and off the others; what stands there as the
## tale has it.
func _dress(world: World) -> void:
	if not Hessa.cross(GameState).is_empty() and Tales.kept(Hessa.ID, "seek", GameState, "") == "":
		Hessa.seek(GameState)
	if world.view == null or world.view.actors == null:
		return
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		_wear(villager, not villager.away and not villager.lying() and not Hessa.sulks(villager.data["id"], GameState).is_empty())
		# The bucket given back, he is where the scene left him.
		if villager.data["id"] == "settler_tomas" and world.map.id == "town" and Tales.told_today(Hessa.ID, GameState) and villager.gather_at == Npc.NOWHERE and not Hessa.visit("settler_tomas", GameState).is_empty():
			villager.gather_at = Hessa.BESIDE
			villager.rest_face = "left"
			villager.place_at(Hessa.BESIDE)
	_wear(world.player, Hessa.on_hero(GameState))
	_carry(world.player, Tales.beat(Hessa.ID, GameState).get("id", "") == "back")
	HessaLayer.refresh(world.view)


## Over the head of `who`, at the highest it goes, so it never bobs with them; sky
## between the two, or it was a wig.
static func _over(who: Node2D) -> Vector2:
	var drawn: AnimatedSprite2D = who.get("sprite")
	return Vector2(0, floorf(Ink.crown(drawn.sprite_frames, [Figures.pick(drawn.sprite_frames, "walk", "down")], drawn.position, drawn.scale)) - 7.0)


static func _wear(who: Node2D, grey: bool) -> void:
	var there := who.get_node_or_null(SULK)
	if grey and there == null:
		var sulk := _sulk()
		sulk.position = _over(who)
		who.add_child(sulk)
		# In the place of their mark.
		if who is Npc:
			(who as Npc).unmarked = true
	elif not grey and there != null:
		if who is Npc:
			(who as Npc).unmarked = false
			if who.data["id"] == "alchemist_vex":
				there.modulate = Color(0.72, 1.0, 0.7)
		# Let go of, it goes up like steam.
		there.name = "gone"
		if GameState.settings.reduce_motion:
			there.queue_free()
			return
		var steam := there.create_tween()
		steam.tween_property(there, "position:y", there.position.y - 16.0, 0.9)
		steam.parallel().tween_property(there, "modulate:a", 0.0, 0.9)
		steam.tween_callback(there.queue_free)


## The red bucket in the hero's hand, from under its cloth up to Hessa.
static func _carry(hero: Node2D, held: bool) -> void:
	var there := hero.get_node_or_null(BUCKET)
	if held and there == null:
		var bucket := WorldArt.sprite(HessaLayer.FAMILY, BUCKET)
		bucket.name = BUCKET
		bucket.position = HAND
		bucket.z_index = 1
		hero.add_child(bucket)
	elif not held and there != null:
		there.free()


static func _sulk() -> AnimatedSprite2D:
	var sulk := AnimatedSprite2D.new()
	sulk.name = SULK
	sulk.sprite_frames = WorldArt.frames(HessaLayer.FAMILY, SULK, 7.0)
	sulk.z_index = 1
	if not GameState.settings.reduce_motion:
		sulk.play()
	return sulk


# --- A word with somebody cross --------------------------------------------------

func interact(world: World, cell: Vector2i) -> bool:
	if world.map.id == Hessa.CELLAR and _at_jar(cell):
		_fill(world)
		return true
	if world.map.id == Hessa.CELLAR and cell == HessaLayer.CLOTH and Hessa.covered(GameState) and not Tales.at(Hessa.ID, "cloth", GameState):
		world.messages.flash(Text.t("Something under a cloth, behind everything else. Somebody didn't want to look at it."))
		return true
	var beside: Dictionary = world.folk.beside()
	if beside.is_empty():
		return false
	var who := Hessa.sulks(beside["npc"]["id"], GameState)
	if who.is_empty() or _wanted(who["id"]) or _aside == who["id"]:
		return false
	var box := DialogueBox.new()
	box.npc = (beside["npc"] as Dictionary).merged({"id": "tale", "lines": who["lines"]}, true)
	box.choices = [Text.t("That grudge is somebody else's"), Text.t("Fair enough. I'd be cross too"), Text.t("I came about something else")]
	box.replies = [who["told"], who["nodded"], ""]
	box.on_choice = func(index: int) -> void:
		if index == 2:
			_aside = who["id"]
			GameState.dialogue_closed.connect(func(_who: String) -> void: world.interaction.interact.call_deferred(), CONNECT_ONE_SHOT)
			return
		GameState.dialogue_closed.connect(func(_who: String) -> void: _answered.call_deferred(world, beside["who"], who["id"], index == 0), CONNECT_ONE_SHOT)
	world.player.face(Vector2(beside["side"]))
	(beside["who"] as Npc).look_to(-(beside["side"] as Vector2i))
	world.add_child(box)
	return true


## Whether `id` has something of the story's or an errand's for the hero first.
static func _wanted(id: String) -> bool:
	return not GameState.questing.quest_to_hand_in(id).is_empty() or not GameState.questing.letter_for(id).is_empty() \
			or not GameState.posting.carried_for(id).is_empty()


func _answered(world: World, villager: Npc, id: String, told: bool) -> void:
	var gone := Hessa.answer(id, told, GameState)
	if gone and is_instance_valid(villager):
		if villager.has_node(SULK):
			villager.get_node(SULK).free()
			villager.unmarked = false
		_fly(world, villager.position + _over(villager))
	_dress(world)
	if gone and Hessa.on_hero(GameState):
		world.messages.flash(Text.t("It has settled over you. You are suddenly very cross about a bucket."))


## Off the head it was over at `from`: it hangs there, thinking, then is off towards
## whoever has it next, by the door of a room, or round and down onto the hero, whose
## own comes out as it lands.
func _fly(world: World, from: Vector2) -> void:
	Sound.play("forget")
	if GameState.settings.reduce_motion:
		return
	var sulk := _sulk()
	sulk.name = "flying"
	sulk.position = from
	sulk.z_index = 60
	world.view.actors.add_child(sulk)
	var hero := world.player
	var home := Hessa.on_hero(GameState)
	if home:
		_wear(hero, true)
		(hero.get_node(SULK) as CanvasItem).hide()
	# Over the roofs, out of doors.
	var away := from + (_next(world) - from).limit_length(FLIES) - Vector2(0, 60 if world.map.id == "town" else 0)
	var flight := sulk.create_tween()
	flight.tween_property(sulk, "position:y", from.y - 10.0, HANGS_S).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	flight.tween_method(func(share: float) -> void:
		var to := hero.position + _over(hero) if home else away
		sulk.position = ((from - Vector2(0, 10)).lerp(to, share * share) + Vector2(sin(share * TAU) * 14.0, -sin(share * PI) * 20.0)).round()
		sulk.modulate.a = 1.0 if home else minf(1.0, (1.0 - share) * 5.0), 0.0, 1.0, FLIGHT_S)
	flight.tween_callback(func() -> void:
		if home and hero.has_node(SULK):
			(hero.get_node(SULK) as CanvasItem).show()
		sulk.queue_free())


## Where it makes for: the door of a room, in the village whoever has it now.
static func _next(world: World) -> Vector2:
	var at := {}
	for who: Dictionary in Hessa.cross(GameState):
		if who.has("carries"):
			at = Bearing.at_person("", "", who["id"], GameState.progression, GameState.settlement)
	if at.get("map_id", "") == world.map.id:
		return MapView.center(at["cell"])
	for door: Vector2i in world.map.portals:
		if world.map.id != "town" or world.map.portals[door].get("mapId", "") == at.get("map_id", ""):
			return MapView.center(door)
	return world.player.position


# --- A jar of the hero's own ------------------------------------------------------

static func _at_jar(cell: Vector2i) -> bool:
	return RoomArt.placed(Hessa.CELLAR, "desk_empty").has_point(cell)


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if world.map.id != Hessa.CELLAR or not (_at_jar(cell) or cell == HessaLayer.CLOTH and Hessa.covered(GameState)):
		return null
	return world.interaction.things.as_drawn(cell)


func _fill(world: World) -> void:
	var jar: Dictionary = Tales.by_id(Hessa.ID)["jar"]
	var kind := Hessa.last_fall(GameState)
	var today := Hessa.put_down(GameState)
	if today != "":
		world.messages.flash(jar["full"] % [Bestiary.monster(today)["name"], roundi(Hessa.LIGHTER * 100)])
	elif kind == "" or not Tales.told(Hessa.ID, GameState):
		world.messages.flash(jar["none"] if kind == "" else jar["waits"])
	else:
		var name: String = Bestiary.monster(kind)["name"]
		var box := DialogueBox.new()
		box.npc = {"id": "tale", "name": jar["name"], "lines": [jar["ask"]]}
		box.choices = [jar["felled"] % name, jar["leave"]]
		box.replies = [jar["put"] % [name, roundi(Hessa.LIGHTER * 100)], jar["left"]]
		box.on_choice = func(index: int) -> void:
			if index == 0:
				Hessa.put(GameState)
				Sound.play("forget")
		world.add_child(box)


# --- The report's fields, by name ---------------------------------------------

func field_jar(report: HarnessReport) -> String:
	return Hessa.put_down(GameState) if report.world.map != null else ""


## Whose shoulders on this map the grey is on, and where the arrow leads.
func field_sulks(report: HarnessReport) -> String:
	if not Tales.begun(Hessa.ID, GameState) or Tales.told(Hessa.ID, GameState):
		return ""
	_dress(report.world)
	var on: Array = report.world.get_tree().get_nodes_in_group("npcs").filter(func(villager: Npc) -> bool: return villager.has_node(SULK)).map(func(villager: Npc) -> String: return villager.data["id"])
	on.sort()
	if report.world.player.has_node(SULK):
		on.append("hero")
	return "%s seek:%s" % [",".join(on), Tales.kept(Hessa.ID, "seek", GameState, "")]
