extends Feature
## areas: town rooms travel story +town_house*
## The great map, on its stand by the council table, in the town's hall and then
## in the castle's (Realm): E opens it for whoever has a guard to send
## (RealmScreen). The company
## sent to a small camp is at blows there already (features/realm_battle); with
## nobody to lend a hand it is back in the morning, and the camp is free from the
## moment the hero is told, wherever they are, in the words of whoever led it.
## At a great camp it waits for them. The Next line leads to either.

const MAP := "map_realm"
## Whether the hall has pointed at the map on this visit to the game.
var _pointed := false


func every_second(world: World) -> void:
	if Screen.holds() > 0 or world.foes.in_fight() or world.hud.cards.card_up():
		return
	if not _pointed and RoomArt.at_council(world, MAP).has_area() and Guard.serving(GameState.progression.story_seen).size() > 1 and not GameState.has_seen(RealmScreen.READ):
		_pointed = true
		world.messages.log_here(Text.t("There are pins in the great map, behind the council table."))
	var entry := Realm.back(GameState)
	# Never out from under a hero who is in it.
	if entry.is_empty() or world.foes.fought == entry["spawn"]:
		return
	Realm.free_camp(entry["id"], GameState)
	Sound.play("quest_done")
	RealmBattle.news(world, entry)


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if not _stands(world, cell):
		return null
	var cells := RoomArt.at_council(world, MAP)
	var foot := Vector2(cells.position.x + cells.size.x / 2.0, cells.end.y) * MapView.TILE
	return Rect2(foot - WorldArt.foot("furniture", MAP), WorldArt.size("furniture", MAP))


func interact(world: World, cell: Vector2i) -> bool:
	if not _stands(world, cell):
		return false
	world.add_child(RealmScreen.new())
	return true


static func _stands(world: World, cell: Vector2i) -> bool:
	return Standing.may("camps", GameState.progression, GameState.settlement) and RoomArt.at_council(world, MAP).has_point(cell)
