class_name HorseFeature
extends Feature
## areas: travel field town story
## Tomorrow in the world (Horseback says where and when, Tomorrow is him): the whistle,
## E beside him, Wren's words as she lends him, and how often he has come. Its flows are
## in tools/flows.d/horse.txt.


static func words() -> Dictionary:
	return Text.doc("horse")


## The key: he comes, or one gets on him, or off. In the village and under a roof he is
## heard from where he waits.
static func whistle(world: World) -> void:
	if world.player.aloft or world.player.chasing != null or world.player.stepping:
		return
	var him := Tomorrow.of(world)
	if him == null and Horseback.goes(world.map.id):
		him = Tomorrow.new()
		him.name = Tomorrow.NAME
		him.world = world
		him.hide()
		world.actors.add_child(him)
	if him == null:
		Sound.play("whistle")
		world.messages.flash(words()["waits_town" if world.map.id == "town" else "waits"])
		return
	if him.at == Tomorrow.STANDS and not him.in_reach() or not him.visible:
		Sound.play("whistle")
		Horseback.came(GameState)
	him.called()


## Whether he is who E is for: in reach, with nothing else there and nobody.
static func at_hand(world: World) -> bool:
	var him := Tomorrow.of(world)
	return him != null and him.in_reach() and world.player.mount == null


## E on him: up, once he is lent; till then he is Wren's, and looks at their hat.
static func met(world: World) -> void:
	var him := Tomorrow.of(world)
	if Horseback.lent(GameState):
		him.get_on()
		return
	world.player.face(him.global_position - world.player.global_position)
	world.player.drawing.reach()
	PetLight.heart(him, Vector2(0, -36))
	Sound.play("skill_docked", true, 1.0, Pet.VOICE_DB)
	world.messages.flash(words()["wrens" if not Horseback.owed(GameState) else "owed"])


## Wren has the leather: he is theirs to ride, from this word on.
static func lends(world: World, npc: Dictionary, box: DialogueBox) -> bool:
	if npc["id"] != Horseback.WREN or not Horseback.owed(GameState):
		return false
	GameState.mark_seen(Horseback.LENT)
	GameState.dialogue_closed.connect(func(_who: String) -> void: world.hud.hint("horse"), CONNECT_ONE_SHOT)
	box.npc = npc.merged({"id": "tale", "lines": words()["lends" if world.map.id != "town" else "lends_town"]}, true)
	world.add_child(box)
	return true


## `--horse`: he is lent, and waits by the gate (`lent`), stands by the hero (`by`), has them
## in the saddle (`ridden`) or was left on a cell of the map (`31,12`); `owed`, Wren has her
## leather and hasn't said so yet, as in a save from before him.
func before_first_map(flags: HarnessFlags) -> void:
	var how := flags.value("--horse")
	if how == "":
		return
	if how == "owed":
		GameState.progression.quests[Horseback.ERRAND] = {"progress": 2, "done": true}
		return
	GameState.mark_seen(Horseback.LENT)
	if "," in how:
		Horseback.left(GameState, flags.value("--map", "town"), Vector2i(int(how.get_slice(",", 0)), int(how.get_slice(",", 1))))


func step_horse(h: Harness) -> void:
	var how := h.flags.value("--horse")
	if how not in ["by", "ridden"]:
		return
	Horseback.left(GameState, h.world.map.id, h.world.player_cell)
	Tomorrow.keep(h.world)
	if how == "ridden":
		Tomorrow.of(h.world).get_on()


## Whose he is, what he is at and where, how he goes, and his prints in the snow if any:
## lent:ridden@48,30:trot.prints7.
func field_horse(report: HarnessReport) -> String:
	var whose := "lent" if Horseback.lent(GameState) else "owed" if Horseback.owed(GameState) else "wrens"
	var him := Tomorrow.of(report.world)
	if him == null:
		var left := Horseback.stands(GameState)
		return "%s:left@%s:%d,%d" % [whose, left["mapId"], left["x"], left["y"]]
	var cell := Packs.cell_of(him.global_position)
	return "%s:%s@%d,%d:%s" % [whose, ["stands", "comes", "steps", "goes", "ridden"][him.at], cell.x, cell.y, him.gait if him.speed > 1.0 else "still"] + (".prints%d" % HoofPrints.count(report.world) if HoofPrints.count(report.world) > 0 else "")
