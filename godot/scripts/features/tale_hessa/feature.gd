extends Feature
## areas: town story quest rooms +homes*
## Old Hessa's tale in the world (Hessa): the grey on the shoulders of whoever is
## cross, what they say and what the hero answers, the grudge's flight from one to
## the next and then onto the hero, and, once the tale is told, the jar in the
## cellar that takes one of the hero's own. What stands there is HessaLayer's. The
## report's sulks= and jar=; the flows are in tools/flows.d/tale_hessa.txt.

const SULK := "sulk"
## Where it sits, from the middle of whoever has it: the shoulder, clear of a face.
const SHOULDER := Vector2(10, -11)
const BUCKET := "bucket_red"
## And what the other hand carries, by its foot.
const HAND := Vector2(-9, 8)
const FLIGHT_S := 1.3


func layers() -> Dictionary[String, MapLayer]:
	return {"hessa": HessaLayer.new()}


## `--hessa-felled slime`: that kind felled the hero last.
func before_first_map(flags: HarnessFlags) -> void:
	Hessa.felled(flags.value("--hessa-felled"), GameState)


func flags_after() -> String:
	return "--tale"


func every_second(world: World) -> void:
	_dress(world)
	if world.map.id == "town" and Tales.told(Hessa.ID, GameState):
		_to_the_lamp(world)


## Her evenings, once it is given back: she stands by Old Tomas under his favourite
## lamp (her `evening`), who never left her shrine, and is home by the morning.
static func _to_the_lamp(world: World) -> void:
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.data["id"] != "shrine_keeper" or villager.away:
			continue
		var at := Evenings.cell_on("town", villager.data, GameState.progression, GameState.settlement, GameState.world.steps)
		villager.rest_face = "down" if at == Npc.NOWHERE else String(villager.data["evening"]["face"])
		if at == Npc.NOWHERE:
			at = villager.home
		if villager.cell != at and not world.camera_rig.in_view(villager.position, MapView.TILE) and not world.camera_rig.in_view(MapView.center(at), MapView.TILE):
			villager.place_at(at)
		villager.gather_at = at if villager.cell != villager.home or at != villager.home else Npc.NOWHERE


func stepped(world: World) -> void:
	_dress(world)


## The grey on everybody it is on now, and off the others; what stands there as the
## tale has it.
func _dress(world: World) -> void:
	if not Hessa.cross(GameState).is_empty() and Tales.kept(Hessa.ID, "seek", GameState, "") == "":
		Hessa.seek(GameState)
		# Said yes to: the arrow goes from one to the next of them.
		if Tales.at(Hessa.ID, "first", GameState):
			GameState.progression.tracked = Tales.KEY + Hessa.ID
	if world.view == null or world.view.actors == null:
		return
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		_wear(villager, not villager.away and not villager.lying() and not Hessa.sulks(villager.data["id"], GameState).is_empty())
	_wear(world.player, Hessa.on_hero(GameState))
	_carry(world.player, Tales.beat(Hessa.ID, GameState).get("id", "") == "back")
	HessaLayer.refresh(world.view)


static func _wear(who: Node2D, grey: bool) -> void:
	var there := who.get_node_or_null(SULK)
	if grey and there == null:
		var sulk := _sulk()
		sulk.position = SHOULDER
		who.add_child(sulk)
	elif not grey and there != null:
		# Let go of, it goes up like steam.
		there.name = "gone"
		if GameState.settings.reduce_motion:
			there.queue_free()
			return
		var steam := there.create_tween()
		steam.tween_property(there, "position:y", SHOULDER.y - 16.0, 0.9)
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
	if who.is_empty() or _wanted(who["id"]):
		return false
	var box := DialogueBox.new()
	box.npc = (beside["npc"] as Dictionary).merged({"id": "tale", "lines": who["lines"]}, true)
	box.choices = [Text.t("That isn't yours to be cross about"), Text.t("Fair enough. I'd be cross too")]
	box.replies = [who["told"], who["nodded"]]
	box.on_choice = func(index: int) -> void:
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
		_fly(world, villager.position + SHOULDER)
	_dress(world)
	if gone and Hessa.on_hero(GameState):
		world.messages.flash(Text.t("It has settled on your shoulder. You are suddenly very cross about a bucket."))


## Off the shoulder at `from`: up in a curl and away, towards whoever has it next,
## or round and down onto the hero, whose own comes out as it lands.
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
	var away := from + Vector2(150 if from.x < 700 else -150, -110)
	var flight := sulk.create_tween()
	flight.tween_method(func(share: float) -> void:
		var to := hero.position + SHOULDER if home else away
		sulk.position = (from.lerp(to, share * share) + Vector2(sin(share * TAU) * 14.0, -sin(share * PI) * 34.0)).round()
		sulk.modulate.a = 1.0 if home else minf(1.0, (1.0 - share) * 3.0), 0.0, 1.0, FLIGHT_S)
	flight.tween_callback(func() -> void:
		if home and hero.has_node(SULK):
			(hero.get_node(SULK) as CanvasItem).show()
		sulk.queue_free())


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
