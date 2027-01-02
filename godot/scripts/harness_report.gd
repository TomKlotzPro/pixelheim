class_name HarnessReport
extends RefCounted
## areas: all
## The screenshot harness's report line: `screenshot saved;
## map=town cell=(40, 33) hp=... gate=bridge`. It finds every field by name
## and joins them, and writes none itself: a field is a function of its
## subject's script (SUBJECTS; HarnessFields says how to add one) or of its
## feature's (Feature), so two branches adding fields to two subjects touch no
## file in common. The flows (tools/flows.d/) match fields by name, never by
## where they stand.
##
## A value the run knows only part-way (the clock as the hero wakes) is
## `note`d by the harness then, and its function reads it back with `noted`.

## The subjects' scripts (HarnessFields), each with its rows in the .txt
## beside it.
const SUBJECTS := [
	preload("res://scripts/harness_fields/dungeon.gd"),
	preload("res://scripts/harness_fields/foes.gd"),
	preload("res://scripts/harness_fields/hero.gd"),
	preload("res://scripts/harness_fields/hud.gd"),
	preload("res://scripts/harness_fields/map.gd"),
	preload("res://scripts/harness_fields/night.gd"),
	preload("res://scripts/harness_fields/post.gd"),
	preload("res://scripts/harness_fields/run.gd"),
	preload("res://scripts/harness_fields/screens.gd"),
	preload("res://scripts/harness_fields/story.gd"),
	preload("res://scripts/harness_fields/village.gd"),
]
## The fields that open every run's line, in this order; the rest go by name.
const HEAD := ["map", "cell", "hp", "gold", "save", "draws", "paused", "open", "night", "mobs"]
## The fields a run says while the title is up and no world is built.
const UNDER_TITLE := ["cpu", "draws", "frames", "free", "gold", "mobs", "monkey", "open", "overflow", "paced", "paused", "save", "tab", "titlebeat", "titleline", "titlescene", "top"]

## The subjects' and the features' rows, read once (`table()`).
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


## Every field's row in the line's order, each with the `subject` (its script)
## or the `feature` that writes it.
static func table() -> Array[Dictionary]:
	if _table.is_empty():
		var columns: PackedStringArray = ["field", "says"]
		for subject: GDScript in SUBJECTS:
			for row in HarnessFlags.read_rows(subject.resource_path.get_basename() + ".txt", columns):
				row["subject"] = subject
				_table.append(row)
		for feature in Features.all():
			_table.append_array(Features.rows(feature, "harness_report.txt", columns))
		_table.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _place(a["field"]) < _place(b["field"]))
	return _table


## What a field is sorted by: its number in the head, ahead of any name, or
## its name.
static func _place(field: String) -> String:
	return "%02d" % HEAD.find(field) if field in HEAD else field


## The report line: every field this run has, in the table's order (a
## feature's from its own `field_<name>(report)`).
func line() -> String:
	# Made for the line and let go: each holds the report, and kept in it they
	# would never be freed.
	var subjects := {}
	for subject: GDScript in SUBJECTS:
		subjects[subject] = subject.new(self)
	var texts := {}
	for row: Dictionary in table():
		# A launch's title has no world behind it to read.
		if world.view == null and row["field"] not in UNDER_TITLE:
			continue
		var function := "field_" + String(row["field"])
		texts[row["field"]] = String(row["feature"].call(function, self) if row.has("feature") else subjects[row["subject"]].call(function))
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
	assert(has(field), "%s is no field of the report (scripts/harness_fields/)" % field)
	_noted[field] = text


func noted(field: String) -> String:
	return _noted.get(field, "")
