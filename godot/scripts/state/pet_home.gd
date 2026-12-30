class_name PetHome
## areas: rooms save +town_house*
## The room the hero's animals live in, off the castle's hall: it opens with
## the castle, once they have one. Who is at home there, whose place is which,
## and what each does at this hour. Pure rules; Lodger lives them in the room.

## Its map, and what bars the hall's door to it (`barred`, Ways).
const ROOM := "pet_room"
const DOOR := "pets"
const SLEEPS := "sleep"
const SITS := "sit"
const ABOUT := "about"
const LETTER := "hortense_letter:room"


static func open(town: SettlementState) -> bool:
	return Crowning.lives_in_castle(town) and not _own(town).is_empty()


static func _own(town: SettlementState) -> Dictionary:
	return town.pets.get("own", {})


## Who isn't walking with the hero, of the kinds the game has.
static func at_home(town: SettlementState) -> Array:
	return _own(town).keys().filter(func(id: String) -> bool:
		return id != Pets.beside(town) and not Pets.kind(id).is_empty())


## The room's own table (interiors.json): whose place is which of its pieces
## (`places`), and who is up while the others sleep (`up_at_night`).
static func _room() -> Dictionary:
	return RoomArt.layouts()[ROOM]


## The piece of the room `id` has for its own; one the table doesn't know
## shares the first.
static func _place(id: String) -> Dictionary:
	var name: String = _room()["places"].get(id, _room()["places"].values()[0])
	for laid: Array in _room()["pieces"]:
		if laid[0] == name:
			return RoomArt.piece(laid)
	return {}


## Where `id` lies in its place, in the room's pixels (`at`), and the line it
## is sorted on there (`on`): over the piece it lies in, or on the floor before
## one it has outgrown (`takes`, the widest half that gets in: the cask's).
static func lies(id: String, half := 0.0) -> Dictionary:
	var piece := _place(id)
	var about := WorldArt.about(piece["family"], piece["name"])
	var at: Vector2 = piece["foot"] - WorldArt.foot(piece["family"], piece["name"]) + Vector2(about["lies"][0], about["lies"][1])
	if half > float(about.get("takes", INF)):
		at.y = piece["foot"].y + 14.0
		return {"at": at, "on": at.y}
	return {"at": at, "on": piece["foot"].y + 0.5 if piece["way"] == "stands" else at.y}


## The first open floor from `at` down: where one gets down to from its place,
## before what it lay on.
static func floor_under(map: MapData, at: Vector2) -> Vector2:
	var cell := Packs.cell_of(at)
	if map.is_walkable(cell):
		return at
	while cell.y < map.size.y and not map.is_walkable(cell):
		cell.y += 1
	return Packs.middle(cell)


## What `id` does at this hour: asleep at night in its place, and by day by
## turns about the room, sitting up or asleep; an owl the other way round. No
## sitting up in a cask, nor under a ceiling (its picture's `low`).
static func doing(id: String, steps: int) -> String:
	if DayNight.is_night(steps) != (id in _room()["up_at_night"]):
		return SLEEPS
	var now: String = [ABOUT, ABOUT, SITS, SLEEPS][hash([id, steps / 60]) % 4]
	var piece := _place(id)
	return SLEEPS if now == SITS and WorldArt.about(piece["family"], piece["name"]).get("low", false) else now


## Hortense's word that the room is there: the key it is remembered by, ""
## once she has written (`seen`).
static func letter(town: SettlementState, seen: Array) -> String:
	return LETTER if open(town) and LETTER not in seen else ""


## What she writes, to a hero she has met or to one whose only animal came out
## of an egg.
static func written(seen: Array) -> String:
	if "hortense_met" in seen:
		return Text.t("A letter from Hortense: \"There's a big room off your hall, with a hearth. Your animals live there now. They've each picked a place. Don't argue.\"")
	return Text.t("A letter from a Hortense you've never met: \"You have a dragon, and an empty room off your hall. Put one in the other. Regards.\"")
