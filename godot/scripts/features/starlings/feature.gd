extends Feature
## areas: travel field +greyhold*
## The starlings over Greyhold at dusk (StarlingDusk says when, Starlings
## draws them): one flight an evening, begun while somebody is out there to
## see it. In the harness `--starlings` puts one at a given second and the
## report's starlings= says where it is, their rows beside this script and
## their flows in tools/flows.d/starlings.txt.

## The day of the last flight: there is one an evening.
var _came := -1


func every_second(world: World) -> void:
	if world.map == null or world.map.id != StarlingDusk.MAP or Starlings.of(world.view) != null:
		return
	var day := StarlingDusk.day_at(GameState.world.steps, int(GameState.progression.post.stamps.get(StarlingDusk.MAP, -1)))
	if day >= 0 and day != _came:
		_came = day
		Starlings.come_over(world.view)


## `--starlings 20`: a flight so many seconds in, whatever the hour.
func step_starlings(h: Harness) -> void:
	var here := Starlings.of(h.world.view)
	if here != null:
		here.free()
	Starlings.come_over(h.world.view, float(h.flags.value("--starlings")))


func field_starlings(report: HarnessReport) -> String:
	var flock := Starlings.of(report.world.view)
	return flock.describe() if flock != null else ""
