extends RefCounted
## The cars parked on campus: real models of the ones common in the Philippines, built in Blender by
## script (tools/blender/car_kit.py and one script per car) into models/car_<id>.glb. A model is one
## mesh with its nose to -z and its middle on the ground at the origin; its surfaces are named Paint,
## Glass, Chrome, Gloss and Trim, and get the materials below. Gloss (lamps, alloys, black trim that
## shines) and Trim (rubber, plastic, the letters) carry their colours at the corners.

## Each model's half width and half length on the ground (metres), for parking and walking round it.
const MODELS := {
	"fortuner": Vector2(0.98, 2.42),
}
## Roughness, metal and reflection by surface.
const SHINE := {
	"Paint": [0.26, 0.0, 0.4],
	"Glass": [0.12, 0.0, 0.24],
	"Chrome": [0.2, 0.9, 0.5],
	"Gloss": [0.25, 0.05, 0.3],
	"Trim": [0.8, 0.0, 0.25],
}
const TINTS := {"Glass": Color("10161a"), "Chrome": Color("d8dce0")}

static var _made := {}

static func half_size(model: String) -> Vector2:
	return MODELS[model]

## A parked car in its own colour, standing at `at` (its middle, on the ground), its nose to -z turned
## by `turn` about the vertical. It has a name, so merge_static leaves it whole.
static func park(root: Node3D, model: String, at: Vector3, colour: Color, turn := 0.0) -> MeshInstance3D:
	var car := MeshInstance3D.new()
	car.name = "Car %s %d %d" % [model, roundi(at.x * 10.0), roundi(at.z * 10.0)]
	car.mesh = _mesh(model)
	for i in car.mesh.get_surface_count():
		car.set_surface_override_material(i, _material(car.mesh.surface_get_material(i).resource_name, colour))
	car.position = at
	car.rotation.y = turn
	root.add_child(car)
	return car

static func _mesh(model: String) -> Mesh:
	if not _made.has(model):
		var scene: Node = (load("res://models/car_%s.glb" % model) as PackedScene).instantiate()
		_made[model] = (scene.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
		scene.free()
	return _made[model]

static func _material(surface: String, colour: Color) -> StandardMaterial3D:
	var tint: Color = colour if surface == "Paint" else TINTS.get(surface, Color.WHITE)
	var key := surface + tint.to_html()
	if not _made.has(key):
		var shine: Array = SHINE[surface]
		var made := StandardMaterial3D.new()
		made.albedo_color = tint
		made.vertex_color_use_as_albedo = surface in ["Gloss", "Trim"]
		made.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT
		made.roughness = shine[0]
		made.metallic = shine[1]
		made.metallic_specular = shine[2]
		_made[key] = made
	return _made[key]
