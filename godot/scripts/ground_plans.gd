class_name GroundPlans
extends RefCounted
## areas: travel field
## The plans of a map its ground's shader reads (region_tint): how the grass
## grows, where rock and sea lie, how deep the sea is, the ice, the paving, a
## floor painted whole (Streets.floor_of), the lawns a fire took, what stains a mine's ground. All on one sheet, one under the other: a browser gives a
## shader sixteen pictures and Godot binds its own (lights, shadows, normals)
## from the ninth on, so a ninth of ours reads as one of those, and past them
## the ground isn't drawn at all (test_everything_loads counts them).

## The plans a sheet can hold, each with its `<name>_plan` in the shader.
const NAMES := ["meadow", "rock", "bed", "ice", "paved", "floor", "burnt", "mine"]


## Lays `plans` (name -> Image) on one sheet for `material`, each with its own
## edge once more round it, so it is read there as if it lay alone.
static func lay(material: ShaderMaterial, plans: Dictionary) -> void:
	var size := Vector2i.ZERO
	for image: Image in plans.values():
		size = Vector2i(maxi(size.x, image.get_width() + 2), size.y + image.get_height() + 2)
	var sheet := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	var at := Vector2i.ONE
	for plan: String in plans:
		var image := (plans[plan] as Image).duplicate() as Image
		image.convert(Image.FORMAT_RGBA8)
		var whole := Rect2i(Vector2i.ZERO, image.get_size())
		for step: Vector2i in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1), Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.ZERO]:
			sheet.blit_rect(image, whole, at + step)
		material.set_shader_parameter("%s_plan" % plan, Vector4(at.x, at.y, whole.size.x, whole.size.y))
		at.y += whole.size.y + 2
	material.set_shader_parameter("plans", ImageTexture.create_from_image(sheet))


## The plan `plan` of `material`, as it was laid.
static func read(material: ShaderMaterial, plan: String) -> Image:
	var at: Vector4 = material.get_shader_parameter("%s_plan" % plan)
	return (material.get_shader_parameter("plans") as Texture2D).get_image().get_region(Rect2i(int(at.x), int(at.y), int(at.z), int(at.w)))
