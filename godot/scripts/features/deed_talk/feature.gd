extends Feature
## areas: town story quest
## The village's talk about the hero's deeds in the harness (PIX-618):
## `--deed` sets the latest deed as the game would, so a flow can hear who
## says what about it, once. The rules are Npcs.reaction's, the lines each
## villager's `deedLines` in npcs.json, and the deeds are recorded where
## they happen (GameState.last_deed); its flows are in
## tools/flows.d/deed_talk.txt.


## After `--delivered`, the other side of the story a flow sets up.
func flags_after() -> String:
	return "--delivered"


## `--deed choice:odile_letters:tell` (PIX-618): the hero's latest deed, by
## its kind and which one, before the first map: a deed that names nothing
## (a choice, a fall, a lamp, Lantern Night, the ring toss), or a named
## foe's own line.
func before_first_map(flags: HarnessFlags) -> void:
	if flags.has("--deed"):
		var deed := flags.value("--deed").split(":", true, 1)
		GameState.last_deed = {"kind": deed[0], "of": deed[1] if deed.size() > 1 else ""}
