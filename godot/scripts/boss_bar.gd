class_name BossBar
extends Control
## areas: combat dungeon
## The boss bar (PIX-210): across the top of the screen while a boss - or a
## named monster - hunts the hero. Its head looks out of a medallion, its name
## over a long tube of glass (HudArt); what a blow takes stays a moment as a
## pale ghost before it drains, so a big hit reads as one. A boss's tube is
## notched where its next phase begins (the shares BossBrain roars at), a named
## monster's at half, where its second act does (EliteBrain.ACT_AT, PIX-624).
## One that gives up with health left (Hunts.gives_up_at) has the bar down to
## there: empty is the end of the fight, always. With a quarter still on it,
## the Hollow Captain's and Fafnyr's ends read as a fault.
## It fades once the foe falls or gives up.
## The Seam Warden has no health to show, no blow counting on it: a beam in the
## tube's place on three pit props, one breaking with each wall it goes through.

## The medallion's room and the tube's corner in the plate, the tube's end
## under the medallion's rim.
const PLATE := Vector2(510, 112)
const TUBE := Vector2(68, 40)
const TOP := 4.0
## How long a blow's ghost holds before it drains, and how fast it drains
## (a share of the whole bar a second).
const GHOST_HOLD := 0.4
const GHOST_DRAIN := 0.6
## And what is left on the bar of one that gives up before it is empty (Fafnyr
## as the day breaks): run out and gone before its words.
const SPENT_DRAIN := 3.0
## The Seam Warden's beam in the plate, and its props under it, one from the
## next.
const BEAM := Vector2(118, 38)
const PROP := Vector2(26, 16)
const PROP_APART := 91.0

var target: Node = null
var plate: Control
var name_label: Label
var tube: HudArt.Tube
var ghost: TextureRect
var notches: Array[ColorRect] = []
var _face: TextureRect
var beam: Control
var props: Array[TextureRect] = []
## The props still standing, -1 for a foe with health to show.
var standing := -1
## The health shown, its ghost, and how long the ghost still holds.
var share := 1.0
var ghost_share := 1.0
var hold := 0.0
## The share of its health the foe gives up at.
var _end := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	modulate.a = 0.0
	plate = Control.new()
	plate.size = PLATE
	plate.position = Vector2((1280.0 - PLATE.x) / 2.0, TOP)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(plate)
	tube = HudArt.Tube.new("boss", "hp_boss")
	tube.position = TUBE
	plate.add_child(tube)
	ghost = tube.layer("ghost_boss")
	tube.move_child(ghost, 0)
	# A boss's phases, then a named monster's act.
	for at: float in BossBrain.PHASES + [EliteBrain.ACT_AT]:
		var notch := ColorRect.new()
		notch.color = HudDock.PRINT
		notch.size = Vector2(2, tube.room.size.y)
		notch.position = Vector2(tube.room.position.x + _width(at), tube.room.position.y)
		notch.set_meta("at", at)
		notch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tube.add_child(notch)
		notches.append(notch)
	beam = Control.new()
	beam.position = BEAM
	beam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	beam.visible = false
	plate.add_child(beam)
	for i in 3:
		props.append(HudArt.piece("prop", PROP + Vector2(PROP_APART * i, 0)))
		props[i].pivot_offset = props[i].size / 2.0
		beam.add_child(props[i])
	beam.add_child(HudArt.piece("prop_beam"))
	plate.add_child(HudArt.piece("window_hurt"))
	_face = HudArt.piece("foe/wolf")
	plate.add_child(_face)
	plate.add_child(HudArt.piece("medallion"))
	name_label = HudArt.figure(Rect2(112, 8, PLATE.x - 124, 28), HudArt.ON_BRASS, HudDock.PRINT)
	name_label.add_theme_font_size_override("font_size", UiStyle.TEXT)
	plate.add_child(name_label)


## A share of the tube's glass, in whole art pixels.
func _width(at: float) -> float:
	return HudArt.Tube.level(at, tube.room.size.x)


## A share as the bar reads it: 1% at least while there's any (PIX-378: a
## boss still standing read 0%).
static func percent(at: float) -> int:
	return maxi(1, roundi(at * 100.0)) if at > 0.0 else 0


## Whether a foe has the bar now (alive and hunting, or the bar still
## fading out after it).
func following() -> bool:
	return _live() or modulate.a > 0.0


## Whether the bar is on the screen at all, even fading (the report's
## `bossbar`, PIX-288).
func showing() -> bool:
	return modulate.a > 0.0


## What the bar reads (the report's `bossbar`): its foe's share of health,
## `fading` once that foe is out of the fight.
func reading() -> String:
	var shown := "%d%%" % percent(maxf(share, ghost_share)) if standing < 0 else "props " + str(standing)
	return shown if _live() else "fading " + shown


## From now on the bar shows `enemy` (the world calls it as a boss hunts).
func follow(enemy: Node) -> void:
	target = enemy
	name_label.text = enemy.fighter["name"]
	_face.texture = HudArt.texture("foe/" + String(enemy.fighter.get("named", enemy.fighter["id"])))
	var phased: bool = not Bestiary.boss_pattern(enemy.fighter["id"]).is_empty()
	var acts: bool = Hunts.named(String(enemy.fighter.get("named", ""))).has("act")
	_end = Hunts.gives_up_at(enemy.fighter)
	for i in notches.size():
		notches[i].visible = phased if i < BossBrain.PHASES.size() else acts
		notches[i].position.x = tube.room.position.x + _width(_shown(notches[i].get_meta("at")))
	standing = -1
	_show_props()
	share = _health()
	ghost_share = share
	hold = 0.0


## The Seam Warden's props as its walls stand, the tube for any other foe.
func _show_props() -> void:
	var brain := target.get("brain") as WardenBrain if is_instance_valid(target) else null
	var left := brain.props() if brain != null else -1
	if left == standing and beam.visible == (left >= 0):
		return
	beam.visible = left >= 0
	tube.visible = left < 0
	for i in props.size():
		props[i].texture = HudArt.texture("prop" if i >= props.size() - left else "prop_broken")
	if standing > left and left >= 0 and not GameState.settings.reduce_motion:
		var gives := create_tween()
		gives.tween_property(beam, "position", BEAM + Vector2(0, 6), 0.05)
		gives.tween_property(beam, "position", BEAM, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	standing = left


## Off the screen at once, whatever it followed (PIX-288): the hero has
## left for another map, where that fight is over.
func let_go() -> void:
	target = null
	modulate.a = 0.0
	share = 0.0
	ghost_share = 0.0
	hold = 0.0


## Its foe still in the fight. A foe already freed reads as out of it:
## `is_instance_valid`, never `target != null`, which a freed foe passes.
func _live() -> bool:
	return is_instance_valid(target) and not target.dying and target.hunting


func _health() -> float:
	if not is_instance_valid(target) or target.dying:
		return 0.0
	return _shown(float(target.fighter["hp"]) / maxi(1, int(target.fighter["maxHp"])))


## A share of its foe's health as the bar has it: none where it gives up.
func _shown(health: float) -> float:
	return clampf(inverse_lerp(_end, 1.0, health), 0.0, 1.0)


func _process(delta: float) -> void:
	# Out of the screen with nothing hunting: nothing to draw. This used to be
	# `target == null`, which a freed foe is too (Godot 4): a boss whose body
	# dissolved before its bar had faded left the bar frozen on the screen,
	# a blow's pale ghost on an empty bar, for good (PIX-288, PIX-232).
	if modulate.a == 0.0 and not _live():
		target = null
		return
	# Its name is on the bar: not over its head as well.
	var foe: Enemy = target as Enemy if is_instance_valid(target) else null
	if foe != null and foe.drawing != null and foe.drawing.name_plate != null:
		foe.drawing.name_plate.visible = not _live() and not foe.dying
	if foe != null:
		_show_props()
	var now := _health()
	if now < share:
		hold = GHOST_HOLD
	share = now
	var spent := foe != null and foe.stood_down
	var trailed := trail(ghost_share, share, 0.0 if spent else hold, delta, SPENT_DRAIN if spent else GHOST_DRAIN)
	ghost_share = trailed[0]
	hold = trailed[1]
	tube.show_share(share)
	ghost.size.x = _width(ghost_share)
	# In while it hunts; once it falls, out at once, its ghost draining as it
	# goes (PIX-345: held up for the ghost, it stood a second over the boss's
	# fall, and LEVEL UP and the win rose into it).
	var wanted := 1.0 if _live() or (spent and ghost_share > 0.0) else 0.0
	modulate.a = move_toward(modulate.a, wanted, delta * 3.0)
	if modulate.a == 0.0 and not _live():
		target = null
		ghost_share = share


## The ghost after `delta`: it holds, then drains toward the health shown,
## never below it. Returns [ghost, hold].
static func trail(ghost_at: float, health: float, held: float, delta: float, drain := GHOST_DRAIN) -> Array:
	if ghost_at <= health:
		return [health, 0.0]
	if held > 0.0:
		return [ghost_at, held - delta]
	return [maxf(health, ghost_at - drain * delta), 0.0]
