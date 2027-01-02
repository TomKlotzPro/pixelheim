extends Feature
## areas: town story trade travel rooms night
## What one only has on one side of what people say (OneSide): the little door in the Town
## Hall's wall and the goose behind it, Rook's back room, its counter and its crate
## (CrateRun), Nell's day (NellDay) and her slate on the square. What Rook and Nell say of
## it is Talks'; the key is handed over by Stage. `--one-side`, and the report's oneside=.

const SLATE := Vector2i(39, 33)

var _run: CrateRun
var _day: NellDay


func flags_after() -> String:
	return "--pebbles"


func layers() -> Dictionary[String, MapLayer]:
	return {"one_side": GooseLayer.new()}


func before_first_map(_flags: HarnessFlags) -> void:
	CrateRun.carried = false
	NellDay.notes = 0


## Rook behind his other counter, and the lantern on the quay while the crate is out.
func placed(folk: Array, map_id: String) -> Array:
	if map_id == "saltmere" and CrateRun.carried:
		return folk + [CrateRun.guard()]
	if map_id != OneSide.BACK:
		return folk
	return folk + [Npcs.by_id(OneSide.data()["rook"]["who"], []).merged({"mapId": map_id, "x": 8, "y": 3, "face": "down", "shop": "back_room"}, true)]


## The crate on the hero's back, its way told as a parcel's is.
func needs(_state: Node) -> Array[Dictionary]:
	if not CrateRun.carried:
		return []
	var rook: Dictionary = OneSide.data()["rook"]
	return [{"id": CrateRun.NEED, "kind": "load", "who": rook["who"], "says": rook["crate"]["road"], "mapId": "saltmere", "cell": CrateRun.STEP, "pays": CrateRun.pays(), "worth": 0, "taken": true}]


func every_second(world: World) -> void:
	if CrateRun.carried and world.map.id not in [OneSide.BACK, "saltmere"]:
		CrateRun.put_down()
		world.messages.flash(OneSide.data()["rook"]["crate"]["left"])
	if Screen.holds() > 0 or world.foes.in_fight():
		return
	if CrateRun.carried and world.map.id == "saltmere" and not is_instance_valid(_run):
		_run = CrateRun.start(world)
	if world.map.id == "town" and OneSide.nell_due(GameState) and not is_instance_valid(_day):
		_day = NellDay.start(world)


# --- E -------------------------------------------------------------------------------

## What of it E meets at `cell`: "door", "slate", "goose", "crate", "" for nothing.
static func _at(world: World, cell: Vector2i) -> String:
	if world.map == null:
		return ""
	match world.map.id:
		"town":
			return "door" if cell == Homes.at(OneSide.data()["door"]["cell"]) and GameState.town_tier() > 0 else "slate" if cell == SLATE and _slate_stands(world) else ""
		OneSide.GOOSE:
			return "goose" if RoomArt.placed(OneSide.GOOSE, "armchair").has_point(cell) else ""
		OneSide.BACK:
			return "crate" if RoomArt.placed(OneSide.BACK, "crate").has_point(cell) and OneSide.crate_waits(GameState) and not CrateRun.carried else ""
	return ""


func prompt_at(world: World, cell: Vector2i) -> Variant:
	return null if _at(world, cell) == "" else Rect2(cell * MapView.TILE, Vector2i.ONE * MapView.TILE)


func interact(world: World, cell: Vector2i) -> bool:
	var door: Dictionary = OneSide.data()["door"]
	match _at(world, cell):
		"door":
			if GameState.has_seen(OneSide.KEY):
				var spawn := Homes.room(OneSide.GOOSE).spawn
				Sound.play("door")
				world.departure.use_portal({"kind": "map", "mapId": OneSide.GOOSE, "x": spawn.x, "y": spawn.y})
				world.messages.flash(door["turns"])
			else:
				world.messages.flash(door["shut"])
		"slate":
			Sound.play("ui_page")
			world.messages.flash(OneSide.data()["nell"]["slate"] % OneSide.tally(GameState))
		"goose":
			Sound.play("goose")
			if GameState.has_seen(OneSide.EGG):
				world.messages.flash(door["knows"])
			else:
				GameState.mark_seen(OneSide.EGG)
				CrateRun.paid(world, int(door["gold"]))
				world.messages.flash(door["egg"])
		"crate":
			_crate(world)
		_:
			return false
	return true


static func _crate(world: World) -> void:
	var said: Dictionary = OneSide.data()["rook"]["crate"]
	if not OneSide.crate_goes(GameState):
		world.messages.flash(said["early"])
		return
	var box := preload("res://scripts/dialogue_box.gd").new()
	box.npc = Npcs.by_id(OneSide.data()["rook"]["who"], []).merged({"id": "one_side", "lines": said["says"]}, true)
	world.interaction.talks.offer(box, said["offers"])
	var chosen := box.on_choice
	box.on_choice = func(index: int) -> void:
		chosen.call(index)
		if index == 0:
			CrateRun.take(world)
			GooseLayer.crate_gone(world.view)
	world.add_child(box)


## Nell's slate, there from the next time the square is drawn.
static func _slate_stands(world: World) -> bool:
	return (world.view.hamlet["pieces"] as Array).any(func(piece: Dictionary) -> bool: return piece.get("ruling", "") == OneSide.NELL)


# --- The harness -----------------------------------------------------------------------

## `--one-side key`: the key handed over on the square, as on a day with nothing else to
## tell; `back`: into Rook's back room; `crate`: his crate on the hero's back;
## `nell`: her page nearly full.
func step_one_side(h: Harness) -> void:
	match h.flags.value("--one-side"):
		"key":
			h.world.stage.note_key()
			h.world.stage.play_reveals(false, true)
		"back":
			Talks.to_back_room(h.world)
		"crate":
			CrateRun.take(h.world)
		"nell":
			NellDay.notes = NellDay.FULL - 1
			_day = NellDay.start(h.world) if not is_instance_valid(_day) else _day
			_day.hurry()
	await h.get_tree().create_timer(1.6).timeout


# --- The report's fields, by name ---------------------------------------------

func field_oneside(report: HarnessReport) -> String:
	var said: PackedStringArray = []
	if CrateRun.carried:
		said.append("carried%s" % (" asked" if CrateRun.asked else ""))
	if NellDay.notes > 0:
		said.append("notes %d" % NellDay.notes)
	for id: String in [OneSide.KEY, OneSide.EGG, OneSide.ROOK, OneSide.CRATE, OneSide.NELL]:
		if GameState.has_seen(id):
			said.append(id.get_slice(":", 1))
	return " ".join(said)
