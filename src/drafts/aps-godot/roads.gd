extends RefCounted
## The campus loop road round the chapel lawn, from the team's plan
## (campus_plan.gd): along the APS front, round the patio bend, past the canteen
## wing's tip, down beside the Covered Court and the Formation Center, along St.
## Joseph Hall and back up past PGN. Straights and turns, in the order a car
## drives it: the lawn is always on its right, the buildings on its left.
##
## Everything that asks "where is the road" asks across(): the floor heights,
## collision, the grass and the camera. To change the road, change PIECES; the
## surface, kerbs, sidewalks and paint follow.

## Half the carriageway (the kerbs' faces are 3.5 m from the centre line).
const HALF := 3.5
## The centre line: ["line", from, to] or ["arc", centre, radius, from°, to°]
## (angles in the ground plane, 0° = +x, 90° = +z). "walk" says whether its left
## side has a sidewalk.
const PIECES := [
	{"part": ["line", Vector2(-58.5, 102.0), Vector2(-58.5, 21.5)], "walk": true}, # west road, past PGN
	{"part": ["arc", Vector2(-44.5, 21.5), 14.0, 180.0, 270.0], "walk": false}, # round the garden corner
	{"part": ["line", Vector2(-44.5, 7.5), Vector2(8.5, 7.5)], "walk": false}, # the APS front (its own wide sidewalk)
	{"part": ["arc", Vector2(8.5, 20.5), 13.0, 270.0, 360.0], "walk": true}, # the patio bend
	{"part": ["line", Vector2(21.5, 20.5), Vector2(21.5, 22.5)], "walk": true},
	{"part": ["arc", Vector2(29.5, 22.5), 8.0, 180.0, 90.0], "walk": true}, # round the canteen's tip
	{"part": ["line", Vector2(29.5, 30.5), Vector2(34.5, 30.5)], "walk": true},
	{"part": ["arc", Vector2(34.5, 36.5), 6.0, 270.0, 360.0], "walk": true},
	{"part": ["line", Vector2(40.5, 36.5), Vector2(40.5, 102.0)], "walk": true}, # east road, by the Covered Court
	{"part": ["arc", Vector2(32.5, 102.0), 8.0, 0.0, 90.0], "walk": true},
	{"part": ["line", Vector2(32.5, 110.0), Vector2(-50.5, 110.0)], "walk": true}, # south road, along SJH
	{"part": ["arc", Vector2(-50.5, 102.0), 8.0, 90.0, 180.0], "walk": true},
]

## Where the building-side sidewalk and kerb stop for a side road (world x/z rects):
## the middle road's mouth on the west road and its curved corner on MGN's side (areas/middle_road.gd);
## on the lawn side, the Formation Center's ways in and out of its drop-off (areas/formation.gd) and the chapel's
## parking (areas/chapel_grounds.gd).
const OPENINGS: Array[Rect2] = [Rect2(-64.0, 59.9, 3.0, 9.4 + 2.5), # to the end of the plaza's curved corner (middle_road.gd)
	Rect2(36.5, 47.0, 1.0, 9.8), Rect2(36.5, 69.4, 1.0, 3.4), Rect2(-55.5, 35.2, 1.0, 48.4)]

static var _points := PackedVector2Array()
static var _left := PackedVector2Array()
static var _walk := PackedByteArray()

## The centre line resampled about a metre apart, closed (the last point is the first).
static func points() -> PackedVector2Array:
	if _points.is_empty():
		_sample()
	return _points

## The unit normal pointing to the road's left (the building side) at each point.
static func lefts() -> PackedVector2Array:
	if _points.is_empty():
		_sample()
	return _left

## 1 where the segment from this point to the next has a sidewalk on its left.
static func walks() -> PackedByteArray:
	if _points.is_empty():
		_sample()
	return _walk

static func _sample() -> void:
	for piece in PIECES:
		var part: Array = piece["part"]
		var run := PackedVector2Array()
		if part[0] == "line":
			var a: Vector2 = part[1]
			var b: Vector2 = part[2]
			var steps := maxi(1, ceili(a.distance_to(b)))
			for i in steps:
				run.append(a.lerp(b, float(i) / steps))
		else:
			var centre: Vector2 = part[1]
			var radius: float = part[2]
			var from := deg_to_rad(part[3])
			var to := deg_to_rad(part[4])
			var steps := maxi(4, ceili(absf(to - from) * radius))
			for i in steps:
				var a := lerpf(from, to, float(i) / steps)
				run.append(centre + Vector2(cos(a), sin(a)) * radius)
		for p in run:
			_points.append(p)
			_walk.append(1 if piece["walk"] else 0)
	_points.append(_points[0])
	_walk.append(_walk[0])
	var count := _points.size()
	for i in count:
		var before := _points[(i - 1 + count - 1) % (count - 1)] if i == 0 else _points[i - 1]
		var after := _points[1] if i == count - 1 else _points[i + 1]
		var direction := (after - before).normalized()
		_left.append(Vector2(direction.y, -direction.x))

## True where a side road opens the sidewalk and kerb (see OPENINGS).
static func opened(at: Vector2) -> bool:
	for rect in OPENINGS:
		if rect.has_point(at):
			return true
	return false

## Distance across the road, as on the straight APS frontage: under 4 is the left
## (building) side, 4..11 the carriageway between its kerbs, over 11 the lawn.
static func across(x: float, z: float) -> float:
	return _across(Vector2(x, z), _near(Vector2(x, z)))

## across() measured against every segment (the checks compare the two).
static func across_all(x: float, z: float) -> float:
	_near(Vector2.ZERO)
	return _across(Vector2(x, z), _all)

static func _across(at: Vector2, segments: PackedInt32Array) -> float:
	var road := points()
	var best := INF
	var side := 0.0
	for i: int in segments:
		var a := road[i]
		var b := road[i + 1]
		var ab := b - a
		var t := clampf((at - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		var d := at.distance_squared_to(a + ab * t)
		if d < best:
			best = d
			var left := Vector2(ab.y, -ab.x).normalized()
			side = (at - (a + ab * t)).dot(left)
	return 7.5 - side

## across() is asked thousands of times a frame (collision, floors, the critters), so the
## segments that can be nearest are listed per GRID square once: those within the square's
## diagonal of the nearest one to its centre. In order, so ties go the same way; outside the
## grid, every segment.
const GRID := 12.0
const GRID_FROM := Vector2(-216.0, -36.0)
const GRID_SIZE := Vector2i(30, 18)
static var _cells: Array[PackedInt32Array] = []
static var _all := PackedInt32Array()

static func _near(at: Vector2) -> PackedInt32Array:
	if _cells.is_empty():
		_grid()
	var cell := Vector2i(((at - GRID_FROM) / GRID).floor())
	if cell.x < 0 or cell.y < 0 or cell.x >= GRID_SIZE.x or cell.y >= GRID_SIZE.y:
		return _all
	return _cells[cell.y * GRID_SIZE.x + cell.x]

static func _grid() -> void:
	var road := points()
	var reach := GRID * sqrt(2.0) # twice the half diagonal
	for i in road.size() - 1:
		_all.append(i)
	for gz in GRID_SIZE.y:
		for gx in GRID_SIZE.x:
			var centre := GRID_FROM + (Vector2(gx, gz) + Vector2(0.5, 0.5)) * GRID
			var distances := PackedFloat32Array()
			var nearest := INF
			for i in road.size() - 1:
				var d := centre.distance_to(Geometry2D.get_closest_point_to_segment(centre, road[i], road[i + 1]))
				distances.append(d)
				nearest = minf(nearest, d)
			var list := PackedInt32Array()
			for i in distances.size():
				if distances[i] <= nearest + reach + 0.01:
					list.append(i)
			_cells.append(list)
