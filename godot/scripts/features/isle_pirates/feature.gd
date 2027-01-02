extends Feature
## areas: travel town +tale_pirates*
## Port Slippers, off the coast (Offing's `pirates`): its place (PortSlippersLayer),
## the bowls played there (BowlsGround, BowlsGame, on Bowls' rules), and the harness's
## `--bowls` and bowls=.


func layers() -> Dictionary[String, MapLayer]:
	return {"isle_pirates": PortSlippersLayer.new()}


## With a game on, the score stands where the way did: it is what one looks for.
func lead(world: World) -> Dictionary:
	var ground := BowlsGround.of(world)
	if ground == null or ground.game == null:
		return {}
	return Bearing.at_place(Text.t("Bowls"), Text.t("You %d, %s %d: first to %d") % [ground.score[Bowls.OURS], ground.name_of(ground.game.against["id"]), ground.score[Bowls.THEIRS], ground.game.bowls.to], "", Bearing.NOWHERE)


func prompt_at(world: World, cell: Vector2i) -> Variant:
	var ground := BowlsGround.of(world)
	if ground == null:
		return null
	if world.map.id == Offing.MAP and cell - PortSlippersLayer.at(Vector2i.ZERO) in PortSlippersLayer.SAYS:
		return Rect2(Vector2(cell * World.TILE) - Vector2(0, 14), Vector2(16, 30))
	return ground.prompt(cell)


func interact(world: World, cell: Vector2i) -> bool:
	var ground := BowlsGround.of(world)
	if ground == null:
		return false
	if world.map.id == Offing.MAP:
		if cell == PortSlippersLayer.at(PortSlippersLayer.PERCH):
			ground.squawk(Text.doc(BowlsGround.ART)["parrot"].pick_random())
			return true
		var words := PortSlippersLayer.said(cell)
		if words != "":
			world.messages.flash(words)
			return true
	return ground.take(cell)


## `--bowls start:7,throw:200:40:0.5`: a game begun against today's, throws of the hero's
## to those places of the ground, so high, each waited for; `end`, every throw left made
## for them; `catch`, the same until the others have cheated (they do, whenever they may)
## and were seen; `leave`, left.
func step_bowls(h: Harness) -> void:
	var ground := BowlsGround.of(h.world)
	if ground == null:
		return
	for leg in h.flags.list("--bowls"):
		var said := leg.split(":")
		match said[0]:
			"start":
				ground.begin(int(said[1]) if said.size() > 1 else 7)
			"leave":
				if ground.game != null:
					ground.game.leave()
			"throw":
				await ground.game.asked(h.get_tree())
				if ground.game != null:
					ground.game.throw_to(Vector2(float(said[1]), float(said[2])), float(said[3]))
			"aim":
				await ground.game.asked(h.get_tree())
				ground.game.mark = Vector2(float(said[1]), float(said[2]))
			"end":
				ground.game.plays_itself = true
				while ground.game != null:
					await h.get_tree().physics_frame
			"catch":
				ground.game.plays_itself = true
				ground.game.sly = 1.0
				while ground.game != null and not ground.game.at_it():
					await h.get_tree().physics_frame
				if ground.game != null:
					ground.game.caught()
				while ground.game != null and ground.game.bowls.fined[Bowls.THEIRS] == 0:
					await h.get_tree().physics_frame


## Whom it is against today, the score, and what the hero has won of them.
func field_bowls(report: HarnessReport) -> String:
	var ground := BowlsGround.of(report.world)
	if ground == null:
		return ""
	var won := ground.rows.filter(func(row: Dictionary) -> bool: return GameState.has_seen("bowls:won:" + row["id"])).size()
	var at := "-" if ground.game == null else "%d/%d%s" % (ground.game.bowls.score + [" fined" if ground.game.bowls.fined[Bowls.THEIRS] > 0 else ""])
	return "%s %s cups %d" % [ground.today()["id"], at, won]
