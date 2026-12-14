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
## courier's book stamped where it happened (Questing.wayside); some are news
## in the village (npcs.json deedLines, `wayside:<id>`). A moment passed by
## comes again another day: nothing expires. Saved: only the day each was
## done (WorldState.wayside); the morning after one is a quiet one. They
## begin once the Post has opened, an hour in, when the roads are the
## courier's. Folk stands the figure (and keeps a villager away from home
## while their moment waits); this layer stands what's beside them; the
## feature takes E.

const DATA := "res://assets/data/wayside.json"
## Mixed into every day's roll: change it and every moment moves.
const SEED := 625
## How many mornings in a hundred bring one.
const CHANCE := 60
## The map's meta holding the moment whose prop stands on it.
const META := "wayside"
## The frog Pip follows, in HamletArt's inks (Shade drew no frog): sat up,
## its eyes on top, its feet on the bottom row.
const FROG := [
	"..oo.oo..",
	".oyFoFyo.",
	"oFFFFFFFo",
	"ofFvvvFfo",
	".offFffo.",
	"oo.o.o.oo",
]

static var _doc := {}
static var _frog: Texture2D


static func _data() -> Dictionary:
	if _doc.is_empty():
		_doc = Text.localize(SaveCodec.parse_json(FileAccess.get_file_as_string(DATA)))
	return _doc


## Every moment, in the data's order.
static func moments() -> Array:
	return _data()["moments"]


static func moment(id: String) -> Dictionary:
	for each: Dictionary in moments():
		if each["id"] == id:
			return each
	return {}


## The answer `option_id` of `moment`, {} for none.
static func option(moment: Dictionary, option_id: String) -> Dictionary:
	for each: Dictionary in moment.get("options", []):
		if each["id"] == option_id:
			return each
	return {}


## The moment by a road on day `day`, {} for none: the moment, with the
## `map`, `cell` and `prop_cell` it stands at that day. None the day one was
## done (`done`: moment -> day) nor the morning after; else on CHANCE
## mornings in a hundred one not done yet, at one of its spots on the Reach
## or on a map the hero has reached (`discovered`, Post.reached), and only
## once its villager lives in the town at age `age` (Pip from the Village).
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
	var chosen: Dictionary = waiting[dice.randi() % waiting.size()]
	var spots := _spots(chosen, discovered)
	var spot: Array = spots[dice.randi() % spots.size()]
	return chosen.merged({"map": spot[0], "cell": Vector2i(int(spot[1]), int(spot[2])), "prop_cell": Vector2i(int(spot[3]), int(spot[4]))})


static func _spots(each: Dictionary, discovered: Dictionary) -> Array:
	return (each["at"] as Array).filter(func(spot: Array) -> bool: return spot[0] == Routes.MAP or Post.reached(String(spot[0]), discovered))


## Today's moment for the hero, {} for none: none before the Post has
## opened, nor on the story's nights.
static func today() -> Dictionary:
	var progression := GameState.progression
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
	return out


## The moment's someone as Folk stands a villager: still by the road, saying
## its `after` once it's done (the feature asks the question before).
static func figure(moment: Dictionary) -> Dictionary:
	var who := Npcs.by_id(String(moment["npc"]), []) if moment.has("npc") else moment
	var cell: Vector2i = moment["cell"]
	return {
		"id": "wayside_" + String(moment["id"]), "wayside": moment["id"], "mapId": moment["map"], "x": cell.x, "y": cell.y,
		"wander": false, "name": who["name"], "sprite": who.get("sprite", moment.get("look", "")), "lines": [moment["after"]],
	}


## The cells the moment's prop stands on, from its spot's prop cell: a
## HamletArt piece as wide as it is, anything else one; none for none.
static func prop_cells(moment: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if not moment.has("prop"):
		return out
	var prop: Dictionary = moment["prop"]
	var art := String(prop.get("art", ""))
	var wide := HamletArt.cells_wide(art) if art != "" and art != "frog" else 1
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
				var at := each.merged({"cell": Vector2i(int(spot[1]), int(spot[2])), "prop_cell": Vector2i(int(spot[3]), int(spot[4]))})
				out.append(Vector2i(int(spot[1]), int(spot[2])))
				out.append_array(prop_cells(at))
	return out


## Whether the prop blocks its cells: the frog doesn't, the hero may step
## over it.
static func blocks(moment: Dictionary) -> bool:
	return moment.has("prop") and (moment["prop"] as Dictionary).get("art", "") != "frog"


static func frog() -> Texture2D:
	if _frog == null:
		var image := Image.create(String(FROG[0]).length(), FROG.size(), false, Image.FORMAT_RGBA8)
		for y in FROG.size():
			var row := String(FROG[y])
			for x in row.length():
				if row[x] != ".":
					image.set_pixel(x, y, HamletArt.INKS[row[x]])
		_frog = ImageTexture.create_from_image(image)
	return _frog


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
			var animal := AnimatedSprite2D.new()
			animal.sprite_frames = FarmAnimals.frames(String(prop["animal"]))
			animal.animation = "walk"
			var size := animal.sprite_frames.get_frame_texture("walk", 0).get_size()
			animal.centered = false
			animal.offset = Vector2(-size.x / 2.0, -size.y)
			animal.scale = Vector2.ONE * Herd.SCALE
			animal.flip_h = someone.x > cell.x
			stand_on(view, animal, cell, Herd.FOOT)
		else:
			var still := Sprite2D.new()
			still.texture = frog() if prop["art"] == "frog" else HamletArt.texture(String(prop["art"]))
			still.centered = false
			var size := still.texture.get_size()
			# A piece stands on its cells' foot; the frog sits in the middle of its cell.
			var left := floorf((TILE - size.x) / 2.0) if prop["art"] == "frog" else 0.0
			stand_on(view, still, cell, Vector2(left, TILE - size.y - (3.0 if prop["art"] == "frog" else 0.0)))
		if blocks(moment):
			for each: Vector2i in prop_cells(moment):
				block(view, each))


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
			if villager.data.has("wayside"):
				var id := String(villager.data["wayside"])
				parts.append("here:%s:%s" % [id, "done" if GameState.world.wayside.has(id) else "waits"])
	if world.view != null and world.view.has_meta(META):
		var shown: Dictionary = world.view.get_meta(META)
		var prop: Dictionary = shown["prop"]
		parts.append("prop:%s%s" % [prop.get("art", prop.get("animal", "")), " clash" if shown["clash"] else ""])
	var done: PackedStringArray = []
	for id: String in GameState.world.wayside:
		done.append("%s@%d" % [id, GameState.world.wayside[id]])
	if not done.is_empty():
		done.sort()
		parts.append("done:" + ",".join(done))
	return " ".join(parts)
