extends RefCounted
## Builds the APS frontage in Godot: the long classroom wing, entrance canopy,
## taller balcony block, stair tower, the five-floor canteen wing and the street.
## Ported from src/drafts/aps-browser (same coordinates, metres, Y up, +Z to the road).
## Proportions are approximate, from the walk photos, not a surveyed model.
##
## The plan is an L, as on the campus: the canteen wing stands forward from the
## stair tower towards the road, its stalls facing west onto a brick patio in the
## corner, and the road bends round the patio with lawn inside the bend.

const COLUMN_X: Array[float] = [-7.5, -3.4, 3.4, 7.5]
## Canteen piers, stalls and steps are in the wing's own frame (see canteen_local).
const CANTEEN_PIERS: Array[float] = [36.8, 46.25, 55.75, 65.2]
## The canteen's stalls (canteen frame: x along the hall, z from the back wall at -7 to the
## patio): each [centre, facing, name, sign colour, ink]. The three named ones keep their
## signs; the rest are plain. Ate Lorna (npcs.gd) stands at GRANNY JINGS's counter.
const STALL_SIZE := Vector2(2.3, 1.6)
const STALL_ISLANDS: Array[float] = [44.4, 52.6]
const STALL_ROW_X := 64.25
## Each stall in the end-wall row is narrower, so four fit along the hall's depth.
const ROW_STALL := 1.8
const STALL_LIGHTS: Array[Vector2] = [Vector2(44.4, -1.2), Vector2(52.6, -1.2), Vector2(61.6, -2.7), Vector2(48.5, -6.0)]
## The blue tables between the stalls (canteen frame).
const CANTEEN_TABLES: Array[Vector2] = [Vector2(48.5, -4.2), Vector2(48.5, -1.1), Vector2(57.2, -4.2), Vector2(57.2, -1.1),
	Vector2(60.6, -4.2), Vector2(60.6, -1.1)]
## The hall's back is open (the photos from inside): stone-clad pillars at the back edge
## (local z -7.0), a low wall with a steel rail between them, and two gaps (x from..to) with
## a step down to the strip outside; a scalloped awning outside over the back.
const BACK_EDGE := -7.0
const BACK_GAPS: Array[Vector2] = [Vector2(42.0, 43.8), Vector2(58.4, 60.2)]

static func in_back_gap(x: float) -> bool:
	for gap in BACK_GAPS:
		if x >= gap.x and x <= gap.y:
			return true
	return false

static func stalls() -> Array:
	var list := []
	var plain := ["e2b04a", "6f9a5a", "c9763f", "7a8fb8", "b8a07a", "8e5a8a", "d9c7a0", "5f8f8a", "c75a5a"]
	var n := 0
	for island in STALL_ISLANDS.size():
		var x: float = STALL_ISLANDS[island]
		for row in [[-4.6, Vector2(0, -1)], [-3.0, Vector2(0, 1)]]:
			for side in [-1.0, 1.0]:
				var sign := ["", plain[n % plain.size()], "1d1d1d"]
				if row[0] == -4.6 and side < 0.0:
					sign = [["HAU COOP", "f2d23a", "c8222e"], ["RINA'S FOOD", "7a1f1f", "f6e7c8"]][island]
				if row[0] == -3.0 and side < 0.0:
					sign = [["YUM-YUMS", "eee3cc", "34528a"], ["GRANNY JINGS", "c36f59", "fff3da"]][island]
				list.append([Vector2(x + side * STALL_SIZE.x / 2.0, row[0]), row[1], STALL_SIZE, sign[0], sign[1], sign[2]])
				n += 1
	for k in 4:
		var sign := ["BYFROST", "426db4", "ffffff"] if k == 0 else ["", plain[(n + k) % plain.size()], "1d1d1d"]
		list.append([Vector2(STALL_ROW_X, 0.05 - k * ROW_STALL), Vector2(-1, 0), Vector2(ROW_STALL, STALL_SIZE.y), sign[0], sign[1], sign[2]])
	return list

## Inside a stall or a table and its benches (canteen frame).
static func in_stall(x: float, z: float) -> bool:
	for x0 in STALL_ISLANDS:
		if absf(x - x0) < STALL_SIZE.x + 0.1 and z > -5.4 - 0.1 and z < -2.2 + 0.55:
			return true
	if x > STALL_ROW_X - STALL_SIZE.y / 2.0 - 0.55 and z < 0.95 + 0.1:
		return true
	for table in CANTEEN_TABLES:
		if absf(x - table.x) < 0.95 and absf(z - table.y) < 0.95:
			return true
	return false
## The wing's frame: world x = CANTEEN_ORIGIN.x - local z, world z = CANTEEN_ORIGIN.y + local x.
## Its tip lands on the plan's z 24.9 (OSM); its first 4.7 m sit inside the stair
## tower's footprint, where the real wing meets the main block.
const CANTEEN_ORIGIN := Vector2(36.0, -40.7)
## The patio bend's centre (see roads.gd): the road turns a quarter circle about it.
const BEND := Vector2(8.5, 20.5)
## The APS wing's west end: the plan puts it at x -62.2, beside PGN.
const WING_WEST := -63.0
## Patio umbrellas (world), clear of the canteen steps (z 8.3..12.3).
const PATIO_TABLES: Array[Vector2] = [Vector2(23.0, 3.0), Vector2(28.2, 3.2), Vector2(25.2, 9.6),
	Vector2(29.8, 15.8), Vector2(29.8, 21.0)]
## The patio's tall LED street lights, at its kerb side.
const STREET_LIGHTS: Array[Vector2] = [Vector2(26.9, 5.6), Vector2(26.9, 18.4)]
## The corner where the road turns south past PGN ("APS LEFT SIDE"): a dirt garden
## outside the turn with bamboo, shade trees, red-tipped shrubs and a green-netted
## enclosure behind a yellow mesh fence.
const GARDEN_TURN := Vector2(-44.5, 21.5)
const GARDEN_EDGE := 17.6
const LEAVES_SHADER := preload("res://shaders/leaves.gdshader")
const Roads := preload("res://roads.gd")
const Chapel := preload("res://areas/chapel.gd")
const ChapelGrounds := preload("res://areas/chapel_grounds.gd")
const ChapelInside := preload("res://areas/chapel_inside.gd")
const Plots := preload("res://areas/plots.gd")
const Gym := preload("res://areas/gym.gd")
const Hallway := preload("res://areas/hallway.gd")
const Sjh := preload("res://areas/sjh.gd")
const Mgn := preload("res://areas/mgn.gd")
const MiddleRoad := preload("res://areas/middle_road.gd")
const StudentCenter := preload("res://areas/student_center.gd")
const Djdn := preload("res://areas/djdn.gd")
const SideGate := preload("res://areas/side_gate.gd")
const Epiphany := preload("res://areas/epiphany.gd")
const Rotonda := preload("res://areas/rotonda.gd")
const Pgn := preload("res://areas/pgn.gd")
const Formation := preload("res://areas/formation.gd")
const Aero := preload("res://areas/aero.gd")
const CoveredCourt := preload("res://areas/court.gd")
const BesideAps := preload("res://areas/beside_aps.gd")
const SacredHeart := preload("res://areas/sh.gd")

## Texture world size in metres per 128 px tile. Triplanar world mapping keeps
## the pixel density even on every face, so long walls never stretch their texels.
const TILE_METRES := {"stucco": 4.0, "stone": 1.1, "road": 5.0, "tile": 3.2,
	"brick": 2.0, "wood": 1.5, "metal": 2.0, "grass": 3.0, "dirt": 2.5, "pavers": 2.4,
	"concrete": 4.0, "slate": 2.4, "solar": 1.0, "ribbed": 1.6, "sheet": 2.0, "clay": 2.0, "floor": 2.4, "ledge": 1.2,
	"octagon": 2.4, "turfstone": 2.4, "setts": 2.4, "paint": 2.4, "whitesheet": 2.0, "octagon_grey": 2.4, "washed": 2.8, "broomed": 2.8, "bark": 1.4, "slab": 2.4, "circles": 2.6, "lawn": 4.0, "diamond": 2.4, "herringbone": 1.6, "travertine": 2.4, "cotto": 3.2, "marble": 1.6,
	"ashlar": 3.2, "cladding": 4.0, "epoxy": 4.0, "chipped": 2.8, "slates": 3.2, "stamped": 2.4, "gilded": 4.0}
## Wall kinds that weather: drawn a second time with shaders/weathering.gdshader, a
## grime band at their foot and faint paint patches over them.
const WEATHERED := ["stucco", "concrete", "brick", "stone", "ledge", "ashlar"]
const WEATHERING_SHADER := preload("res://shaders/weathering.gdshader")
const SECTION_SHADER := preload("res://shaders/section.gdshader")
## Worn paving's second pass (worn()).
const GROUND_SHADER := preload("res://shaders/ground_wear.gdshader")
const PALETTE := {"stucco": "d7d6cb", "stone": "b6a385", "road": "899093", "tile": "d6d1c3",
	"brick": "a7957b", "wood": "8b6b4e", "glass": "455965", "metal": "8c9b9e", "grass": "7c8a5f",
	"dirt": "9a8566", "pavers": "a69b8d", "floor": "d9bfa9", "ledge": "8a7d6a",
	"concrete": "a3a49c", "slate": "605e5c", "solar": "26364f", "ribbed": "a9aeae", "sheet": "8d6152", "clay": "925f49",
	"octagon": "946352", "paint": "f4f4f2", "whitesheet": "d0cdc1", "octagon_grey": "55524e", "washed": "c3b8ac", "broomed": "a39f95", "bark": "77685a", "slab": "ddd2bf", "circles": "a4523b", "lawn": "6f8a4b",
	"diamond": "ebe3d3", "herringbone": "5f5c55", "turfstone": "5f6150", "setts": "565b60", "travertine": "cdb99c", "cotto": "c4674a", "marble": "efede7",
	"ashlar": "4a4c52", "cladding": "e6e8ea", "epoxy": "5b6469", "chipped": "e4e6e3", "slates": "8a8074", "stamped": "85755a", "gilded": "c99d54"}

var root: Node3D
var lamps: Array[Light3D] = []
## Emissive materials whose glow follows the time of day: [material, day energy, night energy].
var glows: Array = []
## What shows by day only: a glass front's reflection.
var by_day: Array[Node3D] = []
## Every tree built: (x, y, z) of its foot and its height, for the leaves and light shafts.
var trees: Array[Vector4] = []
var box_count := 0
var _batches := {}
var _materials := {}
var _textures := {}
var _room_glass: StandardMaterial3D
var _streaks: Array[StandardMaterial3D] = []
var _weathering: ShaderMaterial
var _ground_wear: ShaderMaterial
var _grass := {} # Tuft kind -> its material
var _card_meshes := {}

static func canteen_local(x: float, z: float) -> Vector2:
	return Vector2(z - CANTEEN_ORIGIN.y, CANTEEN_ORIGIN.x - x)

static func canteen_world(local_x: float, local_z: float) -> Vector2:
	return Vector2(CANTEEN_ORIGIN.x - local_z, CANTEEN_ORIGIN.y + local_x)

## Distance across the road (see roads.gd): under 4 is the building side
## (sidewalk, patio), 4..11 the carriageway between its kerbs, over 11 the lawn.
static func across_road(x: float, z: float) -> float:
	return Roads.across(x, z)

static func in_garden(x: float, z: float) -> bool:
	var inside_corner := x < GARDEN_TURN.x and x > -62.0 and z < GARDEN_TURN.y and z > 0.3
	return inside_corner and Vector2(x, z).distance_to(GARDEN_TURN) > GARDEN_EDGE

## Where the student may walk outside the buildings: the north road and the APS
## front, the patio and canteen, the road past the canteen's tip, the lanes beside APS
## and the Covered Court, the west road, the chapel, its parking and the lawns and walks round it,
## and the east road down past the gym with its apron and lane.
static func walkable_ground(x: float, z: float) -> bool:
	var across := across_road(x, z)
	if across >= 2.2 and across <= 10.6:
		return true # carriageway and sidewalks
	if Gym.on_apron(x, z) or Gym.inside(x, z):
		return true
	if x > -44.5 and x < 36.8 and z > -1.0 and across < 4.0:
		return true # the APS front, its corridor and the patio
	if BesideAps.walkable(x, z) or Hallway.in_hall(x, z) or Sjh.walkable(x, z) or Mgn.walkable(x, z) or MiddleRoad.walkable(x, z) \
			or StudentCenter.walkable(x, z) or Pgn.walkable(x, z) or Formation.walkable(x, z) or Aero.walkable(x, z) or CoveredCourt.walkable(x, z) \
			or SacredHeart.walkable(x, z) or Djdn.walkable(x, z) or SideGate.walkable(x, z) or Epiphany.walkable(x, z) or Rotonda.walkable(x, z):
		return true
	return Chapel.walkable(x, z) or ChapelGrounds.walkable(x, z)

static func in_canteen(x: float, z: float) -> bool:
	var local := canteen_local(x, z)
	return local.x > 36.5 and local.x < 65.5 and local.y > -7.45 and local.y < 3.3

## level is the height the walker stands at now (NAN: the ground, for a jump or a
## teleport); it picks the storey inside the gym, where the lobby and the stands overlap.
static func blocked(x: float, z: float, level := NAN) -> bool:
	for column in COLUMN_X:
		if absf(x - column) < 0.48 and absf(z - 3.05) < 0.48:
			return true
	if x > 30.95 and x < 36.8 and z < 0.65:
		return true # solid stair tower
	var local := canteen_local(x, z)
	if in_canteen(x, z):
		if local.x < 41.5 or local.x > 65.3:
			return true # the end walls, and the part inside the tower
		if local.y < BACK_EDGE + 0.2 and not in_back_gap(local.x):
			return true # the low wall along the open back
	elif not walkable_ground(x, z) or in_garden(x, z) or Plots.occupied(x, z):
		return true
	elif Chapel.blocked(x, z) or ChapelInside.blocked(x, z) or ChapelGrounds.blocked(x, z) or Gym.blocked(x, z, level) or Hallway.blocked(x, z) or Sjh.blocked(x, z) or Mgn.blocked(x, z) or MiddleRoad.blocked(x, z) \
			or StudentCenter.blocked(x, z) or Pgn.blocked(x, z) or Formation.blocked(x, z) or Aero.blocked(x, z) or CoveredCourt.blocked(x, z) \
			or BesideAps.blocked(x, z) or SacredHeart.blocked(x, z) or Djdn.blocked(x, z, level) or SideGate.blocked(x, z) or Epiphany.blocked(x, z) or Rotonda.blocked(x, z):
		return true
	for post in STREET_LIGHTS:
		if Vector2(x, z).distance_to(post) < 0.3:
			return true
	for column in CANTEEN_PIERS:
		if absf(local.x - column) < 0.58 and absf(local.y - 1.45) < 0.58:
			return true
	if local.x > 36.3 and local.x < 65.7 and (local.x < 48.8 or local.x > 53.2) and absf(local.y - 2.68) < 0.22:
		return true # patio rail, open at the steps
	if in_canteen(x, z) and in_stall(local.x, local.y):
		return true
	for table in PATIO_TABLES:
		if Vector2(x, z).distance_to(table) < 1.12:
			return true
	return false

static func floor_height(x: float, z: float, level := NAN) -> float:
	var local := canteen_local(x, z)
	if local.x >= 36.5 and local.x <= 65.5 and local.y < 2.45 and local.y > -7.45:
		return 0.45 if local.y > BACK_EDGE - 0.1 else 0.2 # the step down out of the back
	if local.x > 49.0 and local.x < 53.0 and local.y <= 3.26 and local.y >= 2.45:
		return 0.15 if local.y > 2.8 else 0.3
	var heart := SacredHeart.floor_height(x, z)
	if not is_nan(heart):
		return heart
	var beside := BesideAps.floor_height(x, z)
	if not is_nan(beside):
		return beside
	var court := CoveredCourt.floor_height(x, z)
	if not is_nan(court):
		return court
	var gym := Gym.floor_height(x, z, level)
	if not is_nan(gym):
		return gym
	var yard := Aero.floor_height(x, z)
	if not is_nan(yard):
		return yard
	var middle := MiddleRoad.floor_height(x, z)
	if not is_nan(middle):
		return middle
	var lane := Pgn.floor_height(x, z)
	if not is_nan(lane):
		return lane
	var arcade := StudentCenter.floor_height(x, z)
	if not is_nan(arcade):
		return arcade
	var gate := SideGate.floor_height(x, z)
	if not is_nan(gate):
		return gate
	var angels := Epiphany.floor_height(x, z)
	if not is_nan(angels):
		return angels
	var drive := Rotonda.floor_height(x, z)
	if not is_nan(drive):
		return drive
	var main := Djdn.floor_height(x, z, level)
	if not is_nan(main):
		return main
	var across := across_road(x, z)
	if across > 4.135 and across < 10.865:
		return -0.19 # carriageway
	if ((across >= 3.85 and across <= 4.135) or (across >= 10.865 and across <= 11.135)) and not Roads.opened(Vector2(x, z)):
		return 0.0 # kerb
	var formation := Formation.floor_height(x, z)
	if not is_nan(formation):
		return formation
	var entry := Mgn.floor_height(x, z)
	if not is_nan(entry):
		return entry
	var walkway := Sjh.floor_height(x, z)
	if not is_nan(walkway):
		return walkway
	var hall := Hallway.floor_height(x, z)
	if not is_nan(hall):
		return hall
	var nave := ChapelInside.floor_height(x, z)
	if not is_nan(nave):
		return nave
	var plaza := Chapel.floor_height(x, z)
	if not is_nan(plaza):
		return plaza
	var lawn := ChapelGrounds.floor_height(x, z)
	if not is_nan(lawn):
		return lawn
	if absf(x) < 8.75 and z < 3.85:
		return 0.03 # canopy tile
	return -0.04 if across < 4.0 else -0.2

## The outer bounds; blocked() shapes the walkable campus inside them (north, up to the gate
## across the lane behind APS).
static func clamp_position(x: float, z: float) -> Vector2:
	return Vector2(clampf(x, Epiphany.WEST + 0.4, 101.0), clampf(z, SacredHeart.GATE_Z + 0.2, 162.0))

func build(parent: Node3D) -> void:
	root = parent
	_entrance()
	_tower()
	_street()
	_details()
	_patio()
	_left_garden()
	Chapel.new().build(self)
	ChapelInside.new().build(self)
	ChapelGrounds.new().build(self)
	Hallway.new().build(self)
	Sjh.new().build(self)
	Mgn.new().build(self)
	MiddleRoad.new().build(self)
	StudentCenter.new().build(self)
	Djdn.new().build(self)
	SideGate.new().build(self)
	Epiphany.new().build(self)
	Rotonda.new().build(self)
	Pgn.new().build(self)
	Formation.new().build(self)
	Aero.new().build(self)
	CoveredCourt.new().build(self)
	BesideAps.new().build(self)
	SacredHeart.new().build(self)
	Plots.new().build(self)
	Gym.new().build(self)
	_grasses()
	_flush()
	# The canteen wing is built in its old straight-frontage coordinates under a
	# turned pivot, so its stalls face the patio across the corner.
	var wing := Node3D.new()
	wing.name = "CanteenWing"
	wing.transform = Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(CANTEEN_ORIGIN.x, 0, CANTEEN_ORIGIN.y))
	parent.add_child(wing)
	root = wing
	_canteen()
	_flush()
	root = parent
	_flush()
	merge_static(parent)

# --- Static batching ----------------------------------------------------------

## Merged meshes cover at most this many metres a side, so off-screen ones are still culled.
const MERGE_CELL := 24.0
## Box batches of this many or more stay one MultiMesh (already a single draw).
const MERGE_BELOW := 20

## Bakes the many small static meshes and small box batches under each node into one mesh
## per material, shadow mode and MERGE_CELL square: ~11,000 draws become ~2,800. Only
## unnamed leaf nodes are merged (named ones are looked up or changed at run time), with
## StandardMaterial3Ds that are opaque or alpha-scissor (their textures are world-mapped,
## so a baked vertex looks the same) and the leaf cards (see _flat_mesh's colours).
static func merge_static(node: Node) -> void:
	_merge_under(node)
	_flat.clear()
	_shapes.clear()
	_committed.clear()

## Built meshes' arrays by mesh id, kept until merge_static has baked them.
static var _committed := {}

## SurfaceTool.commit(), keeping the arrays for merge_static (every built mesh goes through here).
func commit(tool: SurfaceTool) -> ArrayMesh:
	var arrays := tool.commit_to_arrays()
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_committed[mesh.get_instance_id()] = arrays
	return mesh

static func _merge_under(node: Node) -> void:
	var groups := {}
	for child in node.get_children():
		if child.get_child_count() > 0 or not str(child.name).begins_with("@"):
			_merge_under(child)
			continue
		var parts := _mergeable(child)
		for part: Array in parts:
			var placed: Transform3D = part[1]
			var cell := Vector2i(floori(placed.origin.x / MERGE_CELL), floori(placed.origin.z / MERGE_CELL))
			var key := [part[2].get_instance_id(), (child as GeometryInstance3D).cast_shadow, cell]
			if not groups.has(key):
				groups[key] = {"material": part[2], "cast": (child as GeometryInstance3D).cast_shadow, "parts": []}
			(groups[key]["parts"] as Array).append(part)
		if not parts.is_empty():
			child.free()
	for group: Dictionary in groups.values():
		var sways: bool = group["material"] is ShaderMaterial
		var vertices := PackedVector3Array()
		var normals := PackedVector3Array()
		var uvs := PackedVector2Array()
		var colours := PackedColorArray()
		for part: Array in group["parts"]:
			var flat: Array = part[0]
			var placed: Transform3D = part[1]
			vertices.append_array(placed * (flat[0] as PackedVector3Array))
			normals.append_array(Transform3D(placed.basis, Vector3.ZERO) * (flat[1] as PackedVector3Array))
			uvs.append_array(flat[2])
			if sways:
				# a leaf card sways along its own x (leaves.gdshader): baked, that direction goes
				# in its vertex colour, alpha 0.5 marking it (a mesh without colours reads white)
				var along := placed.basis.x
				var tint := PackedColorArray()
				tint.resize((flat[0] as PackedVector3Array).size())
				tint.fill(Color(along.x * 0.5 + 0.5, along.y * 0.5 + 0.5, along.z * 0.5 + 0.5, 0.5))
				colours.append_array(tint)
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = vertices
		arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_TEX_UV] = uvs
		if sways:
			arrays[Mesh.ARRAY_COLOR] = colours
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var merged := MeshInstance3D.new()
		merged.mesh = mesh
		merged.material_override = group["material"]
		merged.cast_shadow = group["cast"]
		node.add_child(merged)

## [flat mesh, transform in the parent, material] for each piece of a node that can be baked, or [].
static func _mergeable(child: Node) -> Array:
	if not (child is GeometryInstance3D) or not (child as GeometryInstance3D).visible or child.get_script() != null:
		return []
	var g := child as GeometryInstance3D
	if g.transparency != 0.0 or g.material_overlay != null or g.visibility_range_end != 0.0 or g.layers != 1 			or g.extra_cull_margin != 0.0 or g.gi_mode != GeometryInstance3D.GI_MODE_STATIC or not _rigid(g.transform.basis):
		return []
	if child is MultiMeshInstance3D:
		var multi := (child as MultiMeshInstance3D).multimesh
		if multi == null or multi.instance_count >= MERGE_BELOW or multi.use_colors or multi.use_custom_data 				or multi.visible_instance_count != -1 or not _bakes(multi.mesh, g.material_override):
			return []
		var flat := _flat_mesh(multi.mesh)
		if flat.is_empty():
			return []
		var made := _made(multi.mesh, g.material_override)
		var parts := []
		for i in multi.instance_count:
			var placed := g.transform * multi.get_instance_transform(i)
			if not _rigid(placed.basis):
				return []
			parts.append([flat, placed, made])
		return parts
	if child is MeshInstance3D:
		var instance := child as MeshInstance3D
		var mesh := instance.mesh
		if not _bakes(mesh, g.material_override) or instance.get_surface_override_material_count() > 0 				and instance.get_surface_override_material(0) != null:
			return []
		# a mesh wider than a cell keeps its own bounds (big ground sheets)
		var size := mesh.get_aabb().size
		if maxf(size.x, size.z) > MERGE_CELL:
			return []
		var flat := _flat_mesh(mesh)
		if flat.is_empty():
			return []
		return [[flat, g.transform, _made(mesh, g.material_override)]]
	return []

## Turned or tilted but not scaled or mirrored, so the normals only need turning.
static func _rigid(basis: Basis) -> bool:
	return is_equal_approx(basis.determinant(), 1.0) and is_equal_approx(basis.x.length_squared(), 1.0) 		and is_equal_approx(basis.y.length_squared(), 1.0)

## A mesh's triangles unindexed: [vertices, normals, uvs], or [] without normals.
## Reading a mesh's arrays back from the GPU takes ~2 ms, so it is done as little as possible:
## built meshes keep theirs (commit()); boxes and cylinders are a unit shape read once and
## scaled (their UVs do not depend on the size); anything else is read once per distinct shape.
static var _flat := {}
static var _shapes := {}
static func _flat_mesh(mesh: Mesh) -> Array:
	var id := mesh.get_instance_id()
	if not _flat.has(id):
		if mesh is BoxMesh and (mesh as BoxMesh).subdivide_width == 0 and (mesh as BoxMesh).subdivide_height == 0 				and (mesh as BoxMesh).subdivide_depth == 0:
			_flat[id] = _scaled(_shape("box", BoxMesh.new()), (mesh as BoxMesh).size, false)
		elif mesh is CylinderMesh and (mesh as CylinderMesh).bottom_radius > 0.0 and (mesh as CylinderMesh).height > 0.0:
			var c := mesh as CylinderMesh
			var unit := CylinderMesh.new()
			unit.top_radius = c.top_radius / c.bottom_radius
			unit.bottom_radius = 1.0
			unit.height = 1.0
			unit.radial_segments = c.radial_segments
			unit.rings = c.rings
			unit.cap_top = c.cap_top
			unit.cap_bottom = c.cap_bottom
			var key := "cylinder:%s:%d:%d:%s:%s" % [unit.top_radius, c.radial_segments, c.rings, c.cap_top, c.cap_bottom]
			_flat[id] = _scaled(_shape(key, unit), Vector3(c.bottom_radius, c.height, c.bottom_radius), true)
		elif _committed.has(id):
			_flat[id] = _unindexed(_committed[id])
		else:
			var key := mesh.get_class()
			for property in mesh.get_property_list():
				if property.usage & PROPERTY_USAGE_STORAGE and property.name != "material" and property.name != "resource_name":
					key += ":" + str(mesh.get(property.name))
			_flat[id] = _shape(key, mesh)
	return _flat[id]

static func _shape(key: String, mesh: Mesh) -> Array:
	if not _shapes.has(key):
		_shapes[key] = _unindexed(mesh.surface_get_arrays(0))
	return _shapes[key]

## A unit shape stretched by size; the normals by the inverse (renormalised), unless they are
## all along the axes (a box's), which a stretch leaves as they are.
static func _scaled(flat: Array, size: Vector3, slanted: bool) -> Array:
	if flat.is_empty():
		return []
	var normals: PackedVector3Array = flat[1]
	if slanted:
		normals = Transform3D(Basis.from_scale(Vector3(1.0 / size.x, 1.0 / size.y, 1.0 / size.z)), Vector3.ZERO) * normals
		for k in normals.size():
			normals[k] = normals[k].normalized()
	return [Transform3D(Basis.from_scale(size), Vector3.ZERO) * (flat[0] as PackedVector3Array), normals, flat[2]]

static func _unindexed(arrays: Array) -> Array:
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL] if arrays[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV] if arrays[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
	if normals.size() != vertices.size():
		return []
	if uvs.size() != vertices.size():
		uvs.resize(vertices.size())
	if arrays[Mesh.ARRAY_INDEX] == null:
		return [vertices, normals, uvs]
	var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var t := PackedVector2Array()
	v.resize(index.size())
	n.resize(index.size())
	t.resize(index.size())
	for k in index.size():
		v[k] = vertices[index[k]]
		n[k] = normals[index[k]]
		t[k] = uvs[index[k]]
	return [v, n, t]

static func _made(mesh: Mesh, override: Material) -> Material:
	return override if override != null else mesh.surface_get_material(0)

## One triangle surface, no blend shapes, an opaque or alpha-scissor standard material.
static func _bakes(mesh: Mesh, override: Material) -> bool:
	if mesh == null or mesh.get_surface_count() != 1 or (mesh is ArrayMesh and (mesh as ArrayMesh).get_blend_shape_count() > 0):
		return false
	if mesh is ArrayMesh and (mesh as ArrayMesh).surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES:
		return false # (primitive meshes are always triangles)
	var made := _made(mesh, override)
	if made is ShaderMaterial:
		return (made as ShaderMaterial).shader == LEAVES_SHADER # alpha-scissor, world-phased
	if not (made is StandardMaterial3D):
		return false
	var standard := made as StandardMaterial3D
	if standard.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED or not standard.transparency in [BaseMaterial3D.TRANSPARENCY_DISABLED, BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR]:
		return false
	# the weathering pass reads world positions, like the triplanar textures
	return standard.next_pass == null or (standard.next_pass is ShaderMaterial and (standard.next_pass as ShaderMaterial).shader in [WEATHERING_SHADER, GROUND_SHADER])

# --- Materials --------------------------------------------------------------

func material(kind: String, tint := Color.WHITE) -> StandardMaterial3D:
	var key := kind + ":" + tint.to_html()
	if _materials.has(key):
		return _materials[key]
	var made := StandardMaterial3D.new()
	made.albedo_color = tint
	made.roughness = 0.9
	made.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT
	made.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	made.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS_ANISOTROPIC
	if kind == "glass":
		made.albedo_texture = _texture(kind)
		made.uv1_scale = Vector3(3, 2, 1) # one gradient per face of the box
		made.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
		made.roughness = 0.3
		made.metallic = 0.12
	elif kind != "plain":
		made.albedo_texture = _texture(kind)
		if kind == "paint": # (worn through in places: the ground under it shows)
			made.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			made.alpha_scissor_threshold = 0.5
		made.uv1_triplanar = true
		made.uv1_world_triplanar = true
		made.uv1_triplanar_sharpness = 40.0
		made.uv1_scale = Vector3.ONE / float(TILE_METRES[kind])
	if kind in WEATHERED:
		if _weathering == null:
			_weathering = ShaderMaterial.new()
			_weathering.shader = WEATHERING_SHADER
		made.next_pass = _weathering
	_materials[key] = made
	return made

## A material that shows a solid dark section where the cutaway's near plane slices through a
## closed block (its back faces drawn in the cut colour; see shaders/section.gdshader). Use it on
## the solid masses an interior's cutaway cuts through (the Main Building's rooms). Not merged by
## merge_static (its next pass is its own), so keep it to a few big boxes.
func sectioned(kind: String, tint := Color.WHITE) -> StandardMaterial3D:
	var key := "sectioned:" + kind + ":" + tint.to_html()
	if _materials.has(key):
		return _materials[key]
	var made := material(kind, tint).duplicate() as StandardMaterial3D
	var section := ShaderMaterial.new()
	section.shader = SECTION_SHADER
	section.next_pass = made.next_pass
	made.next_pass = section
	_materials[key] = made
	return made

## Paving that shows its wear: the kind's material with patches and stains over it
## (shaders/ground_wear.gdshader). For ground: walls weather by themselves (WEATHERED).
func worn(kind: String, tint := Color.WHITE) -> StandardMaterial3D:
	var key := "worn:" + kind + ":" + tint.to_html()
	if _materials.has(key):
		return _materials[key]
	if _ground_wear == null:
		_ground_wear = ShaderMaterial.new()
		_ground_wear.shader = GROUND_SHADER
	var made := material(kind, tint).duplicate() as StandardMaterial3D
	made.next_pass = _ground_wear
	_materials[key] = made
	return made

func glow(color: Color, day: float, night: float) -> StandardMaterial3D:
	var made := material("plain", color).duplicate() as StandardMaterial3D
	made.emission_enabled = true
	made.emission = color
	made.emission_energy_multiplier = day
	glows.append([made, day, night])
	return made

func set_night(night: bool) -> void:
	for entry in glows:
		(entry[0] as StandardMaterial3D).emission_energy_multiplier = entry[2] if night else entry[1]
	for light in lamps:
		light.visible = night
	for part in by_day:
		part.visible = not night

func _texture(kind: String) -> Texture2D:
	if _textures.has(kind):
		return _textures[kind]
	var image := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	var random := RandomNumberGenerator.new()
	random.seed = 61015 + kind.hash()
	var base := Color(PALETTE[kind])
	var grain := (2.0 if kind == "stucco" or kind == "road" else (9.0 if kind == "grass" else (4.0 if kind == "lawn" else 5.0))) / 255.0
	for y in 128:
		for x in 128:
			var noise := random.randf_range(-0.5, 0.5) * grain
			image.set_pixel(x, y, Color(base.r + noise, base.g + noise, base.b + noise))
	match kind:
		"stone":
			for y in range(0, 128, 8):
				_rect(image, 0, y, 128, 1, Color("8f8574"))
				var x := -12 if (y / 8) % 2 == 1 else 0
				while x < 128:
					_rect(image, x, y, 1, 8, Color("8f8574"))
					_rect(image, x + 1, y + 1, 23, 1, Color("cec0a8"))
					_rect(image, x + 1, y + 2, 23, 5, Color(0.965, 0.886, 0.745, random.randf() * 0.16))
					x += 24
		"tile":
			for y in 128:
				for x in 128:
					if (x + y) % 64 < 2 or posmod(x - y, 64) < 2:
						image.set_pixel(x, y, Color("91645b"))
					elif x % 64 == 0 or y % 64 == 0:
						image.set_pixel(x, y, Color("bdb8ab"))
		"brick":
			for y in range(-16, 144, 16):
				for x in range(-16, 144, 16):
					var flat := posmod((x + y) / 16, 2) == 0
					var bx := x if flat else x + 1
					var by := y + 1 if flat else y
					_rect(image, bx, by, 16 if flat else 8, 8 if flat else 16, Color("786f5e"))
					_rect(image, bx + 1, by + 1, 14 if flat else 6, 6 if flat else 14,
						Color("b0a18a") if random.randf() > 0.4 else Color("9d927c"))
		"road":
			for i in 160:
				_rect(image, random.randi_range(0, 127), random.randi_range(0, 127), random.randi_range(1, 2), 1,
					Color("a6aaa1") if i % 3 else Color("6f7679"))
		"glass":
			for y in 128:
				var row := Color("a6adad").lerp(Color("929b9d"), float(y) / 127.0)
				for x in 128:
					var sheen := posmod(x - y / 3, 73) < 8
					image.set_pixel(x, y, row.lightened(0.06) if sheen else row)
		"wood":
			for y in range(0, 128, 13):
				_rect(image, 0, y, 128, 1, Color("5f5144"))
				_rect(image, 0, y + 1, 128, 1, Color("b29164"))
		"floor":
			# Peach ceramic tiles, 30 cm square, with light grout and the odd paler tile.
			for ty in 8:
				for tx in 8:
					if random.randf() < 0.18:
						_rect(image, tx * 16, ty * 16, 16, 16, Color(1, 0.97, 0.93, 0.18))
			for line in range(0, 128, 16):
				_rect(image, line, 0, 1, 128, Color("b9a28f"))
				_rect(image, 0, line, 128, 1, Color("b9a28f"))
		"ledge":
			# Ledgestone: thin stacked slates in browns and greys, staggered, with dark gaps.
			var tones: Array[Color] = [Color("6f6252"), Color("8a7b66"), Color("9d8f7a"), Color("5e554a"), Color("a69a86")]
			var y := 0
			while y < 128:
				var rows := random.randi_range(3, 5)
				var x := -random.randi_range(0, 20)
				while x < 128:
					var length := random.randi_range(12, 30)
					_rect(image, x, y, length - 1, rows - 1, tones[random.randi_range(0, 4)])
					_rect(image, x, y, length - 1, 1, Color(1, 1, 1, 0.12))
					x += length
				_rect(image, 0, y + rows - 1, 128, 1, Color("3c352e"))
				y += rows
		"pavers":
			# Stamped concrete: a square grid of slightly different slabs with dark joints.
			for ty in 8:
				for tx in 8:
					_rect(image, tx * 16, ty * 16, 16, 16, Color(0.3, 0.27, 0.24, random.randf_range(0.0, 0.12)))
			for line in range(0, 128, 16):
				_rect(image, line, 0, 1, 128, Color("7a7064"))
				_rect(image, 0, line, 128, 1, Color("7a7064"))
		"octagon_grey":
			# The Epiphany's road: dark grey octagon pavers 30 cm across, 16 px each (about the
			# sprites' own density, so each one reads), a thin dark joint round them, a small
			# square where four meet, the top edge catching the light.
			var greys: Array[Color] = [Color("55524e"), Color("5e5b56"), Color("4c4a47"), Color("66625c"), Color("534e4a"), Color("5a5650"), Color("5d534c")]
			var laid := []
			for cell in 64:
				laid.append(greys[random.randi_range(0, greys.size() - 1)])
			for y in 128:
				for x in 128:
					var cx := x % 16
					var cy := y % 16
					var u := absf(cx - 7.5)
					var v := absf(cy - 7.5)
					var tone: Color = laid[(y / 16) * 8 + x / 16]
					if u + v >= 11.5:
						tone = Color("4b4844") if u + v > 12.5 else Color("302e2c")
					elif u + v > 10.5 or cx == 0 or cy == 0:
						tone = Color("302e2c")
					elif cy == 1 or (cy < 6 and u + v > 9.5):
						tone = tone.lightened(0.13)
					elif cy == 15 or (cy > 9 and u + v > 9.5):
						tone = tone.darkened(0.16)
					var noise := random.randf_range(-0.5, 0.5) * 9.0 / 255.0
					image.set_pixel(x, y, Color(tone.r + noise, tone.g + noise, tone.b + noise))
		"bark":
			# Rough grey-brown bark: broken upright ridges, dark cracks between them, a few pale scales.
			for i in 520:
				var tone: Color = [Color("5a4c40"), Color("8b7a69"), Color("66574a"), Color("9a8874"), Color("4c4037")][i % 5]
				_rect(image, random.randi_range(0, 127), random.randi_range(-8, 127), random.randi_range(1, 3), random.randi_range(4, 18), tone)
			for i in 60:
				_rect(image, random.randi_range(0, 125), random.randi_range(0, 125), random.randi_range(2, 4), random.randi_range(1, 3), Color("a8917a"))
		"washed":
			# Pebble wash: small stones showing in pale pinkish grey concrete (the Epiphany's curb walks).
			var stones: Array[Color] = [Color("d6cdc2"), Color("a89c91"), Color("b8a79a"), Color("ddd6cc"), Color("978c84"), Color("cbb9aa")]
			for i in 3600:
				_rect(image, random.randi_range(0, 127), random.randi_range(0, 127), 1 if i % 3 else 2, 1, stones[i % 6])
		"broomed":
			# Worn road concrete, brushed across while wet: fine lines, pale stones coming through,
			# a few scuffs (the roads round the Epiphany).
			for y in 128:
				var line := random.randf_range(-0.022, 0.022) + (0.012 if y % 3 == 0 else -0.006)
				for x in 128:
					var tone := image.get_pixel(x, y)
					image.set_pixel(x, y, Color(tone.r + line, tone.g + line, tone.b + line))
			for i in 260:
				_rect(image, random.randi_range(0, 127), random.randi_range(0, 127), random.randi_range(1, 2), 1, Color("c2beb3") if i % 3 else Color("7f7b73"))
			for i in 16:
				_rect(image, random.randi_range(0, 110), random.randi_range(0, 126), random.randi_range(6, 16), 1, Color(0.42, 0.4, 0.37, 0.18))
		"octagon":
			# The boulevard's open walks: octagon pavers 30 cm across, 16 px each like the grey ones, fired
			# red and gone brown and grey with wear, a small square where four meet, moss in some joints.
			var reds: Array[Color] = [Color("a06a55"), Color("8d5b4a"), Color("b07c66"), Color("7d584b"), Color("96604d"), Color("6e554b"), Color("a8735c"), Color("85604f")]
			var laid := []
			var mossy := []
			for cell in 64:
				laid.append(reds[random.randi_range(0, reds.size() - 1)])
				mossy.append(random.randf() < 0.34)
			for y in 128:
				for x in 128:
					var cx := x % 16
					var cy := y % 16
					var u := absf(cx - 7.5)
					var v := absf(cy - 7.5)
					var cell := (y / 16) * 8 + x / 16
					var tone: Color = laid[cell]
					if u + v > 12.5:
						tone = Color("6a4d42")
					elif u + v > 10.5 or cx == 0 or cy == 0:
						tone = Color("5c6536") if mossy[cell] and random.randf() < 0.6 else Color("41362d")
					elif cy == 1 or (cy < 6 and u + v > 9.5):
						tone = tone.lightened(0.12)
					elif cy == 15 or (cy > 9 and u + v > 9.5):
						tone = tone.darkened(0.16)
					elif random.randf() < 0.05:
						tone = tone.darkened(0.12) # the rough face
					var noise := random.randf_range(-0.5, 0.5) * 9.0 / 255.0
					image.set_pixel(x, y, Color(tone.r + noise, tone.g + noise, tone.b + noise))
		"paint":
			# Road paint: rubbed thin in patches, chipped through to the ground in specks and flakes that
			# gather together (the holes are cut out: see material()).
			for i in 34:
				_rect(image, random.randi_range(-4, 120), random.randi_range(-4, 120), random.randi_range(6, 26), random.randi_range(2, 8), Color(0.62, 0.6, 0.56, random.randf_range(0.12, 0.3)))
			for i in 46:
				var cx := random.randi_range(0, 127)
				var cy := random.randi_range(0, 127)
				var spread := random.randf_range(2.0, 7.0)
				for p in random.randi_range(6, 26):
					var px := posmod(cx + roundi(random.randfn(0.0, spread)), 128)
					var py := posmod(cy + roundi(random.randfn(0.0, spread * 0.5)), 128)
					for dx in random.randi_range(1, 3):
						image.set_pixel(posmod(px + dx, 128), py, Color(0.8, 0.78, 0.72, 0.0))
		"whitesheet":
			# The boulevard's covered walks from above: white corrugated sheets gone cream, a rib every
			# 12.5 cm down the slope, laps across, dirt washed down the pans and lichen along the laps.
			for i in 60:
				_rect(image, random.randi_range(0, 126), random.randi_range(-16, 120), random.randi_range(2, 5), random.randi_range(20, 60), Color(0.46, 0.44, 0.37, random.randf_range(0.04, 0.12)))
			for i in 14:
				_rect(image, random.randi_range(0, 15) * 8 + 2, random.randi_range(-10, 100), 5, random.randi_range(16, 60), Color(1.0, 0.99, 0.95, 0.35))
			for x in range(0, 128, 8):
				_rect(image, x, 0, 1, 128, Color("e8e6dc"))
				_rect(image, x + 1, 0, 1, 128, Color("aaa799"))
			for y in [40, 104]:
				_rect(image, 0, y, 128, 1, Color("8f8b7d"))
				_rect(image, 0, y + 1, 128, 1, Color("e4e1d6"))
				for i in 26:
					_rect(image, random.randi_range(0, 124), y - random.randi_range(1, 5), random.randi_range(1, 3), random.randi_range(1, 3), Color(0.33, 0.33, 0.27, 0.45))
		"herringbone":
			# Sacred Heart's square: dark grey concrete pavers 20 x 10 cm laid in a herringbone
			# (16 x 8 px, turned alternately along the diagonals), weathered tones, moss in the joints.
			var greys: Array[Color] = [Color("5f5c55"), Color("6a675f"), Color("57544e"), Color("706c63"), Color("4f4d48")]
			for y in 128:
				for x in 128:
					var along := posmod(x + y, 32) < 16
					var a := (x + y) if along else (x - y + 256)
					var b := (x - y + 256) if along else (x + y)
					var cell := Vector2i(floori(a / 16.0), floori(b / 8.0))
					var tone: Color = greys[posmod(cell.x * 7 + cell.y * 13 + (0 if along else 3), greys.size())]
					if posmod(a, 16) == 0 or posmod(b, 8) == 0:
						tone = Color("5d6a3f") if random.randf() < 0.35 else Color("3c3a36") # joint, mossy here and there
					var noise := random.randf_range(-0.5, 0.5) * 6.0 / 255.0
					image.set_pixel(x, y, Color(tone.r + noise, tone.g + noise, tone.b + noise))
		"slab":
			# The covered walkways' floor: cream ceramic tiles 60 cm square, light grout.
			for ty in 4:
				for tx in 4:
					_rect(image, tx * 32, ty * 32, 32, 32, Color(1, 0.98, 0.94, random.randf_range(0.0, 0.25)))
					if random.randf() < 0.3:
						_rect(image, tx * 32 + random.randi_range(4, 20), ty * 32 + random.randi_range(4, 20), random.randi_range(4, 9),
							random.randi_range(3, 6), Color(0.55, 0.5, 0.42, 0.08))
			for line in range(0, 128, 32):
				_rect(image, line, 0, 1, 128, Color("b4a996"))
				_rect(image, 0, line, 128, 1, Color("b4a996"))
		"diamond":
			# SJH's ground floor: cream tiles laid on the diagonal (30 cm), in a band of grey
			# tiles drawn as a big diamond 2.4 m across, maroon tiles at its four points.
			for y in 128:
				for x in 128:
					var dx := absf(float(x) - 63.5)
					var dy := absf(float(y) - 63.5)
					var d := dx + dy
					var tone := image.get_pixel(x, y)
					if d >= 46.0 and d < 58.0:
						tone = Color("7d4b4f") if minf(dx, dy) < 7.0 else Color("8f8d8f")
					elif random.randf() < 0.002:
						tone = tone.darkened(0.05)
					if posmod(x + y, 16) == 0 or posmod(x - y, 16) == 0:
						tone = tone.darkened(0.12)
					image.set_pixel(x, y, tone)
		"circles":
			# The Student Center's floor, from its photos: small terracotta tiles in chains of circles running along
			# the arcade, each lying over the last one: a dark middle, a wide pale ring, a dark rim. Two chains, then a
			# band of small dark squares. (Drawn 1.1 m across, half as big again as the real ones: seen as flat as the
			# game sees them, smaller rings run together into streaks.)
			var dark: Array[Color] = [Color("8a3d2b"), Color("924331"), Color("813827"), Color("8e402e")]
			var pale: Array[Color] = [Color("c67f59"), Color("cd8760"), Color("be7751")]
			var grout := Color("a9674d")
			for ty in 13:
				for tx in 16:
					_rect(image, tx * 8, ty * 10 - 2, 8, 10, dark[random.randi_range(0, 3)])
			for line in range(0, 128, 8):
				_rect(image, line, 110, 1, 18, grout)
			for line in [110, 119, 127]:
				_rect(image, 0, line, 128, 1, grout)
			for chain in 2:
				for k in range(-1, 5):
					var middle := Vector2(k * 128.0 / 3.0, 27.0 + chain * 55.0)
					for y in range(int(middle.y) - 27, int(middle.y) + 28):
						for x in range(maxi(0, floori(middle.x) - 28), mini(128, ceili(middle.x) + 29)):
							var out := Vector2(x, y) - middle
							var r := out.length()
							if r > 27.3:
								continue
							var wedge := floori((out.angle() + PI) / TAU * 20.0)
							var tone: Color = dark[posmod(wedge * 7 + chain, 4)]
							if r > 26.2:
								tone = pale[2]
							elif r > 9.0 and r < 19.0:
								tone = pale[posmod(wedge * 5, 3)]
							elif r < 3.5:
								tone = pale[0]
							image.set_pixel(x, y, tone)
			for y in 128:
				for x in 128:
					var noise := random.randf_range(-0.5, 0.5) * 5.0 / 255.0
					var tone := image.get_pixel(x, y)
					image.set_pixel(x, y, Color(tone.r + noise, tone.g + noise, tone.b + noise))
		"travertine":
			# The Main Building's lobby: polished travertine 60 by 30 cm, long side along z, each row broken over the
			# last: creams, tans and a few browns laid as they came, fine veins along the stone.
			var tones: Array[Color] = [Color("dccbb0"), Color("cbb596"), Color("c0a888"), Color("e2d6c1"), Color("b59a7e"), Color("d2bea2"), Color("c7ad90")]
			for tx in 8:
				var shift: int = [0, 13, 22][tx % 3]
				for ty in 5:
					var stone := RandomNumberGenerator.new()
					stone.seed = 500 + tx * 4 + ty % 4
					var tone := tones[stone.randi_range(0, 6)]
					var y := ty * 32 - shift
					_rect(image, tx * 16, y, 16, 32, tone)
					for i in 5:
						_rect(image, tx * 16 + stone.randi_range(1, 14), y + stone.randi_range(1, 14), 1, stone.randi_range(6, 16), Color(tone.darkened(0.16) if i % 2 else tone.lightened(0.2), 0.5))
					_rect(image, tx * 16, y, 16, 1, tone.darkened(0.24))
					_rect(image, tx * 16, y, 1, 32, tone.darkened(0.24))
		"cotto":
			# The Main Building's courtyard and corridors: glazed red tiles 40 cm square, each a dark red cloud with
			# ragged edges on a paler ground, some more orange, some more rose; dark grout.
			for ty in 8:
				for tx in 8:
					var rose := random.randf()
					var pale := Color("dd8f66").lerp(Color("cf8272"), rose)
					var core := Color("c9663f").lerp(Color("b95d50"), rose)
					var middle := Vector2(random.randf_range(6.5, 9.5), random.randf_range(6.5, 9.5))
					for dy in 16:
						for dx in 16:
							var out := (Vector2(dx, dy) - middle).abs()
							var far := lerpf(maxf(out.x, out.y), out.length(), 0.45) / 8.0 + random.randf_range(-0.14, 0.14)
							var tone := core if far < 0.6 else (core.lerp(pale, 0.5) if far < 0.84 else pale)
							if dx < 2 or dy == 0: # (the joints across the view twice as wide, or the camera's slant loses them)
								tone = Color("745a4e") if dx != 1 else Color("8f6a58")
							image.set_pixel(tx * 16 + dx, ty * 16 + dy, tone)
		"marble":
			# Painted marble for columns and stone facings (tint it): soft slanting clouds, darker and lighter.
			for i in 170:
				var at := Vector2(random.randf_range(0, 128), random.randf_range(0, 128))
				var dark := i % 3 != 0
				var tone := Color("8f8a80") if dark else Color.WHITE
				var strength := random.randf_range(0.1, 0.26) if dark else random.randf_range(0.2, 0.45)
				var way := Vector2.from_angle(random.randf_range(0.5, 1.1))
				for step in random.randi_range(4, 13):
					var wide := random.randi_range(1, 3)
					for d in range(-wide, wide + 1):
						var p := at + way * step + way.orthogonal() * d
						var px := posmod(roundi(p.x), 128)
						var py := posmod(roundi(p.y), 128)
						image.set_pixel(px, py, image.get_pixel(px, py).lerp(tone, strength))
		"turfstone":
			# Parking pavers with grass in them (the Main Building's bays): dark weathered stones 11 cm square,
			# grass and moss coming up in the wide joints, thicker in some places than in others.
			var stones: Array[Color] = [Color("5b5c55"), Color("66665e"), Color("53554f"), Color("6e6c62")]
			var greens: Array[Color] = [Color("5d6f3c"), Color("6f8346"), Color("4c5c34"), Color("57583f")]
			for cy in 16:
				for cx in 16:
					var grown := 0.5 + 0.5 * sin(TAU * cx / 16.0 + 1.0) * cos(TAU * cy / 16.0)
					for dy in 8:
						for dx in 8:
							var tone: Color
							if dx >= 6 or dy >= 6:
								tone = greens[random.randi_range(0, 2)] if random.randf() < 0.45 + 0.4 * grown else greens[3]
							else:
								tone = stones[posmod(cx * 7 + cy * 13 + cx * cy, 4)]
								if dy == 0:
									tone = tone.lightened(0.1)
								elif dy == 5:
									tone = tone.darkened(0.14)
								if (dx == 0 or dx == 5 or dy == 5) and random.randf() < 0.22 * grown:
									tone = greens[2]
							image.set_pixel(cx * 8 + dx, cy * 8 + dy, tone.darkened(random.randf_range(0.0, 0.06)))
		"setts":
			# Rough dark setts, about 15 by 20 cm, in courses broken from one to the next: blue-grey stone,
			# each a little different, its upper edge light, earth in the joints.
			var greys: Array[Color] = [Color("565b60"), Color("62666a"), Color("4c5156"), Color("6d6f70"), Color("5a5a5a")]
			for row in 16:
				var x := -random.randi_range(0, 9)
				while x < 128:
					var long := random.randi_range(8, 12)
					var tone := greys[random.randi_range(0, 4)]
					_rect(image, x, row * 8, long, 8, Color("37352f"))
					_rect(image, x, row * 8, long - 1, 7, tone)
					_rect(image, x + 1, row * 8, long - 3, 1, tone.lightened(0.18))
					_rect(image, x, row * 8 + 6, long - 1, 1, tone.darkened(0.2))
					x += long
		"slates":
			# The chapel's parking: stones of many sizes stamped in brown concrete (20 to 80 cm, laid anyhow round each other),
			# ochre, brown and grey-green, dark wet joints, their upper edges worn pale, lichen and rust in blots.
			var browns: Array[Color] = [Color("8f7a58"), Color("80694a"), Color("9d8762"), Color("76634a"), Color("a8936c"), Color("877a5c"), Color("8b7357"), Color("6f604a")]
			var taken := {}
			for row in 16:
				for column in 16:
					if taken.has(Vector2i(column, row)):
						continue
					var size: Vector2i = [Vector2i(3, 2), Vector2i(4, 2), Vector2i(2, 2), Vector2i(3, 3), Vector2i(2, 1), Vector2i(4, 3), Vector2i(2, 3), Vector2i(3, 1)][random.randi_range(0, 7)]
					while size.x > 1 and range(size.x).any(func(k: int) -> bool: return taken.has(Vector2i(posmod(column + k, 16), row))):
						size.x -= 1
					while size.y > 1 and range(size.x).any(func(k: int) -> bool: return taken.has(Vector2i(posmod(column + k, 16), posmod(row + size.y - 1, 16)))):
						size.y -= 1
					var tone := browns[random.randi_range(0, 7)]
					for i in size.x:
						for j in size.y:
							taken[Vector2i(posmod(column + i, 16), posmod(row + j, 16))] = true
					for dx in size.x * 8:
						for dy in size.y * 8:
							var shade := tone
							if dx == 0 or dy == 0:
								shade = Color("4a3f31") if (dx + dy * 3) % 7 else Color("5d5440")
							elif dx == 1 or dy == 1:
								shade = tone.lightened(0.13)
							elif dx == size.x * 8 - 1 or dy == size.y * 8 - 1:
								shade = tone.darkened(0.1)
							elif random.randf() < 0.14:
								shade = tone.darkened(0.1) if random.randf() < 0.55 else tone.lightened(0.1)
							image.set_pixel(posmod(column * 8 + dx, 128), posmod(row * 8 + dy, 128), shade)
			for i in 46: # lichen, rust, a little moss
				var blot: Color = [Color(0.76, 0.72, 0.58, 0.34), Color(0.62, 0.4, 0.22, 0.3), Color(0.4, 0.42, 0.26, 0.32)][i % 3]
				var at := Vector2i(random.randi_range(0, 120), random.randi_range(0, 120))
				for k in 5:
					_rect(image, at.x + random.randi_range(-3, 4), at.y + random.randi_range(-2, 3), random.randi_range(2, 5), random.randi_range(1, 3), blot)
		"stamped":
			# The ring round it: small ochre-brown cobbles stamped in broken courses, about 22 by 15 cm, moss in some joints.
			var ochres: Array[Color] = [Color("8b7a5c"), Color("7d6e55"), Color("978662"), Color("857457"), Color("736850"), Color("8f7b56")]
			for row in 16:
				var x := random.randi_range(0, 8) - 12
				var stop := x + 128
				while x < stop:
					var long := random.randi_range(9, 14)
					if stop - x - long < 8:
						long = stop - x
					var tone := ochres[random.randi_range(0, 5)]
					var mossy := random.randf() < 0.16
					for dx in long:
						for dy in 8:
							var shade := tone
							if dx == 0 or dy == 0:
								shade = Color("5d6240") if mossy and random.randf() < 0.7 else Color("564b3b")
							elif dy == 1:
								shade = tone.lightened(0.12)
							elif random.randf() < 0.09:
								shade = tone.darkened(0.1)
							image.set_pixel(posmod(x + dx, 128), row * 8 + dy, shade)
					x += long
		"gilded":
			# The chapel's arch panels: ochre gold gone cloudy, brown where the damp got in, a few pale flakes gone.
			for i in 900:
				var cloud := Vector2(20.0 + (i % 6) * 19.0, 24.0 + (i % 5) * 21.0)
				var tone: Color = [Color(0.6, 0.45, 0.24, 0.13), Color(0.93, 0.79, 0.5, 0.13), Color(0.52, 0.39, 0.22, 0.1)][i % 3]
				_rect(image, posmod(roundi(cloud.x + random.randfn(0.0, 11.0)), 126), posmod(roundi(cloud.y + random.randfn(0.0, 10.0)), 126), random.randi_range(1, 4), random.randi_range(1, 3), tone)
			for i in 20:
				_rect(image, random.randi_range(0, 126), random.randi_range(-20, 110), 1, random.randi_range(8, 30), Color(0.42, 0.31, 0.17, 0.2))
			for i in 7:
				var at := Vector2i(random.randi_range(0, 120), random.randi_range(0, 120))
				for k in 4:
					_rect(image, at.x + random.randi_range(-2, 3), at.y + random.randi_range(-1, 2), random.randi_range(1, 3), random.randi_range(1, 2), Color("dccba6") if k % 4 else Color("94733f"))
		"dirt":
			for i in 260:
				var tone: Color = [Color("7d6a50"), Color("b19d7c"), Color("8a785c"), Color("c2b294")][i % 4]
				_rect(image, random.randi_range(0, 127), random.randi_range(0, 127), random.randi_range(1, 3), random.randi_range(1, 2), tone)
			for i in 9:
				var cx := random.randi_range(0, 127)
				var cy := random.randi_range(0, 127)
				for p in 40:
					_rect(image, cx + random.randi_range(-7, 7), cy + random.randi_range(-4, 4), 2, 1, Color(0.42, 0.36, 0.27, 0.35))
		"lawn":
			# A kept, mown lawn: an even fine weave of short blade flecks in close greens,
			# very soft broad light and dark patches (wrapped round the tile), no clover.
			for i in 50:
				var cx := random.randi_range(0, 127)
				var cy := random.randi_range(0, 127)
				var r := random.randf_range(10.0, 22.0)
				var tone := Color("86a25a") if i % 2 == 0 else Color("67824a")
				for dy in range(-ceili(r), ceili(r) + 1):
					for dx in range(-ceili(r), ceili(r) + 1):
						var d := Vector2(dx, dy * 1.4).length() / r
						if d < 1.0 and random.randf() < 1.0 - d * 0.5:
							var px := posmod(cx + dx, 128)
							var py := posmod(cy + dy, 128)
							image.set_pixel(px, py, Color(image.get_pixel(px, py).lerp(tone, 0.12), 1.0))
			var blades: Array[Color] = [Color("5f7a42"), Color("819c57"), Color("90ab64"), Color("68844a")]
			for i in 3600:
				_rect(image, random.randi_range(0, 127), random.randi_range(0, 127), 1, random.randi_range(1, 2), blades[i % 4])
		"grass":
			# Soft lighter and darker patches (wrapped round the tile's edges, so it repeats
			# without seams), then blade flecks in six greens and a few clover dots.
			for i in 70:
				var cx := random.randi_range(0, 127)
				var cy := random.randi_range(0, 127)
				var r := random.randf_range(5.0, 13.0)
				var tone := Color("93a868") if i % 2 == 0 else Color("5c7243")
				for dy in range(-ceili(r), ceili(r) + 1):
					for dx in range(-ceili(r), ceili(r) + 1):
						var d := Vector2(dx, dy * 1.6).length() / r
						if d < 1.0 and random.randf() < 1.0 - d * 0.6:
							var px := posmod(cx + dx, 128)
							var py := posmod(cy + dy, 128)
							image.set_pixel(px, py, Color(image.get_pixel(px, py).lerp(tone, 0.16), 1.0))
			var flecks: Array[Color] = [Color("5a7044"), Color("819a5c"), Color("93a868"), Color("647a49"), Color("4c6239"), Color("a3b672")]
			for i in 2200:
				_rect(image, random.randi_range(0, 127), random.randi_range(0, 127), 1, random.randi_range(1, 3), flecks[i % 6])
			for i in 40:
				_rect(image, random.randi_range(0, 126), random.randi_range(0, 127), 2, 1, Color("6d9a4c"))
		"stucco":
			for i in 17:
				_rect(image, random.randi_range(0, 127), random.randi_range(0, 116), 1, random.randi_range(2, 11),
					Color(0.318, 0.325, 0.282, 0.09))
		"concrete":
			# Poured slabs: a saw-cut joint at the tile edge and a few faint stains.
			for i in 26:
				_rect(image, random.randi_range(0, 120), random.randi_range(0, 120), random.randi_range(3, 9),
					random.randi_range(2, 6), Color(0.38, 0.39, 0.36, 0.07))
			_rect(image, 0, 0, 128, 1, Color("85867e"))
			_rect(image, 0, 0, 1, 128, Color("85867e"))
		"slate":
			# Grey stone tiles in staggered courses, as on the gym's lower walls.
			var tones: Array[Color] = [Color("5d5b5a"), Color("676462"), Color("545250"), Color("6f6b67")]
			for y in range(0, 128, 16):
				var x := -random.randi_range(0, 30)
				while x < 128:
					var w := random.randi_range(22, 40)
					_rect(image, x, y, w, 16, tones[random.randi_range(0, 3)])
					_rect(image, x, y, w, 1, Color("434140"))
					_rect(image, x, y, 1, 16, Color("434140"))
					x += w
		"solar":
			# Cells in a fine grid with a faint sheen down every other row.
			for y in 128:
				for x in 128:
					if x % 16 == 0 or y % 16 == 0:
						image.set_pixel(x, y, Color("3d4e69"))
					elif (y / 16) % 2 == 0 and (x + y) % 16 < 3:
						image.set_pixel(x, y, Color("2f4060"))
		"ribbed":
			# Roof sheeting: a raised rib every 8 px, lit on one side.
			for y in range(0, 128, 8):
				_rect(image, 0, y, 128, 1, Color("c9cdcc"))
				_rect(image, 0, y + 1, 128, 1, Color("8a8f90"))
		"sheet":
			# Old painted roof sheets: a raised rib every quarter metre running down the slope, lit on one
			# side; the sheets' laps across it, sun-bleached and rusty patches, dirt washed down the pans.
			for i in 46:
				var tone: Color = [Color("99705f"), Color("7e5445"), Color("a17c69"), Color("754b3a")][i % 4]
				_rect(image, random.randi_range(0, 7) * 16 + 3, random.randi_range(-20, 127), random.randi_range(4, 11), random.randi_range(8, 40), tone)
			for i in 26:
				_rect(image, random.randi_range(0, 126), random.randi_range(0, 126), random.randi_range(1, 4), random.randi_range(2, 9), Color("6b3a26") if i % 2 == 0 else Color("a5663f"))
			for x in range(0, 128, 16):
				_rect(image, x, 0, 1, 128, Color("b58f7c"))
				_rect(image, x + 1, 0, 1, 128, Color("a07866"))
				_rect(image, x + 2, 0, 1, 128, Color("543629"))
			for y in [31, 95]:
				_rect(image, 0, y, 128, 1, Color("5d3d30"))
				_rect(image, 0, y + 1, 128, 1, Color("a5806e"))
		"clay":
			# Clay roof tiles in courses (texture y runs down the slope): each course eight barrels a metre
			# wide apart, lit on one side, the shadow under the course above, tiles of slightly different
			# burn, some gone dark with moss.
			for row in 8:
				for column in 16:
					var tone: Color = [Color("9d6852"), Color("8f5b46"), Color("83523f"), Color("a5765c")][random.randi_range(0, 3)]
					if random.randf() < 0.1:
						tone = Color("6a4638")
					var x := column * 8
					var y := row * 16
					_rect(image, x, y, 8, 16, tone)
					_rect(image, x + 1, y, 2, 16, tone.lightened(0.12))
					_rect(image, x + 5, y, 2, 16, tone.darkened(0.12))
					_rect(image, x + 7, y, 1, 16, tone.darkened(0.42))
					_rect(image, x, y, 8, 2, tone.darkened(0.38))
					_rect(image, x, y + 14, 7, 1, tone.lightened(0.16))
			for i in 30:
				_rect(image, random.randi_range(0, 124), random.randi_range(0, 124), random.randi_range(2, 5), random.randi_range(1, 4), Color(0.27, 0.24, 0.17, 0.35))
		"ashlar":
			# Charcoal stone tiles of three sizes in broken courses, thin open joints; here and there one has
			# come off and the grey bed shows (the gym's lower walls).
			var tones: Array[Color] = [Color("4a4c52"), Color("515359"), Color("44464c"), Color("56585d"), Color("4e4e52")]
			for y in range(0, 128, 16):
				var x := -random.randi_range(0, 20)
				while x < 128:
					var w: int = [28, 20, 34][random.randi_range(0, 2)]
					var tone: Color = tones[random.randi_range(0, 4)]
					var split := random.randf() < 0.25
					if random.randf() < 0.05:
						tone = Color("7a7b7c")
					_rect(image, x, y, w, 16, tone)
					if split:
						_rect(image, x, y + 8, w, 8, tones[random.randi_range(0, 4)])
						_rect(image, x, y + 8, w, 1, Color("2f3035"))
					_rect(image, x, y, w, 1, Color("2f3035"))
					_rect(image, x, y, 1, 16, Color("2f3035"))
					_rect(image, x + 1, y + 1, w - 1, 1, tone.lightened(0.08))
					for i in 3:
						_rect(image, x + random.randi_range(2, w - 4), y + random.randi_range(3, 14), random.randi_range(1, 4), 1, tone.lightened(0.1) if i else tone.darkened(0.15))
					x += w
		"cladding":
			# Coated metal panels: nearly even, the rain's faint runs down them and a little dust.
			for i in 44:
				_rect(image, random.randi_range(0, 127), random.randi_range(-20, 120), 1, random.randi_range(8, 46), Color(0.33, 0.35, 0.37, random.randf_range(0.03, 0.1)))
			for i in 30:
				_rect(image, random.randi_range(0, 120), random.randi_range(0, 127), random.randi_range(3, 9), 1, Color(1, 1, 1, 0.16))
		"epoxy":
			# A painted concrete floor walked bare: long scuffs, pale worn spots, the darker coat under them.
			for i in 34:
				_rect(image, random.randi_range(0, 120), random.randi_range(0, 126), random.randi_range(5, 22), random.randi_range(1, 3), Color("525b60") if i % 2 else Color("646d71"))
			for i in 60:
				_rect(image, random.randi_range(0, 126), random.randi_range(0, 126), random.randi_range(1, 4), 1, Color("7d8586") if i % 3 else Color("474f54"))
			for i in 7:
				var cx := random.randi_range(0, 120)
				var cy := random.randi_range(0, 120)
				for p in 9:
					_rect(image, cx + random.randi_range(-5, 5), cy + random.randi_range(-2, 2), random.randi_range(1, 5), 1, Color("8c9391"))
		"chipped":
			# White floor paint scratched through to the dark boards under it: fine long scratches, and
			# patches where it has gone (the gym's practice floor and its stage).
			for i in 26:
				_rect(image, random.randi_range(0, 120), random.randi_range(0, 126), random.randi_range(6, 26), random.randi_range(2, 5), Color(0.8, 0.83, 0.84, 0.35))
			for i in 46:
				var long := random.randi_range(3, 15)
				var x := random.randi_range(0, 126)
				var y := random.randi_range(0, 126)
				var dark := Color("8b8d8a") if i % 3 else Color("6a6864")
				if i % 2:
					_rect(image, x, y, long, 1, dark)
				else:
					_rect(image, x, y, 1, long, dark)
			for i in 9:
				var cx := random.randi_range(0, 127)
				var cy := random.randi_range(0, 127)
				for p in 16:
					_rect(image, cx + roundi(random.randfn(0.0, 6.0)), cy + roundi(random.randfn(0.0, 3.0)), random.randi_range(1, 4), 1, Color("77736c") if p % 3 else Color("a5a49e"))
	image.generate_mipmaps()
	var texture := ImageTexture.create_from_image(image)
	_textures[kind] = texture
	return texture

static func _rect(image: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	for py in range(maxi(y, 0), mini(y + h, image.get_height())):
		for px in range(maxi(x, 0), mini(x + w, image.get_width())):
			if color.a >= 1.0:
				image.set_pixel(px, py, color)
			else:
				var under := image.get_pixel(px, py)
				image.set_pixel(px, py, Color(under.lerp(color, color.a), 1.0))

## Shade-tree greens (the default), bamboo's yellow-greens and the red-tipped shrubs.
const LEAF_COLORS: Array[Color] = [Color("3a5650"), Color("48664f"), Color("61815a"), Color("89965b"), Color("a8ab70")]
## Trimmed hedges: denser, fresher greens than the shade trees.
const HEDGE_COLORS: Array[Color] = [Color("2f5a2c"), Color("3f7034"), Color("53863d"), Color("6f9c48"), Color("8fb257")]
const BAMBOO_COLORS: Array[Color] = [Color("5d7a35"), Color("6f8f3a"), Color("8fae45"), Color("b2c95a"), Color("d0dc78")]
const SHRUB_COLORS: Array[Color] = [Color("3f5f35"), Color("5a7a3c"), Color("7f8f45"), Color("b0573a"), Color("c9743f")]

## The sprites' texels in a metre: plants drawn at it have pixels the size of the students'.
const SPRITE_TEXELS := 46.4

## One plant's leaves. The light comes from the round volume around `center` (the
## crown), so the tones here only add a little top-lit variation per cluster.
## Bamboo (`narrow`) gets thin drooping blades instead of round leaves.
func _leaf_material(seed_value: int, center: Vector3, colors: Array[Color] = LEAF_COLORS, narrow := false) -> ShaderMaterial:
	var image := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	if narrow:
		for i in 900:
			var x := random.randi_range(6, 121)
			var y := random.randi_range(6, 121)
			if Vector2((x - 64.0) / 58.0, (y - 60.0) / 54.0).length() > 0.92 + random.randf() * 0.1:
				continue
			var tone := colors[clampi(int(floor((1.0 - y / 128.0) * 1.6 + random.randf() * 3.2)), 0, 4)]
			var slope := random.randf_range(-0.7, 0.7)
			for step in random.randi_range(5, 9):
				_rect(image, x + step, y + roundi(step * slope + step * step * 0.04), 1, 1, tone)
		image.generate_mipmaps()
		return _foliage(image, seed_value, center)
	for i in 2100:
		var x := 3 + random.randi_range(0, 121)
		var y := 4 + random.randi_range(0, 115)
		var nx := (x - 64.0) / 60.0
		var ny := (y - 59.0) / 52.0
		if nx * nx + ny * ny > 0.84 + sin(x * 0.22) * 0.1 + random.randf() * 0.16:
			continue
		var tone := colors[clampi(int(floor((1.0 - y / 128.0) * 1.6 + random.randf() * 3.2)), 0, 4)]
		_rect(image, x - 2, y, 5, 1, tone)
		_rect(image, x - 1, y - 1, 3, 3, tone)
	image.generate_mipmaps()
	return _foliage(image, seed_value, center)

func _foliage(image: Image, seed_value: int, center: Vector3) -> ShaderMaterial:
	var made := ShaderMaterial.new()
	made.shader = LEAVES_SHADER
	made.set_shader_parameter("leaves", ImageTexture.create_from_image(image))
	made.set_shader_parameter("phase", float(seed_value % 17))
	made.set_shader_parameter("center", center)
	# Fully round: the normal depends only on position, so crossed cards meet without
	# a seam and the outline shader does not trace a grid through the crown.
	made.set_shader_parameter("roundness", 1.0)
	return made

## Grass blades for every tuft on campus: one shared material, lit like the lawn.
## The grass tufts' kinds: a low dense lawn clump, tall wild grass, clover and weeds.
enum Tuft { CLUMP, WILD, CLOVER }
## Each kind's card: width, height.
const TUFT_CARDS := {Tuft.CLUMP: Vector2(0.7, 0.36), Tuft.WILD: Vector2(0.56, 0.62), Tuft.CLOVER: Vector2(0.5, 0.24)}
## Blade greens from base to tip; the base is the lawn's own, so a tuft grows out of it.
const BLADE_COLORS: Array[Color] = [Color("4f673c"), Color("617a49"), Color("7a9257"), Color("97ac66"), Color("b2c37a")]

## One tuft kind's pixel image on a 48 × 32 card, as a swaying foliage material.
func _grass_material(kind := Tuft.CLUMP) -> ShaderMaterial:
	if _grass.has(kind):
		return _grass[kind]
	var image := Image.create(48, 32, false, Image.FORMAT_RGBA8)
	var random := RandomNumberGenerator.new()
	random.seed = 4412 + kind * 97
	match kind:
		Tuft.CLUMP:
			# Many short blades fanning out from a solid base, shortest at the edges.
			for i in 80:
				var x := random.randi_range(6, 41)
				var tall := maxi(3, random.randi_range(6, 17) - absi(x - 24) / 4)
				_blade(image, x, tall, (x - 24) / 40.0 + random.randf_range(-0.2, 0.2), random)
			for x in range(9, 39):
				_rect(image, x, 30, 1, 2, BLADE_COLORS[random.randi_range(0, 1)])
		Tuft.WILD:
			# Tall thin blades, a few carrying pale seed heads.
			for i in 44:
				var x := random.randi_range(4, 43)
				var tall := random.randi_range(14, 31)
				var lean := random.randf_range(-0.4, 0.4)
				var tip := _blade(image, x, tall, lean, random)
				if random.randf() < 0.2:
					_rect(image, tip.x, maxi(tip.y - 2, 0), 1, 3, Color("cbbf8c"))
		Tuft.CLOVER:
			# Low rounded leaves in threes on short stems, and a few tiny flowers.
			var leaves: Array[Color] = [Color("5b8843"), Color("6f9c4f"), Color("86ad5e")]
			for i in 22:
				var x := random.randi_range(5, 40)
				var y := random.randi_range(19, 28)
				_rect(image, x + 1, y + 2, 1, 31 - y - 1, BLADE_COLORS[1])
				for leaf in [Vector2i(0, 0), Vector2i(2, 0), Vector2i(1, -2)]:
					_rect(image, x + leaf.x, y + leaf.y, 2, 2, leaves[random.randi_range(0, 2)])
			for i in 5:
				_rect(image, random.randi_range(6, 41), random.randi_range(15, 22), 2, 1,
					Color("f2efdc") if i % 2 == 0 else Color("e9cf4b"))
	image.generate_mipmaps()
	var made := ShaderMaterial.new()
	made.shader = LEAVES_SHADER
	made.set_shader_parameter("leaves", ImageTexture.create_from_image(image))
	made.set_shader_parameter("sway", 0.03 if kind != Tuft.WILD else 0.05)
	made.set_shader_parameter("roundness", 0.9)
	_grass[kind] = made
	return made

## Dry leaves under the trees on the loop's lawn, thickest by the trunks.
func _fallen_leaves(inner: PackedVector2Array) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 6100
	var places: Array[Vector3] = []
	for tree in trees:
		if not Geometry2D.is_point_in_polygon(Vector2(tree.x, tree.z), inner):
			continue
		for k in roundi(tree.w * 3.2):
			var at := Vector2(tree.x, tree.z) + Vector2.from_angle(random.randf() * TAU) * pow(random.randf(), 0.8) * tree.w * 0.44
			if not blocked(at.x, at.y) and not Chapel.on_terrace(Chapel.to_chapel(at.x, at.y)):
				places.append(Vector3(at.x, floor_height(at.x, at.y) + 0.006, at.y))
	_litter(places, 6101)

## One grass blade from the card's bottom row up, curving by `lean` towards its tip and
## two pixels wide at its foot; returns where its tip ended.
static func _blade(image: Image, x: int, tall: int, lean: float, random: RandomNumberGenerator) -> Vector2i:
	var tip := Vector2i(x, 31)
	for step in tall:
		var t := float(step) / tall
		var tone := BLADE_COLORS[clampi(int(t * 4.0 + random.randf() * 0.8), 0, 4)]
		tip = Vector2i(x + roundi(lean * step * t * 1.6), 31 - step)
		_rect(image, tip.x, tip.y, 2 if t < 0.3 else 1, 1, tone)
	return tip

# --- Geometry helpers -------------------------------------------------------

## Boxes that share a size and material become one MultiMesh, like the browser's instancing.
## turn rotates about Y; tilt then leans the box about its own X (roof slopes, open panes).
func box(size: Vector3, at: Vector3, made: Material, turn := 0.0, tilt := 0.0) -> void:
	var key := str(size) + "#" + str(made.get_instance_id())
	if not _batches.has(key):
		_batches[key] = {"size": size, "material": made, "at": []}
	(_batches[key]["at"] as Array).append(Transform3D(Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, tilt), at))
	box_count += 1

func _flush() -> void:
	for batch in _batches.values():
		var mesh := BoxMesh.new()
		mesh.size = batch["size"]
		mesh.material = batch["material"]
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = mesh
		var positions: Array = batch["at"]
		multi.instance_count = positions.size()
		for i in positions.size():
			multi.set_instance_transform(i, positions[i])
		var instance := MultiMeshInstance3D.new()
		instance.multimesh = multi
		root.add_child(instance)
	_batches.clear()

func _mesh(mesh: Mesh, at: Vector3, made: Material, rotation_y := 0.0) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = made
	instance.position = at
	instance.rotation.y = rotation_y
	root.add_child(instance)
	return instance

func rod(from: Vector3, to: Vector3, radius: float, color: Color) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.65
	mesh.bottom_radius = radius
	mesh.height = from.distance_to(to)
	mesh.radial_segments = 8
	mesh.rings = 1
	var instance := _mesh(mesh, (from + to) * 0.5, material("plain", color))
	instance.quaternion = Quaternion(Vector3.UP, (to - from).normalized())

## A flat ground surface from xz triangles. Both windings are emitted so it shows
## from above whatever the order; the textures are world-mapped, so no UVs.
func _ground(triangles: PackedVector2Array, y: float, made: Material) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_normal(Vector3.UP)
	for i in range(0, triangles.size(), 3):
		for order in [[0, 1, 2], [0, 2, 1]]:
			for k in order:
				tool.add_vertex(Vector3(triangles[i + k].x, y, triangles[i + k].y))
	var instance := _mesh(commit(tool), Vector3.ZERO, made)
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## Crossed cards sharing one texture: `cross` vertical quads turned evenly about
## the vertical, plus an optional level one. A leaf cluster or a grass tuft built
## this way keeps its volume from every camera angle (the camera turns 90° at the
## canteen). `lift` is the bottom edge's height.
func _cards(width: float, height: float, lift: float, cross: int, cap := false) -> ArrayMesh:
	var key := "%s:%s:%s:%s:%s" % [width, height, lift, cross, cap]
	if _card_meshes.has(key):
		return _card_meshes[key]
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var uvs := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
	var quads := []
	for i in cross:
		var a := PI * i / cross
		var side := Vector3(cos(a), 0, sin(a)) * width / 2.0
		quads.append([Vector3(-sin(a), 0, cos(a)), [-side + Vector3.UP * lift, side + Vector3.UP * lift,
			side + Vector3.UP * (lift + height), -side + Vector3.UP * (lift + height)]])
	if cap:
		var y := lift + height * 0.55
		var h := width / 2.0
		quads.append([Vector3.UP, [Vector3(-h, y, h), Vector3(h, y, h), Vector3(h, y, -h), Vector3(-h, y, -h)]])
	for quad in quads:
		for k in [0, 2, 1, 0, 3, 2]:
			tool.set_normal(quad[0])
			tool.set_uv(uvs[k])
			tool.add_vertex(quad[1][k])
	var mesh := commit(tool)
	_card_meshes[key] = mesh
	return mesh

## Points on the road's quarter turn, from the frontage (angle -90°) to the leg towards the camera (0°).
static func bend_point(radius: float, angle: float) -> Vector2:
	return BEND + Vector2(cos(angle), sin(angle)) * radius

## A ring of the bend between two radii, as triangles.
func _ring(inner: float, outer: float, steps := 32) -> PackedVector2Array:
	var triangles := PackedVector2Array()
	for i in steps:
		var a := -PI / 2.0 + PI / 2.0 * i / steps
		var b := -PI / 2.0 + PI / 2.0 * (i + 1) / steps
		var p := [bend_point(inner, a), bend_point(outer, a), bend_point(outer, b), bend_point(inner, b)]
		triangles.append_array([p[0], p[1], p[2], p[0], p[2], p[3]])
	return triangles

## Boxes laid along the bend (kerbs, paint), each turned to its tangent. Without
## a piece length they run a little longer than their arc so the joints close.
func _along_bend(radius: float, size: Vector2, y: float, made: Material, steps := 32, piece := 0.0) -> void:
	var length := piece if piece > 0.0 else radius * PI / 2.0 / steps + 0.04
	for i in steps:
		var a := -PI / 2.0 + PI / 2.0 * (i + 0.5) / steps
		var at := bend_point(radius, a)
		box(Vector3(length, size.y, size.x), Vector3(at.x, y, at.y), made, -a - PI / 2.0)

## Window glass; lit glass is the one shared warm glass that glows at night.
func room_glass(lit: bool) -> StandardMaterial3D:
	if _room_glass == null:
		_room_glass = material("glass").duplicate() as StandardMaterial3D
		_room_glass.emission_enabled = true
		_room_glass.emission = Color("ffc281")
		glows.append([_room_glass, 0.0, 1.35])
	return _room_glass if lit else material("glass")

func window(x: float, y: float, z: float, w := 2.05, h := 1.05) -> void:
	box(Vector3(w + 0.15, h + 0.15, 0.07), Vector3(x, y, z), material("plain", Color("333e49")))
	var occupied := posmod(roundi(x * 7.0 + y * 11.0), 4) == 0
	box(Vector3(w, h, 0.035), Vector3(x, y, z + 0.05), room_glass(occupied))
	var frame := material("plain", Color("bbbcb3"))
	for dx in [-w / 2.0, 0.0, w / 2.0]:
		box(Vector3(0.035, h + 0.08, 0.05), Vector3(x + dx, y, z + 0.09), frame)
	for dy in [-h / 2.0, h / 2.0]:
		box(Vector3(w + 0.09, 0.045, 0.075), Vector3(x, y + dy, z + 0.09), frame)
	box(Vector3(w + 0.23, 0.08, 0.24), Vector3(x, y - h / 2.0 - 0.08, z + 0.11), material("stucco"))
	streak(Vector3(x, y - h / 2.0 - 0.12, z), w, Vector3.BACK)

## window()'s look on any face: `normal` is the face's outward direction (±X or ±Z in
## the current frame), `at` the middle of the opening on the wall's surface. A dark
## frame, the glass (lit glass glows at night only), light mullions and rails, a sill
## that stands out and a shallow head over it, so a plain wall reads in depth like
## the APS front. `mullions` splits the glass into that many plus one panes.
func framed_window(at: Vector3, width: float, height: float, normal: Vector3, lit := false, mullions := 1,
		frame_color := Color("e8e6de")) -> void:
	var across := Vector3(-normal.z, 0, normal.x).abs()
	var piece := func(along: float, tall: float, deep: float, u: float, y: float, out: float, made: Material) -> void:
		var size := across * along + Vector3(0, tall, 0) + normal.abs() * deep
		box(size, at + across * u + Vector3(0, y, 0) + normal * out, made)
	var bar := material("plain", frame_color)
	var ledge := material("stucco", frame_color.darkened(0.06))
	piece.call(width + 0.15, height + 0.15, 0.07, 0.0, 0.0, 0.0, material("plain", Color("333e49")))
	piece.call(width, height, 0.035, 0.0, 0.0, 0.05, room_glass(lit))
	for k in mullions + 2:
		piece.call(0.04, height + 0.08, 0.05, -width / 2.0 + width * k / (mullions + 1), 0.0, 0.09, bar)
	for dy in [-height / 2.0, height / 2.0]:
		piece.call(width + 0.09, 0.05, 0.075, 0.0, dy, 0.09, bar)
	piece.call(width + 0.3, 0.09, 0.26, 0.0, -height / 2.0 - 0.1, 0.12, ledge)
	piece.call(width + 0.36, 0.11, 0.16, 0.0, height / 2.0 + 0.14, 0.07, ledge)
	streak(at + Vector3(0, -height / 2.0 - 0.15, 0), width, normal)

## Rain streaks running down a wall from under a sill or ledge: `top` is the middle of
## the streak's top edge on the wall's surface, `normal` the wall's outward direction.
## A multiplied card, so it darkens whatever wall colour is under it. Two patterns,
## picked by position, so a row of windows does not repeat.
func streak(top: Vector3, width: float, normal: Vector3, length := 0.8) -> void:
	if _streaks.is_empty():
		for pattern in 2:
			var made := StandardMaterial3D.new()
			made.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			made.blend_mode = BaseMaterial3D.BLEND_MODE_MUL
			made.albedo_texture = _streak_texture(7 + pattern * 13)
			made.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			made.texture_repeat = false
			made.uv1_scale = Vector3(3, 2, 1) # the whole pattern on every face of the card
			made.disable_fog = true
			made.disable_receive_shadows = true
			_streaks.append(made)
	var across := Vector3(-normal.z, 0, normal.x).abs()
	var size := across * (width + 0.1) + Vector3(0, length, 0) + normal.abs() * 0.004
	var pick := posmod(roundi(top.x * 3.0 + top.z * 5.0 + top.y * 2.0), 2)
	box(size, top + Vector3(0, -length / 2.0, 0) + normal * 0.012, _streaks[pick])

## A streak pattern: white is clean wall (the card multiplies), a soft wash right under
## the sill and drips of random length that fade in hard steps.
static func _streak_texture(seed_value: int) -> ImageTexture:
	var image := Image.create(24, 32, false, Image.FORMAT_RGB8)
	image.fill(Color.WHITE)
	var random := RandomNumberGenerator.new()
	random.seed = 9120 + seed_value
	for x in range(2, 22):
		var wash := 0.93 if x > 2 and x < 21 else 0.97
		for y in 3:
			image.set_pixel(x, y, Color(wash, wash, wash - 0.01))
		if random.randf() < 0.45:
			var drip := random.randi_range(6, 31)
			var dark := random.randf_range(0.8, 0.88)
			for y in range(1, drip):
				var fade := float(y) / drip
				var shade := minf(1.0, dark + ceilf(fade * 3.0) / 3.0 * (1.0 - dark) * 0.85)
				image.set_pixel(x, y, Color(shade, shade, shade - 0.015))
	return ImageTexture.create_from_image(image)

## A lit sign: a backing board and shaded text, readable at every zoom.
func panel(text: String, at: Vector3, width: float, height: float, ink: Color, board := Color(0, 0, 0, 0)) -> Label3D:
	if board.a > 0.0:
		box(Vector3(width, height, 0.03), at + Vector3(0, 0, -0.02), material("plain", board))
	var label := Label3D.new()
	label.name = text
	label.text = text
	label.font_size = 64
	label.outline_size = 0
	label.modulate = ink
	label.shaded = true
	label.alpha_cut = Label3D.ALPHA_CUT_OPAQUE_PREPASS
	label.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	label.pixel_size = minf(height * 0.62 / 64.0, width * 0.9 / (text.length() * 0.62 * 64.0))
	label.position = at
	root.add_child(label)
	return label

func _lamp(light: Light3D, at: Vector3) -> void:
	light.position = at
	light.visible = false
	root.add_child(light)
	lamps.append(light)

func _omni(at: Vector3, color: Color, energy: float, reach: float, shadows := false) -> void:
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = energy
	light.omni_range = reach
	light.omni_attenuation = 1.4
	light.shadow_enabled = shadows
	light.shadow_normal_bias = 1.2
	_lamp(light, at)

# --- APS wing, canopy and tall block ----------------------------------------

func _entrance() -> void:
	var wall := material("stucco")
	var slab := material("stucco", Color("f3f0e5"))
	var metal := material("plain", Color("888f90"))
	# The classroom wing runs from WING_WEST (beside PGN) to the tall block, in 3 m bays.
	var length := 18.0 - WING_WEST
	var middle := (18.0 + WING_WEST) / 2.0
	var west := int(WING_WEST)
	box(Vector3(length, 13.4, 0.36), Vector3(middle, 6.7, -3.15), wall)
	for x in [WING_WEST, 18.0]:
		box(Vector3(0.35, 13.4, 3), Vector3(x, 6.7, -1.8), wall)
	for level in 4:
		var y := 3.35 + level * 3.05
		box(Vector3(length + 0.6, 0.26, 3.4), Vector3(middle, y, -1.7), slab)
		if level < 3:
			box(Vector3(length + 0.25, 0.85, 0.19), Vector3(middle, y + 0.55, -0.12), wall)
			box(Vector3(length + 0.4, 0.07, 0.28), Vector3(middle, y + 1.0, -0.12), slab)
			box(Vector3(length + 0.1, 0.025, 0.035), Vector3(middle, y + 1.35, -0.12), metal)
			for x in range(west, 19, 3):
				box(Vector3(0.025, 0.35, 0.035), Vector3(x, y + 1.18, -0.12), metal)
	for x in range(west, 19, 3):
		box(Vector3(0.23, 12.8, 0.38), Vector3(x, 6.4, -0.2), slab)
		for level in 4:
			if x < 18 and level > 0: # the ground floor is the hallway (areas/hallway.gd)
				window(x + 1.4, 1.9 + level * 3.05, -2.94)
		if x % 9 == 0:
			box(Vector3(0.065, 12.7, 0.09), Vector3(x + 0.21, 6.35, -0.02), material("metal"))
	box(Vector3(length + 0.8, 0.7, 0.25), Vector3(middle, 13.0, -0.05), material("metal", Color("e6e9e3")))
	for x in range(west, 19):
		box(Vector3(0.018, 0.66, 0.025), Vector3(x, 13.0, 0.09), metal)
	box(Vector3(length + 0.6, 0.3, 3.5), Vector3(middle, 13.45, -1.65), material("stucco", Color("c9c7bc")))

	box(Vector3(17.2, 0.42, 4.4), Vector3(0, 3.45, 1.4), slab)
	box(Vector3(17.35, 0.08, 0.16), Vector3(0, 3.65, 3.62), material("plain", Color("fff5dd")))
	for x in COLUMN_X:
		box(Vector3(0.56, 3.22, 0.56), Vector3(x, 1.61, 3.05), material("stone"))
		box(Vector3(0.7, 0.13, 0.7), Vector3(x, 3.15, 3.05), slab)
		box(Vector3(0.67, 0.16, 0.67), Vector3(x, 0.08, 3.05), material("stone", Color("d8d2c4")))
	box(Vector3(17.5, 0.09, 5.4), Vector3(0, -0.015, 1.15), material("tile"))
	box(Vector3(17.6, 0.14, 0.32), Vector3(0, -0.06, 3.95), material("stucco", Color("bbb9ad")))
	box(Vector3(2.6, 2.8, 0.12), Vector3(0, 1.4, -2.9), material("plain", Color("282d37")))
	for x in [-0.63, 0.63]:
		box(Vector3(1.12, 2.47, 0.08), Vector3(x, 1.35, -2.78), material("glass", Color("aab9ba")))
		box(Vector3(0.035, 0.43, 0.08), Vector3(x * 0.18, 1.2, -2.7), metal)
	box(Vector3(0.055, 2.6, 0.08), Vector3(0, 1.35, -2.71), metal)
	panel("ARCHBISHOP PEDRO SANTOS BUILDING", Vector3(0, 3.45, 3.665), 9.73, 0.61, Color("7a303c"))
	var strip := glow(Color("ffe8bc"), 0.35, 2.4)
	for x in [-6.0, -2.0, 2.0, 6.0]:
		box(Vector3(0.75, 0.035, 0.11), Vector3(x, 3.22, 1.2), strip)
		_omni(Vector3(x, 2.98, 1.2), Color("ffcf92"), 0.55, 4.6)

	box(Vector3(13, 21.3, 0.35), Vector3(24.5, 10.65, -4), wall)
	for level in 6:
		var y := 3.35 + level * 3.0
		box(Vector3(13.4, 0.32, 4.2), Vector3(24.5, y, -1.9), slab)
		box(Vector3(13.1, 0.93, 0.25), Vector3(24.5, y + 0.61, 0.05), wall)
		for x in [19.8, 23.0, 26.2, 29.4]:
			window(x, y + 1.9, -3.78, 2.3, 0.8)
	for x in [18.1, 24.5, 30.9]:
		box(Vector3(0.44, 21.3, 0.5), Vector3(x, 10.65, -0.05), slab)
	box(Vector3(13.5, 0.28, 4.2), Vector3(24.5, 21.35, -1.9), slab)

# --- Street -----------------------------------------------------------------

func _street() -> void:
	# Lawn everywhere underneath; roads, paving and buildings sit on top of it.
	# It reaches every plot in the plan, from the Red Building to the gym annex.
	box(Vector3(460, 0.2, 340), Vector3(-90, -0.3, 0), material("grass"))
	var kerb := material("stucco", Color("bfc4bc"))
	var walk := material("stucco", Color("cfcdc1"))
	_road_strip(-Roads.HALF, Roads.HALF, -0.19, material("road"))
	_road_strip(Roads.HALF, Roads.HALF + 1.6, -0.045, walk, true)
	_along_road(Roads.HALF, 0.27, 0.21, -0.105, kerb)
	_along_road(-Roads.HALF, 0.27, 0.21, -0.105, kerb)
	# The APS frontage keeps its wide sidewalk, from the garden corner to the patio.
	box(Vector3(62.5, 0.18, 5), Vector3(-13.25, -0.13, 1.35), walk)
	for x in range(-44, 18, 2):
		box(Vector3(0.014, 0.008, 4.9), Vector3(x, -0.034, 1.35), material("plain", Color("999f99")))
	for x in [-12.8, -10.3]: # east of the canopy: the bust and the campus map
		pot(x, 2.65)
	_tree(Vector3(-13.5, 0, 2), 7.1, 610)
	_tree(Vector3(12.7, 0, 3), 6.5, 611)
	for x in [-11.5, 11.4]:
		_lantern(x)
	for x in [-10.2]:
		for dx in [-1.0, 1.0]:
			box(Vector3(0.09, 0.45, 0.45), Vector3(x + dx, 0.225, 1), material("plain", Color("3d4c4c")))
		for dz in [-0.17, 0.0, 0.17]:
			box(Vector3(2.4, 0.07, 0.145), Vector3(x, 0.47, 1 + dz), material("wood"))
		for y in [0.75, 0.93]:
			box(Vector3(2.4, 0.14, 0.08), Vector3(x, y, 0.76), material("wood"))

## A band of ground along the road between two offsets from its centre line
## (positive = left, the building side). `walk_only` keeps to the stretches
## that have a sidewalk.
func _road_strip(near: float, far: float, y: float, made: Material, walk_only := false) -> void:
	var road := Roads.points()
	var lefts := Roads.lefts()
	var walks := Roads.walks()
	var triangles := PackedVector2Array()
	for i in road.size() - 1:
		if walk_only and walks[i] == 0:
			continue
		if Roads.opened((road[i] + road[i + 1]) / 2.0 + lefts[i] * (near + far) / 2.0):
			continue
		var a0 := road[i] + lefts[i] * near
		var a1 := road[i] + lefts[i] * far
		var b0 := road[i + 1] + lefts[i + 1] * near
		var b1 := road[i + 1] + lefts[i + 1] * far
		triangles.append_array([a0, a1, b1, a0, b1, b0])
	_ground(triangles, y, made)

## Boxes laid along the road at an offset from its centre line (kerbs, paint),
## each turned to the road and as long as its stretch, so the joints close.
func _along_road(offset: float, width: float, height: float, y: float, made: Material, dash := 0.0, period := 5.0) -> void:
	var road := Roads.points()
	var lefts := Roads.lefts()
	var travelled := 0.0
	for i in road.size() - 1:
		var a := road[i] + lefts[i] * offset
		var b := road[i + 1] + lefts[i + 1] * offset
		var step := road[i].distance_to(road[i + 1])
		var middle := (a + b) / 2.0
		var turn := atan2(-(b - a).y, (b - a).x)
		if Roads.opened(middle):
			travelled += step
			continue
		if dash > 0.0:
			if fmod(travelled, period) < step:
				box(Vector3(dash, height, width), Vector3(middle.x, y, middle.y), made, turn)
		else:
			box(Vector3(snappedf(a.distance_to(b) + 0.04, 0.05), height, width), Vector3(middle.x, y, middle.y), made, turn)
		travelled += step

func pot(x: float, z: float) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.43
	mesh.bottom_radius = 0.3
	mesh.height = 0.65
	mesh.radial_segments = 8
	_mesh(mesh, Vector3(x, 0.325, z), material("plain", Color("a66d50")))
	for i in 7:
		var a := i * TAU / 7.0
		rod(Vector3(x, 0.6, z), Vector3(x + cos(a) * 0.45, 1.05 + (i % 3) * 0.16, z + sin(a) * 0.4), 0.045, Color("708754"))

## A 2.5D tree: a trunk that forks into limbs, and a round crown of crossed leaf
## clusters spread through an ellipsoid. The crown is lit as one volume (see
## leaves.gdshader), so it reads as a full canopy from the APS front and from the
## canteen alike, and it casts a dappled shadow of its real leaves.
func _tree(at: Vector3, height: float, seed_value: int) -> void:
	trees.append(Vector4(at.x, at.y, at.z, height))
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var bark := Color("645e50")
	var fork := at + Vector3(0.05, height * 0.42, 0)
	var middle := at + Vector3(0.1, height * 0.68, 0)
	rod(at, fork, 0.11 + height * 0.006, bark)
	var reach := Vector3(height * 0.26, height * 0.2, height * 0.26)
	var size := height * 0.3
	var leaves := _leaf_material(seed_value, middle)
	var cluster := _cards(size, size, -size / 2.0, 3, true)
	for i in 15:
		var spot := Vector3.ZERO
		while true:
			spot = Vector3(random.randf_range(-1, 1), random.randf_range(-1, 1), random.randf_range(-1, 1))
			if spot.length() <= 1.0 and spot.length() > 0.45:
				break
		var at_cluster := middle + spot * reach
		var leaf := _mesh(cluster, at_cluster, leaves, random.randf() * PI)
		leaf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		if i < 5:
			rod(fork, at_cluster.lerp(middle, 0.35), 0.065, bark)

func _lantern(x: float, z := 3.9) -> void:
	var metal := material("plain", Color("66503b"))
	box(Vector3(0.28, 0.18, 0.28), Vector3(x, 0.09, z), metal)
	box(Vector3(0.09, 3.4, 0.09), Vector3(x, 1.7, z), metal)
	box(Vector3(1.15, 0.07, 0.07), Vector3(x, 3.45, z), metal)
	var glass := glow(Color("f2cc92"), 0.4, 3.0)
	for dx in [-0.5, 0.5]:
		box(Vector3(0.22, 0.38, 0.22), Vector3(x + dx, 3.15, z), glass)
		box(Vector3(0.3, 0.07, 0.3), Vector3(x + dx, 3.38, z), metal)
	var light := SpotLight3D.new()
	light.light_color = Color("ffd194")
	light.light_energy = 4.0
	light.spot_range = 9.0
	light.spot_angle = 62.0
	light.spot_angle_attenuation = 0.8
	light.shadow_enabled = true
	light.shadow_normal_bias = 1.0
	light.rotation_degrees.x = -90.0
	_lamp(light, Vector3(x, 3.05, z))

# --- Canteen patio -------------------------------------------------------------

## The herringbone-brick patio in the corner of the L: in front of the tall block
## and the tower, and along the canteen's open side, with the umbrella tables,
## a shade tree in the middle and the tower's ornate lamp post.
func _patio() -> void:
	var brick := material("brick", Color("f0b49a"))
	var corner := Vector2(36.5, -1.15)
	var edge := 18.1
	var fan := PackedVector2Array([Vector2(BEND.x, corner.y), bend_point(edge, -PI / 2.0), corner])
	var steps := 32
	for i in steps:
		fan.append_array([corner, bend_point(edge, -PI / 2.0 + PI / 2.0 * i / steps),
			bend_point(edge, -PI / 2.0 + PI / 2.0 * (i + 1) / steps)])
	fan.append_array([corner, bend_point(edge, 0.0), Vector2(corner.x, BEND.y)])
	_ground(fan, -0.05, brick)
	box(Vector3(6.7, 0.1, 6.6), Vector3(29.95, -0.1, 23.8), brick)
	for i in PATIO_TABLES.size():
		var table := PATIO_TABLES[i]
		_umbrella(table.x, table.y, Color("b96058") if i % 2 == 0 else Color("9c6250"))
	_tree(Vector3(25.5, -0.05, 6.5), 8.8, 616)
	_tree(Vector3(27.4, -0.05, 18.2), 7.6, 617)
	_lantern(31.0, 2.4)
	for at in [Vector2(19.5, 1.0), Vector2(27.6, 25.6)]:
		pot(at.x, at.y)
	for at in STREET_LIGHTS:
		_street_light(at.x, at.y)

## The tall grey LED street light at the patio's kerb ("APS RIGHT 3"): a tapered
## pole, an arm over the road with a flat lamp head, and a floodlight halfway up.
func _street_light(x: float, z: float) -> void:
	var grey := Color("8a9093")
	box(Vector3(0.34, 0.5, 0.34), Vector3(x, 0.2, z), material("stucco", Color("d6d4cb")))
	rod(Vector3(x, 0.45, z), Vector3(x, 7.4, z), 0.085, grey)
	rod(Vector3(x, 7.3, z), Vector3(x - 0.75, 7.55, z), 0.04, grey)
	box(Vector3(0.72, 0.11, 0.3), Vector3(x - 1.05, 7.58, z), material("plain", Color("4c5254")))
	box(Vector3(0.6, 0.02, 0.22), Vector3(x - 1.05, 7.52, z), glow(Color("fff3dc"), 0.2, 3.5))
	box(Vector3(0.26, 0.2, 0.12), Vector3(x - 0.12, 3.9, z), material("plain", Color("3d4245")))
	var light := SpotLight3D.new()
	light.light_color = Color("fff0d9")
	light.light_energy = 5.0
	light.spot_range = 12.0
	light.spot_angle = 68.0
	light.spot_angle_attenuation = 0.8
	light.shadow_enabled = true
	light.shadow_normal_bias = 1.0
	light.rotation_degrees.x = -90.0
	_lamp(light, Vector3(x - 1.05, 7.45, z))

# --- Past the canteen's end ------------------------------------------------------

## A green steel picnic shed: four posts, a corrugated roof, a table and two benches (areas/beside_aps.gd;
## the ones on the chapel's lawns are the kit's).
func _shed(x: float, z: float) -> void:
	var green := material("plain", Color("2f7a55"))
	var dark := material("plain", Color("245f43"))
	for dx in [-1.45, 1.45]:
		for dz in [-1.1, 1.1]:
			box(Vector3(0.08, 2.45, 0.08), Vector3(x + dx, 1.22, z + dz), green)
	box(Vector3(3.5, 0.06, 2.8), Vector3(x, 2.5, z), green)
	var rib := -1.7
	while rib <= 1.7:
		box(Vector3(0.04, 0.035, 2.8), Vector3(x + rib, 2.545, z), dark)
		rib += 0.17
	box(Vector3(3.5, 0.12, 0.05), Vector3(x, 2.44, z + 1.4), dark)
	box(Vector3(2.4, 0.05, 0.8), Vector3(x, 0.76, z), green)
	for dz in [-0.62, 0.62]:
		box(Vector3(2.4, 0.045, 0.3), Vector3(x, 0.45, z + dz), green)
	for dx in [-1.0, 1.0]:
		box(Vector3(0.06, 0.74, 0.06), Vector3(x + dx, 0.37, z), dark)
		box(Vector3(0.06, 0.06, 1.55), Vector3(x + dx, 0.4, z), dark)
		for dz in [-0.62, 0.62]:
			box(Vector3(0.05, 0.43, 0.05), Vector3(x + dx, 0.22, z + dz), dark)

## A picnic kiosk: a gabled roof of green ribbed sheet on four posts, its ridge running
## along x, open gables with a tie and a king post, a table and two benches under it
## (the kiosks by the Formation Center).
func _kiosk(x: float, z: float) -> void:
	var green := material("plain", Color("2f7a55"))
	var dark := material("plain", Color("245f43"))
	var trim := material("plain", Color("4f9a6c"))
	var sheet := material("ribbed", Color("3d8a60"))
	var eave := 2.2
	var ridge := 2.9
	var run := 1.45
	var slope := atan2(ridge - eave, run)
	var length := run / cos(slope)
	for dx in [-1.35, 1.35]:
		for dz in [-1.15, 1.15]:
			box(Vector3(0.08, eave, 0.08), Vector3(x + dx, eave / 2.0, z + dz), green)
	for side in [-1.0, 1.0]:
		box(Vector3(3.3, 0.05, length + 0.04), Vector3(x, (eave + ridge) / 2.0 + 0.03, z + side * run / 2.0), sheet, 0.0, side * slope)
		for end in [-1.65, 1.65]:
			box(Vector3(0.06, 0.12, length), Vector3(x + end, (eave + ridge) / 2.0, z + side * run / 2.0), trim, 0.0, side * slope)
	box(Vector3(3.36, 0.09, 0.2), Vector3(x, ridge + 0.05, z), dark)
	for end in [-1.6, 1.6]:
		box(Vector3(0.06, 0.08, 2.9), Vector3(x + end, eave, z), trim)
		box(Vector3(0.06, ridge - eave, 0.08), Vector3(x + end, (eave + ridge) / 2.0, z), trim)
	for dz in [-1.15, 1.15]:
		box(Vector3(2.8, 0.08, 0.06), Vector3(x, eave, z + dz), dark)
	box(Vector3(2.4, 0.05, 0.8), Vector3(x, 0.76, z), green)
	for dz in [-0.62, 0.62]:
		box(Vector3(2.4, 0.045, 0.3), Vector3(x, 0.45, z + dz), green)
	for dx in [-1.0, 1.0]:
		box(Vector3(0.06, 0.74, 0.06), Vector3(x + dx, 0.37, z), dark)
		box(Vector3(0.06, 0.06, 1.55), Vector3(x + dx, 0.4, z), dark)
		for dz in [-0.62, 0.62]:
			box(Vector3(0.05, 0.43, 0.05), Vector3(x + dx, 0.22, z + dz), dark)

# --- Left of the wing ------------------------------------------------------------

## The garden outside the road's turn at the wing's west end, from the "APS LEFT
## SIDE" photo: dirt to the kerb, a big bamboo clump and a smaller one, two shade
## trees, red-tipped shrubs, and a green-netted enclosure behind a yellow mesh fence.
func _left_garden() -> void:
	# Dirt from the APS front and the wing's end out to the road's kerb round the turn.
	var corner := Vector2(-62.0, 0.3)
	var fan := PackedVector2Array([corner, Vector2(GARDEN_TURN.x, corner.y), GARDEN_TURN + Vector2(0, -GARDEN_EDGE)])
	var steps := 24
	for i in steps:
		var a := -PI / 2.0 - PI / 2.0 * i / steps
		var b := -PI / 2.0 - PI / 2.0 * (i + 1) / steps
		fan.append_array([corner, GARDEN_TURN + Vector2(cos(a), sin(a)) * GARDEN_EDGE, GARDEN_TURN + Vector2(cos(b), sin(b)) * GARDEN_EDGE])
	fan.append_array([corner, GARDEN_TURN + Vector2(-GARDEN_EDGE, 0), Vector2(corner.x, GARDEN_TURN.y)])
	_ground(fan, -0.05, material("dirt"))
	var netting := material("plain", Color("2d8a5c"))
	box(Vector3(6.0, 3.4, 3.2), Vector3(-58.6, 1.7, 2.3), netting)
	box(Vector3(6.1, 0.12, 3.3), Vector3(-58.6, 3.42, 2.3), material("plain", Color("3c9a69")))
	var seam := -61.4
	while seam < -55.8:
		box(Vector3(0.05, 3.3, 0.02), Vector3(seam, 1.7, 3.91), material("plain", Color("257a4f")))
		seam += 0.9
	var yellow := material("plain", Color("d8b23c"))
	var wire := material("plain", Color("a88a2e"))
	var post := -61.8
	while post <= -54.6:
		box(Vector3(0.07, 2.0, 0.07), Vector3(post, 1.0, 4.5), yellow)
		post += 1.6
	for y in [0.12, 1.0, 1.95]:
		box(Vector3(7.3, 0.06, 0.06), Vector3(-58.2, y, 4.5), yellow)
	var strand := -61.7
	while strand < -54.6:
		box(Vector3(0.012, 1.85, 0.012), Vector3(strand, 1.03, 4.5), wire)
		strand += 0.22
	_bamboo(Vector3(-58.6, -0.05, 7.6), 1.5, 30, 640)
	_bamboo(Vector3(-47.4, -0.05, 2.3), 0.8, 14, 641)
	_tree(Vector3(-52.4, -0.05, 3.6), 8.2, 621)
	_tree(Vector3(-60.4, -0.05, 11.6), 7.4, 622)
	for shrub in [Vector3(-50.0, 1.6, 1.4), Vector3(-45.6, 1.4, 1.2), Vector3(-61.0, 15.0, 1.5), Vector3(-55.0, 5.6, 1.3)]:
		_shrub(Vector3(shrub.x, -0.05, shrub.y), shrub.z, 650 + roundi(shrub.x))

## A bamboo clump: culms leaning out from a tight base, feathery blade clusters
## along their upper halves (one MultiMesh, lit as one round volume).
func _bamboo(at: Vector3, radius: float, culms: int, seed_value: int) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var leaves := _leaf_material(seed_value, at + Vector3(0, 5.5, 0), BAMBOO_COLORS, true)
	var spots: Array[Transform3D] = []
	for i in culms:
		var a := random.randf() * TAU
		var r := sqrt(random.randf()) * radius
		var base := at + Vector3(cos(a) * r, 0, sin(a) * r)
		var out := Vector3(cos(a), 0, sin(a))
		var lean := out * (0.4 + r / radius * 1.4) + Vector3(random.randf_range(-0.3, 0.3), 0, random.randf_range(-0.3, 0.3))
		var top := base + Vector3(0, random.randf_range(6.5, 9.5), 0) + lean
		rod(base, top, 0.045, Color("b8a95f") if i % 3 else Color("8f9a4d"))
		# Feathery all the way up the upper two thirds, arching out and drooping a little,
		# so the clump reads as one soft mass rather than balls on sticks.
		for k in 6:
			var t := 0.34 + k * 0.12 + random.randf() * 0.05
			var spot := base.lerp(top, t) + out * random.randf_range(0.15, 0.75) + Vector3(0, -0.25 * k / 5.0, 0)
			spots.append(Transform3D(Basis(Vector3.UP, random.randf() * PI).scaled(Vector3.ONE * random.randf_range(0.55, 0.95)), spot))
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = _cards(1.8, 1.8, -0.9, 3)
	multi.instance_count = spots.size()
	for i in spots.size():
		multi.set_instance_transform(i, spots[i])
	var clump := MultiMeshInstance3D.new()
	clump.multimesh = multi
	clump.material_override = leaves
	clump.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	root.add_child(clump)

## Palm fronds: yellow-greens, lighter than the shade trees.
const PALM_COLORS: Array[Color] = [Color("4f6b33"), Color("66843a"), Color("86a446"), Color("a9c05a"), Color("c8d676")]

## A palm of before the campus standard (MGN's and SJH's, until they are redone): a slender trunk with a slight
## lean and a crown of drooping fronds, each a long narrow leaf card, lit round the crown like the trees.
func _palm(at: Vector3, height: float, seed_value: int) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var lean := Vector3(random.randf_range(-0.5, 0.5), 0, random.randf_range(-0.5, 0.5))
	var crown := at + Vector3(0, height, 0) + lean
	rod(at, at.lerp(crown, 0.5) + lean * 0.2, 0.14, Color("8f8574"))
	rod(at.lerp(crown, 0.5) + lean * 0.2, crown, 0.11, Color("9a9080"))
	var fronds := _leaf_material(seed_value, crown, PALM_COLORS, true)
	var card := _cards(1.1, 3.4, 0.0, 1)
	for i in 10:
		var frond := MeshInstance3D.new()
		frond.mesh = card
		frond.material_override = fronds
		frond.transform = Transform3D(Basis(Vector3.UP, TAU * i / 10.0 + random.randf() * 0.3) * Basis(Vector3.RIGHT, deg_to_rad(random.randf_range(78.0, 118.0))), crown)
		frond.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		root.add_child(frond)

## A rounded red-tipped shrub ("Philippine red tip"): six leaf clusters in a low dome.
func _shrub(at: Vector3, size: float, seed_value: int, colors: Array[Color] = SHRUB_COLORS) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var middle := at + Vector3(0, size * 0.5, 0)
	var leaves := _leaf_material(seed_value, middle, colors)
	var cluster := _cards(size, size, -size / 2.0, 3, true)
	for i in 6:
		var spot := Vector3(random.randf_range(-1, 1), random.randf_range(-0.6, 0.8), random.randf_range(-1, 1)).limit_length(1.0)
		var leaf := _mesh(cluster, middle + spot * Vector3(size * 0.45, size * 0.3, size * 0.45), leaves, random.randf() * PI)
		leaf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED

## Greens for the spreading trees and bushes, darkest first: a deep green shade tree, a sunlit
## yellower one, clipped or wild bushes, and strap leaves.
const SHADE_GREENS: Array[Color] = [Color("22361f"), Color("324d29"), Color("486836"), Color("658546"), Color("8ea662")]
const SUNNY_GREENS: Array[Color] = [Color("2c4020"), Color("43602b"), Color("607e39"), Color("849a4a"), Color("aeb868")]
const BUSH_GREENS: Array[Color] = [Color("22361e"), Color("33502a"), Color("496c35"), Color("658743"), Color("8aa457")]
const STRAP_GREENS: Array[Color] = [Color("1a2f1f"), Color("254228"), Color("345a32"), Color("4a7340"), Color("6c9054")]

var _sprigs := {} # colours, size and leaf -> its material
var _cluster_meshes := {}
var _frond_picture: Image # (campus_kit.gd royal_palms)

## Four sprigs of drawn leaves in one picture (2 x 2), each `metres` across at the sprites' density:
## every leaf `long` x `wide` px, pointing out from the sprig's middle and drooping, the dark ones
## behind and the sunlit ones in front.
func _sprig_material(colors: Array[Color], metres: float, long: int, wide: int, leaves: int, variant := 0) -> ShaderMaterial:
	var key := [colors[2].to_html(), metres, long, wide, leaves, variant]
	if _sprigs.has(key):
		return _sprigs[key]
	var cell := roundi(metres * SPRITE_TEXELS)
	var image := Image.create(cell * 2, cell * 2, false, Image.FORMAT_RGBA8)
	var random := RandomNumberGenerator.new()
	random.seed = 8800 + variant * 31 + long
	for sprig in 4:
		var corner := Vector2(sprig % 2, sprig / 2) * cell
		for i in leaves:
			var front := float(i) / leaves # drawn later: nearer and lighter
			var a := random.randf() * TAU
			var r := sqrt(random.randf()) * (cell * 0.5 - long * 0.75)
			var foot := Vector2(cos(a), sin(a)) * r
			var way := (Vector2(cos(a), sin(a)) * (0.35 + r / cell) + Vector2(random.randf_range(-0.6, 0.6), random.randf_range(-0.15, 0.75))).normalized()
			var height := 0.5 - foot.y / cell
			var tone := clampi(floori(front * 2.6 + height * 1.5 + random.randf() * 0.9 - 0.3), 0, 4)
			var across := way.orthogonal()
			for step in range(0, long * 2):
				var s := step / (long * 2.0 - 1.0)
				var half := wide * 0.5 * pow(sin(PI * minf(0.12 + s * 0.88, 1.0)), 0.8)
				for side in range(-wide, wide + 1):
					var d := side * 0.5
					if absf(d) > half:
						continue
					var p := Vector2i(corner + Vector2(cell, cell) * 0.5 + foot + way * (s * long - long * 0.35) + across * d)
					if p.x < corner.x + 1 or p.y < corner.y + 1 or p.x >= corner.x + cell - 1 or p.y >= corner.y + cell - 1:
						continue
					var shade: Color = colors[tone]
					if absf(d) < 0.3 and s < 0.8 and wide > 2:
						shade = colors[mini(tone + 1, 4)].lerp(shade, 0.4)
					elif across.y * d > 0.4:
						shade = colors[maxi(tone - 1, 0)].lerp(shade, 0.5)
					image.set_pixelv(p, shade)
	image.generate_mipmaps()
	var made := _foliage(image, variant * 5, Vector3.ZERO)
	made.set_shader_parameter("lumps", 1.0)
	made.set_shader_parameter("edge_fade", Vector2(0.62, 0.34))
	made.set_shader_parameter("sway", 0.03)
	_sprigs[key] = made
	return made

## One leaf cluster: four cards facing the corners of a tetrahedron, a different sprig on each, so
## some of them face the camera from anywhere.
func _cluster_mesh(size: float) -> ArrayMesh:
	if _cluster_meshes.has(size):
		return _cluster_meshes[size]
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var faces := [Vector3(1, 1, 1), Vector3(-1, -1, 1), Vector3(-1, 1, -1), Vector3(1, -1, -1)]
	for i in 4:
		var normal: Vector3 = faces[i].normalized()
		var up := (Vector3.UP - normal * normal.y).normalized()
		var side := up.cross(normal)
		var uv := Vector2(i % 2, i / 2) * 0.5
		var corners := [[-1, -1, Vector2(0, 0.5)], [1, -1, Vector2(0.5, 0.5)], [1, 1, Vector2(0.5, 0)], [-1, 1, Vector2(0, 0)]]
		for k in [0, 2, 1, 0, 3, 2]:
			tool.set_normal(normal)
			tool.set_uv(uv + corners[k][2])
			tool.add_vertex((side * corners[k][0] + up * corners[k][1]) * size / 2.0)
	_cluster_meshes[size] = commit(tool)
	return _cluster_meshes[size]

## Clusters at `spots` (each [place, scale, its plant's middle]) as one MultiMesh. They cast no shadow
## themselves (hundreds of small cards in the sun's 8192 map cost more than drawing the tree): the
## plant adds a few large casters instead (`_shade_layers`, or a plain round body for a bush).
func _clusters(spots: Array, size: float, made: ShaderMaterial, random: RandomNumberGenerator) -> void:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_custom_data = true
	multi.mesh = _cluster_mesh(size)
	multi.instance_count = spots.size()
	for i in spots.size():
		var at: Vector3 = spots[i][0]
		var turn := Basis(Vector3.UP, random.randf() * TAU) * Basis(Vector3.RIGHT, random.randf_range(-0.35, 0.35))
		multi.set_instance_transform(i, Transform3D(turn.scaled(Vector3.ONE * float(spots[i][1])), at))
		var to: Vector3 = spots[i][2] - at
		multi.set_instance_custom_data(i, Color(to.x, to.y, to.z, 1.0))
	var plant := MultiMeshInstance3D.new()
	plant.multimesh = multi
	plant.material_override = made
	plant.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(plant)

const SHADE_CARD := 2.7

## What a spreading tree's crown casts: for every leaf layer (`pads`: [middle, reach]) one level card of
## many leaves and one upright, seen only by the sun, so the shade on the ground stays dappled.
func _shade_layers(pads: Array, colors: Array[Color], random: RandomNumberGenerator) -> void:
	var made := _sprig_material(colors, SHADE_CARD, 10, 5, 250, 0)
	for pad in pads:
		var size: float = pad[1] * 2.5 / SHADE_CARD
		var turn := random.randf() * TAU
		for tilt in [-PI / 2.0 + 0.25, 0.0]:
			var card := MeshInstance3D.new()
			card.mesh = _shade_mesh()
			card.material_override = made
			card.transform = Transform3D((Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, tilt)).scaled(Vector3.ONE * size), pad[0])
			card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			root.add_child(card)

## One upright card with the first of its material's four pictures.
func _shade_mesh() -> ArrayMesh:
	if not _cluster_meshes.has("shade"):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		tool.set_normal(Vector3.BACK)
		for corner: Vector2 in [Vector2(-1, -1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1), Vector2(-1, 1), Vector2(1, 1)]:
			tool.set_uv(Vector2(0.25 + corner.x * 0.25, 0.25 - corner.y * 0.25))
			tool.add_vertex(Vector3(corner.x, corner.y, 0.0) * SHADE_CARD / 2.0)
		_cluster_meshes["shade"] = commit(tool)
	return _cluster_meshes["shade"]

## A tapering limb through the points, added to a surface.
static func _limb(tool: SurfaceTool, points: Array[Vector3], radii: Array[float], sides := 8) -> void:
	var rings := []
	for i in points.size():
		var along := (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized()
		var side := along.cross(Vector3.FORWARD if absf(along.z) < 0.8 else Vector3.RIGHT).normalized()
		var other := along.cross(side)
		var ring := []
		for k in sides:
			var out := side * cos(TAU * k / sides) + other * sin(TAU * k / sides)
			ring.append([points[i] + out * radii[i], out])
		rings.append(ring)
	for i in rings.size() - 1:
		for k in sides:
			var n := (k + 1) % sides
			for corner in [rings[i][k], rings[i + 1][n], rings[i][n], rings[i][k], rings[i + 1][k], rings[i + 1][n]]:
				tool.set_normal(corner[1])
				tool.add_vertex(corner[0])

## A spreading shade tree like the campus's real ones: a stout trunk that forks low into bending limbs,
## each carrying flat layers of leaf clusters with gaps between them, so the limbs and the light show
## through. `colors` from SHADE_GREENS or SUNNY_GREENS.
func _spreading_tree(at: Vector3, height: float, seed_value: int, colors: Array[Color] = SHADE_GREENS) -> void:
	trees.append(Vector4(at.x, at.y, at.z, height))
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var thick := 0.045 + height * 0.0175
	var lean := Vector3(random.randf_range(-0.05, 0.05), 0, random.randf_range(-0.03, 0.03)) * height
	var fork := at + lean * 0.5 + Vector3(0, height * random.randf_range(0.27, 0.33), 0)
	_limb(tool, [at + Vector3(0, -0.1, 0), at + Vector3(0, 0.18, 0), at + lean * 0.3 + Vector3(0, height * 0.16, 0), fork], [thick * 1.75, thick * 1.12, thick * 0.95, thick * 0.88], 10)
	var middle := at + lean + Vector3(0, height * 0.64, 0)
	var pads: Array = [] # [middle, reach]
	var limbs := 4
	var first := random.randf() * TAU
	for i in limbs:
		var a := first + TAU * i / limbs + random.randf_range(-0.3, 0.3)
		var out := Vector3(cos(a), 0, sin(a))
		var knee := fork + out * height * random.randf_range(0.07, 0.1) + Vector3(0, height * random.randf_range(0.12, 0.17), 0)
		var elbow := knee + out * height * random.randf_range(0.05, 0.09) + Vector3(0, height * random.randf_range(0.09, 0.15), 0)
		_limb(tool, [fork - Vector3(0, 0.1, 0), knee, elbow], [thick * 0.62, thick * 0.46, thick * 0.34], 7)
		for k in 3:
			var b := a + (k - 1) * random.randf_range(0.55, 0.85)
			var reach := height * random.randf_range(0.09, 0.16)
			var end := elbow + Vector3(cos(b), 0, sin(b)) * reach + Vector3(0, height * (random.randf_range(-0.02, 0.06) if k != 1 else random.randf_range(0.1, 0.18)), 0)
			_limb(tool, [elbow, elbow.lerp(end, 0.5) + Vector3(0, 0.12, 0), end], [thick * 0.3, thick * 0.2, thick * 0.1], 5)
			pads.append([end, random.randf_range(0.105, 0.135) * height])
	# The leader: one more limb up the middle to the top layers, close over the others.
	var top := at + lean * 1.2 + Vector3(random.randf_range(-0.05, 0.05) * height, height * random.randf_range(0.8, 0.85), random.randf_range(-0.03, 0.03) * height)
	_limb(tool, [fork, fork.lerp(top, 0.5) + Vector3(0.15, 0, 0.1), top], [thick * 0.55, thick * 0.32, thick * 0.1], 6)
	pads.append([top, height * 0.12])
	for k in 4:
		var a := first + 0.6 + TAU * k / 4.0
		var reach := height * random.randf_range(0.1, 0.16)
		pads.append([Vector3(top.x + cos(a) * reach, at.y + height * random.randf_range(0.68, 0.77), top.z + sin(a) * reach), height * random.randf_range(0.1, 0.125)])
	_mesh(commit(tool), Vector3.ZERO, material("bark"))
	var spots := []
	for pad in pads:
		var count := 8
		for i in count:
			var a := TAU * i / count + random.randf_range(-0.4, 0.4)
			var r: float = pad[1] * sqrt((i + 0.6) / count)
			# Flat layers, domed: their middles stand higher than their rims.
			var lift: float = pad[1] * (0.42 - 0.55 * r / pad[1]) + random.randf_range(-0.12, 0.12)
			spots.append([pad[0] + Vector3(cos(a * 2.4) * r, lift, sin(a * 2.4) * r), random.randf_range(0.8, 1.12), middle - Vector3(0, height * 0.08, 0)])
	_clusters(spots, 1.3, _sprig_material(colors, 1.3, 10, 4, 62, seed_value % 3), random)
	_shade_layers(pads, colors, random)

## A bush or a run of wild hedge: small-leaved clusters over a rounded body `size` (width, height, depth).
func _bush(at: Vector3, size: Vector3, seed_value: int, colors: Array[Color] = BUSH_GREENS) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var middle := at + Vector3(0, size.y * 0.35, 0)
	var spots := []
	var count := clampi(roundi((size.x * size.z + (size.x + size.z) * size.y) * 7.0), 10, 160)
	for i in count:
		# Even over the upper half of the body, a little ragged.
		var z := 1.0 - 1.25 * (i + 0.5) / count
		var a := i * 2.39996 + random.randf_range(-0.3, 0.3)
		var ring := sqrt(maxf(0.0, 1.0 - z * z))
		var out := Vector3(cos(a) * ring, z, sin(a) * ring)
		var grown := random.randf_range(0.82, 1.06)
		spots.append([middle + Vector3(out.x * (size.x / 2.0 - 0.18), out.y * (size.y * 0.62 - 0.15), out.z * (size.z / 2.0 - 0.18)) * grown, random.randf_range(0.8, 1.15), middle - Vector3(0, size.y * 0.3, 0)])
	_clusters(spots, 0.62, _sprig_material(colors, 0.62, 5, 3, 46, seed_value % 2), random)
	var body := SphereMesh.new()
	body.radius = 0.5
	body.height = 1.0
	body.radial_segments = 10
	body.rings = 5
	var shade := _mesh(body, middle, material("plain", colors[1]))
	shade.scale = size * Vector3(0.88, 1.05, 0.88)
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY

## A bed of strap-leaved plants (heliconias, birds of paradise): `places` of [foot, scale], one
## MultiMesh, three drawn plants shared between them.
func _strap_bed(places: Array, width: float, height: float, seed_value: int, colors: Array[Color] = STRAP_GREENS) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	for variant in 3:
		var here := []
		for i in places.size():
			if i % 3 == variant:
				here.append(places[i])
		if here.is_empty():
			continue
		var made := _blade_material(width, height, seed_value + variant, colors, 15, 7, 0.5)
		made.set_shader_parameter("lumps", 0.8)
		made.set_shader_parameter("edge_fade", Vector2(0.5, 0.25))
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.use_custom_data = true
		multi.mesh = _cards(width, height, 0.0, 3)
		multi.instance_count = here.size()
		for i in here.size():
			multi.set_instance_transform(i, Transform3D(Basis(Vector3.UP, random.randf() * PI).scaled(Vector3.ONE * float(here[i][1])), here[i][0]))
			multi.set_instance_custom_data(i, Color(0.0, -0.3, 0.0, 1.0))
		var bed := MultiMeshInstance3D.new()
		bed.multimesh = multi
		bed.material_override = made
		bed.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(bed)

## Fallen leaves lying about: `places` as one MultiMesh of small curled cards in yellows and browns.
func _litter(places: Array[Vector3], seed_value: int) -> void:
	var tones: Array[Color] = [Color("d6a233"), Color("c4862f"), Color("a96d2f"), Color("85602f"), Color("d9bd5c"), Color("6f5330"), Color("9c9a3e")]
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_normal(Vector3.UP)
	var rim := [Vector3(-0.085, 0.004, 0), Vector3(-0.03, 0.022, 0.035), Vector3(0.05, 0.016, 0.028), Vector3(0.09, 0.03, 0), Vector3(0.05, 0.01, -0.03), Vector3(-0.03, 0.006, -0.035)]
	for k in range(1, 5):
		for p in [rim[0], rim[k + 1], rim[k]]:
			tool.add_vertex(p)
	var made := material("plain", Color.WHITE).duplicate() as StandardMaterial3D
	made.vertex_color_use_as_albedo = true
	made.vertex_color_is_srgb = true
	made.cull_mode = BaseMaterial3D.CULL_DISABLED
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = commit(tool)
	multi.instance_count = places.size()
	for i in places.size():
		multi.set_instance_transform(i, Transform3D(Basis(Vector3.UP, random.randf() * TAU).scaled(Vector3.ONE * random.randf_range(0.7, 1.25)), places[i]))
		multi.set_instance_color(i, tones[random.randi_range(0, tones.size() - 1)])
	var fallen := MultiMeshInstance3D.new()
	fallen.multimesh = multi
	fallen.material_override = made
	fallen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(fallen)

## A plant of long leaves rising from one foot and arching over (heliconias, birds of paradise, the
## spiky plants in urns): crossed upright cards with `count` blades drawn on them, `thick` px wide at
## their middle, `arch` how far they bend outwards. Lit like a low round volume.
func _blades(at: Vector3, width: float, height: float, seed_value: int, colors: Array[Color], count := 14, thick := 4, arch := 0.55) -> void:
	var leaves := _blade_material(width, height, seed_value, colors, count, thick, arch)
	leaves.set_shader_parameter("center", at + Vector3(0, height * 0.15, 0))
	var plant := _mesh(_cards(width, height, 0.0, 3), at, leaves, float(seed_value % 7) * 0.45)
	plant.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED

func _blade_material(width: float, height: float, seed_value: int, colors: Array[Color], count: int, thick: int, arch: float) -> ShaderMaterial:
	var wide := roundi(width * SPRITE_TEXELS)
	var tall := roundi(height * SPRITE_TEXELS)
	var image := Image.create(wide, tall, false, Image.FORMAT_RGBA8)
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	for i in count:
		# The outer leaves first and darker, the upright ones in front of them.
		var t := 1.0 - float(i) / count
		var lean := (1.0 if i % 2 == 0 else -1.0) * t * random.randf_range(0.65, 1.0)
		var foot := lean * wide * 0.07
		var reach := (tall - 2) * random.randf_range(0.72, 1.0) * (1.0 - 0.28 * absf(lean))
		var tone := clampi(roundi((1.0 - t) * 2.6 + random.randf() * 1.3), 0, 3)
		var steps := roundi(reach * 1.6)
		for step in steps:
			var s := float(step) / steps
			var x := wide / 2.0 + foot + lean * wide * 0.5 * (s * (1.0 - arch) + s * s * arch) * 0.94
			var y := tall - 1.0 - reach * (s - absf(lean) * arch * 0.75 * s * s * s)
			var half := thick * 0.5 * clampf(sin(PI * minf(0.18 + s * 0.86, 1.0)) * 1.15, 0.0, 1.0)
			for dx in range(-ceili(half), ceili(half) + 1):
				if absf(dx) > half + 0.3:
					continue
				# A lit edge, the midrib, a darker edge.
				var shade := colors[mini(tone + (1 if dx * signf(lean + 0.01) < 0.0 else 0), 4)]
				if dx == 0 and thick > 3:
					shade = shade.lightened(0.12)
				var p := Vector2i(roundi(x) + dx, roundi(y))
				if p.x >= 0 and p.x < wide and p.y >= 0 and p.y < tall:
					image.set_pixelv(p, shade)
	image.generate_mipmaps()
	return _foliage(image, seed_value, Vector3.ZERO)

# --- Grass -------------------------------------------------------------------------

## Grass tufts as one MultiMesh of crossed blade cards: a thick band along the
## lawn's kerbs all round the loop, tufts scattered over the chapel lawn and round
## the tree roots, moss where the patio meets the walls and the rail, and patchy
## grass in the corner garden.
func _grasses() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 7151
	var spots: Array[Vector4] = [] # x, y, z, scale
	# The lawn inside the loop: the road's outline pulled in past the far kerb.
	var inner := PackedVector2Array()
	var shrunk := Geometry2D.offset_polygon(Roads.points().slice(0, -1), -3.8)
	for shape in shrunk:
		if shape.size() > inner.size():
			inner = shape
	var lawn := func(x: float, z: float) -> bool:
		if not Geometry2D.is_point_in_polygon(Vector2(x, z), inner) or not ChapelGrounds.grassy(x, z):
			return false
		return not Sjh.on_parking(x, z) and not Formation.covers(x, z) and not Plots.occupied(x, z)
	var scatter := func(from: Vector2, to: Vector2, count: int, y: float, scale: float, test: Callable) -> void:
		for i in count:
			var x := random.randf_range(from.x, to.x)
			var z := random.randf_range(from.y, to.y)
			if test.call(x, z):
				spots.append(Vector4(x, y, z, scale * random.randf_range(0.7, 1.25)))
	var anywhere := func(_x: float, _z: float) -> bool: return true
	# The chapel lawn is kept and mown: its own even "lawn" floor over the loop, and only
	# a few small low clumps where a mower misses (along the kerbs, round the trunks).
	var cover := Geometry2D.triangulate_polygon(inner)
	var triangles := PackedVector2Array()
	for k in cover:
		triangles.append(inner[k])
	_ground(triangles, -0.195, material("lawn"))
	var road := Roads.points()
	var lefts := Roads.lefts()
	for i in range(0, road.size() - 1, 2):
		var at := road[i] + (road[i + 1] - road[i]) * random.randf() - lefts[i] * random.randf_range(3.9, 4.4)
		if lawn.call(at.x, at.y):
			spots.append(Vector4(at.x, -0.2, at.y, random.randf_range(0.4, 0.6)))
	scatter.call(Vector2(-55, 11), Vector2(37, 107), 520, -0.2, 0.5, lawn)
	for tree in trees:
		if Geometry2D.is_point_in_polygon(Vector2(tree.x, tree.z), inner):
			scatter.call(Vector2(tree.x, tree.z) - Vector2(0.6, 0.6), Vector2(tree.x, tree.z) + Vector2(0.6, 0.6), 4, -0.2, 0.5, lawn)
	_fallen_leaves(inner)
	for tree in [Vector2(25.5, 6.5), Vector2(27.4, 18.2)]:
		scatter.call(tree - Vector2(0.7, 0.7), tree + Vector2(0.7, 0.7), 9, -0.05, 0.75, anywhere)
	# The corner garden's patchy grass, none under the enclosure.
	scatter.call(Vector2(-62, 0.3), Vector2(-44.5, 21.5), 260, -0.05, 0.9,
		func(x: float, z: float) -> bool: return in_garden(x, z) and not (x > -61.8 and x < -55.4 and z < 4.2) and random.randf() < 0.7)
	# Lush grass on the Mary lawn, clear of her pedestal and the kerb.
	var mary_lawn := Sjh.lawn()
	scatter.call(Vector2(-61.0, 114.0), Vector2(Sjh.LAWN_EAST, Sjh.LAWN_SOUTH), 320, 0.08, 0.95,
		func(x: float, z: float) -> bool: return Vector2(x, z).distance_to(Sjh.MARY) > 0.8 			and Geometry2D.is_point_in_polygon(Vector2(x, z), mary_lawn))
	# Moss and short grass where the patio meets the walls, the rail and the sidewalk.
	scatter.call(Vector2(18.3, 0.35), Vector2(30.9, 0.75), 40, -0.05, 0.5, anywhere)
	scatter.call(Vector2(32.45, 0.8), Vector2(32.7, 24.5), 50, -0.05, 0.5,
		func(_x: float, z: float) -> bool: return z < 7.8 or z > 12.8)
	scatter.call(Vector2(26.7, 18.0), Vector2(26.95, 24.0), 16, -0.05, 0.5, anywhere)
	# Small spots (the carpet, moss) are lawn clumps; the rest mostly clumps, some wild
	# grass and some clover. One MultiMesh per kind ("Grass" is the clumps).
	var placed := {Tuft.CLUMP: [], Tuft.WILD: [], Tuft.CLOVER: []}
	for spot in spots:
		var roll := random.randf()
		var kind := Tuft.CLUMP if spot.w < 0.65 or roll < 0.6 else (Tuft.WILD if roll < 0.85 else Tuft.CLOVER)
		if Geometry2D.is_point_in_polygon(Vector2(spot.x, spot.z), inner):
			kind = Tuft.CLUMP # no wild grass or clover on the mown lawn
		var turn := Basis(Vector3.UP, random.randf() * PI).scaled(Vector3(spot.w, spot.w * random.randf_range(0.8, 1.2), spot.w))
		(placed[kind] as Array).append(Transform3D(turn, Vector3(spot.x, spot.y, spot.z)))
	for kind in placed:
		var card: Vector2 = TUFT_CARDS[kind]
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = _cards(card.x, card.y, 0.0, 2)
		multi.instance_count = (placed[kind] as Array).size()
		for i in multi.instance_count:
			multi.set_instance_transform(i, placed[kind][i])
		var tufts := MultiMeshInstance3D.new()
		tufts.name = ["Grass", "GrassWild", "GrassClover"][kind]
		tufts.multimesh = multi
		tufts.material_override = _grass_material(kind)
		tufts.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(tufts)

# --- Stair tower and canteen wing --------------------------------------------

## The blank stair tower at the corner of the L (world coordinates).
func _tower() -> void:
	var white := material("stucco", Color("fffef5"))
	box(Vector3(5.2, 23, 6.8), Vector3(33.9, 11.5, -3.2), white)
	box(Vector3(5.5, 0.25, 7), Vector3(33.9, 23.1, -3.2), white)
	for y in [5.8, 6.5, 12.0, 12.7]:
		box(Vector3(5.35, 0.12, 0.2), Vector3(33.9, y, 0.3), white)
	for y in range(4, 23, 3):
		box(Vector3(0.65, 1.7, 0.07), Vector3(31.72, y, 0.24), material("glass"))
	box(Vector3(1.1, 2.5, 0.08), Vector3(31.9, 1.25, 0.25), material("plain", Color("45494a")))

## The canteen wing in its own frame: x along the wing, +z out of the open hall.
func _canteen() -> void:
	var cream := material("stucco", Color("fff8e8"))
	var white := material("stucco", Color("fffef5"))
	var steel := material("plain", Color("414b50"))
	var stone := material("stone")

	box(Vector3(29, 12.4, 7.4), Vector3(51, 11.65, -3.4), cream)
	box(Vector3(29.4, 0.65, 7.6), Vector3(51, 18.05, -3.4), white)
	box(Vector3(29.4, 0.13, 0.18), Vector3(51, 18.35, 0.5), material("plain", Color("8c8e86")))
	for level in 4:
		var y := 6.5 + level * 3.05
		for bay in 6:
			var x := 38.95 + bay * 4.82
			window(x, y + 1.2, 0.35, 3.9, 1.4)
			box(Vector3(4.28, 0.65, 0.65), Vector3(x, y + 0.14, 0.48), white)
			if (level + bay) % 3 != 0:
				for line in 3:
					box(Vector3(3.8, 0.045, 0.03), Vector3(x, y + 1.15 + line * 0.18, 0.465), material("plain", Color("aaa79b")))
	for bay in 7:
		box(Vector3(0.23, 12.4, 0.28), Vector3(36.5 + bay * 4.83, 11.65, 0.4), white)

	box(Vector3(29.1, 0.3, 8.5), Vector3(51, 5.3, -2.7), white)
	_canteen_back_face()
	# The hall is open to the patio and, at the back, to the lane behind the wing.
	_canteen_back()
	box(Vector3(29, 0.2, 9.8), Vector3(51, 0.35, -2.4), material("tile", Color("b8b8b4"))) # grey tiles, as in the photo
	for i in CANTEEN_PIERS.size():
		var x := CANTEEN_PIERS[i]
		box(Vector3(0.65, 4.75, 0.65), Vector3(x, 2.825, 1.45), white)
		box(Vector3(0.68, 2.1, 0.68), Vector3(x, 1.5, 1.45), material("plain", Color("d1ad3d")) if i == 3 else stone)
		box(Vector3(0.83, 0.12, 0.83), Vector3(x, 5.15, 1.45), white)
	for step in 3:
		box(Vector3(4, (step + 1) * 0.15, 0.46), Vector3(51, (step + 1) * 0.075, 3.03 - step * 0.44), white)
	for span in [[36.5, 48.8], [53.2, 65.5]]:
		var left: float = span[0]
		var right: float = span[1]
		for y in [0.65, 1.05]:
			box(Vector3(right - left, 0.045, 0.045), Vector3((left + right) / 2.0, y, 2.68), steel)
		var post := left
		while post < right:
			box(Vector3(0.045, 1.05, 0.045), Vector3(post, 0.525, 2.68), steel)
			post += 1.3

	box(Vector3(30, 0.13, 3.2), Vector3(51, 5.12, 1.6), material("plain", Color("526e8a")))
	var seam := 36.0
	while seam <= 66.0:
		box(Vector3(0.025, 0.045, 3.2), Vector3(seam, 5.2, 1.6), material("plain", Color("8196a8")))
		seam += 0.7
	box(Vector3(30, 0.11, 0.1), Vector3(51, 4.92, 3.2), material("plain", Color("8c4843")))
	var truss := 36.5
	while truss < 65.0:
		rod(Vector3(truss, 4.8, 2.95), Vector3(truss + 1.2, 4.5, 2.95), 0.018, Color("424c52"))
		rod(Vector3(truss + 1.2, 4.5, 2.95), Vector3(truss + 2.4, 4.8, 2.95), 0.018, Color("424c52"))
		truss += 2.4
	_valance()
	panel("APS CANTEEN", Vector3(51, 4.8, 3.3), 3.5, 0.52, Color("fff4dc"), Color("526e75"))

	# The stalls (Mikko's layout): two islands of four back to back, and a row of four along
	# the end wall by the tip facing into the hall; the blue tables and benches between them.
	for stall in stalls():
		_stall(stall)
	for i in STALL_LIGHTS.size():
		_omni(Vector3(STALL_LIGHTS[i].x, 3.8, STALL_LIGHTS[i].y), Color("ffd79d"), 1.6, 7.5)
	for table in CANTEEN_TABLES:
		_canteen_table(table)

	for x in [37.6, 64.2]:
		pot(x, 2.1)
	# Rooftop tanks and air-conditioning units under some classroom windows.
	var tank := CylinderMesh.new()
	tank.top_radius = 0.9
	tank.bottom_radius = 0.9
	tank.height = 1.6
	tank.radial_segments = 12
	for x in [44.0, 58.0]:
		box(Vector3(2.2, 0.9, 2.2), Vector3(x, 18.8, -4.2), material("plain", Color("6f7470")))
		_mesh(tank, Vector3(x, 20.05, -4.2), material("plain", Color("3f5f8a")))
	var unit := material("plain", Color("e8e8e2"))
	var grille := material("plain", Color("3f4446"))
	for level in 4:
		for bay in 6:
			if posmod(level * 5 + bay * 3, 4) == 1:
				var x := 38.95 + bay * 4.82 + 1.2
				box(Vector3(0.78, 0.46, 0.42), Vector3(x, 6.5 + level * 3.05 - 0.4, 0.98), unit)
				box(Vector3(0.6, 0.3, 0.02), Vector3(x, 6.5 + level * 3.05 - 0.4, 1.2), grille)
	box(Vector3(0.25, 17.4, 7.2), Vector3(65.65, 9.1, -3.4), cream)
	for level in range(1, 5):
		var y := 4.0 + level * 3.0
		box(Vector3(1.2, 0.09, 2), Vector3(66.3, y, -1.2), steel)
		rod(Vector3(66.6, y, -2.1), Vector3(66.6, y + 3, -0.3), 0.035, Color("414b50"))
		rod(Vector3(66.6, y + 0.8, -2.1), Vector3(66.6, y + 3.8, -0.3), 0.025, Color("414b50"))

## The hall's open back, from the photos: ledgestone-clad pillars on the back edge, a low
## grey wall with a steel rail between them (open at the gaps, a step down outside each),
## the scalloped awning outside over the back, round downlights under the slab.
func _canteen_back() -> void:
	var stone := material("stone")
	var white := material("stucco", Color("efece4"))
	var wall := material("stucco", Color("d9d6cd"))
	var steel := Color("6b7175")
	for x in CANTEEN_PIERS:
		box(Vector3(0.7, 2.2, 0.7), Vector3(x, 1.55, BACK_EDGE), stone)
		box(Vector3(0.62, 2.6, 0.62), Vector3(x, 3.95, BACK_EDGE), white)
	var from := 41.5
	var runs: Array[Vector2] = []
	for gap in BACK_GAPS:
		runs.append(Vector2(from, gap.x))
		from = gap.y
	runs.append(Vector2(from, 65.5))
	for run in runs:
		box(Vector3(run.y - run.x, 1.0, 0.25), Vector3((run.x + run.y) / 2.0, 0.95, BACK_EDGE), wall)
		rod(Vector3(run.x, 1.75, BACK_EDGE), Vector3(run.y, 1.75, BACK_EDGE), 0.025, steel)
	for gap in BACK_GAPS:
		box(Vector3(gap.y - gap.x, 0.25, 0.45), Vector3((gap.x + gap.y) / 2.0, 0.08, BACK_EDGE - 0.25), material("tile", Color("b8b8b4")))
	# The scalloped awning: a maroon sheet on a steel frame along the back, its edge cut in
	# scallops (the "Back view of aps building canteen" photo).
	var sheet := material("plain", Color("8e3b35"))
	box(Vector3(29.0, 0.04, 1.6), Vector3(51.0, 4.75, BACK_EDGE - 0.85), sheet, 0.0, -0.12)
	var x := 36.7
	while x < 65.4:
		box(Vector3(0.36, 0.16, 0.03), Vector3(x, 4.58, BACK_EDGE - 1.65), sheet)
		x += 0.45
	var post := 36.8
	while post <= 65.3:
		rod(Vector3(post, 4.85, BACK_EDGE), Vector3(post, 4.62, BACK_EDGE - 1.6), 0.02, steel)
		post += 2.4
	# Round downlights under the slab over the hall.
	var lamp := glow(Color("f7f3e8"), 0.5, 2.0)
	for lx in [43.0, 48.5, 54.0, 59.5, 64.0]:
		for lz in [-5.8, -1.0]:
			box(Vector3(0.3, 0.03, 0.3), Vector3(lx, 5.13, lz), lamp)

## The wing's back on the lane, above the open hall (the "Back view of aps building canteen"
## photo): a white sunshade slab at every floor, rows of brown-framed windows over it with
## blinds drawn in some, aircons on the slabs, a drainpipe; under the roof's overhang, its
## brackets and the top row's aircons.
func _canteen_back_face() -> void:
	var white := material("stucco", Color("fbf9f0"))
	var back := -7.12
	var out := Vector3(0, 0, -1)
	var random := RandomNumberGenerator.new()
	random.seed = 1544
	for level in 4:
		var y := 6.5 + level * 3.05
		box(Vector3(29.4, 0.18, 0.9), Vector3(51, y - 0.2, back - 0.45), white)
		for bay in 6:
			var x := 38.95 + bay * 4.82
			for half in [-1.0, 1.0]:
				var at := Vector3(x + half * 1.05, y + 1.2, back)
				framed_window(at, 1.95, 1.4, out, random.randf() < 0.3, 2, Color("3d3631"))
				if random.randf() < 0.45:
					box(Vector3(1.85, 1.0, 0.02), at + Vector3(0, 0.18, -0.03), material("plain", Color("7d5b3d")))
			if random.randf() < 0.5:
				box(Vector3(0.75, 0.45, 0.5), Vector3(x + random.randf_range(-1.6, 1.6), y + 0.04, back - 0.55), material("plain", Color("dedfdb")))
	# The roof's overhang on its brackets, the top row's aircons under it.
	box(Vector3(29.4, 0.25, 1.4), Vector3(51, 17.7, back - 0.7), white)
	for bay in 7:
		box(Vector3(0.2, 0.6, 1.2), Vector3(36.5 + bay * 4.83, 17.3, back - 0.6), white)
	for bay in 6:
		box(Vector3(0.75, 0.45, 0.5), Vector3(38.95 + bay * 4.82, 17.25, back - 0.3), material("plain", Color("dedfdb")))
	rod(Vector3(64.6, 5.4, back - 0.25), Vector3(64.6, 17.6, back - 0.25), 0.06, Color("e2e2dc"))

## One stall in the canteen's frame: [centre, facing (unit, x/z), size (across, deep), sign
## name or "", sign colour, ink]. Built square, its counter on the facing side, then turned:
## a cream body, the counter with its red top, the glass guard and trays, the sign above.
func _stall(stall: Array) -> void:
	var at: Vector2 = stall[0]
	var facing: Vector2 = stall[1]
	var size: Vector2 = stall[2]
	var turn := atan2(facing.x, facing.y)
	var place := func(u: float, v: float) -> Vector2:
		return at + Vector2(u, v).rotated(-turn) # u across, v out towards the counter's front
	var piece := func(dims: Vector3, u: float, y: float, v: float, made: Material) -> void:
		var p: Vector2 = place.call(u, v)
		box(dims, Vector3(p.x, y, p.y), made, turn)
	var deep := size.y
	piece.call(Vector3(size.x, 2.6, deep - 0.7), 0.0, 0.45 + 1.3, -0.35, material("stucco", Color("f5e5c5")))
	piece.call(Vector3(size.x, 1.05, 0.6), 0.0, 0.975, deep / 2.0 - 0.3, material("stucco", Color("efdcb8")))
	piece.call(Vector3(size.x + 0.08, 0.08, 0.68), 0.0, 1.5, deep / 2.0 - 0.3, material("plain", Color("b95442")))
	piece.call(Vector3(size.x - 0.2, 0.45, 0.06), 0.0, 1.78, deep / 2.0 - 0.45, material("glass", Color("d7eee5")))
	var trays: Array[Color] = [Color("b57738"), Color("d8b55e"), Color("984c35")]
	for tray in 3:
		piece.call(Vector3(0.45, 0.08, 0.32), (tray - 1) * 0.6, 2.04, deep / 2.0 - 0.3, material("plain", trays[tray]))
	piece.call(Vector3(size.x, 0.6, 0.06), 0.0, 3.25, deep / 2.0 - 0.67, material("plain", Color(stall[4])))
	if stall[3] == "HAU COOP":
		var snacks: Array[Color] = [Color("e8c22c"), Color("d2362c"), Color("2f7fd0"), Color("f08a2a"), Color("6aae3a")]
		for k in 10:
			piece.call(Vector3(0.18, 0.22, 0.12), -size.x / 2.0 + 0.2 + k * 0.21, 2.45 + (k % 2) * 0.24, deep / 2.0 - 0.5, material("plain", snacks[k % snacks.size()]))
	if stall[3] != "":
		var p: Vector2 = place.call(0.0, deep / 2.0 - 0.63)
		var label: Label3D = panel(stall[3], Vector3(p.x, 3.25, p.y), size.x - 0.2, 0.55, Color(stall[5]))
		label.rotation.y = turn
	for side in [-1.0, 1.0]:
		piece.call(Vector3(0.04, 1.2, 0.04), side * (size.x / 2.0 - 0.05), 2.55, deep / 2.0 - 0.1, material("plain", Color("414b50")))

## A blue fibreglass canteen table with its two benches on a black steel frame (the photo):
## at (x, z) in the canteen's frame, the table along x.
func _canteen_table(at: Vector2) -> void:
	var blue := material("plain", Color("d3437a") if posmod(roundi(at.x), 3) == 0 else Color("2f6fd1")) # some pink, as in the photos
	var frame := material("plain", Color("1f2224"))
	box(Vector3(1.7, 0.06, 0.8), Vector3(at.x, 1.2, at.y), blue)
	for side in [-1.0, 1.0]:
		box(Vector3(1.7, 0.06, 0.34), Vector3(at.x, 0.88, at.y + side * 0.7), blue)
		for end in [-0.65, 0.65]:
			box(Vector3(0.05, 0.43, 0.05), Vector3(at.x + end, 0.66, at.y + side * 0.7), frame)
			box(Vector3(0.05, 0.72, 0.05), Vector3(at.x + end * 0.45, 0.81, at.y + side * 0.28), frame, 0.0, side * 0.45)
	for end in [-0.65, 0.65]:
		box(Vector3(0.05, 0.05, 1.45), Vector3(at.x + end, 0.6, at.y), frame)

func _valance() -> void:
	var image := Image.create(256, 16, false, Image.FORMAT_RGBA8)
	var cloth := Color("ded8c8")
	_rect(image, 0, 0, 256, 4, cloth)
	for cx in range(4, 256, 8):
		for py in range(3, 8):
			for px in range(cx - 4, cx + 4):
				if Vector2(px + 0.5 - cx, py + 0.5 - 3.0).length() <= 4.0:
					image.set_pixel(clampi(px, 0, 255), py, cloth)
	image.generate_mipmaps()
	var made := StandardMaterial3D.new()
	made.albedo_texture = ImageTexture.create_from_image(image)
	made.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	made.alpha_scissor_threshold = 0.4
	made.cull_mode = BaseMaterial3D.CULL_DISABLED
	made.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT
	made.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	made.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	var quad := QuadMesh.new()
	quad.size = Vector2(30, 0.4)
	_mesh(quad, Vector3(51, 4.72, 3.24), made).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED

## A patio set as in the photos: a maroon octagonal umbrella with a top vent, a round
## wooden table on a steel pedestal, and four armchairs around it.
func _umbrella(x: float, z: float, color: Color) -> void:
	var steel := Color("2f3133")
	var canvas := material("plain", color).duplicate() as StandardMaterial3D
	canvas.cull_mode = BaseMaterial3D.CULL_DISABLED
	for part in [[1.6, 0.0, 0.5, 2.62], [0.32, 0.0, 0.16, 3.0]]:
		var cone := CylinderMesh.new()
		cone.bottom_radius = part[0]
		cone.top_radius = part[1]
		cone.height = part[2]
		cone.radial_segments = 8
		cone.rings = 1
		cone.cap_bottom = false
		_mesh(cone, Vector3(x, part[3], z), canvas, PI / 8.0).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	rod(Vector3(x, 0.05, z), Vector3(x, 3.0, z), 0.03, Color("4d4740"))
	var top := CylinderMesh.new()
	top.top_radius = 0.56
	top.bottom_radius = 0.56
	top.height = 0.05
	top.radial_segments = 16
	_mesh(top, Vector3(x, 0.74, z), material("wood", Color("c98a5c")))
	box(Vector3(0.07, 0.7, 0.07), Vector3(x, 0.36, z), material("plain", steel))
	for i in 4:
		var a := TAU * i / 4.0 + PI / 4.0
		rod(Vector3(x, 0.05, z), Vector3(x + cos(a) * 0.36, 0.01, z + sin(a) * 0.36), 0.02, steel)
	var turn := posmod(roundi(x * 3.0 + z * 5.0), 7) * 0.12
	for i in 4:
		var a := TAU * i / 4.0 + turn
		_chair(Vector3(x + cos(a) * 0.86, 0, z + sin(a) * 0.86), a + PI)

## A patio armchair: black steel frame, orange wooden slat seat and back. It faces
## `facing` (radians in the ground plane; the back is on the opposite side).
func _chair(at: Vector3, facing: float) -> void:
	var steel := material("plain", Color("2f3133"))
	var wood := material("wood", Color("e39a5a"))
	var forward := Vector3(cos(facing), 0, sin(facing))
	var side := Vector3(-forward.z, 0, forward.x)
	var turn := -facing
	for f in [-0.19, 0.19]:
		for s in [-0.21, 0.21]:
			box(Vector3(0.035, 0.45, 0.035), at + forward * f + side * s + Vector3(0, 0.225, 0), steel, turn)
	for slat in 3:
		box(Vector3(0.12, 0.035, 0.44), at + forward * (-0.14 + slat * 0.14) + Vector3(0, 0.46, 0), wood, turn)
	for row in 2:
		box(Vector3(0.035, 0.12, 0.44), at - forward * 0.22 + Vector3(0, 0.66 + row * 0.16, 0), wood, turn)
	for s in [-0.24, 0.24]:
		box(Vector3(0.42, 0.03, 0.04), at + side * s + Vector3(0, 0.66, 0), steel, turn)
		box(Vector3(0.035, 0.48, 0.035), at - forward * 0.22 + side * s + Vector3(0, 0.69, 0), steel, turn)

# --- Small street and roof details (new in the Godot port) -------------------

func _details() -> void:
	# Centre dashes and edge lines follow the road all round the loop.
	var paint := material("plain", Color("d9d4c2"))
	_along_road(0.0, 0.14, 0.012, -0.182, paint, 2.2)
	_along_road(2.95, 0.1, 0.012, -0.182, paint)
	_along_road(-3.1, 0.1, 0.012, -0.182, paint)
	var grate := material("plain", Color("3f4446"))
	for x in [-26.0, -14.0, 2.0]:
		box(Vector3(0.9, 0.014, 0.32), Vector3(x, -0.183, 4.4), grate)
		for bar in 5:
			box(Vector3(0.03, 0.016, 0.3), Vector3(x - 0.36 + bar * 0.18, -0.18, 4.4), material("plain", Color("6b7174")))
	# Rooftop equipment so the skyline reads at the wide framings.
	for x in [-54.0, -41.0, -30.0, -21.0, -12.0, -4.0, 6.0]:
		box(Vector3(1.1, 0.6, 0.8), Vector3(x, 13.9, -2.4), material("plain", Color("c5c8c2")))
		box(Vector3(0.9, 0.04, 0.6), Vector3(x, 14.21, -2.4), material("plain", Color("5f6466")))
	box(Vector3(1.6, 1.1, 1.6), Vector3(27.5, 22.05, -2.6), material("stucco", Color("e4e2d8")))
