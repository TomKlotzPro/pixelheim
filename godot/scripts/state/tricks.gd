class_name Tricks
## areas: combat field screen
## A common foe's one trick (PIX-489), by its kind, so every fight reads
## differently: the slime splits, the dire wolf bites and runs, the goblin
## snatches gold, the skeleton rises once from its bones, the ghost fades,
## the crab guards with its shell. Since PIX-617 every region has one: their
## cousins later on do the same (the frost wolf, the digger and the
## cutthroat, the hollow guard and the bone knight, the wendigo and the
## shade), the yeti and the mammoth charge, the wyvern and the imp swoop and
## the troll mends. PIX-644: the orcs and the turncoats rally, the goblin
## digger burrows, and the last kinds take tricks the game had (the goblin
## spearman charges, the golem rises from its rubble, the mimic and the
## smuggler snatch gold). PIX-646: a golem rises only as the last of its
## pack, and the smugglers' gunner volleys down a marked lane. Pure, over
## combat.json's "tricks" numbers;
## trick_brain.gd, riding on the enemy, does the moving and the drawing. An
## elite has its kind's trick besides its family's move; a boss or a named
## monster never, nor a slime's small halves.

const TILE := 16.0
## How far round the hero a circling wolf's next step leads, in radians.
const CIRCLE_STEP := 0.5


## `fighter`'s trick, {} for one without.
static func of(fighter: Dictionary) -> Dictionary:
	if fighter.get("small", false) or Bestiary.fights_like_boss(fighter):
		return {}
	return Bestiary.trick(String(fighter["id"]))


## The Bestiary's line for a kind's trick, "" for a kind without.
static func says(monster_id: String) -> String:
	return String(Bestiary.trick(monster_id).get("says", ""))


## One of the small ones `fighter` bursts into (split): a share of its
## health, its bite and its pay, never an elite, and never splitting again.
static func small(fighter: Dictionary, trick: Dictionary) -> Dictionary:
	var half := fighter.duplicate(true)
	half["small"] = true
	half["elite"] = false
	half["name"] = Text.t("Small %s") % String(Bestiary.monster(fighter["id"])["name"])
	half["maxHp"] = maxi(1, roundi(int(fighter["maxHp"]) * float(trick["hp"])))
	half["hp"] = half["maxHp"]
	half["attack"] = maxi(1, roundi(int(fighter["attack"]) * float(trick["attack"])))
	half["xp"] = maxi(1, roundi(int(fighter["xp"]) * float(trick["xp"])))
	half["gold"] = maxi(1, roundi(int(fighter["gold"]) * float(trick["gold"])))
	return half


## The coins a snatch takes from `gold` carried by a foe of `level`: its
## share, never more than `perLevel` a level, a coin at least while there
## is one.
static func snatched(gold: int, level: int, trick: Dictionary) -> int:
	if gold <= 0:
		return 0
	return clampi(roundi(gold * float(trick["share"])), 1, mini(gold, int(trick["perLevel"]) * level))


## What a slain snatcher gives for the `taken` coins: them and half again.
static func given_back(taken: int, trick: Dictionary) -> int:
	return ceili(taken * float(trick["back"]))


## The health a pile of bones stands up with (rise).
static func risen(max_hp: int, trick: Dictionary) -> int:
	return maxi(1, roundi(max_hp * float(trick["hp"])))


## Whether a foe struck at `struck_at` (game seconds, oldest first, this
## blow's last) fades now: `hits` of them within `within` seconds, and
## `every` seconds since it last came back (`faded_at`).
static func fades(struck_at: Array, faded_at: float, trick: Dictionary) -> bool:
	var hits := int(trick["hits"])
	if struck_at.size() < hits:
		return false
	var now := float(struck_at[-1])
	return now - float(struck_at[-hits]) <= float(trick["within"]) and now - faded_at >= float(trick["every"])


## Whether a blow from `to_blow` away meets the shell: within the trick's
## arc about `front`, the way the claws were raised.
static func in_front(front: Vector2, to_blow: Vector2, trick: Dictionary) -> bool:
	if front == Vector2.ZERO or to_blow == Vector2.ZERO:
		return true
	return absf(front.angle_to(to_blow)) <= deg_to_rad(float(trick["arc"])) / 2.0


## What a blow of `damage` does to a raised shell: its `front` share from
## the front (1 at least), whole from the side or the back.
static func shelled(damage: int, front: Vector2, to_blow: Vector2, trick: Dictionary) -> int:
	return maxi(1, roundi(damage * float(trick["front"]))) if in_front(front, to_blow, trick) else damage


## Where a wolf out of the fight's reach stands (hitrun): its place in the
## ring round the hero (`ring_spot`, Vector2.INF alone) pushed out to the
## circle, or alone a step further round them (`turn`: 1 or -1), so it
## circles.
static func circle_spot(hero: Vector2, at: Vector2, ring_spot: Vector2, turn: float, trick: Dictionary) -> Vector2:
	var radius := float(trick["circle"]) * TILE
	if ring_spot != Vector2.INF and ring_spot.distance_to(hero) >= 1.0:
		return hero + (ring_spot - hero).normalized() * radius
	var out := (at - hero).normalized() if at != hero else Vector2.RIGHT
	return hero + out.rotated(CIRCLE_STEP * turn) * radius


## `spot` brought back within a wolf's leash of its `home` (hitrun): a
## cell inside where a chase is given up (Packs.gives_up), so circling out
## there it still fights.
static func leashed(spot: Vector2, home: Vector2) -> Vector2:
	return home + (spot - home).limit_length(Packs.tiles("giveUpTiles") - TILE)


## Whether a wolf standing `at` has the hero within its dart (hitrun): a
## cell and a half past its circle.
static func in_dart(at: Vector2, hero: Vector2, trick: Dictionary) -> bool:
	return at.distance_to(hero) <= (float(trick["circle"]) + 1.5) * TILE


## Whether a wolf may dart now (a pack takes turns): nobody else's turn
## (`taken`), and the breath after the last one over (`free_at`).
static func may_dart(taken: bool, now: float, free_at: float) -> bool:
	return not taken and now >= free_at


## Where a faded ghost may come back, `reach` from the hero, best first:
## behind them (the far side from where it stood, `from`), then either side,
## then where it came from.
static func beside(hero: Vector2, from: Vector2, reach: float) -> Array[Vector2]:
	var away := (hero - from).normalized() if hero != from else Vector2.RIGHT
	var spots: Array[Vector2] = []
	for turn: float in [0.0, PI / 2.0, -PI / 2.0, PI]:
		spots.append(hero + away.rotated(turn) * reach)
	return spots


## How far a charge from `at` toward the `hero` runs, in pixels: `past`
## cells beyond them, `length` at most, a cell shorter at a time where
## running straight that far would meet a wall or water, a cell at least.
## It stops just past them rather than running off: winded at their side,
## it still holds its pack's place pressing in (Packs.ring), so the rest
## wait as they did.
static func rush_length(map: MapData, at: Vector2, hero: Vector2, trick: Dictionary) -> float:
	var way := (hero - at).normalized() if hero != at else Vector2.DOWN
	var cells := minf(float(trick["length"]), at.distance_to(hero) / TILE + float(trick["past"]))
	while cells > 1.0 and not Packs.walks_straight(map, at, at + way * cells * TILE):
		cells -= 1.0
	return maxf(cells, 1.0) * TILE


## Whether a troll mends now (regrow): below its `below` share of health,
## unstruck for `wait` seconds (`unstruck`), its last mend behind it
## (`ready_in` run out) and nothing burning or festering in it (`ailing`).
static func mends(hp: int, max_hp: int, unstruck: float, ready_in: float, ailing: bool, trick: Dictionary) -> bool:
	return hp < max_hp * float(trick["below"]) and unstruck >= float(trick["wait"]) and ready_in <= 0.0 and not ailing


## The health a mending troll gets back each `tick` seconds: its `share`
## spread over the mend's `seconds`, a point at least.
static func mended(max_hp: int, tick: float, trick: Dictionary) -> int:
	return maxi(1, roundi(max_hp * float(trick["share"]) * tick / float(trick["seconds"])))
