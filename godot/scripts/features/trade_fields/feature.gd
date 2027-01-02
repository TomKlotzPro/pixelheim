extends Feature
## areas: trade field quest +town
## The fields (Trades), taught by Bram: the scythe against the fence, E on it, and the wheat
## beside his own, at the end of the afternoon (ReapingScreen). Its sheaves stand in the village's
## field afterwards, till his cart comes; what grows there then it does by itself (Reaping), and
## nothing is ever lost by not being there.

## The sheaves go up one after another, in seconds each.
const STANDS_S := 0.36
## Px: whoever stands so near the scythe has it at hand whichever way they look, nobody else being by.
const BY_HAND := 26.0
const STRAW := [Color("ffe9a0"), Color("f0c860"), Color("c89040")]
const SUN := [Color(1.0, 0.94, 0.7, 0.8), Color(1.0, 0.86, 0.5, 0.6)]
## Six in the evening, in steps from the morning's first: when the last of it is down.
const DONE_AT := 720.0

## The last one's swings lost and its grade, for the report.
var _went := ""


func flags_after() -> String:
	return "--hand"


func layers() -> Dictionary[String, MapLayer]:
	return {"mown": FieldsLayer.new()}


static func _today() -> int:
	return Gathering.day_of(GameState.world.steps)


static func _scythe_at(world: World, cell: Vector2i) -> Dictionary:
	for row: Dictionary in Reaping.on_map(world.map.id):
		var at := Reaping.cell_of(row["scythe"])
		if at == cell or MapView.center(at).distance_to(world.player.position) < BY_HAND and world.folk.beside().is_empty():
			return row
	return {}


## Which handful of the strip is asked for here (the third piece), -1 for none.
static func _handful(world: World, cell: Vector2i) -> int:
	if world.map.id != Reaping.strip()["mapId"] or Tales.beat(Reaping.strip()["tale"], GameState).get("id", "") != "sow":
		return -1
	return Reaping.handful(cell, GameState.world.mown)


## Perrine's, once Bram has shown how it's done: the same field, when it has come back by itself.
## It stands there till somebody feels like it.
func needs(state: Node) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for row: Dictionary in Reaping.all() if Tales.told("farming_1", state) else []:
		if Reaping.look(row["id"], state.world.mown, Gathering.day_of(state.world.steps)) == "gold":
			out.append({"id": "want:" + row["id"], "kind": "want", "who": row["for"], "says": row["asks"], "way": Bearing.at_place.bind(row["asks"], row["why"], row["mapId"], Reaping.cell_of(row["scythe"])), "pays": int(row["pays"][Afternoons.GOOD]), "worth": Needs.worth("want"), "taken": false})
	return out


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if not _scythe_at(world, cell).is_empty():
		return Rect2(Vector2(cell * MapView.TILE) - Vector2(4, 22), Vector2(24, 38))
	var ewe := Ewe.on(world)
	if ewe != null and ewe.beside(world.player.position):
		return Rect2(ewe.position - Vector2(18, 28), Vector2(36, 32))
	return Rect2(Vector2(cell * MapView.TILE), Vector2.ONE * MapView.TILE) if _handful(world, cell) >= 0 else null


func interact(world: World, cell: Vector2i) -> bool:
	var row := _scythe_at(world, cell)
	var ewe := Ewe.on(world)
	if row.is_empty():
		if ewe != null and ewe.beside(world.player.position):
			ewe.hold(world)
		elif _handful(world, cell) >= 0:
			_sow(world, _handful(world, cell))
		else:
			return false
		return true
	var look := Reaping.look(row["id"], GameState.world.mown, _today())
	if not Tales.begun("farming_1", GameState) and not Tales.told("farming_1", GameState):
		look = "untaught"
	elif look == "gold" and DayNight.is_night(GameState.world.steps):
		look = "dark"
	if look == "gold":
		start(world, row)
	else:
		world.messages.flash(Text.doc("fields")["says"][look])
	return true


func start(world: World, row: Dictionary) -> ReapingScreen:
	var screen := ReapingScreen.new()
	screen.tuft = Reaping.tuft(_today())
	screen.on_done = _ended.bind(world, row, screen)
	world.add_child(screen)
	return screen


func _ended(how: int, world: World, row: Dictionary, screen: ReapingScreen) -> void:
	if how == Afternoons.MISSED:
		return
	GameState.world.mown[row["id"]] = {"day": _today(), "grade": how, "nest": screen.nest_stands}
	# It took what there was of the afternoon: the village is in the same light.
	GameState.world.steps = maxf(GameState.world.steps, _today() * DayNight.DAY_CYCLE_STEPS + DONE_AT)
	world.folk.keep_hours()
	Trades.keep(Reaping.TRADE, "wheat", how, GameState.hero)
	Trades.find(Reaping.TRADE, "hare", GameState.hero)
	if screen.nest_stands:
		Trades.find(Reaping.TRADE, "quail", GameState.hero)
	_went = "%s %d %s" % [row["id"], screen.lost, ["poor", "good", "superb"][how]]
	if Tales.at("farming_1", "mow", GameState):
		Tales.choose("farming_1", "mow", "well" if screen.nest_stands else "ill", GameState)
	else:
		Thanks.give("want", GameState)
	GameState.save_now()
	_stands(world, row, int(row["pays"][how]))


## The same field, in the village: its wheat down, and its sheaves up one after another.
func _stands(world: World, row: Dictionary, pays: int) -> void:
	FieldsLayer.down(world.view, row)
	FieldsLayer.raise(world.view, row)
	var bits := WoodBits.new(7)
	world.add_child(bits)
	var still: bool = GameState.settings.reduce_motion
	var stooks: Array = world.view.actors.get_children().filter(func(node: Node) -> bool: return node.is_in_group(FieldsLayer.STOOK) and not node.is_queued_for_deletion())
	for stook: Sprite2D in stooks if not still else []:
		stook.hide()
	for stook: Sprite2D in stooks if not still else []:
		await world.get_tree().create_timer(STANDS_S, false).timeout
		if not is_instance_valid(stook):
			return
		stook.show()
		stook.create_tween().tween_property(stook, "scale", Vector2.ONE, 0.3).from(Vector2(1.3, 0.3)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		bits.dust(stook.position, 6, 9.0, SUN)
		bits.leaves(Rect2(stook.position + Vector2(-12, -34), Vector2(24, 12)), stook.position.y, 6, STRAW)
		Sound.play("gather", true, 0.9 + 0.06 * stooks.find(stook))
	bits.done = true
	var gains := Gains.none()
	gains["gold"] = GameState.pack.earn(pays)
	world.fx.show_gains(gains, world.player.position)
	GameState.save_now()


## A handful to the left, a handful to the right, and it lies there as if nothing had happened.
func _sow(world: World, which: int) -> void:
	GameState.world.mown[Reaping.SOWN + str(which)] = {"day": _today(), "grade": Afternoons.GOOD, "nest": false}
	if range(Reaping.strip()["at"].size()).all(func(i: int) -> bool: return GameState.world.mown.has(Reaping.SOWN + str(i))):
		Tales.go_on(Reaping.strip()["tale"], GameState)
		Trades.keep(Reaping.TRADE, "flowers", Afternoons.SUPERB, GameState.hero)
	GameState.save_now()
	var hero := world.player
	hero.set_physics_process(false)
	hero.velocity = Vector2.ZERO
	var bits := WoodBits.new(which + 1)
	world.add_child(bits)
	bits.done = true
	for i in 4:
		var side := Vector2.LEFT if i % 2 == 0 else Vector2.RIGHT
		hero.face(side)
		hero.drawing.reach()
		Sound.play("step_sand", true, 1.3 + i * 0.05, -4.0)
		for k in 14:
			bits.toss(WoodBits.CHIP, hero.position + Vector2(0, 2), 9.0, Vector2(side.x * bits.roll(14, 62), bits.roll(-10, 12)), bits.roll(20, 60), 1.1, bits.one_of(STRAW))
		await world.get_tree().create_timer(0.34, false).timeout
		if not is_instance_valid(world) or not is_instance_valid(hero):
			return
	hero.set_physics_process(true)
	FieldsLayer.raise_strip(world.view)


func every_second(world: World) -> void:
	if world.view != null and world.map.id == Reaping.strip()["mapId"]:
		Ewe.bring(world.view)
		if Ewe.on(world) != null:
			Ewe.on(world).world = world


# --- The harness ------------------------------------------------------------------

## `--mown superb:2`: cut so already, so many days ago; `--sown 2`, the bank too.
func before_first_map(flags: HarnessFlags) -> void:
	_went = ""
	if flags.has("--sown"):
		for i: int in Reaping.strip()["at"].size():
			GameState.world.mown[Reaping.SOWN + str(i)] = {"day": _today() - int(flags.value("--sown")), "grade": Afternoons.GOOD, "nest": false}
	if flags.has("--mown"):
		var said := flags.value("--mown").split(":")
		GameState.world.mown[Reaping.all()[0]["id"]] = {"day": _today() - int(said[1]), "grade": ["poor", "good", "superb"].find(said[0]), "nest": said[0] != "poor"}


## `--reap bot`, the whole row by itself (`bot-poor`: too early now and then, and through the quail's
## roof; `bot@6`, its first six seconds alone).
func step_reap(h: Harness) -> void:
	await _played(h, start(h.world, Reaping.on_map(h.world.map.id)[0]), h.flags.value("--reap"))


## `--shear bot`: the ewe held and shorn by itself; `bot-poor`, by a hand that never looks up;
## `bot@4`, its first four seconds.
func step_shear(h: Harness) -> void:
	Ewe.bring(h.world.view)
	Ewe.on(h.world).world = h.world
	await _played(h, Ewe.on(h.world).hold(h.world), h.flags.value("--shear"))


## `screen` left to itself, to its end or for the seconds `said` after an @.
func _played(h: Harness, screen: GestureScreen, said: String) -> void:
	screen.bot = true
	screen.set("careless", "poor" in said)
	var till := GameClock.seconds() + (float(said.get_slice("@", 1)) if "@" in said else 60.0)
	while is_instance_valid(screen) and not screen.is_queued_for_deletion() and GameClock.seconds() < till:
		await h.get_tree().process_frame
	if "@" not in said:
		await h.get_tree().create_timer(2.6).timeout


## The ewe: woolly or shorn, and what she is at.
func field_ewe(report: HarnessReport) -> String:
	var ewe := Ewe.on(report.world) if report.world.map != null else null
	return "" if ewe == null else "%s %s" % ["shorn" if Ewe.shorn() else "woolly", ["grazes", "looks", "trots"][ewe.state]]


func field_mown(report: HarnessReport) -> String:
	if report.world.map == null or Reaping.on_map(report.world.map.id).is_empty():
		return ""
	for screen: Node in report.world.get_children():
		if screen is ReapingScreen and not screen.is_queued_for_deletion():
			return "%d of %d down, %d lost, beat %.1f, nest %s" % [mini(screen.cut, Reaping.ROW), Reaping.ROW, screen.lost, screen.beat, screen.nest_stands]
	return _went if _went != "" else Reaping.look(Reaping.on_map(report.world.map.id)[0]["id"], GameState.world.mown, _today())


func field_sown(report: HarnessReport) -> String:
	if report.world.map == null or report.world.map.id != Reaping.strip()["mapId"]:
		return ""
	var places: int = Reaping.strip()["at"].size()
	var sown := range(places).filter(func(i: int) -> bool: return GameState.world.mown.has(Reaping.SOWN + str(i))).size()
	return "%d of %d" % [sown, places] if sown > 0 else ""
