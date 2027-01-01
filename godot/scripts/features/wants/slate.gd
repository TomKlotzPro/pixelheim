class_name Slate
extends Node2D
## areas: trade town
## The slate by a place's counter: what it lacks today (Wants), chalked up as two
## pictures, one rubbed out once it has had enough. The same pictures on a small slate
## of their own stand in the counter's list and by the place's name on the map.

const ART := "slates"

var place := {}
## What is chalked on it, to draw it again only when that changes.
var _says := ""


## The small slate with `item_id` on it.
static func tag(item_id: String) -> Texture2D:
	return WorldArt.texture(ART, "tag_" + item_id)


func _ready() -> void:
	look()


func look() -> void:
	var rows := Wants.lacks(place["id"], GameState)
	var says := " ".join(rows.map(func(row: Dictionary) -> String: return "%s:%s" % [row["itemId"], Wants.left(place["id"], row["itemId"], GameState) > 0]))
	if says == _says:
		return
	_says = says
	for child in get_children():
		child.queue_free()
	var stand := WorldArt.sprite(ART, "stand")
	add_child(stand)
	var at: Array = WorldArt.about(ART, "stand")["chalks"]
	for i in rows.size():
		var missed: bool = Wants.left(place["id"], rows[i]["itemId"], GameState) > 0
		for piece: String in ["chalk_" + String(rows[i]["itemId"])] + ([] if missed else ["rubbed"]):
			var chalk := Sprite2D.new()
			chalk.texture = WorldArt.texture(ART, piece)
			chalk.centered = false
			chalk.position = stand.offset + Vector2(at[i][0], at[i][1]) - Vector2.ONE
			chalk.modulate.a = 1.0 if missed or piece == "rubbed" else 0.3
			add_child(chalk)
