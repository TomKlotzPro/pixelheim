extends Feature
## areas: town story night
## The village sees the hero go by, once it has a name for them (Regard): the
## nearest who is at leisure turns to them and nods, or bows to the crown, and
## now and then one has a word for them, over their head and gone. Whom people
## love (Pebbles) they come a step to meet; whom they fear, they draw back from,
## every time; and whoever sits has a word for either.

## The air a word keeps round it (as MarketDay's cry).
const AIR := Vector2(4.0, 2.0)

## The world this is about: a feature outlives a game, and the next begins anew.
var _world := 0
## When each last greeted them, by id, and when anybody last had a word, in
## seconds of play.
var _greeted := {}
var _said := -INF
## The last greeting, for the report: who, and with what.
var _last := {}


func flags_after() -> String:
	return "--deed"


func before_first_map(flags: HarnessFlags) -> void:
	if flags.has("--epithet"):
		GameState.settlement.house[Epithet.WORN] = flags.value("--epithet")


func stepped(world: World) -> void:
	if _world != world.get_instance_id():
		_world = world.get_instance_id()
		_greeted.clear()
		_said = -INF
		_last = {}
	var side := Pebbles.side(GameState)
	var chained := Finale.leashed(GameState.progression)
	if not in_the_village(world) or side == 0 and not chained and not Regard.due(GameState.progression.story_seen) or world.foes.in_fight():
		return
	var feet := world.player.position
	var near: Npc = null
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if villager.position.distance_to(feet) > (Regard.NEAR if near == null else near.position.distance_to(feet)):
			continue
		if (villager.at_leisure() or villager.seated() and not villager.away and absi(side) == 2) and GameClock.since(_greeted.get(villager.data["id"], -INF)) >= (Regard.AFRAID_S if Pebbles.afraid(villager.data["id"], GameState) else Regard.AGAIN_S):
			near = villager
	if near == null:
		return
	var id := String(near.data["id"])
	_greeted[id] = GameClock.played()
	var bows := GameState.has_seen(Crowning.CROWNED)
	var afraid := Pebbles.afraid(id, GameState)
	# Nobody gets up from Sela's tables for it: a word, over the stew.
	var up := near.at_leisure()
	if chained:
		# With the dragon on a chain, lower than that, and not a word.
		if up:
			near.greet(feet - near.position, true, true)
		_last = {"who": id, "how": "bows low" if up else "sits", "said": ""}
		return
	if up and absi(side) == 2:
		near.step_out(feet - near.position, bows, afraid)
	elif up:
		near.greet(feet - near.position, bows)
	_last = {"who": id, "how": "sits" if not up else "shrinks" if afraid else "%s%s" % ["comes." if side == 2 else "", "bows" if bows else "nods"], "said": ""}
	if GameClock.since(_said) < Regard.WORD_S:
		return
	for words in Regard.words(id, GameState):
		var lines := BanquetScene.in_lines(words)
		var at := over(world, near, lines)
		if at != Vector2.INF:
			_said = GameClock.played()
			_last["said"] = words
			world.fx.say(lines, at)
			return


## The town and its rooms by day or night, but the hero's own house, where the
## court has manners of its own; not on the story's two nights.
static func in_the_village(world: World) -> bool:
	return not RoomArt.at_home(world.map.id) and Catalog.place_name(world.map.id) == Catalog.place_name("town") \
			and GameState.progression.prologue == Prologue.DONE and GameState.progression.bells == Bells.NONE


## Where `words`, in their lines, stand over `villager`'s head (WorldFx.say's `at`), INF
## when it isn't clear there: another's head or mark, the hero, another word or
## the HUD (E's cap waits for a word by itself); nor over a mark of their own,
## which has more to say. It is kept for the next one then.
static func over(world: World, villager: Npc, words: String) -> Vector2:
	if villager.mark_rank >= 0:
		return Vector2.INF
	var figure := villager.figure()
	var ink := WorldFx.ink_of(words)
	var top := figure.position.y - AIR.y - ink.size.y
	var room := Rect2(figure.get_center().x - ink.size.x / 2.0, top - WorldFx.SAID_RISES, ink.size.x, ink.size.y + WorldFx.SAID_RISES).grow_individual(AIR.x, AIR.y, AIR.x, 0.0)
	var taken := world.fx.shown() + world.hud.plates_over()
	taken.append(Rect2(world.player.position + Foes.HERO.position, Foes.HERO.size))
	for other: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if other.marked().has_area():
			taken.append(other.marked())
		elif other != villager and not other.away:
			taken.append(other.figure())
	var seen := world.camera_rig.view_rect()
	seen.end.y = world.hud.words_top_in_world()
	# (Headless there is no view to speak of, and its flows read the words.)
	if DisplayServer.get_name() != "headless" and not seen.encloses(room) or taken.any(func(there: Rect2) -> bool: return there.intersects(room)):
		return Vector2.INF
	return Vector2(figure.get_center().x, top - ink.position.y)


# --- The report's fields, by name ---------------------------------------------

func field_regard(report: HarnessReport) -> String:
	return "" if _last.is_empty() or _world != report.world.get_instance_id() else "%s %s%s" % [_last["who"], _last["how"], ": " + String(_last["said"]) if _last["said"] != "" else ""]
