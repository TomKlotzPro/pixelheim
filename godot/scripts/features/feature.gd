class_name Feature
extends RefCounted
## areas: all
## A feature that plugs itself in from a folder of its own (PIX-361): its
## harness flags, presets, report fields, look book shots and map layers,
## beside the core's. A feature used to add a row to each shared registry
## (the flags, the report fields, the shots, the flows), its preset to
## HarnessBoot and its layer to MapView: seven shared files. Now
## `scripts/features/<name>/` holds its `feature.gd`, extending this, and
## the rows it needs in the core's own formats beside it: harness_flags.txt,
## harness_report.txt, lookbook_shots.jsonl; its flows are
## tools/flows.d/<name>.txt. Features.all() finds every feature, and
## HarnessFlags, HarnessReport, Lookbook, MapView and HarnessBoot take the
## core's rows, then every feature's. A report field's function is the
## feature's own `field_<name>(report)`, a step its flags name its own
## `step_<name>(h)`, given the harness (harness.gd). Its clock, its prompt
## and E are hooks the core calls for every feature in their order
## (`every_second`, `placed`, `needs`, `prompt_at`, `interact`; PIX-369): Lantern Night and the
## lookout each took a direct call in a shared file before; and what it hung
## up is told of the hero's blows (`struck`), of a boss's second half
## (`act_began`) and of a foe with its hands up (`gave_up`).

## Its folder, where its rows lie (Features.all sets it).
var folder := ""


## The flag its flags follow in the harness's table, so `--help` reads in a
## run's order; "" puts them at the end.
func flags_after() -> String:
	return ""


## Its presets, set before the first map is drawn, after the core's
## (HarnessBoot.before_first_map).
func before_first_map(_flags: HarnessFlags) -> void:
	pass


## Its map layers by name (MapLayer): MapView plans and draws their units
## after the core's, and sets them for the hour with the rest.
func layers() -> Dictionary[String, MapLayer]:
	return {}


## Each second of play, after the core's own once-a-second work (world.gd's
## watch).
func every_second(_world: World) -> void:
	pass


## The hero come onto another cell, after the core's own work there (World).
func stepped(_world: World) -> void:
	pass


## The folk of map `map_id` as its story has them there, somewhere else or not at
## all (Folk._living, after the core's own).
func placed(folk: Array, _map_id: String) -> Array:
	return folk


## The pixels what E meets facing `cell` is drawn in, for the prompt to
## stand over, or null when it's none of this feature's
## (Prompt._prompt_target, after the core's own).
func prompt_at(_world: World, _cell: Vector2i) -> Variant:
	return null


## E facing `cell`: true when this feature took it (Interaction.interact,
## after the core's own things on a cell, before the folk beside the hero:
## the lookout's spyglass took E over a villager standing by).
func interact(_world: World, _cell: Vector2i) -> bool:
	return false


## E out in the courier's own boat with no shore to land on: true when this feature took it
## (Boat); and the box of what it is over, for the key's cap (Prompt), empty for nothing.
func out_at_sea(_world: World) -> bool:
	return false


func beside_boat(_world: World) -> Rect2:
	return Rect2()


## Who needs the hero for something of this feature's today (Needs' form), `state`
## the game's: a load to carry, a thing wanted, a hand to lend.
func needs(_state: Node) -> Array[Dictionary]:
	return []


## Where this moment leads the hero, ahead of the quest they follow, {} for
## nowhere: a lead as Bearing.at_place makes them, `fight` true when it is the
## fight's own and no fight fades its line (HudNext.look_again).
func lead(_world: World) -> Dictionary:
	return {}


## The hero's blow, shot or spell going off (PlayerSwing.strikes):
## `finds.call(at, radius)` says whether it reaches what stands there, as it
## would a foe.
func struck(_world: World, _finds: Callable) -> void:
	pass


## A named foe has roared at half its health (EliteBrain): what the roar says
## of the room happens here, in its dungeon's feature.
func act_began(_world: World, _foe: Enemy) -> void:
	pass


## The last of a band has put its hands up (EnemyWounds.give_up).
func gave_up(_world: Node, _foe: Enemy) -> void:
	pass
