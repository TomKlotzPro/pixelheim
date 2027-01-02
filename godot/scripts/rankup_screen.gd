class_name RankupScreen
extends BookPage
## areas: rank
## The rise in rank (RankUpOverlay.tsx, useRankUp; PIX-244 made it a moment:
## Tom asked for « une meilleure animation quand on passe d'une classe
## au-dessus »), a page of the courier's book that lights up: the hero cut
## out of card before a paper sun, the rank on a ribbon, the Post's stamp
## struck beside them, and what the rank brings along the foot. Beat by beat
## (BEATS):
## - hush: the world falls dark;
## - lift: the page fades up in the light, the sun opens behind the hero and
##   the hero pops up out of the fold;
## - flare: sparks of the class's light and a round of post fly out;
## - named: the ribbon unrolls with the new rank's name, the stamp falls;
## - unlocks: what it brings, one after another, and at a fork in the Path
##   Graph the ways slide out from behind the hero: two, or a mage's four,
##   for which the order, the stamp and the post in the air step aside. Where
##   the path has but one way on, it comes down from under the ribbon, across
##   the middle of the page (Tom), and the gains stand down its two sides;
## - settled: the light stops moving.
## At a fork the ways hold the scene until one is walked (or put off to the
## skill tree); otherwise it passes a few seconds after it settles. E before
## the ways skips to them, and takes one only once it has stood chosen a
## BREATH: pressed to hurry the show, it took one unread. The world holds
## still meanwhile. With Reduce motion everything stands in its place as its
## beat comes, and nothing flies.

## The beats, [name, seconds from the open], in order; with Reduce motion,
## STILL_BEATS.
const BEATS := [["hush", 0.0], ["lift", 0.35], ["flare", 1.35], ["named", 2.15], ["unlocks", 2.6], ["settled", 3.4]]
const STILL_BEATS := [["hush", 0.0], ["lift", 0.0], ["flare", 0.45], ["named", 1.1], ["unlocks", 1.4], ["settled", 1.7]]
## The moment passes this long after it settles, unless a fork holds it.
const HOLD_AFTER := 2.8
## After a walk is taken at the fork with nothing further to choose.
const HOLD_WALKED := 2.0
## How long a walk stands on the screen, chosen and still, before E takes it;
## an E before that starts the wait again.
const BREATH := 0.6
## How dark the world falls behind the moment.
const HUSH := 0.86
## How long each part takes: the page's light, a ring of the sun, the hero's
## pop and how far under they start, the post flying out, a width of the
## ribbon, the stamp's fall and how high it falls from, a way sliding out
## and how far, a gain after the last.
const LIGHT_S := 0.35
const SUN_S := 0.12
const POP_S := 0.4
const POP_FROM := 40
const FLY_S := 0.6
const UNROLL_S := 0.06
const FALL_S := 0.15
const FALL_FROM := 40
const SLIDE_S := 0.2
const SLIDE_FROM := 60
const GAIN_S := 0.15
## The middle of the page, where the hero stands and everything comes from.
const HEART := Vector2(213, 92)
const CREAM := Color("fff6df")
const PALE_INK := Color("5e4630")
## A board not chosen, its paper.
const DIM_BOARD := Color("ead7a8")
const SIDES := ["left", "right"]
## The rim of card round the hero is cut on a sheet this much wider than
## them: what touches a sheet's edge can't be cut out.
const SHEET := 16
## Each class's light, the sparks of its moment: one a class, bright.
const LIGHTS := {
	"warrior": "ff8a5c",
	"paladin": "ffe07a",
	"rogue": "6dffc8",
	"cleric": "fff4c4",
	"mage": "7cc4ff",
	"necromancer": "c9a2ff",
	"ranger": "bdf06a",
}

var title := ""
var choices: Array = []
var selected := 0
## The walk asked about ("for good?"), by its id.
var _asked := ""
## The walk taken here, by name, and how long the chosen one has stood.
var walked := ""
var stood := 0.0
var closing := false
## Where the moment is (a name from BEATS; "" before it starts): the
## harness reports it and holds the scene on one.
var phase := ""
## The rank reached (HeroRules.rank_index) and the class's light.
var rank := 0
var light := Color.WHITE
## Reduce motion, as the moment opened.
var still := false

var shade: ColorRect
## Back to front: the post flying, the ways, the sun, the hero, the ribbon,
## the Post's order and stamp, the tag under the ribbon, the gains.
var post: Control
var ways: Control
var suns: Array[TextureRect] = []
var figure: Control
var order: Control
var ribbon: Control
var stamp: Control
var tag: Control
var gains: Control
## The sparks rising in the light, and those the flare throws (none with
## Reduce motion).
var motes: CPUParticles2D
var sparks: CPUParticles2D
var _art: BookSheet
var _large := false
var _timeline: Tween
var _offered := false
## The beat the moment stops at (`hold_at`), "" to play through.
var _hold_beat := ""


## The beats for the moment, with or without motion.
static func beats(reduced: bool) -> Array:
	return STILL_BEATS if reduced else BEATS


## When `beat` comes, in seconds from the open (-1 if there is none).
static func beat_at(beat: String, reduced: bool) -> float:
	for entry: Array in beats(reduced):
		if entry[0] == beat:
			return float(entry[1])
	return -1.0


## The class's light (LIGHTS; a warrior's for a role without one).
static func light_of(role_id: String) -> Color:
	return Color(String(LIGHTS.get(role_id, LIGHTS["warrior"])))


func _open() -> void:
	layer = 6
	unasked = true
	still = GameState.settings.reduce_motion
	_art = BookSheet.of("rankup")
	_large = GameState.settings.large_text
	var hero := GameState.hero
	rank = HeroRules.rank_index(hero.level)
	light = light_of(hero.role_id)
	choices = Ranks.path_choices(hero)
	shade = ColorRect.new()
	shade.color = Color(0.02, 0.02, 0.04, _hush_alpha() if still else 0.0)
	shade.position = -offset
	shade.size = Touch.view_size(self)
	add_child(shade)
	# Its own dark, not dim()'s: what floats over the world goes as it comes
	# up (PIX-562: the killing blow's number and its coins hung under it).
	_show_floats(false)
	book = Control.new()
	book.name = "book"
	book.size = Touch.DESIGN
	book.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book.visible = still
	add_child(book)
	_art.lay(book, "rankup/light")
	post = sheet("post")
	ways = sheet("ways")
	for size in 3:
		var sun := _art.lay(book, "rankup/sun_%d" % (size + 1))
		sun.visible = still and size == 2
		suns.append(sun)
	if not still:
		_sparks()
	figure = sheet("figure")
	_cut_out()
	ribbon = sheet("ribbon")
	stamp = sheet("stamp")
	tag = sheet("tag")
	gains = sheet("gains")
	# It moves over the page; what lies on it is what must stay on the page.
	ribbon.size = Vector2.ZERO
	ribbon.position.y = _ribbon_up()
	_flying()
	_order()
	_say_brings()
	for part: Control in [post, ribbon, stamp, tag, gains, ways]:
		part.visible = false
	_play()


func _sizes(sizes: Array) -> Array:
	return sizes.map(func(px: int) -> int: return roundi(px * 1.35)) if _large else sizes


# ---- what the page holds --------------------------------------------------------------

## The hero in their gear, cut out of card: a white rim with its line and its
## shadows round the big hero of the Stats page.
func _cut_out() -> void:
	var worn := GameState.upkeep.hero_clad()
	var mark: Dictionary = _art.marks["hero"]
	var at := HeroDoll.ROOM.position + Vector2(mark["doll_offset"][0], mark["doll_offset"][1])
	var card := Book.drawn(ImageTexture.create_from_image(_rim(worn, mark["rim"])), at - Vector2.ONE * SHEET)
	# Its sheet is wider than the page: only the card in it shows.
	card.set_meta(Layout.DECOR, true)
	figure.add_child(card)
	var doll := HeroDoll.new()
	doll.position = at * Book.PX
	doll.wear(worn)
	figure.add_child(doll)


## The card round `worn`'s outline: grown and drawn back so no gap is too thin
## to cut, its holes filled, shaded along its lower right edge.
static func _rim(worn: Dictionary, mark: Dictionary) -> Image:
	var wide := int(HeroDoll.ROOM.size.x) + 2 * SHEET
	var tall := int(HeroDoll.ROOM.size.y) + 2 * SHEET
	var whole := Image.create_empty(wide, tall, false, Image.FORMAT_RGBA8)
	var places: Dictionary = HeroDoll.doc()["at"]
	for layer in HeroDoll.layers(worn):
		var art := Book.texture(HeroDoll.DIR + String(layer["name"])).get_image()
		if art.is_compressed():
			art.decompress()
		art.convert(Image.FORMAT_RGBA8)
		var at: Array = places[layer["name"]]
		whole.blend_rect(art, Rect2i(Vector2i.ZERO, art.get_size()), Vector2i(int(at[0]) - int(HeroDoll.ROOM.position.x) + SHEET, int(at[1]) - int(HeroDoll.ROOM.position.y) + SHEET))
	var room := Rect2i(0, 0, wide, tall)
	var cut := BitMap.new()
	cut.create_from_image_alpha(whole, 0.35)
	cut.grow_mask(int(mark["grow"]), room)
	cut.grow_mask(-int(mark["shrink"]), room)
	var card := cut.convert_to_image().get_data()
	_fill_holes(card, wide)
	for i in card.size():
		if card[i]:
			cut.set_bit(i % wide, i / wide, true)
	cut.grow_mask(1, room)
	var line := cut.convert_to_image().get_data()
	var inks := {}
	for tone: String in ["card", "shade", "line"]:
		inks[tone] = Color(String(mark[tone])).to_abgr32()
	var out: PackedInt32Array = []
	out.resize(wide * tall)
	for shadow: Array in mark["shadows"]:
		var tone := Color(String(shadow[0])).to_abgr32()
		var by := int(shadow[1][0]) + int(shadow[1][1]) * wide
		for i in line.size() - by:
			if line[i]:
				out[i + by] = tone
	for i in line.size():
		if line[i]:
			out[i] = inks["line"]
		if card[i]:
			out[i] = inks["card"] if i + wide + 1 < card.size() and card[i + wide + 1] else inks["shade"]
	return Image.create_from_data(wide, tall, false, Image.FORMAT_RGBA8, out.to_byte_array())


## Every hole in `mask` filled: what the outside, run in from the corner,
## never reaches.
static func _fill_holes(mask: PackedByteArray, wide: int) -> void:
	var outside: PackedByteArray = []
	outside.resize(mask.size())
	outside[0] = 1
	var edge: PackedInt32Array = [0]
	while not edge.is_empty():
		var at := edge[-1]
		edge.remove_at(edge.size() - 1)
		for step: int in [1, -1, wide, -wide]:
			var next := at + step
			if next >= 0 and next < mask.size() and not mask[next] and not outside[next]:
				outside[next] = 1
				edge.append(next)
	for i in mask.size():
		if not outside[i]:
			mask[i] = 255


## The round of post and leaves the flare throws, each where it will hang.
func _flying() -> void:
	var twinkle := _art.lay(post, "rankup/sparks")
	twinkle.texture = _art.picture("rankup/sparks", 0)
	twinkle.size = twinkle.texture.get_size() * Book.PX
	for kind: String in ["post", "leaf"]:
		for at: Array in _art.marks["flying"][kind]:
			if _large and not choices.is_empty() and at[1] > _art.marks["large"]["with_ways"]["flying_above"]:
				continue
			_art.stamp(post, "rankup/%s_flying" % kind, [at[0], at[1]], int(at[2]))


## The Post's order pinned up in the corner, and its stamp: the rank's mark,
## the squirrel's prints, and the hand stamp that struck it. Large reading
## text has no room for the order, nor beside two ways for the stamp.
func _order() -> void:
	if not _large:
		var mark: Dictionary = _art.marks["order"]
		var said := BookSheet.wrapped(Text.t("By order of the Pixelheim Post, for letters carried through goblins, weather and worse:"), (mark["words"][2] - 3.0) * Book.PX, 18)
		order = sheet("order")
		_art.stretch(order, "shared/slip", Vector2(mark["box"][0], mark["box"][1]), mark["box"][2] + 3, 15 + said.size() * mark["line"])
		BookSheet.say(order, "\n".join(said), Vector2(mark["words"][0], mark["words"][1] + 4), 18, UiStyle.INK, false, "left", mark["line"])
		order.add_child(Book.stamp("pin", mark["pin"]))
	var struck := _art.lay(stamp, "rankup/mark_%d" % clampi(rank + 1, 2, 5))
	struck.name = "mark"
	if _large and not choices.is_empty():
		struck.position.y -= _art.marks["large"]["with_ways"]["mark_up"] * Book.PX
		return
	_art.stamp(stamp, "rankup/prints", _art.marks["prints"]).name = "prints"
	_art.stamp(stamp, _hand(), _art.marks["stamp"]).name = "hand"


func _hand() -> String:
	return "rankup/hand_stamp_last" if rank + 1 >= Ranks.COUNT else "rankup/hand_stamp"


## What the new rank brings, by its picture: the bonus skill point, and the
## level's own stats. "note": what the bonus point is truly for (PIX-217),
## when it isn't the tree's; "tag": the level and the rank, or the walk taken.
func brings(hero: HeroState) -> Dictionary:
	var growth: Dictionary = Catalog.role(hero.role_id)["growth"]
	var note := ""
	if Skills.all_learned(hero):
		note = Text.t("Every skill mastered: the bonus point rests")
	elif Skills.tree_whole(hero):
		note = Text.t("+1 bonus skill point, to spend beyond the tree (Stats)")
	# Large reading text says them shorter: their pictures say the rest.
	return {
		"acorn": Text.t("+1 bonus") if _large else Text.t("+1 bonus skill point"),
		"heart": ("+%d" if _large else Text.t("+%d max health")) % int(growth["maxHp"]),
		"bolt": "+%d" % int(growth["maxMp"]) if _large else Text.t("+%d max %s") % [int(growth["maxMp"]), Text.t("Mana" if Catalog.role(hero.role_id)["resource"] == "mana" else "Energy").to_lower()],
		"star": (Text.t("+%d stats") if _large else Text.t("+%d stat points")) % Bestiary.stat_points_per_level(),
		"note": note,
		"tag": Text.t("Your path: %s") % walked if walked != "" else Text.t("Level %d, rank %d of %d") % [hero.level, rank + 1, Ranks.COUNT],
	}


func _say_brings() -> void:
	Layout.clear(gains)
	Layout.clear(tag)
	var said := brings(GameState.hero)
	var mark: Dictionary = _art.marks["gains"]
	var alone: Dictionary = _art.marks["alone"]
	var aside := choices.size() == 1
	var small: int = _sizes([18])[0]
	var room: float = roundf(Book.wide(said["tag"], small) / Book.PX) + 2.0 * _art.marks["tag"]["pad"]
	var hangs: Vector2 = Vector2(alone["tag"][0], alone["tag"][1]) if aside else Vector2(213, _art.marks["tag"]["middle"])
	_art.stretch(tag, "rankup/tag", hangs + Vector2(-floorf(room / 2.0), _art.marks["tag"]["box"][1] - _art.marks["tag"]["middle"]), room + 3.0)
	BookSheet.say(tag, said["tag"], hangs, small, UiStyle.INK, false, "center")
	# Two on each page: those on the left end at the fold, those on the right
	# start after it, in the biggest type that keeps them on the paper. With one
	# way on in their place, each two stand one under the other.
	var y: float = mark["middle"] - (3.0 if said["note"] != "" else 0.0)
	var px: int = 24 if _large else 20
	var wide := func(pair: Array, size: int) -> float: return pair.reduce(func(sum: float, name: String) -> float: return sum + mark["word"] + Book.wide(said[name], size, name == "acorn") / Book.PX, float(mark["gap"]))
	while not aside and px > 16 and (wide.call(["acorn", "heart"], px) > mark["left_ends"] - 17.0 or wide.call(["bolt", "star"], px) > 409.0 - mark["right_starts"]):
		px -= 1
	for pair: Array in [["acorn", "heart"], ["bolt", "star"]]:
		var x: float = mark["left_ends"] - wide.call(pair, px) if pair[0] == "acorn" else float(mark["right_starts"])
		if aside:
			x = alone["gains"]["left" if pair[0] == "acorn" else "right"]
		for name: String in pair:
			if aside:
				y = alone["gains"]["rows"][pair.find(name)]
			var gain := Control.new()
			gain.name = name
			gain.mouse_filter = Control.MOUSE_FILTER_IGNORE
			gains.add_child(gain)
			if name == "acorn":
				gain.add_child(Book.stamp("acorn", [roundf(x + mark["icon"]), y]))
			else:
				_art.stamp(gain, "rankup/" + name, [roundf(x + mark["icon"]), y])
			var label := BookSheet.say(gain, said[name], Vector2(x + mark["word"], y), px, UiStyle.LAMP if name == "acorn" else UiStyle.INK, name == "acorn")
			if not aside:
				x += mark["word"] + label.size.x / Book.PX + mark["gap"]
	if said["note"] != "" and not aside:
		var note := BookSheet.say(gains, said["note"], Vector2(213, mark["middle"] + (8.0 if _large else 7.5)), Book.fitting(said["note"], 1130.0, [22] if _large else [18, 17, 16]), UiStyle.INK, false, "center")
		note.name = "note"


## The fork's ways, either side of the hero (a mage's four, two by two), or the
## one way on across the middle: each
## its name, what it does and the skills it brings, its point in its path's
## colour, the chosen one lit, its flag up.
func _fork() -> void:
	Layout.clear(ways)
	_make_room()
	# The chosen one last: its light lies over its neighbour.
	var others := range(choices.size()).filter(func(i: int) -> bool: return i != selected)
	for i: int in others + ([selected] if not choices.is_empty() else []):
		_way(i)


func _way(i: int) -> void:
	var mark: Dictionary = _art.marks["ways"]
	var side: String = "alone" if choices.size() == 1 else SIDES[i % 2]
	var lit := i == selected
	var at: Array = mark["at"][str(choices.size())][i]
	var way := Control.new()
	way.name = side if i < 2 else side + "_low"
	way.mouse_filter = Control.MOUSE_FILTER_IGNORE
	way.set_meta("chosen", lit)  # what play.py's `focus` reads (PlayBridge.chosen)
	ways.add_child(way)
	_art.stamp(way, "rankup/way_%s%s" % [side, "_lit" if lit else ""], at)
	_art.stamp(way, "rankup/tip_" + side, at).self_modulate = _tint(i, 0).lerp(DIM_BOARD, 0.0 if lit else 0.45)
	var flag: Array = mark["flag"][side]
	_art.stamp(way, "rankup/flag" if lit else "rankup/flag_pale", [flag[0], at[1] + flag[1]])
	var name: Array = mark["name"][side]
	BookSheet.write(way, String(choices[i]["name"]), [name[0], at[1] + name[1], name[2], name[3]], [24, 22, 20, 18] if _large else [26, 24, 22, 20, 18], UiStyle.LAMP if lit else UiStyle.INK, true, "left", 1, 10.0)
	var words: Array = mark["words"][side]
	var asks: bool = lit and _asked == choices[i]["id"]
	var says := Text.t("For good. Once more to walk it.") if asks else String(choices[i]["blurb"])
	var k := 1.35 if _large else 1.0
	# In the biggest type that leaves the pictures their row; the smallest
	# pushes them down. The one way's picture stands beside its words, which
	# have the board to its foot.
	var beside := side == "alone"
	var y: float = mark["picture"][side] + (4.0 if _large and not beside else 0.0)
	var most: float = mark["size"][side][1] + 8.0 if beside else y + 1.0
	for size: int in [18, 17, 16]:
		var px := roundi(size * k)
		var lead: float = mark["line"] * k * size / 18.0
		var lines := BookSheet.wrapped(says, words[2] * Book.PX, px, asks)
		var foot: float = words[1] + lines.size() * lead + 10.0
		if foot > most and size > 16:
			continue
		if not beside:
			y = maxf(y, floorf(foot))
		BookSheet.say(way, "\n".join(lines), Vector2(words[0], at[1] + words[1] + lead / 2.0 - 1.0), px, UiStyle.LAMP if asks else (UiStyle.INK if lit else PALE_INK), asks, "left", lead)
		break
	var opens := _opens(choices[i])
	for nth in opens.size():
		var x: float = mark["skills"][side][nth]
		_skill(way, opens[nth]["name"], [x, at[1] + y], _tint(i, nth / 2))
		var said: String = opens[nth]["name"]
		var tone := UiStyle.INK if lit else PALE_INK
		if opens.size() == 1:
			# Alone, its name has the row beside it.
			var px := roundi(17 * k)
			var lines := BookSheet.wrapped(Text.t("Signature: %s") % said, (at[0] + mark["size"][side][0] - 12.0 - x - mark["beside"]) * Book.PX, px)
			var lead: float = mark["line"] * k
			BookSheet.say(way, "\n".join(lines), Vector2(x + mark["beside"], at[1] + y - (lines.size() - 1) * lead / 2.0), px, tone, false, "left", lead)
		elif not _large:
			# Large reading text lets the pictures speak for the skills.
			BookSheet.say(way, said, Vector2(x, at[1] + y + mark["said"] - mark["picture"][side]), Book.fitting(said, mark["room"] * Book.PX, [16, 15, 14, 13]), tone, false, "center")
	var press := Control.new()
	press.position = Vector2(at[0], at[1]) * Book.PX
	press.size = Vector2(mark["size"][side][0], mark["size"][side][1]) * Book.PX
	press.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	press.gui_input.connect(_on_way.bind(i))
	way.add_child(press)


## A skill's picture on its bowl in `tint`, rimmed.
func _skill(on: Control, called: String, at: Array, tint: Color) -> void:
	var seat := Control.new()
	seat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	on.add_child(seat)
	_art.stamp(seat, "rankup/rim", at)
	var bowl := Book.stamp("bowl_known", at)
	bowl.self_modulate = tint
	seat.add_child(bowl)
	var icon := ItemIcons.skill(called)
	if icon != null:
		seat.add_child(Book.drawn(icon, Vector2(at[0] - 8.0, at[1] - 8.0)))


## The skills a step brings: its signature, and a first one the first of each
## of its two boughs.
static func _opens(step: Dictionary) -> Array:
	return [step["signature"]] + Skills.grown(step["roleId"], step["id"]).filter(func(entry: Dictionary) -> bool: return entry.get("path", "") == step["id"] and int(entry["tier"]) == 0)


## Way `i`'s own colour (its tree's, on the Skills page): its left bough's, or
## its right one's.
func _tint(i: int, bough: int) -> Color:
	var gone := HeroRules.walked(GameState.hero)
	return Color(String(Book.marks("skills")["tints"][gone[0] if not gone.is_empty() else choices[i]["id"]][bough]))


## How far up the ribbon lies: a little, over one way on.
func _ribbon_up() -> float:
	return -_art.marks["alone"]["ribbon_up"] * Book.PX if choices.size() == 1 else 0.0


## Four ways fill the page: the order, the stamp and the post in the air step
## aside for them, and come back once one is walked; the ribbon goes up for one
## alone.
func _make_room() -> void:
	if still:
		ribbon.position.y = _ribbon_up()
	elif ribbon.position.y != _ribbon_up():
		ribbon.create_tween().tween_property(ribbon, "position:y", _ribbon_up(), SLIDE_S)
	var to := 0.0 if choices.size() > 2 else 1.0
	for part: Control in [post, stamp, order]:
		if part == null or part.modulate.a == to:
			continue
		if still:
			part.modulate.a = to
		else:
			part.create_tween().tween_property(part, "modulate:a", to, SLIDE_S)


## A press on a way chooses it; on the one chosen, it does what E does.
func _on_way(event: InputEvent, index: int) -> void:
	var click := event as InputEventMouseButton
	if click == null or not click.pressed or click.button_index != MOUSE_BUTTON_LEFT:
		return
	get_viewport().set_input_as_handled()
	if clicked_again(choices[index]["id"]) and index == selected:
		_take()
	else:
		_pick(index)


## Sparks of the class's light, whole pixels of the art: some rising behind
## the hero while the light plays, and the burst of the flare.
func _sparks() -> void:
	motes = CPUParticles2D.new()
	motes.amount = 26
	motes.lifetime = 1.6
	motes.emitting = false
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(230, 20)
	motes.position = Vector2(HEART.x, 140) * Book.PX
	motes.direction = Vector2.UP
	motes.spread = 14.0
	motes.initial_velocity_min = 60.0
	motes.initial_velocity_max = 190.0
	motes.gravity = Vector2.ZERO
	motes.scale_amount_min = Book.PX
	motes.scale_amount_max = Book.PX * 2
	motes.color_ramp = Motes.fading(Color(light.darkened(0.15), 0.95))
	book.add_child(motes)
	sparks = Motes.burst(40, 0.8, 180.0, Vector2(280, 620), Vector2(0, 260))
	sparks.emitting = false
	sparks.position = HEART * Book.PX
	sparks.scale_amount_min = Book.PX
	sparks.scale_amount_max = Book.PX * 2
	sparks.color_ramp = Motes.fading(light.darkened(0.1))
	book.add_child(sparks)


# ---- the moment -----------------------------------------------------------------------

## The moment's timeline: each beat on its time.
func _play() -> void:
	_timeline = create_tween()
	var at := 0.0
	for entry: Array in beats(still):
		var wait := float(entry[1]) - at
		if wait > 0.0:
			_timeline.tween_interval(wait)
		_timeline.tween_callback(_beat.bind(String(entry[0])))
		at = float(entry[1])


func _beat(beat: String) -> void:
	phase = beat
	if beat == _hold_beat:
		# No later beat comes; this one's own motion plays on.
		_timeline.pause()
	match beat:
		"hush":
			_hush()
		"lift":
			_lift()
		"flare":
			_flare()
		"named":
			_named()
		"unlocks":
			_unlocks()
		"settled":
			if motes != null:
				motes.emitting = false
			# Without a fork to choose at, the moment passes.
			if choices.is_empty():
				_pass_after(HOLD_AFTER)


## The world falls dark; the HUD steps aside (PIX-346) once it has.
func _hush() -> void:
	if still:
		_put_hud_aside()
		return
	var dark := create_tween()
	dark.tween_property(shade, "color:a", _hush_alpha(), 0.3)
	dark.tween_callback(_put_hud_aside)


## The world's dark behind the moment, as dark on the desktop app's linear
## canvas as in the browser.
static func _hush_alpha() -> float:
	return DesktopLook.veil(HUSH, DesktopLook.linear)


## The page comes up in the light, the sun opens ring by ring and the hero
## pops up out of the fold.
func _lift() -> void:
	if still:
		return
	book.visible = true
	book.modulate.a = 0.0
	create_tween().tween_property(book, "modulate:a", 1.0, LIGHT_S)
	var opens := create_tween()
	for size in 3:
		opens.tween_callback(_sun.bind(size))
		opens.tween_interval(SUN_S)
	figure.position.y = POP_FROM * Book.PX
	figure.create_tween().tween_property(figure, "position:y", 0.0, POP_S).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	motes.emitting = true


func _sun(size: int) -> void:
	for at in 3:
		suns[at].visible = at == size


## Sparks and post fly out from the hero to where they hang.
func _flare() -> void:
	Sound.play("ascend_flare")
	_sun(2)
	post.visible = true
	if still:
		return
	sparks.restart()
	for flying: Control in post.get_children().slice(1):
		var to := flying.position
		flying.position = HEART * Book.PX - flying.size / 2.0
		flying.create_tween().tween_property(flying, "position", to, FLY_S).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## The ribbon unrolls through its widths, then its word; the stamp falls on
## the page, leaves the rank's mark, and its squirrel flicks its tail.
func _named() -> void:
	var mark: Dictionary = _art.marks["ribbon"]
	var most: float = mark["halves"][-1] - 12.0
	var px: int = mark["size"]
	while px > 20 and Book.wide(title, px, true) / Book.PX / 2.0 > most:
		px -= 2
	var needs := Book.wide(title, px, true) / Book.PX / 2.0 + 12.0
	var widths: Array = mark["halves"].filter(func(half: float) -> bool: return half < needs or half == mark["halves"][0])
	widths.append(mark["halves"].slice(1).filter(func(half: float) -> bool: return half >= needs)[0])
	ribbon.visible = true
	tag.visible = true
	stamp.visible = true
	var last := func(half: float) -> void:
		Layout.clear(ribbon)
		_art.stamp(ribbon, "rankup/ribbon_%d" % int(half), mark["at"])
		if half == widths[-1]:
			BookSheet.say(ribbon, title, Vector2(213, mark["middle"]), px, CREAM, true, "center")
	if still:
		last.call(widths[-1])
		return
	last.call(widths[0])
	var unrolls := ribbon.create_tween()
	for half: float in widths.slice(1):
		unrolls.tween_interval(UNROLL_S)
		unrolls.tween_callback(last.bind(half))
	var hand := stamp.get_node_or_null("hand") as TextureRect
	if hand == null:
		return
	var struck: Array = [stamp.get_node("mark"), stamp.get_node("prints")]
	for print_: Control in struck:
		print_.visible = false
	var rests := hand.position
	hand.position += Vector2(-60, -FALL_FROM * Book.PX)
	var falls := hand.create_tween()
	falls.tween_property(hand, "position", rests + Vector2(-60, 0), FALL_S).set_ease(Tween.EASE_IN)
	falls.tween_callback(func() -> void:
		for print_: Control in struck:
			print_.visible = true
		hand.texture = _art.picture(_hand(), 1))
	falls.tween_property(hand, "position", rests, FALL_S)
	falls.tween_callback(func() -> void: hand.texture = _art.picture(_hand(), 0))


## What it brings, one after another; then the fork's ways.
func _unlocks() -> void:
	gains.visible = true
	ways.visible = true
	_offered = true
	_offer()
	if still:
		return
	for index in gains.get_child_count():
		var gain := gains.get_child(index) as Control
		gain.modulate.a = 0.0
		gain.create_tween().tween_property(gain, "modulate:a", 1.0, GAIN_S).set_delay(index * GAIN_S)
	for way: Control in ways.get_children():
		way.position = Vector2(0, -_art.marks["ways"]["size"]["alone"][1]) * Book.PX if way.name == &"alone" else Vector2(SLIDE_FROM * Book.PX * (1.0 if String(way.name).begins_with("left") else -1.0), 0)
		way.create_tween().tween_property(way, "position", Vector2.ZERO, SLIDE_S).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


## Stops the moment at `beat` when it comes, its own motion playing on (the
## harness's `--rank-beat`, for a picture of one beat).
func hold_at(beat: String) -> void:
	_hold_beat = beat


## Holds the scene where it stands: tweens and sparks stop.
func hold_still() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED


func _process(delta: float) -> void:
	stood += delta


## The fork's ways and the keys, once the moment has reached them.
func _offer() -> void:
	stood = 0.0
	choices = Ranks.path_choices(GameState.hero)
	selected = clampi(selected, 0, maxi(0, choices.size() - 1))
	if not _offered:
		return
	_fork()
	_name_keys()


## The keys that act now, on the lit desk: BookPage's `say_keys` lays the bare
## planks of its own.
func _name_keys() -> void:
	match choices.size():
		0:
			footer = UiStyle.refooted(self, footer, "{key:interact}  onward")
		1:
			# The third step has one way on: nothing to choose.
			footer = UiStyle.refooted(self, footer, "{key:interact}  walk this path      Esc  later, in Skills")
		2:
			footer = UiStyle.refooted(self, footer, "{key:move_left}/{key:move_right}  choose      {key:interact}  walk this path      Esc  later, in Skills")
		_:
			footer = UiStyle.refooted(self, footer, "Arrows  choose      {key:interact}  walk this path      Esc  later, in Skills")


func _hands_changed() -> void:
	if _offered:
		_name_keys()


func _command(event: InputEvent) -> Callable:
	var command := Callable()
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu"):
		command = _close
	elif not _offered:
		# Before the ways: E skips the show to them.
		if event.is_action_pressed("interact"):
			command = skip
	elif choices.is_empty():
		if event.is_action_pressed("interact"):
			command = _close
	elif choices.size() > 2 and (event.is_action_pressed("move_up") or event.is_action_pressed("move_down")):
		# Two by two: across is the next of a pair, up and down the other pair.
		command = _pick.bind(selected ^ 2)
	elif event.is_action_pressed("move_left") or event.is_action_pressed("move_up") or event.is_action_pressed("move_right") or event.is_action_pressed("move_down"):
		command = _pick.bind(selected ^ 1)
	elif event.is_action_pressed("interact"):
		command = _take
	return command


## On to the unlocks at once (E during the show).
func skip() -> void:
	# A breath past the beat, so its own callback has run.
	var to := beat_at("unlocks", still) - _timeline.get_total_elapsed_time() + 0.001
	if to > 0.0:
		_timeline.custom_step(to)


func _pick(index: int) -> void:
	selected = wrapi(index, 0, choices.size())
	_asked = ""
	_offer()


## E on a way, once it has stood a BREATH: asked first, no one undoing a
## walk, and the walk it stands on at the next.
func _take() -> void:
	if stood >= BREATH:
		if _asked == choices[selected]["id"]:
			_walk()
		else:
			_asked = choices[selected]["id"]
			Sound.play("ui_tick")
			_fork()
	stood = 0.0


## The walk is taken; a further tier the rank already allows opens at once.
## With nothing further to choose, the moment passes a little after.
func _walk() -> void:
	var taken: Dictionary = choices[selected]
	if GameState.training.choose_path(taken["id"]):
		Sound.play("path_chosen")
		walked = taken["name"]
	selected = 0
	var aside := choices.size() == 1
	_offer()
	_say_brings()
	if aside != (choices.size() == 1) and not still:
		# The gains and the tag have changed places.
		for part: Control in [gains, tag]:
			part.modulate.a = 0.0
			part.create_tween().tween_property(part, "modulate:a", 1.0, SLIDE_S)
	if choices.is_empty() and phase == "settled":
		_pass_after(HOLD_WALKED)


## Closes `seconds` from now (on the screen's clock, which `hold_still` stops).
func _pass_after(seconds: float) -> void:
	var after := create_tween()
	after.tween_interval(seconds)
	after.tween_callback(_close)


func _close() -> void:
	if closing:
		return
	closing = true
	close()
