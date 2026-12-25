class_name TrickBrain
extends Node
## areas: combat field
## A common foe's own trick as it plays (PIX-489), riding on the enemy (its
## parent) as an elite's brain does: the slime bursts into two small ones,
## the dire wolf circles out of reach and darts in to bite (a pack takes
## turns), the goblin snatches gold with a bite and runs, the skeleton falls
## to a pile of bones that rattles and rises once, the ghost struck twice
## fades and comes back beside the hero, the crab lifts its claws and turns
## blows from the front. PIX-617: the yeti stamps and charges down a marked
## band, the wyvern lifts off and drops onto a ring marked where the hero
## stood, the troll left alone a moment stands and mends. PIX-644: the orc
## or the turncoat at the back of its pack roars and the pack hits harder
## until the hero strikes the loud one, the goblin digger burrows and comes
## up behind the hero. PIX-646: only the last golem of its pack still at the
## hero rises, and the smugglers' gunner reloads and fires a volley down a
## marked lane. Tricks holds the
## rules and combat.json's "tricks" the numbers; the enemy asks where it
## stands (stand), whether it may bite (may_bite), what a blow does (takes,
## hurt) and what its fall is (falls, died). Every trick that hurts or costs
## is told: the wolf crouches before its dart and its bite has the bite's
## own tell, as the goblin's has; a charge's band and a swoop's ring are
## marked on the ground as an elite's moves are (Telegraph: clear warnings'
## stripes, read by night), as a burrow's ring and a volley's lane are; a
## rally's mark sits on the loud one's head.

const TILE := 16.0
## A faded ghost, see-through.
const FADED := 0.3
## A crab's claws up: its shell's cold shine, how far it rears and how
## tall it stands as it does (the claws thrown up, then held), and where
## the glint catches them, over its sprite's top (PIX-493's playtest: the
## weakest of the six tells, a slow 2 px lift and a tint).
const SHELL_TINT := Color(0.75, 0.9, 1.4)
const SHELL_LIFT := 3.0
const SHELL_THROWN := Vector2(1.0, 1.3)
const SHELL_HELD := Vector2(1.0, 1.15)
const GLINT_SIZE := 5
## A crouching wolf's eyes, as its sheet draws them, and how bright they
## shine in the dark (PIX-493's playtest: black on dark, the crouch could
## not be read at night).
const EYE := Color8(243, 214, 0)
const EYE_SHINE := Color(1.0, 0.95, 0.55)
## Where a goblin holds the coin it took, from its feet.
const COIN_AT := Vector2(7, -9)
## A slime's halves can't be struck for this long as they burst out.
const BURST_SECONDS := 0.35
## A wolf's dart is over once it is this near its circle again, or after
## this long.
const BACK_OUT := 4.0
const AWAY_SECONDS := 1.0
## A charging beast's stamp: squashed onto its feet, twice in the tell.
const STAMP := Vector2(1.15, 0.85)
## How high a swooping wyvern flies over its shadow, in pixels.
const ALOFT := 22.0
## A mending troll's glow, how often its wounds close a little, and the
## green its numbers rise in (a hero's heal's). The glow is near white and a
## pale ring spreads on the ground under it, never darkened: the first tell,
## a green pulse on a troll already yellow-green, was lost in the Deepwood.
const MEND_TINT := Color(1.5, 1.9, 1.5)
const MEND_RING := Color(0.88, 1.0, 0.9)
const MEND_TICK := 0.5
const MEND_FLOAT := Color(0.5, 1, 0.6)
## A roaring foe rears up, twice in the roar. The mark over the loud one is
## Shade's flexing arm (the Puny Skills' muscle-up, the frames before its
## burst), held on one frame with motion reduced.
const ROAR := Vector2(0.9, 1.15)
const FLEX := "muscle_up"
const FLEX_FRAMES := 10
const FLEX_HELD := 4
## A digger's mound under the ground: a frame of Shade's rock shards (the
## Puny Skills' strip its burst plays whole), bobbing a pixel as it runs.
const MOUND := "rock_shards"
const MOUND_FRAME := 4
## How far over its foe's feet the mound's middle stands, in px.
const MOUND_RISE := -6.0
## A digging foe sinks this far into the ground, squashed, as it digs in.
const DIG := Vector2(1.2, 0.6)
const DIG_SINK := 5.0
## A reloading gunner tamps its charge, squashed down twice (held there
## with motion reduced); taking aim it glows as its shot's tell does.
const TAMP := Vector2(1.1, 0.85)
const AIM_GLOW := Color(1.6, 1.1, 0.6)
## Over a reloading gunner's head, Shade's clock (the Puny Skills' haste),
## its hand sweeping round while it reloads: held a quarter round with
## motion reduced.
const CLOCK := "haste"
const CLOCK_HELD := 2

var enemy: Enemy
var world: Node2D
## Its kind's entry in combat.json's "tricks", and which trick that is.
var trick: Dictionary
var kind := ""
## What it is doing, "" for nothing: a wolf's "crouch", "in", "back" and
## "away"; a goblin's "run"; a skeleton's "pile"; a ghost's "shimmer" and
## "gone"; a crab's "raise" and "up". How long that has left, and how long
## until the trick is ready again.
var state := ""
var left := 0.0
var ready_in := 0.0
## A wolf alone circles this way round (1 or -1), and is dashing.
var _turn := 1.0
var _dashing := false
## The coins a goblin took (once a goblin), and the coin in its grip.
var carried := 0
var _coin: Sprite2D
## A skeleton's bones where they lie, and whether it has risen (once).
var risen := false
var _pile: Sprite2D
var _pile_at := Vector2.ZERO
var _rattled := false
## When the last blows landed on a ghost, when it last came back, and where
## it stood as it faded.
var _struck: Array[float] = []
var _faded_at := -100.0
var _from := Vector2.ZERO
## The way a crab's claws are raised, and the pose's tween.
var _front := Vector2.ZERO
var _pose: Tween
## A crouching wolf's eyes, shining over its sprite.
var _eyes: Sprite2D
## A charge's band or a swoop's ring while it is told, for a stun or a fall
## to take back; where a swooping one took off and where it will land.
var _mark: Node2D
var _took_off := Vector2.ZERO
var _land := Vector2.ZERO
## When a troll was last struck, and its mend's next tick.
var _struck_last := -100.0
var _tick_left := 0.0
## The ring under a mending troll.
var _aura: Node2D
## The foes a loud one rallied and those its roar held (or a gunner's
## volley), by id (a door or a fall may free them), and the mark over its
## head (a rally's arm, a reload's clock); a digger's mound, and whether its
## bar showed as it went under.
var _rallied: Array[int] = []
var _held: Array[int] = []
var _flex: AnimatedSprite2D
var _mound: Sprite2D
var _bar_shown := false
static var _eye_masks := {}
static var _star: ImageTexture
static var _plus: ImageTexture
static var _flexing: SpriteFrames
static var _clocking: SpriteFrames


func _ready() -> void:
	enemy = get_parent() as Enemy
	world = enemy.world
	trick = Tricks.of(enemy.fighter)
	kind = String(trick["trick"])
	# The first one a little into the fight, never as it opens; a charge or a
	# swoop before the beast has walked up and settled into biting.
	ready_in = 0.4 if kind == "hitrun" else 0.8 if kind in ["charge", "swoop", "burrow"] else 1.2


func _physics_process(delta: float) -> void:
	if enemy.dying:
		return
	# Its mark sits on its head as it turns, beside it while the hero
	# stands there (_seat_mark).
	if _flex != null:
		_seat_mark()
	match kind:
		"hitrun":
			_hit_and_run(delta)
		"snatch":
			_run_with_gold(delta)
		"rise":
			_rattle(delta)
		"fade":
			_fade(delta)
		"shell":
			_shell(delta)
		"charge":
			_charge(delta)
		"swoop":
			_swoop(delta)
		"regrow":
			_regrow(delta)
		"rally":
			_rally(delta)
		"burrow":
			_burrow(delta)
		"volley":
			_volley(delta)


## Where the foe stands rather than at `spot`, its place in the ring round
## the hero `to_player` away (Vector2.INF: straight at them). A wolf keeps
## out on its circle, holds while it crouches or has just bitten, and goes
## straight in on its dart.
func stand(spot: Vector2, to_player: Vector2) -> Vector2:
	if kind != "hitrun":
		return spot
	match state:
		# Its bite done it stays on the hero a moment: a blow's shove doesn't
		# put it out of the blade's reach, where no fight could be had with it.
		"in", "back":
			return Vector2.INF
		"crouch":
			return enemy.global_position
	var hero := enemy.global_position + to_player
	var out := _on_leash(Tricks.circle_spot(hero, enemy.global_position, spot, _turn, trick), hero)
	if Packs.walks_straight(world.map, hero, out):
		return out
	# A wall where its circle runs: its place in the ring as it is, or alone
	# round the other way, or where it stands while it can dart from there,
	# else at the hero by the way round, as any foe.
	if spot != Vector2.INF:
		return _on_leash(spot, hero)
	_turn = -_turn
	out = _on_leash(Tricks.circle_spot(hero, enemy.global_position, spot, _turn, trick), hero)
	if Packs.walks_straight(world.map, hero, out):
		return out
	return enemy.global_position if Tricks.in_dart(enemy.global_position, hero, trick) else Vector2.INF


## A wolf's place out on its circle never takes it past its leash
## (PIX-493: its run back out past a hero who had rolled away carried it
## too far from home, and it gave the fight up); at bay it has none. Nor
## while the hero is out of its dart from there: it follows them as any foe
## does and, over its leash, goes home (held at its end, a wolf stood and
## took a mage's bolts for as long as they threw them).
func _on_leash(spot: Vector2, hero: Vector2) -> Vector2:
	var held := Tricks.leashed(spot, enemy.home)
	return spot if enemy.at_bay or not Tricks.in_dart(held, hero, trick) else held


## Whether it may tell a bite now: a wolf only on its dart; a ghost come
## back beside the hero (most often behind them) only `holds` seconds after,
## so with the bite's own tell the hero has time to turn (it bit 0.45 s
## after it showed).
func may_bite() -> bool:
	if kind == "fade":
		return GameClock.played() - _faded_at >= float(trick["holds"])
	return kind != "hitrun" or state == "in"


## Whether the enemy's sprite is held in a pose of the trick's: a crab's
## claws, a gunner's aim down its lane.
func posed() -> bool:
	return (kind == "shell" and state != "") or (kind == "volley" and state == "volley")


## Whether it stands its ground under a blow (no shove): winded after a
## charge, landed from a swoop or up from a burrow, mending, roaring,
## digging in, reloading or its gun spent - its moment open to the hero's
## blows, which a shove two cells off would end (PIX-617: a landed imp was
## knocked out of a blade's reach and kept there, shooting).
func planted() -> bool:
	return state in ["stamp", "winded", "landed", "mend", "roar", "dig", "reload", "volley", "spent"]


## Its bite came (`landed`: it drew blood): a wolf stays a moment, then runs
## back out; a goblin that drew blood snatches gold, once, and runs with it.
func bit(landed: bool) -> void:
	if kind == "hitrun" and state == "in":
		state = "back"
		left = float(trick["linger"])
	elif kind == "snatch" and landed and carried == 0 and _coin == null:
		var taken: int = GameState.spoils.snatch(Bestiary.level_of(enemy.fighter), trick)
		if taken <= 0:
			return
		carried = taken
		world.foes.showed(enemy, "snatch")
		Sound.play("coin_gain")
		world.fx.float_text(Text.t("-%d gold") % taken, enemy.global_position + WorldFx.OVER_FOE, UiStyle.GOLD)
		# The coin shows in its grip while it has it.
		_coin = Sprite2D.new()
		_coin.texture = UiStyle.coin()
		# The purse's coin at the size a win's floats draw it.
		_coin.scale = Vector2.ONE * WorldFx.GAIN_ICON
		_coin.position = COIN_AT
		_coin.z_index = 10
		Lights.unshade(_coin)
		enemy.add_child(_coin)
		enemy.run_off()
		state = "run"
		left = float(trick["runs"])


## What a blow of `damage` from `from` does to it: a crab's raised shell
## turns most of one from the front.
func takes(damage: int, from: Vector2) -> int:
	if kind == "shell" and state == "up":
		return Tricks.shelled(damage, _front, from - enemy.global_position, trick)
	return damage


## A blow landed and it still stands: a ghost struck twice in a moment
## shimmers, the tell that it is about to fade; a mending troll's wounds
## stop closing; a loud one goes quiet, its pack's rally over; a reloading
## gunner's charge is spoilt (the answers).
func hurt() -> void:
	if kind in ["regrow", "rally", "volley"]:
		_struck_last = GameClock.played()
		if state in ["mend", "roar", "loud", "reload"]:
			if kind == "rally":
				world.foes.showed(enemy, "hushed")
				_quiet()
			else:
				_settle()
			world.fx.float_text(Text.t("Interrupted!"), enemy.global_position + Vector2(0, minf(-26.0, enemy.drawing.bar_at)), Color(0.75, 0.9, 1.0), true, enemy)
		return
	if kind != "fade" or state != "":
		return
	_struck.append(GameClock.played())
	if _struck.size() > int(trick["hits"]):
		_struck.pop_front()
	if not Tricks.fades(_struck, _faded_at, trick):
		return
	state = "shimmer"
	left = float(trick["tell"])
	enemy.drop_tell()
	enemy.begin_cast()
	_from = enemy.global_position
	world.foes.showed(enemy, "fade")
	Sound.play("dodge")
	_pose = enemy.sprite.create_tween().set_loops(2)
	_pose.tween_property(enemy.sprite, "modulate", Color(1.5, 1.7, 2.0, 1.0), left / 4.0)
	_pose.tween_property(enemy.sprite, "modulate", Color(1.0, 1.0, 1.0, 0.5), left / 4.0)


## Whether its fall is no death yet: a skeleton falls to a pile of bones,
## once, its XP and gold kept for when it is truly done. A kind with a
## `reach` (the golem) only as the last of its pack still at the hero: each
## pile took a swing while the rest bit (PIX-646).
func falls() -> bool:
	if kind != "rise" or risen or state == "pile":
		return false
	if trick.has("reach") and not _pack().is_empty():
		return false
	state = "pile"
	left = float(trick["seconds"])
	enemy.fall_to_pile()
	_lay_pile()
	world.foes.showed(enemy, "pile")
	Sound.play(Sound.of_family("kill", String(enemy.fighter["id"])))
	Sound.play(Sound.voice_for(String(enemy.fighter["id"]), "death"))
	world.fx.dust(enemy.global_position)
	return true


## It is truly done, before the world pays out: a slime bursts into its
## small ones, a goblin gives back what it took and half again (in its
## gold, so it floats up "+N gold" as any kill's), a struck pile scatters.
func died() -> void:
	match kind:
		"split":
			world.foes.showed(enemy, "split")
			var count := int(trick["count"])
			# Side by side across the way to the hero, never toward them: of two
			# left and right of a slime beside the hero, one came out inside
			# them (PIX-497).
			var hero: Vector2 = world.player.global_position
			var across := (enemy.global_position - hero).orthogonal().normalized() if enemy.global_position != hero else Vector2.RIGHT
			for i in count:
				var at := enemy.global_position + across * (i - (count - 1) / 2.0) * 14.0
				if not world.map.is_walkable(Packs.cell_of(at)):
					at = enemy.global_position
				var half: Node = world.foes.spawn_of(enemy, Tricks.small(enemy.fighter, trick), at)
				# The blow that burst it doesn't sweep them up as they come out.
				half.burst_out(BURST_SECONDS)
				# They come at the hero after the "!" and the hop, as any foe
				# (one far below them runs on its own).
				if not enemy.flees_from(half.fighter, GameState.hero.level, half.held_to_fight()):
					half.notice()
		"snatch":
			if carried > 0:
				enemy.add_gold(Tricks.given_back(carried, trick))
				_coin.visible = false
		"rise":
			if state == "pile":
				world.fx.dust(enemy.global_position)
				_pile.create_tween().tween_property(_pile, "modulate:a", 0.0, 0.3)
		# Slain mid-crouch or mid-guard: no eyes over its fall, no stretch.
		"hitrun":
			_end_dart()
		"shell":
			if _pose != null:
				_pose.kill()
			enemy.sprite.scale = enemy.rest_scale
		# Felled mid-move (a burn's last tick aloft or under the ground): no
		# mark left to strike, the sprite back on its feet to fall.
		"charge", "swoop", "regrow", "burrow", "volley":
			Telegraph.cancel(_mark)
			_let_go()
			_drop_mark()
			_rest_pose()
			world.foes.end_turn(enemy, EliteBrain.BREATHER)
		# Its fall silences it: the pack's rally goes with it.
		"rally":
			_quiet()


## A stun breaks what it was telling: a wolf's crouch, a crab's claws. True
## if there was anything to break.
func interrupt() -> bool:
	if kind == "hitrun" and state != "":
		var told := state == "crouch"
		_end_dart()
		return told
	if kind == "shell" and state != "":
		_lower()
		return true
	# A charge's stamp before it runs, a digger digging in (aloft or under
	# the ground, a swoop or a burrow is out of reach), a gunner reloading
	# or taking aim down its lane.
	if state in ["stamp", "dig", "reload", "volley"]:
		Telegraph.cancel(_mark)
		_settle()
		return true
	# A roar: the pack never rallies.
	if state == "roar":
		_quiet()
		return true
	# Winded, landed or spent, nothing is told, but the trick is over now:
	# left to its timer, it ended the cast again later, an elite's own move
	# with it.
	if state in ["winded", "landed", "spent"]:
		_settle()
	return false


## The wolf: out on its circle until its turn, then a crouch (the tell), the
## dart in, the bite (told as any bite), a moment there and out again fast.
func _hit_and_run(delta: float) -> void:
	if enemy.state != EnemyState.CHASE or enemy.ailments.is_stunned():
		_end_dart()
		return
	var hero: Vector2 = enemy.target().global_position
	var apart := enemy.global_position.distance_to(hero)
	var circle := float(trick["circle"]) * TILE
	left -= delta
	match state:
		"":
			ready_in -= delta
			if ready_in <= 0.0 and Tricks.in_dart(enemy.global_position, hero, trick) and world.foes.take_turn(enemy):
				state = "crouch"
				left = float(trick["crouch"])
				world.foes.showed(enemy, "dart")
				Sound.play(Sound.of_family("foe_noticed", String(enemy.fighter["id"])))
				_pose = enemy.sprite.create_tween()
				_pose.tween_property(enemy.sprite, "scale", enemy.rest_scale * Vector2(1.15, 0.85), left * 0.7)
				_pose.tween_property(enemy.sprite, "scale", enemy.rest_scale, left * 0.3)
				_shine()
		"crouch":
			_shine()
			if left <= 0.0:
				_eyes.visible = false
				state = "in"
				left = float(trick["seconds"])
				_dash(true)
		"in":
			# A dart that never got its bite (the hero rolled away) is given up.
			if left <= 0.0 and enemy.tell_left < 0.0:
				_end_dart()
		"back":
			if left <= 0.0:
				state = "away"
				left = AWAY_SECONDS
				_dash(true)
		"away":
			if left <= 0.0 or apart >= circle - BACK_OUT:
				_end_dart()


## Dashing, a wolf runs `dash` times as fast (its pace, as a swift depth's).
func _dash(on: bool) -> void:
	if on == _dashing:
		return
	_dashing = on
	enemy.quicken(float(trick["dash"]) if on else 1.0 / float(trick["dash"]))


## A crouching wolf's eyes shine (the tell, by night as by day): the eyes
## of the frame it shows, drawn again over it and never darkened.
func _shine() -> void:
	var sprite: AnimatedSprite2D = enemy.sprite
	if _eyes == null:
		_eyes = Sprite2D.new()
		_eyes.material = Lights.unshaded()
		_eyes.modulate = EYE_SHINE
		sprite.add_child(_eyes)
	_eyes.texture = eyes_of(sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame))
	_eyes.flip_h = sprite.flip_h
	_eyes.visible = true


## The eyes alone of a wolf's frame `drawn` (its sheet's EYE pixels, in
## white), kept by frame; a frame showing none (its back) gives an empty one.
static func eyes_of(drawn: Texture2D) -> ImageTexture:
	if not _eye_masks.has(drawn):
		var frame := drawn.get_image()
		frame.decompress()
		frame.convert(Image.FORMAT_RGBA8)
		var eyes := Image.create(frame.get_width(), frame.get_height(), false, Image.FORMAT_RGBA8)
		for y in frame.get_height():
			for x in frame.get_width():
				if frame.get_pixel(x, y).is_equal_approx(EYE):
					eyes.set_pixel(x, y, Color.WHITE)
		_eye_masks[drawn] = ImageTexture.create_from_image(eyes)
	return _eye_masks[drawn]


func _end_dart() -> void:
	if state == "":
		return
	if _eyes != null:
		_eyes.visible = false
	_dash(false)
	if _pose != null and _pose.is_running():
		_pose.kill()
		enemy.sprite.scale = enemy.rest_scale
	state = ""
	ready_in = float(trick["every"])
	world.foes.end_turn(enemy, float(trick["gap"]))


## The goblin runs with the gold a while, then turns back to fight for it
## (struck, cornered or calmed first, it is the enemy's to say).
func _run_with_gold(delta: float) -> void:
	if state != "run":
		return
	left -= delta
	if enemy.state != EnemyState.FLEE:
		state = ""
	elif left <= 0.0:
		state = ""
		enemy.turn_back()


## The pile rattles, harder as it is about to stand (the tell: strike it
## now), then rises with a share of its health.
func _rattle(delta: float) -> void:
	if state != "pile":
		return
	left -= delta
	var near := 1.0 - clampf(left / float(trick["seconds"]), 0.0, 1.0)
	if near > 0.4:
		if not _rattled:
			_rattled = true
			Sound.play(Sound.voice_for(String(enemy.fighter["id"]), "hurt"))
		var beat := int(left * lerpf(8.0, 20.0, near)) % 2
		_pile.modulate = Color.WHITE.lerp(Color(1.5, 1.6, 1.2), near * beat)
		if not GameState.settings.reduce_motion:
			_pile.position.x = _pile_at.x + (1.0 if beat == 0 else -1.0)
	if left > 0.0:
		return
	state = ""
	risen = true
	_pile.queue_free()
	enemy.rise(Tricks.risen(int(enemy.fighter["maxHp"]), trick))
	world.foes.showed(enemy, "rose")
	Sound.play(Sound.of_family("foe_noticed", String(enemy.fighter["id"])))
	world.fx.dust(enemy.global_position)
	var rest: Vector2 = enemy.rest_at
	var hop: Tween = enemy.sprite.create_tween()
	hop.tween_property(enemy.sprite, "position:y", rest.y - 5, 0.15).set_ease(Tween.EASE_OUT)
	hop.tween_property(enemy.sprite, "position:y", rest.y, 0.2).set_ease(Tween.EASE_IN)


## The bones where it fell, made of its own pixels (pile_image), on the
## ground its feet stood on.
func _lay_pile() -> void:
	var frames: SpriteFrames = enemy.sprite.sprite_frames
	var frame := frames.get_frame_texture(PunyArt.pick(frames, "idle", "down"), 0)
	var drawn := frame.get_image()
	var image := pile_image(drawn)
	var size: Vector2 = enemy.rest_scale
	_pile = Sprite2D.new()
	_pile.texture = ImageTexture.create_from_image(image)
	_pile.centered = false
	_pile.scale = size
	var ground: float = enemy.rest_at.y + (drawn.get_used_rect().end.y - drawn.get_height() / 2.0) * size.y
	_pile_at = Vector2(-roundf(image.get_width() * size.x / 2.0), ground - image.get_height() * size.y)
	_pile.position = _pile_at
	enemy.add_child(_pile)


## A fallen figure's bones, from its standing frame `drawn`: its head and
## shoulders set on the ground at the left, the rest of it, every other row,
## heaped behind at the right - its own pixels, whatever sheet it wears.
static func pile_image(drawn: Image) -> Image:
	var frame := drawn.duplicate() as Image
	frame.decompress()
	frame.convert(Image.FORMAT_RGBA8)
	var used := frame.get_used_rect()
	var head := used.size.y / 2 + 1
	var out := Image.create(used.size.x + 6, head, false, Image.FORMAT_RGBA8)
	var row := head - 1
	for y in range(used.end.y - 1, used.position.y + head - 1, -2):
		out.blit_rect(frame, Rect2i(used.position.x, y, used.size.x, 1), Vector2i(6, row))
		row -= 1
	out.blend_rect(frame, Rect2i(used.position.x, used.position.y, used.size.x, head), Vector2i.ZERO)
	return out


## The ghost shimmers, goes see-through - no blow finds it, nothing meets
## it - and comes back beside the hero, where its bite is told as any.
func _fade(delta: float) -> void:
	if state == "":
		return
	left -= delta
	if state == "shimmer":
		if left > 0.0:
			return
		state = "gone"
		left = float(trick["seconds"])
		enemy.vanish()
		enemy.sprite.modulate = Color.WHITE
	# Whatever else moved it on (a stun wearing off), it bides until it is back.
	enemy.begin_cast()
	enemy.modulate.a = FADED
	if left > 0.0:
		return
	var hero: Vector2 = enemy.target().global_position
	for spot in Tricks.beside(hero, _from, enemy.edge + 3.0):
		if world.map.is_walkable(Packs.cell_of(spot)) and Packs.walks_straight(world.map, hero, spot):
			enemy.global_position = spot
			enemy.reset_physics_interpolation()
			break
	state = ""
	enemy.appear()
	enemy.modulate.a = 1.0
	enemy.end_cast()
	_faded_at = GameClock.played()
	_struck.clear()
	Sound.play("whiff")
	world.fx.appear(enemy)


## The crab lifts its claws (the tell, on its sprite: reared up, its shell
## shining cold), holds them a while facing where the hero stood, and lowers
## them: the guard comes and goes, and its side and back are open all along.
func _shell(delta: float) -> void:
	if state == "":
		if enemy.state != EnemyState.CHASE or enemy.ailments.is_stunned():
			return
		ready_in -= delta
		var to_hero: Vector2 = enemy.target().global_position - enemy.global_position
		if ready_in > 0.0 or enemy.tell_left >= 0.0 or to_hero.length() > float(trick["range"]) * TILE:
			return
		state = "raise"
		left = float(trick["tell"])
		_front = to_hero.normalized()
		enemy.begin_cast()
		enemy.face(to_hero)
		world.foes.showed(enemy, "shell")
		Sound.play("guard_raise")
		# Its claws at their highest: the walk's second frame, held.
		var sprite: AnimatedSprite2D = enemy.sprite
		enemy.gait.halt()
		sprite.play(PunyArt.pick(sprite.sprite_frames, "walk", enemy.facing))
		sprite.pause()
		sprite.frame = mini(1, sprite.sprite_frames.get_frame_count(sprite.animation) - 1)
		# Thrown up in the tell's first half and held: as long a tell, read
		# from its first frames.
		_pose = sprite.create_tween().set_parallel()
		_pose.tween_property(sprite, "position", enemy.rest_at + Vector2(0, -SHELL_LIFT), left * 0.5).set_ease(Tween.EASE_OUT)
		_pose.tween_property(sprite, "modulate", SHELL_TINT, left * 0.5)
		_pose.tween_property(sprite, "scale", enemy.rest_scale * SHELL_THROWN, left * 0.5).set_ease(Tween.EASE_OUT)
		_pose.chain().tween_property(sprite, "scale", enemy.rest_scale * SHELL_HELD, left * 0.5)
		_glint()
		return
	left -= delta
	if left > 0.0:
		return
	if state == "raise":
		state = "up"
		left = float(trick["seconds"])
	else:
		_lower()


## A glint off the claws as they rise: a small star over the crab's top
## opening and going out within the tell, bright at night too.
func _glint() -> void:
	var star := Sprite2D.new()
	star.texture = star_texture()
	star.material = Lights.unshaded()
	star.position = Vector2(0, EnemyDrawing.crown_of(enemy.sprite.sprite_frames, enemy.rest_at, enemy.rest_scale.x) - SHELL_LIFT)
	star.z_index = 10
	star.scale = Vector2.ONE * 0.4
	enemy.add_child(star)
	var flash := star.create_tween()
	flash.tween_property(star, "scale", Vector2.ONE * 1.4, left * 0.5).set_ease(Tween.EASE_OUT)
	flash.tween_property(star, "modulate:a", 0.0, left * 0.5)
	flash.tween_callback(star.queue_free)


## The glint's star: a cross GLINT_SIZE pixels across, white.
static func star_texture() -> ImageTexture:
	if _star == null:
		var image := Image.create(GLINT_SIZE, GLINT_SIZE, false, Image.FORMAT_RGBA8)
		for i in GLINT_SIZE:
			image.set_pixel(i, GLINT_SIZE / 2, Color.WHITE)
			image.set_pixel(GLINT_SIZE / 2, i, Color.WHITE)
		_star = ImageTexture.create_from_image(image)
	return _star


func _lower() -> void:
	state = ""
	ready_in = float(trick["every"])
	if _pose != null:
		_pose.kill()
	_pose = enemy.sprite.create_tween().set_parallel()
	_pose.tween_property(enemy.sprite, "position", enemy.rest_at, 0.12)
	_pose.tween_property(enemy.sprite, "scale", enemy.rest_scale, 0.12)
	_pose.tween_property(enemy.sprite, "modulate", Color.WHITE, 0.12)
	enemy.end_cast()
	enemy.play("idle")


## Whether a move of its trick (a charge, a swoop) may start now: hunting
## and not dazed, no bite or shot told, its breath since the last over, the
## hero within its `range` (in cells, reached as an elite's move is), never
## from a waiting place in the ring (Packs.ring: the one pressing in has the
## pack's bites, and its trick is one of them; Foes.ring_place, never its
## spot, which a pocket squeezes nearer in: PIX-691) and its pack's turn its own
## (Foes.take_turn, as wolves take theirs). Without either, a pack's waiting
## foes charged and swooped besides the bites, and a hero who stood fell to
## them.
func _may_start(delta: float) -> bool:
	if enemy.state != EnemyState.CHASE or enemy.ailments.is_stunned():
		return false
	ready_in -= delta
	if ready_in > 0.0 or enemy.tell_left >= 0.0 or enemy.aim_left >= 0.0:
		return false
	var hero: Vector2 = enemy.target().global_position
	var place: Vector2 = world.foes.ring_place(enemy)
	var ring: Dictionary = Packs.rules()["ring"]
	if place != Vector2.INF and place.distance_to(hero) > (float(ring["near"]) + float(ring["far"])) / 2.0:
		return false
	return EliteBrain.in_reach(trick, enemy.global_position, hero, enemy.past(hero - enemy.global_position)) and world.foes.take_turn(enemy)


## Its bite's damage times the trick's `power`, on whoever still
## stands in `shape` (a roll's grace and a ward are the hero's to say).
func _strike(shape: PackedVector2Array) -> void:
	for who in Fought.caught(world, Fought.inside(shape)):
		Fought.hurt(world, who, enemy.fighter, float(trick["power"]), enemy.global_position, enemy.fighter.get("inflicts"))


## The yeti stamps (the tell: a band marked down the way it will run, its
## roar, and with motion a squash onto its feet at each stamp), then rushes
## the band's length: a hero still in it is struck, one who stepped aside
## or rolled is not, and it stands winded a moment after (the hero's turn).
func _charge(delta: float) -> void:
	if state == "":
		if not _may_start(delta):
			return
		var at := enemy.global_position
		var hero: Vector2 = enemy.target().global_position
		state = "stamp"
		enemy.begin_cast()
		enemy.face(hero - at)
		world.foes.showed(enemy, "charge")
		Sound.play(Sound.voice_for(String(enemy.fighter["id"]), "attack", "foe_bite"))
		world.fx.dust(at)
		var tell := float(trick["tell"])
		_mark = Telegraph.mark(world, Telegraph.band(at, hero, Tricks.rush_length(world.map, at, hero, trick), float(trick["width"]) * TILE), tell, _rush)
		if not GameState.settings.reduce_motion:
			_pose = enemy.sprite.create_tween().set_loops(2)
			_pose.tween_property(enemy.sprite, "scale", enemy.rest_scale * STAMP, tell * 0.15).set_ease(Tween.EASE_OUT)
			_pose.tween_property(enemy.sprite, "scale", enemy.rest_scale, tell * 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		return
	if state != "winded":
		return
	left -= delta
	if left <= 0.0:
		_settle()


## The band struck: it runs to its far end, fast, biting whoever is in it.
func _rush(shape: PackedVector2Array) -> void:
	if enemy.dying or state != "stamp":
		return
	state = "winded"
	left = float(trick["rush"]) + float(trick["winded"])
	_rest_pose()
	var run := enemy.create_tween()
	run.tween_property(enemy, "global_position", (shape[1] + shape[2]) / 2.0, float(trick["rush"])).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	world.camera_rig.shake(2.5, 0.15)
	Sound.play("rumble")
	_strike(shape)


## The wyvern lifts off (no blow reaches it up there: its sprite risen, its
## shadow left on the ground), a ring is marked where the hero stands and its
## shadow glides over to it; it drops at the tell's end, biting whoever is
## still in the ring, and stays down a moment after (the hero's turn).
func _swoop(delta: float) -> void:
	match state:
		"":
			if not _may_start(delta):
				return
			state = "lift"
			left = float(trick["lift"])
			enemy.begin_cast()
			enemy.vanish()
			world.foes.showed(enemy, "swoop")
			Sound.play("dodge")
			world.fx.dust(enemy.global_position)
			var high: Vector2 = enemy.rest_at + Vector2(0, -ALOFT)
			# Its bars and tag fly with it (or they lie across it up there).
			if GameState.settings.reduce_motion:
				enemy.sprite.position = high
				enemy.drawing.lift(ALOFT)
			else:
				_pose = enemy.sprite.create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				_pose.tween_property(enemy.sprite, "position", high, left)
				_pose.tween_method(enemy.drawing.lift, 0.0, ALOFT, left)
		"lift":
			left -= delta
			if left > 0.0:
				return
			state = "aloft"
			left = float(trick["tell"])
			var hero: Vector2 = enemy.target().global_position
			_took_off = enemy.global_position
			# Where it stops off the ring's middle, as a leap lands (EliteBrain);
			# where it couldn't stand or can't see, where it took off.
			_land = hero + (_took_off - hero).limit_length(enemy.stop(hero - _took_off))
			if not world.map.is_walkable(Packs.cell_of(_land)) or not Packs.can_see(world.map, Packs.cell_of(_took_off), Packs.cell_of(_land)):
				_land = _took_off
			_mark = Telegraph.mark(world, Telegraph.circle(hero, float(trick["radius"]) * TILE), left, _drop_on)
		"aloft":
			left -= delta
			enemy.global_position = _took_off.lerp(_land, clampf(1.0 - left / float(trick["tell"]), 0.0, 1.0))
		"landed":
			left -= delta
			if left <= 0.0:
				_settle()


## The ring struck: down on it, with dust and a thud.
func _drop_on(shape: PackedVector2Array) -> void:
	if enemy.dying or state != "aloft":
		return
	state = "landed"
	left = float(trick["landed"])
	enemy.global_position = _land
	_rest_pose()
	world.fx.dust(_land)
	world.camera_rig.shake(2.5, 0.15)
	Sound.play(Sound.voice_for(String(enemy.fighter["id"]), "attack", "foe_bite"))
	_strike(shape)


## The troll, hurt and left alone a moment, stands and mends (the tell: a
## pale glow and a ring under it, pulsing unless motion is reduced, and its
## wounds closing in green numbers): a blow stops it (hurt), and nothing
## closes while it burns or is poisoned.
func _regrow(delta: float) -> void:
	if state == "":
		ready_in -= delta
		if enemy.state != EnemyState.CHASE or enemy.ailments.is_stunned() or enemy.tell_left >= 0.0:
			return
		if not Tricks.mends(int(enemy.fighter["hp"]), int(enemy.fighter["maxHp"]), GameClock.played() - _struck_last, ready_in, enemy.ailments.wearing() != "", trick):
			return
		state = "mend"
		left = float(trick["seconds"])
		_tick_left = MEND_TICK
		enemy.begin_cast()
		world.foes.showed(enemy, "mend")
		Sound.play("cast_nature")
		_ring()
		if GameState.settings.reduce_motion:
			enemy.sprite.modulate = MEND_TINT
		else:
			_pose = enemy.sprite.create_tween().set_loops(ceili(left / MEND_TICK))
			_pose.tween_property(enemy.sprite, "modulate", MEND_TINT, MEND_TICK / 2.0)
			_pose.tween_property(enemy.sprite, "modulate", Color.WHITE, MEND_TICK / 2.0)
			# The ring spreads out from its feet at each tick.
			var spread := _aura.create_tween().set_loops()
			spread.tween_property(_aura, "scale", Vector2.ONE, MEND_TICK).from(Vector2.ONE * 0.6).set_ease(Tween.EASE_OUT)
		return
	if state != "mend":
		return
	if enemy.ailments.wearing() != "":
		_settle()
		return
	left -= delta
	_tick_left -= delta
	if _tick_left <= 0.0:
		_tick_left += MEND_TICK
		var whole := int(enemy.fighter["maxHp"])
		var back := mini(Tricks.mended(whole, MEND_TICK, trick), whole - int(enemy.fighter["hp"]))
		if back > 0:
			enemy.fighter["hp"] = int(enemy.fighter["hp"]) + back
			enemy.drawing.show_health(true)
			world.fx.float_number(back, enemy.global_position + Vector2(0, -18), MEND_FLOAT, false, enemy)
	if left <= 0.0:
		_settle()


## The ring on the ground under a mending troll, round its feet and never
## darkened. Under clear warnings it wears a dark outline and a "+" at each
## side, as a mark wears its stripes: read by shape, not by its colour.
func _ring() -> void:
	_aura = Node2D.new()
	_aura.show_behind_parent = true
	var reach: float = enemy.edge + 6.0
	var oval := Telegraph.circle(Vector2.ZERO, reach)
	for i in oval.size():
		oval[i].y *= 0.5
	var clear := GameState.settings.clear_warnings
	for width: float in [5.0, 2.0] if clear else [2.0]:
		var drawn := Line2D.new()
		drawn.points = oval
		drawn.closed = true
		drawn.width = width
		drawn.default_color = UiStyle.NIGHT if width > 2.0 else MEND_RING
		Lights.unshade(drawn)
		_aura.add_child(drawn)
	if clear:
		for side: float in [-1.0, 1.0]:
			var plus := Sprite2D.new()
			plus.texture = plus_texture()
			plus.position = Vector2(side * reach, 0)
			Lights.unshade(plus)
			_aura.add_child(plus)
	enemy.add_child(_aura)


## The mend's "+": a white cross on a dark one, a pixel wider all round.
static func plus_texture() -> ImageTexture:
	if _plus == null:
		var image := Image.create(9, 9, false, Image.FORMAT_RGBA8)
		image.fill_rect(Rect2i(0, 2, 9, 5), UiStyle.NIGHT)
		image.fill_rect(Rect2i(2, 0, 5, 9), UiStyle.NIGHT)
		image.fill_rect(Rect2i(1, 3, 7, 3), Color.WHITE)
		image.fill_rect(Rect2i(3, 1, 3, 7), Color.WHITE)
		_plus = ImageTexture.create_from_image(image)
	return _plus


## The orc at the back of its pack roars (the tell: its war cry, Shade's
## flexing arm over its head, and with motion it rears up twice), then its
## pack hits `power` times as hard (`fighter["rallied"]`, which
## Bestiary.monster_attack_damage reads) until the hero strikes the loud one
## (hurt), `seconds` pass, it falls or it leaves the fight.
func _rally(delta: float) -> void:
	match state:
		"":
			if not _may_rally(delta):
				return
			state = "roar"
			left = float(trick["tell"])
			enemy.begin_cast()
			enemy.face(enemy.target().global_position - enemy.global_position)
			world.foes.showed(enemy, "rally")
			Sound.play(Sound.of_family("foe_noticed", String(enemy.fighter["id"])))
			_flex_mark(flex_frames(), FLEX_HELD)
			if not GameState.settings.reduce_motion:
				_pose = enemy.sprite.create_tween().set_loops(2)
				_pose.tween_property(enemy.sprite, "scale", enemy.rest_scale * ROAR, left * 0.2).set_ease(Tween.EASE_OUT)
				_pose.tween_property(enemy.sprite, "scale", enemy.rest_scale, left * 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			# Its pack stops to hear it out, a bite or a shot told let go: the
			# hero's moment to reach the loud one before the rally lands, and
			# the bites the roar costs are what the rally gives back.
			# A loud bowman's own arrows no harder: it rallies the blades.
			if enemy.shot.is_empty():
				_rallied.append(enemy.get_instance_id())
			for mate in _pack():
				_rallied.append(mate.get_instance_id())
				if mate.state == EnemyState.CHASE:
					mate.drop_tell()
					mate.begin_cast()
					_held.append(mate.get_instance_id())
		"roar":
			left -= delta
			if left > 0.0:
				return
			state = "loud"
			left = float(trick["seconds"])
			_rest_pose()
			enemy.end_cast()
			world.foes.end_turn(enemy, EliteBrain.BREATHER)
			_let_go()
			Sound.play("cast_buff")
			for id in _rallied:
				var mate := instance_from_id(id) as Enemy
				if mate != null and not mate.dying:
					mate.fighter["rallied"] = float(trick["power"])
		"loud":
			left -= delta
			if left <= 0.0 or not EnemyState.fighting(enemy.state):
				_quiet()


## Whether one may roar now: hunting and not dazed, nothing told, its breath
## over, a pack round it to rally and none of it rallied already (one loud
## one at a time), on its pack's turn - and never the one pressing in, whom
## the hero's blade is on already: one waiting its turn in the ring roars.
## An elite cleaver holds a ring place at `near` (PIX-669), so it never
## roars: it always presses.
func _may_rally(delta: float) -> bool:
	if enemy.state != EnemyState.CHASE or enemy.ailments.is_stunned():
		return false
	ready_in -= delta
	if ready_in > 0.0 or enemy.tell_left >= 0.0 or enemy.aim_left >= 0.0:
		return false
	var mates := _pack()
	if mates.is_empty() or mates.any(func(mate: Enemy) -> bool: return mate.fighter.has("rallied")):
		return false
	var hero: Vector2 = world.player.global_position
	var place: Vector2 = world.foes.ring_place(enemy)
	var ring: Dictionary = Packs.rules()["ring"]
	if place != Vector2.INF and place.distance_to(hero) < (float(ring["near"]) + float(ring["far"])) / 2.0:
		return false
	return world.foes.take_turn(enemy)


## The others hunting the hero within `reach` cells of it (as far as its
## roar carries), never a boss or a named monster, nor a shooter (a pack of
## bowmen shooting harder felled a hero who stood sooner than before): the
## pack it rallies, or that a golem falls for good beside (falls). With
## `shooters`, the shooters alone: the guns that hold their fire for a
## gunner's volley.
func _pack(shooters := false) -> Array[Enemy]:
	var mates: Array[Enemy] = []
	for mob in get_tree().get_nodes_in_group("mobs"):
		var mate := mob as Enemy
		if mate != null and mate != enemy and mate.hunting and not mate.dying and EnemyState.fighting(mate.state) and not mate.boss_like \
				and mate.shot.is_empty() != shooters and mate.global_position.distance_to(enemy.global_position) <= float(trick["reach"]) * TILE:
			mates.append(mate)
	return mates


## Its pack on with the fight after the roar: those it held, unless a stun
## since has set one on to a move of its own.
func _let_go() -> void:
	for id in _held:
		var mate := instance_from_id(id) as Enemy
		if mate != null and (mate.trick == null or mate.trick.state == "") and not (mate.brain is EliteBrain and (mate.brain as EliteBrain).telling != ""):
			mate.end_cast()
	_held.clear()


## The rally over, or never begun: its pack hits as before, its mark gone,
## the next a while off.
func _quiet() -> void:
	_let_go()
	for id in _rallied:
		var mate := instance_from_id(id) as Enemy
		if mate != null:
			mate.fighter.erase("rallied")
	_rallied.clear()
	_drop_mark()
	if state == "roar":
		_settle()
	state = ""
	ready_in = float(trick["every"])


## On the loud one's head while its rally lasts (its level tag waits, as
## under the "!": EnemyDrawing.trick_mark): Shade's arm flexing (`frames`),
## on one frame (`held`) with motion reduced, bright at night; a reloading
## gunner's clock the same way. A cell higher, over the tag's place, it
## stood beside the head of a hero in the cell above and read as theirs;
## in the "!"'s place still (PIX-648), the loud one two rows under the hero
## as the ring has it, the arm stood at the hero's side, and nothing marked
## the orc.
func _flex_mark(frames: SpriteFrames, held: int) -> void:
	_flex = AnimatedSprite2D.new()
	_flex.sprite_frames = frames
	_flex.centered = false
	_flex.z_index = 10
	Lights.unshade(_flex)
	if GameState.settings.reduce_motion:
		_flex.frame = held
	else:
		_flex.play()
	enemy.add_child(_flex)
	enemy.drawing.trick_mark = _flex
	_seat_mark()


## The mark's ink on the head as it faces now (PIX-268: a head isn't always
## over its middle), its foot on it (EnemyDrawing.head_foot): Shade's strips
## leave rows clear under their ink. Never on the hero (PIX-515: over their
## shoulder it hid them): beside the head while they stand there, still
## read (EnemyDrawing.clear_of_hero, PIX-667), faded with no side clear.
func _seat_mark() -> void:
	var ink := Rect2(Ink.used(_flex.sprite_frames.get_frame_texture(_flex.animation, 0)))
	var frames := enemy.sprite.sprite_frames
	var head := Ink.head(frames, Ink.rest_pose(frames, enemy.sprite.animation), enemy.rest_at, enemy.rest_scale)
	_flex.position = Vector2(Ink.centred(ink, head.get_center().x), enemy.drawing.head_foot() - ink.end.y)
	var by := enemy.drawing.clear_of_hero(Rect2(enemy.global_position + _flex.position + ink.position, ink.size), head, world.player.global_position)
	_flex.self_modulate.a = 1.0 if by.is_finite() else 0.0
	if by.is_finite():
		_flex.position += by


## The mark over its head gone, its level tag back in its place.
func _drop_mark() -> void:
	if _flex != null:
		_flex.queue_free()
		_flex = null
		enemy.drawing.trick_mark = null


## The flex alone of Shade's muscle-up strip: its first FLEX_FRAMES, looping.
static func flex_frames() -> SpriteFrames:
	if _flexing == null:
		_flexing = _strip(FLEX, FLEX_FRAMES)
	return _flexing


## Shade's clock, the whole of the haste strip, looping.
static func clock_frames() -> SpriteFrames:
	if _clocking == null:
		_clocking = _strip(CLOCK, ItemIcons.effect(CLOCK).get_frame_count("default"))
	return _clocking


## The first `count` frames of the effect strip `name`, looping at 10 a
## second, apart from the strip's own cached frames (another may play it).
static func _strip(name: String, count: int) -> SpriteFrames:
	var whole := ItemIcons.effect(name)
	var out := SpriteFrames.new()
	out.set_animation_speed("default", 10.0)
	for i in count:
		out.add_frame("default", whole.get_frame_texture("default", i))
	return out


## The goblin digger digs in (the tell: squashed into the ground with dust
## and a pick's knock), then under the ground - no blow reaches it - a ring
## is marked behind the hero, the far side from where it dug, and its mound
## runs there; at the mark's end it bursts up, biting whoever is still in
## the ring, and stands a moment (the hero's turn, once they turn round).
func _burrow(delta: float) -> void:
	match state:
		"":
			if not _may_start(delta):
				return
			state = "dig"
			left = float(trick["dig"])
			enemy.begin_cast()
			enemy.face(enemy.target().global_position - enemy.global_position)
			world.foes.showed(enemy, "burrow")
			Sound.play("mine")
			world.fx.dust(enemy.global_position)
			if not GameState.settings.reduce_motion:
				_pose = enemy.sprite.create_tween().set_parallel().set_ease(Tween.EASE_IN)
				_pose.tween_property(enemy.sprite, "scale", enemy.rest_scale * DIG, left)
				_pose.tween_property(enemy.sprite, "position:y", enemy.rest_at.y + DIG_SINK, left)
		"dig":
			left -= delta
			if left > 0.0:
				return
			_go_under()
		"under":
			left -= delta
			# Whatever else moved it on (a stun wearing off), it bides down there.
			enemy.begin_cast()
			enemy.global_position = _took_off.lerp(_land, clampf(1.0 - left / float(trick["tell"]), 0.0, 1.0))
			_mound.global_position = enemy.global_position
			if not GameState.settings.reduce_motion:
				_mound.offset.y = MOUND_RISE - (1.0 if int(left * 12.0) % 2 == 0 else 0.0)
		"landed":
			left -= delta
			if left <= 0.0:
				_settle()


## Under the ground: its body and its bar gone, its mound in their place,
## out of every blow's reach; the ring marked where it will come up, behind
## the hero (Tricks.beside, as a ghost comes back), or where it dug with
## no open ground there.
func _go_under() -> void:
	state = "under"
	left = float(trick["tell"])
	_rest_pose()
	enemy.vanish()
	enemy.sprite.visible = false
	_bar_shown = enemy.drawing.health_bar.visible
	enemy.drawing.hide_health()
	_mound = Sprite2D.new()
	_mound.texture = ItemIcons.effect(MOUND).get_frame_texture("default", MOUND_FRAME)
	_mound.offset = Vector2(0, MOUND_RISE)
	Lights.unshade(_mound)
	# On the ground, under everyone (PIX-657: the digger's own child, it was
	# sorted by the digger's feet and drawn over the hero it ran under), and
	# gone with the digger however it goes.
	var hero: Vector2 = enemy.target().global_position
	_took_off = enemy.global_position
	_land = _took_off
	for spot in Tricks.beside(hero, _took_off, enemy.edge + 3.0):
		if world.map.is_walkable(Packs.cell_of(spot)) and Packs.walks_straight(world.map, hero, spot):
			_land = spot
			break
	_mark = Telegraph.mark(world, Telegraph.circle(_land, float(trick["radius"]) * TILE), left, _burst)
	# Laid after its ring, so the mound lies over the ring and still under the hero.
	Telegraph.under_actors(world, _mound)
	_mound.global_position = enemy.global_position
	enemy.tree_exiting.connect(_mound.queue_free)


## The ring struck: up out of the ground behind the hero, with rock and
## dust, biting whoever is still in it.
func _burst(shape: PackedVector2Array) -> void:
	if enemy.dying or state != "under":
		return
	state = "landed"
	left = float(trick["landed"])
	enemy.global_position = _land
	_rest_pose()
	enemy.face(enemy.target().global_position - _land)
	world.fx.dust(_land)
	world.fx.skills.play(MOUND, null, _land)
	world.camera_rig.shake(2.5, 0.15)
	Sound.play("impact_earth")
	_strike(shape)


## The smugglers' gunner (PIX-646) reloads where it stands (the tell: a
## clank, Shade's clock over its head, and with motion it tamps its charge
## twice), then a lane is marked
## from it down the way to the hero (Telegraph: clear warnings' stripes)
## while it takes aim, its gun levelled and glowing as its shot's tell; at
## the mark's end the volley strikes the whole lane, and it stands a moment
## with its gun spent (the hero's turn). Step out of the lane or roll, or
## close in and strike it while it reloads (hurt: "Interrupted!"). Never
## from within its bite, and never without sight of the hero. The guns of
## its pack within `reach` hold their fire until it fires (or is stopped).
func _volley(delta: float) -> void:
	match state:
		"":
			if not _may_start(delta):
				return
			var at := enemy.global_position
			var hero: Vector2 = enemy.target().global_position
			if not Packs.shot_clear(world.map, Packs.cell_of(at), Packs.cell_of(hero)):
				world.foes.end_turn(enemy, 0.0)
				return
			state = "reload"
			left = float(trick["reload"])
			enemy.begin_cast()
			enemy.face(hero - at)
			enemy.play("idle")
			world.foes.showed(enemy, "volley")
			Sound.play("equip")
			_flex_mark(clock_frames(), CLOCK_HELD)
			# Its pack's guns hold their fire for it, a shot told let go: their
			# balls came together and the hero's grace took most of them, so a
			# volley on its own beat made a pack deadlier.
			for mate in _pack(true):
				if mate.state == EnemyState.CHASE:
					mate.drop_tell()
					mate.begin_cast()
					_held.append(mate.get_instance_id())
			if GameState.settings.reduce_motion:
				enemy.sprite.scale = enemy.rest_scale * TAMP
			else:
				_pose = enemy.sprite.create_tween().set_loops(2)
				_pose.tween_property(enemy.sprite, "scale", enemy.rest_scale * TAMP, left * 0.2).set_ease(Tween.EASE_OUT)
				_pose.tween_property(enemy.sprite, "scale", enemy.rest_scale, left * 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		"reload":
			left -= delta
			if left <= 0.0:
				_take_aim()
		"spent":
			left -= delta
			if left <= 0.0:
				_settle()


## Its charge in, it marks its lane where the hero stands now (Tricks.
## rush_length: `past` cells beyond them, short of a wall) and aims down
## it: its shot drawn back and held (the sheet's gun levelled), glowing.
func _take_aim() -> void:
	state = "volley"
	_rest_pose()
	_drop_mark()
	var at := enemy.global_position
	var hero: Vector2 = enemy.target().global_position
	var tell := float(trick["tell"])
	enemy.face(hero - at)
	var sprite: AnimatedSprite2D = enemy.sprite
	enemy.play("windup")
	_pose = sprite.create_tween()
	_pose.tween_property(sprite, "modulate", AIM_GLOW, tell)
	_mark = Telegraph.mark(world, Telegraph.band(at, hero, Tricks.rush_length(world.map, at, hero, trick), float(trick["width"]) * TILE), tell, _fire)


## The lane struck: the volley down all of it, with Shade's smoke at the
## gun and a small shake, biting whoever still stands in it; its next shot
## a whole while off.
func _fire(shape: PackedVector2Array) -> void:
	if enemy.dying or state != "volley":
		return
	state = "spent"
	left = float(trick["winded"])
	_rest_pose()
	_let_go()
	enemy.play("attack")
	var along := ((shape[1] + shape[2]) / 2.0 - enemy.global_position).normalized()
	world.fx.skills.play("smoke", null, enemy.global_position + along * TILE * 0.5)
	world.camera_rig.shake(2.0, 0.12, along)
	Sound.play("volley")
	enemy.shot_left = float(enemy.shot.get("every", 0.0))
	_strike(shape)


## A move over: its pose let go, on with the chase, the next a breath away,
## its pack's next another breath.
func _settle() -> void:
	state = ""
	ready_in = float(trick["every"])
	_let_go()
	_drop_mark()
	_rest_pose()
	enemy.end_cast()
	world.foes.end_turn(enemy, EliteBrain.BREATHER)


## The sprite back on its feet, its own size and colour, and a swooping one
## within reach again, its bars and tag back over its head.
func _rest_pose() -> void:
	if _pose != null:
		_pose.kill()
	enemy.sprite.position = enemy.rest_at
	enemy.sprite.scale = enemy.rest_scale
	enemy.sprite.modulate = Color.WHITE
	if _aura != null:
		_aura.queue_free()
		_aura = null
	if kind == "swoop":
		enemy.drawing.lift(0.0)
		if enemy.faded:
			enemy.appear()
	# Up from under the ground: its body and its bar back, its mound gone.
	if _mound != null:
		_mound.queue_free()
		_mound = null
		enemy.sprite.visible = true
		enemy.drawing.show_health(_bar_shown)
		enemy.appear()
