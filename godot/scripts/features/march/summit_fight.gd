class_name SummitFight
extends March
## areas: story combat +summit*
## On the mountain's top (SummitView). He is tied to it by three chains, and the
## crown's people keep his eyes on them, each group in its turn, while the hero
## breaks what holds him. He doesn't fight, he is afraid: what he does about the
## hold the hero is at (_guards) is told on the floor first. It hurts and never
## finishes anybody: whoever is worn out is stood up again, and what is broken
## stays broken. With nothing left on him but the collar he lies down,
## and its five rivets come out one at a time, each once he is still.

const CAME: Array[Vector2] = [Vector2(328, 900), Vector2(328, 424)]
## Where each group stands round him, and how its people stand there.
const POSTS := {
	"guard": Vector2(142, 342), "recruits": Vector2(204, 354), "saltmere": Vector2(292, 404), "blackiron": Vector2(352, 404),
	"mirefen": Vector2(446, 384), "greyhold": Vector2(504, 362), "frostgate": Vector2(392, 200), "village": Vector2(322, 424),
}
const PLACES: Array[Vector2] = [Vector2(-7, 0), Vector2(8, 2), Vector2(-5, 13), Vector2(9, 15), Vector2(-19, 7), Vector2(21, 16)]
## The blows each hold takes.
const BLOWS := 18
const NEAR := 100.0
## Seconds: till what he does lands, till he can again, and for how long a group
## keeps his eyes: longer for each that came, and less as his chains go.
const TELLS_S := 1.15
const ROOM_S := 0.7
const EYES_S := 3.6
const EYES_MORE_S := 0.3
const EYES_LESS_S := 0.5
## What one of his frights takes, of a whole life: the same for anybody; and where
## whoever is worn out is stood up again, clear of everybody.
const TAKES := 0.14
const STOOD_UP := Vector2i(24, 21)
## The breath: so many strips of fire, one after another across the floor.
const STRIPS := 4
const SWEEP := 1.15
const SWEEP_S := 0.24
const FIRE_LONG := 108.0
const FIRE_WIDE := 36.0
const TAIL := Vector2(-64, 2)
const TAIL_WIDE := 64.0
const ROCKS: Array[Vector2] = [Vector2.ZERO, Vector2(-38, 12), Vector2(32, -20), Vector2(26, 28), Vector2(-26, -28)]
const ROCK_WIDE := 17.0
const ROCK_FALLS := 170.0
const ROCK_FALLS_S := 0.3
## The hour it is once so many of the chains are off, and at the last rivet.
const HOURS: Array[int] = [23 * 60 + 40, 24 * 60 + 50, 25 * 60 + 50, 26 * 60 + 40]
const LAST_HOUR := 27 * 60 + 2
## The neck: how near one kneels to it, and how long he shivers after each rivet.
const KNEELS := 38.0
const SHIVERS_S: Array[float] = [0.0, 3.2, 3.6, 4.0, 4.4]
const RIVETS := 5
const INKS := {
	"shields": Color("ffe2a0"), "water": Color("9fd0e8"), "nets": Color("d9c49a"), "chains": Color("a8adbd"),
	"smoke": Color("8f9a86"), "wall": Color("ffe2a0"), "snow": Color("f2f6ff"), "": Color("f0d28a"),
}
const FLUNG_S := 0.75

## Where the harness has it begin: "neck" has the three chains off already,
## "won" the collar too.
static var begins := ""
## "up" (they come over the brink), "chains", "calms", "neck", "won".
var stage := "up"
## The blows each hold still takes.
var left := {"throne": BLOWS, "winch": BLOWS, "ringstone": BLOWS}
var out := 0
var top: SummitView
var beast: SummitBeast
var _clock := 0.0
## Whose eyes he has next, and whether the next is his own move or theirs.
var _turn := 0
var _his := false
var _marks: Array[Polygon2D] = []
var _hot := {}
var _over := Node2D.new()
var _flung: Array[Dictionary] = []
var _said_him := false
var _shivers := 0.0


func _sets_out() -> void:
	top = SummitView.on(view)
	beast = top.beast
	column = Column.new(world, CAME, 430.0)
	add_child(column)
	_over.z_index = 30
	_over.material = Lights.unshaded()
	_over.draw.connect(_draw_over)
	add_child(_over)
	if begins != "":
		_past_the_chains()
		return
	world.messages.log_here(Ascent.words()["summit"], true)


func _past_the_chains() -> void:
	_take_posts()
	for hold: String in left.keys():
		left.erase(hold)
		top.works[hold].texture = WorldArt.texture(SummitView.ART, hold + "_off")
		beast.lets_go.call_deferred(hold)
	GameState.world.steps = Ascent.at_minute(HOURS[3], GameState.world.steps)
	stage = "neck"
	beast.plays("death", "right", 4.0)
	if begins == "won":
		out = RIVETS
		stage = "won"
		_won.call_deferred()


func _goes(delta: float) -> void:
	_clock -= delta
	match stage:
		"up":
			if world.player.global_position.y < 392.0 or _clock < -7.0:
				_take_posts()
		"chains":
			world.foes.hunted_at = GameClock.played()
			world.foes.hunted_by_boss = true
			world.foes.boss_raised = true
			if _clock <= 0.0:
				_next()
		"neck":
			_shivers = maxf(0.0, _shivers - delta)
			var shakes := _shivers > 0.0 and not GameState.settings.reduce_motion
			beast.body.position.x = float(int(GameClock.played() * 22.0) % 2) if shakes else 0.0
			beast.lit.position.x = beast.body.position.x
	_over.queue_redraw()


# --- They keep his eyes -------------------------------------------------------

func _take_posts() -> void:
	stage = "chains"
	_clock = 3.4
	var at := {}
	for one in column.people:
		var i: int = at.get(one.group, 0)
		at[one.group] = i + 1
		one.set_meta("posted", true)
		one.visible = true
		var spot: Vector2 = POSTS[one.group] + PLACES[i % PLACES.size()]
		one.go(spot, one.look.bind(Gait.dir_of(beast.position - spot)), Marcher.HURRY)
	top.burn("bowl_west")
	top.burn("bowl_east")
	for bowl: String in ["bowl_west", "bowl_east"]:
		var fire := _fire(top.works[bowl].position + Vector2(0, -WorldArt.size(SummitView.ART, "bowl").y + 9))
		fire.position.y += 0.1
	Sound.play("lantern_lit")
	beast.plays("roar", "right")
	_pulls(1.0, 0.5)
	Sound.play("dragon_roar")
	world.camera_rig.shake(5.0, 0.7)


## Everybody here tonight, by who they are, in the order they call him.
func _groups() -> Array[Dictionary]:
	var out_of: Array[Dictionary] = []
	for group: Dictionary in Army.groups(GameState.progression, GameState.settlement):
		if not column.of(group["id"]).is_empty():
			out_of.append({"id": group["id"], "calls": group["order"], "does": group["does"]})
	out_of.append({"id": "village", "calls": Ascent.words()["shouts"][(_turn / 2) % 3], "does": ""})
	return out_of


func _next() -> void:
	_his = not _his
	var hold := _at_hold()
	if _his and hold != "":
		_guards(hold, world.player.global_position)
	else:
		_his = false
		_call_him()


## The hold the hero is at, if any is left there.
func _at_hold() -> String:
	var nearest := ""
	var by := NEAR
	for hold: String in left:
		var far := world.player.global_position.distance_to(SummitView.WORKS[hold][1])
		if far < by:
			by = far
			nearest = hold
	return nearest


## One group has his eyes: what it shouts, and what it throws up at him.
func _call_him() -> void:
	var groups := _groups()
	var group := groups[_turn % groups.size()]
	_turn += 1
	_clock = EYES_S + EYES_MORE_S * groups.size() - EYES_LESS_S * (SummitBeast.HOLDS.size() - left.size())
	var who := column.of(group["id"])
	who[0].say(group["calls"], true)
	var way := "right" if POSTS[group["id"]].x > beast.position.x else "left"
	if POSTS[group["id"]].y < beast.position.y - 30.0:
		way = "up" if way == "right" else "up_left"
	beast.plays("idle", way)
	_pulls(0.55, 0.6)
	var ink: Color = INKS[group["does"]]
	for i in who.size() * 4:
		_flung.append({
			"from": who[i % who.size()].position + Vector2(0, -16), "to": beast.position + Vector2(-26 + (i * 17) % 56, -44 - (i * 11) % 34),
			"at": GameClock.played() + 0.35 + 0.05 * i, "ink": ink, "big": 3.0 if group["does"] in ["smoke", "snow"] else 2.0,
		})
	for one in who:
		one.hop()
	var roars := create_tween()
	roars.tween_interval(1.3)
	roars.tween_callback(func() -> void:
		if stage == "chains" and not _his:
			beast.plays("roar", way)
			Sound.play("distant_roar"))


# --- What he does in his fear -------------------------------------------------

func _guards(hold: String, hero: Vector2) -> void:
	match hold:
		"throne":
			_tail()
		"winch":
			_rocks(hero)
		"ringstone":
			_breath(hero)


func _tell(shape: PackedVector2Array, tell: float, lands: Callable, heard := true) -> void:
	_marks = _marks.filter(func(mark: Variant) -> bool: return is_instance_valid(mark))
	_marks.append(Telegraph.mark(world, shape, tell, func(struck_in: PackedVector2Array) -> void:
		lands.call()
		_hurts(struck_in), heard))


func _breath(hero: Vector2) -> void:
	_clock = TELLS_S + SWEEP_S * STRIPS + ROOM_S
	var from := beast.position + Vector2(26, 14)
	var toward := (hero - from).angle()
	beast.plays("windup", "right" if hero.x > beast.position.x - 8.0 else "left")
	_pulls(1.0, TELLS_S)
	Sound.play("dragon_breath")
	for i in STRIPS:
		var along := Vector2.from_angle(toward + SWEEP * (float(i) / (STRIPS - 1) - 0.5))
		_tell(Telegraph.band(from + along * 18.0, from + along * 60.0, FIRE_LONG, FIRE_WIDE), TELLS_S + SWEEP_S * i, _burns.bind(from, along, i), i == 0)


func _burns(from: Vector2, along: Vector2, strip: int) -> void:
	if strip == 0:
		beast.plays("attack", "right" if along.x > 0.0 else "left", 0.7)
		world.camera_rig.shake(3.0, 0.5)
	for i in 5:
		var fire := _fire(from + along * (32.0 + 21.0 * i) + along.orthogonal() * (7.0 if i % 2 == 0 else -7.0))
		fire.scale = Vector2.ONE * (0.7 + 0.1 * i)
		var dies := fire.create_tween()
		dies.tween_interval(0.35 + 0.05 * i)
		dies.tween_property(fire, "modulate:a", 0.0, 0.35)
		dies.tween_callback(fire.queue_free)


func _fire(at: Vector2) -> AnimatedSprite2D:
	var fire := AnimatedSprite2D.new()
	fire.sprite_frames = WorldArt.frames("march", "fire", 9.0)
	fire.centered = false
	fire.offset = -WorldArt.foot("march", "fire")
	fire.material = Lights.unshaded()
	fire.position = at
	fire.frame = randi() % 4
	if not GameState.settings.reduce_motion:
		fire.play()
	add_child(fire)
	return fire


func _tail() -> void:
	_clock = TELLS_S + ROOM_S
	beast.plays("windup", "right")
	_pulls(0.9, TELLS_S)
	var middle := beast.position + TAIL
	_tell(Telegraph.circle(middle, TAIL_WIDE), TELLS_S, func() -> void:
		beast.plays("hurt", "right")
		world.camera_rig.shake(5.0, 0.3)
		for i in 5:
			world.fx.dust(middle + Vector2.from_angle(PI * (0.25 + 0.2 * i)) * (TAIL_WIDE - 14.0)))


func _rocks(hero: Vector2) -> void:
	_clock = TELLS_S + 0.12 * ROCKS.size() + ROOM_S
	beast.plays("roar", "right")
	_pulls(1.0, 0.3)
	Sound.play("rumble")
	world.camera_rig.shake(3.0, 0.8)
	for i in ROCKS.size():
		var at := hero + ROCKS[i]
		if world.map.is_walkable(Packs.cell_of(at)):
			var tell := TELLS_S + 0.12 * i
			_tell(Telegraph.circle(at, ROCK_WIDE), tell, world.fx.dust.bind(at), i == 0)
			_drops(at, i, tell)


func _drops(at: Vector2, i: int, tell: float) -> void:
	var stone := WorldArt.sprite("march", "stone_%d" % (i % 3 + 1))
	stone.material = Relief.material(Relief.DOMED, false)
	stone.position = at + Vector2(0, 5)
	var rests := stone.offset.y
	stone.offset.y = rests - ROCK_FALLS
	stone.visible = false
	add_child(stone)
	var falls := stone.create_tween()
	falls.tween_interval(tell - ROCK_FALLS_S)
	falls.tween_callback(stone.show)
	falls.tween_property(stone, "offset:y", rests, ROCK_FALLS_S).set_ease(Tween.EASE_IN)
	falls.tween_interval(1.4)
	falls.tween_property(stone, "modulate:a", 0.0, 0.4)
	falls.tween_callback(stone.queue_free)


## Whoever still stands there takes the same share of a life, and it is never
## their last: they are stood up again, and the next to call him gives them time.
func _hurts(shape: PackedVector2Array) -> void:
	var player := world.player
	if stage != "chains" or not Geometry2D.is_point_in_polygon(player.global_position, shape):
		return
	var takes := maxi(1, roundi(int(GameState.hero.stats["maxHp"]) * TAKES))
	if GameState.hero.hp > takes or player.moves.dodge_iframes or player.stepping or player.health.invulnerable:
		player.health.take_hit(takes, shape[0], null, true, false)
		return
	Sound.play("stood_down")
	GameState.make_whole()
	player.respawn(MapView.center(STOOD_UP))
	_his = true
	world.messages.flash(Ascent.words()["winded"])


func _pulls(to: float, seconds: float) -> void:
	create_tween().tween_property(beast, "pull", to, seconds)


# --- The chains ---------------------------------------------------------------

func struck(finds: Callable) -> void:
	if stage != "chains":
		return
	for hold: String in left.keys():
		# As wide to a blow as it is drawn.
		if finds.call(SummitView.WORKS[hold][1] - Vector2(0, 8), WorldArt.size(SummitView.ART, hold).x / 2.0 - 4.0):
			_takes_one(hold)
			return
	if not _said_him and finds.call(beast.position - Vector2(0, 10), 30.0):
		_said_him = true
		world.messages.flash(Text.t("Not him! What he's tied to."))


func _takes_one(hold: String) -> void:
	left[hold] -= 1
	var work: Sprite2D = top.works[hold]
	var ring: Vector2 = (beast.chains[hold] as SummitChain).ring
	if not _hot.has(hold):
		var glow := Sprite2D.new()
		glow.texture = Lights.glow_texture(24, Color("ffa848"), 1.0, 6)
		glow.material = Lights.glow()
		glow.position = ring
		glow.z_index = 25
		add_child(glow)
		_hot[hold] = glow
	_hot[hold].modulate.a = lerpf(1.0, 0.3, float(left[hold]) / BLOWS)
	Sound.play("forge_strike", false, 1.0 + 0.04 * (BLOWS - left[hold]))
	world.camera_rig.shake(1.5, 0.12)
	for i in 6:
		_flung.append({"from": ring, "to": ring + Vector2(-26 + i * 10, 16 + (i * 7) % 12), "at": GameClock.played(), "ink": Color("ffc873"), "big": 1.0 + i % 2})
	if not GameState.settings.reduce_motion:
		var nudge := work.create_tween()
		nudge.tween_property(work, "offset:x", work.offset.x + (1.0 if left[hold] % 2 == 0 else -1.0), 0.04)
		nudge.tween_property(work, "offset:x", -WorldArt.foot(SummitView.ART, SummitView.WORKS[hold][0]).x, 0.06)
	if left[hold] <= 0:
		_breaks(hold)


func _breaks(hold: String) -> void:
	left.erase(hold)
	top.works[hold].texture = WorldArt.texture(SummitView.ART, hold + "_off")
	_hot[hold].create_tween().tween_property(_hot[hold], "modulate:a", 0.0, 1.2)
	beast.lets_go(hold)
	for mark: Variant in _marks:
		if is_instance_valid(mark):
			Telegraph.cancel(mark)
	_marks.clear()
	Sound.play("boss_phase")
	world.camera_rig.hit_stop(0.14)
	world.camera_rig.shake(7.0, 0.6)
	world.fx.dust(SummitView.WORKS[hold][1])
	beast.plays("roar", "right")
	_pulls(0.8 if not left.is_empty() else 0.0, 0.4)
	_his = false
	_clock = 2.4
	var off := 3 - left.size()
	_gets_late(HOURS[off])
	world.messages.log_fight(Ascent.words()["broken"][off - 1])
	for one in column.people:
		one.hop()
	if left.is_empty():
		_calms()


func _gets_late(minute: int) -> void:
	var to := Ascent.at_minute(minute, GameState.world.steps)
	create_tween().tween_property(GameState.world, "steps", to, 4.0)


## Nothing holds him, and the collar is too heavy to fly with.
func _calms() -> void:
	stage = "calms"
	var tries := create_tween()
	tries.tween_interval(1.4)
	tries.tween_callback(beast.plays.bind("fly", "right"))
	tries.tween_property(beast, "up", 30.0, 1.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tries.tween_interval(0.25)
	tries.tween_property(beast, "up", 0.0, 0.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tries.tween_callback(func() -> void:
		Sound.play("boss_down")
		world.camera_rig.shake(7.0, 0.5)
		world.fx.dust(beast.position + Vector2(-30, 2))
		world.fx.dust(beast.position + Vector2(30, 2))
		beast.plays("death", "right"))
	tries.tween_interval(1.5)
	tries.tween_callback(func() -> void:
		stage = "neck"
		world.foes.hunted_by_boss = false
		world.foes.hunted_at = -INF
		Sound.stop_music()
		world.messages.log_here(Ascent.words()["chains_off"]))


# --- The collar ---------------------------------------------------------------

func _neck() -> Vector2:
	return beast.position + beast.collar()


func _by_neck() -> bool:
	return stage == "neck" and world.player.global_position.distance_to(beast.position + Vector2(beast.collar().x, 6.0)) < KNEELS


func prompt() -> Variant:
	return Rect2(_neck() - Vector2(9, 12), Vector2(18, 18)) if _by_neck() and _shivers <= 0.0 else null


## One rivet out, while he is still.
func presses() -> bool:
	if not _by_neck():
		return false
	if _shivers > 0.0:
		world.messages.flash(Ascent.words()["stirs"])
		return true
	world.player.face(_neck() - world.player.global_position)
	world.messages.clear()
	world.messages.log_here(Ascent.words()["rivets"][out])
	out += 1
	Sound.play("forge_strike", false, 1.3, -6.0)
	_flung.append({"from": _neck(), "to": Vector2(_neck().x + 14.0 - 7.0 * out, beast.position.y + 8.0), "at": GameClock.played(), "ink": Color("ffc873"), "big": 2.0})
	if out < RIVETS:
		_shivers = SHIVERS_S[out]
	else:
		_free()
	return true


func _free() -> void:
	stage = "won"
	_gets_late(LAST_HOUR)
	var last := create_tween()
	last.tween_interval(2.6)
	last.tween_callback(_won)


## The night is over (saved so), and the rest of it is told: his collar coming
## off up here, then everybody going home. The scene brings its own Fafnyr.
func _won() -> void:
	Ascent.won(GameState)
	world.messages.clear()
	beast.visible = false
	tell(world, Ascent.SCENES[0], tell.bind(world, Ascent.SCENES[1], morning.bind(world)))


# --- What is seen of it -------------------------------------------------------

func _draw_over() -> void:
	var now := GameClock.played()
	_flung = _flung.filter(func(speck: Dictionary) -> bool: return now < speck["at"] + FLUNG_S)
	for speck: Dictionary in _flung:
		var t := (now - float(speck["at"])) / FLUNG_S
		if t < 0.0:
			continue
		var at: Vector2 = (speck["from"] as Vector2).lerp(speck["to"], t) - Vector2(0, 46.0 * t * (1.0 - t) * minf(1.0, (speck["from"] as Vector2).distance_to(speck["to"]) / 60.0))
		_over.draw_rect(Rect2(at.round(), Vector2.ONE * speck["big"]), Color(speck["ink"], minf(1.0, (1.0 - t) * 4.0)))
	if stage == "neck" and world.player.global_position.distance_to(beast.position) < 110.0:
		var at := (_neck() + Vector2(-RIVETS * 3, -22)).round()
		for i in RIVETS:
			_over.draw_rect(Rect2(at + Vector2(i * 6 - 1, -1), Vector2(5, 5)), Color("1b1420"))
			_over.draw_rect(Rect2(at + Vector2(i * 6, 0), Vector2(3, 3)), Color("4a4358") if i < out else Color("ffc873"))


func leads() -> Dictionary:
	var title := Text.t("The march")
	match stage:
		"up", "chains":
			var hold := _at_hold()
			if hold == "" and not left.is_empty():
				hold = left.keys().reduce(func(a: String, b: String) -> String: return a if _far(a) < _far(b) else b)
			return Bearing.at_place(title, Text.t("Break what his chains are tied to"), Ascent.SUMMIT, Packs.cell_of(SummitView.WORKS[hold][1])).merged({"progress": "%d/%d" % [SummitBeast.HOLDS.size() - left.size(), SummitBeast.HOLDS.size()]}, true) if hold != "" else {}
		"calms", "neck", "won":
			return Bearing.at_place(title, Text.t("Take his collar off, a rivet at a time"), Ascent.SUMMIT, Packs.cell_of(beast.position + Vector2(beast.collar().x, 14.0))).merged({"progress": "%d/%d" % [out, RIVETS]}, true)
	return {}


func _far(hold: String) -> float:
	return world.player.global_position.distance_to(SummitView.WORKS[hold][1])


func says() -> String:
	return "%s; %s; chains %d of 3; rivets %d of 5" % [super(), stage, 3 - left.size(), out]
