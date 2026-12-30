extends Feature
## areas: town rooms travel story +town_house*
## The great map of the realm, on its stand behind the castle's council table
## (Realm): E opens it for whoever wears the crown (RealmScreen). The company
## sent to a small camp is back in the morning, and the camp is free from the
## moment the hero is told, wherever they are, in the words of whoever led it;
## at a great camp it waits for them, and the Next line leads there.

const MAP := "map_realm"
## Whether the hall has pointed at the map on this visit to the game.
var _pointed := false


func every_second(world: World) -> void:
	if Screen.holds() > 0 or world.foes.in_fight() or world.hud.cards.card_up():
		return
	if not _pointed and world.map.id == RoomArt.HOME and Guard.serving(GameState.progression.story_seen).size() > 1 and not GameState.has_seen(RealmScreen.READ):
		_pointed = true
		world.messages.log_here(Text.t("There are pins in the great map, behind the council table."))
	var entry := Realm.back(GameState)
	if entry.is_empty():
		return
	Realm.free_camp(entry["id"], GameState)
	Sound.play("quest_done")
	var words := Text.t("%s: \"%s\"") % [Guard.one(entry["lead"])["name"], entry["report"]]
	world.hud.cards.title_card(Text.t("%s: all clear") % entry["land"], in_two(words), UiStyle.reading_seconds(words))


## `words` on two lines, cut after the sentence that ends nearest their middle.
static func in_two(words: String) -> String:
	var cut := -1
	for at in words.length() - 1:
		if words[at] in ".!?" and words[at + 1] == " " and (cut < 0 or absi(at - words.length() / 2) < absi(cut - words.length() / 2)):
			cut = at
	return words if cut < 0 else words.left(cut + 1) + "\n" + words.substr(cut + 2)


## To the great camp the company stands before, while no quest is followed.
func lead(_world: World) -> Dictionary:
	var said := Realm.notice(GameState.settlement)
	if not said.has("cell") or GameState.progression.tracked != "":
		return {}
	return Gates.detour(Bearing.at_place(said["title"], said["step"], said["mapId"], said["cell"]), GameState.progression, GameState.settlement, GameState.pack.items, GameState.world.discovered)


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if not _stands(world, cell):
		return null
	var cells := _cells(world)
	var foot := Vector2(cells.position.x + cells.size.x / 2.0, cells.end.y) * MapView.TILE
	return Rect2(foot - WorldArt.foot("furniture", MAP), WorldArt.size("furniture", MAP))


func interact(world: World, cell: Vector2i) -> bool:
	if not _stands(world, cell):
		return false
	world.add_child(RealmScreen.new())
	return true


static func _cells(world: World) -> Rect2i:
	return RoomArt.placed(world.map.id + world.map.variant, MAP)


static func _stands(world: World, cell: Vector2i) -> bool:
	return world.map.id == RoomArt.HOME and GameState.has_seen(Crowning.CROWNED) and _cells(world).has_point(cell)
