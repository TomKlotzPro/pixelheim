extends Pet
## areas: combat field dungeon
## The cat: quick, and gone before the blow comes back. What it alone does is
## its tricks (pets.json), one an age; the life it lends (`nine_lives`) is
## Upkeep's.

## `nose`: a chest so many cells off. `claws`: a scratch bleeds this share of
## its blow a turn, for so many. `shadow`: what its first blow counts.
const SMELLS := 14
const BLEEDS := 0.08
const BLEED_TURNS := 3
const FROM_THE_DARK := 2.0

## The chests it has said it smells.
var _smelt := {}


## The nearest chest the hero hasn't opened, near enough for its nose (`nose`).
func _nose_about() -> void:
	if not _knows("nose"):
		return
	var here := Packs.cell_of(world.player.global_position)
	var near_one := {}
	for chest: Dictionary in Interactables.chests_on(world.map.id):
		var at := Vector2i(int(chest["x"]), int(chest["y"]))
		if GameState.spoils.is_opened(chest) or not Interactables.lies_out(chest, GameState.progression.quests) or here.distance_to(at) > SMELLS:
			continue
		if near_one.is_empty() or here.distance_squared_to(at) < here.distance_squared_to(_points_at):
			near_one = chest
			_points_at = at
	if near_one.is_empty() or _smelt.has(near_one["id"]):
		return
	_smelt[near_one["id"]] = true
	world.fx.float_text(Text.t("%s smells something") % called, global_position + Vector2(0, _top()), UiStyle.GOLD)


func _counts_more(_foe: Enemy, first: bool) -> float:
	return FROM_THE_DARK if first and _knows("shadow") else 1.0


func _leaves_on(foe: Enemy, takes: int, _first: bool) -> void:
	if _knows("claws"):
		foe.wounds.afflict({"kind": "bleed", "chance": 1.0, "turns": BLEED_TURNS, "power": maxi(1, roundi(takes * BLEEDS))})
