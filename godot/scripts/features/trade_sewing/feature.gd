extends Feature
## areas: trade screen
## Sewing (Trades), taught by Mira: one's own cloak (Tailoring), worn from then on.


func flags_after() -> String:
	return "--bench"


func before_first_map(flags: HarnessFlags) -> void:
	if flags.has("--cloak"):
		var asked := flags.value("--cloak").split(",")
		GameState.hero.look.merge({"cloth": asked[0]}, true)
		if asked.size() > 1:
			GameState.hero.look.merge({"hem": asked[1], "emblem": asked[2]}, true)
