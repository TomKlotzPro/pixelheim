class_name BankScreen
extends LedgerScreen
## areas: town
## Mirelle's bank (Bank.tsx), open once she has settled in town: a savings
## pot that grows by the day-wheel, one caravan at a time, and expansions on
## owned businesses. Everything resolves from world steps, like the web.

const DEPOSITS := [100, 500, 2000]
## What the savings hold when the coins on her table stand a pile higher.
const PILES := [1, 1000, 5000]


func _title() -> String:
	return "Mirelle's bank"


func _intro() -> String:
	return "Idle gold is lazy gold. Savings, a caravan, an expansion: put it to work."


func _view() -> String:
	var held := int((GameState.holdings.investments().get("savings", {}) as Dictionary).get("principal", 0))
	return "bank_%d" % PILES.filter(func(pile: int) -> bool: return held >= pile).size()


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
		lines.append(Text.t("%dg deposited, %dg earned so far (at most %dg).") % [
			now["principal"], now["earned"], Town.savings_cap(int(now["principal"])),
		])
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
	var grows := Text.t("Her savings pay by the day, whether you call or not. Take them back whenever you like.")
	for amount: int in DEPOSITS:
		out.append({
			"label": Text.sum(Text.t("Deposit %dg"), amount), "cost": {}, "gold": amount, "enabled": GameState.pack.gold >= amount,
			"icon": ItemIcons.texture("gold_pile"), "words": grows, "verb": Text.t("deposit"),
			"why": "Not enough gold.",
			"action": func() -> String: return Text.sum(Text.t("Deposited %dg."), amount) if GameState.holdings.bank_deposit(amount) else "",
		})
	var purse := GameState.pack.gold
	out.append({
		"label": "Deposit all", "cost": {"gold": purse}, "enabled": purse > 0, "why": "Not a coin to deposit.",
		"icon": ItemIcons.texture("gold_pile"), "words": grows, "verb": Text.t("deposit"),
		"action": func() -> String:
			var all := GameState.pack.gold
			return Text.sum(Text.t("Deposited %dg."), all) if GameState.holdings.bank_deposit(all) else "",
	})
	var savings: Dictionary = inv.get("savings", {})
	out.append({
		"label": "Withdraw all", "enabled": not savings.is_empty(), "why": "Nothing to withdraw.",
		"verb": Text.t("withdraw"),
		"icon": ItemIcons.texture("home_strongbox"), "words": Text.t("All you put in and all it earned, back in your purse."),
		"note": "" if savings.is_empty() else Text.coins(Town.savings_value(savings, GameState.holdings.steps_now(), GameState.holdings.perk_grown("settler_mirelle"))),
		"action": func() -> String: return Text.sum(Text.t("Withdrawn: %dg. Mirelle stamps the ledger."), GameState.holdings.bank_withdraw()),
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
