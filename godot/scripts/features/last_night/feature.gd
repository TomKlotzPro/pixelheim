extends Feature
## areas: story night combat town
## The last night with everybody the hero brought together (Muster, on Night's
## square): E by a banner that glows, E on a rivet of his collar while he is held; in
## the harness what the square is at, a move he tries and what comes of it.


func flags_after() -> String:
	return "--bells"


func prompt_at(world: World, _cell: Vector2i) -> Variant:
	return world.night.muster.at_hand() if world.night.muster != null else null


func interact(world: World, _cell: Vector2i) -> bool:
	return world.night.muster != null and world.night.muster.use()


# --- The harness ----------------------------------------------------------------

func field_muster(report: HarnessReport) -> String:
	return report.world.night.muster.report() if report.world.night.muster != null else ""


## `--rivets N`: so many are off already.
func step_rivets(h: Harness) -> void:
	h.world.night.rivets = int(h.flags.value("--rivets"))
	h.world.night.muster.meets(h.world.night.dragon)
	await h.get_tree().physics_frame


## `--order <does>[:<what>]`: he tries what that order answers, and what comes of it.
func step_order(h: Harness) -> void:
	var muster := h.world.night.muster
	var asked := String(h.flags.value("--order")).split(":")
	var what := asked[1] if asked.size() > 1 else "held"
	muster.moves = [asked[0]]
	muster.hasten()
	while muster.doing != Muster.TELLS:
		await h.get_tree().physics_frame
	if what == "told":
		return
	muster.order(asked[0])
	if what == "works":
		return
	while muster.doing != Muster.HELD:
		await h.get_tree().physics_frame


## `conduct`: the whole of it, each order given and each rivet struck, as E would.
func step_conduct(h: Harness) -> void:
	var muster := h.world.night.muster
	while h.world.night.rivets < LastNight.RIVETS:
		muster.hasten()
		if muster.doing == Muster.TELLS:
			muster.order(muster.moves[0])
		elif muster.doing == Muster.HELD:
			h.world.player.position = Vector2(muster.rivet_at(2).x, muster.him.position.y + 12.0)
			muster.use()
		await h.get_tree().physics_frame
