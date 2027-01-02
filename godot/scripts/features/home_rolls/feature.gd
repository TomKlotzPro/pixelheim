class_name HomeRolls
extends Feature
## areas: rooms +town_house*
## The first morning in a house of one's own: Sela has been by, and on the table are
## three rolls in a cloth, hot still, and a word from her. E has them, and leaves the
## crumbs till the day is out. The day is Household's (`bed`), the pictures
## tools/hand/home_rolls.py's; its flows are in tools/flows.d/home_rolls.txt.

const FAMILY := "home_rolls"
const TABLE := "table_round"
const ITEM := "warm_roll"
const MANY := 3
## The ledger's word for their having been had.
const HAD := "home:rolls"
## Where the cloth lies, from the table's foot.
const LIES := Vector2(0, -16)
const STEAM_FPS := 4.0


func flags_after() -> String:
	return "--jewels"


func layers() -> Dictionary[String, MapLayer]:
	return {FAMILY: Breakfast.new()}


## The table of the first house, {} in any other room.
static func table(view: MapView) -> Dictionary:
	if view.data.id != RoomArt.HOME:
		return {}
	var found := (view.room["pieces"] as Array).filter(func(piece: Dictionary) -> bool: return piece["name"] == TABLE)
	return {} if found.is_empty() else found[0]


## What lies there today: the rolls, their crumbs, or "" for nothing.
static func today() -> String:
	if int(GameState.settlement.house.get("rolls", -1)) != Gathering.day_of(GameState.world.steps):
		return ""
	return "had" if GameState.has_seen(HAD) else "warm"


class Breakfast extends MapLayer:
	func build(view: MapView, slices: Slicer) -> void:
		if not HomeRolls.table(view).is_empty():
			slices.add(FAMILY, func() -> void: view.actors.add_child(Cloth.new(HomeRolls.table(view))))


## On the table as its day comes: a night passes with the room standing round it.
class Cloth extends AnimatedSprite2D:
	func _init(on: Dictionary) -> void:
		centered = false
		# Sorted a hair before its table.
		position = Vector2(on["foot"].x, RoomsLayer.row_of(on) + 0.1)
		offset = LIES + Vector2(0, on["foot"].y - position.y)
		add_to_group("decor")
		add_to_group(FAMILY)

	func _ready() -> void:
		GameState.rested.connect(lie, CONNECT_DEFERRED)
		offset -= WorldArt.foot(FAMILY, "warm")
		lie()

	func lie() -> void:
		visible = HomeRolls.today() != ""
		if visible:
			sprite_frames = WorldArt.frames(FAMILY, HomeRolls.today(), STEAM_FPS)
			if not GameState.settings.reduce_motion:
				play()


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if today() == "" or table(world.view).is_empty() or not (table(world.view)["cells"] as Rect2i).has_point(cell):
		return null
	return Rect2(table(world.view)["foot"] + LIES - WorldArt.foot(FAMILY, "warm"), WorldArt.size(FAMILY, "warm"))


func interact(world: World, cell: Vector2i) -> bool:
	if prompt_at(world, cell) == null:
		return false
	if today() == "had":
		world.messages.flash(Text.t("Crumbs. And a cloth that will have to go back to Sela."))
		return true
	GameState.mark_seen(HAD)
	GameState.pack.add_item(ITEM, MANY)
	GameState.pack_changed()
	world.get_tree().call_group(FAMILY, "lie")
	Sound.play("pickup")
	var gains := Gains.none()
	Gains.add_item(gains, ITEM, MANY)
	world.fx.show_gains(gains, world.player.position + WorldFx.OVER_HERO, true, true)
	var word := preload("res://scripts/dialogue_box.gd").new()
	word.npc = {"id": FAMILY, "name": Text.t("A word from Sela"), "sprite": "sela",
		"lines": [Text.t("They say you've a bed of your own now, so I brought the bread to it. Eat it while it's hot. Your door doesn't shut, by the way. That's how I got in.")]}
	world.add_child(word)
	return true


## `--rolls`: that morning, the cloth on the table.
func before_first_map(flags: HarnessFlags) -> void:
	if flags.has("--rolls"):
		GameState.settlement.house["owned"] = true
		GameState.settlement.house["rolls"] = Gathering.day_of(GameState.world.steps)


func field_rolls(report: HarnessReport) -> String:
	return today() if not table(report.world.view).is_empty() else ""
