class_name CodexScreen
extends BookPage
## areas: screen
## The bestiary, a spread of the courier's book: on the left the chosen
## beast drawn from life in its country, its name on the luggage tag, its
## numbers where it was met, its trick on a pinned slip with the pen's thread
## to the part it speaks of, those of its kind who have a name, and a tally
## of the felled; on the right every kind as a stamp on its family's sheet
## (the met in colour, the rest pencil and « ? ») under the family's wax seal,
## and a card with what the chosen one's family has taught (its Slayer title,
## its bonus, what the next tier asks).
## An arrow goes to the stamp that lies that way, B or Esc closes. The world
## holds still. The layers, places and boxes are tools/codex_art.py's
## (codex.json), the big beasts tools/beasts/'s.

## How long the pen takes round a stamp, a beast to land, the thread to run
## out to it, a step of the courier's, a third of a seal to be poured.
const RING_S := 0.16
const LAND_S := 0.16
const TOLD_S := 0.2
const STEP_S := 0.12
const WAX_S := 0.08
## How far up a beast lands from, and how far back the courier runs from, in
## the art's pixels.
const DROP := 12
const RUN := 36
## Where a drawing bends as it breathes, down from its head.
const WAIST := 0.6
## The pencil a kind not met is drawn with, on its stamp and in the large,
## and the shade a drawing throws on the page.
const PENCIL_PALE := Color("c9b288")
const PENCIL := Color("84683f")
const PAPER := Color("f6ebc8")
const THROWN := Color(0.353, 0.227, 0.11, 0.353)
## A line's step under the last, for a type of one pixel, at the least.
const LEAD := 1.095
## Fafnyr, whom nobody slew.
const FREED := "dragon"

## What the courier saw here last, while the game runs: the {hero} it was, the
## kind {chosen}, those {met}, and how far each family's seal was {poured}.
static var _last := {}
## The kinds whose sheets have been cut since the game started.
static var _cut := {}

var marks: Dictionary
## Every kind's stamp, by its middle in the art's pixels, in the bestiary's order.
var places: Dictionary[String, Vector2] = {}
var selected := ""
## The left page, drawn again for each one chosen.
var beast: Control
## The families' names, each red while one of its kinds is chosen, and seals.
var names: Dictionary[String, Label] = {}
var seals: Dictionary[String, TextureRect] = {}
## The chosen one's family, on the card.
var lesson: Control
## The met kinds' stamps, and the pencilled places of the others.
var stamps: Dictionary[String, Control] = {}
var sketches: Dictionary[String, Control] = {}
var ring: TextureRect
var _moving: Tween


func _open() -> void:
	closing_actions = [&"codex"]
	marks = Book.marks("codex")
	var known := Bestiary.monster_ids().filter(is_met)
	if _last.get("hero", 0) != GameState.hero.get_instance_id():
		# The game's first look at a full album finds it as it was left; one
		# with a stamp or three to its name sees them stuck.
		_last = {"hero": GameState.hero.get_instance_id(), "chosen": "", "met": known if known.size() > 3 else [], "poured": {}}
	open_book("Codex", [0, 0, 0, 0])
	var title := book.get_node("title") as Label
	_set_in(title, Text.t("Codex"), _box("title"), true)
	beast = _layer("beast")
	var seen := _box("seen")
	if not GameState.settings.large_text:
		# Beside the title, however long it runs.
		seen["at"] = [maxf(seen["at"][0], title.position.x / Book.PX + Book.wide(Text.t("Codex"), int(_box("title")["size"]), true) / Book.PX + 6.0), seen["at"][1]]
	_say(book, "%d/%d" % [known.size(), Bestiary.monster_ids().size()], seen, UiStyle.FADED)
	_album()
	book.add_child(Book.piece("codex/card"))
	lesson = _layer("lesson")
	book.add_child(Book.piece("fold"))
	for kind in places:
		_press_room(kind)
	var fresh: Array = known.filter(func(kind: String) -> bool: return kind not in _last["met"])
	selected = _last["chosen"]
	if not fresh.is_empty():
		selected = fresh[0]
	elif selected == "":
		selected = known[0] if not known.is_empty() else places.keys()[0]
	_show()
	_arrive(RISE_S)
	_stick(fresh)
	_pour()
	_last["met"] = known
	say_keys("Arrows  choose      {key:codex} / Esc  close")


## A layer of the spread, everything of it in the page's own pixels.
func _layer(called: String) -> Control:
	var sheet := Control.new()
	sheet.name = called
	sheet.size = Touch.DESIGN
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book.add_child(sheet)
	return sheet


func _press_room(kind: String) -> void:
	var press := Control.new()
	var size: Array = marks["stamps"]["size"]
	press.size = Vector2(size[0] + 1, size[1] + 1) * Book.PX
	press.position = Book.at([places[kind].x, places[kind].y]) - press.size / 2.0
	press.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	press.gui_input.connect(func(event: InputEvent) -> void:
		var click := event as InputEventMouseButton
		if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
			get_viewport().set_input_as_handled()
			choose(kind)
	)
	book.add_child(press)


# ---- what is known --------------------------------------------------------------------

## Met by its kind, not its family (PIX-188); a save from before that keeps
## the family's word for it.
static func is_met(kind: String) -> bool:
	var met := GameState.progression.met
	return int(met.get(kind, 0)) > 0 if not met.is_empty() else kills_of(Bestiary.family_of(kind)) > 0


static func kills_of(family: String) -> int:
	var mastery: Variant = GameState.hero.mastery
	return int((mastery as Dictionary).get(family, 0)) if mastery is Dictionary else 0


## How far a family's seal is poured: three steps of wax a Slayer tier, gold
## once the last is earned.
static func poured(kills: int) -> int:
	var below := 0
	var step := 0
	for tier: Dictionary in Bestiary.mastery_tiers():
		var asks := int(tier["kills"])
		if kills < asks:
			return step + (kills - below) * 3 / (asks - below)
		below = asks
		step += 3
	return step


## A kind's numbers where it was met: a floor's slime as strong as the floor
## made it; its XP what a kill pays this hero now (PIX-494). Where no pack of
## a kind roams, those of the one with a name that was met (Rimefang).
static func numbers_of(kind: String) -> Dictionary:
	var monster := Bestiary.monster(kind)
	var own := int(monster["level"])
	var level := maxi(own, int(GameState.progression.met.get(kind, 0)))
	for named in Hunts.all():
		if named["monsterId"] == kind and int(named["level"]) == level and Bestiary.home_of(kind).is_empty():
			var foe := Hunts.fighter(named["id"])
			return {"level": level, "health": foe["maxHp"], "damage": foe["attack"], "defence": foe["defense"], "xp": Bestiary.xp_for(foe, GameState.hero.level)}
	var seen := Bestiary.lifted(monster, level - own) if level > own else monster
	return {
		"level": level, "health": roundi(float(seen["maxHp"]) * Bestiary.health_scale(level)), "damage": int(seen["attack"]),
		"defence": int(seen["defense"]), "xp": Bestiary.xp_shown(kind, seen, GameState.hero.level),
	}


## The country a kind is drawn in: its home's, or the lair's of one no pack
## of roams (a boss).
func country_of(kind: String) -> String:
	var home := Bestiary.home_of(kind)
	return marks["countries"][home["region"]] if not home.is_empty() else marks["lairs"].get(kind, "unknown")


# ---- words ----------------------------------------------------------------------------

## The box of words `called`, Large reading text's own where it has one.
func _box(called: String) -> Dictionary:
	return _in_large(called, marks[called]).duplicate()


## `box`, or what Large reading text has in its place under `called`.
func _in_large(called: String, box: Dictionary) -> Dictionary:
	return box.merged(marks["large"][called], true) if GameState.settings.large_text and marks["large"].has(called) else box


## `text` written on `on` in the box `mark` ({"at", "wide", "size", "align",
## "rows", "step"}).
func _say(on: Control, text: String, mark: Dictionary, color: Color, bold := false) -> Label:
	var label := Book.ink(text, UiStyle.TEXT, color, bold)
	on.add_child(label)
	return _set_in(label, text, mark, bold)


## `label` in the first of its box's types that keeps `text` to its rows,
## the middle of its first line's small letters on the mark.
func _set_in(label: Label, text: String, mark: Dictionary, bold := false) -> Label:
	var room := float(mark["wide"]) * Book.PX
	var px := type_for(text, mark, bold)
	Book.sized(label, px, bold)
	# The line as it is drawn: the face's own height counts the arrows' face.
	var line := TextLine.new()
	line.add_string(text, label.get_theme_font("font"), px)
	var step := step_of(mark, px)
	label.add_theme_constant_override("line_spacing", roundi(step - line.get_size().y))
	if int(mark["rows"]) > 1:
		Layout.wrapped(label, room)
	elif Book.wide(text, px, bold) > room:
		Layout.ellipsis(label)
	label.horizontal_alignment = {"left": HORIZONTAL_ALIGNMENT_LEFT, "center": HORIZONTAL_ALIGNMENT_CENTER, "right": HORIZONTAL_ALIGNMENT_RIGHT}[mark["align"]]
	label.position = Vector2(
		float(mark["at"][0]) * Book.PX - room * {"left": 0.0, "center": 0.5, "right": 1.0}[mark["align"]],
		float(mark["at"][1]) * Book.PX + px * 0.25 - line.get_line_ascent()).round()
	label.size = Vector2(room, Book.rows(text, room, px, bold) * step)
	return label


static func step_of(mark: Dictionary, px: int) -> float:
	return maxf(float(mark["step"]) * Book.PX, px * LEAD)


## The first type of a box that keeps `text` to its rows, no word wider than it.
static func type_for(text: String, mark: Dictionary, bold := false) -> int:
	var sizes: Array = mark["size"] if mark["size"] is Array else [mark["size"]]
	var room := float(mark["wide"]) * Book.PX
	var words := text.replace("\n", " ").replace("-", "- ").split(" ", false)
	for px: int in sizes:
		if (words.is_empty() or Book.widest(words, px, bold) <= room) and Book.rows(text, room, px, bold) <= int(mark["rows"]):
			return px
	return int(sizes[-1])


# ---- the album ------------------------------------------------------------------------

## Every family's sheet: its seal, its name, how far it is, and its kinds,
## the met stamps over the pencilled places.
func _album() -> void:
	var step: Array = marks["stamps"]["step"]
	var families := {}
	for kind: String in Bestiary.monster_ids():
		families.get_or_add(Bestiary.family_of(kind), []).append(kind)
	for family: String in marks["families"]:
		var spot: Dictionary = marks["families"][family]
		var kin: Array = families[family]
		# Past its full rows a sheet takes a column more, its stamps overlapping.
		var columns := maxi(int(spot["columns"]), ceili(kin.size() / float(spot["rows"])))
		var across := minf(step[0], (float(spot["room"]) - step[0]) / (columns - 1))
		for i in kin.size():
			places[kin[i]] = Vector2(roundi(spot["at"][0] + i % columns * across), spot["at"][1] + i / columns * step[1])
		names[family] = _say(book, Bestiary.family_names()[family], _in_family(spot["name"], "family"), UiStyle.INK, true)
		var kills := kills_of(family)
		var tier := Bestiary.mastery_tier(GameState.hero.mastery, family)
		var tiers := Bestiary.mastery_tiers()
		_say(book, str(kills) if tier == tiers.size() else "%d/%d" % [kills, tiers[tier]["kills"]], _in_family(spot["count"], "count"), UiStyle.FADED)
	for kind in places:
		if not is_met(kind) or kind not in _last["met"]:
			sketches[kind] = _spot(kind, ["stamp_unmet", "query"])
	for kind in places:
		if is_met(kind):
			stamps[kind] = _spot(kind, ["stamp_" + Bestiary.family_of(kind)])
	_sprites()
	ring = _frame("codex/chosen", 3, [0, 0])
	book.add_child(ring)
	for family: String in marks["families"]:
		seals[family] = _frame("codex/seal_" + family, poured(kills_of(family)), marks["families"][family]["seal"])
		book.add_child(seals[family])


## A family's box of words, in Large reading text's types, then its own for
## a name that holds in none of them.
func _in_family(box: Dictionary, called: String) -> Dictionary:
	if not GameState.settings.large_text:
		return box
	var sizes: Variant = marks["large"][called]
	return box.merged({"size": sizes + box["size"] if sizes is Array else sizes}, true)


## Frame `index` of a layer whose frames lie side by side, stamped on `mark`.
func _frame(layer: String, index: int, mark: Array) -> TextureRect:
	var strip: Array = Book.doc()["strips"][layer + ".png"]
	var cut := AtlasTexture.new()
	cut.atlas = Book.texture(layer)
	cut.region = Rect2(strip[0] * index, 0, strip[0], strip[1])
	var piece := Book.stamp(layer, mark)
	piece.texture = cut
	piece.size = cut.region.size * Book.PX
	return piece


static func _turn(piece: TextureRect, index: int) -> void:
	var cut := piece.texture as AtlasTexture
	cut.region.position.x = cut.region.size.x * index


## A kind's place in the album, by its middle, `layers` stamped on it.
func _spot(kind: String, layers: Array) -> Control:
	var spot := Control.new()
	spot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spot.position = places[kind] * Book.PX
	for layer: String in layers:
		spot.add_child(Book.stamp("codex/" + layer, [0, 0]))
	book.add_child(spot)
	return spot


## Each kind's sprite on its stamp, or its outline in pencil under the « ? »,
## four sheets a frame while the book first rises: thirty cut at once held
## it for 40 ms.
func _sprites() -> void:
	var pale := _pencil(PENCIL_PALE, Color(PAPER, 0.0), Color(PAPER, 0.0))
	var fresh := 0
	for kind in places:
		if not _cut.has(kind):
			_cut[kind] = true
			fresh += 1
			if fresh % 4 == 0 and not GameState.settings.reduce_motion:
				await get_tree().process_frame
		if stamps.has(kind):
			var sprite := _little(kind)
			stamps[kind].add_child(sprite)
		if sketches.has(kind):
			var outline := _little(kind)
			outline.material = pale
			sketches[kind].add_child(outline)
			sketches[kind].move_child(outline, 1)


## The game's own sprite as it stands on its stamp, from the stamp's middle,
## a pixel of it one of the art's: of one bigger than the pane, its face
## (round its eyes where they shine: a mammoth's back stands over its head).
func _little(kind: String) -> TextureRect:
	var spec := Figures.monster(kind)
	var frames := Figures.frames(spec)
	var idle := Figures.pick(frames, "idle", "down")
	var frame := frames.get_frame_texture(idle, 0) as AtlasTexture
	var drawn := Ink.used(frame)
	var pane := Vector2i(marks["stamps"]["pane"][0], marks["stamps"]["pane"][1])
	var size := drawn.size.min(pane)
	var art := AtlasTexture.new()
	art.atlas = frame.atlas
	var shining := FigureArt.lit(spec)
	var has_eyes := shining != null and shining.has_animation(idle)
	var face := Vector2i(Ink.head(shining if has_eyes else frames, idle).get_center() + frame.get_size() / 2.0)
	art.region = Rect2(frame.region.position + Vector2((face - size / 2).clamp(drawn.position, drawn.end - size)), size)
	return Book.drawn(art, Vector2((pane.x - size.x) / 2 - pane.x / 2, int(marks["stamps"]["foot"]) - size.y))


static func _pencil(line: Color, stroke: Color, paper: Color) -> ShaderMaterial:
	var pencil := ShaderMaterial.new()
	pencil.shader = preload("res://shaders/book_pencil.gdshader")
	pencil.set_shader_parameter("line", line)
	pencil.set_shader_parameter("stroke", stroke)
	pencil.set_shader_parameter("paper", paper)
	return pencil


# ---- the chosen one -------------------------------------------------------------------

func choose(kind: String) -> void:
	if kind == selected:
		return
	selected = kind
	Sound.play("ui_tick")
	_show()
	_arrive(0.0)


## The spread as the chosen one asks: its page, its family's card, the ring.
func _show() -> void:
	_last["chosen"] = selected
	if _moving != null:
		_moving.kill()
	var family := Bestiary.family_of(selected)
	for each in names:
		names[each].add_theme_color_override("font_color", UiStyle.LAMP if each == family else UiStyle.INK)
	ring.position = (places[selected] - Vector2(Book.doc()["stamps"]["codex/chosen.png"][0], Book.doc()["stamps"]["codex/chosen.png"][1])) * Book.PX
	Layout.clear(beast)
	beast.set_meta("chosen", true)  # What play.py's `focus` reads.
	_country()
	if is_met(selected):
		_portrait()
	else:
		_guess()
	_teach(family)


## A part of the left page that moves as one.
func _part(called: String) -> Control:
	var part := Control.new()
	part.name = called
	part.mouse_filter = Control.MOUSE_FILTER_IGNORE
	beast.add_child(part)
	return part


## Where it lives, painted behind it, stamped and said: two places at the
## most (PIX-456), a line each where they don't hold in one; a boss not met
## keeps its secret, and one met is at home already.
func _country() -> void:
	var met := is_met(selected)
	var found := Bestiary.where_found(selected).slice(0, 2)
	var country := country_of(selected)
	beast.add_child(Book.piece("codex/habitat_" + (country if met else "unknown")))
	beast.add_child(Book.stamp("codex/postmark_" + (country if met or not found.is_empty() else "unknown"), marks["postmark"]))
	# A place's name whole at its hyphens, as on the map.
	var said := Text.t("Roams %s.") % ", ".join(found).replace("-", "\u2011") if not found.is_empty() else "" if met else "???"
	if said == "":
		return
	var mark := _box("roams")
	var room := float(mark["wide"]) * Book.PX
	# The type that takes the fewest lines, the largest of those.
	var sizes: Array = mark["size"]
	var px: int = sizes[0]
	for size: int in sizes:
		if Book.rows(said, room, size) < Book.rows(said, room, px):
			px = size
	var halves := said.split(", ")
	if halves.size() == 2 and Book.rows(said, room, px) > 1 and maxf(Book.wide(halves[0] + ",", px), Book.wide(halves[1], px)) <= room:
		said = ",\n".join(halves)
	mark["size"] = px
	mark["at"] = [mark["at"][0], mark["at"][1] - (Book.rows(said, room, px) - 1) * step_of(mark, px) / Book.PX / 2.0]
	_say(beast, said, mark, UiStyle.FADED)


## One met: drawn from life, with all that is known of it.
func _portrait() -> void:
	var art := Book.texture("beasts/" + selected)
	var corner := _stands(art)
	var alone := art.get_width() > int(marks["beast"]["most"][0])
	var drawing := _part("drawing")
	var shade := Book.drawn(art, corner + Vector2(2, 1))
	shade.material = _pencil(THROWN, THROWN, THROWN)
	drawing.add_child(shade)
	# In two at the waist, the lower half a row taller than what shows of it,
	# so that the upper may rise a pixel: it breathes.
	var waist := roundi(art.get_height() * WAIST)
	for half: Rect2 in [Rect2(0, waist - 1, art.get_width(), art.get_height() - waist + 1), Rect2(0, 0, art.get_width(), waist)]:
		var cut := AtlasTexture.new()
		cut.atlas = art
		cut.region = half
		drawing.add_child(Book.drawn(cut, corner + half.position))
	beast.add_child(_frame("codex/runner", 0, marks["runner"]["alone" if alone else "at"]))
	beast.get_child(-1).name = "runner"
	var foot := _note()
	_wanted(foot)
	beast.add_child(Book.piece("codex/tag"))
	_say(beast, Bestiary.monster(selected)["name"], _box("name"), UiStyle.INK, true)
	var numbers := numbers_of(selected)
	_say(beast, "%s · %s" % [Bestiary.family_names()[Bestiary.family_of(selected)], Text.t("Lv %d") % numbers["level"]], _box("kind"), UiStyle.FADED)
	beast.add_child(Book.piece("codex/ruled"))
	var mark := _box("numbers")
	var said := [[Text.t("Health"), "health"], [Text.t("Damage"), "damage"], [Text.t("Defence"), "defence"], [Text.t("XP"), "xp"]]
	for i in said.size():
		beast.add_child(_frame("codex/number_signs", i, mark["signs"][i]))
		var column := {"at": [mark["columns"][i], mark["label"]], "wide": mark["wide"], "size": mark["sizes"][0], "align": "left", "rows": 1, "step": 0}
		_say(beast, said[i][0], column, UiStyle.FADED)
		column.merge({"at": [mark["columns"][i], mark["value"]], "size": mark["sizes"][1]}, true)
		_say(beast, str(numbers[said[i][1]]), column, UiStyle.INK, true)
	_tally()


## The top left corner of a drawing that stands in the middle of its country,
## or alone, wider than leaves a note room beside it.
func _stands(art: Texture2D) -> Vector2:
	var foot: Array = marks["beast"]["foot" if art.get_width() <= int(marks["beast"]["most"][0]) else "alone"]
	return Vector2(roundi(foot[0] - art.get_width() / 2.0), foot[1] - art.get_height())


## One not met: its tracks, its shape in pencil, a tag with no name yet.
func _guess() -> void:
	beast.add_child(Book.piece("codex/tracks_" + Bestiary.family_of(selected)))
	var art := Book.texture("beasts/" + selected)
	var corner := _stands(art)
	var sketch := Book.drawn(art, corner)
	sketch.material = _pencil(PENCIL, PENCIL_PALE, PAPER)
	beast.add_child(sketch)
	beast.add_child(Book.stamp("codex/great_query", [roundi(corner.x + art.get_width() / 2.0), roundi(corner.y + art.get_height() * 0.5)]))
	_note()
	for layer: String in ["tag", "nameless", "mug"]:
		beast.add_child(Book.piece("codex/" + layer))


## The slip pinned beside it: its trick (Tricks) once the hero has seen it
## (PIX-489), and the thread to the part it speaks of; that there is one,
## until then. Where the slip ends, down the page.
func _note() -> float:
	var met := is_met(selected)
	var trick := Tricks.says(selected)
	var told := met and trick != "" and selected in GameState.progression.tricks
	var says := trick if told else Text.t("It has a trick.\nFind out the hard way.") if met and trick != "" else "" if met else Text.t("Not met yet.\nBring a pencil.")
	if says == "":
		return 0.0
	if told:
		var thread := _part("thread")
		var line := Book.piece("codex/told_" + selected)
		thread.clip_contents = true
		thread.position = line.position
		thread.size = line.size
		line.position = Vector2.ZERO
		thread.add_child(line)
	var note := _part("note")
	var mark := _in_large("note", marks["note"]["words"]).duplicate()
	mark["size"] = type_for(says, mark)
	var rows := Book.rows(says, float(mark["wide"]) * Book.PX, mark["size"])
	var slip: Array = marks["note"]["slip"]
	var tall := minf(roundi(mark["at"][1] - slip[1] + (rows - 1) * step_of(mark, mark["size"]) / Book.PX + 5.5), slip[3])
	var paper := Book.piece("codex/slip")
	var cut := AtlasTexture.new()
	cut.atlas = paper.texture
	cut.region = Rect2(0, 0, paper.texture.get_width(), tall)
	paper.texture = cut
	paper.size.y = tall * Book.PX
	note.add_child(paper)
	note.add_child(Book.stamp("codex/slip_foot", [slip[0], slip[1] + tall]))
	note.add_child(Book.stamp("codex/pin", marks["note"]["pin"]))
	_say(note, says, mark, UiStyle.INK if told else UiStyle.FADED)
	return slip[1] + tall + 6.0


## Those of its kind who have a name, once the board or a tale has said it
## (Hunts): wanted, or crossed out, under a slip that ends at `foot`.
func _wanted(foot: float) -> void:
	var board := GameState.questing.board_floors()
	var at := Vector2(marks["wanted"]["at"][0], maxf(marks["wanted"]["at"][1], foot))
	var words := _in_large("wanted", marks["wanted"]["words"])
	for named: Dictionary in Hunts.all():
		var stands := Hunts.status(named, board, GameState.progression.hunted)
		if named["monsterId"] != selected or stands == "":
			continue
		beast.add_child(Book.stamp("codex/wanted" if stands == "wanted" else "codex/wanted_down", [at.x, at.y]))
		var mark := words.duplicate()
		mark["size"] = type_for(named["name"], mark, true)
		var rows := Book.rows(named["name"], float(mark["wide"]) * Book.PX, mark["size"], true)
		mark["at"] = [mark["at"][0], at.y + 8.4 - (rows - 1) * step_of(mark, mark["size"]) / Book.PX / 2.0]
		_say(beast, named["name"], mark, UiStyle.INK if stands == "wanted" else UiStyle.FADED, true)
		at.y += float(marks["wanted"]["step"])


## How many of it are down, by fives, as far as the page goes. Fafnyr has
## his own word on it; a kind met before they were counted has none.
func _tally() -> void:
	var mark := _in_large("felled", marks["felled"]["words"]).duplicate()
	if selected == FREED:
		mark["wide"] = marks["felled"]["end"] - mark["at"][0]
		_say(beast, Text.t("\"Freed, not slain. Do write that down.\""), mark, UiStyle.INK, true)
		return
	var felled := int(GameState.progression.felled.get(selected, 0))
	if felled == 0:
		return
	var said := Text.t("%d slain") % felled
	_say(beast, said, mark, UiStyle.INK, true)
	var from := maxf(marks["felled"]["tally"][0], roundf(mark["at"][0] + Book.wide(said, type_for(said, mark, true), true) / Book.PX + 6.0))
	var step := int(marks["felled"]["step"])
	var shown := mini(felled, 5 * floori((marks["felled"]["end"] - from) / step))
	for i in ceili(shown / 5.0):
		beast.add_child(_frame("codex/tally", mini(5, shown - i * 5) - 1, [from + i * step, marks["felled"]["tally"][1]]))


## The card: what the family has taught. Its Slayer title and the bonus once
## a tier is earned (PIX-657), and what the next one asks (PIX-456: the
## first says what the bonus is).
func _teach(family: String) -> void:
	Layout.clear(lesson)
	var kills := kills_of(family)
	var tiers := Bestiary.mastery_tiers()
	var tier := Bestiary.mastery_tier(GameState.hero.mastery, family)
	var title: String = Bestiary.family_names()[family]
	if tier > 0:
		title = Bestiary.slayer(family, tier)
		title = title.left(title.rfind(" ")) + "\u00a0" + title.get_slice(" ", title.get_slice_count(" ") - 1)
	var lines: Array[Array] = [[title, UiStyle.INK, true], [Text.t("%d slain") % kills if kills > 0 else Text.t("Every kill teaches. Families over faces."), UiStyle.FADED, false]]
	if tier > 0:
		lines.append([(Text.t("+%d%% damage against them. ") % roundi(float(tiers[tier - 1]["bonus"]) * 100)).strip_edges(), UiStyle.GAIN, true])
	if tier < tiers.size():
		var more := Text.t("%d more for +%d%%.") if tier > 0 else Text.t("%d more for +%d%% damage against them.")
		lines.append([more % [int(tiers[tier]["kills"]) - kills, roundi(float(tiers[tier]["bonus"]) * 100)], UiStyle.INK, false])
	else:
		lines.append([Text.t("Nothing left to teach you."), UiStyle.FADED, false])
	var mark := _in_large("card", marks["card"]["words"])
	if _card_rows(lines, mark) > int(mark["rows"]):
		# Too long beside the crest: the words take its room.
		mark = marks["large"]["card"].merged({"size": mark["size"]}, true)
	elif not GameState.settings.large_text:
		lesson.add_child(_frame("codex/crest_" + family, poured(kills), marks["card"]["seal"]))
	var step := float(mark["step"]) * Book.PX
	var rows := _card_rows(lines, mark)
	var air := (4.8 if rows < 6 else 2.4) if rows <= int(mark["rows"]) else 0.0
	var y := float(mark["at"][1]) * Book.PX - ((rows - 1) * step + (lines.size() - 1) * air) / 2.0
	for i in lines.size():
		var own := mark.merged({"size": mark["size"][mini(i, 1)], "at": [mark["at"][0], y / Book.PX]}, true)
		_say(lesson, lines[i][0], own, lines[i][1], lines[i][2])
		y += Book.rows(lines[i][0], float(mark["wide"]) * Book.PX, own["size"], lines[i][2]) * step + air


static func _card_rows(lines: Array[Array], mark: Dictionary) -> int:
	var rows := 0
	for i in lines.size():
		rows += Book.rows(lines[i][0], float(mark["wide"]) * Book.PX, mark["size"][mini(i, 1)], lines[i][2])
	return rows


# ---- what moves -----------------------------------------------------------------------

## The chosen one comes onto its page, `after` a moment: the pen rings its
## stamp, it lands on its feet, the note drops, the thread runs out to the
## part it speaks of, and the courier runs for it. All there at once with
## Reduce motion.
func _arrive(after: float) -> void:
	if GameState.settings.reduce_motion:
		return
	_moving = create_tween().set_parallel()
	_turn(ring, 0)
	_moving.tween_method(func(step: int) -> void: _turn(ring, step), 0, 3, RING_S).set_delay(after)
	var note := beast.get_node_or_null("note") as Control
	if note != null:
		note.modulate.a = 0.0
		note.position.y = -8.0 * Book.PX
		_moving.tween_property(note, "modulate:a", 1.0, 0.08).set_delay(after + LAND_S * 0.6)
		_moving.tween_property(note, "position:y", 0.0, 0.12).set_delay(after + LAND_S * 0.6).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	var drawing := beast.get_node_or_null("drawing") as Control
	if drawing == null:
		return
	drawing.position.y = -DROP * Book.PX
	_moving.tween_property(drawing, "position:y", 0.0, LAND_S).set_delay(after).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	_breathe(drawing.get_child(2), after + LAND_S)
	var thread := beast.get_node_or_null("thread") as Control
	if thread != null:
		var wide := thread.size.x
		var end := thread.position.x + wide
		_uncover(0.0, thread, end)
		_moving.tween_method(_uncover.bind(thread, end), 0.0, wide, TOLD_S).set_delay(after + LAND_S + 0.1)
	var runner := beast.get_node("runner") as TextureRect
	var lands := runner.position.x
	var strides := RUN / 6
	_run(0, runner, lands, strides)
	_moving.tween_method(_run.bind(runner, lands, strides), 0, strides, strides * STEP_S).set_delay(after)


## `wide` of the thread is out, from the note's side, `end` its right edge.
func _uncover(wide: float, thread: Control, end: float) -> void:
	var line := thread.get_child(0) as Control
	thread.size.x = snappedf(wide, Book.PX)
	thread.position.x = end - thread.size.x
	line.position.x = thread.size.x - line.size.x


## The courier `step` strides from where he is left standing.
func _run(step: int, runner: TextureRect, lands: float, strides: int) -> void:
	runner.position.x = lands - (strides - step) * 6 * Book.PX
	_turn(runner, step % 4 if step < strides else 0)


## The upper half of a drawing gives a pixel as it lands, then rises and
## falls one for as long as it is looked at.
func _breathe(upper: Control, after: float) -> void:
	var rests := upper.position.y
	var land := upper.create_tween()
	land.tween_interval(after)
	land.tween_callback(func() -> void: upper.position.y = rests + Book.PX)
	land.tween_interval(0.09)
	land.tween_callback(func() -> void:
		upper.position.y = rests
		var breath := upper.create_tween().set_loops()
		breath.tween_interval(HeroDoll.BREATH_S / 2.0)
		breath.tween_callback(func() -> void: upper.position.y = rests - Book.PX)
		breath.tween_interval(HeroDoll.BREATH_S / 2.0)
		breath.tween_callback(func() -> void: upper.position.y = rests)
	)


## The kinds met since the last look: their stamps stuck over their
## pencilled places, one after another.
func _stick(fresh: Array) -> void:
	if GameState.settings.reduce_motion:
		return
	for i in fresh.size():
		var stamp := stamps[fresh[i]]
		stamp.visible = false
		var tween := stamp.create_tween()
		tween.tween_interval(RISE_S + 0.12 * i)
		tween.tween_callback(func() -> void:
			stamp.visible = true
			stamp.scale = Vector2.ONE * 1.5
			if i == 0:
				Sound.play("ui_page")
		)
		tween.tween_property(stamp, "scale", Vector2.ONE, 0.14).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)


## The wax climbs in each seal from where it stood at the last look.
func _pour() -> void:
	for family in seals:
		var to := poured(kills_of(family))
		var from := mini(int(_last["poured"].get(family, 0)), to)
		_last["poured"][family] = to
		if from == to or GameState.settings.reduce_motion:
			continue
		var seal := seals[family]
		_turn(seal, from)
		seal.create_tween().tween_method(func(step: int) -> void: _turn(seal, step), from, to, (to - from) * WAX_S).set_delay(RISE_S)


# ---- the keys -------------------------------------------------------------------------

func _hands_changed() -> void:
	say_keys("Arrows  choose      {key:codex} / Esc  close")


## An arrow held runs on over the stamps.
func _command(event: InputEvent) -> Callable:
	for way: Array in [["move_up", Vector2.UP], ["move_down", Vector2.DOWN], ["move_left", Vector2.LEFT], ["move_right", Vector2.RIGHT]]:
		if event.is_action_pressed(way[0], true):
			return choose.bind(toward(selected, way[1]))
	return Callable()


## The stamp an arrow goes to from `from`: the nearest that lies that way,
## one off to the side counting as farther; `from` itself with none.
func toward(from: String, way: Vector2) -> String:
	var best := from
	var least := INF
	for kind in places:
		var gap := places[kind] - places[from]
		var along := gap.dot(way)
		var far := along + 2.0 * absf(gap.dot(way.orthogonal()))
		if along > 8.0 and far < least:
			best = kind
			least = far
	return best
