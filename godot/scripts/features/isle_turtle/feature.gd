extends Feature
## areas: travel
## The isle that won't hold still (Turtle, IsleTurtle), plugged in: where she lies each
## morning, E on her ground, at the capstan, on her brow and with Anselm, who has drawn
## this sea eleven hundred times.

const WHO := {"id": "anselm", "name": "Anselm", "sprite": IsleTurtle.WHO}


func layers() -> Dictionary[String, MapLayer]:
	return {"isle_turtle": TurtleLayer.new()}


func every_second(world: World) -> void:
	# Never under anybody's eyes: only while the hero is on no water of hers.
	if world.map.id != Offing.MAP and Turtle.roam(GameState, Gathering.day_of(GameState.world.steps)) and is_instance_valid(IsleTurtle.here):
		IsleTurtle.here.settle()


func _here(world: World) -> IsleTurtle:
	if not IsleTurtle.about(world):
		return null
	IsleTurtle.here.world = world
	return IsleTurtle.here


## What E does on her, facing `cell`: "" for nothing.
func _does(world: World, cell: Vector2i) -> String:
	var isle := _here(world)
	if isle == null or isle.phase != IsleTurtle.LIES:
		return ""
	if isle.carries(world.player.global_position):
		return "ride"
	if not world.map.afoot.has(world.player_cell):
		return ""
	var at := isle.local(world.player_cell)
	var faced := isle.local(cell)
	if faced == Turtle.ANSELM or Rect2i(Turtle.ANSELM - Vector2i.ONE, Vector2i(3, 4)).has_point(at) or faced in [Turtle.STANDS["desk"], Turtle.STANDS["desk"] + Vector2i.RIGHT]:
		return "talk"
	if faced in Turtle.GOATS:
		return "goat"
	if faced == Turtle.STANDS["hut"]:
		return "hut"
	match Turtle.beat(GameState):
		"chain":
			return "wind" if maxi(absi(at.x - Turtle.CAPSTAN.x), absi(at.y - Turtle.CAPSTAN.y)) <= 2 else ""
		"wake":
			return "wake"
		"itch":
			return "scratch" if cell != Things.NOWHERE and world.map.afoot.get(cell, false) else ""
	return ""


## Facing her map on the wall at home.
static func _framed(world: World, cell: Vector2i) -> bool:
	var at: Vector2i = TurtleLayer.HANGS.get(world.map.id + world.map.variant, Things.NOWHERE)
	return at != Things.NOWHERE and GameState.has_seen(Turtle.MAP_GIVEN) and cell.x == at.x and absi(cell.y - at.y) <= 1


## Behind the great oak, where nobody draws.
func _behind(world: World, cell: Vector2i) -> bool:
	return IsleTurtle.about(world) and IsleTurtle.here.local(cell) == Turtle.STANDS["oak_b"] and IsleTurtle.here.local(world.player_cell).y < Turtle.STANDS["oak_b"].y


func prompt_at(world: World, cell: Vector2i) -> Variant:
	if _framed(world, cell):
		return Rect2(TurtleLayer.HANGS[world.map.id + world.map.variant] * 16 + Vector2i(-7, 0), Vector2(30, 26))
	var hero := Rect2(world.player.position - Vector2(8, 24), Vector2(16, 32))
	match _does(world, cell):
		"":
			return null
		"ride", "wake":
			return hero
		"talk":
			return Rect2(IsleTurtle.here.position + Vector2(Turtle.ANSELM * 16) + Vector2(0, -16), Vector2(16, 28))
		"wind":
			return Rect2(IsleTurtle.here.position + Vector2(Turtle.CAPSTAN * 16) + Vector2(-8, -24), Vector2(32, 40))
	return Rect2(cell * 16, Vector2.ONE * 16)


func interact(world: World, cell: Vector2i) -> bool:
	if _framed(world, cell):
		world.messages.flash(Text.t("Number eleven hundred and one. In the corner, in pencil: « Not to scale. Nothing could be. »"))
		return true
	if _behind(world, cell):
		GameState.mark_seen("isle:turtle:ruler")
		world.messages.flash(Text.t("A ruler hangs from a nail, and a note: « Measure from the goats to the shore, dear. Every morning. Look UP. »"))
		return true
	var isle := _here(world)
	match _does(world, cell):
		"ride":
			isle.carry()
		"talk":
			_talk(world)
		"goat":
			world.messages.flash([Text.t("The goat knows something. It is not going to be the one to say it."), Text.t("It chews, and looks at the rocks, and then at you."), Text.t("It leans when the ground leans. It has had practice.")][Turtle.GOATS.find(isle.local(cell))])
		"hut":
			world.messages.flash(Text.t("One bed, one stove, one thousand and ninety-nine maps. The last one is on the door, as a draught-stopper."))
		"wind":
			isle.take_bar()
		"wake":
			isle.wake()
		"scratch":
			isle.scratch(cell)
		_:
			return false
	return true


# --- Anselm -----------------------------------------------------------------------------

## His lines at each beat, and once she is a friend a line a day.
static func lines() -> Array:
	match Turtle.beat(GameState):
		"meet":
			return [
				Text.t("Mind the draft! I've drawn this sea eleven hundred times. It's a good island. It won't hold still."),
				Text.t("I suspected the sea. Then my ruler. Then my wife. She left. She took the ruler."),
				Text.t("And the ground shivers when I sharpen a pencil on it. Borrow my oar, give it a scratch. The goats always look at the same spot. I put it down to religion."),
			]
		"itch":
			return [Text.t("Left a bit? I never look up when I draw. Ask the goats, they've been staring at it all morning.")]
		"chain", "wake":
			return [
				Text.t("It PURRED. I have written down « subsidence », with a question mark."),
				Text.t("That old chain runs from the capstan to the rocks. Some ship's anchor. I never had the arms for it. Or the curiosity, my wife said."),
			]
		"map":
			return [
				Text.t("She has eyes. Eleven hundred maps, and I was drawing her HAT."),
				Text.t("Here. Number eleven hundred and one. It's the first that's true. Hang it somewhere that holds still."),
				Text.t("I've called her Patience. It was that or my wife's name, and it's the same name."),
			]
	return [[
		Text.t("Stand on her brow and point. She likes being asked. I only ever complained."),
		Text.t("I've written to my wife: « It was the island. » She wrote back: « I know. I left you the ruler. »"),
		Text.t("I've stopped drawing where she is. I draw where she's been. It's called history, and it holds still."),
		Text.t("The goats don't say « I told you so ». They say it every morning, at six."),
	][Gathering.day_of(GameState.world.steps) % 4]]


func _talk(world: World) -> void:
	var box := DialogueBox.new()
	box.npc = WHO.merged({"lines": lines()})
	var beat := Turtle.beat(GameState)
	if beat in ["meet", "map"]:
		world.interaction.talks.once_heard(func() -> void:
			if beat == "meet":
				GameState.mark_seen(Turtle.TOLD)
				world.messages.flash(Text.t("Anselm's oar. E scratches the ground before you."))
			else:
				GameState.mark_seen(Turtle.MAP_GIVEN)
				Sound.play("pickup")
				world.messages.flash(Text.t("Anselm's first true map. It will hang at home, and there is a jade scale on your boat's prow."))
			GameState.save_now())
	world.add_child(box)


# --- The harness --------------------------------------------------------------------------

## `--turtle itch|chain|wake|map|friend`: that far with her; `,at:49,86` lies her there,
## `,way:4` points her so.
func before_first_map(flags: HarnessFlags) -> void:
	if not flags.has("--turtle"):
		return
	var said := flags.list("--turtle")
	var i := 0
	while i < said.size():
		var word := said[i]
		i += 1
		if word.begins_with("at:"):
			Turtle.moor(Vector2i(int(word.trim_prefix("at:")), int(said[i])), Turtle.place(GameState)["way"], GameState)
			i += 1
		elif word.begins_with("way:"):
			Turtle.moor(Turtle.place(GameState)["at"], int(word.trim_prefix("way:")), GameState)
		elif word in ["itch", "chain", "wake", "map", "friend"]:
			GameState.mark_seen(Turtle.TOLD)
			if word != "itch":
				GameState.settlement.turtle["itches"] = Turtle.ITCHES.size()
			if word in ["wake", "map", "friend"]:
				GameState.settlement.turtle["free"] = true
			if word in ["map", "friend"]:
				GameState.mark_seen(Turtle.FRIEND)
			if word == "friend":
				GameState.mark_seen(Turtle.MAP_GIVEN)


## The same, once the map stands: `scratch:7,3` there (from her middle), `wind` the capstan
## round till the chain parts (`wind:1`, once about), `ride:r:3` carries them those seconds,
## `rest` lies her down.
func step_turtle(h: Harness) -> void:
	var isle := _here(h.world)
	if isle == null:
		return
	var said := h.flags.list("--turtle")
	for i in said.size():
		var word := said[i].get_slice(":", 0)
		var what := said[i].get_slice(":", 1)
		match word:
			"scratch":
				isle._since = 9.0
				isle.scratch(Vector2i(int(what), int(said[i + 1])) + Vector2i((isle.position / 16.0).round()))
				await _ticks(h, 30)
			"wind":
				isle._stand_hero(Turtle.CAPSTAN + Vector2i(2, 0) + Vector2i((isle.position / 16.0).round()))
				isle.take_bar()
				for _tick in 1500:
					if isle.phase != IsleTurtle.WINDS or float(what) > 0.0 and absf(isle._turned) >= TAU * float(what):
						break
					h.world.player.scripted_dir = Vector2(-sin(isle._bar), cos(isle._bar))
					await h.get_tree().physics_frame
				h.world.player.scripted_dir = Vector2.ZERO
			"wakes":
				await _ticks(h, int(60.0 * float(what)))
			"ride":
				if isle.phase == IsleTurtle.LIES:
					isle._stand_hero(isle._brow_cell())
					isle.carry()
				h.world.player.scripted_dir = {"l": Vector2.LEFT, "r": Vector2.RIGHT, "u": Vector2.UP, "d": Vector2.DOWN}.get(what, Vector2.ZERO)
				await _ticks(h, int(60.0 * float(said[i].get_slice(":", 2))))
				h.world.player.scripted_dir = Vector2.ZERO
			"rest":
				await isle.rest()


func _ticks(h: Harness, count: int) -> void:
	for _tick in count:
		await h.get_tree().physics_frame


## Where she lies, the way she points and what there is to do: 37,26:6:itch1.
func field_turtle(report: HarnessReport) -> String:
	if not IsleTurtle.about(report.world):
		return ""
	var isle := IsleTurtle.here
	var at := Vector2i((isle.position / 16.0).round())
	return "%d,%d:%d:%s%d:%s" % [at.x, at.y, isle._way, Turtle.beat(GameState), Turtle.itches(GameState), ["lies", "winds", "wakes", "swims"][isle.phase]]
