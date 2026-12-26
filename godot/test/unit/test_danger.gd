extends GutTest
## Readable danger (PIX-210): bites told long enough to react to, a hero
## near the end warned, and bosses that carry a bar of their own, notched
## where their phases turn.

const BossBarScript := preload("res://scripts/boss_bar.gd")
const HudDockScript := preload("res://scripts/hud_dock.gd")
const SoundScript := preload("res://scripts/sound.gd")
const HurtEdgeScript := preload("res://scripts/hurt_edge.gd")
const GameStateScript := preload("res://scripts/state/game_state.gd")


## Just enough of a foe for the bar to follow.
class Foe:
	extends Node
	var fighter := {"id": "dragon", "name": "Fafnyr", "hp": 300, "maxHp": 300}
	var dying := false
	var hunting := true


func test_a_bite_is_told_long_enough_to_step_away() -> void:
	assert_gte(float(Packs.rules()["biteTellSeconds"]), 0.4)


func test_a_boss_turns_at_two_thirds_and_one_third() -> void:
	assert_eq(BossBrain.phase_at(1.0), 0)
	assert_eq(BossBrain.phase_at(0.7), 0)
	assert_eq(BossBrain.phase_at(0.66), 1)
	assert_eq(BossBrain.phase_at(0.34), 1)
	assert_eq(BossBrain.phase_at(0.33), 2)


func test_a_blows_ghost_holds_then_drains_to_the_health() -> void:
	var held: Array = BossBarScript.trail(0.8, 0.5, 0.4, 0.1)
	assert_eq(held[0], 0.8, "it holds first")
	var draining: Array = BossBarScript.trail(0.8, 0.5, 0.0, 0.1)
	assert_almost_eq(float(draining[0]), 0.74, 0.001)
	assert_eq(BossBarScript.trail(0.52, 0.5, 0.0, 1.0)[0], 0.5, "never below the health")
	assert_eq(BossBarScript.trail(0.4, 0.5, 0.0, 0.1)[0], 0.5, "a heal lifts it at once")


func test_the_boss_bar_follows_a_boss_and_lets_go_when_it_falls() -> void:
	var bar: Control = BossBarScript.new()
	add_child_autofree(bar)
	var foe: Foe = autofree(Foe.new())
	bar.follow(foe)
	assert_eq(bar.name_label.text, "Fafnyr")
	assert_true(bar.notches.slice(0, BossBrain.PHASES.size()).all(func(notch: ColorRect) -> bool: return notch.visible), "a boss's phases are notched")
	foe.fighter["hp"] = 150
	bar._process(0.1)
	assert_eq(bar.share, 0.5)
	assert_eq(bar.ghost_share, 1.0, "the blow's ghost stays a moment")
	assert_gt(bar.ghost.size.x, bar.tube.fill.size.x)
	foe.dying = true
	for i in 60:
		bar._process(0.1)
	assert_eq(bar.modulate.a, 0.0)
	assert_null(bar.target, "it lets go once faded")
	assert_false(bar.following())


## Only a boss of the story fights in phases: a named foe's bar has its act's
## notch at half (test_boss_acts), none of theirs.
func test_a_named_foe_has_the_bar_without_a_bosss_notches() -> void:
	for named_id in Bestiary.named_foes():
		var bar: BossBar = add_child_autofree(BossBarScript.new())
		var foe: Foe = autofree(Foe.new())
		foe.fighter = Hunts.fighter(named_id)
		bar.follow(foe)
		assert_false(bar.notches.slice(0, BossBrain.PHASES.size()).any(func(notch: ColorRect) -> bool: return notch.visible), named_id)


func test_low_health_is_below_a_quarter() -> void:
	assert_true(HudDockScript.low_hp(24, 100))
	assert_false(HudDockScript.low_hp(25, 100))
	assert_false(HudDockScript.low_hp(0, 100), "the dead hear no heartbeat")


## PIX-388: after a cast the veil covers the icons, then draws back up in
## whole art pixels as the skills' shared turn runs out.
func test_the_turns_veil_draws_back_in_art_pixels() -> void:
	assert_eq(HudDockScript.veil_height(36, 0.0, 1.0), 36.0, "all of it at once")
	assert_eq(HudDockScript.veil_height(36, 1.0, 1.0), 0.0, "none once the turn has run")
	assert_eq(HudDockScript.veil_height(36, 2.0, 1.0), 0.0, "never below none")
	assert_eq(HudDockScript.veil_height(36, 0.5, 1.0), 18.0)
	assert_eq(fmod(HudDockScript.veil_height(36, 0.3, 1.0), 2.0), 0.0, "whole art pixels")


func test_danger_has_its_sounds() -> void:
	for name: String in ["tell", "mark", "slam", "heart"]:
		assert_true(SoundScript.UI_SOUNDS.has(name), name)
		assert_gt(SoundScript._synth(SoundScript.UI_SOUNDS[name]).data.size(), 0, name)


## Tom (2026-10-10): « dans le menu pourquoi on affiche les attaques ? ». The
## menu of screens lists skills 4-6 only for a pad, and only once learned.
func test_the_menu_lists_skills_only_for_a_pad_and_once_learned() -> void:
	var docked: Array = [{"name": "Strike"}, {}, {}, {"name": "Whirl"}, {}]
	assert_false(HudDockScript.menu_skill_shown(false, docked, 3), "a keyboard has the 4 key")
	assert_true(HudDockScript.menu_skill_shown(true, docked, 3))
	assert_false(HudDockScript.menu_skill_shown(true, docked, 4), "nothing on 5 yet")
	assert_false(HudDockScript.menu_skill_shown(true, docked, 5), "past the dock's skills")


## Just enough of a world for the hurt edge: in a fight or not.
class Fight:
	extends "res://test/bare_world.gd"

	func _init() -> void:
		foes = FightFoes.new()


class FightFoes:
	extends Foes
	var on := true

	func in_fight(_linger := 0.0) -> bool:
		return on


## PIX-447: a hit reddens the screen's edges, stronger for a bigger bite and
## never past faint.
func test_a_hit_reddens_the_edges_faintly() -> void:
	assert_eq(HurtEdgeScript.flash_alpha(0.0), HurtEdgeScript.LEAST, "a scratch still shows")
	assert_almost_eq(HurtEdgeScript.flash_alpha(0.2), HurtEdgeScript.MOST, 0.0001, "a fifth of health at once: the most")
	assert_almost_eq(HurtEdgeScript.flash_alpha(1.0), HurtEdgeScript.MOST, 0.0001, "never past faint")
	assert_lt(HurtEdgeScript.flash_alpha(0.05), HurtEdgeScript.flash_alpha(0.15), "a bigger bite, a stronger red")
	assert_lte(HurtEdgeScript.MOST, 0.25)


## PIX-447: the flash fades on its own; low health breathes at the edges in
## a fight only, held still under reduced motion.
func test_the_edges_flash_then_breathe_at_low_health() -> void:
	var kept := [GameState.hero, GameState.settings.reduce_motion, DesktopLook.linear]
	var lent: Node = autofree(GameStateScript.new())
	lent.new_game("Aldegonde", "mage")
	GameState.hero = lent.hero
	var edge: TextureRect = HurtEdgeScript.new()
	edge.world = autofree(Fight.new())
	add_child_autofree(edge)
	edge._process(0.0)
	assert_false(edge.visible, "calm at full health: nothing drawn")
	edge.struck(0.5)
	edge._process(0.0)
	assert_almost_eq(edge.modulate.a, HurtEdgeScript.MOST, 0.0001)
	edge.struck(0.0)
	edge._process(0.0)
	assert_almost_eq(edge.modulate.a, HurtEdgeScript.MOST, 0.0001, "a scratch on the heels of a big bite doesn't dim it")
	edge._fade.custom_step(HurtEdgeScript.FADE_S)
	edge._process(0.0)
	assert_false(edge.visible, "the flash is gone")
	GameState.hero.hp = 1
	edge._process(HurtEdgeScript.BREATH_IN_S / 4.0)
	assert_lt(edge.modulate.a, HurtEdgeScript.BREATH.x, "the breath comes in, not at once")
	edge._process(HurtEdgeScript.BREATH_IN_S)
	assert_between(edge.modulate.a, HurtEdgeScript.BREATH.x, HurtEdgeScript.BREATH.y, "breathing with the bar")
	GameState.settings.reduce_motion = true
	edge._process(0.0)
	assert_almost_eq(edge.modulate.a, (HurtEdgeScript.BREATH.x + HurtEdgeScript.BREATH.y) / 2.0, 0.0001, "still, under reduced motion")
	assert_null(edge.material, "the browser's canvas blends it as it is")
	DesktopLook.linear = true
	edge._process(0.0)
	assert_eq(edge.material, edge._screen_mix, "the app's linear canvas mixes it in the screen's colours")
	edge.world.foes.on = false
	edge._process(HurtEdgeScript.BREATH_IN_S / 4.0)
	assert_true(edge.visible, "the breath goes out, not at once")
	edge._process(HurtEdgeScript.BREATH_IN_S)
	assert_false(edge.visible, "out of a fight, the edges rest")
	GameState.hero = kept[0]
	GameState.settings.reduce_motion = kept[1]
	DesktopLook.linear = kept[2]
