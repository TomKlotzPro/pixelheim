extends Feature
## areas: dungeon combat +seacave* +shafts* +cellars* +icecave* +vault*
## The story bosses' own rooms (BossRooms): their layer.


func layers() -> Dictionary[String, MapLayer]:
	return {"boss_rooms": BossRooms.new()}

