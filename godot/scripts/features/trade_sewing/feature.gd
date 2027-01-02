extends Feature
## areas: trade screen
## Sewing (Trades), taught by Mira: one's own cloak (Tailoring), worn from then on.


func flags_after() -> String:
	return "--bench"


func before_first_map(flags: HarnessFlags) -> void:
	if flags.has("--cloak"):
		GameState.hero.look["cloth"] = flags.value("--cloak")
