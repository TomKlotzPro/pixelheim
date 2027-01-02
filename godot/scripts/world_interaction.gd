class_name Interaction
extends Node
## areas: town rooms trade story quest gathering
## What E does in the world, in this order (`interact`): the water beside the
## hero on a night of fires, what they face (Things: a row for each kind of
## thing, and what it does), what a feature put there (Feature.interact), the
## villager beside them (Talks), then what lies at hand on another side
## (Things.at_hand), and last their own animal (Pet.stroke). The cap over whatever E would meet is
## Prompt's. What the hero steps on is picked up, and a shut gate they walk up
## to says what opens it. The screens E opens stand on the world.

## So near, somebody is who E may have been meant for.
const SOMEBODY := 3.0 * MapView.TILE

var world: World
var things := Things.new()
var talks := Talks.new()
var prompt := Prompt.new()
## A bucket of the well's water in hand, on the Night of Ash.
var prologue_bucket := false


func _init() -> void:
	things.interaction = self
	talks.interaction = self
	prompt.interaction = self
	for piece: Node in [things, talks, prompt]:
		add_child(piece)


func interact() -> void:
	prompt.look_again()
	# From the saddle they are down first, then whatever E was for.
	var rode := world.player.mount
	world.player.get_down()
	var faced := facing_cell()
	if world.player.chasing != null:
		world.player.chasing.use()
		return
	var water := water_beside()
	if not water.is_empty():
		_carry_water(water)
		return
	var kind := things.takes(faced)
	if kind != &"":
		things.use(kind, faced)
		return
	# What a feature put on the cell (the lookout's spyglass), before
	# the folk beside, as the spyglass always took E over a villager by.
	for feature in Features.all():
		if feature.interact(world, faced):
			return
	var beside: Dictionary = world.folk.beside()
	var by := at_hand() if beside.is_empty() else Things.NOWHERE
	if by != Things.NOWHERE:
		world.player.turn(Vector2(by - world.player_cell))
		if things.takes(by) != &"":
			things.use(things.takes(by), by)
			return
		for feature in Features.all():
			if feature.interact(world, by):
				return
	# Nothing but the ground: that is what it was for.
	if rode != null and beside.is_empty():
		return
	if beside.is_empty() and HorseFeature.at_hand(world):
		HorseFeature.met(world)
		return
	# Nobody and nothing at hand but their own animal.
	if beside.is_empty() and for_pet():
		world.pet.stroke()
		return
	# Nor but one of the farm's (Herd): Wren's horse is the first thing a newcomer
	# walks up to, and it never answered.
	if beside.is_empty() and world.view.has_meta("herd"):
		var herd: Variant = world.view.get_meta("herd")
		if is_instance_valid(herd) and herd.stroke(faced):
			world.player.drawing.reach()
			Sound.play("skill_docked", true, 1.0, Pet.VOICE_DB)
			return
	# The Sunken Marsh's own reeds are scenery, in a ghost's sight: what can be
	# picked grows clear of the camps (Gathering.CLEAR_OF_CAMPS).
	if beside.is_empty() and world.map.region_at(faced) == "marsh" and world.map.tile_at(faced) == "marsh":
		world.messages.flash(Text.t("Rotten at the foot, every one. The sound reeds grow on dry grass, towards the village."))
		return
	# Somebody come to be heard (the two at the right hand's desk): whoever hears them.
	if not beside.is_empty() and beside["npc"].get("waits", false):
		for feature in Features.all():
			if feature.interact(world, beside["cell"]):
				return
	talks.meet(beside)


## What lies at hand on another side than they face (Things.at_hand); with their
## animal by, whatever stands there at all: a board, a throne, go before a pat.
func at_hand() -> Vector2i:
	var by := things.at_hand()
	if by == Things.NOWHERE and for_pet():
		by = things.near(func(cell: Vector2i) -> bool: return things.takes(cell) != &"" or Features.all().any(func(feature: Feature) -> bool: return feature.prompt_at(world, cell) != null))
	return by


## Whether E is for their own animal: in reach, and with somebody a step or two
## off only if they have turned to it.
func for_pet() -> bool:
	if world.pet == null or not (world.pet.in_reach() or Ride.refuses(world.pet)):
		return false
	return world.pet.faced() or not world.pet.get_tree().get_nodes_in_group("npcs").any(func(villager: Npc) -> bool: return not villager.away and villager.position.distance_to(world.player.position) < SOMEBODY)


## Whether E would do something with what stands on `cell`, and only facing it:
## walked at, it stops the hero before it instead of letting them slip round
## (PlayerMoves._aside). What is at hand whichever way they face (a singing
## crystal, a lamp) lets them by.
func minds(cell: Vector2i) -> bool:
	return things.takes(cell) != &"" or not water_beside().is_empty() or Features.all().any(func(feature: Feature) -> bool:
		return feature.prompt_at(world, cell) != null and feature.prompt_at(world, Things.NOWHERE) == null)


## The cell of what the hero faces (Things.meant).
func facing_cell() -> Vector2i:
	return things.meant(world.player_cell + Vector2i(world.player.facing))


## On a fishing spot, facing the water: E casts there, and pulls
## the line once it's out (features/fishing/). Who came down there for a word goes first.
func fishing_here() -> bool:
	if Gathering.fishing_spot_at(world.map.id, world.player_cell, facing_cell()).is_empty() or BoatFolk.waits_by(world.player):
		return false
	return world.map.tile_at(facing_cell()) in PunyTerrain.WATERS


# ---- The water on a night of fires ----------------------------------------------

## The fires beat: the well fills a bucket; a burning home beside
## the hero with one puts that fire out; on the Night of Bells, the night's
## own bucket and roofs. `water`: water_beside's.
func _carry_water(water: Dictionary) -> void:
	var ruin: int = water["ruin"]
	if GameState.progression.prologue != Prologue.FIRES:
		world.night.water(ruin)
		return
	var fires: Dictionary = Prologue.data()["fires"]
	if ruin < 0:
		prologue_bucket = true
		Sound.play("bucket_fill")
		world.messages.flash(String(fires["well"]))
		return
	if not prologue_bucket:
		world.messages.flash(String(fires["empty"]))
		return
	prologue_bucket = false
	CampsLayer.douse_ruin(world.view, ruin, 1.2, fling(water["cell"]))
	world.messages.flash(GameState.questing.prologue_douse(ruin))
	if GameState.progression.prologue == Prologue.EMBERS:
		world.stage.prologue_wave.call_deferred()


## On the Night of Ash's fires beat, the well or a burning home beside the
## hero (Prologue.water_beside: {cell, ruin}), else {}; on the Night of
## Bells' embers, the well or a burning roof, by the same rule (E
## took one faced cell there). A villager beside the hero keeps E unless
## the water is on the side faced.
func water_beside() -> Dictionary:
	if world.map.id != "town":
		return {}
	var fires: Array[Dictionary] = []
	var doused := GameState.progression.prologue_doused
	if GameState.progression.prologue == Prologue.FIRES:
		fires = Town.ruins(Town.done_projects(GameState.settlement))
	elif world.night.running() and world.night.beat() == Bells.EMBERS:
		fires = Bells.fires()
		doused = GameState.progression.bells_doused
	else:
		return {}
	var water := Prologue.water_beside(world.player_cell, Vector2i(world.player.facing), well_cells(), fires, doused)
	# Any other well tile beside the hero gives water too: the fountain, once
	# built, as the old faced-cell rule allowed (PIX-464's review).
	if water.is_empty():
		for side: Vector2i in [Vector2i(world.player.facing)] + Npcs.SIDES:
			if _gives_water(world.player_cell + side):
				water = {"cell": world.player_cell + side, "ruin": -1}
				break
	if not water.is_empty() and water["cell"] != facing_cell():
		var by: Dictionary = world.folk.beside()
		# In a cell beside theirs: one a step off leaves them the water.
		if not by.is_empty() and Vector2(by["cell"] - world.player_cell).length() < 1.5:
			return {}
	return water


## Whether `cell` is a well's, or one the fountain's steps lie on.
func _gives_water(cell: Vector2i) -> bool:
	return world.map.tile_at(cell) == "well" or world.view.outdoor_props["props"].any(func(prop: Dictionary) -> bool: return prop["kind"] == "fountain" and cell in prop["covers"])


## The hero turned to `cell` and the pail's water flung at it, heard as it
## lands; where it comes down (CampsLayer.douse), a pace into what burns.
func fling(cell: Vector2i) -> Vector2:
	var hero := world.player
	var way := Vector2(cell - world.player_cell)
	hero.turn(way)
	hero.drawing.fling()
	hero.after(CampsLayer.POUR_SECONDS, Sound.play.bind("douse"))
	way = hero.facing
	CampsLayer._puff(world.view, "water_side" if way.y == 0.0 else "water_away", hero.position + SkillFx.ON_BODY, 0.17, way)
	return hero.position + SkillFx.ON_BODY + way * 34.0


## What the hero has in hand on a night of fires: a pail "full" from the well
## on, "empty" once thrown (they keep it till the last fire is out), or "".
func pail() -> String:
	var ash := GameState.progression.prologue == Prologue.FIRES
	if world.map == null or world.map.id != "town" or not (ash or (world.night.running() and world.night.beat() == Bells.EMBERS)):
		return ""
	if bucket_full():
		return "full"
	return "" if (GameState.progression.prologue_doused if ash else GameState.progression.bells_doused).is_empty() else "empty"


## The night's bucket is full: the Night of Ash's, or the Night of Bells'.
func bucket_full() -> bool:
	return prologue_bucket if GameState.progression.prologue == Prologue.FIRES else world.night.bucket


## The cells the well is drawn over (it stands two wide under its
## roof, and E took only its one cell).
func well_cells() -> Rect2i:
	var cell := Prologue.well()
	var drawn := Rect2i(cell, Vector2i.ONE)
	for prop: Dictionary in world.view.outdoor_props["props"]:
		if prop["cell"] == cell:
			for own: Vector2i in prop["covers"]:
				drawn = drawn.merge(Rect2i(own, Vector2i.ONE))
	return drawn


# ---- What the hero steps on, and the gates --------------------------------------

## The hero stepped onto `cell`: ground treasure there is picked up, a
## patch is gathered, and a gate the story keeps shut says what opens it.
## What lies just behind them their own figure hides, so it is walked on too:
## a newcomer stood, to the eye, on the reed the arrow marked, and nothing came.
func step_on(cell: Vector2i) -> void:
	things.collect_ground_treasure(cell)
	things.gather_at(cell)
	things.collect_ground_treasure(cell + Vector2i.UP, WorldFx.OVER_THING)
	things.gather_at(cell + Vector2i.UP, WorldFx.OVER_THING)
	_near_gate(cell)


## The gate that spoke last, while the hero is still near it, and the last
## one that spoke on this run (the harness reports it).
var _gate_near := ""
var gate_said := ""


## Walking up to a gate still shut: its line, once, until the hero
## has gone a few steps away from it.
func _near_gate(cell: Vector2i) -> void:
	var beside := ""
	var still_near := false
	for gate: Dictionary in world.view.gates:
		var off := 1 << 20
		for at: Vector2i in Gates.cells_of(gate):
			off = mini(off, maxi(absi(at.x - cell.x), absi(at.y - cell.y)))
		if off <= 1 and beside == "":
			beside = gate["id"]
		if gate["id"] == _gate_near and off < 4:
			still_near = true
	if not still_near:
		_gate_near = ""
	if beside != "" and beside != _gate_near:
		_gate_near = beside
		say_gate(Gates.by_id(beside))


## A shut gate's line, on the message plate.
func say_gate(gate: Dictionary) -> void:
	gate_said = gate["id"]
	world.messages.flash(Gates.line(gate, GameState.progression, GameState.settlement))
