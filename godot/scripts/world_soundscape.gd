class_name Soundscape
extends Node
## areas: town field
## What the hero hears (Solid Ground, PIX-260: moved out of world.gd as it
## was): the place's theme, the fight's or the boss's while something hunts
## the hero, the Night of Ash's own while it runs (PIX-498), a fallen boss's
## silence; the place's ambience, birds or crickets, the town's chatter,
## fire close by, wind or rain underneath
## (PIX-158, PIX-224), or the place's own bed from the packs (PIX-413); and
## coins, hurts and heals as they happen. The fight's clock it reads (and
## keeps) is Foes': hunted_at, hunted_by_boss.

var world: World
## Sound's view of the hero: what changed is heard (coin, heal, hurt).
var heard_gold := 0
var heard_hp := 0
## A kill's gold is paid in silence while this is set: its coins tick as
## they land instead (PIX-492, Foes.on_enemy_died).
var quiet_gold := false
## Until when the music keeps quiet after a boss falls (PIX-210).
var hushed_until := 0.0
## Seconds until the soundscape is looked at again (PIX-158).
var soundscape_left := 0.0
## Open-air maps too high and cold for birdsong: wind instead (PIX-169).
const WINDY_MAPS := ["frostgate"]
## Places no songbird sings in (PIX-413: Saltmere and Fernoir had them).
const SONGLESS := ["coast", "ash", "frost", "market"]
## The place's own bed keeps quiet now, as the birds do (PIX-413).
var hushed := false
## How hard it must rain before the rain is heard over the birds.
const RAIN_HEARD := 0.3
## A snowfall this thick hushes even the square.
const SNOW_HEARD := 0.6
## Geese go over now and then of an autumn day: how likely at one look at the
## sky (two a second), how many calls they are heard by, how much under a duck's
## and how much lower.
const GEESE_CHANCE := 0.012
const GEESE_CALLS := 5
const GEESE_DB := -9.0
const GEESE_PITCH := 0.72
## The calls still to come, and dice of its own: a sound never moves a fight's.
var _geese := 0
var _dice := RandomNumberGenerator.new()
## What a winter's snow lies on underfoot.
const SNOWY := ["grass", "forest", "flowers", "crops", "marsh"]


## Hears gold and health change from here on, starting from what they are.
func listen() -> void:
	heard_gold = GameState.pack.gold
	heard_hp = GameState.hero.hp
	GameState.gold_changed.connect(hear_gold)
	GameState.hp_changed.connect(hear_hp)
	GameState.loaded.connect(func() -> void:
		heard_gold = GameState.pack.gold
		heard_hp = GameState.hero.hp
	)


## Looks at the soundscape again at once (a new place).
func listen_again() -> void:
	soundscape_left = 0.0


## The music keeps quiet for `seconds` (a boss has fallen).
func hush(seconds: float) -> void:
	hushed_until = GameClock.played() + seconds


## Gold that grows rings (SFX.coin); health heard rising or falling.
func hear_gold(gold: int) -> void:
	if gold > heard_gold and not quiet_gold:
		Sound.play("coin_gain")
	heard_gold = gold


func hear_hp(hp: int, _max_hp: int) -> void:
	if hp < heard_hp:
		Sound.play("hurt")
	# Health trickling back at rest (PIX-206) mends in silence.
	elif hp > heard_hp + GameState.upkeep.rest_mend():
		Sound.play("heal")
	heard_hp = hp


## The place's theme, or the fight's while anything hunts the hero (and a
## few seconds after), the boss's when a boss does; and the place's weather.
func refresh() -> void:
	if not GameState.title_seen and not HarnessFlags.given().has("--screenshot"):
		return  # the title plays its own
	var now := GameClock.played()
	for enemy in get_tree().get_nodes_in_group("mobs"):
		if enemy.hunting and not enemy.dying:
			world.foes.hunted_at = now
			world.foes.hunted_by_boss = world.foes.hunted_by_boss or world.foes.fights_like_boss(enemy)
			var brain := enemy.brain as EliteBrain
			world.foes.boss_raised = world.foes.boss_raised or (brain != null and brain.acted)
			# A boss on the hunt has its bar across the top (PIX-210).
			if world.foes.fights_like_boss(enemy) and not world.hud.boss_bar.following():
				world.hud.boss_bar.follow(enemy)
	var fight := ""
	if now - world.foes.hunted_at < Foes.COMBAT_LINGER_S:
		fight = "battle"
		# A second act takes the last battle's track.
		if world.foes.hunted_by_boss:
			fight = "dragon" if world.foes.boss_raised else "boss"
	else:
		world.foes.hunted_by_boss = false
	if not world.foes.hunted_by_boss:
		world.foes.boss_raised = false
	# A fallen boss's silence holds a moment before the place's music.
	if now >= hushed_until and (Sound.track != "victory" or fight != ""):
		# The hall has the inn's own, the feast's, on the evening of the four gifts and at a banquet.
		var room := "town_inn" if FourGifts.on_in(world.map.id, GameState) or BanquetHall.on_in(world.map.id, GameState) else heard(world.map.id, world.player_cell)
		Sound.play_track(Sound.track_for(room, fight, GameState.progression.prologue != Prologue.DONE))
	# The soundscape changes slowly: twice a second is plenty.
	soundscape_left -= get_process_delta_time()
	if soundscape_left <= 0.0:
		soundscape_left = 0.5
		# By the ground underfoot, the Reach's ash or its marsh (PIX-413); a
		# shower heard, running water near (PIX-414).
		Sound.set_ambience(place_at(world.map, world.player_cell))
		Sound.set_extras(_soundscape())
		var windy: bool = world.map.style == "cave" or world.map.id in WINDY_MAPS
		# The Kings' Vault breathes the deeper wind (PIX-257): a dungeon's own.
		var bed := Depths.wind(world.map.id) if windy or Sound.place == "autumn" or snowed_in() else ""
		_hear_geese()
		# In the storm up to the Frostgate, nothing but wind; and when it has
		# dropped, nothing (Blizzard).
		if Blizzard.blows > 0.0 or Blizzard.open_sky > 0.0:
			Sound.set_bed("deepwind" if Blizzard.open_sky == 0.0 else "", true)
		else:
			Sound.set_bed("rain" if raining() else bed, hushed)


## What else the hero hears here (PIX-158): birds by day and crickets by
## night outdoors, the town talking by day once it has folk again, and fire
## close by - a camp's torch, the forge, the village burning on the Night of
## Ash.
func _soundscape() -> Array[String]:
	var out: Array[String] = []
	# The roofs the Night of Bells' embers set alight burn too (PIX-253 step
	# 9), and the crickets keep quiet all that night.
	var bells: int = GameState.progression.bells if world.map.id == "town" else Bells.NONE
	var burning: bool = world.map.id == "town" and (GameState.progression.prologue != Prologue.DONE or bells == Bells.EMBERS)
	var outdoors: bool = world.map.id == "town" or (PunyTerrain.is_outdoor(world.map.grid) and not world.map.id.begins_with("town_"))
	# The square's own bed with them, and before anyone is back (PIX-413); and the
	# talk stops while somebody the village fears goes by (Pebbles), or there is a dragon
	# on a chain at the end of the road (Finale).
	hushed = world.map.id == "town" and (burning or bells != Bells.NONE or GameState.town_tier() < 1 or Pebbles.side(GameState) == -2 \
			or Finale.leashed(GameState.progression))
	# The birds keep quiet in the rain.
	if outdoors and not burning and bells == Bells.NONE and Sound.place not in SONGLESS and not raining():
		out.append_array(_singers())
		# The packs' crowd bed is the square's talk where they're installed.
		if world.map.id == "town" and not hushed and not DayNight.is_night(GameState.world.steps) and Sound.takes_of("amb_town").is_empty():
			out.append("chatter")
	if Sound.place == "market":
		out.append("chimes")
		if Sound.takes_of("amb_town").is_empty():
			out.append("chatter")
	if burning or world.map.id in ["town_smith", "town_bakery"] or _near_camp_fire():
		out.append("fire")
	return out


## The place heard at `cell` of map `map_id`: the night market on the water is one of its own
## (a murmur, glass chimes in its key and the mystical theme) for as long as it is tied up.
static func heard(map_id: String, cell: Vector2i) -> String:
	return NightMarket.ISLE if NightMarket.lingers(map_id, cell) else map_id


## Who sings at this hour: birds by day, crickets by night; in spring the birds
## alone, in high summer the crickets from the afternoon on, in autumn the last
## of both, and nobody in winter.
func _singers() -> Array[String]:
	var out: Array[String] = []
	var night := DayNight.is_night(GameState.world.steps)
	var now := season()
	if not night and now != "winter":
		out.append("birds")
	if now not in ["winter", "spring"] and (night or (now == "summer" and DayNight.minute_of(GameState.world.steps) >= 14 * 60)):
		out.append("crickets")
	return out


## The season heard on the hero's map: "" where there is none, on the story's
## nights and in a run held to the plain one.
func season() -> String:
	for name: String in Seasons.NAMES:
		if Weather.of_season(world.map, name) >= 0.5:
			return name
	return ""


## Whether it snows here so thickly that nothing else is heard.
func snowed_in() -> bool:
	return world.atmosphere != null and world.atmosphere.snowfall > SNOW_HEARD


## Geese going over, high up, now and then of an autumn day.
func _hear_geese() -> void:
	if season() != "autumn" or DayNight.is_night(GameState.world.steps) or raining():
		_geese = 0
	elif _geese > 0:
		_geese -= 1
		Sound.play("goose", false, GEESE_PITCH, GEESE_DB)
	elif _dice.randf() < GEESE_CHANCE:
		_geese = GEESE_CALLS


## The step a foot makes on `tile`, under `over`: in winter, the snow that lies
## on the grass.
func step_on(tile: String, over: String) -> String:
	return Sound.step_for("snow") if tile in SNOWY and season() == "winter" else Sound.step_for(tile, over)


## A shower falling here now, enough to hear (PIX-224).
func raining() -> bool:
	return world.atmosphere != null and world.atmosphere.rain > RAIN_HEARD


## Where the hero's ears are on `map` at `cell` now (audio.json's "places"):
## the hero's own, or the map past a line, its sounds made ready ahead
## (Sound.warm_place, PIX-615).
func place_at(map: MapData, cell: Vector2i) -> String:
	var place := Sound.ambience_for(heard(map.id, cell), map.region_at(cell), DayNight.is_night(GameState.world.steps), raining() or rain_on_roof(map), Sound.near_river(map, cell))
	return "winter" if map == world.map and snowed_in() else Sound.in_season(place, season())


## A shower on the roof of a village house (PIX-414): the inn on a rainy
## night hears what falls on the village outside.
func rain_on_roof(map: MapData) -> bool:
	return Weather.under_roof(map) and Weather.rain_at(GameState.world.steps) > RAIN_HEARD


## A camp's fire within a few tiles of the hero.
func _near_camp_fire() -> bool:
	for cell: Vector2i in world.view.camps:
		if world.view.camps[cell]["kind"] == "fire" and Vector2(cell).distance_to(Vector2(world.player_cell)) <= 4.0:
			return true
	return false
