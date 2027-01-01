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
		Pets.kept(GameState.settlement, said[0])["xp"] = _xp_of(int(said[1]))


## The XP one comes to `age` with.
func _xp_of(age: int) -> int:
	var xp := 0
	for at in range(1, age * int(Pets.data()["every"])):
		xp += HeroState.xp_to_next_for(at)
	return xp


## Which animal, at which age, how it is and how far from the hero (in cells),
## and what it does: dog:2:up:100%:1.3:sit.
func field_pet(report: HarnessReport) -> String:
	var pet := report.world.pet
	if pet == null:
		return ""
	return "%s:%d:%s:%d%%:%.1f:%s" % [pet.id, pet.age, "down" if pet.down() else "up", roundi(100.0 * pet.hp / pet.most()),
			pet.global_position.distance_to(report.world.player.global_position) / MapView.TILE, pet.doing()]


## What its page keeps: its level, the treats that wait, how many its bite, its
## coat and its breath were given, and what is asked of it: 10:6:210:close.
func field_petkept(report: HarnessReport) -> String:
	var town := GameState.settlement
	if report.world.pet == null:
		return ""
	var id := Pets.beside(town)
	var given := "".join(Pets.QUALITIES.map(func(quality: String) -> String: return str(Pets.given(town, id, quality))))
	return "%d:%d:%s:%s" % [Pets.level(town, id), Pets.treats(town, id), given, Pets.asked(town, id)]


## Its share of what it and the hero took off foes, as the companion's helped=
## has his, and its falls: 22%:falls1.
func field_pethelped(report: HarnessReport) -> String:
	var pet := report.world.pet
	if pet == null or pet.dealt + pet.hero_dealt == 0:
		return ""
	return "%d%%:falls%d" % [roundi(100.0 * pet.dealt / (pet.dealt + pet.hero_dealt)), pet.falls]


## `petdown`: it has been struck once too often, however thick its coat.
func step_petdown(h: Harness) -> void:
	Pet.keep(h.world)
	h.world.pet.take_hit(h.world.pet.hp * 2)
	await h.get_tree().create_timer(0.2).timeout


## `petgrows`: it has learnt what its next age takes, and grows into it.
func step_petgrows(h: Harness) -> void:
	Pet.keep(h.world)
	var pet := h.world.pet
	GameState.spoils.teach(_xp_of(pet.age + 1) - int(Pets.kept(GameState.settlement, pet.id)["xp"]))
	Pet.keep(h.world)


## `petstroke`: the hero turned to it, and E pressed.
func step_petstroke(h: Harness) -> void:
	await h.get_tree().create_timer(0.6).timeout
	h.world.player.face(h.world.pet.global_position - h.world.player.global_position)
	h.world.interaction.interact()
	await h.get_tree().create_timer(0.3).timeout
