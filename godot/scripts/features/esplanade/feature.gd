extends Feature
## areas: town night +town-age*
## Before the castle: what stands there (Esplanade, its map layer), what E
## reads on each of the Five's plinths, and the report's esplanade=, its row
## beside this script and its flows in tools/flows.d/esplanade.txt.

## How much of what is read the prompt stands over: the plinth, not the hat.
const PLINTH := Vector2(28, 24)


func layers() -> Dictionary[String, MapLayer]:
	return {"esplanade": Esplanade.new()}


## What is cut on the plinth of `piece`, or what there is to say of it; "" for
## what speaks for itself.
static func says(piece: String) -> String:
	match piece:
		"statue_tam": return Text.t("Tam. He cooked for five, all the way up. Somebody still leaves him pepper.")
		"statue_oskar": return Text.t("Oskar. He carried the most and complained the loudest. The pigeon came later.")
		"statue_liane": return Text.t("Liane. She did the sums and wrote everything down, this line included.")
		"statue_morvax": return Text.t("Morvax. He paid for everything. His plinth is two inches taller, and nobody will say why.")
		"statue_maren": return Text.t("Maren. She has asked twice for it to come down. Somebody knitted it a scarf instead.")
		"plinth", "statue_fallen": return Text.t("Oskar, flat on his back in the grass. He'd complain, if it weren't so comfortable.")
		"fountain_dry": return Text.t("Dry since the old kings. There's still a coin in it, so somebody is still waiting.")
		"barrow": return Text.t("The gardener's hat. The gardener left when the bell rang for dinner.")
	return ""


func prompt_at(world: World, cell: Vector2i) -> Variant:
	var one := Esplanade.at(world.map, cell)
	if one.is_empty() or says(one["piece"]) == "":
		return null
	return Rect2(Esplanade.foot(one) - Vector2(PLINTH.x / 2.0, PLINTH.y), PLINTH)


func interact(world: World, cell: Vector2i) -> bool:
	var one := Esplanade.at(world.map, cell)
	if one.is_empty() or says(one["piece"]) == "":
		return false
	Sound.play("ui_page")
	world.messages.flash(says(one["piece"]))
	return true


# --- The report's fields, by name ---------------------------------------------

func field_esplanade(report: HarnessReport) -> String:
	return Esplanade.describe(report.world.map)
