class_name FeastArt
## areas: rooms town
## Everybody's frames at table (tools/hand/folk_feast.py, folk/feast.png): cut
## into their own set the first time they sit down, "feast_<pose>_<way>" beside
## their walk.

## How fast each pose plays, in frames a second.
const PACE := {"rest": 0.9, "eat": 1.6, "cup": 0.9, "toast": 1.4, "clap": 7.0, "laugh": 5.0, "talk": 2.4, "nap": 0.6}


## The animation of `look` doing `pose` at table, facing `dir`.
static func at_table(frames: SpriteFrames, look: String, pose: String, dir: String) -> String:
	var anim := "feast_%s_%s" % [pose, dir]
	if not frames.has_animation(anim):
		_cut(frames, look)
	return anim if frames.has_animation(anim) else Figures.pick(frames, "idle", dir)


static func _cut(frames: SpriteFrames, look: String) -> void:
	var said := FigureArt.table("folk/feast.json")
	var row := (said["who"] as Array).find(look)
	if row < 0:
		return
	var sheet := load("res://assets/world/folk/feast.png") as Texture2D
	var other := Figures.mirrored(sheet)
	var size := int(said["cell"])
	var at := Vector2(said["at"][0], said["at"][1])
	for pose: String in said["frames"]:
		for dir: String in ["down", "right", "left"]:
			var anim := "feast_%s_%s" % [pose, dir]
			frames.add_animation(anim)
			frames.set_animation_speed(anim, PACE[pose])
			for beat in int(said["frames"][pose][1]):
				var column := int(said["frames"][pose][0]) + beat + (0 if dir == "down" else int(said["side"]))
				var frame := AtlasTexture.new()
				frame.atlas = other if dir == "left" else sheet
				frame.region = Rect2(sheet.get_width() - (column + 1) * size if dir == "left" else column * size, row * size, size, size)
				# As large as a person's own cell, the figure where it was.
				frame.margin = Rect2(at, Vector2.ONE * (HeroArt.CELL - size))
				frames.add_frame(anim, frame)
