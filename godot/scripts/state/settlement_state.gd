class_name SettlementState
extends Resource
## areas: town rooms +town-age* +town_house*
## The hero's stake in Pixelheim village (web GameState: house, properties,
## townTier, settlers, bardSong, investments). Town systems arrive with
## PIX-124; until then these records ride along untouched, so an imported
## web save keeps its deeds, settlers and bank ledger.

## {owned, storage, gear? (the pieces in the barrel), stands? (the armour stands,
## each {slot: the piece on it}), workbench?, tier?, trophies?, gardenWins?, ...}
var house := {"owned": false, "storage": {}}
var properties: Array[String] = []
var town_tier := 1
var settlers: Array[String] = []
## Village projects funded (PIX-145; saved as "projects" once there is one).
## Empty on a save from before them: Town.done_projects reads the tier.
var projects: Array[String] = []
## The townsfolk's wishes funded (PIX-642), each by the day it was funded
## on: built overnight, it stands from the next (Town.wishes_standing).
## Saved as "wishes" once there is one.
var wishes := {}
## The festival day an age's completion brings (PIX-159): {until (steps),
## age, won, told and laid (the lanterns on the river, and the hero's among
## them)}, and Lantern Night's own marks; saved only while there is one.
var festival := {}
## The crown's realm (Realm): {freed: {camp: day}, out: {camp, since}, joined:
## {place: {day, kept}}, country: {name, cloth, device, day}}, and the days it was
## crowned and first answered at court (crowned, court: no such day in a save
## from before the Reign's page); saved only once there is any of it.
var realm := {}
## The hero's animals (Pets): {own: {kind: {name, coat, xp, given?, asked?}},
## with: kind}; saved only once there is one.
var pets := {}
## The banquets of the castle's hall (Banquet): the one signed for ({menu, day}),
## how many were `held`, and the `last` ({menu, day, plate: the hero never
## came}); saved only once there is one.
var banquet := {}
## Where the hero's boat lies on the Offing ({x, y, way}: the cell and the way she
## points), none of it when she is at Saltmere's jetty (Boat); saved only then.
var boat := {}
## The isle that won't hold still ({x, y, way, day: where she lies since when; sx, sy: where
## she was last seen; itches, free: how far she is woken}), {} as she is first found (Turtle).
var turtle := {}
## The glass the hero has blown (Glass): {made, kept, at, read, hat}; saved only once
## there is any of it.
var glass := {}
## The villagers' tales under way and told (Tales), by id: {beat, day, begun,
## answers, kept}; saved only once one is begun or put off.
var tales := {}
## The day's small work people thanked the hero for (Thanks.KEPT), by kind: how
## many of each; saved only once there is one.
var thanks := {}
## The last few thanks, the newest first, each "kind:whose" (Thanks.last); saved only
## once there is one.
var notes: Array[String] = []
## The last day a hand was lent, by job (Hands); saved only once one was.
var hands := {}
## The day the hero last practised and how many times (Practice); saved only once they have.
var practice := {}
## What the hero knows each place lacks and what each had of it today (Wants); saved
## only once something was heard.
var wants := {}
## The hero's share of the village's purse (Share): {day, thanks, waits}; saved
## only once they have one.
var share := {}
## What Prudence brings in from the hero's tills (Takings): {day, bag, mat, brought};
## saved only once she has gone round.
var takings := {}
## Additive web fields: null means absent.
var bard_song: Variant = null
var investments: Variant = null


static func from_dict(data: Dictionary) -> SettlementState:
	var town := SettlementState.new()
	town.house = data["house"].duplicate(true)
	town.properties.assign(data["properties"])
	town.town_tier = data["townTier"]
	town.settlers.assign(data["settlers"])
	town.projects.assign(data.get("projects", []))
	town.bard_song = data.get("bardSong")
	town.investments = data.get("investments")
	town.festival = data.get("festival", {}).duplicate()
	town.wishes = data.get("wishes", {}).duplicate()
	town.realm = data.get("realm", {}).duplicate(true)
	town.pets = data.get("pets", {}).duplicate(true)
	town.banquet = data.get("banquet", {}).duplicate(true)
	town.boat = data.get("boat", {}).duplicate()
	town.turtle = data.get("turtle", {}).duplicate()
	town.glass = data.get("glass", {}).duplicate(true)
	town.tales = data.get("tales", {}).duplicate(true)
	town.thanks = data.get("thanks", {}).duplicate()
	town.notes.assign(data.get("notes", []))
	town.hands = data.get("hands", {}).duplicate()
	town.practice = data.get("practice", {}).duplicate()
	town.wants = data.get("wants", {}).duplicate()
	town.share = data.get("share", {}).duplicate()
	town.takings = data.get("takings", {}).duplicate()
	return town


func write_into(state: Dictionary) -> void:
	state["house"] = house.duplicate(true)
	state["properties"] = properties.duplicate()
	state["townTier"] = town_tier
	state["settlers"] = settlers.duplicate()
	if not projects.is_empty():
		state["projects"] = projects.duplicate()
	if bard_song != null:
		state["bardSong"] = bard_song
	if investments != null:
		state["investments"] = investments.duplicate(true)
	if not festival.is_empty():
		state["festival"] = festival.duplicate()
	if not wishes.is_empty():
		state["wishes"] = wishes.duplicate()
	if not realm.is_empty():
		state["realm"] = realm.duplicate(true)
	if not pets.is_empty():
		state["pets"] = pets.duplicate(true)
	if not banquet.is_empty():
		state["banquet"] = banquet.duplicate(true)
	if not boat.is_empty():
		state["boat"] = boat.duplicate()
	if not turtle.is_empty():
		state["turtle"] = turtle.duplicate()
	if not glass.is_empty():
		state["glass"] = glass.duplicate(true)
	if not tales.is_empty():
		state["tales"] = tales.duplicate(true)
	if not thanks.is_empty():
		state["thanks"] = thanks.duplicate()
	if not notes.is_empty():
		state["notes"] = notes.duplicate()
	if not hands.is_empty():
		state["hands"] = hands.duplicate()
	if not practice.is_empty():
		state["practice"] = practice.duplicate()
	if not wants.is_empty():
		state["wants"] = wants.duplicate()
	if not share.is_empty():
		state["share"] = share.duplicate()
	if not takings.is_empty():
		state["takings"] = takings.duplicate()
