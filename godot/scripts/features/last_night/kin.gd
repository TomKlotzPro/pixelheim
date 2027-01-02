class_name Kin
extends RefCounted
## areas: story night combat town
## The hero's own dragon on the night Fafnyr comes down (Night._land): their animals
## stay in tonight, but a little one has followed them out, and keeps behind them
## (Pet.keep, kinds/dragonet.gd); a grown one roars back at him from the castle.

const WHO := "dragonet"
## The age its voice carries from (Pets.age).
const GROWN := 3


## Who is beside the hero while Fafnyr is on the square, "" for nobody.
static func tonight() -> String:
	var little := Pets.owns(GameState.settlement, WHO) and Pets.age(GameState.settlement, WHO) < GROWN
	return WHO if little and GameState.progression.bells == Bells.HOLD else ""


static func answers(world: World) -> void:
	if not Pets.owns(GameState.settlement, WHO):
		return
	var little := tonight() != ""
	if little:
		Pet.keep(world, true)
	else:
		Sound.play("dragon_roar", false, 1.5, -14.0)
	world.messages.log_fight(String(LastNight.data()["kin"]["hides" if little else "roars"]) % Pets.kept(GameState.settlement, WHO)["name"])
