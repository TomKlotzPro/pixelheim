class_name WorldFx
extends Node2D
## areas: combat town
## What flashes and floats over the world (Solid Ground, PIX-260: moved out
## of world.gd as it was): damage numbers and words rising over heads, a
## skill's light where it lands, the level-up burst, what's won rising from
## where it was won (PIX-245), dust kicked up, a monster fading into view. A
## Node2D at the world's origin, so what it adds stands where it always did.

var world: World
## The skills' and weapons' strips (PIX-396).
var skills: SkillFx
## A kill's coins, sparks and drops on their way to the hero (PIX-492).
var loot: LootPop


func _ready() -> void:
	skills = SkillFx.new()
	# Internal: not one of the words and wins its children are.
	add_child(skills, false, Node.INTERNAL_MODE_FRONT)
	loot = LootPop.new()
	loot.world = world
	loot.fx = self
	add_child(loot, false, Node.INTERNAL_MODE_FRONT)
	GameState.unique_given.connect(_given)


## One of a kind handed over by somebody: shown as one out of a chest is, once
## the talk is over.
func _given(item_id: String) -> void:
	loot.keepsake(item_id, world.player.global_position, 0.0)


## A win's colours over the world (PIX-245): XP in a sea-glass green no
## other number uses (a blow is warm white, a heal mint, a fine piece blue),
## gold as the purse counts it, behind its coin; an item in its rarity's
## colour, lit to read on the ground rather than on paper (PIX-211's fine and
## epic), a common one cream like the words over the world.
const GAIN_TONES := {
	"xp": Color("7fe3d6"), "gold": UiStyle.GOLD, "common": UiStyle.CREAM,
	"fine": Color("8cc4ff"), "epic": Color("d99bff"), "unique": Color("ffb45a"),
}
## Where the foot of a win's lowest words stands, from the spot it was won
## (PIX-245): over a foe, above where the damage numbers go (their words rise
## from 18 to 30 px over it, a crit's to 34, while this rises far slower), so
## the killing blow's number and what it won never sit on each other; over
## the hero's head for what they pick up underfoot; just over a chest or the
## water.
const OVER_FOE := Vector2(0, -26)
const OVER_HERO := Vector2(0, -29)
const OVER_THING := Vector2(0, -10)
## A win's rows stack this far apart, upward (the words' line is 9 px tall); the
## first comes in once the blow's number has shown, each next this long after
## the one below it; the whole stays up this long from the last win that
## joined it, rising this far.
const GAIN_ROW := 12.0
const GAIN_FIRST := 0.15
const GAIN_STAGGER := 0.12
const GAIN_LIFE := 1.8
const GAIN_RISE := 14.0
## With motion reduced a win doesn't rise, while a damage number still does:
## it stands this much higher from the start, clear of the number's whole
## path.
const GAIN_STILL_LIFT := 8.0
## A row's mark: an item's 16 px icon and the purse's coin (drawn at the
## UI's 2x) come out about the words' height, and the icon at twice its art
## on screen at play zoom, as the pack shows it - in whole screen pixels
## whatever CameraRig.ZOOM is (a half, made for 4, drew them a pixel and a
## half wide at 3).
const GAIN_ICON := 2.0 / CameraRig.ZOOM

## The wins rising now, each {box, at, joined, gains, rows (key -> row),
## fresh, tween}: a new win near one of them soon enough joins it.
var _rising: Array[Dictionary] = []
## Everything floated on this visit, merged (the harness reports it).
var floated := Gains.none()
## Blows on one foe this close together add up into one number (PIX-334),
## and the number each foe (and colour) shows now: key -> {word, value,
## crit, at}.
const NUMBER_JOIN_S := 0.3
var _numbers := {}
## What the last pass kept the words clear of (keep_clear), for a word born
## after it.
var _reserved: Array[Rect2] = []
var _over: Array[Rect2] = []
## The figures at that pass: nothing rises on them (PIX-515). The hero's
## first, when there is one.
var _figures: Array[Rect2] = []
## A word over the world steps up clear of a level tag or a word already
## there (PIX-340, keep_clear), this far apart, at most this far.
const SLOT_MARGIN := 1.0
const MOST_LIFT := 36.0
## A big word, a row of a win further (PIX-693: LEVEL UP stood on a boss's
## win of three rows).
const BIG_LIFT := MOST_LIFT + GAIN_ROW
## A number (a blow on a foe, or the hero's own hurt or heal, PIX-576) steps
## up this far at most: over its own tag and
## no further (PIX-571: with no side free, at the view's edge under a pack's
## marks, it stood three cells over the foe it hit, among the others). Past
## that it shows where it is, drawn over the marks, and stays under the tags
## and names over it rather than on them (keep_clear, PIX-614).
const NUMBER_LIFT := 12.0
## A big word keeps this much air (PIX-515: a blow's grey number touched
## LEVEL UP's underside).
const BIG_MARGIN := 4.0
## Two words side by side stand a space apart (PIX-515: a foe's 11 beside
## the hero's red 4 read "114").
const SIDE_AIR := 3.0
## And how far under its top, where the HUD's Next line hangs.
const TOP_AIR := 18.0
## A blow's number with no room over its foe (step_aside) comes up at the
## foe's side: from ASIDE_NEAR to ASIDE_MOST px off, the nearest that is
## clear, ASIDE_DROP lower, so its rise ends beside the level tag, under
## the wins.
const ASIDE_NEAR := 14.0
const ASIDE_MOST := 22.0
const ASIDE_DROP := 6.0
## With no side free there, it comes this much lower (PIX-586): its foot
## by its foe's feet, its rise ending beside its head.
const ASIDE_LOW := 10.0
## How far a number rises.
const NUMBER_RISE := 12.0
## The most anything over the world goes up from where it is: a big word's
## rise and the most it steps up (reach).
const REACH := 16.0 + BIG_LIFT


## The words over the world are Alegreya Bold (PIX-549: Tom chose a smooth
## face over Pixeloid), this size on the canvas, drawn at
## CameraRig.LABEL_SCALE as the foes' level tags are: a font pixel a screen
## pixel at play zoom, crisp at any window size. Its dark outline is two
## pixels wide each side, which the engine asks 8 for (4 drew one pixel, lost
## on the sand path). The face is UiStyle.bold_font(), TEXT's cut: its
## trimmed line box is only what the rows are laid out by, the same whatever
## the words.
const FLOAT_PX := 24
const FLOAT_OUTLINE := 8
## How high the dock stands at the view's foot, in the world's pixels.
const DOCK := 32.0


## A word that rises and fades over where it happened (PIX-155: "dodged",
## "blocked"). A `big` one (PIX-211: LEVEL UP, a bell's "Dong!"; a fine or
## epic drop's name now rises with the rest of a win, show_gains) bursts in
## at twice its size unless motion is reduced, then settles at the face's
## own (anything larger dwarfs the fighters), and stays longer. A foe's own
## word (`who`, PIX-653: « Interrupted! ») keeps by its foe: it moves as its
## foe moves (a blow's shove, the chase) and stays under the other foes
## over it (keep_clear); stepped clear of its foe's tag and risen, in a
## pack's file beside the hero it stood over the next foe, read as theirs.
## `rise`: how far it rises, when less than its own (PIX-680: the barker's
## cry stays under the City's fountain).
func float_text(text: String, at: Vector2, color: Color, big := false, who: Node2D = null, rise := -1.0) -> void:
	var label := _floating(text, color)
	label.position = Vector2(Ink.centred(_ink(label), at.x), roundf(at.y))
	label.z_index = Foes.OVER_TAGS + (1 if big else 0)
	if big:
		label.set_meta("big", true)
		label.set_meta("most", BIG_LIFT)
	# By id: a door frees its foe while the word still rises (PIX-503).
	if who != null:
		label.set_meta("who", who.get_instance_id())
		label.set_meta("from", who.global_position)
	# A small word, as a number, goes no lower than it came up and stays
	# under the tags when it can't clear them (keep_clear; PIX-669: the Bone
	# Abbot's « blocked » after « blocked » climbed onto a kill's gold).
	if not big:
		label.set_meta("born", label.position.y)
	_stand(label)
	var tween := label.create_tween().set_parallel()
	if big:
		_pop(label, tween)
	_rise(label, tween, rise if rise >= 0.0 else (16.0 if big else 12.0), 1.8 if big else 0.6)


## How long what somebody says to the hero going by stays (Regard), a long line
## longer, and how far it rises: small, never burst in, and there to be read.
const SAID_S := 1.6
const SAID_MOST_S := 3.0
const SAID_RISES := 5.0
## How far up it may step over what was won there, how far from the screen's
## edge it keeps, and how far past that edge somebody is still heard.
const SAID_LIFT := 64.0
const SAID_EDGE := 4.0
const SAID_FROM := 48.0
## From one line of a floating word to the next: the face's own and a Label's spacing.
const LINE_APART := 3.0


## `text`, said over a head by somebody the hero passes, its top at `at` as
## float_text's: a long one on several lines, the last of them there, and all of
## it on the screen, whoever stands at its edge.
func say(text: String, at: Vector2) -> Label:
	var words := Standing.addressed(text)
	var label := _floating(words if "\n" in words else BanquetScene.in_lines(words), UiStyle.CREAM)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var ink := _ink(label)
	label.position = Vector2(Ink.centred(ink, at.x), roundf(at.y - (label.text.count("\n") - words.count("\n")) * _line() * CameraRig.LABEL_SCALE))
	var seen := _view().grow(-SAID_EDGE)
	if seen.grow(SAID_FROM).has_point(at):
		var least := seen.position - ink.position
		label.position.x = roundf(clampf(label.position.x, least.x, maxf(least.x, seen.end.x - ink.end.x)))
		label.position.y = ceilf(maxf(label.position.y, least.y + SAID_RISES))
	label.z_index = Foes.OVER_TAGS
	label.set_meta("born", label.position.y)
	label.set_meta("most", SAID_LIFT)
	_stand(label)
	_rise(label, label.create_tween().set_parallel(), SAID_RISES, clampf(words.length() / BanquetScene.LETTERS, SAID_S, SAID_MOST_S))
	return label


## `text` over a head whose top is `at`, there till whoever asked takes it away
## (a scene's words, read while the world is held).
func over(text: String, at: Vector2) -> Label:
	var label := _floating(text, UiStyle.CREAM)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = (at - Vector2(label.size.x / 2.0, label.size.y) * CameraRig.LABEL_SCALE).round()
	label.z_index = Foes.OVER_TAGS
	add_child(label)
	return label


## Up `by` pixels in `life` seconds on `tween`, fading at the end, then gone.
func _rise(label: Label, tween: Tween, by: float, life: float) -> void:
	label.set_meta("came", label.position.y)
	tween.tween_property(label, "position:y", label.position.y - by, life).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, 0.6).set_delay(life - 0.35)
	tween.chain().tween_callback(label.queue_free)


## The UI's bold face at FLOAT_PX and the label scale (PIX-549), outlined in
## the night (PIX-194): a smooth face takes a real outline, where the pixel
## face's drew only in the letters' hollows and wanted stacked shadows
## (PIX-484: on the sand path a gold "+10" read "+11", a "30" "31").
func _floating(text: String, color: Color) -> Label:
	var label := Label.new()
	# French's narrow space before « ! » is a screen pixel at the float's
	# scale, lost in the outlines either side (PIX-657: « Interrompu! »):
	# here it is a word space wide.
	label.text = text.replace(" ", " ")
	var look := LabelSettings.new()
	look.font = UiStyle.bold_font()
	look.font_size = FLOAT_PX
	look.font_color = color
	look.outline_size = FLOAT_OUTLINE
	look.outline_color = UiStyle.NIGHT
	label.label_settings = look
	label.size = label.get_minimum_size()
	label.scale = Vector2.ONE * CameraRig.LABEL_SCALE
	# Bright at night too (PIX-221).
	label.material = Lights.unshaded()
	return label


## A word over the world on its own stand (PIX-340): the label rises and
## fades on its own tween, the stand lifts it clear of what was there first
## (keep_clear). Gone with its word.
func _stand(label: Label) -> void:
	var stand := Node2D.new()
	stand.set_meta("word", label)
	label.tree_exited.connect(stand.queue_free)
	# A foe's word rides on a node of its own (_ride): the stand's height is
	# its lift.
	var holder := stand
	if label.has_meta("who"):
		holder = Node2D.new()
		stand.add_child(holder)
	holder.add_child(label)
	add_child(stand)
	# Clear from its first frame (PIX-469: a blow landing after the frame's
	# pass began on the tag, and stepped up a frame late).
	keep_clear(_reserved, _over, _figures)


## Each word over the world, oldest first, stepped up just clear
## (TextBudget.rise) of `reserved` (the level tags shown, Foes' pass), of the
## wins rising and of the words before it - never back down, so it doesn't
## jump about as the foes move. Words rising together at one pace stay clear.
## The wins step up clear of the tags first, each whole (PIX-343: they rise
## at each kill again, among the pack's tags). None rises into the HUD's
## plates at the top, `over` (where they stand over the world: the boss bar,
## a title card, a hint): it stays under them (TextBudget.room_under,
## PIX-345: LEVEL UP was cut by the boss bar).
## None stands on `figures`, the hero's first, then each foe's "!"
## (PIX-515: a win's rows came up across the hero's head, their own red
## number on their face): over them instead, where a number of the hero's
## and what they won belong; a blow's number on a foe never goes there
## (step_aside). A foe's own word stays under the other foes over it as
## under the plates (_ride, PIX-653).
func keep_clear(reserved: Array[Rect2], over: Array[Rect2] = [], figures: Array[Rect2] = []) -> void:
	_reserved = reserved
	_over = over
	_figures = figures
	var taken: Array[Rect2] = reserved + figures
	var tags := taken.duplicate()
	for win: Dictionary in _rising:
		if is_instance_valid(win["box"]):
			taken.append_array(_lift_win(win, tags, over))
	for stand: Node in get_children():
		if not stand.has_meta("word") or stand.is_queued_for_deletion() or not is_instance_valid(stand.get_meta("word")):
			continue
		var word: Label = stand.get_meta("word")
		var others := _ride(word)
		var lifted := -(stand as Node2D).position.y
		# Where it would be drawn unlifted.
		var rect := _drawn(word)
		rect.position.y += lifted
		var margin := BIG_MARGIN if word.has_meta("big") else SLOT_MARGIN
		var wide := rect.grow_individual(SIDE_AIR, 0.0, SIDE_AIR, 0.0)
		var up := TextBudget.rise(taken, wide, margin, lifted, float(word.get_meta("most", MOST_LIFT)))
		# A number or a small word with no clear height within its most stays
		# under the tags and names over where it came up, and no lower than
		# there (PIX-614: lifted its most, the hero's 15 stood on « The Seam
		# Warden », a name too tall with its tag to clear; PIX-669: a word on
		# a win). `risen`: its own rise so far.
		if word.has_meta("born") and taken.any(func(other: Rect2) -> bool: return other.intersects(Rect2(wide.position - Vector2(0, up), wide.size).grow(margin))):
			var risen := float(word.get_meta("born")) - word.position.y
			var came := Rect2(wide.position + Vector2(0, risen), wide.size)
			up = maxf(minf(up, TextBudget.room_under(reserved, came, margin) - risen), -risen)
		var ceiling := TextBudget.room_under(over, rect, SLOT_MARGIN, true)
		# A foe's word under the foes over where it came up, its rise and all.
		if not others.is_empty():
			var risen := float(word.get_meta("came", word.position.y)) - word.position.y
			ceiling = minf(ceiling, TextBudget.room_under(others, Rect2(rect.position + Vector2(0, risen), rect.size), margin) - risen)
		# What is said is read whole: never up past the top of the screen.
		if word.has_meta("most") and _view().has_area():
			ceiling = minf(ceiling, maxf(0.0, rect.position.y - _view().position.y))
		lifted = minf(up, ceiling)
		(stand as Node2D).position.y = -lifted
		rect.position.y -= lifted
		# With its air, for the words after it.
		taken.append(rect.grow(margin - SLOT_MARGIN))


## A foe's own word (float_text's `who`) moved as its foe has since it came
## up, and the other foes' figures, which it stays under; none for any other
## word. Its foe freed (a door), it stays where it is.
func _ride(word: Label) -> Array[Rect2]:
	var foe := instance_from_id(int(word.get_meta("who", 0))) as Node2D
	if foe == null:
		return []
	(word.get_parent() as Node2D).position = foe.global_position - (word.get_meta("from") as Vector2)
	return _others(foe)


## A blow's number on a foe, `label` placed over it and not yet shown, put
## at the foe's side when the place over it is taken (PIX-515): the hero
## stands there (stepped up clear of them, the slime's 14 floated over the
## hero's head and read as damage taken), the foe's "!" does, or a win or
## a word is there (a 14 stood between a hound's tag and the last hound's
## gold, three rows on one spot). The side away from the hero first, the
## nearest place its whole rise is clear of everything; with none, where it
## was (keep_clear steps it up), or the far side at ASIDE_MOST when that
## step would end over the hero's head.
## Another foe standing where it would rise sends it to the side too
## (PIX-571: a pack in a file, an orc's 81 came up over the orc behind and
## read as that one's), and no side is a place the camera doesn't show (the
## hero at the view's edge, a fireball's number stepped aside off the
## screen: every hit shows its number). With no side free at ASIDE_DROP, a
## little lower, to ASIDE_LOW (PIX-586: in a file of three the bottom one's
## number, the hero at one side and the middle one's number at the other,
## stood on the middle orc). The hero's own number (`who` the hero) rises
## off their head, so their figure is only what it keeps beside, and it
## comes up at their head's side when a foe stands over them (PIX-586: on
## the orc above, it read as a blow dealt to it).
func step_aside(label: Label, who: Object = null) -> void:
	var ink := _ink(label)
	var rect := Rect2(label.position + ink.position, ink.size)
	# The hero's own: their figure, _figures' first, kept apart.
	var own := world != null and who != null and who == world.player
	var floats := shown() + _figures.slice(int(own)) + _others(who)
	# Where it would go: up clear of the tags (and the hero's figure, for
	# their own), then its rise.
	var lifted := TextBudget.rise(_reserved + _figures.slice(0, int(own)), rect, SLOT_MARGIN, 0.0, NUMBER_LIFT)
	var path := rect.grow_individual(SIDE_AIR, NUMBER_RISE, SIDE_AIR, 0.0).grow(SLOT_MARGIN)
	var over := Rect2(path.position - Vector2(0, lifted), path.size)
	if not floats.any(func(other: Rect2) -> bool: return other.intersects(over)):
		return
	floats.append_array(_reserved + _figures.slice(0, int(own)))
	var away := 1.0 if _figures.is_empty() or rect.get_center().x >= _figures[0].get_center().x else -1.0
	for drop: float in ([0.0] if own else [ASIDE_DROP, ASIDE_LOW]):
		var off := ASIDE_NEAR
		while off <= ASIDE_MOST:
			for side: float in [away, -away]:
				var there := Rect2(path.position + Vector2(side * off, drop), path.size)
				if _seen(there) and not floats.any(func(other: Rect2) -> bool: return other.intersects(there)):
					label.position += Vector2(side * off, drop)
					return
			off += 2.0
	# Both sides taken (a pack's busiest fight) and the hero over it: the far
	# side all the same, where keep_clear's step up is beside the hero, not
	# over their head.
	if not own and not _figures.is_empty() and _figures[0].intersects(over.grow_individual(0.0, MOST_LIFT, 0.0, 0.0)):
		label.position += Vector2(away * ASIDE_MOST, ASIDE_DROP)


## The figures of the foes about, but `who`'s own (Foes.HERO about their
## feet, as the hero's): where another's number never comes up. One falling
## or lying as bones is no figure to keep off (PIX-571).
func _others(who: Object) -> Array[Rect2]:
	var out: Array[Rect2] = []
	if who == null or not is_inside_tree():
		return out
	for foe: Node in get_tree().get_nodes_in_group("mobs"):
		var enemy := foe as Enemy
		if enemy != null and (enemy.dying or enemy.state == EnemyState.PILE):
			continue
		if foe != who and foe is Node2D and not foe.is_queued_for_deletion():
			out.append(Rect2((foe as Node2D).global_position + Foes.HERO.position, Foes.HERO.size))
	return out


## Whether the camera shows all of `rect` (no world, a test's: it does).
func _seen(rect: Rect2) -> bool:
	if world == null or world.camera_rig == null or world.camera_rig.camera == null:
		return true
	return world.camera_rig.in_view(rect.position) and world.camera_rig.in_view(rect.end)


## What rises over the world now, where it's drawn: each win whole, then
## each word (the harness's hudclash=).
func shown() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for win: Dictionary in _rising:
		if not is_instance_valid(win["box"]) or (win["box"] as Node).is_queued_for_deletion():
			continue
		var rects: Array[Rect2] = []
		for line: Node in (win["box"] as Node).get_children():
			for part: String in ["text", "then"]:
				if line.has_node(part) and not line.is_queued_for_deletion():
					rects.append(_drawn(line.get_node(part) as Label))
		if not rects.is_empty():
			out.append(rects.reduce(func(whole: Rect2, rect: Rect2) -> Rect2: return whole.merge(rect), rects[0]))
	for stand: Node in get_children():
		# Not a word on its way out: a number joined into the next (PIX-334)
		# is freed at the frame's end, and the next stepped aside of it,
		# side to side at every blow (PIX-515).
		if stand.has_meta("word") and not stand.is_queued_for_deletion() and is_instance_valid(stand.get_meta("word")) and not (stand.get_meta("word") as Node).is_queued_for_deletion():
			out.append(_drawn(stand.get_meta("word")))
	return out


## Every word over the world taken away: with the world held (a scene, a box) they would
## hang there all through it.
func hush() -> void:
	for stand in get_children():
		if stand.has_meta("word"):
			stand.queue_free()


## Every word and every win over the world gone at once, with what they told of
## (RetellFeature.back).
func drop_all() -> void:
	hush()
	for win: Dictionary in _rising:
		if is_instance_valid(win["box"]):
			(win["box"] as Node).queue_free()
	_rising.clear()


## Where what rises over the world may still go (PIX-345: the Victory card
## stood on a boss's win; HudCards.title_card stands clear of it): each of shown
## up as far as it may yet rise and step up.
func reach() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for rect in shown():
		out.append(rect.grow_individual(0.0, REACH, 0.0, 0.0))
	# A kill's float not up yet, its coins still on their way (PIX-492):
	# the room its rows will take over where it fell.
	for due: Dictionary in loot.to_come():
		var rows := Gains.rows(due["gains"])
		var wide := 0.0
		for row in rows:
			wide = maxf(wide, ink_of(Gains.line(row)).size.x + GAIN_ROW)
		var at: Vector2 = due["at"]
		out.append(Rect2(at.x - wide / 2.0, at.y - GAIN_ROW * rows.size(), wide, GAIN_ROW * rows.size()).grow_individual(0.0, REACH, 0.0, 0.0))
	return out


## How many wins are rising over the world now (the harness's rising=).
func rising_now() -> int:
	return _rising.filter(func(win: Dictionary) -> bool: return is_instance_valid(win["box"]) and not (win["box"] as Node).is_queued_for_deletion()).size()


## A win's rows lifted together just clear of `reserved`, never back down,
## and under `over` (its lift kept on the win, for _lay_out); where its
## words are drawn now.
func _lift_win(win: Dictionary, reserved: Array[Rect2], over: Array[Rect2]) -> Array[Rect2]:
	var lines: Array = (win["box"] as Node).get_children().filter(func(line: Node) -> bool: return not line.is_queued_for_deletion())
	var rects: Array[Rect2] = []
	for line: Node in lines:
		for part: String in ["text", "then"]:
			if line.has_node(part):
				rects.append(_drawn(line.get_node(part) as Label))
	if rects.is_empty():
		return rects
	var lifted: float = win.get("lift", 0.0)
	var whole := rects[0]
	for rect in rects:
		whole = whole.merge(rect)
	# Where it would be drawn unlifted.
	whole.position.y += lifted
	var step := minf(TextBudget.rise(reserved, whole, SLOT_MARGIN, lifted, MOST_LIFT), TextBudget.room_under(over, whole, SLOT_MARGIN, true)) - lifted
	if step != 0.0:
		win["lift"] = lifted + step
		for line: Node2D in lines:
			line.position.y -= step
		for i in rects.size():
			rects[i].position.y -= step
	# Across, inside the view, its icons too (PIX-669: a bow's long name won
	# at the view's left edge began off the screen, its icon cut).
	var seen := _view()
	if seen.has_area():
		for line: Node in lines:
			var icon := line.get_node_or_null("icon") as Sprite2D
			if icon != null:
				whole = whole.merge(Rect2(icon.global_position, icon.texture.get_size() * icon.global_scale))
		var shift := clampf(whole.position.x, seen.position.x, maxf(seen.position.x, seen.end.x - whole.size.x)) - whole.position.x
		shift = ceilf(shift) if shift > 0.0 else floorf(shift)
		if shift != 0.0:
			(win["box"] as Node2D).position.x += shift
			for i in rects.size():
				rects[i].position.x += shift
		# And over the dock at the view's foot, where they were read through it.
		var lift := floorf(minf(0.0, seen.end.y - DOCK - whole.end.y))
		if lift < 0.0:
			(win["box"] as Node2D).position.y += lift
			for i in rects.size():
				rects[i].position.y += lift
	return rects


## What the camera shows of the world, or nothing (a test's world has no
## camera).
func _view() -> Rect2:
	if world == null or world.camera_rig == null or world.camera_rig.camera == null:
		return Rect2()
	return world.camera_rig.view_rect()


## Where a floating label's words are drawn in the world, at rest: bursting
## in (_pop) it grows about its pivot, which moves its origin meanwhile
## (PIX-680 review: measured half its width west, Jory's cry was lifted off
## the hero and kept that lift, onto Odette).
static func _drawn(label: Label) -> Rect2:
	var rest := label.global_position + label.pivot_offset * (label.scale - Vector2.ONE * CameraRig.LABEL_SCALE)
	return Rect2(rest + _ink(label).position, _ink(label).size)


## The pixels a floating label's words draw, from its top left (PIX-268).
## Its box is no measure: taken before the label is in the tree, it is the
## fallback font's at twice the size, and a number centred on it sat five
## pixels or so left of its foe.
static func _ink(label: Label) -> Rect2:
	# Measured once a text: the pass that keeps words clear asks every frame.
	if label.get_meta("inked", "") != label.text:
		label.set_meta("ink", ink_of(label.text))
		label.set_meta("inked", label.text)
	return label.get_meta("ink")


## The pixels a floating word draws (its outline apart), in the world's
## pixels from its label's top left: the face's ink at the label scale, each of
## its lines in the middle of the widest.
static func ink_of(text: String) -> Rect2:
	var lines := text.split("\n")
	var wides := Array(lines).map(func(line: String) -> float: return _measure(line).x / CameraRig.LABEL_SCALE)
	var ink := Rect2()
	for i in lines.size():
		var line := Ink.of_text(lines[i], UiStyle.bold_font(), FLOAT_PX)
		line.position += Vector2((wides.max() - wides[i]) / 2.0, i * _line())
		ink = ink.merge(line) if i > 0 else line
	return Rect2(ink.position * CameraRig.LABEL_SCALE, ink.size * CameraRig.LABEL_SCALE)


static func _line() -> float:
	return UiStyle.bold_font().get_height(FLOAT_PX) + LINE_APART


## The face's own measure of `text`, in the world's pixels.
static func _measure(text: String) -> Vector2:
	return UiStyle.bold_font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, FLOAT_PX) * CameraRig.LABEL_SCALE


## A label bursting in at twice its size (PIX-209, PIX-211), not when motion
## is reduced: about the middle of its words.
func _pop(label: Label, tween: Tween) -> void:
	if GameState.settings.reduce_motion:
		return
	# The pivot is in the label's own pixels, the ink in the world's; and a
	# pivot moves a label whose scale at rest isn't 1 (by pivot * (1 - scale)),
	# so its place gives that back: it settles where it was put.
	var pivot := _ink(label).get_center() / CameraRig.LABEL_SCALE
	label.pivot_offset = pivot
	label.position -= pivot * (1.0 - CameraRig.LABEL_SCALE)
	label.scale = Vector2.ONE * 2.0 * CameraRig.LABEL_SCALE
	tween.tween_property(label, "scale", Vector2.ONE * CameraRig.LABEL_SCALE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## A number over a head. Each lands a few pixels off the last (PIX-209), so
## a flurry reads as blows, not one smudge; a crit comes in gold with a "!"
## and a spark, bursting in at twice its size unless motion is reduced.
## Blows on one `who` in one colour within NUMBER_JOIN_S add up into one
## number (PIX-334: a pack's flurry read as a heap of numbers).
func float_number(value: int, at: Vector2, color: Color, crit := false, who: Object = null) -> void:
	var key := "%d:%s" % [who.get_instance_id(), color.to_html()] if who != null else ""
	var now := GameClock.seconds()
	var last: Dictionary = _numbers.get(key, {})
	var joined: bool = not last.is_empty() and now - float(last["at"]) <= NUMBER_JOIN_S and is_instance_valid(last["word"])
	if joined:
		(last["word"] as Node).queue_free()
		value += int(last["value"])
		crit = crit or bool(last["crit"])
	var label := _floating(str(value) + ("!" if crit else ""), UiStyle.BRASS_LIGHT if crit else color)
	label.position = Vector2(Ink.centred(_ink(label), at.x + randf_range(-4.0, 4.0)), roundf(at.y - (4 if crit else 0)))
	label.z_index = Foes.OVER_TAGS + (1 if crit else 0)
	# Counting up where the number it takes over began (PIX-515: placed
	# anew, it went from one side of its foe to the other at every blow).
	# The hero's own (a blow taken, a heal) belongs over their head, and
	# steps up no further than a foe's (PIX-576: it rose two cells over it),
	# at its side with a foe over them (PIX-586, step_aside).
	label.set_meta("most", NUMBER_LIFT)
	if joined:
		var spot: Vector2 = last["spot"]
		label.position = Vector2(Ink.centred(_ink(label), spot.x), spot.y)
	else:
		step_aside(label, who)
	# Where it came up: under a tag it can't clear, it goes no lower (keep_clear).
	label.set_meta("born", label.position.y)
	_stand(label)
	if key != "":
		_numbers[key] = {"word": label, "value": value, "crit": crit, "at": now, "spot": Vector2(label.position.x + _ink(label).get_center().x, label.position.y)}
	# The foes gone by leave their keys: let them go now and then.
	if _numbers.size() > 64:
		for stale: String in _numbers.keys():
			if now - float(_numbers[stale]["at"]) > NUMBER_JOIN_S:
				_numbers.erase(stale)
	var life := 0.8 if crit else 0.6
	var tween := label.create_tween().set_parallel()
	if crit:
		_pop(label, tween)
		skill_flash(at + Vector2(0, 10), UiStyle.BRASS_LIGHT)
	tween.tween_property(label, "position:y", label.position.y - NUMBER_RISE, life).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, life).set_delay(life * 0.4)
	tween.chain().tween_callback(label.queue_free)


## Every blow's number over the world let go at once, as a fight's end is
## talked out (PIX-689: the blow that made the Hollow Captain stand down
## hung half faded under his name through his talk, the world held).
func drop_numbers() -> void:
	for key: String in _numbers:
		var word: Variant = _numbers[key]["word"]
		if is_instance_valid(word):
			(word as Node).queue_free()
	_numbers.clear()


## A skill's light where it lands: the ground lit for a breath, and a soft
## burst that swells and fades, unless the skill's own strips stand there
## (`glow` false, PIX-396: they took the ground's light with the burst).
## Behind `under` and moving with them when given (PIX-515: a level's two
## bursts hid the hero whole). Held `linger` seconds before it fades (a new
## corner of the house, PIX-639: gone in half a second, it went unseen).
func skill_flash(at: Vector2, color: Color, glow := true, under: Node2D = null, linger := 0.0) -> void:
	# A spell lights the ground for a breath where it lands (PIX-221).
	var flare := Lights.make(at, 96.0, color, 0.8)
	flare.remove_from_group("lights")
	flare.energy = 0.8
	if world.lights != null:
		flare.energy *= maxf(0.35, world.lights.dark)
	add_child(flare)
	var dim := flare.create_tween()
	dim.tween_property(flare, "energy", 0.0, 0.45).set_ease(Tween.EASE_IN).set_delay(linger)
	dim.tween_callback(flare.queue_free)
	if not glow:
		return
	var burst := Sprite2D.new()
	burst.texture = _glow()
	burst.material = Lights.glow()
	burst.modulate = Color(color, 0.85)
	burst.scale = Vector2(0.4, 0.6)
	if under != null:
		burst.show_behind_parent = true
		under.add_child(burst)
	else:
		burst.z_index = 5
		add_child(burst)
	burst.global_position = at
	var bloom := burst.create_tween().set_parallel()
	bloom.tween_property(burst, "scale", Vector2(1.6, 2.2), 0.35).set_ease(Tween.EASE_OUT)
	bloom.tween_property(burst, "modulate:a", 0.0, 0.35).set_delay(linger)
	bloom.chain().tween_callback(burst.queue_free)


## A soft round glow, wider than it is tall: light lying on the ground.
static func _glow() -> Texture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color.WHITE)
	gradient.set_color(1, Color(1, 1, 1, 0))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.width = 35
	texture.height = 22
	return texture


## A level gained (PIX-211): a gold burst on the hero, LEVEL UP over their
## head (back in PIX-343, Tom: it was cool to see; it steps up clear of the
## tags, keep_clear) and the experience line flashing; its words go on the
## plate (Messages), after the fight.
func level_up_burst() -> void:
	if world.player == null:
		return
	skill_flash(world.player.global_position, UiStyle.GOLD, true, world.player)
	skill_flash(world.player.global_position + Vector2(0, -12), UiStyle.BRASS_LIGHT, true, world.player)
	float_text(Text.t("LEVEL UP"), world.player.global_position + Player.OVER - Vector2(0, 18), UiStyle.GOLD, true)
	world.hud.dock.plate.flash_xp()


## A win floating up from where it was won (PIX-245: less to read in the
## log): XP, gold, then each item with its icon, in its rarity's colour, a
## fine or epic piece bursting in as its name did (PIX-211). A win soon after
## another nearby joins it (Gains.joins): its rows count up in place, so a
## pack felled in a few blows reads "+36 XP" once. With motion reduced
## nothing rises or bursts: the rows fade in where they stand (a little
## higher, GAIN_STILL_LIFT), then out. A kill's win rises as it falls, in a
## fight too (PIX-343: Tom liked seeing the gold come; v0.256 held it to the
## fight's end), stepped up clear of the pack's tags (keep_clear). Not
## `tallied` when it is a share of a win already counted (burst_gains).
## `at_once` for what no blow's number comes before (a chest opened): its
## rows come in as E is pressed, not GAIN_FIRST later (PIX-571: a camp's
## chest read as paying its 30 gold with no word, the float a moment late).
func show_gains(gains: Dictionary, at: Vector2, tallied := true, at_once := false) -> void:
	if Gains.is_empty(gains):
		return
	if tallied:
		Gains.merge(floated, gains)
	var now := GameClock.seconds()
	for i in range(_rising.size() - 1, -1, -1):
		var gone: Variant = _rising[i]["box"]
		if not is_instance_valid(gone) or (gone as Node).is_queued_for_deletion():
			_rising.remove_at(i)
	var win := {}
	for rising: Dictionary in _rising:
		if Gains.joins(rising["at"], rising["joined"], at, now):
			win = rising
			break
	var late := false
	if win.is_empty():
		# A kill's float comes up as its first spark lands (PIX-492), among
		# words born since the blow: it steps clear of them as it comes.
		late = not tallied
		var box := Node2D.new()
		box.position = (at - Vector2(0, GAIN_STILL_LIFT if GameState.settings.reduce_motion else 0.0)).round()
		box.z_index = Foes.OVER_TAGS
		add_child(box)
		win = {"box": box, "at": at, "joined": now, "gains": Gains.none(), "rows": {}, "fresh": not at_once, "tween": null}
		_rising.append(win)
	win["joined"] = now
	Gains.merge(win["gains"], gains)
	_lay_out(win)
	if late:
		var words: Array[Rect2] = _reserved + _figures
		for stand: Node in get_children():
			if stand.has_meta("word") and not stand.is_queued_for_deletion() and is_instance_valid(stand.get_meta("word")):
				words.append(_drawn(stand.get_meta("word")))
		# And of the wins rising already (PIX-689: a kill's XP, too late to
		# join its coins' win, stood on its « +3 gold »).
		for other: Dictionary in _rising:
			if other != win:
				words.append_array(_rows_drawn(other))
		_lift_win(win, words, _over)
	_hold(win, tallied)


## The `gold` a talk has brought, over the hero once its `box` is closed, unless the world
## goes with it; nothing for none, nor for what they were told to keep (KeepIt).
func earned(gold: int, box: Node) -> void:
	box.tree_exited.connect(func() -> void:
		if gold > 0 and not box.has_meta(KeepIt.KEPT) and is_instance_valid(world) and world.is_inside_tree():
			Sound.play("coin_gain")
			show_gains({"gold": gold}, world.player.global_position + OVER_HERO, true, true))


## What a chest or a find on the ground at `feet` held: one of a kind comes up
## out of it, named, and hangs there in its light (LootPop.keepsake); anything
## else floats up `over` it as any win does.
func show_find(gains: Dictionary, feet: Vector2, over: Vector2, at_once := false) -> void:
	var rest := gains.duplicate(true)
	for item: Dictionary in gains["items"]:
		if Catalog.is_unique(item["id"]):
			rest["items"].erase(item)
			var kept := Gains.none()
			kept["items"].append(item)
			Gains.merge(floated, kept)
			loot.keepsake(item["id"], feet, 0.0)
	show_gains(rest, feet + over, true, at_once)


## A unique's name over where it hangs, `at` its middle, and what it does under
## the name: in after `delay` seconds, gone after `life` of them, both kept
## within the view.
func name_unique(item_id: String, at: Vector2, delay: float, life: float) -> void:
	var seen := _view()
	var top := at.y - ItemIcons.LARGE / 2.0 - 2.0 * GAIN_ROW
	# Under the feet it rose from, where the banner along the view's top would hide the name.
	if seen.has_area() and top < seen.position.y + TOP_AIR:
		top = at.y - LootPop.HANG.y + GAIN_ROW / 2.0
	for row: Array in [[Catalog.item_name(item_id), GAIN_TONES["unique"]], [InventoryState.quirk_line(item_id), UiStyle.CREAM]]:
		var label := _floating(row[0], row[1])
		var ink := _ink(label)
		var left := Ink.centred(ink, at.x)
		if seen.has_area():
			left = clampf(left, seen.position.x + SIDE_AIR, maxf(seen.position.x + SIDE_AIR, seen.end.x - SIDE_AIR - ink.end.x))
		label.position = Vector2(left, roundf(top))
		label.z_index = Foes.OVER_TAGS
		label.modulate.a = 0.0
		add_child(label)
		var tween := label.create_tween()
		tween.tween_property(label, "modulate:a", 1.0, 0.25).set_delay(delay)
		tween.tween_property(label, "modulate:a", 0.0, 0.4).set_delay(maxf(0.0, life - delay - 0.25))
		tween.tween_callback(label.queue_free)
		top += GAIN_ROW


## The world moved by `by` under the hero (HandOver, the village's gate): what
## floats now goes with the ground it rose from, and this layer stays at the
## world's origin, where whatever comes next is placed. Moved itself, it held
## every later number, win and burst a map's width off for the rest of the
## session.
func shift(by: Vector2) -> void:
	for floating: Node in get_children():
		HandOver.shift(floating as CanvasItem, by)
	_numbers.clear()
	for win: Dictionary in _rising:
		if is_instance_valid(win["box"]) and not (win["box"] as Node).is_queued_for_deletion():
			win["at"] += by
			win["top"] = float(win["top"]) + by.y
			_hold(win, false)


## Where a win's rows' words are drawn now, none for a win gone.
static func _rows_drawn(win: Dictionary) -> Array[Rect2]:
	var rects: Array[Rect2] = []
	if not is_instance_valid(win["box"]) or (win["box"] as Node).is_queued_for_deletion():
		return rects
	for line: Node in (win["box"] as Node).get_children():
		for part: String in ["text", "then"]:
			if line.has_node(part) and not line.is_queued_for_deletion():
				rects.append(_drawn(line.get_node(part) as Label))
	return rects


## A kill's win, from the foe that stood at `feet` (PIX-492): its coins
## burst out and fly to the hero, its XP rises as sparks, its drops hop out
## (LootPop; more of it for a `grand` win, a boss's or a named monster's),
## and the float over where it fell counts up as each lands, to the same
## words it showed at once before. The win is tallied here, whole, as it was
## paid: only the look takes its time. With motion reduced nothing flies:
## the float as show_gains gives it.
func burst_gains(gains: Dictionary, feet: Vector2, grand := false) -> void:
	if GameState.settings.reduce_motion or Gains.is_empty(gains):
		show_gains(gains, feet + OVER_FOE)
		# The kill's ring, held for the coins (world_foes.gd), off the dice.
		if int(gains.get("gold", 0)) > 0:
			Sound.play("coin_gain", false)
		return
	Gains.merge(floated, gains)
	loot.burst(gains, feet + OVER_FOE, feet, grand)


## A win's rows from the bottom up, each centred over the spot: a row it
## already shows counts up in place (a bump unless motion is reduced), a new
## one comes in after the last (all at once with motion reduced).
func _lay_out(win: Dictionary) -> void:
	var box: Node2D = win["box"]
	var shown: Dictionary = win["rows"]
	var still: bool = GameState.settings.reduce_motion
	var delay := GAIN_FIRST if win["fresh"] else 0.0
	var lift := 0.0
	var rows := Gains.rows(win["gains"])
	# A row whose key went (XP alone, then gold beside it: one purse row,
	# Gains.rows) gives way.
	var purse_went := false
	for key: String in shown.keys():
		if not rows.any(func(row: Dictionary) -> bool: return row["key"] == key):
			purse_went = purse_went or key in ["xp", "gold"]
			(shown[key] as Node).queue_free()
			shown.erase(key)
	for row: Dictionary in rows:
		var line: Node2D = shown.get(row["key"])
		if line == null:
			line = _gain_row(row)
			box.add_child(line)
			shown[row["key"]] = line
			if purse_went and row["key"] == "gold+xp":
				# The purse's line carries on, its gold beside its XP now
				# (PIX-492: a spark landed, then a coin): counted up where it
				# stands, never a second entrance.
				_bump(line)
			else:
				_come_in(line, delay, row["tone"] in ["fine", "epic", "unique"])
				if not still:
					delay += GAIN_STAGGER
		elif (line.get_node("text") as Label).text != row["text"] or _then(line) != row.get("then", ""):
			(line.get_node("text") as Label).text = row["text"]
			if line.has_node("then"):
				(line.get_node("then") as Label).text = "· " + row["then"]
			_fit_row(line)
			_bump(line)
		line.position = Vector2(0, -lift - float(win.get("lift", 0.0)))
		lift += GAIN_ROW
	win["fresh"] = false


## One row of a win: its mark (an item's icon when there's art for it, the
## purse's coin for gold, a folded note for a thanks) and its words in the row's colour, about the row's
## foot so it bursts about its middle; the purse's XP after its gold in the
## XP's own colour (PIX-340: "+36 gold · +7 XP", one line).
func _gain_row(row: Dictionary) -> Node2D:
	var line := Node2D.new()
	var label := _floating(row["text"], GAIN_TONES.get(row["tone"], UiStyle.CREAM))
	label.name = "text"
	line.add_child(label)
	if row.has("then"):
		var then := _floating("· " + row["then"], GAIN_TONES["xp"])
		then.name = "then"
		line.add_child(then)
	var art: Texture2D = null
	if row["item"] != "":
		art = ItemIcons.texture(row["item"])
	elif row["tone"] == "gold":
		art = UiStyle.coin()
	elif row["tone"] == "thanks":
		# The folded note of the journal's pages, a pixel of it one of the world's.
		art = Ink.part(Book.texture("journal/thanks"), Rect2(0, 4, 11, 8))
	if art != null:
		var icon := Sprite2D.new()
		icon.name = "icon"
		icon.texture = art
		icon.centered = false
		icon.scale = Vector2.ONE * (1.0 if row["tone"] == "thanks" else GAIN_ICON)
		# Bright at night, as the words are (PIX-221).
		icon.material = Lights.unshaded()
		line.add_child(icon)
	_fit_row(line)
	return line


## A row's pieces placed about its foot (the foot of its words): the mark,
## two pixels' gap, the words, centred together. The label's box runs wider
## and taller than the words it draws from its top left, so they're placed
## by the font's measure of the words, not by the box, and across by their
## ink (PIX-268: not the face's spacing after them).
func _fit_row(line: Node2D) -> void:
	var label: Label = line.get_node("text")
	label.size = label.get_minimum_size()
	var words := _measure(label.text)
	var ink := _ink(label)
	var then: Label = line.get_node_or_null("then")
	# The XP after the gold, a space's width on (the face's own).
	var gap := _measure(" ").x
	var after := gap + _ink(then).size.x if then != null else 0.0
	var icon: Sprite2D = line.get_node_or_null("icon")
	var side := icon.texture.get_size().x * icon.scale.x if icon != null else 0.0
	var indent := side + 2.0 if icon != null else 0.0
	var left := Ink.centred(Rect2(0, 0, indent + ink.size.x + after, 0), 0.0)
	if icon != null:
		icon.position = Vector2(left, -roundf((words.y + icon.texture.get_size().y * icon.scale.y) / 2.0))
	label.position = Vector2(left + indent - ink.position.x, -words.y)
	if then != null:
		then.size = then.get_minimum_size()
		then.position = Vector2(left + indent + ink.size.x + gap - _ink(then).position.x, -words.y)


## A row's XP after its gold, or "".
static func _then(line: Node) -> String:
	return (line.get_node("then") as Label).text.trim_prefix("· ") if line.has_node("then") else ""


## A row fading in after `delay`; a fine or epic piece bursts in at twice
## its size (_pop's rule: not with motion reduced).
func _come_in(line: Node2D, delay: float, big: bool) -> void:
	line.modulate.a = 0.0
	var tween := line.create_tween().set_parallel()
	tween.tween_property(line, "modulate:a", 1.0, 0.12).set_delay(delay)
	if big and not GameState.settings.reduce_motion:
		line.scale = Vector2.ONE * 2.0
		tween.tween_property(line, "scale", Vector2.ONE, 0.22).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	line.set_meta("tween", tween)


## A row counted up by a win that joined: it swells a moment and settles
## (not with motion reduced), shown at once if it was still coming in.
func _bump(line: Node2D) -> void:
	var coming: Variant = line.get_meta("tween") if line.has_meta("tween") else null
	if coming != null and (coming as Tween).is_valid():
		(coming as Tween).kill()
	line.modulate.a = 1.0
	line.scale = Vector2.ONE
	if GameState.settings.reduce_motion:
		return
	line.scale = Vector2.ONE * 1.3
	var settle := line.create_tween()
	settle.tween_property(line, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	line.set_meta("tween", settle)


## A win stays up GAIN_LIFE from the last that joined it, rising GAIN_RISE
## as it goes (in place with motion reduced), then fades away. A share of
## a win already counted (PIX-492: a coin landing) holds it up without
## `anew`: it rises on to where it was going, never a little further a coin.
func _hold(win: Dictionary, anew := true) -> void:
	var box: Node2D = win["box"]
	var held: Variant = win["tween"]
	if held != null and (held as Tween).is_valid():
		(held as Tween).kill()
	box.modulate.a = 1.0
	var tween := box.create_tween().set_parallel()
	if anew or not win.has("top"):
		win["top"] = box.position.y - GAIN_RISE
	# Its top row never rises past the view's top (PIX-689: a legend's
	# column of prizes ran off the screen, the epic one never seen).
	var seen := _view()
	var rows := _rows_drawn(win)
	if seen.has_area() and not rows.is_empty():
		var high := INF
		for rect in rows:
			high = minf(high, rect.position.y)
		# The box's lowest place that keeps that row in view, in its parent's space.
		var lowest := box.position.y + seen.position.y + SLOT_MARGIN - high
		win["top"] = maxf(float(win["top"]), lowest)
		if GameState.settings.reduce_motion:
			box.position.y = maxf(box.position.y, lowest)
	if not GameState.settings.reduce_motion:
		tween.tween_property(box, "position:y", float(win["top"]), GAIN_LIFE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(box, "modulate:a", 0.0, 0.45).set_delay(GAIN_LIFE - 0.45)
	tween.chain().tween_callback(box.queue_free)
	win["tween"] = tween


## A ring of dust motes kicked up from `at` (a monster appearing, a dodge).
## `held`: it drifts while a screen holds the world (the town's tour,
## PIX-264); the age's dust used to hang in the air until the tour let go.
func dust(at: Vector2, held := false) -> void:
	for i in 8:
		var mote := ColorRect.new()
		mote.color = Color(0.86, 0.8, 0.68, 0.9) if i % 2 == 0 else Color(0.7, 0.64, 0.52, 0.9)
		mote.size = Vector2(2, 2)
		mote.position = at + Vector2(-1, 1)
		mote.z_index = 4
		mote.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if held:
			mote.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(mote)
		var away := Vector2.RIGHT.rotated(TAU * i / 8.0) * Vector2(9, 4)
		var drift := mote.create_tween().set_parallel()
		drift.tween_property(mote, "position", mote.position + away + Vector2(0, -3), 0.45).set_ease(Tween.EASE_OUT)
		drift.tween_property(mote, "modulate:a", 0.0, 0.45).set_delay(0.15)
		drift.chain().tween_callback(mote.queue_free)


## Dust where a monster comes into sight (PIX-142): a ring of motes kicked up
## from its feet as it fades in, so nothing simply pops into being.
func appear(enemy: Node) -> void:
	if not world.camera_rig.in_view(enemy.position, world.TILE):
		return
	enemy.modulate.a = 0.0
	var fade_in := enemy.create_tween()
	fade_in.tween_property(enemy, "modulate:a", 1.0, 0.3)
	dust(enemy.position)
