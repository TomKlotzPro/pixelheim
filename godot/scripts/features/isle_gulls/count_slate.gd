class_name CountSlate
extends Node2D
## areas: travel town
## Signe's count, chalked on its slate: how many they are this morning, and under it a
## stroke for each of the hero's own that has come home. One stands by her school, one
## at the hero's, where somebody small keeps it up to date.

const DIGITS := ["757557", "262227", "717447", "717117", "557111", "747117", "747557", "711222", "757757", "757117"]
const CHALK := Color("e8e3ee")

var _shown := -1


## The slate's figures, its picture's upper left corner at `root`'s own.
static func stand(root: Node2D) -> void:
	var said := WorldArt.about(GullRockLayer.ART, "slate")
	var slate := CountSlate.new()
	slate.position = root.get_child(0).position - WorldArt.foot(GullRockLayer.ART, "slate") + Vector2(said["board"][0], said["board"][1])
	root.add_child(slate)


func _process(_delta: float) -> void:
	if _shown != Pufflings.count(GameState):
		_shown = Pufflings.count(GameState)
		queue_redraw()


func _draw() -> void:
	var text := str(Pufflings.count(GameState))
	for i in text.length():
		var rows: String = DIGITS[int(text[i])]
		for y in rows.length():
			for x in 3:
				if int(rows[y]) & (4 >> x):
					draw_rect(Rect2(3 + i * 5 + x, 2 + y, 1, 1), CHALK)
	for i in mini(Pufflings.back(GameState), 24):
		if i % 5 == 4:
			draw_line(Vector2(3 + (i / 5) * 6 - 1, 16), Vector2(3 + (i / 5) * 6 + 4, 12), CHALK)
		else:
			draw_rect(Rect2(3 + (i / 5) * 6 + i % 5, 12, 1, 4), CHALK)
