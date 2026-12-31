extends Feature
## areas: travel town
## Flying on the hero's own dragon (Ride, by Flight's rules), plugged in: the
## harness's `ride` and `fly`, and ride=. E beside the grown dragon out of doors
## gets on it (features/pet/kinds/dragonet.gd).

const WAYS := {
	"l": Vector2(-1, 0), "r": Vector2(1, 0), "u": Vector2(0, -1), "d": Vector2(0, 1),
	"dl": Vector2(-1, 1), "dr": Vector2(1, 1), "ul": Vector2(-1, -1), "ur": Vector2(1, -1), "hover": Vector2.ZERO,
}


## `ride`: beside their grown dragon (`--pet dragonet:4:ember:Braise`), on its
## back, and up.
func step_ride(h: Harness) -> void:
	Pet.keep(h.world, true)
	Ride.on(h.world.pet)
	await _till(h, func() -> bool: return Ride.now == null or Ride.now.phase == Ride.FLIES)


## `--fly dr:12`: that way so many tenths of a second; several, a comma between.
## `land` comes down, `hover` lets go of the keys, `fire` is a breath.
func step_fly(h: Harness) -> void:
	for leg in h.flags.list("--fly"):
		var said := leg.split(":")
		if said[0] == "land":
			Ride.now.land()
			await _till(h, func() -> bool: return Ride.now == null)
			continue
		if said[0] == "fire":
			Ride.now.below.breathe()
			continue
		h.world.player.scripted_dir = (WAYS[said[0]] as Vector2).normalized()
		for _tick in int(said[1]) * 6:
			await h.get_tree().physics_frame
	h.world.player.scripted_dir = Vector2.ZERO


func _till(h: Harness, there: Callable) -> void:
	for _tick in 600:
		if there.call():
			return
		await h.get_tree().physics_frame


## In the air: the moment, the way it is drawn, how high, how fast, and the cell
## under it: flies:right:64:380:44,37 breaths 3.0.
## `no` with their dragon by them and nobody on it.
func field_ride(report: HarnessReport) -> String:
	var ride := Ride.now
	if ride == null:
		return "no" if report.world.pet != null and report.world.pet.id == "dragonet" else ""
	var cell := Packs.cell_of(ride.position)
	return "%s:%s:%d:%d:%d,%d breaths %.1f" % [["mounts", "rises", "flies", "lands", "steps_off"][ride.phase], ride.way, roundi(ride.height), roundi(ride.velocity.length()), cell.x, cell.y, ride.below.breaths]
