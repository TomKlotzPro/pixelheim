extends Feature
## areas: dungeon travel story +icecave*
## The end of the glass hall: Aske's old sledge, the run down the glass
## mountain with Rimefang behind (SledgeSlope), and its harness.


func layers() -> Dictionary[String, MapLayer]:
	return {"sledge": SledgeLayer.new()}


## The slope the hero is on, null anywhere else.
static func of(view: MapView) -> SledgeSlope:
	return view.under.get_node_or_null("sledge_slope") as SledgeSlope if view != null and is_instance_valid(view.under) else null


## A slope nobody has sent the hero down (`--map glass_slope`): they go.
func every_second(world: World) -> void:
	var slope := of(world.view)
	if slope != null and slope.run == null:
		slope.set_off(world, "chase")


## `--sledge <row>`: the run driven by one who knows the slope, at once, as
## far as that row (`end`: to the lake). `--sledge-with race` or `alone`.
func step_sledge(h: Harness) -> void:
	var slope := of(h.world.view)
	if slope == null:
		return
	var company := h.flags.value("--sledge-with")
	slope.driven = true
	if slope.run == null:
		slope.set_off(h.world, {"": "chase", "alone": ""}.get(company, company))
	var row := h.flags.value("--sledge")
	var until := INF if row == "end" else float(row) * SledgeRun.CELL
	var ways := SledgeRun.ways_down(slope.view.data)
	while not slope.run.done and slope.run.at.y < until and slope.run.seconds < 240.0:
		slope.tick(1.0 / 60.0, slope.run.steered(ways), 0.0)
	h.report.note("sledge", slope.describe())
	await h.get_tree().process_frame


func field_sledge(report: HarnessReport) -> String:
	var slope := of(report.world.view)
	return slope.describe() if slope != null and slope.run != null else ""
