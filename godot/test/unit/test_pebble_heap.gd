extends GutTest
## areas: town quest rooms
## How the pebbles lie in the two jars (PebbleHeap), and the journal's page of them
## (JournalJar) for every deed there is.

var _was: Dictionary


func before_each() -> void:
	_was = GameState.progression.pebbles.duplicate(true)


func after_each() -> void:
	GameState.progression.pebbles = _was
	GameState.settings.large_text = false


## The two jars: [inside, the stones' sizes].
func _jars() -> Array:
	var marks := BookSheet.of("jar").marks
	return [[marks["inside"], marks["sizes"], true], [WorldArt.about(JarLayer.FAMILY, "jar")["inside"], WorldArt.about(JarLayer.FAMILY, "pebbles")["sizes"], false]]


## One more never moves those before it, and every one is in the glass.
func test_they_lie_where_they_fell() -> void:
	for jar: Array in _jars():
		var sizes := range(30).map(func(n: int) -> Array: return jar[1][n * 7 % (jar[1] as Array).size()])
		var rests := PebbleHeap.lie(jar[0], sizes, jar[2])
		for many in [1, 12, 29]:
			assert_eq(PebbleHeap.lie(jar[0], sizes.slice(0, many), jar[2]), rests.slice(0, many))
		for n in rests.size():
			for row in range(rests[n].y, rests[n].y + int(sizes[n][1])):
				assert_between(rests[n].x, int(jar[0][row][0]), int(jar[0][row][1]) - int(sizes[n][0]) + 1)


## Questions with one pebble each; any other deed's is its id without its answer.
const EACH := ["keep", "lean", "parcel", "share"]


## All that one hero can have laid, one answer a question, the largest stones there are,
## lies under the mouth of the journal's jar: a table grown past that wants smaller ones
## drawn. Sela's own, a thumb high, is full to the brim long before, the last one on top.
func test_a_whole_life_goes_in() -> void:
	var heaviest := {}
	for id: String in Pebbles.data()["deeds"]:
		var asked := id if id.get_slice(":", 0) in EACH else id.left(id.rfind(":"))
		heaviest[asked] = maxi(heaviest.get(asked, 0), absi(int(Pebbles.deed(id)["weighs"])))
	for jar: Array in _jars():
		var each := (jar[1] as Array).size() / PebbleHeap.WEIGHTS
		var sizes := heaviest.values().map(func(weight: int) -> Array: return jar[1][(mini(weight, PebbleHeap.WEIGHTS) - 1) * each])
		var places := {}
		for rest in PebbleHeap.lie(jar[0], sizes, jar[2]):
			places[rest] = true
		assert_gte(places.size(), sizes.size() if jar[2] else 30, "full at %d of %d" % [places.size(), sizes.size()])


## The page says every deed, black, white or put right, without one line over another
## nor over what the jar brings, in both sizes of text.
func test_every_deed_has_room_on_the_page() -> void:
	for large: bool in [false, true]:
		GameState.settings.large_text = large
		GameState.progression.pebbles = {}
		for id: String in Pebbles.data()["deeds"]:
			GameState.progression.pebbles[id] = {"day": 1}
		var journal := JournalScreen.new()
		journal.tab = "jar"
		add_child_autofree(journal)
		await wait_process_frames(2)
		var mark := BookSheet.of("jar").marked("page")
		for n in journal.count():
			journal.choose(n)
			var words := journal.about.get_children().filter(func(node: Node) -> bool: return node is Label)
			for label: Label in words:
				var box := Rect2(label.position, label.get_combined_minimum_size())
				assert_lte(box.position.x + box.size.x, (JournalScreen.RIGHT_ENDS + 1.0) * Book.PX, label.text)
				assert_lte(box.end.y, (mark["today"] as float) * Book.PX + 6.0, label.text)
		journal.queue_free()
		await wait_process_frames(1)
