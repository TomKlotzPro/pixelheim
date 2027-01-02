class_name Foes
extends Node
## areas: combat field night
## The world's foes (Solid Ground, PIX-260: moved out of world.gd as they
## were): packs at their homes and back when their time is up, each out at
## its hours (PIX-252: the night's after dark, the day's by day, some asleep
## by their fires), the named monsters in their lairs, the mimic in its
## chest; when a monster may notice the hero (or, far below them, run:
## PIX-251), and the fight's clock that keeps the battle music on; a monster
## fallen (the web's victory, a pack scattered, a floor's foes counted down)
## and a boss's fall. Monsters stand on the world's y-sorted actors layer, in
## the "mobs" group.

var world: World
## Monsters at each of the web's visible spawn points: a small pack of the
## species that lives there, so the real-time fight has bodies to swing at.
const PACK_SIZE := Packs.SIZE
## Fight music holds this long after the last hunter gives up.
const COMBAT_LINGER_S := 3.0
## How near the hero a great foe's keepsake comes up when it fell out of sight.
const KEPT_IN_SIGHT := 4.0 * MapView.TILE
## What can wait out a fight (PIX-334: a kill's gold and XP, a quest's
## count, a level's words, the Post) waits this long after the last hunter,
## not the music's three seconds.
const CALM_S := 0.6
## A foe's level tag (and its ailments) stands over every actor, and what
## rises or flies over the world over the tags (PIX-469: a blow's number
## began half hidden behind the plate, and a gunner's ball flew under it).
const TAG_Z := 20
const OVER_TAGS := TAG_Z + 1
## The hero's figure from its feet (PIX-469): the words over a foe's head
## make way while it stands under them.
const HERO := Rect2(-6, -22, 12, 22)
## In a fight a pack shows one level tag (PIX-340): foes this close to one
## another (a chain of them) are one pack, and tags stand this far apart.
## As far as the ring round the hero reaches (PIX-377: its waiting foes
## stand a third of a turn apart, 3 tiles from one another).
const PACK_REACH := 4.0 * MapView.TILE
const TAG_MARGIN := 4.0
## A boss's fall (PIX-210): how long the music keeps quiet, and how slow the
## world runs as it falls.
const BOSS_HUSH_S := 3.5
const BOSS_SLOW := 0.25
const BOSS_SLOW_S := 0.8
## A foe standing down (PIX-255): the breath between the blow and his words,
## the blow's flash and number gone by.
const STAND_DOWN_BEAT := 0.8
var kills := 0
## spawn id -> monsters of its pack still standing
var pack_alive := {}
## When the hero last arrived somewhere: a moment's grace before anything
## notices them (Packs graceSeconds).
var arrived_at := -100.0
## The foes hunting the hero or showing their level: what stands over one
## shows them (SeenThrough), so a fight under the trees can be read.
var in_sight: Array[Enemy] = []
## When something last hunted the hero, and whether a boss did.
var hunted_at := -100.0
var hunted_by_boss := false
## And one in its second act: the music rises (Soundscape.refresh).
var boss_raised := false
var noticed_at := -100.0
## When a boss or a named monster last saw the hero: its entrance holds the
## first-time hints a while (PIX-341, Hud.hint).
var boss_noticed_at := -100.0
## The most level tags shown at once while fighting on this visit (the
## harness reports it, PIX-340).
var most_tags := 0
## The level tags (a named foe's with its name) the last pass showed, in
## the world: the report's tells= (PIX-666) reads them, as a foe's tick
## puts back every tag the pass hides before the report is read.
var tags_shown: Array[Rect2] = []
## Bosses and named monsters felled on this visit (the harness reports it).
var bosses_fallen := 0
## Named foes that stood down rather than fell (PIX-255; the harness
## reports it).
var stood := 0
## The named foe standing down now, until it is paid (stood_down): the ways
## out stay barred and a fallen hero's waking waits (PIX-503: a fall or a
## door inside its beat freed it unpaid, the fight won and nothing kept).
var yielding: Node = null
## Monsters that took fright and ran from the hero (PIX-251; the harness
## reports it), and when the last did.
var fled := 0
var frightened_at := -100.0
## The tricks foes showed on this visit (PIX-489), each counted by what it
## did (split, dart, snatch, pile, rose, fade, shell; PIX-617: charge, swoop,
## mend; PIX-644: rally, hushed, burrow); the harness reports it.
var tricks_shown := {}
## Whose turn it is to dart in (a pack of wolves takes turns, PIX-489), and
## when the next may start.
var _turn: Variant = null
var _turn_free_at := -100.0
## The ring round the hero (ring_spot): each hunter's spot and its place in
## the ring (Packs.ring), the physics tick they were worked out on, and where
## the hero stood.
var _ring := {}
var _places := {}
var _ring_tick := -1
var _ring_hero := Vector2.INF
## How many of each kind have come: each wears the other coat than the one
## before it (Figures.fighter).
var _come := {}


## Packs at their homes (the spawns): the species its region and position
## decide, an elite roll each - those the hour has out (PIX-252), asleep or
## awake. A pack the slain ledger keeps down stays away; one whose time is up
## comes home only where the hero can't see it appear (PIX-142), now or on a
## later look (keep_hours).
func spawn_for(data: MapData) -> void:
	pack_alive = {}
	keep_hours(true)
	spawn_lairs()


## One monster of `species` at `cell`, at home there unless `home` says where
## its pack lives; wild ones pay the reduced wild rewards.
## One that is somebody (`who`, on its record before it is drawn: the one
## that keeps a fall's gold, PIX-622, or the week's legend, PIX-641) goes by
## its own name.
func spawn_enemy(species: String, cell: Vector2i, region := "", spawn_id := "", elite := false, wild := true, home := Vector2i(-1, -1), lift := 0, who := {}) -> Node:
	var enemy := preload("res://scripts/enemy.gd").new()
	enemy.world = world
	var fighter := Bestiary.spawn(species, elite, lift)
	enemy.fighter = Bestiary.wild(fighter, region) if wild else fighter
	enemy.fighter.merge(who, true)
	var come := int(_come.get(species, 0))
	enemy.fighter["coat"] = come
	_come[species] = come + 1
	enemy.region = region
	enemy.spawn_id = spawn_id
	enemy.position = MapView.center(cell)
	enemy.home = MapView.center(home if home != Vector2i(-1, -1) else cell)
	enemy.add_to_group("mobs")
	world.actors.add_child(enemy)
	return enemy


## A foe that comes of another (PIX-489: the halves of a slain slime):
## `fighter` as it is, at `at`, of its parent's pack and home - one more for
## the pack to lose before it is scattered.
func spawn_of(parent: Node, fighter: Dictionary, at: Vector2) -> Node:
	var enemy := preload("res://scripts/enemy.gd").new()
	enemy.world = world
	enemy.fighter = fighter
	# A slime's halves hold none of the gold their whole kept (PIX-622).
	enemy.fighter.erase("grudge")
	enemy.region = parent.region
	enemy.spawn_id = parent.spawn_id
	enemy.position = at
	enemy.home = parent.home
	# One of a night's wave is still one (the night counts them).
	for key: StringName in parent.get_meta_list():
		enemy.set_meta(key, parent.get_meta(key))
	enemy.add_to_group("mobs")
	world.actors.add_child(enemy)
	if parent.spawn_id != "":
		pack_alive[parent.spawn_id] = int(pack_alive.get(parent.spawn_id, 1)) + 1
	return enemy


## A foe's trick shown (PIX-489): counted for this visit by `what` it did,
## and its kind's line kept for the Bestiary.
func showed(foe: Node, what: String) -> void:
	tricks_shown[what] = int(tricks_shown.get(what, 0)) + 1
	GameState.spoils.saw_trick(String(foe.fighter["id"]))


## Whether `foe` may dart in now (PIX-489: a pack of wolves takes turns, so
## never two bites at once; PIX-617: nor two charges or swoops, told as a
## cast): its turn from then until end_turn.
func take_turn(foe: Node) -> bool:
	var taken: bool = is_instance_valid(_turn) and _turn != foe and not _turn.dying and EnemyState.fighting(_turn.state)
	if _turn != foe and not Tricks.may_dart(taken, GameClock.played(), _turn_free_at):
		return false
	_turn = foe
	return true


## `foe`'s dart is over: the next may start `gap` seconds from now.
func end_turn(foe: Node, gap: float) -> void:
	if _turn == foe:
		_turn = null
		_turn_free_at = GameClock.played() + gap


## The named monsters the board has posted, each in its lair on this map
## unless already out (PIX-156); `unseen`, only those whose lair is out of
## sight (a map walked into across a line, PIX-269: it doesn't appear in
## view, and comes once the hero looks away).
func spawn_lairs(unseen := false) -> void:
	if Ascent.running(GameState.progression) or Sit.on(GameState.progression):
		return
	var out := []
	for enemy in get_tree().get_nodes_in_group("mobs"):
		if not enemy.is_queued_for_deletion():
			out.append(enemy.fighter.get("named", ""))
	for entry in Hunts.living_on(world.map.id, GameState.questing.board_floors(), GameState.progression.hunted):
		# One that is met and never fought is its room's to play (SledgeHall).
		if entry["id"] in out or entry.get("unfought", false):
			continue
		if unseen and world.camera_rig.in_view(MapView.center(Hunts.lair(Hunts.named(entry["id"]))), 2 * MapView.TILE):
			continue
		spawn_named(entry["id"])


## A named monster in its lair (PIX-156), or at `cell` (the harness): never
## a pack, never respawned once dead; a chase it gives up (PIX-288: lost,
## blocked, or led out of its ground) ends with it home, its wounds kept.
func spawn_named(named_id: String, cell := Vector2i(-1, -1)) -> Node:
	var at := Hunts.lair(Hunts.named(named_id)) if cell == Vector2i(-1, -1) else cell
	var enemy := preload("res://scripts/enemy.gd").new()
	enemy.world = world
	enemy.fighter = Hunts.fighter(named_id)
	enemy.region = world.map.region_at(at)
	enemy.position = MapView.center(at)
	enemy.home = MapView.center(at)
	enemy.add_to_group("mobs")
	world.actors.add_child(enemy)
	return enemy


## The pack out in a battle of its own (RealmBattle), by its spawn: not looked
## for at home meanwhile.
var fought := ""


## The wilds keep their hours (PIX-252), looked at every second and on
## arriving (`arriving`): the packs the hour has out (Packs.out_at) come
## home, the night's at dusk and the day's at dawn, and the others go; a pack
## that sleeps after dark lies down by its camp's fire, and gets up at dawn.
## Never where the player can watch: a pack comes or changes only while its
## home is off the screen, and goes only while it and every one of it are
## too, none hunting the hero or running from them - except on arriving,
## when the map is new to the eye anyway. A cleared pack whose time is up
## comes back here too, at a home out of view, even on arriving (PIX-142).
func keep_hours(arriving := false, at_most := -1) -> int:
	if Sit.on(GameState.progression):
		return 0
	var made := 0
	var minute := DayNight.minute_of(GameState.world.steps)
	var night := DayNight.night_at(minute)
	var standing := _standing()
	# No night pack rises inside a lit lamp's ring (PIX-323), nor near a camp
	# the crown keeps (Realm), nor any by Rimefang's fire.
	var rings := Lamps.now(world.map.id)
	# Where the map as it stands puts them (PIX-646: the hoard's guards move
	# off the lower stair once it opens).
	for spawn: Dictionary in Depths.spawns_by(world.map):
		var id: String = spawn["id"]
		if id == fought:
			continue
		var home := MapView.center(Vector2i(spawn["x"], spawn["y"]))
		var members: Array = standing.get(id, [])
		var hidden := arriving or _unseen(home, members)
		# One that keeps the hero's gold never runs off (PIX-622), nor the
		# week's legend (PIX-641): its pack is out whatever the hour, a lamp's
		# ring or not, and never long down.
		var legend := GameState.spoils.legend_at(id)
		var owed := not GameState.spoils.grudge_at(id).is_empty() or not legend.is_empty()
		# Nothing stays to see the crown's march go by (Ascent), a grudge included.
		if Ascent.running(GameState.progression) or not owed and (not Packs.is_out(spawn, night) or Lamps.keeps_off(spawn, rings) or Realm.keeps_off(spawn, GameState.settlement) \
				or Climb.keeps_off(spawn, GameState.progression) or SledgeFire.keeps_off(world.view, home) \
				or BackPay.keeps_off(spawn, GameState)):
			if not members.is_empty() and hidden:
				for member: Node in members:
					member.queue_free()
				pack_alive.erase(id)
			continue
		# The week turned with its pack already out: it goes, unseen, and comes
		# back led by the new legend.
		if hidden and not legend.is_empty() and not members.is_empty() and not members.any(func(member: Enemy) -> bool: return member.fighter.get("legend", "") == legend["id"]):
			for member: Node in members:
				member.queue_free()
			pack_alive.erase(id)
			members = []
		var asleep := Packs.asleep(spawn, minute)
		if members.is_empty():
			if id in GameState.world.slain:
				if (Packs.is_down(GameState.world, id) and not owed) or world.camera_rig.in_view(home, 2 * MapView.TILE):
					continue
				GameState.spoils.revive_pack(id)
			elif not hidden:
				continue
			if made == at_most:
				continue
			_spawn_pack(world.map, spawn, asleep)
			made += 1
			continue
		if hidden and members.any(func(member: Node) -> bool: return member.peace.asleep != asleep):
			for member: Node in members:
				member.peace.set_asleep(asleep)
			_settle(spawn, members)
	return made


## The packs of a map walked into over a line (One Reach, PIX-269): they
## come where the hero can't see them, as they would on the hour's look,
## but one a frame, so the frame the hero crossed in doesn't make them all:
## from COME_AFTER frames on (PIX-603: the first pack, made in the crossing's
## own frame, was 5.7 ms of the web's 16), the frame after the folk's first
## come (Folk.come_in). `_coming` counts down to 1, the packs coming.
const COME_AFTER := 3
var _coming := 0


func come_in() -> void:
	_coming = COME_AFTER


## The words over the foes, one pass a frame (Tom's playtest: two foes side
## by side read "Ni Niv. 7"; PIX-340: as a pack's third fell, three tags,
## the gold, a blow's number and LEVEL UP stood on one spot). After the foes
## have said whether their tags show (their physics tick, before this), in
## a fight each pack keeps one tag, its nearest foe's, reading the pack's
## highest level; then the nearest tags keep theirs and any that would come
## within TAG_MARGIN of one kept hides; and the words rising over the world
## step up clear of the tags kept, under the HUD's plates at the top
## (WorldFx.keep_clear, PIX-345). Out of a fight
## each foe's tag reads its own level again.
## And the packs of a map walked into over a line come, a pack a frame; and
## each foe rests or wakes by the screen (EnemyPeace.rest, PIX-360).
func _process(_delta: float) -> void:
	if world == null or world.player == null:
		return
	if _enters != 0:
		_make_entrance()
	if _coming > 1:
		_coming -= 1
	elif _coming == 1 and (world.map == null or keep_hours(false, 1) == 0):
		_coming = 0
	var shown: Array = []
	# Foes well off the screen rest, and wake as its edge nears (PIX-360):
	# the whole screen, the world showing beside the dock too.
	var rig: CameraRig = world.camera_rig
	var view := Rect2() if rig.camera == null else rig.view_rect().grow_side(SIDE_BOTTOM, (720.0 - rig.dock_top()) / rig.camera.zoom.y)
	var hero: Vector2 = world.player.global_position
	in_sight.clear()
	# What nothing rises on, and a blow's number comes up beside (PIX-515):
	# the hero's figure first, then each foe's "!".
	var figures: Array[Rect2] = [Rect2(hero + HERO.position, HERO.size)]
	var marks: Array[Rect2] = []
	var bar := Rect2()
	var clock := Rect2()
	var on_land := get_viewport().get_canvas_transform().affine_inverse()
	if world.hud != null and world.hud.boss_bar != null and world.hud.boss_bar.showing():
		bar = on_land * world.hud.boss_bar.plate.get_global_rect()
	if world.hud != null and world.hud.clock_plate != null and world.hud.clock_plate.is_visible_in_tree():
		clock = on_land * world.hud.clock_plate.get_global_rect()
	for enemy in get_tree().get_nodes_in_group("mobs"):
		enemy.peace.rest(view)
		enemy.drawing.make_way(hero, _delta, bar, clock)
		var mark: Rect2 = enemy.drawing.mark_rect()
		if mark.has_area():
			figures.append(mark)
			# A named foe's stands over its own words (EnemyDrawing.mark_foot).
			if not plated(enemy as Enemy):
				marks.append(mark)
		var tagged: bool = enemy.level_tag != null and enemy.level_tag.visible and not enemy.dying
		if tagged:
			shown.append(enemy)
		if not enemy.dying and (enemy.hunting or tagged):
			in_sight.append(enemy)
	# A boss first, then the nearest (PIX-614: a slime the Tidecaller called
	# kept its "Lv 1" over the boss's name, and the boss's "Lv 6" went); a
	# named one ahead of its pack (PIX-649: the legend's level never showed
	# at Duchess's camp, and her wolf's "Lv 4" stood on her name).
	shown.sort_custom(func(a: Node2D, b: Node2D) -> bool:
		if fights_like_boss(a) != fights_like_boss(b):
			return fights_like_boss(a)
		if plated(a) != plated(b):
			return plated(a)
		return a.global_position.distance_squared_to(hero) < b.global_position.distance_squared_to(hero))
	var fighting := in_fight()
	var points: Array[Vector2] = []
	for enemy: Node2D in shown:
		# A boss is in no pack (nowhere near one): its own tag, over it.
		points.append(Vector2.INF if fights_like_boss(enemy) else enemy.global_position)
	var leads: Array = Foes.packs(points, PACK_REACH) if fighting else range(shown.size())
	var top := {}
	for index in shown.size():
		top[leads[index]] = maxi(int(top.get(leads[index], 0)), Bestiary.level_of(shown[index].fighter))
	var kept: Array = []
	var rects: Array[Rect2] = []
	var clears: Array[Rect2] = []
	for index in shown.size():
		if leads[index] != index:
			shown[index].level_tag.visible = false
			continue
		shown[index].drawing.show_level(top[index])
		kept.append(shown[index])
		var rect := (shown[index].level_tag as Control).get_global_rect()
		# A named one's name under its tag is theirs too, what another's tag
		# and a number keep off (PIX-614: the hero's 15 on the Seam Warden's);
		# and its figure from its head to its feet, what another's tag keeps
		# off (PIX-649: the goblin's "Lv 2" stood on Duchess), its words over
		# it or stepped aside (EnemyDrawing.make_way).
		var plate: Label = shown[index].drawing.name_plate
		if plate != null and plate.visible:
			rect = rect.merge(plate.get_global_rect())
		rects.append(rect)
		var feet: Vector2 = shown[index].global_position
		clears.append(rect.expand(feet).expand(feet + Vector2(0.0, shown[index].drawing.bar_at)) if plated(shown[index]) else rect)
	# A tag gives way to a foe's mark, as a foe's own waits under its own
	# (PIX-666: a pack's « Lv 5 » on its nearest hid a reloading gunner's
	# clock but for its rim).
	var keep := Foes.apart(clears, TAG_MARGIN, marks)
	var reserved: Array[Rect2] = []
	for index in kept.size():
		if keep[index]:
			# One that made way for the hero (EnemyDrawing.make_way) holds no place.
			if kept[index].level_tag.modulate.a > 0.5:
				reserved.append(rects[index])
		else:
			kept[index].level_tag.visible = false
	if fighting:
		most_tags = maxi(most_tags, reserved.size())
	tags_shown = reserved
	# Nothing rises on the hero either (PIX-469: a blow's number sat over
	# their legs and chest; PIX-515: whether a tag made way for them or not).
	world.fx.keep_clear(reserved, world.hud.plates_over(), figures)


## Whether the hero standing at `feet` is under `words` (a foe's level tag,
## its name; PIX-469: in the cell above a foe, the plate hid nearly all of
## the hero).
static func hero_under(words: Rect2, feet: Vector2) -> bool:
	return words.intersects(Rect2(feet + HERO.position, HERO.size))


## Which of `rects`, nearest first, may show: each one that comes within
## `margin` of none already kept (PIX-340: tags stacked two pixels apart
## don't intersect, and read as one block), nor of what is `taken`.
static func apart(rects: Array[Rect2], margin := 0.0, taken: Array[Rect2] = []) -> Array[bool]:
	var kept: Array[Rect2] = taken.duplicate()
	var out: Array[bool] = []
	for rect in rects:
		var clear := true
		for other in kept:
			if rect.grow(margin).intersects(other):
				clear = false
				break
		out.append(clear)
		if clear:
			kept.append(rect)
	return out


## Which pack each of `points` (nearest the hero first) fights in: the index
## of its pack's first, the nearest of it. A point within `reach` of an
## earlier one is in that one's pack, so a chain of them is one pack.
static func packs(points: Array[Vector2], reach: float) -> Array[int]:
	var out: Array[int] = []
	for i in points.size():
		out.append(i)
		for j in i:
			if points[i].distance_to(points[j]) <= reach:
				out[i] = out[j]
				break
	return out


## Each pack standing on the map: spawn id -> its living monsters (none
## dying, none left over from the map before).
func _standing() -> Dictionary:
	var out := {}
	for enemy in get_tree().get_nodes_in_group("mobs"):
		if enemy.spawn_id == "" or enemy.dying or enemy.is_queued_for_deletion():
			continue
		var members: Array = out.get(enemy.spawn_id, [])
		members.append(enemy)
		out[enemy.spawn_id] = members
	return out


## Whether a pack may change unseen: its home off the screen (with a margin
## for the camp), and every one of it too, none in a chase or a flight.
func _unseen(home: Vector2, members: Array) -> bool:
	if world.camera_rig.in_view(home, 2 * MapView.TILE):
		return false
	for member: Node in members:
		if member.hunting or member.mode == "flee" or world.camera_rig.in_view(member.global_position, MapView.TILE):
			return false
	return true


## The pack of `spawn_id` gone from its `camp`, the crown's now (Realm.housed:
## keep_hours has it come at its new home). False while it could be seen to go.
func move_out(spawn_id: String, camp: Vector2) -> bool:
	var members: Array = _standing().get(spawn_id, [])
	if not _unseen(camp, members):
		return false
	for member: Node in members:
		member.queue_free()
	pack_alive.erase(spawn_id)
	return true


## A sleeper woken (struck, or the hero at arm's length): the rest of its
## pack wake with it, and watch for the hero as by day.
func wake_pack(spawn_id: String) -> void:
	if spawn_id == "":
		return
	for member: Node in _standing().get(spawn_id, []):
		if member.peace.asleep:
			member.peace.set_asleep(false)


## One at its camp has seen the hero, or was struck: the others about it get up
## and come as well, a breath apart. They stood on one spot and saw them
## together, before each had a place of its own (CampLife).
func call_pack(caller: Enemy) -> void:
	var breath := 0.0
	for mate: Enemy in _standing().get(caller.spawn_id, []):
		if mate != caller and mate.state == EnemyState.IDLE and mate.peace.camp != null and mate.peace.comes_in == INF \
				and not (caller.state == EnemyState.ALERT and _awed(mate)):
			breath += EnemyPeace.BREATH
			mate.peace.comes_in = breath
			mate.peace.take("idle")


## `pack` at its places in its camp (CampLife.settle). One that comes by night,
## has a post, or follows someone with a name of their own (sent there by an
## answer, the week's legend, a grudge) stands as ever, and one under the
## ground has no camp.
func _settle(spawn: Dictionary, pack: Array) -> void:
	if world.view == null or world.view.data != world.map or spawn.has("post") or Packs.of_the_night(spawn) or not Choices.guest(spawn, GameState.progression).is_empty():
		return
	if pack.any(func(foe: Enemy) -> bool: return foe.fighter.has("legend") or foe.fighter.has("grudge")):
		return
	CampLife.settle(pack, CampLife.of(world.map, world.view.camps, spawn, world.view.field), Gathering.day_of(GameState.world.steps))


## Where the foes a match for the hero are at home, those that would come for
## them (none asleep, nor at a meal or a post): the arrow leads round their
## ground (HudArrow.go_round).
func to_go_round() -> Array[Vector2i]:
	var homes: Array[Vector2i] = []
	for foe: Enemy in get_tree().get_nodes_in_group("mobs"):
		var home := Packs.cell_of(foe.home)
		if Bestiary.level_of(foe.fighter) >= GameState.hero.level and not foe.dying and not foe.peace.asleep and not foe.peace.feeding and home not in homes:
			homes.append(home)
	return homes


## The packs standing on the map, in the spawns' order, as the harness
## reports them (PIX-252): each by its leader's kind, ":asleep" when it
## sleeps; only those of `region` when one is given.
func standing_report(region := "") -> PackedStringArray:
	var standing := _standing()
	var out: PackedStringArray = []
	for spawn: Dictionary in Bestiary.spawns_on(world.map.id):
		var members: Array = standing.get(spawn["id"], [])
		if members.is_empty() or (region != "" and world.map.region_at(Vector2i(spawn["x"], spawn["y"])) != region):
			continue
		var kind := Bestiary.species_of(spawn, world.map.region_at(Vector2i(spawn["x"], spawn["y"])))
		out.append(kind + (":asleep" if members[0].peace.asleep else ""))
	return out


## One pack around its home: up to PACK_SIZE on open cells of its region,
## asleep there (`asleep`) or not. A night pack's are stronger and better
## paid (Packs.by_night).
func _spawn_pack(data: MapData, spawn: Dictionary, asleep := false) -> void:
	var home := Vector2i(spawn["x"], spawn["y"])
	var region := data.region_at(home)
	var elite_chance := float(Bestiary.region(region)["eliteChance"])
	var cells := Packs.stands(data, spawn)
	# Each floor of a region's dungeon a little harder than the one above (PIX-255).
	var lift := Depths.lift(data.id)
	# The week's legend leads its pack (PIX-641, Legends), second to the one
	# that keeps the hero's gold if that is this pack too.
	var legend_at := 0 if GameState.spoils.grudge_at(spawn["id"]).is_empty() else 1
	var pack: Array[Enemy] = []
	for i in cells.size():
		# The pack's leader is the spawn's kind; the rest the region's mix (PIX-191).
		var kind := Bestiary.pack_species(spawn, region, i, cells[i])
		# The pack's first is the one that keeps the hero's gold (PIX-622,
		# Grudge): the kind that felled them, a level or two above it, never
		# an elite, under its own name.
		var held := GameState.spoils.grudge_at(spawn["id"]) if i == 0 else {}
		if not held.is_empty():
			kind = String(held["kind"])
		var legend := GameState.spoils.legend_at(spawn["id"]) if i == legend_at else {}
		if not legend.is_empty():
			kind = Legends.kind(legend)
		# A spawn may stand at a level of its own, above its kinds' (PIX-253
		# step 8: the mountain road's, at the end of the Reach).
		var lifted := lift
		if spawn.has("level"):
			lifted = maxi(0, int(spawn["level"]) - int(Bestiary.monster(kind)["level"]))
		# The dice are thrown for it all the same, so the rest of the pack is
		# who it would have been.
		# Nor is one posted ever an elite: it stands in the way to be passed.
		# And one to a pack at most: two elite diggers of 585 health at the foot
		# of a stair felled a hero of their own level in 26 s.
		var elite: bool = GameState.roll.call() < elite_chance and not spawn.has("post") \
				and not pack.any(func(mate: Enemy) -> bool: return mate.fighter.get("elite", false))
		var who := {}
		if not held.is_empty():
			lifted += Grudge.lift(held["name"], int(Bestiary.monster(kind)["level"]) + lifted, GameState.hero.level)
			elite = false
			who = {"name": held["name"], "grudge": held["spawn"]}
		# A legend is an elite at the hero's level, beaten ground or not.
		if not legend.is_empty():
			lifted = Legends.lift(legend, GameState.hero.level)
			elite = true
			who = {"name": legend["name"], "legend": legend["id"]}
		var enemy := spawn_enemy(kind, cells[i], region, spawn["id"], elite, true, home, lifted, who)
		enemy.position = Packs.elbow_room(data, home, cells[i])
		enemy.reset_physics_interpolation()
		# What a region calls a kind (the mountain road's wolves are ash hounds).
		var called := String(Bestiary.region(region).get("called", {}).get(kind, ""))
		if called != "" and who.is_empty():
			enemy.fighter["name"] = Text.t("Elite %s") % called if enemy.fighter.get("elite", false) else called
		if Packs.of_the_night(spawn):
			enemy.fighter = Packs.by_night(enemy.fighter)
		# Someone an answer sent here leads the pack (PIX-623: Snikt, chased
		# off Brann's stores, with Brann's lunch).
		var guest := Choices.guest(spawn, GameState.progression) if i == 0 else {}
		if not guest.is_empty():
			enemy.fighter.merge({"name": guest["name"], "carries": guest["carries"]}, true)
		# One posted keeps to its spot, facing the way it guards.
		if spawn.has("post"):
			enemy.peace.feeding = true
			enemy.peace.post = spawn["post"]
			enemy.facing = spawn["post"]
		if asleep:
			enemy.peace.set_asleep(true)
		pack.append(enemy)
	_settle(spawn, pack)
	pack_alive[spawn["id"]] = cells.size()


## A mimic's chest shudders before it bites (PIX-142): a beat to step back,
## then it bursts out beside the chest, nearest the hero, already hunting.
func mimic_wakes(sprite: Sprite2D, chest: Dictionary) -> void:
	var visit: MapView = world.view
	var rest := sprite.position
	var shudder := sprite.create_tween()
	for i in 7:
		shudder.tween_property(sprite, "position:x", rest.x + (1.0 if i % 2 == 0 else -1.0), 0.07)
	shudder.tween_property(sprite, "position:x", rest.x, 0.07)
	await shudder.finished
	if world.view != visit:
		return
	ChestsLayer.show_chest(sprite, true)
	Sound.play("chest_open")
	Sound.play("mimic_wake")
	var at := Vector2i(int(chest["x"]), int(chest["y"]))
	var ambush := Vector2i(-1, -1)
	for step: Vector2i in [Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i(-1, 1), Vector2i(1, 1)]:
		var cell := at + step
		if not world.map.is_walkable(cell) or cell == world.player_cell:
			continue
		if ambush.x < 0 or cell.distance_to(world.player_cell) < ambush.distance_to(world.player_cell):
			ambush = cell
	if ambush.x < 0:
		ambush = world.player_cell + Vector2i.RIGHT
	var mimic := spawn_enemy("mimic", ambush, world.map.region_at(ambush), "", false, true)
	# It bites what woke it, however strong (PIX-251).
	mimic.woken = true
	world.fx.appear(mimic)
	mimic.notice()


## Whether a monster may notice the hero now (PIX-142): not in the moment
## after an arrival, only close by, only where the player can see it (on
## screen, above the dock) and only with nothing solid between them.
func can_notice(enemy: Node) -> bool:
	if GameClock.played() - arrived_at < float(Packs.rules()["graceSeconds"]):
		return false
	var at: Vector2 = enemy.global_position
	# Nor one in the air, on their dragon.
	if world.player.aloft:
		return false
	# At its meal or asleep by its fire (PIX-252), only a hero at arm's length.
	if (enemy.peace.feeding or enemy.peace.asleep) and at.distance_to(world.player.global_position) > MapView.TILE * 1.5:
		return false
	if guarded(enemy as Enemy):
		return false
	if not Packs.within_notice(at, world.player.global_position) or not world.camera_rig.in_view(at):
		return false
	if _awed(enemy as Enemy):
		return false
	# In the night watch's slippers, only from half as far.
	if at.distance_to(world.player.global_position) > Packs.tiles("noticeTiles") / 2.0 and HeroRules.passives(GameState.hero, GameState.pack)["softStep"]:
		return false
	if not Packs.can_see(world.map, Vector2i((at / MapView.TILE).floor()), Vector2i((world.player.position / MapView.TILE).floor())):
		return false
	# Nor, by night, with an owl about, from as far as it would.
	return world.pet == null or not world.pet.hushes(at)


## Whether a beast lets the king of beasts by: nor does a mate's shout bring it,
## only a blow (call_pack).
func _awed(enemy: Enemy) -> bool:
	return world.friends().any(func(friend: Companion) -> bool: return friend.awes(enemy))


## Whether a named foe sits its throne while its guards (its `guards`, a
## spawn's id) still stand to fight (PIX-693): the Hollow King rises once
## they are down, or once he is struck. Guards that run hold nobody.
func guarded(enemy: Enemy) -> bool:
	if not enemy.named.has("guards"):
		return false
	return _standing().get(enemy.named["guards"], []).any(func(guard: Enemy) -> bool: return guard.state != EnemyState.FLEE)


## A named foe met for the first time, by its id: its entrance begins at the
## next frame, never inside the tick it noticed the hero in.
var _enters := 0


func _make_entrance() -> void:
	var foe := instance_from_id(_enters) as Enemy
	_enters = 0
	# Nor while a door takes the hero elsewhere: the foe goes with the place.
	if foe == null or foe.is_queued_for_deletion() or foe.dying or foe.stood_down or world.player.dead or world.crossing.passing:
		return
	var entrance := BossEntrance.new()
	entrance.world = world
	entrance.enemy = foe
	world.add_child(entrance)


## Something has seen the hero: a growl (SFX.bump), not more than once a beat.
func on_enemy_noticed(enemy: Node) -> void:
	var now := GameClock.played()
	if fights_like_boss(enemy):
		boss_noticed_at = now
		_met_alone()
	# Held while a boss makes its entrance (PIX-341: Hud.hint).
	world.hud.hint("dodge")
	# Then the weapon's rhythm and the last-instant roll, a fight apart (PIX-693).
	world.hud.hints.hint_craft()
	# A named monster or a boss roars (PIX-158, PIX-210); anything else bumps.
	if fights_like_boss(enemy):
		Sound.play("boss_sighted")
	elif now - noticed_at > 1.5:
		Sound.play(Sound.of_family("foe_noticed", String(enemy.fighter["id"])))
	noticed_at = now
	hunted_at = now
	hunted_by_boss = hunted_by_boss or fights_like_boss(enemy)
	if enemy.fighter.has("named"):
		world.messages.log_fight(Hunts.named(enemy.fighter["named"])["seen"])
		if BossEntrance.due(enemy as Enemy):
			_enters = enemy.get_instance_id()


## Before a boss, whatever pack was at the hero's heels turns back: one run
## past in the Captain's hall made his fight theirs too. Whoever he calls
## himself is of no pack, and one the hero has just struck stays in it.
func _met_alone() -> void:
	for mob: Enemy in get_tree().get_nodes_in_group("mobs"):
		if mob.spawn_id != "" and mob.hunting and not mob.dying and not mob.boss_like and not mob.route.bound():
			mob.enter(EnemyState.HOMEWARD)


## A monster far below the hero has seen them and runs (PIX-251): a yelp,
## not more than once a beat, and the first time a hint that says why. It
## is no fight: the fight's clock isn't wound (the music stays the place's),
## no growl, no word of dodging.
func on_enemy_frightened(_enemy: Node) -> void:
	var now := GameClock.played()
	fled += 1
	world.hud.hint("fright")
	if now - frightened_at > 1.5:
		Sound.play("foe_fright")
	frightened_at = now


## Where `enemy` stands in the ring round the hero (PIX-377, Packs.ring), or
## Vector2.INF when it is in none: the hunters within the ring's reach,
## bosses and named monsters aside, two or more of them. Worked out once a
## physics tick for all; a spot a wall stands between goes round the hero
## to an open one (Packs.spread, PIX-459), and while the hero stands and the
## pack is the same, each keeps its own (PIX-463).
func ring_spot(enemy: Node) -> Vector2:
	var tick := Engine.get_physics_frames()
	if tick != _ring_tick:
		_ring_tick = tick
		var before := _ring
		var placed := _places
		_ring = {}
		_places = {}
		var hero: Vector2 = world.player.global_position
		var reach := float(Packs.rules()["ring"]["reachTiles"]) * MapView.TILE
		var hunters: Array[Node] = []
		var at: Array[Vector2] = []
		var presses: Array[bool] = []
		for mob in get_tree().get_nodes_in_group("mobs"):
			if mob.in_ring() and mob.global_position.distance_to(hero) <= reach:
				hunters.append(mob)
				at.append(mob.global_position)
				presses.append(not (mob as Enemy).waits_in_ring)
		if hunters.size() > 1:
			# PIX-463: the hero standing and the pack the same, last tick's spots
			# and places.
			var last: Array[Vector2] = []
			var was: Array[Vector2] = []
			if hero == _ring_hero and before.size() == hunters.size() and hunters.all(func(mob: Node) -> bool: return before.has(mob)):
				for mob in hunters:
					last.append(before[mob])
					was.append(placed[mob])
			var places := Packs.ring(hero, at, presses)
			var spots := Packs.spread(world.map, hero, places, preload("res://scripts/player.gd").BODY_AT, last, was)
			for index in hunters.size():
				_ring[hunters[index]] = spots[index]
				_places[hunters[index]] = places[index]
		_ring_hero = hero
	return _ring.get(enemy, Vector2.INF)


## Where `enemy` belongs in the ring round the hero (Packs.ring: pressing in
## at its `near` or waiting at its `far`), before Packs.spread sends it round
## a wall or squeezes it nearer in; Vector2.INF when it is in none. Who is
## pressing in is told by this, not by its spot (PIX-691: a waiting foe
## squeezed to 12 px counted as pressing and charged).
func ring_place(enemy: Node) -> Vector2:
	ring_spot(enemy)
	return _places.get(enemy, Vector2.INF)


## The nearest foe hunting the hero now: who fells them, when they fall.
func _nearest_hunting() -> Enemy:
	var nearest: Enemy = null
	var hero: Vector2 = world.player.global_position
	for enemy: Enemy in get_tree().get_nodes_in_group("mobs"):
		if not enemy.hunting or enemy.dying or enemy.is_queued_for_deletion():
			continue
		if nearest == null or enemy.global_position.distance_squared_to(hero) < nearest.global_position.distance_squared_to(hero):
			nearest = enemy
	return nearest


## The level of the foe that fells the hero now, 0 when none does.
func feller_level() -> int:
	var nearest := _nearest_hunting()
	return 0 if nearest == null else Bestiary.level_of(nearest.fighter)


## The foe that fells the hero now (PIX-622) as {spawn, kind}; {} when that is
## no pack's (a boss, a named monster, a mimic) or the week's legend (PIX-641),
## whose gold a fall still loses.
func feller() -> Dictionary:
	var nearest := _nearest_hunting()
	# Nobody on a deep floor keeps a grudge (PIX-643): the floor is gone by
	# morning, and the gold with it.
	if nearest == null or nearest.spawn_id == "" or fights_like_boss(nearest) or Depths.below(world.map.id) > 0 or nearest.fighter.has("legend"):
		return {}
	return {"spawn": nearest.spawn_id, "kind": String(nearest.fighter["id"])}


## A boss or a named monster (PIX-156): the boss's music plays.
func fights_like_boss(enemy: Node) -> bool:
	return Bestiary.fights_like_boss(enemy.fighter)


## Whether a foe wears a name over its head (a named monster, the week's
## legend, the one keeping the hero's gold): its words come before its pack's.
func plated(enemy: Node) -> bool:
	return (enemy as Enemy).drawing.name_plate != null


## Whether a foe still stands on the map (PIX-462: the roll's tip is about
## them, and came up once the hounds were dead): one dying or going with the
## map left behind is none.
func about() -> bool:
	for enemy in get_tree().get_nodes_in_group("mobs"):
		if not enemy.dying and not enemy.is_queued_for_deletion():
			return true
	return false


## Every label over a foe's head that shows now, in the world
## (EnemyDrawing.labels): the HUD's card stands clear of them.
func labels() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for enemy: Enemy in get_tree().get_nodes_in_group("mobs"):
		if not enemy.dying and not enemy.is_queued_for_deletion():
			out.append_array(enemy.drawing.labels())
	return out


## The boss or named monster hunting the hero now, or null: while one is,
## there's no leaving the place (PIX-232).
func boss_hunting() -> Node:
	if is_instance_valid(yielding):
		return yielding
	for enemy in get_tree().get_nodes_in_group("mobs"):
		if enemy.hunting and not enemy.dying and fights_like_boss(enemy):
			return enemy
	return null


## A fight is on: something has hunted the hero in the last few seconds
## (`linger`: the music's, or CALM_S for what waits out a fight).
func in_fight(linger := COMBAT_LINGER_S) -> bool:
	return GameClock.played() - hunted_at < linger


## A monster fell: the web's victory pays out, and the last of a spawn's pack
## clears that spawn until the hero leaves the map.
func on_enemy_died(enemy: Node) -> void:
	kills += 1
	var cleared := ""
	if enemy.spawn_id != "":
		pack_alive[enemy.spawn_id] = pack_alive.get(enemy.spawn_id, 1) - 1
		if pack_alive[enemy.spawn_id] <= 0:
			cleared = enemy.spawn_id
	# The one that kept a fall's gold gives it back and half again (PIX-622),
	# in its own gold as a goblin's snatch, so it flies to the hero.
	var owed := GameState.spoils.settle_grudge(String(enemy.fighter.get("grudge", "")))
	if owed > 0:
		enemy.add_gold(owed)
		Sound.play("bounty_slain")
		# Said as its gold flies, before a fall can come (PIX-634: waiting out
		# the fight, it showed under the waking line, as if the fall's toll
		# came back).
		world.messages.log_fight(Text.t("%s had your gold. It's yours again, and half as much besides.") % enemy.fighter["name"])
	var floor_level := Bestiary.wild_drop_floor(enemy.region, enemy.fighter) if enemy.region != "" else 1
	var gear_before := GameState.pack.gear.size()
	# Its XP, gold and drops float up from where it fell (PIX-245); the log
	# keeps only what the world doesn't show. The Kings' Vault forges its
	# gear deep, a tier a floor or two (PIX-257).
	# The purse keeps quiet for it: its coins ring as they land (PIX-492),
	# not before one has flown; with Reduce motion burst_gains rings once.
	# Either way off the game's dice, so the setting never moves them.
	world.soundscape.quiet_gold = true
	var won := GameState.spoils.defeat_monster(enemy.fighter, enemy.region, cleared, floor_level, Depths.forged(world.map.id))
	world.soundscape.quiet_gold = false
	if world.pet != null:
		world.pet.sent_for(enemy)
	# The week's legend pays its prize where it falls, with the kill, and is
	# the news after it (PIX-641).
	var prize := GameState.spoils.slay_legend(String(enemy.fighter.get("legend", "")), Bestiary.level_of(enemy.fighter))
	if not prize.is_empty():
		Gains.merge(won["gains"], prize)
		Sound.play("bounty_slain")
		world.messages.log_fight(Text.t("%s is a legend no more. The village will want to hear it all.") % enemy.fighter["name"])
	# Its count, a level, a bounty: they wait out the fight (PIX-334).
	# What the kill won is said where it fell, or not at all (PIX-608).
	world.messages.log_lines(won["lines"], true, true)
	# They burst out of it and fly to the hero, the float counting up as
	# they land (PIX-492); all of it is paid already.
	world.fx.burst_gains(won["gains"], enemy.global_position, fights_like_boss(enemy))
	if enemy.has_meta("prologue"):
		world.messages.flash(GameState.questing.prologue_pouch())
	# The last of this beat's wave of the night's foes: on to the next beat
	# (a hound outliving its beat is no ember: Stage.wave_left).
	var night := GameState.progression.prologue
	if enemy.get_meta("prologue_wave", -1) == night and Stage.wave_left(get_tree().get_nodes_in_group("mobs"), night, enemy).is_empty():
		world.messages.flash(GameState.questing.prologue_wave_cleared())
	# One of the Night of Bells' embers (PIX-253 step 9): the night counts them.
	if enemy.has_meta("bells_wave"):
		world.night.ember_fell(enemy)
	if enemy.fighter.has("named"):
		Sound.play("bounty_slain")
		var relic := Relics.kept_by(String(enemy.fighter["named"]))
		var own := String(Hunts.named(String(enemy.fighter["named"])).get("drop", ""))
		var had := FourGifts.had_by(String(enemy.fighter["named"]))
		# Seen going to the pack: where it lay, or near the hero when that is out
		# of sight (the Seam Warden's heap, the hero across the hall at its wall).
		var lay: Vector2 = enemy.global_position
		if not world.camera_rig.in_view(lay):
			lay = world.player.global_position.move_toward(lay, KEPT_IN_SIGHT)
		if had != "":
			world.fx.loot.keepsake(had, lay)
		elif Catalog.is_unique(own):
			world.fx.loot.keepsake(own, lay)
		elif relic != "" and not GameState.settings.reduce_motion:
			world.fx.loot.keepsake(relic, lay)
		# A region dungeon's boss down: its shortcut out opens (PIX-255), and
		# a way out where it fell when that's far from it (PIX-292), once it
		# has finished falling (PIX-339).
		world.delve.open_shortcut(Vector2i((enemy.position / MapView.TILE).floor()), enemy)
	if GameState.pack.gear.size() > gear_before:
		# A drop rings by its rarity (PIX-413, PIX-492): an epic piece rings
		# out, a fine one chimes, a common one says nothing.
		var rarity := String(GameState.pack.gear[-1].get("rarity", "common"))
		var epic := rarity == "epic"
		if rarity != "common":
			Sound.play("rare_drop" if epic else "loot_drop")
	if cleared != "" and boss_hunting() == null:
		# About this map's pack: never said after a fall in the inn (PIX-634),
		# nor of one that fell in a great foe's fight: it waited for its end, and
		# came under « Warm at last » as if another Rimefang were on its way.
		# Twice and no more: it came after every pack of a cave, where the
		# hero was reading their health.
		for time: String in ["pack_scattered", "pack_scattered:2"]:
			if not GameState.has_seen(time):
				GameState.mark_seen(time)
				world.messages.log_lines([Text.t("Pack scattered: another comes after a long walk or a night's rest.")], true, true)
				break


## A named foe stands down rather than falls (PIX-255: the Hollow Captain,
## low enough at last to hear Maren's line). The fight's music hushes and
## what it says plays out (combat.json's `yields`: the line read to him,
## Oskar's shield given up); then it's paid as a fall is - its keepsake,
## its named hunt and the main quest's step, the dungeon's shortcut, the
## settlers it brings home - a card names the moment, and it lies down. Nobody
## was slain: no slayer's edge for it, and no kill in the bestiary.
func stood_down(enemy: Node) -> void:
	# The Night of Bells' dragon stands down at dawn (PIX-253 step 9): the
	# night plays what comes of it - the dawn, the collar, the day.
	if enemy.has_meta("bells"):
		world.night.dragon_spent(enemy)
		return
	hunted_by_boss = false
	Sound.stop_music()
	world.soundscape.hush(BOSS_HUSH_S)
	yielding = enemy
	# Whoever followed it into the fight goes home: a mammoth stamped on the
	# hero through Rimefang's last words.
	for mob: Enemy in get_tree().get_nodes_in_group("mobs"):
		if mob != enemy and mob.hunting and not mob.dying:
			mob.enter(EnemyState.HOMEWARD if EnemyState.allowed(mob.state, EnemyState.HOMEWARD) else EnemyState.IDLE)
	var visit: MapView = world.view
	await get_tree().create_timer(STAND_DOWN_BEAT, false).timeout
	if not is_instance_valid(enemy) or world.view != visit:
		yielding = null
		return
	var said := Hunts.standing_down(String(enemy.fighter.get("named", "")))
	# By id: a lambda's captured foe, freed, is an engine error at the call.
	var yielded := enemy.get_instance_id()
	var heard := func(_who: String) -> void:
		yielding = null
		var foe := instance_from_id(yielded) as Node
		if foe == null:
			return
		stood += 1
		if said.has("seen"):
			GameState.mark_seen(String(said["seen"]))
		foe.fighter["spared"] = true
		on_enemy_died(foe)
		world.hud.cards.title_card(String(said.get("card", Text.t("Stood down"))), String(said.get("line", "")))
		world.messages.make_way()
		Sound.play("stood_down")
		# One that sleeps there from now on is its room's to draw.
		if said.get("sleeps", false):
			foe.queue_free()
		else:
			foe.wounds.lie_down()
	var lines: Array = Garrison.signed(String(enemy.fighter.get("named", "")), said.get("lines", []), GameState.progression)
	if lines.is_empty():
		heard.call("")
		return
	GameState.dialogue_closed.connect(heard, CONNECT_ONE_SHOT)
	world.fx.drop_numbers()
	var box := preload("res://scripts/dialogue_box.gd").new()
	box.npc = {"id": String(enemy.fighter["named"]), "name": String(enemy.fighter["name"]), "lines": lines}
	# Nobody to ask again once they lie down (PIX-671: Esc on the Hollow
	# Captain's first line laid him down unheard, Oskar's shield unexplained).
	box.must_hear = true
	world.add_child(box)


## A boss falls (PIX-210): the world slows a moment, shakes and flashes
## white, and the music cuts so the victory sting rings out alone.
## Its fall is the hero's moment (PIX-232): a title over the world, and the
## boss slayer's edge for a while.
func boss_fell(boss: Node) -> void:
	bosses_fallen += 1
	GameState.spoils.slay_boss()
	# One that kept a relic: what it leaves, said here and not among the lines
	# that follow (nineteen seconds later, or never to who took the way up).
	var prize := Relics.kept_by(String(boss.fighter.get("named", "")))
	# One of the Vault's: the stolen thing it sat on, home by the next post.
	var fallen := String(Hunts.named(String(boss.fighter.get("named", ""))).get("fallen", ""))
	if fallen == "":
		fallen = Text.t("%s is no more.") % boss.fighter["name"] if prize == "" else Text.t("%s leaves you %s!") % [boss.fighter["name"], Catalog.item_name(prize)]
	else:
		world.messages.log_lines([Text.t("Fafnyr will send it up with the morning's post.")], true)
	world.hud.cards.title_card(Text.t("Victory"), fallen)
	world.messages.make_way()
	world.messages.log_lines([Text.t("Boss slayer: +%d%% damage for %d minutes.") % [roundi(Spoils.SLAYER_DAMAGE * 100), roundi(Spoils.SLAYER_SECONDS / 60.0)]], true)
	Sound.stop_music()
	world.soundscape.hush(BOSS_HUSH_S)
	hunted_by_boss = false
	Sound.play("boss_down")
	world.camera_rig.shake(8.0, 0.6)
	if GameState.settings.reduce_motion:
		return
	world.camera_rig.hit_stop(BOSS_SLOW_S, BOSS_SLOW)
	var flash := ColorRect.new()
	flash.color = Color(1, 1, 1, 0.75)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.position = -world.hud.root.offset
	flash.size = Touch.view_size(world)
	world.hud.root.add_child(flash)
	var fade := flash.create_tween().set_ignore_time_scale(true)
	fade.tween_property(flash, "color:a", 0.0, 0.45)
	fade.tween_callback(flash.queue_free)
