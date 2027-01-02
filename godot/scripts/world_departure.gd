class_name Departure
extends Node
## areas: travel rooms dungeon combat
## What takes the hero elsewhere: a way out they stepped on, the map screen's
## fast travel, their own house's door, and a fall, which wakes them at the
## inn; and what holds them back at a way out (a boss on the hunt, the Night
## of Bells, a gate the story keeps shut). Each ends on World.go, which does
## the going (Crossing).

## How long a new corner's bloom holds before it fades.
const NEW_CORNER_S := 1.5
## How long they lie in the inn's bed once back, the dark's opening (Fall.OPENS_S)
## and a moment more.
const ASLEEP_S := 1.3
## A boss that bars the way says so once in this long: a stair lies in more
## than one guardian's hall, and roll after roll of the fight ends on it.
const BARRED_S := 6.0

var world: World
## The way the story kept shut that last stopped the hero (`barred`: true
## for the mountain's gate, "vault" for the Kings' Vault's door, "pets" for the
## animals' room), for the
## harness's report.
var barred_said := ""
## When a boss last said it bars the way (GameClock.played).
var _barred_at := -BARRED_S


## By the way at `cell`. The lower stair leads to the deep as the day lays it
## now: the day may have turned since the map was drawn.
func take(cell: Vector2i) -> void:
	world.open_lower(world.map)
	use_portal(world.map.portals[cell])


## Through a portal the hero stepped on (or the harness sent them to): a
## door, a gate or a stair to another map. A gate the story keeps shut
## (`barred`: the mountain's until Maren's promise, the Kings' Vault's until
## the dragon is freed) holds the hero before it.
func use_portal(target: Dictionary) -> void:
	# No running from a boss: the way out holds until it falls.
	var boss := world.foes.boss_hunting()
	if boss != null:
		bar_the_way(boss)
		return
	# The crown's march goes one way.
	if Ascent.running(GameState.progression):
		March.take(world, target)
		return
	# Every way out of town is shut on the Night of Bells.
	var barred := world.night.barred()
	if barred != "":
		step_back()
		world.messages.flash(barred)
		return
	if target["kind"] != "map":
		return
	# The mountain's gate, shut since the Night of Ash until Maren's promise
	# opens it on the road up to Morvax's forge, and the Kings' Vault's door
	# under the summit, shut until the dragon is freed: the hero waits before
	# it.
	if Ways.barred(target, GameState.progression, GameState.settlement):
		step_back()
		world.messages.flash(Ways.barred_line(target))
		barred_said = "mountain" if target["barred"] is bool else str(target["barred"])
		return
	var next := world.load_map(target["mapId"])
	var arrival := Vector2i(int(target["x"]), int(target["y"]))
	# Facing into the new map, away from the way back, not into the rock or
	# the door they came out of: turned as the place changes.
	var turn := func() -> void: world.player.face(Ways.arrival_facing(next, arrival, world.map.id, world.player.facing))
	# The Vault's door opened the first time: Fafnyr shows the hoard he
	# hated, then the hero goes in.
	var first := Vault.first_word(target, GameState.progression)
	if first != "" and Finale.leashed(GameState.progression):
		# He isn't up there to say it, and the way is the same.
		GameState.mark_seen(first)
	elif first != "":
		step_back()
		world.stage.play_story(first, func() -> void: world.go(next, arrival, Passage.through(world.map, next), turn))
		return
	# A stair taken, down or up, or a cave's mouth: steps ringing in the stone.
	var at: Variant = world.map.portals.find_key(target)
	if at != null and Ways.kind_of(world.map, at) in ["stairs", "down", "cave"]:
		Sound.play("stairs")
	if await world.go(next, arrival, Passage.on_foot(world.map, next), turn):
		_show_new_corners()


## A boss on the hunt holds the way out: back a step, and told.
func bar_the_way(boss: Node) -> void:
	step_back()
	say_barred(boss)


## What `boss` holds the way out with, once in BARRED_S.
func say_barred(boss: Node) -> void:
	if GameClock.played() - _barred_at < BARRED_S:
		return
	_barred_at = GameClock.played()
	world.messages.flash(Text.t("%s is after you: no leaving until the fight is over.") % boss.fighter["name"])


## Back off a gate to the cell the hero came from.
func step_back() -> void:
	var back := world.player_cell - Vector2i(world.player.facing)
	if not world.map.is_walkable(back):
		return
	world.player_cell = back
	world.player.position = MapView.center(back)
	world.camera_rig.cut()
	world.last_player_position = world.player.position
	GameState.move_to(world.map, back, world.player.facing)


## Fast travel from the map screen; the waypoint is already usability-checked.
## The map and the place left dissolve into where it lands, as a door does.
func travel_to(waypoint: Dictionary) -> void:
	# Not on the Night of Bells: the square needs the hero.
	if world.night.barred() != "":
		world.messages.flash(world.night.barred())
		return
	if Waypoints.shut(world.map.id):
		world.messages.flash(Waypoints.shut_line())
		return
	if Loads.on_back(GameState.post) != "":
		world.messages.flash(Loads.doc()["road"])
		return
	world.hud.hints.hint_learnt("way_back")
	Sound.play("travel")
	var arrival := Vector2i(int(waypoint["arrival"]["x"]), int(waypoint["arrival"]["y"]))
	var next := world.map if waypoint["mapId"] == world.map.id else world.load_map(waypoint["mapId"])
	var there := world.go.bind(next, arrival, Passage.through(world.map, next))
	if world.pet == null or not world.pet.carries_off(there):
		there.call()


## Into the bought house, at its door (E on the door, or walking into it).
func enter_house() -> void:
	var house := world.load_map("town_house")
	if await world.go(house, house.spawn, Passage.DOOR):
		world.hud.hint("house")
		_show_new_corners()


## What the hero bought at Odo's since they were last home, shown once as
## they walk into the room it is laid in: a gold bloom over each corner redone,
## the sound of a thing built, and their names on the plate.
func _show_new_corners() -> void:
	if not RoomArt.at_home(world.map.id):
		return
	var corners: Dictionary = world.view.room.get("corners", {})
	var fresh := GameState.household.unseen().filter(func(id: String) -> bool: return corners.has(id))
	if fresh.is_empty():
		return
	var names: Array[String] = []
	for id: String in fresh:
		names.append(String(Town.improvement_step(id, GameState.household.improved(id)).get("name", "")))
		var cells: Array = corners.get(id, [])
		if not cells.is_empty():
			var middle := Vector2.ZERO
			for cell: Vector2i in cells:
				middle += MapView.center(cell)
			world.fx.skill_flash(middle / cells.size() + world.view.offset, UiStyle.GOLD, true, null, NEW_CORNER_S)
	Sound.play("rebuild")
	world.messages.flash(Text.t("New at home: %s.") % Text.listed(names))
	GameState.household.have_seen(fresh)


## The hero has fallen: they wake at the inn, healed.
func on_player_died() -> void:
	# Who did it, while it still stands there (it keeps the toll).
	var by := world.foes.feller()
	var level := world.foes.feller_level()
	var among_ours := world.foes.fought != "" and not get_tree().get_nodes_in_group(&"company").is_empty()
	# The web's music hushed under the inn's build (Sound.hush). Both timers
	# wait out a screen: running through a pause, they built the inn under
	# the Night of Bells' dawn or a foe's last words and freed the foe those
	# were about.
	var fall := Fall.over(world)
	# In the storm up to the Frostgate they wake by the last fire they lit.
	var storm := Blizzard.here(world)
	var climbing := storm != null and not storm.dropped
	var lies := Fall.LIES_S + (0.0 if world.night.running() else Fall.CLOSES_S)
	get_tree().create_timer(lies - Sound.HUSH_S, false).timeout.connect(Sound.hush)
	# Where they will wake is drawn ahead while they lie there, not in the
	# frame they wake in; the Night of Bells sets its own scene.
	var ahead: Dictionary = {} if world.night.running() or climbing else Upkeep.waking(GameState.progression.prologue, Town.done_projects(GameState.settlement), Crowning.lives_in_castle(GameState.settlement))
	var place: MapData = null if ahead.is_empty() else world.load_map(ahead["mapId"])
	if place != null:
		world.arrival.draw_ahead(place, Vector2i(ahead["x"], ahead["y"]))
	await get_tree().create_timer(Fall.LIES_S, false).timeout
	# A named foe standing down is heard out and paid before the hero wakes
	# elsewhere (Foes.stood_down).
	while is_instance_valid(world.foes.yielding):
		await get_tree().process_frame
	# Raised meanwhile (the Night of Bells' dawn, Night._raise): no waking.
	if not world.player.dead:
		fall.open()
		world.arrival.drop_ahead()
		return
	# One in a night that is only told ends the telling.
	if GameState.told != "" and GameState.progression.bells != Bells.DAWN:
		await fall.close()
		await RetellFeature.back(world, "fell")
		fall.open()
		return
	# A fall on the Night of Bells wakes in the inn's doorway, the beat set
	# out again.
	if world.night.running():
		fall.open()
		world.night.hero_fell()
		return
	await fall.close()
	if climbing:
		storm.hero_fell()
		fall.open()
		return
	# Defeat is forgiving: wake at the inn, healed, purse intact.
	var inn: Dictionary = GameState.upkeep.wake_at_inn(world.map.region_at(world.player_cell), by, among_ours, level)
	var bed := Vector2i(inn["x"], inn["y"])
	# Elsewhere than was drawn ahead (the story moved on meanwhile): built now.
	if place == null or inn["mapId"] != ahead["mapId"] or bed != Vector2i(ahead["x"], ahead["y"]):
		place = world.load_map(inn["mapId"])
	var led := Waypoints.lead_back(Routes.every_waypoint(GameState.settlement).filter(MapPlaces.is_open), world.map.id)
	# Whatever bed stands there by now: the great one, four cells wide, lay over the cell
	# where one got up from the straw, and held the hero (Tom, in the castle).
	bed = Ways.standing(place, bed)
	world.go(place, bed, Passage.CUT)
	world.player.respawn(MapView.center(bed))
	world.last_player_position = world.player.position  # a respawn is not a walk
	if inn["woke"] in ["inn", "castle"]:
		_wake_in_bed()
	else:
		world.player.drawing.rise()
	fall.open()
	if led:
		world.hud.hint("way_back")


## In the bed, the inn's or their own, beside the cell they get up on, the covers up to their
## chin, until the dark has opened, or the player does anything at all.
func _wake_in_bed() -> void:
	var hero := world.player
	var bed: Dictionary = world.view.room["pieces"].filter(func(piece: Dictionary) -> bool: return String(piece["name"]).begins_with("bed_"))[0]
	var asleep := SleepScene.Lying.new(bed, HeroArt.abed(GameState.upkeep.hero_clad()))
	world.view.actors.add_child(asleep)
	hero.drawing.show_shadow(false)
	hero.sprite.hide()
	var up_at := GameClock.seconds() + ASLEEP_S
	while GameClock.seconds() < up_at and String(hero.sprite.animation).begins_with("idle"):
		await get_tree().process_frame
	# Gone with the inn, had they left it so soon.
	if is_instance_valid(asleep):
		asleep.queue_free()
	hero.drawing.show_shadow(not hero.dead)
	hero.sprite.show()
