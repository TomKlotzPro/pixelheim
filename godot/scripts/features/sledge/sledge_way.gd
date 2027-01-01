class_name SledgeWay
extends RefCounted
## areas: dungeon travel story +icecave* +frostgate
## From the glass hall down to the lake: who is sent where, and what is paid
## at its end. Its scenes are SledgeHall's, SledgeSlope's and SledgeFire's.

const WHO := "rimefang"
const HALL := "icecave_glass"
const FOOT := "frostgate"
const WHITE := Color(0.9, 0.94, 0.97)
## How long the time and the winner stand at the foot of the slope.
const TOLD_S := 2.8
## Under how many seconds each of Gunnar's medals is won, what he says, and
## what goes with the best, for the hero's shelf.
const PRIZE := "gunnars_tooth"
const MEDALS: Array[float] = [80.0, 66.0, 56.0]
const MEDAL_WORDS: Array[String] = [
	"That's a medal. It's tin. It was a tin.",
	"Silver! It was my spoon. I've another spoon.",
	"Gold! That's my tooth. I wasn't using it.",
]


## Whether Rimefang has been followed home already.
static func over() -> bool:
	return WHO in GameState.progression.hunted


## Rimefang is after the hero: a great foe's music plays for it, and nothing
## is said meanwhile.
static func hunted(world: World) -> void:
	world.foes.hunted_at = GameClock.played()
	world.foes.hunted_by_boss = true


## Down the glass mountain with `company` behind (SledgeRun.with).
static func down(world: World, company: String) -> void:
	var veil := veiled(world, true)
	if await world.hushed_build(true):
		var slope := world.load_map(SledgeRun.MAP)
		await world.go(slope, slope.spawn, Passage.CUT)
		of(world.view).set_off(world, company)
	lift(veil)


## The slope runs out by the lake.
static func arrives(world: World, run: SledgeRun) -> void:
	var veil := veiled(world, false)
	if world.foes.hunted_by_boss:
		# Nothing but the wind down there, while it gets its breath back.
		world.foes.hunted_by_boss = false
		world.foes.hunted_at = -INF
		Sound.stop_music()
		world.soundscape.hush(Foes.BOSS_HUSH_S * 3.0)
	await world.get_tree().create_timer(0.5, false).timeout
	if await world.hushed_build(true):
		await world.go(world.load_map(FOOT), SledgeFire.ARRIVES, Passage.CUT)
		SledgeFire.on(world.view).comes_home(world, run)
	lift(veil)


## Liane's lantern, held up over the hero and lighting what is round them.
static func holds(hero: Player) -> void:
	var held := lantern(24.0, 0.6)
	held.name = "lianes_light"
	held.position = Vector2(0, -38)
	held.z_index = 2
	hero.add_child(held)


## The lantern alight, its light on the ground `down` below it.
static func lantern(down: float, energy: float) -> Sprite2D:
	var out := Sprite2D.new()
	out.texture = ItemIcons.texture(SledgeRider.LANTERN)
	out.material = Lights.unshaded()
	var glow := Sprite2D.new()
	glow.texture = Lights.glow_texture(26, Lights.LANTERN, 0.4, 6, true)
	glow.material = Lights.glow()
	out.add_child(glow)
	out.add_child(Lights.make(Vector2(0, down), 118.0, Lights.LANTERN, energy, true))
	return out


static func puts_down(hero: Player) -> void:
	var held := hero.get_node_or_null("lianes_light")
	if held != null:
		held.queue_free()


## What following it home gives: all that its fight gave, the lantern with it.
static func pay(world: World, at: Vector2) -> void:
	var beast := Hunts.fighter(WHO)
	beast["spared"] = true
	var region := world.load_map(HALL).region_at(Hunts.lair(Hunts.named(WHO)))
	world.soundscape.quiet_gold = true
	var won := GameState.spoils.defeat_monster(beast, region, "", Bestiary.wild_drop_floor(region, beast) if region != "" else 1, 0)
	world.soundscape.quiet_gold = false
	world.foes.stood += 1
	world.messages.log_lines(won["lines"], true, true)
	world.fx.burst_gains(won["gains"], at, true)
	Sound.play("bounty_slain")
	world.fx.loot.keepsake(SledgeRider.LANTERN, at)
	world.hud.cards.title_card(Text.t("Warm at last"), Text.t("It only wanted not to be in the dark."))
	world.messages.make_way()
	Sound.play("stood_down")
	GameState.save_now()


# --- Again, for the pleasure ---------------------------------------------------

## E at the sledge, by the observatory: down again, and with whom.
static func asks(world: World) -> void:
	var best := GameState.world.sledge_best
	var box := preload("res://scripts/dialogue_box.gd").new()
	box.npc = {"id": "sledge", "name": Text.t("Liane's sledge"), "lines": [
		Text.t("(Gunnar has pinned a note to it.) \"Brakes: none. Rocks: yes.\"") if best == 0.0
		else Text.t("(Gunnar has pinned a note to it.) \"Best so far: %s. Brakes: none.\"") % watch(best)]}
	box.choices = [Text.t("Down with Rimefang"), Text.t("Down on my own"), Text.t("Not today")]
	box.on_choice = func(index: int) -> void:
		if index < 2:
			down(world, "race" if index == 0 else "")
	world.add_child(box)


## Down again: Gunnar has held the watch.
static func told(world: World, run: SledgeRun) -> void:
	var before := GameState.world.sledge_best
	# What the watch shows is what counts.
	var seconds := roundf(run.seconds * 10.0) / 10.0
	var better := before == 0.0 or seconds < before
	var lines := [Text.t("%s, by my watch. The wagon takes two days.") % watch(seconds)]
	if before > 0.0:
		lines = [Text.t("%s! That's your best yet. My hat came off, and I was only watching.") % watch(seconds) if better
			else Text.t("%s. You've done it in %s. I wrote it down. Sorry.") % [watch(seconds), watch(before)]]
	if run.with == "race":
		lines.append(Text.t("You had him by a whisker. His. He has plenty.") if run.won else Text.t("He was down first. He is trying not to look pleased."))
	if run.knocks == 0:
		lines.append(Text.t("And you never touched a rock. The rocks are a bit hurt."))
	var won := medal(seconds)
	if won > medal(before):
		lines.append(Text.t(MEDAL_WORDS[won]))
	world.fx.burst_gains(keeps(seconds), world.player.global_position)
	SledgeFire.on(world.view).pins()
	var box := preload("res://scripts/dialogue_box.gd").new()
	box.npc = (Npcs.by_id("frost_gunnar", []) as Dictionary).merged({"lines": lines}, true)
	world.add_child(box)
	Sound.play("quest_done" if won > medal(before) else "stood_down")


## Down in `seconds`: the best time kept, and what the first gold wins (Gains).
static func keeps(seconds: float) -> Dictionary:
	var before := GameState.world.sledge_best
	var won := Gains.none()
	if before > 0.0 and seconds >= before:
		return won
	GameState.world.sledge_best = seconds
	if medal(seconds) == MEDALS.size() - 1 and medal(before) < medal(seconds):
		GameState.pack.add_item(PRIZE)
		Gains.add_item(won, PRIZE)
		GameState.pack_changed()
	GameState.mark_dirty()
	return won


## Which medal `seconds` win: -1 for none, then tin, silver and gold.
static func medal(seconds: float) -> int:
	return -1 if seconds == 0.0 else MEDALS.rfind_custom(func(under: float) -> bool: return seconds <= under)


## As Gunnar's watch says it.
static func watch(seconds: float) -> String:
	return "%d:%04.1f" % [int(seconds / 60.0), fmod(seconds, 60.0)]


## The slope drawn in `view`, null anywhere else.
static func of(view: MapView) -> SledgeSlope:
	return view.under.get_node_or_null("sledge_slope") as SledgeSlope if view != null and is_instance_valid(view.under) else null


## Snow over the whole picture, at once or coming; `lift` clears it.
static func veiled(world: World, at_once: bool) -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.layer = 3
	world.add_child(layer)
	var white := ColorRect.new()
	white.color = WHITE if at_once else Color(WHITE, 0.0)
	white.set_anchors_preset(Control.PRESET_FULL_RECT)
	white.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(white)
	if not at_once:
		white.create_tween().tween_property(white, "color:a", 1.0, 0.4)
	return layer


static func lift(veil: CanvasLayer) -> void:
	var clears := veil.create_tween()
	clears.tween_property(veil.get_child(0), "color:a", 0.0, 0.7)
	clears.tween_callback(veil.queue_free)
