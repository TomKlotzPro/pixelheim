extends HandJob
## areas: town quest screen
## A hand lent at Saltmere, by the jetty: the crane on the sand, and a boat to unload before the
## tide (QuayScreen, by Unloading's rules). What came down on the cart stands there till the day
## is over (QuayPile).


static func spot(map_id: String) -> Vector2i:
	return QuayPile.CRANE if map_id == "saltmere" else NOWHERE


static func lies() -> Array:
	return ["hands_quay", "ready"]


func _begin() -> void:
	# He says it himself, on the quay.
	world.messages.withdraw(row["how"])
	var day := Gathering.day_of(GameState.world.steps)
	var quay := QuayScreen.new()
	quay.row = row
	quay.day = day
	quay.bot = bot
	quay.on_done = func(grade: int, landed: int) -> void:
		if grade != Afternoons.MISSED:
			Unloading.keep(landed, day, GameState.settlement.hands)
			QuayPile.stand(world.view)
		end(grade)
	world.add_child(quay)
