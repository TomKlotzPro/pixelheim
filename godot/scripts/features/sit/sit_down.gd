class_name SitDown
extends SitHome
## areas: travel night town +town-age*
## Down by the fountain, off his shoulder, and he is away again (SitRide): nobody makes a
## speech of it any more.


func _ready() -> void:
	_comes()
	_plays()


func _plays() -> void:
	await _lands()
	await _beast.plays_out("settles_free", true, 0.1)
	_beast.rests("watches_free", true, 0.34)
	await _gets_off()
	set_process(false)
	hold_hero(false)
	_puts_back()
	busy = false
	await _beast.plays_out("rises_free", true, 0.13)
	await _beast.flies_off(GOES_UP, 0.4 if still() else GOES_S)
	_beast.queue_free()
	queue_free()


func says() -> String:
	return "down:" + _beast.play
