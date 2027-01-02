extends Feature
## areas: trade field quest +deepwood*
## Woodcutting (Tom: "it falls where you said"): the trees with Bertil's ring of chalk
## (FelledLayer) and E on one, the axe in hand (FellingPlay). What falls is the world's for
## good: a bridge over a stream, a trunk till Bram's cart comes, a stump, and by it the
## young tree one plants. The rules are Felling's.

const NODE := "felling"
## The story ledger's word for what was found at a bridge's end; the third piece.
const FOUND := "find:"
const GROVE := "woodcutting_3"
## How long a trunk lies in the way before somebody has pinned a note to it, in steps.
const NOTED := 30
## Where Bertil is by the young wood, and who sits on its bench once the trees are head-high.
const HE_SITS := Vector2i(42, 25)
const SITTERS: Array[Dictionary] = [
	{"id": "grove_elder", "sprite": "crowd_elder", "x": 41, "y": 24, "seat": [666, 400], "hours": [8, 19], "lines": ["I burned my hand here, the Night of Ash. Now I come and sit. It's the same hand."]},
	{"id": "grove_reader", "sprite": "crowd_reader", "x": 42, "y": 24, "seat": [682, 400], "hours": [8, 19], "lines": ["I read to them. Somebody said it helps. I've done two chapters. They've not complained."]},
]
## The sheep's way home from her island: over the trunk, and up the road.
const HOMEWARD: Array[Vector2] = [Vector2(170, 168), Vector2(88, 168), Vector2(56, 128), Vector2(40, 104), Vector2(4, 104)]

## The last one's way and grade, for the report.
var _went := ""
## How each marked tree of the map was last seen (Felling), to draw it again when the
## cart has been or the young one has grown.
var _seen := {}


func flags_after() -> String:
	return "--hand"


func layers() -> Dictionary[String, MapLayer]:
	return {"felled": FelledLayer.new()}


static func playing(world: World) -> FellingPlay:
	return world.get_node_or_null(NODE) as FellingPlay


static func _row_at(world: World, cell: Vector2i) -> Dictionary:
	for row: Dictionary in Felling.on_map(world.map.id):
		if Felling.cell_of(row) == cell:
			return row
	return {}


## What a bridge leads to, or what stands there to be read, on `cell`; {} for nothing.
static func _about_at(world: World, cell: Vector2i) -> Dictionary:
	for row: Dictionary in Felling.finds(world.map.id) + Felling.stands_about(world.map.id, GameState.progression.story_seen):
		if cell in Felling.under(row) and row.has("line") and not GameState.has_seen(FOUND + String(row["id"])):
			return row
	return {}


## The peg on `cell` a young tree is wanted at (the third piece), {} for none.
static func _peg_at(world: World, cell: Vector2i) -> Dictionary:
	if Tales.beat(GROVE, GameState).get("id", "") != "plant":
		return {}
	for row: Dictionary in Felling.grove():
		if row["mapId"] == world.map.id and Felling.cell_of(row) == cell and not GameState.world.timber.has(row["id"]):
			return row
	return {}


func every_second(world: World) -> void:
	if world.view == null or playing(world) != null:
		return
	var moved := false
	for row: Dictionary in Felling.on_map(world.map.id) + Felling.grove():
		var now := [Felling.fresh(row, GameState.world.timber, GameState.world.steps), Felling.age(row["id"], GameState.world.timber, _today())]
		if _seen.get(row["id"], now) != now and row["mapId"] == world.map.id:
			moved = true
			if row.has("lies"):
				FelledLayer.raise(world.view, row)
		_seen[row["id"]] = now
	if moved:
		FelledLayer.raise_about(world.view)
	_bring_bertil(world)


## The morning he comes to see the wood, the hero already there: he is there once they look away.
func _bring_bertil(world: World) -> void:
	if world.map.id == Felling.grove()[0]["mapId"] and Tales.at(GROVE, "judged", GameState) and not world.camera_rig.in_view(Vector2(HE_SITS * MapView.TILE), 24.0) \
			and not world.get_tree().get_nodes_in_group("npcs").any(func(who: Npc) -> bool: return who.data["id"] == "deep_bertil"):
		world.folk.respawn()


## Bertil at the young wood the day he judges it, and from then on two who sit there.
func placed(folk: Array, map_id: String) -> Array:
	var there: bool = Tales.at(GROVE, "judged", GameState)
	if map_id == "deepwood" and there:
		return folk.filter(func(who: Dictionary) -> bool: return who["id"] != "deep_bertil")
	if map_id != Felling.grove()[0]["mapId"]:
		return folk
	if there:
		return folk + [Npcs.by_id("deep_bertil", []).merged({"mapId": map_id, "x": HE_SITS.x, "y": HE_SITS.y, "wander": false}, true)]
	if Tales.told(GROVE, GameState) and Felling.age("grove_oak", GameState.world.timber, _today()) >= 3:
		return folk + SITTERS.map(func(who: Dictionary) -> Dictionary: return who.merged({"mapId": map_id, "name": "", "wander": false, "face": "down", "pose": "sit", "rise": -4}))
	return folk


static func _today() -> int:
	return Gathering.day_of(GameState.world.steps)


func prompt_at(world: World, cell: Vector2i) -> Variant:
	var play := playing(world)
	if play != null:
		var target := play.target()
		return target if target.has_area() else null
	var about := Felling.about(world.map.id)
	if not about.has(cell) and not about.has(world.player_cell):
		return null
	var here := Rect2(Vector2(cell * MapView.TILE), Vector2.ONE * MapView.TILE)
	var row := _row_at(world, cell)
	if not row.is_empty():
		return here if Felling.stands(row["id"], GameState.world.timber, _today()) or not GameState.world.timber[row["id"]].has("planted") else null
	return here if not (_peg_at(world, cell).is_empty() and _about_at(world, cell).is_empty() and _trunk_at(world, cell).is_empty()) else null


## The trunk in somebody's way on `cell`, or under the hero's own feet with nobody by.
static func _trunk_at(world: World, cell: Vector2i) -> Dictionary:
	var there := Felling.trunk_on(world.map.id, cell, GameState.world.timber, GameState.world.steps)
	if there.is_empty() and world.folk.beside().is_empty():
		return Felling.trunk_on(world.map.id, world.player_cell, GameState.world.timber, GameState.world.steps)
	return there


func interact(world: World, cell: Vector2i) -> bool:
	var play := playing(world)
	if play != null:
		play.press()
		return true
	var row := _row_at(world, cell)
	if row.is_empty():
		return _else_at(world, cell)
	if Felling.stands(row["id"], GameState.world.timber, _today()):
		var kept: Dictionary = row.get("piece", {})
		if kept.is_empty() and Trades.step(Felling.TRADE, GameState.hero) == Trades.UNTAUGHT and not Tales.begun("woodcutting_1", GameState):
			world.messages.flash(Text.t("A ring of chalk. Somebody means to come back with an axe."))
		elif not kept.is_empty() and not Tales.begun(kept["tale"], GameState):
			world.messages.flash(Text.t("A ring of chalk, and a name under it: %s. Bertil will know.") % Text.t(kept["word"]))
		else:
			start(world, row)
	elif not GameState.world.timber[row["id"]].has("planted"):
		_plant(world, row)
	else:
		return false
	return true


## E on what isn't one of the marked trees.
func _else_at(world: World, cell: Vector2i) -> bool:
	var peg := _peg_at(world, cell)
	if not peg.is_empty():
		_plant(world, peg)
		return true
	var about := _about_at(world, cell)
	if not about.is_empty():
		_come_upon(world, about)
		return true
	var trunk := _trunk_at(world, cell)
	if not trunk.is_empty():
		_saw(world, trunk)
		return true
	return false


## What a bridge led to: said, kept on the trade's page, and what was in it in the purse.
func _come_upon(world: World, row: Dictionary) -> void:
	var line := Text.t(row["line"])
	if not row.has("name"):
		world.messages.flash(line % GameState.hero.hero_name)
		return
	GameState.mark_seen(FOUND + String(row["id"]))
	Trades.find(Felling.TRADE, row["id"], GameState.hero)
	world.messages.flash(line)
	world.player.drawing.reach()
	if row.has("gold"):
		var gains := Gains.none()
		gains["gold"] = GameState.pack.earn(int(row["gold"]))
		world.fx.show_gains(gains, world.player.position)
	for sheep: Node in world.view.actors.get_children():
		if sheep.get_meta("find", "") == row["id"] and not sheep.is_queued_for_deletion():
			_goes_home(sheep as AnimatedSprite2D)
	GameState.save_now()


## She looks at the trunk, and then there is no stopping her.
func _goes_home(sheep: AnimatedSprite2D) -> void:
	Sound.play("animal_sheep")
	sheep.remove_from_group(FelledLayer.group({"id": "about"}))
	var walk := sheep.create_tween()
	walk.tween_interval(1.2)
	var from := sheep.position
	for to in HOMEWARD:
		walk.tween_callback(func() -> void: sheep.play("walk_" + ("left" if to.x < sheep.position.x else "right")))
		walk.tween_property(sheep, "position", to, from.distance_to(to) / 30.0)
		from = to
	walk.tween_property(sheep, "modulate:a", 0.0, 0.3)
	walk.tween_callback(sheep.queue_free)


## A trunk in somebody's way sawn up by who felled it, once they have read what was pinned to it.
func _saw(world: World, row: Dictionary) -> void:
	if GameState.world.steps - float(GameState.world.timber[row["id"]]["at"]) >= NOTED:
		var notes: Array = Text.doc("felling")["notes"]
		world.messages.flash(Text.t(notes[absi(hash(row["id"])) % notes.size()]))
	var bits := WoodBits.new(hash(row["id"]))
	world.add_child(bits)
	bits.done = true
	var hero := world.player
	hero.set_physics_process(false)
	for i in 4:
		hero.drawing.reach()
		Sound.play("hit_blunt", true, 0.8 + i * 0.05, -6.0)
		bits.chips(hero.position + hero.facing * 9.0, hero.position.y + 6.0, hero.facing, 5, WoodBits.PALE)
		await world.get_tree().create_timer(0.24, false).timeout
		if not is_instance_valid(world) or not is_instance_valid(hero):
			return
	hero.set_physics_process(true)
	Felling.saw(row["id"], GameState.world.timber, GameState.world.steps)
	FelledLayer.raise(world.view, row)
	FelledLayer.raise_about(world.view)
	_seen.erase(row["id"])
	Sound.play("gather")
	GameState.save_now()


func start(world: World, row: Dictionary, bot := "", bot_way := "") -> FellingPlay:
	var play := FellingPlay.new()
	play.name = NODE
	play.world = world
	play.row = row
	play.bot = bot
	play.bot_way = bot_way
	play.ended.connect(_ended.bind(world, play))
	world.add_child(play)
	return play


func _ended(way: String, how: int, world: World, play: FellingPlay) -> void:
	play.name = "felling_done"
	if way == "":
		play.let_go()
		return
	var row := play.row
	Felling.fell(row, way, how, GameState.world.timber, GameState.world.steps)
	Trades.keep(Felling.TRADE, row["kind"], how, GameState.hero)
	_went = "%s %s %s %s" % [row["id"], way, Felling.lies(row, way), ["poor", "good", "superb"][how]]
	var wood := Felling.kind(row)
	var gains := Gains.none()
	Gains.add_item(gains, wood["wood"], int(wood["gives"][how]))
	GameState.pack.add_item(wood["wood"], int(wood["gives"][how]))
	GameState.pack_changed()
	world.fx.show_gains(gains, world.player.position)
	var piece: Dictionary = row.get("piece", {})
	if not piece.is_empty() and Tales.at(piece["tale"], "fell", GameState):
		Tales.choose(piece["tale"], "fell", "well" if Felling.lies(row, way) in piece["wants"] else "ill", GameState)
	# The bridge is there to be walked from now on.
	for cell in Felling.bridged(world.map, GameState.world.timber):
		world.map.grid[cell] = "bridge"
		world.view.drawn_as[cell] = "water"
		BlockersLayer.reopen(world.view, cell)
	FelledLayer.raise(world.view, row)
	FelledLayer.raise_about(world.view)
	play.let_go()
	_seen.erase(row["id"])
	if how == Afternoons.SUPERB:
		Sound.play("quest_done")
	else:
		Sound.play("gather")
	GameState.save_now()


## A young tree by the stump, or where the peg was, pressed in with the foot.
func _plant(world: World, row: Dictionary) -> void:
	var by_stump := row.has("lies")
	Felling.plant(row["id"], GameState.world.timber, _today())
	_seen.erase(row["id"])
	if not by_stump and Felling.grove_planted(GameState.world.timber):
		Tales.go_on(GROVE, GameState)
	GameState.save_now()
	var hero := world.player
	hero.drawing.reach()
	await world.get_tree().create_timer(0.35, false).timeout
	if not is_instance_valid(world) or world.map.id != row["mapId"]:
		return
	if by_stump:
		FelledLayer.raise(world.view, row)
	else:
		FelledLayer.raise_about(world.view)
	var bits := WoodBits.new(hash(row["id"]))
	world.add_child(bits)
	bits.done = true
	for i in 2:
		hero.drawing.spring_from(Vector2(1.14, 0.84))
		bits.dust(FelledLayer.foot(row) + (FelledLayer.YOUNG if by_stump else Vector2.ZERO), 5, 3.0)
		Sound.play("step_dirt")
		await world.get_tree().create_timer(0.3, false).timeout


# --- The harness ------------------------------------------------------------------

## `--fell deep_islet:n:superb`: felled already, that way, a day since.
func before_first_map(flags: HarnessFlags) -> void:
	_went = ""
	for said: String in flags.list("--fell"):
		var part := said.split(":")
		var row := Felling.by_id(part[0])
		if part.size() > 2 and part[2] in ["poor", "good", "superb"]:
			var days := int(part[3]) if part.size() > 3 and part[3].is_valid_int() else 0 if part.size() > 3 else 1
			Felling.fell(row, part[1], ["poor", "good", "superb"].find(part[2]), GameState.world.timber, GameState.world.steps - days * DayNight.DAY_CYCLE_STEPS)
			if part.size() > 3 and part[3].is_valid_int():
				Felling.plant(part[0], GameState.world.timber, _today() - days)
		elif part[0] == "grove":
			for young: Dictionary in Felling.grove():
				Felling.plant(young["id"], GameState.world.timber, _today() - int(part[1]))


## `--fell deep_islet:n:bot`, played by itself to its end (`bot-good`, `bot-late`: a blade
## that sticks, no cry; `bot@6`, its first six seconds alone); `--fell deep_islet:play`, begun, for the keys.
func step_fell(h: Harness) -> void:
	var said: String = h.flags.list("--fell")[0]
	var part := said.split(":")
	if part[0] == "grove" or part[-1] != "play" and not part[-1].begins_with("bot"):
		return
	await h.get_tree().create_timer(0.8).timeout
	var how := part[-1].get_slice("@", 0).get_slice("-", 1) if "-" in part[-1] else "superb"
	var play := start(h.world, Felling.by_id(part[0]), "" if part[-1] == "play" else how, part[1] if part.size() > 2 else "")
	if part[-1] == "play":
		return
	var till := GameClock.seconds() + (float(part[-1].get_slice("@", 1)) if "@" in part[-1] else 60.0)
	while is_instance_valid(play) and play.name == NODE and GameClock.seconds() < till:
		await h.get_tree().physics_frame
	if "@" not in part[-1]:
		await h.get_tree().create_timer(0.8).timeout


# --- The report's fields, by name ---------------------------------------------

func field_felled(report: HarnessReport) -> String:
	if report.world.map == null:
		return ""
	var play := playing(report.world)
	if play != null:
		return "%s at %d" % [play.row["id"], play.state]
	if _went != "":
		return _went
	var out: PackedStringArray = []
	for row: Dictionary in Felling.on_map(report.world.map.id):
		out.append("%s:%s" % [row["id"], "stands" if Felling.stands(row["id"], GameState.world.timber, _today()) else "down %s %d" % [Felling.lying(row, GameState.world.timber, GameState.world.steps), Felling.age(row["id"], GameState.world.timber, _today())]])
	return " ".join(out)
