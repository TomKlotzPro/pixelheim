class_name Text
## areas: lang
## The game in more than one language (PIX-195). English is the source and
## its own key (gettext's msgid): godot/locale/<lang>.po maps each English
## string to the language's, and tools/i18n.py keeps locale/messages.pot -
## every string there is to translate - current.
## - A label or button holding a fixed English string translates itself
##   (Godot's auto-translation).
## - A string built from a format goes through `Text.t` (or `tr` on a node)
##   before its values go in: "Quest accepted: %s." is translated, then filled.
## - The data's words (names, lines, descriptions...) are translated as they
##   load (`localize`); a language switch reloads them.

## Bumped each time the language changes, for caches kept outside these
## modules (the world's hints) to know they're stale.
static var generation := 0
static var _docs := {}
## The languages the game speaks, by code.
const LANGUAGES := {"en": "English", "fr": "Français"}
## Keys whose strings are ids, file paths, colours or music, never words.
const NOT_WORDS := [
	"id", "sprite", "sheet", "mapId", "kind", "version", "date", "category", "itemId", "monsterId", "tiles",
	"pieces", "slot", "stat", "requires", "map", "giver", "from", "roleId", "branch", "species", "to", "look",
	"scaling", "sells", "set", "stage", "wave", "move", "shape", "color", "named", "phases", "opensAfter", "drop",
	"family", "anim", "dir", "questId", "who", "icon", "facing", "then", "ending", "sceneId", "region", "shop",
	"projectId", "settles", "upgrades", "hunted", "items", "prizeItem", "requiresSettler", "about",
	"rewardItemIds", "gearIds", "stackIds", "foes", "catches", "cures", "beds", "stingers",
	"bossIds", "resource", "rugs", "tile", "unlock", "inflicts", "effect", "bars",
]


## A place's name inside a sentence (PIX-196): its leading article in lower
## case - "the Frostgate Pass", « la Cave moussue » - not "The", « La ».
static func mid(name: String) -> String:
	var rest := bare(name)
	return name.trim_suffix(rest).to_lower() + rest


## A place's name without its article: "Frostgate Pass", « Cave moussue ».
static func bare(name: String) -> String:
	for article: String in ["The ", "La ", "Le ", "Les ", "L’", "L'"]:
		if name.begins_with(article):
			return name.substr(article.length())
	return name


## `text` in the player's language (itself where there's no translation).
## A line's rules (the dash held to the word before it, PIX-484) are already
## in the catalogues' words, English's too (`tools/i18n.py`'s `set_line`).
static func t(text: String) -> String:
	return TranslationServer.translate(text) if text != "" else text


## Items of a list inside a sentence, joined by semicolons: "the square; the
## rents", with French's narrow no-break space before each, « la place ; les
## loyers ».
static func listed(parts: PackedStringArray) -> String:
	var sep := "\u202f; " if TranslationServer.get_locale().begins_with("fr") else "; "
	return sep.join(parts)


## A compact gold amount, as costs show it: "55g", « 55 o ».
static func coins(amount: int) -> String:
	return sum(t("%dg"), amount)


## A day of the calendar ("2026-12-26") as each language says it: "26
## December 2026", « 26 décembre 2026 ».
static func date(day: String) -> String:
	var bits := day.split("-")
	if bits.size() != 3:
		return day
	var months := t("January February March April May June July August September October November December").split(" ")
	return "%d %s %s" % [int(bits[2]), months[clampi(int(bits[1]), 1, 12) - 1], bits[0]]


## `line` with its "%d" the sum `amount`, its thousands apart.
static func sum(line: String, amount: int) -> String:
	return line.replace("%d", "%s") % thousands(amount)


## A number with its thousands apart, as each language writes one: "1,240",
## « 1 240 » with French's no-break space.
static func thousands(amount: int) -> String:
	var digits := str(absi(amount))
	var comma := "\u00a0" if TranslationServer.get_locale().begins_with("fr") else ","
	for at in range(digits.length() - 3, 0, -3):
		digits = digits.insert(at, comma)
	return ("-" if amount < 0 else "") + digits


## A share out of a hundred (PIX-484): "70%", « 70 % » with French's narrow
## no-break space.
static func percent(amount: int) -> String:
	return Text.t("%d%%") % amount


## The "s" of so many of a thing, or "" (PIX-484): English's one alone is
## singular, French's none too, « 0 point ».
static func s(amount: int) -> String:
	return "" if amount == 1 or (amount == 0 and TranslationServer.get_locale().begins_with("fr")) else "s"


## How many a list keeps back: "3 more", « 3 autres », « 1 autre » alone.
static func more(amount: int) -> String:
	return t("1 more") if amount == 1 else t("%d more") % amount


## A number with decimals as the player's language writes it (PIX-347):
## "0.5", « 0,5 »; a whole number without its point.
static func decimal(value: float, decimals := 2) -> String:
	var said := String.num(value, decimals).trim_suffix(".0")
	return said.replace(".", ",") if TranslationServer.get_locale().begins_with("fr") else said


## So many of a thing (PIX-347): "3 × Marsh Reed", « 3 × Roseau des
## marais ». The count stands apart from the name, so no plural has to
## agree, in either language; and never at a line's end without its name.
static func count(amount: int, name: String) -> String:
	return "%d\u00a0×\u00a0%s" % [amount, name]


## Whether a data string is words a player reads: it has a capital or a
## space (ids are lower_snake), isn't a stage direction ("!put hat"), and its key
## isn't one that holds ids.
static func is_words(key: String, value: String) -> bool:
	if key in NOT_WORDS or value.begins_with("!"):
		return false
	return value != value.to_lower() or " " in value


## The data's words translated in place, as a document loads.
static func localize(doc: Variant) -> Variant:
	_walk(doc, "")
	return doc


static func _walk(value: Variant, key: String) -> void:
	if value is Dictionary:
		for k: Variant in value:
			var v: Variant = value[k]
			var name := str(k)
			if v is String:
				if is_words(name, v):
					value[k] = t(v)
			else:
				_walk(v, name)
	elif value is Array:
		for i: int in value.size():
			var v: Variant = value[i]
			if v is String:
				if is_words(key, v):
					value[i] = t(v)
			else:
				_walk(v, key)


## The language a choice comes to: one the game speaks, or for "" the
## system's (a French browser plays in French), else English.
static func language_for(choice: String) -> String:
	if LANGUAGES.has(choice):
		return choice
	var system := OS.get_locale_language()
	return system if LANGUAGES.has(system) else "en"


## Speaks `choice` from now on; the data loaded in the old language is read
## again on its next use.
static func apply(choice: String) -> void:
	TranslationServer.set_locale(language_for(choice))
	forget()


## The table assets/data/`name`.json, its words in the language spoken: read
## once, then only looked at.
static func doc(name: String) -> Dictionary:
	if not _docs.has(name):
		_docs[name] = localize(SaveCodec.parse_json(FileAccess.get_file_as_string("res://assets/data/%s.json" % name)))
	return _docs[name]


## Every cached data document, dropped (they reload translated).
static func forget() -> void:
	_docs = {}
	Bestiary._doc = {}
	Interactables._doc = {}
	Depths._floors = {}
	Post._pieces = {}
	Homes._rows = {}
	Homes._beds = {}
	Tales.forget()
	Bestiary._found = {}
	Bestiary._found_at_night = {}
	generation += 1
