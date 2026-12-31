extends Feature
## areas: town field night travel trade quest +town-age* +overworld* +town_smith*
## The four keepsakes in the world: what stands of them (KeepsakesLayer), the
## walk that puts each up after its talk (KeepsakeScene), E at Tam's pot, the
## bowls in people's hands, and the lantern's find picked up by walking over it.
## The rules are Keepsakes'.

## Where a bowl is held, from its eater's feet: before them, whichever way they
## look.
const HANDS := {"down": Vector2(0, -2), "left": Vector2(-5, -2), "right": Vector2(5, -2)}

## The night the lantern's light was last spoken of.
var _told := -1


func flags_after() -> String:
	return "quest"


func layers() -> Dictionary[String, MapLayer]:
	return {"keepsakes": KeepsakesLayer.new()}


func every_second(world: World) -> void:
	Keepsakes.hand_over(GameState)
	Keepsakes.digest(GameState)
	KeepsakesLayer.refresh(world.view)
	if world.map.id == "town":
		for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
			if villager.data.get("needs", "") == Keepsakes.LADLE and not villager.has_node("bowl"):
				var bowl := WorldArt.sprite(KeepsakesLayer.FAMILY, "bowl")
				bowl.name = "bowl"
				bowl.position = HANDS[villager.data["face"]]
				villager.add_child(bowl)
	_tell(world)


## Once a night, under the sky, the light says which way it stopped.
func _tell(world: World) -> void:
	var day := Gathering.day_of(GameState.world.steps)
	if day == _told or not Lights.under_sky(world.map) or Screen.holds() > 0 or world.foes.in_fight():
		return
	var spot := Keepsakes.tonight(GameState)
	if spot.is_empty() or not Keepsakes.turning(GameState.world.steps):
		return
	_told = day
	world.messages.flash(Text.t("Liane's light has stopped over %s.") % Text.mid(Keepsakes.place(spot)))


func stepped(world: World) -> void:
	if not KeepsakesLayer.finds(world.view, world.player_cell):
		return
	var out := Keepsakes.take(GameState)
	if not out["opened"]:
		world.messages.flash(out["message"])
		return
	Sound.play("pickup")
	world.fx.show_find(out["gains"], MapView.center(world.player_cell), WorldFx.OVER_HERO)
	KeepsakesLayer.refresh(world.view)


func _at_pot(world: World, cell: Vector2i) -> bool:
	var pot := KeepsakesLayer.piece(world.view, Keepsakes.LADLE)
	return pot != null and cell == Keepsakes.pot(Town.done_projects(GameState.settlement))


func prompt_at(world: World, cell: Vector2i) -> Variant:
	return Prompt.pixels(Rect2i(cell - Vector2i(0, 1), Vector2i(1, 2))) if _at_pot(world, cell) else null


func interact(world: World, cell: Vector2i) -> bool:
	if not _at_pot(world, cell):
		return false
	var most := int(GameState.hero.stats["maxHp"])
	world.messages.flash(Keepsakes.eat(GameState))
	var more := int(GameState.hero.stats["maxHp"]) - most
	if more > 0:
		Sound.play("item_use")
		world.fx.float_text(Text.t("+%d max HP") % more, world.player.global_position + Player.OVER, Color(1.0, 0.82, 0.5))
	return true


# --- The harness ----------------------------------------------------------------

## `--putup`: the walk that ends one of Maren's four talks, by the keepsake's
## scene, as if she had just been heard out.
func step_putup(h: Harness) -> void:
	KeepsakeScene.play(h.world, String(h.flags.value("--putup")))


## `bowl`: the hero before Tam's pot, E pressed.
func step_bowl(h: Harness) -> void:
	var pot := Keepsakes.pot(Town.done_projects(GameState.settlement))
	h.world.player.position = MapView.center(pot + Vector2i(0, 1))
	h.world.player_cell = pot + Vector2i(0, 1)
	h.world.camera_rig.cut()
	h.world.player.face(Vector2.UP)
	h.world.interaction.interact()
	await h.get_tree().create_timer(0.3).timeout


func field_athome(report: HarnessReport) -> String:
	var view := report.world.view
	var said: PackedStringArray = []
	for id in Keepsakes.home(GameState.progression.story_seen):
		said.append(id + ("" if KeepsakesLayer.piece(view, id) == null else ":up"))
	var pot := KeepsakesLayer.piece(view, Keepsakes.LADLE)
	if pot != null:
		said.append("hot" if (pot.get_node("hot") as Node2D).visible else "cold")
	var lantern := KeepsakesLayer.piece(view, Keepsakes.LANTERN)
	if lantern != null and (lantern.get_node("beam") as Node2D).visible:
		said.append("beam")
	if GameState.settlement.house.has("stew"):
		said.append("fed%d" % int(GameState.settlement.house["stew"]["hp"]))
	var spot := Keepsakes.tonight(GameState)
	if not spot.is_empty():
		var cell: Vector2i = KeepsakesLayer.open_ground(report.world.map, spot["cell"]) if spot["map"] == report.world.map.id else spot["cell"]
		said.append("spot=%s@%d,%d" % [spot["map"], cell.x, cell.y])
	return ".".join(said)
