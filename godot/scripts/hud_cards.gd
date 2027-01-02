class_name HudCards
extends RefCounted
## areas: screen
## The title cards over the world: a boss's fall, a beat of the story, the
## name of the place the hero has come to (PlaceTitle). What a card
## says, how it looks and how long it stays; where it stands clear is the HUD's
## (Hud.stand_clear).

var hud: Hud
## The title card up last (title_card): a hint waits for it.
var last_card: PanelContainer
## Where the hero has come to (PlaceTitle): the place and region
## named last, when each name was last shown, and the card showing it now.
var place_was := {}
var place_shown := {}
var place_card: PanelContainer
## The name the card up shows (its title).
var _place_named := ""
## What was noted before the card up was shown, [place_was, place_shown]:
## a fight that begins under it takes it down and puts them back.
var _place_before: Array = []
## When it came up, and how long it takes to be read.
var _place_at := 0.0
const CARD_READ_S := 1.2
var _place_map: MapData
var _place_regions := false


func _init(of: Hud) -> void:
	hud = of


## Whether a title card is up (title_card).
func card_up() -> bool:
	return is_instance_valid(last_card) and not last_card.is_queued_for_deletion()


## A title over the world for a moment (a boss's fall): the big
## word and a line under it on a card, held a beat, then faded. It runs
## on the real clock, so the boss's slow motion doesn't hold it. An empty
## line leaves the title alone on its plate. It stands at CARD_TOP, or as
## near as it can clear of what rises over the world, of the hero and of the
## boss bar (the Victory card stood on what the boss's fall won,
## its gold, its drops and LEVEL UP rising through its plate): under the
## hero, mostly, at a boss's fall.
func title_card(title: String, line: String, holds := 2.4) -> PanelContainer:
	if hud.root == null:
		return null
	var card := card_plate(title, line)
	hud.root.add_child(card)
	last_card = card
	card.reset_size()
	card.position.x = roundf((1280 - card.size.x) / 2.0)
	hud.stand_clear(card)
	card.modulate.a = 0.0
	var show := card.create_tween().set_ignore_time_scale(true)
	show.tween_property(card, "modulate:a", 1.0, 0.3)
	show.tween_interval(holds)
	show.tween_property(card, "modulate:a", 0.0, 0.6)
	show.tween_callback(card.queue_free)
	return card


## `words` on two lines, cut after the sentence that ends nearest their middle.
static func in_two(words: String) -> String:
	var cut := -1
	for at in words.length() - 1:
		if words[at] in ".!?" and words[at + 1] == " " and (cut < 0 or absi(at - words.length() / 2) < absi(cut - words.length() / 2)):
			cut = at
	return words if cut < 0 else words.left(cut + 1) + "\n" + words.substr(cut + 2)


## A title card, its words on it (a boss's entrance shows its own:
## BossEntrance): paper ruled in red, pinned on a silk ribbon whose tails come
## out at its sides.
static func card_plate(title: String, line: String) -> PanelContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UiStyle.title_plate())
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for right: bool in [false, true]:
		var tail := Sprite2D.new()
		tail.texture = HudArt.texture("title_tail")
		tail.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tail.flip_h = right
		tail.show_behind_parent = true
		card.add_child(tail)
		var middle := tail.texture.get_width() / 2.0 - 14.0
		card.resized.connect(func() -> void:
			tail.position = Vector2(card.size.x + middle if right else -middle, roundf(card.size.y / 2.0 - 1.0)))
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 0)
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(lines)
	var big := UiStyle.strong(title, 36, UiStyle.LAMP)
	big.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lines.add_child(big)
	var small := UiStyle.label(line, UiStyle.reading(16), UiStyle.INK)
	small.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	small.visible = line != ""
	lines.add_child(small)
	return card


## Names where the hero has come to (the way between maps is the
## land itself, and the place says its name once you're there): the map's
## place on entering it, a region of the Ashenreach on walking into it, as
## a title card (PlaceTitle decides). `quiet` notes where they are without
## a card (the map the game opens on). A new card takes the last one's place.
func name_place(map: MapData, cell: Vector2i, quiet := false) -> void:
	# Whether the map names its regions, learned once a visit, not each step.
	if map != _place_map:
		_place_map = map
		_place_regions = Atlas.names_regions(map)
	var here := PlaceTitle.at(map, cell, _place_regions)
	# A room names nothing, and no card stands over it (up out of
	# the cellars, « The Greyhold Cellars » stood on over the keep's hall,
	# place_was still naming them).
	if here.is_empty():
		_drop_place_card()
		return
	here["country"] = Country.over(map.id, GameState.settlement)
	# Never opened over a fight (the forest's, mid-fight over the
	# camp): unnoted, so the first step once it is over names the place.
	# Nor over a rider in the air: the first step on the ground names it.
	if (hud.world.foes != null and hud.world.foes.in_fight()) or (hud.world.player != null and hud.world.player.aloft):
		return
	var before := [place_was.duplicate(), place_shown.duplicate()]
	var card := PlaceTitle.next(here, place_was, place_shown, GameClock.msec(), quiet)
	if card.is_empty():
		# A name shown lately stays quiet, but the card still up goes if it
		# names where the hero no longer is (back over a line).
		if _place_named not in [place_was.get("place", ""), place_was.get("region", "")]:
			_drop_place_card()
		return
	_drop_place_card()
	_place_before = before
	_place_at = GameClock.seconds()
	place_card = title_card(card[0], card[1])
	# Silent until a take fits (no short clean one in the packs).
	Sound.play("place_card")
	_place_named = card[0]


## A fight begun under a place's card takes it down, unnoted, so the first
## step once it is over names the place (« The Whispering Forest »
## opened as Old Greymaw rose, and his name showed through it); one already
## read stays noted (« The Old Kings' Hoard » came three times on its floor,
## a fight after a fight, the last over the king's face).
func give_way_to_a_fight() -> void:
	if hud.world.foes != null and hud.world.foes.in_fight():
		give_way()


## The card down, unnoted if nobody has had time to read it: also as somebody speaks
## (the Far Isle's stood on over the letter in its post box).
func give_way() -> void:
	if is_instance_valid(place_card) and not place_card.is_queued_for_deletion() and not _place_before.is_empty():
		if GameClock.seconds() - _place_at < CARD_READ_S:
			place_was = _place_before[0]
			place_shown = _place_before[1]
		_drop_place_card()


## Any other card (the day's, a victory's) is held as the world is while somebody speaks, and
## stood over them: aside until they have spoken.
func step_aside(aside: bool) -> void:
	if card_up():
		last_card.visible = not aside


## Forgets where the hero has been named and takes its card down at once
## (the look book, between shots: a card over every scene would hide it).
func forget_places() -> void:
	place_was.clear()
	place_shown.clear()
	_drop_place_card()


func _drop_place_card() -> void:
	if is_instance_valid(place_card):
		place_card.queue_free()
	place_card = null
	_place_before = []
