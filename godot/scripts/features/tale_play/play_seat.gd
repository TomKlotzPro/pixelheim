class_name PlaySeat
extends ThroneSeat
## areas: town rooms story
## The hero in the good chair, a chair on two crates at the side of the house: seen
## from the side, turned to the stage.


func _ready() -> void:
	super()
	var row: int = FigureArt.HERO["right"][0]
	for part in _halves:
		part.region_rect.position.y += row * HeroArt.CELL
