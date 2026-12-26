extends RefCounted
## HAU Boulevard, the "middle road": the divided road between PGN (north) and the Main
## Building (DJDN) and MGN (south), from the boulevard photos (assets/images/buildings/
## hau boulevard/, kept local: they show people), Sean's labelled aerial (the dark orange
## walks, the light orange covered walkways, the black crossings) and the campus aerial.
## It runs straight west from the loop's west road to the angel fountain at its head.
##
## Across it, from PGN to the Main Building, the same on both sides of the median:
##   planter at the building | covered walkway: cream 60 cm tiles under a white slatted
##   roof on two rows of terracotta block pillars, granite benches | concrete edging |
##   shrub strip: red-tipped shrubs, shade trees, the bins | open walk: red octagon
##   pavers, bronze lampposts with two lanterns and a banner | hedge strip: a clipped
##   hedge and tall white poles | one lane, one car wide | grass median: concrete urns,
##   round topiary, tall poles.
## Yellow zebras cross at the mouth and three times along it, through paved gaps in the
## strips and the median, so each crossing joins the two covered walkways. At the mouth
## the open walks widen into paved plazas; at the west end the lanes run onto a round
## apron round the angel fountain (from "SFJ AND FOUNTAIN SIDE VIEW.jpg").
##
## Built straight in world coordinates (the plots either side are square to x). The
## widths are read off the photos (tiles, pavers, a car per lane) and fit the 30.6 m
## between PGN's and the Main Building's faces; plan.ts moves those plots to make room.

const Kit := preload("res://campus_kit.gd")
const StudentCenter := preload("res://areas/student_center.gd")

## Where the boulevard's surfaces meet the loop's carriageway (its west kerb face is at
## x -62); east of EAST_X is the loop's own sidewalk, opened across the lanes (roads.gd).
const MOUTH_X := -61.9
const EAST_X := -63.6
## The paved plazas at the mouth: no hedge or shrub strip east of here.
const PLAZA_X := -69.0
## The walks, strips and hedges end here; the lanes run on onto the fountain's apron.
const END_X := -157.5
const LANE_END_X := -158.5
## The shrub strips stop short of END_X, so the covered walkways open onto the walks.
const SHRUB_WEST := -152.6
## The median's noses (east, past the mouth's zebra; west, at the apron).
const NOSE_E := -69.6
const NOSE_W := -155.8
## Where the north planter opens onto PGN's lane along its west end (x from..to, areas/pgn.gd).
const PGN_LANE := Vector2(-137.0, -131.2)
## The bands across the road (world z, from..to), north to south, about the centre line.
const CENTRE := 64.6
const FACE_N := 49.3
const WALK_N := Vector2(50.1, 53.6)
const EDGE_N := Vector2(53.6, 53.9)
const SHRUB_N := Vector2(53.9, 55.7)
const PAVE_N := Vector2(55.7, 58.7)
const HEDGE_N := Vector2(58.7, 60.2)
const LANE_N := Vector2(60.2, 63.8)
const MEDIAN := Vector2(63.8, 65.4)
const LANE_S := Vector2(65.4, 69.0)
const HEDGE_S := Vector2(69.0, 70.5)
const PAVE_S := Vector2(70.5, 73.5)
const SHRUB_S := Vector2(73.5, 75.3)
const EDGE_S := Vector2(75.3, 75.6)
const WALK_S := Vector2(75.6, 79.1)
const FACE_S := 79.9
## Pedestrian crossings (x from..to), from the black marks on the aerial: the mouth, the
## Main Building's courtyard gate (the plan's courtyardGate), and two further west.
const CROSSINGS: Array[Vector2] = [Vector2(-69.0, -66.0), Vector2(-107.5, -104.5), Vector2(-131.5, -128.5), Vector2(-146.5, -143.5)]
## The angel fountain on the centre line at the west end (the plan's rotunda, x -165.6),
## the round apron the lanes loop round, and the basin.
const FOUNTAIN := Vector2(-165.6, 64.6)
const APRON := 11.5
const BASIN := 2.9
## The fountain's statue group, a model from Blender (tools/blender/angel_fountain.py): its file, the
## node's name, and how far its feet stand over the plinth's top (its rock sinks into the plinth).
const STATUE_MODEL := "res://models/angel_fountain.glb"
const STATUE_NAME := "AngelFountainStatue"
const STATUE_LIFT := 0.3
## The covered walkways: two rows of pillars 3.0 m apart (front at the road side), a bay
## of 3.2 m, the roof's extent, the floor's height and the beams' underside (the
## cutaway's ceiling).
const PILLAR_EAST := -64.9
const PILLARS := 28
const BAY := 3.2
const ROOF_EAST := -64.4
const ROOF_WEST := -151.8
const FRONT_N := 53.35
const BACK_N := 50.35
const FRONT_S := 75.85
const BACK_S := 78.85
const WALK_Y := 0.0
const CEILING := 3.05
## Under a covered walkway the camera's near plane cuts this far in front of its middle:
## inside the front pillars' inner face by the plane's lean down to the floor, so the whole
## road-side row falls away and the student stays.
const CUT_OFFSET := 0.85
## The nodes holding each side above the ground (its walkway's roof and pillars, its
## trees, lampposts and poles): the camera faces one side across the road from over the
## other, so aps.gd fades the near side out (shadows stay).
const NORTH_GROUP := "MiddleRoadNorth"
const SOUTH_GROUP := "MiddleRoadSouth"
## Kerb half-width either side of a kerb line.
const KERB := 0.135
## The plaza's corner on MGN's side ("mgn rightside to sidewalk.jpg"): the kerb curves from
## the west road round into the south lane (radius CORNER_R, painted yellow), and the red
## pavers run on over the west road's sidewalk down to MGN's north entrance (to PAVED_TO).
const LOOP_KERB_X := -62.0
const CORNER_R := 2.5
const CORNER := Vector2(LOOP_KERB_X - CORNER_R, LANE_S.y + CORNER_R)
const PAVED_TO := 82.4
## Lampposts in the open walks, every four bays; tall white poles in the hedge strips
## between them, and in the median.
const LAMP_EAST := -72.1
const LAMP_STEP := 12.8
## The bins (in the shrub strips at the walk's edge) and the urns on the walks.
const BINS: Array[Vector2] = [Vector2(-73.4, 55.2), Vector2(-118.6, 55.2), Vector2(-92.2, 74.0), Vector2(-137.4, 74.0)]
const URNS: Array[Vector2] = [Vector2(-108.2, 56.15), Vector2(-132.2, 56.15), Vector2(-108.2, 73.05), Vector2(-147.2, 73.05)]
## Big terracotta pots with palms on the mouth's plazas.
const POTS: Array[Vector2] = [Vector2(-64.6, 55.0), Vector2(-68.2, 54.6), Vector2(-64.6, 74.2), Vector2(-68.2, 74.6)]

static var _lamps: Array[Vector2] = []

static func _in(v: float, band: Vector2) -> bool:
	return v >= band.x and v <= band.y

static func in_crossing(x: float) -> bool:
	for crossing in CROSSINGS:
		if x >= crossing.x and x <= crossing.y:
			return true
	return false

static func on_apron(x: float, z: float) -> bool:
	return Vector2(x, z).distance_to(FOUNTAIN) <= APRON

static func in_pgn_lane(x: float) -> bool:
	return x >= PGN_LANE.x and x <= PGN_LANE.y

static func in_median(x: float) -> bool:
	return x <= NOSE_E and x >= NOSE_W and not in_crossing(x)

## Ground the student may stand on: the whole width between the two buildings' planters
## from the mouth to END_X, the lanes across the west road's sidewalk, and the apron.
## blocked() then takes out the planters, strips, median, pillars and props.
## In the corner's square but outside its curve: the lane's road surface.
static func in_corner_road(x: float, z: float) -> bool:
	return x <= LOOP_KERB_X + 0.2 and x >= CORNER.x and z >= LANE_S.y and z <= CORNER.y 		and Vector2(x, z).distance_to(CORNER) > CORNER_R + KERB

static func walkable(x: float, z: float) -> bool:
	if in_corner_road(x, z):
		return true
	if x > MOUTH_X:
		return false
	if x >= END_X and x <= EAST_X:
		return z >= FACE_N and z <= FACE_S
	if x > EAST_X:
		return z >= LANE_N.x and z <= LANE_S.y
	return on_apron(x, z)

## Every pillar: both rows of both walkways.
static func pillars() -> Array[Vector2]:
	var at: Array[Vector2] = []
	for k in PILLARS:
		for z in [FRONT_N, BACK_N, FRONT_S, BACK_S]:
			at.append(Vector2(PILLAR_EAST - k * BAY, z))
	return at

## The pillar line nearest x (its index along the walkway, clamped).
static func _pillar_x(x: float) -> float:
	return PILLAR_EAST - clampi(roundi((PILLAR_EAST - x) / BAY), 0, PILLARS - 1) * BAY

## The benches: against the back row inside each walkway, in every other bay.
static func benches() -> Array[Vector2]:
	var at: Array[Vector2] = []
	for k in range(0, PILLARS - 1, 2):
		var x := PILLAR_EAST - (k + 0.5) * BAY
		at.append(Vector2(x, BACK_N + 0.48))
		if not StudentCenter.in_opening(x - 0.9) and not StudentCenter.in_opening(x + 0.9):
			at.append(Vector2(x, BACK_S - 0.48))
		if in_pgn_lane(x - 0.9) or in_pgn_lane(x + 0.9):
			at.erase(Vector2(x, BACK_N + 0.48)) # not across the mouth of PGN's lane
	return at

static func lamps() -> Array[Vector2]:
	if _lamps.is_empty():
		var x := LAMP_EAST
		while x > END_X + 2.0:
			if not in_crossing(x) and not in_crossing(x + 1.0) and not in_crossing(x - 1.0):
				_lamps.append(Vector2(x, PAVE_N.y - 0.75))
				_lamps.append(Vector2(x, PAVE_S.x + 0.75))
			x -= LAMP_STEP
	return _lamps

static func blocked(x: float, z: float) -> bool:
	if not walkable(x, z):
		return false
	if Vector2(x, z).distance_to(FOUNTAIN) < BASIN + 0.15:
		return true
	if Vector2(x, z).distance_to(ROUNDABOUT) < 0.45:
		return true
	if x < END_X or x > EAST_X:
		return false
	if z < WALK_N.x and not in_pgn_lane(x) or z > WALK_S.y and not StudentCenter.in_opening(x):
		return true # the planters at the buildings (open into PGN's lane and the Student Center)
	var open := in_crossing(x)
	if not open and x < PLAZA_X:
		if x > SHRUB_WEST and (z > SHRUB_N.x and z < SHRUB_N.y or z > SHRUB_S.x and z < SHRUB_S.y):
			return true # the shrub strips
		if z > HEDGE_N.x and z < HEDGE_N.y - 2.0 * KERB or z > HEDGE_S.x + 2.0 * KERB and z < HEDGE_S.y:
			return true # the hedge strips (their lane kerbs stay walkable)
	if in_median(x) and z > MEDIAN.x + KERB and z < MEDIAN.y - KERB:
		return true
	# The pillars, and the benches between the back pillars.
	if x <= PILLAR_EAST + 0.3 and x >= PILLAR_EAST - (PILLARS - 1) * BAY - 0.3 and absf(x - _pillar_x(x)) < 0.3:
		for row in [FRONT_N, BACK_N, FRONT_S, BACK_S]:
			if absf(z - row) < 0.3:
				return true
	for bench in benches():
		if absf(x - bench.x) < 0.9 and absf(z - bench.y) < 0.25:
			return true
	for lamp in lamps():
		if absf(x - lamp.x) < 0.3 and absf(z - lamp.y) < 0.3:
			return true
	for at in URNS + POTS:
		if Vector2(x, z).distance_to(at) < 0.5:
			return true
	return false

static func floor_height(x: float, z: float) -> float:
	if in_corner_road(x, z):
		return -0.19
	if not walkable(x, z):
		return NAN
	if x < END_X or x > EAST_X:
		return -0.19 # the apron, and the lanes across the west road's sidewalk
	if (_in(z, WALK_N) or _in(z, WALK_S)) and x >= ROOF_WEST:
		return WALK_Y # the covered walkways' tiles
	if z > WALK_S.y and StudentCenter.in_opening(x) or z < WALK_N.x and in_pgn_lane(x):
		return WALK_Y # tiled through the planters' openings
	# The kerb lines: along both lanes' outer edges, and round the median.
	if absf(z - LANE_N.x) < KERB or absf(z - LANE_S.y) < KERB:
		return 0.0
	if in_median(x) and (absf(z - MEDIAN.x) < KERB or absf(z - MEDIAN.y) < KERB):
		return 0.0
	if z > LANE_N.x and z < LANE_S.y:
		if not in_median(x) or z < MEDIAN.x or z > MEDIAN.y:
			if not (in_crossing(x) and x <= NOSE_E and _in(z, MEDIAN)):
				return -0.19 # the lanes
	return -0.04 # the open walks, the plazas and the paved crossings

## How far the camera's boulevard view is on: 1 once off the west road's sidewalk onto
## the boulevard, between the two buildings, out to the fountain; 0 on the loop.
static func view_for(x: float, z: float) -> float:
	return maxf(StudentCenter.view_for(x, z), (1.0 - smoothstep(-66.0, -62.5, x)) * smoothstep(FACE_N - 1.5, FACE_N + 0.5, z) \
		* (1.0 - smoothstep(FACE_S - 0.5, FACE_S + 1.5, z)) * smoothstep(-194.0, -192.0, x))

## How far a view centred on x is the fountain's: 0 along the walks, 1 past their west end.
static func west_end(x: float) -> float:
	return 1.0 - smoothstep(-154.0, -147.0, x)

## Which side the camera faces: 0 north, at PGN's side (the student north of the centre
## line), 1 south, at the Main Building's; crossing the median glides it round.
static func south_for(z: float) -> float:
	return smoothstep(CENTRE - 2.0, CENTRE + 2.0, z)

## 1 under a covered walkway's roof, between its pillar rows; it rises across the last
## half metre inside the front row and the roof's ends, so walking in glides the camera.
static func covered_for(x: float, z: float) -> float:
	var along := (1.0 - smoothstep(ROOF_EAST - 0.6, ROOF_EAST, x)) * smoothstep(ROOF_WEST, ROOF_WEST + 0.6, x)
	var north := (1.0 - smoothstep(FRONT_N - 1.15, FRONT_N - 0.45, z)) * smoothstep(FACE_N - 0.5, FACE_N, z)
	var south := smoothstep(FRONT_S + 0.45, FRONT_S + 1.15, z) * (1.0 - smoothstep(FACE_S, FACE_S + 0.5, z))
	return along * maxf(north, south)

## The spaces the rain stays out of (Atmosphere.shelter): under each covered walkway's roof, from the building's
## face to the sheets' front edge, and 1.1 m over it (drops fall 0.6 m into the space before they go).
static func roofed() -> Array[AABB]:
	var size := Vector3(ROOF_EAST - ROOF_WEST, 5.1, 0.0)
	var out := 0.67 # the sheets, past the front pillars' middle
	return [AABB(Vector3(ROOF_WEST, -0.5, FACE_N), size + Vector3(0, 0, FRONT_N + out - FACE_N)),
		AABB(Vector3(ROOF_WEST, -0.5, FRONT_S - out), size + Vector3(0, 0, FACE_S - FRONT_S + out))]

## The middle line of the covered walkway on the student's side.
static func covered_middle(z: float) -> float:
	return (FRONT_N + BACK_N) / 2.0 if z < CENTRE else (FRONT_S + BACK_S) / 2.0

var w: RefCounted
var kit: Kit

func build(world_builder: RefCounted) -> void:
	w = world_builder
	kit = Kit.new(w)
	w._flush()
	_lanes()
	_paint()
	_walks()
	_kerbs()
	_beds()
	_hedges()
	_planters()
	_benches()
	_props()
	_signs()
	_fountain()
	w._flush()
	_median_planting()
	_open_planting()
	_fallen()
	w._flush()
	# Each side above the ground in its own node, for the camera's fade.
	for north in [true, false]:
		var group := Node3D.new()
		group.name = NORTH_GROUP if north else SOUTH_GROUP
		w.root.add_child(group)
		var saved: Node3D = w.root
		w.root = group
		_covered(north)
		_lampposts(north)
		_poles(north)
		w._flush()
		_trees(north)
		_pots(north)
		_planter_planting(north)
		w._flush()
		w.root = saved

# --- Helpers ------------------------------------------------------------------------------

## A flat rectangle of ground (world x from..to, z from..to).
func _rect(x0: float, x1: float, z0: float, z1: float, y: float, made: Material) -> void:
	w._ground(PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1),
		Vector2(x0, z0), Vector2(x1, z1), Vector2(x0, z1)]), y, made)

## A slab from x0..x1 and z0..z1 (either order) whose top is at `top`.
func _slab(x0: float, x1: float, z0: float, z1: float, top: float, thick: float, made: Material) -> void:
	w.box(Vector3(absf(x1 - x0), thick, absf(z1 - z0)), Vector3((x0 + x1) / 2.0, top - thick / 2.0, (z0 + z1) / 2.0), made)

## The runs of x from east to west that are not crossings, as [east, west] pairs.
static func _runs(east: float, west: float) -> Array:
	var runs := []
	var x0 := east
	for crossing in CROSSINGS:
		if crossing.y > east or crossing.x < west:
			continue
		if x0 - crossing.y > 0.2:
			runs.append([x0, crossing.y])
		x0 = crossing.x
	if x0 - west > 0.2:
		runs.append([x0, west])
	return runs

# --- The road surface -------------------------------------------------------------------

## The lanes' level, and the walks'.
const ROAD_Y := -0.19
const PAVE_Y := -0.04
const YELLOW := Color("f2b632")
const YELLOW_OLD := Color("dcb45e")

func _concrete() -> Material:
	return w.worn("broomed", Color("fbf8f1"))

func _pavers() -> Material:
	return w.worn("octagon")

## The brushed concrete lanes from the loop's kerb to the apron and the apron round the fountain: joints
## across them, a paler gutter along each outer kerb, and down the middle of each lane the long crack
## that wanders the whole way ("much view of the aisle of cars.jpg").
func _lanes() -> void:
	var concrete := _concrete()
	_rect(LANE_END_X, MOUTH_X, LANE_N.x, LANE_S.y, ROAD_Y, concrete)
	kit.ground_ring(FOUNTAIN, 0.0, APRON, ROAD_Y, concrete)
	var joint: Material = w.material("plain", Color("6d6a62"))
	var gutter: Material = w.worn("washed", Color("e2ddd2"))
	for lane in [LANE_N, LANE_S]:
		var x := MOUTH_X - 4.5
		while x > LANE_END_X:
			kit.block(x - 0.011, x + 0.011, ROAD_Y, ROAD_Y + 0.004, lane.x, lane.y, joint)
			x -= 4.5
		var edge: float = lane.x if lane == LANE_N else lane.y
		var inward := 1.0 if lane == LANE_N else -1.0
		var east := MOUTH_X if lane == LANE_N else CORNER.x
		_rect(END_X, east, minf(edge, edge + inward * 0.42), maxf(edge, edge + inward * 0.42), ROAD_Y + 0.006, gutter)
		_rect(END_X, east, edge + inward * 0.42 - 0.011, edge + inward * 0.42 + 0.011, ROAD_Y + 0.008, joint)
		var middle: float = (lane.x + lane.y) / 2.0
		kit.long_crack(Vector2(MOUTH_X - 1.0, middle), Vector2(LANE_END_X - 1.0, middle + inward * 0.3), 0.75, 8300 + int(lane.x), ROAD_Y)
	# The apron: joints out from the basin, and cracks between them.
	for i in 12:
		var a := TAU * (i + 0.5) / 12.0
		var way := Vector2.from_angle(a)
		kit.piece(Vector3(APRON - BASIN - 0.1, 0.004, 0.022), _on_apron(way * (APRON + BASIN) / 2.0, ROAD_Y + 0.002), joint, -a)
	kit.strip(Kit.arc(FOUNTAIN, 7.2), 0.022, ROAD_Y + 0.0045, joint)
	var bounds := Rect2(FOUNTAIN - Vector2(APRON, APRON) * 0.7, Vector2(APRON, APRON) * 1.4)
	for crack in [[Vector2(3.6, -4.4), -0.4, 9, 8311], [Vector2(-4.8, 3.6), 2.2, 8, 8312], [Vector2(2.2, 5.4), 0.7, 8, 8313], [Vector2(-5.4, -3.4), 3.6, 7, 8314]]:
		kit.crack(FOUNTAIN + crack[0], crack[1], crack[2], crack[3], ROAD_Y + 0.001, bounds)

func _on_apron(from_middle: Vector2, y: float) -> Vector3:
	return Vector3(FOUNTAIN.x + from_middle.x, y, FOUNTAIN.y + from_middle.y)

## The road paint, worn through in places: the yellow zebras' close stripes, some gone paler than others
## ("crossroads pgn side before the church.jpg"), an arrow each way in the lanes, and two round the fountain.
func _paint() -> void:
	var fresh := PackedVector2Array()
	var old := PackedVector2Array()
	var random := RandomNumberGenerator.new()
	random.seed = 8320
	for crossing in CROSSINGS:
		for lane in [LANE_N, LANE_S]:
			var z: float = lane.x + 0.34
			while z < lane.y - 0.3:
				var stripe := _quad(crossing.x + 0.12, crossing.y - 0.12, z - 0.1, z + 0.1)
				if random.randf() < 0.36:
					old.append_array(stripe)
				else:
					fresh.append_array(stripe)
				z += 0.36
	for x in [-84.0, -118.0, -139.0, -151.0]:
		for lane in [LANE_N, LANE_S]:
			old.append_array(_arrow(Vector2(x, (lane.x + lane.y) / 2.0), Vector2.LEFT if lane == LANE_N else Vector2.RIGHT, 1.25))
	# (keeping right round the fountain)
	for a in [0.95, 2.6, 4.2]:
		fresh.append_array(_arrow(FOUNTAIN + Vector2.from_angle(a) * 7.0, Vector2.from_angle(a - PI / 2.0), 1.7))
	w._ground(fresh, ROAD_Y + 0.009, w.material("paint", YELLOW))
	w._ground(old, ROAD_Y + 0.009, w.material("paint", YELLOW_OLD))

static func _quad(x0: float, x1: float, z0: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z0), Vector2(x1, z1), Vector2(x0, z1)])

## An arrow's triangles: a short broad tail and a wide head, `long` from end to end.
static func _arrow(at: Vector2, way: Vector2, long: float) -> PackedVector2Array:
	var side := way.orthogonal()
	var put := func(along: float, across: float) -> Vector2: return at + way * along * long + side * across * long
	return PackedVector2Array([put.call(-0.5, -0.13), put.call(0.08, -0.13), put.call(0.08, 0.13), put.call(-0.5, -0.13), put.call(0.08, 0.13), put.call(-0.5, 0.13),
		put.call(0.08, -0.36), put.call(0.5, 0.0), put.call(0.08, 0.36)])

# --- The walks ------------------------------------------------------------------------------

## The walks' surfaces: cream tiles under each roof between two strips of dark pebble wash the pillars
## stand on, bare earth beside them, red octagon pavers on the open walks, across the mouth's plazas,
## through every crossing's gaps and past the roofs' west ends.
func _walks() -> void:
	var tiles: Material = w.worn("slab", Color("fffaf0"))
	var pavers := _pavers()
	var strip: Material = w.worn("washed", Color("a8a49c"))
	var earth: Material = w.worn("dirt", Color("c9b697"))
	for walk in [WALK_N, WALK_S]:
		_slab(EAST_X, ROOF_WEST, walk.x, walk.y, WALK_Y, 0.2, tiles)
		_slab(ROOF_WEST, END_X, walk.x, walk.y, PAVE_Y, 0.16, pavers)
		_slab(EAST_X, ROOF_WEST, walk.x, walk.x + 0.5, WALK_Y + 0.006, 0.05, strip)
		_slab(EAST_X, ROOF_WEST, walk.y - 0.5, walk.y, WALK_Y + 0.006, 0.05, strip)
		_slab(ROOF_WEST + 0.05, ROOF_WEST - 0.25, walk.x, walk.y, WALK_Y + 0.007, 0.05, strip)
	for edge in [EDGE_N, EDGE_S]:
		_slab(EAST_X, END_X, edge.x, edge.y, -0.03, 0.16, earth)
		for crossing in CROSSINGS: # (the pavers run up to the tiles where people cross)
			_slab(crossing.x, crossing.y, edge.x, edge.y, -0.024, 0.16, pavers)
	# (on the south side, the bands in the corner's square start west of it: _corner paves it)
	_slab(EAST_X, END_X, PAVE_N.x, PAVE_N.y, PAVE_Y, 0.16, pavers)
	_slab(CORNER.x, END_X, PAVE_S.x, CORNER.y, PAVE_Y, 0.16, pavers)
	_slab(EAST_X, END_X, CORNER.y, PAVE_S.y, PAVE_Y, 0.16, pavers)
	# The plazas at the mouth: the shrub and hedge bands paved up to the lane's kerb.
	for band in [SHRUB_N, Vector2(HEDGE_N.x, HEDGE_N.y - 2.0 * KERB), SHRUB_S]:
		_slab(EAST_X, PLAZA_X, band.x, band.y, PAVE_Y, 0.16, pavers)
	_slab(CORNER.x, PLAZA_X, HEDGE_S.x + 2.0 * KERB, HEDGE_S.y, PAVE_Y, 0.16, pavers)
	_corner(pavers)
	# The crossings' gaps through the strips and the median, and the walkways' west ends.
	for crossing in CROSSINGS.slice(1):
		for band in [SHRUB_N, Vector2(HEDGE_N.x, HEDGE_N.y - 2.0 * KERB), Vector2(HEDGE_S.x + 2.0 * KERB, HEDGE_S.y), SHRUB_S, MEDIAN]:
			_slab(crossing.x, crossing.y, band.x, band.y, PAVE_Y, 0.16, pavers)
	for shrub in [SHRUB_N, SHRUB_S]:
		_slab(SHRUB_WEST, END_X, shrub.x, shrub.y, PAVE_Y, 0.16, pavers)
	# The mosaic set in the tiles every few bays ("sidewalk 1 beside the main building.jpg").
	var made: StandardMaterial3D = w.material("plain", Color.WHITE).duplicate()
	made.albedo_texture = ImageTexture.create_from_image(_mosaic_picture())
	var sheet := PlaneMesh.new()
	sheet.size = Vector2(1.12, 0.82)
	for k in range(3, PILLARS - 1, 7):
		for middle in [(FRONT_N + BACK_N) / 2.0, (FRONT_S + BACK_S) / 2.0]:
			kit.mesh(sheet, Vector3(PILLAR_EAST - (k + 0.5) * BAY, WALK_Y + 0.007, middle), made)

## The mosaic, a pixel a tessera: a dark green border with a star in each corner, white scrolls along a
## terracotta field, and in the middle a white and green flower in a black frame.
func _mosaic_picture() -> Image:
	var wide := 52
	var high := 38
	var image := Image.create(wide, high, false, Image.FORMAT_RGB8)
	var green := Color("3e5646")
	var red := Color("a24a31")
	var white := Color("ece5d6")
	var black := Color("2c2b29")
	for y in high:
		for x in wide:
			var e := mini(mini(x, wide - 1 - x), mini(y, high - 1 - y))
			var tone := red
			if e == 0 or e == 7:
				tone = black
			elif e < 7:
				var corner := mini(x, wide - 1 - x) < 8 and mini(y, high - 1 - y) < 8
				tone = green if corner else red
				var c := Vector2(mini(x, wide - 1 - x), mini(y, high - 1 - y))
				if corner and (absf(c.x - 4.0) + absf(c.y - 4.0) <= 2.0):
					tone = white
				elif not corner:
					var along := x if mini(y, high - 1 - y) < 8 else y
					if roundi(3.5 + 1.7 * sin(along * 0.78)) == e:
						tone = white
			else:
				var p := Vector2(x - (wide - 1) / 2.0, (y - (high - 1) / 2.0) * 1.25)
				var a := p.angle()
				var petal := absf(cos(a * 2.0))
				var r := p.length()
				if r < 2.2:
					tone = red
				elif r < 3.2:
					tone = black
				elif r < 5.5 + 6.5 * petal:
					tone = white if absf(sin(a * 4.0)) > 0.35 else green
				elif r < 7.0 + 6.5 * petal:
					tone = black
				elif absf(p.x) > 13.0 and int(absf(p.x) + absf(p.y)) % 5 == 0:
					tone = white
			image.set_pixel(x, y, tone.darkened(0.06 if (x * 7 + y * 3) % 5 == 0 else 0.0))
	image.generate_mipmaps()
	return image

## The corner on MGN's side: inside the curve red pavers, outside it the lane's road, the
## curved kerb painted yellow; and the pavers on over the west road's sidewalk to MGN.
func _corner(pavers: Material) -> void:
	var inside := PackedVector2Array()
	var outside := PackedVector2Array()
	var steps := 12
	for k in steps:
		var a0 := PI / 2.0 * k / steps
		var a1 := PI / 2.0 * (k + 1) / steps
		var p0 := CORNER + Vector2(cos(a0), -sin(a0)) * CORNER_R
		var p1 := CORNER + Vector2(cos(a1), -sin(a1)) * CORNER_R
		inside.append_array([CORNER, p0, p1])
		# the road beyond the curve, out to the square's corner at the lanes' kerb lines
		outside.append_array([Vector2(LOOP_KERB_X + 0.2, LANE_S.y), p0, p1])
		var middle := (p0 + p1) / 2.0
		var turn := atan2(-(p1 - p0).y, (p1 - p0).x)
		w.box(Vector3(p0.distance_to(p1) + 0.06, 0.21, 2.0 * KERB), Vector3(middle.x, -0.105, middle.y), _cast(), turn)
		w.box(Vector3(p0.distance_to(p1) + 0.064, 0.2, 2.0 * KERB + 0.008), Vector3(middle.x, -0.096, middle.y), w.material("paint", YELLOW), turn)
	# the square's edges past the curve's ends
	outside.append_array([Vector2(LOOP_KERB_X + 0.2, LANE_S.y), CORNER + Vector2(CORNER_R, 0.0), Vector2(LOOP_KERB_X + 0.2, CORNER.y)])
	outside.append_array([Vector2(LOOP_KERB_X + 0.2, LANE_S.y), Vector2(CORNER.x, LANE_S.y), CORNER + Vector2(0.0, -CORNER_R)])
	w._ground(inside, -0.04, pavers)
	w._ground(outside, -0.19, w.material("road"))
	var strip := PackedVector2Array([Vector2(LOOP_KERB_X, CORNER.y), Vector2(EAST_X, CORNER.y), Vector2(EAST_X, PAVED_TO),
		Vector2(LOOP_KERB_X, CORNER.y), Vector2(EAST_X, PAVED_TO), Vector2(LOOP_KERB_X, PAVED_TO)])
	w._ground(strip, -0.035, pavers)
	# the west road's kerb from the curve down to MGN, its first metres yellow as in the photo
	kit.kerb(Vector2(LOOP_KERB_X - KERB, CORNER.y), Vector2(LOOP_KERB_X - KERB, CORNER.y + 2.0), -0.21, 0.001, KERB, true, w.material("paint", YELLOW), 0.004)

# --- Kerbs ------------------------------------------------------------------------------------

func _cast() -> Material:
	return w.material("concrete", Color("d9d5c9"))

## Every kerb: cast concrete with its road edge taken off, a joint every couple of metres, a worn lip on
## top; yellow only at the crossings and the median's noses, and worn there; the slots of the drains.
func _kerbs() -> void:
	var cast := _cast()
	var lip: Material = w.worn("washed", Color("efe9dc"))
	var joint: Material = w.material("plain", Color("5b5850"))
	var paint: Material = w.material("paint", YELLOW)
	var line := func(east: float, west: float, z: float, road_south: bool) -> void:
		# (from east to west the road to the south is on the left)
		kit.kerb(Vector2(east, z), Vector2(west, z), -0.21, 0.0, KERB, road_south, cast)
		var back := -1.0 if road_south else 1.0
		_rect(west, east, minf(z, z + back * (KERB - 0.02)), maxf(z, z + back * (KERB - 0.02)), 0.005, lip)
		var x := east - 1.8
		while x > west + 0.6:
			kit.block(x - 0.009, x + 0.009, -0.2, 0.006, z - KERB - 0.003, z + KERB + 0.003, joint)
			x -= 2.4
	var yellow := func(east: float, west: float, z: float, road_south: bool) -> void:
		kit.kerb(Vector2(east, z), Vector2(west, z), -0.21, 0.004, KERB, road_south, paint, 0.005)
	line.call(MOUTH_X, END_X, LANE_N.x, true)
	line.call(CORNER.x, END_X, LANE_S.y, false) # (the south one starts at the corner's curve)
	for crossing in CROSSINGS:
		yellow.call(crossing.y + 0.6, crossing.x - 0.6, LANE_N.x, true)
		yellow.call(minf(crossing.y + 0.6, CORNER.x), crossing.x - 0.6, LANE_S.y, false)
	for run in _runs(NOSE_E, NOSE_W):
		var x0: float = run[0]
		var x1: float = run[1]
		line.call(x0, x1, MEDIAN.x + KERB, false)
		line.call(x0, x1, MEDIAN.y - KERB, true)
		for end in [x0, x1]:
			var nose: bool = end == NOSE_E or end == NOSE_W
			var out := 1.0 if end == x0 else -1.0
			kit.kerb(Vector2(end - out * KERB, MEDIAN.x), Vector2(end - out * KERB, MEDIAN.y), -0.21, 0.001, KERB, out > 0.0, cast)
			kit.kerb(Vector2(end - out * KERB, MEDIAN.x), Vector2(end - out * KERB, MEDIAN.y), -0.21, 0.005, KERB, out > 0.0, paint, 0.005)
			if nose: # The noses are yellow round their first two metres.
				for z in [MEDIAN.x + KERB, MEDIAN.y - KERB]:
					yellow.call(maxf(end, end - out * 2.0), minf(end, end - out * 2.0), z, z > CENTRE)
	# The kerb round the walks' west ends, where they step down onto the apron.
	kit.kerb(Vector2(END_X, FACE_N), Vector2(END_X, LANE_N.x), -0.21, 0.0, KERB, false, cast)
	kit.kerb(Vector2(END_X, LANE_S.y), Vector2(END_X, FACE_S), -0.21, 0.0, KERB, false, cast)
	# The drains: a dark slot in the kerb's face, an iron bar across it, its plate let into the kerb's top.
	var hole: Material = w.material("plain", Color("23221f"))
	var plate: Material = w.material("metal", Color("8d8b84"))
	for x in [-76.5, -99.0, -121.5, -138.0]:
		for z in [LANE_N.x, LANE_S.y]:
			var road := 1.0 if z == LANE_N.x else -1.0
			var face: float = z + road * (KERB + 0.001)
			kit.block(x - 0.62, x + 0.62, ROAD_Y + 0.008, -0.075, face - 0.004, face + 0.004, hole)
			for k in 6:
				kit.block(x - 0.5 + k * 0.2 - 0.012, x - 0.5 + k * 0.2 + 0.012, ROAD_Y + 0.008, -0.075, face - 0.008, face + 0.008, plate)
			kit.block(x - 0.5, x + 0.5, -0.01, 0.009, z - 0.09, z + 0.07, plate)

# --- Hedge strips, the median, the shrub strips and the planters -----------------------------

func _soil() -> Material:
	return w.material("dirt", Color("a08c6e"))

## The strips' beds: earth between low concrete edgings, the ends by the crossings closed off with a
## painted kerb.
func _beds() -> void:
	var soil := _soil()
	var edging: Material = w.worn("washed", Color("d6d1c5"))
	var paint: Material = w.material("paint", YELLOW)
	for strip in [HEDGE_N, HEDGE_S]:
		var north: bool = strip == HEDGE_N
		var walk_side: float = strip.x if north else strip.y
		var inner: Vector2 = Vector2(strip.x, strip.y - 2.0 * KERB) if north else Vector2(strip.x + 2.0 * KERB, strip.y)
		for run in _runs(PLAZA_X, END_X):
			_slab(run[0], run[1], inner.x, inner.y, 0.0, 0.2, soil)
			kit.block(run[1], run[0], -0.2, 0.024, minf(walk_side, walk_side + (0.13 if north else -0.13)), maxf(walk_side, walk_side + (0.13 if north else -0.13)), edging)
			for end in [run[0], run[1]]:
				var out := 1.0 if end == run[0] else -1.0
				kit.block(end - out * 0.16, end, -0.2, 0.026, inner.x, inner.y, edging)
				if in_crossing(end + out * 0.5):
					kit.block(end - out * 0.165, end + out * 0.004, -0.2, 0.031, inner.x + 0.62 if north else inner.x, inner.y if north else inner.y - 0.62, paint)
	for strip in [SHRUB_N, SHRUB_S]:
		for run in _runs(PLAZA_X, SHRUB_WEST):
			_slab(run[0], run[1], strip.x, strip.y, 0.0, 0.2, soil)
			for z in [strip.x + 0.06, strip.y - 0.06]:
				kit.block(run[1], run[0], -0.2, 0.024, z - 0.06, z + 0.06, edging)
			for end in [run[0], run[1]]:
				var out := 1.0 if end == run[0] else -1.0
				kit.block(end - out * 0.12, end, -0.2, 0.026, strip.x, strip.y, edging)
	for run in _runs(NOSE_E, NOSE_W):
		_slab(run[0] - 0.25, run[1] + 0.25, MEDIAN.x + 2.0 * KERB - 0.02, MEDIAN.y - 2.0 * KERB + 0.02, -0.02, 0.2, soil)

## Where the lane strips are open ground with palms and ti plants, not hedge: PGN's side by the mouth
## ("crossroads pgn side before the church.jpg") and both sides by the fountain ("front view for the
## background.jpg"), as [east, west].
const OPEN_N: Array[Vector2] = [Vector2(-69.0, -73.8), Vector2(-146.5, -157.5)]
const OPEN_S: Array[Vector2] = [Vector2(-146.5, -157.5)]
## The hedges' middle lines: towards the walk, clear of the poles at the lane's kerb.
const HEDGE_LINE_N := 59.24
const HEDGE_LINE_S := 69.96
const SHRUB_LINE_N := 54.72
const SHRUB_LINE_S := 74.48

## The clipped hedges: green along the lanes, low enough to see over; along the covered walks a taller one
## in lengths, most red at the tips, some plain green, open where the bins stand.
func _hedges() -> void:
	for north in [true, false]:
		var line := HEDGE_LINE_N if north else HEDGE_LINE_S
		var n := 0
		for run in _runs(PLAZA_X, END_X):
			var east: float = run[0]
			var skip := false
			for gap in (OPEN_N if north else OPEN_S):
				if absf(gap.x - east) < 0.1:
					skip = gap.y < run[1] + 0.1
					east = gap.y
			if not skip:
				kit.hedges([[Vector2(east - 0.62, line), Vector2(run[1] + 0.62, line), 0.82, 0.64, 0.0]], 1700 + n + (20 if north else 0))
			n += 1
		var random := RandomNumberGenerator.new()
		random.seed = 1740 if north else 1741
		var shrub := SHRUB_LINE_N if north else SHRUB_LINE_S
		for run in _runs(PLAZA_X, SHRUB_WEST):
			var red := []
			var green := []
			var x: float = run[0] - (3.4 if run[0] == PLAZA_X else 0.8)
			while x > run[1] + 1.6:
				var to := maxf(x - random.randf_range(4.2, 8.4), run[1] + 0.8)
				if to - run[1] < 2.6:
					to = run[1] + 0.8
				var from := x
				for bin in BINS: # (cut back either side of the bins)
					if absf(bin.y - shrub) < 2.0 and from > bin.x - 1.4 and to < bin.x + 1.4:
						if from > bin.x + 2.4:
							to = bin.x + 1.7
						else:
							from = bin.x - 1.7
							to = minf(to, from - 2.0)
				if from - to > 0.6:
					(green if random.randf() < 0.3 else red).append([Vector2(from, shrub), Vector2(to, shrub), 1.08, random.randf_range(0.82, 0.95), 0.0])
				x = to - 1.35
			for rows in [[red, Kit.RED_TIPS], [green, Kit.HEDGE_GREENS]]:
				if not rows[0].is_empty():
					kit.hedges(rows[0], random.randi_range(1750, 1790), rows[1])

## The narrow planters at both buildings' faces, behind the covered walkways: dark soil inside a low
## wall with a worn lip.
func _planters() -> void:
	var soil: Material = w.material("dirt", Color("7d6c54"))
	var wall: Material = w.material("concrete", Color("c9c8c0"))
	var lip: Material = w.worn("washed", Color("ddd8cc"))
	var bed := func(east: float, west: float, face: float, front: float) -> void:
		_slab(east, west, face, front, 0.1, 0.3, soil)
		kit.block(west, east, -0.15, 0.14, front - 0.06, front + 0.06, wall)
		kit.block(west, east, 0.14, 0.175, front - 0.08, front + 0.08, lip)
		for end in [east, west]:
			kit.block(end - 0.06, end + 0.06, -0.15, 0.14, minf(face, front), maxf(face, front), wall)
			kit.block(end - 0.075, end + 0.075, 0.139, 0.174, minf(face, front), maxf(face, front), lip)
	# The north planter stops at PGN's lane and the south one at the Student Center's openings, tiled
	# through like the walkway.
	for run in [[EAST_X, PGN_LANE.y], [PGN_LANE.x, END_X]]:
		bed.call(run[0], run[1], FACE_N, WALK_N.x)
	_slab(PGN_LANE.y - 0.075, PGN_LANE.x + 0.075, FACE_N, WALK_N.x, WALK_Y, 0.2, w.worn("slab", Color("fffaf0")))
	for run in StudentCenter.runs(EAST_X, END_X):
		bed.call(run[0], run[1], FACE_S, WALK_S.y)
	for opening in StudentCenter.OPENINGS:
		_slab(opening.x + 0.075, opening.y - 0.075, WALK_S.y, FACE_S, WALK_Y, 0.2, w.worn("slab", Color("fffaf0")))

# --- The covered walkways ---------------------------------------------------------------------

## The roof's slope: the undersides of the beams over the front row and the back one.
const BEAM_FRONT := 3.1
const BEAM_BACK := 2.74

## The roof sheets' level over world z, on the side whose road is towards `out`.
static func _roof_y(z: float, middle: float, out: float) -> float:
	return (BEAM_FRONT + BEAM_BACK) / 2.0 + 0.36 + (z - middle) * out * (BEAM_FRONT - BEAM_BACK) / (FRONT_N - BACK_N)

## A covered walkway's structure (its tiles are laid in _walks), from "walkway front of pgn side .jpg":
## two rows of pillars, each six blocks of rough terracotta with a groove between, a white steel post on
## each, a white beam along each row, close white joists across them with their ends out past both, and
## long corrugated sheets rising towards the road, leaves lying on them. A jar lamp in every bay.
## `north` is PGN's side.
func _covered(north: bool) -> void:
	var blocks: Array[Material] = [w.material("stucco", Color("e2977a")), w.material("stucco", Color("d98c70")), w.material("stucco", Color("e8a288"))]
	var groove: Material = w.material("stucco", Color("8f5442"))
	var white: Material = w.material("plain", Color("eeeae0"))
	var joists: Material = w.material("plain", Color("e3dfd2"))
	var sheets: Array[Material] = [w.material("whitesheet"), w.material("whitesheet", Color("f3f0ea")), w.material("whitesheet", Color("fbf6ea"))]
	var front: float = FRONT_N if north else FRONT_S
	var back: float = BACK_N if north else BACK_S
	var middle := (front + back) / 2.0
	var out := 1.0 if north else -1.0 # towards the road
	var lean := atan2(BEAM_FRONT - BEAM_BACK, FRONT_N - BACK_N)
	var length := ROOF_EAST - ROOF_WEST
	var middle_x := (ROOF_EAST + ROOF_WEST) / 2.0
	var plate: Material = w.material("plain", Color("ece7d6"))
	var ink: Material = w.material("plain", Color("5b5348"))
	var tube: Material = w.glow(Color("fff1d8"), 0.2, 2.2)
	for k in PILLARS:
		var x := PILLAR_EAST - k * BAY
		for z in [front, back]:
			var beam: float = BEAM_FRONT if z == front else BEAM_BACK
			kit.block(x - 0.19, x + 0.19, 0.0, 2.3, z - 0.19, z + 0.19, groove)
			for i in 6:
				w.box(Vector3(0.44, 0.373, 0.44), Vector3(x, i * 0.393 + 0.1865, z), blocks[(k * 7 + i * 5 + int(z)) % 3])
			w.box(Vector3(0.2, 0.02, 0.2), Vector3(x, 2.348, z), white)
			w.box(Vector3(0.12, snappedf(beam - 2.338, 0.001), 0.12), Vector3(x, (beam + 2.338) / 2.0, z), white)
		# On the back row: its number, and a tube light on every other one.
		var face := back + out * 0.2215
		w.box(Vector3(0.13, 0.09, 0.008), Vector3(x, 1.77, face), plate)
		w.box(Vector3(0.065, 0.045, 0.004), Vector3(x, 1.77, face + out * 0.005), ink)
		if k % 2 == 1:
			kit.cylinder(0.05, 0.3, Vector3(x, 2.1, face + out * 0.055), tube, 10)
			w.box(Vector3(0.06, 0.05, 0.06), Vector3(x, 2.1, face + out * 0.01), white)
	w.box(Vector3(length, 0.2, 0.1), Vector3(middle_x, BEAM_FRONT + 0.1, front), white)
	w.box(Vector3(length, 0.2, 0.1), Vector3(middle_x, BEAM_BACK + 0.1, back), white)
	# The joists, sitting down over the beams.
	var level := (BEAM_FRONT + BEAM_BACK) / 2.0
	var x := ROOF_EAST - 0.1
	while x > ROOF_WEST:
		w.box(Vector3(0.055, 0.15, 4.34), Vector3(x, level + 0.262, middle), joists, 0.0, -out * lean)
		x -= 0.364
	# The sheets: lengths of a few bays, lapped, their edges over the joists' ends.
	var east := ROOF_EAST + 0.12
	var n := 0
	while east > ROOF_WEST:
		var west := maxf(east - 9.6, ROOF_WEST - 0.12)
		if west - ROOF_WEST < 2.0:
			west = ROOF_WEST - 0.12
		w.box(Vector3(snappedf(east - west, 0.01), 0.03, 4.24), Vector3((east + west) / 2.0, level + 0.36 + (0.012 if n % 2 else 0.0), middle), sheets[n % 3], 0.0, -out * lean)
		east = west
		n += 1
	# Leaves on the roof, thickest under the trees and along its lower edge.
	var random := RandomNumberGenerator.new()
	random.seed = 1700 + int(north)
	var fallen: Array[Vector3] = []
	for tree in TREES:
		for i in 26:
			var z := middle + random.randf_range(-2.0, 2.0) if i % 3 else middle - out * random.randf_range(1.2, 2.05)
			fallen.append(Vector3(clampf(tree + random.randfn(0.0, 2.2), ROOF_WEST, ROOF_EAST), _roof_y(z, middle, out) + 0.035, z))
	w._litter(fallen, 1702 + int(north))
	# A jar lamp under the joists in every bay (it glows at night), a light of its own in every other.
	var jar: Material = w.glow(Color("fff1d8"), 0.15, 2.6)
	for k in PILLARS - 1:
		var bx := PILLAR_EAST - (k + 0.5) * BAY
		# (towards the back row, where the walk's own view does not cut it)
		var by := level - 0.07
		kit.cylinder(0.055, 0.07, Vector3(bx, by + 0.16, middle - out * 0.62), w.material("plain", Color("8d8f8c")), 8)
		kit.cylinder(0.05, 0.13, Vector3(bx, by + 0.065, middle - out * 0.62), jar, 8, 0.065)
		if k % 2 == 0:
			w._omni(Vector3(bx, level - 0.18, middle), Color("ffd9a6"), 0.9, 6.5)

## The honey-coloured washed stone benches between the back pillars, facing the walk.
func _benches() -> void:
	for bench in benches():
		kit.slab_bench(Vector3(bench.x, WALK_Y, bench.y), true, 1.76, Color("f0d9ae"), Color("cdb893"))

# --- Lampposts, poles, signs and props --------------------------------------------------------

## The bronze lampposts on the open walks. In the photos the arms and banners face along the road; here
## they face across it, so they read from the camera's side views.
func _lampposts(north: bool) -> void:
	var flame: Material = w.glow(Color("ffe2a8"), 0.25, 3.4)
	# (the widths allow for the lines: panel() measures the whole text)
	var titles := [["Apung\nMamacalulu", 1.12], ["La Naval\nde Angeles", 1.3], ["Los Santos\nAngeles\nCustodios", 1.6]]
	var i := 0
	for at in lamps():
		if (at.y < CENTRE) != north:
			continue
		kit.scroll_lamp(Vector3(at.x, PAVE_Y, at.y), _banner(i % 3), flame)
		for face in [-1.0, 1.0]:
			var label: Label3D = w.panel(titles[i % 3][0], Vector3(at.x, PAVE_Y + 2.84, at.y + face * 0.1), titles[i % 3][1], 0.3, Color("7a6a35"))
			label.double_sided = false
			label.rotation.y = 0.0 if face > 0.0 else PI
		i += 1

static var _banners: Array[Material] = []

## The three banners' pictures, drawn on the sprites' pixels: the Apung Mamacalulu lying in his dark red
## cloth, Our Lady of La Naval crowned in white and gold, a red-robed angel; each under a gold arch.
func _banner(which: int) -> Material:
	if _banners.is_empty():
		for n in 3:
			var image := Image.create(34, 62, false, Image.FORMAT_RGB8)
			var paper := Color("f4f0e3")
			for y in 62:
				for x in 34:
					var p := Vector2(x - 16.5, y - 19.0)
					var arch := absf(p.x) < 13.0 and y < 37 and (y > 17 or p.length() < 15.0)
					var tone := paper
					if arch:
						tone = Color("d9c169").lerp(paper, clampf((y - 14) / 24.0, 0.0, 1.0))
						if (x * 5 + y * 3) % 11 == 0:
							tone = tone.lightened(0.18)
						if absf(p.x) >= 12.0 or (y <= 17 and p.length() >= 14.0):
							tone = Color("a88b3c")
					if n == 0: # lying aslant: a dark head, the lace, the long red cloth
						var q := (p + Vector2(0, -1)).rotated(-0.72)
						if absf(q.y) < 5.4 - absf(q.x) * 0.12 and absf(q.x) < 13.0:
							tone = Color("6d2430") if (x + y) % 5 else Color("8f3a3f")
							if absf(q.y) > 3.6:
								tone = Color("cdb06a")
							if q.x < -5.0:
								tone = Color("4b2f27") if q.distance_to(Vector2(-8.0, 0)) < 3.4 else Color("33231f")
							if q.x > 7.0:
								tone = Color("ded5c0")
					elif n == 1: # a wide white gown, a gold crown, the child on her arm
						var half := clampf((y - 11) * 0.46, 0.0, 9.5)
						if y > 12 and y < 36 and absf(p.x) < half:
							tone = Color("f7f2e6") if absf(p.x) < half - 1.6 else Color("b98f3a")
							if absf(p.x) < 1.2 or (y + int(absf(p.x)) * 2) % 9 == 0:
								tone = Color("d9b45a")
							if absf(p.x) > half * 0.55 and y > 17:
								tone = Color("6f86b4")
						if p.distance_to(Vector2(0, -8.0)) < 2.9:
							tone = Color("c99a78")
						if y >= 5 and y <= 8 and absf(p.x) < 3.4 and (y > 6 or x % 2 == 0):
							tone = Color("c9952c")
						if p.distance_to(Vector2(4.5, -1.0)) < 2.0:
							tone = Color("d8ab86")
					else: # wings either side of a red robe
						var wing := absf(p.x) > 2.5 and absf(p.x) < 11.0 and p.y > -9.0 + absf(absf(p.x) - 7.0) * 0.9 and p.y < 11.0 - absf(p.x) * 0.7
						if wing:
							tone = Color("efe8d8") if (x + y / 2) % 3 else Color("bfae92")
						if y > 13 and y < 36 and absf(p.x) < 2.2 + (y - 13) * 0.2:
							tone = Color("b23a34") if (x + y / 3) % 4 else Color("852a2b")
						if p.distance_to(Vector2(0, -8.0)) < 2.8:
							tone = Color("c99a78") if y > 10 else Color("7a5230")
					if y > 52 and y < 55 and absf(p.x) < 10.0 and (x * 7) % 5 > 0 and y == 53:
						tone = Color("a2966e") # the prayer's small line
					image.set_pixel(x, y, tone)
			image.generate_mipmaps()
			var made: StandardMaterial3D = w.material("plain", Color.WHITE).duplicate()
			made.albedo_texture = ImageTexture.create_from_image(image)
			_banners.append(made)
	return _banners[which]

## The tall steel poles: in each hedge strip, halfway between the lampposts, and (on the
## north side's turn) taller ones along the median.
func _poles(north: bool) -> void:
	var x := LAMP_EAST - LAMP_STEP / 2.0
	var k := 0
	while x > END_X + 1.5:
		if not in_crossing(x) and not in_crossing(x + 0.8) and not in_crossing(x - 0.8):
			kit.steel_pole(Vector3(x, 0.0, HEDGE_N.y - 0.5 if north else HEDGE_S.x + 0.5), 9.4)
			if north and k % 2 == 1:
				kit.steel_pole(Vector3(x + 3.3, -0.02, CENTRE), 12.0)
		x -= LAMP_STEP
		k += 1

## The round SLOW DOWN / 10 KPH signs on the median's noses, and the yellow SCHOOL ZONE boards on splayed
## legs at both ends of the open walks. Each is turned from the traffic towards the walks' own views.
func _signs() -> void:
	for nose in [[NOSE_E - 0.95, 0.75], [NOSE_W + 0.95, -0.75]]:
		var sign: Kit = Kit.new(w, nose[1], Vector3(nose[0], 0.0, CENTRE))
		sign.piece(Vector3(0.4, 0.3, 0.4), Vector3(0, 0.08, 0), w.material("concrete", Color("d9d5c9")))
		sign.cylinder(0.035, 2.2, Vector3(0, 1.25, 0), w.material("plain", Color("c9c8c0")), 8)
		var flat := Basis(Vector3.RIGHT, PI / 2.0)
		sign.cylinder(0.38, 0.03, Vector3(0, 2.1, 0.05), w.material("plain", Color("c0392b")), 24, -1.0, flat)
		sign.cylinder(0.33, 0.034, Vector3(0, 2.1, 0.051), w.material("plain", Color("f6f3ea")), 24, -1.0, flat)
		for line in [["SLOW", 0.21, 0.36, 0.24, Color("c0392b")], ["DOWN", 0.1, 0.38, 0.24, Color("c0392b")], ["10", -0.06, 0.4, 0.38, Color("1d1d1d")], ["KPH", -0.22, 0.3, 0.2, Color("1d1d1d")]]:
			_words(sign, line[0], Vector3(0, 2.1 + line[1], 0.072), line[2], line[3], line[4])
	for board in [[Vector3(PLAZA_X - 1.0, 0.0, HEDGE_N.x + 0.5), 0.7], [Vector3(-154.7, 0.0, HEDGE_S.y - 0.45), PI - 0.5]]:
		var sign: Kit = Kit.new(w, board[1], board[0])
		var leg := Color("d8bf62")
		for x in [-0.36, 0.36]:
			sign.rod(Vector3(x, 0.0, 0), Vector3(x, 1.25, 0), 0.02, leg)
			for z in [-0.24, 0.24]:
				sign.rod(Vector3(x, 0.01, z), Vector3(x, 0.42, 0), 0.014, leg)
		sign.piece(Vector3(0.84, 0.95, 0.03), Vector3(0, 1.2, 0.03), w.material("plain", Color("26241f")))
		sign.piece(Vector3(0.8, 0.64, 0.036), Vector3(0, 1.335, 0.03), w.material("plain", Color("f0d22a")))
		sign.piece(Vector3(0.8, 0.25, 0.036), Vector3(0, 0.87, 0.03), w.material("plain", Color("d8335a")))
		var back: Kit = Kit.new(w, board[1] + PI, (board[0] as Vector3)) # (painted on both sides)
		for line in [["SCHOOL ZONE", 1.59, 0.84, 0.2, Color("26241f")], ["SLOW", 1.42, 0.86, 0.46, Color("26241f")], ["DOWN", 1.17, 0.86, 0.46, Color("26241f")], ["SPEED LIMIT", 0.94, 0.7, 0.16, Color("fff6e4")], ["10 KPH", 0.83, 0.74, 0.28, Color("fff6e4")]]:
			_words(sign, line[0], Vector3(0, line[1], 0.051), line[2], line[3], line[4])
			_words(back, line[0], Vector3(0, line[1], -0.009), line[2], line[3], line[4])

## Words painted on something built in a turned frame, at a point in it, facing its front.
func _words(on: Kit, text: String, at: Vector3, width: float, height: float, ink: Color) -> void:
	var label: Label3D = w.panel(text, on.frame * at, width, height, ink)
	label.rotation.y = on.turn
	label.double_sided = false

## The bins at the walks' edges and the pale stone urns with their agaves by the crossings.
func _props() -> void:
	for at in BINS:
		kit.bins(Vector3(at.x, 0.0, at.y))
	var agaves := []
	for at in URNS:
		kit.bowl_urn(Vector3(at.x, PAVE_Y, at.y), 0.94, w.material("stucco", Color("ded6c6")))
		agaves.append([Vector3(at.x, PAVE_Y + 0.46, at.y), 0.95])
	w._strap_bed(agaves, 0.95, 0.85, 2410)

# --- The angel fountain ---------------------------------------------------------------------

## Where the ROUNDABOUT board stands, by the basin.
const ROUNDABOUT := Vector2(FOUNTAIN.x + 2.7, FOUNTAIN.y + 2.9)
const WATER_LEVEL := 0.44
## Behind the fountain and past the walks' west ends nothing is built: seen from the south, the ground
## goes into the haze from here to here (z).
const HAZE_NORTH: Array[float] = [48.0, 34.0]

## The fountain at the boulevard's head ("SFJ AND FOUNTAIN SIDE VIEW.jpg", "rotounda statue
## fountain.png"): a round wall of thin rosy bricks under a stone coping, dark water, a ring of fine
## streams arching in from the wall, a dark stepped foot, the eight-sided sandstone plinth with its bronze
## plaque and a lamb's head at each corner, and on it the group: the guardian angel, wings raised, behind
## a girl and a boy holding a book. They face east, down the boulevard.
func _fountain() -> void:
	var at := Vector3(FOUNTAIN.x, ROAD_Y, FOUNTAIN.y)
	var wall: Array[Vector3] = [Vector3(-0.02, BASIN, 0), Vector3(0.56, BASIN, 0), Vector3(0.56, BASIN - 0.3, 0), Vector3(0.0, BASIN - 0.3, 0)]
	kit.turned(at, wall, w.material("ledge", Color("f3b49c")), 0, 56)
	kit.rim_slabs(at + Vector3(0, 0.655, 0), BASIN - 0.36, BASIN + 0.07, 30, 0.03, 0.095, w.worn("washed", Color("f0d3bb")))
	kit.cylinder(BASIN + 0.02, 0.07, at + Vector3(0, 0.03, 0), w.worn("washed", Color("8d877c")), 40, BASIN + 0.005)
	var pool := CylinderMesh.new()
	pool.top_radius = BASIN - 0.29
	pool.bottom_radius = BASIN - 0.29
	pool.height = 0.02
	pool.radial_segments = 40
	pool.rings = 1
	var churn: Array[Vector3] = []
	var arcs := []
	var streams := 30
	for i in streams:
		var way := Vector3(cos(TAU * i / streams), 0, sin(TAU * i / streams))
		arcs.append([at + way * (BASIN - 0.42) + Vector3(0, WATER_LEVEL + 0.03, 0), at + way * (1.52 + 0.06 * sin(i * 2.4)) + Vector3(0, WATER_LEVEL, 0), 0.92 + 0.07 * sin(i * 1.7)])
	for i in 12:
		var a := TAU * i / 12.0
		churn.append(Vector3(at.x + cos(a) * 1.6, at.z + sin(a) * 1.6, 0.2))
	kit.water(pool, at + Vector3(0, WATER_LEVEL, 0), churn, Color("22383a"), Color("5d8b86"))
	kit.streams(arcs)
	# The foot and the plinth, eight-sided, its broad faces to the four quarters.
	var plinth := at + Vector3(0, 1.3, 0)
	var stone: Material = w.material("stucco", Color("cc8e6a"))
	var wet: Material = w.material("stucco", Color("7d5a49"))
	_octagon(at, [[0.0, 1.28], [0.74, 1.24], [0.74, 1.08], [1.02, 1.05], [1.02, 0.94]], wet)
	_octagon(at, [[1.02, 0.97], [1.16, 0.97], [1.22, 0.86], [2.36, 0.77], [2.44, 0.84], [2.58, 0.9], [2.66, 0.9], [2.72, 0.84], [2.76, 0.0]], stone)
	var bronze: Material = w.material("plain", Color("6b5532"))
	var east := plinth.x + 0.822
	kit.piece(Vector3(0.05, 0.56, 0.84), Vector3(east - 0.01, at.y + 1.76, at.z), bronze, 0.0)
	kit.piece(Vector3(0.05, 0.48, 0.76), Vector3(east - 0.002, at.y + 1.76, at.z), w.material("plain", Color("332a20")))
	for k in 6: # its lines of raised letters
		kit.piece(Vector3(0.05, 0.022, [0.42, 0.6, 0.64, 0.56, 0.62, 0.36][k]), Vector3(east + 0.003, at.y + 1.93 - k * 0.068, at.z), w.material("plain", Color("a58c55")))
	for side in [Vector3(0, 0, 1), Vector3(0, 0, -1), Vector3(-1, 0, 0)]: # carved panels on the other faces
		var spin := atan2(side.x, side.z)
		kit.piece(Vector3(0.78, 0.62, 0.05), at + Vector3(0, 1.76, 0) + side * 0.795, w.material("stucco", Color("b87a5a")), spin)
		kit.piece(Vector3(0.5, 0.36, 0.05), at + Vector3(0, 1.76, 0) + side * 0.812, stone, spin)
	for k in 4:
		_lamb(at + Vector3(0, 2.2, 0), PI / 4.0 + k * PI / 2.0)
	# A warm light from the rim on the group's front, a cool one in the water.
	kit.omni(at + Vector3(2.3, 1.5, 0.9), 2.2, 6.0, Color("ffdca6"))
	kit.omni(at + Vector3(0.4, 1.0, 2.2), 1.2, 5.0, Color("cfe6e6"))
	_statue(plinth)
	_roundabout()
	# The kerb round the apron where nothing joins it: not at the walks, nor to the south, where the side
	# gate's drive and the court beside it run in.
	var cast := _cast()
	var joint: Material = w.material("plain", Color("5b5850"))
	var pieces := 56
	for i in pieces:
		var a0 := TAU * i / pieces
		var a1 := TAU * (i + 1) / pieces
		var open := a0 > deg_to_rad(44.0) and a1 < deg_to_rad(128.0)
		if not open and minf(cos(a0), cos(a1)) * (APRON + KERB) < END_X - FOUNTAIN.x:
			var p := FOUNTAIN + Vector2.from_angle(a0) * (APRON + KERB)
			var q := FOUNTAIN + Vector2.from_angle(a1) * (APRON + KERB)
			kit.kerb(p, q, -0.24, -0.004, KERB, true, cast)
			kit.piece(Vector3(2.0 * KERB + 0.01, 0.2, 0.02), Vector3(p.x, -0.095, p.y), joint, -a0)

## Eight-sided tiers round the plinth's middle: [height, half width across the broad faces] upwards. The
## corners are cut narrower than the faces.
func _octagon(at: Vector3, tiers: Array, made: Material) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var point := func(tier: Array, k: int) -> Vector3:
		var r: float = tier[1]
		var c := r * 0.56
		var p: Vector2 = [Vector2(r, -c), Vector2(r, c), Vector2(c, r), Vector2(-c, r), Vector2(-r, c), Vector2(-r, -c), Vector2(-c, -r), Vector2(c, -r)][k % 8]
		return Vector3(p.x, tier[0], p.y)
	for i in tiers.size() - 1:
		for k in 8:
			var a: Vector3 = point.call(tiers[i], k)
			var b: Vector3 = point.call(tiers[i], k + 1)
			var c: Vector3 = point.call(tiers[i + 1], k + 1)
			var d: Vector3 = point.call(tiers[i + 1], k)
			tool.set_normal((d - a).cross(b - a).normalized())
			for p in [a, b, c, a, c, d]:
				tool.add_vertex(p)
	kit.mesh(w.commit(tool), at, made)

## A lamb's head looking out from the plinth's corner: brow, muzzle, ears laid back.
func _lamb(at: Vector3, way: float) -> void:
	var stone: Material = w.material("stucco", Color("bd7f5e"))
	var out := Vector3(cos(way), 0, sin(way))
	var side := Vector3(-out.z, 0, out.x)
	var ball := func(radius: float, middle: Vector3, stretch: Vector3) -> void:
		var shape := SphereMesh.new()
		shape.radius = radius
		shape.height = radius * 2.0
		shape.radial_segments = 10
		shape.rings = 6
		kit.mesh(shape, middle, stone, Basis(side, Vector3.UP, out).scaled_local(stretch))
	ball.call(0.17, at + out * 0.84, Vector3(0.95, 1.0, 1.1))
	ball.call(0.115, at + out * 1.0 + Vector3(0, -0.07, 0), Vector3(0.85, 0.85, 1.35))
	for ear in [-1.0, 1.0]:
		ball.call(0.075, at + out * 0.86 + side * ear * 0.19 + Vector3(0, 0.03, 0), Vector3(1.5, 0.6, 0.8))

## The sandstone group on the plinth: modelled in Blender (tools/blender/angel_fountain.py,
## models/angel_fountain.glb) from the close-ups, on their rock. The model faces +z; turned a quarter it
## faces east, down the boulevard. It takes the sandstone's stucco material, so it weathers and lights
## like the rest.
func _statue(plinth: Vector3) -> void:
	var sand: Material = w.material("stucco", Color("e0a77c"))
	var statue: Node3D = (load(STATUE_MODEL) as PackedScene).instantiate()
	statue.name = STATUE_NAME
	statue.position = plinth + Vector3(0, 1.52 + STATUE_LIFT, 0)
	statue.rotation.y = PI / 2.0
	w.root.add_child(statue)
	var parts: Array[Node] = [statue]
	while not parts.is_empty():
		var part: Node = parts.pop_back()
		if part is MeshInstance3D:
			(part as MeshInstance3D).material_override = sand
		parts.append_array(part.get_children())

## The folding ROUNDABOUT board by the basin: a cream panel with three arrows chasing round, wooden legs.
func _roundabout() -> void:
	var sign: Kit = Kit.new(w, 0.35, Vector3(ROUNDABOUT.x, ROAD_Y, ROUNDABOUT.y))
	var wood: Material = w.material("wood", Color("e8cf9c"))
	var dark: Material = w.material("plain", Color("2f3a34"))
	for face in [1.0, -1.0]:
		for x in [-0.33, 0.33]:
			sign.piece(Vector3(0.05, 1.12, 0.035), Vector3(x, 0.55, face * 0.19), wood, 0.0, -face * 0.3)
		sign.piece(Vector3(0.62, 0.78, 0.02), Vector3(0, 0.64, face * 0.17), w.material("plain", Color("eee6cc")), 0.0, -face * 0.3)
	var lean := Basis(Vector3.RIGHT, -0.3)
	for k in 3:
		var a := TAU * k / 3.0
		for j in 3:
			var b := a + j * 0.5
			sign.mesh(_plate(Vector3(0.1, 0.05, 0.012)), Vector3(0, 0.7, 0.158) + lean * Vector3(cos(b) * 0.17, sin(b) * 0.17, 0.012), dark, lean * Basis(Vector3.BACK, b + PI / 2.0))
		sign.mesh(_plate(Vector3(0.05, 0.13, 0.012)), Vector3(0, 0.7, 0.158) + lean * Vector3(cos(a + 1.35) * 0.17, sin(a + 1.35) * 0.17, 0.012), dark, lean * Basis(Vector3.BACK, a + 1.35 + PI / 2.0))
	var label: Label3D = w.panel("ROUNDABOUT", sign.frame * Vector3(0, 0.38, 0.268), 0.6, 0.2, Color("2f3a34"))
	label.rotation = Vector3(-0.3, sign.turn, 0)
	label.double_sided = false

func _plate(size: Vector3) -> BoxMesh:
	var shape := BoxMesh.new()
	shape.size = size
	return shape

# --- Planting -----------------------------------------------------------------------------

## Pinkish carved stone and the grey of the urns on the walks.
func _rose_stone() -> Material:
	return w.material("stucco", Color("e8c3a6"))

## The median: a low mat of bright leaves from kerb to kerb, and along it wide stone urns of bougainvillea
## on square slabs, cloud-pruned trees between them, a clipped ball at each nose ("much view of the aisle
## of cars.jpg", "the aisle of the cars ...jpg").
func _median_planting() -> void:
	var bright: Array[Color] = [Color("2f5a1f"), Color("437a28"), Color("5f9a35"), Color("82b545"), Color("abd062")]
	var urns := []
	var clouds := []
	var stone := _rose_stone()
	var slab: Material = w.worn("washed", Color("ded8cb"))
	var x := NOSE_E - 3.0
	var k := 0
	while x > NOSE_W + 1.5:
		if not in_crossing(x) and not in_crossing(x + 1.2) and not in_crossing(x - 1.2):
			if k % 2 == 0:
				kit.block(x - 0.42, x + 0.42, -0.05, 0.13, CENTRE - 0.42, CENTRE + 0.42, slab)
				kit.bowl_urn(Vector3(x, 0.13, CENTRE), 1.08, stone)
				urns.append([Vector3(x, 0.13 + 0.55, CENTRE), 1.05 + 0.2 * sin(k * 1.9)])
			else:
				kit.cloud_tree(Vector3(x, 0.0, CENTRE), 1.32 + 0.16 * sin(k * 2.3), 1800 + k, clouds)
		x -= 6.4
		k += 1
	for nose in [NOSE_E - 2.1, NOSE_W + 2.1]:
		clouds.append([Vector3(nose, 0.36, CENTRE), 0.46])
	kit.balls(clouds, 1810)
	kit.bougainvilleas(urns, 1811)
	var n := 0
	for run in _runs(NOSE_E, NOSE_W):
		var area := Rect2(run[1] + 0.34, MEDIAN.x + 2.0 * KERB, run[0] - run[1] - 0.68, MEDIAN.y - MEDIAN.x - 4.0 * KERB)
		kit.ground_cover(Kit.scatter(area, -0.03, 0.24, 1820 + n, func(p: Vector2) -> bool:
			return area.grow_individual(0.0, -0.08, 0.0, -0.08).has_point(p)), 1830 + n, bright)
		n += 1

## Where the lane strips are open ground: ti plants, arecas and grass on PGN's side by the mouth; towards the
## fountain bushes clipped to balls, wild ones between them, and a round brick planter of arecas at the end
## of each ("closer view of the sidewalk 2.jpg").
func _open_planting() -> void:
	var ti := []
	var balls := []
	var spots: Array[Vector3] = []
	var random := RandomNumberGenerator.new()
	random.seed = 1850
	for spot in [[-71.1, 59.0, 1.0], [-71.6, 59.4, 0.8], [-73.0, 59.2, 0.95], [-73.3, 58.95, 0.7]]:
		ti.append([Vector3(spot[0], 0.0, spot[1]), spot[2]])
	for north in [true, false]:
		var line := HEDGE_LINE_N if north else HEDGE_LINE_S
		var x := -147.5
		var k := 0
		while x > -153.5:
			if k % 4 == 3:
				w._bush(Vector3(x, 0.0, line), Vector3(1.25, 0.72, 0.85), 1860 + k + (10 if north else 0))
			else:
				balls.append([Vector3(x, 0.34, line + random.randf_range(-0.06, 0.06)), random.randf_range(0.38, 0.47)])
			if k % 4 == 1:
				ti.append([Vector3(x - 0.62, 0.0, line), 0.85])
				x -= 0.35
			x -= random.randf_range(0.95, 1.2)
			k += 1
		_ring_planter(Vector2(-156.35, line))
	kit.balls(balls, 1870)
	w._strap_bed(ti, 0.95, 1.15, 1871, Kit.TI_REDS)
	# Grass and weeds: over the open strips, thin along the feet of the tall hedges, and creeping in the
	# pavers' joints.
	for north in [true, false]:
		for gap in (OPEN_N if north else OPEN_S):
			spots.append_array(Kit.scatter(Rect2(gap.y + 0.2, 58.85 if north else 69.42, gap.x - gap.y - 0.4, 0.95), 0.0, 0.42, 1880, func(_p: Vector2) -> bool: return true))
	kit.tufts(spots, 1881)
	var thin: Array[Vector3] = []
	var weeds: Array[Vector3] = []
	for i in 300:
		var x := random.randf_range(SHRUB_WEST + 0.4, PLAZA_X - 0.4)
		if not in_crossing(x) and not in_crossing(x + 0.4) and not in_crossing(x - 0.4):
			thin.append(Vector3(x, 0.0, random.randf_range(55.32, 55.54) if i % 2 else random.randf_range(73.66, 73.88)))
	for i in 420:
		var x := random.randf_range(END_X + 0.4, EAST_X - 0.4)
		var pave := PAVE_N if i % 2 else PAVE_S
		var z := random.randf_range(pave.x + 0.15, pave.y - 0.15)
		if i % 3: # thickest along the edgings
			z = pave.x + 0.06 + absf(random.randfn(0.0, 0.22)) if i % 4 < 2 else pave.y - 0.06 - absf(random.randfn(0.0, 0.22))
		weeds.append(Vector3(x, PAVE_Y, z))
	kit.tufts(thin, 1882, 0, Vector2(0.3, 0.5))
	kit.tufts(weeds, 1883, 2, Vector2(0.16, 0.34))

## A round planter of weathered brick coping round a clump of arecas, grass in it.
func _ring_planter(at: Vector2) -> void:
	var wall: Material = w.material("stucco", Color("d98f6c"))
	var rings: Array[Vector3] = [Vector3(-0.2, 0.55, 0), Vector3(0.26, 0.55, 0), Vector3(0.26, 0.4, 0), Vector3(0.05, 0.4, 0)]
	kit.turned(Vector3(at.x, 0.0, at.y), rings, wall, 0, 28)
	kit.rim_slabs(Vector3(at.x, 0.33, at.y), 0.38, 0.62, 11, 0.02, 0.075, w.worn("washed", Color("dd9674")))
	kit.cylinder(0.41, 0.02, Vector3(at.x, 0.2, at.y), _soil(), 20)
	kit.clump_palms([[Vector3(at.x, 0.2, at.y), 1.7]], 1890 + roundi(at.y))
	var grass: Array[Vector3] = []
	for i in 9:
		var a := TAU * i / 9.0
		grass.append(Vector3(at.x + cos(a) * 0.29, 0.2, at.y + sin(a) * 0.29))
	kit.tufts(grass, 1892, 0, Vector2(0.3, 0.5))

## Fallen leaves: under the trees, gathered along the kerbs and the edgings, a few on the tiles.
func _fallen() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 1895
	var places: Array[Vector3] = []
	var lie := func(x: float, z: float) -> void:
		var y := floor_height(x, z)
		if not is_nan(y) and x > END_X - 6.0 and x < EAST_X and not blocked(x, z):
			places.append(Vector3(x, y + 0.016, z))
	for tree: float in TREES:
		for i in 34:
			var a := random.randf() * TAU
			var r := pow(random.randf(), 0.7) * 3.6
			for z in [SHRUB_LINE_N + 0.6, SHRUB_LINE_S - 0.6]:
				lie.call(tree + cos(a) * r, z + sin(a) * r)
	for i in 420:
		var x := random.randf_range(END_X, EAST_X)
		var edge: float = [LANE_N.x + KERB, LANE_N.y, LANE_S.x, LANE_S.y - KERB, PAVE_N.x, PAVE_N.y, PAVE_S.x, PAVE_S.y][i % 8]
		var out: float = [1.0, -1.0, 1.0, -1.0, 1.0, -1.0, 1.0, -1.0][i % 8]
		lie.call(x, edge + out * (0.05 + absf(random.randfn(0.0, 0.2))))
	w._litter(places, 1896)

## The shade trees' places along each covered walk (x): in the middle of a bay, clear of the crossings and
## of the lampposts.
const TREES: Array[float] = [-76.1, -88.9, -95.3, -101.7, -114.5, -120.9, -133.7, -140.1, -150.4]

## The spreading shade trees that rise out of one side's tall hedge, a clump of MacArthur palms by the
## mouth with them ("closer view ofthe sidewalk main building side.jpg").
func _trees(north: bool) -> void:
	var line := SHRUB_LINE_N if north else SHRUB_LINE_S
	var i := 0
	for x in TREES:
		var height := 8.3 + fmod(i * 1.37 + (0.6 if north else 0.0), 1.7)
		w._spreading_tree(Vector3(x, 0.0, line + (0.12 if i % 2 else -0.08)), height, (1600 if north else 1640) + i, w.SUNNY_GREENS if (i + int(north)) % 3 else w.SHADE_GREENS)
		i += 1
	var dark: Array[Color] = [Color("24401f"), Color("38602b"), Color("508038"), Color("74a348"), Color("a6c766")]
	kit.clump_palms([[Vector3(-70.4, 0.0, line), 4.1], [Vector3(-71.3, 0.0, line + (0.35 if north else -0.35)), 2.6]], 1650 + int(north), dark, Color("8d9a72"), 6)
	if north:
		kit.clump_palms([[Vector3(-70.2, 0.0, 59.15), 2.3], [Vector3(-72.3, 0.0, 59.3), 1.7]], 1655)

## The big pots on one side of the mouth's plaza: arecas in terracotta bowls, a tree clipped to a ball
## ("floor view.jpg", "crossroads pgn side before the church.jpg").
func _pots(north: bool) -> void:
	var clay: Material = w.material("stucco", Color("c77d5b"))
	var palms := []
	for at in POTS:
		if (at.y < CENTRE) != north:
			continue
		var foot := Vector3(at.x, PAVE_Y, at.y)
		kit.bowl_pot(foot, 0.52, clay)
		if at == POTS[1]:
			rod_stem(foot + Vector3(0, 0.5, 0), 0.75)
			kit.balls([[foot + Vector3(0, 1.5, 0), 0.52]], 2201)
		else:
			palms.append([foot + Vector3(0, 0.5, 0), 1.75 + 0.25 * sin(at.x)])
	kit.clump_palms(palms, 2200 + int(north))

func rod_stem(foot: Vector3, height: float) -> void:
	kit.rod(foot, foot + Vector3(0.03, height, 0.0), 0.045, Color("6b5a49"))

## What grows in one side's planter at its building, all of it low enough to stand under the walk's roof:
## strap-leaved plants, dark bushes, a red ti plant here and there. (In the side's group: from across the
## road they would stand along the bottom of the view.)
func _planter_planting(north: bool) -> void:
	var middle: float = (FACE_N + WALK_N.x) / 2.0 if north else (WALK_S.y + FACE_S) / 2.0
	var random := RandomNumberGenerator.new()
	random.seed = 2000 if north else 2001
	var straps := []
	var ti := []
	var x := EAST_X - 1.0
	var n := 0
	while x > END_X + 0.8:
		var clear := not (StudentCenter.in_opening(x - 0.7) or StudentCenter.in_opening(x + 0.7) or StudentCenter.in_opening(x))
		if north:
			clear = not (in_pgn_lane(x - 0.7) or in_pgn_lane(x + 0.7) or in_pgn_lane(x))
		if clear:
			var at := Vector3(x, 0.08, middle + random.randf_range(-0.06, 0.06))
			if n % 5 == 2:
				w._bush(at, Vector3(random.randf_range(1.0, 1.5), random.randf_range(0.7, 1.0), 0.72), 2100 + n + (400 if north else 0))
				x -= 0.45
			elif n % 9 == 6:
				ti.append([at, random.randf_range(0.85, 1.1)])
			else:
				straps.append([at, random.randf_range(0.75, 1.1)])
		x -= random.randf_range(0.75, 1.05)
		n += 1
	w._strap_bed(straps, 1.05, 1.15, 2300)
	w._strap_bed(ti, 0.95, 1.2, 1871, Kit.TI_REDS)
