extends Feature
## areas: trade field quest +deepwood*
## Woodcutting (Tom: "it falls where you said"): the trees with Bertil's ring of chalk
## (FelledLayer) and E on one, the axe in hand (FellingPlay). What falls is the world's for
## good: a bridge over a stream, a trunk till Bram's cart comes, a stump, and by it the
## young tree one plants. The rules are Felling's.

const NODE := "felling"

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


## The trunk somebody would saw up, {} for none on `cell`: what lies and is no bridge.
static func _trunk_at(world: World, cell: Vector2i) -> Dictionary:
	for row: Dictionary in Felling.on_map(world.map.id):
		var lies := Felling.lying(row, GameState.world.timber, GameState.world.steps)
		if lies != "" and not GameState.world.timber[row["id"]].has("over") and Felling.lies(row, lies) != "water" and cell in Felling.cells(row, lies):
			return row
	return {}


func every_second(world: World) -> void:
	if world.view == null or playing(world) != null:
		return
	for row: Dictionary in Felling.on_map(world.map.id):
		var now := [Felling.fresh(row, GameState.world.timber, GameState.world.steps), Felling.age(row["id"], GameState.world.timber, _today())]
		if _seen.get(row["id"], now) != now:
			FelledLayer.raise(world.view, row)
		_seen[row["id"]] = now


static func _today() -> int:
	return Gathering.day_of(GameState.world.steps)


func prompt_at(world: World, cell: Vector2i) -> Variant:
	var play := playing(world)
	if play != null:
		var target := play.target()
		return target if target.has_area() else null
	var row := _row_at(world, cell)
	if row.is_empty():
		return null
	var id: String = row["id"]
	if Felling.stands(id, GameState.world.timber, _today()) or not GameState.world.timber[id].has("planted"):
		return Rect2(Vector2(cell * MapView.TILE), Vector2.ONE * MapView.TILE)
	return null


func interact(world: World, cell: Vector2i) -> bool:
	var play := playing(world)
	if play != null:
		play.press()
		return true
	var row := _row_at(world, cell)
	if row.is_empty():
		return false
	if Felling.stands(row["id"], GameState.world.timber, _today()):
		if not Trades.is_open(Felling.TRADE):
			world.messages.flash(Text.t("A ring of chalk. Somebody means to come back with an axe."))
			return true
		start(world, row)
	elif not GameState.world.timber[row["id"]].has("planted"):
		_plant(world, row)
	else:
		return false
	return true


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
	play.queue_free()
	if way == "":
		return
	var row := play.row
	Felling.fell(row, way, how, GameState.world.timber, GameState.world.steps)
	Trades.keep(Felling.TRADE, row["kind"], how, GameState.hero)
	_went = "%s %s %s %s" % [row["id"], way, Felling.lies(row, way), ["poor", "good", "superb"][how]]
	# The bridge is there to be walked from now on.
	for cell in Felling.bridged(world.map, GameState.world.timber):
		world.map.grid[cell] = "bridge"
		world.view.drawn_as[cell] = "water"
		BlockersLayer.reopen(world.view, cell)
	FelledLayer.raise(world.view, row)
	_seen.erase(row["id"])
	if how == Afternoons.SUPERB:
		Sound.play("quest_done")
	else:
		Sound.play("gather")
	GameState.save_now()


## A young tree by the stump, pressed in with the foot.
func _plant(world: World, row: Dictionary) -> void:
	Felling.plant(row["id"], GameState.world.timber, _today())
	GameState.save_now()
	var hero := world.player
	hero.drawing.reach()
	await world.get_tree().create_timer(0.35, false).timeout
	if not is_instance_valid(world) or world.map.id != row["mapId"]:
		return
	FelledLayer.raise(world.view, row)
	var bits := WoodBits.new(hash(row["id"]))
	world.add_child(bits)
	bits.done = true
	for i in 2:
		hero.drawing.spring_from(Vector2(1.14, 0.84))
		bits.dust(FelledLayer.foot(row) + FelledLayer.YOUNG, 5, 3.0)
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
			Felling.fell(row, part[1], ["poor", "good", "superb"].find(part[2]), GameState.world.timber, GameState.world.steps - (DayNight.DAY_CYCLE_STEPS if part.size() < 4 else 0))
			if part.size() > 3 and part[3].is_valid_int():
				Felling.plant(part[0], GameState.world.timber, _today() - int(part[3]))


## `--fell deep_islet:n:bot`, played by itself to its end (`bot-good`, `bot-late`: a blade
## that sticks, no cry; `bot@6`, its first six seconds alone); `--fell deep_islet:play`, begun, for the keys.
func step_fell(h: Harness) -> void:
	var said: String = h.flags.list("--fell")[0]
	var part := said.split(":")
	if part[-1] != "play" and not part[-1].begins_with("bot"):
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
