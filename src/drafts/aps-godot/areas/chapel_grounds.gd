extends RefCounted
## The ground round the chapel, from Sean's photos (assets/CHAPEL) and the drawing measured off them that Sean
## approved (2026-12-31).
##
## In front the parking: stamped slates with the university's seal in them, open to the west road, a white kerb
## round it. Behind the kerb, on both sides, a paved ring leaves the road, passes round the parking and climbs to
## the chapel's front corners, a railing along its outside. With the ring two black walks go all the way round the
## chapel: the south one from the parking by St. Joseph Hall along the lawn and round the bend to the Formation
## Center, the north one along the road, inside its kerb. Between walks and chapel lie the lawns, worn to earth
## under slender trees, bamboo and palms, with the green picnic sheds and the generator in its cage.
##
## The parking and the ring are given in chapel metres (chapel.gd) for the south side: the two sides are alike.
## What stands on the lawns is in world metres.

const Kit := preload("res://campus_kit.gd")
const Chapel := preload("res://areas/chapel.gd")
const Roads := preload("res://roads.gd")

const PLAZA_Y := -0.04
const LAWN_Y := -0.2
const GRASS_Y := -0.18 ## what a walker stands on there
const EARTH_Y := -0.182 ## the bare earth, over the mown lawn (-0.195)
const EARTH := Color(1.13, 1.12, 1.22) ## (its tint: sandy, a little pink, paler than the kind's own brown)
const WALK_Y := -0.15 ## the walks' asphalt

## (chapel metres, the south side) The kerb round the parking, the ring's outer edge, and the two sides of the
## ramp between them, from the chapel's front corner down.
const KERB: Array[Vector2] = [Vector2(-7.8, 23.7), Vector2(-9.7, 25.8), Vector2(-12.5, 27.3), Vector2(-15.4, 27.9), Vector2(-18.5, 27.3),
	Vector2(-21.6, 25.4), Vector2(-23.9, 22.5), Vector2(-26.2, 19.3), Vector2(-29.4, 14.8), Vector2(-31.2, 12.5)]
const RING: Array[Vector2] = [Vector2(-3.2, 25.2), Vector2(-5.4, 28.2), Vector2(-9.4, 30.7), Vector2(-14, 32), Vector2(-18, 31.9),
	Vector2(-22, 30.2), Vector2(-25.5, 26.9), Vector2(-28.3, 23.9)]
const RAMP_IN: Array[Vector2] = [Vector2(-6.05, 15.6), Vector2(-6.3, 18), Vector2(-6.8, 21), Vector2(-7.8, 23.7)]
const RAMP_OUT: Array[Vector2] = [Vector2(-1.78, 19.11), Vector2(-2.3, 22.5), Vector2(-3.2, 25.2)]
## The way in off the west road: half its length, where the paving begins to slope down and the road's edge (world x).
const MOUTH := 24.2
const EDGE_X := -53.6
const ROAD_X := -55.0
## The seal's middle in the paving; the banners along the road (z) and the one at each front corner.
const SEAL := Vector2(-19.8, 0.0)
const FLAGS: Array[float] = [-9.8, -5.9, -4.0, 3.7, 5.7, 10.0]
const FLAG_X := -31.45
const CORNER_FLAG := Vector2(-5.8, 14.1)

## The south walk's middle line (world x, z), and both walks' width.
const SOUTH_WALK: Array[Vector2] = [Vector2(-26.2, 97.5), Vector2(-26.1, 95.2), Vector2(-25.3, 92.8), Vector2(-23.6, 91.1), Vector2(-20.9, 90.1),
	Vector2(-16.9, 89.6), Vector2(-11.9, 89.55), Vector2(1.1, 89.55), Vector2(14.1, 89.55), Vector2(19.1, 89.3), Vector2(23.6, 87.7),
	Vector2(27.6, 84.4), Vector2(30.7, 80.0), Vector2(32.0, 76.0), Vector2(32.2, 72.8)]
const WALK_WIDE := 1.6
## The north walk's middle, across the road (roads.gd): it lies right inside the lawn's kerb.
const NORTH_ACROSS := 11.98
## The slanted bays' kerb by St. Joseph Hall's parking, a tooth to a bay: the lot's edge, how far the teeth reach
## into the lawn, the first tooth's foot, a tooth's and its front's length along x, how many, and the one left out
## where the walk starts (sjh.gd's bays).
const LOT_Z := 97.5
const TOOTH := {"deep": 1.12, "from": -42.19, "step": 2.9, "front": 2.37, "count": 24, "walk": 5}

## The row of tall dark trees along the north walk and round the bend, the slender crooked ones over the bare
## earth of either lawn (x, z, height); foxtail palms gone yellow on the strip by the cars, roped royal palms by the
## chapel, bamboo (x, z, radius).
const ROW: Array[Vector3] = [Vector3(-39.6, 14.0, 9.0), Vector3(-34.9, 14.1, 8.7), Vector3(-30.3, 13.9, 9.3), Vector3(-25.8, 14.1, 8.8), Vector3(-21.2, 14.0, 9.2),
	Vector3(-16.6, 13.9, 8.9), Vector3(-10.8, 14.1, 9.3), Vector3(-5.7, 14.0, 8.8), Vector3(-0.4, 13.9, 9.2), Vector3(4.8, 14.1, 9.0), Vector3(10.6, 14.4, 9.2),
	Vector3(14.1, 17.0, 8.9), Vector3(15.3, 21.4, 9.2), Vector3(15.6, 26.0, 8.9), Vector3(17.3, 30.2, 9.1)]
const NORTH_TREES: Array[Vector3] = [Vector3(-38.6, 21.8, 7.4), Vector3(-29.0, 21.2, 7.6), Vector3(-20.4, 25.2, 7.8), Vector3(-13.2, 28.6, 7.4), Vector3(-17.6, 34.6, 7.2),
	Vector3(-4.4, 30.2, 7.8), Vector3(3.8, 27.0, 7.4), Vector3(8.2, 33.0, 7.6)]
const SOUTH_TREES: Array[Vector3] = [Vector3(-23.6, 87.2, 7.0), Vector3(-15.4, 84.6, 7.8), Vector3(-9.3, 86.8, 7.2), Vector3(-3.6, 82.2, 7.9),
	Vector3(2.7, 86.6, 7.3), Vector3(8.9, 83.4, 7.7), Vector3(14.4, 86.8, 7.0), Vector3(12.8, 77.6, 6.8), Vector3(22.2, 76.4, 7.2),
	Vector3(29.2, 91.0, 7.4), Vector3(24.2, 93.6, 6.6)]
const FOXTAILS: Array[Vector3] = [Vector3(-20.6, 92.3, 3.6), Vector3(-8.4, 91.9, 4.2), Vector3(1.4, 92.0, 3.8), Vector3(11.3, 91.8, 4.4), Vector3(20.4, 91.9, 3.7)]
const PALMS: Array[Vector3] = [Vector3(-12.4, 81.2, 5.6), Vector3(-5.6, 78.8, 6.2)]
const NORTH_BAMBOO: Array[Vector3] = [Vector3(-48.4, 27.0, 1.2), Vector3(-43.0, 25.4, 1.2), Vector3(-32.0, 24.6, 1.1), Vector3(-23.4, 30.6, 1.0),
	Vector3(-10.6, 36.2, 1.0), Vector3(1.6, 38.2, 0.9), Vector3(10.6, 38.0, 0.9)]
const SOUTH_BAMBOO: Array[Vector3] = [Vector3(-19.2, 82.4, 1.0), Vector3(5.8, 79.4, 1.0), Vector3(16.0, 82.4, 0.9),
	Vector3(-48.6, 92.4, 1.2), Vector3(-43.0, 94.0, 1.2), Vector3(-37.4, 94.8, 1.1), Vector3(-31.8, 93.8, 1.0)]
## The picnic sheds: a row behind the trees along the north walk, a few in the corner by the Formation Center.
const SHEDS: Array[Vector2] = [Vector2(-13.8, 17.4), Vector2(-8.4, 17.4), Vector2(-3.0, 17.4), Vector2(2.4, 17.4), Vector2(7.8, 18.2),
	Vector2(32.3, 86.0), Vector2(32.3, 90.4), Vector2(32.3, 94.8)]
const ROW_END := 4 ## the last shed of the first row
const SHED_HALF := 1.55
## Bare earth where many feet and little sun come: x, z, width, depth.
const BARE: Array[Array] = [[-13.0, 18.0, 13.0, 8.0], [-3.0, 18.4, 14.0, 9.0], [7.0, 19.4, 13.0, 9.0], [-19.0, 24.6, 10.0, 8.0], [-9.0, 25.4, 13.0, 10.0], [2.0, 26.4, 13.0, 10.0],
	[-16.4, 32.4, 11.0, 8.0], [-5.0, 32.6, 13.0, 8.0], [6.8, 32.2, 11.0, 8.0], [-28.4, 21.0, 9.0, 6.0], [13.0, 27.6, 6.0, 9.0], [-36.0, 17.0, 11.0, 5.0], [-26.0, 15.6, 10.0, 4.4],
	[-22.4, 85.4, 9.0, 7.0], [-14.6, 82.6, 12.0, 10.0], [-5.6, 82.8, 13.0, 10.0], [4.0, 82.4, 13.0, 10.0], [12.4, 82.6, 10.0, 9.0], [-9.8, 87.0, 14.0, 4.0], [3.0, 87.2, 14.0, 3.8],
	[-1.0, 77.6, 10.0, 6.0], [13.6, 76.8, 9.0, 5.0], [22.0, 77.0, 7.0, 4.4], [30.4, 90.6, 7.0, 11.0]]
const GROUP := "ChapelGrounds"
## The generator in its cage on the south lawn, the red equipment in the north one, the EVACUATION SITE 3 sign,
## the red bin by the south side's first stairs, the folding board and the two cones before the front steps.
const GENERATOR := Rect2(18.6, 79.4, 7.0, 3.4)
const NORTH_CAGE := Rect2(15.4, 34.7, 3.6, 2.6)
const SIGN := Vector2(-1.2, 86.9)
const BIN := Vector2(-16.3, 76.7)
const BOARD := Vector2(-32.6, 60.8)
const CONES: Array[Vector2] = [Vector2(-32.4, 57.6), Vector2(-32.7, 63.2)]
const STUMPS: Array[Vector2] = [Vector2(13.6, 85.8), Vector2(15.1, 86.9), Vector2(-28.6, 17.6), Vector2(-33.2, 20.2)] ## of trees taken down
const STREET_LAMPS: Array[Vector2] = [Vector2(-48.4, 88.2), Vector2(-48.4, 30.6)] ## the grey ones on the grass by the ring's mouths
const MANHOLE := Vector2(-14.2, 87.7)
const TRESTLES: Array[Vector2] = [Vector2(-53.1, 51.55), Vector2(-53.1, 67.25)] ## striped, between the banners
const P_BOARDS: Array[Vector2] = [Vector2(-52.3, 44.6), Vector2(-52.3, 74.2)] ## yellow boards at the ring's mouths
const POTS: Array[Vector2] = [Vector2(-22.5, 58.1), Vector2(-22.6, 57.45), Vector2(-22.5, 60.7), Vector2(-22.6, 61.35)] ## by the middle doors
const RED_PANEL: Array[Vector2] = [Vector2(-22.0, 67.7), Vector2(-22.0, 69.5)] ## under its cloth, from and to

# --- Its shape --------------------------------------------------------------------------------

static var _in := PackedVector2Array()
static var _out := PackedVector2Array()
static var _kerb := PackedVector2Array()
static var _ring := PackedVector2Array()
static var _parking_half := PackedVector2Array() # (chapel metres, one side)
static var _ring_flat := PackedVector2Array()
static var _ramp := PackedVector2Array()
static var _south := PackedVector2Array()
static var _south_box := Rect2()

static func _shape() -> void:
	_in = Kit.smooth(PackedVector2Array(RAMP_IN), 5, Vector2.INF, KERB[1])
	_out = Kit.smooth(PackedVector2Array(RAMP_OUT), 6, Vector2.INF, RING[1])
	_kerb = Kit.smooth(PackedVector2Array(KERB), 5, RAMP_IN[RAMP_IN.size() - 2])
	_ring = Kit.smooth(PackedVector2Array(RING), 5, RAMP_OUT[RAMP_OUT.size() - 2])
	var west := ROAD_X - 0.14 - Chapel.ORIGIN.x
	_parking_half = PackedVector2Array([Vector2(-4.9, 0.0), Vector2(-6.0, 12.45)])
	_parking_half.append_array(_in.slice(0, -1))
	_parking_half.append_array(_kerb)
	_parking_half.append_array([Vector2(west, KERB[KERB.size() - 1].y), Vector2(west, 0.0)])
	_ring_flat = _kerb.duplicate()
	_ring_flat.append_array([Vector2(west, KERB[KERB.size() - 1].y), Vector2(west, MOUTH)])
	for i in _ring.size():
		_ring_flat.append(_ring[_ring.size() - 1 - i])
	_ramp = _in.duplicate()
	for i in _out.size():
		_ramp.append(_out[_out.size() - 1 - i])
	_south = Kit.smooth(PackedVector2Array(SOUTH_WALK), 4)
	_south_box = Rect2(_south[0], Vector2.ZERO)
	for p in _south:
		_south_box = _south_box.expand(p)
	_south_box = _south_box.grow(WALK_WIDE)

## The south walk's middle line (world).
static func south_line() -> PackedVector2Array:
	if _south.is_empty():
		_shape()
	return _south

## The north walk's middle line (world): along the road's lawn-side kerb from the ring's mouth on the west road,
## round the corner, past the APS front and round the patio bend to the Formation Center's sidewalk.
static var _north := PackedVector2Array()
static func north_line() -> PackedVector2Array:
	if _north.is_empty():
		var road := Roads.points()
		var lefts := Roads.lefts()
		for i in road.size():
			var p := road[i] - lefts[i] * (NORTH_ACROSS - 7.5)
			if _north_stretch(p):
				_north.append(p)
	return _north

static func _north_stretch(p: Vector2) -> bool:
	return p.y < Chapel.ORIGIN.y - MOUTH - 0.2 and p.x < 21.0

static func from_south_walk(at: Vector2) -> float:
	var line := south_line()
	var best := INF
	for i in line.size() - 1:
		best = minf(best, at.distance_squared_to(Geometry2D.get_closest_point_to_segment(at, line[i], line[i + 1])))
	return sqrt(best)

static func on_south_walk(x: float, z: float) -> bool:
	if _south.is_empty():
		_shape()
	return _south_box.has_point(Vector2(x, z)) and from_south_walk(Vector2(x, z)) < WALK_WIDE / 2.0 + 0.1

static func on_north_walk(x: float, z: float, across := NAN) -> bool:
	if not _north_stretch(Vector2(x, z)) or x < ROAD_X - 0.2 or z < 10.5:
		return false
	if is_nan(across):
		across = Roads.across(x, z)
	return absf(across - NORTH_ACROSS) < WALK_WIDE / 2.0 + 0.1

## How far down the ramp a point on it is: 0 at the chapel's floor, 1 at the ring (`q` in chapel metres, its z as a
## distance from the middle line).
static func _down(q: Vector2) -> float:
	var low := 0.0
	var high := 1.0
	for k in 9:
		var t := (low + high) / 2.0
		var a := _at(_in, t)
		var b := _at(_out, t)
		if (b - a).cross(q - a) > 0.0:
			low = t
		else:
			high = t
	return (low + high) / 2.0

static func _at(line: PackedVector2Array, t: float) -> Vector2:
	var s := t * (line.size() - 1)
	var i := mini(floori(s), line.size() - 2)
	return line[i].lerp(line[i + 1], s - i)

## The parking's, the ring's or the ramp's height at (x, z), or NAN.
static func paved(x: float, z: float) -> float:
	var q := Chapel.to_chapel(x, z)
	q.y = absf(q.y)
	if q.x < -33.3 or q.x > -1.5 or q.y > 33.0:
		return NAN
	if _ramp.is_empty():
		_shape()
	if q.x > -8.2 and q.y > 15.0 and Geometry2D.is_point_in_polygon(q, _ramp):
		return lerpf(Chapel.FLOOR, PLAZA_Y, _down(q))
	if Geometry2D.is_point_in_polygon(q, _parking_half) or Geometry2D.is_point_in_polygon(q, _ring_flat):
		return PLAZA_Y - 0.15 * clampf((EDGE_X - x) / (EDGE_X - ROAD_X), 0.0, 1.0)
	return NAN

## Inside the loop road from the last of its carriageway on, over the kerb: the lawns with everything on them (the
## chapel, the Formation Center and the plants still stand in the way).
static func on_lawn(x: float, z: float) -> bool:
	return x > ROAD_X - 0.5 and x < 37.5 and z > 10.5 and z < 106.9 and Roads.across(x, z) > 10.55

static func walkable(x: float, z: float) -> bool:
	return on_lawn(x, z) or not is_nan(paved(x, z))

static func floor_height(x: float, z: float) -> float:
	if x < ROAD_X - 0.2 or x > 37.2 or z < 10.8 or z > 106.6:
		return NAN
	var paving := paved(x, z)
	if not is_nan(paving):
		return paving
	if on_south_walk(x, z):
		return WALK_Y
	var across := Roads.across(x, z)
	if on_north_walk(x, z, across):
		return WALK_Y
	if across > 11.14:
		return GRASS_Y
	return 0.0 if across > 10.86 else NAN # the kerb's top

# --- What stands in the way -------------------------------------------------------------------

const CELL := 3.0
static var _solids := {} # cell -> [[a, b, radius], ...]

## The clipped hedges at the foot of the boxes and the wings, each [from, to] in chapel metres on the south side.
static func hedge_rows() -> Array:
	var rows := []
	for i in Chapel.BOXES.size():
		var box: Array = Chapel.BOXES[i]
		# (a round one before the end of each, so that the units' fans show beside it)
		var middle: float = box[3] - 0.25 if i else 0.2
		var half := 0.2
		rows.append([Chapel.beside(middle - half, Chapel.BOX_OUT + 0.72), Chapel.beside(middle + half, Chapel.BOX_OUT + 0.72)])
	var foot := PackedVector2Array()
	for p in Chapel.wing():
		if p.y > 10.4 and p.y < 18.9:
			foot.append(p)
	var line := Kit.aside(foot, -Chapel.LEDGE_WIDE - 0.62)
	for i in range(0, line.size() - 3, 4):
		rows.append([line[i], line[mini(i + 3, line.size() - 1)]])
	return rows

## The red-tipped hedges behind the ring's railing, [from, to] in chapel metres on the south side.
static func ring_rows() -> Array:
	if _ring.is_empty():
		_shape()
	var line := Kit.aside(_ring, 1.05)
	var rows := []
	for i in range(3, line.size() - 6, 4):
		rows.append([line[i], line[i + 3]])
	return rows

static func bollards() -> Array[Vector2]:
	var posts: Array[Vector2] = []
	var line := south_line()
	for side: float in [-1.0, 1.0]:
		var beside := Kit.aside(line, side * 1.2)
		for i in range(37, line.size() - 4, 5):
			posts.append(beside[i])
	var north := north_line()
	var lawn := Kit.aside(north, -1.25)
	for i in range(14, north.size() - 4, 9):
		posts.append(lawn[i])
	return posts

static func _solid(a: Vector2, b: Vector2, radius: float) -> void:
	var box := Rect2(a, Vector2.ZERO).expand(b).grow(radius)
	for i in range(floori(box.position.x / CELL), floori(box.end.x / CELL) + 1):
		for j in range(floori(box.position.y / CELL), floori(box.end.y / CELL) + 1):
			var key := Vector2i(i, j)
			if not _solids.has(key):
				_solids[key] = []
			(_solids[key] as Array).append([a, b, radius])

static func _fill() -> void:
	if _ring.is_empty():
		_shape()
	for tree in trees():
		_solid(Vector2(tree.x, tree.y), Vector2(tree.x, tree.y), 0.34)
	for palm in FOXTAILS + PALMS:
		_solid(Vector2(palm.x, palm.y), Vector2(palm.x, palm.y), 0.3)
	for clump in NORTH_BAMBOO + SOUTH_BAMBOO:
		_solid(Vector2(clump.x, clump.y), Vector2(clump.x, clump.y), clump.z)
	for shed in SHEDS:
		_solid(shed, shed, 0.95)
		for x: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]:
				var post := shed + Vector2(x, z) * (SHED_HALF - 0.2)
				_solid(post, post, 0.18)
	for post in bollards() + [SIGN]:
		_solid(post, post, 0.2)
	for stump in STUMPS:
		_solid(stump, stump, 0.24)
	for lamp in STREET_LAMPS:
		_solid(lamp, lamp, 0.26)
	for thing: Array in [[BIN, 0.36], [BOARD, 0.42], [CONES[0], 0.26], [CONES[1], 0.26]]:
		_solid(thing[0], thing[0], thing[1])
	for at in TRESTLES:
		_solid(at - Vector2(0, 0.8), at + Vector2(0, 0.8), 0.3)
	for at in P_BOARDS:
		_solid(at - Vector2(0, 0.35), at + Vector2(0, 0.35), 0.3)
	for pot in POTS:
		_solid(pot, pot, 0.33)
	_solid(RED_PANEL[0] - Vector2(0.3, 0), RED_PANEL[1] - Vector2(0.3, 0), 0.4)
	for cage: Rect2 in [GENERATOR, NORTH_CAGE]:
		var corners := [cage.position, Vector2(cage.end.x, cage.position.y), cage.end, Vector2(cage.position.x, cage.end.y)]
		for i in 4:
			_solid(corners[i], corners[(i + 1) % 4], 0.22)
	for side: float in [-1.0, 1.0]:
		for z in FLAGS:
			_solid(Chapel.to_world(Vector2(FLAG_X, z)), Chapel.to_world(Vector2(FLAG_X, z)), 0.16)
		var there := func(p: Vector2) -> Vector2: return Chapel.to_world(Vector2(p.x, p.y * side))
		_solid(there.call(CORNER_FLAG), there.call(CORNER_FLAG), 0.16)
		for row: Array in hedge_rows() + ring_rows():
			_solid(there.call(row[0]), there.call(row[1]), 0.42)
		for line: PackedVector2Array in [_out, _ring]: # the railing
			for i in line.size() - 1:
				_solid(there.call(line[i]), there.call(line[i + 1]), 0.24)

static func blocked(x: float, z: float) -> bool:
	if _solids.is_empty():
		_fill()
	var here: Variant = _solids.get(Vector2i(floori(x / CELL), floori(z / CELL)))
	if here == null:
		return false
	var at := Vector2(x, z)
	for solid: Array in here:
		if at.distance_squared_to(Geometry2D.get_closest_point_to_segment(at, solid[0], solid[1])) < solid[2] * solid[2]:
			return true
	return false

static func trees() -> Array[Vector3]:
	return ROW + NORTH_TREES + SOUTH_TREES

static var _props: Array[Dictionary] = []

## All that stands high on the lawns, one fade group each (named ChapelProp<n>): what it is, its place, how far out
## and how high its crown (or roof) reaches. aps.gd fades one out while it covers the student on the screen.
static func props() -> Array[Dictionary]:
	if _props.is_empty():
		var add := func(kind: String, at: Vector2, tall: float, half: float, foot: float, top: float) -> void:
			_props.append({"name": "ChapelProp%d" % _props.size(), "kind": kind, "at": at, "tall": tall, "half": half, "foot": LAWN_Y + foot, "top": LAWN_Y + top})
		for places: Array in [["row", ROW], ["north tree", NORTH_TREES], ["south tree", SOUTH_TREES]]:
			for p: Vector3 in places[1]:
				add.call(places[0], Vector2(p.x, p.y), p.z, p.z * 0.38, p.z * 0.4, p.z * 0.93)
		for places: Array in [["north bamboo", NORTH_BAMBOO], ["south bamboo", SOUTH_BAMBOO]]:
			for p: Vector3 in places[1]:
				add.call(places[0], Vector2(p.x, p.y), p.z, p.z + 1.3, 0.0, 9.4)
		for p in FOXTAILS:
			add.call("foxtail", Vector2(p.x, p.y), p.z, 1.6, p.z - 0.9, p.z + 1.3)
		for p in PALMS:
			add.call("palm", Vector2(p.x, p.y), p.z, 2.1, p.z - 1.0, p.z + 1.7)
		for p in SHEDS:
			add.call("shed", p, 0.0, SHED_HALF + 0.2, 1.9, 2.95)
	return _props

## Whether one of them fades out here whatever it covers: from the APS road, the patio and the canteen the camera
## stands over the north lawn, so its trees go; on that lawn, facing the chapel, the row along the walk behind the
## student does.
static func cleared(kind: String, x: float, z: float) -> bool:
	if not (kind in ["row", "north tree", "north bamboo"]) or z > 46.0 or x < -56.0:
		return false
	var across := Roads.across(x, z)
	return across < 11.05 or (kind == "row" and across > 14.6)

## How worn the ground is: 1 in the middle of a patch of bare earth, 0 at its edge and on the lawn.
static func bare(x: float, z: float) -> float:
	var worn := 0.0
	for patch: Array in BARE:
		worn = maxf(worn, smoothstep(1.0, 0.45, (Vector2(x - patch[0], z - patch[1]) / Vector2(patch[2], patch[3]) * 2.0).length()))
	for tree in trees():
		worn = maxf(worn, smoothstep(1.0, 0.45, Vector2(x, z).distance_to(Vector2(tree.x, tree.y)) / 2.0))
	return worn

## Where grass grows on these lawns: not on the paving, the walks, the stairs or in the middle of the bare earth.
static func grassy(x: float, z: float) -> bool:
	if not is_nan(paved(x, z)) or Chapel.walkable(x, z) or Chapel.blocked(x, z) or on_south_walk(x, z) or on_north_walk(x, z):
		return false
	if z > LOT_Z - TOOTH["deep"] - 0.2 and x > -44.2 and x < 28.2:
		return false # the slanted bays' kerb
	return bare(x, z) < 0.5

## Which side of the chapel is looked at from a spot inside the loop road, together 1: x its front, from the parking,
## the ring and the front terrace (the camera faces east), y its south side, from that terrace, lawn and walk (north),
## z its north side (south, from over the APS road). They hand over round the front corners, further out past the ramps.
static func sides(x: float, z: float) -> Vector3:
	var p := Chapel.to_chapel(x, z)
	if Chapel.in_hall(p):
		return Vector3.RIGHT
	var away := absf(p.y)
	var corner := lerpf(-1.2, -6.5, smoothstep(25.0, 29.0, away))
	var side := smoothstep(corner - 2.0, corner + 2.0, p.x) * smoothstep(-0.9, 0.3, Chapel.by_wall(p).y if p.x < 23.4 else 1.0)
	if p.y < 0.0:
		side = maxf(side, smoothstep(31.5, 35.5, away))
	return Vector3(1.0 - side, side if p.y > 0.0 else 0.0, side if p.y < 0.0 else 0.0)

## 1 over the kerb of the loop road, on its lawn's side: a camera that looks at APS from the road turns right round
## crossing it, so it is one step wide.
static func over_kerb(x: float, z: float) -> float:
	return smoothstep(10.95, 11.2, Roads.across(x, z)) if x > -56.0 and x < 38.0 and z > 10.0 and z < 108.0 else 0.0

## How far the camera faces the chapel's front here, on the west road too; its south side; its north side.
static func front_for(x: float, z: float) -> float:
	var from_road := smoothstep(24.0, 32.0, z) * (1.0 - smoothstep(-24.0, -18.0, x))
	return lerpf(from_road, sides(x, z).x, over_kerb(x, z))

static func south_for(x: float, z: float) -> float:
	return sides(x, z).y * over_kerb(x, z) * (1.0 - smoothstep(34.0, 37.0, x)) * (1.0 - smoothstep(LOT_Z - 0.3, LOT_Z + 1.1, z))

static func north_for(x: float, z: float) -> float:
	return sides(x, z).z * over_kerb(x, z) * (1.0 - smoothstep(34.0, 37.0, x))

## Facing the north side the camera stands over APS: all beyond the lawn's kerb at the student's x is cut away.
static func north_cut(x: float) -> float:
	if x <= 8.5:
		return 11.1
	if x < 17.8:
		return 20.5 - sqrt(9.4 * 9.4 - (x - 8.5) * (x - 8.5))
	return 22.5 + sqrt(maxf(0.0, 11.4 * 11.4 - (x - 29.5) * (x - 29.5))) if x < 29.5 else 34.0

## On the APS road, facing APS, the lawn from here on with the chapel on it (its trees are gone, cleared()), as they
## would hide the student; only where the chapel stands before them, x from..to.
const APS_CUT := 25.2
const APS_CUT_X := Vector2(-29.0, 22.0)
## Facing the front it stands over PGN, MGN and the boulevard's gateway: all beyond the west road is cut away.
const FRONT_CUT := -62.4

# --- Building it ------------------------------------------------------------------------------

var w: RefCounted
var kit: Kit ## the world's own frame
var here: Kit ## the chapel's
var kerbing: Material
var marks := [] ## the rain's marks on the kerbs, laid together at the end (chapel metres)

func build(world: RefCounted) -> void:
	w = world
	kit = Kit.new(w)
	here = Kit.new(w, 0.0, Vector3(Chapel.ORIGIN.x, Chapel.FLOOR, Chapel.ORIGIN.y))
	kerbing = w.material("stucco", Color("f6f3ea"))
	if _ring.is_empty():
		_shape()
	kit.grouped(GROUP, func() -> void:
		_parking()
		_seal()
		_ring_and_ramps()
		_walks()
		_teeth()
		_bare()
		_planting()
		_shed_ground()
		_cages()
		_things()
		_strewn()
		_street_lamps()
		_oil()
		_lamps()
		here.stains(marks))

static func _world(line: PackedVector2Array, side := 1.0) -> PackedVector2Array:
	var there := PackedVector2Array()
	for p in line:
		there.append(Chapel.to_world(Vector2(p.x, p.y * side)))
	return there

## The parking: slates stamped in concrete, a broomed strip sloping down to the road, the white kerb round it, the
## banners along the road.
func _parking() -> void:
	var shape := PackedVector2Array([Vector2(EDGE_X, Chapel.ORIGIN.y - KERB[KERB.size() - 1].y), Vector2(EDGE_X, Chapel.ORIGIN.y + KERB[KERB.size() - 1].y)])
	var south := _world(_kerb)
	south.reverse()
	shape.append_array(south)
	var inner := _world(_in)
	inner.reverse()
	shape.append_array(inner.slice(1))
	shape.append_array([Chapel.to_world(Vector2(-4.9, 12.45)), Chapel.to_world(Vector2(-4.9, -12.45))])
	shape.append_array(_world(_in, -1.0))
	shape.append_array(_world(_kerb, -1.0).slice(1))
	kit.flat(shape, PLAZA_Y, w.worn("slates", Color("ffffff")))
	kit.surface(1, 24, func(u: float, v: float) -> Vector3:
		return Vector3(lerpf(ROAD_X - 0.02, EDGE_X, u), lerpf(PLAZA_Y - 0.15, PLAZA_Y, u), Chapel.ORIGIN.y + lerpf(-MOUTH, MOUTH, v)), Vector3.UP, w.worn("broomed", Color("e6e2d8")))
	for side: float in [-1.0, 1.0]:
		# The kerb goes on up the ramp's inner side as a low wall.
		var line := PackedVector3Array()
		var n := _in.size() - 1
		for i in n:
			line.append(Vector3(_in[i].x, 0.17 + Chapel.PLAZA * i / n, _in[i].y * side))
		for p in _kerb:
			line.append(Vector3(p.x, 0.17 + Chapel.PLAZA, p.y * side))
		here.sweep(line, 0.24, 1.5, kerbing)
		_paint_worn(line, side)
		_mouldy(line, 0.125, n)
	var tones := [Color("b63a32"), Color("2f4f9a"), Color("efcf33")]
	for i in FLAGS.size():
		kit.banner(Vector3(Chapel.ORIGIN.x + FLAG_X, PLAZA_Y, Chapel.ORIGIN.y + FLAGS[i]), 3.4, Vector3.BACK, Vector2(1.16, 1.75), _cloth(tones[i if i < 3 else 5 - i]))
	for side: float in [-1.0, 1.0]:
		here.banner(Vector3(CORNER_FLAG.x, 0.0, CORNER_FLAG.y * side), 3.75, Vector3.BACK, Vector2(1.16, 1.75), _cloth(tones[2]))

## The black that eats up a white kerb from its foot, on both its sides and over its top; where it is the ramp's wall (its
## first `walls` points), runs down it.
func _mouldy(line: PackedVector3Array, half: float, walls: int) -> void:
	for way: float in [-1.0, 1.0]:
		var edge := PackedVector3Array()
		for i in line.size():
			var along := (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
			edge.append(line[i] + along.cross(Vector3.UP).normalized() * half * way)
		marks.append([edge, Vector3(0, -0.2, 0), 0.85, Kit.Stain.DAMP, 0.17])
		marks.append([edge.slice(0, walls + 1), Vector3(0, -1.1, 0), 0.6, Kit.Stain.RUNS, 0.9])
		marks.append([edge, line, 0.62, Kit.Stain.BLOTCHES])

## Where feet and tyres have scraped the kerb, its concrete shows: short grey stretches laid over its edges.
func _paint_worn(line: PackedVector3Array, side: float) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 7300 + int(side)
	var bare_stone: Material = w.material("concrete", Color("cfcabd"))
	for i in range(1, line.size() - 1):
		if random.randf() > 0.3:
			continue
		var way := line[i + 1] - line[i]
		var at := line[i].lerp(line[i + 1], random.randf_range(0.25, 0.75))
		here.piece(Vector3(0.12, 0.012, random.randf_range(0.18, 0.5)), at + Vector3(0, -0.001, 0) + way.cross(Vector3.UP).normalized() * 0.07 * (1.0 if random.randf() < 0.5 else -1.0), bare_stone, atan2(way.x, way.z))

## A banner's cloth: its north half white, its south half `tone`, hemmed, a darker fold line where they meet.
func _cloth(tone: Color) -> Image:
	var wide := roundi(1.75 * w.SPRITE_TEXELS)
	var tall := roundi(1.16 * w.SPRITE_TEXELS)
	var image := Image.create(wide, tall, false, Image.FORMAT_RGBA8)
	for y in tall:
		for x in wide:
			var cloth := Color("f3f0e6") if y < tall / 2 else tone
			if x < 3 or x > wide - 4 or y < 2 or y > tall - 3:
				cloth = cloth.darkened(0.13)
			elif absi(y - tall / 2) < 1:
				cloth = cloth.darkened(0.18)
			elif (x * 7 + y * 13) % 19 == 0:
				cloth = cloth.darkened(0.05)
			image.set_pixel(x, y, cloth)
	image.generate_mipmaps()
	return image

## The university's seal laid in pale stone in the paving, the right way up for whoever comes in from the road: an eagle
## with spread wings, before it a dark shield with HAU on a band and two clouds, plumes under it. (Drawn off the drone
## photo: a texel of it is 0.7 cm across and 1.7 cm deep.)
func _seal() -> void:
	var light: Material = w.worn("washed", Color("fbe3bd"))
	var warm: Material = w.worn("washed", Color("eac295"))
	var dark: Material = w.worn("washed", Color("6f5b4c"))
	var lay := func(shape: Array, y: float, made: Material, side := 1.0) -> void:
		var outline := PackedVector2Array()
		for p: Vector2 in shape:
			outline.append(Chapel.to_world(Vector2(SEAL.x + (200.0 - p.y) * 0.01696, SEAL.y + p.x * side * 0.00705)))
		kit.flat(outline, PLAZA_Y + y, made)
	var oval := func(at: Vector2, size: Vector2) -> Array:
		return range(16).map(func(k: int) -> Vector2: return at + Vector2(cos(TAU * k / 16.0) * size.x, sin(TAU * k / 16.0) * size.y))
	for side: float in [-1.0, 1.0]:
		# A wing: its shoulder, the notch of its upper feathers, its long tip.
		lay.call([Vector2(38, 104), Vector2(62, 88), Vector2(92, 82), Vector2(140, 88), Vector2(190, 110), Vector2(225, 134), Vector2(246, 152), Vector2(232, 153),
			Vector2(262, 188), Vector2(286, 200), Vector2(330, 208), Vector2(304, 222), Vector2(286, 224), Vector2(280, 238), Vector2(225, 243), Vector2(160, 246), Vector2(112, 236),
			Vector2(112, 148), Vector2(96, 131), Vector2(70, 126), Vector2(82, 118), Vector2(74, 106)], 0.006, light, side)
		# Its feathers, dark lines fanning out from the shoulder.
		for feather: Array in [[Vector2(120, 128), Vector2(190, 150), Vector2(238, 182)], [Vector2(122, 142), Vector2(196, 172), Vector2(262, 206)], [Vector2(124, 158), Vector2(190, 192), Vector2(246, 224)],
				[Vector2(124, 176), Vector2(176, 206), Vector2(214, 234)], [Vector2(122, 196), Vector2(156, 218), Vector2(176, 238)], [Vector2(118, 214), Vector2(134, 228), Vector2(140, 240)]]:
			lay.call([feather[0], feather[1], feather[2], feather[1] + Vector2(-3, 4.5)], 0.011, dark, side)
		lay.call([Vector2(86, 90), Vector2(136, 96), Vector2(186, 118), Vector2(134, 102)], 0.011, warm, side)
		# The plumes under it.
		lay.call([Vector2(68, 238), Vector2(85, 238), Vector2(78, 290), Vector2(74, 330), Vector2(58, 331), Vector2(66, 288)], 0.006, light, side)
		lay.call([Vector2(98, 238), Vector2(114, 238), Vector2(115, 280), Vector2(110, 309), Vector2(96, 308), Vector2(102, 278)], 0.006, light, side)
		lay.call([Vector2(34, 262), Vector2(68, 246), Vector2(62, 272)], 0.006, warm, side)
	lay.call(oval.call(Vector2(0, 108), Vector2(41, 26)), 0.006, light)
	lay.call([Vector2(-112, 131), Vector2(-30, 128), Vector2(30, 128), Vector2(112, 131), Vector2(112, 152), Vector2(-112, 152)], 0.006, light)
	lay.call([Vector2(-116, 146), Vector2(116, 146), Vector2(118, 204), Vector2(82, 244), Vector2(0, 290), Vector2(-82, 244), Vector2(-118, 204)], 0.011, warm)
	lay.call([Vector2(-110, 151), Vector2(110, 151), Vector2(112, 202), Vector2(78, 239), Vector2(0, 281), Vector2(-78, 239), Vector2(-112, 202)], 0.016, dark)
	lay.call([Vector2(-112, 150), Vector2(-74, 150), Vector2(112, 203), Vector2(110, 206), Vector2(92, 226), Vector2(-112, 178)], 0.021, light)
	lay.call(oval.call(Vector2(68, 163), Vector2(33, 7.5)), 0.021, light)
	lay.call(oval.call(Vector2(52, 160), Vector2(14, 8.5)), 0.021, light)
	lay.call(oval.call(Vector2(-38, 226), Vector2(42, 6.5)), 0.021, light)
	lay.call(oval.call(Vector2(-52, 222), Vector2(16, 7.5)), 0.021, light)
	# H A U down the band.
	for letter: Array in [["H", Vector2(-70, 171)], ["A", Vector2(-8, 188)], ["U", Vector2(54, 205)]]:
		for row in 5:
			for column in 3:
				if Kit.SMALL[letter[0]][row][column] == "1":
					var p: Vector2 = letter[1] + Vector2((column - 1.5) * 8.0, (row - 2.5) * 4.6 + (column - 1.0) * 2.2)
					lay.call([p, p + Vector2(8.2, 0), p + Vector2(8.2, 4.8), p + Vector2(0, 4.8)], 0.026, dark)

## The ring behind the parking and its climb to the chapel's front corners: small stamped setts gone mossy, a kerb and
## a dark three-railed railing on the lawn's side.
func _ring_and_ramps() -> void:
	var paving: Material = w.worn("stamped", Color("ffffff"))
	var rail: Material = w.material("plain", Color("4c4742"))
	for side: float in [-1.0, 1.0]:
		var shape := _world(_kerb, side)
		shape.append_array([Vector2(EDGE_X, Chapel.ORIGIN.y + KERB[KERB.size() - 1].y * side), Vector2(EDGE_X, Chapel.ORIGIN.y + MOUTH * side)])
		var outer := _world(_ring, side)
		outer.reverse()
		shape.append_array(outer)
		kit.flat(shape, PLAZA_Y, paving)
		here.surface(18, 4, func(u: float, v: float) -> Vector3:
			var p := _at(_in, u).lerp(_at(_out, u), v)
			return Vector3(p.x, Chapel.PLAZA * u, p.y * side), Vector3.UP, paving)
		# The outer kerb: a wall beside the ramp, a kerb round the ring, up to the road.
		var line := PackedVector3Array()
		var n := _out.size() - 1
		for i in n:
			line.append(Vector3(_out[i].x, 0.16 + Chapel.PLAZA * i / n, _out[i].y * side))
		for p in _ring:
			line.append(Vector3(p.x, 0.16 + Chapel.PLAZA, p.y * side))
		here.sweep(line, 0.22, 1.7, kerbing)
		_paint_worn(line, side * 2.0)
		_mouldy(line, 0.115, n)
		# A line across the foot of the ramp.
		here.strip(PackedVector2Array([Vector2(KERB[0].x, KERB[0].y * side), Vector2(RING[0].x, RING[0].y * side)]), 0.24, PLAZA_Y + 0.006, kerbing)
		# The railing, a post about every 1.7 m.
		var gone := 1.7
		var last := line[0]
		for i in range(1, line.size()):
			gone += line[i].distance_to(line[i - 1])
			if gone >= 1.7 or i == line.size() - 1:
				here.bar(line[i] - Vector3(0, 0.02, 0), line[i] + Vector3(0, 1.0, 0), 0.03, rail)
				if i > 1:
					for h: float in [0.36, 0.67, 0.98]:
						here.bar(last + Vector3(0, h, 0), line[i] + Vector3(0, h, 0), 0.024 if h < 0.9 else 0.03, rail)
				last = line[i]
				gone = 0.0

## The two black walks: old asphalt between worn cream kerbs, cracked here and there.
func _walks() -> void:
	var asphalt: Material = w.worn("road", Color("a89f92"))
	var edge: Material = w.material("stucco", Color("eeeade"))
	var south := south_line()
	kit.strip(south, WALK_WIDE, WALK_Y, asphalt)
	var kerb_line := func(line: PackedVector2Array, y: float, from := 0, to := 0) -> void:
		var high := PackedVector3Array()
		for i in range(from, line.size() - to):
			high.append(Vector3(line[i].x, y, line[i].y))
		kit.sweep(high, 0.16, 0.22, edge)
		_chipped(high)
	for side: float in [-1.0, 1.0]:
		kerb_line.call(Kit.aside(south, side * (WALK_WIDE / 2.0 + 0.07)), WALK_Y + 0.07)
	var north := north_line()
	kit.strip(north, WALK_WIDE + 0.12, WALK_Y, asphalt)
	kerb_line.call(Kit.aside(north, -(WALK_WIDE / 2.0 + 0.12)), WALK_Y + 0.07)
	for crack: Array in [[Vector2(-10.0, 89.3), Vector2(-4.0, 89.8), 61], [Vector2(6.5, 89.7), Vector2(11.0, 89.4), 62], [Vector2(-20.0, 11.8), Vector2(-13.0, 12.1), 63],
			[Vector2(2.0, 12.1), Vector2(8.0, 11.8), 64], [Vector2(-54.2, 27.0), Vector2(-54.0, 22.0), 65]]:
		kit.long_crack(crack[0], crack[1], 0.28, crack[2], WALK_Y)
	for post in bollards():
		kit.square_bollard(Vector3(post.x, LAWN_Y, post.y))

## A walk's kerb as the years left it: grey concrete where its paint has come off, black along its top.
func _chipped(line: PackedVector3Array) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 7400 + int(line[0].x * 3.0)
	var stone: Material = w.material("concrete", Color("b9b4a6"))
	var to := here.frame.affine_inverse()
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	for i in line.size():
		var way := (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
		var across := way.cross(Vector3.UP).normalized() * 0.082
		a.append(to * (line[i] - across))
		b.append(to * (line[i] + across))
		if i < line.size() - 1 and random.randf() < 0.42:
			kit.piece(Vector3(random.randf_range(0.05, 0.14), 0.012, random.randf_range(0.12, 0.42)), line[i].lerp(line[i + 1], random.randf()) + across * random.randf_range(-0.6, 0.6), stone, atan2(way.x, way.z))
	marks.append([a, b, 0.5, Kit.Stain.BLOTCHES])
	for edge: PackedVector3Array in [a, b]:
		marks.append([edge, Vector3(0, -0.12, 0), 0.6, Kit.Stain.DAMP, 0.1])

## The kerb of the slanted bays by St. Joseph Hall's parking, a tooth to a bay, the lot's concrete behind it.
func _teeth() -> void:
	var white: Material = w.material("stucco", Color("f6f3ea"))
	var line := PackedVector3Array([Vector3(-44.1, 0.03, LOT_Z)])
	var lot := PackedVector2Array()
	for k: int in TOOTH["count"]:
		var x: float = TOOTH["from"] + TOOTH["step"] * k
		if k == TOOTH["walk"]:
			# (the walk starts here: no kerb before it)
			line.append(Vector3(x, 0.03, LOT_Z))
			kit.sweep(line, 0.2, 0.3, white)
			line = PackedVector3Array([Vector3(x + TOOTH["step"], 0.03, LOT_Z)])
			continue
		line.append_array([Vector3(x, 0.03, LOT_Z), Vector3(x + TOOTH["front"], 0.03, LOT_Z - TOOTH["deep"])])
		lot.append_array([Vector2(x, LOT_Z + 0.1), Vector2(x + TOOTH["front"], LOT_Z - TOOTH["deep"]), Vector2(x + TOOTH["step"], LOT_Z + 0.1)])
	line.append_array([Vector3(TOOTH["from"] + TOOTH["step"] * TOOTH["count"], 0.03, LOT_Z), Vector3(28.1, 0.03, LOT_Z)])
	kit.sweep(line, 0.2, 0.3, white)
	kit.ground(lot, PLAZA_Y, w.material("concrete", Color("c9c7c0")))

## Bare earth on the lawns, and drifts of drier and fresher grass so that they do not read as one carpet.
func _bare() -> void:
	var places := []
	for i in BARE.size():
		var patch: Array = BARE[i]
		places.append([Vector2(patch[0], patch[1]), Vector2(patch[2], patch[3]), 0.12 * (i % 5 - 2)])
	var stems := trees()
	for i in stems.size():
		if bare(stems[i].x + 1.2, stems[i].y) < 0.9:
			places.append([Vector2(stems[i].x, stems[i].y), Vector2(4.4, 3.8), i * 1.3])
	for side: float in [-1.0, 1.0]: # where the side stairs come down
		for stair: Array in Chapel.STAIRS:
			places.append([Chapel.to_world(Chapel.beside((stair[0] + stair[1]) / 2.0, 7.0, side)), Vector2(4.6, 3.4), -side * Chapel.TILT])
	kit.bare_ground(places, EARTH_Y, "dirt", EARTH)
	var random := RandomNumberGenerator.new()
	random.seed = 5200
	for k in 2:
		var drifts := []
		for i in 90:
			var at := Vector2(random.randf_range(-53.0, 35.0), random.randf_range(13.0, 96.0))
			var size := random.randf_range(2.8, 6.0)
			if drifts.size() < 16 and on_lawn(at.x, at.y) and grassy(at.x, at.y) and grassy(at.x, at.y + size / 2.0) and grassy(at.x, at.y - size / 2.0):
				drifts.append([at, Vector2(size, size * random.randf_range(0.5, 0.9)), random.randf() * PI])
		kit.bare_ground(drifts, EARTH_Y - 0.004 * (k + 1), "lawn", [Color("dfe6b4"), Color("9fb58e")][k], [0.55, 0.5][k])

func _plant(prop: Dictionary, seed_value: int) -> void:
	var at := Vector3(prop["at"].x, LAWN_Y, prop["at"].y)
	var tall: float = prop["tall"]
	match prop["kind"]:
		"row":
			w._spreading_tree(at, tall, seed_value, w.SHADE_GREENS)
		"north tree", "south tree":
			w._spreading_tree(at, tall, seed_value, w.SUNNY_GREENS)
		"north bamboo", "south bamboo":
			kit.bamboo(at, tall, seed_value)
		"foxtail":
			kit.young_palms([[at, tall]], seed_value, Kit.FOX_GREENS)
		"palm":
			kit.royal_palms([[at, tall]], seed_value)
		"shed":
			_shed(SHEDS.find(prop["at"]))

func _planting() -> void:
	for i in props().size():
		kit.grouped(props()[i]["name"], _plant.bind(props()[i], 1280 + i))
	var clipped := []
	var red := []
	var round_ones := []
	for side: float in [-1.0, 1.0]:
		var there := func(p: Vector2) -> Vector2: return Chapel.to_world(Vector2(p.x, p.y * side))
		var rows := hedge_rows()
		for i in rows.size():
			var a: Vector2 = there.call(rows[i][0])
			var b: Vector2 = there.call(rows[i][1])
			if i >= Chapel.BOXES.size():
				clipped.append([a, b, 0.86, 0.95, LAWN_Y])
				continue
			# Before the boxes: big round ones, a little flattened where they stand.
			var at := (a + b) / 2.0
			round_ones.append([Vector3(at.x, LAWN_Y + 0.5, at.y), 0.7 + 0.05 * (i % 3)])
		for row: Array in ring_rows():
			red.append([there.call(row[0]), there.call(row[1]), 0.8, 0.98, LAWN_Y])
	# A few red-tipped ones between the walk and the parked cars.
	for k in range(1, TOOTH["count"], 3):
		var x: float = TOOTH["from"] + TOOTH["step"] * k
		if absf(x - SOUTH_WALK[0].x) > 4.0:
			red.append([Vector2(x - 0.2, LOT_Z - 1.05), Vector2(x + 1.0, LOT_Z - 1.5), 0.75, 0.8, LAWN_Y])
	kit.hedges(clipped, 1371)
	kit.balls(round_ones, 1373)
	kit.hedges(red, 1372, Kit.RED_TIPS)
	# Dry leaves on the walks and the ring (those under the trees: world.gd _fallen_leaves).
	var random := RandomNumberGenerator.new()
	random.seed = 1380
	var fallen: Array[Vector3] = []
	for line: PackedVector2Array in [south_line(), _world(_ring), _world(_ring, -1.0)]:
		for p in line:
			var at := p + Vector2(random.randf_range(-0.7, 0.7), random.randf_range(-0.7, 0.7))
			var y := floor_height(at.x, at.y)
			if not is_nan(y) and y > -0.17:
				fallen.append(Vector3(at.x, y + 0.008, at.y))
	w._litter(fallen, 1381)

## A green picnic shed, turned to its row, and the string of bulbs from it to the next.
func _shed(i: int) -> void:
	var shed := SHEDS[i]
	var last := i in [ROW_END, SHEDS.size() - 1]
	var way := shed - SHEDS[i - 1] if last else SHEDS[i + 1] - shed
	Kit.new(w, atan2(-way.y, way.x), Vector3(shed.x, LAWN_Y + 0.02, shed.y)).picnic_shed(Vector3.ZERO, SHED_HALF)
	if not last:
		var along := way.normalized() * (SHED_HALF + 0.06)
		var next := SHEDS[i + 1]
		kit.bulbs(Vector3(shed.x + along.x, 2.1, shed.y + along.y), Vector3(next.x - along.x, 2.1, next.y - along.y), 0.22, 0.55)

func _shed_ground() -> void:
	kit.bare_ground(SHEDS.map(func(p: Vector2) -> Array: return [p, Vector2(5.2, 5.0), p.x]), EARTH_Y, "dirt", EARTH)

## A cage of yellow wire mesh on a slab, open to the sky.
func _cage(area: Rect2, tall: float) -> void:
	var yellow: Material = w.material("plain", Color("dcae22"))
	var wire: Material = w.material("plain", Color("b48f25"))
	var slab: Material = w.worn("concrete", Color("e4e0d4"))
	var a := area.position
	var b := area.end
	kit.block(a.x - 0.2, b.x + 0.2, LAWN_Y - 0.1, LAWN_Y + 0.16, a.y - 0.2, b.y + 0.2, slab)
	var y := LAWN_Y + 0.16
	var corners := [Vector3(a.x, y, a.y), Vector3(b.x, y, a.y), Vector3(b.x, y, b.y), Vector3(a.x, y, b.y)]
	for i in 4:
		var from: Vector3 = corners[i]
		var to: Vector3 = corners[(i + 1) % 4]
		kit.pipe_rail(from, to, tall, 2, yellow, 1.75, 0.032)
		var rows := 11
		for k in range(1, rows):
			if k != rows / 2:
				kit.bar(from + Vector3(0, tall * k / rows, 0), to + Vector3(0, tall * k / rows, 0), 0.007, wire)
		var count := roundi(from.distance_to(to) / 0.19)
		for k in range(1, count):
			var foot := from.lerp(to, float(k) / count)
			kit.bar(foot, foot + Vector3(0, tall, 0), 0.007, wire)

## The yellow generator with its louvres, doors, warning signs and exhaust in the south cage; the red fire pumps, their
## pipes, valves and switchboard in the north one.
func _cages() -> void:
	_cage(GENERATOR, 1.95)
	_cage(NORTH_CAGE, 1.9)
	var y := LAWN_Y + 0.16
	var g := GENERATOR
	var body: Material = w.material("plain", Color("e3b11f"))
	var seam: Material = w.material("plain", Color("a97f14"))
	var shade: Material = w.material("plain", Color("c99a18"))
	var dark: Material = w.material("plain", Color("2c2f31"))
	var steel: Material = w.material("plain", Color("c3c8c9"))
	var z0 := g.position.y + 0.85
	var z1 := g.end.y - 0.85
	var x0 := g.position.x + 1.0
	var x1 := g.end.x - 1.1
	kit.block(x0 - 0.1, x1 + 0.1, y, y + 0.22, z0 - 0.05, z1 + 0.05, dark)
	kit.block(x0, x1, y + 0.22, y + 1.95, z0, z1, body)
	kit.block(x0 - 0.05, x1 + 0.05, y + 1.95, y + 2.03, z0 - 0.05, z1 + 0.05, shade)
	var middle := (z0 + z1) / 2.0
	for x in [x0 + 0.5, x0 + 1.9, x0 + 3.3]: # hatches on its roof and the eyes it was lifted by
		kit.block(x, x + 0.95, y + 2.03, y + 2.07, middle - 0.55, middle + 0.55, body)
		for z: float in [z0 + 0.1, z1 - 0.1]:
			kit.block(x + 0.4, x + 0.5, y + 2.03, y + 2.12, z - 0.02, z + 0.02, dark)
	var warning := Image.create(16, 14, false, Image.FORMAT_RGBA8)
	warning.fill(Color("f4efe0"))
	warning.fill_rect(Rect2i(0, 0, 16, 5), Color("c62f28"))
	for row in 7: # a black triangle, a spark in it
		warning.fill_rect(Rect2i(7 - row, 6 + row, 2 + row * 2, 1), Color("1f1c17") if row % 3 else Color("e9b92b"))
	var name_plate := Image.create(46, 9, false, Image.FORMAT_RGBA8)
	name_plate.fill(Color("20313f"))
	Kit.write(name_plate, "GENERATOR", Vector2i(23, 4), Color("f2ead2"))
	for face: Array in [[z0 - 0.012, PI], [z1 + 0.012, 0.0]]:
		var z: float = face[0]
		var out := 1.0 if face[1] == 0.0 else -1.0
		# Louvres at its end, then three pairs of doors with their hinges, handles and small vents.
		kit.block(x0 + 0.14, x0 + 1.16, y + 0.46, y + 1.72, z - 0.01, z + 0.01, shade)
		for k in 9:
			kit.block(x0 + 0.2, x0 + 1.1, y + 0.55 + k * 0.13, y + 0.6 + k * 0.13, z - 0.02, z + 0.02, dark)
			kit.block(x0 + 0.2, x0 + 1.1, y + 0.6 + k * 0.13, y + 0.625 + k * 0.13, z - 0.03, z + 0.03, body)
		for x: float in [x0 + 1.35, x0 + 2.55, x0 + 3.75]:
			var wide := minf(1.12, x1 - x - 0.1)
			if wide < 0.4:
				continue
			for edge: Array in [[x, x + 0.018], [x + wide / 2.0, x + wide / 2.0 + 0.018], [x + wide, x + wide + 0.018]]:
				kit.block(edge[0], edge[1], y + 0.34, y + 1.84, z - 0.008, z + 0.008, seam)
			for yy: float in [0.34, 1.83]:
				kit.block(x, x + wide, y + yy, y + yy + 0.018, z - 0.008, z + 0.008, seam)
			for h: float in [0.55, 1.6]:
				kit.block(x + 0.01, x + 0.05, y + h, y + h + 0.1, z - 0.02, z + 0.02, dark)
			kit.block(x + wide / 2.0 + 0.06, x + wide / 2.0 + 0.11, y + 1.0, y + 1.16, z - 0.022, z + 0.022, dark)
			for k in 4:
				kit.block(x + 0.1, x + wide / 2.0 - 0.1, y + 1.42 + k * 0.07, y + 1.45 + k * 0.07, z - 0.014, z + 0.014, seam)
		kit.picture(Vector3(x0 + 1.75, y + 0.95, z + out * 0.012), Vector2(0.34, 0.3), warning, face[1])
		kit.picture(Vector3(x0 + 2.95, y + 1.22, z + out * 0.012), Vector2(0.95, 0.19), name_plate, face[1])
	kit.cylinder(0.09, 0.7, Vector3(x1 - 0.5, y + 2.35, middle), dark, 10)
	kit.cylinder(0.12, 0.05, Vector3(x1 - 0.5, y + 2.1, middle), steel, 10)
	kit.rod(Vector3(x1 - 0.5, y + 2.66, middle), Vector3(x1 - 0.2, y + 2.86, middle), 0.08, Color("2c2f31"))
	kit.sweep(PackedVector3Array([Vector3(x0, y + 0.5, z1 - 0.3), Vector3(x0 - 0.25, y + 0.3, z1 - 0.2), Vector3(x0 - 0.5, y + 0.06, z1), Vector3(x0 - 0.9, y + 0.03, z1 + 0.2)]), 0.07, 0.06, dark) # its cable
	var c := NORTH_CAGE
	var red: Material = w.material("plain", Color("b8342c"))
	var deep: Material = w.material("plain", Color("8a221d"))
	var lying := Basis(Vector3.RIGHT, PI / 2.0)
	var back := c.position.y + 1.95
	for x: float in [c.position.x + 0.85, c.position.x + 2.2]:
		kit.block(x - 0.35, x + 0.55, y, y + 0.14, c.position.y + 0.7, c.position.y + 1.7, dark)
		# A motor with its cooling ribs, the pump's round housing before it, bolts round its flange.
		kit.cylinder(0.21, 0.56, Vector3(x + 0.1, y + 0.46, c.position.y + 1.02), red, 14, -1.0, lying)
		for k in 5:
			kit.cylinder(0.235, 0.025, Vector3(x + 0.1, y + 0.46, c.position.y + 0.82 + k * 0.1), deep, 14, -1.0, lying)
		kit.cylinder(0.28, 0.18, Vector3(x + 0.1, y + 0.46, c.position.y + 1.44), red, 16, -1.0, lying)
		kit.cylinder(0.3, 0.03, Vector3(x + 0.1, y + 0.46, c.position.y + 1.56), deep, 16, -1.0, lying)
		kit.cylinder(0.1, 0.05, Vector3(x + 0.1, y + 0.46, c.position.y + 1.59), steel, 10, -1.0, lying)
		kit.cylinder(0.06, 1.15, Vector3(x + 0.1, y + 0.72, back), red, 8)
		for h: float in [0.5, 0.95]:
			kit.cylinder(0.095, 0.05, Vector3(x + 0.1, y + h, back), deep, 10)
		# A valve's wheel and a gauge.
		kit.cylinder(0.13, 0.025, Vector3(x + 0.1, y + 0.8, back + 0.16), deep, 12, -1.0, lying)
		kit.cylinder(0.02, 0.18, Vector3(x + 0.1, y + 0.8, back + 0.08), steel, 6, -1.0, lying)
		kit.cylinder(0.065, 0.03, Vector3(x + 0.1, y + 1.5, back), w.material("plain", Color("f1efe7")), 10, -1.0, lying)
		kit.cylinder(0.015, 0.16, Vector3(x + 0.1, y + 1.4, back), steel, 6)
	kit.cylinder(0.075, c.size.x - 0.7, Vector3(c.position.x + c.size.x / 2.0 - 0.05, y + 1.27, back), red, 10, -1.0, Basis(Vector3.BACK, PI / 2.0))
	for x: float in [c.position.x + 0.5, c.position.x + 1.62, c.end.x - 0.6]:
		kit.cylinder(0.11, 0.05, Vector3(x, y + 1.27, back), deep, 10, -1.0, Basis(Vector3.BACK, PI / 2.0))
	var board := Vector3(c.end.x - 0.42, y, c.position.y + 0.65)
	kit.piece(Vector3(0.38, 1.3, 0.5), board + Vector3(0, 0.65, 0), w.material("plain", Color("d8d6cc")))
	kit.piece(Vector3(0.4, 0.04, 0.52), board + Vector3(0, 1.32, 0), steel)
	kit.piece(Vector3(0.3, 0.5, 0.01), board + Vector3(0, 0.95, 0.255), w.material("plain", Color("b9b8ae")))
	for k in 3:
		kit.piece(Vector3(0.05, 0.05, 0.02), board + Vector3(-0.09 + k * 0.09, 1.1, 0.262), w.material("plain", [Color("c62f28"), Color("3f9a4a"), Color("e3b11f")][k]))

## What lies about on the lawns: stumps of trees taken down, a manhole's lid, stones along the walks, twigs, dry leaves
## under the trees; two plastic chairs somebody took out to the sheds.
func _strewn() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 5611
	var bark: Material = w.material("bark", Color("d8c9b8"))
	var cut: Material = w.material("plain", Color("c3a276"))
	var heart: Material = w.material("plain", Color("9b7a50"))
	for stump in STUMPS:
		var foot := Vector3(stump.x, LAWN_Y, stump.y)
		var wide := random.randf_range(0.17, 0.24)
		kit.cylinder(wide * 1.25, 0.2, foot + Vector3(0, 0.08, 0), bark, 9, wide)
		kit.cylinder(wide * 0.94, 0.012, foot + Vector3(0, 0.184, 0), cut, 9)
		kit.cylinder(wide * 0.45, 0.016, foot + Vector3(0.02, 0.185, 0.01), heart, 8)
		for k in 4:
			var a := TAU * k / 4.0 + random.randf()
			kit.bar(foot + Vector3(cos(a), 0.0, sin(a)) * wide + Vector3(0, 0.06, 0), foot + Vector3(cos(a), 0.0, sin(a)) * (wide + 0.32) + Vector3(0, 0.005, 0), 0.045, bark)
	var lid := Vector3(MANHOLE.x, LAWN_Y, MANHOLE.y)
	kit.cylinder(0.56, 0.1, lid + Vector3(0, 0.02, 0), w.material("concrete", Color("d2cdbf")), 18)
	kit.cylinder(0.41, 0.012, lid + Vector3(0, 0.074, 0), w.material("plain", Color("5b5a55")), 18)
	for k in 5:
		var across := sqrt(0.16 - pow((k - 2) * 0.14, 2.0))
		kit.piece(Vector3(across * 1.8, 0.01, 0.035), lid + Vector3(0, 0.084, (k - 2) * 0.14), w.material("plain", Color("75736c")))
	var greys: Array[Color] = [Color("a9a498"), Color("8f8b81"), Color("c2bcae"), Color("7b766c")]
	var stems := trees()
	var leaves: Array[Vector3] = []
	for i in 260:
		var tree := stems[random.randi_range(0, stems.size() - 1)]
		var way := random.randf() * TAU
		var at := Vector2(tree.x, tree.y) + Vector2(cos(way), sin(way)) * random.randf_range(0.5, 3.4)
		if not on_lawn(at.x, at.y) or blocked(at.x, at.y):
			continue
		var spot := Vector3(at.x, LAWN_Y + 0.026, at.y)
		if i % 6 == 0:
			var size := random.randf_range(0.06, 0.17)
			kit.piece(Vector3(size, size * 0.6, size * 0.8), spot + Vector3(0, size * 0.1, 0), w.material("plain", greys[i % 4]), way, 0.3)
		elif i % 6 == 1:
			var twig := Vector3(cos(way * 3.0), 0.0, sin(way * 3.0)) * random.randf_range(0.14, 0.36)
			kit.bar(spot - twig, spot + twig + Vector3(0, 0.02, 0), 0.011, w.material("plain", Color("6b543f")))
			kit.bar(spot, spot + Vector3(-twig.z, 0.03, twig.x) * 0.6, 0.008, w.material("plain", Color("6b543f")))
		else:
			leaves.append(spot)
	# Stones along the walks' kerbs.
	for line: PackedVector2Array in [Kit.aside(south_line(), WALK_WIDE / 2.0 + 0.3), Kit.aside(south_line(), -WALK_WIDE / 2.0 - 0.3), Kit.aside(north_line(), -WALK_WIDE / 2.0 - 0.45)]:
		for i in range(2, line.size() - 1, 3):
			var at := line[i] + Vector2(random.randf_range(-0.12, 0.12), random.randf_range(-0.12, 0.12))
			var size := random.randf_range(0.05, 0.13)
			kit.piece(Vector3(size, size * 0.6, size * 0.8), Vector3(at.x, LAWN_Y + 0.03, at.y), w.material("plain", greys[i % 4]), at.x)
	w._litter(leaves, 5613)
	kit.plastic_chair(Vector3(SHEDS[2].x + 2.1, LAWN_Y + 0.02, SHEDS[2].y + 0.5), -1.1)
	kit.plastic_chair(Vector3(SHEDS[2].x + 2.7, LAWN_Y + 0.02, SHEDS[2].y - 0.6), 0.5)

## Tall grey street lamps leaning over the ring: a tapering pole on a concrete foot, a long flat head.
func _street_lamps() -> void:
	var steel: Material = w.material("plain", Color("a7adae"))
	var glow: Material = w.glow(Color("fff1cf"), 0.1, 3.2)
	for lamp in STREET_LAMPS:
		var foot := Vector3(lamp.x, LAWN_Y, lamp.y)
		kit.steel_pole(foot, 5.6)
		var over := Vector3.RIGHT
		var bend := [Vector3(0, 5.5, 0), Vector3(0, 5.95, 0) + over * 0.22, Vector3(0, 6.16, 0) + over * 0.7, Vector3(0, 6.2, 0) + over * 1.25]
		for k in 3:
			kit.rod(foot + bend[k], foot + bend[k + 1], 0.045, Color("a7adae"))
		var way := atan2(over.x, over.z)
		kit.piece(Vector3(0.24, 0.11, 0.62), foot + Vector3(0, 6.2, 0) + over * 1.5, steel, way)
		kit.piece(Vector3(0.2, 0.07, 0.5), foot + Vector3(0, 6.13, 0) + over * 1.52, glow, way)
		kit.piece(Vector3(0.16, 0.24, 0.02), foot + Vector3(0, 1.7, 0) + over * 0.075, w.material("plain", Color("e0b71f")), way) # its number
		kit.omni(foot + Vector3(0, 5.6, 0) + over * 2.2, 8.0, 15.0, Color("ffe2b0"))

## Oil spots where cars stood on the parking, and the dark lines tyres left.
func _oil() -> void:
	var to := here.frame.affine_inverse()
	var random := RandomNumberGenerator.new()
	random.seed = 440
	for k in 9:
		var at := Vector3(random.randf_range(-50.5, -39.0), PLAZA_Y + 0.012, 59.4 + (random.randf_range(4.0, 15.0) if k % 2 else random.randf_range(-15.0, -4.0)))
		var size := random.randf_range(0.5, 1.2)
		marks.append([PackedVector3Array([to * at, to * (at + Vector3(size * 0.5, 0, 0)), to * (at + Vector3(size, 0, 0))]), to.basis * Vector3(0, 0, size * 0.8), 0.62, Kit.Stain.BLOTCHES])

## The evacuation sign, the red bin, the folding board and cones at the front steps, trestles and yellow boards at the
## road, a panel under a red cloth and potted plants before the glass.
func _things() -> void:
	var yellow := Color("e8cb3a")
	# EVACUATION SITE 3, a yellow board on a post, somebody's hand marks and rust on it.
	kit.rod(Vector3(SIGN.x, LAWN_Y, SIGN.y), Vector3(SIGN.x, 2.72, SIGN.y), 0.045, yellow)
	kit.block(SIGN.x - 0.2, SIGN.x + 0.2, LAWN_Y - 0.02, LAWN_Y + 0.07, SIGN.y - 0.2, SIGN.y + 0.2, w.material("concrete", Color("cfc79c")))
	kit.block(SIGN.x - 0.8, SIGN.x + 0.8, 1.9, 2.66, SIGN.y + 0.03, SIGN.y + 0.06, w.material("plain", Color("b99f2a")))
	var words := Image.create(62, 30, false, Image.FORMAT_RGBA8)
	words.fill(yellow)
	words.fill_rect(Rect2i(1, 1, words.get_width() - 2, 1), Color("f4e07a"))
	Kit.write(words, "EVACUATION SITE", Vector2i(31, 8), Color("1b1b1b"))
	Kit.write(words, "3", Vector2i(31, 20), Color("1b1b1b"), 2)
	for rust: Rect2i in [Rect2i(2, 13, 2, 5), Rect2i(58, 14, 2, 7), Rect2i(0, 26, 5, 2), Rect2i(50, 27, 8, 1)]:
		words.fill_rect(rust, Color("b98a2c"))
	kit.picture(Vector3(SIGN.x, 2.28, SIGN.y + 0.064), Vector2(1.6, 0.76), words)
	# The bin: a red drum with a swinging lid.
	var red: Material = w.material("plain", Color("c42d2a"))
	var dark_red: Material = w.material("plain", Color("97211f"))
	kit.taper(BIN, LAWN_Y, 0.56, 0.24, 0.29, red)
	for y: float in [0.0, 0.3, 0.54]:
		kit.taper(BIN, y, y + 0.03, 0.27 + y * 0.05, 0.27 + y * 0.05, dark_red)
	kit.taper(BIN, 0.57, 0.84, 0.3, 0.2, red)
	kit.taper(BIN, 0.84, 0.87, 0.2, 0.19, dark_red)
	kit.piece(Vector3(0.3, 0.2, 0.014), Vector3(BIN.x, 0.71, BIN.y + 0.262), w.material("plain", Color("5e1514")), 0.0, -0.36)
	kit.piece(Vector3(0.24, 0.12, 0.01), Vector3(BIN.x, 0.24, BIN.y + 0.268), w.material("plain", Color("e9e4d8")))
	# A white folding board: NO PARKING, facing the road.
	var board := Kit.new(w, -PI / 2.0, Vector3(BOARD.x, PLAZA_Y, BOARD.y))
	var white: Material = w.material("plain", Color("f1efe7"))
	var steel: Material = w.material("plain", Color("8d9294"))
	for side: float in [-1.0, 1.0]:
		board.piece(Vector3(0.94, 1.26, 0.025), Vector3(0, 0.62, side * 0.19), white, 0.0, -side * 0.3)
		for x: float in [-0.46, 0.46]:
			board.piece(Vector3(0.035, 1.3, 0.04), Vector3(x, 0.62, side * 0.19), steel, 0.0, -side * 0.3)
	var sheet := Image.create(34, 48, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("f4f1e8"))
	Kit.write(sheet, "NO", Vector2i(17, 13), Color("1c1b1b"), 2)
	Kit.write(sheet, "PARKING", Vector2i(17, 28), Color("1c1b1b"))
	sheet.fill_rect(Rect2i(4, 34, 26, 2), Color("c03027"))
	Kit.write(sheet, "HAU", Vector2i(17, 42), Color("7a2a35"))
	board.picture(Vector3(0, 0.625, 0.207), Vector2(0.86, 1.21), sheet, 0.0, 0.3)
	for cone in CONES:
		_cone(Vector3(cone.x, PLAZA_Y, cone.y))
	for i in TRESTLES.size():
		_trestle(TRESTLES[i])
	for at in P_BOARDS:
		_p_board(at)
	_red_panel()
	# Two pairs of potted plants by the middle doors, their yellow flowers, and more on the ramps' walls.
	var greens := []
	var random := RandomNumberGenerator.new()
	random.seed = 5521
	for pot in POTS:
		var foot := Vector3(pot.x, Chapel.FLOOR, pot.y)
		kit.bowl_pot(foot, 0.21, w.material("plain", Color("a9573a")))
		w._bush(foot + Vector3(0, 0.2, 0), Vector3(0.62, 1.05, 0.62), 5530 + greens.size())
		greens.append(foot)
		for k in 16:
			var a := random.randf() * TAU
			var y := random.randf_range(0.1, 0.95)
			var out := (0.33 - 0.2 * y) * random.randf_range(0.85, 1.1)
			kit.piece(Vector3(0.05, 0.05, 0.05), foot + Vector3(cos(a) * out, 0.28 + y, sin(a) * out), w.material("plain", Color("f2c53a") if k % 3 else Color("f8e9a0")), a)

## An orange cone with two white bands on its square foot.
func _cone(at: Vector3) -> void:
	var orange: Material = w.material("plain", Color("e2611f"))
	var white: Material = w.material("plain", Color("f1efe7"))
	kit.piece(Vector3(0.4, 0.035, 0.4), at + Vector3(0, 0.02, 0), w.material("plain", Color("b94a18")))
	kit.cylinder(0.15, 0.7, at + Vector3(0, 0.38, 0), orange, 12, 0.028)
	kit.cylinder(0.122, 0.12, at + Vector3(0, 0.29, 0), white, 12, 0.098)
	kit.cylinder(0.083, 0.08, at + Vector3(0, 0.5, 0), white, 12, 0.067)

## A steel trestle along the road, two boards striped yellow and black on it.
func _trestle(at: Vector2) -> void:
	var stripes := Image.create(80, 10, false, Image.FORMAT_RGBA8)
	for x in 80:
		for y in 10:
			var way := x + y if x < 40 else x - y + 9
			stripes.set_pixel(x, y, Color("e9b92b") if posmod(way, 12) < 6 else Color("26221c"))
	var there := Kit.new(w, -PI / 2.0, Vector3(at.x, PLAZA_Y, at.y))
	var steel: Material = w.material("plain", Color("c9a53a"))
	for x: float in [-0.72, 0.72]:
		for z: float in [-0.26, 0.26]:
			there.bar(Vector3(x, 0.0, z), Vector3(x, 0.98, 0.0), 0.024, steel)
		there.bar(Vector3(x, 0.32, -0.18), Vector3(x, 0.32, 0.18), 0.016, steel)
	for y: float in [0.84, 0.5]:
		var out := 0.03 + (0.98 - y) * 0.26
		there.block(-0.86, 0.86, y - 0.11, y + 0.11, out - 0.012, out + 0.012, steel)
		there.picture(Vector3(0, y, out + 0.016), Vector2(1.72, 0.215), stripes)
		there.picture(Vector3(0, y, -out - 0.016), Vector2(1.72, 0.215), stripes, PI)

## A yellow NO PARKING board on a stand at a mouth of the ring.
func _p_board(at: Vector2) -> void:
	var face := Image.create(34, 42, false, Image.FORMAT_RGBA8)
	face.fill(Color("1f1c17"))
	face.fill_rect(Rect2i(1, 1, 32, 40), Color("efc52f"))
	for x in 34:
		for y in 30:
			var d := Vector2(x - 16.5, y - 13.5)
			if absf(d.length() - 10.0) < 1.6 or (d.length() < 10.0 and absf(d.x - d.y) < 1.6):
				face.set_pixel(x, y, Color("c62f28"))
			elif d.length() < 9.0:
				face.set_pixel(x, y, Color("f6f1e2"))
	for p: Rect2i in [Rect2i(13, 8, 2, 11), Rect2i(15, 8, 4, 2), Rect2i(19, 9, 2, 4), Rect2i(15, 13, 4, 2)]:
		face.fill_rect(p, Color("1f1c17"))
	Kit.write(face, "NO", Vector2i(17, 29), Color("1f1c17"))
	Kit.write(face, "PARKING", Vector2i(17, 36), Color("1f1c17"))
	var there := Kit.new(w, -PI / 2.0, Vector3(at.x, PLAZA_Y, at.y))
	var steel: Material = w.material("plain", Color("d8b23a"))
	for x: float in [-0.4, 0.4]:
		there.bar(Vector3(x, 0.0, 0.0), Vector3(x, 1.58, 0.0), 0.022, steel)
		there.bar(Vector3(x, 0.02, -0.3), Vector3(x, 0.02, 0.3), 0.022, steel)
		there.bar(Vector3(x, 0.02, 0.28), Vector3(x, 0.4, 0.0), 0.016, steel)
	there.block(-0.43, 0.43, 0.5, 1.6, -0.012, 0.018, steel)
	there.picture(Vector3(0, 1.06, 0.022), Vector2(0.86, 1.06), face)

## A tall panel left leaning before the glass at the south end, a red cloth thrown over it that hangs in folds.
func _red_panel() -> void:
	var cloth: Material = w.material("plain", Color("b3182f"))
	var deep: Material = w.material("plain", Color("86101f"))
	var a := RED_PANEL[0]
	var b := RED_PANEL[1]
	var fold := func(u: float) -> float: return sin(u * 31.0) * 0.6 + sin(u * 17.0 + 1.0) * 0.4
	var at := func(u: float, v: float) -> Vector3: # (v from its top edge to its hem)
		var out: float = 0.12 + 0.42 * v + fold.call(u) * 0.055 * v
		var top := 2.12 - 0.12 * u - 0.03 * sin(u * PI)
		return Vector3(lerpf(a.x, b.x, u) - out, Chapel.FLOOR + lerpf(top, 0.05 + 0.05 * absf(fold.call(u * 0.7)), v), lerpf(a.y, b.y, u) + (u - 0.5) * 0.14 * v)
	kit.surface(34, 5, at, Vector3.LEFT, cloth)
	kit.surface(34, 1, func(u: float, v: float) -> Vector3: return (at.call(u, 0.0) as Vector3) + Vector3(0.2 * v, 0.01 - 0.05 * v, 0), Vector3.UP, cloth)
	for end: float in [0.0, 1.0]:
		kit.surface(5, 1, func(u: float, v: float) -> Vector3:
			var p: Vector3 = at.call(end, u)
			return Vector3(lerpf(p.x, a.x + 0.1, v), p.y, p.z), Vector3(0, 0, end * 2.0 - 1.0), deep)
	for k in 6: # the deepest folds' shadows
		var u := (k + 0.5) / 6.0 + 0.03 * sin(k * 2.3)
		var p: Vector3 = at.call(u, 0.25)
		var q: Vector3 = at.call(u + 0.012, 0.97)
		kit.bar(p + Vector3(-0.004, 0, 0), q + Vector3(-0.004, 0, 0), 0.014, deep)

## After dark: a glow along the walks where the bollards and the sheds' bulbs stand.
func _lamps() -> void:
	for spot: Vector3 in [Vector3(-16.0, 1.3, 89.2), Vector3(4.0, 1.3, 89.0)]:
		kit.omni(spot, 0.8, 6.0)
	for spot: Vector3 in [Vector3(26.4, 0.9, 87.2), Vector3(-5.7, 1.9, 17.4), Vector3(5.1, 1.9, 17.6), Vector3(32.3, 1.9, 88.2)]:
		kit.omni(spot, 0.9, 6.5)
