extends RefCounted
## The side gate's grounds (from the photos in assets/MAIN BUILDINGS DJDN/, 152951 to 153003): the
## flag circle across the drive from the Main Building's portico, and the walk from it square to
## the fence on Holy Angel Avenue, to the gatehouse; the lawns either side of the walk and the
## empty parking under trees between it and the drive. The gatehouse, the colonnade along the
## fence, the pavilions, the fence and the car gate are built on the plan's Side Gate 1 strip
## (STRIP: everything nearer the fence than that is theirs).
##
## The flag circle: a grass bank up to a round plaza, three or four washed-stone steps down it on each
## side (east to the zebra across the drive, north to the boulevard's south walk, south onto the walk
## to the gate, west to Rotonda 2); the plaza's paving in rings and an eight-point star of ground cover,
## dark stone and white cobbles; in the middle the flagpole on its granite pedestal, ringed by six
## yellow and black posts on chains; clipped hedges, royal palms wound with white rope, swan-neck lamps,
## the EVACUATION SITE 5 sign. The walk: diamonds of pale stone in dark bands, benches and bollard lights on the
## grass either side, low iron fences, hedges and palms behind.
##
## Most of it is placed in the fence's frame: lx along the fence (from GATE, east positive),
## lz inward from the fence line (fence_local, fence_world).

const Kit := preload("res://campus_kit.gd")

## The flag circle: its middle, its radius and the plaza's level (three steps over the walks).
const CIRCLE := Vector2(-178.5, 86.9)
const CIRCLE_R := 6.4
const CIRCLE_Y := 0.45
const WALK_Y := -0.04
const DRIVE_Y := -0.19
## The drive's west kerb (Djdn.DRIVE.x): the circle touches it, the parking runs up to it.
const DRIVE_WEST := -172.1
## The fence line on the street (the plan's Side Gate 1 strip's street edge, 25.5 degrees off x;
## Djdn.fence_z is the same line), its direction, the inward normal, and the gate: the foot of the
## perpendicular from the circle's middle, so the walk runs straight from the circle to the gate.
const FENCE_A := Vector2(-207.6, 102.3)
const FENCE_B := Vector2(-168.0, 121.2)
const ALONG := Vector2(0.90248, 0.43073)
const INWARD := Vector2(0.43073, -0.90248)
const GATE := Vector2(-189.885, 110.755)
## A box turned by TURN lies with its x along the fence and its z along the walk (towards the gate).
const TURN := -0.44539
## The camera's view facing the gate square to the fence: its turn (in quarter turns; 2 faces south).
const GATE_TURNS := 2.0 + 0.44539 / (PI / 2.0)
## The circle's middle in the fence's frame (lz), and the gate strip's inner edge (the gatehouse,
## the colonnade and the fence are nearer the fence than STRIP).
const CIRCLE_LZ := 26.433
const STRIP := 6.75
## The walk: its paving's half width, its walkable half width (the cobble borders), the benches'
## and bollards' lines on the grass, the low fences'.
const PAVING := 2.0
const WALK_HALF := 2.35
const BENCH_LX := 2.85
const BOLLARD_LX := 2.6
const FENCE_LX := 3.35
const BENCHES: Array[float] = [10.5, 15.5]
## The parking between the walk and the drive (lx from PARK_LX, lz from STRIP to PARK_LZ), its trees.
const PARK_LX := 3.6
const PARK_LZ := 17.5
const PARK_TREES: Array[Vector2] = [Vector2(6.5, 10.5), Vector2(7.5, 15.0)]
## The hedge and the palms between the walk's fence and the parking.
const HEDGE_LX := 3.95
## The circle, from the middle out (radii): the round step under the pedestal, the grass points (their
## valleys, their tips), the posts' ring, the dark triangles (their feet, their tips), the cobble ring;
## the flights' depth.
const DISC_R := 1.72
const POINT := Vector2(1.84, 2.98)
const POSTS_R := 3.15
const STAR := Vector2(3.44, 4.66)
const COBBLES_R := 5.12
const FLIGHT_DEPTH := 1.0
## The flights: [angle from the middle (atan2(z, x)), the floor at their foot, half width, risers]:
## east to the zebra on the drive, south-west onto the walk, north to the boulevard's walk, west
## down to Rotonda 2's drive (the "right" stair to the SFJ fountain).
const FLIGHTS: Array = [[0.0, DRIVE_Y, 1.2, 4], [2.01624, WALK_Y, PAVING, 3], [-PI / 2.0, WALK_Y, 1.2, 3], [PI, DRIVE_Y, 1.2, 4]]
## The north flight's apron across to the boulevard's south walk (MiddleRoad.WALK_S.y 79.1).
const NORTH_APRON := Rect2(CIRCLE.x - 1.2, 78.9, 2.4, 1.8)
## The swan-neck lamps on the plaza (angle) and along the walk (lx, lz).
const PLAZA_LAMPS: Array[float] = [-2.5, -0.6, 0.95]
const WALK_LAMPS: Array[Vector2] = [Vector2(-2.95, 8.4), Vector2(2.95, 8.4), Vector2(-2.95, 13.0), Vector2(2.95, 13.0)]
const LAMP_R := 5.85
## The EVACUATION SITE 5 sign by the walk's head.
const SIGN := Vector2(-3.0, 19.0)
const BUILT_NAME := "SideGate"
## Facing the gate the camera stands over the boulevard: everything further from the fence than
## this (past the circle's palms) is cut away.
const CUT_LZ := 38.0
## However close the view, the camera stands at least this far back, past the circle's palms.
const GATE_BACK := 46.0
## Past the fence nothing is built: the ground goes into the haze from here to here (lz).
const HAZE_LZ: Array[float] = [-1.0, -10.0]

# --- The gate strip (from 153008, 153020, 153024 and HAU SIDE GATE DESIGN.jpg) --------------------
#
# Along the fence (lz 0) from the strip's west end to the drive: the gatehouse square over the walk
# (white piers, the band with LAUS DEO SEMPER 1933 inside and HOLY ANGEL UNIVERSITY and the seal
# outside, the glass pyramid on its white frame, three steps up from the walk, the turnstiles and
# the guard's desk inside, the iron gates folded back on the street side); either side of it the
# colonnade (square cream pillars with dark inset panels, cream beams, a dark slatted ceiling, the
# floor's dark X in every bay with beige borders, stone benches) to a terracotta-roofed pavilion at
# each end; the iron fence with rings on cream piers over a low wall; at the drive the car gate
# (closed) with the small guardhouse beside it; the bronze angel on its red pedestal on the lawn.

## The gatehouse's floor level (three steps up from the walk), its half width and its piers.
const GATE_Y := WALK_Y + 0.45
const HOUSE_HALF := 3.2
const STEPS := Vector2(5.85, 6.75)
const TURNSTILES := 2.6
const PIER := 0.9
## The colonnade: from the gatehouse along the fence each way (|lx|), its pillars' rows (lz) and
## their spacing, the pavilions at its ends; the covered walk between the rows.
const COLONNADE := Vector2(2.9, 17.2)
const PILLARS: Array[float] = [4.0, 7.0, 10.0, 13.0, 17.4]
const ROWS := Vector2(0.6, 4.1)
const COL_WALK := Vector2(0.95, 3.3)
const COL_CEILING := GATE_Y + 3.05
## The covered walk's cutaway: its middle (lz), the near plane just inside the inner row's faces
## (COL_CUT past the middle towards the camera, so the inner pillars fall away; the walk stops
## short of it), and the band behind it.
const COL_MIDDLE := 2.35
const COL_CUT := 1.4
const COL_BAND := 1.9
const BENCHES_COL: Array[float] = [5.5, 8.5, 11.5]
## The strip's ends along the fence, the car gate across the drive (lx), the fence's far end at
## the Main Building's south-west corner, the guardhouse, the angel.
const STRIP_WEST := -19.6
const CAR_GATE := Vector2(19.7, 25.65)
const FENCE_EAST := 37.35
const GUARDHOUSE := Rect2(17.8, 0.7, 1.7, 1.7)
const ANGEL := Vector2(10.5, 5.6)
const GATEHOUSE_NAME := "SideGateGatehouse"
const COLONNADE_NAME := "SideGateColonnade"
const FENCE_NAME := "SideGateFence"
const CAR_GATE_NAME := "SideGateCarGate"
## The palms a view from Rotonda 2 would slice: a fade group, hidden from there.
const WEST_PALMS := "SideGateWestPalms"
## The colonnade's inner row (pillars, beams, benches) and the hedges before it: hidden while the
## student is under the roof, where the covered walk's cut would leave slices of them.
const INNER_ROW := "SideGateInnerRow"
## The two palms by the drive, whose fronds would hang cut off in the Main Building's front view.
const EAST_PALMS := "SideGateEastPalms"
## The rest of the colonnade, the guardhouse and the fence between them and the car gate: the cut of the Main Building's view goes through them.
const OUTER_ROW := "SideGateOuterRow"
const GUARDHOUSE_NAME := "SideGateGuardhouse"
const GATE_FENCE := "SideGateGateFence"
const FADES: Array[String] = [WEST_PALMS, EAST_PALMS, INNER_ROW, OUTER_ROW, GUARDHOUSE_NAME, GATE_FENCE, CAR_GATE_NAME]

static func fence_local(x: float, z: float) -> Vector2:
	var d := Vector2(x, z) - GATE
	return Vector2(d.dot(ALONG), d.dot(INWARD))

static func fence_world(lx: float, lz: float) -> Vector2:
	return GATE + ALONG * lx + INWARD * lz

## Which flight a point is on (-1: none), and how far down it (0 at its head, 1 at its foot).
static func flight_at(x: float, z: float) -> Vector2:
	var d := Vector2(x, z) - CIRCLE
	for i in FLIGHTS.size():
		var flight: Array = FLIGHTS[i]
		var a: float = flight[0]
		var along := d.dot(Vector2(cos(a), sin(a)))
		var lateral := d.dot(Vector2(-sin(a), cos(a)))
		if along > CIRCLE_R - FLIGHT_DEPTH and along <= CIRCLE_R + 0.02 and absf(lateral) < flight[2]:
			return Vector2(i, clampf((along - (CIRCLE_R - FLIGHT_DEPTH)) / FLIGHT_DEPTH, 0.0, 0.999))
	return Vector2(-1, 0)

static func on_circle(x: float, z: float) -> bool:
	var r := Vector2(x, z).distance_to(CIRCLE)
	if r >= CIRCLE_R + 0.02:
		return false
	return r < CIRCLE_R - 0.2 or flight_at(x, z).x >= 0.0

static func on_walk(x: float, z: float) -> bool:
	var p := fence_local(x, z)
	return absf(p.x) < WALK_HALF and p.y >= STRIP and p.y <= CIRCLE_LZ

static func on_parking(x: float, z: float) -> bool:
	var p := fence_local(x, z)
	return p.x > PARK_LX and p.y >= STRIP + 0.6 and p.y <= PARK_LZ and x < DRIVE_WEST

## The gatehouse's floor inside the turnstiles and its steps from the walk.
static func in_gatehouse(x: float, z: float) -> bool:
	var p := fence_local(x, z)
	if p.y >= STEPS.x and p.y < STEPS.y:
		return absf(p.x) < PAVING
	return absf(p.x) < COLONNADE.x + 0.1 and p.y >= TURNSTILES and p.y < STEPS.x

## The colonnade's covered walk and the pavilions (either side of the gatehouse).
static func in_colonnade(x: float, z: float) -> bool:
	var p := fence_local(x, z)
	return absf(p.x) >= COLONNADE.x and absf(p.x) <= COLONNADE.y and p.y >= COL_WALK.x and p.y <= COL_WALK.y

static func walkable(x: float, z: float) -> bool:
	if Vector2(x, z).distance_to(CIRCLE) < CIRCLE_R + 0.02:
		return on_circle(x, z)
	return on_walk(x, z) or on_parking(x, z) or NORTH_APRON.has_point(Vector2(x, z)) or in_gatehouse(x, z) or in_colonnade(x, z)

static func blocked(x: float, z: float) -> bool:
	if not walkable(x, z):
		return false
	var p := Vector2(x, z)
	var r := p.distance_to(CIRCLE)
	if r < POSTS_R + 0.25:
		return true # the lawn, the pedestal, the posts and their chains
	for a in PLAZA_LAMPS:
		if p.distance_to(CIRCLE + Vector2(cos(a), sin(a)) * LAMP_R) < 0.3:
			return true
	for tree in PARK_TREES:
		if p.distance_to(fence_world(tree.x, tree.y)) < 0.45:
			return true
	var q := fence_local(x, z)
	if on_parking(x, z) and q.x < HEDGE_LX + 0.45:
		return true # the hedge and the palms along the walk's fence
	if in_colonnade(x, z) or in_gatehouse(x, z):
		# The gatehouse's piers, the colonnade's and pavilions' pillars, the benches, the desk.
		if absf(q.x) > HOUSE_HALF - PIER - 0.2 and absf(q.x) < HOUSE_HALF + 0.2 and q.y > STEPS.x - PIER - 0.4:
			return true
		for pillar in PILLARS:
			for row in [ROWS.x, ROWS.y]:
				if absf(absf(q.x) - pillar) < 0.5 and absf(q.y - row) < 0.5:
					return true
		for bench in BENCHES_COL:
			if absf(absf(q.x) - bench) < 1.1 and q.y > ROWS.y - 0.75:
				return true
	return false

static func floor_height(x: float, z: float) -> float:
	if not walkable(x, z):
		return NAN
	var flight := flight_at(x, z)
	if in_gatehouse(x, z) or in_colonnade(x, z):
		var q := fence_local(x, z)
		if q.y >= STEPS.x and absf(q.x) < PAVING:
			return WALK_Y + (GATE_Y - WALK_Y) * (floori((STEPS.y - q.y) / (STEPS.y - STEPS.x) * 3.0) + 1) / 3.0
		return GATE_Y
	if Vector2(x, z).distance_to(CIRCLE) < CIRCLE_R + 0.02:
		if flight.x < 0.0:
			return CIRCLE_Y
		var steps: Array = FLIGHTS[int(flight.x)]
		var risers: int = steps[3]
		var foot: float = steps[1]
		return CIRCLE_Y - (CIRCLE_Y - foot) * (floori(flight.y * risers) + 1) / risers
	return WALK_Y

## How far the camera faces the gate (1 on the circle, its north apron, the walk and the parking;
## easing out across their edges). aps.gd lets the boulevard's view keep the apron's north end.
static func view_for(x: float, z: float) -> float:
	var r := Vector2(x, z).distance_to(CIRCLE)
	var circle := 1.0 - smoothstep(CIRCLE_R - 0.3, CIRCLE_R + 0.6, r)
	if r < CIRCLE_R + 0.6 and x > DRIVE_WEST - 0.3:
		circle *= 1.0 - smoothstep(DRIVE_WEST - 0.3, DRIVE_WEST + 0.4, x) # the drive is the front's
	var p := fence_local(x, z)
	var walk := (1.0 - smoothstep(WALK_HALF, WALK_HALF + 0.8, absf(p.x))) * smoothstep(STRIP - 4.0, STRIP - 3.0, p.y) \
		* (1.0 - smoothstep(CIRCLE_LZ - 1.0, CIRCLE_LZ, p.y))
	var park := smoothstep(PARK_LX - 0.6, PARK_LX, p.x) * smoothstep(STRIP - 4.0, STRIP - 3.0, p.y) \
		* (1.0 - smoothstep(PARK_LZ, PARK_LZ + 0.8, p.y)) * (1.0 - smoothstep(DRIVE_WEST - 0.3, DRIVE_WEST + 0.4, x))
	# The gate strip: the gatehouse, the colonnade, the pavilions.
	var strip := (1.0 - smoothstep(STRIP - 0.5, STRIP + 0.2, p.y)) * (1.0 - smoothstep(COLONNADE.y, COLONNADE.y + 1.0, absf(p.x)))
	return maxf(maxf(circle, strip), maxf(walk, park))

## How far the student is under the colonnade (the covered walk's cutaway): 1 between its rows,
## easing in from the gatehouse's side.
static func colonnade_for(x: float, z: float) -> float:
	var p := fence_local(x, z)
	return smoothstep(COLONNADE.x - 0.2, COLONNADE.x + 0.6, absf(p.x)) * (1.0 - smoothstep(COLONNADE.y, COLONNADE.y + 0.5, absf(p.x))) \
		* (1.0 - smoothstep(COL_WALK.y, COL_WALK.y + 0.6, p.y)) * smoothstep(-0.2, COL_WALK.x, p.y)

## Whether a fade group hides: the inner row while the student is under the colonnade, the west palms
## while they are on Rotonda 2's side; while the view faces the Main Building's front the east palms, the
## colonnade, the guardhouse and the fence by them, which its cut would slice, and the car gate once the student is behind it.
static func roof_hidden(group: String, x: float, z: float, facing_main: bool) -> bool:
	if group in [EAST_PALMS, OUTER_ROW, GUARDHOUSE_NAME, GATE_FENCE]:
		return facing_main
	if group == CAR_GATE_NAME:
		return facing_main and z > 112.5
	if group == INNER_ROW:
		return facing_main or in_colonnade(x, z)
	return x < CIRCLE.x - CIRCLE_R and view_for(x, z) < 0.5 and fence_local(x, z).y > 11.0

## The colonnade's middle line level with the student (world x, z).
static func colonnade_middle(x: float, z: float) -> Vector2:
	return fence_world(fence_local(x, z).x, COL_MIDDLE)

# --- Building ---------------------------------------------------------------------------------
#
# Built from the campus kit (campus_kit.gd) in three frames: `kit` square to the fence (x is lx, z is
# -lz), `star` round the flag circle's middle with its z down the walk, `mound` round it with the
# world's axes (the flights' angles).

var w: RefCounted
var kit: Kit
var star: Kit
var mound: Kit

func build(world_builder: RefCounted) -> void:
	w = world_builder
	kit = Kit.new(w, TURN, Vector3(GATE.x, 0, GATE.y))
	star = Kit.new(w, TURN, Vector3(CIRCLE.x, 0, CIRCLE.y))
	mound = Kit.new(w, 0.0, Vector3(CIRCLE.x, 0, CIRCLE.y))
	kit.grouped(BUILT_NAME, func() -> void:
		_lawns()
		_plaza()
		_flights()
		_bank()
		_star()
		_middle()
		_hedges()
		_walk()
		_walk_sides()
		_parking()
		_palms()
		_trees()
		_lamps()
		_sign()
		kit.grouped(GATEHOUSE_NAME, _gatehouse)
		kit.grouped(COLONNADE_NAME, func() -> void:
			kit.grouped(OUTER_ROW, func() -> void:
				_colonnade()
				_pavilions())
			kit.grouped(INNER_ROW, _inner_row))
		kit.grouped(FENCE_NAME, _fence.bind([Vector2(STRIP_WEST, -HOUSE_HALF), Vector2(CAR_GATE.y, FENCE_EAST)]))
		kit.grouped(GATE_FENCE, _fence.bind([Vector2(HOUSE_HALF, CAR_GATE.x)]))
		kit.grouped(CAR_GATE_NAME, _car_gate)
		kit.grouped(GUARDHOUSE_NAME, _guardhouse)
		_angel())

## A place in the fence's frame for the kit.
static func _at(lx: float, lz: float, y := WALK_Y) -> Vector3:
	return Vector3(lx, y, -lz)

## A box in the fence's frame: lx0..lx1 along the fence, y0..y1, lz0..lz1 inward.
func _block(lx0: float, lx1: float, y0: float, y1: float, lz0: float, lz1: float, made: Material) -> void:
	kit.block(lx0, lx1, y0, y1, -lz0, -lz1, made)

## The paving's washed stone: pale grey, dark brown-grey.
func _pale() -> Material:
	return w.worn("washed", Color("f2f6ff"))

func _dark() -> Material:
	return w.worn("washed", Color("85807d"))

func _grass() -> Material:
	return w.worn("lawn", Color("dcebb4"))

# --- The flag circle --------------------------------------------------------------------------

## The arcs between the flights: [the angle and half width of the flight before, of the one after].
static func _gaps() -> Array:
	var sides := []
	for flight in FLIGHTS:
		sides.append([wrapf(flight[0], -PI / 2.0 - 0.01, TAU - PI / 2.0 - 0.01), flight[2]])
	sides.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var gaps := []
	for i in sides.size():
		var next: Array = sides[(i + 1) % sides.size()]
		gaps.append([sides[i][0], sides[i][1], next[0] + (TAU if i == sides.size() - 1 else 0.0), next[1]])
	return gaps

## The point `t` (0..1) of the way along a gap at radius r, `margin` clear of its flights' sides.
static func _in_gap(gap: Array, r: float, t: float, margin: float) -> Vector2:
	var from: float = gap[0] + asin((float(gap[1]) + _side(gap[1], margin)) / r)
	var to: float = gap[2] - asin((float(gap[3]) + _side(gap[3], margin)) / r)
	return Vector2.from_angle(lerpf(from, to, t)) * r

## (The walk is wider than its flight by its borders, so the bank stands further off it.)
static func _side(half: float, margin: float) -> float:
	return margin + (0.27 if half > 1.5 and margin > 0.2 else 0.0)

## How far the bank's foot is from the middle at an angle: it stops at the drive's kerb.
static func _foot(angle: float) -> float:
	var r := 7.6
	if cos(angle) > 0.05:
		r = minf(r, (DRIVE_WEST - 0.12 - CIRCLE.x) / cos(angle))
	return maxf(r, 6.5)

## The grass round the circle and either side of the walk, up to the drive and the gate strip, and
## on the strip round what stands there, out to the fence.
func _lawns() -> void:
	var a := fence_world(-6.0, STRIP)
	var d := fence_world(-6.0, 32.0)
	# (b: where the strip's inner edge meets the drive's kerb)
	var b := Vector2(DRIVE_WEST, GATE.y + ((DRIVE_WEST - GATE.x) * INWARD.x - STRIP) / -INWARD.y)
	var c := Vector2(DRIVE_WEST, 79.4)
	w._ground(PackedVector2Array([a, b, c, a, c, d]), WALK_Y - 0.03, _grass())
	kit.ground(PackedVector2Array([Vector2(STRIP_WEST, 0), Vector2(CAR_GATE.x, 0), Vector2(CAR_GATE.x, -STRIP),
		Vector2(STRIP_WEST, 0), Vector2(CAR_GATE.x, -STRIP), Vector2(STRIP_WEST, -STRIP)]), WALK_Y - 0.03, _grass())
	var random := RandomNumberGenerator.new()
	random.seed = 5301
	var spots: Array[Vector3] = Kit.scatter(Rect2(-12.0, -19.5, 24.0, 18.5), WALK_Y - 0.02, 0.62, 5302, func(p: Vector2) -> bool:
		var at := fence_world(p.x, -p.y)
		return absf(p.x) > WALK_HALF + 0.1 and at.x < DRIVE_WEST - 0.4 and at.distance_to(CIRCLE) > 7.9 and at.distance_to(Vector2(-196.6, 84.3)) > 10.2 \
			and not walkable(at.x, at.y) and not (-p.y < 5.9 and absf(p.x) < 18.2))
	kit.tufts(spots, 5303, 0, Vector2(0.35, 0.7))

## The plaza's paving: pale washed stone, a ring of white cobbles two rows wide, dark washed stone
## outside it to the edge, cut by the flights.
func _plaza() -> void:
	var inner := CIRCLE_R - FLIGHT_DEPTH
	mound.cylinder(inner, CIRCLE_Y + 0.25, Vector3(0, (CIRCLE_Y - 0.25) / 2.0, 0), _dark(), 48)
	mound.ground_ring(Vector2.ZERO, COBBLES_R, inner - 0.002, CIRCLE_Y + 0.003, _dark())
	mound.ground_ring(Vector2.ZERO, STAR.x - 0.1, COBBLES_R, CIRCLE_Y + 0.003, _pale())
	var triangles := PackedVector2Array()
	for gap in _gaps():
		for k in 20:
			var p := _in_gap(gap, inner - 0.01, k / 20.0, 0.1)
			var q := _in_gap(gap, inner - 0.01, (k + 1) / 20.0, 0.1)
			var s := _in_gap(gap, CIRCLE_R + 0.02, k / 20.0, 0.1)
			var t := _in_gap(gap, CIRCLE_R + 0.02, (k + 1) / 20.0, 0.1)
			triangles.append_array([p, s, t, p, t, q])
	mound.ground(triangles, CIRCLE_Y + 0.003, _dark())
	mound.cobbles([[Kit.arc(Vector2.ZERO, COBBLES_R), 2]], CIRCLE_Y + 0.004, 5310)

## The flights down: treads of the same washed stone with a worn pale edge, grey sloped cheeks.
func _flights() -> void:
	var tread := _pale()
	var edge: Material = w.worn("washed", Color("fffaf0"))
	var grey: Material = w.worn("concrete", Color("c2beb5"))
	for flight in FLIGHTS:
		var angle: float = flight[0]
		var foot: float = flight[1]
		var half: float = flight[2]
		var risers: int = flight[3]
		var down := Kit.new(w, -angle, Vector3(CIRCLE.x, 0, CIRCLE.y)) # (x runs down the flight)
		for k in risers:
			var r0 := CIRCLE_R - FLIGHT_DEPTH + FLIGHT_DEPTH * k / risers
			var r1 := r0 + FLIGHT_DEPTH / risers + (0.25 if k == risers - 1 and half < 1.5 else 0.0)
			var top := CIRCLE_Y - (CIRCLE_Y - foot) * (k + 1) / risers + (0.003 if k == risers - 1 else 0.0)
			down.block(r0, r1, foot - 0.25, top, -half - 0.1, half + 0.1, tread)
			down.block(r0 - 0.05, r0 + 0.004, top + (CIRCLE_Y - foot) / risers - 0.03, top + (CIRCLE_Y - foot) / risers + 0.006, -half - 0.1, half + 0.1, edge)
		# The cheeks follow the bank down (short where the walk's borders and the drive's kerb begin).
		var ends := CIRCLE_R + 0.06 if half > 1.5 else (CIRCLE_R - 0.04 if absf(angle) < 0.1 else 7.45)
		var cheek := PackedVector2Array([Vector2(CIRCLE_R - FLIGHT_DEPTH - 0.12, foot - 0.2), Vector2(CIRCLE_R - FLIGHT_DEPTH - 0.12, CIRCLE_Y + 0.07), Vector2(CIRCLE_R - FLIGHT_DEPTH + 0.12, CIRCLE_Y + 0.07),
			Vector2(ends - 0.14, foot + 0.15), Vector2(ends, foot + 0.1), Vector2(ends, foot - 0.2)])
		for side in [-1.0, 1.0]:
			down.prism(cheek, 0.18, Vector3(0, 0, side * (half + 0.19)), grey)
			if half > 1.5: # the bank's own low wall along the walk
				down.prism(PackedVector2Array([Vector2(CIRCLE_R - 0.1, foot - 0.2), Vector2(CIRCLE_R - 0.1, CIRCLE_Y + 0.02), Vector2(CIRCLE_R + 0.05, CIRCLE_Y + 0.02),
					Vector2(7.5, foot + 0.09), Vector2(7.5, foot - 0.2)]), 0.12, Vector3(0, 0, side * (WALK_HALF + 0.12)), grey)
	# The north flight's apron across to the boulevard's walk.
	var apron := NORTH_APRON
	w.box(Vector3(apron.size.x, 0.1, apron.size.y), Vector3(apron.get_center().x, WALK_Y - 0.05, apron.get_center().y), tread)

## The grass bank sloping from the plaza's edge down to a low grey kerb, the kerb's ends by the flights
## painted yellow; at the drive it is steep and the kerb a low wall.
func _bank() -> void:
	var grey: Material = w.worn("concrete", Color("b9b5ac"))
	var yellow: Material = w.worn("plain", Color("e6b52f"))
	var steps := 26
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for gap in _gaps():
		var rows := [] # [point, normal] across, for every step along
		var feet: Array[Vector3] = []
		for k in steps + 1:
			var row := []
			var out := _foot(_in_gap(gap, 7.0, float(k) / steps, 0.28).angle())
			var low := CIRCLE_Y - (CIRCLE_Y - WALK_Y + 0.01) * clampf((out - CIRCLE_R) / 0.75, 0.25, 1.0)
			for i in 6:
				var t := i / 5.0
				var r := lerpf(CIRCLE_R, out, t)
				var p := _in_gap(gap, r, float(k) / steps, 0.28)
				var y := lerpf(CIRCLE_Y + 0.006, low, pow(t, 1.35))
				var fall := (CIRCLE_Y - low) * 1.35 * pow(maxf(t, 0.04), 0.35) / (out - CIRCLE_R)
				row.append([Vector3(p.x, y, p.y), Vector3(p.x / r * fall, 1.0, p.y / r * fall).normalized()])
			rows.append(row)
			feet.append(row[5][0])
		for k in steps:
			for i in 5:
				for corner in [rows[k][i], rows[k][i + 1], rows[k + 1][i + 1], rows[k][i], rows[k + 1][i + 1], rows[k + 1][i]]:
					tool.set_normal(corner[1])
					tool.add_vertex(corner[0])
		var gone := 0.0
		var total := 0.0
		for k in steps:
			total += feet[k].distance_to(feet[k + 1])
		for k in steps:
			var a := feet[k]
			var b := feet[k + 1]
			var length := a.distance_to(b)
			var by_flight := minf(gone + length / 2.0, total - gone - length / 2.0) < 0.75
			var top := (a.y + b.y) / 2.0 + 0.07
			mound.piece(Vector3(length + 0.05, top + 0.35, 0.16), Vector3((a.x + b.x) / 2.0, (top - 0.35) / 2.0, (a.z + b.z) / 2.0), yellow if by_flight else grey, -atan2(b.z - a.z, b.x - a.x))
			gone += length
	mound.mesh(w.commit(tool), Vector3.ZERO, _grass())
	var spots: Array[Vector3] = Kit.scatter(Rect2(-7.6, -7.6, 15.2, 15.2), 0.0, 0.42, 5320, func(p: Vector2) -> bool:
		return p.length() > CIRCLE_R + 0.12 and p.length() < _foot(p.angle()) - 0.12 and _clear_of_flights(p, 0.4))
	for i in spots.size():
		var p := Vector2(spots[i].x, spots[i].z)
		spots[i].y = _bank_y(p)
	mound.tufts(spots, 5321, 0, Vector2(0.3, 0.55))

## The bank's height at a point round the circle's middle.
static func _bank_y(p: Vector2) -> float:
	var out := _foot(p.angle())
	var low := CIRCLE_Y - (CIRCLE_Y - WALK_Y + 0.01) * clampf((out - CIRCLE_R) / 0.75, 0.25, 1.0)
	return lerpf(CIRCLE_Y, low, pow(clampf((p.length() - CIRCLE_R) / (out - CIRCLE_R), 0.0, 1.0), 1.35))

static func _clear_of_flights(p: Vector2, margin: float) -> bool:
	for flight in FLIGHTS:
		var out := Vector2.from_angle(flight[0])
		if p.dot(out) > 0.0 and absf(p.cross(out)) < float(flight[2]) + _side(flight[2], margin):
			return false
	return true

## The star, its points on the walk's line: eight points of clipped ground cover edged in white cobbles
## with grey stone between them; round them a ring of cobbles; outside it eight dark triangles edged
## in cobbles, every other one split by a spine of them.
func _star() -> void:
	var y := CIRCLE_Y + 0.004
	var grey: Material = w.worn("washed", Color("c4c6ca"))
	var lines := [[Kit.arc(Vector2.ZERO, POSTS_R + 0.07), 2]]
	var fine := []
	star.ground_ring(Vector2.ZERO, DISC_R - 0.05, POSTS_R, y, grey)
	var dark := PackedVector2Array()
	var soil := PackedVector2Array()
	for i in 8:
		var a := TAU * i / 8.0 + PI / 8.0
		var tip := Vector2.from_angle(a) * STAR.y
		var left := Vector2.from_angle(a - 0.25) * STAR.x
		var right := Vector2.from_angle(a + 0.25) * STAR.x
		dark.append_array([left, tip, right])
		lines.append([PackedVector2Array([left, tip]), 1])
		lines.append([PackedVector2Array([right, tip]), 1])
		if i % 2 == 0:
			lines.append([PackedVector2Array([Vector2.from_angle(a) * STAR.x, Vector2.from_angle(a) * (STAR.y - 0.2)]), 1])
		var point := Vector2.from_angle(TAU * i / 8.0) * POINT.y
		for side in [-1.0, 1.0]:
			var valley := Vector2.from_angle(TAU * i / 8.0 + side * PI / 8.0) * POINT.x
			fine.append([PackedVector2Array([valley, point]), 1])
			soil.append_array([Vector2.ZERO, valley, point])
	star.ground(dark, y + 0.001, _dark())
	star.ground(soil, y + 0.001, w.material("dirt", Color("4d4a33")))
	star.cobbles(lines, y + 0.002, 5330)
	star.cobbles(fine, y + 0.002, 5331, 0.14)
	var edge := Vector2.from_angle(PI / 8.0) * POINT.x - Vector2(POINT.y, 0)
	star.ground_cover(Kit.scatter(Rect2(-3.0, -3.0, 6.0, 6.0), CIRCLE_Y - 0.03, 0.15, 5332, func(p: Vector2) -> bool:
		var folded := Vector2.from_angle(absf(wrapf(p.angle(), -PI / 8.0, PI / 8.0))) * p.length()
		return p.length() > DISC_R + 0.04 and edge.normalized().cross(folded - Vector2(POINT.y, 0)) > 0.17), 5333, Kit.COVER_GREENS, 0.3)

## The middle: a low round of dark washed stone with a pale one in it, the six-sided granite pedestal,
## the tapering pole with its yellow halyard and the flag; round it six yellow posts banded in black on
## chipped black blocks, rusty chains between them.
func _middle() -> void:
	star.cylinder(DISC_R, 0.3, Vector3(0, CIRCLE_Y + 0.01, 0), _dark(), 40)
	star.cylinder(1.14, 0.32, Vector3(0, CIRCLE_Y + 0.02, 0), _pale(), 32)
	var granite: Material = w.material("concrete", Color("d2cdc6"))
	star.cylinder(0.64, 1.2, Vector3(0, CIRCLE_Y + 0.78, 0), granite, 6, 0.43)
	var foot := CIRCLE_Y + 1.38
	var steel: Material = w.material("plain", Color("d6d9da"))
	star.cylinder(0.13, 0.1, Vector3(0, foot + 0.05, 0), steel, 12)
	star.cylinder(0.078, 14.0 - foot, Vector3(0, (14.0 + foot) / 2.0, 0), steel, 10, 0.045)
	star.rod(Vector3(0.1, foot + 0.5, 0.02), Vector3(0.07, 13.8, 0.02), 0.012, Color("e2b84a"))
	star.piece(Vector3(0.06, 0.16, 0.05), Vector3(0.09, foot + 0.6, 0.0), w.material("plain", Color("8d9092")))
	var ball := SphereMesh.new()
	ball.radius = 0.1
	ball.height = 0.2
	ball.radial_segments = 10
	ball.rings = 5
	star.mesh(ball, Vector3(0, 14.08, 0), w.material("plain", Color("d1a83f")))
	star.flag(Vector3(0.06, 13.75, 0), Vector3.RIGHT, 1.8, 0.9, _flag_picture())
	var yellow: Material = w.material("plain", Color("eabf57"))
	var black: Material = w.material("plain", Color("232426"))
	var block: Material = w.material("stone", Color("3b3b3d"))
	var tops: Array[Vector3] = []
	for i in 6:
		var at := Vector2.from_angle(PI / 2.0 + TAU * i / 6.0) * (POSTS_R + 0.07)
		star.piece(Vector3(0.34, 0.2, 0.34), Vector3(at.x, CIRCLE_Y + 0.1, at.y), block, i * 0.7)
		star.taper(at, CIRCLE_Y + 0.2, CIRCLE_Y + 0.27, 0.17, 0.13, block)
		star.cylinder(0.045, 0.95, Vector3(at.x, CIRCLE_Y + 0.7, at.y), yellow, 10)
		for band in [0.42, 0.78, 1.12]:
			star.cylinder(0.048, 0.1, Vector3(at.x, CIRCLE_Y + band, at.y), black, 10)
		tops.append(Vector3(at.x, CIRCLE_Y + 1.1, at.y))
	for i in 6:
		star.chain(tops[i], tops[(i + 1) % 6], 0.42)

## The Philippine flag: blue over red, the white triangle at the hoist with the sun and three stars.
func _flag_picture() -> Image:
	var image := Image.create(84, 42, false, Image.FORMAT_RGBA8)
	for y in 42:
		for x in 84:
			var tone := Color("2146a8") if y < 21 else Color("c8202e")
			if x < 36.4 * (1.0 - absf(y + 0.5 - 21.0) / 21.0):
				tone = Color("f6f4ee")
				var off := Vector2(x - 11.5, y - 20.5)
				var ray := absf(wrapf(off.angle(), -PI / 8.0, PI / 8.0))
				if off.length() < 3.4 or (off.length() < 6.6 and ray < 0.16):
					tone = Color("f2c230")
			image.set_pixel(x, y, tone)
	for at in [Vector2i(2, 4), Vector2i(2, 36), Vector2i(29, 20)]:
		w._rect(image, at.x, at.y, 2, 2, Color("f2c230"))
	image.generate_mipmaps()
	return image

## Hedge rows round an arc of the bank, for the kit.
func _arc_hedge(a0: float, a1: float, r: float, width: float, height: float) -> Array:
	var rows := []
	var parts := maxi(1, ceili((a1 - a0) * r / 1.2))
	for i in parts:
		var a := Vector2.from_angle(lerpf(a0, a1, float(i) / parts)) * r
		var b := Vector2.from_angle(lerpf(a0, a1, float(i + 1) / parts)) * r
		rows.append([a, b, width, height, minf(_bank_y(a), _bank_y(b)) - 0.05])
	return rows

## The clipped hedges on the bank (the photos from SFJ): tall behind the plaza, green ones tipped red;
## low cushions on the boulevard's side; yellow-green blocks and white-topped little trees by the
## flights; the walk's hedges behind its fences.
func _hedges() -> void:
	mound.hedges(_arc_hedge(0.55, 1.45, 7.0, 0.75, 0.95) + _arc_hedge(-2.55, -2.2, 7.05, 0.7, 0.55), 5340)
	mound.hedges(_arc_hedge(2.72, 2.84, 7.0, 0.75, 0.8) + _arc_hedge(-1.02, -0.78, 7.05, 0.62, 0.5), 5341, Kit.RED_TIPS)
	mound.hedges(_arc_hedge(0.4, 0.44, 6.85, 0.5, 0.62) + _arc_hedge(-1.98, -1.9, 7.0, 0.7, 0.5) + _arc_hedge(-1.24, -1.2, 7.0, 0.55, 0.45), 5342, Kit.LIME)
	for tree in [[-2.82, 7.05], [2.5, 7.1]]:
		var p := Vector2.from_angle(tree[0]) * float(tree[1])
		mound.clipped_tree(Vector3(p.x, _bank_y(p) - 0.03, p.y), 0.5, Vector2(0.95, 0.5), 5343 + int(p.x * 10.0))
	var foot := WALK_Y - 0.05
	kit.hedges([[Vector2(HEDGE_LX, -8.0), Vector2(HEDGE_LX, -11.6), 0.6, 0.75, foot], [Vector2(HEDGE_LX, -13.2), Vector2(HEDGE_LX, -17.6), 0.6, 0.75, foot],
		[Vector2(-HEDGE_LX - 0.15, -13.8), Vector2(-HEDGE_LX - 0.15, -16.8), 0.7, 0.7, foot]], 5350)
	kit.hedges([[Vector2(-HEDGE_LX - 0.15, -8.2), Vector2(-HEDGE_LX - 0.15, -11.0), 0.7, 0.65, foot]], 5351, Kit.RED_TIPS)

# --- The walk ---------------------------------------------------------------------------------

## The walk: diamonds of pale washed stone between bands of dark, a small white stone where they cross,
## dark borders in long slabs, from the gate strip to the circle's flight.
func _walk() -> void:
	var pale := _pale()
	var dark := _dark()
	var white: Material = w.worn("plain", Color("f1ede4"))
	var end := CIRCLE_LZ - CIRCLE_R + 0.02
	_block(-PAVING, PAVING, WALK_Y - 0.1, WALK_Y, STRIP, end, pale)
	var joint: Material = w.material("plain", Color("4a4642"))
	for side in [-1.0, 1.0]:
		_block(side * PAVING, side * WALK_HALF, WALK_Y - 0.1, WALK_Y + 0.004, STRIP, end, dark)
		_block(side * PAVING - 0.012, side * PAVING + 0.012, WALK_Y - 0.1, WALK_Y + 0.006, STRIP, end, joint)
		var slab := STRIP + 0.6
		while slab < end:
			_block(side * PAVING, side * WALK_HALF, WALK_Y, WALK_Y + 0.0055, slab - 0.011, slab + 0.011, joint)
			slab += 1.25
	# The bands: two families at 45 degrees across the paving, clipped to it.
	var spacing := 0.9 * sqrt(2.0)
	var crossings: Array[float] = []
	var c := STRIP - 2.0 * PAVING
	while c < end + 2.0 * PAVING:
		crossings.append(c)
		for slope in [1.0, -1.0]:
			var t0 := maxf(-PAVING, STRIP - c) if slope > 0.0 else maxf(-PAVING, c - end)
			var t1 := minf(PAVING, end - c) if slope > 0.0 else minf(PAVING, c - STRIP)
			if t1 - t0 > 0.08:
				var mid := (t0 + t1) / 2.0
				kit.piece(Vector3(0.13, 0.006, (t1 - t0) * sqrt(2.0) - 0.06), _at(mid, c + slope * mid, WALK_Y + (0.0005 if slope > 0.0 else 0.0012)), dark, -slope * PI / 4.0)
		c += spacing
	for c1 in crossings:
		for c2 in crossings:
			var lx := (c2 - c1) / 2.0
			var lz := (c1 + c2) / 2.0
			if absf(lx) < PAVING - 0.1 and lz > STRIP + 0.1 and lz < end - 0.1:
				kit.piece(Vector3(0.17, 0.008, 0.17), _at(lx, lz, WALK_Y + 0.002), white, PI / 4.0)

## Either side of the walk on the grass: patches of cobble pavers by its borders, thick rough stone
## benches, dark bollard lights with amber lenses, low iron fences between white posts, a blue bin.
func _walk_sides() -> void:
	var pavers: Material = w.worn("pavers", Color("8f9a78"))
	var white: Material = w.material("plain", Color("e4e1d6"))
	for side in [-1.0, 1.0]:
		for lz in BENCHES:
			_block(side * WALK_HALF, side * (FENCE_LX - 0.12), WALK_Y - 0.1, WALK_Y - 0.012, lz - 1.7, lz + 1.4, pavers)
			kit.slab_bench(_at(side * BENCH_LX, lz), false, 1.9)
		var lz := STRIP + 1.4
		while lz < CIRCLE_LZ - CIRCLE_R - 1.2:
			kit.bollard(_at(side * BOLLARD_LX, lz))
			lz += 3.0
		var near := STRIP + 0.4
		var far := CIRCLE_LZ - CIRCLE_R - 1.4
		for h in [0.14, 0.5]:
			kit.bar(_at(side * FENCE_LX, near, WALK_Y + h), _at(side * FENCE_LX, far, WALK_Y + h), 0.014)
		var count := roundi((far - near) / 0.2)
		for k in count + 1:
			var at := _at(side * FENCE_LX, lerpf(near, far, float(k) / count))
			kit.bar(at, at + Vector3(0, 0.62, 0), 0.009)
		var posts := roundi((far - near) / 2.1)
		for k in posts + 1:
			kit.cylinder(0.035, 0.78, _at(side * FENCE_LX, lerpf(near, far, float(k) / posts), WALK_Y + 0.36), white, 8)
	var blue: Material = w.material("plain", Color("2f5c9e"))
	kit.piece(Vector3(0.42, 0.72, 0.42), _at(-2.95, 7.5, WALK_Y + 0.36), blue)
	kit.piece(Vector3(0.48, 0.09, 0.48), _at(-2.95, 7.5, WALK_Y + 0.76), w.material("plain", Color("264b83")))

## The parking between the walk and the drive: pavers with grass in them (empty: no cars), yellow
## wheel stops at the bays' heads.
func _parking() -> void:
	var a := fence_world(PARK_LX, STRIP + 0.6)
	var b := fence_world(PARK_LX, PARK_LZ)
	var to_drive := func(lz: float) -> Vector2:
		return Vector2(DRIVE_WEST, GATE.y + ((DRIVE_WEST - GATE.x) * INWARD.x - lz) / -INWARD.y)
	var c: Vector2 = to_drive.call(PARK_LZ)
	var d: Vector2 = to_drive.call(STRIP + 0.6)
	w._ground(PackedVector2Array([a, b, c, a, c, d]), WALK_Y, w.worn("pavers", Color("b4bca0")))
	var yellow: Material = w.worn("plain", Color("e6b52f"))
	var lz := STRIP + 1.8
	while lz < PARK_LZ - 0.8:
		_block(HEDGE_LX + 0.62, HEDGE_LX + 0.78, WALK_Y, WALK_Y + 0.11, lz - 0.75, lz + 0.75, yellow)
		lz += 2.5
	var spots: Array[Vector3] = Kit.scatter(Rect2(HEDGE_LX + 0.5, -PARK_LZ, 11.0, 9.5), WALK_Y, 0.95, 5360, func(p: Vector2) -> bool:
		return on_parking(fence_world(p.x, -p.y).x, fence_world(p.x, -p.y).y))
	kit.tufts(spots, 5361, 2, Vector2(0.3, 0.5))

## Royal palms round the circle and along the walk. (Those that Rotonda 2's view or the Main Building's
## would slice are fade groups, hidden from there.)
func _palms() -> void:
	var places := []
	for palm in [[-2.78, 7.4, 10.4], [-2.12, 7.45, 11.8]]:
		places.append(_circle_palm(palm[0], palm[1], palm[2]))
	for palm in [[-3.95, 7.4, 9.6], [-3.95, 12.4, 10.8], [HEDGE_LX, 12.4, 10.2], [HEDGE_LX, 7.4, 11.2], [HEDGE_LX - 0.2, 18.5, 11.6]]:
		var at := fence_world(palm[0], palm[1])
		places.append([Vector3(at.x, WALK_Y - 0.03, at.y), palm[2]])
	var plain := Kit.new(w)
	plain.royal_palms(places, 5200)
	kit.grouped(WEST_PALMS, func() -> void:
		var at := fence_world(-3.95, 18.2)
		plain.royal_palms([_circle_palm(2.62, 7.35, 10.9), [Vector3(at.x, WALK_Y - 0.03, at.y), 9.8]], 5201))
	kit.grouped(EAST_PALMS, func() -> void:
		plain.royal_palms([_circle_palm(1.12, 7.35, 11.4), _circle_palm(-0.66, 7.1, 10.8)], 5202))

## A palm on the circle's bank for the kit: at a world angle and radius, this tall.
func _circle_palm(angle: float, r: float, height: float) -> Array:
	var p := Vector2.from_angle(angle) * r
	return [Vector3(CIRCLE.x + p.x, _bank_y(p) - 0.05, CIRCLE.y + p.y), height]

## The big shade trees by the parking, thin young ones across the walk, lady palms by the gatehouse's
## steps, a red cordyline, and the leaves they drop.
func _trees() -> void:
	for i in PARK_TREES.size():
		w._spreading_tree(kit.frame * _at(PARK_TREES[i].x, PARK_TREES[i].y), 8.8 - i * 0.7, 5100 + i, w.SHADE_GREENS)
	for tree in [[-6.6, 9.4, 5.8], [-9.6, 7.9, 6.4]]:
		w._spreading_tree(kit.frame * _at(tree[0], tree[1]), tree[2], 5110 + int(tree[1]), w.SUNNY_GREENS)
	var straps := []
	for spot in [[-3.95, 6.35, 0.95], [-4.5, 6.0, 0.8], [-4.4, 6.6, 0.7], [3.95, 6.3, 0.9], [4.55, 6.05, 0.75], [15.2, 5.3, 0.8], [-15.3, 5.4, 0.85], [16.2, 5.2, 0.7]]:
		straps.append([kit.frame * _at(spot[0], spot[1], WALK_Y - 0.03), spot[2]])
	w._strap_bed(straps, 1.4, 1.3, 5120)
	var reds: Array[Color] = [Color("33161f"), Color("4c1f28"), Color("6a2b32"), Color("86403d"), Color("a5614f")]
	w._strap_bed([[kit.frame * _at(-5.2, 12.6, WALK_Y - 0.03), 1.0], [kit.frame * _at(-5.6, 12.0, WALK_Y - 0.03), 0.8], [kit.frame * _at(-5.0, 11.9, WALK_Y - 0.03), 0.7]], 1.5, 1.15, 5121, reds)
	var random := RandomNumberGenerator.new()
	random.seed = 5130
	var fallen: Array[Vector3] = []
	for i in 190:
		var lx := random.randf_range(-10.0, 12.0)
		var lz := random.randf_range(STRIP + 0.3, 19.6)
		if i % 3 == 0: # gathered along the walk's borders
			lx = (WALK_HALF + absf(random.randfn(0.0, 0.25))) * (1.0 if i % 2 else -1.0)
		var at := fence_world(lx, lz)
		if at.x < DRIVE_WEST - 0.3 and at.distance_to(CIRCLE) > 7.8 and at.distance_to(Vector2(-196.6, 84.3)) > 10.0:
			fallen.append(Vector3(at.x, WALK_Y + 0.014 if walkable(at.x, at.y) else WALK_Y - 0.01, at.y))
	for i in 40:
		var r := sqrt(random.randf_range(12.6, 38.0))
		var a := random.randf() * TAU
		fallen.append(Vector3(CIRCLE.x + cos(a) * r, CIRCLE_Y + 0.014, CIRCLE.y + sin(a) * r))
	w._litter(fallen, 5131)

## Swan-neck lamps on the plaza's edge and along the walk, their bells hanging over the paving.
func _lamps() -> void:
	for a in PLAZA_LAMPS:
		mound.swan_lamp(Vector3(cos(a) * LAMP_R, CIRCLE_Y, sin(a) * LAMP_R), Vector3(-cos(a), 0, -sin(a)), 3.9)
	for spot in WALK_LAMPS:
		kit.swan_lamp(_at(spot.x, spot.y), Vector3(-signf(spot.x), 0, 0), 3.9)

## The EVACUATION SITE 5 sign by the walk's head: a pale yellow board on one post, facing the circle.
func _sign() -> void:
	var pale := Color("ecd98f")
	kit.cylinder(0.045, 2.5, _at(SIGN.x, SIGN.y, WALK_Y + 1.25), w.material("plain", pale), 10)
	kit.piece(Vector3(1.6, 0.74, 0.04), _at(SIGN.x, SIGN.y + 0.05, 2.25), w.material("plain", pale))
	_label("EVACUATION", SIGN.x, 2.43, SIGN.y + 0.08, 1.72, 0.44, true)
	_label("SITE 5", SIGN.x, 2.08, SIGN.y + 0.08, 1.2, 0.44, true)

# --- The gate strip ---------------------------------------------------------------------------

## A label on a face of the gate strip: facing inward (towards the campus) or out to the street.
func _label(text: String, lx: float, y: float, lz: float, width: float, height: float, inward: bool) -> void:
	var at := fence_world(lx, lz)
	var label: Label3D = w.panel(text, Vector3(at.x, y, at.y), width, height, Color("2c2a29"))
	var facing := INWARD if inward else -INWARD
	label.rotation.y = atan2(facing.x, facing.y)
	label.double_sided = false

## The gatehouse (153008): four white piers with a groove at waist height, the band with its words set
## back between their heads, a wide cornice stepping out over both, the glass pyramid with its
## diagonal lattice; inside, cream beams and pillars, the turnstiles, the guard's counter and the iron
## gates folded back on the street side; three steps of washed stone up from the walk.
func _gatehouse() -> void:
	var white: Material = w.material("stucco", Color("f6f5f0"))
	var trim: Material = w.material("plain", Color("f4f2ec"))
	var shade: Material = w.material("plain", Color("c9c6bd"))
	var cream: Material = w.material("stucco", Color("ecdcba"))
	var h := HOUSE_HALF
	_block(-h, h, WALK_Y - 0.1, GATE_Y, 0.2, STEPS.x, w.worn("washed", Color("d9dadd")))
	var x := -h + 0.8
	while x < h:
		_block(x - 0.012, x + 0.012, GATE_Y, GATE_Y + 0.004, 0.3, STEPS.x, w.material("plain", Color("8e8a84")))
		x += 0.8
	for k in 3:
		var lz0: float = STEPS.x + (STEPS.y - STEPS.x) * k / 3.0
		var lz1: float = STEPS.x + (STEPS.y - STEPS.x) * (k + 1) / 3.0
		var top := GATE_Y - (GATE_Y - WALK_Y) * k / 3.0
		_block(-h + PIER, h - PIER, WALK_Y - 0.1, top, lz0, lz1, w.worn("washed", Color("a9a6a3")))
		_block(-h + PIER, h - PIER, top - 0.03, top + 0.005, lz1 - 0.05, lz1 + 0.004, w.worn("washed", Color("f3efe6")))
	var band := Vector2(GATE_Y + 2.95, GATE_Y + 3.85)
	for side in [-1.0, 1.0]:
		for lz in [0.2, STEPS.x - PIER]:
			var x0: float = side * (h - PIER)
			var x1: float = side * h
			_block(x0 - side * 0.05, x1 + side * 0.05, WALK_Y - 0.1, GATE_Y + 0.92, lz - 0.05, lz + PIER + 0.05, white)
			_block(x0 - side * 0.02, x1 + side * 0.02, GATE_Y + 0.92, GATE_Y + 0.96, lz - 0.02, lz + PIER + 0.02, shade)
			_block(x0 - side * 0.05, x1 + side * 0.05, GATE_Y + 0.96, GATE_Y + 1.08, lz - 0.05, lz + PIER + 0.05, white)
			_block(x0, x1, GATE_Y + 1.08, band.y, lz, lz + PIER, white)
			_block(x0 - side * 0.05, x1 + side * 0.05, band.y - 0.1, band.y, lz - 0.05, lz + PIER + 0.05, trim)
		# Inside, cream pillars and side beams stand against the white piers.
		_block(side * (h - PIER - 0.3), side * (h - PIER + 0.02), GATE_Y, band.x - 0.3, 1.5, 2.0, cream)
		_block(side * (h - 0.5), side * (h - 0.05), band.x, band.y, 0.5, STEPS.x - 0.4, white)
	_block(-h + PIER - 0.02, h - PIER + 0.02, band.x, band.y, 0.4, 0.8, white)
	_block(-h + PIER - 0.02, h - PIER + 0.02, band.x, band.y, STEPS.x - 0.72, STEPS.x - 0.22, white)
	_block(-h + PIER, h - PIER, band.x - 0.32, band.x, 1.5, 1.95, cream)
	_block(-h + PIER, h - PIER, band.x - 0.3, band.x, STEPS.x - 0.7, STEPS.x - 0.4, cream)
	# The cornice: two steps out over the piers, a dark gutter on its edge.
	_block(-h - 0.22, h + 0.22, band.y, band.y + 0.16, 0.0, STEPS.x + 0.22, trim)
	_block(-h - 0.55, h + 0.55, band.y + 0.16, band.y + 0.4, -0.33, STEPS.x + 0.55, white)
	_block(-h - 0.6, h + 0.6, band.y + 0.4, band.y + 0.47, -0.38, STEPS.x + 0.6, w.material("plain", Color("7d8a86")))
	_label("LAUS DEO SEMPER 1933", 0.0, (band.x + band.y) / 2.0, STEPS.x - 0.2, 4.1, 0.62, true)
	_label("HOLY ANGEL UNIVERSITY", 0.0, (band.x + band.y) / 2.0 - 0.1, 0.38, 4.2, 0.5, false)
	kit.cylinder(0.32, 0.05, _at(0.0, 0.36, band.y - 0.02), w.material("plain", Color("3f4a3c")), 20, -1.0, Basis(Vector3.RIGHT, PI / 2.0))
	_pyramid(band.y + 0.47)
	# The turnstiles and the guard's counter.
	var iron: Material = w.material("plain", Kit.IRON)
	for lx in [-1.6, 0.0, 1.6]:
		var at := _at(lx, TURNSTILES - 0.1, GATE_Y)
		kit.piece(Vector3(0.2, 0.9, 0.5), at + Vector3(0, 0.45, 0), w.material("metal", Color("c3c8ca")))
		kit.piece(Vector3(0.24, 0.05, 0.54), at + Vector3(0, 0.92, 0), iron)
		# (its three arms on their slanted hub: one level across the way, two folded down)
		kit.rod(at + Vector3(0.1, 0.78, 0), at + Vector3(0.62, 0.78, 0), 0.02, Color("d3d7d8"))
		for fold in [-0.2, 0.2]:
			kit.rod(at + Vector3(0.1, 0.76, 0), at + Vector3(0.3, 0.42, fold), 0.02, Color("d3d7d8"))
	_block(1.85, 2.2, GATE_Y, GATE_Y + 0.98, 1.2, 2.5, w.material("wood", Color("6b4a36")))
	_block(1.78, 2.27, GATE_Y + 0.98, GATE_Y + 1.03, 1.15, 2.55, w.material("plain", Color("332a25")))
	kit.piece(Vector3(0.5, 0.05, 0.5), _at(0.0, STEPS.x / 2.0, band.x + 0.1), w.glow(Color("fff1d6"), 0.2, 2.4))
	kit.omni(_at(0.0, STEPS.x / 2.0 + 0.4, band.x - 0.4), 2.4, 7.0)
	# The iron gates on the street side, each leaf swung half back.
	for side in [-1.0, 1.0]:
		kit.iron_line(Vector2(side * (h - PIER - 0.06), -0.3), Vector2(side * 0.95, -0.75), GATE_Y + 0.05, GATE_Y + 2.1, 0.14)

## The gatehouse's glass pyramid on the cornice at y: panes set in a white diagonal lattice, white hips,
## a spike on top.
func _pyramid(y: float) -> void:
	var white: Material = w.material("plain", Color("eef1ef"))
	var out := HOUSE_HALF + 0.4
	var near := STEPS.x + 0.4
	var tip := _at(0.0, near / 2.0 - 0.1, y + 2.15)
	var corners := [_at(-out, -0.2, y), _at(out, -0.2, y), _at(out, near, y), _at(-out, near, y)]
	var tones: Array[Color] = [Color("a9cdd2"), Color("bcdadd"), Color("98bfc7"), Color("cfe5e6")]
	var random := RandomNumberGenerator.new()
	random.seed = 5400
	var panes := {}
	for tone in tones:
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		panes[tone] = tool
	var n := 7
	for i in 4:
		var a: Vector3 = corners[i]
		var b: Vector3 = corners[(i + 1) % 4]
		var normal := (b - a).cross(tip - a).normalized()
		if normal.y < 0.0:
			normal = -normal
		# (u along the eave, v up to the tip: the lattice's lines run beside the two hips)
		var on := func(u: float, v: float) -> Vector3: return a + (b - a) * u + (tip - a) * v
		for row in n:
			for column in n - row:
				for half in (2 if column < n - row - 1 else 1):
					var tri := [on.call(float(column) / n, float(row) / n), on.call((column + 1.0) / n, float(row) / n), on.call(float(column) / n, (row + 1.0) / n)] if half == 0 \
						else [on.call((column + 1.0) / n, float(row) / n), on.call((column + 1.0) / n, (row + 1.0) / n), on.call(float(column) / n, (row + 1.0) / n)]
					var tool: SurfaceTool = panes[tones[random.randi_range(0, 3)]]
					tool.set_normal(normal)
					var order := [0, 1, 2] if ((tri[1] as Vector3) - tri[0]).cross((tri[2] as Vector3) - tri[0]).dot(normal) < 0.0 else [0, 2, 1]
					for k in order:
						tool.add_vertex(tri[k])
		for k in range(1, n):
			var t := float(k) / n
			kit.rod(a.lerp(b, t) + normal * 0.01, a.lerp(tip, t) + normal * 0.01, 0.018, Color("eef1ef"))
			kit.rod(b.lerp(a, t) + normal * 0.01, b.lerp(tip, t) + normal * 0.01, 0.018, Color("eef1ef"))
		kit.rod(a, tip, 0.045, Color("eef1ef"))
		kit.rod(a, b, 0.05, Color("eef1ef"))
	for tone in panes:
		kit.mesh(w.commit(panes[tone]), Vector3.ZERO, w.material("plain", tone)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	kit.cylinder(0.05, 0.5, tip + Vector3(0, 0.2, 0), white, 8, 0.01)

## The colonnade either side of the gatehouse (153020, 153024): its floor of grey washed stone with a
## dark X in every bay, borders and cross rows of beige tiles with a dark one here and there; cream
## pillars on both rows with a waist moulding and dark carved panels, cream beams, the dark slatted
## ceiling, a thin roof with its rafters' dark ends; stone benches and round lights along the inner row.
func _colonnade() -> void:
	var trim: Material = w.material("stucco", Color("f1e6ca"))
	var grey: Material = w.worn("washed", Color("cfd2d6"))
	var dark := _dark()
	var beige: Array[Material] = [w.worn("plain", Color("e3d3b4")), w.worn("plain", Color("d8c6a4")), w.worn("plain", Color("5c5753"))]
	var slat: Material = w.material("plain", Color("2c2723"))
	var wood: Material = w.material("plain", Color("3b2f29"))
	var random := RandomNumberGenerator.new()
	random.seed = 5410
	for side in [-1.0, 1.0]:
		var x0: float = side * COLONNADE.x
		var x1: float = side * COLONNADE.y
		_block(x0, x1, WALK_Y - 0.1, GATE_Y, 0.2, ROWS.y + 0.4, grey)
		# The tiles: a row along each edge and one across at every pillar.
		var lx: float = COLONNADE.x + 0.15
		while lx < COLONNADE.y - 0.1:
			for lz in [ROWS.x + 0.48, ROWS.y - 0.48]:
				var tone := 2 if random.randf() < 0.12 else random.randi_range(0, 1)
				kit.piece(Vector3(0.285, 0.006, 0.25), _at(side * lx, lz, GATE_Y + 0.001), beige[tone])
			lx += 0.3
		for pillar in PILLARS:
			var lz := ROWS.x + 0.75
			while lz < ROWS.y - 0.6:
				kit.piece(Vector3(0.25, 0.006, 0.285), _at(side * pillar, lz, GATE_Y + 0.001), beige[2 if random.randf() < 0.12 else random.randi_range(0, 1)])
				lz += 0.3
		var edges: Array[float] = [COLONNADE.x]
		edges.append_array(PILLARS)
		for i in edges.size() - 1:
			var a := Vector2(side * (edges[i] + 0.16), ROWS.x + 0.64)
			var b := Vector2(side * (edges[i + 1] - 0.16), ROWS.y - 0.64)
			for cross in [[a, b], [Vector2(a.x, b.y), Vector2(b.x, a.y)]]:
				var p: Vector2 = cross[0]
				var q: Vector2 = cross[1]
				var mid := (p + q) / 2.0
				kit.piece(Vector3(0.24, 0.005, p.distance_to(q) - 0.2), _at(mid.x, mid.y, GATE_Y + (0.0004 if cross[0] == a else 0.001)), dark, atan2(q.x - p.x, -(q.y - p.y)))
		for pillar in PILLARS:
			_pillar(side * pillar, ROWS.x)
			if pillar < PILLARS[3] + 0.1: # the beam across each pair
				_block(side * pillar - 0.15, side * pillar + 0.15, COL_CEILING + 0.02, COL_CEILING + 0.3, ROWS.x, ROWS.y - 0.22, trim)
		_block(x0, side * PILLARS[3], COL_CEILING, COL_CEILING + 0.33, ROWS.x - 0.22, ROWS.x + 0.22, trim)
		# The dark slatted ceiling; over it the thin roof, its rafters' ends and its dark edge.
		lx = COLONNADE.x + 0.15
		while lx < PILLARS[3]:
			_block(side * lx - 0.045, side * lx + 0.045, COL_CEILING + 0.33, COL_CEILING + 0.42, ROWS.x - 0.1, ROWS.y + 0.1, slat)
			lx += 0.26
		lx = COLONNADE.x + 0.4
		while lx < PILLARS[3]:
			_block(side * lx - 0.045, side * lx + 0.045, COL_CEILING + 0.34, COL_CEILING + 0.46, ROWS.x - 0.75, ROWS.y + 0.75, wood)
			lx += 0.6
		_block(x0, side * (PILLARS[3] + 0.3), COL_CEILING + 0.46, COL_CEILING + 0.53, ROWS.x - 0.85, ROWS.y + 0.85, wood)
		_block(x0, side * (PILLARS[3] + 0.3), COL_CEILING + 0.53, COL_CEILING + 0.6, ROWS.x - 0.8, ROWS.y + 0.8, w.worn("concrete", Color("e6e2d8")))
		for bench in BENCHES_COL:
			# Round lights on the beam, and between the slats.
			kit.piece(Vector3(0.18, 0.18, 0.08), _at(side * bench, ROWS.x + 0.24, COL_CEILING + 0.17), w.glow(Color("fff1d6"), 0.15, 2.0))
			kit.piece(Vector3(0.28, 0.05, 0.28), _at(side * bench, COL_MIDDLE, COL_CEILING + 0.3), w.glow(Color("fff1d6"), 0.15, 2.0))
		kit.omni(_at(side * BENCHES_COL[1], COL_MIDDLE, COL_CEILING - 0.35), 2.0, 7.5)

func _pillar(lx: float, row: float) -> void:
	kit.walk_pillar(_at(lx, row, GATE_Y), COL_CEILING + 0.02, [Vector2(0, 1), Vector2(0, -1), Vector2(1, 0), Vector2(-1, 0)], 0.26, Color("4a413a"), Color("2b2725"))

## The colonnade's inner row: its pillars and their beam, the benches between them, and the low hedges
## on the grass before it.
func _inner_row() -> void:
	var trim: Material = w.material("stucco", Color("f1e6ca"))
	var low := []
	for side in [-1.0, 1.0]:
		for pillar in PILLARS:
			_pillar(side * pillar, ROWS.y)
		_block(side * COLONNADE.x, side * PILLARS[3], COL_CEILING, COL_CEILING + 0.33, ROWS.y - 0.22, ROWS.y + 0.22, trim)
		_block(side * PILLARS[3] - side * 0.3, side * PILLARS[4] + side * 0.3, COL_CEILING, COL_CEILING + 0.42, ROWS.y - 0.24, ROWS.y + 0.24, trim)
		for bench in BENCHES_COL:
			kit.slab_bench(_at(side * bench, ROWS.y - 0.475, GATE_Y), true, 1.9)
			kit.piece(Vector3(0.18, 0.18, 0.08), _at(side * bench, ROWS.y - 0.24, COL_CEILING + 0.17), w.glow(Color("fff1d6"), 0.15, 2.0))
		low.append([Vector2(side * 5.7, -5.15), Vector2(side * 8.9, -5.15), 0.55, 0.5, WALK_Y - 0.05])
		low.append([Vector2(side * 10.3 + (0.9 if side > 0.0 else 0.0), -5.15), Vector2(side * 13.4, -5.15), 0.55, 0.5, WALK_Y - 0.05])
	kit.hedges(low, 5352)

## The pavilions at the colonnade's ends: open on cream pillars (the colonnade's last), a beam round
## their heads and a hipped roof of clay tiles with capped hips and its rafters' ends under the eaves.
func _pavilions() -> void:
	var trim: Material = w.material("stucco", Color("f1e6ca"))
	var wood: Material = w.material("plain", Color("3b2f29"))
	var clay: Material = kit.covering("clay", Color("ffffff"))
	var caps: Material = w.material("plain", Color("8f4a33"))
	var top := COL_CEILING + 0.42
	for side in [-1.0, 1.0]:
		var x0: float = minf(side * PILLARS[3], side * PILLARS[4])
		var x1: float = maxf(side * PILLARS[3], side * PILLARS[4])
		_block(x0 - 0.3, x1 + 0.3, COL_CEILING, top, ROWS.x - 0.24, ROWS.x + 0.24, trim)
		for lx in [x0, x1]:
			_block(lx - 0.24, lx + 0.24, COL_CEILING + 0.005, top - 0.005, ROWS.x, ROWS.y - 0.24, trim)
		_block(x0, x1, top - 0.08, top - 0.02, ROWS.x, ROWS.y, w.material("plain", Color("2c2723")))
		var area := Rect2(x0 - 1.0, -ROWS.y - 1.0, x1 - x0 + 2.0, ROWS.y - ROWS.x + 2.0)
		var lx := area.position.x + 0.25
		while lx < area.end.x:
			for edge in [-ROWS.y - 0.62, -ROWS.x + 0.62]:
				kit.piece(Vector3(0.09, 0.11, 0.7), Vector3(lx, top + 0.05, edge), wood)
			lx += 0.55
		kit.block(area.position.x, area.end.x, top + 0.06, top + 0.13, area.position.y, area.end.y, wood)
		kit.hip_roof(area, top + 0.13, 1.7, clay, caps)
		kit.piece(Vector3(0.3, 0.05, 0.3), _at((x0 + x1) / 2.0, COL_MIDDLE, COL_CEILING + 0.3), w.glow(Color("fff1d6"), 0.15, 2.0))

## The fence on the street: a low cream wall, cream piers every three metres, iron bars with a band of
## rings and spear tips, from the strip's west end to the Main Building's corner, broken by the
## gatehouse and the car gate (each run from one lx to another).
func _fence(runs: Array) -> void:
	for run: Vector2 in runs:
		_block(run.x, run.y, WALK_Y - 0.05, 0.55, 0.05, 0.35, w.material("stucco", Color("ece0bf")))
		_block(run.x, run.y, 0.55, 0.62, 0.02, 0.38, w.material("plain", Color("f1e9d2")))
		var count := maxi(1, roundi((run.y - run.x) / 3.0))
		for k in count + 1:
			var lx: float = lerpf(run.x, run.y, float(k) / count)
			kit.pier(Vector2(lx, -0.2), 0.25, WALK_Y, 2.75, 0.4)
			if k < count:
				kit.iron_line(Vector2(lx + 0.25, -0.2), Vector2(lerpf(run.x, run.y, float(k + 1) / count) - 0.25, -0.2), 0.62, 2.35, 0.16)

## The car gate across the drive at the fence line: two cream piers and the iron gate between them,
## closed, its top a shallow curve.
func _car_gate() -> void:
	for lx in [CAR_GATE.x, CAR_GATE.y]:
		kit.pier(Vector2(lx, -0.2), 0.34, DRIVE_Y, 3.0, 0.45)
	var middle := (CAR_GATE.x + CAR_GATE.y) / 2.0
	for leaf in [[CAR_GATE.x + 0.36, middle - 0.03, false], [middle + 0.03, CAR_GATE.y - 0.36, true]]:
		var falls: bool = leaf[2]
		kit.curved_iron(Vector2(leaf[0], -0.2), Vector2(leaf[1], -0.2), DRIVE_Y + 0.08, func(t: float) -> float: return lerpf(2.25, 2.6, smoothstep(0.0, 1.0, 1.0 - t if falls else t)), 0.15)

## The small guardhouse inside the car gate: white walls on a grey plinth, sliding windows in frames, a
## flat roof stepping out over them.
func _guardhouse() -> void:
	var white: Material = w.material("stucco", Color("f1eee6"))
	var frame: Material = w.material("plain", Color("d8dad8"))
	var glass: Material = w.material("glass", Color("4c5f6b"))
	var g := GUARDHOUSE
	_block(g.position.x, g.end.x, WALK_Y - 0.1, WALK_Y + 2.45, g.position.y, g.end.y, white)
	_block(g.position.x - 0.04, g.end.x + 0.04, WALK_Y - 0.1, WALK_Y + 0.3, g.position.y - 0.04, g.end.y + 0.04, w.material("concrete", Color("b1ada4")))
	_block(g.position.x - 0.12, g.end.x + 0.12, WALK_Y + 2.45, WALK_Y + 2.53, g.position.y - 0.12, g.end.y + 0.12, frame)
	_block(g.position.x - 0.3, g.end.x + 0.3, WALK_Y + 2.53, WALK_Y + 2.72, g.position.y - 0.3, g.end.y + 0.3, white)
	_block(g.position.x + 0.22, g.end.x - 0.22, WALK_Y + 0.95, WALK_Y + 2.05, g.end.y, g.end.y + 0.03, frame)
	_block(g.end.x, g.end.x + 0.03, WALK_Y + 0.95, WALK_Y + 2.05, g.position.y + 0.22, g.end.y - 0.22, frame)
	var mid := (g.position + g.end) / 2.0
	for half in [-1.0, 1.0]:
		_block(mid.x + half * 0.3 - 0.26, mid.x + half * 0.3 + 0.26, WALK_Y + 1.02, WALK_Y + 1.98, g.end.y, g.end.y + 0.045, glass)
		_block(g.end.x, g.end.x + 0.045, WALK_Y + 1.02, WALK_Y + 1.98, mid.y + half * 0.3 - 0.26, mid.y + half * 0.3 + 0.26, glass)
	_block(g.position.x + 0.15, g.end.x - 0.15, WALK_Y + 0.88, WALK_Y + 0.95, g.end.y, g.end.y + 0.09, frame)
	kit.omni(_at(mid.x + 0.9, g.end.y + 0.6, WALK_Y + 2.2), 1.6, 5.0)

## The bronze angel on its dark red pedestal on the lawn by the parking. (Its figure is one of the
## Epiphany's angels cast in bronze until there are photos of its own.)
func _angel() -> void:
	var red: Material = w.material("stucco", Color("74483f"))
	var trim: Material = w.material("plain", Color("55342d"))
	var at := Vector2(ANGEL.x, -ANGEL.y)
	kit.piece(Vector3(1.7, 0.24, 1.7), Vector3(at.x, WALK_Y + 0.08, at.y), w.worn("concrete", Color("b3aea5")))
	kit.taper(at, WALK_Y + 0.2, WALK_Y + 0.34, 0.68, 0.56, trim)
	kit.piece(Vector3(1.04, 1.0, 1.04), Vector3(at.x, WALK_Y + 0.84, at.y), red)
	kit.taper(at, WALK_Y + 1.34, WALK_Y + 1.46, 0.53, 0.64, trim)
	kit.piece(Vector3(1.28, 0.1, 1.28), Vector3(at.x, WALK_Y + 1.51, at.y), red)
	kit.piece(Vector3(0.5, 0.3, 0.02), Vector3(at.x, WALK_Y + 0.9, at.y - 0.53), w.material("plain", Color("3c3430")))
	var bronze := StandardMaterial3D.new()
	bronze.albedo_color = Color("8d6a45")
	bronze.vertex_color_use_as_albedo = true
	bronze.roughness = 0.9
	bronze.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT
	bronze.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	var model: Node = (load("res://models/epiphany_angels.glb") as PackedScene).instantiate()
	var figure := (model.find_child("AngelS2", true, false) as MeshInstance3D).mesh
	kit.mesh(figure, Vector3(at.x, WALK_Y + 1.56, at.y), bronze, Basis(Vector3.UP, PI)).name = "Bronze angel"
	model.free()
