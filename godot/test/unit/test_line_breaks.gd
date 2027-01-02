extends GutTest
## What the browser breaks its lines by is the engine's own data less its dictionaries
## (tools/icu_trim.py). Once the engine has another ICU ours no longer loads, and an
## exported game breaks a line after any space, a no-break one too: run the tool again.

const OURS := "res://icudt_godot.dat"


func test_ours_has_every_rule_of_the_engines_and_no_dictionary() -> void:
	var whole := _items(TextServerManager.get_primary_interface().get_support_data())
	assert_true(whole.any(func(name: String) -> bool: return name.ends_with("/brkitr/line.brk")), "the rule for a line")
	assert_eq(_items(FileAccess.get_file_as_bytes(OURS)), whole.filter(func(name: String) -> bool: return not name.ends_with(".dict")))


## The names in an ICU package, its version in each.
static func _items(data: PackedByteArray) -> Array[String]:
	var out: Array[String] = []
	var body := data.decode_u16(0)
	for i in data.decode_u32(body):
		var at := body + data.decode_u32(body + 4 + 8 * i)
		out.append(data.slice(at, data.find(0, at)).get_string_from_ascii())
	return out
