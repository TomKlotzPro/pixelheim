class_name HudCorner
extends Control
## areas: screen
## The hero's corner, at the bottom left: they look out of a brass medallion,
## dressed as they are, experience filling the groove round them and their level
## in red wax at its foot; health and energy beside it in tubes of glass, the
## purse under them, and a companion's line over them. Low health beats like a
## heart; an ailment fills the health's tube with its own colour.

## The hero's corner: its room, and the medallion in it, the seal hanging out at
## its left.
const PLATE := Vector2(314, 112)
const MEDALLION := Vector2(10, 0)
## Where the tubes begin in it, and the line over them a companion's has.
const TUBES := 24.0
## The room « Too heavy » takes over them.
const HEAVY := 27.0
const COMPANY_FOOT := 21.0
## What wears on the hero and fills the health's tube with its own colour
## while it does (poison drained them with nothing on the bar).
const AILING := ["poison", "burn"]
## Below a quarter of health the bar beats like a heart (held
## bright under reduced motion) and, in a fight, a quiet heartbeat sounds.
const LOW_HP := 0.25
const HEARTBEAT_S := 0.9
## How long a blow reddens the medallion's window, and how long between two
## blinks.
const STRUCK_S := 0.35
const BLINK_EVERY_S := 4.6
## How much of the hero's corner shows while the hero stands behind it.
const SEEN_THROUGH := 0.35

var dock: HudDock
## What stands in it, let down as a companion's line grows over it.
var _inside: Control
## Over the hero's tubes, empty and hidden: where a companion's health goes
## (show it once it holds one).
var company: VBoxContainer
var level_label: Label
var purse: HBoxContainer
var _purse_tag: PanelContainer
## How far they are to their next level, in figures: the groove's arc alone
## wasn't read.
var _xp_tag: PanelContainer
var xp_label: Label
## Beside it while the pack weighs more than the hero can carry: it was
## said once, and they walked slower without a word after that.
var _heavy_tag: PanelContainer
## "hp" and "res": {"tube", "value"}.
var bars := {}
var _emblem: TextureRect
## The medallion: its window, the hero in it (body cut to it, head free to stand
## out), experience in its groove.
var _window: TextureRect
var _body: Control
var _head: Control
var _lids: TextureRect
var ring: TextureRect
var _worn := {"": ""}
var _struck := 0.0
var _blink := BLINK_EVERY_S
var _beat_left := 0.0
var _low := false


func _init(of: HudDock) -> void:
	dock = of


## The hero in their medallion, and beside it what they have: health and energy
## in their tubes, the numbers on the glass, and the purse.
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	dock.speaks(self)
	_inside = Control.new()
	_inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_inside)
	var beside := MEDALLION.x + 92.0
	_bar("hp", HudArt.Tube.new("health", "hp"), Vector2(beside, TUBES), 130.0)
	_bar("res", HudArt.Tube.new("energy", "en"), Vector2(beside, TUBES + 30.0), 130.0)
	_purse_tag = _tag(Vector2(beside + 4.0, TUBES + 58.0))
	purse = UiStyle.purse(0, 16, HudDock.PRINT)
	(purse.get_node("sum") as Label).add_theme_font_size_override("font_size", HudArt.FIGURE + 1)
	_purse_tag.add_child(purse)
	_xp_tag = _tag(_purse_tag.position)
	xp_label = (purse.get_node("sum") as Label).duplicate()
	xp_label.add_theme_color_override("font_color", UiStyle.GAIN)
	_xp_tag.add_child(xp_label)
	_heavy_tag = _tag(_purse_tag.position)
	_heavy_tag.add_child(UiStyle.strong(Text.t("Too heavy"), HudArt.FIGURE + 1, UiStyle.LAMP))
	_heavy_tag.hide()
	_window = HudArt.piece("window_well", MEDALLION)
	_inside.add_child(_window)
	_body = _layer()
	_inside.add_child(HudArt.piece("medallion", MEDALLION))
	ring = HudArt.piece("medallion_xp", MEDALLION)
	ring.material = ShaderMaterial.new()
	(ring.material as ShaderMaterial).shader = preload("res://shaders/groove.gdshader")
	_inside.add_child(ring)
	_head = _layer()
	_inside.add_child(HudArt.piece("heart", Vector2(beside + 4.0, TUBES + 4.0)))
	_emblem = HudArt.piece("bolt", Vector2(beside + 6.0, TUBES + 32.0))
	_inside.add_child(_emblem)
	_inside.add_child(HudArt.piece("seal", Vector2(0, 74)))
	level_label = HudArt.figure(Rect2(0, 73, 40, 40), HudArt.ON_BRASS, Color("5a180e"))
	_inside.add_child(level_label)
	company = VBoxContainer.new()
	company.mouse_filter = Control.MOUSE_FILTER_IGNORE
	company.visible = false
	_inside.add_child(company)


func _tag(at: Vector2) -> PanelContainer:
	var tag := PanelContainer.new()
	tag.add_theme_stylebox_override("panel", UiStyle.paper_tag())
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tag.position = at
	_inside.add_child(tag)
	return tag


func _layer() -> Control:
	var layer := Control.new()
	layer.position = MEDALLION
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_inside.add_child(layer)
	return layer


func _bar(key: String, tube: HudArt.Tube, at: Vector2, wide: float) -> void:
	tube.position = at
	_inside.add_child(tube)
	var value := HudArt.figure(Rect2(tube.room.end.x - wide - 4.0, tube.room.position.y - 2.0, wide, tube.room.size.y + 2.0), HudArt.ON_BRASS, HudDock.PRINT, HORIZONTAL_ALIGNMENT_RIGHT)
	tube.add_child(value)
	bars[key] = {"tube": tube, "value": value}


## The corner laid out: a companion's line past its own room lifts its top.
func place_corner() -> void:
	var over := maxf(0.0, company.size.y - COMPANY_FOOT) if company.visible else 0.0
	size = PLATE + Vector2(0, over)
	position = Vector2(HudDock.EDGE.x - MEDALLION.x - 4.0, HudDock.FOOT + 4.0 - size.y)
	_inside.position.y = over
	company.position = Vector2(MEDALLION.x + 96.0, COMPANY_FOOT - company.size.y)


## The top of what stands at the medallion's right, for the battle log's line
## over it: the tubes, or a companion's line.
func corner_top() -> float:
	return position.y + (_inside.position.y if company.visible else 0.0) + _top() - (HEAVY if _heavy_tag.visible else 0.0)


## The top of the tubes, or of a companion's line over them.
func _top() -> float:
	return company.position.y if company.visible else TUBES


## Where it stands on the screen: the medallion, and what it holds out at its
## right with the world over that.
func corner_pieces() -> Array[Rect2]:
	var corner := get_global_rect()
	var beside := corner.position.x + MEDALLION.x + 92.0
	var over := corner_top() - position.y
	return [
		Rect2(corner.position + Vector2(0, _inside.position.y), Vector2(beside - corner.position.x, PLATE.y)),
		Rect2(beside, corner.position.y + over, corner.end.x - beside, corner.size.y - over)]


## The corner this frame; `struck`, the hero has just lost health.
func update_corner(delta: float, struck: bool) -> void:
	_warn_low_hp(delta)
	if struck:
		_struck = STRUCK_S
	_look(delta)
	_stand_aside(delta)
	(bars["hp"]["tube"] as HudArt.Tube).hold(health_holds())
	(bars["hp"]["tube"] as HudArt.Tube).show_guard(float(dock.world.player.lasting.ward) / int(GameState.hero.stats["maxHp"]) if dock.world.player != null else 0.0)
	_heavy_tag.visible = dock.world.player != null and dock.world.player.moves.overloaded
	# Beside the purse the animal's medallion hid it.
	_heavy_tag.position.y = _top() - HEAVY


## Everything in it again from the hero (HudDock.refresh).
func refresh_corner() -> void:
	var hero := GameState.hero
	var pack := GameState.pack
	level_label.text = str(hero.level)
	UiStyle.purse_set(purse, pack.gold)
	_purse_tag.reset_size()
	var share := clampf(float(hero.xp) / maxi(1, hero.xp_to_next), 0.0, 1.0)
	xp_label.text = Text.t("XP %d%%") % int(share * 100.0)
	_xp_tag.reset_size()
	_xp_tag.position.x = _purse_tag.position.x + _purse_tag.size.x + 4.0
	_dress()
	_set_bar("hp", hero.hp, int(hero.stats["maxHp"]), health_holds())
	var stamina: bool = Catalog.role(hero.role_id)["resource"] == "endurance"
	_set_bar("res", hero.mp, int(hero.stats["maxMp"]), "en" if stamina else "mp")
	_emblem.texture = HudArt.texture("bolt" if stamina else "drop")
	(ring.material as ShaderMaterial).set_shader_parameter("share", share)
	set_meta("slip", [hero.hero_name, "%s · %s" % [Text.t("Lv %d") % hero.level, Text.t("XP %d/%d") % [hero.xp, hero.xp_to_next]]])


## The hero in the window as they are dressed: the book's drawing of them
## (HeroDoll), as large as it is there.
func _dress() -> void:
	var worn := GameState.upkeep.hero_clad()
	if worn == _worn:
		return
	_worn = worn
	Layout.clear(_body)
	Layout.clear(_head)
	var spots: Dictionary = HudArt.doc()["hero"]
	for layer: Dictionary in HeroDoll.layers(worn) + [{"name": "blink", "tint": Color.WHITE}]:
		var name: String = layer["name"]
		if not spots.has(name):
			continue
		var part := HudArt.piece("hero/" + name, Vector2(spots[name][0], spots[name][1]))
		part.texture = HeroDoll.own(part.texture, name, worn)
		part.modulate = layer["tint"]
		(_body if name.begins_with("body/") or name.begins_with("cloak/") else _head).add_child(part)
	_lids = _head.get_child(-1)
	_lids.visible = false


## What the window shows behind the hero: an ailment's colour, red while a blow
## is fresh or their health is low, else a clear sky. And their eyes shut now
## and then.
func _look(delta: float) -> void:
	_struck = maxf(0.0, _struck - delta)
	var wearing := _ailing()
	var ground := HudArt.ground(wearing if wearing != "" else "hurt" if _low or _struck > 0.0 else "well")
	if _window.texture != ground:
		_window.texture = ground
	_blink = fposmod(_blink - delta, BLINK_EVERY_S)
	_lids.visible = _blink < HeroDoll.BLINK_S and not GameState.settings.reduce_motion


## The hero's corner thins while the hero stands behind it, at the foot of a
## map's west side, and their animal's medallion with it.
func _stand_aside(delta: float) -> void:
	var takes := get_rect().merge(dock.animal.get_rect()) if dock.animal.visible else get_rect()
	var behind: bool = dock.world.player != null and dock.world.hud != null and dock.world.hud.root != null and takes.intersects(dock.world.hud.hero_on_screen())
	modulate.a = move_toward(modulate.a, SEEN_THROUGH if behind else 1.0, delta / 0.15)
	dock.animal.modulate.a = modulate.a


## What wears on the hero that the health's tube shows, or "".
func _ailing() -> String:
	var player: Variant = dock.world.get("player") if dock.world != null else null
	var kind: String = player.ailments.wearing() if player != null else ""
	return kind if kind in AILING else ""


## What fills the health's tube now: an ailment's colour while one wears on the
## hero, else its own red.
func health_holds() -> String:
	var kind := _ailing()
	return kind if kind != "" else "hp"


static func low_hp(hp: int, most: int) -> bool:
	return hp > 0 and hp < most * LOW_HP


## Low health's beat, 0 to 1 and back every HEARTBEAT_S: the bar's, and the
## screen's edges breathing with it (hurt_edge.gd).
static func beat() -> float:
	return 0.5 + 0.5 * sin(GameClock.seconds() * TAU / HEARTBEAT_S)


func _warn_low_hp(delta: float) -> void:
	var hero := GameState.hero
	var fill: TextureRect = (bars["hp"]["tube"] as HudArt.Tube).fill
	var value: Label = bars["hp"]["value"]
	var low := low_hp(hero.hp, int(hero.stats["maxHp"]))
	if low != _low:
		_low = low
		value.add_theme_color_override("font_color", HudDock.LOW if low else HudArt.ON_BRASS)
	if not low:
		fill.modulate = Color.WHITE
		_beat_left = 0.0
		return
	var bright := Color(1.6, 1.5, 1.5)
	if GameState.settings.reduce_motion:
		fill.modulate = bright
	else:
		fill.modulate = Color.WHITE.lerp(bright, beat())
	if dock.world != null and dock.world.foes.in_fight():
		_beat_left -= delta
		if _beat_left <= 0.0:
			_beat_left = HEARTBEAT_S
			Sound.play("heartbeat")


func _set_bar(key: String, value: int, most: int, holds: String) -> void:
	var tube: HudArt.Tube = bars[key]["tube"]
	tube.hold(holds)
	tube.show_share(float(value) / maxi(1, most))
	bars[key]["value"].text = "%d/%d" % [value, most]


## A level gained: the groove flashes bright and settles.
func flash_xp() -> void:
	ring.modulate = Color(1.8, 1.7, 1.2)
	ring.create_tween().tween_property(ring, "modulate", Color.WHITE, 0.9).set_ease(Tween.EASE_IN)
