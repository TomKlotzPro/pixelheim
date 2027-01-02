class_name Retell
extends RefCounted
## areas: story night save
## The last night told another way (retell.json). Once the story is over Maren asks for
## it again, any evening: the hero tells one of its three ways (Finale.WAYS), and plays
## it in their own village with their own people. It is only told: GameState.tell
## keeps the hero's own game aside, whole, and every save holds that one. All that comes
## of it is `told:<way>` in the story ledger, the way's picture in the journal, once it
## is told to its end. Pure; features/retell plays it.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const TOLD := "told:"


static func doc() -> Dictionary:
	return Text.doc("retell")


## The ledger, the letters and the satchel in hand as they stood the evening he came, for
## the way being told: what the hero never had of it is theirs for the telling.
static func set_out(state: GameStateScript) -> void:
	pass


## The hero's own game taken up again as it was; `to_the_end`, with the way's picture.
static func close(state: GameStateScript, to_the_end := false) -> void:
	var way := state.told
	state.unstage()
	if to_the_end and way != "":
		state.mark_seen(TOLD + way)
