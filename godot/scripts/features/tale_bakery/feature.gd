extends Feature
## areas: town story rooms screen
## One Night Off in the world (tale_bakery.json): E at the bakery's long table of an
## evening runs the ovens till five (OvenScreen), for the tale and, once it is told,
## whenever the hero likes, paid by the loaf; the sisters' breakfast, and the village
## coming for its bread, is played in the street the next morning. `--bake` and the
## report's ovens= are beside this script, their flows in tools/flows.d/tale_bakery.txt.

const TALE := BakeryNight.TALE
const ROOM := "town_bakery"
const PIECE := "table_flour"
## The hours the ovens may be taken over, [from, to) over midnight.
const HOURS := [20, 5]
## Where the hero comes out, and the camera stands for the breakfast.
const OUT := Vector2i(90, 31)
const VIEW := [92.5, 30.8]
## Who comes for their bread while it is told.
const FIRST := ["innkeeper", "gudrun", "kid_pip"]
## A warm roll for every so many golden loaves.
const ROLL := "warm_roll"


func flags_after() -> String:
	return "--tale"


func layers() -> Dictionary[String, MapLayer]:
	return {"bakery_table": BakeryTable.new()}


func every_second(world: World) -> void:
	_breakfast_due(world)
	BakeryTable.shelter(world.view)


func stepped(world: World) -> void:
	_breakfast_due(world)


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if _at_ovens(world, cell):
		return Rect2(Vector2(_bench(world).position * MapView.TILE), Vector2(_bench(world).size * MapView.TILE))
	if world.map.id == "town" and BakeryTable.now() != "" and BakeryTable.cells().has_point(cell):
		return Rect2(Vector2(BakeryTable.cells().position * MapView.TILE) - Vector2(0, 30), Vector2(48, 46))
	return null


func interact(world: World, cell: Vector2i) -> bool:
	if world.map.id == "town" and BakeryTable.now() != "" and BakeryTable.cells().has_point(cell):
		if BakeryTable.now() != "table" and Weather.rain_at(GameState.world.steps) > 0.0:
			world.messages.flash(Text.t("(Somebody has put a parasol up over them. They haven't noticed it, nor the rain.)"))
			return true
		world.messages.flash({
			"table_asleep": Text.t("(They're asleep. The loaf is going down by itself, a little at a time.)"),
			"table_both": Text.t("(They don't see you. They're on the subject of salt.)"),
			"table": Text.t("Two chairs, pulled close. One morning in seven, somebody's in both."),
		}[BakeryTable.now()])
		return true
	if not _at_ovens(world, cell):
		return false
	if Tales.at(TALE, "night", GameState):
		bake(world)
	elif Tales.beat(TALE, GameState).get("id", "") == "night":
		_ask(world, Text.t("The ovens are free from eight. Till then there's only flour, and a stool."))
	elif Tales.told(TALE, GameState):
		_ask(world, Text.t("Tonight's orders are up. The best night so far: %d out of %d.") % [int(Tales.kept(TALE, "best", GameState, 0)), BakeryNight.best()])
	else:
		world.messages.flash(Text.t("Flour from end to end, and one cat straight across it. It didn't hurry."))
	return true


static func _bench(world: World) -> Rect2i:
	for piece: Dictionary in world.view.room.get("pieces", []):
		if piece["name"] == PIECE:
			return Homes.met(piece)
	return Rect2i()


static func _at_ovens(world: World, cell: Vector2i) -> bool:
	return world.map.id == ROOM and _bench(world).has_point(cell)


static func _evening() -> bool:
	return Crowd.about({"hours": HOURS}, DayNight.minute_of(GameState.world.steps))


## Whether to bake tonight: before eight, a yes sits there till then.
func _ask(world: World, line: String) -> void:
	var box := DialogueBox.new()
	box.npc = {"id": "bakery_board", "name": Text.t("The bakery's board"), "lines": [line]}
	box.choices = [Text.t("Bake tonight") if _evening() else Text.t("Wait for eight, and bake"), Text.t("Not tonight")]
	box.on_choice = func(index: int) -> void:
		if index == 0:
			if not _evening():
				GameState.world.steps += HOURS[0] * 60 - DayNight.minute_of(GameState.world.steps)
			bake.call_deferred(world)
	world.add_child(box)


func bake(world: World) -> OvenScreen:
	var ovens := OvenScreen.new()
	ovens.night = 0 if not Tales.told(TALE, GameState) else Gathering.day_of(GameState.world.steps) + 1
	ovens.on_done = baked.bind(world)
	world.add_child(ovens)
	return ovens


## Five o'clock: what the village will say of it all day, the night gone by, and the
## hero out in the street as the sun comes up. For the tale its breakfast follows;
## any other night is paid by the loaf.
func baked(loaves: Array, light: Array, world: World) -> void:
	var first := not Tales.told(TALE, GameState)
	var won := BakeryNight.score(loaves, light)
	var best := int(Tales.kept(TALE, "best", GameState, 0))
	GameState.upkeep.sleep_till_morning()
	Tales.keep(TALE, "said", BakeryNight.verdicts(loaves, light), GameState)
	Tales.keep(TALE, "said_day", Gathering.day_of(GameState.world.steps), GameState)
	Tales.keep(TALE, "best", maxi(won, best), GameState)
	if first:
		Tales.go_on(TALE, GameState)
	else:
		GameState.pack.gold += won
		GameState.pack.add_item(ROLL, 1)
		GameState.pack_changed()
	GameState.save_now()
	world.departure.use_portal({"kind": "map", "mapId": "town", "x": OUT.x, "y": OUT.y})
	if not first:
		Sound.play("coin_gain")
		world.messages.flash((Text.t("The best night yet.") + " " if won > best else "") + Text.t("Paid by the loaf: %d gold, and a warm roll for the road.") % won)


func _breakfast_due(world: World) -> void:
	if world.map.id == "town" and Tales.at(TALE, "breakfast", GameState) and Screen.holds() == 0 and not world.crossing.passing and not world.foes.in_fight():
		var scene := Cutscene.new()
		scene.steps = breakfast()
		scene.on_done = _told.bind(world)
		world.add_child(scene)


## The shop is open, and the tale is told: two hours have gone by at that table.
func _told(world: World) -> void:
	if not Tales.at(TALE, "breakfast", GameState):
		return
	var day := Gathering.day_of(GameState.world.steps)
	GameState.world.steps = maxf(GameState.world.steps, day * DayNight.DAY_CYCLE_STEPS + 120.0)
	Tales.go_on(TALE, GameState)
	Tales.keep(TALE, "told_day", day, GameState)
	BakeryTable.lay(world.view)
	world.folk.keep_hours()


## The breakfast as Cutscene plays it: the two at their table, then asleep, then
## those who come for their bread, each with what they think of it (`said`).
static func breakfast() -> Array:
	var tale := Tales.by_id(TALE)
	var lines: Array = tale["breakfast"]
	var at := [BakeryTable.CELL.x, BakeryTable.CELL.y]
	var table := {"kind": "prop", "name": "table", "family": BakeryTable.ART, "cell": at}
	var gone := {"kind": "prop", "name": "table", "gone": true}
	var out: Array = [
		{"kind": "stage", "stage": "world", "map": "town", "hero": true, "zoom": 4, "camera": VIEW},
		table.merged({"piece": "table_shy"}),
		{"kind": "fade", "to": "clear", "seconds": 0.8},
	]
	if Weather.rain_at(GameState.world.steps) > 0.0:
		# Its pole behind their chairs.
		out.insert(1, table.merged({"name": BakeryTable.PARASOL, "piece": BakeryTable.PARASOL, "cell": [at[0], at[1] - 0.25]}, true))
	var t := 0.9
	for i in lines.size():
		out.append({"kind": "caption", "text": lines[i], "hold": 3.4, "t": t})
		if i == 2:
			# Both at once, and on through the next line.
			for turn in 18:
				var when := {"t": t + 0.3 + turn * 0.5}
				out.append_array([gone.merged(when), table.merged({"piece": "talk_%d" % (turn % 4)}).merged(when)])
		if i == 4:
			out.append_array([gone.merged({"t": t + 0.05}), table.merged({"piece": "table_asleep", "t": t + 0.05})])
		t += 4.8
	var said: Dictionary = Tales.kept(TALE, "said", GameState, {})
	for i in FIRST.size():
		var who: String = FIRST[i]
		if not said.has(who):
			continue
		var npc := Npcs.by_id(who, GameState.settlement.settlers)
		var stands: Array = [[94.7, 30.8], [96.1, 30.8], [95.4, 31.9]][i]
		# They come up to the table from the road, on the tips of their toes.
		out.append({"kind": "actor", "name": who, "villager": npc["sprite"], "path": [[103, 31], stands], "seconds": 2.6, "t": t - 1.4})
		out.append({"kind": "caption", "text": Text.t("%s: \"%s\"") % [npc["name"], tale["said"][who][said[who]]], "hold": 3.6, "t": t + 0.8})
		t += 5.6
	out.append({"kind": "fade", "to": "black", "seconds": 0.5, "t": t})
	# In the order they are due, those due together as they were written.
	for i in out.size():
		out[i]["at"] = float(out[i].get("t", 0.0)) + i * 0.0001
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["at"] < b["at"])
	return out


# --- The harness ----------------------------------------------------------------

## `--bake knead|shapes|ovens|late`: the screen held at that moment, for a picture;
## `gold`, `pale` or `coal`: the night played through, every loaf that way.
func step_bake(h: Harness) -> void:
	var how := String(h.flags.value("--bake"))
	var ovens := bake(h.world)
	await h.get_tree().process_frame
	if how == "knead":
		ovens.since_push = BakeryNight.BREATH / 2.0
		return
	var crust: int = {"pale": BakeryNight.STRAW, "gold": BakeryNight.GOLD, "coal": BakeryNight.COAL}.get(how, -1)
	if crust >= 0:
		ovens.close()
		baked(BakeryNight.orders(ovens.night).map(func(order: Dictionary) -> Dictionary: return {"order": order["id"], "shape": order["wants"], "crust": crust}), [crust == BakeryNight.GOLD, true, true], h.world)
		return
	ovens.batch = 1
	for i in BakeryNight.TRAYS:
		var order: Dictionary = ovens.orders[i]
		ovens.loaves.append({"order": order["id"], "shape": order["wants"], "crust": [BakeryNight.GOLD, BakeryNight.BROWN, BakeryNight.STRAW][i]})
	ovens._new_batch()
	ovens.light.assign([true])
	for i in BakeryNight.PUSHES:
		ovens.since_push = BakeryNight.BREATH / 2.0
		ovens._push()
	for i in 1 if how == "shapes" else BakeryNight.TRAYS:
		ovens.shape = BakeryNight.SHAPES.find(ovens.orders[BakeryNight.TRAYS + i]["wants"])
		ovens._slide_in()
		ovens.trays[i]["moved"] = 1.0
		ovens.trays[i]["far"] = BakeryNight.CRUSTS[[BakeryNight.DARK if how == "late" else BakeryNight.BROWN, BakeryNight.GOLD, BakeryNight.STRAW][i]] + 0.1
	ovens.hand = OvenScreen.TABLE if how == "shapes" else 2
	ovens.shape = 2


# --- The report's fields, by name ---------------------------------------------

## The ovens on screen (batch, what is done, what each holds), the best night, and
## what stands before the bakery.
func field_ovens(report: HarnessReport) -> String:
	var said: PackedStringArray = []
	for node in report.world.get_children():
		if node is OvenScreen:
			var ovens := node as OvenScreen
			said.append("batch %d %s %d" % [ovens.batch + 1, ["kneads", "tends", "done"][ovens.phase], ovens.pushes if ovens.phase == OvenScreen.KNEAD else ovens.trays.size()])
	if Tales.kept(TALE, "best", GameState) != null:
		said.append("best %d" % int(Tales.kept(TALE, "best", GameState)))
	if report.world.map != null and report.world.map.id == "town" and BakeryTable.now() != "":
		said.append(BakeryTable.now())
	return " ".join(said)
