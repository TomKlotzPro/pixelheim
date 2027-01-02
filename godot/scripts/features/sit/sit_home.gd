class_name SitHome
extends SitStage
## areas: story night town +town-age*
## He flies them home the long way round, and sets them down where everybody is out
## in their slippers.


func says() -> String:
	return Sit.part(GameState.progression)
