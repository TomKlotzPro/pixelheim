class_name HarnessReport
extends RefCounted
## areas: all
## The screenshot harness's report line (PIX-273): `screenshot saved;
## map=town cell=(40, 33) hp=... gate=bridge`, every field declared once in
## the table (harness_report.txt) and written by its own function below. Each branch used to add its
## field to the end of one long print in harness.gd, so any two at once
## conflicted there, and a flow anchored on the line's end (`packs=...$`)
## broke when another field came after it. Now a field is a row and a
## function, the line joins them in the table's order, and the flows
## (tools/flows.txt) match fields by name, never by where they stand.
##
## A new field: a row in harness_report.txt in its place by name (after the
## head), and its function `field_<name>()` in the same place among the
## functions, returning its text, or "" when this run has none (the line
## leaves it out); a feature's field is a row in its own folder's
## harness_report.txt and its `field_<name>(report)` in its feature.gd
## (Feature, PIX-361). A value the run knows only part-way (the clock as the hero wakes)
## is `note`d by the harness then, and its function reads it back with
## `noted`. test_harness_report keeps it so: no field twice, the head first
## and the rest by name, each with its function in the table's order,
## harness.gd writing no field itself, and every field a flow expects here.

## Every field, a line each (PIX-356: a row a branch adds merges by union,
## where a table in this script made catch-up merges conflict):
## `field | says`, in the order the line shows them. The head (every run's)
## first; then the rest by name.
const TABLE_FILE := "res://scripts/harness_report.txt"
## The fields a run says while the title is up and no world is built.
const UNDER_TITLE := ["cpu", "draws", "frames", "free", "gold", "mobs", "open", "overflow", "paced", "paused", "save", "tab", "titlebeat", "titleline", "titlescene", "top"]
## How many of the table's first rows are the head every run shows.
const HEAD := 10

## TABLE_FILE's rows, read once (`table()`).
static var _table: Array[Dictionary] = []

var harness: Harness
var world: World
var flags: HarnessFlags
## What the run noted part-way, by field.
var _noted := {}


func _init(run: Harness, given: HarnessFlags) -> void:
	harness = run
	world = run.world
	flags = given


## Every field's row, in TABLE_FILE's order, each feature's (PIX-361) among
## the rest by name.
static func table() -> Array[Dictionary]:
	if _table.is_empty():
		var columns: PackedStringArray = ["field", "says"]
		var rows := HarnessFlags.read_rows(TABLE_FILE, columns)
		for feature in Features.all():
			rows.append_array(Features.rows(feature, "harness_report.txt", columns))
		var rest := rows.slice(HEAD)
		rest.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return String(a["field"]) < String(b["field"]))
		_table = rows.slice(0, HEAD)
		_table.append_array(rest)
	return _table


## The report line: every field this run has, in the table's order (a
## feature's from its own `field_<name>(report)`).
func line() -> String:
	var texts := {}
	for row: Dictionary in table():
		# A launch's title has no world behind it to read.
		if world.view == null and row["field"] not in UNDER_TITLE:
			continue
		var function := "field_" + String(row["field"])
		texts[row["field"]] = String(row["feature"].call(function, self) if row.has("feature") else call(function))
	return joined(texts)


## `screenshot saved; ` and each field with text, as `name=text`, in the
## table's order (a field the table doesn't hold is never shown).
static func joined(texts: Dictionary) -> String:
	var parts: PackedStringArray = []
	for row: Dictionary in table():
		var text: String = texts.get(row["field"], "")
		if text != "":
			parts.append("%s=%s" % [row["field"], text])
	return "screenshot saved; " + " ".join(parts)


## Whether the table holds `field`.
static func has(field: String) -> bool:
	return table().any(func(row: Dictionary) -> bool: return row["field"] == field)


## A field's value the run knows part-way through (the clock as the hero
## wakes, the counter's tab as it opens), for the line at the end.
func note(field: String, text: String) -> void:
	assert(has(field), "%s is not a field in scripts/harness_report.txt" % field)
	_noted[field] = text


func noted(field: String) -> String:
	return _noted.get(field, "")


## The menus and conversations still open over the world, by script name.
func screens() -> PackedStringArray:
	var out: PackedStringArray = []
	for node in world.get_children():
		if node is CanvasLayer and node.get_script() != null:
			var path: String = node.get_script().resource_path
			if path.ends_with("_screen.gd") or path.ends_with("dialogue_box.gd"):
				out.append(path.get_file().get_basename())
	return out


## The open map screen, or null.
func _map_screen() -> MapScreen:
	for node in world.get_children():
		if node is MapScreen:
			return node
	return null


## The chapter card up, or null.
func _chapter_card() -> ChapterScreen:
	for node in world.get_children():
		if node is ChapterScreen:
			return node
	return null


## The journal on its Letters page, or null.
func _letters_page() -> JournalScreen:
	for node in world.get_children():
		var journal := node as JournalScreen
		if journal != null and journal.tab == "letters":
			return journal
	return null


## Maren's letters once any is out (PIX-253).
## Maren's letters taken: the four, and the fifth once she's given it.
func _letters() -> Array:
	var all: Array = Letters.all()
	all.append(Letters.fifth_quest())
	return all.filter(func(quest: Dictionary) -> bool: return GameState.progression.quests.has(quest["id"]))


# --- The head ----------------------------------------------------------------

func field_map() -> String:
	return world.map.id


func field_cell() -> String:
	return str(world.player_cell)


func field_hp() -> String:
	# Under the opening's village the hero in hand's (GameState.stage_opening).
	return str(GameState.hero_in_hand().hp if GameState.staged() else world.player.hp)


func field_gold() -> String:
	# The hero in hand's, under the opening's village too (GameState.stage_opening).
	return str(GameState.pack_in_hand().gold)


func field_save() -> String:
	return "%s%s" % [GameState.world.map_id, GameState.world.cell]


func field_draws() -> String:
	return str(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))


func field_paused() -> String:
	return str(world.get_tree().paused)


func field_open() -> String:
	var open := screens()
	return ",".join(open) if not open.is_empty() else "none"


func field_night() -> String:
	return str(GameState.progression.prologue)


func field_mobs() -> String:
	return str(world.get_tree().get_nodes_in_group("mobs").filter(func(mob: Node) -> bool: return not mob.dying).size())


# --- The rest, by name -------------------------------------------------------

func field_act() -> String:
	var out: PackedStringArray = []
	for mob in world.get_tree().get_nodes_in_group("mobs"):
		if not mob.dying and mob.brain is EliteBrain and mob.brain.acted:
			out.append("%s:%s" % [mob.fighter["named"], mob.named["act"]["move"]["move"]])
	return ",".join(out)


func field_ahead() -> String:
	return str(world.ahead_frames) if flags.has("ahead") else ""


func field_ailing() -> String:
	var kind: String = world.player.ailments.wearing()
	if kind == "":
		return ""
	var shows: PackedStringArray = []
	if world.player.sprite.modulate != Color(1, 1, 1, world.player.sprite.modulate.a):
		shows.append("tint")
	if world.hud.dock.health_holds() == kind:
		shows.append("bar")
	return "%s:%s" % [kind, ",".join(shows)]


func field_ascension() -> String:
	if not flags.has("rankup"):
		return ""
	var screen := harness.ascension()
	return screen.phase if screen != null else "closed"


func field_backsteps() -> String:
	return noted("backsteps")


func field_bank() -> String:
	if world.view == null or Streets.areas(world.map.id).is_empty():
		return ""
	return str(Streets.on_water(world.map.grid, world.view.streets).size())


func field_barred() -> String:
	return world.barred_said


func field_beam() -> String:
	if GameState.progression.prologue == Prologue.DONE:
		return ""
	for villager: Npc in harness.get_tree().get_nodes_in_group("npcs"):
		if (villager.data.get("prologue", {}) as Dictionary).get("pinned", false):
			return "pinned" if villager.beam != null else "gone"
	return ""


func field_bells() -> String:
	if GameState.progression.bells != Bells.NONE:
		return Bells.beat_name(GameState.progression.bells)
	return "done" if Bells.over(GameState.progression) else ""


func field_beside() -> String:
	if not flags.has("seamless"):
		return ""
	var ids: Array = world.neighbours.drawn.keys()
	ids.sort()
	return ",".join(ids) if not ids.is_empty() else "none"


func field_book() -> String:
	var pieces: Array = world.view.buildings.get("art", {}).values() + world.view.buildings.get("objects", {}).values()
	var books := pieces.filter(func(name: Variant) -> bool: return name is String and "_book" in name)
	if books.is_empty():
		return ""
	return "shut" if books.any(func(name: String) -> bool: return "shut_book" in name) else "open"


func field_boss() -> String:
	var out: PackedStringArray = []
	for enemy in world.get_tree().get_nodes_in_group("mobs"):
		if not enemy.dying and not enemy.is_queued_for_deletion() and Bestiary.fights_like_boss(enemy.fighter):
			var share: int = BossBar.percent(float(enemy.fighter["hp"]) / maxi(1, int(enemy.fighter["maxHp"])))
			out.append("%s:%s:%d%%" % [enemy.fighter.get("named", enemy.fighter["id"]), enemy.mode, share])
	return ",".join(out)


func field_bossbar() -> String:
	var bar: BossBar = world.hud.boss_bar
	if bar.showing():
		return bar.reading()
	return "none" if flags.has("fight") or not Depths.shortcut_on(world.map.id).is_empty() else ""


func field_burning() -> String:
	if GameState.progression.bells != Bells.EMBERS:
		return ""
	return str(Bells.roofs().size() - world.night.doused.size())


func field_card() -> String:
	var card: Variant = world.hud.place_card
	return ((card as PanelContainer).find_children("*", "Label", true, false)[0] as Label).text if is_instance_valid(card) else ""


func field_cards() -> String:
	if not flags.has("--slots"):
		return ""
	var kinds: PackedStringArray = []
	for slot in range(1, SaveSlots.SLOT_COUNT + 1):
		var summary := GameState.slots.summary(slot)
		kinds.append("backup" if summary.get("backup", false) else String(summary["kind"]))
	return ",".join(kinds)


func field_carry() -> String:
	# What the page's beam says, as drawn (PIX-626).
	for node in world.get_children():
		if node is InventoryScreen:
			var bar := (node as InventoryScreen).book.find_child("carry", true, false)
			return String(bar.get_meta("said")) if bar != null else ""
	return ""


func field_casts() -> String:
	return noted("casts")


func field_change() -> String:
	if not flags.has("fades"):
		return ""
	var change: String = world.scene_change
	return change if change != "" else "none"


func field_chapter() -> String:
	var card := _chapter_card()
	return str(card.number) if card != null and not card.continued else ""


func field_clock() -> String:
	return noted("clock")


func field_continued() -> String:
	var card := _chapter_card()
	return str(card.number) if card != null and card.continued else ""


func field_cpu() -> String:
	return noted("cpu")


func field_craft() -> String:
	if world.player == null:
		return ""
	return "finishers:%d,counters:%d,slipped:%d" % [world.player.finishers, world.player.counters, world.player.slipped]


func field_creation() -> String:
	for node in world.get_children():
		var creation := node as CreateScreen
		if creation != null:
			return "%s skill %d/%d" % [creation._role(), creation.skill_index + 1, creation.skill_chips.size()]
	return ""


func field_credits() -> String:
	for node in world.get_children():
		var scene := node as Cutscene
		if scene != null and not scene.finished and scene.roll_end != "":
			return scene.roll_end
	return ""


func field_crowd() -> String:
	if world.map == null or world.map.id != "town":
		return ""
	var folk: Array[Npc] = []
	for villager: Npc in world.get_tree().get_nodes_in_group("npcs"):
		if not villager.away and not villager.is_queued_for_deletion():
			folk.append(villager)
	var said: Array[String] = ["%d folk" % folk.size()]
	for i in folk.size():
		var at := folk[i].cell
		if not world.map.is_walkable(at) or world.map.covered.has(at):
			said.append("%s@%d,%d" % [folk[i].data["id"], at.x, at.y])
		for other: Npc in folk.slice(i + 1):
			if Npcs.near(other.cell, {at: true}):
				said.append("%s+%s" % [folk[i].data["id"], other.data["id"]])
	said.append("%d marks" % folk.filter(func(villager: Npc) -> bool: return villager.may_mark and villager.mark_rank >= 0).size())
	return " ".join(said)


func field_dark() -> String:
	if not flags.has("fades"):
		return ""
	return str(world.hud.root.get_children().filter(func(node: Node) -> bool: return node.has_meta("fade") and node.color.a > 0.5).size())


func field_dawn() -> String:
	for node in world.get_children():
		var dawn := node as DawnScreen
		if dawn == null:
			continue
		var flames := 0
		for fire: Dictionary in world.view.fires:
			# A flame put out is freed in place: a Variant until it's known live.
			for lit: Variant in fire["nodes"]:
				if is_instance_valid(lit) and (lit as Node).get_meta("fire", "") == "flames":
					flames += 1
		return "%s%s%s" % [dawn.state(), " dock" if world.hud.dock.visible else "", " flames %d" % flames if flames > 0 else ""]
	return ""


func field_day() -> String:
	return str(Gathering.day_of(GameState.world.steps)) if flags.has("--day") else ""


func field_decor() -> String:
	if world.view == null or not PunyTerrain.is_outdoor(world.map.grid):
		return ""
	return str(world.view.field.size() + world.view.woods.size())


func field_delivered() -> String:
	var letters := _letters()
	if letters.is_empty():
		return ""
	return str(letters.filter(func(quest: Dictionary) -> bool: return GameState.progression.quests[quest["id"]]["done"]).size())


func field_dest() -> String:
	var screen := _map_screen()
	if screen == null:
		return ""
	var chosen: String = screen.destination_id()
	return chosen if chosen != "" else "none"


func field_detail() -> String:
	if world.view == null or not PunyTerrain.is_outdoor(world.map.grid) or not world.view.has_ground_layers():
		return ""
	return str(world.view.detail_layer.get_used_cells().size())


func field_dockmenu() -> String:
	var dock: HudDock = world.hud.dock
	if not dock.menu.visible:
		return ""
	var lines: PackedStringArray = []
	for at in dock.menu_lines.size():
		var row: Dictionary = dock.menu_lines[at]
		if (row["line"] as Control).visible:
			lines.append("[%s]" % row["id"] if at == dock.menu_focus else String(row["id"]))
	var menu: Rect2 = dock.menu.get_global_rect()
	# Clear of the pieces it opens over.
	var fits: bool = Rect2(0, 0, 1280, 720).encloses(menu) and menu.end.y <= dock.menu_button.global_position.y
	return "%s %s" % [",".join(lines), "fits" if fits else "off"]


func field_dressed() -> String:
	if world.view == null or String(world.view.dressing.get("look", "")) == "":
		return ""
	var counts: Dictionary = world.view.dressing["counts"]
	var kinds: Array = counts.keys()
	kinds.sort()
	var parts: PackedStringArray = []
	for kind: String in kinds:
		parts.append("%s%d" % [kind, counts[kind]])
	var look := String(world.view.dressing["look"])
	return look if parts.is_empty() else "%s:%s" % [look, ",".join(parts)]


func field_drunk() -> String:
	if world.player == null or world.hud.dock == null or (world.player.drunk == 0 and not flags.has("--potions")):
		return ""
	var slot: Dictionary = world.hud.dock.potion
	return "%d dock %s %s" % [world.player.drunk, (slot["key"].get_node("words") as Label).text, (slot["cost"] as Label).text.trim_prefix("x")]


func field_ending() -> String:
	return Story.ending_of(GameState.progression.story_seen)


func field_entrance() -> String:
	if world.view == null:
		return ""
	var looks: PackedStringArray = []
	for entrance: Dictionary in world.view.entrances:
		looks.append(entrance["look"])
	for _stair: Vector2i in EntranceArt.frosted_stairs(world.map):
		looks.append("ice_stair")
	return ",".join(looks)


func field_feats() -> String:
	return ",".join(GameState.progression.deeds)


func field_feet() -> String:
	if not flags.has("--walk"):
		return ""
	var feet := Rect2(world.player.position + world.player.BODY_AT - world.player.BODY * 0.5, world.player.BODY)
	var from := Vector2i((feet.position / world.TILE).floor())
	# The far edge on a cell's line stands in the cell before it.
	var to := Vector2i(((feet.end - Vector2(0.01, 0.01)) / world.TILE).floor())
	var beside := false
	for y in range(from.y - 1, to.y + 2):
		for x in range(from.x - 1, to.x + 2):
			var cell := Vector2i(x, y)
			if world.is_walkable(cell) or not PunyTerrain.is_wet(world.map.grid.get(cell, "")):
				continue
			if x >= from.x and x <= to.x and y >= from.y and y <= to.y:
				return "wet"
			beside = true
	return "dry" if beside else ""


func field_fell() -> String:
	return str(world.foes.bosses_fallen) if world.foes.bosses_fallen > 0 else ""


func field_fires() -> String:
	if world.view == null:
		return ""
	var houses := 0
	var drawn := {"flames": 0, "smoke": 0, "sparks": 0, "coals": 0}
	for fire: Dictionary in world.view.fires:
		if fire.get("out", false):
			continue
		houses += 1
		for node: Node in fire["nodes"]:
			if is_instance_valid(node) and node.has_meta("fire"):
				drawn[node.get_meta("fire")] += 1
	if houses == 0:
		return ""
	return "houses %d flames %d smoke %d sparks %d coals %d" % [houses, drawn["flames"], drawn["smoke"], drawn["sparks"], drawn["coals"]]


func field_firstnight() -> String:
	for node in world.get_children():
		var creation := node as CreateScreen
		if creation != null:
			return "play" if creation.play_night else "skip"
	return ""


func field_fled() -> String:
	return str(world.foes.fled) if world.foes.fled > 0 else ""


func field_floats() -> String:
	return Gains.summary(world.fx.floated) if not Gains.is_empty(world.fx.floated) else ""


func field_floor() -> String:
	if Depths.number(world.map.id) <= 0:
		return ""
	var entry := Depths.floor_of(world.map.id)
	if entry.has("depth"):
		return "deep %d" % entry["depth"]
	return "%d/%d" % [int(entry["number"]), Depths.count(entry["dungeon"])]


## After a roll away (PIX-493): every hurt foe still standing, its hp and mode.
func field_foes() -> String:
	if not flags.has("rollaway"):
		return ""
	var out: Array[String] = []
	for mob: Node in world.get_tree().get_nodes_in_group("mobs"):
		if not mob.dying and int(mob.fighter["hp"]) < int(mob.fighter["maxHp"]):
			out.append("%d/%d %s" % [mob.fighter["hp"], mob.fighter["maxHp"], mob.mode])
	return ",".join(out) if not out.is_empty() else "none"


## On a held place (Hamlet.HELD): who holds it, its houses, the banners
## hung in its holder's colour, its pieces two tiles tall standing whole
## (Hamlet.TOPS) and its paved cells worn:
## turncoats:houses5,red2,tops4,worn35 (PIX-399).
func field_fort() -> String:
	if world.map == null or world.view == null:
		return ""
	var by := Hamlet.holder(world.map.id, GameState.progression.quests)
	if by == "":
		return ""
	var banners := {}
	var tops := 0
	for piece: Dictionary in world.view.hamlet["pieces"]:
		if piece.has("banner"):
			banners[piece["banner"]] = int(banners.get(piece["banner"], 0)) + 1
		if piece.has("top"):
			tops += 1
	var hung: Array = banners.keys().map(func(colour: String) -> String: return "%s%d" % [colour, banners[colour] / 2])
	return "%s:houses%d,%stops%d,worn%d" % [by, PunyTown.houses(world.map.grid).size(), "".join(hung.map(func(each: String) -> String: return each + ",")), tops, world.view.worn_paving.size()]


func field_fought() -> String:
	return noted("fought")


func field_frames() -> String:
	return noted("frames")


func field_free() -> String:
	return str(GameState.free_slot()) if flags.has("launch") else ""


func field_fronts() -> String:
	if world.map == null or world.map.id != "town" or world.view == null or world.view.buildings["pieces"].is_empty():
		return ""
	var middles := [PunyTown.WALL]
	for own: Array in Hamlet.FRONTS.values():
		if not own.is_empty():
			middles.append(own[1])
	var worn := {}
	for tile: int in world.view.buildings["pieces"].values():
		if tile in middles:
			worn[tile] = true
	var ivy: Array = Yards.IVY_RAGGED.values() + Yards.IVY_FULL.values()
	var climbing: int = world.view.buildings["decor"].values().filter(func(tile: int) -> bool: return tile in ivy).size()
	return "%d:fronts%d,ivy%d" % [GameState.town_tier(), worn.size(), climbing]


func field_frozen() -> String:
	var view: MapView = world.view
	if view == null or view.frozen == null:
		return ""
	var on := "ground" if view.ground_layer != null and view.ground_layer.material == view.frozen and view.frozen.get_shader_parameter("ice_life") else "floor"
	var mask := (view.frozen.get_shader_parameter("ice_map") as Texture2D).get_image()
	var cells := 0
	for y in mask.get_height():
		for x in mask.get_width():
			if mask.get_pixel(x, y).r > 0.5:
				cells += 1
	return "%s %d lights %d" % [on, cells, view.ice_lights.size()]


func field_gate() -> String:
	return world.interaction.gate_said


func field_gather() -> String:
	var lead: Dictionary = world.hud.bearing
	if String(lead.get("gather", "")) == "":
		return ""
	var patch: Dictionary = world.view.patches.get(lead["cell"], {})
	var mark := "none" if lead["cell"] == Bearing.NOWHERE else "bare"
	if patch.get("item", "") == lead["gather"] and Gathering.is_ready(GameState.world, patch["id"]):
		mark = "patch"
	var screen := _map_screen()
	if screen != null:
		mark += " named" if String(lead["place"]) in screen.painting.names() else " unnamed"
	# The arrow standing over it on the screen (PIX-689).
	if world.hud.arrow != null and world.hud.arrow.visible and world.hud.arrow_over:
		mark += " arrowed"
	return "%s @%s" % [Bearing.line(lead), mark]


func field_guards() -> String:
	var lower := Depths.lower_of(world.map.id)
	if lower.is_empty():
		return ""
	var landing := Vector2i(int(lower["under"]["arrive"]["x"]), int(lower["under"]["arrive"]["y"]))
	var near := 0
	for mob: Node in world.get_tree().get_nodes_in_group("mobs"):
		var foe := mob as Enemy
		var off := Packs.cell_of(foe.global_position) - landing
		if not foe.dying and maxi(absi(off.x), absi(off.y)) < int(Packs.rules()["safeTiles"]):
			near += 1
	return str(near) if near > 0 else "none"


func field_hall() -> String:
	var view: MapView = world.view
	if view == null:
		return ""
	if world.map.id == "town_hall" and view.buildings.has("tops"):
		var table := PunyInterior.placed(world.map.id + world.map.variant, "council")
		var laid := func(cell: Vector2i) -> bool: return table.has_point(cell)
		return "laid" if (view.buildings["tops"] as Dictionary).keys().any(laid) else "bare"
	var house := CampsLayer.hall(view)
	if house.size == Vector2i.ZERO or not view.layers.has("pieces"):
		return ""
	var lit := view.panes.filter(func(pane: Node2D) -> bool:
		return is_instance_valid(pane) and pane.visible and house.has_point(Vector2i(pane.position) / MapView.TILE)).size()
	return "%s panes %d" % ["scorched" if view.layers.has("ashen") else "whole", lit]


func field_hamlet() -> String:
	if world.view == null or String(world.view.hamlet.get("look", "")) == "":
		return ""
	return "%s:%s" % [world.view.hamlet["look"], _counted(world.view.hamlet["pieces"])]


## A dressing's pieces counted by how each stands, in its name's order:
## line1,moored2,stand4.
static func _counted(pieces: Array) -> String:
	var kinds := {}
	for piece: Dictionary in pieces:
		kinds[piece["kind"]] = int(kinds.get(piece["kind"], 0)) + 1
	var names: Array = kinds.keys()
	names.sort()
	return ",".join(names.map(func(kind: String) -> String: return "%s%d" % [kind, kinds[kind]]))


func field_help() -> String:
	var shown: Array[CanvasLayer] = []
	_screens_in(world, shown)
	for layer in shown:
		var options := layer as OptionsScreen
		if options != null:
			return options.help.text
	return ""


func field_hero() -> String:
	if not flags.has("--role") and not flags.has("--level"):
		return ""
	var hero := GameState.hero_in_hand()
	var stats := ["strength", "intelligence", "dexterity", "endurance"].map(func(stat: String) -> String: return str(hero.stats[stat]))
	return "%s:%d:%d/%d:%s:skills%d:%s" % [hero.role_id, hero.level, int(hero.stats["maxHp"]), int(hero.stats["maxMp"]), ",".join(stats), hero.skill_nodes.size(), GameState.pack_in_hand().worn_items().get("weapon", "none")]


func field_hint() -> String:
	var up: String = world.messages.hint_up()
	if up != "":
		return up
	var held: String = world.hud.hint_held()
	return "held:" + held if held != "" else ""


func field_home() -> String:
	var homecomers: Array = Npcs.recruits().filter(func(recruit: Dictionary) -> bool:
		return recruit.has("comesHome") and GameState.holdings.is_settled(recruit["id"]))
	if homecomers.is_empty():
		return ""
	return ",".join(homecomers.map(func(recruit: Dictionary) -> String: return String(recruit["id"]).get_slice("_", 1)))


func field_homes() -> String:
	if world.map == null or world.view == null or Hamlet.look_of(world.map.id) == "":
		return ""
	# The map as its file has it: by the report, the world's copy holds every roof as plain `roof`.
	var homes := Hamlet.homes(MapData.load_by_id(world.map.id))
	var looks := {}
	for home: String in homes:
		looks[home] = true
	var lamps: Array = world.view.hamlet["pieces"].filter(func(piece: Dictionary) -> bool:
		return piece.get("art", "") in ["lamp_wall", "lamp_post"] or piece.has("glow"))
	return "%d:looks%d:lamps%d" % [homes.size(), looks.size(), lamps.size()]


func field_hour() -> String:
	var hud: Hud = world.hud
	if hud.clock_plate == null or not world.get_children().any(func(node: Node) -> bool: return node.get_script() == preload("res://scripts/dawn_screen.gd")):
		return ""
	return "%s %s" % [hud.clock_plate.text, "moon" if hud.clock_plate.night else "sun"]


func field_houses() -> String:
	if world.map == null or world.map.id != "town":
		return ""
	return "%d:%d" % [GameState.town_tier(), PunyTown.houses(world.map.grid).size()]


func field_hub() -> String:
	if world.map == null or world.view == null or Hubs.steps(world.map.id).is_empty():
		return ""
	var grown: Array = Hubs.dressing(world.map.id, GameState.post).map(func(entry: Dictionary) -> Vector2i: return entry["cell"])
	var standing: PackedStringArray = []
	for piece: Dictionary in world.view.hamlet["pieces"]:
		if piece["cell"] in grown:
			standing.append(String(piece["art"]))
	var step := Hubs.step(GameState.post, world.map.id)
	return "%s:%d:%s" % [world.map.id, step, "+".join(standing)] if not standing.is_empty() else "%s:%d" % [world.map.id, step]


func field_hudclash() -> String:
	var hud: Hud = world.hud
	var messages: Messages = world.messages
	var shown: Array = []
	if hud.card_up():
		shown.append(["card", hud._card.get_global_rect()])
	for rect: Rect2 in world.fx.shown():
		shown.append(["float", hud.to_screen(rect)])
	for chip: Control in messages.log_box.get_children():
		shown.append(["log", chip.get_global_rect()])
	if hud.arrow != null and hud.arrow.visible:
		shown.append(["arrow", hud.arrow.rect()])
	# The E prompt counts against what rises and the hero (PIX-465), and
	# the Next line (PIX-590).
	var prompt: Control = world.interaction.prompt_label
	if prompt != null and prompt.visible:
		shown.append(["prompt", hud.to_screen(prompt.get_global_rect())])
	if shown.is_empty():
		return ""
	if hud.boss_bar.showing():
		shown.append(["bar", hud.boss_bar.plate.get_global_rect()])
	# A message stands over the objective's line, both showing (PIX-571).
	if messages.message_box.modulate.a > 0.0:
		shown.append(["plate", messages.message_box.get_global_rect()])
	if hud.objective_box.modulate.a > 0.0:
		shown.append(["next", hud.objective_box.get_global_rect()])
	# A door's plate, against what rises alone (PIX-669: the Hollow King's
	# « +219 XP » went up behind the way out's).
	if hud.nameplate.visible and hud.nameplate.modulate.a > 0.5:
		shown.append(["sign", hud.nameplate.get_global_rect()])
	# The corners' own pieces, against one another and the HUD's words.
	for piece in hud.dock.pieces():
		shown.append(["dock", piece])
	if hud.clock_plate != null and hud.clock_plate.is_visible_in_tree():
		shown.append(["clock", hud.clock_plate.get_global_rect()])
	shown.append(["hero", hud.hero_on_screen()])
	var clashes: PackedStringArray = []
	for i in shown.size():
		for j in range(i + 1, shown.size()):
			var pair: Array = [shown[i][0], shown[j][0]]
			# The hero counts under a card, the plate the HUD places, and
			# under the arrow (PIX-462) and the E prompt (PIX-465, which
			# counts against nothing else but what rises): the rest stands
			# where it stands, the hero wherever the camera has them at a
			# map's edge.
			if pair.has("hero") and not (pair.has("card") or pair.has("arrow") or pair.has("prompt")):
				continue
			if pair.has("prompt") and not (pair.has("hero") or pair.has("float") or pair.has("next") or pair.has("sign") or pair.has("dock")):
				continue
			# And a title card (PIX-689: « The Old Kings' Hoard » stood on
			# the way out's), and the E cap (PIX-692: a signpost's stood
			# behind its plate).
			if pair.has("sign") and not (pair.has("float") or pair.has("card") or pair.has("prompt") or pair.has("next")):
				continue
			# What rises over the world may rise by a corner.
			if pair.has("float") and (pair.has("dock") or pair.has("clock")):
				continue
			pair.sort()
			var said := "%s/%s" % pair
			# The arrow keeps ARROW_CLEAR off the hero, so nearer counts too
			# (PIX-464: only a real overlap did, and only the Sea Cave had one).
			var clear := Hud.ARROW_CLEAR if said == "arrow/hero" else 0.0
			# The hero's box is wider than the figure: a prompt beside them
			# grazes its corner as they lean on the shore (PIX-465), so only
			# 3 px of the world into it counts.
			if said == "hero/prompt":
				clear = -3.0 * world.get_viewport().get_canvas_transform().get_scale().x
			if (shown[i][1] as Rect2).grow(clear).intersects(shown[j][1]) and not clashes.has(said):
				clashes.append(said)
	return ",".join(clashes) if not clashes.is_empty() else "none"


func field_jobs() -> String:
	if GameState.progression.bells == Bells.NONE:
		return ""
	var kinds: Array[String] = world.night.acted.duplicate()
	kinds.sort()
	return ",".join(kinds) if not kinds.is_empty() else "none"


func field_jumps() -> String:
	return noted("jumps")


func field_lamplight() -> String:
	var view: MapView = world.view
	if view == null:
		return ""
	# A room always says.
	var room := PunyInterior.is_room(world.map.id)
	if not room and view.lamps.is_empty() and view.panes.is_empty() and view.flames.is_empty() and view.beams.is_empty():
		return ""
	var lit := view.lamps.filter(func(lamp: Dictionary) -> bool: return is_instance_valid(lamp["flame"]) and lamp["flame"].visible).size()
	var shown := func(nodes: Array) -> int:
		return nodes.filter(func(node: Node) -> bool: return is_instance_valid(node) and (node as CanvasItem).visible).size()
	return "posts %d/%d panes %d flames %d beams %d" % [lit, view.lamps.size(), shown.call(view.panes), shown.call(view.flames), shown.call(view.beams)]


func field_letteropen() -> String:
	var journal := _letters_page()
	if journal == null:
		return ""
	return "%s/%d" % ["" if journal.pages.is_empty() else str(journal.selected + 1), journal.pages.size()]


func field_letters() -> String:
	var letters := _letters()
	if letters.is_empty():
		return ""
	return str(letters.filter(func(quest: Dictionary) -> bool: return int(GameState.pack.items.get(quest["objective"]["itemId"], 0)) > 0).size())


func field_lit() -> String:
	return str(world.night.lit.size()) if GameState.progression.bells != Bells.NONE else ""


func field_lived() -> String:
	if world.map == null or world.map.id != "town" or world.view == null:
		return ""
	var sets := {"market": 0, "street": 0, "green": 0}
	for piece: Dictionary in world.view.hamlet["pieces"]:
		if piece.has("set"):
			sets[piece["set"]] += 1
	return "%d:market%d,street%d,green%d,worn%d" % [GameState.town_tier(), sets["market"], sets["street"], sets["green"], world.view.worn_paving.size()]


func field_log() -> String:
	var queue: TextBudget = world.messages._log
	var lines: Array = queue.showing.map(func(entry: Dictionary) -> String: return entry["text"])
	# A hint waiting is left out: it comes on real seconds, so CI's slower
	# runners queued the dodge hint behind a line local runs never saw
	# (grudge-back-now, deep-again). `hint=` reports the hints.
	for entry: Dictionary in queue.waiting:
		if not entry.has("hint"):
			lines.append("waiting: " + entry["text"])
	return " / ".join(lines)


func field_logged() -> String:
	return str(world.messages.logged) if not Gains.is_empty(world.fx.floated) else ""


func field_lower() -> String:
	var entry := Depths.floor_of(world.map.id)
	if entry.has("depth"):
		var spawns: Array = Depths.plan(world.map.id)["spawns"]
		var kinds := spawns.map(func(spawn: Dictionary) -> String: return spawn["species"])
		return "%d tier %d %s %s %s" % [entry["depth"], entry["forged"], entry["plan"]["setPiece"], DungeonFloor.entrance_of(int(entry["plan"]["seed"])), ",".join(kinds)]
	var lower := Depths.lower_of(world.map.id)
	if lower.is_empty():
		return ""
	var under := Vector2i(int(lower["under"]["x"]), int(lower["under"]["y"]))
	return String(world.map.portals[under]["mapId"]) if world.map.portals.has(under) else "shut"


func field_mapped() -> String:
	var screen := _map_screen()
	if screen == null:
		return ""
	var roads: Array[String] = screen.painting.mapped()
	return ",".join(roads) if not roads.is_empty() else "none"


func field_maps() -> String:
	var screen := _map_screen()
	return str(screen.painting.sheets.size()) if screen != null else ""


func field_meeting() -> String:
	var met: PackedStringArray = []
	for entry in Hunts.all():
		if GameState.has_seen(BossEntrance.seen_id(entry["id"])):
			var on := world.get_children().any(func(node: Node) -> bool: return node is BossEntrance and (node as BossEntrance).enemy.named["id"] == entry["id"] and not node.is_queued_for_deletion())
			met.append(String(entry["id"]) + (":on" if on else ""))
	return ",".join(met) if flags.has("meeting") else ""


func field_mist() -> String:
	var air: Atmosphere = world.atmosphere
	if air == null or air.mist <= 0.05 or air.mist_cells == 0:
		return ""
	var astray := air.banks_astray()
	return "%.2f over %d%s%s" % [air.mist, air.mist_cells, " still" if air.mist_still else "", " astray %d" % astray if astray > 0 else ""]


func field_morvax() -> String:
	var villager: Npc = harness.villager(Homecoming.MORVAX)
	if villager == null:
		return ""
	return "%s%s" % [villager.cell, " bench" if villager.data.get("bench", false) else ""]


func field_motes() -> String:
	if not flags.has("rankup"):
		return ""
	var screen := harness.ascension()
	var flying := 0
	if screen != null:
		for node in screen.find_children("*", "CPUParticles2D", true, false):
			if (node as CPUParticles2D).emitting:
				flying += 1
	return str(flying)


func field_music() -> String:
	return str(Sound.track) if world.foes.fled > 0 or HarnessFlags.given().has("music") else ""


## Each named foe's level and name as the player reads them (PIX-649).
func field_nameplates() -> String:
	var out: PackedStringArray = []
	for enemy: Enemy in world.get_tree().get_nodes_in_group("mobs"):
		var plate := enemy.drawing.name_plate
		if enemy.dying or plate == null:
			continue
		var tag := enemy.level_tag
		var level := (tag.get_child(0) as Label).text if tag.visible and tag.modulate.a > 0.5 else "-"
		var aside := enemy.drawing.aside
		var where := "over" if aside == Vector2.ZERO else ("under" if aside.x == 0.0 else ("left" if aside.x < 0.0 else "right"))
		if plate.modulate.a <= 0.5:
			where = "faded"
		out.append("%s:%s:%s" % [plate.text, level, where])
	return ",".join(out)


func field_newcomer() -> String:
	return noted("newcomer")


func field_next() -> String:
	if GameState.progression.prologue != Prologue.DONE:
		return ""
	return String(MainQuest.next_step(GameState.progression, GameState.settlement).get("id", ""))


func field_nextline() -> String:
	if world.messages.message_box.modulate.a <= 0.0 and not world.hud.boss_bar.showing():
		return ""
	var box: Control = world.hud.objective_box
	return "shown" if box.visible and box.get_meta("fading_to", 0.0) > 0.0 else "faded"


func field_nextsays() -> String:
	return world.hud.objective_label.text


func field_nightline() -> String:
	if GameState.progression.prologue == Prologue.DONE or world.map.id != "town":
		return ""
	var box: Control = world.hud.objective_box
	return ("shown" if box.visible and box.get_meta("fading_to", 0.0) > 0.0 else "faded") + (" fight" if world.foes.in_fight() else "")


func field_overflow() -> String:
	return noted("overflow")


func field_paced() -> String:
	return noted("paced")


func field_packs() -> String:
	if Bestiary.spawns_on(world.map.id).is_empty():
		return ""
	var packs: PackedStringArray = world.foes.standing_report(world.map.region_at(world.player_cell))
	return ",".join(packs) if not packs.is_empty() else "none"


func field_page() -> String:
	var screen := _map_screen()
	return String(screen.page_id()) if screen != null else ""


func field_patches() -> String:
	if not flags.has("--day"):
		return ""
	var cells: Array = world.view.patches.keys().filter(func(cell: Vector2i) -> bool:
		return Gathering.is_ready(GameState.world, world.view.patches[cell]["id"]))
	cells.sort()
	return ";".join(cells.map(func(cell: Vector2i) -> String: return "%d,%d" % [cell.x, cell.y])) if not cells.is_empty() else "none"


func field_pauseline() -> String:
	for node in world.get_children():
		var pause := node as PauseScreen
		if pause != null and pause.saved_line != null and pause.saved_line.visible:
			return pause.saved_line.text
	return ""


func field_plate() -> String:
	var messages: Messages = world.messages
	if messages.message_box.modulate.a <= 0.0:
		return ""
	return messages.message_tag.text if messages.message_tag.visible else messages.message_label.text


func field_pool() -> String:
	if not flags.has("--walk") or world.view == null or String(world.view.dressing.get("look", "")) != "sea":
		return ""
	return "wet" if (world.view.dressing["water"] as Dictionary).has(world.player_cell) else "dry"


func field_post() -> String:
	if not GameState.posting.is_open():
		return ""
	var counts := "box:%d,bag:%d,sent:%d" % [GameState.posting.in_box().size(), GameState.post.bag.size(), GameState.post.delivered.size()]
	var screen := _map_screen()
	if screen != null:
		counts += ",marked:%d" % screen.painting.post_cells().size()
	return ("standing," + counts) if world.view.post_box != null and is_instance_valid(world.view.post_box) else counts


func field_posthouse() -> String:
	return "standing" if world.view.post_house != null and is_instance_valid(world.view.post_house) else ""


func field_prompt() -> String:
	var prompt: Control = world.interaction.prompt_label
	if prompt == null or not prompt.visible:
		return ""
	var who: Npc = world.interaction.capped
	return "shown over %s" % who.data["id"] if is_instance_valid(who) else "shown"


func field_quill() -> String:
	var quill: Hud.Quill = world.hud.quill
	return "%d/%d%s" % [quill.writes, GameState.saves_made, " slept" if quill.slept else ""]


func field_read() -> String:
	if _letters_page() == null:
		return ""
	return str(Letters.satchel(GameState.progression).filter(func(carried: Dictionary) -> bool: return carried["delivered"]).size())


func field_reading() -> String:
	var shown: Array[CanvasLayer] = []
	_screens_in(world, shown)
	for screen in shown:
		var card: ScrollContainer = null
		for name: String in ["info_scroll", "about", "reader"]:
			if is_instance_valid(screen.get(name)) and screen.get(name) is ScrollContainer:
				card = screen.get(name)
				break
		if card == null or not Layout.runs_long(card):
			continue
		var bar := card.get_v_scroll_bar()
		# The cap of the hands on the game: PgDn, or the pad's R↓ (PIX-487).
		var cap := Controls.shown("{key:page_down}")
		var keyed := screen.find_children("*", "Label", true, false).any(
			func(label: Label) -> bool: return label.text == cap and label.is_visible_in_tree()
		)
		return "%d/%d%s%s" % [card.scroll_vertical, bar.max_value - bar.page, " keyed" if keyed else "", " pad" if keyed and Controls.pad else ""]
	return ""


## The foes in the ring round the hero (Foes.ring_spot), and those it found
## no room for round them, sent onto the hero's own place (PIX-682: the orcs
## waiting their turn at the Ash Fields' tent): where the hero stood as the
## ring was worked out, before a bite's shove that tick.
func field_ring() -> String:
	var spots: Array[Vector2] = []
	for mob: Enemy in world.get_tree().get_nodes_in_group("mobs"):
		var spot: Vector2 = world.foes.ring_spot(mob)
		if spot != Vector2.INF:
			spots.append(spot)
	var on := spots.count(world.foes._ring_hero)
	return "" if spots.is_empty() else "%d%s" % [spots.size(), " onhero%d" % on if on > 0 else ""]


func field_rise() -> String:
	if not flags.has("--rise"):
		return ""
	var rise: RebuildRise = harness.rise()
	return rise.phase if rise != null else ("built" if harness._rise_phase != "none" else "none")


func field_rising() -> String:
	return noted("rising")


func field_rooms() -> String:
	return noted("rooms")


func field_rose() -> String:
	var card := _chapter_card()
	return str(roundi(card.rose)) if card != null else ""


func field_routes() -> String:
	var parts: PackedStringArray = []
	var built := Routes.built(GameState.settlement)
	for place: String in Routes.carried(GameState.post):
		var part := "%s:%d" % [place, Routes.count(GameState.post, place)]
		if Routes.signed(GameState.post, place):
			part += ":signs"
		if place in built:
			part += ":built"
		elif Routes.station_offered(GameState.post, place):
			part += ":offered"
		parts.append(part)
	return ",".join(parts)


## What a villager is saying (PIX-443): the conversation's page, or the
## greeting over a counter, in the run's language.
func field_said() -> String:
	for node in world.get_children():
		var counter := node as ShopScreen
		if counter != null:
			return Text.t(counter.greeting)
		var box := node as DialogueBox
		if box != null:
			return Text.t(box.text.text)
	return ""


func field_saves() -> String:
	return str(world.neighbours.saves) if flags.has("seamless") else ""


func field_scene() -> String:
	for node in world.get_children():
		var scene := node as Cutscene
		if scene != null and not scene.finished:
			return scene.scene_id
	return ""


func field_scorch() -> String:
	var view: MapView = world.view
	if view == null or view.kept == null or not view.has_ground_layers():
		return ""
	var counts := {
		"burnt": view.kept.burnt.size(), "snags": view.snags.size(), "cinders": view.ember_layer.get_used_cells().size(),
		"rails": int(view.workings.get("rails", 0)), "spoil": int(view.workings.get("spoil", 0)), "standing": int(view.workings.get("standing", 0)),
	}
	if counts.values().all(func(n: int) -> bool: return n == 0):
		return ""
	var parts: PackedStringArray = []
	for kind: String in ["burnt", "snags", "cinders", "rails", "spoil", "standing"]:
		parts.append("%s%d" % [kind, counts[kind]])
	return ",".join(parts)


func field_shadows() -> String:
	var view: MapView = world.view
	if view == null or not view.layers.has("shadows"):
		return ""
	var group: CanvasItem = view.layers["shadows"]
	var sun := roundi(DayNight.sun(GameState.world.steps).z * 100.0) if group.visible else 0
	return "standing %d houses %d sun %d" % [view.casters.size(), ShadowsLayer.houses_of(view.buildings["pieces"]).size() if view.layers.has("pieces") else 0, sun]


func field_shortcut() -> String:
	if Depths.number(world.map.id) <= 0:
		return ""
	var door := Depths.shortcut_on(world.map.id)
	if door.is_empty():
		return ""
	return "open" if world.map.portals.has(door["cell"]) else "shut"


func field_signposts() -> String:
	var forks: PackedStringArray = []
	for piece: Dictionary in world.view.routes["pieces"]:
		if piece["kind"] == "signpost":
			forks.append(String(piece["fork"]))
	return ",".join(forks)


func field_skillfx() -> String:
	var fx: SkillFx = world.fx.skills
	return "%s drawn %d" % [",".join(fx.asked), fx.drawn] if not fx.asked.is_empty() else ""


func field_skillrow() -> String:
	var dock: HudDock = world.hud.dock
	if dock == null:
		return ""
	var alpha := dock.skills_row.modulate.a
	return "shown" if alpha >= 1.0 else "resting" if alpha <= 0.0 else "fading"


func field_slow() -> String:
	# As the walk last found the load (PIX-679).
	return str(Skills.OVERLOADED_PACE) if world.player.overloaded else ""


func field_soundtrack() -> String:
	return "%s %s" % [Sound.soundtrack, Sound.report()["music"]] if flags.has("music") else ""


func field_speaker() -> String:
	for node in world.get_children():
		var box := node as DialogueBox
		if box != null:
			return String(box.npc.get("id", ""))
	return ""


func field_stair() -> String:
	return world.delve.stair()


func field_stamps() -> String:
	if not GameState.posting.is_open() or GameState.post.stamps.is_empty():
		return ""
	var out: Array[String] = []
	for page: Dictionary in Post.book():
		if GameState.post.stamps.has(page["place"]):
			out.append(String(page["place"]))
	return ",".join(out)


func field_standoff() -> String:
	if not flags.has("--walk"):
		return ""
	var nearest := Vector2.INF
	for villager: Node2D in harness.get_tree().get_nodes_in_group("npcs"):
		var off: Vector2 = (world.player.position - villager.position).abs()
		if not villager.away and off.length() < nearest.length():
			nearest = off
	return "%d,%d" % [roundi(nearest.x), roundi(nearest.y)] if nearest.length() <= 2.0 * world.TILE else ""


func field_status() -> String:
	for node in world.get_children():
		var hall := node as TownHallScreen
		if hall != null:
			return hall.status.text
	return ""


func field_stood() -> String:
	return str(world.foes.stood) if world.foes.stood > 0 else ""


func field_story() -> String:
	var screen := _map_screen()
	if screen == null:
		return ""
	var story: Vector2i = screen.painting.story_cell()
	return "%d,%d" % [story.x, story.y] if story != Bearing.NOWHERE else ""


func field_street() -> String:
	var view: MapView = world.view
	if view == null or not view.has_ground_layers():
		return ""
	var cell: Vector2i = world.player_cell
	if view.streets.has(cell):
		return view.streets[cell]
	return "worn" if world.map.tile_at(cell) == RoadShape.ROAD else ""


func field_tab() -> String:
	var shown: Array[CanvasLayer] = []
	_screens_in(world, shown)
	for layer in shown:
		var options := layer as OptionsScreen
		if options != null:
			return str(OptionsScreen.TABS[options.tab]).to_lower() + ("" if options.on_tabs else " row %s" % options.rows[options.selected]["label"])
	return noted("tab")


func field_tags() -> String:
	return str(world.foes.most_tags) if world.foes.kills > 0 else ""


func field_tally() -> String:
	var marks: Variant = world.view.tally_marks
	return "fresh:%d" % marks.fresh if marks != null and is_instance_valid(marks) else ""


func field_tells() -> String:
	var out: PackedStringArray = []
	for enemy: Enemy in world.get_tree().get_nodes_in_group("mobs"):
		var mark := enemy.drawing.trick_mark
		if enemy.dying or not is_instance_valid(mark):
			continue
		var ink := Rect2(Ink.used(mark.sprite_frames.get_frame_texture(mark.animation, 0)))
		ink.position += mark.global_position
		var body := enemy.drawing.figure()
		var said := "%s:%s" % [enemy.trick.state, "faded" if mark.self_modulate.a == 0.0 else "left" if ink.end.x <= body.position.x else "right" if ink.position.x >= body.end.x else "head"]
		if world.foes.tags_shown.any(func(tag: Rect2) -> bool: return tag.intersects(ink)):
			said += "+tag"
		if Foes.hero_under(ink, world.player.global_position):
			said += "+hero"
		out.append(said)
	return ",".join(out)


func field_titlebeat() -> String:
	if not flags.has("--title-at"):
		return ""
	for child in world.get_children():
		var title := child as TitleScreen
		if title != null:
			return title.beat()
	return ""


func field_titleline() -> String:
	for child in world.get_children():
		var title := child as TitleScreen
		if title != null:
			return title.said
	return ""


func field_titlescene() -> String:
	for child in world.get_children():
		var title := child as TitleScreen
		if title != null:
			var turn := title.picture.between()
			var hour := lerpf(turn.x, turn.y, turn.z)
			return "%s %.2f lamps %d/%d" % [TitlePicture.HOURS[roundi(hour)], hour, title.picture.lit(), title.picture.places["lamps"].size()]
	return ""


func field_toast() -> String:
	var messages: Messages = world.messages
	var hud: Hud = world.hud
	var chips: Array = messages.log_box.get_children().filter(func(chip: Node) -> bool: return not chip.is_queued_for_deletion())
	if chips.is_empty():
		return ""
	# Put away while a conversation or screen holds the world (PIX-484).
	if not messages.log_box.visible:
		return "hidden"
	var wrong: PackedStringArray = []
	var lines := 0
	for chip: Control in chips:
		var rect := chip.get_global_rect()
		lines += (chip.get_child(0) as Label).get_line_count()
		if not Rect2(0, 0, 1280, 720).encloses(rect):
			wrong.append("off")
		if hud.objective_box.modulate.a > 0.0 and rect.intersects(hud.objective_box.get_global_rect()):
			wrong.append("tracker")
		if rect.end.y > hud.dock.corner_top():
			wrong.append("dock")
	if messages.message_box.modulate.a > 0.0:
		wrong.append("plate")
	if hud.arrow != null and hud.arrow.get_index() > messages.log_box.get_index():
		wrong.append("arrow")
	return "%d box, %d line, %s" % [chips.size(), lines, "fits" if wrong.is_empty() else ",".join(wrong)]


func field_tone() -> String:
	if world.view == null or not PunyTerrain.is_outdoor(world.map.grid) or world.view.kept == null:
		return ""
	return PunyTerrain.tone_at(world.view.kept.tint_image, world.player_cell)


func field_top() -> String:
	var shown: Array[CanvasLayer] = []
	_screens_in(world, shown)
	if shown.size() < 2:
		return ""
	var most := -1000
	for layer in shown:
		most = maxi(most, layer.layer)
	var names: PackedStringArray = []
	for layer in shown:
		if layer.layer == most:
			names.append(layer.get_script().resource_path.get_file().get_basename())
	return "=".join(names)


## Every screen shown under `node`, those opened over another screen included.
func _screens_in(node: Node, out: Array[CanvasLayer]) -> void:
	for child in node.get_children():
		var layer := child as CanvasLayer
		if layer != null and layer.get_script() != null and layer.visible and String(layer.get_script().resource_path).ends_with("_screen.gd"):
			out.append(layer)
		_screens_in(child, out)


func field_torches() -> String:
	if world.view == null or world.map.style != "cave":
		return ""
	var torches: Array[Vector2i] = world.view.wall_torches
	var loose := torches.filter(func(cell: Vector2i) -> bool: return not PunyDungeon.on_face(world.map.grid, cell)).size()
	return str(torches.size()) + (" %d loose" % loose if loose > 0 else "")


func field_tour() -> String:
	for node in world.get_children():
		var tour := node as RevealScreen
		if tour != null:
			return tour.caption.text
	return ""


func field_tracked() -> String:
	var tracked := GameState.progression.tracked
	if not screens().has("journal_screen") and tracked == "":
		return ""
	return tracked if tracked != "" else "none"


func field_tricks() -> String:
	var shown: Dictionary = world.foes.tricks_shown
	var kinds := shown.keys()
	kinds.sort()
	return ",".join(kinds.map(func(kind: String) -> String: return "%s:%d" % [kind, shown[kind]]))


func field_turns() -> String:
	return noted("turns")


func field_verdict() -> String:
	var pack: InventoryScreen = null
	for node in world.get_children():
		if node is InventoryScreen:
			pack = node
	if pack == null:
		return ""
	# Every row's, not only those the page has room for.
	var marks := pack.rows.filter(func(row: Dictionary) -> bool: return row.has("piece")).map(func(row: Dictionary) -> String: return pack.verdict_mark(row))
	var said: PackedStringArray = []
	for verdict: String in ["better", "mixed", "same", "worse"]:
		var count := marks.count(verdict)
		if count > 0:
			said.append("%s %d" % [verdict, count])
	return " ".join(said)


func field_waiting() -> String:
	var hero := world.player
	if hero == null:
		return ""
	var on := {"swing": hero.attack_ready, "roll": hero.dodge_ready, "skill": hero.skill_ready, "drink": hero.drink_wait() <= 0.0}
	return ",".join(on.keys().filter(func(what: String) -> bool: return not on[what]))


func field_water() -> String:
	if world.view == null or world.view.kept == null:
		return ""
	return PunyTerrain.water_near(world.view.kept.water_image, world.player_cell, 6)


func field_wayout() -> String:
	if Depths.shortcut_on(world.map.id).is_empty():
		return ""
	var cells: PackedStringArray = []
	for cell: Vector2i in Depths.exits(world.map):
		cells.append(str(cell))
	return ";".join(cells) if not cells.is_empty() else "none"


func field_waystations() -> String:
	var view: MapView = world.view
	var parts: PackedStringArray = []
	for place: String in view.waystations:
		var ember: Variant = view.ember_lamps.get(place)
		var lit: bool = ember != null and is_instance_valid(ember) and (ember as Node2D).visible
		parts.append("%s:%s" % [place, "lit" if lit else "cold"])
	return ",".join(parts)


func field_works() -> String:
	for node in world.get_children():
		var hall := node as TownHallScreen
		if hall != null:
			var offered: PackedStringArray = []
			for row: Dictionary in hall.rows:
				# The townsfolk's wishes are wishes= (PIX-642).
				var work := Town.work(String(row.get("project", "")))
				if not work.is_empty() and not work.has("wish"):
					offered.append(String(row["project"]))
			return ",".join(offered) if not offered.is_empty() else "none"
	return ""


func field_yards() -> String:
	if world.map == null or world.map.id != "town" or world.view == null or world.view.hamlet["pieces"].is_empty():
		return ""
	return "%d:%s" % [GameState.town_tier(), _counted(world.view.hamlet["pieces"])]
