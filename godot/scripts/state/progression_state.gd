class_name ProgressionState
extends Resource
## areas: quest dungeon save
## The quest ledger, the story's, the hunts and deeds (the save's story and
## quests sections).

## quest id -> {progress, done}
var quests := {}
## Story moments already played for this hero (PIX-32: boss intros once).
## Saved only once there is one.
var story_seen: Array[String] = []
## The Night of Ash's step while it runs (Prologue, PIX-152); 0 when done,
## and saved only while it isn't.
var prologue := 0
## The burning homes put out with the well's water on that night (their
## ruin indices, PIX-197); saved only while there are some and it runs.
var prologue_doused: Array[int] = []
## The Night of Bells' beat while it runs (Bells, PIX-253 step 9); 0 when
## it isn't running. Saved with the night's progress below (the save's
## story.night, PIX-302 step 4), so a save made in the night resumes at
## its beat, as a fall tonight does; never past the hold (the dawn's
## scenes save the night's end, Bells.over).
var bells := 0
## Tonight, while it runs: the lanterns lit and the roofs doused (their
## indices), and the embers still standing once they've come.
var bells_lit: Array[int] = []
var bells_doused: Array[int] = []
var bells_embers := 0
## How many of the Frostgate's six cairns the hero has lit (Climb), from the
## foot of the pass up; saved once there is one.
var cairns := 0
## The named monsters killed (Hunts, PIX-156): they stay dead. Saved only
## once there is one.
var hunted: Array[String] = []
## The deeds done (PIX-219); saved only once there is one.
var deeds: Array[String] = []
## The pebbles in the jar on Sela's counter (Pebbles), in the order they were laid: a
## deed's id -> {day, righted (the day it was put right, once it is)}. Saved only once
## there is one.
var pebbles := {}
## Once-per-hero drops already taken (PIX-180: Fafnyr's first scale); saved
## only once there is one.
var firsts: Array[String] = []
## Every kind met in a fight (PIX-188: the codex by species, not family),
## with the highest level it was met at; saved once there is one.
var met := {}
## The kinds whose trick the hero has seen (PIX-489: the Bestiary says it);
## saved once there is one.
var tricks: Array[String] = []
## Kind -> how many of it the hero has felled: the codex's tally, beside the
## families' counts (hero.mastery). Saved once there is one; an older save
## starts at none.
var felled := {}
## item id -> how many the hero has made at a station (PIX-231), so a
## crafting quest taken after the work counts it; saved once there is one.
var crafted := {}
## What the hero chose to follow in the journal (PIX-239): a quest's id, or a
## bounty's named monster; "" for the main story's next step. Let go once
## it's done (Journal.let_go); saved only while there is one.
var tracked := ""
## Whether Bram walks with the hero (Company: "with", or "alone" once they
## have told him they'd go without); saved once he has asked.
var companion := ""
## The courier's post, GameState's own: a step of the story may wait on a
## piece of it (MainQuest's `posted`). Saved in its own section, not here.
var post := PostState.new()


static func from_dict(data: Dictionary) -> ProgressionState:
	var progress := ProgressionState.new()
	progress.quests = data["quests"].duplicate(true)
	progress.story_seen.assign(data.get("storySeen", []))
	progress.prologue = int(data.get("prologue", 0))
	progress.prologue_doused.assign(data.get("prologueDoused", []))
	progress.cairns = clampi(int(data.get("cairns", 0)), 0, Climb.CAIRNS.size())
	progress.hunted.assign(data.get("hunted", []))
	progress.deeds.assign(data.get("deeds", []))
	progress.pebbles = data.get("pebbles", {}).duplicate(true)
	progress.firsts.assign(data.get("firsts", []))
	progress.met = data.get("met", {}).duplicate()
	progress.tricks.assign(data.get("tricks", []))
	progress.felled = data.get("felled", {}).duplicate()
	progress.crafted = data.get("crafted", {}).duplicate()
	progress.tracked = String(data.get("tracked", ""))
	progress.companion = String(data.get("companion", ""))
	progress.post = PostState.from_dict(data.get("post", {}))
	var night: Dictionary = data["bells"] if data.get("bells") is Dictionary else {}
	if not night.is_empty() and not Bells.over(progress):
		var beat := int(night.get("beat", Bells.NONE))
		progress.bells = beat if beat == Bells.MARCH else clampi(beat, Bells.NONE, Bells.HOLD)
		progress.bells_lit.assign(night.get("lit", []))
		progress.bells_doused.assign(night.get("doused", []))
		progress.bells_embers = int(night.get("embers", 0))
	# The evening in its place is the ledger's (Sit).
	if Sit.on(progress):
		progress.bells = Bells.SIT
	return progress


func write_into(state: Dictionary) -> void:
	state["quests"] = quests.duplicate(true)
	if not story_seen.is_empty():
		state["storySeen"] = story_seen.duplicate()
	if prologue > 0:
		state["prologue"] = prologue
		if not prologue_doused.is_empty():
			state["prologueDoused"] = prologue_doused.duplicate()
	if cairns > 0:
		state["cairns"] = cairns
	if not hunted.is_empty():
		state["hunted"] = hunted.duplicate()
	if not pebbles.is_empty():
		state["pebbles"] = pebbles.duplicate(true)
	if not firsts.is_empty():
		state["firsts"] = firsts.duplicate()
	if not met.is_empty():
		state["met"] = met.duplicate()
	if not tricks.is_empty():
		state["tricks"] = tricks.duplicate()
	if not felled.is_empty():
		state["felled"] = felled.duplicate()
	if not crafted.is_empty():
		state["crafted"] = crafted.duplicate()
	if tracked != "":
		state["tracked"] = tracked
	if companion != "":
		state["companion"] = companion
	if not deeds.is_empty():
		state["deeds"] = deeds.duplicate()
	if night_running():
		state["bells"] = {"beat": bells, "lit": bells_lit.duplicate(), "doused": bells_doused.duplicate(), "embers": bells_embers}


## Whether the Night of Bells, or the march, is under way, short of its dawn: what a save
## keeps of it.
func night_running() -> bool:
	return bells in [Bells.LANTERNS, Bells.EMBERS, Bells.HOLD, Bells.MARCH] and not Bells.over(self)
