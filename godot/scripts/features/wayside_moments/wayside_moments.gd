class_name WaysideMoments
extends MapLayer
## areas: field travel story +overworld* +saltmere* +greyhold* +deepwood* +frostgate*
## Someone by the road (PIX-625, After an hour's proposal 11): at most one
## small scene a day, so a road walked ten times can still say "what's
## this?". The Reach's surprises were all placed (its packs, the camps'
## stashes, the steads) and the one dealt was a healed lamp's visitor
## (Lamps.visitors); a moment is dealt as that visitor is, from the day and
## a seed, so nothing of the day is saved. Someone stands beside a road with
## a side quest's "!" over them (Npc reads `wayside`), stopping nobody: a
## pedlar with one odd thing, Pip after a frog, a cart in a ditch, a
## goblin's genuine maps... (assets/data/wayside.json). E on them asks a
## small question, and each answer pays a little: gold, XP, a thing, the
## courier's book stamped where it happened (Questing.wayside), or is a deed people
## will speak of (Pebbles: somebody in trouble, and a hard way out); some are news
## in the village (npcs.json deedLines, `wayside:<id>`). A moment passed by
## comes again another day: nothing expires. Saved: only the day each was
## done (WorldState.wayside); the morning after one is a quiet one. They
## begin once the Post has opened, an hour in, when the roads are the
## courier's. Folk stands the figure (and keeps a villager away from home
## while their moment waits); this layer stands what's beside them; the
## feature takes E.

## Mixed into every day's roll: change it and every moment moves.
const SEED := 625
## How many mornings in a hundred bring one.
const CHANCE := 60
## The map's meta holding the moment whose prop stands on it, and the prop's node.
const META := "wayside"
const PROP := "wayside_prop"

## The harness's, in the day's stead: a moment, and which of its spots.
static var asked := ""
static var asked_spot := 0


static func _data() -> Dictionary:
	return Text.doc("wayside")


## Every moment, in the data's order.
static func moments() -> Array:
	return _data()["moments"]


static func moment(id: String) -> Dictionary:
	return Catalog.one(moments(), id)


## The answer `option_id` of `moment`, {} for none.
static func option(moment: Dictionary, option_id: String) -> Dictionary:
	return Catalog.one(moment.get("options", []), option_id)


## The answer's id among the deeds (pebbles.json), whether it is one or not.
static func deed(id: String, option_id: String) -> String:
	return "wayside:%s:%s" % [id, option_id]


## Somebody in trouble: an answer of theirs is a deed.
static func troubled(moment: Dictionary) -> bool:
	return moment["options"].any(func(each: Dictionary) -> bool: return not Pebbles.deed(deed(moment["id"], each["id"])).is_empty())


## The answer they were given, of somebody in trouble, {} for none yet.
static func answer(moment: Dictionary) -> Dictionary:
	for each: Dictionary in moment["options"]:
		if GameState.progression.pebbles.has(deed(moment["id"], each["id"])):
			return each
	return {}


## The moment by a road on day `day`, {} for none: the moment, with the
## `map`, `cell` and `prop_cell` it stands at that day. None the day one was
## done (`done`: moment -> day) nor the morning after; else on CHANCE
## mornings in a hundred one not done yet, at one of its spots on the Reach
## or on a map the hero has reached (`discovered`, Post.reached), and only
## once its villager lives in the town at age `age` (Pip from the Village).
## Somebody in trouble comes every other time, while there is any.
static func dealt(day: int, done: Dictionary, discovered: Dictionary, age := Town.MAX_TIER) -> Dictionary:
	if done.values().any(func(when: Variant) -> bool: return int(when) >= day - 1):
		return {}
	# Dice of the day's own: a string's hash moves by a few for the next day,
	# so days side by side dealt the same.
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([SEED, day])
	if dice.randi_range(0, 99) >= CHANCE:
		return {}
	var waiting := moments().filter(func(each: Dictionary) -> bool:
		var home := Npcs.by_id(String(each.get("npc", "")), [])
		return not done.has(each["id"]) and int(home.get("minTownTier", 0)) <= age and not _spots(each, discovered).is_empty())
	if waiting.is_empty():
		return {}
	var troubles := waiting.filter(troubled)
	if not troubles.is_empty() and dice.randi() % 2 == 0:
		waiting = troubles
	var chosen: Dictionary = waiting[dice.randi() % waiting.size()]
	var spots := _spots(chosen, discovered)
	return at_spot(chosen, spots[dice.randi() % spots.size()])


## `moment` as it stands at one of its spots.
static func at_spot(moment: Dictionary, spot: Array) -> Dictionary:
	return moment.merged({"map": spot[0], "cell": Vector2i(int(spot[1]), int(spot[2])), "prop_cell": Vector2i(int(spot[3]), int(spot[4]))})


static func _spots(each: Dictionary, discovered: Dictionary) -> Array:
	return (each["at"] as Array).filter(func(spot: Array) -> bool: return spot[0] == Routes.MAP or Post.reached(String(spot[0]), discovered))


## Today's moment for the hero, {} for none: none before the Post has
## opened, nor on the story's nights.
static func today() -> Dictionary:
	var progression := GameState.progression
	if asked != "":
		return {} if GameState.world.wayside.has(asked) else at_spot(moment(asked), moment(asked)["at"][asked_spot])
	if progression.prologue != Prologue.DONE or progression.bells != Bells.NONE or not GameState.posting.is_open():
		return {}
	return dealt(Gathering.day_of(GameState.world.steps), GameState.world.wayside, GameState.world.discovered, GameState.settlement.town_tier)


## `folk` (Folk.folk_of, on `map_id`) with `moment`, today's: its someone
## on its map, and away from home whoever it is while it waits (Pip after
## his frog isn't on the square too).
static func placed(folk: Array, map_id: String, moment: Dictionary) -> Array:
	if moment.is_empty():
		return folk
	var away := String(moment.get("npc", ""))
	# By name too: a healed lamp's visitor is a villager under another id.
	var name := String(Npcs.by_id(away, []).get("name", "")) if away != "" else ""
	var out := folk.filter(func(npc: Dictionary) -> bool: return npc["id"] != away and (name == "" or npc.get("name", "") != name))
	if moment["map"] == map_id:
		out.append(figure(moment))
		if moment.has("with"):
			out.append(companion(moment))
	return out


## The moment's someone as Folk stands a villager: still by the road, saying
## its `after` once it's done (the feature asks the question before).
static func figure(moment: Dictionary) -> Dictionary:
	var who := Npcs.by_id(String(moment["npc"]), []) if moment.has("npc") else moment
	var cell: Vector2i = moment["cell"]
	return {
		"id": "wayside_" + String(moment["id"]), "wayside": moment["id"], "mapId": moment["map"], "x": cell.x, "y": cell.y,
		"wander": false, "name": who["name"], "sprite": who.get("sprite", moment.get("look", "")), "lines": [moment.get("after", "")],
	}


## Whoever is with them, across what stands between the two: E on either asks the same.
static func companion(moment: Dictionary) -> Dictionary:
	var who: Dictionary = moment["with"]
	var cell := companion_cell(moment)
	var first := figure(moment)
	return first.merged({"id": first["id"] + "_with", "x": cell.x, "y": cell.y, "name": who["name"], "sprite": who["look"], "lines": [who["after"]], "asks": {"name": first["name"], "sprite": first["sprite"]}}, true)


static func companion_cell(moment: Dictionary) -> Vector2i:
	return 2 * (moment["prop_cell"] as Vector2i) - (moment["cell"] as Vector2i)


## The cells the moment's prop stands on, from its spot's prop cell: a
## HamletArt piece as wide as it is, anything else one; none for none.
static func prop_cells(moment: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if not moment.has("prop"):
		return out
	var prop: Dictionary = moment["prop"]
	var art := String(prop.get("art", ""))
	var wide := HamletArt.cells_wide(art) if art != "" else 1
	var cell: Vector2i = moment["prop_cell"]
	for x in wide:
		out.append(cell + Vector2i(x, 0))
	return out


## Every cell a moment may stand on on `map_id`, any day, its prop's too:
## no field decor grows there (MapView's bare cells), so whichever comes
## finds its place clear.
static func spots_on(map_id: String) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for each: Dictionary in moments():
		for spot: Array in each["at"]:
			if spot[0] == map_id:
				out.append_array(cells(at_spot(each, spot)))
	return out


## The cells a moment takes: its someone's, whoever is with them, its prop's.
static func cells(moment: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = [moment["cell"]]
	if moment.has("with"):
		out.append(companion_cell(moment))
	out.append_array(prop_cells(moment))
	return out


## Whether the prop blocks its cells: the frog doesn't, the hero may step
## over it.
static func blocks(moment: Dictionary) -> bool:
	return moment.has("prop") and (moment["prop"] as Dictionary).get("animal", "") != "frog"


## What stands beside them, as the answer left it.
static func art(moment: Dictionary) -> String:
	var prop: Dictionary = moment["prop"]
	return prop.get("then", {}).get(answer(moment).get("id", ""), prop["art"])


# --- The layer: what stands beside the moment's someone -----------------------

func plan(view: MapView, slices: Slicer) -> void:
	var moment := today()
	if moment.is_empty() or moment["map"] != view.data.id or not moment.has("prop"):
		return
	slices.add("plan_wayside", func() -> void:
		# What the map's own dressing already stands on, for the report.
		var cells := prop_cells(moment)
		var clash := view.data.covered.has(moment["cell"]) or cells.any(func(cell: Vector2i) -> bool: return view.data.covered.has(cell))
		if blocks(moment):
			for cell: Vector2i in cells:
				view.data.covered[cell] = true
		view.set_meta(META, moment.merged({"clash": clash})))


func build(view: MapView, slices: Slicer) -> void:
	if not view.has_meta(META):
		return
	slices.add("decor_wayside", func() -> void:
		var moment: Dictionary = view.get_meta(META)
		var prop: Dictionary = moment["prop"]
		var cell: Vector2i = moment["prop_cell"]
		var someone: Vector2i = moment["cell"]
		if prop.has("animal"):
			# Stood as the town's herd is (Herd), facing its someone.
			stand_on(view, FarmAnimals.stand(String(prop["animal"]), "right" if someone.x > cell.x else "left"), cell, Herd.FOOT)
		else:
			# A piece stands on its cells' foot.
			var still := Sprite2D.new()
			still.texture = HamletArt.texture(art(moment))
			still.centered = false
			stand_on(view, still, cell, HamletArt.corner(String(prop["art"]))).name = PROP
		if blocks(moment):
			for each: Vector2i in prop_cells(moment):
				block(view, each))


## The answer given: what stood there stands otherwise. Where, or Vector2.INF for no change.
static func restand(view: MapView) -> Vector2:
	var there := view.actors.get_node_or_null(PROP)
	if there == null or not view.has_meta(META):
		return Vector2.INF
	var still: Sprite2D = there.get_child(0)
	var now := HamletArt.texture(art(view.get_meta(META)))
	if still.texture == now:
		return Vector2.INF
	still.texture = now
	return there.position


## The report's wayside=: today's moment and where (`today:none` without),
## the someone of one standing on this map, waiting or done, the prop drawn
## beside them (`clash` when the map's own dressing stood there already),
## and the moments done, by day.
static func describe(world: World) -> String:
	var parts: PackedStringArray = []
	var moment := today()
	var cell: Vector2i = moment.get("cell", Vector2i.ZERO)
	parts.append("today:%s@%s:%d,%d" % [moment["id"], moment["map"], cell.x, cell.y] if not moment.is_empty() else "today:none")
	if world.is_inside_tree():
		var villagers := world.get_tree().get_nodes_in_group("npcs").filter(func(villager: Npc) -> bool: return not villager.is_queued_for_deletion())
		# Whoever's moment it is, missing from home.
		var away := String(moment.get("npc", ""))
		if away != "" and world.map != null and Npcs.by_id(away, []).get("mapId", "") == world.map.id \
				and not villagers.any(func(villager: Npc) -> bool: return villager.data["id"] == away):
			parts.append("away:" + away)
		for villager: Npc in villagers:
			if villager.data.has("wayside") and not villager.data.has("asks"):
				var id := String(villager.data["wayside"])
				parts.append("here:%s:%s" % [id, "done" if GameState.world.wayside.has(id) else "waits"])
	if world.view != null and world.view.has_meta(META):
		var shown: Dictionary = world.view.get_meta(META)
		var prop: Dictionary = shown["prop"]
		parts.append("prop:%s%s" % [art(shown) if prop.has("art") else prop.get("animal", ""), " clash" if shown["clash"] else ""])
	var done: PackedStringArray = []
	for id: String in GameState.world.wayside:
		done.append("%s@%d" % [id, GameState.world.wayside[id]])
	if not done.is_empty():
		done.sort()
		parts.append("done:" + ",".join(done))
	return " ".join(parts)
