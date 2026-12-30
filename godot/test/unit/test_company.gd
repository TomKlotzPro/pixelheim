extends GutTest
## Bram's chapter beside the hero (Company, Fought, Companion): when he asks,
## walks and goes home, that whoever needs him in Pixelheim always finds him,
## who a foe goes for, and that he falls and gets up but never dies.

const BRAM := "villager_bram"


class StillFoes extends Foes:
	func in_fight(_linger := 0.0) -> bool:
		return true


class QuietFx extends WorldFx:
	func _ready() -> void:
		pass

	func float_text(_text: String, _at: Vector2, _color: Color, _big := false, _who: Node2D = null, _rise := -1.0) -> void:
		pass

	func float_number(_value: int, _at: Vector2, _color: Color, _crit := false, _who: Object = null) -> void:
		pass

	func dust(_at: Vector2, _held := false) -> void:
		pass


## A named foe hunting the hero, that lets the companion in or doesn't.
class NamedFoe extends Enemy:
	var open := false

	func _ready() -> void:
		add_to_group("mobs")
		hunting = true
		fighter = Hunts.fighter("greymaw")
		named = Hunts.named("greymaw")
		set_physics_process(false)
		set_process(false)

	func lets_in() -> bool:
		return open


var _world: World
var _hero: Player


func before_each() -> void:
	GameState.new_game("Robin", "warrior")
	GameState.progression.prologue = Prologue.DONE


func after_each() -> void:
	GameState.new_game("Robin", "warrior")


func _at_his_chapter() -> ProgressionState:
	GameState.progression.hunted.assign(["tidecaller"])
	return GameState.progression


## A bare world with the hero in its middle and Bram beside them.
func _walking() -> Companion:
	_world = autofree(preload("res://test/bare_world.gd").new())
	_hero = autofree(preload("res://test/bare_hero.gd").new())
	add_child(_hero)
	_world.player = _hero
	_world.foes = autofree(StillFoes.new())
	_world.fx = autofree(QuietFx.new())
	var him := Companion.new()
	him.world = _world
	add_child_autofree(him)
	him.set_physics_process(false)
	_world.companion = him
	return him


# --- The chapter -----------------------------------------------------------------

func test_he_asks_in_his_chapter_and_no_other() -> void:
	var progress := GameState.progression
	assert_false(Company.asks(progress, GameState.settlement), "not before the Tidecaller")
	_at_his_chapter()
	assert_true(Company.asks(progress, GameState.settlement), "on the way to Blackiron")
	progress.hunted.append("seam_warden")
	assert_false(Company.asks(progress, GameState.settlement), "nor once the ingot is up")


func test_going_alone_costs_nothing_and_may_be_changed() -> void:
	var progress := _at_his_chapter()
	progress.companion = Company.ALONE
	assert_false(Company.asks(progress, GameState.settlement), "no mark, no first question again")
	var again := Company.question(progress, GameState.settlement, false)
	assert_eq(again["lines"], Company.data()["offer"]["again"], "he may still be asked")
	assert_eq(again["yes"], Company.data()["offer"]["yes"])
	progress.companion = Company.WITH
	assert_eq(Company.question(progress, GameState.settlement, false), Company.data()["home"], "and sent home as easily")


func test_he_walks_everywhere_but_home() -> void:
	var progress := _at_his_chapter()
	progress.companion = Company.WITH
	for map_id: String in ["overworld", "blackiron", "shafts_blackseam", "saltmere"]:
		assert_true(Company.walks_on(map_id, progress), map_id)
	for map_id: String in ["town", "town_inn"]:
		assert_false(Company.walks_on(map_id, progress), map_id)
	progress.bells = Bells.EMBERS
	assert_false(Company.walks_on("overworld", progress), "nor on the Night of Bells")


func test_whoever_needs_him_finds_him_at_his_wall() -> void:
	_at_his_chapter().companion = Company.WITH
	for festival: bool in [false, true]:
		for day in 14:
			var folk := Folk.on("town", GameState.progression, GameState.settlement, GameState.post, festival, day)
			assert_eq(folk.filter(func(who: Dictionary) -> bool: return who["id"] == BRAM).size(), 1, "day %d, festival %s" % [day, festival])


func test_everything_asked_of_him_is_in_pixelheim() -> void:
	assert_true(Company.in_town(String(Npcs.by_id(BRAM, [])["mapId"])), "he lives there")
	for person: Dictionary in Npcs.people():
		if person["id"] == BRAM:
			for map_id: String in person["maps"]:
				assert_true(Company.in_town(map_id), "%s: never waited for where he walks" % map_id)


## Healed lamps draw folk out from the village to see them, Bram among them
## (Lamps.visitors): not while he walks behind the hero.
func test_never_two_of_him_on_the_road() -> void:
	var progress := _at_his_chapter()
	var done := Town.done_projects(GameState.settlement)
	for place: String in Routes.places():
		var lamp := Routes.lamp_of(place)
		if not lamp.is_empty():
			done.append(String(lamp["work"]))
			GameState.post.lit[place] = -30
	GameState.settlement.projects.assign(done)
	var road := MapData.load_by_id("overworld")
	var folk: Folk = autofree(Folk.new())
	var out := {"": 0, Company.WITH: 0}
	for day in 60:
		GameState.world.steps = day * DayNight.DAY_CYCLE_STEPS + 100.0
		for word: String in out:
			progress.companion = word
			out[word] += folk.folk_of(road).filter(func(who: Dictionary) -> bool: return who["name"] == "Bram").size()
	assert_gt(out[""], 0, "he walks out to a lamp some mornings")
	assert_eq(out[Company.WITH], 0, "but not beside himself")


func test_his_goodbye_waits_for_the_seam_warden_and_leaves_a_rail() -> void:
	var progress := _at_his_chapter()
	progress.companion = Company.WITH
	assert_false(Company.leaving(progress))
	progress.hunted.append("seam_warden")
	assert_true(Company.leaving(progress))
	assert_eq(Company.mark("blackiron", progress), {}, "no rail yet")
	progress.companion = ""
	progress.story_seen.append("bram_home")
	assert_false(Company.leaving(progress))
	assert_ne(Company.mark("blackiron", progress), {}, "there once he has gone")
	assert_eq(Company.mark("overworld", progress), {}, "and nowhere else")


func test_his_rail_stands_on_open_ground_off_the_road() -> void:
	var map := MapData.load_by_id("blackiron")
	for cell in CompanionRail.cells():
		assert_true(map.is_walkable(cell), "%s open" % cell)
		assert_false(map.portals.has(cell), "%s no way out" % cell)
		assert_true(map.is_walkable(cell + Vector2i.UP), "%s read from the road" % cell)


func test_he_comes_back_from_a_save() -> void:
	_at_his_chapter().companion = Company.WITH
	GameState.mark_seen(Company.SAID % "road")
	var back := SaveCodec.from_file(SaveCodec.parse_json(SaveCodec.serialize(SaveCodec.to_file(GameState.to_dict()))))
	var kept := ProgressionState.from_dict(back)
	assert_eq(kept.companion, Company.WITH)
	assert_true(Company.SAID % "road" in kept.story_seen, "and says no line twice")


# --- What he says ------------------------------------------------------------------

func test_every_line_of_his_can_be_said_and_only_once() -> void:
	var says: Array = Company.data()["says"]
	assert_between(says.size(), 15, 20)
	var known := ["map", "region", "night", "rain", "foe", "named", "slipped", "rose", "helped", "together", "fell", "held", "idle"]
	var seen: Array = []
	for each: Dictionary in says:
		var when: Dictionary = each["when"]
		for key: String in when:
			assert_has(known, key, "%s: a thing CompanionTalk.now tells" % each["id"])
		if when.has("map"):
			assert_true(Depths.is_planned(when["map"]) or FileAccess.file_exists("res://assets/maps/%s.json" % when["map"]), "%s: a real map" % when["map"])
			assert_false(Company.in_town(when["map"]), "where he walks")
		assert_eq(Company.line(when, seen).get("id"), each["id"], "said when it holds")
		seen.append(Company.SAID % each["id"])
		assert_ne(Company.line(when, seen).get("id"), each["id"], "and never again")


# --- Who a foe fights ---------------------------------------------------------------

func test_a_foe_goes_for_whoever_struck_it_last() -> void:
	assert_true(Fought.goes_for_companion(5.0, 0.5), "his blow, and lately")
	assert_false(Fought.goes_for_companion(0.2, 0.5), "the hero struck since")
	assert_false(Fought.goes_for_companion(100.0, 100.0), "nobody has: the hero")
	assert_false(Fought.goes_for_companion(100.0, Fought.GRUDGE_SECONDS), "an old blow is forgotten")
	var him := _walking()
	var foe := NamedFoe.new()
	foe.world = _world
	add_child_autofree(foe)
	for called: bool in [false, true]:
		foe.called = called
		foe.attack.companion_struck = GameClock.played()
		foe.attack.struck_by = him
		foe.attack._keeps_until = 0.0
		foe.attack.pick()
		assert_eq(foe.attack.target(), _hero as Node2D if called else him as Node2D, "one called up by another came for the hero")


func test_a_mark_strikes_everyone_it_is_drawn_over() -> void:
	var him := _walking()
	him.global_position = Vector2(40, 0)
	var both := Fought.inside(PackedVector2Array([Vector2(-10, -10), Vector2(60, -10), Vector2(60, 10), Vector2(-10, 10)]))
	assert_eq(Fought.caught(_world, both), [_hero, him] as Array[Node2D], "the hero first, then him")
	var on_him := Fought.inside(PackedVector2Array([Vector2(30, -10), Vector2(60, -10), Vector2(60, 10), Vector2(30, 10)]))
	assert_eq(Fought.caught(_world, on_him), [him] as Array[Node2D])
	him.take_hit(him.hp)
	assert_eq(Fought.caught(_world, both), [_hero] as Array[Node2D], "nothing strikes him sitting")
	_world.companion = null
	assert_eq(Fought.caught(_world, both), [_hero] as Array[Node2D], "alone, the hero")
	assert_eq(Fought.caught(_world, on_him), [] as Array[Node2D], "or nobody")


# --- His way about -------------------------------------------------------------------

## A wall beside the spot he makes for stops a body, not him: he goes round to
## it and all the way there.
func test_he_walks_right_up_to_a_spot_by_a_wall() -> void:
	var him := _walking()
	var open := MapData.new()
	open.size = Vector2i(12, 6)
	for x in range(1, 11):
		for y in range(1, 5):
			open.grid[Vector2i(x, y)] = "grass"
	open.grid.erase(Vector2i(5, 2))
	open.grid.erase(Vector2i(5, 3))
	_world.map = open
	him.global_position = Vector2(2.5, 2.5) * 16.0
	var spot := Vector2(6.05, 2.5) * 16.0
	assert_false(Packs.walks_straight(open, him.global_position, spot), "the wall's between")
	for tick in 120:
		him._walk_to(spot, Companion.PACE, 1.0 / 60.0)
		assert_true(open.is_walkable(Packs.cell_of(him.global_position)), "never through it")
	assert_almost_eq(him.global_position, spot, Vector2.ONE)


## A named foe that hasn't missed the hero is theirs: he waits behind them, out
## of its way, and has a word on it after; once it misses he goes to it.
func test_he_waits_behind_the_hero_until_a_named_foe_misses() -> void:
	var him := _walking()
	var open := MapData.new()
	open.size = Vector2i(20, 9)
	for x in 20:
		for y in 9:
			open.grid[Vector2i(x, y)] = "grass"
	_world.map = open
	_hero.global_position = Vector2(8.5, 4.5) * 16.0
	him.global_position = _hero.global_position + Vector2(16, 0)
	var foe := NamedFoe.new()
	add_child_autofree(foe)
	foe.global_position = _hero.global_position + Vector2(24, 0)
	him.hero_fights(5)
	for tick in 60:
		him._physics_process(1.0 / 60.0)
	assert_lt(him.global_position.x, _hero.global_position.x - 15.0, "the hero stands between")
	assert_does_not_have(GameState.progression.story_seen, Company.SAID % "held_off")
	him._physics_process(Companion.HELD_OFF)
	assert_has(GameState.progression.story_seen, Company.SAID % "held_off", "waited a while, he says so after")
	foe.open = true
	# As near as his wheel reaches it from, however wide it is.
	var side := Enemy.body_of(foe.fighter).x / 2.0 + Companion.REACH + 1.0
	for tick in 30:
		if him.global_position.distance_to(foe.global_position) > side:
			him._physics_process(1.0 / 60.0)
	assert_lte(him.global_position.distance_to(foe.global_position), side, "it missed: at its side")


# --- Falling and getting up ----------------------------------------------------------

func test_he_sits_a_while_and_gets_up_by_himself() -> void:
	var him := _walking()
	assert_eq(him.take_hit(him.hp + 50), him.most(), "no more than he had")
	assert_true(him.down())
	assert_false(Fought.up(him), "nobody's to fight")
	assert_eq(him.take_hit(10), 0, "nor to strike")
	him._physics_process(Companion.SITS_SECONDS / 2.0)
	assert_almost_eq(him.share(), 0.5, 0.01, "his plate fills as he sits")
	him._physics_process(Companion.SITS_SECONDS)
	assert_false(him.down())
	assert_eq(him.hp, roundi(him.most() * Companion.UP_WITH))


func test_a_hand_gets_him_up_at_once() -> void:
	var him := _walking()
	him.take_hit(him.hp)
	him.global_position = Vector2(200, 0)
	assert_false(him.in_hand(), "too far")
	him.global_position = Vector2(18, 0)
	assert_true(him.in_hand())
	him.helped()
	assert_false(him.down())
	assert_false(him.in_hand())


func test_a_night_mends_him_with_the_hero() -> void:
	var him := _walking()
	him.take_hit(him.hp)
	GameState.healed.emit()
	assert_true(him.down(), "a potion is the hero's alone")
	GameState.make_whole()
	assert_false(him.down())
	assert_eq(him.hp, him.most())
