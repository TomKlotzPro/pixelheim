class_name ProblemNote
extends Logger
## areas: screen save
## What a player hands over when something went wrong: a note the pause menu
## puts on the clipboard, to paste wherever they talk to whoever gave them the
## game (the game itself sends nothing). It leaves the first line to them, says
## the version, the place, the machine and the last errors the engine told, and
## ends on the hero's save code: the whole of it pasted in Saves brings that
## very moment back (SaveCodec.pasted).

## How many errors it remembers, each once, and how much of each (characters).
const KEPT := 5
const LONG := 200

static var _heard := PackedStringArray()
static var _guard := Mutex.new()


static func text() -> String:
	var at := GameState.world
	var size := DisplayServer.window_get_size()
	var lines := PackedStringArray([
		Text.t("What happened:"),
		"",
		" ".join(["Pixelheim", SaveCodec.game_version(), at.map_id, at.cell]),
		" ".join([_machine(), RenderingServer.get_video_adapter_name(), size, int(Engine.get_frames_per_second()), "fps"]),
	])
	_guard.lock()
	lines.append_array(_heard)
	_guard.unlock()
	lines.append(GameState.save_code())
	return "\n".join(lines)


## The browser as it names itself, or the system.
static func _machine() -> String:
	if OS.has_feature("web"):
		return str(JavaScriptBridge.eval("navigator.userAgent"))
	return OS.get_name() + " " + OS.get_version()


## The engine's own call, from any of its threads (GameState hands it this).
func _log_error(function: String, file: String, line: int, code: String, rationale: String, _to_editor: bool, kind: int, _traces: Array[ScriptBacktrace]) -> void:
	if kind == ERROR_TYPE_WARNING:
		return
	var said := ("%s:%d %s: %s" % [file.get_file(), line, function, code if rationale == "" else rationale]).left(LONG)
	_guard.lock()
	if not _heard.has(said):
		_heard.append(said)
		_heard = _heard.slice(maxi(_heard.size() - KEPT, 0))
	_guard.unlock()
