extends Feature
## areas: town +town-age*
## Hortense's shop on the south street (town.json's work `pet_shop`, Pets):
## the little ones for sale asleep on the window's straw, those of the hero's
## who stay behind in the window or the yard (ShopPets), and E at the door or the window opens
## her page (PetsScreen), as E on her does (npcs.json's `opens`).

## Its front: the half door, and the window beside it.
const DOOR := Rect2i(22, 32, 1, 1)
const WINDOW := Rect2i(23, 32, 3, 1)


func layers() -> Dictionary[String, MapLayer]:
	return {"pet_shop": ShopPets.new()}


## The day the watch last looked (-1: not yet, so a save loaded is no
## morning), and the letter that came that morning, until it is read.
var _day := -1
var _letter := ""


## One bought leaves the window, one left behind is seen there; and the
## morning after the village has grown, a word from Hortense on who came in
## waits for the hero in town; or after the castle has, on where theirs live now.
func every_second(world: World) -> void:
	ShopPets.keep(world.view)
	# From the second after, with nothing else being said: the court speaks of
	# its own morning in the same one, and cut the letter short.
	if _letter != "" and not world.messages.up() and (world.map.id == "town" or RoomArt.at_home(world.map.id)):
		_read_out(world)
	var day := Gathering.day_of(GameState.world.steps)
	if _day == day - 1:
		_letter = Pets.letter(GameState.settlement, GameState.progression.story_seen) if "pet_shop" in GameState.settlement.projects else ""
		if _letter == "":
			_letter = PetHome.letter(GameState.settlement, GameState.progression.story_seen)
	_day = day


func _read_out(world: World) -> void:
	var said := PetHome.written(GameState.progression.story_seen) if _letter == PetHome.LETTER else Text.t("A letter from Hortense: \"A new little one has come in. Hurry. It's eating the straw.\"")
	GameState.mark_seen(_letter)
	_letter = ""
	Sound.play("ui_page")
	world.messages.flash(said)


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if not _front(world, cell):
		return null
	var part := DOOR if DOOR.has_point(cell) else WINDOW
	return Rect2(part.position * MapView.TILE + Vector2i(0, -8), part.size * MapView.TILE + Vector2i(0, 8))


func interact(world: World, cell: Vector2i) -> bool:
	if not _front(world, cell):
		return false
	world.screens.open_screen("pets")
	return true


static func _front(world: World, cell: Vector2i) -> bool:
	return ShopPets.stands(world.map.id) and (DOOR.has_point(cell) or WINDOW.has_point(cell))


# --- The report's fields, by name ---------------------------------------------

## Who lies in the window, who in the basket, and who is beside the hero.
func field_petshop(report: HarnessReport) -> String:
	if report.world.map == null or not ShopPets.stands(report.world.map.id):
		return ""
	var town := GameState.settlement
	return "window %s; basket %s; beside %s" % [_list(ShopPets.in_window(town)), _list(ShopPets.in_basket(town)), Pets.beside(town) if Pets.beside(town) != "" else "nobody"]


static func _list(ids: Array) -> String:
	return ".".join(ids) if not ids.is_empty() else "nobody"
