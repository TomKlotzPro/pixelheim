class_name SitRivets
extends CanvasLayer
## areas: story night +summit*
## His neck from as near as one's own hands (tools/hand/sit_collar.py), and the
## five rivets of the collar, cold. E held, one turns, and groans, and rises; when
## it gives, one lets go, and it is out, with a word of whoever it was driven in
## for. Let go too soon it settles back; held on past it he opens his eye, and one
## starts that one again. Nothing is counted and nothing is lost. His eye closes a
## little with each.

signal done

const DIR := "res://assets/sit/"
const SIZE := Vector2(640, 360)
## How long each takes to give, in seconds held, and how long one may hold on
## after; how much faster it settles back than it rose.
const GIVES: Array[float] = [1.7, 2.3, 1.5, 3.2, 2.6]
const ALLOWS := 1.3
const SETTLES := 1.6
## The note each comes out on: five of them, and they make a tune.
const NOTES: Array[float] = [0.6, 0.674, 0.757, 0.899, 1.009]
const BREATH_S := 4.6
## His lids, as the sheet has them: open to shut.
const WIDE := 0
const SHUT := 4

var words: SitWords
## Those out already.
var out := 0
var held := 0.0
var _gave := false
var _over := false
var _busy := true
var _about := {}
var _seconds := 0.0
var _creaks := 0.0
## How far open his eye is asked to be, and how far it is (in lids).
var _wants := 1.0
var _lids := 1.0
var _view := Node2D.new()
var _him := Node2D.new()
var _neck: Sprite2D
var _lamp: Sprite2D
var _bare: Sprite2D
var _eye: Sprite2D
var _iron: Array[Sprite2D] = []
var _rivets: Array[Sprite2D] = []
var _key: PanelContainer


func _ready() -> void:
	layer = 2
	_about = JSON.parse_string(FileAccess.get_file_as_string(DIR + "collar.json"))
	var view := get_viewport().get_visible_rect().size
	var back := ColorRect.new()
	back.color = Color("080a1a")
	back.size = view
	add_child(back)
	var grown := maxf(view.x / SIZE.x, view.y / SIZE.y)
	_view.scale = Vector2.ONE * grown
	_view.position = ((view - SIZE * grown) / 2.0).round()
	add_child(_view)
	_neck = _piece("neck", _view)
	_lamp = _piece("neck_lamp", _view)
	_bare = _piece("bare", _view)
	_bare.hide()
	_eye = _piece("eye", _view)
	_eye.position = _spot(_about["eye"])
	_eye.region_enabled = true
	_view.add_child(_him)
	for part: String in ["collar", "collar_lamp"]:
		var iron := _piece(part, _him)
		iron.position = _spot(_about["collar"])
		_iron.append(iron)
	var cell := float(_about["rivet"])
	for i in GIVES.size():
		var rivet := _piece("rivets", _him)
		rivet.region_enabled = true
		rivet.region_rect = Rect2(0, i * cell, cell, cell)
		rivet.position = _spot(_about["rivets"][i]) - Vector2.ONE * cell / 2.0
		_rivets.append(rivet)
	_key = UiStyle.keycap(Controls.key_label(Controls.key_for("interact", GameState.settings.bindings)))
	_key.visible = false
	add_child(_key)
	_lid(1.0)
	_view.modulate.a = 0.0
	var comes := create_tween()
	comes.tween_property(_view, "modulate:a", 1.0, 0.1 if SitStage.still() else 1.6)
	await comes.finished
	words.strips(false)
	words.skipped.connect(_ends, CONNECT_ONE_SHOT)
	words.say(Sit.doc()["collar"]["how"], true)
	_next()


func _piece(of: String, on: Node) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load(DIR + of + ".png")
	sprite.centered = false
	on.add_child(sprite)
	return sprite


static func _spot(at: Array) -> Vector2:
	return Vector2(at[0], at[1])


## The next of the five, its key beside it.
func _next() -> void:
	held = 0.0
	_gave = false
	_wants = 1.0 + 0.55 * out
	_busy = false
	var at := _view.position + _spot(_about["rivets"][out]) * _view.scale.x
	_key.position = (at + Vector2(30, -17) * _view.scale.x / 2.0).round()
	_key.visible = true


func _process(delta: float) -> void:
	_seconds += delta
	_breathe()
	_lids = move_toward(_lids, _wants, delta * 3.2)
	_lid(_lids)
	if _busy:
		return
	var holds := Input.is_action_pressed("interact")
	(_key as Keycap).modulate.a = 0.55 if holds else 1.0
	if holds:
		_turns(delta)
	elif _gave:
		_comes_out()
	elif held > 0.0:
		held = maxf(0.0, held - delta * SETTLES)
		_rise()


## Held: it comes, a little at a time, and says so; past its moment it is he who does.
func _turns(delta: float) -> void:
	held += delta
	_creaks -= delta
	var needs := GIVES[out]
	if not _gave and _creaks <= 0.0:
		_creaks = 0.42 - 0.2 * minf(1.0, held / needs)
		Sound.play("equip", true, 0.42 + 0.3 * held / needs, -20.0)
	if not _gave and held >= needs:
		_gave = true
		_wants = 0.6
		Sound.play("bench_rest", false, 1.5, -6.0)
	if _gave and held >= needs + ALLOWS:
		_too_long()
		return
	_rise()


## As far up as it has come: it trembles as it does, and not once it has given.
func _rise() -> void:
	var up := 2 if _gave else int(2.0 * held / GIVES[out])
	var rivet := _rivets[out]
	rivet.region_rect.position.x = mini(up, 2) * float(_about["rivet"])
	var shakes := 0.0
	if held > 0.0 and not _gave and not SitStage.still():
		shakes = roundf(sin(_seconds * 46.0) * minf(1.0, held))
	rivet.position = _spot(_about["rivets"][out]) - Vector2.ONE * float(_about["rivet"]) / 2.0 + Vector2(shakes, 0)


## Out: its note, its word, and the iron a little looser.
func _comes_out() -> void:
	_busy = true
	_key.visible = false
	var rivet := _rivets[out]
	rivet.region_rect.position.x = 3.0 * float(_about["rivet"])
	Sound.play("crystal", false, NOTES[out], -8.0)
	words.say(Sit.doc()["rivets"][out]["line"], true)
	out += 1
	_wants = 1.0 + 0.55 * out
	var falls := create_tween()
	if SitStage.still():
		falls.tween_interval(0.3)
	else:
		falls.tween_property(rivet, "position", rivet.position + Vector2(-7, -5), 0.18)
		falls.tween_property(rivet, "position", rivet.position + Vector2(-26, 240), 0.62).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await falls.finished
	rivet.hide()
	Sound.play("pebble", true, 0.8, -14.0)
	var rests := create_tween()
	rests.tween_interval(2.6)
	await rests.finished
	if out < GIVES.size():
		_next()
	else:
		_falls_open()


## He felt that. It goes back to how it was, and so does he, in a while.
func _too_long() -> void:
	_busy = true
	_key.visible = false
	_wants = 0.0
	Sound.play("rumble", false, 0.7, -14.0)
	words.say(Sit.doc()["collar"]["eye"], true)
	var rests := create_tween()
	rests.tween_method(func(k: float) -> void:
		held = GIVES[out] * (1.0 - k)
		_gave = false
		_rise(), 0.0, 1.0, 0.9)
	rests.tween_interval(1.9)
	await rests.finished
	_next()


## With the fifth it is only a thing of iron, and it goes the way those go.
func _falls_open() -> void:
	words.hush()
	_wants = 2.0
	Sound.play("forge_ring", false, 0.55, -8.0)
	_bare.show()
	var goes := create_tween()
	if SitStage.still():
		goes.tween_property(_him, "modulate:a", 0.0, 0.5)
	else:
		goes.tween_property(_him, "position", Vector2(3, 5), 0.5).set_trans(Tween.TRANS_BACK)
		goes.tween_interval(0.5)
		goes.tween_property(_him, "position", Vector2(14, 330), 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await goes.finished
	Sound.play("rumble", false, 1.1, -5.0)
	_wants = float(SHUT)
	var rests := create_tween()
	rests.tween_interval(1.6)
	await rests.finished
	await words.say(Sit.doc()["collar"]["off"], true)
	_ends()


## Away from his neck: the collar off, by hand, or by Esc for whoever has done it
## before.
func _ends() -> void:
	if _over:
		return
	_over = true
	_busy = true
	_key.visible = false
	words.hush()
	words.strips_off()
	var ends := create_tween()
	ends.tween_property(_view, "modulate:a", 0.0, 0.1 if SitStage.still() else 1.8)
	await ends.finished
	done.emit()


## He breathes: a pixel of it, as he is so large, and the lamp on him with the air.
func _breathe() -> void:
	var still := SitStage.still()
	_lamp.modulate.a = 0.94 if still else 0.94 - 0.1 * absf(sin(_seconds * 1.7) * sin(_seconds * 0.63))
	_iron[1].modulate.a = _lamp.modulate.a
	if not still:
		var on := roundf(1.0 + sin(_seconds * TAU / BREATH_S))
		for part: Node2D in [_neck, _lamp, _bare]:
			part.position.y = -on
		_eye.position = _spot(_about["eye"]) - Vector2(0, on)
		if out < GIVES.size():
			_him.position.y = -on


## His eye, `lids` closed of it.
func _lid(lids: float) -> void:
	var size := _spot(_about["lids"])
	_eye.region_rect = Rect2(Vector2(clampi(roundi(lids), WIDE, SHUT) * size.x, 0), size)


func says() -> String:
	return "%d/%d%s" % [out, GIVES.size(), ",gives" if _gave else ""]
