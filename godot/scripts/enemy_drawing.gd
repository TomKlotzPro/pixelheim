class_name EnemyDrawing
extends RefCounted
## areas: combat field
## What is drawn of a foe besides its body (PIX-501, out of enemy.gd): its
## shadow on the ground and a boss's glow, its health bar, its level tag, a
## named one's name and what it wears on its head, an icon for each thing
## ailing it, and the marks over its head - the alert's "!", the fright's
## cold burst and drop of sweat, a sleeper's "Z". The enemy says when (the
## hero is seen, a blow landed, it falls); this builds the nodes as the
## enemy's own children, in the order they have always stood, and keeps them
## over its head whichever way it turns. It decides nothing of the fight.

## The fright's "!" and drop shiver this many art pixels either way; the
## drop starts this far under the burst's top and runs this far down.
const SHIVER := 1.0
const DROP_FROM := 4.0
const DROP_RUN := 3.0
## The danger mark's foot stands this far over the level tag (PIX-188),
## which hid the old "!"'s dot; where no tag has been laid out, the tag's
## height over the health bar.
const MARK_CLEAR := 1.0
const TAG_HEIGHT := 9.0
## How long the words over its head take to make way for the hero (make_way).
const MAKE_WAY_S := 0.1
## Where a named foe's level and name stand while they make way: their top
## this far under its feet, or this far beside its figure (make_way, PIX-649).
const UNDER_FEET := 2.0
const BESIDE := 2.0
const TAG_HALF_WIDTH := 5.0
## Between the level tag and an ailment's icon, and from one to the next.
const AILMENT_GAP := 1.0
## From how wide either side of its feet a foe is held by the wide ice (_rimed).
const RIME_WIDE := 19.0
## What has a foe by the feet for as long as it is slowed, by what slows it
## (Ailments: ice when nothing says otherwise).
const HOLDS_ITS_FEET := {"frost": "rime", "brier": "brier"}
## Asleep (PIX-252): how long each "Z" takes to drift up and fade, and the
## pause before the next.
const SLEEP_DRIFT_SECONDS := 1.6
const SLEEP_PAUSE_SECONDS := 0.3
## Over the head (PIX-314): a foe's health bar stands BAR_Y over its feet,
## or HEAD_CLEAR over the top of a head that reaches higher (over_head).
const BAR_Y := -20.0
const HEAD_CLEAR := 6.0
## Its level tag this near its head while no bar stands between them.
const TAG_CLEAR := 2.0
## A slime's half keeps its bar this near its top instead (PIX-497).
const SMALL_CLEAR := 2.0
## The health bar's full width, and a named monster's or one the story
## sizes itself (the Night of Bells' Fafnyr, towering over the square).
const BAR_WIDTH := 16.0
const LONG_BAR_WIDTH := 28.0
## A boss's weight besides its size (PIX-314): a glow of its own colour on the
## floor round its feet in the dark: a light that lights the floor alone
## (Lights.FLOOR), so nothing standing in it is tinted, reaching this far past
## its body either side
## (half as far before and behind it), in this many steps of whole pixels
## (as a wall torch's glow), how strong at full dark, and how near white.
const AURA_PAST := 12
const AURA_STEPS := 8
const AURA_ENERGY := 0.5
const AURA_WHITE := 0.15
## How brightly a boss's own light falls on its body when it's darkest, and
## how far past its sheet's cell: its middle no brighter than its head.
const LIMELIGHT_ENERGY := 0.8
const LIMELIGHT_REACH := 1.6
## The lamp a boss carries, or the fire in its ribs, by the word its picture
## has for it (FigureArt's "lamp"): a dead one lights nothing. Low as it
## stands or walks, whole as it winds up and strikes: seen from far off.
const LAMPS := {"cold": Color(0.42, 0.8, 1.0), "votive": Color(0.7, 0.48, 1.0), "warm": Lights.LANTERN}
const LAMP_REACH := 84.0
const LAMP_ENERGY := 0.9
const LAMP_LOW := 0.45
const LAMP_WHOLE: Array[String] = ["windup", "attack", "roar", "death"]

## The enemy it draws for: every node here is a child of it.
var foe: Enemy
var health_bar: ColorRect
var health_bar_back: ColorRect
var bar_width := BAR_WIDTH
## "Lv N" beside the health bar (PIX-188).
var level_tag: PanelContainer
## A named foe's name over its head, or null.
var name_plate: Label
## How far from their place over its head a named foe's level and name
## stand now: nowhere, or under its feet or beside it while the hero stands
## under them there (make_way, PIX-649).
var aside := Vector2.ZERO
## Its name's words' ink's middle from its box's left (Ink, PIX-268).
var _plate_ink := 0.0
## An icon for each thing ailing it beside the tag (PIX-440), built at the
## first: a foe nothing ails has no nodes for it.
var ailment_row: Node2D
var _ailing: Array[String] = []
var _rime: AnimatedSprite2D
## The danger mark over its head as it notices the hero (Marks, PIX-289).
var mark: Sprite2D
## The fright's cue over the head: the cold burst and a drop of sweat.
var fright_mark: Node2D
## The watch bell over the head of one it calls (called).
var bell_mark: Sprite2D
## A trick's mark on its head (PIX-644: a loud one's flexing arm, its
## trick's to show and take back; head_foot): the tag waits under it as well.
var trick_mark: AnimatedSprite2D
var _fright_tween: Tween
var _drop: Sprite2D
var _sleep_mark: Node2D
## Where its bar stands, from its feet (over_head, PIX-314), and the highest
## its head reaches (crown_of); a boss's as it faces us and turned away.
var bar_at := BAR_Y
var crown := 0.0
var _crowns := {}
## How high its bars and tag are raised with a swooping foe's sprite (lift).
var lifted := 0.0
## What shines of it over its body (shine_on), or null.
var shine: AnimatedSprite2D
## Whether it is drawn big enough to hide a hero (show_hero).
var shows_hero := false
var number := 0
static var _numbered := 0
## Its shadow on the ground (ground_shadow, PIX-441) and a boss's glow.
var shadow: Sprite2D
## How far beside its feet its shadow lies as it faces right (turned): a great
## beast is drawn behind them, its head where it fights.
var _under := 0.0
var aura: PointLight2D
var limelight: PointLight2D
var lamp: PointLight2D
## How high its own fires burn: more in its second half (burn).
var burning := 1.0
static var _shadows := {}
static var _foot_shade: ShaderMaterial
static var _auras := {}


func _init(of: Enemy) -> void:
	foe = of


## Its shadow on the ground under where its sprite will stand (laid before
## the sprite is added, so it draws under it), a boss's glow with it.
func lay_shadow() -> void:
	shadow = ground_shadow(foe.sprite, 1.0, foe.rest_at.y)
	_under = shadow.position.x
	foe.add_child(shadow)
	if foe.boss_like:
		_weigh()


## Its words' line over its head as drawn: worked out once its sprite stands.
## The highest its head reaches, from its feet.
func measure_head() -> float:
	var frames: SpriteFrames = foe.sprite.sprite_frames
	var shining := FigureArt.lit(foe.art)
	if shining != null:
		shine = shine_on(foe.sprite, shining)
	crown = FigureArt.head(foe.art)
	var standing := crown
	if crown == INF:
		crown = crown_of(frames, foe.rest_at, 1.0)
		# Its words stand over it as it stands: over the top of a slime's hop
		# they floated a slime's height up, and read as the next foe's.
		standing = crown if foe.boss_like else crown_of(frames, foe.rest_at, 1.0, ["idle"])
		if foe.boss_like:
			for way: String in ["down", "up"]:
				_crowns[way] = Ink.crown(frames, ["idle_" + way, "walk_" + way], foe.rest_at)
			crown = _crowns["down"]
			standing = crown
	bar_at = over_head(standing)
	# A slime's half stands far under its kind's line (PIX-497: its tag and
	# its "!" floated a body's height over it, belonging to nothing).
	if foe.fighter.get("small", false):
		bar_at = floorf(crown) - SMALL_CLEAR
	foe.sprite.animation_changed.connect(turned)
	return crown


## A number of its own on SeenThrough's picture, for a body that shows who is
## behind it.
static func a_number() -> int:
	_numbered = _numbered % 255 + 1
	return _numbered


## Its body shows a hero it would hide (see_through.gdshaderinc), under a
## number of its own on SeenThrough's picture: it is not behind itself.
func show_hero() -> void:
	shows_hero = true
	number = a_number()
	(foe.sprite.material as ShaderMaterial).set_shader_parameter("seen_as", float(number))
	_stand()


## Where its feet are from its drawing's middle now, the line it is sorted on:
## it leans and hops before a blow, and a hero beside it went under it.
func _stand() -> void:
	(foe.sprite.material as ShaderMaterial).set_shader_parameter("stands", -foe.sprite.position.y)


## What shines of a figure (FigureArt.lit): its eyes, its hot seams at their
## own brightness over its body `sprite`, whatever the hour, frame by frame
## with it.
static func shine_on(sprite: AnimatedSprite2D, frames: SpriteFrames) -> AnimatedSprite2D:
	var shining := AnimatedSprite2D.new()
	shining.sprite_frames = frames
	# A sleeper is lifted by its offset, and has no tick to bring this along.
	shining.position = sprite.offset
	Lights.unshade(shining)
	sprite.add_child(shining)
	var along := func() -> void:
		# Its own: a hero changes clothes.
		shining.visible = shining.sprite_frames.has_animation(sprite.animation)
		if shining.visible:
			shining.animation = sprite.animation
			shining.frame = sprite.frame
	sprite.frame_changed.connect(along)
	sprite.animation_changed.connect(along)
	along.call()
	return shining


## Its health bar, a named one's name and its level tag, over its head.
func raise_bars() -> void:
	var fighter: Dictionary = foe.fighter
	if not foe.named.is_empty() or fighter.has("size"):
		bar_width = LONG_BAR_WIDTH
	# Health floats above the head, hidden until first scratched; elites in gold.
	health_bar_back = ColorRect.new()
	health_bar_back.color = Color(0, 0, 0, 0.6)
	health_bar_back.size = Vector2(bar_width, 2)
	health_bar_back.position = Vector2(-bar_width / 2.0, bar_at)
	health_bar_back.visible = false
	foe.add_child(health_bar_back)
	health_bar = ColorRect.new()
	health_bar.color = Color(1, 0.8, 0.3) if fighter["elite"] else Color(0.9, 0.25, 0.25)
	health_bar.size = Vector2(bar_width, 2)
	health_bar.position = Vector2(-bar_width / 2.0, bar_at)
	health_bar.visible = false
	foe.add_child(health_bar)
	# A foe's bar and name read at night too (PIX-221).
	health_bar_back.material = Lights.unshaded()
	health_bar.material = Lights.unshaded()
	var plate: Label = null
	# The one that keeps the hero's gold has a name too, and the coin (PIX-622);
	# so has the week's legend (PIX-641).
	if not foe.named.is_empty() or fighter.has("grudge") or fighter.has("legend"):
		plate = _name_plate()
		name_plate = plate
		Lights.unshade(plate)
		foe.add_child(plate)
	if fighter.has("grudge"):
		_glint()
	# Its level by the health bar (PIX-188), coloured by the gap to the
	# hero's: seen once the hero is near enough to be noticed, before the charge.
	var level := Bestiary.level_of(fighter)
	# On a small seal, over every actor (the y-sort would put a hero standing
	# above the foe on top of it).
	level_tag = PanelContainer.new()
	level_tag.custom_minimum_size = Vector2(28, 28)
	level_tag.add_child(HudArt.figure(Rect2(), Color.WHITE))
	show_level(level)
	level_tag.scale = Vector2.ONE * CameraRig.LABEL_SCALE
	level_tag.z_as_relative = false
	level_tag.z_index = Foes.TAG_Z
	level_tag.visible = false
	level_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	level_tag.resized.connect(_place_tag)
	if plate != null:
		plate.resized.connect(_place_tag)
	Lights.unshade(level_tag)
	foe.add_child(level_tag)


## Its bars and level tag `height` pixels over their place (0: back on it),
## as a swooping foe's sprite flies (PIX-617: left on the ground, the tag lay
## across the wyvern in the air). A trick never comes to a named foe, so its
## name stays put.
func lift(height: float) -> void:
	lifted = height
	health_bar_back.position.y = bar_at - height
	health_bar.position.y = bar_at - height
	_place_tag()
	# Its ailments too: the row is placed only as they change, and a wyvern
	# burning as it lifted off left them on the ground, across its body.
	if ailment_row != null:
		ailment_row.position = _beside_tag()


## Its level tag over its bar; a named foe's above its name, not over it.
func _place_tag() -> void:
	var line := bar_at - 0.5 if health_bar.visible or name_plate != null else bar_at + HEAD_CLEAR - TAG_CLEAR
	var above := line - lifted + aside.y - (name_plate.size.y * CameraRig.LABEL_SCALE if name_plate != null else 0.0)
	level_tag.position = Vector2(aside.x - level_tag.size.x * CameraRig.LABEL_SCALE / 2.0, above - level_tag.size.y * CameraRig.LABEL_SCALE)


## Each tick: its tag shows once the hero is near enough to be noticed, in a
## fight or scratched, and goes with a falling foe (PIX-340: it stayed up
## over the body, and as the nearest kept the pack's living tags hidden), a
## pile of bones or a digger under the ground (its body hidden); the
## ailments beside it.
func tick() -> void:
	if shine != null:
		# Sunk with it as it wades, held level with it (Gait).
		shine.position.y = foe.sprite.offset.y + Wading.sunk(foe.sprite)
	if shows_hero:
		_stand()
	if level_tag == null:
		return
	level_tag.visible = not foe.dying and not foe.flight.for_good and foe.state != EnemyState.YIELD and foe.sprite.visible and not _marked() and (foe.hunting or health_bar.visible or Packs.within_notice(foe.global_position, foe.world.player.global_position))
	show_ailments()


## Whether its "!" (or the fright's) stands where its tag does (mark_foot):
## the tag waits until it has gone.
func _marked() -> bool:
	return name_plate == null and mark_rect().has_area()


## Where its "!" (or the fright's) is drawn in the world while it shows, or
## no rect: a blow's number comes up beside it (Foes, WorldFx.step_aside).
func mark_rect() -> Rect2:
	for burst: Sprite2D in [mark, fright_mark.get_child(0) if fright_mark != null else null, bell_mark]:
		if burst != null and burst.is_visible_in_tree() and burst.get_parent().modulate.a * burst.modulate.a * burst.self_modulate.a > 0.0:
			return Rect2(burst.global_position, burst.texture.get_size())
	if is_instance_valid(trick_mark) and trick_mark.is_visible_in_tree() and trick_mark.self_modulate.a > 0.0:
		return Rect2(trick_mark.global_position, trick_mark.sprite_frames.get_frame_texture(trick_mark.animation, 0).get_size())
	return Rect2()


## Its level tag and, a named foe's, its name, where they show in the world
## now (PIX-602: a place's card stood on Old Greymaw's for its three
## seconds, « The Ashenreachymaw »): what the HUD's card keeps off.
func labels() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for words: Control in [level_tag, name_plate]:
		if words != null and words.is_visible_in_tree() and words.modulate.a > 0.0:
			out.append(words.get_global_rect())
	return out


## What stands over its head (its level tag, the ailments beside it, a named
## foe's name, its health bar) makes way while the hero, feet at `hero`,
## stands under the words (PIX-469: over every actor, the plate hid a hero
## in the cell above the foe, and the bar crossed them), fading out and back
## in a few frames: by its alpha, so what shows and hides each still does.
## A named foe's level and name step aside instead (_room), fading only
## where there is no room for them (PIX-649: walking down to Duchess's camp,
## her « Lv 6 » and « Duchess » faded, and the tags of her pack, kept off
## her words, with them); its bar still fades.
## Under the great foes' bar (`great_bar`, in the world; no rect for none) its
## level goes too: it showed through, over the end of its own name up there.
func make_way(hero: Vector2, delta: float, great_bar := Rect2(), clock := Rect2()) -> void:
	if level_tag == null:
		return
	var over := _words_on(hero, Vector2.ZERO)
	var under := over
	if name_plate != null:
		_step_aside(_room(hero) if over else _clear_of(clock))
		under = _words_on(hero, aside) or level_tag.get_global_rect().intersects(great_bar)
	var alpha := move_toward(level_tag.modulate.a, 0.0 if under else 1.0, delta / MAKE_WAY_S)
	for words: CanvasItem in [level_tag, name_plate, ailment_row]:
		if words != null:
			words.modulate.a = alpha
	var bar := move_toward(health_bar.modulate.a, 0.0 if over else 1.0, delta / MAKE_WAY_S)
	health_bar.modulate.a = bar
	health_bar_back.modulate.a = bar
	# Its "!" too (PIX-515: a hound's sat on the hero's shoulder), by the
	# alpha its own fade leaves alone.
	for burst: Sprite2D in [mark, fright_mark.get_child(0) if fright_mark != null else null]:
		if burst != null:
			burst.self_modulate.a = 0.0 if burst.is_visible_in_tree() and Foes.hero_under(Rect2(burst.global_position, burst.texture.get_size()), hero) else 1.0


## How far left of the `clock` its level and name read where they'd stand
## under it (the Hollow King's, as his hall opens).
func _clear_of(clock: Rect2) -> Vector2:
	var words := level_tag.get_global_rect().merge(name_plate.get_global_rect())
	words.position -= aside
	return Vector2(clock.position.x - BESIDE - words.end.x, 0.0) if clock.has_area() and words.intersects(clock) else Vector2.ZERO


## Whether the hero, feet at `hero`, stands under its level tag or name as
## they'd stand `by` from their place over its head.
func _words_on(hero: Vector2, by: Vector2) -> bool:
	for words: Control in [level_tag, name_plate]:
		if words != null:
			var rect := words.get_global_rect()
			rect.position += by - aside
			if Foes.hero_under(rect, hero):
				return true
	return false


## Where a named foe's level and name read while the hero, feet at `hero`,
## stands under them over its head: the first of under its feet, left of
## it and right of it where neither the hero nor another foe's figure
## stands (PIX-649's review: under Duchess's feet they lay across her
## goblin, and read as its); over its head, to fade, with no room.
func _room(hero: Vector2) -> Vector2:
	var words := level_tag.get_global_rect().merge(name_plate.get_global_rect())
	words.position -= aside
	var body := figure()
	var feet := foe.global_position
	for by: Vector2 in [Vector2(0.0, feet.y + UNDER_FEET - words.position.y),
			Vector2(body.position.x - BESIDE - words.end.x, feet.y - words.end.y),
			Vector2(body.end.x + BESIDE - words.position.x, feet.y - words.end.y)]:
		var at := Rect2(words.position + by, words.size)
		if not Foes.hero_under(at, hero) and not _on_another(at):
			return by
	return Vector2.ZERO


## How far from its head a tell's mark, `ink` where it would stand on it in
## the world, reads with the hero's feet at `hero` (PIX-667): nowhere while
## they stand clear of it; while they stand on it, beside its head (`head`,
## from its feet), left then right, where neither the hero nor another foe's
## figure stands, else the side clear of the hero; Vector2.INF with neither.
## A tell says « strike this one now »: made way as the "!" does (PIX-515),
## the loud orc a row under the hero hid its arm through the whole rally;
## drawn over the hero it would read as theirs (PIX-648).
func clear_of_hero(ink: Rect2, head: Rect2, hero: Vector2) -> Vector2:
	if not Foes.hero_under(ink, hero):
		return Vector2.ZERO
	var body := figure()
	var level := floorf(foe.global_position.y + head.get_center().y - ink.get_center().y)
	var spare := Vector2.INF
	for by: Vector2 in [Vector2(body.position.x - BESIDE - ink.end.x, level), Vector2(body.end.x + BESIDE - ink.position.x, level)]:
		var at := Rect2(ink.position + by, ink.size)
		if Foes.hero_under(at, hero):
			continue
		if not _on_another(at):
			return by
		if not spare.is_finite():
			spare = by
	return spare


## Whether `words` lie on another foe's figure, a pack mate's.
func _on_another(words: Rect2) -> bool:
	for other: Enemy in foe.get_tree().get_nodes_in_group("mobs"):
		if other != foe and not other.dying and other.sprite.visible and words.intersects(other.drawing.figure()):
			return true
	return false


## Its figure in the world: its body's width (Enemy.body_of, a boss's as it is
## drawn), from its feet up to its bar's line.
func figure() -> Rect2:
	var half := (float(FigureArt.about(foe.art["sheet"])["body"][2]) if foe.boss_like else Enemy.body_of(foe.fighter).x) / 2.0
	return Rect2(foe.global_position + Vector2(-half, bar_at), Vector2(2.0 * half, -bar_at))


## A named foe's level and name `by` from their place over its head.
func _step_aside(by: Vector2) -> void:
	if by.is_equal_approx(aside):
		return
	aside = by
	_place_plate(name_plate)
	_place_tag()


## The level its tag reads (PIX-340: in a fight a pack's one tag reads the
## pack's highest), coloured by the gap to the hero's.
func show_level(level: int) -> void:
	var words: Label = level_tag.get_child(0)
	if words.text != str(level):
		words.text = str(level)
		var gap := Bestiary.gap(level, GameState.hero.level)
		words.add_theme_color_override("font_color", HudDock.PRINT if gap == "match" else HudArt.ON_BRASS)
		var seal := StyleBoxTexture.new()
		seal.texture = HudArt.texture("rank_" + gap)
		seal.expand_margin_right = 2
		seal.expand_margin_bottom = 2
		level_tag.add_theme_stylebox_override("panel", seal)


## Its health bar at the health it has, `shown` or not (a boss's is on the
## boss bar across the screen's top, PIX-210; a falling foe's is gone).
func show_health(shown: bool) -> void:
	health_bar.size.x = bar_width * foe.fighter["hp"] / foe.fighter["maxHp"]
	_show_bar(shown)


func hide_health() -> void:
	_show_bar(false)


## The bar and what stands behind it, its level tag making room for them.
func _show_bar(shown: bool) -> void:
	if health_bar.visible == shown:
		return
	health_bar.visible = shown
	health_bar_back.visible = shown
	if level_tag != null:
		_place_tag()


## Whole again (EnemyPeace.mend): its bar full, and hidden as before a scratch.
func mended() -> void:
	hide_health()
	health_bar.size.x = bar_width


## An icon for each thing ailing it, beside its level tag (PIX-440), gone
## with the ailment or the foe. Nothing to do for a foe with none, and the
## icons are made again only when the list changes, so a big pack pays only
## for those ailing.
func show_ailments() -> void:
	var ailments: Ailments = foe.ailments
	if ailments.effects.is_empty() and _ailing.is_empty():
		return
	var kinds := ailments.kinds()
	# A fixed order: a refreshed ailment moves to the end of the list.
	kinds.sort()
	if foe.dying:
		kinds.clear()
	if ailment_row == null:
		ailment_row = Node2D.new()
		# Over every actor, as the tag.
		ailment_row.z_as_relative = false
		ailment_row.z_index = Foes.TAG_Z
		ailment_row.modulate.a = level_tag.modulate.a
		foe.add_child(ailment_row)
	ailment_row.position = _beside_tag()
	if kinds == _ailing:
		return
	_ailing = kinds
	var by: String = ailments.of("chill").get("by", "frost") if "chill" in kinds else ""
	_held(by)
	for icon in ailment_row.get_children():
		icon.free()
	var x := 0.0
	for kind in kinds:
		var art := ItemIcons.ailment("slow" if kind == "chill" and by != "frost" else kind)
		# Each is a few art pixels in the corner of a blank 16x16: cut to its
		# ink, or the row would stand a full tile apart and off the tag's line.
		var ink := Rect2i() if art == null else Ink.used(art)
		var icon := Sprite2D.new()
		icon.texture = art
		icon.centered = false
		icon.region_enabled = true
		icon.region_rect = ink
		icon.position = Vector2(x, -floorf(ink.size.y / 2.0))
		# Reads in the dark, as the tag does.
		icon.material = Lights.unshaded()
		ailment_row.add_child(icon)
		x += ink.size.x + AILMENT_GAP


## Ice or brambles that have it by the feet for as long as they slow it, so who
## is caught is seen at a glance; still with motion reduced.
func _held(by: String) -> void:
	if not HOLDS_ITS_FEET.has(by):
		if _rime != null:
			_rime.queue_free()
			_rime = null
		return
	if _rime != null:
		return
	var wide := Reach.stands(foe.fighter).x + Reach.wider(foe.fighter) >= RIME_WIDE
	_rime = SkillFx.looping(HOLDS_ITS_FEET[by] + ("_wide" if wide else ""), foe)
	if GameState.settings.reduce_motion:
		_rime.stop()
	foe.add_child(_rime)


## The middle of the level tag's right side, or where it would be while the
## tag has never been laid out (hidden from the start in a pack's fight).
func _beside_tag() -> Vector2:
	if level_tag.size.x <= 0.0:
		return Vector2(TAG_HALF_WIDTH + AILMENT_GAP, bar_at - TAG_HEIGHT / 2.0)
	return level_tag.position + Vector2(level_tag.size.x * CameraRig.LABEL_SCALE + AILMENT_GAP, level_tag.size.y * CameraRig.LABEL_SCALE / 2.0)


## The line its health bar stands on, from its feet (PIX-314): HEAD_CLEAR
## over the highest its head reaches (crown_of), and never lower than BAR_Y.
## A foe its kind's size keeps its bar where it was; a big one's sits over
## its head, not out in the air twenty pixels a size put it (the
## Tidecaller's name floated two heads over it).
static func over_head(top: float) -> float:
	return minf(BAR_Y, floorf(top) - HEAD_CLEAR)


## The highest its head reaches as drawn at `at` and `size`, from its feet,
## standing or walking any way it faces (`doing`).
static func crown_of(frames: SpriteFrames, at: Vector2, size: float, doing: Array = ["idle", "walk"]) -> float:
	var poses := Array(frames.get_animation_names()).filter(func(anim: String) -> bool: return doing.any(func(way: String) -> bool: return anim.begins_with(way)))
	return Ink.crown(frames, poses, at, Vector2.ONE * size)


## What making a foe who looks like `art` reads off its pictures, read ahead of
## its coming (Arrival.draw_ahead).
static func look_over(art: Dictionary) -> void:
	var frames := Figures.frames(art)
	FigureArt.lit(art)
	crown_of(frames, Vector2.ZERO, 1.0)
	Ink.used(frames.get_frame_texture(Figures.pick(frames, "idle", "down"), 0))


## The colour of a boss's glow (PIX-314): its own (a named monster's tint)
## as a light's, toward white; fire for one without (Fafnyr).
static func aura_color(fighter: Dictionary) -> Color:
	if not fighter.has("named"):
		return Lights.FIRE
	var own: Array = Hunts.named(fighter["named"])["tint"]
	var tint := Color(float(own[0]), float(own[1]), float(own[2]))
	var top := maxf(tint.r, maxf(tint.g, tint.b))
	return Color(tint.r / top, tint.g / top, tint.b / top).lerp(Color.WHITE, AURA_WHITE)


## A boss's weight besides its size (PIX-314): a glow of its own colour on
## the floor round its feet that breathes in the dark, a light on the floor
## alone (Lights.FLOOR): drawn with the ground, under every actor and
## pickup, so a hero standing in it looks as without it.
func _weigh() -> void:
	# Round its feet, a little past its body either side, on whole pixels.
	aura = Lights.make(shadow.position, 0.0, aura_color(foe.fighter), AURA_ENERGY)
	aura.texture = aura_texture(shadow.texture.get_width() / 2 + AURA_PAST)
	aura.texture_scale = 1.0
	aura.range_item_cull_mask = Lights.FLOOR
	aura.set_meta("pulse", true)
	foe.add_child(aura)
	limelight = _own_light(foe.sprite, foe.art, foe.fighter)
	limelight.position = foe.rest_at
	foe.add_child(limelight)
	if FigureArt.about(foe.art["sheet"]).has("lamp"):
		lamp = Lights.make(Vector2.ZERO, LAMP_REACH, Color.WHITE, 0.0, true)
		foe.sprite.add_child(lamp)
		foe.sprite.frame_changed.connect(_carry_lamp)
		foe.sprite.animation_changed.connect(_carry_lamp)
		_carry_lamp()


## A light of a boss's colour on its own body alone (Lights.OWN), in the
## dark (PIX-606: side on in the Blackseam's dark the Seam Warden's black
## armour was a smear beside a hero who showed plainly; standing in its
## own glow it reads from every side). Steady, its whole body in its
## middle: the breath is the floor's.
static func _own_light(sprite: CanvasItem, art: Dictionary, fighter: Dictionary) -> PointLight2D:
	var light := Lights.make(Vector2.ZERO, Figures.frame_size(art) * LIMELIGHT_REACH, aura_color(fighter), LIMELIGHT_ENERGY)
	light.range_item_cull_mask = Lights.OWN
	sprite.light_mask |= Lights.OWN
	return light


## Its lamp's light where the picture shown holds the lamp.
func _carry_lamp() -> void:
	var sprite := foe.sprite
	# None for a moment, a longer movement's frame kept into a shorter one.
	var picture := sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	var held: Array = picture.get_meta(&"lamp", []) if picture != null else []
	var lit: bool = not held.is_empty() and LAMPS.has(held[1])
	lamp.set_meta("unlit", not lit)
	if lit:
		lamp.position = held[0] + sprite.offset
		lamp.set_meta("tint", LAMPS[held[1]])
		lamp.set_meta("energy", LAMP_ENERGY * burning * (1.0 if sprite.animation.get_slice("_", 0) in LAMP_WHOLE else LAMP_LOW))


## Its second half (a named one's act, each of Fafnyr's phases): what shines
## of it and its glow on the floor burn `higher` than at first. The light on its
## body stays: any more, and a white coat is a blank.
func burn(higher: float) -> void:
	burning = higher
	if shine != null:
		shine.modulate = Color(higher, higher, higher, shine.modulate.a)
	if aura != null:
		aura.set_meta("energy", AURA_ENERGY * higher)
	if lamp != null:
		_carry_lamp()


## A boss's glow `reach` world pixels either side and half that before and
## behind: an oval in AURA_STEPS rings of whole pixels, brightest at its
## middle, as a wall torch's glow is stepped (Lights.glow_texture).
static func aura_texture(reach: int) -> Texture2D:
	if _auras.has(reach):
		return _auras[reach]
	var size := Vector2i(reach * 2, reach)
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	var middle := Vector2(size) / 2.0
	for y in size.y:
		for x in size.x:
			var d := ((Vector2(x, y) + Vector2(0.5, 0.5) - middle) / middle).length()
			if d >= 1.0:
				continue
			var level := ceilf((1.0 - d) * AURA_STEPS) / AURA_STEPS
			image.set_pixel(x, y, Color(level * level, level * level, level * level))
	_auras[reach] = ImageTexture.create_from_image(image)
	return _auras[reach]


## How much of the land's shade lies under whoever stands there.
const SHADOW_ALPHA := 0.85


## A contact shadow `wide` art pixels across: an oval a quarter as tall (two
## pixels at least, even), its edge on whole pixels.
static func shadow_texture(wide: int) -> Texture2D:
	if _shadows.has(wide):
		return _shadows[wide]
	var tall := maxi(2, wide / 4 + (wide / 4) % 2)
	var image := Image.create(wide, tall, false, Image.FORMAT_RGBA8)
	var middle := Vector2(wide, tall) / 2.0
	for y in tall:
		for x in wide:
			var off := (Vector2(x, y) + Vector2(0.5, 0.5) - middle) / middle
			if off.length_squared() <= 1.0:
				image.set_pixel(x, y, Color(0, 0, 0, SHADOW_ALPHA))
	_shadows[wide] = ImageTexture.create_from_image(image)
	return _shadows[wide]


## What lays such a shadow in the land's own shade, one for them all.
static func foot_shade() -> ShaderMaterial:
	if _foot_shade == null:
		_foot_shade = ShaderMaterial.new()
		_foot_shade.shader = preload("res://shaders/foot_shade.gdshader")
	return _foot_shade


## A figure's shadow on the ground (PIX-314; PIX-441: the hero, villagers and
## every foe), measured on the frame it stands in facing the player, whatever
## it is playing, on its own pixels: under the middle of its body, reaching a
## pixel past its feet, whole art pixels from the frame's corner. A child of
## the figure beside its sprite, so the squash and the walk leave it planted:
## add it before the sprite. Never raised with its figure: it would lie across
## whoever stands below them.
static func ground_shadow(sprite: AnimatedSprite2D, size: float, rest_y: float) -> Sprite2D:
	var frames := sprite.sprite_frames
	var frame := frames.get_frame_texture(Figures.pick(frames, "idle", "down"), 0)
	var ink := Ink.used(frame)
	var half := Vector2i(frame.get_size()) / 2
	var shadow := Sprite2D.new()
	var stands: Rect2i = frames.get_meta(&"stands", Rect2i(ink.position.x, ink.end.y, ink.size.x, 0))
	# One that flies has it on the ground under it (FigureArt); a great one's
	# near paw comes down lower than its ground line.
	stands.position.y = maxi(stands.position.y, ink.end.y)
	shadow.texture = shadow_texture(stands.size.x + stands.size.x % 2)
	shadow.material = foot_shade()
	shadow.scale = Vector2.ONE * size
	shadow.z_as_relative = false
	var tall := shadow.texture.get_height()
	shadow.position = Vector2(stands.position.x + stands.size.x / 2 - half.x, stands.position.y + 1 - tall / 2 - half.y) * size + Vector2(0, rest_y)
	return shadow


## The hero's coin on the one that keeps their gold (PIX-622): the purse's
## coin where a goblin holds the one it snatched, catching the light now and
## then (held still with Reduce motion).
func _glint() -> void:
	var coin := Sprite2D.new()
	coin.texture = UiStyle.coin()
	coin.scale = Vector2.ONE * WorldFx.GAIN_ICON
	coin.position = TrickBrain.COIN_AT
	coin.z_index = 10
	Lights.unshade(coin)
	foe.add_child(coin)
	if GameState.settings.reduce_motion:
		return
	var shine := coin.create_tween().set_loops()
	shine.tween_interval(1.6)
	shine.tween_property(coin, "modulate", Color(2.2, 2.0, 1.4), 0.12)
	shine.tween_property(coin, "modulate", Color.WHITE, 0.3)


## A named monster's name over its head in the boss's red: the UI's type at
## CameraRig.LABEL_SCALE, so at play zoom one font pixel is one screen pixel.
func _name_plate() -> Label:
	var plate := UiStyle.strong(foe.fighter["name"], 16, Color("ffb3a1"))
	plate.add_theme_color_override("font_outline_color", Color(0.12, 0.04, 0.03))
	plate.add_theme_constant_override("outline_size", 4)
	plate.scale = Vector2.ONE * CameraRig.LABEL_SCALE
	plate.z_index = 10
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plate_ink = Ink.of_text(plate.text, UiStyle.bold_font(), UiStyle.TEXT).get_center().x
	plate.resized.connect(_place_plate.bind(plate))
	return plate


## Its name's words' ink centred over the bar, not its box (PIX-268, Ink),
## its foot just over the bar, or `aside` from there.
func _place_plate(plate: Label) -> void:
	plate.position = Vector2(aside.x - _plate_ink * CameraRig.LABEL_SCALE, bar_at - 1.0 + aside.y - plate.size.y * CameraRig.LABEL_SCALE)


## The danger mark in `tone` (Marks.alert: "danger", or "fright"), at the
## world's scale, over the fighters round it and bright at night (PIX-221).
static func alert_mark(tone: String) -> Sprite2D:
	var burst := Sprite2D.new()
	burst.texture = Marks.alert(tone)
	burst.centered = false
	burst.z_index = 10
	Lights.unshade(burst)
	return burst


## The hero is seen: the danger mark over its head, up for the wind-up's
## `seconds` and a little more, then fading; the fright's cue gone.
func alert(seconds: float) -> void:
	if fright_mark != null:
		fright_mark.visible = false
	if mark == null:
		mark = alert_mark("danger")
		foe.add_child(mark)
	_place_mark(mark)
	mark.modulate.a = 1.0
	mark.visible = true
	var fade := mark.create_tween()
	fade.tween_interval(seconds + 0.5)
	fade.tween_property(mark, "modulate:a", 0.0, 0.25)


## A mark over the head the way the monster faces now (PIX-268: its head
## isn't always over its middle), its middle (the "!") on the head's in
## whole pixels, its foot over the level tag.
func _place_mark(burst: Sprite2D) -> void:
	var sprite: AnimatedSprite2D = foe.sprite
	var head := Ink.head(sprite.sprite_frames, Ink.rest_pose(sprite.sprite_frames, sprite.animation), foe.rest_at, foe.rest_scale)
	var size := burst.texture.get_size()
	burst.position = Vector2(Marks.centred(size.x, head.get_center().x), mark_foot() - size.y)


## Where a mark over the head has its foot: MARK_CLEAR over the head, where
## the level tag stands, which waits until the mark has gone (tick; PIX-515:
## over the tag, a hound's "!" stood two cells from it, on the hero's
## shoulder; PIX-497 had put a slime's half's there already). A named foe
## keeps its words: its mark stands over its tag (PIX-188), over its name.
func mark_foot() -> float:
	if name_plate == null:
		return floorf(bar_at - MARK_CLEAR)
	var tag_top := bar_at - TAG_HEIGHT
	if level_tag != null and level_tag.size.y > 0.0:
		tag_top = level_tag.position.y - aside.y
	return floorf(tag_top - MARK_CLEAR)


## Where a trick's mark sitting on its head has its foot (PIX-648):
## MARK_CLEAR over the top of its head, or over its bar while that shows.
## In the "!"'s place, over the bar's and the tag's, a loud orc's arm stood
## a cell and a half over it, beside the hero two rows up, and read as theirs.
func head_foot() -> float:
	return floorf((health_bar.position.y if health_bar.visible else crown) - MARK_CLEAR)


## The alert or the fright's cue keeps over its head as it turns to the
## chase or the flight; a boss's words too, whose head stands up to twenty
## pixels higher from behind.
func turned() -> void:
	shadow.position.x = -_under if foe.sprite.animation.ends_with("_left") else _under
	if aura != null:
		aura.position.x = shadow.position.x
	var head: float = _crowns.get("up" if "_up" in foe.sprite.animation else "down", crown)
	if head != crown:
		crown = head
		bar_at = over_head(crown)
		lift(lifted)
		if name_plate != null:
			_place_plate(name_plate)
	if mark != null and mark.visible:
		_place_mark(mark)
	if bell_mark != null and bell_mark.visible:
		_place_mark(bell_mark)
	if fright_mark != null and fright_mark.visible:
		_place_fright()


## The fright's burst over the head, its drop of sweat beside it.
func _place_fright() -> void:
	var burst := fright_mark.get_child(0) as Sprite2D
	_place_mark(burst)
	_drop.position.x = burst.position.x + burst.texture.get_width() + 1.0


## The hero is seen, and far too strong (PIX-251): a pale "!" and a drop of
## sweat over its head, shivering a whole pixel either way while the drop
## runs down beside the "!" - or, `still` (Reduce motion), just standing a
## while - then fading. The alert's mark goes.
func fright(still: bool) -> void:
	if mark != null:
		mark.visible = false
	if fright_mark == null:
		fright_mark = _fright_cue()
		foe.add_child(fright_mark)
	_place_fright()
	fright_mark.visible = true
	fright_mark.modulate.a = 1.0
	fright_mark.position = Vector2.ZERO
	var from: float = (fright_mark.get_child(0) as Sprite2D).position.y + DROP_FROM
	_drop.position.y = from
	if _fright_tween != null:
		_fright_tween.kill()
	_fright_tween = fright_mark.create_tween()
	if not still:
		# A shiver a whole pixel either way (the art's pixels stay square),
		# while the drop runs down beside the "!" a pixel at a time.
		for i in 6:
			_fright_tween.tween_callback(func() -> void: fright_mark.position.x = SHIVER if i % 2 == 0 else -SHIVER)
			_fright_tween.tween_interval(0.06)
		_fright_tween.tween_callback(func() -> void: fright_mark.position.x = 0.0)
		var run := _drop.create_tween()
		run.tween_method(func(y: float) -> void: _drop.position.y = roundf(y), from, from + DROP_RUN, 0.5)
	_fright_tween.tween_interval(0.5 if not still else 1.0)
	_fright_tween.tween_property(fright_mark, "modulate:a", 0.0, 0.25)


## The fright's cue: the danger mark's cold burst, and a drop of sweat at
## its side, both at the world's scale.
func _fright_cue() -> Node2D:
	var cue := Node2D.new()
	cue.add_child(alert_mark("fright"))
	_drop = Sprite2D.new()
	_drop.texture = Juice.sweat_drop()
	_drop.centered = false
	cue.add_child(_drop)
	Lights.unshade(cue)
	return cue


## The fright's cue gone at once (struck as it ran, it stands and fights),
## and every mark with it (it stands down).
func hide_fright() -> void:
	if fright_mark != null:
		fright_mark.visible = false


func hide_marks() -> void:
	if mark != null:
		mark.visible = false
	hide_fright()
	called(0.0)


## A watch bell over its head, `strength` strong: 1 while it answers one,
## faint while the hero stands by one it would answer, 0 for none.
func called(strength: float) -> void:
	# Its "!" is worth more than what a bell might do.
	if strength < 1.0 and mark != null and mark.visible:
		strength = 0.0
	if bell_mark == null:
		if strength <= 0.0:
			return
		bell_mark = alert_mark("danger")
		bell_mark.texture = WatchBells.mark()
		foe.add_child(bell_mark)
	bell_mark.visible = strength > 0.0
	bell_mark.modulate.a = strength
	if strength >= 1.0 and mark != null:
		mark.visible = false
	if bell_mark.visible:
		_place_mark(bell_mark)


## A sleeper's "Z" over it (`on`), or gone as it gets up (PIX-252).
func sleep(on: bool) -> void:
	if on and _sleep_mark == null:
		_sleep_mark = Node2D.new()
		_sleep_mark.add_child(sleep_cue(Vector2(3.0, bar_at - 2.0)))
		foe.add_child(_sleep_mark)
	elif not on and _sleep_mark != null:
		_sleep_mark.queue_free()
		_sleep_mark = null


## Down by its fire or lying (`pose`), its bars and its tag come down with its
## head; back up as it gets on its feet.
func stoop(pose: String) -> void:
	var head := Ink.head(foe.sprite.sprite_frames, pose + "_right", foe.rest_at)
	lift(0.0 if pose == "idle" else minf(0.0, bar_at + HEAD_CLEAR - floorf(head.position.y)))


## Lying as it does now, its "Z" is over its head, beside its tag.
func lain() -> void:
	if _sleep_mark != null and foe.peace.pose == "lie":
		var head := Ink.head(foe.sprite.sprite_frames, foe.sprite.animation, foe.rest_at).get_center().x
		_sleep_mark.position = Vector2(roundf(maxf(head, 2.0) if head >= 0.0 else minf(head, -14.0)), -lifted)


## A named foe asleep for good in its room (the Hollow King on his gold): the
## `lies`th picture of its fall, still, its feet where it is put, in the light
## it fought in.
static func sleeper(named_id: String, faces: String, lies: int, sheet := "") -> AnimatedSprite2D:
	var fighter := Hunts.fighter(named_id)
	var art := Figures.fighter(fighter)
	if sheet != "":
		art = art.merged({"sheet": sheet}, true)
	var asleep := AnimatedSprite2D.new()
	asleep.sprite_frames = Figures.frames(art)
	asleep.offset = Vector2(0, Figures.lift(art))
	asleep.animation = "death_" + faces
	asleep.frame = lies
	shine_on(asleep, FigureArt.lit(art))
	var light := _own_light(asleep, art, fighter)
	light.position = asleep.offset
	asleep.add_child(light)
	return asleep


## A sleeper's "Z" (a capital: the small one read as a 2): the UI's type at
## CameraRig.LABEL_SCALE, as the level tag, beside its head (`rest`), drifting up and
## fading a whole art pixel at a time, then again - each sleeper on its own
## breath, not in step with its pack; still with Reduce motion. Lit at night.
static func sleep_cue(rest: Vector2) -> Label:
	var cue := UiStyle.strong("Z", 16, UiStyle.CREAM)
	cue.add_theme_color_override("font_outline_color", UiStyle.NIGHT)
	cue.add_theme_constant_override("outline_size", 4)
	cue.scale = Vector2.ONE * CameraRig.LABEL_SCALE
	cue.z_index = 10
	cue.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cue.position = rest
	Lights.unshade(cue)
	if not GameState.settings.reduce_motion:
		var rise := func(t: float) -> void:
			cue.position = rest + Vector2(roundf(t * 3.0), -roundf(t * 6.0))
			cue.modulate.a = 1.0 - t * t
		var drift := cue.create_tween().set_loops()
		drift.tween_method(rise, 0.0, 1.0, SLEEP_DRIFT_SECONDS)
		drift.tween_interval(SLEEP_PAUSE_SECONDS)
		drift.custom_step(randf() * (SLEEP_DRIFT_SECONDS + SLEEP_PAUSE_SECONDS))
	return cue


## The fall (or, stood down, lying down at last): the fright's cue and its
## bars gone; a common foe's shadow goes as it falls, a boss's with its
## body (dissolve).
func lie_down() -> void:
	hide_fright()
	called(0.0)
	hide_health()
	if not foe.boss_like:
		shadow.visible = false


## The last of it: a boss's shadow and glow go with its body (PIX-314).
func dissolve() -> void:
	shadow.create_tween().tween_property(shadow, "modulate:a", 0.0, Juice.DISSOLVE_SECONDS)
	if shine != null:
		shine.create_tween().tween_property(shine, "modulate:a", 0.0, Juice.DISSOLVE_SECONDS)
	if aura != null:
		var light := aura
		light.create_tween().tween_method(func(energy: float) -> void: light.set_meta("energy", energy), AURA_ENERGY * burning, 0.0, Juice.DISSOLVE_SECONDS)
		limelight.set_meta("unlit", true)
	if lamp != null:
		lamp.set_meta("unlit", true)
