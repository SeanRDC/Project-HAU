extends RefCounted
## The Epiphany of Angels (from the photos in assets/epiphany of angels/, 20261019_153043 to
## 153100, and in assets/images/other references/: "epiphany begin, facing the campus",
## "epiphany end going to gate", "shot where the epiphany of angels walkway ends" and the
## aerial diagram): the road in from the Sto. Rosario Gate on the street (west) to the road by
## Rotonda 2 (east), between two rows of four stone angels on their pedestals.
##
## Across it, from the middle out: the road of dark octagon pavers with a band of white diamonds
## along each side and the university's seal near the gate; a raised walk of pale slabs each side
## behind a sloped kerb; the lawns with the angels, stone benches between them and lamps behind.
## North of it the garden and the covered walk (the "covered shed") with its tiled pavilion at the
## east end; south of it a lawn under big trees (the fallen trunk, the Memorare stone), a path and
## the Main Gate covered walk along the fence on Holy Angel Avenue. At the east end the road
## between the Epiphany and Rotonda 2, the hatched crossing, the black swing gate into the covered
## walk, the Guardian Angel car gate at the fence, and four steps down to it from the side gate
## colonnade's west pavilion.
##
## Square to the grid like SFJ's surveyed outline; the road's axis is z AXIS.

const SideGate := preload("res://areas/side_gate.gd")

## The road's axis, its ends (the Sto. Rosario fence, the road by Rotonda 2) and half width (the
## pavers and the diamond bands), the curb walks' and the lawns' outer edges (from the axis).
const AXIS := 86.0
const WEST := -261.0
const EAST := -213.5
const ROAD_HALF := 3.5
const PAVERS_HALF := 2.5
const CURB_OUT := 5.7
const LAWN_OUT := 9.0
## The curb walks end this far short of EAST, two steps down to the road by Rotonda 2.
const CURB_EAST := -214.3
## Levels: the road (the drives' level), the curb walks, the lawns' surface, the path and the
## covered walks' floors.
const ROAD_Y := -0.19
const CURB_Y := 0.07
const LAWN_Y := 0.0
const PATH_Y := -0.07
const COVER_Y := 0.05

## The road by Rotonda 2: from EAST to its east kerb, from its north end to the fence.
const NS_EAST := -207.0
const NS_NORTH := 74.5
## The fence on Holy Angel Avenue west of the car gate (z), and the car gate's west pier; its east
## pier is the side gate fence's west end (SideGate.FENCE_A).
const FENCE_Z := 104.0
const CAR_WEST := Vector2(-213.5, 104.0)

## The south: the garden under the trees, the path along the covered walk, the Main Gate covered
## walk (its inner row of pillars at SOUTH_ROW, the fence's piers carry the other side).
const SOUTH_GARDEN := 95.0
const PATH_N := 97.4
const SOUTH_WALK := Vector2(100.0, 103.5)
const SOUTH_ROW := 100.3
## The covered walk's outer row (just inside the fence), its ceiling, its bays, the pavilion at its
## west end (its length along x), the roof's fade group.
const SOUTH_OUTER := 103.55
const SOUTH_CEILING := COVER_Y + 2.85
const SOUTH_BAY := 3.6
const PAVILION_W := 4.2
const SOUTH_ROOF := "EpiphanySouthRoof"
## The fence on the avenue behind it, which hides with the roof: the camera looks through it there.
const SOUTH_FENCE := "EpiphanySouthFence"
## The swing gate's pier corner (its hinge) and how far its leaf stands open (radians from the road
## line, towards the road's north); the hatched crossing (z) on the road by Rotonda 2.
const SWING_HINGE := Vector2(EAST - 0.05, SOUTH_ROW - 0.6)
const SWING_OPEN := 0.35
const CROSSING := Vector2(99.6, 102.6)
## The north: the garden, the covered walk (its rows), and the pavilion at its east end; the path
## from the curb walk's east end across the lawn to the pavilion.
const NORTH_GARDEN := 71.6
const NORTH_WALK := Vector2(66.5, 71.0)
const NORTH_WEST := -259.0
const PAVILION := Rect2(-219.2, 65.8, 4.6, 5.9)
const NORTH_PATH := Rect2(-217.3, 71.0, 1.8, 9.6)
const NORTH_PATH_Y := 0.15
## The north covered walk's ceiling and bays, the pavilion's ceiling, the roofs' fade group.
const NORTH_CEILING := COVER_Y + 2.7
const NORTH_BAY := 3.4
const PAVILION_CEILING := COVER_Y + 3.0
const NORTH_ROOF := "EpiphanyNorthRoof"
## The north garden's plants and trees, which stand between the camera and the north covered walk:
## they hide with its roof (sliced by the cut, their leaves would hang in the air).
const NORTH_GREEN := "EpiphanyNorthGreen"
## The trees (x, z, height): big shade trees in the south garden, smaller ones in the north
## garden; the fallen trunk, the Memorare stone, the birdbath, the galvanised box over the gutter.
const SOUTH_TREES: Array[Vector3] = [Vector3(-253.5, 96.3, 9.5), Vector3(-243.0, 96.0, 11.0), Vector3(-231.5, 96.4, 10.0),
	Vector3(-222.0, 96.1, 11.5), Vector3(-215.0, 96.3, 10.5)]
const NORTH_TREES: Array[Vector3] = [Vector3(-249.5, 74.3, 8.0), Vector3(-238.0, 74.6, 9.0), Vector3(-227.5, 74.2, 8.5), Vector3(-220.5, 74.8, 9.0)]
const TRUNK := Vector2(-226.5, 96.2)
const MEMORARE := Vector2(-218.4, 95.9)
const BIRDBATH := Vector2(-235.8, 96.0)
const BOX := Vector2(EAST - 0.52, 95.0)

## The steps from the side gate colonnade's west pavilion down to the road (in the fence's frame:
## lx from the colonnade's walk end to the strip's west end, lz between its pillars' rows).
const STEPS_LX := Vector2(-17.2, -19.6)
const STEPS_LZ := Vector2(1.2, 3.0)
const RISERS := 4
## The seal in the road (its middle) and radius.
const SEAL := Vector2(-251.5, AXIS)
const SEAL_R := 2.25
## The angels: four a side along the lawns (x), PEDESTAL_OUT from the axis, each facing the road.
## Sculpted in Blender (tools/blender/epiphany_angels.py, which says where each pose comes from), one
## mesh each in ANGELS_MODEL: the north row N1..N4 and the south row S1..S4, from the gate (west)
## inwards. The plaques could not be read in the photos, so they are not named.
const ANGELS_X: Array[float] = [-254.5, -244.0, -233.5, -223.0]
const ANGELS_MODEL := "res://models/epiphany_angels.glb"
const ANGELS: Array[String] = ["N1", "N2", "N3", "N4", "S1", "S2", "S3", "S4"]
const PEDESTAL_OUT := 7.35
const PEDESTAL_TOP := 1.95
## The stone benches on the lawns along the walks (x), BENCH_OUT from the axis; the lamps behind.
const BENCHES_X: Array[float] = [-258.4, -249.25, -238.75, -228.25, -218.4]
const BENCH_OUT := 6.35
const LAMPS_X: Array[float] = [-249.25, -238.75, -228.25]
const LAMP_OUT := 8.45
## The yellow and black post on the north walk by the gate.
const POST := Vector2(-259.6, AXIS - 4.95)

const BUILT_NAME := "Epiphany"
const GATE_NAME := "StoRosarioGate"

## The Sto. Rosario Gate ("epiphany end going to gate"): the main piers either side of the road, the
## second and third piers with the pedestrian gate between them (z from the axis), the fence along the street
## from the north covered walk's end to the corner on Holy Angel Avenue and its piers' spacing,
## the flags beside the gate (z from the axis), the dark LED board on the south lawn.
const MAIN_PIER := 3.95
const SIDE_PIER := 6.05
const OUTER_PIER := 7.6
const STREET_NORTH := 62.5
const FENCE_STEP := 3.0
const FLAGS: Array[float] = [-9.2, -12.2, 9.2, 12.2]
const BOARD := Vector2(-258.2, 96.9)

# --- Where the student walks ------------------------------------------------------------------

static func on_road(x: float, z: float) -> bool:
	return x >= WEST + 0.4 and x <= EAST and absf(z - AXIS) <= ROAD_HALF

static func on_curb(x: float, z: float) -> bool:
	var d := absf(z - AXIS)
	return x >= WEST + 0.4 and x <= EAST and d > ROAD_HALF and d <= CURB_OUT - 0.05

## The fence line at x: z of the fence west of the car gate, or of the car gate's line.
static func fence_at(x: float) -> float:
	if x <= CAR_WEST.x:
		return FENCE_Z
	var t := clampf((x - CAR_WEST.x) / (SideGate.FENCE_A.x - CAR_WEST.x), 0.0, 1.0)
	return lerpf(CAR_WEST.y, SideGate.FENCE_A.y, t)

static func on_ns_road(x: float, z: float) -> bool:
	return x > EAST - 0.01 and x <= NS_EAST and z >= NS_NORTH and z <= fence_at(x) - 0.35

static func steps_local(x: float, z: float) -> Vector2:
	return SideGate.fence_local(x, z)

## The steps from the colonnade's west pavilion, and the landing at their foot out to the road.
static func on_steps(x: float, z: float) -> bool:
	var p := steps_local(x, z)
	return p.y >= STEPS_LZ.x and p.y <= STEPS_LZ.y and p.x <= STEPS_LX.x and p.x >= STEPS_LX.y - 2.2

static func on_path(x: float, z: float) -> bool:
	return x >= WEST + 0.4 and x <= EAST and z >= PATH_N and z < SOUTH_WALK.x

static func in_south_walk(x: float, z: float) -> bool:
	return x >= WEST + 0.4 and x <= EAST and z >= SOUTH_WALK.x and z <= SOUTH_WALK.y

static func in_north_walk(x: float, z: float) -> bool:
	var walk := x >= NORTH_WEST and x <= PAVILION.position.x and z >= NORTH_WALK.x and z <= NORTH_WALK.y
	return walk or PAVILION.grow(-0.3).has_point(Vector2(x, z))

static func on_north_path(x: float, z: float) -> bool:
	return NORTH_PATH.has_point(Vector2(x, z))

static func walkable(x: float, z: float) -> bool:
	return on_road(x, z) or on_curb(x, z) or on_ns_road(x, z) or on_steps(x, z) or on_path(x, z) \
		or in_south_walk(x, z) or in_north_walk(x, z) or on_north_path(x, z)

static func blocked(x: float, z: float) -> bool:
	if not walkable(x, z):
		return false
	if Vector2(x, z).distance_to(POST) < 0.3:
		return true
	# The swing gate's pier and its open leaf.
	if x > SWING_HINGE.x - 0.75 and x < SWING_HINGE.x + 0.2 and z > SWING_HINGE.y - 0.2 and z < SWING_HINGE.y + 0.75:
		return true
	var a := SWING_HINGE + Vector2(0.12, -0.05)
	var b := a + Vector2(cos(SWING_OPEN), -sin(SWING_OPEN)) * 2.7
	if Geometry2D.get_closest_point_to_segment(Vector2(x, z), a, b).distance_to(Vector2(x, z)) < 0.2:
		return true
	if in_north_walk(x, z):
		for px in _north_pillars():
			if absf(x - px) < 0.4 and (absf(z - NORTH_WALK.x) < 0.4 or absf(z - NORTH_WALK.y) < 0.4):
				return true
		for corner in [PAVILION.position, Vector2(PAVILION.end.x, PAVILION.position.y), PAVILION.end, Vector2(PAVILION.position.x, PAVILION.end.y)]:
			var c: Vector2 = corner + (PAVILION.get_center() - corner).normalized() * 0.42
			if absf(x - c.x) < 0.45 and absf(z - c.y) < 0.45:
				return true
	if in_south_walk(x, z):
		var bays := _south_pillars()
		for i in bays.size():
			if absf(x - bays[i]) < 0.42 and (absf(z - SOUTH_ROW) < 0.42 or absf(z - SOUTH_OUTER) < 0.42):
				return true
			if i < bays.size() - 1 and i % 2 == 0:
				var mid: float = (bays[i] + bays[i + 1]) / 2.0
				if mid < EAST - 2.0 and absf(x - mid) < 1.05 and z > SOUTH_OUTER - 0.75:
					return true
	return false

static func floor_height(x: float, z: float) -> float:
	if not walkable(x, z):
		return NAN
	if on_steps(x, z):
		var p := steps_local(x, z)
		if p.x < STEPS_LX.y:
			return ROAD_Y
		var k := floori((STEPS_LX.x - p.x) / (STEPS_LX.x - STEPS_LX.y) * RISERS)
		return SideGate.GATE_Y - (SideGate.GATE_Y - ROAD_Y) * (mini(k, RISERS - 1) + 1) / RISERS
	if on_road(x, z) or on_ns_road(x, z):
		return ROAD_Y
	if on_curb(x, z):
		if x > CURB_EAST:
			return (CURB_Y + ROAD_Y) / 2.0 # the step down at the walk's east end
		return CURB_Y
	if on_path(x, z):
		return PATH_Y
	if on_north_path(x, z) and not in_north_walk(x, z):
		return NORTH_PATH_Y
	return COVER_Y

# --- The camera ---------------------------------------------------------------------------------
#
# Along the Epiphany the camera faces north, as on the APS front: the north row of angels, the
# garden and the covered walk stand behind the student. Everything nearer the camera than a line
# across the ground (cut_z) is cut away, so the south row, the trees and the fence never stand in
# front of the student: just past the south curb walk while the student is on the road, at the
# fence while they are on the path, the covered walk or the crossing, just ahead of them while they
# are on the north path or under the north covered walk. Near the street end it turns west to face
# the Sto. Rosario Gate down the road between the angels (west_for), as in the gate's photos.

## The cut lines (z): past the south curb walk, just inside the fence, past the north garden's edge.
const ROAD_CUT := AXIS + CURB_OUT + 0.25
const FENCE_CUT := FENCE_Z - 0.7
const NORTH_CUT := NORTH_GARDEN + 1.9
## The bare ground past the north covered walk (z) and past the gate (x) goes into the haze between
## these two lines and ends at the second (aps.gd). Move them out when St. Martha Hall is built.
const HAZE_NORTH: Array[float] = [65.5, 55.0]
const HAZE_WEST: Array[float] = [WEST - 1.5, WEST - 15.0]

## Facing the gate: from GATE_VIEW.x west of it all the way, easing in from GATE_VIEW.y.
const GATE_VIEW := Vector2(-250.0, -246.0)

## 0..1: how far the Epiphany's north view and its cut apply (its grounds, the road by Rotonda 2,
## the crossing; easing out over the steps up to the side gate's colonnade).
static func view_for(x: float, z: float) -> float:
	var inside := (1.0 - smoothstep(NS_EAST + 0.2, NS_EAST + 1.4, x)) * smoothstep(WEST - 1.0, WEST, x) \
		* smoothstep(NORTH_WALK.x - 2.0, NORTH_WALK.x - 1.0, z) * (1.0 - smoothstep(FENCE_Z, FENCE_Z + 1.0, z))
	return maxf(inside, 1.0 if on_steps(x, z) and steps_local(x, z).x < STEPS_LX.y + 0.4 else 0.0)

## 0..1: how far the camera turns to face the Sto. Rosario Gate (on the road and the curb walks
## near the street end).
static func west_for(x: float, z: float) -> float:
	return (1.0 - smoothstep(GATE_VIEW.x, GATE_VIEW.y, x)) * (1.0 - smoothstep(CURB_OUT - 0.2, CURB_OUT + 0.6, absf(z - AXIS))) \
		* smoothstep(WEST - 1.0, WEST, x)

## The line across the ground (z) nearer than which everything is cut away, facing north.
static func cut_z(x: float, z: float) -> float:
	var road := ROAD_CUT
	if x <= EAST - 0.2 and z < AXIS - CURB_OUT + 0.5:
		# The north path and the covered walk: just ahead of the student, never short of the garden.
		road = lerpf(maxf(NORTH_CUT, z + 0.6), ROAD_CUT, smoothstep(AXIS - CURB_OUT - 0.5, AXIS - CURB_OUT + 0.5, z))
	var south := smoothstep(ROAD_CUT - 0.3, ROAD_CUT + 0.7, z)
	return maxf(lerpf(road, FENCE_CUT, south), z + 0.45)

## Whether a roof's fade group hides: the south covered walk's while the student is under it or on
## the path beside it, the north's (and the garden's plants in front of it) while under it.
static func roof_hidden(group: String, x: float, z: float) -> bool:
	if group == SOUTH_ROOF or group == SOUTH_FENCE:
		return in_south_walk(x, z) or on_path(x, z) or (x > EAST and x < EAST + 1.2 and z > SOUTH_WALK.x and z < FENCE_Z)
	return in_north_walk(x, z)

# --- Building ---------------------------------------------------------------------------------

var w: RefCounted

func build(world_builder: RefCounted) -> void:
	w = world_builder
	w._flush()
	var saved: Node3D = w.root
	var grounds := Node3D.new()
	grounds.name = BUILT_NAME
	saved.add_child(grounds)
	w.root = grounds
	_ground()
	_road()
	_diamonds()
	_seal()
	_curb_walks()
	_lawns()
	w._flush()
	_angels()
	_benches()
	_lamps()
	_urns()
	_post()
	w._flush()
	var gate := Node3D.new()
	gate.name = GATE_NAME
	grounds.add_child(gate)
	w.root = gate
	_sto_rosario()
	_street_fence()
	_flags()
	_board()
	w._flush()
	w.root = grounds
	_path()
	_south_walk()
	_grouped(SOUTH_FENCE, _avenue_fence)
	_car_gate()
	_swing_gate()
	_crossing()
	_steps()
	_north_walk()
	_north_garden()
	_grouped(NORTH_GREEN, _north_green)
	_trees()
	_fallen_trunk()
	_memorare()
	_lawn_things()
	w._flush()
	w.root = saved

## Builds with everything under one named node (a fade group).
func _grouped(name: String, make: Callable) -> void:
	w._flush()
	var saved: Node3D = w.root
	var group := Node3D.new()
	group.name = name
	saved.add_child(group)
	w.root = group
	make.call()
	w._flush()
	w.root = saved

## An axis-aligned box from x0..x1, y0..y1, z0..z1.
func _block(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, made: Material) -> void:
	w.box(Vector3(absf(x1 - x0), absf(y1 - y0), absf(z1 - z0)), Vector3((x0 + x1) / 2.0, (y0 + y1) / 2.0, (z0 + z1) / 2.0), made)

func _cylinder(radius: float, height: float, at: Vector3, made: Material, segments := 16, top := -1.0) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius if top < 0.0 else top
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = segments
	mesh.rings = 1
	return w._mesh(mesh, at, made)

## A flat rectangle of ground from x0..x1, z0..z1 at y.
func _rect(x0: float, x1: float, z0: float, z1: float, y: float, made: Material) -> void:
	w._ground(PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z0), Vector2(x1, z1), Vector2(x0, z1)]), y, made)

## The grass under it all, from the north covered walk to the fence, so nothing shows the plots'
## old pads.
func _ground() -> void:
	_rect(WEST, EAST, 64.5, FENCE_Z, ROAD_Y - 0.03, w.material("lawn", Color("dcebb4")))

## The road ("epiphany end going to gate"): dark octagon pavers down the middle between thin concrete
## strips, a smooth dark band each side out to the kerb; and the road by Rotonda 2, worn brushed
## concrete with its joints, cracks and patches (153054, 153055, 153057), out to the fence.
func _road() -> void:
	_block(WEST, EAST, ROAD_Y - 0.3, ROAD_Y, AXIS - PAVERS_HALF, AXIS + PAVERS_HALF, w.worn("octagon_grey"))
	var band: Material = w.worn("road", Color("7b7a78"))
	var strip: Material = w.worn("broomed", Color("b9b5ac"))
	for side in [-1.0, 1.0]:
		var z0: float = AXIS + side * PAVERS_HALF
		var z1: float = AXIS + side * ROAD_HALF
		_block(WEST, EAST, ROAD_Y - 0.3, ROAD_Y + 0.002, minf(z0, z1), maxf(z0, z1), band)
		_block(WEST, EAST, ROAD_Y, ROAD_Y + 0.006, z0 - 0.07, z0 + 0.07, strip)
	var concrete: Material = w.worn("broomed")
	var joint: Material = w.material("plain", Color("5f5b54"))
	_block(EAST, NS_EAST, ROAD_Y - 0.3, ROAD_Y, NS_NORTH, FENCE_Z, concrete)
	var z := NS_NORTH + 3.4
	while z < FENCE_Z - 1.0:
		_block(EAST, NS_EAST, ROAD_Y, ROAD_Y + 0.004, z - 0.015, z + 0.015, joint)
		z += 4.6
	_block((EAST + NS_EAST) / 2.0 - 0.025, (EAST + NS_EAST) / 2.0 + 0.025, ROAD_Y, ROAD_Y + 0.004, NS_NORTH, FENCE_Z - 0.6, joint)
	# The east kerb, open where Rotonda 2's apron joins the road.
	_block(NS_EAST, NS_EAST + 0.2, ROAD_Y - 0.2, 0.0, NS_NORTH, 76.0, w.material("concrete", Color("e6dfd0")))
	_block(NS_EAST, NS_EAST + 0.2, ROAD_Y - 0.2, 0.0, 92.6, 98.6, w.material("concrete", Color("e6dfd0")))
	# Cracks wandering across the slabs, and two square patches of newer concrete.
	for crack in [[Vector2(-213.1, 90.6), 0.6, 9, 7601], [Vector2(-209.6, 95.4), 2.3, 8, 7602], [Vector2(-212.4, 83.0), -0.5, 7, 7603],
			[Vector2(-208.2, 80.2), 2.0, 8, 7604], [Vector2(-212.8, 97.2), 0.2, 6, 7605]]:
		_crack(crack[0], crack[1], crack[2], crack[3])
	for patch in [Rect2(-210.1, 87.9, 0.5, 0.42), Rect2(-211.9, 93.1, 0.36, 0.36)]:
		_block(patch.position.x, patch.end.x, ROAD_Y, ROAD_Y + 0.005, patch.position.y, patch.end.y, w.material("broomed", Color("d8d4ca")))

## A hairline crack over the road from `at` heading `way` (radians from east towards south), turning
## a little at each of its steps.
func _crack(at: Vector2, way: float, steps: int, seed_value: int) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var dark: Material = w.material("plain", Color("5a564f"))
	for k in steps:
		way += random.randf_range(-0.7, 0.7)
		var length := random.randf_range(0.22, 0.5)
		var to := at + Vector2(cos(way), sin(way)) * length
		if to.x < EAST + 0.05 or to.x > NS_EAST - 0.05:
			return
		w.box(Vector3(length + 0.02, 0.004, 0.022 if k % 3 else 0.034), Vector3((at.x + to.x) / 2.0, ROAD_Y + 0.003, (at.y + to.y) / 2.0), dark, -way)
		at = to

## The white diamonds: along both side bands in pairs ("epiphany begin, facing the campus"), and tip to
## tip on a pale strip across each end of the road (153055, 153057, and the strip inside the gate).
func _diamonds() -> void:
	var white: Material = w.worn("washed", Color("fffdf6"))
	var pale: Material = w.worn("broomed", Color("d9d5cb"))
	for side in [-1.0, 1.0]:
		var z: float = AXIS + side * (PAVERS_HALF + ROAD_HALF) / 2.0
		var x := WEST + 3.4
		while x < EAST - 3.0:
			for dx in [0.0, 1.55]:
				w.box(Vector3(0.52, 0.01, 0.52), Vector3(x + dx, ROAD_Y + 0.006, z), white, PI / 4.0)
			x += 4.0
	for end in [[WEST + 0.15, WEST + 2.15, 2], [EAST - 1.3, EAST - 0.05, 1]]:
		_block(end[0], end[1], ROAD_Y, ROAD_Y + 0.008, AXIS - ROAD_HALF, AXIS + ROAD_HALF, pale)
		var count := 7
		for row in int(end[2]):
			for i in count + row:
				var z := AXIS + (i - (count + row - 1) / 2.0) * ROAD_HALF * 2.0 / count
				var x: float = lerpf(end[0], end[1], (row + 0.5) / float(end[2]))
				if absf(z - AXIS) < ROAD_HALF - 0.2:
					w.box(Vector3(0.68, 0.008, 0.68), Vector3(x, ROAD_Y + 0.009, z), white, PI / 4.0)

## The seal laid in tiles in the road near the gate ("epiphany begin, facing the campus"): a maroon ring
## with a white line in it, a yellow ring with LAUS DEO SEMPER over and HOLY ANGEL UNIVERSITY under in
## maroon, a thin maroon ring, and on the yellow inside it the angel over the shield, its white wings
## spread. The real one faces people coming in from the street; here its top is to the gate, so it
## reads upright where the camera faces the gate.
func _seal() -> void:
	var made := StandardMaterial3D.new()
	made.albedo_texture = _seal_texture()
	made.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	made.alpha_scissor_threshold = 0.5
	# (smoothed: the camera sees it nearly edge on, where nearest texels break up)
	made.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	made.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT
	made.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	var disc := QuadMesh.new()
	disc.size = Vector2.ONE * SEAL_R * 2.0
	var laid: MeshInstance3D = w._mesh(disc, Vector3(SEAL.x, ROAD_Y + 0.012, SEAL.y), made)
	laid.basis = Basis(Vector3.UP, PI / 2.0) * Basis(Vector3.RIGHT, -PI / 2.0)
	laid.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var at := Vector3(SEAL.x, ROAD_Y - 0.02, SEAL.y)
	_ring_words("LAUS DEO SEMPER", at, SEAL_R * 0.745, PI * 0.72, PI * 1.28, true)
	_ring_words("HOLY ANGEL UNIVERSITY", at, SEAL_R * 0.745, PI * 0.42, -PI * 0.42, false)

## The seal's picture, SEAL_PX across (the sprites' density), its middle at 0, 0 and its rim at 1, y up.
const SEAL_PX := 216
func _seal_texture() -> ImageTexture:
	var maroon := Color("9c2227")
	var yellow := Color("f0c92e")
	var white := Color("f7f4ec")
	var image := Image.create(SEAL_PX, SEAL_PX, false, Image.FORMAT_RGBA8)
	var half := SEAL_PX / 2.0
	for y in SEAL_PX:
		for x in SEAL_PX:
			var r := Vector2(x + 0.5 - half, y + 0.5 - half).length() / half
			if r > 1.0:
				continue
			var tone := yellow
			if r > 0.85:
				tone = white if r > 0.98 or (r > 0.91 and r < 0.928) else maroon
			elif r > 0.58 and r < 0.62:
				tone = maroon
			image.set_pixel(x, y, tone)
	var paint := func(points: PackedVector2Array, tone: Color) -> void:
		var low := Vector2(INF, INF)
		var high := -low
		for p in points:
			low = low.min(p)
			high = high.max(p)
		for y in range(maxi(0, floori((1.0 - high.y) * half)), mini(SEAL_PX, ceili((1.0 - low.y) * half) + 1)):
			for x in range(maxi(0, floori((low.x + 1.0) * half)), mini(SEAL_PX, ceili((high.x + 1.0) * half) + 1)):
				if Geometry2D.is_point_in_polygon(Vector2((x + 0.5) / half - 1.0, 1.0 - (y + 0.5) / half), points):
					image.set_pixel(x, y, tone)
	var oval := func(at: Vector2, size: Vector2, turn := 0.0) -> PackedVector2Array:
		var points := PackedVector2Array()
		for k in 20:
			points.append(at + (Vector2(cos(TAU * k / 20.0), sin(TAU * k / 20.0)) * size).rotated(turn))
		return points
	# The robe's folds under the shield.
	for x in [-0.13, -0.06, 0.01, 0.08, 0.15]:
		paint.call(PackedVector2Array([Vector2(x * 0.7 - 0.008, -0.25), Vector2(x * 0.7 + 0.008, -0.25), Vector2(x + 0.01, -0.56), Vector2(x - 0.01, -0.56)]), maroon)
	# The wings: long feathers fanned from the shoulders, the lowest first, each outlined; the curl on top.
	for side in [-1.0, 1.0]:
		for k in range(8, -1, -1):
			var fall := deg_to_rad(-4.0 - k * 9.5)
			var reach := 0.52 - k * 0.022
			var along := Vector2(cos(fall), sin(fall))
			var root := Vector2(0.1, 0.23 - k * 0.02)
			for skin in [[0.036, maroon, 0.012], [0.026, white, 0.0]]:
				var points: PackedVector2Array = oval.call(root + along * reach * 0.5, Vector2(reach * 0.5 + skin[2], skin[0]), fall)
				for i in points.size():
					points[i].x *= side
				paint.call(points, skin[1])
		for skin in [[0.012, maroon], [0.0, white]]:
			paint.call(oval.call(Vector2(side * 0.2, 0.275), Vector2(0.14 + skin[0], 0.062 + skin[0]), side * 0.12), skin[1])
		paint.call(oval.call(Vector2(side * 0.13, 0.285), Vector2(0.045, 0.034)), maroon)
		paint.call(oval.call(Vector2(side * 0.13, 0.285), Vector2(0.03, 0.02)), white)
	# The head and its hair.
	paint.call(oval.call(Vector2(0, 0.36), Vector2(0.105, 0.105)), maroon)
	paint.call(oval.call(Vector2(0, 0.345), Vector2(0.066, 0.08)), white)
	for eye in [-0.028, 0.028]:
		paint.call(oval.call(Vector2(eye, 0.355), Vector2(0.012, 0.009)), maroon)
	paint.call(oval.call(Vector2(0, 0.305), Vector2(0.02, 0.007)), maroon)
	# The shield: maroon in a white edge, the white bend across it with H A U, the cross over it and
	# the lamp under it.
	var shield := func(grow: float) -> PackedVector2Array:
		return PackedVector2Array([Vector2(-0.23 - grow, 0.24 + grow), Vector2(0.23 + grow, 0.24 + grow), Vector2(0.23 + grow, 0.0), Vector2(0.19 + grow * 0.8, -0.14 - grow * 0.4),
			Vector2(0.1 + grow * 0.5, -0.24 - grow * 0.8), Vector2(0, -0.3 - grow * 1.3), Vector2(-0.1 - grow * 0.5, -0.24 - grow * 0.8), Vector2(-0.19 - grow * 0.8, -0.14 - grow * 0.4), Vector2(-0.23 - grow, 0.0)])
	paint.call(shield.call(0.03), maroon)
	paint.call(shield.call(0.018), white)
	paint.call(shield.call(0.0), maroon)
	paint.call(PackedVector2Array([Vector2(-0.23, 0.24), Vector2(-0.07, 0.24), Vector2(0.23, 0.0), Vector2(0.19, -0.14), Vector2(0.175, -0.15), Vector2(-0.23, 0.1)]), white)
	var letters := {"H": ["10001", "10001", "10001", "11111", "10001", "10001", "10001"], "A": ["01110", "10001", "10001", "11111", "10001", "10001", "10001"], "U": ["10001", "10001", "10001", "10001", "10001", "10001", "01110"]}
	var spots := {"H": Vector2(-0.15, 0.165), "A": Vector2(-0.02, 0.075), "U": Vector2(0.125, -0.035)}
	for letter in letters:
		var spot: Vector2 = spots[letter]
		for row in 7:
			for column in 5:
				if letters[letter][row][column] == "1":
					_fill(image, roundi((spot.x + 1.0) * half) + (column - 2) * 2 - 1, roundi((1.0 - spot.y) * half) + (row - 3) * 2 - 1, 2, 2, maroon)
	for k in 4:
		var turn := k * PI / 2.0
		var arm := PackedVector2Array([Vector2(0.004, 0.012), Vector2(0.03, 0.058), Vector2(-0.03, 0.058), Vector2(-0.004, 0.012)])
		for i in arm.size():
			arm[i] = arm[i].rotated(turn) + Vector2(0.15, 0.165)
		paint.call(arm, white)
	paint.call(oval.call(Vector2(-0.09, -0.07), Vector2(0.07, 0.026)), white)
	paint.call(PackedVector2Array([Vector2(-0.1, -0.09), Vector2(-0.07, -0.09), Vector2(-0.05, -0.14), Vector2(-0.12, -0.14)]), white)
	paint.call(oval.call(Vector2(-0.165, -0.045), Vector2(0.014, 0.026)), white)
	# The tiles' joints.
	for line in range(8, SEAL_PX, 18):
		for k in SEAL_PX:
			for p in [Vector2i(line, k), Vector2i(k, line)]:
				var under := image.get_pixelv(p)
				if under.a > 0.0:
					image.set_pixelv(p, under.darkened(0.14))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)

## A filled rectangle of an image.
static func _fill(image: Image, x: int, y: int, wide: int, high: int, tone: Color) -> void:
	image.fill_rect(Rect2i(x, y, wide, high), tone)

## One letter lying flat on the ground, its top turned to `up` (the turn of north about the vertical).
func _flat_letter(text: String, at: Vector3, up: float, size: float, ink: Color) -> void:
	var letter := Label3D.new()
	letter.text = text
	letter.font = _bold()
	letter.font_size = 64
	letter.pixel_size = size
	letter.outline_size = 0
	letter.modulate = ink
	letter.shaded = true
	letter.double_sided = false
	letter.alpha_cut = Label3D.ALPHA_CUT_OPAQUE_PREPASS
	letter.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	letter.position = at
	letter.rotation = Vector3(-PI / 2.0, up, 0)
	w.root.add_child(letter)

var _bold_font: FontVariation
func _bold() -> FontVariation:
	if _bold_font == null:
		_bold_font = FontVariation.new()
		_bold_font.base_font = ThemeDB.fallback_font
		_bold_font.variation_embolden = 1.1
	return _bold_font

## Letters round a ring on the ground from angle a0 to a1 (atan2 of z, x about the middle), read
## west to east: the top words' feet towards the middle, the bottom words' heads.
func _ring_words(text: String, at: Vector3, radius: float, a0: float, a1: float, top: bool) -> void:
	var n := text.length()
	for i in n:
		if text[i] == " ":
			continue
		var a := lerpf(a0, a1, (i + 0.5) / n)
		var spot := Vector2(cos(a), sin(a)) * radius
		var up := atan2(-cos(a), -sin(a)) if top else atan2(cos(a), sin(a))
		_flat_letter(text[i], Vector3(at.x + spot.x, at.y + 0.04, at.z + spot.y), up, 0.0058, Color("8c1d22"))

## The curb walks (both gate photos): big slabs of pebble wash with dark joints between them, a mottled
## ochre panel in every third; along the road a pale kerb with a lip and a thin strip at its foot,
## stained; the two steps down at the east end.
func _curb_walks() -> void:
	var slab: Material = w.worn("washed", Color("f4ece4"))
	var ochre: Material = w.worn("washed", Color("eee0ae"))
	var kerb: Material = w.material("stucco", Color("e6dcc8"))
	var lip: Material = w.worn("washed", Color("fff7ea"))
	var joint: Material = w.material("plain", Color("6f6860"))
	var dirt: Material = w.material("plain", Color("8b8374"))
	for side in [-1.0, 1.0]:
		var inner: float = AXIS + side * ROAD_HALF
		var outer: float = AXIS + side * CURB_OUT
		_block(WEST, CURB_EAST, ROAD_Y - 0.2, CURB_Y, minf(inner, outer), maxf(inner, outer), slab)
		_block(WEST, CURB_EAST, ROAD_Y - 0.1, CURB_Y - 0.03, inner - side * 0.02, inner + side * 0.05, kerb)
		_block(WEST, CURB_EAST + 0.03, CURB_Y - 0.05, CURB_Y + 0.006, inner - side * 0.05, inner + side * 0.24, lip)
		_block(WEST, CURB_EAST, ROAD_Y, ROAD_Y + 0.012, inner - side * 0.2, inner, lip)
		_block(WEST, CURB_EAST, ROAD_Y, ROAD_Y + 0.014, inner - side * 0.045, inner - side * 0.015, dirt)
		var x := WEST + 1.3
		var k := 0
		while x < CURB_EAST - 0.3:
			_block(x - 0.022, x + 0.022, CURB_Y, CURB_Y + 0.004, inner + side * 0.24, outer - side * 0.12, joint)
			if k % 3 == 1 and x < CURB_EAST - 1.6:
				var mid: float = (inner + outer) / 2.0 + side * 0.06
				_block(x + 0.2, x + 1.1, CURB_Y, CURB_Y + 0.004, mid - 0.55, mid + 0.55, ochre)
			x += 1.3
			k += 1
		_block(WEST, CURB_EAST, CURB_Y, CURB_Y + 0.004, inner + side * 0.24, inner + side * 0.27, joint)
		# The outer edge, a pale strip a little higher (the lawn's kerb).
		_block(WEST, CURB_EAST, ROAD_Y - 0.2, CURB_Y + 0.07, outer - 0.12, outer + 0.12, kerb)
		_block(WEST, CURB_EAST, CURB_Y + 0.05, CURB_Y + 0.075, outer - 0.13, outer + 0.13, lip)
		# The two steps down to the road by Rotonda 2 at the east end.
		var mid_y := (CURB_Y + ROAD_Y) / 2.0
		_block(CURB_EAST, EAST, ROAD_Y - 0.2, mid_y, minf(inner, outer), maxf(inner, outer), slab)
		_block(EAST - 0.1, EAST + 0.02, ROAD_Y - 0.1, mid_y + 0.005, minf(inner, outer), maxf(inner, outer), lip)
		_block(CURB_EAST - 0.1, CURB_EAST + 0.02, mid_y, CURB_Y + 0.007, minf(inner, outer), maxf(inner, outer), lip)

## The lawns either side, a low kerb round their outer and east edges, rounded at the corner by
## the road by Rotonda 2 (as in 153055).
func _lawns() -> void:
	var lawn: Material = w.worn("lawn", Color("dcebb4"))
	var kerb: Material = w.material("concrete", Color("c3beb3"))
	for side in [-1.0, 1.0]:
		var inner: float = AXIS + side * CURB_OUT
		var outer: float = AXIS + side * LAWN_OUT
		_rect(WEST, CURB_EAST - 1.6, minf(inner, outer), maxf(inner, outer), LAWN_Y + 0.02, lawn)
		_block(WEST, CURB_EAST - 1.6, LAWN_Y - 0.1, LAWN_Y + 0.12, outer - side * 0.1 - 0.06, outer - side * 0.1 + 0.06, kerb)
		# The east end: the kerb turns in to the walk's end.
		_block(CURB_EAST - 1.66, CURB_EAST - 1.54, LAWN_Y - 0.1, LAWN_Y + 0.12, minf(inner, outer), maxf(inner, outer), kerb)

# --- The angels -------------------------------------------------------------------------------

## The eight statues on their pedestals. Each is one named mesh (never merged), its weathering in its
## vertex colours.
func _angels() -> void:
	var carved := StandardMaterial3D.new()
	carved.vertex_color_use_as_albedo = true
	carved.roughness = 0.95
	carved.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT
	carved.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	var model: Node = (load(ANGELS_MODEL) as PackedScene).instantiate()
	for i in ANGELS.size():
		var north := i < 4
		var at := Vector2(ANGELS_X[i % 4], AXIS + (-PEDESTAL_OUT if north else PEDESTAL_OUT))
		_pedestal(at, north)
		var statue := MeshInstance3D.new()
		statue.name = "Angel " + ANGELS[i]
		statue.mesh = (model.find_child("Angel" + ANGELS[i], true, false) as MeshInstance3D).mesh
		statue.material_override = carved
		statue.position = Vector3(at.x, LAWN_Y + PEDESTAL_TOP, at.y)
		statue.rotation.y = 0.0 if north else PI
		w.root.add_child(statue)
	model.free()

## A square block tapering from half width `low` to `high`: a moulding's slope.
func _taper(at: Vector2, y0: float, y1: float, low: float, high: float, made: Material) -> void:
	var slope := _cylinder(low * sqrt(2.0), y1 - y0, Vector3(at.x, (y0 + y1) / 2.0, at.y), made, 4, high * sqrt(2.0))
	slope.rotation.y = PI / 4.0

## A pedestal of pale stone (the close view in "epiphany begin, facing the campus" and 153055): a
## plinth and its sloped base moulding, a die with a sunk panel on every face, the dark plaque and the
## dark band over it in the one to the road, a cornice stepping out to a thick slab, a low block on
## top; rain streaks under the slab.
func _pedestal(at: Vector2, north: bool) -> void:
	var stone: Material = w.material("stucco", Color("ece6d9"))
	var trim: Material = w.material("stucco", Color("f7f1e4"))
	var sunk: Material = w.material("stucco", Color("d3ccbd"))
	var bronze: Material = w.material("plain", Color("3a3d40"))
	var letters: Material = w.material("plain", Color("5b5f62"))
	var y := LAWN_Y
	_block(at.x - 0.86, at.x + 0.86, y - 0.1, y + 0.2, at.y - 0.86, at.y + 0.86, stone)
	_block(at.x - 0.79, at.x + 0.79, y + 0.2, y + 0.3, at.y - 0.79, at.y + 0.79, trim)
	_taper(at, y + 0.3, y + 0.4, 0.76, 0.66, stone)
	# The die: its core is the panels' sunk ground, the corners and rails stand proud of it.
	_block(at.x - 0.6, at.x + 0.6, y + 0.4, y + 1.6, at.y - 0.6, at.y + 0.6, sunk)
	for cx in [-1.0, 1.0]:
		for cz in [-1.0, 1.0]:
			_block(at.x + cx * 0.46, at.x + cx * 0.645, y + 0.4, y + 1.6, at.y + cz * 0.46, at.y + cz * 0.645, stone)
	for rail in [Vector2(0.4, 0.55), Vector2(1.45, 1.6)]:
		_block(at.x - 0.645, at.x + 0.645, y + rail.x, y + rail.y, at.y - 0.645, at.y + 0.645, stone)
	# The cornice.
	_taper(at, y + 1.6, y + 1.67, 0.65, 0.73, trim)
	_block(at.x - 0.75, at.x + 0.75, y + 1.67, y + 1.71, at.y - 0.75, at.y + 0.75, sunk)
	_block(at.x - 0.83, at.x + 0.83, y + 1.71, y + 1.82, at.y - 0.83, at.y + 0.83, trim)
	_block(at.x - 0.7, at.x + 0.7, y + 1.82, y + PEDESTAL_TOP, at.y - 0.7, at.y + 0.7, stone)
	# The plaque in the panel to the road, its lines of letters, the dark band over it.
	var side := 1.0 if north else -1.0
	var face: float = at.y + side * 0.6
	_block(at.x - 0.36, at.x + 0.36, y + 0.62, y + 1.24, face - 0.02, face + 0.02, bronze)
	_block(at.x - 0.44, at.x + 0.44, y + 1.31, y + 1.42, face - 0.02, face + 0.02, w.material("plain", Color("6a675f")))
	for k in 6:
		var half := 0.28 if k % 3 != 2 else 0.17
		_block(at.x - half, at.x + half, y + 1.13 - k * 0.08, y + 1.155 - k * 0.08, face - 0.024, face + 0.024, letters)
	var random := RandomNumberGenerator.new()
	random.seed = 7300 + roundi(at.x * 7.0 + at.y)
	for normal: Vector3 in [Vector3(0, 0, side), Vector3(1, 0, 0), Vector3(-1, 0, 0)]:
		for k in 3:
			var along := random.randf_range(-0.55, 0.55)
			var spot := Vector3(at.x, y + 1.6, at.y) + normal * 0.65 + Vector3(normal.z, 0, -normal.x) * along
			w.streak(spot, random.randf_range(0.12, 0.3), normal, random.randf_range(0.4, 1.0))

## Stone benches on the lawns facing the road (153054, 153055): a thick slab with a moulded edge on two
## vase-shaped legs with scrolls, each bench on a dark paved bed edged in pale stone.
func _benches() -> void:
	var stone: Material = w.material("stucco", Color("d6cfc0"))
	var worn: Material = w.material("stucco", Color("bdb6a6"))
	var top: Material = w.worn("washed", Color("d9d3c8"))
	var bed: Material = w.worn("road", Color("6f706e"))
	var edge: Material = w.worn("washed", Color("efe9dd"))
	# The leg's outline from the ground up: height, half width along the bench, half depth.
	var leg: Array[Vector3] = [Vector3(0.07, 0.2, 0.22), Vector3(0.05, 0.17, 0.19), Vector3(0.06, 0.13, 0.155), Vector3(0.06, 0.105, 0.13), Vector3(0.05, 0.12, 0.15),
		Vector3(0.06, 0.15, 0.185), Vector3(0.05, 0.17, 0.205)]
	for side in [-1.0, 1.0]:
		for x in BENCHES_X:
			var z: float = AXIS + side * BENCH_OUT
			_block(x - 1.3, x + 1.3, LAWN_Y - 0.05, LAWN_Y + 0.045, z - 0.5, z + 0.62, edge)
			_block(x - 1.2, x + 1.2, LAWN_Y, LAWN_Y + 0.05, z - 0.42, z + 0.54, bed)
			for end in [-0.62, 0.62]:
				var y := LAWN_Y + 0.05
				for part in leg:
					_block(x + end - part.y, x + end + part.y, y, y + part.x, z - part.z, z + part.z, stone if part.y > 0.125 else worn)
					y += part.x
				# The scrolls at its foot and under the slab, a roll across each face.
				for scroll in [Vector3(0.14, 0.17, 0.045), Vector3(0.36, 0.185, 0.05)]:
					for face in [-1.0, 1.0]:
						_cylinder(scroll.z, 0.26 if scroll.x < 0.2 else 0.3, Vector3(x + end, LAWN_Y + scroll.x, z + face * scroll.y), stone, 8).rotation = Vector3(0, 0, PI / 2.0)
			_block(x - 0.98, x + 0.98, LAWN_Y + 0.45, LAWN_Y + 0.49, z - 0.25, z + 0.25, worn)
			_block(x - 1.04, x + 1.04, LAWN_Y + 0.49, LAWN_Y + 0.565, z - 0.3, z + 0.3, stone)
			_block(x - 1.02, x + 1.02, LAWN_Y + 0.56, LAWN_Y + 0.572, z - 0.28, z + 0.28, top)

## Crook lamps on the lawns behind the benches (153055, 153057): a tall rust-brown post on a fluted
## foot with collars, a crook curling over at the top with a scroll in it, and a pointed lantern hung
## from its tip, lit at night.
func _lamps() -> void:
	var rust := Color("7d4d31")
	var metal: Material = w.material("plain", rust)
	var dark: Material = w.material("plain", Color("5b3623"))
	for side in [-1.0, 1.0]:
		for x in LAMPS_X:
			var foot := Vector3(x, LAWN_Y, AXIS + side * LAMP_OUT)
			_cylinder(0.2, 0.12, foot + Vector3(0, 0.06, 0), dark, 10)
			_cylinder(0.15, 0.75, foot + Vector3(0, 0.48, 0), metal, 10, 0.1)
			for collar in [Vector2(0.14, 0.17), Vector2(0.86, 0.125), Vector2(2.2, 0.075), Vector2(3.9, 0.075)]:
				_cylinder(collar.y, 0.06, foot + Vector3(0, collar.x, 0), dark, 10)
			w.rod(foot + Vector3(0, 0.8, 0), foot + Vector3(0, 4.25, 0), 0.062, rust)
			_cylinder(0.03, 0.2, foot + Vector3(0, 4.35, 0), dark, 8, 0.0)
			# The crook: a half circle from the post out towards the road, its scroll inside it.
			var out := Vector3(0, 0, -side)
			var before := foot + Vector3(0, 4.05, 0)
			for k in range(1, 9):
				var a := PI * k / 8.0
				var next := foot + Vector3(0, 4.05, 0) + out * (0.34 - 0.34 * cos(a)) + Vector3(0, 0.34 * sin(a), 0)
				w.rod(before, next, 0.034, rust)
				before = next
			var tip := before
			before = foot + Vector3(0, 3.55, 0)
			for k in range(1, 9):
				var a := TAU * 0.72 * k / 8.0
				var next := foot + Vector3(0, 3.68, 0) + out * (0.02 + 0.15 * (1.0 - cos(a)) * 0.8) + Vector3(0, 0.13 * sin(a) + 0.02 * k, 0)
				w.rod(before, next, 0.02, rust)
				before = next
			var head := tip + Vector3(0, -0.36, 0)
			w.rod(tip, head + Vector3(0, 0.22, 0), 0.016, rust)
			_cylinder(0.13, 0.13, head + Vector3(0, 0.17, 0), metal, 6, 0.02)
			_cylinder(0.145, 0.03, head + Vector3(0, 0.1, 0), dark, 6)
			_cylinder(0.075, 0.24, head + Vector3(0, -0.03, 0), w.glow(Color("fff0d2"), 0.08, 3.0), 6, 0.12)
			_cylinder(0.03, 0.08, head + Vector3(0, -0.19, 0), dark, 6, 0.075)
			var light := SpotLight3D.new()
			light.light_color = Color("ffd194")
			light.light_energy = 3.0
			light.spot_range = 8.0
			light.spot_angle = 65.0
			light.spot_attenuation = 0.8
			light.rotation = Vector3(-PI / 2.0, 0, 0)
			w._lamp(light, head + Vector3(0, -0.26, 0))

## A turned shape: rings of (height, radius) from the foot up, `flutes` shallow grooves round it where
## the ring says so (its third value, 0..1).
func _turned(at: Vector3, rings: Array[Vector3], made: Material, flutes := 0, sides := 24) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var point := func(ring: Vector3, k: int) -> Vector3:
		var a := TAU * k / sides
		var r := ring.y * (1.0 - 0.09 * ring.z * (0.5 + 0.5 * cos(a * flutes)))
		return at + Vector3(cos(a) * r, ring.x, sin(a) * r)
	for i in rings.size() - 1:
		for k in sides:
			var a: Vector3 = point.call(rings[i], k)
			var b: Vector3 = point.call(rings[i], k + 1)
			var c: Vector3 = point.call(rings[i + 1], k + 1)
			var d: Vector3 = point.call(rings[i + 1], k)
			var normal := (d - a).cross(b - a)
			if normal.length_squared() < 1e-12:
				normal = (c - a).cross(b - a)
			tool.set_normal(normal.normalized())
			for p in [a, b, c, a, c, d]:
				tool.add_vertex(p)
	w._mesh(w.commit(tool), Vector3.ZERO, made)

## Fluted stone urns on square feet at the walks' east ends, spiky yellow plants in them (153057).
func _urns() -> void:
	var stone: Material = w.material("stucco", Color("d3cbbb"))
	var shade: Material = w.material("stucco", Color("bab1a0"))
	var spikes: Array[Color] = [Color("5f7030"), Color("7f8c34"), Color("a7a23a"), Color("c9b845"), Color("ddd070")]
	for side in [-1.0, 1.0]:
		var at := Vector3(CURB_EAST - 0.1, ROAD_Y, AXIS + side * (CURB_OUT + 0.62))
		_block(at.x - 0.32, at.x + 0.32, at.y, at.y + 0.1, at.z - 0.32, at.z + 0.32, shade)
		_turned(at, [Vector3(0.1, 0.27, 0), Vector3(0.16, 0.25, 0.4), Vector3(0.24, 0.15, 1), Vector3(0.36, 0.105, 1), Vector3(0.44, 0.12, 0.3), Vector3(0.48, 0.17, 0),
			Vector3(0.52, 0.15, 0), Vector3(0.56, 0.2, 0.6), Vector3(0.66, 0.29, 1), Vector3(0.76, 0.3, 1), Vector3(0.84, 0.25, 0.6), Vector3(0.87, 0.26, 0),
			Vector3(0.9, 0.24, 0.8), Vector3(1.06, 0.27, 1), Vector3(1.18, 0.34, 0.8), Vector3(1.22, 0.39, 0), Vector3(1.27, 0.4, 0), Vector3(1.28, 0.34, 0), Vector3(1.2, 0.3, 0)], stone, 12, 36)
		_cylinder(0.32, 0.02, at + Vector3(0, 1.22, 0), w.material("dirt", Color("7a674e")), 16)
		w._blades(at + Vector3(0, 1.2, 0), 1.15, 0.8, 7400 + int(side), spikes, 17, 2, 0.8)

## The yellow and black striped post on the north walk by the gate.
func _post() -> void:
	var at := Vector3(POST.x, CURB_Y, POST.y)
	_block(at.x - 0.2, at.x + 0.2, at.y, at.y + 0.08, at.z - 0.2, at.z + 0.2, w.material("plain", Color("e3b733")))
	for k in 7:
		_block(at.x - 0.06, at.x + 0.06, at.y + 0.08 + k * 0.2, at.y + 0.28 + k * 0.2, at.z - 0.06, at.z + 0.06,
			w.material("plain", Color("e8b923") if k % 2 == 0 else Color("1e1f20")))

# --- The Sto. Rosario Gate --------------------------------------------------------------------

## A plain cream pier of the street fence: a plinth, the shaft, a capital and a cap.
func _pier(at: Vector2, half: float, height: float) -> void:
	var stone: Material = w.material("stucco", Color("ece0bf"))
	var trim: Material = w.material("plain", Color("f1e9d2"))
	_block(at.x - half - 0.08, at.x + half + 0.08, ROAD_Y - 0.1, CURB_Y + 0.3, at.y - half - 0.08, at.y + half + 0.08, trim)
	_block(at.x - half, at.x + half, CURB_Y + 0.3, height - 0.35, at.y - half, at.y + half, stone)
	_block(at.x - half - 0.07, at.x + half + 0.07, height - 0.35, height - 0.2, at.y - half - 0.07, at.y + half + 0.07, trim)
	_block(at.x - half - 0.12, at.x + half + 0.12, height - 0.2, height, at.y - half - 0.12, at.y + half + 0.12, stone)

## The gate piers' own size, which their carving is drawn at: half width, height over the ground, and
## the heights of the plinth's top and of the cornice's foot.
const CARVED_HALF := 0.5
const CARVED_TOP := 4.5
const CARVED_FOOT := 0.42
const CARVED_CORNICE := 3.66

## One of the gate's stone piers (the close look at "epiphany end going to gate"): a low plinth with a
## sloped top; the shaft, its carved face to the road; a cornice that breaks round the arch of the
## shell over the carving; a square block on top, and its lanterns. The second and third piers are the
## same pier made smaller. `behind` is the carving of its street face, if it has one.
func _carved_pier(at: Vector2, half: float, height: float, lamps: int, carving: ArrayMesh, behind: ArrayMesh = null) -> void:
	var stone: Material = w.material("stucco", Color("e4dac3"))
	var trim: Material = w.material("stucco", Color("eee6d3"))
	var across := half / CARVED_HALF
	var up := height / CARVED_TOP
	var foot := CARVED_FOOT * up
	var brow := CARVED_CORNICE * up
	_block(at.x - half - 0.07 * across, at.x + half + 0.07 * across, ROAD_Y - 0.1, foot - 0.07 * across, at.y - half - 0.07 * across, at.y + half + 0.07 * across, stone)
	_taper(at, foot - 0.07 * across, foot, half + 0.07 * across, half, trim)
	# The shaft stands a little behind its carved faces.
	_block(at.x - half + 0.045, at.x + half - 0.045, foot, height - 0.05, at.y - half, at.y + half, stone)
	_block(at.x - half - 0.015, at.x + half + 0.015, height - 0.06 * up, height, at.y - half - 0.015, at.y + half + 0.015, trim)
	# The cornice: whole along the sides, broken in front and behind for the arch.
	for step in [Vector3(0.0, 0.07, 0.05), Vector3(0.07, 0.17, 0.12), Vector3(0.17, 0.21, 0.09)]:
		var y0: float = brow + step.x * up
		var y1: float = brow + step.y * up
		var out: float = step.z * across
		for side in [-1.0, 1.0]:
			_block(at.x - half - out, at.x + half + out, y0, y1, minf(at.y + side * half, at.y + side * (half + out)), maxf(at.y + side * half, at.y + side * (half + out)), trim)
			for face in [-1.0, 1.0]:
				var za: float = at.y + side * 0.33 * across
				var zb: float = at.y + side * half
				var xa: float = at.x + face * (half - 0.05)
				var xb: float = at.x + face * (half + out)
				_block(minf(xa, xb), maxf(xa, xb), y0, y1, minf(za, zb), maxf(za, zb), trim)
	var made := w.material("stucco", Color("e9dfc9")).duplicate() as StandardMaterial3D
	made.vertex_color_use_as_albedo = true
	for face in ([1.0, -1.0] if behind else [1.0]):
		var carved: MeshInstance3D = w._mesh(carving if face > 0.0 else behind, Vector3(at.x + face * half, foot, at.y), made)
		carved.name = "Carving"
		carved.basis = Basis(Vector3.UP, face * PI / 2.0).scaled_local(Vector3(across, (height - 0.05 - foot) / (CARVED_TOP - 0.05 - CARVED_FOOT), across))
		# (the shaft behind it casts the shadow)
		carved.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not behind:
		_block(at.x - half, at.x - half + 0.05, foot, height - 0.05, at.y - half, at.y + half, stone)
	_lantern_cluster(Vector3(at.x, height, at.y), lamps)

## The carving on a gate pier's face as a surface of little hills, `step` metres between its points,
## in the pier's own size: x across, y up from the plinth, z out of the stone. From the top: the shell
## in its arch, the mask between scrolls, two swags with their ends hanging, the oval cartouche in its
## beaded rim, the tassel. Its hollows are darkened with grime.
func _carving(step: float) -> ArrayMesh:
	var wide := roundi(CARVED_HALF * 2.0 / step) + 1
	var tall := roundi((CARVED_TOP - 0.05 - CARVED_FOOT) / step) + 1
	var heights := PackedFloat32Array()
	heights.resize(wide * tall)
	# The panel sunk in the shaft, its edges sloped.
	for j in tall:
		for i in wide:
			var x := i * step - CARVED_HALF
			var y := j * step
			var inside := minf(0.36 - absf(x), minf(y - 0.62, 3.2 - y))
			heights[j * wide + i] = -0.03 * clampf(inside / 0.03, 0.0, 1.0)
	# A hill: an oval at (x, y), half sizes (a, b), turned, rising to `rise` over the panel; `hollow`
	# makes it a ring that wide.
	var hill := func(x: float, y: float, a: float, b: float, turn: float, rise: float, hollow := 0.0) -> void:
		var reach := maxf(a, b) + step
		for j in range(maxi(0, floori((y - reach) / step)), mini(tall, ceili((y + reach) / step) + 1)):
			for i in range(maxi(0, floori((x - reach + CARVED_HALF) / step)), mini(wide, ceili((x + reach + CARVED_HALF) / step) + 1)):
				var p := Vector2(i * step - CARVED_HALF - x, j * step - y).rotated(-turn)
				var d := Vector2(p.x / a, p.y / b).length()
				var high := 0.0
				if hollow > 0.0:
					var off := absf(d - 1.0) * minf(a, b) / hollow
					high = sqrt(maxf(0.0, 1.0 - off * off))
				else:
					high = sqrt(maxf(0.0, 1.0 - d * d))
				if high > 0.0:
					heights[j * wide + i] = maxf(heights[j * wide + i], -0.03 + high * rise)
	var brow := CARVED_CORNICE - CARVED_FOOT
	# The shell in its arch.
	var middle := brow + 0.2
	for j in tall:
		for i in wide:
			var x := i * step - CARVED_HALF
			var y := j * step - middle
			var r := Vector2(x, y).length()
			if y > -0.02 and r < 0.37 or absf(x) < 0.37 and y <= -0.02 and y > -0.24:
				var here := 0.02
				if y > -0.02 and r > 0.27:
					here = 0.13 if r > 0.31 else 0.09
				elif y > -0.02:
					var ray := atan2(y, x)
					here = -0.035 + 0.1 * pow(r / 0.27, 2.0) * (0.7 + 0.3 * cos(ray * 14.0))
				elif absf(x) > 0.27:
					here = 0.11
				heights[j * wide + i] = here
	hill.call(0.0, middle + 0.01, 0.07, 0.07, 0.0, 0.1)
	# The mask between scrolls.
	var y := brow - 0.32
	hill.call(0.0, y, 0.1, 0.13, 0.0, 0.13)
	hill.call(0.0, y - 0.02, 0.025, 0.05, 0.0, 0.155)
	hill.call(0.0, y + 0.13, 0.13, 0.05, 0.0, 0.12)
	for side in [-1.0, 1.0]:
		hill.call(side * 0.04, y + 0.03, 0.022, 0.014, 0.0, 0.145)
		hill.call(side * 0.23, y + 0.1, 0.085, 0.085, 0.0, 0.1, 0.03)
		hill.call(side * 0.23, y + 0.1, 0.035, 0.035, 0.0, 0.11)
		hill.call(side * 0.16, y - 0.06, 0.035, 0.13, side * 0.5, 0.1)
		hill.call(side * 0.25, y - 0.12, 0.065, 0.065, 0.0, 0.09, 0.026)
		hill.call(side * 0.25, y - 0.12, 0.025, 0.025, 0.0, 0.1)
		# The swags: beads along a hanging curve, then the ends falling outside them.
		for k in 7:
			var t := k / 6.0
			hill.call(side * lerpf(0.02, 0.27, t), y - 0.36 + 0.2 * pow(t, 1.8), 0.042, 0.038, side * 0.6 * t, 0.1 - 0.02 * absf(t - 0.5))
		for k in 4:
			hill.call(side * (0.28 - 0.02 * k), y - 0.27 - k * 0.095, 0.042 - 0.004 * k, 0.06, side * (0.5 if k % 2 == 0 else -0.4), 0.085)
		# Leaves crossing under them down to the cartouche.
		for k in 3:
			hill.call(side * (0.07 + 0.055 * k), y - 0.52 - 0.05 * k, 0.036, 0.1, side * (0.5 + 0.35 * k), 0.085)
	hill.call(0.0, y - 0.45, 0.05, 0.07, 0.0, 0.12)
	# The oval cartouche, a plain boss with a cross of leaves in its beaded rim.
	var oval := y - 1.08
	hill.call(0.0, oval, 0.2, 0.33, 0.0, 0.075)
	hill.call(0.0, oval, 0.24, 0.385, 0.0, 0.1, 0.032)
	for k in 26:
		var a := TAU * k / 26.0
		hill.call(cos(a) * 0.285, oval + sin(a) * 0.43, 0.024, 0.024, 0.0, 0.065)
	for k in 4:
		var a := PI / 4.0 + PI / 2.0 * k
		hill.call(cos(a) * 0.075, oval + sin(a) * 0.12, 0.03, 0.095, a - PI / 2.0, 0.095)
	hill.call(0.0, oval, 0.035, 0.04, 0.0, 0.11)
	# The tassel: a knob, a cup, the bar with its scrolled ends, the drop.
	hill.call(0.0, oval - 0.47, 0.055, 0.05, 0.0, 0.1)
	hill.call(0.0, oval - 0.57, 0.1, 0.06, 0.0, 0.095)
	hill.call(0.0, oval - 0.66, 0.17, 0.024, 0.0, 0.085)
	for side in [-1.0, 1.0]:
		hill.call(side * 0.17, oval - 0.645, 0.032, 0.032, 0.0, 0.085)
	for k in 3:
		hill.call(0.0, oval - 0.73 - k * 0.075, 0.036 - 0.007 * k, 0.045, 0.0, 0.08 - 0.012 * k)
	# The surface. A point lower than the ground round it is dirtier.
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var at := func(i: int, j: int) -> float:
		return heights[clampi(j, 0, tall - 1) * wide + clampi(i, 0, wide - 1)]
	var span := maxi(1, roundi(0.05 / step))
	for j in tall:
		for i in wide:
			var here: float = at.call(i, j)
			var round_it: float = (at.call(i - span, j) + at.call(i + span, j) + at.call(i, j - span) + at.call(i, j + span) + at.call(i - 1, j + 1) + at.call(i + 1, j + 1)) / 6.0
			var clean := clampf(0.96 + (here - round_it) * 9.0, 0.5, 1.08)
			tool.set_color(Color(clean, clean * lerpf(0.95, 1.0, minf(clean, 1.0)), clean * lerpf(0.84, 1.0, minf(clean, 1.0))))
			tool.set_normal(Vector3(at.call(i - 1, j) - at.call(i + 1, j), at.call(i, j - 1) - at.call(i, j + 1), step * 2.0).normalized())
			tool.add_vertex(Vector3(i * step - CARVED_HALF, j * step, here))
	for j in tall - 1:
		for i in wide - 1:
			var k := j * wide + i
			for corner in [k, k + wide, k + 1, k + 1, k + wide, k + wide + 1]:
				tool.add_index(corner)
	return tool.commit()

## Black lanterns on a post over a pier ("epiphany end going to gate"): one on top, the rest standing
## on level arms round it; each six-sided, wider at the top, in thin bars under a pointed cap.
func _lantern_cluster(top: Vector3, count: int) -> void:
	var iron := Color("1f2022")
	var black: Material = w.material("plain", iron)
	var rise := 0.95 if count > 1 else 0.62
	_cylinder(0.09, 0.1, top + Vector3(0, 0.05, 0), black, 8, 0.06)
	w.rod(top, top + Vector3(0, rise, 0), 0.042, iron)
	var heads: Array[Vector3] = [top + Vector3(0, rise + 0.2, 0)]
	for i in count - 1:
		var a := TAU * i / float(count - 1) + PI / 2.0
		var out := Vector3(cos(a), 0, sin(a)) * 0.42
		w.rod(top + Vector3(0, 0.36, 0), top + Vector3(0, 0.36, 0) + out, 0.022, iron)
		w.rod(top + Vector3(0, 0.36, 0) + out, top + Vector3(0, 0.5, 0) + out, 0.022, iron)
		heads.append(top + Vector3(0, 0.68, 0) + out)
	var glass: Material = w.glow(Color("fff0d2"), 0.06, 3.0)
	for head in heads:
		_cylinder(0.035, 0.06, head - Vector3(0, 0.165, 0), black, 6, 0.08)
		_cylinder(0.075, 0.26, head, glass, 6, 0.12)
		for k in 6:
			var way := Vector3(cos(TAU * k / 6.0), 0, sin(TAU * k / 6.0))
			_bar(head - Vector3(0, 0.14, 0) + way * 0.08, head + Vector3(0, 0.14, 0) + way * 0.126, 0.009)
		_cylinder(0.175, 0.13, head + Vector3(0, 0.2, 0), black, 6, 0.05)
		_cylinder(0.05, 0.05, head + Vector3(0, 0.285, 0), black, 6, 0.0)
	_omni(top + Vector3(0, 0.9, 0), 4.0 if count > 1 else 2.0, 10.0 if count > 1 else 6.0)

func _omni(at: Vector3, energy: float, reach: float) -> void:
	var light := OmniLight3D.new()
	light.light_color = Color("ffd194")
	light.light_energy = energy
	light.omni_range = reach
	light.omni_attenuation = 1.4
	w._lamp(light, at)

## A square bar of iron from a to b: at a pixel or two wide it looks like a round one, for a tenth of its
## triangles (the gate and the fences have about two thousand).
func _bar(a: Vector3, b: Vector3, half: float) -> void:
	var way := b - a
	var turn := atan2(way.x, way.z)
	var made: Material = w.material("plain", Color("1f2022"))
	if Vector2(way.x, way.z).length() < 0.001:
		w.box(Vector3(half * 1.8, snappedf(way.length(), 0.02), half * 1.8), (a + b) / 2.0, made)
	else:
		w.box(Vector3(half * 1.8, half * 1.8, snappedf(way.length() + half, 0.01)), (a + b) / 2.0, made, turn, -asin(way.normalized().y))

## Iron bars across the street line (x WEST) from z0 to z1 standing on y0: rails, bars with spear
## tips and a band of rings under the top, `top` high.
func _iron(z0: float, z1: float, y0: float, top: float, step := 0.13) -> void:
	_iron_line(Vector2(WEST + 0.12, z0), Vector2(WEST + 0.12, z1), y0, top, step)

## The same iron along any line on the ground from a to b (x, z).
func _iron_line(a: Vector2, b: Vector2, y0: float, top: float, step := 0.13) -> void:
	var iron := Color("1f2022")
	var length := a.distance_to(b)
	var turn := atan2(b.x - a.x, b.y - a.y)
	var bars := maxi(2, roundi(length / step))
	for k in bars + 1:
		var at := a.lerp(b, float(k) / bars)
		_bar(Vector3(at.x, y0, at.y), Vector3(at.x, top, at.y), 0.012)
		w.box(Vector3(0.03, 0.09, 0.05), Vector3(at.x, top + 0.03, at.y), w.material("plain", iron), turn)
	for y in [y0 + 0.15, y0 + 0.9, top - 0.35, top - 0.05]:
		_bar(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), 0.02)
	var normal := Vector3(b.y - a.y, 0, a.x - b.x).normalized()
	var d := 0.15
	while d < length - 0.1:
		var at := a.lerp(b, d / length)
		var ring := TorusMesh.new()
		ring.inner_radius = 0.07
		ring.outer_radius = 0.09
		ring.rings = 8
		ring.ring_segments = 3
		var made: MeshInstance3D = w._mesh(ring, Vector3(at.x, top - 0.6, at.y), w.material("plain", iron))
		made.quaternion = Quaternion(Vector3.UP, normal)
		d += 0.26

## Iron whose top follows a curve, along the ground from a to b (x, z): `top` gives the height at 0..1
## along it. Two curved rails with rings between them, spear tips over the upper one, straight rails
## across the bars, closer bars at the foot, a strong frame round it. `band` puts a second row of
## rings between two rails at that height.
func _curved_iron(a: Vector2, b: Vector2, y0: float, top: Callable, step := 0.13, band := 0.0) -> void:
	var black: Material = w.material("plain", Color("1f2022"))
	var length := a.distance_to(b)
	var turn := atan2(b.x - a.x, b.y - a.y)
	var normal := Vector3(b.y - a.y, 0, a.x - b.x).normalized()
	var on := func(t: float, y: float) -> Vector3:
		var p := a.lerp(b, t)
		return Vector3(p.x, y, p.y)
	var bars := maxi(2, roundi(length / step))
	for k in bars + 1:
		var t := float(k) / bars
		var high: float = top.call(t)
		_bar(on.call(t, y0), on.call(t, high + 0.1), 0.012)
		# The spear: a leaf-shaped point over a collar.
		w.box(Vector3(0.03, 0.03, 0.045), on.call(t, high + 0.1), black, turn)
		_bar(on.call(t, high + 0.12), on.call(t, high + 0.24), 0.014)
		if k < bars:
			_bar(on.call(t + 0.5 / bars, y0), on.call(t + 0.5 / bars, y0 + 0.62), 0.01)
	var pieces := maxi(6, roundi(length / 0.16))
	for k in pieces:
		var t0 := float(k) / pieces
		var t1 := float(k + 1) / pieces
		for drop in [0.0, 0.26]:
			_bar(on.call(t0, float(top.call(t0)) - drop), on.call(t1, float(top.call(t1)) - drop), 0.026)
	var rings := maxi(2, roundi(length / 0.24))
	for k in rings:
		var t := (k + 0.5) / rings
		for y in ([float(top.call(t)) - 0.13, band] if band > 0.0 else [float(top.call(t)) - 0.13]):
			var ring := TorusMesh.new()
			ring.inner_radius = 0.075
			ring.outer_radius = 0.1
			ring.rings = 10
			ring.ring_segments = 3
			w._mesh(ring, on.call(t, y), black).quaternion = Quaternion(Vector3.UP, normal)
	var rails := [Vector2(y0 + 0.05, 0.05), Vector2(y0 + 0.62, 0.03), Vector2(y0 + 1.12, 0.045), Vector2(minf(top.call(0.0), top.call(1.0)) - 0.5, 0.028)]
	if band > 0.0:
		rails = [Vector2(y0 + 0.05, 0.05), Vector2(y0 + 0.62, 0.03), Vector2(band - 0.13, 0.025), Vector2(band + 0.13, 0.025)]
	for rail: Vector2 in rails:
		w.box(Vector3(0.044, rail.y * 2.0, length), on.call(0.5, rail.x), black, turn)
	for t in [0.0, 1.0]:
		var high: float = float(top.call(t)) + 0.08 - y0
		w.box(Vector3(0.08, high, 0.08), on.call(t, y0 - 0.04 + high / 2.0), black, turn)

## The gate ("epiphany end going to gate"): the two tall carved piers with their lantern clusters
## either side of the road; the iron double gate between them, closed, each leaf's top sweeping up in
## an S to the thick posts where they meet; past each pier a wing of iron sweeping down to the first of
## two small carved piers with single lanterns, the pedestrian gate between them.
func _sto_rosario() -> void:
	var carving := _carving(0.028)
	var small := _carving(0.05)
	var line := WEST + 0.12
	for side in [-1.0, 1.0]:
		_carved_pier(Vector2(WEST, AXIS + side * MAIN_PIER), 0.55, 4.5, 5, carving, small)
		for out in [SIDE_PIER, OUTER_PIER]:
			_carved_pier(Vector2(WEST, AXIS + side * out), 0.29, 2.85, 1, small)
		var wing := Vector2(AXIS + side * (MAIN_PIER + 0.55), AXIS + side * (SIDE_PIER - 0.29))
		var falling: Callable = func(t: float) -> float: return lerpf(3.05, 2.2, smoothstep(0.0, 1.0, t))
		var rising: Callable = func(t: float) -> float: return lerpf(2.2, 3.05, smoothstep(0.0, 1.0, t))
		_curved_iron(Vector2(line, minf(wing.x, wing.y)), Vector2(line, maxf(wing.x, wing.y)), CURB_Y, rising if side < 0.0 else falling, 0.12)
		var door := Vector2(AXIS + side * (SIDE_PIER + 0.29), AXIS + side * (OUTER_PIER - 0.29))
		_curved_iron(Vector2(line, minf(door.x, door.y)), Vector2(line, maxf(door.x, door.y)), CURB_Y, func(t: float) -> float: return 2.02 + 0.2 * sin(t * PI), 0.12)
		# The curb walk bends out to the pedestrian gate over the end of the lawn.
		var z := [AXIS + side * (CURB_OUT - 0.02), AXIS + side * (OUTER_PIER - 0.1)]
		_block(WEST, WEST + 1.05, ROAD_Y - 0.1, CURB_Y - 0.008, minf(z[0], z[1]), maxf(z[0], z[1]), w.worn("washed", Color("ffffff")))
		_block(WEST + 1.05, WEST + 1.2, ROAD_Y - 0.1, CURB_Y + 0.03, minf(z[0], z[1]), maxf(z[0], z[1]), w.worn("washed", Color("efe9dd")))
		var leaf := Vector2(AXIS + side * (MAIN_PIER - 0.6), AXIS + side * 0.07)
		var to_middle: Callable = func(t: float) -> float: return lerpf(3.05, 3.85, smoothstep(0.08, 0.95, t))
		var from_middle: Callable = func(t: float) -> float: return lerpf(3.85, 3.05, smoothstep(0.05, 0.92, t))
		_curved_iron(Vector2(line, minf(leaf.x, leaf.y)), Vector2(line, maxf(leaf.x, leaf.y)), ROAD_Y + 0.08, to_middle if side < 0.0 else from_middle, 0.125)
	# The lock and its plate on the meeting posts.
	_block(WEST + 0.05, WEST + 0.2, 0.92, 1.16, AXIS - 0.12, AXIS + 0.12, w.material("plain", Color("1f2022")))

## The fence along the street (x WEST) from the north covered walk's end to the corner on Holy
## Angel Avenue: a low cream wall, cream piers every three metres, iron bars with rings between,
## broken by the gate.
func _street_fence() -> void:
	var runs := [Vector2(STREET_NORTH, AXIS - OUTER_PIER - 0.29), Vector2(AXIS + OUTER_PIER + 0.29, FENCE_Z)]
	for run in runs:
		var count := maxi(1, roundi((run.y - run.x) / FENCE_STEP))
		for k in count:
			var z0: float = lerpf(run.x, run.y, float(k) / count)
			var z1: float = lerpf(run.x, run.y, float(k + 1) / count)
			_block(WEST - 0.05, WEST + 0.3, ROAD_Y - 0.1, 0.55, z0, z1, w.material("stucco", Color("ece0bf")))
			_block(WEST - 0.08, WEST + 0.33, 0.55, 0.62, z0, z1, w.material("plain", Color("f1e9d2")))
			_iron(z0 + 0.25, z1 - 0.25, 0.62, 2.35, 0.16)
			if k > 0:
				_pier(Vector2(WEST + 0.12, z0), 0.26, 2.75)
		_pier(Vector2(WEST + 0.12, run.x if run.x < AXIS else run.y), 0.3, 2.9)

## The yellow and white flags on poles at the fence either side of the gate.
func _flags() -> void:
	for out in FLAGS:
		var foot := Vector3(WEST + 0.5, LAWN_Y, AXIS + out)
		w.rod(foot, foot + Vector3(0, 4.6, 0), 0.03, Color("d8d8d2"))
		w.rod(foot + Vector3(0, 4.3, 0), foot + Vector3(0.75, 4.3, 0), 0.015, Color("d8d8d2"))
		_cloth(foot + Vector3(0.03, 4.28, 0), 0.72, 1.15, out)

## A papal flag hanging from its yard, yellow by the pole and white outside, in soft folds.
func _cloth(top: Vector3, wide: float, long: float, phase: float) -> void:
	for half in 2:
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		var point := func(i: int, j: int) -> Vector3:
			var s := (half * 6 + i) / 12.0
			var t := j / 8.0
			return top + Vector3(s * wide, -t * long * (1.0 - 0.06 * sin(s * PI)), (0.03 + 0.07 * t) * sin(s * 9.0 + phase + t * 1.6))
		for j in 8:
			for i in 6:
				var a: Vector3 = point.call(i, j)
				var b: Vector3 = point.call(i + 1, j)
				var c: Vector3 = point.call(i + 1, j + 1)
				var d: Vector3 = point.call(i, j + 1)
				tool.set_normal((b - a).cross(a - d).normalized())
				for p in [a, b, c, a, c, d]:
					tool.add_vertex(p)
		var made := w.material("plain", Color("efc93c") if half == 0 else Color("f4f2ea")).duplicate() as StandardMaterial3D
		made.cull_mode = BaseMaterial3D.CULL_DISABLED
		w._mesh(w.commit(tool), Vector3.ZERO, made)

## The dark LED board on its steel frame on the south lawn by the gate, facing in.
func _board() -> void:
	var steel := Color("2b2d30")
	var at := BOARD
	for dz in [-1.1, 1.1]:
		w.rod(Vector3(at.x, LAWN_Y, at.y + dz), Vector3(at.x, 5.2, at.y + dz), 0.09, steel)
	_block(at.x - 0.25, at.x + 0.05, 2.3, 5.4, at.y - 1.6, at.y + 1.6, w.material("plain", Color("1a1b1d")))
	_block(at.x + 0.05, at.x + 0.08, 2.4, 5.3, at.y - 1.5, at.y + 1.5, w.material("plain", Color("121314")))
	for y in [2.6, 3.5, 4.4, 5.1]:
		w.rod(Vector3(at.x - 0.3, y, at.y - 1.55), Vector3(at.x - 0.3, y, at.y + 1.55), 0.03, steel)

# --- The south: the Main Gate covered walk, the fence, the gates, the road and the steps ------

## The path along the covered walk (worn concrete with its joints, 153052) and the edges along the road
## by Rotonda 2: past the south lawn a tall kerb, a gutter gone to moss and leaves, and a low outer kerb
## with a rounded end (153052, 153055); painted yellow by the gate (153045); on the path's mouth the
## square lid of a manhole and a yellow arrow (153045, 153052).
func _path() -> void:
	var concrete: Material = w.worn("broomed", Color("d8d4ca"))
	_block(WEST, EAST, ROAD_Y - 0.2, PATH_Y, PATH_N, SOUTH_WALK.x, concrete)
	var joint: Material = w.material("plain", Color("6d6a63"))
	var x := WEST + 2.5
	while x < EAST:
		_block(x - 0.02, x + 0.02, PATH_Y, PATH_Y + 0.004, PATH_N, SOUTH_WALK.x, joint)
		x += 2.5
	var kerb: Material = w.worn("concrete", Color("dbd5c8"))
	var yellow: Material = w.worn("plain", Color("dfb136"))
	var inner := AXIS + CURB_OUT + 0.02
	var outer := PATH_N - 0.45
	_block(EAST - 0.98, EAST - 0.76, ROAD_Y - 0.1, LAWN_Y + 0.2, inner, PATH_N, kerb)
	_block(EAST - 0.76, EAST - 0.24, ROAD_Y - 0.1, ROAD_Y + 0.07, inner, outer, w.worn("dirt", Color("7f8a5c")))
	_block(EAST - 0.24, EAST - 0.02, ROAD_Y - 0.1, LAWN_Y - 0.02, inner, outer, kerb)
	_cylinder(0.37, LAWN_Y - 0.02 - ROAD_Y + 0.1, Vector3(EAST - 0.39, (LAWN_Y - 0.02 + ROAD_Y - 0.1) / 2.0, outer), kerb, 20)
	_cylinder(0.17, 0.02, Vector3(EAST - 0.41, LAWN_Y - 0.015, outer - 0.06), w.worn("dirt", Color("7f8a5c")), 14)
	var random := RandomNumberGenerator.new()
	random.seed = 7630
	for i in 9:
		w._bush(Vector3(EAST - 0.5, ROAD_Y + 0.05, lerpf(inner + 0.5, outer - 0.5, i / 8.0) + random.randf_range(-0.2, 0.2)), Vector3(0.42, 0.2, 0.55), 7631 + i, w.STRAP_GREENS)
	_block(EAST - 0.2, EAST, ROAD_Y - 0.1, LAWN_Y + 0.12, NS_NORTH, AXIS - CURB_OUT, kerb)
	# The painted edge of the path's mouth, from the swing gate's pier to the gutter's end.
	_block(EAST - 0.14, EAST + 0.02, ROAD_Y - 0.1, PATH_Y + 0.012, PATH_N, SOUTH_WALK.x, yellow)
	var lid := Vector2(EAST - 3.0, PATH_N + 1.35)
	_block(lid.x - 0.62, lid.x + 0.62, PATH_Y - 0.05, PATH_Y + 0.006, lid.y - 0.62, lid.y + 0.62, joint)
	_block(lid.x - 0.57, lid.x + 0.57, PATH_Y - 0.05, PATH_Y + 0.012, lid.y - 0.57, lid.y + 0.57, w.worn("broomed", Color("fffaf0")))
	for dx in [-0.35, 0.35]:
		_block(lid.x + dx - 0.05, lid.x + dx + 0.05, PATH_Y, PATH_Y + 0.016, lid.y - 0.015, lid.y + 0.015, joint)
	_arrow(Vector3(EAST - 1.45, PATH_Y + 0.008, PATH_N + 0.75), -PI / 2.0, yellow)

## A painted arrow lying on the ground, 0.8 m long, pointing along `way` (radians from north to west).
func _arrow(at: Vector3, way: float, paint: Material) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_normal(Vector3.UP)
	var turn := Basis(Vector3.UP, way)
	for p in [Vector3(-0.07, 0, 0.4), Vector3(-0.07, 0, -0.05), Vector3(0.07, 0, -0.05), Vector3(-0.07, 0, 0.4), Vector3(0.07, 0, -0.05), Vector3(0.07, 0, 0.4),
			Vector3(-0.2, 0, -0.05), Vector3(0, 0, -0.4), Vector3(0.2, 0, -0.05)]:
		tool.add_vertex(turn * p)
	w._mesh(w.commit(tool), at, paint)

# --- The covered walks ------------------------------------------------------------------------

## A covered walk's cream pillar (153052, 153055): thick to waist height under a moulding, slimmer above
## it, in each of its `faces` a tall sunk panel with a brown carved plaque.
func _walk_pillar(x: float, z: float, ceiling: float, faces: Array, size := 0.25) -> void:
	var cream: Material = w.material("stucco", Color("f3ead2"))
	var trim: Material = w.material("plain", Color("f1e9d2"))
	var shade: Material = w.material("plain", Color("cdbf9f"))
	var brown: Material = w.material("plain", Color("94705c"))
	var dark: Material = w.material("plain", Color("664a3d"))
	var waist := COVER_Y + 1.02
	_block(x - size - 0.05, x + size + 0.05, COVER_Y, waist, z - size - 0.05, z + size + 0.05, cream)
	_block(x - size - 0.09, x + size + 0.09, COVER_Y, COVER_Y + 0.14, z - size - 0.09, z + size + 0.09, trim)
	_block(x - size - 0.09, x + size + 0.09, waist, waist + 0.07, z - size - 0.09, z + size + 0.09, trim)
	_block(x - size, x + size, waist + 0.07, ceiling, z - size, z + size, cream)
	_block(x - size - 0.05, x + size + 0.05, ceiling - 0.12, ceiling, z - size - 0.05, z + size + 0.05, trim)
	var y0 := waist + 0.28
	var y1 := ceiling - 0.32
	for way: Vector2 in faces:
		# The panel's frame, the plaque in it, and on the plaque three carved lozenges.
		var out := Vector3(way.x, 0, way.y)
		var across := absf(way.x) > 0.5
		var turn := PI / 2.0 if across else 0.0
		var face := Vector3(x, (y0 + y1) / 2.0, z) + out * size
		w.box(Vector3(0.3, y1 - y0, 0.014), face, shade, turn)
		w.box(Vector3(0.235, y1 - y0 - 0.07, 0.03), face, dark, turn)
		for k in 3:
			var y := lerpf(y0, y1, (k + 0.5) / 3.0)
			w.box(Vector3(0.19, (y1 - y0) / 3.0 - 0.09, 0.044), Vector3(face.x, y, face.z), brown, turn)
			w.box(Vector3(0.08, (y1 - y0) / 3.0 - 0.2, 0.056), Vector3(face.x, y, face.z), dark, turn)
			w.box(Vector3(0.13, 0.05, 0.062), Vector3(face.x, y, face.z), brown, turn)

## A roof slope of old sheets from its low edge (z `low`, y `eave`) to its high one (z `high`, y `ridge`),
## x0 to x1; a dark board along its eave with the rafters' ends under it, boards up both ends.
func _slope(x0: float, x1: float, low: float, eave: float, high: float, ridge: float, sheet: Material, board: Material) -> void:
	var run := high - low
	var length := Vector2(run, ridge - eave).length()
	var tilt := -atan2(ridge - eave, run) if run > 0.0 else atan2(ridge - eave, -run)
	var mid := Vector3((x0 + x1) / 2.0, (eave + ridge) / 2.0, (low + high) / 2.0)
	w.box(Vector3(x1 - x0, 0.045, length), mid + Vector3(0, 0.16, 0), sheet, 0.0, tilt)
	w.box(Vector3(x1 - x0 - 0.1, 0.05, length - 0.06), mid + Vector3(0, 0.11, 0), board, 0.0, tilt)
	for x in [x0 + 0.03, x1 - 0.03]:
		w.box(Vector3(0.06, 0.2, length), Vector3(x, mid.y + 0.08, mid.z), board, 0.0, tilt)
	_block(x0, x1, eave - 0.03, eave + 0.16, minf(low, low + signf(run) * 0.05), maxf(low, low + signf(run) * 0.05), board)
	var x := x0 + 0.3
	while x < x1:
		w.box(Vector3(0.07, 0.11, 0.5), Vector3(x, eave + 0.02 + 0.25 * absf((ridge - eave) / run), low + signf(run) * 0.3), board, 0.0, tilt)
		x += 0.6

## The Main Gate covered walk along the fence (153052): its floor of pale concrete with a white X in
## every bay, a step up from the road at its east end; cream pillars with brown carved plaques along the
## inner row and the fence's row, cream beams over both and across every pair; over them a dark slatted
## ceiling and one long slope of old red-brown sheets, high along the garden and low at the fence, with
## its rafters' ends under a dark board, and at the west end the pavilion with its hipped terracotta
## roof (the fade group: the roofs, the ceiling and the fence's row hide while the student is under
## them, the garden row and the beams stay); stone benches against the fence.
func _south_walk() -> void:
	var floor: Material = w.worn("broomed", Color("f2e6d6"))
	var line: Material = w.worn("washed", Color("fffaf0"))
	var trim: Material = w.material("stucco", Color("f3ead2"))
	var stone: Material = w.worn("washed", Color("d9d3c8"))
	_block(WEST, EAST, ROAD_Y - 0.2, COVER_Y, SOUTH_WALK.x, FENCE_Z - 0.3, floor)
	var bays := _south_pillars()
	for i in bays.size() - 1:
		var a: float = bays[i]
		var b: float = bays[i + 1]
		for corner in [[Vector2(a, SOUTH_WALK.x + 0.5), Vector2(b, SOUTH_WALK.y - 0.3)], [Vector2(a, SOUTH_WALK.y - 0.3), Vector2(b, SOUTH_WALK.x + 0.5)]]:
			var p: Vector2 = corner[0]
			var q: Vector2 = corner[1]
			var mid := (p + q) / 2.0
			w.box(Vector3(0.3, 0.006, p.distance_to(q)), Vector3(mid.x, COVER_Y + 0.003, mid.y), line, atan2(q.x - p.x, q.y - p.y))
	for x in bays:
		_walk_pillar(x, SOUTH_ROW, SOUTH_CEILING, [Vector2(0, -1), Vector2(0, 1), Vector2(1, 0)])
		_block(x - 0.16, x + 0.16, SOUTH_CEILING + 0.02, SOUTH_CEILING + 0.3, SOUTH_ROW, FENCE_CUT - 0.05, trim)
	_block(WEST + 0.1, EAST - 0.05, SOUTH_CEILING, SOUTH_CEILING + 0.33, SOUTH_ROW - 0.2, SOUTH_ROW + 0.2, trim)
	for x0 in range(bays.size() - 1):
		var mid: float = (bays[x0] + bays[x0 + 1]) / 2.0
		if x0 % 2 == 0 and mid < EAST - 2.0:
			_block(mid - 0.9, mid + 0.9, COVER_Y + 0.38, COVER_Y + 0.48, SOUTH_OUTER - 0.62, SOUTH_OUTER - 0.18, stone)
			for end in [-0.65, 0.65]:
				_block(mid + end - 0.12, mid + end + 0.12, COVER_Y, COVER_Y + 0.38, SOUTH_OUTER - 0.55, SOUTH_OUTER - 0.25, stone)
	# The step up from the road at the east end, its edge yellow.
	_block(EAST - 0.03, EAST + 0.02, ROAD_Y, COVER_Y + 0.003, SOUTH_WALK.x, FENCE_Z - 0.3, w.material("plain", Color("e3b733")))
	# The ceiling, the roofs and the fence's row of pillars with its beam: the fade group.
	var roof := Node3D.new()
	roof.name = SOUTH_ROOF
	w.root.add_child(roof)
	var saved: Node3D = w.root
	w._flush()
	w.root = roof
	var slat: Material = w.material("plain", Color("2c2723"))
	var x_start := WEST + PAVILION_W
	var x := x_start + 0.15
	while x < EAST:
		_block(x - 0.05, x + 0.05, SOUTH_CEILING + 0.34, SOUTH_CEILING + 0.42, SOUTH_ROW - 0.2, SOUTH_OUTER + 0.2, slat)
		x += 0.3
	for bx in bays:
		_walk_pillar(bx, SOUTH_OUTER, SOUTH_CEILING, [Vector2(0, -1), Vector2(1, 0)])
		_block(bx - 0.16, bx + 0.16, SOUTH_CEILING + 0.02, SOUTH_CEILING + 0.3, FENCE_CUT - 0.05, SOUTH_OUTER, trim)
	_block(WEST + 0.1, EAST - 0.05, SOUTH_CEILING, SOUTH_CEILING + 0.33, SOUTH_OUTER - 0.2, SOUTH_OUTER + 0.2, trim)
	var board: Material = w.material("wood", Color("6b5046"))
	_slope(x_start, EAST + 0.5, SOUTH_OUTER + 0.55, SOUTH_CEILING + 0.4, SOUTH_ROW - 0.75, SOUTH_CEILING + 1.0, w.material("sheet", Color("d8c4bb")), board)
	# Its high side over the garden: the board, the rafters' ends, and the trellis hung under them.
	_block(x_start, EAST + 0.5, SOUTH_CEILING + 0.93, SOUTH_CEILING + 1.13, SOUTH_ROW - 0.8, SOUTH_ROW - 0.74, board)
	_block(x_start, EAST - 0.05, SOUTH_CEILING + 0.33, SOUTH_CEILING + 0.95, SOUTH_ROW - 0.03, SOUTH_ROW + 0.03, board)
	x = x_start + 0.3
	while x < EAST + 0.4:
		_block(x - 0.04, x + 0.04, SOUTH_CEILING + 0.82, SOUTH_CEILING + 0.95, SOUTH_ROW - 0.72, SOUTH_ROW - 0.03, board)
		x += 0.6
	for k in 4:
		var y := SOUTH_CEILING + 0.4 + k * 0.13
		_block(x_start, EAST - 0.05, y - 0.012, y + 0.012, SOUTH_ROW - 0.24, SOUTH_ROW - 0.215, board)
	for bx in bays:
		if bx > x_start:
			_block(bx - 0.15, bx + 0.15, SOUTH_CEILING + 0.27, SOUTH_CEILING + 0.33, (SOUTH_ROW + SOUTH_OUTER) / 2.0 - 0.15, (SOUTH_ROW + SOUTH_OUTER) / 2.0 + 0.15, w.glow(Color("fff1d6"), 0.15, 2.0))
	_hip_roof(Rect2(WEST - 0.3, SOUTH_ROW - 0.8, PAVILION_W + 0.6, SOUTH_OUTER - SOUTH_ROW + 1.4), SOUTH_CEILING + 0.4, 1.6)
	_block(WEST, WEST + PAVILION_W, SOUTH_CEILING + 0.3, SOUTH_CEILING + 0.4, SOUTH_ROW - 0.25, SOUTH_OUTER + 0.25, trim)
	w._flush()
	w.root = saved

## The inner row's pillars along the covered walk (x), every SOUTH_BAY from the east end.
static func _south_pillars() -> Array[float]:
	var xs: Array[float] = []
	var x := EAST - 0.3
	while x > WEST + 0.3:
		xs.push_front(x)
		x -= SOUTH_BAY
	xs.push_front(WEST + 0.35)
	return xs

## A hipped roof over a rectangle (x, z), its eaves at `eave`, `rise` high, terracotta tiles unless
## given another material.
func _hip_roof(area: Rect2, eave: float, rise: float, covering: Material = null) -> void:
	var tile: Material = covering if covering else w.material("tile", Color("b45b3b"))
	var lo := area.position
	var hi := area.end
	var half := minf(area.size.x, area.size.y) / 2.0
	var along_x := area.size.x >= area.size.y
	var ra: Vector3
	var rb: Vector3
	if along_x:
		ra = Vector3(lo.x + half, eave + rise, (lo.y + hi.y) / 2.0)
		rb = Vector3(hi.x - half, eave + rise, (lo.y + hi.y) / 2.0)
	else:
		ra = Vector3((lo.x + hi.x) / 2.0, eave + rise, lo.y + half)
		rb = Vector3((lo.x + hi.x) / 2.0, eave + rise, hi.y - half)
	var c0 := Vector3(lo.x, eave, lo.y)
	var c1 := Vector3(hi.x, eave, lo.y)
	var c2 := Vector3(hi.x, eave, hi.y)
	var c3 := Vector3(lo.x, eave, hi.y)
	var faces: Array
	if along_x:
		faces = [[c0, c1, rb, ra], [c1, c2, rb], [c2, c3, ra, rb], [c3, c0, ra]]
	else:
		faces = [[c0, c1, ra], [c1, c2, rb, ra], [c2, c3, rb], [c3, c0, ra, rb]]
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for face in faces:
		var points: Array = face
		var p0: Vector3 = points[0]
		var p1: Vector3 = points[1]
		var p2: Vector3 = points[2]
		var normal: Vector3 = (p1 - p0).cross(p2 - p0).normalized()
		# (Godot's front faces run clockwise: against the normal's own turn)
		var flip := normal.y > 0.0
		if not flip:
			normal = -normal
		for i in range(1, points.size() - 1):
			var tri := [points[0], points[i], points[i + 1]]
			if flip:
				tri = [points[0], points[i + 1], points[i]]
			for v in tri:
				tool.set_normal(normal)
				tool.add_vertex(v)
	w._mesh(w.commit(tool), Vector3.ZERO, tile).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	_block(lo.x + 0.35, hi.x - 0.35, eave - 0.06, eave, lo.y + 0.35, hi.y - 0.35, w.material("stucco", Color("efe7d2")))

## The fence on Holy Angel Avenue from the corner to the car gate: a low cream wall, cream piers
## every three metres (the covered walk's outer pillars stand just inside it), iron bars with rings.
func _avenue_fence() -> void:
	var count := maxi(1, roundi((CAR_WEST.x - WEST) / FENCE_STEP))
	for k in count:
		var x0: float = lerpf(WEST, CAR_WEST.x, float(k) / count)
		var x1: float = lerpf(WEST, CAR_WEST.x, float(k + 1) / count)
		_block(x0, x1, ROAD_Y - 0.1, 0.55, FENCE_Z - 0.05, FENCE_Z + 0.3, w.material("stucco", Color("ece0bf")))
		_block(x0, x1, 0.55, 0.62, FENCE_Z - 0.08, FENCE_Z + 0.33, w.material("plain", Color("f1e9d2")))
		_iron_line(Vector2(x0 + 0.25, FENCE_Z + 0.12), Vector2(x1 - 0.25, FENCE_Z + 0.12), 0.62, 2.35, 0.16)
		if k > 0:
			_pier(Vector2(x0, FENCE_Z + 0.12), 0.26, 2.75)

## The Guardian Angel car gate across the road by Rotonda 2 where it meets the avenue: a cream pier
## on the fence's corner (the side gate fence's last pier is the other), the iron gate closed.
func _car_gate() -> void:
	_pier(CAR_WEST, 0.35, 2.9)
	var a := CAR_WEST + (SideGate.FENCE_A - CAR_WEST).normalized() * 0.4
	var b := SideGate.FENCE_A - (SideGate.FENCE_A - CAR_WEST).normalized() * 0.3
	_iron_line(a, b, ROAD_Y + 0.08, 2.45, 0.14)
	w.rod(Vector3(a.x, ROAD_Y + 0.08, a.y), Vector3(b.x, ROAD_Y + 0.08, b.y), 0.035, Color("1f2022"))

## The black swing gate at the covered walk's east end (153045): a white pier with its plaque, the
## leaf hung from it and folded open towards the road, its top sweeping up from the hinge in an S to
## its free end, rings between its curved rails and in a band across its middle, spear tips.
func _swing_gate() -> void:
	var white: Material = w.material("stucco", Color("f1eee6"))
	_block(SWING_HINGE.x - 0.55, SWING_HINGE.x + 0.05, ROAD_Y, 2.9, SWING_HINGE.y - 0.05, SWING_HINGE.y + 0.55, white)
	_block(SWING_HINGE.x - 0.6, SWING_HINGE.x + 0.1, 2.9, 3.05, SWING_HINGE.y - 0.1, SWING_HINGE.y + 0.6, w.material("plain", Color("f6f4ee")))
	_block(SWING_HINGE.x + 0.05, SWING_HINGE.x + 0.07, 1.0, 1.9, SWING_HINGE.y + 0.1, SWING_HINGE.y + 0.42, w.material("plain", Color("4a3f36")))
	var a := SWING_HINGE + Vector2(0.12, -0.05)
	var b := a + Vector2(cos(SWING_OPEN), -sin(SWING_OPEN)) * 2.7
	_curved_iron(a, b, ROAD_Y + 0.08, func(t: float) -> float: return lerpf(2.45, 3.25, smoothstep(0.05, 0.95, t)), 0.135, 1.5)

## The hatched crossing on the road by Rotonda 2 from the steps to the covered walk (153043, 153045):
## bands of rough exposed aggregate across smooth concrete; and the drain grate along the road's east
## edge below the steps.
func _crossing() -> void:
	var rough: Material = w.material("concrete", Color("8f8b82"))
	var x := EAST + 0.35
	while x < NS_EAST - 0.2:
		_block(x - 0.2, x + 0.2, ROAD_Y, ROAD_Y + 0.005, CROSSING.x, CROSSING.y, rough)
		x += 0.75
	var grate: Material = w.material("plain", Color("3b3936"))
	_block(NS_EAST - 0.55, NS_EAST - 0.05, ROAD_Y - 0.01, ROAD_Y + 0.004, CROSSING.x - 3.0, CROSSING.y + 0.8, w.material("metal", Color("6b6a66")))
	var z := CROSSING.x - 2.95
	while z < CROSSING.y + 0.75:
		_block(NS_EAST - 0.53, NS_EAST - 0.07, ROAD_Y, ROAD_Y + 0.008, z - 0.015, z + 0.015, grate)
		z += 0.08
	# A painted arrow on the road at the foot of the steps (153043).
	_block(NS_EAST - 1.6, NS_EAST - 1.3, ROAD_Y, ROAD_Y + 0.005, CROSSING.x + 0.6, CROSSING.x + 1.0, w.material("plain", Color("d9a92b")))

## The four steps from the side gate colonnade's west pavilion down to the road: concrete treads with
## yellow nosings (153043), their cheeks, the landing at their foot.
func _steps() -> void:
	var concrete: Material = w.material("concrete", Color("b6b2a9"))
	var yellow: Material = w.material("plain", Color("e3b733"))
	var turn := SideGate.TURN
	var depth := (STEPS_LX.x - STEPS_LX.y) / RISERS
	var width := STEPS_LZ.y - STEPS_LZ.x
	var mid_lz := (STEPS_LZ.x + STEPS_LZ.y) / 2.0
	for k in RISERS:
		var top: float = SideGate.GATE_Y - (SideGate.GATE_Y - ROAD_Y) * (k + 1) / RISERS
		var lx := STEPS_LX.x - depth * (k + 0.5)
		var at := SideGate.fence_world(lx, mid_lz)
		w.box(Vector3(depth, top - ROAD_Y + 0.2, width + 0.3), Vector3(at.x, (top + ROAD_Y - 0.2) / 2.0, at.y), concrete, turn)
		var nose := SideGate.fence_world(STEPS_LX.x - depth * k - 0.04, mid_lz)
		w.box(Vector3(0.07, 0.012, width + 0.3), Vector3(nose.x, SideGate.GATE_Y - (SideGate.GATE_Y - ROAD_Y) * k / RISERS + 0.004, nose.y), yellow, turn)
	for side in [-1.0, 1.0]:
		var cheek := SideGate.fence_world((STEPS_LX.x + STEPS_LX.y) / 2.0, mid_lz + side * (width / 2.0 + 0.25))
		w.box(Vector3(STEPS_LX.x - STEPS_LX.y, SideGate.GATE_Y - ROAD_Y + 0.25, 0.2), Vector3(cheek.x, (SideGate.GATE_Y + ROAD_Y) / 2.0 + 0.03, cheek.y), yellow, turn)
	var landing := SideGate.fence_world(STEPS_LX.y - 1.1, mid_lz)
	w.box(Vector3(2.2, 0.2, width + 0.5), Vector3(landing.x, ROAD_Y - 0.1, landing.y), w.material("concrete", Color("a9a69e")), turn)

# --- The north: the covered walk, its pavilion and the garden ---------------------------------

## The covered walk along the north side (the "covered shed"; 153055, 153057, and "epiphany begin,
## facing the campus"): cream pillars on both rows with brown carved plaques, cream beams over the rows
## and across every pair, a dark slatted ceiling, a low roof of old red-brown sheets (the "covered shed"
## on the aerial diagram) with its rafters' ends under dark boards; a plain floor of pale tiles; at its
## east end the pavilion, a little taller, under a wide low sheet roof with a red-brown board round it, a
## step up to it from the path across the lawn. The roofs and the ceiling are a fade group (hidden
## while the student is under them; the beams stay).
func _north_walk() -> void:
	var floor: Material = w.material("slab", Color("e4ddd0"))
	var trim: Material = w.material("stucco", Color("f3ead2"))
	_block(NORTH_WEST, PAVILION.end.x, ROAD_Y - 0.2, COVER_Y, NORTH_WALK.x - 0.3, NORTH_WALK.y + 0.3, floor)
	_block(PAVILION.position.x, PAVILION.end.x, ROAD_Y - 0.2, COVER_Y + 0.02, PAVILION.position.y, PAVILION.end.y, floor)
	var xs := _north_pillars()
	for x in xs:
		_walk_pillar(x, NORTH_WALK.x, NORTH_CEILING, [Vector2(0, 1), Vector2(1, 0)])
		_walk_pillar(x, NORTH_WALK.y, NORTH_CEILING, [Vector2(0, 1), Vector2(1, 0)])
		_block(x - 0.16, x + 0.16, NORTH_CEILING + 0.02, NORTH_CEILING + 0.28, NORTH_WALK.x, NORTH_WALK.y, trim)
	for row in [NORTH_WALK.x, NORTH_WALK.y]:
		_block(NORTH_WEST - 0.1, PAVILION.position.x + 0.2, NORTH_CEILING, NORTH_CEILING + 0.3, row - 0.2, row + 0.2, trim)
	# The pavilion's corner pillars, wider, and the beams round it.
	for corner in [PAVILION.position, Vector2(PAVILION.end.x, PAVILION.position.y), PAVILION.end, Vector2(PAVILION.position.x, PAVILION.end.y)]:
		var c: Vector2 = corner + (PAVILION.get_center() - corner).normalized() * 0.42
		_walk_pillar(c.x, c.y, PAVILION_CEILING, [Vector2(0, 1), Vector2(1, 0), Vector2(-1, 0)], 0.31)
	var lo := PAVILION.position
	var hi := PAVILION.end
	for z in [lo.y + 0.1, hi.y - 0.5]:
		_block(lo.x, hi.x, PAVILION_CEILING, PAVILION_CEILING + 0.38, z, z + 0.4, trim)
	for x in [lo.x + 0.1, hi.x - 0.5]:
		_block(x, x + 0.4, PAVILION_CEILING + 0.01, PAVILION_CEILING + 0.37, lo.y + 0.12, hi.y - 0.12, trim)
	var roof := Node3D.new()
	roof.name = NORTH_ROOF
	w.root.add_child(roof)
	var saved: Node3D = w.root
	w._flush()
	w.root = roof
	var slat: Material = w.material("plain", Color("2c2723"))
	var x := NORTH_WEST + 0.15
	while x < PAVILION.position.x:
		_block(x - 0.05, x + 0.05, NORTH_CEILING + 0.31, NORTH_CEILING + 0.38, NORTH_WALK.x - 0.2, NORTH_WALK.y + 0.2, slat)
		x += 0.3
	var board: Material = w.material("wood", Color("6b5046"))
	var sheet: Material = w.material("sheet", Color("d8c4bb"))
	var ridge := (NORTH_WALK.x + NORTH_WALK.y) / 2.0
	_slope(NORTH_WEST - 0.5, PAVILION.position.x + 0.1, NORTH_WALK.y + 0.75, NORTH_CEILING + 0.32, ridge, NORTH_CEILING + 0.86, sheet, board)
	_slope(NORTH_WEST - 0.5, PAVILION.position.x + 0.1, NORTH_WALK.x - 0.75, NORTH_CEILING + 0.32, ridge, NORTH_CEILING + 0.86, sheet, board)
	_block(NORTH_WEST - 0.5, PAVILION.position.x + 0.1, NORTH_CEILING + 1.0, NORTH_CEILING + 1.07, ridge - 0.12, ridge + 0.12, sheet)
	for px in xs:
		_block(px + 1.5, px + 1.8, NORTH_CEILING + 0.25, NORTH_CEILING + 0.31, ridge - 0.15, ridge + 0.15, w.glow(Color("fff1d6"), 0.15, 2.0))
	# The pavilion's roof: boards round its eaves, the low sheet roof over them.
	var eaves := PAVILION.grow(0.75)
	var red: Material = w.material("wood", Color("a0604c"))
	_block(lo.x, hi.x, PAVILION_CEILING + 0.36, PAVILION_CEILING + 0.42, lo.y, hi.y, slat)
	for z in [eaves.position.y, eaves.end.y - 0.06]:
		_block(eaves.position.x, eaves.end.x, PAVILION_CEILING + 0.38, PAVILION_CEILING + 0.6, z, z + 0.06, red)
	for ex in [eaves.position.x, eaves.end.x - 0.06]:
		_block(ex, ex + 0.06, PAVILION_CEILING + 0.38, PAVILION_CEILING + 0.6, eaves.position.y + 0.06, eaves.end.y - 0.06, red)
	_hip_roof(eaves, PAVILION_CEILING + 0.6, 0.85, sheet)
	w._flush()
	w.root = saved
	# The path across the lawn from the curb walk's east end to the pavilion.
	_block(NORTH_PATH.position.x, NORTH_PATH.end.x, ROAD_Y - 0.2, NORTH_PATH_Y, NORTH_PATH.end.y - 9.6 + 0.7, NORTH_PATH.end.y, w.material("concrete", Color("b9b5ac")))

## The north row's pillars (x), every NORTH_BAY from the pavilion westward.
static func _north_pillars() -> Array[float]:
	var xs: Array[float] = []
	var x := PAVILION.position.x - 0.3
	while x > NORTH_WEST + 0.2:
		xs.push_front(x)
		x -= NORTH_BAY
	xs.push_front(NORTH_WEST + 0.3)
	return xs

## The garden between the covered walk and the north lawn: dark earth beds edged in concrete, with
## the clumps of broad dark leaves (birds of paradise, heliconias; 153055) and lower shrubs.
func _north_garden() -> void:
	var earth: Material = w.material("dirt", Color("6b5a45"))
	_rect(NORTH_WEST, PAVILION.position.x - 0.4, NORTH_GARDEN, AXIS - LAWN_OUT, LAWN_Y + 0.01, earth)
	var kerb: Material = w.material("concrete", Color("c3beb3"))
	_block(NORTH_WEST, PAVILION.position.x - 0.4, LAWN_Y - 0.1, LAWN_Y + 0.14, NORTH_GARDEN - 0.06, NORTH_GARDEN + 0.06, kerb)

## The north garden's plants (a fade group of their own) and the trees among them.
func _north_green() -> void:
	for i in NORTH_TREES.size():
		var t: Vector3 = NORTH_TREES[i]
		w._spreading_tree(Vector3(t.x, LAWN_Y, t.y), t.z, 7950 + i, w.SHADE_GREENS)
	var random := RandomNumberGenerator.new()
	random.seed = 7710
	# Three staggered rows of strap leaves, the tallest at the back, open where the path crosses.
	var places := []
	for row in 3:
		var x := NORTH_WEST + 0.7 + row * 0.35
		while x < PAVILION.position.x - 0.7:
			if absf(x - NORTH_PATH.get_center().x) > 1.7:
				places.append([Vector3(x, LAWN_Y, NORTH_GARDEN + 0.75 + row * 0.95 + random.randf_range(-0.25, 0.25)), random.randf_range(0.8, 1.1) * (1.08 - row * 0.12)])
			x += random.randf_range(0.55, 0.85)
	w._strap_bed(places, 1.9, 1.35, 7711)
	# Low flowering bushes here and there along the front of the bed (153055).
	var flowers: Array[Color] = [Color("35502a"), Color("4f7434"), Color("7b9a3e"), Color("d08a2c"), Color("e6c24a")]
	var x := NORTH_WEST + 2.2
	var k := 0
	while x < PAVILION.position.x - 1.2:
		if absf(x - NORTH_PATH.get_center().x) > 2.0:
			w._bush(Vector3(x, LAWN_Y, AXIS - LAWN_OUT - 0.55), Vector3(random.randf_range(0.9, 1.5), random.randf_range(0.5, 0.7), 0.8), 7800 + k, flowers if k % 3 == 1 else w.BUSH_GREENS)
		x += random.randf_range(2.4, 4.2)
		k += 1

# --- Trees and the things on the lawns ---------------------------------------------------------

## The big shade trees in the south garden (153045, 153052, 153054), under them wild bushes and strap
## leaves; the leaves fallen from them and from the north garden's.
func _trees() -> void:
	for i in SOUTH_TREES.size():
		var t: Vector3 = SOUTH_TREES[i]
		w._spreading_tree(Vector3(t.x, LAWN_Y, t.y), t.z, 7900 + i, w.SUNNY_GREENS)
	var random := RandomNumberGenerator.new()
	random.seed = 7990
	var straps := []
	var x := WEST + 4.0
	var k := 0
	while x < EAST - 1.8:
		if absf(x - TRUNK.x) > 3.4 and absf(x - MEMORARE.x) > 1.3 and absf(x - BIRDBATH.x) > 0.9:
			var z := random.randf_range(SOUTH_GARDEN + 0.7, PATH_N - 0.8)
			if k % 4 == 3:
				for n in 3:
					straps.append([Vector3(x + (n - 1) * 0.55, LAWN_Y, z + (n % 2) * 0.4), random.randf_range(0.65, 0.85)])
			else:
				w._bush(Vector3(x, LAWN_Y, z), Vector3(random.randf_range(1.3, 2.3), random.randf_range(0.8, 1.2), random.randf_range(1.0, 1.4)), 7991 + k)
		x += random.randf_range(2.0, 3.2)
		k += 1
	w._strap_bed(straps, 1.5, 1.2, 7721)
	_fallen()
	_tufts()

## Fallen leaves: round the feet of the trees, gathered along the kerbs and in the planted gutter by
## the road, a few blown over the paving (153052, 153054).
func _fallen() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 7650
	var places: Array[Vector3] = []
	var lie := func(x: float, z: float) -> void:
		if x < WEST + 0.6 or x > NS_EAST - 0.1 or z > FENCE_Z - 0.4 or in_north_walk(x, z) or in_south_walk(x, z):
			return
		var y := floor_height(x, z)
		places.append(Vector3(x, (LAWN_Y + 0.035 if is_nan(y) else y + 0.014), z))
	for trees in [SOUTH_TREES, NORTH_TREES]:
		for t: Vector3 in trees:
			for i in 34:
				var a := random.randf() * TAU
				var r := pow(random.randf(), 0.7) * t.z * 0.42
				lie.call(t.x + cos(a) * r, t.y + sin(a) * r)
	for i in 150:
		lie.call(EAST - 0.45 + random.randf_range(-0.22, 0.22) if i % 3 else EAST + absf(random.randfn(0.0, 0.5)), random.randf_range(AXIS + CURB_OUT + 0.8, PATH_N + 0.4))
	for side in [-1.0, 1.0]:
		for i in 60:
			lie.call(random.randf_range(WEST + 2.0, EAST - 1.0), AXIS + side * (ROAD_HALF - absf(random.randfn(0.0, 0.25)) - 0.03))
		for i in 36:
			lie.call(random.randf_range(WEST + 2.0, EAST - 1.0), AXIS + side * (CURB_OUT - 0.2 - absf(random.randfn(0.0, 0.35))))
	w._litter(places, 7651)

## Short grass standing out of the lawns, thickest along their kerbs and round the pedestals.
func _tufts() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 7670
	var spots: Array[Transform3D] = []
	for i in 620:
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := random.randf_range(WEST + 0.8, CURB_EAST - 1.9)
		var out := random.randf_range(CURB_OUT + 0.2, LAWN_OUT - 0.25)
		if i % 3 == 0:
			out = CURB_OUT + 0.22 if i % 2 == 0 else LAWN_OUT - 0.28
		var clear := true
		for px in ANGELS_X:
			clear = clear and not (absf(x - px) < 1.0 and absf(out - PEDESTAL_OUT) < 1.0)
		for bx in BENCHES_X:
			clear = clear and not (absf(x - bx) < 1.4 and absf(out - BENCH_OUT) < 0.75)
		if clear:
			var size := random.randf_range(0.35, 0.62)
			spots.append(Transform3D(Basis(Vector3.UP, random.randf() * PI).scaled(Vector3(size, size * random.randf_range(0.7, 1.1), size)), Vector3(x, LAWN_Y + 0.02, AXIS + side * out)))
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	var card: Vector2 = w.TUFT_CARDS[w.Tuft.CLUMP]
	multi.mesh = w._cards(card.x, card.y, 0.0, 2)
	multi.instance_count = spots.size()
	for i in spots.size():
		multi.set_instance_transform(i, spots[i])
	var tufts := MultiMeshInstance3D.new()
	tufts.multimesh = multi
	tufts.material_override = w._grass_material(w.Tuft.CLUMP)
	tufts.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.root.add_child(tufts)

## The old fallen trunk on the south lawn by the east end, its roots at one end (153052, 153054).
func _fallen_trunk() -> void:
	var bark := Color("4a3d30")
	var a := Vector3(TRUNK.x - 2.8, LAWN_Y + 0.32, TRUNK.y + 0.1)
	var b := Vector3(TRUNK.x + 2.8, LAWN_Y + 0.26, TRUNK.y - 0.15)
	w.rod(a, b, 0.36, bark)
	for k in 5:
		var angle := TAU * k / 5.0
		var root := a + Vector3(-0.35, sin(angle) * 0.3, cos(angle) * 0.35)
		w.rod(a, root + Vector3(-0.3, 0.0, cos(angle) * 0.25), 0.1, bark)
	w.rod(b, b + Vector3(0.8, 0.25, -0.3), 0.12, bark)

## The Memorare stone: a tall rough granite slab on a base with a dark bronze plaque on its face
## to the road (the plaque's words are not readable in the photos).
func _memorare() -> void:
	var granite: Material = w.material("concrete", Color("8d8a84"))
	var at := MEMORARE
	_block(at.x - 0.75, at.x + 0.75, LAWN_Y, LAWN_Y + 0.25, at.y - 0.45, at.y + 0.45, w.material("concrete", Color("b9b4aa")))
	_block(at.x - 0.55, at.x + 0.55, LAWN_Y + 0.25, LAWN_Y + 2.2, at.y - 0.25, at.y + 0.25, granite)
	_block(at.x - 0.45, at.x + 0.4, LAWN_Y + 2.2, LAWN_Y + 2.45, at.y - 0.22, at.y + 0.22, granite)
	_block(at.x - 0.38, at.x + 0.38, LAWN_Y + 1.0, LAWN_Y + 1.9, at.y - 0.27, at.y - 0.25, w.material("plain", Color("3e3428")))

## The stone birdbath under the trees, and the galvanised box on the south lawn's kerb (153054).
func _lawn_things() -> void:
	var stone: Material = w.material("concrete", Color("b8b2a5"))
	var at := Vector3(BIRDBATH.x, LAWN_Y, BIRDBATH.y)
	_cylinder(0.22, 0.12, at + Vector3(0, 0.06, 0), stone, 10)
	_cylinder(0.09, 0.85, at + Vector3(0, 0.55, 0), stone, 8, 0.07)
	_cylinder(0.32, 0.12, at + Vector3(0, 1.02, 0), stone, 12, 0.36)
	# The box on its short legs over the gutter, scuffed, its lid a little proud (153055).
	var box := BOX
	_block(box.x - 0.24, box.x + 0.24, LAWN_Y + 0.16, LAWN_Y + 0.62, box.y - 0.72, box.y + 0.72, w.material("metal", Color("c2cdd2")))
	_block(box.x - 0.27, box.x + 0.27, LAWN_Y + 0.62, LAWN_Y + 0.67, box.y - 0.75, box.y + 0.75, w.material("metal", Color("d8e0e3")))
	for dz in [-0.6, 0.6]:
		_block(box.x - 0.2, box.x + 0.2, ROAD_Y, LAWN_Y + 0.16, box.y + dz - 0.03, box.y + dz + 0.03, w.material("plain", Color("5b6063")))
