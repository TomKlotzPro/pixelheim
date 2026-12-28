extends Feature
## areas: dungeon combat +seacave* +shafts* +cellars* +icecave* +vault*
## The story bosses' own rooms (BossRooms): their layer, and the lantern
## Rimefang sleeps round, gone from its nest once it is up.


func layers() -> Dictionary[String, MapLayer]:
	return {"boss_rooms": BossRooms.new()}


func every_second(world: World) -> void:
	BossRooms.put_out(world.view, world.foes.boss_hunting() != null)
