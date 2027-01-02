class_name SkillsScreen
extends BookPage
## areas: rank screen
## The hero's skills, a page of the courier's book: their class's tree, in
## pencil until a skill is learned and its leaves come in, painted; the climb,
## a summit for each way the class has (two, or a mage's four), its camps the
## identities a rank asks the hero to walk as; and the card of the one chosen,
## with what it does, what it changes in this hero's numbers and what E does
## to it now.
## The tree has three boughs of six skills (PIX-190; the last two open at 11
## and 14, PIX-233). The middle one is the class's craft; the two beside it
## are the path's, bare until a camp is looked at on the climb, when they show
## that path's twelve skills in pencil, and grown in its own leaves once it is
## walked. The arrows go to whatever lies that way on the page, E learns a
## skill or walks a path, 1-6 puts a known skill on that key of the dock, or
## takes it off the one it is on, K or Esc closes. The world holds still
## meanwhile.

## How long a skill's leaves take to come in, and its acorn to fall to it.
const LEARN_S := 0.6
const FALL_S := 0.34
## How long a path's own boughs take to grow once it is walked, and how much
## of their leaves' colour lies in the pencil: of a path only looked at, then
## of the one walked.
const GROW_S := 1.5
const LOOKED := 0.16
const WALKED := 0.34
## How long the pen takes round the chosen one, and its thread to the card.
const RING_S := 0.16
## A place's room for a finger, in the book's pixels, round its middle.
const TOUCH_ROOM := 23
## A medallion's reach from its middle, and the boxes of its key (keycap.png)
## and of the level it opens at (level_tag.png).
const REACH := 12.6
const KEY_BOX := Rect2(6, -14, 9, 11)
const LEVEL_BOX := Rect2(3, -14, 14, 13)
## The bud over a skill a point can learn (bud.png), which lies under the
## names.
const BUD_BOX := Rect2(-5, -18, 11, 7)
## The pages' edges and the fold, which no name crosses.
const EDGES := Vector2(15, 262)
const FOLD := Rect2(212.5, 0, 2, 240)
## A name's lines: the way between them, half a line's height, how wide one
## is before two do better, how far it may lean from under its medallion.
const LEAD := 6.6
const HALF := 2.8
const WIDE := 47.0
const LEAN := 9.0
## An icon redrawn in pencil, by how near its skill is.
const PENCIL := {"locked": Color("84683f"), "far": Color("a98f68")}
const PENCIL_PALE := Color("c9b288")
## A way not taken, its flags on the mountain's pencil.
const DIM := Color(1, 1, 1, 0.45)
## The craft's own wash (its medallions': TINTS in book_art.py), and the paper.
const CRAFT := Color("56789a")
const PAPER := Color("f6e8c3")

static var _pencilled := {}
## Whose boughs have been seen growing, that they do it once.
static var _seen := ""

## Grid cell -> {kind: "path"|"node", entry}; cells (col, row): the climb on
## the rows over the tree, -1 up for the ways a, b, c, d (a column a rank),
## the tree's tiers on rows 2-7 (a column a bough).
var cells := {}
## The class's ways (`ways_of`).
var ways: Array[String] = []
## The path whose skills are on the side boughs: the hero's own, or the one
## looked at on the climb; "" leaves them bare.
var shown := ""
var selected := Vector2i(1, 2)
## Where each name of the tree is written (`_spots`).
var names := {}
## What changes as the hero learns: the names, the medallions, the camps.
var view: Control
## Each skill's medallion on `view`, by its cell.
var medallions := {}
## The pen's ring round the chosen one, and its thread to the card's pin:
## under the names and the medallions, then over the card.
var ring: Control
## Under the ring, the light of what can be learnt; over it, the bare paper of
## every name, all of them under every word: one's paper ate its neighbour's end.
var _glows: Control
var _papers: Control
## The keys and levels at the medallions' corners, over the ring.
var caps: Control
var threads: Array[RedThread] = []
## The card's words and picture.
var card: Control
var details: Label
## Its window on the card: it pages past it (PIX-484), as Large reading
## text's do.
var reader: ScrollContainer
## What E did, or why it couldn't, in the place of what it does; the next
## choice clears it.
var status: Label
## The path asked about ("for good?"), by its id.
var _asked := ""
var _marks := {}
var _pin: Control
## The ring, the thread and the card on their way to a new choice.
var _moving: Tween
var _painted: ShaderMaterial
var _grown := PackedFloat32Array()
## The tree's pictures, the climb's mountains, and the places' rooms for a
## finger: made again when the side boughs are another path's.
var _tree: Control
var _hills: Control
var rooms: Control


## The red thread from the chosen one to its card's pin, on the book's grid.
class RedThread extends Control:
	var from := Vector2.ZERO
	var to := Vector2.ZERO
	## The card: this one draws on it alone, or everywhere but on it.
	var card := Rect2()
	var on_card := false
	## How much of it is drawn, 0 to 1.
	var out := 1.0:
		set(value):
			out = value
			queue_redraw()

	func _draw() -> void:
		var way := to - from
		var sag := from + way * 0.5 + Vector2(0, 8.0 + way.length() * 0.12)
		var last := Vector2.INF
		var steps := ceili(way.length() * 1.6)
		for i in roundi(steps * out) + 1:
			var t := float(i) / steps
			var at := from.lerp(sag, t).lerp(sag.lerp(to, t), t).round()
			if at != last and card.has_point(at) == on_card:
				last = at
				draw_rect(Rect2((at + Vector2.ONE) * Book.PX, Vector2.ONE * Book.PX), Color(UiStyle.INK, 0.28))
				draw_rect(Rect2(at * Book.PX, Vector2.ONE * Book.PX), UiStyle.LAMP)


func _open() -> void:
	closing_actions = [&"skills"]
	_marks = Book.marks("skills")
	open_book("Skills", _marks["title"])
	var hero := GameState.hero
	ways = ways_of(hero.role_id)
	shown = Skills.path_of(hero)
	_find_cells()
	# Start on the first pending path step, else the first learnable node.
	var first := cells.keys().filter(func(cell: Vector2i) -> bool: return _claimable(cells[cell]))
	if first.is_empty():
		first = cells.keys().filter(func(cell: Vector2i) -> bool: return cells[cell]["kind"] == "node" and Skills.can_buy(hero, cells[cell]["entry"]))
	if not first.is_empty():
		selected = first[0]
	if shown == "" and cells[selected]["kind"] == "path":
		shown = _way(selected)
		_find_cells()
	_tree = sheet("tree")
	for layer: String in ["tree/%s/animal" % hero.role_id, "pressed"]:
		book.add_child(Book.piece(layer))
	_hills = sheet("hills")
	book.add_child(Book.piece("fold"))
	_draw_thread(false)
	_glows = sheet("glows")
	ring = sheet("ring")
	_papers = sheet("papers")
	view = sheet("view")
	var title := book.get_node("title") as Label
	_paper(book, Rect2(title.position / Book.PX, Vector2(Book.wide(Text.t("Skills"), 30, true), title.size.y) / Book.PX).grow_individual(3, 0, 3, 0))
	book.move_child(title, -1)
	caps = sheet("caps")
	book.add_child(Book.piece("card"))
	_draw_thread(true)
	card = sheet("card")
	card.set_meta("chosen", true)  # What play.py's `focus` reads.
	details = UiStyle.label("", UiStyle.reading(13), UiStyle.INK)
	reader = Layout.reader(details, 0)
	reader.get_v_scroll_bar().changed.connect(_set_footer)
	book.add_child(reader)
	status = Book.write(UiStyle.label("", 14, UiStyle.INK), _marks["card"]["button"], "center")
	status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	book.add_child(status)
	_pin = sheet("pin")
	rooms = sheet("rooms")
	_dress()
	_layout()
	if Skills.path_of(hero) != "" and _seen != _whose() and not cells.values().any(func(cell: Dictionary) -> bool: return cell["entry"].has("path") and cell["entry"]["id"] in hero.skill_nodes):
		# Walked elsewhere, at the rise in rank: they grow at the next look.
		_grow_boughs()


## A class's ways, by the path each begins with, in their order.
static func ways_of(role: String) -> Array[String]:
	var out: Array[String] = []
	for step: Dictionary in Bestiary.path_nodes():
		if step["roleId"] == role and int(step["tier"]) == 1:
			out.append(step["id"])
	return out


## What stands on the page: the craft's skills and those of the path shown,
## then the climb's camps.
func _find_cells() -> void:
	var hero := GameState.hero
	cells.clear()
	for entry: Dictionary in Skills.grown(hero.role_id, shown):
		cells[Vector2i(int(entry["branch"]), 2 + int(entry["tier"]))] = {"kind": "node", "entry": entry}
	for step: Dictionary in Bestiary.path_nodes():
		if step["roleId"] == hero.role_id:
			cells[Vector2i(int(step["tier"]) - 1, -1 - "abcd".find(step["branch"]))] = {"kind": "path", "entry": step}
	names = _spots()


## The page's drawings for the path shown, and a room for a finger on each
## place.
func _dress() -> void:
	_draw_tree(GameState.hero)
	_draw_hills()
	Layout.clear(rooms)
	# The whole foot of the card for a finger, from its rule down.
	_press_room(_foot_room().grow_individual(0, 3, 0, 15), _act)
	for cell: Vector2i in cells:
		_press_room(Rect2(_place(cell) * Book.PX, Vector2.ZERO).grow(TOUCH_ROOM / 2.0 * Book.PX), _press.bind(cell))


## The side boughs take the skills of `path`, in pencil until it is walked.
func _show(path: String) -> void:
	shown = path
	_find_cells()
	_dress()
	_layout()


## The path a camp is on, by its first step.
func _way(cell: Vector2i) -> String:
	return ways[-1 - cell.y]


## The hero whose boughs these are, on the path they walk.
static func _whose() -> String:
	return GameState.hero.hero_name + ":" + Skills.path_of(GameState.hero)


func _draw_thread(on_card: bool) -> void:
	var thread := RedThread.new()
	var box: Array = _marks["card"]["box"]
	thread.card = Rect2(box[0], box[1], box[2], box[3])
	thread.on_card = on_card
	thread.mouse_filter = Control.MOUSE_FILTER_IGNORE
	threads.append(thread)
	book.add_child(thread)


func _press_room(room: Rect2, does: Callable) -> void:
	var press := Control.new()
	press.position = room.position
	press.size = room.size
	UiStyle.clicks(press, does)
	rooms.add_child(press)


## A press on a place chooses it; on the one chosen, it does what E does.
func _press(cell: Vector2i) -> void:
	if clicked_again(cell) and cell == selected:
		_act()
	else:
		_choose(cell)


# ---- the tree -------------------------------------------------------------------------

## The class's tree: sketched whole, the path's two boughs bare while none is
## shown, and the finished picture over it, let through where the skills are
## learned and, once a path is walked, where its own boughs have grown.
func _draw_tree(hero: HeroState) -> void:
	Layout.clear(_tree)
	var art := "tree/%s/" % hero.role_id
	var own := art + (shown if shown != "" else ways[0]) + "/"
	_tree.add_child(Book.piece((art if shown == "" else own) + "pencil"))
	var painted := Book.piece(own + "painted")
	_painted = ShaderMaterial.new()
	_painted.shader = preload("res://shaders/book_tree.gdshader")
	_painted.set_shader_parameter("owner", Book.texture(own + "owner"))
	painted.material = _painted
	_tree.add_child(painted)
	var walked := Skills.path_of(hero) != ""
	_painted.set_shader_parameter("wood", 1.0 if walked else 0.0)
	_painted.set_shader_parameter("pale", WALKED if walked else (LOOKED if shown != "" else 0.0))
	_grown.resize(19)
	_grown.fill(0.0)
	_grown[0] = 1.0
	for cell: Vector2i in cells:
		if cells[cell]["kind"] == "node" and cells[cell]["entry"]["id"] in hero.skill_nodes:
			_grown[_number(cell)] = 1.0
	_painted.set_shader_parameter("grown", _grown)


## Walked: the path's own boughs come in, their wood from the trunk out and
## then the first of their leaves' colour, once; there at once with Reduce
## motion.
func _grow_boughs() -> void:
	_seen = _whose()
	if GameState.settings.reduce_motion:
		return
	var tween := create_tween().set_parallel()
	_painted.set_shader_parameter("wood", 0.0)
	_painted.set_shader_parameter("pale", LOOKED)
	tween.tween_method(func(to: float) -> void: _painted.set_shader_parameter("wood", to), 0.0, 1.0, GROW_S * 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_method(func(to: float) -> void: _painted.set_shader_parameter("pale", to), LOOKED, WALKED, GROW_S * 0.6).set_delay(GROW_S * 0.4)


## A skill's number in the tree's `owner` picture.
func _number(cell: Vector2i) -> int:
	return cell.x * 6 + cell.y - 1


func _grow(to: float, cell: Vector2i) -> void:
	_grown[_number(cell)] = to
	_painted.set_shader_parameter("grown", _grown)


## Learned: an acorn leaves the row and falls to the skill, whose wood and
## leaves come in round it; at once with Reduce motion.
func _grow_in(cell: Vector2i) -> void:
	if GameState.settings.reduce_motion:
		_grow(1.0, cell)
		return
	_grow(0.0, cell)
	var tween := create_tween().set_parallel()
	tween.tween_method(_grow.bind(cell), 0.0, 1.0, LEARN_S)
	var acorn := Book.stamp("acorn", _mark(cell))
	var lands := acorn.position
	var row: Dictionary = _marks["points"]
	var last := mini(GameState.hero.skill_points, int(row["most"]) - 1)
	acorn.position += (Vector2(row["acorns"][0] + row["step"][0] * last, row["acorns"][1]) - _place(cell)) * Book.PX
	book.add_child(acorn)
	var top := minf(acorn.position.y, lands.y) - 60.0
	tween.tween_property(acorn, "position:x", lands.x, FALL_S)
	tween.tween_property(acorn, "position:y", top, FALL_S * 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(acorn, "position:y", lands.y, FALL_S * 0.55).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD).set_delay(FALL_S * 0.45)
	tween.tween_callback(acorn.queue_free).set_delay(FALL_S)
	var seat: Control = medallions[cell]
	tween.tween_property(seat, "scale", Vector2.ONE * 1.22, 0.07).set_delay(FALL_S)
	tween.tween_property(seat, "scale", Vector2.ONE, 0.2).set_delay(FALL_S + 0.07).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)


## How near a skill is: known, ready (a point learns it now), locked (too
## early, or no point) or far (the one before it isn't known).
static func state_of(hero: HeroState, entry: Dictionary) -> String:
	if entry["id"] in hero.skill_nodes:
		return "known"
	if entry.has("requires") and entry["requires"] not in hero.skill_nodes:
		return "far"
	return "ready" if Skills.can_buy(hero, entry) else "locked"


# ---- places ---------------------------------------------------------------------------

## The mark a cell stands on, in the book's pixels.
func _mark(cell: Vector2i) -> Array:
	if cells[cell]["kind"] == "path":
		return _climbs()["camps"][_camp(cell)]
	return _marks["medallions"]["%d,%d" % [cell.x, cell.y - 2]]


## The climb's marks, by how many ways there are up it, and a camp's name in
## them: "rank,way".
func _climbs() -> Dictionary:
	return _marks["climbs"][str(ways.size())]


static func _camp(cell: Vector2i) -> String:
	return "%d,%s" % [cell.x + 1, "abcd"[-1 - cell.y]]


func _place(cell: Vector2i) -> Vector2:
	var mark := _mark(cell)
	return Vector2(mark[0], mark[1])


## Where each skill's name is written (`_spot`): clear of every medallion and
## its key, of the page's edges and the fold, of the names already written,
## and of the buds where it can.
func _spots() -> Dictionary:
	var out := {}
	var taken: Array[Rect2] = [FOLD]
	var buds: Array[Rect2] = []
	var seats: Array[Vector2] = []
	var nodes := cells.keys().filter(func(cell: Vector2i) -> bool: return cells[cell]["kind"] == "node")
	for cell: Vector2i in nodes:
		seats.append(_place(cell))
		taken.append(_corner(cell))
		if cells[cell]["entry"]["id"] not in GameState.hero.skill_nodes and not _early(cells[cell]["entry"]):
			buds.append(Rect2(_place(cell) + BUD_BOX.position, BUD_BOX.size))
	for cell: Vector2i in nodes:
		var spot := _spot(cell, seats, taken + buds)
		if spot["cost"] == INF:
			spot = _spot(cell, seats, taken)
		out[cell] = spot
		taken.append_array(_line_boxes(spot))
	return out


## A name's place: {lines, px, mid, top, cost} in the book's pixels (px the
## type's), the largest and the least aside that is clear of `seats` and
## `taken`; `cost` INF where nothing is.
func _spot(cell: Vector2i, seats: Array[Vector2], taken: Array[Rect2]) -> Dictionary:
	var name: String = cells[cell]["entry"]["name"]
	var top: float = _marks["names"]["%d,%d" % [cell.x, cell.y - 2]]["box"][1] + 3.6
	var spot := {"lines": Book.broken(name, 2, 16), "px": 16, "mid": _place(cell).x, "top": top, "cost": INF}
	for px: int in [18, 17, 16]:
		for rows: int in [1, 2]:
			var lines := Book.broken(name, rows, px)
			var leans := _lean(_place(cell).x, top, lines, px, seats, taken)
			var cost := absf(leans) + (rows - 1) * 5.0 + (18 - px) * 4.0 + maxf(0.0, Book.widest(lines, px) / Book.PX - WIDE)
			if lines.size() == rows and cost < spot["cost"]:
				spot = {"lines": lines, "px": px, "mid": _place(cell).x + leans, "top": top, "cost": cost}
	return spot


## The box at a medallion's corner: the level that opens a skill still too
## early, the key of one that's cast (empty for the others).
func _corner(cell: Vector2i) -> Rect2:
	var entry: Dictionary = cells[cell]["entry"]
	if _early(entry):
		return Rect2(_place(cell) + LEVEL_BOX.position, LEVEL_BOX.size)
	return Rect2(_place(cell) + KEY_BOX.position, KEY_BOX.size) if entry["kind"] == "active" else Rect2()


static func _early(entry: Dictionary) -> bool:
	return entry["id"] not in GameState.hero.skill_nodes and GameState.hero.level < Skills.tier_level(entry)


## The boxes a name's lines fill, in the book's pixels.
static func _line_boxes(spot: Dictionary) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for i: int in (spot["lines"] as PackedStringArray).size():
		var wide := Book.wide(spot["lines"][i], spot["px"]) / Book.PX
		out.append(Rect2(spot["mid"] - wide / 2.0, spot["top"] + i * LEAD - HALF, wide, HALF * 2))
	return out


## How far aside of `mid` the `lines` must stand to be clear of everything,
## INF where they can't be.
func _lean(mid: float, top: float, lines: PackedStringArray, px: int, seats: Array[Vector2], taken: Array[Rect2]) -> float:
	var least := -LEAN
	var most := LEAN
	for i in lines.size():
		var half := Book.wide(lines[i], px) / Book.PX / 2.0
		var row := Rect2(mid - half, top + i * LEAD - HALF, half * 2.0, HALF * 2.0)
		least = maxf(least, EDGES.x - row.position.x)
		most = minf(most, EDGES.y - row.end.x)
		for seat in seats:
			var down := maxf(0.0, maxf(row.position.y - seat.y, seat.y - row.end.y))
			if down < REACH:
				var across := sqrt(REACH * REACH - down * down) + 1.0
				if seat.x < mid:
					least = maxf(least, seat.x + across - row.position.x)
				else:
					most = minf(most, seat.x - across - row.end.x)
		for box in taken:
			if box.position.y < row.end.y and box.end.y > row.position.y:
				if box.get_center().x < mid:
					least = maxf(least, box.end.x + 1.0 - row.position.x)
				else:
					most = minf(most, box.position.x - 1.0 - row.end.x)
	return INF if least > most else clampf(0.0, least, most)


# ---- what is drawn --------------------------------------------------------------------

## The page as the hero stands: the names, the medallions and the camps,
## then the chosen one's ring and card.
func _layout() -> void:
	for layer: Control in [_glows, _papers, view, caps]:
		Layout.clear(layer)
	var hero := GameState.hero
	_write_points(hero)
	for cell: Vector2i in cells:
		if cells[cell]["kind"] == "node" and state_of(hero, cells[cell]["entry"]) == "ready":
			_glows.add_child(Book.stamp("glow_ready", _mark(cell)))
			_glows.add_child(Book.stamp("bud", _mark(cell)))
	for cell: Vector2i in cells:
		if cells[cell]["kind"] == "node":
			_write_name(cell, state_of(hero, cells[cell]["entry"]))
	for cell: Vector2i in cells:
		if cells[cell]["kind"] == "node":
			medallions[cell] = _seat(cell, state_of(hero, cells[cell]["entry"]))
			view.add_child(medallions[cell])
	_climb(hero)
	_ring()
	_describe()


## The points waiting as acorns, their number, and that none is spent for
## good; then, under the title, the one thing to know of the tree now (`_note`).
func _write_points(hero: HeroState) -> void:
	var points: Dictionary = _marks["points"]
	for i in clampi(hero.skill_points, 1, int(points["most"])):
		view.add_child(Book.stamp("acorn" if hero.skill_points > 0 else "acorn_empty", [points["acorns"][0] + points["step"][0] * i, points["acorns"][1]]))
	var count := Text.t("%d point%s") % [hero.skill_points, Text.s(hero.skill_points)]
	var px := Book.fitting(count, points["words"][2] * Book.PX, [20, 18, 17, 16], true)
	view.add_child(Book.write(Book.ink(count, px, UiStyle.INK if hero.skill_points > 0 else UiStyle.FADED, true), points["words"]))
	var waiting := _note(hero)
	if waiting == "":
		return
	var note := Book.ink("\n".join(Book.broken(waiting, 1 if Book.wide(waiting, 18) < 200.0 else 3, 18)), 18, UiStyle.FADED)
	note.position = Book.box(_marks["title"]).position + Vector2(0, 42)
	view.add_child(note)  # In the tree, or it measures in another type.
	_paper(view, Rect2(note.position / Book.PX, note.get_combined_minimum_size() / Book.PX).grow_individual(2, 0, 2, 1))
	view.move_child(note, -1)


## What the tree waits for: a path, its skills in pencil while one is looked
## at; the level the next skills open at (PIX-233); a whole one's points go
## beyond it, in Stats (PIX-217).
func _note(hero: HeroState) -> String:
	if Skills.beyond_open(hero):
		return Text.t("The tree is whole: spend them on the seals, in Stats.")
	if Skills.path_of(hero) == "":
		if shown == "":
			return Text.t("The bare boughs wait for the path you choose at level %d.") % int(Bestiary.skill_tier_levels()["path"][0])
		return Text.t("In pencil: what grows on the path of %s.") % HeroRules.path_node(shown)["name"]
	var next := Skills.next_tier_level(hero)
	return "" if next == 0 else Text.t("Next skills at level %d.") % next


## A line of ink written round `mid`, `at` the middle of its small letters,
## on the paper the wash was kept off.
func _line(text: String, mid: float, at: float, px: int, color: Color, bold := false) -> void:
	var size := Vector2(maxf(9.0, roundf(Book.wide(text, px, bold) / Book.PX) + 5.0), Book.texture("name_gap").get_height())
	_paper(_papers, Rect2(Vector2(mid, at) - size / 2.0, size))
	var words := Book.ink(text, px, color, bold)
	words.position = (Vector2(mid * Book.PX - Book.wide(text, px, bold) / 2.0, at * Book.PX - px * 0.6)).round()
	view.add_child(words)


## Bare paper under words, `room` in the book's pixels.
func _paper(on: Control, room: Rect2) -> void:
	on.add_child(Book.paper(room))


func _write_name(cell: Vector2i, state: String) -> void:
	var spot: Dictionary = names[cell]
	var ready := state == "ready"
	var tone := UiStyle.INK if state == "known" else (UiStyle.LAMP if ready else UiStyle.FADED)
	var lines: PackedStringArray = spot["lines"]
	for i in lines.size():
		_line(lines[i], spot["mid"], spot["top"] + i * LEAD, spot["px"], tone, ready)


## A skill's medallion as near as it is, its icon on it (in pencil until it
## can be learned), and at its corner the dock's key it's on, or the level
## that opens it.
func _seat(cell: Vector2i, state: String) -> Control:
	var entry: Dictionary = cells[cell]["entry"]
	var mark := _mark(cell)
	var seat := Control.new()
	seat.position = Book.at(mark)
	seat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var medallion: String = {"known": "medallion_%s_%d" % ["known" if entry["kind"] == "active" else "passive", cell.x], "ready": "medallion_ready_%d" % cell.x}.get(state, "medallion_" + state)
	var pieces: Array[TextureRect] = [Book.stamp(medallion, mark)]
	if entry.has("path") and state in ["known", "ready"]:
		pieces.append(_bowl("ready" if state == "ready" else ("known" if entry["kind"] == "active" else "passive"), mark, _tint(shown, cell.x)))
	var icon := ItemIcons.skill(entry["name"])
	if icon != null:
		var corner := Vector2(_marks["icon"][0], _marks["icon"][1]) + _place(cell)
		pieces.append(Book.drawn(icon if state in ["known", "ready"] else pencilled(icon, state), corner))
	var key := _key_of(entry["id"])
	if state == "known" and key > 0:
		_keycap(mark, key)
	elif _early(entry):
		caps.add_child(Book.stamp("level_tag", mark))
		var level := str(Skills.tier_level(entry))
		for i in level.length():
			caps.add_child(_digit(int(level[i]), _place(cell) + Vector2(roundi(LEVEL_BOX.get_center().x - level.length() * 2.0 + 0.5) + i * 4, -11)))
	for piece in pieces:
		piece.position -= seat.position
		seat.add_child(piece)
	return seat


## A path's own wash in a medallion, over the bough's.
static func _bowl(kind: String, mark: Array, tint: Color) -> TextureRect:
	var bowl := Book.stamp("bowl_" + kind, mark)
	bowl.self_modulate = tint
	return bowl


## The wash of a path's bough: its left one's, or its right's.
func _tint(path: String, bough: int) -> Color:
	return Color(String(_marks["tints"][path][0 if bough == 0 else 1]))


## The dock's key `number` on what stands on `mark`.
func _keycap(mark: Array, number: int) -> void:
	caps.add_child(Book.stamp("keycap", mark))
	caps.add_child(_digit(number, Vector2(mark[0] + _marks["digit"][0], mark[1] + _marks["digit"][1])))


## A digit of the book's (digits.png: 1 to 9, then 0), its corner at `corner`.
func _digit(number: int, corner: Vector2) -> TextureRect:
	return Book.cut("digits", Rect2(posmod(number - 1, 10) * 4, 0, 3, 5), corner)


## An icon as it is before the ink: its outline and its darks, in pencil. Kept
## by the icon itself: every icon of a sheet has the sheet's own RID, and a
## shelf of eight things was eight times the first one's hammer.
static func pencilled(icon: Texture2D, state: String) -> Texture2D:
	# By what a cut shows: an animal's pictures are cut anew at every key on its
	# page, each drawn again and kept for good.
	var cut := icon as AtlasTexture
	var key := [icon, state] if cut == null else [cut.atlas, cut.region, state]
	if _pencilled.has(key):
		return _pencilled[key]
	var from := Ink.pixels(icon)
	var art := Image.create(from.get_width(), from.get_height(), false, Image.FORMAT_RGBA8)
	var whole := Rect2i(Vector2i.ZERO, from.get_size())
	for y in from.get_height():
		for x in from.get_width():
			var color := from.get_pixel(x, y)
			if color.a < 0.5:
				continue
			var at := Vector2i(x, y)
			var rim := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].any(func(step: Vector2i) -> bool:
				return not whole.has_point(at + step) or from.get_pixelv(at + step).a < 0.5)
			var light := (color.r + color.g + color.b) / 3.0
			if rim:
				art.set_pixelv(at, PENCIL[state])
			elif light < 0.43:
				art.set_pixelv(at, PENCIL[state] if (x + y) % 2 == 1 else PENCIL_PALE)
			elif light < 0.67 and (x + y) % 3 == 0:
				art.set_pixelv(at, PENCIL_PALE)
	_pencilled[key] = ImageTexture.create_from_image(art)
	return _pencilled[key]


# ---- the climb ------------------------------------------------------------------------

## The mountains, a summit for each way: all painted while there is a choice;
## once a path is walked its own alone, before the others left in pencil.
func _draw_hills() -> void:
	Layout.clear(_hills)
	var art := "climb/%d/" % ways.size()
	_hills.add_child(Book.piece(art + "sky"))
	var ours := _ours()
	for way in "abcd".left(ways.size()):
		if way not in ours:
			_hills.add_child(Book.piece(art + "summit_%s_pencil" % way))
	for way: String in ours:
		_hills.add_child(Book.piece(art + "summit_" + way))
	_hills.add_child(Book.piece(art + "dragon"))


## The ways up that are the hero's, "a" to "d": all of them until one is
## walked. An older hero may have crossed from one to another.
func _ours() -> Array:
	var ours: Array = []
	for id: String in HeroRules.walked(GameState.hero):
		if HeroRules.path_node(id)["branch"] not in ours:
			ours.append(HeroRules.path_node(id)["branch"])
	return Array("abcd".left(ways.size()).split("")) if ours.is_empty() else ours


## The climb: the ways between the camps, inked where the hero has walked or
## may walk now, the camps, and the courier where they stand.
func _climb(hero: HeroState) -> void:
	var walked := HeroRules.walked(hero)
	var pending := Ranks.pending_tier(hero)
	var says := Text.t("Your ascension demands a path")
	if pending == 0:
		says = Text.t("The climb goes on at level %d." if walked.size() > 0 else "The climb starts at level %d.") % (5 * (walked.size() + 1)) if walked.size() < 3 else Text.t("You walk the path of %s.") % Text.mid(HeroRules.path_node(walked[-1])["name"])
	view.add_child(Book.write(Book.ink(says, 18, UiStyle.LAMP if pending > 0 else UiStyle.FADED), _marks["ascension"], "center"))
	var ours := _ours()
	var camps := cells.keys().filter(func(cell: Vector2i) -> bool: return cells[cell]["kind"] == "path")
	for cell: Vector2i in camps:
		if cells[cell]["entry"]["branch"] in ours:
			var inked: bool = cells[cell]["entry"]["id"] in walked or _claimable(cells[cell])
			view.add_child(Book.piece("climb/%d/way_%s_%s" % [ways.size(), _camp(cell).replace(",", ""), "ink" if inked else "pencil"]))
	var stands: Array = _climbs()["start"]
	# The ways not taken first: the names of the one walked are written over.
	camps.sort_custom(func(one: Vector2i, other: Vector2i) -> bool: return cells[one]["entry"]["branch"] not in ours and cells[other]["entry"]["branch"] in ours)
	for cell: Vector2i in camps:
		var entry: Dictionary = cells[cell]["entry"]
		var flag := "here" if not walked.is_empty() and walked[-1] == entry["id"] else ("walked" if entry["id"] in walked else ("ready" if _claimable(cells[cell]) else "far"))
		var flies := Book.stamp("flag_" + flag, _mark(cell))
		view.add_child(flies)
		if entry["branch"] in ours:
			_name_camp(cell, flag)
		else:
			flies.modulate = DIM
		if flag == "here":
			stands = _climbs()["stands"][_camp(cell)]
			if _key_of("path") > 0:
				_keycap(_mark(cell), _key_of("path"))
	view.add_child(Book.stamp("courier", stands))


## A camp's name beside it, and under it what stands between it and the hero.
## Of a mage's four ways, while none is walked, the first camps' alone, at
## the mountains' feet: the card names the one looked at higher up.
func _name_camp(cell: Vector2i, flag: String) -> void:
	var bold := flag in ["here", "ready"]
	var name: String = cells[cell]["entry"]["name"]
	var feet: Dictionary = _climbs().get("feet", {})
	if not feet.is_empty() and Skills.path_of(GameState.hero) == "":
		if cell.x == 0:
			var foot: Array = feet["abcd"[-1 - cell.y]]
			var chosen := _way(cell) == shown
			_line(name, foot[0], foot[1], Book.fitting(name, 96.0, [18, 17, 16, 15], chosen), UiStyle.INK if bold or chosen else UiStyle.FADED, chosen)
		return
	var written: Dictionary = _climbs()["names"][_camp(cell)]
	var room := Book.box(written["box"])
	# Clear of the ring drawn round the chosen camp.
	if written["align"] == "right":
		room.end.x = minf(room.end.x, (_place(cell).x - 17.0) * Book.PX)
	else:
		var from := maxf(room.position.x, (_place(cell).x + 18.0) * Book.PX)
		room.size.x += room.position.x - from
		room.position.x = from
	var px := 18
	var lines := Book.broken(name, 1, px, bold)
	while Book.widest(lines, px, bold) > room.size.x and px > 16:
		lines = Book.broken(name, 2, px, bold)
		if Book.widest(lines, px, bold) > room.size.x:
			px -= 1
	if written["align"] == "right":
		# One long word (« Pyromancien ») starts further out, never on the ring.
		room = room.grow_side(SIDE_LEFT, maxf(0.0, Book.widest(lines, px, bold) - room.size.x))
	var under: String = {"here": Text.t("Current"), "walked": Text.t("Walked"), "ready": Text.t("walk it now"), "far": Text.t("Level %d") % (5 * (cell.x + 1))}[flag]
	lines.append(under)
	var lead := 19.0
	if not feet.is_empty():
		# Over the pencil of the ways not taken.
		var wide := maxf(Book.widest(lines, px, bold), Book.wide(under, px)) + 9.0
		var paper := Rect2(room.end.x - wide + 5.0 if written["align"] == "right" else room.position.x - 5.0, room.get_center().y - lines.size() * lead / 2.0 - 1.0, wide, lines.size() * lead + 4.0)
		_paper(view, Rect2(paper.position / Book.PX, paper.size / Book.PX))
	for i in lines.size():
		var last := i == lines.size() - 1
		var tone := UiStyle.LAMP if last and flag == "ready" else (UiStyle.INK if flag != "far" and not last else UiStyle.FADED)
		var words := Book.ink(lines[i], px, tone, bold and not last)
		words.position = Vector2(room.position.x, room.get_center().y + (i - lines.size() / 2.0) * lead).round()
		words.size.x = room.size.x
		words.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if written["align"] == "right" else HORIZONTAL_ALIGNMENT_LEFT
		view.add_child(words)


# ---- the chosen one -------------------------------------------------------------------

func _choose(cell: Vector2i) -> void:
	selected = cell
	_asked = ""
	status.text = ""
	Sound.play("ui_tick")
	if _moving != null:
		_moving.kill()
	if cells[cell]["kind"] == "path" and Skills.path_of(GameState.hero) == "" and _way(cell) != shown:
		_show(_way(cell))
	else:
		_ring()
		_describe()
	if GameState.settings.reduce_motion:
		return
	# The pen goes round it in four strokes, then the thread runs to the
	# card, which slides under its corners.
	_moving = create_tween().set_parallel()
	_stroke(0)
	_moving.tween_method(_stroke, 0, 3, RING_S)
	_pull(0.0)
	_moving.tween_method(_pull, 0.0, 1.0, RING_S).set_delay(RING_S)
	for part: Control in [card, reader]:
		var rests := part.position
		part.position.x += 12.0
		part.modulate.a = 0.0
		_moving.tween_property(part, "position", rests, 0.16).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		_moving.tween_property(part, "modulate:a", 1.0, 0.12)


## How far round the pen is: the last stroke is the whole ring.
func _stroke(step: int) -> void:
	for stroke in ring.get_children():
		(stroke as Control).visible = stroke.get_index() == step


## How much of the thread is out, 0 to 1.
func _pull(out: float) -> void:
	for thread in threads:
		thread.out = out


## The pen's ring round the chosen one, and the thread from it to the card's
## pin.
func _ring() -> void:
	Layout.clear(ring)
	for step in range(1, 5):
		ring.add_child(Book.stamp("%schosen_%d" % ["camp_" if cells[selected]["kind"] == "path" else "", step], _mark(selected)))
	_stroke(3)
	# A camp's thread drops down the mountain to the middle of the card's top,
	# clear of the names beside the climb; of a mage's four, straight down, and
	# under the name at the foot.
	var mark: Array = _marks["pin"]
	if cells[selected]["kind"] == "path":
		var box: Array = _marks["card"]["box"]
		# Off the card's gilt corners.
		mark = [_climbs()["start"][0] if ways.size() == 2 else clampf(_place(selected).x, box[0] + 21, box[0] + box[2] - 21), box[1] + 2]
	Layout.clear(_pin)
	_pin.add_child(Book.stamp("pin", mark))
	var pin := Vector2(mark[0], mark[1])
	for thread in threads:
		thread.from = (_place(selected) + (pin - _place(selected)).normalized() * 17.0).round()
		thread.to = pin
	_pull(1.0)


## The chosen one on its card.
func _describe() -> void:
	Layout.clear(card)
	card.position = Vector2.ZERO
	card.modulate.a = 1.0
	reader.modulate.a = 1.0
	var cell: Dictionary = cells.get(selected, {})
	if cell.is_empty():
		return
	var entry: Dictionary = cell["entry"]
	var path: bool = cell["kind"] == "path"
	var marks: Dictionary = _marks["card"]
	var large: bool = GameState.settings.large_text
	var says: String = entry["blurb"] if path else entry["description"]
	# With Large reading text the picture gives its room to the words.
	var left := 0.0
	if large:
		left = marks["name"][0] - marks["picture"][0] + 20.0
	else:
		_picture(entry, path)
	var name: Array = [marks["name"][0] - left, marks["name"][1], marks["name"][2] + left, marks["name"][3]]
	var px := Book.fitting(entry["name"], name[2] * Book.PX, [30, 26, 23, 20, 18], true)
	card.add_child(Book.write(Book.ink(entry["name"], px, UiStyle.INK, true), name))
	var foot: Array = _marks["camp_card"]["signature"] if path else [name[0], marks["numbers"][1], name[2], marks["numbers"][3]]
	var numbers := _figures(entry, path, foot[2] * Book.PX)
	var from: float = _marks["camp_card"]["words"][1]
	if not path:
		from = marks["words"][1]
		var kind := _kind_line(entry)
		# Clear of the frame, whose line the box ends on.
		var line: Array = [name[0], marks["kind"][1], name[2] - 4.0, marks["kind"][3]]
		card.add_child(Book.write(Book.ink(kind, Book.fitting(kind, line[2] * Book.PX, [18, 17, 16, 15]), UiStyle.FADED), line))
	var room := Book.box([name[0], from, name[2], foot[1] + (0 if numbers != null else foot[3]) - from])
	reader.position = room.position
	reader.custom_minimum_size.x = room.size.x
	reader.size.x = room.size.x
	if not large and not Book.fitted(details, says, room.size, [20, 18, 17, 16]) and numbers != null:
		# No room for both: what it does comes before its numbers.
		numbers.free()
		numbers = null
		room.size.y += foot[3] * Book.PX
		Book.fitted(details, says, room.size, [20, 18, 17, 16])
	var lines := maxi(1, Book.lines_in(details, room.size.y))
	Layout.read(reader, says, lines, lines)
	if numbers != null:
		numbers.position = Book.box(foot).position
		numbers.size = Book.box(foot).size
		if path:
			numbers.alignment = BoxContainer.ALIGNMENT_CENTER
	if status.text == "":
		_foot(cell)
	else:
		# Two lines where one won't do, clear of the card's frame.
		Book.fitted(status, Text.t(status.text), Book.box(marks["button"]).size, [20, 18, 17, 16])
	_set_footer()


## The chosen one's own picture, as it is once learned: its medallion in a
## wreath of its bough's leaves, on a wash of its colour (a path's, its
## signature's).
func _picture(entry: Dictionary, path: bool) -> void:
	var at: Array = _marks["camp_card" if path else "card"]["picture"]
	var own: String = _way(selected) if path else entry.get("path", "")
	var bough := 0 if path else int(entry["branch"])
	var kind := "known" if path or entry["kind"] == "active" else "passive"
	var tint := CRAFT if own == "" else _tint(own, bough)
	var stain := Book.stamp("stain", at)
	stain.modulate = tint.lerp(PAPER, 0.4)
	card.add_child(stain)
	card.add_child(Book.stamp("tree/%s/%swreath" % [GameState.hero.role_id, own + "/" if own != "" else ""], at))
	card.add_child(Book.stamp("medallion_%s_%d" % [kind, bough], at))
	if own != "":
		card.add_child(_bowl(kind, at, tint))
	var icon := ItemIcons.skill(entry["signature"]["name"] if path else entry["name"])
	if icon != null:
		card.add_child(Book.drawn(icon, Vector2(at[0] + _marks["icon"][0], at[1] + _marks["icon"][1])))


## What a skill is and which bough it's on, by the skill that starts it: an
## upgrade's own words name that skill, and both ran into the card's frame.
func _kind_line(entry: Dictionary) -> String:
	var kind := _kind_label(entry["kind"])
	if not entry.has("path"):
		return kind
	return Text.t("%s, path of %s") % [kind, HeroRules.path_node(entry["path"])["name"]]


## What a skill is, in a word.
static func _kind_label(kind: String) -> String:
	match kind:
		"active":
			return Text.t("Skill")
		"upgrade":
			return Text.t("Upgrade")
	return Text.t("Passive")


## The card's line of numbers: an active skill's own, or what the skill
## changes in the hero's, before and after; null where it changes none.
func _figures(entry: Dictionary, path: bool, room: float) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 8)
	card.add_child(row)  # In the tree, or it measures in another type.
	var own := _numbers({"skill": entry["signature"]} if path else entry)
	if path:
		row.add_child(Book.ink(entry["signature"]["name"], 17, UiStyle.INK, true))
	if own != "":
		var figures := Book.ink(own, 17, UiStyle.FADED)
		row.add_child(figures)
		if row.get_combined_minimum_size().x > room:
			Book.sized(figures, 16)
			if path:
				# A longer language's: the name gives way, never the numbers.
				var called := row.get_child(0) as Label
				called.custom_minimum_size.x = minf(Layout.words_width(called), room - figures.get_combined_minimum_size().x - 8.0)
				Layout.ellipsis(called)
	if not path and entry["kind"] != "active":
		var changes := Skills.change(GameState.hero, GameState.pack, entry)
		# Two of them a size smaller, so that both have room.
		var px := 17 if changes.size() > 1 else 18
		if changes.size() > 1:
			row.add_theme_constant_override("separation", 6)
		for change: Array in changes:
			var said: Array[Control] = [Book.ink(("· " if row.get_child_count() > 0 else "") + change[0], px - 1, UiStyle.FADED), Book.ink(change[2], px, UiStyle.GAIN, true)]
			# Before and after while it's to be learned; what it gives once it is.
			if entry["id"] not in GameState.hero.skill_nodes:
				var arrow := Book.drawn(Book.texture("arrow"), Vector2.ZERO)
				arrow.custom_minimum_size = arrow.size
				arrow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				said.insert(1, Book.ink(change[1], px, UiStyle.FADED, true))
				said.insert(2, arrow)
			for piece in said:
				row.add_child(piece)
			if row.get_combined_minimum_size().x > room:
				for piece in said:
					row.remove_child(piece)
					piece.free()
	if row.get_child_count() == 0:
		row.free()
		return null
	return row


## A skill's cost and punch, as the web prints it, a second's for one that
## lasts; what a heal restores and a ward takes in this hero's hands, its
## upgrades in; the cost alone for what has no number of its own.
func _numbers(entry: Dictionary) -> String:
	if not entry.has("skill"):
		return ""
	var skill := Skills.priced(GameState.hero, (entry["skill"] as Dictionary).duplicate())
	for known: Dictionary in Skills.hero_skills(GameState.hero):
		if known["key"] == entry.get("id", ""):
			skill = known
	var cost := "%s %s" % [skill["mpCost"], Skills.resource_label(GameState.hero.role_id)]
	if skill.get("hpCost", 0) > 0:
		cost += Text.t(" + %d HP") % skill["hpCost"]
	if skill["kind"] == "heal":
		return "%s · %s" % [Text.t("heals %d") % Skills.heal_power(GameState.hero, GameState.pack, skill), cost]
	if skill["kind"] == "self":
		return "%s · %s" % [Text.t("takes %d for you") % Skills.ward_power(GameState.hero, GameState.pack, skill), cost] if skill.has("ward") else cost
	var verb := "a second" if skill.has("field") else "damage to all" if skill.get("area", false) else "damage"
	return Text.t("%sx %s %s · %s") % [Text.decimal(float(skill["multiplier"])), Text.t(Skills.ABBR.get(skill["stat"], skill["stat"])), Text.t(verb), cost]


## The line at the card's foot, between its two lower corners.
func _foot_room() -> Rect2:
	return Book.box(_marks["card"]["button"]).grow_individual(24, 0, 24, 0)


## The card's foot: E and what it does to the chosen one, or why not yet.
func _foot(cell: Dictionary) -> void:
	var entry: Dictionary = cell["entry"]
	var does := ""
	if _claimable(cell):
		does = Text.t("walk this path")
	elif cell["kind"] == "node" and Skills.can_buy(GameState.hero, entry):
		does = Text.t("learn it for 1 point")
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 10)
	var room := _foot_room()
	row.position = room.position
	row.custom_minimum_size = room.size
	card.add_child(row)
	if does != "":
		if not Touch.enabled():
			var cap := UiStyle.keys("{key:interact}")
			cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			row.add_child(cap)
		row.add_child(UiStyle.strong(does, 18, UiStyle.LAMP))
		if cell["kind"] == "node" and Skills.FORGOT_SKILLS not in GameState.hero.forgot:
			# Until the shrine has done it once.
			row.position.y -= 9.0
			var back := Text.t("Not for good: the shrine gives points back.")
			card.add_child(Book.line(back, Vector2(room.get_center().x, room.end.y - 6.0) / Book.PX, Book.fitting(back, room.size.x - 40.0, [16, 15]), UiStyle.FADED, false, "center"))
		return
	var why := _stands(cell)
	row.add_child(Book.ink(why, Book.fitting(why, room.size.x, [18, 17, 16]), UiStyle.FADED))


## Where a skill or a path stands that E does nothing to: its key on the
## dock, or why it can't be learned or walked yet.
func _stands(cell: Dictionary) -> String:
	var entry: Dictionary = cell["entry"]
	if _docked_as(cell) != "":
		var key := _key_of(_docked_as(cell))
		return Text.t("On key %d: 1-6 moves it, %d takes it off.") % [key, key] if key > 0 else Text.t("Not on the dock - press 1-6 to put it on that key.")
	if cell["kind"] == "node":
		return Text.t("Already learned.") if entry["id"] in GameState.hero.skill_nodes else _why_not(entry)
	if entry["id"] in HeroRules.walked(GameState.hero):
		return Text.t("Walked")
	if GameState.hero.level < 5 * int(entry["tier"]):
		return Text.t("Needs level %d") % (5 * int(entry["tier"]))
	return Text.t("That path isn't yours to walk now.")


## The dock key (1-6) a skill sits on, 0 if none.
func _key_of(key: String) -> int:
	var index := Skills.dock_keys(GameState.hero).find(key)
	return index + 1 if index >= 0 and not Skills.docked(GameState.hero)[index].is_empty() else 0


func _claimable(cell: Dictionary) -> bool:
	if cell.is_empty() or cell["kind"] != "path":
		return false
	return Ranks.path_choices(GameState.hero).any(func(node: Dictionary) -> bool: return node["id"] == cell["entry"]["id"])


# ---- the keys -------------------------------------------------------------------------

## The keys along the desk, the card's page keys first while it runs long,
## in the caps of the hands on the game (PIX-487), and only those that act
## on the chosen one (PIX-484): E where it learns a skill or walks a path,
## 1-6 where a key can take it.
func _set_footer() -> void:
	var cell: Dictionary = cells.get(selected, {})
	var acts := ""
	if _claimable(cell):
		acts = "{key:interact}  walk      "
	elif cell.get("kind", "") == "node" and Skills.can_buy(GameState.hero, cell["entry"]):
		acts = "{key:interact}  learn      "
	if _docked_as(cell) != "":
		acts += "1-6  set key      "
	say_keys(Layout.footer_for(reader,
		"Arrows  choose      " + acts + "{key:forget}  forget      {key:skills} / Esc  close"))


func _hands_changed() -> void:
	_describe()


func _command(event: InputEvent) -> Callable:
	var command := Layout.paging(reader, event)
	if command.is_valid():
		return command
	if event.is_action_pressed("move_up"):
		command = _move.bind(Vector2i.UP)
	elif event.is_action_pressed("move_down"):
		command = _move.bind(Vector2i.DOWN)
	elif event.is_action_pressed("move_left"):
		command = _move.bind(Vector2i.LEFT)
	elif event.is_action_pressed("move_right"):
		command = _move.bind(Vector2i.RIGHT)
	elif event.is_action_pressed("interact"):
		command = _act
	elif Controls.own_pressed(event, "forget"):
		command = _forget
	else:
		for index in Skills.DOCK_SIZE:
			if event.is_action_pressed("skill_%d" % (index + 1)):
				command = _bind.bind(index)
	return command


## Says `text` at the card's foot, in the place of what E does.
func _tell(text: String) -> void:
	status.text = text
	_describe()


## F: forgetting (PIX-86) is the shrine's keeper's to do since PIX-331, one
## way to do it: F says who and where.
func _forget() -> void:
	_tell(Text.t("To forget, see %s at Pixelheim's shrine.") % Text.mid(Npcs.by_id(Skills.FORGETTER, [])["name"]))


## On a phone, the tap bar's own buttons (PIX-214): the next key for the
## chosen skill (1-6 by keyboard), and F's forgetting.
func _tap_actions() -> Array[Dictionary]:
	return [
		{"label": "Set key", "call": _bind_next},
		{"label": "Forget", "call": _forget},
	]


## The chosen skill onto the key after the one it's on: the first if none, and
## off the dock after the last.
func _bind_next() -> void:
	var cell: Dictionary = cells.get(selected, {})
	var key_id := "path" if cell.get("kind", "") == "path" else String(cell.get("entry", {}).get("id", ""))
	_bind(mini(_key_of(key_id), Skills.DOCK_SIZE - 1))


## What `cell` goes on a key as: a known active skill's id, "path" for the
## signature of the path walked last, "" for a card no key takes.
func _docked_as(cell: Dictionary) -> String:
	var hero := GameState.hero
	if cell.get("kind", "") == "node" and cell["entry"]["kind"] == "active" and cell["entry"]["id"] in hero.skill_nodes:
		return cell["entry"]["id"]
	if cell.get("kind", "") == "path" and not HeroRules.walked(hero).is_empty() and HeroRules.walked(hero)[-1] == cell["entry"]["id"]:
		return "path"
	return ""


## 1-6: the selected known skill (or the walked path's signature) onto that
## key, or off it if it's the one it is on.
func _bind(index: int) -> void:
	var cell: Dictionary = cells.get(selected, {})
	var key := _docked_as(cell)
	var name: String = "" if key == "" else (cell["entry"]["signature"]["name"] if key == "path" else cell["entry"]["name"])
	if key == "":
		_tell("Only a skill you know can go on a key.")
		return
	if GameState.training.dock_skill(key, index):
		Sound.play("skill_docked")
		status.text = Text.t("%s is on key %d.") % [name, index + 1] if _key_of(key) > 0 else Text.t("%s comes off key %s.") % [name, index + 1]
	_layout()


## To the place that lies that way on the page.
func _move(step: Vector2i) -> void:
	var to := _toward(selected, step)
	if to != selected:
		_choose(to)


## The place `step`'s way from `from`: the nearest ahead, one aside counted
## further, one on the same bough (or both on the climb) nearer; `from`
## itself where nothing lies that way.
func _toward(from: Vector2i, step: Vector2i) -> Vector2i:
	var best := from
	var least := INF
	for cell: Vector2i in cells:
		var way := _place(cell) - _place(from)
		var ahead := way.dot(Vector2(step))
		var aside := absf(way.dot(Vector2(step).orthogonal()))
		if ahead < 6.0 or aside > ahead * 2.2:
			continue
		var kin: bool = cells[cell]["kind"] == cells[from]["kind"] and (cell.x == from.x or cells[cell]["kind"] == "path")
		var far := (ahead + aside * 1.8) * (0.7 if kin else 1.0)
		if far < least:
			least = far
			best = cell
	return best


func _act() -> void:
	var cell: Dictionary = cells.get(selected, {})
	if cell.is_empty():
		return
	var entry: Dictionary = cell["entry"]
	status.text = ""
	if cell["kind"] == "path":
		if _claimable(cell) and _asked != entry["id"]:
			# No one undoes a path: the first E asks, the next walks it.
			_asked = entry["id"]
			_tell("For good. Once more to walk it.")
			return
		if GameState.training.choose_path(entry["id"]):
			Sound.play("path_chosen")
			_show(Skills.path_of(GameState.hero))
			if int(entry["tier"]) == 1:
				_grow_boughs()
			return
		else:
			status.text = "That path isn't yours to walk now."
	elif GameState.training.buy_skill_node(entry["id"]):
		Sound.play("skill_learned")
		status.text = _learned(entry)
		# The first skill bought names who can make the hero forget it (PIX-331).
		var scene := get_tree().current_scene as World
		if scene != null and scene.hud != null:
			scene.hud.hint("forget")
		_layout()
		_grow_in(selected)
		return
	elif entry["id"] in GameState.hero.skill_nodes:
		status.text = "Already learned."
	else:
		status.text = _why_not(entry)
	_layout()


## A skill just learned: the key it went on, or, the six taken, that one is
## theirs to choose.
func _learned(entry: Dictionary) -> String:
	if entry["kind"] != "active":
		return Text.t("Learned: %s.") % entry["name"]
	var key := _key_of(entry["id"])
	return Text.t("Learned: %s, on key %d.") % [entry["name"], key] if key > 0 else Text.t("%s: on which key? 1-6") % entry["name"]


## Why a node can't be learned yet, in the order the hero would fix it.
func _why_not(entry: Dictionary) -> String:
	var hero := GameState.hero
	if not Skills.on_tree(hero, entry):
		return Text.t("Grows on the path of %s") % HeroRules.path_node(entry["path"])["name"]
	if entry.has("requires") and entry["requires"] not in hero.skill_nodes:
		return Text.t("Learn %s first") % Skills.node(hero.role_id, entry["requires"])["name"]
	if hero.level < Skills.tier_level(entry):
		return Text.t("Needs level %d") % Skills.tier_level(entry)
	return Text.t("No skill points to spend")
