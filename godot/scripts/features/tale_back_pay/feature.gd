extends Feature
## areas: town story rooms travel screen +greyhold*
## Fenwick's tale of the seven envelopes in the world (Tales, BackPay): the thing each
## of Greyhold's seven left at home, read with E and, envelopes in the bag, answered with
## one (EnvelopesScreen, EnvelopeTaken); the roll called at dusk before the stone in the yard
## (RollScene), and again each winter. `--envelopes` and the report's envelopes= are
## beside this script, their flows in tools/flows.d/tale_back_pay.txt.

const ID := BackPay.ID
## Left till another time, the roll isn't called again before they have walked away.
var _left := false
var _reads := 0


func flags_after() -> String:
	return "--tale"


## `--envelopes cobb.orrin`: handed over already, with --tale back_pay:letters.
func before_first_map(flags: HarnessFlags) -> void:
	var done := flags.value("--envelopes").split(".", false)
	if not done.is_empty():
		# Before --tale has begun it, so `deliver` would find no bag.
		Tales.keep(ID, "done", Array(done), GameState)
		for id in done:
			GameState.mark_seen("%s%s:%s" % [Tales.KEY, ID, id])


func layers() -> Dictionary[String, MapLayer]:
	return {"back_pay": KeptThings.new()}


func every_second(world: World) -> void:
	KeptThings.lay(world.view)
	if world.map.id != BackPay.FORT:
		_left = false
		return
	_gather(world)
	_call(world)


func stepped(world: World) -> void:
	if world.map.id == BackPay.FORT:
		_call(world)


## The roll begins as the hero comes up to the stone.
func _call(world: World) -> void:
	if not Tales.at(ID, "wall", GameState):
		return
	var off := (world.player_cell - Tales.cell(Tales.beat(ID, GameState))).abs()
	if maxi(off.x, off.y) > 2:
		_left = false
	elif not _left and not world.foes.in_fight() and Screen.holds() == 0 and world.view.actors.has_node("roll_stone"):
		_left = true
		_roll(world, false)


static func _roll(world: World, again: bool) -> void:
	var scene := RollScene.new()
	scene.world = world
	scene.again = again
	world.add_child(scene)


## The evening they come up each winter, they stand about the stone with their lamps
## till the roll is called.
static func _gather(world: World) -> void:
	if not BackPay.again(GameState) or Screen.holds() > 0 or world.get_tree().get_nodes_in_group("npcs").any(func(one: Npc) -> bool: return String(one.data["id"]).begins_with("roll_")):
		return
	for i in RollScene.CALLED.size():
		RollScene.family(world, RollScene.CALLED[i], RollScene.STANDS[i], "down")


# --- What E meets -------------------------------------------------------------------

func prompt_at(world: World, cell: Vector2i) -> Variant:
	var one := _thing(world, cell)
	if not one.is_empty():
		return KeptThings.drawn(one)
	if _at_stone(world, cell):
		return Rect2(KeptThings.foot() - Vector2(32, 54), Vector2(64, 54))
	return null


static func _thing(world: World, cell: Vector2i) -> Dictionary:
	var one := BackPay.at_home(world.map.id)
	return one if not one.is_empty() and KeptThings.cells(one).has_point(cell) else {}


static func _at_stone(world: World, cell: Vector2i) -> bool:
	return world.map.id == BackPay.FORT and cell in BackPay.STONE and Tales.told(ID, GameState)


func interact(world: World, cell: Vector2i) -> bool:
	var one := _thing(world, cell)
	if one.is_empty() and not _at_stone(world, cell):
		return false
	if one.is_empty():
		if BackPay.again(GameState):
			_roll(world, true)
		else:
			var lines: Array = BackPay.data()["stone"]
			world.messages.flash(lines[_reads % lines.size()])
			_reads += 1
	elif BackPay.delivered(one["id"], GameState):
		world.messages.flash(one["after"])
	elif BackPay.bag(GameState).is_empty():
		world.messages.flash(one["read"])
	elif not _up(world, one):
		world.messages.flash(BackPay.data()["asleep"])
	else:
		var hand := EnvelopesScreen.new()
		hand.one = one
		hand.on_right = _hand_over.bind(world, one)
		world.add_child(hand)
	return true


## Whether whoever it is for is up, or will be in from the street.
static func _up(world: World, one: Dictionary) -> bool:
	var who := EnvelopeTaken.taker(world, one)
	return not who.data.has("lies_in") if who != null else Crowd.about({"hours": BackPay.UP}, DayNight.minute_of(GameState.world.steps))


static func _hand_over(world: World, one: Dictionary) -> void:
	var scene := EnvelopeTaken.new()
	scene.world = world
	scene.one = one
	world.add_child(scene)


# --- The report's field ---------------------------------------------------------------

func field_envelopes(report: HarnessReport) -> String:
	if not Tales.begun(ID, GameState):
		return ""
	var scene: Array = report.world.get_children().filter(func(node: Node) -> bool: return node is RollScene)
	var stone := report.world.view.actors.get_node_or_null("roll_stone")
	return "bag %d; done %s%s%s" % [BackPay.bag(GameState).size(), ".".join(Tales.kept(ID, "done", GameState, [])),
		"; stone %d" % (stone.get_child_count() - 1) if stone != null else "", "; present %d" % scene[0].present if not scene.is_empty() else ""]
