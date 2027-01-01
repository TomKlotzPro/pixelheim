extends Feature
## areas: dungeon travel story +icecave*
## The end of the glass hall: Aske's old sledge, the run down the glass
## mountain with Rimefang behind (SledgeSlope), and its harness.


func layers() -> Dictionary[String, MapLayer]:
	return {"sledge": SledgeLayer.new()}


## A slope nobody has sent the hero down (a save made on it, `--map
## glass_slope`): they go.
func every_second(world: World) -> void:
	var slope := SledgeWay.of(world.view)
	if slope != null and slope.run == null and not world.crossing.passing:
		slope.set_off(world, "race" if SledgeWay.over() else "chase")


func prompt_at(world: World, cell: Vector2i) -> Variant:
	var hall := SledgeHall.on(world.view)
	var fire := SledgeFire.on(world.view)
	return hall.prompt() if hall != null else fire.prompt(world, cell) if fire != null else null


func interact(world: World, cell: Vector2i) -> bool:
	var hall := SledgeHall.on(world.view)
	var fire := SledgeFire.on(world.view)
	return hall.use() if hall != null else fire != null and fire.use(world, cell)


## The gallery down behind them and Rimefang up: the one way out, on the Next
## line and under its arrow, in a hall gone dark.
func lead(world: World) -> Dictionary:
	var hall := SledgeHall.on(world.view)
	if hall == null or hall.stage != "up":
		return {}
	var out := Bearing.at_place("", Text.t("Get on Liane's sledge"), world.map.id, Vector2i(SledgeHall.SLEDGE / SledgeHall.TILE))
	out.merge({"place": "", "fight": true, "over": 34.0}, true)
	return out


## `--sledge`: on the slope, the run driven by one who knows it, at once, as
## far as that row (`end`: to the lake; `finish`: let go just before it), `--sledge-with race` or `alone`, or
## `held`, braked all the way with Rimefang behind; in
## the glass hall the lantern taken (`taken`) and the way out too (`off`); by
## the lake the sledge come down (`home`), the fire lit (`lit`), or a best
## time in seconds and its medals on the sledge at the top of the pass.
func step_sledge(h: Harness) -> void:
	var asked := h.flags.value("--sledge")
	var hall := SledgeHall.on(h.world.view)
	var fire := SledgeFire.on(h.world.view)
	if hall != null:
		await hall.take()
		if asked == "off":
			await hall.leave()
		return
	if fire != null and asked.is_valid_float():
		SledgeWay.keeps(float(asked))
		fire.pins()
		return
	if fire != null:
		await fire.comes_home(h.world, SledgeRun.new(h.world.load_map(SledgeRun.MAP), h.flags.value("--sledge-with", "chase")))
		if asked == "lit":
			fire.light(h.world)
		return
	var slope := SledgeWay.of(h.world.view)
	if slope == null:
		return
	var company := h.flags.value("--sledge-with")
	slope.driven = true
	if slope.run == null:
		slope.set_off(h.world, {"": "chase", "held": "chase", "alone": ""}.get(company, company))
	var until := INF if asked == "end" else slope.run.ends - 200.0 if asked == "finish" else float(asked) * SledgeRun.CELL
	var ways := SledgeRun.ways_down(slope.view.data)
	while not slope.run.done and slope.run.at.y < until and slope.run.seconds < 240.0:
		slope.tick(1.0 / 60.0, slope.run.steered(ways), -1.0 if company == "held" else 0.0)
	slope.driven = asked != "finish"
	h.report.note("sledge", slope.describe())
	await h.get_tree().process_frame


func field_sledge(report: HarnessReport) -> String:
	var view := report.world.view
	var slope := SledgeWay.of(view)
	var hall := SledgeHall.on(view)
	var fire := SledgeFire.on(view)
	return slope.describe() if slope != null else hall.describe() if hall != null else fire.describe() if fire != null else ""
