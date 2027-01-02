class_name SitMusic
extends Node
## areas: story night sound town
## The village's own tune with a lamp less in it each time: the top of it goes
## first, then its loudness, until nothing is left but what the night does.
## On the web, where a bus runs no effects, only the loudness goes.

const BUS := "Music"
## What is heard of it, in hertz, with every lamp lit and with one left; and how
## far it has gone down by then.
const WHOLE := 16000.0
const LEAST := 220.0
const DOWN_DB := -15.0
const TAKES_S := 2.4

var _filter := AudioEffectLowPassFilter.new()
var _part := 0.0
var _silent := false


func _ready() -> void:
	_filter.cutoff_hz = WHOLE
	AudioServer.add_bus_effect(AudioServer.get_bus_index(BUS), _filter)


func _exit_tree() -> void:
	var bus := AudioServer.get_bus_index(BUS)
	for i in range(AudioServer.get_bus_effect_count(bus) - 1, -1, -1):
		if AudioServer.get_bus_effect(bus, i) == _filter:
			AudioServer.remove_bus_effect(bus, i)
	Sound.ducked = 0.0
	Sound.apply_volumes()


## `gone` of its `all` lamps out.
func thin(gone: int, all: int) -> void:
	var to := float(gone) / maxi(1, all)
	_silent = to >= 1.0
	create_tween().tween_method(_hear, _part, to, TAKES_S)


func _hear(part: float) -> void:
	_part = part
	_filter.cutoff_hz = WHOLE * pow(LEAST / WHOLE, part)
	Sound.ducked = DOWN_DB * part if part < 1.0 else -60.0
	Sound.apply_volumes()
	if part >= 1.0:
		Sound.stop_music()


func _process(_delta: float) -> void:
	if _silent and _part >= 1.0:
		(get_parent() as SitStage).world.soundscape.hush(2.0)
