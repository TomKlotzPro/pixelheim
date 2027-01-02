class_name BankScreen
extends LedgerScreen
## areas: town
## Mirelle's bank (Bank.tsx), open once she has settled in town: a savings
## pot that grows by the day-wheel, one caravan at a time, and expansions on
## owned businesses. Everything resolves from world steps, like the web. What
## goes in or comes out is a sum chosen on its own row (SumSlider).

## What the savings hold when her strongroom stands a pile higher.
const PILES := [1, 1000, 5000, 25000, 100000, 500000]
const IN := "Deposit"
const OUT := "Withdraw"

## The sum last chosen on each of the two rows, for as long as the page is
## open; none until then, so the one opens on half the purse and the other on
## all there is.
var _sums := {}
var _sliders: Dictionary[String, SumSlider] = {}


func _title() -> String:
	return "Mirelle's bank"


func _intro() -> String:
	return "Idle gold is lazy gold. Savings, a caravan, an expansion: put it to work."


func _view() -> String:
	return "bank_%d" % mini(pile(), 3)


## How high the savings stand in her strongroom, 0 to 6; the coins on her page stop at 3.
static func pile() -> int:
	var held := int((GameState.holdings.investments().get("savings", {}) as Dictionary).get("principal", 0))
	return PILES.filter(func(least: int) -> bool: return held >= least).size()


## What stands in her bank as the hero has it (homes_bank.json's `improved`): how full
## the strongroom is, and her pin, out for as long as a caravan is.
static func laid(map_id: String) -> Dictionary:
	if map_id != Town.BANK:
		return {}
	var venture: Dictionary = GameState.holdings.investments().get("venture", {})
	return {"strongroom": pile(), "caravan": int(not venture.is_empty() and not Town.venture_ready(venture["at"], GameState.holdings.steps_now()))}


func _info() -> String:
	var inv := GameState.holdings.investments()
	var steps := GameState.holdings.steps_now()
	var lines: Array[String] = [Text.t("Savings")]
	var savings: Dictionary = inv.get("savings", {})
	var rate := Town.savings_rate(GameState.holdings.perk_grown("settler_mirelle")) * 100.0
	if savings.is_empty():
		lines.append(Text.t("Nothing deposited. %s%% a day on what's in, up to %d%% in all.") % [
			Text.decimal(rate), roundi(float(Town.bank("savingsCapShare")) * 100),
		])
	else:
		# What the pot has earned so far, and the most it can (PIX-177).
		var now := Town.savings_accrued(savings, steps, GameState.holdings.perk_grown("settler_mirelle"))
		lines.append(Text.t("%dg deposited, %dg earned so far (at most %dg).").replace("%d", "%s") % [
			now["principal"], now["earned"], Town.savings_cap(int(now["principal"])),
		].map(Text.thousands))
	lines.append_array(["", Text.t("Caravan")])
	var venture: Dictionary = inv.get("venture", {})
	if venture.is_empty():
		lines.append(Text.t("No caravan on the road. Stake %dg: two roads in three come home heavy.") % Town.bank("ventureCost"))
	elif Town.venture_ready(venture["at"], steps):
		lines.append(Text.t("The caravan is back. Collect what it brought."))
	else:
		# By the clock the HUD shows (PIX-614: "back in 720 steps", and steps
		# are shown nowhere else).
		var back := DayNight.clock(int(venture["at"]) + int(Town.bank("ventureSteps")))
		lines.append(Text.t("On the road: %dg staked, back by %s.") % [venture["stake"], "%02d:%02d" % [back.x, back.y]])
	lines.append_array(["", Text.t("Expansions (+%d%% daily rent each)") % roundi(float(Town.rent_terms("expansionBoost")) * 100)])
	if GameState.settlement.properties.is_empty():
		lines.append(Text.t("Own a business first: buy its deed from the keeper."))
	# What the heading is over: each business owned, expanded or not (PIX-614).
	for map_id: String in GameState.settlement.properties:
		var named := String(Town.deeds()[map_id]["name"])
		lines.append(Text.t("%s: expanded") % named if map_id in inv["expansions"] else Text.t("%s: not yet") % named)
	return "\n".join(lines)


func _rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var inv := GameState.holdings.investments()
	var purse := GameState.pack.gold
	var pot := GameState.holdings.banked()
	var some := mini(_sums.get(IN, SumSlider.half(purse)), purse)
	var back := mini(_sums.get(OUT, pot), pot)
	out.append({
		"label": IN, "name": Text.sum(Text.t("Deposit %dg"), some), "most": purse, "sum": some, "enabled": purse > 0, "why": "Not a coin to deposit.",
		"icon": ItemIcons.texture("gold_pile"), "words": Text.t("Her savings pay by the day, whether you call or not. Take them back whenever you like."),
		"verb": Text.t("deposit"), "keeps": _keeps(Text.t("Your purse keeps %dg."), Text.t("Your purse keeps nothing."), purse - some),
		"after": [Text.t("In the bank"), pot + some],
		"action": func() -> String:
			# Half of what is left comes next: on the same sum, a second E emptied the purse.
			_sums.erase(IN)
			return Text.sum(Text.t("Deposited %dg."), some) if GameState.holdings.bank_deposit(some) else "",
	})
	out.append({
		"label": OUT, "name": Text.sum(Text.t("Withdraw %dg"), back), "most": pot, "sum": back, "enabled": pot > 0, "why": "Nothing to withdraw.",
		"icon": ItemIcons.texture("home_strongbox"), "words": Text.t("What it earned goes first, then what you put in. The rest goes on earning."),
		"verb": Text.t("withdraw"), "keeps": _keeps(Text.t("The bank keeps %dg."), Text.t("The bank keeps nothing."), pot - back),
		"after": [Text.t("In your purse"), purse + back],
		"action": func() -> String:
			_sums[OUT] = back
			return Text.sum(Text.t("Withdrawn: %dg. Mirelle stamps the ledger."), GameState.holdings.bank_withdraw(back)),
	})
	var venture: Dictionary = inv.get("venture", {})
	if venture.is_empty():
		var cost := int(Town.bank("ventureCost"))
		out.append({
			"label": "Send a caravan", "verb": Text.t("send"), "cost": {"gold": cost}, "enabled": GameState.pack.gold >= cost,
			"icon": ItemIcons.texture("caravan_strongbox"), "words": Text.t("Half a day on the road. Two in three come home heavy; raiders have the third."),
			"why": Text.sum(Text.t("The caravan needs %dg."), cost),
			"action": func() -> String: return "The caravan rolls out. Give it half a day on the road." if GameState.holdings.fund_venture() else "",
		})
	else:
		out.append({
			"label": "Collect the caravan", "verb": Text.t("collect"), "icon": ItemIcons.texture("caravan_strongbox"),
			"words": Text.t("Half a day on the road. Two in three come home heavy; raiders have the third."),
			"enabled": Town.venture_ready(venture["at"], GameState.holdings.steps_now()), "why": "It is still on the road.",
			"action": func() -> String:
				var outcome := GameState.holdings.collect_venture()
				if outcome.is_empty():
					return ""
				return Text.t("The caravan returns heavy! +%dg.") % outcome["payout"] if outcome["won"] else Text.t("Raiders hit the caravan. %dg salvaged from the wreck.") % outcome["payout"],
		})
	var expansions: Array = inv["expansions"]
	for map_id: String in GameState.settlement.properties:
		var deed: Dictionary = Town.deeds()[map_id]
		var done := map_id in expansions
		var cost := int(Town.bank("expansionCost"))
		out.append({
			"label": Text.t("Expand %s") % deed["name"], "note": Text.t("expanded") if done else "", "done": done, "cost": {"gold": cost},
			"verb": Text.t("expand"), "icon": ItemIcons.texture("deed"), "words": Text.t("A wing on its east side, as solid as the rest: %d%% more rent, every day from now on.") % roundi(float(Town.rent_terms("expansionBoost")) * 100),
			"enabled": not done and GameState.pack.gold >= cost,
			"why": "Already expanded." if done else Text.sum(Text.t("An expansion costs %dg."), cost),
			"action": func() -> String: return "Paid for. Shut the book and watch it go up." if GameState.holdings.expand_property(map_id) else "",
		})
	return out


static func _keeps(some: String, none: String, left: int) -> String:
	return Text.sum(some, left) if left > 0 else none


func _card(row: Dictionary) -> Dictionary:
	var says := super(row)
	if row.has("sum") and row["enabled"]:
		says["numbers"] = [{"label": row["after"][0], "now": Text.thousands(row["after"][1])}]
	return says


func _footer() -> String:
	if not _slides():
		return super()
	return "{key:move_up}/{key:move_down}  choose      {key:move_left}/{key:move_right}  adjust      " + "{key:interact}  " + _verb() + "      " + "Esc  close"


# ---- the sums --------------------------------------------------------------------------

## The two lines and their coins, over the list and not in its rows, which are
## made again at each step of a drag.
func _lay() -> void:
	super()
	for label: String in [IN, OUT]:
		var slider := SumSlider.new()
		slider.name = "sum_" + label.to_lower()
		slider.moved.connect(_moved.bind(label))
		book.add_child(slider)
		_sliders[label] = slider


## Whether left and right move a sum: on a row with one, and money to move.
func _slides() -> bool:
	return not resting and rows[selected].has("sum") and rows[selected]["enabled"]


func _command(event: InputEvent) -> Callable:
	for way: int in [-1, 1]:
		if event.is_action_pressed("move_left" if way < 0 else "move_right", true):
			if resting:
				return _select.bind(selected)
			if _slides():
				return _step.bind(way)
	return super(event)


func _step(way: int) -> void:
	var row := rows[selected]
	_moved(SumSlider.stepped(row["sum"], way, row["most"]), row["label"])


## The coin of the row `label` was moved to `sum`, which chooses that row.
func _moved(sum: int, label: String) -> void:
	var index := rows.find_custom(func(row: Dictionary) -> bool: return row["label"] == label)
	var was: int = rows[index]["sum"]
	_sums[label] = sum
	if resting or index != selected:
		_select(index)
	elif sum != was:
		status.text = ""
		Sound.play("ui_tick")
		_refresh()


func show_rows(things: Array[Dictionary], on_row: int) -> void:
	super(things, on_row)
	var m: Dictionary = marks["list"]
	for label in _sliders:
		var index := things.find_custom(func(row: Dictionary) -> bool: return row["label"] == label)
		var slider := _sliders[label]
		slider.visible = index >= first and index < first + int(m["rows"]) and things[index]["enabled"]
		slider.position = Vector2(m["at"][0] + marks["sum"]["line"][0], m["at"][1] + (index - first) * m["step"] + marks["sum"]["line"][1]) * Book.PX
		if slider.visible:
			slider.show_sum(things[index]["sum"], things[index]["most"])


func _fill_row(row: Control, one: Dictionary, chosen: bool) -> void:
	super(row, one, chosen)
	if one.has("sum") and one["enabled"]:
		word(row, marks["sum"]["says"], Text.thousands(one["sum"]), UiStyle.LAMP if chosen else UiStyle.INK, true)
		word(row, marks["sum"]["keeps"], one["keeps"], UiStyle.FADED)
