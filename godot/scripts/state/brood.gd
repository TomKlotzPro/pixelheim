class_name Brood
extends RefCounted
## areas: town rooms story save +town_house*
## The dragon's egg brought to whoever has just been crowned: laid on the
## carpet by Fafnyr himself once he is free, found under the mountain and
## pushed there by two miners of Blackiron till then (EggScene). It sits by
## the great hearth of the castle, and after NIGHTS nights slept there it
## hatches: the dragonet is one of the hero's animals from then on (Pets), its
## coat the egg's. Its words are town.json's `egg`; the save keeps the nights
## slept by it, `settlement.pets.egg`, while there is one.

const GameStateScript := preload("res://scripts/state/game_state.gd")
const KIND := "dragonet"
const COAT := "ember"
const NIGHTS := 3


static func words() -> Dictionary:
	return Town.egg()


## Whether a crowned hero never had it: one of a save from before it.
static func due(state: GameStateScript) -> bool:
	return Crowning.CROWNED in state.progression.story_seen and Crowning.lives_in_castle(state.settlement) \
			and not sits(state.settlement) and not Pets.owns(state.settlement, KIND)


## Theirs from now on, seen or skipped; never a second one.
static func bring(state: GameStateScript) -> void:
	if due(state):
		state.settlement.pets["egg"] = 0
		state.save_now()


static func sits(town: SettlementState) -> bool:
	return town.pets.has("egg")


static func nights(town: SettlementState) -> int:
	return int(town.pets.get("egg", 0))


## A night in the castle's bed.
static func slept(town: SettlementState) -> void:
	if sits(town):
		town.pets["egg"] = nights(town) + 1


static func ripe(town: SettlementState) -> bool:
	return sits(town) and nights(town) >= NIGHTS


## Out of its shell, and called `called`.
static func hatch(town: SettlementState, called: String) -> void:
	town.pets.erase("egg")
	Pets.adopt(town, KIND, called, COAT)


## What stands in the iron basket (WorldArt's "things"): the egg, cracked on
## its last day, then its shell; "" before any of it.
static func piece(town: SettlementState) -> String:
	if sits(town):
		return "egg_tapped" if nights(town) >= NIGHTS - 1 else "egg_basket"
	return "egg_open" if Pets.owns(town, KIND) else ""


## What one finds, looking at it on `day`.
static func looked_at(town: SettlementState, day: int) -> String:
	if not sits(town):
		return words()["shell"]
	var said: Array = words()["kept"][mini(nights(town), NIGHTS - 1)]
	return said[day % said.size()]


## Its stops on the tour (RevealScreen), before the castle after the crown or,
## `short`, for a hero crowned before anybody thought of it.
static func stops(state: GameStateScript, scene: EggScene, short := false) -> Array[Dictionary]:
	var by := "fafnyr" if Homecoming.dragon_done(state.progression) else "miners"
	scene.by_dragon = by == "fafnyr"
	var out: Array[Dictionary] = []
	for step: Array in [["hush", scene.pass_over, EggScene.PASSES_S, ""], ["comes", scene.bring, EggScene.COMES_S, "ui_page"], ["taken", scene.take_up, EggScene.TAKEN_S, "rare_drop"]]:
		var said: Dictionary = words()[step[0]]
		said = said.get(by, said)
		out.append({"at": scene.middle, "view": scene.view(), "line": said["line"], "detail": said["detail"], "play": step[1], "seconds": step[2], "sound": step[3], "near": CameraRig.ZOOM, "foot": CrownScene.FOOT})
	if short:
		out.pop_front()
		out[0].merge({"hero": scene.middle, "stays": true})
	out[0]["set"] = scene
	return out
