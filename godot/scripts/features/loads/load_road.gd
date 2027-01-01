class_name LoadRoad
extends Node
## areas: travel combat town
## How a load is felt on the way, by its kind (Loads): a roll, a blow or a fall chips
## what breaks, and one sees and hears it; what is long swings into the corners as the
## hero turns; what is alive gets down for something it likes (Runaway); what is hot
## cools; somebody has things to say. What is heavy is PlayerMoves'.

const NODE := "load_road"
## Between two chips, so that a scuffle isn't the end of a cake; longer for a swing.
const GRACE_S := 0.9
const SWING_S := 2.5
## How far off the ends of something long come round, and how near they hit.
const LONG := 22.0
const HITS := 13.0
## It sits still so many cells, then looks about for something it likes so near,
## and gets down twice at most.
const PATIENCE := 12
const SEES := 3
const OUTINGS := 2
const TALKS := 18
const KNOCK := 5.0

var world: World
var runaway: Runaway
var _id := ""
var _safe_till := 0.0
var _rolled := false
var _fell := false
var _way := Vector2.DOWN
var _cells := 0
var _outings := 0
var _said := 0
var _hot := false


static func of(at_world: World) -> LoadRoad:
	return at_world.get_node_or_null(NODE) as LoadRoad


func _ready() -> void:
	OnBack.gone = false
	OnBack.knocked = 0.0
	world.player.blow_taken.connect(_jolt.bind("blow"))


func _physics_process(delta: float) -> void:
	OnBack.knocked = maxf(OnBack.knocked - delta * 28.0, 0.0)
	OnBack.gone = is_instance_valid(runaway) and not runaway.is_queued_for_deletion()
	var hero := world.player
	var id := Loads.on_back(GameState.post)
	if id != _id:
		_id = id
		_cells = 0
		_outings = 0
		_way = hero.facing
		_hot = id != "" and Loads.heat(id, GameState) > 0.0
		if OnBack.gone:
			runaway.queue_free()
	if id == "":
		return
	if hero.dodging and not _rolled:
		_jolt("roll")
	_rolled = hero.dodging
	if hero.dead and not _fell:
		_jolt("fall")
	_fell = hero.dead
	if hero.facing.dot(_way) == 0.0 and not hero.aloft:
		_swing(_way, hero.facing)
	_way = hero.facing


## It was treated `how` (Loads.jolt), by what stands `at`: it hops, sounds and says so
## if it is the worse for it.
func _jolt(how: String, at := Vector2.INF) -> void:
	if _id == "" or GameClock.played() < _safe_till or not Loads.jolt(_id, how, GameState):
		return
	_safe_till = GameClock.played() + (SWING_S if how == "swing" else GRACE_S)
	OnBack.knocked = KNOCK
	_say(Loads.row(_id).get("word", ""))
	world.fx.dust(at if at != Vector2.INF else world.player.position + SkillFx.ON_BODY)


func _say(text: String) -> void:
	Sound.play(Loads.row(_id)["sound"])
	if text != "":
		world.fx.say(text, world.player.global_position + Player.OVER)


## Turned from facing `from` to `to`, both ends of something long come round through a
## corner: into whoever stands there, a stall, a wall.
func _swing(from: Vector2, to: Vector2) -> void:
	if "swing" not in Loads.kind(_id)["breaks"] or GameClock.played() < _safe_till:
		return
	for corner: Vector2 in [from + to, -from - to]:
		var at := world.player.position + corner.normalized() * LONG
		for villager: Npc in get_tree().get_nodes_in_group("npcs"):
			if not villager.away and villager.position.distance_to(at) < HITS:
				world.fx.say(Text.t("Mind the corners!"), villager.global_position + Player.OVER)
				_jolt("swing", at)
				return
		var cell := Packs.cell_of(at)
		if not world.map.is_walkable(cell) and world.map.tile_at(cell) not in PunyTerrain.WATERS:
			_jolt("swing", at)
			return


## The hero come onto another cell with it.
func stepped() -> void:
	var id := Loads.on_back(GameState.post)
	if id == "" or id != _id or world.player.aloft:
		return
	_cells += 1
	if _hot and Loads.heat(id, GameState) <= 0.0:
		_hot = false
		world.fx.say(Text.t("Cold"), world.player.global_position + Player.OVER)
	var talk: Array = Loads.row(id).get("talk", [])
	if not talk.is_empty() and _cells % TALKS == 0:
		world.fx.say(talk[_said % talk.size()], world.player.global_position + Player.OVER - Vector2(0, MapView.TILE))
		_said += 1
	if Loads.kind(id).has("likes") and _cells >= PATIENCE and _outings < OUTINGS and not OnBack.gone and not world.foes.in_fight():
		var to := _liked(Loads.kind(id)["likes"])
		if to != Things.NOWHERE:
			get_down(to)


## Out of its basket and off to `cell`.
func get_down(cell: Vector2i) -> void:
	_outings += 1
	Loads.mark(_id, GameState)
	runaway = Runaway.off(world, Loads.row(_id)["thing"], cell)
	OnBack.gone = true
	OnBack.knocked = KNOCK
	_say(Loads.row(_id)["word"])
	runaway.caught.connect(func() -> void:
		_cells = 0
		OnBack.knocked = KNOCK
		_say(Loads.row(_id).get("word", "")))


## The nearest open cell on or beside ground of the kinds it `likes`, within its sight
## and a clear run away.
func _liked(likes: Array) -> Vector2i:
	var here := world.player_cell
	var best := Things.NOWHERE
	for y in range(-SEES, SEES + 1):
		for x in range(-SEES, SEES + 1):
			var cell := here + Vector2i(x, y)
			if cell.distance_squared_to(here) < 4 or (best != Things.NOWHERE and cell.distance_squared_to(here) >= best.distance_squared_to(here)):
				continue
			var liked := ([Vector2i.ZERO] + Npcs.SIDES).any(func(side: Vector2i) -> bool: return world.map.tile_at(cell + side) in likes)
			if liked and Runaway.clear(world.map, world.player.position + Vector2(0, OnBack.GROUND - 2.0), LoadsLayer.foot(cell)):
				best = cell
	return best
