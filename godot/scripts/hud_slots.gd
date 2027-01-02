class_name HudSlots
extends HBoxContainer
## areas: screen
## The skills and the quick slots, left of the book: each skill a stamp with its
## key over it and its price in its corner, none for an empty key; in three
## pockets what the hero drinks or eats without opening the pack, how many are
## left on each. In calm play they fade away (`rests`) and come back the moment
## they matter.

## Calm this long, the skills and the potions rest; how fast they go, and
## how fast they are back.
const REST_AFTER_S := 4.0
const REST_FADE_S := 0.4
const WAKE_FADE_S := 0.08
## A stamp, its shade and all; the ground its picture stands on; how far a
## key's cap stands over it.
const STAMP := Vector2(62, 74)
## A pocket: narrower, three beside six stamps.
const POCKET := Vector2(46, 74)
const FACE := Rect2(8, 8, 46, 44)
const CAP_RISE := 10
## An empty pocket: in the shade, there and no more.
const HOLLOW := Color(0.74, 0.66, 0.62)
const LASTS_HIGH := 4.0
## A price the hero can't pay.
const TOO_DEAR := UiStyle.LAMP
## A slot whose key did nothing (refuse): lit red, back in this long.
const REFUSED := Color(1.9, 0.75, 0.7)
const REFUSED_S := 0.3
## The skills a pad has buttons for (LB and the triggers); 4-6 it takes
## from the menu.
const PAD_SKILLS := 3

var dock: HudDock
var slots: Array[Dictionary] = []
## Seconds since they last mattered (busy, wake).
var calm := 0.0
## The quick slots, after the skills, and the place `refuse` knows the first
## by: the second's is -2, the third's -3.
const POTION := -1
var pockets: Array[Dictionary] = []
## What each holds now (Upkeep.quick) and its slip, the hash of what that was
## worked out from, and what each pocket shows.
var _holds: Array = []
var _packed := 0
var _pockets_shown: Array = [[], [], []]
var _shown: Array = []
## The skills on the keys, and the hash of what they were worked out from.
var _docked: Array = []
var _known := 0
## When the skills' shared turn began (the slots' sweep), in
## GameClock.played seconds; -1 while the hero may cast.
var _turn_from := -1.0


func _init(of: HudDock) -> void:
	dock = of


## A stamp per skill key, unseen while it holds none: the skill's icon
## (ItemIcons) on its bright ground, faded and postmarked while it
## can't be cast; its key on a cap over its top edge; after a cast a veil over
## every icon draws back up as the skills' shared turn runs out. A
## click casts it too. A skill with no icon shows its initials. After them, a
## little apart, the pockets.
func _ready() -> void:
	add_theme_constant_override("separation", 0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for index in Controls.SKILL_KEYS.size():
		slots.append(_slot(func() -> void: dock.world.player.skills.press_skill(index), "stamp"))
		_key_tag(index)
	for index in Controls.QUICK.size():
		var gap := Control.new()
		# A finger's width more between two pockets, where a finger drinks.
		gap.custom_minimum_size.x = 8 if index == 0 else 16 if Touch.enabled() else 0
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(gap)
		pockets.append(_slot(func() -> void: dock.world.player.health.press_quick(index), "pocket_back"))


## Whether the skills and the potions step aside: calm for REST_AFTER_S,
## and nothing keeps them (Options, or a phone: its pad has no button to
## drink with, the potion's slot is it).
static func rests(calm_for: float, kept: bool) -> bool:
	return calm_for >= REST_AFTER_S and not kept


## Something they show has changed, or a key of theirs was pressed.
func wake() -> void:
	calm = 0.0


## Whether they are needed as things stand: a fight, less than half the
## hero's health (when the heal key is taught), a cast still holding the
## next, a new skill's hint up, the story's two nights (the first teaches
## the keys), the menu open or the mouse over them.
func busy() -> bool:
	var hero := GameState.hero
	var story := GameState.progression
	return dock.world.foes.in_fight() or not dock.world.player.skills.skill_ready \
		or hero.hp * 2 < int(hero.stats["maxHp"]) \
		or (dock.world.messages != null and dock.world.messages.hint_up().begins_with("skill")) \
		or story.prologue != Prologue.DONE or story.bells != Bells.NONE \
		or dock.menu.visible or get_rect().has_point(dock.get_local_mouse_position())


## They are back at once, or gone softly; `struck`, the hero has just lost
## health. Asked before the slots are drawn, so what changes there wakes them the
## frame after.
func rest(delta: float, struck: bool) -> void:
	calm = 0.0 if struck or busy() else calm + delta
	var resting := rests(calm, GameState.settings.hud_always or Touch.enabled())
	var pace := 1.0 if GameState.settings.reduce_motion else delta / (REST_FADE_S if resting else WAKE_FADE_S)
	modulate.a = move_toward(modulate.a, 0.0 if resting else 1.0, pace)


## One slot drawn on `paper`, a click on it doing as its key does (`press`).
func _slot(press: Callable, paper: String) -> Dictionary:
	var pocketed := paper == "pocket_back"
	var slot := Control.new()
	slot.custom_minimum_size = POCKET if pocketed else STAMP
	slot.mouse_filter = Control.MOUSE_FILTER_STOP
	dock.speaks(slot)
	UiStyle.clicks(slot, press)
	var under := HudArt.piece(paper)
	slot.add_child(under)
	var mark := UiStyle.strong("", 16, UiStyle.INK)
	mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mark.position = FACE.position
	mark.size = FACE.size
	slot.add_child(mark)
	var art := TextureRect.new()
	art.size = Vector2(32, 32)
	art.position = Vector2(7, 8) if pocketed else Vector2(15, 14)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(art)
	var veil := ColorRect.new()
	veil.color = Color(HudDock.PRINT, 0.5)
	veil.position = FACE.position
	veil.size = Vector2(FACE.size.x, 0)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(veil)
	# What it left still running (PlayerLasting), along its foot.
	var lasts := ColorRect.new()
	lasts.color = UiStyle.GOLD
	lasts.position = Vector2(FACE.position.x, FACE.end.y - LASTS_HIGH)
	lasts.size = Vector2(0, LASTS_HIGH)
	lasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(lasts)
	# Over the flask, the pocket it stands in; over the stamp, the postmark.
	var over := HudArt.piece("pocket" if pocketed else "postmark")
	slot.add_child(over)
	# The key on a cap over the middle of the slot's top edge: a pad's button
	# once a pad plays (refresh).
	var key := UiStyle.tag("")
	key.position.y = -CAP_RISE
	slot.add_child(key)
	# What it costs, printed in the stamp's corner as a stamp's price is
	#; how many are left, on the pocket.
	var cost := HudArt.figure(Rect2(4, 47, 38, 20), HudArt.ON_BRASS, Color("46260f")) if pocketed \
		else HudArt.figure(Rect2(10, 47, 41, 20), HudDock.PRINT, Color.TRANSPARENT, HORIZONTAL_ALIGNMENT_RIGHT)
	slot.add_child(cost)
	add_child(slot)
	return {"slot": slot, "under": under, "mark": mark, "art": art, "veil": veil, "lasts": lasts, "over": over, "key": key, "cost": cost}


## A slot's key on its tag, centred over the slot: the number row's digit,
## or while a pad plays its button for skills 1-3 (Controls.PAD_NAMES) and
## none for 4-6, which the pad takes from the menu.
func _key_tag(index: int) -> void:
	var key: Panel = slots[index]["key"]
	var shown := str(index + 1)
	if Controls.pad:
		shown = String(Controls.PAD_NAMES["skill_%d" % (index + 1)]) if index < PAD_SKILLS else ""
	tag_key(key, shown)


static func tag_key(key: Panel, shown: String) -> void:
	key.visible = shown != ""
	UiStyle.tag_text(key, shown)
	key.size = key.custom_minimum_size
	key.position.x = roundf((key.get_parent_control().custom_minimum_size.x - key.size.x) / 4.0) * 2.0


## Every slot as its skill and the hero stand this frame, redrawn only when
## something changed.
func update_slots() -> void:
	# The skills change state on their own (a cast spent, energy back), so the
	# slots follow every frame, redrawn only when something changed.
	var hero := GameState.hero
	# What the hero put on each key, an empty key where there's none;
	# worked out again only as what it comes from changes.
	var known := [hero.role_id, hero.skill_nodes, hero.skill_dock, HeroRules.walked(hero), hero.stats.get("maxMp")].hash()
	if known != _known:
		_known = known
		_docked = Skills.docked(hero).slice(0, slots.size())
		for skill: Dictionary in _docked:
			ItemIcons.warm(skill.get("name", ""))
	var skills := _docked
	_sweep(skills)
	_show_pockets()
	var states := skills.map(func(skill: Dictionary) -> bool:
		return not skill.is_empty() and Skills.cast_block(hero, skill) == "" and dock.world.player.skills.skill_ready
	)
	# Each cost and whether the hero is short of it, on its tag.
	var costs := skills.map(func(skill: Dictionary) -> Array:
		return [] if skill.is_empty() else [str(int(skill["mpCost"])), Skills.cant_pay(hero, skill)]
	)
	# The turn too: its end dims what still can't be cast (slot alpha below).
	var shown := [skills.map(func(skill: Dictionary) -> String: return skill.get("name", "")), states, _turn_from >= 0.0, costs]
	if shown == _shown:
		return
	_shown = shown
	wake()
	for index in slots.size():
		var slot: Control = slots[index]["slot"]
		var mark: Label = slots[index]["mark"]
		var has: bool = index < skills.size() and not skills[index].is_empty()
		var ready: bool = has and states[index]
		slot.visible = has
		if not has:
			continue
		# The turn's veil says it while it runs; faded and postmarked, a skill
		# can't be cast for itself. Never its key nor its price, which must read
		# most when it's too dear.
		var spent: bool = not ready and _turn_from < 0.0
		(slots[index]["under"] as TextureRect).texture = HudArt.texture("stamp_faded" if spent else "stamp")
		(slots[index]["over"] as Control).visible = spent
		var icon := ItemIcons.skill(skills[index]["name"])
		var art: TextureRect = slots[index]["art"]
		art.texture = icon
		for piece: CanvasItem in [art, mark]:
			piece.modulate.a = 0.5 if spent else 1.0
		mark.text = _initials(skills[index]["name"]) if icon == null else ""
		slot.set_meta("slip", _describe(skills[index]))
		var cost: Label = slots[index]["cost"]
		cost.text = costs[index][0]
		cost.add_theme_color_override("font_color", TOO_DEAR if costs[index][1] else HudDock.PRINT)
	# Back to the width of the skills there are.
	reset_size()


## What each quick slot would drink now and how many are left (a red 0 and the
## flask dim with none, a bare pocket with nothing in it); in a fight what
## mends rises back out of its pocket as the next one comes due.
func _show_pockets() -> void:
	var hero := GameState.hero
	var packed := [hero.hp, hero.mp, hero.stats, GameState.pack.items, GameState.pack.quick].hash()
	if packed != _packed:
		_packed = packed
		_holds = range(pockets.size()).map(func(slot: int) -> Dictionary:
			var holds := GameState.upkeep.quick(slot)
			var given := Catalog.item(holds["id"])
			holds["slip"] = [Catalog.item_name(holds["id"]), gives_line(given)] if int(holds["left"]) > 0 else bare(slot, holds["id"])
			return holds)
	var wait: float = dock.world.player.health.drink_wait()
	var turn := float(Bestiary.drink_rules()["cooldown"])
	for index in pockets.size():
		var pocket := pockets[index]
		# The heal key's flask stays, dim, with none left: it is what it is for.
		var id: String = _holds[index]["id"] if _holds[index]["id"] != "" or index > 0 else "potion_hp"
		var left: int = _holds[index]["left"]
		var waits := wait > 0.0 and Upkeep.is_mending(Catalog.item(id))
		var art: TextureRect = pocket["art"]
		art.position.y = 8.0 + (veil_height(26.0, turn - wait, turn) if waits else 0.0)
		# Low on health, the flask beats with the bar: the eye goes from one to
		# the other, and a player who forgot the key finds it.
		if index == 0 and id != "":
			var calls := left > 0 and not waits and HudCorner.low_hp(hero.hp, int(hero.stats["maxHp"]))
			var beat := 0.0 if not calls else 1.0 if GameState.settings.reduce_motion else HudCorner.beat()
			art.position.y -= 0.0 if GameState.settings.reduce_motion else roundf(2.0 * beat)
			art.self_modulate = Color.WHITE.lerp(Color(1.6, 1.5, 1.5), beat)
		var slip: Array = _holds[index]["slip"]
		var shown := [id, left, slip, waits]
		if shown == _pockets_shown[index]:
			continue
		_pockets_shown[index] = shown
		wake()
		art.texture = ItemIcons.texture(id) if id != "" else null
		art.modulate.a = 1.0 if left > 0 else 0.45
		(pocket["slot"] as Control).set_meta("slip", slip)
		for piece: CanvasItem in [pocket["under"], pocket["over"], pocket["key"]]:
			piece.modulate = Color.WHITE if id != "" else HOLLOW
		var count: Label = pocket["cost"]
		count.text = "x%d" % left if id != "" else ""
		count.add_theme_color_override("font_color", HudArt.ON_BRASS if left > 0 else HudDock.LOW)


## What drinking or eating `item` gives now, on its pocket's slip.
static func gives_line(item: Dictionary) -> String:
	var parts: PackedStringArray = []
	if item.has("restoreHp"):
		parts.append(Text.t("%d HP") % GameState.upkeep.mends(item))
	if item.has("restoreMp"):
		parts.append("%d %s" % [GameState.upkeep.fills(item), Skills.resource_label(GameState.hero.role_id)])
	if item.has("cures"):
		parts.append(Text.t("cures %s") % Ailments.label(item["cures"]))
	return "   ".join(parts)


## What quick slot `slot` says with nothing in it to drink, as a slip's name
## and its words: there is no more of `id`, or how to fill it.
static func bare(slot: int, id: String) -> Array[String]:
	if id != "":
		return [Text.t("%s: none left.") % Catalog.item_name(id), ""]
	if slot == 0:
		return [Text.t("No potions left."), ""]
	return [Text.t("Nothing in this slot."), Text.t("On a potion or food in your pack, press %s to put it here.") % Controls.say(Controls.puts(slot))]


## A skill's key pressed for nothing (not ready, too dear, no foe):
## its slot flashes red, whole, and settles.
func refuse(index: int) -> void:
	if POTION - index >= pockets.size() or index >= slots.size():
		return
	wake()
	var on: Dictionary = slots[index] if index >= 0 else pockets[POTION - index]
	var slot: Control = on["slot"]
	var last: Tween = on.get("flash")
	if last != null and last.is_valid():
		last.kill()
	slot.modulate = REFUSED
	var flash := slot.create_tween()
	flash.tween_property(slot, "modulate", Color.WHITE, REFUSED_S)
	on["flash"] = flash


## The skills' shared turn after a cast (PlayerSkills.turn): a veil over
## each skill's icon, drawing back up as the turn runs out.
func _sweep(skills: Array) -> void:
	if dock.world.player.skills.skill_ready:
		_turn_from = -1.0
	elif _turn_from < 0.0:
		_turn_from = GameClock.played()
	var high := veil_height(FACE.size.y, GameClock.played() - _turn_from, dock.world.player.skills.turn) if _turn_from >= 0.0 else 0.0
	for index in slots.size():
		var veil: ColorRect = slots[index]["veil"]
		var has: bool = index < skills.size() and not (skills[index] as Dictionary).is_empty()
		veil.size.y = high if has else 0.0
		var lasts: ColorRect = slots[index]["lasts"]
		lasts.size.x = ceilf(FACE.size.x * dock.world.player.lasting.share_left(skills[index]["key"]) / 2.0) * 2.0 if has else 0.0


## The veil over a `full`-pixel icon `since` seconds into a `turn`: as tall
## as the share of the turn left, in whole art pixels (two canvas pixels).
static func veil_height(full: float, since: float, turn: float) -> float:
	return floorf(full * clampf(1.0 - since / turn, 0.0, 1.0) / 2.0) * 2.0


## "Power Strike" -> "PS": what a slot shows until the skills have icons.
static func _initials(name: String) -> String:
	var letters := ""
	for word: String in name.split(" ", false):
		letters += word.left(1)
	return letters.left(2).to_upper()


## A skill's slip: its name, then what it costs and does.
func _describe(skill: Dictionary) -> Array:
	var cost := "%d %s" % [skill["mpCost"], Skills.resource_label(GameState.hero.role_id)]
	if int(skill.get("hpCost", 0)) > 0:
		cost += Text.t(" +%d HP") % skill["hpCost"]
	return [skill["name"], "%s\n%s" % [cost, skill.get("description", "")]]


## The keys on their caps, and what the quick slots hold looked at again
## (HudDock.refresh). A pad drinks the third from the menu: no cap.
func refresh_slots() -> void:
	for index in slots.size():
		_key_tag(index)
	for index in pockets.size():
		var action := Controls.QUICK[index]
		tag_key(pockets[index]["key"], Controls.say("{key:%s}" % action) if not Controls.pad or Controls.PAD_BUTTONS.has(action) else "")
	_packed = 0
