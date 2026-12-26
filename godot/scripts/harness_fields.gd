class_name HarnessFields
extends RefCounted
## areas: all
## What the harness's report line says of one subject (the hero, the foes, the
## map...): a script each in scripts/harness_fields/, its fields' rows in the
## .txt beside it. HarnessReport finds them by name and joins them.
##
## A new field: a row in its subject's .txt (`field | says`), and its function
## `field_<name>()` in the same place in the script, returning its text, or ""
## when this run has none (the line leaves it out). They go by name, after
## those that open every run's line (HarnessReport.HEAD). A field that only
## tells of one feature is that feature's instead (Feature).

## The line being written: what the run noted part-way (`noted`).
var report: HarnessReport
## The harness (harness.gd): its tree and what it opened.
var harness: Harness
var world: World
var flags: HarnessFlags


func _init(of: HarnessReport) -> void:
	report = of
	harness = of.harness
	world = of.world
	flags = of.flags


## The open map screen, or null.
func _map_screen() -> MapScreen:
	for node in world.get_children():
		if node is MapScreen:
			return node
	return null
