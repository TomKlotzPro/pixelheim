class_name RideBelow
extends RefCounted
## areas: travel field town
## What the dragon's passing does down there (Ride). Whoever hunted the hero
## gives up; the small ones run and the others look up after it; the village's
## folk wave; the animals clear out from under it; the water takes a ring where
## its shadow crosses it. And its fire, laid along the ground ahead by its own
## shot's rule (Pet), on open ground alone: no house, no water, nobody near. It
## burns whoever the crown's company fights there.

## How often it looks below, in seconds, and how near its shadow they mind it.
const EVERY := 0.2
const MINDED := 6.0 * MapView.TILE
const WAVED_AT := 5.0 * MapView.TILE
const CLEARS := 2.0 * MapView.TILE
## Somebody waves so long, and not again before so long.
const WAVES_S := 1.4
const AGAIN_S := 40.0
## So many breaths, one back every so long; each so many flames, one so long
## after another, falling so far ahead and each so much further, from its mouth
## to the ground in so long; how wide a flame burns, how far it keeps from people,
## and what stands up where it falls.
const BREATHS := 3
const BACK_S := 4.0
const FLAMES := 9
const FLAME_EVERY := 0.05
const AHEAD := 58.0
const APART := 11.0
const FALLS_S := 0.16
const BURNS := 18.0
const SPARES := 30.0
const BLAZE := "sun_crest_out"
## What a flame leaves where grass grew.
const LEAVES := ["burnt_tuft", "charcoal", "burnt_tuft", "cinders"]
const GRASS := ["grass", "flowers"]

const WATERS := ["water", "sea", "deep_sea"]

var ride: Ride
## The breaths it has, a part of one coming back.
var breaths := float(BREATHS)
var _next := 0.0
## Who waved, and when; who waves now, and till when.
var _waved := {}
var _waving := {}


func _init(of: Ride) -> void:
	ride = of


func tick(delta: float) -> void:
	breaths = minf(BREATHS, breaths + delta / BACK_S)
	var now := GameClock.played()
	for id: int in _waving.keys():
		var who := instance_from_id(id) as Npc
		if who == null or now > _waving[id]:
			_waving.erase(id)
		elif who.sprite.animation.begins_with("give"):
			# The arm up and down: a wave.
			who.sprite.pause()
			who.sprite.frame = int(now * 6.0) % 2
	if now < _next:
		return
	_next = now + EVERY
	_foes()
	_folk(now)
	_animals()
	if ride.world.map.tile_at(Packs.cell_of(ride.position)) in WATERS:
		_ring(ride.position)


func _foes() -> void:
	for foe: Enemy in ride.get_tree().get_nodes_in_group("mobs"):
		if foe.dying or foe.stood_down:
			continue
		var to := ride.position - foe.global_position
		if foe.hunting and foe.quarry == null:
			foe.enter(EnemyState.HOMEWARD)
		elif to.length() > MINDED or foe.state != EnemyState.IDLE or foe.peace.asleep:
			continue
		elif EnemyFlight.flees_from(foe.fighter, GameState.hero.level, foe.flight.held_to_fight()):
			foe.flight.take_fright(to)
		else:
			foe.face(to)


func _folk(now: float) -> void:
	for who: Npc in ride.get_tree().get_nodes_in_group("npcs"):
		var to := ride.position - who.global_position
		var id := who.get_instance_id()
		if to.length() > WAVED_AT or now - float(_waved.get(id, -AGAIN_S)) < AGAIN_S or not _free_to_wave(who):
			continue
		_waved[id] = now
		_waving[id] = now + WAVES_S
		who.hold_out(Vector2i(signi(int(to.x)), 0) if absf(to.x) > absf(to.y) else Vector2i(0, signi(int(to.y))))


## Up, with nothing in hand that has them: the nameless of the square too, who
## greet nobody on foot (Npc.at_leisure).
func _free_to_wave(who: Npc) -> bool:
	return not (who.away or who.greeting or who.lying() or who.seated() or who.gait.walking or who.data.get("pose", "") in ["dance", "grave"])


## The one nearest under it steps out of the way, crying out; the next at the
## next look.
func _animals() -> void:
	var view := ride.world.view
	var herd: Variant = view.get_meta("herd") if view != null and view.has_meta("herd") else null
	if not is_instance_valid(herd):
		return
	var here := Packs.cell_of(ride.position)
	for animal: Dictionary in herd.animals:
		if not animal.has("goal") and Vector2(animal["cell"] - here).length() * MapView.TILE < CLEARS:
			herd.shoo(here, animal["cell"])
			return


func _ring(at: Vector2) -> void:
	var ring := Sprite2D.new()
	ring.texture = Wading.rings()
	ring.hframes = Wading.RINGS.size()
	ring.scale = Vector2.ONE * 2.0
	ring.self_modulate = Wading.SEA_LIP
	ring.position = at.round()
	Telegraph.under_actors(ride.world, ring)
	var spread := ring.create_tween()
	spread.tween_property(ring, "frame", Wading.RINGS.size() - 1, Wading.RIPPLE_SECONDS * 1.5)
	spread.tween_callback(ring.queue_free)


# --- Its fire --------------------------------------------------------------------

## J: a breath laid along the ground ahead as it goes; with none left, a puff of
## smoke and a cough.
func breathe() -> void:
	if breaths < 1.0:
		Sound.play("whiff", true, 0.8, -6.0)
		ride.world.fx.dust(ride.mouth())
		return
	breaths -= 1.0
	ride.pet.speak()
	ride.world.camera_rig.shake(1.5, 0.2)
	var burnt := {}
	for nth in FLAMES:
		ride.get_tree().create_timer(nth * FLAME_EVERY, false).timeout.connect(_flame.bind(nth, burnt))


## One flame of a breath, out of its mouth and down; `burnt`, whom this breath
## has struck.
func _flame(nth: int, burnt: Dictionary) -> void:
	if not is_instance_valid(ride) or ride.phase != Ride.FLIES:
		return
	var world := ride.world
	var at := ride.position + ride.ahead() * (AHEAD + APART * nth) + ride.velocity * FALLS_S
	var cell := Packs.cell_of(at)
	if not world.map.is_walkable(cell) or world.map.portals.has(cell):
		return
	for who: Node2D in ride.get_tree().get_nodes_in_group("npcs"):
		if who.global_position.distance_to(at) < SPARES:
			return
	world.fx.skills.fly(ride.pet.fights["shot"], ride.mouth() - SkillFx.ON_BODY, null, at, FALLS_S)
	ride.get_tree().create_timer(FALLS_S, false).timeout.connect(func() -> void:
		if not is_instance_valid(ride) or ride.world.map != world.map:
			return
		world.fx.skills.play(BLAZE, null, at)
		_scorch(cell)
		for foe in ride.pet.foes_within(BURNS, at, _at_blows):
			if not burnt.has(foe.get_instance_id()):
				burnt[foe.get_instance_id()] = true
				Juice.flash(foe.sprite)
				var takes := ride.pet.blow_on(foe)
				foe.wounds.seared(takes, null, false)
				ride.pet._leaves_on(foe, takes, false))


## Whoever still hunts the hero, or is at blows with the company, which nobody
## is for a hero in the air. A flame is the hero's own blow, and they are with the company once they land
## (RealmBattle).
static func _at_blows(foe: Enemy) -> bool:
	return (foe.hunting or foe.quarry != null) and not foe.dying and not foe.faded and foe.state != EnemyState.PILE


## Burnt stalks and cinders where grass grew, till the place is drawn again.
func _scorch(cell: Vector2i) -> void:
	var view := ride.world.view
	if view == null or ride.world.map.tile_at(cell) not in GRASS:
		return
	var h := absi(hash(cell))
	var kind: String = LEAVES[h % LEAVES.size()]
	GroundDetail.place(view.ember_layer if kind == "cinders" else view.detail_layer, cell, GroundDetail.coords(kind, h >> 4))
