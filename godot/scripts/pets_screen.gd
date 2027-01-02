class_name PetsScreen
extends LedgerScreen
## areas: town screen
## Hortense's page (Pets), under two ribbons. The little ones: who is for sale,
## alive on the shop's straw with its five ages under it, the last still in
## pencil; then its coat, put on it at once; then its name, and E adopts it.
## The first dog or cat costs nothing. What comes with the village's later ages
## is one covered basket, and it moves. Beside you: who walks with the hero, or
## nobody; those who stay wait here.

const LITTLE := 0
const BESIDE := 1
const RIBBONS := ["The little ones", "Beside you"]
## What is asked under the first ribbon, one after the other.
enum {KIND, COAT, NAME}

## Where whoever is shown stands on the straw, and the line its ages stand on,
## in the page's pixels; how many of the screen's one of theirs is, in each.
const ON_STRAW := Vector2(96, 112)
const AGES_AT := Vector2(110, 160)
const ALIVE := 6.0
const SMALL := 2
## No animal grown up is drawn taller than the room over the straw.
const ROOM := 78.0
const AGES_WIDE := 178.0
## Its name's middle: over the little ones, the grown ones rise as high as it.
const NAME_AT := 59.0
## A head in its row, in the animal's own pixels.
const HEAD := Vector2(24, 22)
const BASKET := "basket"

var step := KIND
var kind := ""
var coat := ""
## Its name as it stands, and the field it is written in while it is.
var called := ""
var field: LineEdit


func _open() -> void:
	var town := GameState.settlement
	tab = BESIDE if Pets.on_sale(town).is_empty() and not _own().is_empty() else LITTLE
	super()


func _title() -> String:
	return "Hortense's little ones"


func _view() -> String:
	return "pets"


func _words_at() -> String:
	return "realm"


func _own() -> Array:
	return GameState.settlement.pets.get("own", {}).keys()


## Whoever the page shows: {id, age, coat, name}, {} for nobody.
func _shown_one() -> Dictionary:
	var town := GameState.settlement
	if step != KIND:
		return {"id": kind, "age": 0, "coat": String(rows[selected]["coat"]) if step == COAT and not rows.is_empty() else coat, "name": called if step == NAME else ""}
	if rows.is_empty() or not rows[selected].has("pet"):
		return {}
	var id: String = rows[selected]["pet"]
	if tab == BESIDE:
		var mine := Pets.kept(town, id)
		return {"id": id, "age": Pets.age(town, id), "coat": mine["coat"], "name": mine["name"]}
	return {"id": id, "age": 0, "coat": Pets.kind(id)["coats"][0]["id"], "name": ""}


func _info() -> String:
	var town := GameState.settlement
	if step == COAT:
		return Text.t("Same animal underneath. It's only a question of what you'll be brushing off your cloak.")
	if step == NAME:
		return Text.t("It won't come when you call it. But it'll know who you mean.")
	if tab == BESIDE:
		if _own().is_empty():
			return Text.t("Nobody walks with you yet. Whoever you adopt does, and those who stay wait here with me.")
		if PetHome.open(town):
			return Text.t("One at a time. Two of them argue. The others live at your castle now, by a bigger fire than mine. They still learn half as fast.")
		return Text.t("One at a time. Two of them argue. The others wait here, eat, and learn half as fast.")
	if Pets.on_sale(town).is_empty():
		return Text.t("You have one of each. I've stopped counting the hairs on your cloak.")
	return Text.t("The first one's free. After that you know what you're doing.") if Pets.price(town, Pets.on_sale(town)[0]["id"]) == 0 else Text.t("Everything here eats. I tell people that first, and they buy one anyway.")


func _intro() -> String:
	return ""


func _verb() -> String:
	return "" if resting or rows.is_empty() or not rows[selected]["enabled"] else String(rows[selected].get("verb", Text.t("this one")))


## The ribbons' keys before the one that leaves, and Esc a step back once one
## is being chosen.
func _footer() -> String:
	if field != null:
		return "Enter  name it      Esc  back"
	if step != KIND:
		return super().replace("Esc  close", "Esc  back")
	return super().replace("Esc  close", "{key:move_left}/{key:move_right}  tabs      Esc  close")


func _rows() -> Array[Dictionary]:
	if tab == BESIDE:
		return _beside()
	return _coats() if step == COAT else _named() if step == NAME else _little()


func _little() -> Array[Dictionary]:
	var town := GameState.settlement
	var out: Array[Dictionary] = []
	for one: Dictionary in Pets.on_sale(town):
		var id: String = one["id"]
		var price := Pets.price(town, id)
		var enough := GameState.pack.gold >= price
		out.append({
			"pet": id, "picture": head(id, 0, one["coats"][0]["id"]), "label": one["ages"][0], "enabled": enough, "why": Text.t("Not enough gold."),
			"line": one.get("does", ""), "words": Tracks.words()["each"].get(id, ""), "action": _ask_coat.bind(id),
		}.merged({"note": Text.t("FREE, the first one")} if price == 0 else {"cost": {"gold": price}}))
	if town.town_tier < Town.MAX_TIER:
		var says := Text.t("Not yet. It hasn't finished deciding what it is.")
		out.append({
			"pet": BASKET, "picture": WorldArt.texture("pets_yard", "basket_shut", 1), "label": Text.t("A covered basket"), "note": Text.t("NOT YET"),
			"enabled": false, "why": says, "words": says,
		})
	return out


func _coats() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for one: Dictionary in Pets.kind(kind)["coats"]:
		out.append({
			"coat": one["id"], "picture": head(kind, 0, one["id"]), "label": one["name"], "enabled": true, "action": _ask_name.bind(one["id"]),
			"line": Pets.kind(kind)["ages"][-1], "words": Text.t("What it will be, once it has walked far enough with you."),
		})
	return out


func _named() -> Array[Dictionary]:
	var price := Pets.price(GameState.settlement, kind)
	var adopt := {
		"picture": head(kind, 0, coat), "label": Text.t("Adopt %s") % called, "enabled": called != "", "why": Text.t("It needs a name."), "verb": Text.t("adopt"),
		"gold": price, "line": Pets.kind(kind).get("does", ""), "words": Text.t("The coat and the name are for life. The rest of it changes four times."), "action": _adopt,
	}
	return [
		adopt.merged({"note": Text.t("FREE, the first one")} if price == 0 else {"cost": {"gold": price}}),
		{"picture": head(kind, 0, coat), "label": Text.t("Give it another name"), "enabled": true, "verb": Text.t("write") if field == null else "", "words": Text.t("Sixteen letters at most. It won't learn more."), "action": _write},
	] as Array[Dictionary]


func _beside() -> Array[Dictionary]:
	var town := GameState.settlement
	var with := Pets.beside(town)
	var housed := PetHome.open(town)
	var out: Array[Dictionary] = []
	for id: String in _own():
		var mine := Pets.kept(town, id)
		var age := Pets.age(town, id)
		out.append({
			"pet": id, "picture": head(id, age, mine["coat"]), "label": mine["name"], "typed": true, "done": id == with, "enabled": id != with, "why": Text.t("%s is with you already.") % mine["name"],
			"note": Text.t("%s, level %d") % [Text.t(Pets.kind(id)["ages"][age]), Pets.level(town, id)],
			"words": "\n".join([_knows(id, age), Tracks.words()["swap" if id == with else "grown"] if id == with or age >= 2 else ""]).strip_edges(), "verb": Text.t("take"), "action": _take.bind(id),
		})
	if not out.is_empty():
		out.append({
			"label": Text.t("Nobody") if with == "" else (Text.t("Leave %s at the castle") if housed else Text.t("Leave %s here")) % Pets.kept(town, with)["name"], "note": Text.t("They all stay at the castle") if housed else Text.t("They all wait here"), "done": with == "", "enabled": with != "", "why": Text.t("Nobody is with you."),
			"words": Text.t("They'll be up there on the good rug. They won't miss you. That's what I'd say if you asked.") if housed else Text.t("They'll be here. They won't be sulking. That's what I'll tell you."), "verb": Text.t("go alone"), "action": _take.bind(""),
		})
	return out


## What `id` has learnt by `age`, by name; how it fights, for one with no trick.
func _knows(id: String, age: int) -> String:
	var names := Pets.tricks(id, age).map(func(trick: Dictionary) -> String: return trick["name"])
	return Pets.kind(id).get("does", "") if names.is_empty() else Text.t("Tricks: %s.") % ", ".join(names)


# ---- what E does -----------------------------------------------------------------------

func _to(next: int) -> void:
	step = next
	selected = 0
	first = 0
	_kept = ""


func _ask_coat(id: String) -> String:
	kind = id
	_to(COAT)
	return ""


func _ask_name(of: String) -> String:
	coat = of
	called = _proposed()
	_to(NAME)
	return ""


## The name put forward for one in this coat, in the language played.
func _proposed() -> String:
	var worn: Dictionary = Pets.kind(kind)["coats"].filter(func(one: Dictionary) -> bool: return one["id"] == coat)[0]
	return Text.t(String(worn.get("called", Pets.kind(kind)["ages"][0])))


## Paid, theirs, and out of the door with them: it comes up beside the hero
## as the book shuts.
func _adopt() -> String:
	var town := GameState.settlement
	GameState.pack.gold -= Pets.price(town, kind)
	Pets.adopt(town, kind, called, coat)
	GameState.pack_changed()
	GameState.save_now()
	Sound.play("fund")
	var world := get_parent() as World
	_to(KIND)
	close()
	if world != null:
		world.messages.flash(Text.t("%s is yours. It looks as if it thinks it's the other way round.") % called)
	return ""


func _take(id: String) -> String:
	var town := GameState.settlement
	Pets.take(town, id)
	GameState.save_now()
	Sound.play("fund")
	return Text.t("Nobody comes along.") if id == "" else Text.t("%s comes with you.") % Pets.kept(town, id)["name"]


# ---- its name ----------------------------------------------------------------------------

## The name over the straw turned into a field, the letters it had chosen, so
## the first typed takes their place. Enter keeps what is written.
func _write() -> String:
	field = name_field(called, Rect2(Vector2(NAME_AT - 55, 116) * Book.PX, Vector2(110, 14) * Book.PX))
	field.text_submitted.connect(func(_text: String) -> void: _written())
	field.focus_exited.connect(_written)
	book.add_child(field)
	field.grab_focus()
	field.select_all()
	return ""


## An animal's name as it is written, in the box `room` (AnimalScreen's too).
static func name_field(called_now: String, room: Rect2) -> LineEdit:
	var out := LineEdit.new()
	out.max_length = Pets.NAME_MOST
	out.text = called_now
	out.alignment = HORIZONTAL_ALIGNMENT_CENTER
	out.context_menu_enabled = false
	for state: String in ["normal", "focus", "read_only"]:
		out.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	out.add_theme_font_override("font", UiStyle.bold_font(true))
	out.add_theme_font_size_override("font_size", 26)
	for color: String in ["font_color", "font_selected_color", "caret_color"]:
		out.add_theme_color_override(color, UiStyle.LAMP)
	out.add_theme_color_override("selection_color", Color(UiStyle.LAMP, 0.18))
	out.position = room.position
	out.size = room.size
	# A LineEdit keeps Esc to itself and only stops writing, and the next E then
	# wrote what was left in it: here Esc gives back the name it had.
	out.gui_input.connect(func(event: InputEvent) -> void:
		if event.is_action_pressed("ui_cancel"):
			out.accept_event()
			out.text = called_now
			out.release_focus())
	return out


## What was written is its name; nothing at all leaves it the one it had.
func _written() -> void:
	if field == null:
		return
	var over := field
	field = null
	over.focus_exited.disconnect(_written)
	var said := Pets.name_of(over.text)
	called = said if said != "" else called
	over.queue_free()
	# Named, the choice goes to adopting it: kept on the pen, Enter wrote again.
	selected = 0
	_kept = ""
	_refresh()


func _command(event: InputEvent) -> Callable:
	if field != null:
		# The keys write; what reaches here (a pad's E) keeps the name.
		return _written if event.is_action_pressed("interact") or _closes_on(event) else Callable()
	if step != KIND and _closes_on(event):
		return _back
	if step == KIND:
		for by: int in [-1, 1]:
			if event.is_action_pressed("move_left" if by < 0 else "move_right"):
				return _switch.bind(wrapi(tab + by, 0, RIBBONS.size()))
	return super(event)


## A step back: the name to the coat, the coat to who.
func _back() -> void:
	_to(step - 1)
	status.text = ""
	Sound.play("ui_page")
	_refresh()


func _switch(index: int) -> void:
	if index == tab:
		return
	tab = index
	_to(KIND)
	resting = false
	status.text = ""
	Sound.play("ui_page")
	_refresh()
	draw_choice()


# ---- the straw, and the ages under it --------------------------------------------------------

func _refresh() -> void:
	super()
	show_ribbons(marks["options"]["tabs"], RIBBONS, _switch)
	word(sheet("tabs"), (marks["council"]["count"] as Dictionary).merged({"box": [224, 28.667, 182, 8]}, true), Text.t(["Which one?", "Which coat?", "What will you call it?"][step] if tab == LITTLE else "Who comes with you?"), UiStyle.FADED)


func _show_view() -> void:
	super()
	var on := sheet("view")
	if not rows.is_empty() and rows[selected].get("pet", "") == BASKET:
		_live(on, WorldArt.frames("pets_yard", "basket_shut", 1.6), WorldArt.foot("pets_yard", "basket_shut"), "")
		return
	var one := _shown_one()
	if one.is_empty():
		return
	var art := Pets.sheet(one["id"], one["age"], one["coat"])
	var said := FigureArt.about(art["sheet"])
	var alive := _live(on, Figures.frames(art), Vector2(said["foot"][0], said["foot"][1]), "idle", ALIVE if tab == LITTLE else close_on(one["id"], one["coat"]))
	Pet.script_of(one["id"]).adorn(alive, one["age"], one["coat"])
	if one["name"] != "" and field == null:
		on.add_child(Book.line(one["name"], Vector2(NAME_AT, 122), 26, UiStyle.INK, true, "center"))
	_ages(on, one)


## `frames` playing on the straw, its foot on `ON_STRAW`; still with Reduce
## motion.
func _live(on: Control, frames: SpriteFrames, foot: Vector2, does: String, large := ALIVE) -> AnimatedSprite2D:
	var alive := AnimatedSprite2D.new()
	alive.name = "alive"
	alive.sprite_frames = frames
	alive.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	alive.centered = false
	alive.offset = -foot
	alive.scale = Vector2.ONE * large
	alive.position = ON_STRAW * Book.PX
	alive.animation = Figures.pick(frames, does, "down") if does != "" else frames.get_animation_names()[0]
	if not GameState.settings.reduce_motion:
		alive.play()
	on.add_child(alive)
	return alive


## Its five ages in a row, closer together where they are wide: what it is and
## was in its colours, what it will be in pencil.
func _ages(on: Control, one: Dictionary) -> void:
	var pictures: Array[Texture2D] = []
	var wide := 0.0
	for age in Pets.AGES:
		pictures.append(body_of(one["id"], age, one["coat"]))
		wide += pictures[-1].get_width()
	var gap := minf(8.0, (AGES_WIDE * Book.PX / SMALL - wide) / (Pets.AGES - 1.0))
	var x := AGES_AT.x * Book.PX - (wide + gap * (Pets.AGES - 1)) * SMALL / 2.0
	for age in Pets.AGES:
		var picture := pictures[age]
		var drawn := Book.drawn(picture if age <= int(one["age"]) else SkillsScreen.pencilled(picture, "far"), Vector2.ZERO, SMALL)
		drawn.name = "age_%d" % age
		drawn.position = Vector2(roundf(x), AGES_AT.y * Book.PX - picture.get_height() * SMALL)
		on.add_child(drawn)
		x += (picture.get_width() + gap) * SMALL


## How close `id` is drawn on its straw, its five ages alike, so that it grows
## there as it does out in the world: as close as the whole of its last one has
## room for under the rafters.
static func close_on(id: String, coat_id: String) -> float:
	var art := Pets.sheet(id, Pets.AGES - 1, coat_id)
	var frames := Figures.frames(art)
	var tall := FigureArt.GROUND - Ink.crown(frames, [Figures.pick(frames, "idle", "down")], Vector2(0, Figures.lift(art)))
	return clampf(floorf(ROOM * Book.PX / tall), 1.0, ALIVE)


## `id` at `age` standing, cut to what is drawn of it; `faced`, to its face,
## where its sheet knows something that stands over it (a bear's boughs).
static func body_of(id: String, age: int, coat_id: String, faced := false) -> Texture2D:
	var art := Pets.sheet(id, age, coat_id)
	var frames := Figures.frames(art)
	var whole := frames.get_frame_texture(Figures.pick(frames, "idle", "down"), 0)
	var face: Array = FigureArt.about(art["sheet"]).get("face", [])
	return Ink.part(whole, Rect2(Vector2(face[0], face[1]), HEAD) if faced and not face.is_empty() else Rect2(Ink.used(whole)))


## Its head, for its row: whole while it is little. From its ears down: a tail
## may rise higher behind.
static func head(id: String, age: int, coat_id: String) -> Texture2D:
	var body := body_of(id, age, coat_id, true)
	var size := Vector2(minf(HEAD.x, body.get_width()), minf(HEAD.y, body.get_height()))
	return Ink.part(body, Rect2(Vector2(body.get_width() - size.x, minf(Pet.ears(body, int(size.x)), body.get_height() - size.y)), size))
