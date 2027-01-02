class_name Delve
extends Node
## areas: dungeon +vault*
## The dungeons' floors as the hero walks them (Solid Ground, PIX-260: moved
## out of world.gd as they were): which floor of how many they've come to,
## and a boss's ways out opening where they can see them. The old
## mountain's numbered floors and the Deep Hunt under them left with
## PIX-257; every dungeon is a list of maps in depths.json now (Depths),
## the Kings' Vault among them.

## How long after a boss falls its way out chimes (PIX-292): past the
## fall's slow beat and its victory sting, so it's heard on its own.
const WAY_OUT_CHIME_S := 1.2
## A way out where a boss fell rises once its body has gone and its spoils
## have risen (PIX-339), looked for this often, and at the latest this long
## after the fall.
const SETTLE_STEP_S := 0.1
const SETTLE_MOST_S := 6.0
## The view's shake as its slabs give (none with Reduce motion).
const SINK_SHAKE := 3.0
const SINK_SHAKE_S := 0.3

var world: World
## The way out rising where a boss fell (PIX-339), while this visit lasts;
## `waiting` from the fall until it begins.
var rise: StairRise
var waiting := false


## A region dungeon's boss has fallen (PIX-255) at `fell`: on its floor, the
## shortcut's door opens, the way straight out to the dungeon's way in; and
## when it fell more than a few steps from that door, a way out opens right
## where it fell as well (PIX-292, Tom: « Porte de sortie direct après un
## boss »), risen out of the floor once `boss` has finished falling
## (PIX-339: _rise). The door draws the eye as it opens: a burst of light
## and dust, a lamp left burning over it, the chime of a way opening a beat
## after the fall's own sounds, and the arrow points to the nearer (Hud).
## Nothing when there's no shortcut here, or it's open.
func open_shortcut(fell := Depths.NOWHERE, boss: Node = null) -> void:
	var map: MapData = world.map
	var door := Depths.shortcut_on(map.id)
	if door.is_empty() or map.portals.has(door["cell"]):
		return
	if not Depths.open_shortcut(map, GameState.progression.hunted):
		return
	BlockersLayer.reopen(world.view, door["cell"])
	_opened(door["cell"])
	Sound.play("shortcut_open")
	# Under the Hollow King, the lower stair to the day's deep (PIX-643).
	# What opens is said as the boss falls, about this floor, ahead of the
	# floor's name and what it left (PIX-650: the stair down showed 22 s on,
	# behind those and the way up): the stair down, then the way up's long
	# line.
	var lower := world.open_lower(map)
	if lower != Depths.NOWHERE:
		BlockersLayer.reopen(world.view, lower)
		_opened(lower)
		world.messages.log_fight(Depths.lower_line(map.id, Finale.leashed(GameState.progression)))
	# One way up is told, not two: the stair that rises where it fell, else
	# the door that opens (both at once, and the stair was taken for the cage).
	if Depths.way_out_cell(map, fell, world.player_cell) != Depths.NOWHERE:
		_rise(fell, door, boss)
	else:
		world.messages.log_fight(String(door["opened"]), lower != Depths.NOWHERE)
	var visit: MapView = world.view
	get_tree().create_timer(WAY_OUT_CHIME_S, false).timeout.connect(func() -> void:
		if world.view == visit:
			Sound.play("way_out")
	)


## The way out where a boss fell (PIX-339, Tom: « ça fait bizarre de tuer
## un boss et qu'un escalier pop »): once its body has gone, its coins have
## flown (PIX-492) and the spoils over it have risen and faded, so the two never fight, the floor where
## it fell (or beside it, never under the hero) cracks and gives into a
## stair up (StairRise), the view shaking and the dust rising as its slabs
## sink; once open it gets its plate and its words. Nothing if the hero has
## left the floor by then.
func _rise(fell: Vector2i, door: Dictionary, boss: Node) -> void:
	var visit: MapView = world.view
	waiting = true
	var waited := 0.0
	while waited < SETTLE_MOST_S and (is_instance_valid(boss) or world.fx.rising_now() > 0 or world.fx.loot.is_processing()):
		await get_tree().create_timer(SETTLE_STEP_S, false).timeout
		waited += SETTLE_STEP_S
	waiting = false
	var cell := Depths.way_out_cell(world.map, fell, world.player_cell)
	if world.view != visit or cell == Depths.NOWHERE:
		return
	rise = StairRise.new()
	rise.map = world.map
	rise.cell = cell
	rise.sinking.connect(func() -> void:
		world.camera_rig.shake(SINK_SHAKE, SINK_SHAKE_S)
		if not rise.still:
			for across: int in [-6, 0, 6]:
				world.fx.dust(MapView.center(cell) + Vector2(across, 4)))
	rise.risen.connect(func() -> void:
		DungeonLayer.sign_way_out(world.view, cell)
		world.messages.log_here(String(door["fell"])))
	# Under the actors, over the floor and what stands on it.
	world.view.dungeon_objects.add_child(rise)
	# A rumble, stone giving, then a gust of air down the stair: timed to it.
	Sound.play("stair_rise", false)


## Where the way out rising where a boss fell stands (PIX-339): "waiting"
## for the fall to end, then StairRise's phase; "" with none this visit.
func stair() -> String:
	if waiting:
		return "waiting"
	return rise.phase() if is_instance_valid(rise) else ""


## A way out opening (PIX-292): light bursts and dust rises off it, and
## a lamp stays lit over it (DungeonLayer.light_way_out).
func _opened(cell: Vector2i) -> void:
	var at := MapView.center(cell)
	world.fx.dust(at)
	world.fx.skill_flash(at, UiStyle.BRASS_LIGHT)
	DungeonLayer.light_way_out(world.view, cell)


## The floor of a region's dungeon come to (PIX-255): which one of how
## many, in the battle log; on a deep floor, Fafnyr's opinion of its
## corners after it (PIX-643), the `first` time the hero comes to it only.
func arrive(map: MapData, first: bool) -> void:
	var line := Depths.floor_line(map.id)
	if line != "":
		world.messages.log_here(line, true)
	var word := Depths.deep_word(map.id) if first and not Finale.leashed(GameState.progression) else ""
	if word != "":
		world.messages.log_here(word, true)

