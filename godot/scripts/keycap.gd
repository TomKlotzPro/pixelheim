class_name Keycap
extends PanelContainer
## areas: screen
## A key the player can press, drawn as one (PIX-193): a raised key in the
## page's parchment - a lit top edge, a darker lip under the face, a dark
## outline with rounded corners - its label on the face. Pressing its key
## dips it for a moment, so a footer answers the hand. UiStyle.keycap builds
## them; everything that names a key (footers, hints, the dock's menu, the
## world's prompt) goes through it.

## How long a press holds the key down.
const DIP_SECONDS := 0.12
## Key names as the OS spells them -> as a cap reads them.
## Punctuation keys read as the mark they type, not their name ("Comma",
## PIX-265: the map's key on a French Mac).
## (One line: the catalogue reads a key on a line of its own as words to
## translate.)
const SHORT := {"Escape": "Esc", "PageUp": "PgUp", "PageDown": "PgDn", "Return": "Enter", "Kp Enter": "Enter", "Comma": ",", "Period": ".", "Semicolon": ";", "Colon": ":", "Slash": "/", "Backslash": "\\", "Apostrophe": "'", "QuoteLeft": "`", "Minus": "-", "Equal": "=", "BracketLeft": "[", "BracketRight": "]", "Exclam": "!"}

## The two marks the bold pixel face blurs into a full stop, dot by dot: a
## French Mac's map key is the comma, and its cap read ".".
const DOTS := {",": ["##", "##", ".#", "#."], ";": ["##", "##", "..", "##", "##", ".#", "#."]}

## The keys this cap answers to (a cap reads one key).
var keys: Array[String] = []
var label: Label
var small := false
## Inside the kit's plank (UiStyle.keycap_style, PIX-395).
var slim := false
## On the world's pixel grid (UiStyle.world_keycap): its frame is drawn at 1x.
var world := false
var _dipped := 0.0


func _ready() -> void:
	set_process(false)


## The cap's face: `text` as a key name ("E", "Esc", "↑"). A slim cap's
## in capitals (PIX-576): a foot under the line (« Échap »'s p) has no room
## in the kit's face, an accent over a capital has.
func show_key(text: String) -> void:
	label.text = text.to_upper() if slim else text
	label.self_modulate.a = 0.0 if DOTS.has(text) else 1.0
	queue_redraw()
	keys.assign([text, long_name(text)])


func _draw() -> void:
	var rows: Array = DOTS.get(label.text, [])
	var dot := Vector2.ONE * (1 if world else UiStyle.UI_SCALE)
	# On the face, by the frame's own margins: the label isn't laid out yet.
	var frame := get_theme_stylebox("panel")
	var from := (frame.get_offset() + (size - frame.get_minimum_size() - Vector2(2, rows.size()) * dot) / 2.0).floor()
	for y in rows.size():
		for x in 2:
			if rows[y][x] == "#":
				draw_rect(Rect2(from + Vector2(x, y) * dot, dot), UiStyle.INK)


## A pressed key whose name is this cap's dips it.
func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not event is InputEventKey:
		return
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return
	var name := OS.get_keycode_string(key.keycode)
	# A named key's cap reads in the player's language (Controls.named).
	var short := String(SHORT.get(name, name))
	if name in keys or short in keys or Controls.named(short) in keys:
		dip()


## Down for a moment, then up.
func dip() -> void:
	add_theme_stylebox_override("panel", UiStyle.keycap_style(true, small, 1 if world else UiStyle.UI_SCALE, slim))
	_dipped = DIP_SECONDS
	set_process(true)


func _process(delta: float) -> void:
	_dipped -= delta
	if _dipped <= 0:
		add_theme_stylebox_override("panel", UiStyle.keycap_style(false, small, 1 if world else UiStyle.UI_SCALE, slim))
		set_process(false)


## A cap's word as the engine names that key ("Esc" -> "Escape").
static func long_name(text: String) -> String:
	for name: String in SHORT:
		if SHORT[name] == text:
			return name
	return {"↑": "Up", "↓": "Down", "←": "Left", "→": "Right"}.get(text, text)
