class_name PetHome
## areas: rooms +town_house*
## The room the hero's animals live in, off the castle's hall: it opens with
## the castle, once they have one. Pure rules; PetRoom has the room itself.

## Its map, and what bars the hall's door to it (`barred`, Ways).
const ROOM := "pet_room"
const DOOR := "pets"


static func open(town: SettlementState) -> bool:
	return Crowning.lives_in_castle(town) and not town.pets.get("own", {}).is_empty()
