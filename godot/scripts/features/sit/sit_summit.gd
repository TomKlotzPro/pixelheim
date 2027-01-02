class_name SitSummit
extends SitStage
## areas: story night travel +summit*
## The top, a lamp on the floor, a cheese, and somebody sitting still.


func says() -> String:
	return Sit.part(GameState.progression)
