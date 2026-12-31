class_name School
## areas: town
## The old manor on Hearth Lane once the hero lives up the hill: the village's
## school. Ana has its kitchen for a classroom. Its things stand in the lane
## (`laid`, Yards.SCHOOL), and of a morning she, Nell and Pip are out before its
## door (Folk).

## Where each has lessons, and how they stand: Pip at the slate, Nell on the
## hopscotch.
const CLASS := {
	"villager_ana": {"cell": Vector2i(14, 26), "face": "down"},
	"kid_nell": {"cell": Vector2i(22, 26), "face": "left"},
	"kid_pip": {"cell": Vector2i(13, 27), "face": "up"},
}
## From eight to noon, in the day's minutes.
const FROM := 480
const TO := 720


## What it lays out in the village (Yards.plan's `wishes`).
static func laid(settlement: SettlementState) -> Array[String]:
	return (["school"] as Array[String]) if Crowning.lives_in_castle(settlement) else ([] as Array[String])


## Where `id` is at lessons at this `minute` of the day ({"cell", "face"}), {}
## when they aren't.
static func lesson(id: String, settlement: SettlementState, minute: int) -> Dictionary:
	return CLASS.get(id, {}) if minute >= FROM and minute < TO and Crowning.lives_in_castle(settlement) else {}


## What its door says.
static func at_door(crowned: bool) -> String:
	if crowned:
		return Text.t("Through the window: the class has drawn you on the wall. The crown is small. The bag is enormous.")
	return Text.t("Lessons. Ana's note says to knock only if something is on fire. Again.")
