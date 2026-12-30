extends Feature
## areas: field combat
## What is one of a kind (Uniques), in the world: the smuggler's compass's
## needle by the hero's feet while it is worn, and one handed over by somebody
## shown as one out of a chest is. Its report field's row is beside this
## script, its flows in tools/flows.d/uniques.txt.


func every_second(world: World) -> void:
	var needle: Node = world.player.get_node_or_null("chest_needle")
	var worn: bool = HeroRules.passives(GameState.hero, GameState.pack)["knowsChests"]
	if worn and needle == null:
		var made := ChestNeedle.new()
		made.name = "chest_needle"
		made.hero = world.player
		world.player.add_child(made)
	elif not worn and needle != null:
		needle.queue_free()


## The needle's chest, as a cell; "none" with nothing shut on this map.
func field_needle(report: HarnessReport) -> String:
	var needle := report.world.player.get_node_or_null("chest_needle") as ChestNeedle
	if needle == null:
		return ""
	return "none" if needle.goal == Vector2.INF else "%d,%d" % [int(needle.goal.x / MapView.TILE), int(needle.goal.y / MapView.TILE)]
