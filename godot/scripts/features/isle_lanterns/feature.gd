extends Feature
## areas: travel night trade story
## The night market at the isle of lanterns (NightMarket's rules, MarketBoats
## its boats), plugged in: its sellers stand at their boards while it is tied
## up, E tells them a story (StoryCards), silence buys something too, and by
## day there is a bird.

## How long the hero has said nothing beside the old man, and where.
var _hush := 0
var _hushed_at := Offing.NOWHERE
## Whether their lamps were going when last looked at.
var _going := false


func layers() -> Dictionary[String, MapLayer]:
	return {"isle_lanterns": MarketLayer.new()}


func flags_after() -> String:
	return "--follow"


## `--lanterns sail_amber,open:jar`.
func before_first_map(flags: HarnessFlags) -> void:
	for good in flags.list("--lanterns"):
		if good.begins_with("open:"):
			NightGoods.opened = good.trim_prefix("open:")
		else:
			NightMarket.give(good, GameState)


func every_second(world: World) -> void:
	MothLight.keep(world)
	NightGoods.play(world)
	if world.pet != null:
		PetHat.put_on(world.pet.sprite)
	if is_instance_valid(Boat.here):
		PetHat.put_on(Boat.here._beast)
	var boats := MarketLayer.of(world.view) if world.map.id == Offing.MAP else null
	if boats == null:
		return
	var folk := _sellers(world)
	if boats.trading() and folk.is_empty():
		for npc in NightMarket.folk():
			world.folk.walk_in(npc, Vector2i(int(npc["x"]), int(npc["y"])))
	elif not boats.trading() and not folk.is_empty():
		for villager in folk:
			villager.queue_free()
		if _near(world):
			world.messages.flash(NightMarket.word("closing"))
	if boats.tide > 0.0 and boats.tide < 0.15 and NightMarket.open(GameState.world.steps) and _near(world):
		world.messages.log_here(NightMarket.word("opens"))
	var going := boats.tide > 0.0 and not NightMarket.open(GameState.world.steps)
	if _going and boats.tide <= 0.0 and _near(world):
		world.messages.flash(NightMarket.word("closed"))
	_going = going
	_listen(world)


static func _near(world: World) -> bool:
	return Offing.box(NightMarket.ISLE).has_point(world.player_cell)


static func _sellers(world: World) -> Array:
	return world.get_tree().get_nodes_in_group("npcs").filter(func(villager: Npc) -> bool: return villager.data.has("market") and not villager.is_queued_for_deletion())


## The seller E would speak to, {} for none.
static func _by(world: World) -> Dictionary:
	if world.map.id != Offing.MAP or not _near(world) or world.player.aloft:
		return {}
	var beside := world.folk.beside()
	return beside if not beside.is_empty() and (beside["npc"] as Dictionary).has("market") else {}


func interact(world: World, cell: Vector2i) -> bool:
	if world.map.id != Offing.MAP:
		return false
	var beside := _by(world)
	if beside.is_empty():
		return _old_post(world, cell)
	var npc: Dictionary = beside["npc"]
	world.player.face(Vector2(beside["side"]))
	(beside["who"] as Npc).look_to(-(beside["side"] as Vector2i))
	if npc["market"] == "silence":
		world.messages.flash(NightMarket.word("sigh") if _hush > 1 else String(npc["lines"][0]))
		_hush = 0
	elif NightMarket.seller(npc["market"]).is_empty():
		var box := DialogueBox.new()
		box.npc = npc
		world.add_child(box)
	else:
		world.add_child(StoryCards.before(world, npc["market"]))
	return true


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if world.map.id != Offing.MAP or not _by(world).is_empty() or not _post_at(world, cell):
		return null
	return Rect2(MarketLayer.px() + Vector2(MarketLayer.POSTS[0].x - 8, MarketLayer.POSTS[0].y - 44), Vector2(16, 44))


static func _post_at(world: World, cell: Vector2i) -> bool:
	var boats := MarketLayer.of(world.view)
	var post := (MarketLayer.px() + Vector2(MarketLayer.POSTS[0].x, MarketLayer.POSTS[0].y - 4)) / MapView.TILE
	return boats != null and boats.tide <= 0.0 and cell == Vector2i(post.floor())


func _old_post(world: World, cell: Vector2i) -> bool:
	if not _post_at(world, cell):
		return false
	for line: String in NightMarket.data()["words"]["post"] + ([NightMarket.word("bird")] if MarketLayer.of(world.view)._bird.visible else []):
		world.messages.flash(line)
	return true


## Beside the old man without a step, a word or a page: after a while that is
## a thing worth paying for.
func _listen(world: World) -> void:
	var beside := _by(world)
	if beside.is_empty() or beside["npc"]["market"] != "silence" or Screen.holds() > 0 or world.player_cell != _hushed_at:
		_hush = 0
		_hushed_at = world.player_cell
		return
	_hush += 1
	if _hush == NightMarket.SILENCE_S / 2 and not NightMarket.has("head_moon", GameState):
		world.messages.flash(NightMarket.word("hush"))
	if _hush == NightMarket.SILENCE_S and not NightMarket.has("head_moon", GameState):
		NightMarket.give("head_moon", GameState)
		world.messages.flash(NightMarket.word("quiet"))
		world.messages.flash("%s. %s" % [NightMarket.data()["goods"]["head_moon"]["name"],
				NightMarket.data()["goods"]["head_moon"]["line"]])
		GameState.save_now()


# --- The report's fields, by name ---------------------------------------------

## The boats in, who stands at their boards, and what the hero has had there.
func field_lanterns(report: HarnessReport) -> String:
	var boats := MarketLayer.of(report.world.view)
	if boats == null:
		return ""
	var had := GameState.progression.story_seen.filter(func(mark: String) -> bool: return mark.begins_with("lanterns:"))
	return "%s sellers%d %s" % [boats.describe(), _sellers(report.world).size(),
			",".join(had.map(func(mark: String) -> String: return mark.trim_prefix("lanterns:")))]
