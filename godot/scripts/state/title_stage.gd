class_name TitleStage
## areas: title
## The title's scene (PIX-574): which Pixelheim stands behind the logo, the
## clock its evening runs on and the path its camera drifts along. The title
## shows the game itself (World, MapView, the LightRig), so all it needs is
## this: a town, an hour for each second the menu has been up, and where
## the camera stands then. Pure, so the loading picture (the scene at its
## first second, `keyart`) and a launch's first frame are the same frame.

## The town's age behind the title: the City, everything built.
const TIER := Town.MAX_TIER
## A day whose evening is dry (`test_title_stage` holds it: no shower from
## FROM to TO, so no rain falls on the title).
const DAY := 2
## The evening, in minutes of the day: from the golden hour (the light
## warm, the shadows long), through the windows lighting one by one
## (DayNight.WINDOWS_FIRST, 18:15) and the street lamps (19:55), to full
## night (Lights.DAY_LIGHT's, 21:15), over DUSK_S seconds of the menu. Then
## the night holds: the lamps and the lit windows are the picture to rest on.
const FROM := 17 * 60 + 45
const TO := 21 * 60 + 15
const DUSK_S := 80.0
## The camera's path, in cells of the town: from the square (the hall's
## slate roof behind the name and the menu, the fountain and the town
## gathered round it at dusk under them), east along the street past the
## market, to the smithy, the river and its bridge, on a curve bent toward
## BEND. One way takes PATH_S, then it drifts back: about 3 art pixels a
## second.
## Half a cell below the square's middle, so the folk gathered at its south
## edge stand whole in the first frame (no head cut by the bottom).
const START := Vector2(40.5, 21.25)
const BEND := Vector2(52.0, 20.75)
const END := Vector2(62.0, 16.5)
const PATH_S := 130.0


## The world's steps (DayNight: a step a minute, six o'clock the first)
## `seconds` after the title opened.
static func steps_at(seconds: float) -> float:
	var minute := lerpf(FROM, TO, clampf(seconds / DUSK_S, 0.0, 1.0))
	return DAY * DayNight.DAY_CYCLE_STEPS + minute - DayNight.MORNING_MINUTE


## Where the camera stands `seconds` in, in the town's pixels, on a whole
## screen pixel at the game's zoom: easing out of its first frame, along
## the curve and back for as long as the title is up. `still` (Reduce
## motion) holds it on its first frame.
static func camera_at(seconds: float, still := false) -> Vector2:
	var along := 0.0 if still else smoothstep(0.0, 1.0, pingpong(seconds / PATH_S, 1.0))
	var cell := START.lerp(BEND, along).lerp(BEND.lerp(END, along), along)
	return (cell * World.TILE * CameraRig.ZOOM).round() / CameraRig.ZOOM
