class_name UiStyle
## areas: screen
## The game's one look (PIX-138): the courier's papers, by the hand that drew
## the field book. A big sheet in leather corners lies on the courier's table;
## a small box is a note pinned over the dimmed world. On them rows ruled off
## in dashes, cards, stamps for an item's place, labels for buttons;
## brown-black ink for text and rubric red, the scribes' red, for whatever has
## focus: a ribbon for a tab or a button, a ring of the pen round a row. On
## the dark around them text is cream and focus gold.
## The pieces are assets/ui/desk/, drawn by tools/desk_art.py; the small ones
## of the HUD are drawn here from the palette at 1x and shown at UI_SCALE, so
## the chrome sits on a pixel grid like the world does.
## Type (PIX-533): what is read is Alegreya (and Bold), a book's serif cut
## for the screen by tools/type_cut.py, at whole pixels, 20 on the canvas or
## 30 for screen titles and what is read across the room: grey antialiased,
## light hinting (its x-height and baseline on the pixel grid), its line box
## cut to the pixel face's (22, 33), so every row keeps the room it was laid
## out for; the story's title cards are Alegreya Bold too, at TITLE or
## TITLE_SMALL (`titled`, PIX-534).
## Pixel type stays where a smooth face can't go: the PIXELHEIM logo (Press
## Start 2P, `logo_font`), and Pixeloid Sans Bold (`pixel_font`) for the
## keycaps' letters (pixel art like their caps, the arrows too). The
## words floating over the world are Alegreya Bold too (PIX-549, WorldFx), at
## the label scale. All OFL.

## Canvas pixels per pixel of UI art.
const UI_SCALE := 2
## The pixel fonts' own pixel sizes: what fixed-size rendering scales from.
const BODY_PX := 9
const LOGO_PX := 8
## Text on the canvas: what's read, and what's read at a glance.
const TEXT := 20
const BIG := 30
## Alegreya's line box cut (top, bottom) to Pixeloid's (PIX-533): its ascent
## and descent are 21 and 8 at TEXT, 31 and 11 at BIG; cut, 18 and 4 (22) and
## 27 and 6 (33), the boxes every page was laid out for, baseline and all.
## The spacing is in pixels whatever the size, so each size has its own.
const TRIM := Vector2i(-3, -4)
const TRIM_BIG := Vector2i(-4, -5)
## A title card's words (PIX-534: a chapter's title, the dawn's, a
## cutscene's name), read once across the room: Alegreya Bold in its own line
## box, the smaller for a line too long for the larger.
const TITLE := 60
const TITLE_SMALL := 44

## The dark: outlines, shadows, and what the world dims to behind a screen.
const NIGHT := Color("1c120a")
const BACKDROP := Color(0.08, 0.05, 0.03)
## The page: a window's parchment, a row's or slot's darker sheet, its inked rim.
const WINDOW := Color("ead6a6")
const CARD := Color("dcc391")
const RIM := Color("a8854e")
## The frame: the shop signs' wood, and brass for the studs.
const WOOD_LIGHT := Color("b47c44")
const WOOD := Color("8c5a2e")
const WOOD_DARK := Color("5e3b1d")
const BRASS_LIGHT := Color("f6dc8a")
const BRASS := Color("d9a441")
const BRASS_DARK := Color("8a6420")
## Text on the page: ink, faded ink, and rubric red for focus.
const INK := Color("3a2414")
const FADED := Color("7d5f3e")
const LAMP := Color("b03a1e")
## Text on the dark (titles over the dimmed world, key footers, the title
## screen): cream, dusk, and gold for focus.
const CREAM := Color("f3e6c4")
const DUSK := Color("c9b48a")
const GOLD := Color("f2c14e")
## A keycap's lit edge and shaded side (PIX-193).
const KEY_LIGHT := Color("fffaea")
const KEY_SHADE := Color("e2cfa2")
## Arrow keys by name, as their caps read.
const ARROWS := {"Up": "↑", "Down": "↓", "Left": "←", "Right": "→"}
## Rarity, inked: fine pieces in blue, epic in purple.
const FINE := Color("1f5a9a")
const EPIC := Color("6e2d8c")
## A number up on what's worn, inked green (PIX-336); down is LAMP.
const GAIN := Color("2f6b22")
## Every screen's pages alike (PIX-388): words and lists stand INSET inside
## a page's edge, clear of the rule inked round it (12 px in) and of its
## leather corners; pages side by side stand GAP apart; a plank, keyed or
## not, is PLANK tall.
const INSET := 24
const GAP := 16
const PLANK := 44

static var _frames := {}
static var _logo_font: FontFile
static var _pixel: FontFile
## Alegreya's cuts by weight and size ("bold big"), each with its trim.
static var _type: Dictionary[String, Font] = {}
## Alegreya's two weights as set to draw (_smooth_font), bold or not.
static var _faces: Dictionary[bool, FontFile] = {}

## The desk's pieces (tools/desk_art.py), by the names desk.json gives them.
const DESK := "res://assets/ui/desk/"
static var _pieces := {}


## Once, before any screen is built: the body font (the project's default,
## gui/theme/custom_font) is set up as above, and a control nobody sized
## reads in it at TEXT.
static func setup() -> void:
	ThemeDB.fallback_font = body_font()
	ThemeDB.fallback_font_size = TEXT
	var root := (Engine.get_main_loop() as SceneTree).root
	if root.theme == null:
		root.theme = Theme.new()
	root.theme.default_font = body_font()
	root.theme.default_font_size = TEXT
	# Tooltips and scrollbars (PIX-384) go in the engine's own theme: the
	# root's stops at a CanvasLayer, and every screen is one.
	var engine := ThemeDB.get_default_theme()
	# It took the project's font as the bare file, untrimmed, at 16 (PIX-533).
	engine.default_font = body_font()
	engine.default_font_size = TEXT
	# Godot's type names, spelt so tools/i18n.py doesn't take them for words.
	var tip := "tooltip_label".to_pascal_case()
	engine.set_stylebox("panel", "tooltip_panel".to_pascal_case(), tooltip())
	engine.set_font("font", tip, body_font())
	engine.set_font_size("font_size", tip, TEXT)
	engine.set_color("font_color", tip, INK)
	engine.set_color("font_shadow_color", tip, Color(0, 0, 0, 0))
	# A grabber long enough to catch on the longest list (the changelog's).
	for bar: String in ["VScrollBar", "HScrollBar"]:
		engine.set_stylebox("scroll", bar, _piece("rail"))
		engine.set_stylebox("scroll_focus", bar, _piece("rail"))
		engine.set_stylebox("grabber", bar, _rail(BRASS_LIGHT, BRASS, 24))
		engine.set_stylebox("grabber_highlight", bar, _rail(KEY_LIGHT, BRASS_LIGHT, 24))
		engine.set_stylebox("grabber_pressed", bar, _rail(BRASS, BRASS_DARK, 24))
	Input.set_custom_mouse_cursor(cursor(), Input.CURSOR_ARROW, ARROW_TIP)
	Input.set_custom_mouse_cursor(cursor(true), Input.CURSOR_POINTING_HAND, HAND_TIP)


## A tooltip (PIX-384): a slip of card, its words in ink.
static func tooltip() -> StyleBoxTexture:
	return _piece("tooltip")


## A scrollbar's grabber (PIX-384), four art pixels across (its content
## margins make it 8 on the canvas, as its rail's do): a `lit` column and a
## `face` one in the dark outline, at least `length` long. Slim, so the rows
## beside it keep their room (Layout.spills).
static func _rail(lit: Color, face: Color, length := 8) -> StyleBoxTexture:
	var key := "rail_%s_%s" % [lit.to_html(), face.to_html()]
	if not _frames.has(key):
		var art := Image.create(4, 4, false, Image.FORMAT_RGBA8)
		art.fill(face)
		art.set_pixel(1, 1, lit)
		art.set_pixel(1, 2, lit)
		_ring(art, 0, NIGHT, true)
		_frames[key] = _texture(art)
	var style := _style(_frames[key], 1, 0)
	style.content_margin_top = length / 2.0
	style.content_margin_bottom = length / 2.0
	return style


## The mouse (PIX-384), pixel art like the marks, shown at UI_SCALE: a brass
## arrow, and a brass hand over a button, in the dark outline. Rows of
## letters: o the outline, x brass (lit on its left, shaded on its right and
## underside), . clear.
const ARROW := [
	"o.........",
	"oo........",
	"oxo.......",
	"oxxo......",
	"oxxxo.....",
	"oxxxxo....",
	"oxxxxxo...",
	"oxxxxxxo..",
	"oxxxxxxxo.",
	"oxxxxxoooo",
	"oxxoxxo...",
	"oxo.oxxo..",
	"oo..oxxo..",
	".....oxxo.",
	".....oxxo.",
	"......oo..",
]
const HAND := [
	".....oo.......",
	"....oxxo......",
	"....oxxo......",
	"....oxxooo....",
	"....oxxoxxooo.",
	"....oxxoxxoxxo",
	".oo.oxxoxxoxxo",
	"oxxooxxxxxxxxo",
	"oxxxoxxxxxxxxo",
	".oxxxxxxxxxxxo",
	".oxxxxxxxxxxxo",
	"..oxxxxxxxxxo.",
	"..oxxxxxxxxxo.",
	"...ooooooooo..",
]
## Where each clicks, in canvas pixels on its art: the arrow's point, the
## middle of the fingertip.
const ARROW_TIP := Vector2i(0, 0)
const HAND_TIP := Vector2i(11, 0)


## The arrow, or the `hand`, as Input.set_custom_mouse_cursor takes it: at
## most 32 pixels a side, which every browser shows. An Image, not a
## texture: the display server keeps it past the renderer's shutdown, and a
## texture there leaked at exit.
static func cursor(hand := false) -> Image:
	var key := "cursor_%s" % hand
	if not _frames.has(key):
		var rows: Array = HAND if hand else ARROW
		var brass := func(x: int, y: int) -> bool:
			return y >= 0 and y < rows.size() and x >= 0 and x < String(rows[y]).length() and rows[y][x] == "x"
		var art := Image.create(String(rows[0]).length(), rows.size(), false, Image.FORMAT_RGBA8)
		art.fill(Color(0, 0, 0, 0))
		for y in rows.size():
			for x in String(rows[y]).length():
				if rows[y][x] == "o":
					art.set_pixel(x, y, NIGHT)
				elif rows[y][x] == "x":
					var shaded: bool = not brass.call(x + 1, y) or not brass.call(x, y + 1)
					art.set_pixel(x, y, BRASS_LIGHT if not brass.call(x - 1, y) else BRASS_DARK if shaded else BRASS)
		art.resize(art.get_width() * UI_SCALE, art.get_height() * UI_SCALE, Image.INTERPOLATE_NEAREST)
		_frames[key] = art
	return _frames[key]


static func _pixel_font(font: FontFile, pixels: int) -> FontFile:
	font.antialiasing = TextServer.FONT_ANTIALIASING_NONE
	font.hinting = TextServer.HINTING_NONE
	font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	font.fixed_size = pixels
	font.fixed_size_scale_mode = TextServer.FIXED_SIZE_SCALE_INTEGER_ONLY
	return font


static func label(text: String, font_size: int, color: Color, at := Vector2.ZERO) -> Label:
	var node := Label.new()
	node.text = text
	node.position = at
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_theme_color_override("font_color", color)
	sized(node, font_size)
	return node


## The type a size asks for (see above), on any control: TEXT below 24,
## BIG from 24.
static func sized(node: Control, font_size: int, bold := false) -> Control:
	var big := font_size >= 24
	node.add_theme_font_override("font", bold_font(big) if bold else body_font(big))
	node.add_theme_font_size_override("font_size", BIG if big else TEXT)
	return node


## The size for what's read at length - dialogue, story, hints, the log
## (PIX-160): the big type when the player asked for large reading text.
static func reading(font_size: int) -> int:
	return BIG if GameState.settings.large_text else font_size


## How long a passing line stays to be read (PIX-211): fifteen characters a
## second, the subtitle norm, never under 2.5 s nor (before large text's
## half again) over 12 s.
static func reading_seconds(text: String) -> float:
	return clampf(text.length() / 15.0, 2.5, 12.0) * (1.5 if GameState.settings.large_text else 1.0)


## A label in the bold cut (names, amounts, what a row is).
static func strong(text: String, font_size: int, color: Color, at := Vector2.ZERO) -> Label:
	var node := label(text, font_size, color, at)
	sized(node, font_size, true)
	return node


## Alegreya at TEXT, or `big` at BIG: each size's face carries its own trim,
## so draw it at that size (`sized` keeps the two together).
static func body_font(big := false) -> Font:
	return _cut(false, big)


static func bold_font(big := false) -> Font:
	return _cut(true, big)


## Alegreya Bold for a title card, at TITLE or TITLE_SMALL only (`titled`):
## the bare face, its own line box, since a card stands alone on the screen.
static func title_font() -> Font:
	return _smooth_font(true)


## A title card's type on a label: TITLE, or TITLE_SMALL with `small`.
static func titled(node: Control, small := false) -> Control:
	node.add_theme_font_override("font", title_font())
	node.add_theme_font_size_override("font_size", TITLE_SMALL if small else TITLE)
	return node


static func _cut(bold: bool, big: bool) -> Font:
	var key := "%s %s" % [bold, big]
	if not _type.has(key):
		var cut := FontVariation.new()
		cut.base_font = _smooth_font(bold)
		var trim := TRIM_BIG if big else TRIM
		cut.spacing_top = trim.x
		cut.spacing_bottom = trim.y
		_type[key] = cut
	return _type[key]


## An Alegreya file set to draw smooth on the pixel grid: grey, light hinting,
## whole pixels; the arrows it lacks drawn by the pixel face of its weight.
## Set once a weight (PIX-603): its fallbacks given again, each cut's first
## use (the big bold of a place's card, at a line between two maps) had every
## label in the face shaped and laid out anew in that frame, 7.5 ms of the
## web's hand-over and most of the frame after.
static func _smooth_font(bold: bool) -> FontFile:
	if not _faces.has(bold):
		var font: FontFile = load("res://assets/fonts/Alegreya-Bold.ttf" if bold else "res://assets/fonts/Alegreya-Regular.ttf")
		font.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
		font.hinting = TextServer.HINTING_LIGHT
		font.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
		var pixel := pixel_font() if bold else _pixel_font(load("res://assets/fonts/PixeloidSans.ttf"), BODY_PX)
		font.fallbacks = [pixel] as Array[Font]
		_faces[bold] = font
	return _faces[bold]


## Pixeloid Sans Bold at its own 9 px, scaled whole (PIX-533): the
## keycaps' letters and the interaction marks, pixel art like their caps
## (the arrows too), and the bold face's fallback.
static func pixel_font() -> FontFile:
	if _pixel == null:
		_pixel = _pixel_font(load("res://assets/fonts/PixeloidSans-Bold.ttf"), BODY_PX)
	return _pixel


## A framed surface. Screens describe it by colour and padding, as they
## always have; what it is drawn as follows from that:
## - a rubric rim is focus: lit, and ringed by the pen (the ring alone, chalked
##   on the dark in gold, when it has no fill: Options' tabs);
## - a roomy padding (12 or more) with the card fill is a window;
## - the card fill whole is a card, half of it a row of a list, ruled off in
##   dashes, any other share an empty place, pencilled (a slot with no hero, a
##   skill not learned), so none of them is told by its tone alone;
## - anything else is a card in its own fill and rim (a clear rim, no frame).
static func box(fill: Color, rim: Color, padding := 8) -> StyleBox:
	if rim == LAMP:
		var lit := _piece("card_chosen" if fill.a > 0.0 else "ring", padding)
		lit.set_meta("chosen", true)  # what play.py's `focus` reads (PlayBridge.chosen)
		return lit
	if padding >= 12 and fill == CARD:
		return window(padding)
	if fill == CARD:
		return _piece("card_read" if rim == WOOD_DARK else "card", padding)
	if fill.a > 0.0 and Color(fill, 1.0) == CARD:
		return _piece("row" if is_equal_approx(fill.a, 0.5) else "card_empty", padding)
	return _style(_card(fill, rim), 2, padding)


## A sheet of paper, or a small box's note (padding up to 12: the nameplate,
## the dock's menu): its words keep off its edge.
static func window(padding := 16) -> StyleBox:
	var sheet := Sheet.new()
	sheet.set_content_margin_all(maxf(padding, 22.0 if padding == 0 or padding > 12 else 20.0))
	return sheet


## Paper cut to the size it is asked for, out of one big stained piece, so no
## stain is stretched, cut short or met by its twin; then its edge laid over
## it. A sheet has a leaf under it and leather at its corners; one smaller
## than PAGE either way is a note, its foot torn, under a pin.
class Sheet extends StyleBox:
	const PAGE := Vector2(480, 140)

	func _draw(item: RID, rect: Rect2) -> void:
		var note := rect.size.x < PAGE.x or rect.size.y < PAGE.y
		UiStyle._piece("note_under" if note else "sheet_under").draw(item, rect)
		var paper := UiStyle.desk("paper")
		# The torn foot and the chipped edge are drawn with the edge: the paper
		# stops short of them.
		var cut := rect.grow_individual(0, 0, 0, -6) if note else rect.grow(-UI_SCALE)
		# From another part of the paper by its size, so two pages side by side
		# aren't stained alike. shortcut: a sheet is no larger than paper.png
		# (1280 by 736), a larger screen's needs a larger paper.
		var spare := (paper.get_size() - cut.size).max(Vector2.ZERO)
		var from := Vector2(fmod(rect.size.x * 37.0 + rect.size.y * 11.0, spare.x + 1.0), fmod(rect.size.x * 13.0 + rect.size.y * 29.0, spare.y + 1.0))
		paper.draw_rect_region(item, cut, Rect2((from / UI_SCALE).floor() * UI_SCALE, cut.size))
		# A cup stood half off it (not off a page beside another's edge).
		if rect.size.x > 540 and rect.size.y > 300:
			var cup := UiStyle.desk("cup")
			var seen := Rect2(rect.end - Vector2(90, 58), cup.get_size()).intersection(rect.grow(-UI_SCALE))
			cup.draw_rect_region(item, seen, Rect2(Vector2.ZERO, seen.size))
		UiStyle._piece("note_edge" if note else "sheet_edge").draw(item, rect)
		if note:
			var pin := UiStyle.desk("pin")
			pin.draw(item, Vector2(roundf(rect.get_center().x - pin.get_width() / 2.0), rect.position.y - 8.0))
			return
		var leather := UiStyle.desk("corners")
		var side := Vector2.ONE * leather.get_height()
		var out := rect.grow(4)
		for i in 4:
			var at := out.position + (out.size - side) * Vector2(i % 2, int(i > 1))
			leather.draw_rect_region(item, Rect2(at, side), Rect2(Vector2(side.x * i, 0), side))


## A page laid behind a screen's content, `rect` in canvas pixels: the
## window, not a container, so rows and words already placed sit on it.
static func page(rect: Rect2) -> Panel:
	var node := Panel.new()
	node.position = rect.position
	node.size = rect.size
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_theme_stylebox_override("panel", window(0))
	return node


## A card, row or slot: its fill inside a one-pixel rim and the outline.
static func _card(fill: Color, rim: Color) -> ImageTexture:
	var key := "card %s %s" % [fill.to_html(), rim.to_html()]
	if not _frames.has(key):
		var art := Image.create(8, 8, false, Image.FORMAT_RGBA8)
		art.fill(fill)
		if rim.a > 0.0:
			# Inked onto the page: the rim is the line, no outline beyond it.
			_ring(art, 0, rim, true)
		_frames[key] = _texture(art)
	return _frames[key]


## One square ring of pixels `inset` in from the edge; `rounded` leaves its
## four corners clear.
static func _ring(art: Image, inset: int, color: Color, rounded: bool) -> void:
	var last := art.get_width() - 1 - inset
	for i in range(inset, last + 1):
		for cell: Vector2i in [Vector2i(i, inset), Vector2i(i, last), Vector2i(inset, i), Vector2i(last, i)]:
			art.set_pixelv(cell, color)
	if rounded:
		for corner: Vector2i in _corners(art, inset):
			art.set_pixelv(corner, Color(0, 0, 0, 0))


static func _corners(art: Image, inset: int) -> Array[Vector2i]:
	var last := art.get_width() - 1 - inset
	return [Vector2i(inset, inset), Vector2i(last, inset), Vector2i(inset, last), Vector2i(last, last)]


## UI art blown up to UI_SCALE, pixel for pixel.
static func _texture(art: Image) -> ImageTexture:
	art.resize(art.get_width() * UI_SCALE, art.get_height() * UI_SCALE, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(art)


static func _style(texture: Texture2D, border: int, padding: int) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = texture
	style.texture_margin_left = border * UI_SCALE
	style.texture_margin_top = border * UI_SCALE
	style.texture_margin_right = border * UI_SCALE
	style.texture_margin_bottom = border * UI_SCALE
	style.set_content_margin_all(maxi(padding, border * UI_SCALE + 2))
	return style


## A picture of the desk's by its name, kept: one a `_draw` loads and lets go
## is freed before it is on the screen.
static func desk(name: String) -> Texture2D:
	if not _frames.has(name):
		_frames[name] = load(DESK + name + ".png")
	return _frames[name]


## A piece of the desk as a nine-slice, its middle repeated, never stretched.
## Its content margins keep words off its frame (`padding`, when roomier,
## wins).
static func _piece(name: String, padding := 0) -> StyleBoxTexture:
	if _pieces.is_empty():
		_pieces = JSON.parse_string(FileAccess.get_file_as_string(DESK + "desk.json"))["pieces"]
	var entry: Dictionary = _pieces[name]
	var style := StyleBoxTexture.new()
	style.texture = desk(name)
	for side in 4:
		style.set_texture_margin(side, entry["margins"][side])
		style.set_content_margin(side, maxf(entry["content"][side], padding))
		style.set_expand_margin(side, entry["expand"][side])
	style.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	style.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	return style


## Words on a plank or a tab: ink on its label or its linen, the page's
## white on the red ribbon of the one lit.
static func plank_ink(lit: bool) -> Color:
	return KEY_LIGHT if lit else INK


## A tab (PIX-385: the journal's, the dialogue's name): a ribbon
## sewn to the head of the page, the `chosen` one red, taller, its end cut. Its
## words stand 2 px further in on the left and 3 on the right (PIX-533):
## a smooth face's last letter has no trailing pixel. No more: the pack's eight
## French tabs must still end INSET clear of the page's corner.
static func tab(chosen: bool, padding := 6) -> StyleBoxTexture:
	var style := _piece("tab_selected" if chosen else "tab", padding)
	style.content_margin_left += 2
	style.content_margin_right += 3
	return style


## A button that is a tab (the pack's, the counter's): lit under the mouse,
## dimmed when it can't be chosen (PIX-388: it fell back to the button's dark
## plank).
static func tab_button(button: Button, chosen: bool) -> void:
	focus(button, chosen)
	button.add_theme_stylebox_override("normal", tab(chosen))
	for state: String in ["hover", "pressed"]:
		button.add_theme_stylebox_override(state, tab(true))
		button.add_theme_color_override("font_%s_color" % state, plank_ink(true))
	var dimmed := tab(false)
	dimmed.modulate_color = Color(1, 1, 1, 0.55)
	button.add_theme_stylebox_override("disabled", dimmed)


## A key's small cap on a frame's edge (PIX-388): a skill's key over its
## stamp, a tab's count. 20 tall whatever it says, its words, whose line is
## taller than their letters, on the face.
static func tag(text: String) -> Panel:
	var node := Panel.new()
	node.add_theme_stylebox_override("panel", _piece("cap"))
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var words := label("", 12, INK)
	words.add_theme_font_override("font", title_font())
	words.add_theme_font_size_override("font_size", 14)
	words.name = "words"
	# Already the player's: a key, a number, a word put through Text.t.
	words.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	words.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	words.offset_bottom = -3
	words.grow_vertical = Control.GROW_DIRECTION_BOTH
	node.add_child(words)
	tag_text(node, text)
	return node


## A tag's words, changed: it widens to them (a pad's "LB" over a "1").
static func tag_text(node: Panel, text: String) -> void:
	var words := node.get_node("words") as Label
	words.text = text
	node.custom_minimum_size = Vector2(ceilf(maxf(22.0, words.get_minimum_size().x + 10.0) / 2.0) * 2.0, 22.0)


## One of Shade's 16 px icons at 2x in a row too low for it (PIX-442): a
## square of `room` the row's height keeps to, the icon over the row's
## padding; the room empty for a row with none, so names keep one edge.
static func row_icon(texture: Texture2D, room := 24.0) -> Control:
	var cell := Control.new()
	cell.custom_minimum_size = Vector2(room, room)
	cell.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var art := TextureRect.new()
	art.texture = texture
	art.size = Vector2(32, 32)
	art.position = (Vector2(room, room) - art.size) / 2.0
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.add_child(art)
	return cell


## A slot that holds an icon (PIX-385: what's worn): a stamp, its ground and
## frame in its `colourway` ("" plain, "ready", "spent", "focus", "fine" or
## "epic"), the rare ones marked in their corners too.
static func slot(colourway := "") -> StyleBoxTexture:
	return _piece("slot_" + colourway if colourway != "" else "slot")


## A bar's frame, the boss's and the dock's (PIX-385): a tube held in brass.
static func bar_frame() -> StyleBoxTexture:
	return _piece("bar_frame")


## Clickable twins of key commands; keyboard focus stays with the screen.
## A command's words after its key, as the player's keyboard names it
## (PIX-201): keyed("{key:interact}", "Play") reads "E  Play".
static func keyed(key: String, text: String) -> String:
	return "%s  %s" % [Controls.shown(key), text]


## `key`, when given, stands on a keycap inside the plank (PIX-213), not
## spelled out in the words.
static func button(text: String, action: Callable, key := "") -> Button:
	var node := Button.new()
	node.text = text
	node.focus_mode = Control.FOCUS_NONE
	node.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	sized(node, TEXT)
	focus(node, false)
	node.add_theme_color_override("font_disabled_color", Color(FADED, 0.7))
	node.pressed.connect(action)
	if key != "":
		button_keyed(node, key, text)
	return node


## A plank button's key on a keycap and its words beside it (PIX-213);
## called again, it changes them. Dimmed with the button when it's off.
## PLANK tall like every plank (PIX-388), the cap inside its face rather
## than growing the plank round it (a slim one, PIX-395).
static func button_keyed(node: Button, key: String, text: String) -> void:
	var frame := plank(false, 6)
	var sides := frame.content_margin_left + frame.content_margin_right
	var row: HBoxContainer = node.get_node_or_null("keyed")
	if row == null:
		row = HBoxContainer.new()
		row.name = "keyed"
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 8)
		# A plank's face is 22 px between its trims (PIX-395): a slim cap.
		var cap := keycap("", true, true)
		cap.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(cap)
		var words := label("", TEXT, plank_ink(false))
		words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		# A smooth face's last letter has no trailing pixel (PIX-533): the words
		# keep 3 px off the frame, as the cap's own edge keeps off it.
		var tail := StyleBoxEmpty.new()
		tail.content_margin_right = 3
		words.add_theme_stylebox_override("normal", tail)
		row.add_child(words)
		node.add_child(row)
		row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		row.offset_left = frame.content_margin_left
		row.offset_right = -frame.content_margin_right
		node.draw.connect(func() -> void:
			row.modulate.a = 0.6 if node.disabled else 1.0
			# Held down, the label's face drops a row and the cap goes with it.
			var drop := 1.0 if node.get_draw_mode() in [BaseButton.DRAW_PRESSED, BaseButton.DRAW_HOVER_PRESSED] else 0.0
			row.offset_top = drop
			row.offset_bottom = drop)
		# The plank fits its cap and words once they're measured (in the tree).
		row.minimum_size_changed.connect(func() -> void: node.custom_minimum_size = Vector2(row.get_combined_minimum_size().x + sides, PLANK))
	node.text = ""
	keycap_text(row.get_child(0) as PanelContainer, Controls.shown(key))
	(row.get_child(1) as Label).text = text
	node.custom_minimum_size = Vector2(row.get_combined_minimum_size().x + sides, PLANK)


## A button with focus (the chosen tab or menu line): a red ribbon, under
## the mouse, pressed and (faded) when it can't be, so its words are always
## the ones for its face.
static func focus(button: Button, on := true) -> void:
	button.set_meta("chosen", on)  # what play.py's `focus` reads (PlayBridge.chosen)
	button.add_theme_stylebox_override("normal", _piece("button_chosen", 6) if on else plank(false, 6))
	button.add_theme_stylebox_override("hover", _piece("button_chosen", 6) if on else plank(true, 6))
	button.add_theme_stylebox_override("pressed", _piece("button_chosen_pressed" if on else "button_pressed", 6))
	var off := _piece("button_chosen", 6) if on else plank(false, 6, true)
	off.modulate_color = Color(1, 1, 1, 0.6 if on else 1.0)
	button.add_theme_stylebox_override("disabled", off)
	button.add_theme_color_override("font_color", plank_ink(on))
	for state: String in ["font_hover_color", "font_pressed_color"]:
		button.add_theme_color_override(state, plank_ink(true) if on else LAMP)
	# A keyed plank's words are a label of their own (PIX-213): they light too.
	var row := button.get_node_or_null("keyed")
	if row != null:
		(row.get_child(1) as Label).add_theme_color_override("font_color", plank_ink(on))


## A button's label, `lit` under the mouse, `dim` (pencilled) when it can't be
## pressed now.
static func plank(lit: bool, padding := 6, dim := false) -> StyleBoxTexture:
	return _piece("button_disabled" if dim else "button_hover" if lit else "button", padding)


## The courier's table by lamplight, drawn on `behind` for a screen's sheets
## to lie on: the lit part under the layout, whose corner is `at`; past it, on
## a screen of another shape, its bare boards, their lines carried on.
static func lay_table(behind: Control, at: Vector2) -> void:
	var boards := desk("boards")
	var start := at - (at / boards.get_size()).ceil() * boards.get_size()
	behind.draw.connect(func() -> void:
		behind.draw_texture_rect(boards, Rect2(start, behind.size - start), true)
		behind.draw_texture(desk("table"), at))


## The logo's arcade capitals, crisp, never smoothed: PIXELHEIM itself and
## nothing else (the title's name and the opening's; since PIX-534 the menu
## and the story's title cards are Alegreya).
static func logo_font() -> FontFile:
	if _logo_font == null:
		_logo_font = _pixel_font(load("res://assets/fonts/press-start-2p.woff2"), LOGO_PX)
	return _logo_font


## Where every full screen has its title and its keys (PIX-213).
const TITLE_AT := Vector2(80, 28)
const FOOTER_Y := 672.0


## A full screen's title, in its one place (PIX-213; the map's too since
## PIX-388).
static func title(text: String) -> Label:
	return heading(text, 20, CREAM, TITLE_AT)


## A full screen's keys (PIX-213), centred along the bottom at FOOTER_Y in
## one order: what the screen does, then leaving it last, as "Esc  close".
static func screen_footer(line: String) -> HBoxContainer:
	return footer(line, Vector2(0, FOOTER_Y), true)


## `screen`'s footer saying `line` (PIX-484, PIX-487): `was` itself while it
## says that already for the hands on the game, else a new one in its
## place. A footer names only the keys that act where the choice stands, in
## the caps of the keyboard or the pad, so a screen asks again whenever
## either may have changed.
static func refooted(screen: Node, was: Control, line: String) -> HBoxContainer:
	var says := "%s|%s" % [Controls.say(line), Controls.pad]
	if was != null and was.get_meta(&"says", "") == says:
		return was
	if was != null:
		screen.remove_child(was)
		was.queue_free()
	var row := screen_footer(line)
	row.set_meta(&"says", says)
	screen.add_child(row)
	return row


## The hero's gold, the one way it's shown (PIX-213): the coin and the sum;
## every price at the counter too, in ink on the page (PIX-336).
static func purse(amount: int, font_size := 16, color := GOLD) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mark := TextureRect.new()
	mark.texture = coin()
	mark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(mark)
	var sum := strong(str(amount), font_size, color)
	sum.name = "sum"
	row.add_child(sum)
	return row


## A purse's sum, changed.
static func purse_set(purse_row: HBoxContainer, amount: int) -> void:
	(purse_row.get_node("sum") as Label).text = str(amount)


## A heading in the bold cut: from 18 a screen's title, at BIG; below, a
## section's, at TEXT.
static func heading(text: String, font_size: int, color: Color, at := Vector2.ZERO) -> Label:
	var node := label(text, font_size, color, at)
	sized(node, BIG if font_size >= 18 else TEXT, true)
	# A shadow lifts a heading off the dark; on the page ink lies flat.
	if color not in [INK, FADED, LAMP]:
		node.add_theme_color_override("font_shadow_color", NIGHT)
		node.add_theme_constant_override("shadow_offset_x", UI_SCALE)
		node.add_theme_constant_override("shadow_offset_y", UI_SCALE)
	return node


## What the HUD says over the world (PIX-194) - the next step, a message, a
## line of the log - is written on a strip torn off the book: ink on its paper,
## a word before it on a red ribbon (plate_tag).
static func plate(padding_x := 12) -> StyleBoxTexture:
	var style := _piece("strip")
	style.content_margin_left = padding_x
	style.content_margin_right = padding_x
	return style


## A sum's or a name's small paper tag over the world.
static func paper_tag() -> StyleBoxTexture:
	return _piece("tag")


## A title over the world: a card pinned on silk (HudCards.card_plate).
static func title_plate() -> StyleBoxTexture:
	return _piece("title")


## A plate's words: ink, the reading size.
static func plate_text(text: String) -> Label:
	return label(text, reading(16), INK)


## A plate's tag ("Next", "Quest accepted"): white on a red ribbon sewn to the
## strip's end, its words' size (PIX-471: small beside large reading text).
static func plate_tag(text: String) -> Label:
	var tag := strong(text, reading(16), KEY_LIGHT)
	tag.add_theme_stylebox_override("normal", _piece("ribbon"))
	return tag


## A strip with `tag`'s ribbon at its head, as tall as the strip, and `words`
## after it, wrapping beside it (PIX-683). Hidden, the words begin where it did.
static func told(tag: Label, words: Label) -> PanelContainer:
	var strip := PanelContainer.new()
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := plate()
	style.content_margin_top = 0
	style.content_margin_bottom = 0
	style.content_margin_left = 0
	strip.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 0)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.add_child(row)
	tag.size_flags_vertical = Control.SIZE_FILL
	tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(tag)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# As far from the strip's edges as the ribbon's own words.
	var room := StyleBoxEmpty.new()
	var ribbon := tag.get_theme_stylebox("normal")
	room.content_margin_top = ribbon.content_margin_top
	room.content_margin_bottom = ribbon.content_margin_bottom
	words.add_theme_stylebox_override("normal", room)
	row.add_child(words)
	tag.visibility_changed.connect(func() -> void: style.content_margin_left = 0.0 if tag.visible else 14.0)
	return strip


## The key a command answers to, as a keycap (PIX-193): "E", "Esc", "↑".
## `small` caps sit tighter (the dock's menu, footers); `slim` ones fit
## inside the kit's plank (PIX-395, keycap_style) and read in capitals.
static func keycap(key: String, small := false, slim := false) -> PanelContainer:
	var cap := Keycap.new()
	cap.small = small
	cap.slim = slim
	cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap.add_theme_stylebox_override("panel", keycap_style(false, small, UI_SCALE, slim))
	cap.label = strong(key, TEXT, INK)
	cap.label.add_theme_font_override("font", pixel_font())
	cap.label.add_theme_font_size_override("font_size", BODY_PX * UI_SCALE)
	cap.label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap.label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cap.add_child(cap.label)
	# A one-letter key stands square; a word grows wider.
	cap.custom_minimum_size = Vector2(24 if slim else 30 if small else 34, 0)
	cap.show_key(key)
	return cap


## A keycap on the world's own pixel grid (the prompt over a villager or a
## chest): the same key at 1x, its label in the font's own pixels, scaled
## with the world by the camera.
static func world_keycap(key: String) -> PanelContainer:
	var cap := Keycap.new()
	cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap.world = true
	cap.add_theme_stylebox_override("panel", keycap_style(false, false, 1))
	cap.label = Label.new()
	cap.label.add_theme_font_override("font", pixel_font())
	cap.label.add_theme_font_size_override("font_size", BODY_PX)
	cap.label.add_theme_color_override("font_color", INK)
	cap.label.add_theme_constant_override("line_spacing", -2)
	cap.label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap.label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cap.add_child(cap.label)
	cap.custom_minimum_size = Vector2(11, 0)
	cap.show_key(key)
	return cap


## Relabels a keycap (a rebound key).
static func keycap_text(cap: PanelContainer, key: String) -> void:
	(cap as Keycap).show_key(key)


## A keycap's frame, up or `pressed`, at UI_SCALE (or `scale` 1 for one in
## the world, on its pixel grid): the face, lit along its top and left
## edges, a darker lip below it, a dark outline with stepped corners.
## Pressed, the face drops a pixel onto a thinner lip, so its label dips.
## `slim` (PIX-395): a keyed plank's cap with the kit, whose face is 22 px
## between its trims, too low for a cap at 2x round 2x letters: drawn on the
## kit's own grid (1x, as its lines are), a one-row lip, 22 tall, the
## face's own height.
static func keycap_style(pressed: bool, small := false, scale := UI_SCALE, slim := false) -> StyleBoxTexture:
	if slim:
		scale = 1
	var key := "keycap %s %d %s" % [pressed, scale, slim]
	if not _frames.has(key):
		var w := 8
		var h := 8 if slim else 12
		var art := Image.create(w, h, false, Image.FORMAT_RGBA8)
		art.fill(Color(0, 0, 0, 0))
		var top := 1 if pressed else 0
		var lip := h - ((1 if pressed else 2) if slim else (3 if pressed else 5))
		for y in range(top, h):
			for x in w:
				var color := CREAM
				if x == 0 or x == w - 1 or y == top or y == h - 1:
					color = NIGHT
				elif y >= lip:
					color = DUSK if y == lip else RIM
				elif y == top + 1 or x == 1:
					color = KEY_LIGHT
				elif x == w - 2:
					color = KEY_SHADE
				if pressed and color in [CREAM, KEY_LIGHT, KEY_SHADE]:
					color = color.darkened(0.06)
				art.set_pixel(x, y, color)
		# Stepped corners: the outline turns in, the very corner is clear.
		for corner: Vector2i in [Vector2i(0, top), Vector2i(w - 1, top), Vector2i(0, h - 1), Vector2i(w - 1, h - 1)]:
			art.set_pixelv(corner, Color(0, 0, 0, 0))
		for corner: Vector2i in [Vector2i(1, top + 1), Vector2i(w - 2, top + 1), Vector2i(1, h - 2), Vector2i(w - 2, h - 2)]:
			art.set_pixelv(corner, NIGHT)
		if scale > 1:
			art.resize(w * scale, h * scale, Image.INTERPOLATE_NEAREST)
		_frames[key] = ImageTexture.create_from_image(art)
	var style := StyleBoxTexture.new()
	style.texture = _frames[key]
	var top_rows := 3 if pressed else 2
	var bottom_rows := (1 if pressed else 2) if slim else (3 if pressed else 5)
	style.texture_margin_left = 2 * scale
	style.texture_margin_right = 2 * scale
	style.texture_margin_top = top_rows * scale
	style.texture_margin_bottom = bottom_rows * scale
	if slim:
		# The label's line is 22: its capitals 14, 4 under its top, an
		# accent (« ÉCHAP ») the 4 over them, and no foot under them, a
		# slim cap reading in capitals (Keycap.show_key). The cap holds the
		# line, 3 over it and 1 under (26, even, so it centres on the
		# plank's whole pixels), its frame drawn 2 inside that: the kit's
		# whole face, the accent under its outline, up and pressed
		# (PIX-576: « Échap » stood a pixel out of it at the top and foot).
		style.content_margin_left = 6
		style.content_margin_right = 6
		style.content_margin_top = 4 if pressed else 3
		style.content_margin_bottom = 0 if pressed else 1
		style.expand_margin_top = -2
		style.expand_margin_bottom = -2
	elif scale == 1:
		style.content_margin_left = 3
		style.content_margin_right = 3
		style.content_margin_top = 1 + (1 if pressed else 0)
		style.content_margin_bottom = 4 - (1 if pressed else 0)
	else:
		var side := 7 if small else 9
		style.content_margin_left = side
		style.content_margin_right = side
		style.content_margin_top = (2 if small else 4) + (UI_SCALE if pressed else 0)
		style.content_margin_bottom = (9 if small else 11) - (UI_SCALE if pressed else 0)
	return style


## The caps for a command's keys (PIX-193): "W/S" is a pair of keys side by
## side, "I / Esc" either one (a faded slash between), the arrows' names
## their glyphs.
static func keys(spec: String, on_dark := false, by_mouse := false) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 4)
	var choices := spec.split(" / ")
	for c in choices.size():
		if c > 0:
			row.add_child(label("/", 12, DUSK if on_dark else FADED))
		var names: Array = ["←", "↑", "↓", "→"] if choices[c].strip_edges() == "Arrows" else Array(choices[c].strip_edges().split("/"))
		for name: String in names:
			# The player's keys, on the player's keyboard (PIX-201).
			var cap := keycap(String(ARROWS.get(name, Controls.shown(name))), true)
			row.add_child(cap)
			if by_mouse:
				_answers(cap, name)
	return row


## A click on `thing` presses the key `name` stands for: what a footer says,
## the mouse can do too (v0.484: the pages opened by mouse and none closed).
static func _answers(thing: Control, name: String) -> void:
	var key := Controls.code_of(name)
	if key == KEY_NONE:
		return
	thing.mouse_filter = Control.MOUSE_FILTER_STOP
	thing.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	thing.set_meta(&"presses", key)
	thing.gui_input.connect(func(event: InputEvent) -> void:
		var click := event as InputEventMouseButton
		if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
			thing.accept_event()
			Controls.press(key)
	)


## A screen eases in once built: the dark fades up and the pages rise a few
## pixels into place, a fifth of a second (at once with reduce motion).
static func enter(layer: CanvasLayer) -> void:
	if not is_instance_valid(layer):
		return
	Sound.play("ui_open")
	layer.tree_exiting.connect(Sound.play.bind("ui_close"), CONNECT_ONE_SHOT)
	var items := layer.get_children().filter(func(child: Node) -> bool: return child is CanvasItem)
	if GameState.settings.reduce_motion or items.is_empty():
		return
	var tween := layer.create_tween().set_parallel()
	for child: Node in items:
		var item := child as CanvasItem
		item.modulate.a = 0.0
		tween.tween_property(item, "modulate:a", 1.0, 0.14)
		# The backdrop only fades; what stands on it rises.
		if child is Control and not child is ColorRect:
			var control := child as Control
			var settled := control.position
			control.position = settled + Vector2(0, 10)
			tween.tween_property(control, "position", settled, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


## A gold coin: brass rim, lit face, a stamped mark (the purse in the dock).
static func coin() -> ImageTexture:
	if not _frames.has("coin"):
		var rows := [
			"..ooo..",
			".oLLGo.",
			"oLGGGBo",
			"oLGBGBo",
			"oGGGBBo",
			".oBBBo.",
			"..ooo..",
		]
		var colors := {"o": NIGHT, "L": BRASS_LIGHT, "G": GOLD, "B": BRASS}
		var art := Image.create(7, 7, false, Image.FORMAT_RGBA8)
		art.fill(Color(0, 0, 0, 0))
		for y in rows.size():
			for x in String(rows[y]).length():
				var key: String = rows[y][x]
				if colors.has(key):
					art.set_pixel(x, y, colors[key])
		_frames["coin"] = _texture(art)
	return _frames["coin"]


## The gold "more to read" arrow under a page: pixel art, blinking elsewhere.
static func arrow() -> TextureRect:
	if not _frames.has("arrow"):
		var art := Image.create(7, 5, false, Image.FORMAT_RGBA8)
		art.fill(Color(0, 0, 0, 0))
		for row in 4:
			for x in range(row, 7 - row):
				art.set_pixel(x, row, LAMP if row < 3 and x > row and x < 6 - row else NIGHT)
		_frames["arrow"] = _texture(art)
	var node := TextureRect.new()
	node.texture = _frames["arrow"]
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return node


## A number's way against what's worn (PIX-336): a small arrow, up in
## GAIN's green, down in LAMP's red, outlined like the page's arrow.
static func trend(up: bool) -> TextureRect:
	var key := "trend_up" if up else "trend_down"
	if not _frames.has(key):
		var art := Image.create(7, 5, false, Image.FORMAT_RGBA8)
		art.fill(Color(0, 0, 0, 0))
		for row in 4:
			for x in range(row, 7 - row):
				art.set_pixel(x, 4 - row if up else row, (GAIN if up else LAMP) if row < 3 and x > row and x < 6 - row else NIGHT)
		_frames[key] = _texture(art)
	var node := TextureRect.new()
	node.texture = _frames[key]
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return node


## A screen's key footer from its hint line, "Esc  close      W/S  choose":
## commands apart by four spaces or more, each a key, two spaces, what it does.
## `centered` spreads it across the screen's middle (at.x is ignored). It
## sits on the dark under the windows, or on paper (plated_footer).
static func footer(line: String, at: Vector2, centered := false, on_dark := true) -> HBoxContainer:
	var pairs := []
	for command in RegEx.create_from_string(" {4,}").sub(line.strip_edges(), "\t", true).split("\t"):
		var cut := command.find("  ")
		pairs.append_array([command.substr(0, cut).strip_edges(), command.substr(cut).strip_edges()] if cut > 0 else ["", command])
	var row := hints(pairs, on_dark)
	row.position = at
	# A longer language (PIX-195) mustn't run off the screen: once laid
	# out, a footer too wide closes up its gaps, then slides left.
	# By its id: a footer replaced at once (a counter opened on another tab)
	# is freed before the deferred fit, and a freed row bound to the call
	# failed it.
	row.ready.connect(_fit_footer.bind(row.get_instance_id(), centered), CONNECT_ONE_SHOT | CONNECT_DEFERRED)
	if centered:
		row.position.x = 0
		row.custom_minimum_size = Vector2(1280, 0)
		row.alignment = BoxContainer.ALIGNMENT_CENTER
	return row


static func _fit_footer(id: int, centered: bool) -> void:
	var row := instance_from_id(id) as HBoxContainer
	if row == null:
		return
	var room := 1280.0 - 32.0 - (0.0 if centered else row.position.x)
	if row.get_combined_minimum_size().x <= room:
		return
	row.add_theme_constant_override("separation", 3)
	for child in row.get_children():
		if child.get_class() == "Control":
			(child as Control).custom_minimum_size.x = 4
	# A row keeps the width its words first asked for: back to what they
	# need now, or a centred one stood past the canvas's edge, its words
	# off the middle (a paged pack in French, the big type).
	row.reset_size()
	if not centered and row.get_combined_minimum_size().x > room:
		row.position.x = maxf(16.0, 1280.0 - 16.0 - row.get_combined_minimum_size().x)


## A footer on a plate of its own, its top right corner at `corner`: for a
## scene that shows the world behind its keys (PIX-571: the dawn's and the
## town tour's "E next / Esc skip" stood bare on the fire, the river and the
## yellow flowers, and couldn't be read).
static func plated_footer(line: String, corner: Vector2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", plate(10))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(footer(line, Vector2.ZERO, false, false))
	panel.position = corner
	panel.resized.connect(func() -> void: panel.position.x = corner.x - panel.size.x)
	return panel


## The key whose cap or words lie at `at` (in the window) among `under`'s
## footers, KEY_NONE for none: a page that takes every click asks first.
static func key_at(under: Node, at: Vector2) -> int:
	for thing: Control in under.find_children("*", "Control", true, false):
		if thing.has_meta(&"presses") and (thing.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, thing.size)).has_point(at):
			return thing.get_meta(&"presses")
	return KEY_NONE


## A row of key hints: keycap, what it does, keycap, what it does... on the
## page, or `on_dark` under the windows. Each cap answers a click, and so do
## the words after it, but those of a pair ("W/S  choose").
static func hints(pairs: Array, on_dark := false) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 6)
	for i in range(0, pairs.size(), 2):
		if i > 0:
			var gap := Control.new()
			gap.custom_minimum_size = Vector2(10, 0)
			row.add_child(gap)
		if pairs[i] != "":
			row.add_child(keys(pairs[i], on_dark, true))
		var word := label(pairs[i + 1], 12, DUSK if on_dark else FADED)
		row.add_child(word)
		var last := String(pairs[i]).get_slice(" / ", String(pairs[i]).get_slice_count(" / ") - 1)
		if pairs[i] != "" and not "/" in last:
			_answers(word, last)
	return row
