class_name NightGuardLayer
extends MapLayer
## areas: town rooms night +town-age*
## The children's hatch by the Town Hall, there from the Village on, and in the
## den what charcoal has put on the wall (NightGuard.drawn).

const HATCH := Vector2i(43, 20)
## Where each drawing hangs on the den's wall: the middle of its foot, in the
## room's pixels, and how far up.
const HANGS := {
	"oath": Vector2(44, 32), "sea": Vector2(59, 32), "forge": Vector2(74, 32), "keep": Vector2(44, 44), "frost": Vector2(59, 44), "dragon": Vector2(74, 44),
	"crown": Vector2(163, 32), "badge": Vector2(167, 45),
}


func build(view: MapView, slices: Slicer) -> void:
	if view.data.id == "town" and GameState.town_tier() >= 2:
		slices.add("night_guard", func() -> void: _lay(view))
	elif view.data.id == NightGuard.ROOM:
		slices.add("night_guard", func() -> void: _hang(view))


static func _lay(view: MapView) -> void:
	for lit: bool in [false, true]:
		var hatch := WorldArt.sprite("tale_den", "hatch_open" if open() else "hatch_shut", lit)
		hatch.position = Vector2(HATCH * TILE) + Vector2(8, 15)
		hatch.add_to_group("decor")
		if lit:
			hatch.material = Lights.unshaded()
			view.night_glows.append(hatch)
		view.ground.add_child(hatch)


static func _hang(view: MapView) -> void:
	for what in hung():
		var picture := WorldArt.sprite("indoors_den", "badge" if what == "badge" else "charcoal_" + what)
		picture.name = "drawn_" + what
		picture.position = HANGS[what]
		picture.add_to_group("decor")
		view.ground.add_child(picture)


## What hangs on the wall: nothing of the hero till they are sworn in.
static func hung() -> Array[String]:
	var out: Array[String] = []
	if Tales.told(NightGuard.ID, GameState):
		out = NightGuard.drawn(GameState)
		out.append("badge")
	return out


## Whether one is let in: sworn in or about to be.
static func open() -> bool:
	return Tales.told(NightGuard.ID, GameState) or Tales.beat(NightGuard.ID, GameState).get("id", "") in ["swear", "watch"]
