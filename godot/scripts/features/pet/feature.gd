extends Feature
## areas: town combat rooms field dungeon
## The hero's animal, plugged in: brought in and out as the save says
## (Pet.keep), and the harness's `--pet` and pet=. Its rules are Pets', what it
## does in the world the Pet's.


func every_second(world: World) -> void:
	Pet.keep(world)


# --- The harness ----------------------------------------------------------------

## `--pet dog:2:fawn:Biscuit`: theirs and beside them, at that age, just come
## to it; the last of several beside them, the others at home.
func before_first_map(flags: HarnessFlags) -> void:
	for spec: String in flags.list("--pet"):
		var said := spec.split(":")
		Pets.adopt(GameState.settlement, said[0], said[3] if said.size() > 3 else "Biscuit", said[2])
		var xp := 0
		for at in range(1, int(said[1]) * int(Pets.data()["every"])):
			xp += HeroState.xp_to_next_for(at)
		Pets.kept(GameState.settlement, said[0])["xp"] = xp


## Which animal, at which age, how it is and how far from the hero (in cells),
## and what it does: dog:2:up:100%:1.3:sit.
func field_pet(report: HarnessReport) -> String:
	var pet := report.world.pet
	if pet == null:
		return ""
	return "%s:%d:%s:%d%%:%.1f:%s" % [pet.id, pet.age, "down" if pet.down() else "up", roundi(100.0 * pet.hp / pet.most()),
			pet.global_position.distance_to(report.world.player.global_position) / MapView.TILE, pet.doing()]
