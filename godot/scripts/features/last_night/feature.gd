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


## `--coming S`: they answer the bell, S seconds into it.
func step_coming(h: Harness) -> void:
	if _here(h):
		h.world.night.muster.scene(false)
		await h.get_tree().create_timer(float(h.flags.value("--coming"))).timeout


## `--rivets N`: so many are off already.
func step_rivets(h: Harness) -> void:
	if _here(h):
		h.world.night.rivets = int(h.flags.value("--rivets"))
		h.world.night.muster.meets(h.world.night.dragon)
		await h.get_tree().physics_frame


## `--order <does>[:<what>]`: he tries what that order answers, and what comes of it.
func step_order(h: Harness) -> void:
	if not _here(h):
		return
	var muster := h.world.night.muster
	var asked := String(h.flags.value("--order")).split(":")
	var what := asked[1] if asked.size() > 1 else "held"
	# His name is read by now.
	if h.world.hud.cards.card_up():
		h.world.hud.cards.last_card.queue_free()
	muster.moves = [asked[0]]
	muster.hasten()
	await _till(h, Muster.TELLS)
	if what == "told":
		return
	muster.order(asked[0])
	if what != "works":
		await _till(h, Muster.HELD)


## `conduct`: the whole of it, each order given and each rivet struck, as E would.
func step_conduct(h: Harness) -> void:
	if not _here(h):
		return
	var muster := h.world.night.muster
	while h.world.night.rivets < LastNight.RIVETS:
		match muster.doing:
			Muster.LOOSE:
				muster.hasten()
			Muster.TELLS:
				muster.order(muster.moves[0])
			Muster.HELD:
				h.world.player.position = Vector2(muster.rivet_at(2).x, muster.him.position.y + 12.0)
				muster.use()
		await h.get_tree().physics_frame


func _here(h: Harness) -> bool:
	if h.world.night.muster == null:
		push_warning("harness: nobody came to this night (--joined, and --bells)")
		return false
	return true


func _till(h: Harness, doing: int) -> void:
	while h.world.night.muster.doing != doing:
		await h.get_tree().physics_frame
