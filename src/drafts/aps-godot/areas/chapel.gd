extends RefCounted
## The Chapel of the Holy Guardian Angel (no. 15), its outside, from Sean's photos (assets/CHAPEL) and the
## drawing measured off them that Sean approved (2026-12-31).
##
## One white shell of a roof, round at the front, widest over the doors, drawn in to a waist before the altar
## and opening again into two wings; three thin fins step out under its front, a gold cross on a steel frame
## stands over the altar. Below it a hall of glass between white pillars on a raised floor: seven curved steps
## down to the parking, and along each side four bays, each with a double glass door in its middle and a gold
## panel in a white pointed arch over it. Before the side pillars stand the boxes that hold the air
## conditioners' outdoor units, stairs down to the lawn between them. The wings are tall white walls with
## narrow bronze windows, a ledge round their foot.
##
## Everything is in chapel metres: x back (east) from the front glass, y up from the floor, z south of the
## middle line; the two sides are alike. The inside is chapel_inside.gd, the ground round it chapel_grounds.gd.
## The doors swing open for whoever comes near (aps.gd _swing_doors).

const Kit := preload("res://campus_kit.gd")

## The chapel's zero in the world (the front glass on the middle line), and its floor's height there.
const ORIGIN := Vector2(-21.9, 59.4)
const FLOOR := 1.06
## The plane the front view frames, as z = 0 frames the APS front.
const FACE_X := -26.0
## The parking and the lawns, from the floor.
const PLAZA := -1.1
const LAWN := -1.26

## The glass front: half its width to the corner pillars' outside and inside, the glass's top, the beam's top,
## the posts' middles and the doors on it (z).
const FRONT := 12.06
const GLASS := 10.84
const GLASS_TOP := 3.64
const BEAM_TOP := 4.78
const GLASS_X := 0.34
const POSTS: Array[float] = [1.05, 5.1, 7.25]
const FRONT_DOORS := [[-7.1, -5.25], [-0.9, 0.9], [5.25, 7.1]]
## The side walls: where they start, how much they come in for every metre back, their four bays.
const SIDE := Vector2(0.62, 11.92)
const TILT := 0.21846 ## (radians: 22 cm a metre)
const COS := 0.97623
const SIN := 0.21672
const BAY := 6.01
const BAYS := 4
## Where a bay's double door stands in its glass (from and to, as parts of its width), and its height.
const SIDE_DOOR := Vector2(0.28, 0.72)
const SIDE_DOOR_TOP := 2.3
const ARCH := Vector2(2.4, 3.62) ## half its width, its rise
## The terrace along the sides, the boxes for the air conditioners on its edge (from, to at the terrace and at
## their outer wall, along the side wall) and the stairs between them; the box walls' tops.
const TERRACE := 3.5
const BOX_OUT := 6.5
const BOXES := [[-2.6, 0.55, -3.9, 0.9], [4.05, 6.35, 4.05, 6.35], [10.4, 12.6, 10.4, 12.6], [16.8, 19.1, 16.8, 19.1]]
const BOX_TOP := Vector2(0.32, 0.15)
const STAIRS := [[0.9, 4.05], [6.35, 10.4], [12.6, 16.8]]
const STAIR_RISE := 0.18
const STAIR_GOING := 0.36
## The front steps: seven risers.
const RISE := 0.1572
## The low walls that hold them at either end, round to the ramps (chapel_grounds.gd).
const CHEEK: Array[Vector2] = [Vector2(-4.96, 9.6), Vector2(-5.48, 11.0), Vector2(-6.0, 12.45), Vector2(-6.05, 15.6)]
## The roof: half its width, its edge's height and its middle line's, along the building.
const ROOF: Array[Vector2] = [Vector2(-3.62, 0), Vector2(-3.54, 1.6), Vector2(-3.38, 3.3), Vector2(-3.1, 5), Vector2(-2.54, 7), Vector2(-1.54, 9.3),
	Vector2(-0.58, 11.6), Vector2(0.22, 13.2), Vector2(1.02, 14.5), Vector2(1.9, 15.5), Vector2(2.75, 16.25), Vector2(3.6, 16.8), Vector2(4.4, 17.15),
	Vector2(5.1, 17.33), Vector2(5.92, 17.33), Vector2(6.92, 17.1), Vector2(7.92, 16.75), Vector2(8.92, 16.2), Vector2(9.92, 15.6), Vector2(10.92, 14.95),
	Vector2(11.92, 14.2), Vector2(12.92, 13.4), Vector2(13.92, 12.65), Vector2(14.92, 11.95), Vector2(15.92, 11.3), Vector2(16.92, 10.75),
	Vector2(17.92, 10.3), Vector2(18.92, 9.95), Vector2(19.92, 9.7), Vector2(20.92, 9.55), Vector2(21.92, 9.65), Vector2(22.92, 10.05),
	Vector2(23.92, 11), Vector2(24.92, 12.6), Vector2(25.92, 14.5), Vector2(26.92, 15.95), Vector2(27.92, 17), Vector2(28.92, 17.9),
	Vector2(29.92, 18.7), Vector2(30.92, 19.3), Vector2(32.2, 19.8)]
const RIM: Array[Vector2] = [Vector2(-3.62, 9.65), Vector2(0, 9.55), Vector2(3, 9.15), Vector2(8, 9.1), Vector2(12, 9.25), Vector2(17, 9.5), Vector2(20, 9.9),
	Vector2(22.5, 10.6), Vector2(25, 11.4), Vector2(28, 11.85), Vector2(32.2, 11.75)]
const CROWN: Array[Vector2] = [Vector2(-3.62, 9.65), Vector2(-2.5, 10.25), Vector2(0, 11), Vector2(4, 12), Vector2(8, 12.75), Vector2(12, 13.25),
	Vector2(16, 13.55), Vector2(20, 13.55), Vector2(23, 13.1), Vector2(25, 12.5), Vector2(27.5, 11.95), Vector2(30, 11.7), Vector2(32.2, 11.7)]
const ROOF_THICK := 0.26
const BACK := 32.2
## The three fins, the top one first: the middle of the front edge (x, y), then the tip (x, y, z).
const FINS := [[-4.27, 8.35, 2.08, 7.85, 15.22], [-4.91, 7.21, 1.56, 7.01, 14.69], [-5.57, 6.06, 0.54, 5.9, 14.03]]
const FIN_THICK := 0.13
## The wings' walls from the waist out to the back, their bronze windows (z), and the ledge round their foot.
const WING_START: Array[Vector2] = [Vector2(23.75, 6.95), Vector2(23.35, 8.1), Vector2(23.4, 9.3), Vector2(23.75, 10.6)]
const WING_THICK := 0.4
const WINDOWS: Array[float] = [11.2, 13.1, 14.9, 16.6, 18.1]
const WINDOW_Y := Vector2(0.55, 8.5)
const LEDGE := 0.32
const LEDGE_WIDE := 2.1
## The cross: its place, foot, arms' height, top and half its span; the steel frame's foot.
const CROSS := {"x": 27.5, "foot": 14.6, "arms": 18.3, "top": 20.2, "span": 1.9, "frame": 11.9}

## The groups the camera layers go by (aps.gd): OUTSIDE and the FRONT_DOORS' leaves are never drawn from inside, the
## glass storey along the SIDES and its doors are drawn in both; what the view inside alone shows is chapel_inside.gd's.
const GROUP := "Chapel"
const OUTSIDE := "ChapelOutside"
const SIDES := "ChapelSides"
const DOORS := "ChapelDoors"
const FRONT_LEAVES := "ChapelFrontLeaves"
const SIDE_LEAVES := "ChapelSideLeaves"
## Each side wall's last bay, in SIDES, among the SIDE_LEAVES and in chapel_inside.gd: seen edge on from inside it would hide
## a side altar, so all that is in a group of this name fades there.
const END_NORTH := "ChapelEndNorth"
const END_SOUTH := "ChapelEndSouth"

# --- Its shape --------------------------------------------------------------------------------

static func to_chapel(x: float, z: float) -> Vector2:
	return Vector2(x, z) - ORIGIN

static func to_world(p: Vector2) -> Vector2:
	return p + ORIGIN

## A point by a side wall, `along` it from the front corner and `out` from it; side 1 is the south, -1 the north.
static func beside(along: float, out: float, side := 1.0) -> Vector2:
	return Vector2(SIDE.x + along * COS + out * SIN, side * (SIDE.y - along * SIN + out * COS))

## The other way round: how far along the side wall and out from it a point is, on whichever side it lies.
static func by_wall(p: Vector2) -> Vector2:
	var d := Vector2(p.x - SIDE.x, absf(p.y) - SIDE.y)
	return Vector2(d.x * COS - d.y * SIN, d.x * SIN + d.y * COS)

## The edge of front step k (0: the floor's own), `t` from -1 at its north end to 1 at its south one.
static func step_edge(k: int, t: float) -> Vector2:
	return Vector2(-7.0 - 0.314 * k + (2.04 + 0.137 * k) * t * t, (9.57 + 0.476 * k) * t)

## A smooth curve through (x, y) pairs that never overshoots them.
static func curve(table: Array[Vector2], x: float) -> float:
	var n := table.size()
	if x <= table[0].x:
		return table[0].y
	if x >= table[n - 1].x:
		return table[n - 1].y
	var i := 0
	while x > table[i + 1].x:
		i += 1
	var rise := func(k: int) -> float: return (table[k + 1].y - table[k].y) / (table[k + 1].x - table[k].x)
	var bend := func(k: int) -> float:
		if k == 0 or k == n - 1:
			return rise.call(mini(k, n - 2))
		var a: float = rise.call(k - 1)
		var b: float = rise.call(k)
		return 0.0 if a * b <= 0.0 else 2.0 * a * b / (a + b)
	var h := table[i + 1].x - table[i].x
	var s := (x - table[i].x) / h
	var s2 := s * s
	var s3 := s2 * s
	return (2.0 * s3 - 3.0 * s2 + 1.0) * table[i].y + (s3 - 2.0 * s2 + s) * h * float(bend.call(i)) \
		+ (3.0 * s2 - 2.0 * s3) * table[i + 1].y + (s3 - s2) * h * float(bend.call(i + 1))

## Half the roof's width at x.
static func roof_half(x: float) -> float:
	for i in ROOF.size() - 1:
		if x <= ROOF[i + 1].x:
			return lerpf(ROOF[i].y, ROOF[i + 1].y, clampf((x - ROOF[i].x) / (ROOF[i + 1].x - ROOF[i].x), 0.0, 1.0))
	return ROOF[ROOF.size() - 1].y

static var _wing := PackedVector2Array()

## The wings' outer face from the waist to the back, as (x, distance from the middle line).
static func wing() -> PackedVector2Array:
	if _wing.is_empty():
		var points := PackedVector2Array(WING_START)
		var x := 24.2
		while x <= BACK:
			points.append(Vector2(x, roof_half(x) - 0.12))
			x += 1.0
		points.append(Vector2(BACK, 19.66))
		_wing = Kit.smooth(points, 4)
	return _wing

## The wing's face's x at `away` from the middle line, and the way it runs there: [x, way].
static func wing_at(away: float) -> Array:
	var line := wing()
	var i := 0
	while i < line.size() - 2 and line[i + 1].y < away:
		i += 1
	var way := (line[i + 1] - line[i]).normalized()
	return [lerpf(line[i].x, line[i + 1].x, clampf((away - line[i].y) / maxf(line[i + 1].y - line[i].y, 0.001), 0.0, 1.0)), way]

static var _outline := PackedVector2Array()

## The raised floor's edge in chapel metres, a closed outline: the front steps' top edge, round the front corners,
## along the terraces to the waist.
static func floor_outline() -> PackedVector2Array:
	if _outline.is_empty():
		for k in 25:
			_outline.append(step_edge(0, k / 12.0 - 1.0))
		var south := PackedVector2Array([CHEEK[1], CHEEK[2], CHEEK[3], beside(-3.9, BOX_OUT), beside(-2.6, TERRACE), beside(20.6, TERRACE), beside(23.0, 3.2),
			beside(BAY * BAYS, 0.0)])
		_outline.append_array(south)
		for i in south.size():
			var p := south[south.size() - 1 - i]
			_outline.append(Vector2(p.x, -p.y))
	return _outline

## A bay's double door, from and to along the side wall.
static func side_door(bay: int) -> Vector2:
	var a := bay * BAY + (0.62 if bay else 0.75)
	var b := (bay + 1) * BAY - 0.62
	return Vector2(lerpf(a, b, SIDE_DOOR.x), lerpf(a, b, SIDE_DOOR.y))

# --- Walking ----------------------------------------------------------------------------------

## Everything here lies in this box.
const REACH := Rect2(-9.2, -20.0, 41.7, 40.0)

## Inside the glass and the walls: the hall, before the altar, in the side rooms. (`slack` out past the glass: the
## view changes over a step later than it is crossed, so nobody on a door's sill makes it flicker.)
static func inside(x: float, z: float, slack := 0.0) -> bool:
	return in_hall(to_chapel(x, z), slack)

static func in_hall(p: Vector2, slack := 0.0) -> bool:
	if p.x < GLASS_X - slack or p.x > BACK + 0.2 or not REACH.has_point(p):
		return false
	var away := absf(p.y)
	if p.x < 23.4:
		return by_wall(p).y < -0.12 + slack
	return away < 6.95 or p.x > float(wing_at(away)[0]) + 0.1

## On the raised floor outside the glass: the terrace before the doors and along both sides.
static func on_terrace(p: Vector2) -> bool:
	return REACH.has_point(p) and Geometry2D.is_point_in_polygon(p, floor_outline())

## Which front step's tread (1 to 6) p is on, or 0.
static func front_step(p: Vector2) -> int:
	if p.x > -4.9 or p.x < -9.0 or absf(p.y) > 12.5:
		return 0
	for k in range(1, 7):
		var t := p.y / (9.57 + 0.476 * k)
		if absf(t) <= 1.0 and p.x >= step_edge(k, t).x:
			return k
	return 0

## Which side stair's tread (1 to 6) p is on, or 0.
static func side_step(p: Vector2) -> int:
	var by := by_wall(p)
	if by.y < TERRACE or by.y > TERRACE + STAIR_GOING * 6.0:
		return 0
	for stair: Array in STAIRS:
		if by.x > stair[0] and by.x < stair[1]:
			return 1 + mini(5, floori((by.y - TERRACE) / STAIR_GOING))
	return 0

static func walkable(x: float, z: float) -> bool:
	var p := to_chapel(x, z)
	return REACH.has_point(p) and (on_terrace(p) or in_hall(p) or front_step(p) > 0 or side_step(p) > 0)

## The outside walls, the glass where no door is, the pillars, the boxes, the cheek walls, the wings' ledges.
static func blocked(x: float, z: float) -> bool:
	var p := to_chapel(x, z)
	if not REACH.has_point(p):
		return false
	var away := absf(p.y)
	var q := Vector2(p.x, away)
	for i in CHEEK.size() - 1:
		if q.distance_to(Geometry2D.get_closest_point_to_segment(q, CHEEK[i], CHEEK[i + 1])) < 0.36:
			return true
	if p.x > -0.35 and p.x < 1.5 and away > GLASS - 0.2 and away < FRONT + 0.3:
		return true # the corner pillars
	if p.x > GLASS_X - 0.28 and p.x < GLASS_X + 0.28 and away < GLASS:
		for door: Array in FRONT_DOORS:
			if p.y > door[0] + 0.12 and p.y < door[1] - 0.12:
				return false
		return true
	if p.x < 23.4 or away < 7.2:
		var by := by_wall(p)
		if by.x > 0.4 and by.x < BAY * BAYS + 0.4 and by.y > -0.5 and by.y < 0.42:
			var bay := clampi(floori(by.x / BAY), 0, BAYS - 1)
			var door := side_door(bay)
			return by.x < door.x + 0.12 or by.x > door.y - 0.12 # the glass, open at its doors
		if by.y > TERRACE - 0.2 and by.y < BOX_OUT + 0.25:
			for box: Array in BOXES:
				var t := clampf((by.y - TERRACE) / (BOX_OUT - TERRACE), 0.0, 1.0)
				if by.x > lerpf(box[0], box[2], t) - 0.22 and by.x < lerpf(box[1], box[3], t) + 0.22:
					return true
	if p.x > 19.0 and away > 6.9:
		# The wing's wall and the ledge before it, not the room behind.
		var face: Array = wing_at(away)
		var before := (float(face[0]) - p.x) * absf((face[1] as Vector2).y) # square to the wall
		if before > -WING_THICK - 0.25 and before < (LEDGE_WIDE + 0.2 if away > 9.6 else 0.3):
			return true
	return p.x > BACK - 0.05

## The raised floor's, a front step's or a side stair's height, or NAN where the chapel has no say.
static func floor_height(x: float, z: float) -> float:
	var p := to_chapel(x, z)
	if not REACH.has_point(p):
		return NAN
	if on_terrace(p) or in_hall(p):
		return FLOOR
	var step := front_step(p)
	if step > 0:
		return FLOOR - RISE * step
	step = side_step(p)
	return FLOOR - STAIR_RISE * step if step > 0 else NAN

## Where the roof keeps the rain out (Atmosphere.shelter), as world boxes: the hall and the terraces under its edge.
static func roofed() -> Array[AABB]:
	var boxes: Array[AABB] = []
	for part: Array in [[-1.5, 1.0, 9.3, 9.6], [1.0, 12.0, 14.1, 9.2], [12.0, 16.0, 11.3, 9.3], [16.0, 24.0, 9.5, 9.6], [24.0, 28.0, 11.2, 11.0], [28.0, 32.2, 17.0, 11.6]]:
		var at := to_world(Vector2(part[0], -part[2]))
		boxes.append(AABB(Vector3(at.x, FLOOR - 0.1, at.y), Vector3(part[1] - part[0], part[3] + 0.1, part[2] * 2.0)))
	return boxes

# --- Building it ------------------------------------------------------------------------------

var w: RefCounted
var kit: Kit
var white: Material
var trim: Material
var under: Material
var steel: Material
var bright: Material
var mirrored: StandardMaterial3D ## the glass front's reflection (_mirrored_hall)
var greenery: StandardMaterial3D ## the side glass's (_mirrored_trees)
var marks := [] ## the rain's marks, laid all together at the end (campus_kit.gd stains)
var leaves := 0

func build(world: RefCounted) -> void:
	w = world
	kit = Kit.new(w, 0.0, Vector3(ORIGIN.x, FLOOR, ORIGIN.y))
	white = w.material("stucco", Color("ffffff"))
	trim = w.material("stucco", Color("fbf9f0"))
	under = w.material("stucco", Color("dfe0de"))
	steel = w.material("plain", Color("c3c8c9"))
	bright = w.material("plain", Color("eef0ee"))
	kit.grouped(GROUP, func() -> void:
		kit.grouped(OUTSIDE, func() -> void:
			_base()
			_front()
			_fins()
			_roof()
			for side: float in [-1.0, 1.0]:
				_upper_side(side)
				_boxes(side)
				_wing_wall(side)
			_cross()
			_lamps()
			kit.stains(marks))
		kit.grouped(SIDES, func() -> void:
			for side: float in [-1.0, 1.0]:
				_side(side, 0, BAYS - 1)
				kit.grouped(END_SOUTH if side > 0.0 else END_NORTH, func() -> void: _side(side, BAYS - 1, BAYS)))
		kit.grouped(DOORS, _doors))

## A frame along a side wall: x along it, z out of it.
func _facing(side: float) -> Kit:
	return Kit.new(w, TILT if side > 0.0 else PI - TILT, kit.frame * Vector3(SIDE.x, 0.0, side * SIDE.y))

## One of the rain's marks (campus_kit.gd stains), its line given in the frame of `here`.
func _mark(here: Kit, line: Array, down: Vector3, strength: float, kind: int, reach := -1.0) -> void:
	var to := kit.frame.affine_inverse() * here.frame
	var there := PackedVector3Array()
	for p: Vector3 in line:
		there.append(to * p)
	marks.append([there, to.basis * down, strength, kind, reach if reach > 0.0 else down.length()])

## The wall between two bays: a pair of half-round pilasters on one foot, their brackets, the pointed relief between.
## `alone`: only the first of the two, where the wing's wall begins.
func _pair(here: Kit, side: float, c: float, alone: bool) -> void:
	var a := minf(side * (c - 0.62), side * (c + (0.12 if alone else 0.62)))
	var b := maxf(side * (c - 0.62), side * (c + (0.12 if alone else 0.62)))
	here.block(a, b, 0.0, GLASS_TOP, -0.3, 0.02, white)
	_foot(here, a + 0.12, b - 0.12, -0.3, 0.2)
	for y: Array in [[GLASS_TOP - 0.34, GLASS_TOP - 0.28, 0.03], [GLASS_TOP - 0.2, GLASS_TOP - 0.1, 0.06], [GLASS_TOP - 0.1, GLASS_TOP, 0.1]]: # its head on the hall's side
		here.block(a + 0.1 - y[2], b - 0.1 + y[2], y[0], y[1], -0.3 - y[2], -0.2, trim)
	here.block(a, b, GLASS_TOP + 0.02, GLASS_TOP + 0.09, 0.0, 0.07, trim)
	for by: float in ([-0.33] if alone else [-0.33, 0.33]):
		_order(here, side * (c + by), 0.03 + 0.09)
	if not alone:
		_peak(here, side * c, 0.115)
		for by: float in [-0.12, 0.09]: # the sunk strip between them
			here.block(side * c + by, side * c + by + 0.03, 0.44, GLASS_TOP - 0.03, 0.02, 0.045, trim)

static func _at(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)

## The raised floor, the curved front steps, the low walls at their ends.
func _base() -> void:
	var tiles: Material = w.worn("travertine", Color("f3e2c6"))
	var face: Material = w.material("concrete", Color("d8d5cb"))
	kit.slab(floor_outline(), LAWN - 0.15, 0.0, tiles, face)
	var tread: Material = w.worn("washed", Color("d8bd9b"))
	var nose: Material = w.material("washed", Color("c99a6c"))
	var riser: Material = w.material("washed", Color("78604a"))
	var gap: Material = w.material("plain", Color("6a4c33"))
	# A course of darker slabs along the floor's edge, before the first step.
	kit.surface(28, 1, func(u: float, v: float) -> Vector3:
		return _at(step_edge(0, u * 2.0 - 1.0) + Vector2(0.44 * (1.0 - v), 0), 0.012), Vector3.UP, w.worn("washed", Color("c79f78")))
	for k in 7:
		var y := -RISE * k
		var edge := func(u: float) -> Vector2: return step_edge(k, u * 2.0 - 1.0)
		if k > 0:
			kit.surface(28, 1, func(u: float, v: float) -> Vector3:
				return _at(step_edge(k - 1, u * 2.0 - 1.0).lerp(edge.call(u), v) + Vector2(0.05 * (1.0 - v), 0), y), Vector3.UP, tread)
		# The tread's edge stands out a little over the darker riser (the floor's own lies on the floor's side).
		var set_back := 0.04 if k else -0.006
		kit.surface(28, 1, func(u: float, v: float) -> Vector3: return _at((edge.call(u) as Vector2) - Vector2(0.012, 0), y - 0.075 * v), Vector3.LEFT, nose)
		kit.surface(28, 1, func(u: float, v: float) -> Vector3: return _at((edge.call(u) as Vector2) + Vector2(set_back * v, 0), y - 0.075), Vector3.DOWN, riser)
		kit.surface(28, 1, func(u: float, v: float) -> Vector3: return _at((edge.call(u) as Vector2) + Vector2(set_back, 0), lerpf(y - 0.075, y - RISE - 0.01, v)), Vector3.LEFT, riser)
		var front := PackedVector3Array()
		var before := PackedVector3Array()
		for q in 29:
			front.append(_at(edge.call(q / 28.0), y))
			before.append(_at(step_edge(maxi(k - 1, 0), q / 14.0 - 1.0) + Vector2(0.05 if k else 0.44, 0), y))
		marks.append([front, before, 0.34, Kit.Stain.BLOTCHES])
		marks.append([front, Vector3(0, -0.075, 0), 0.5, Kit.Stain.BLOTCHES])
		# The joints between its slabs, broken from step to step.
		var z := -9.4 - 0.47 * k + 0.55 * (k % 2)
		while z < 9.4 + 0.47 * k:
			var p := step_edge(k, z / (9.57 + 0.476 * k))
			kit.block(p.x - 0.004, p.x + 0.3, y - 0.075, y + 0.003, z - 0.008, z + 0.008, gap)
			z += 1.1
	# A line once painted at their foot, worn off in places.
	var paint: Material = w.material("paint", Color("d9d4c6"))
	kit.surface(40, 1, func(u: float, v: float) -> Vector3: return _at(step_edge(6, u * 2.0 - 1.0) + Vector2(-0.34 - 0.1 * v, 0), PLAZA + 0.008), Vector3.UP, paint)
	# The low walls at the steps' ends, clad in grey-green stone, a pale coping on them.
	var clad: Material = w.material("ashlar", Color(1.55, 1.62, 1.4))
	var coping: Material = w.material("concrete", Color("eceae0"))
	for side: float in [-1.0, 1.0]:
		var line := PackedVector3Array()
		var top := PackedVector3Array()
		for p in CHEEK:
			line.append(Vector3(p.x, 0.02, p.y * side))
			top.append(Vector3(p.x, 0.09, p.y * side))
		kit.sweep(line, 0.35, 1.45, clad)
		kit.sweep(top, 0.42, 0.07, coping)
		marks.append([PackedVector3Array(Array(top).map(func(p: Vector3) -> Vector3: return p + Vector3(-0.2, 0.0, 0))), Vector3(0.4, 0, 0), 0.6, Kit.Stain.BLOTCHES])

## A half-round pilaster with its middle at (x, z), as the front's corners and the sides have them: a neck and a square
## slab where the glass ends, over that a bracket that spreads to the cornice.
func _order(here: Kit, x: float, z: float, thick := 0.135) -> void:
	here.cylinder(thick, GLASS_TOP - 0.5, Vector3(x, (GLASS_TOP + 0.42) / 2.0, z), white, 14)
	here.cylinder(thick + 0.035, 0.05, Vector3(x, 0.47, z), trim, 14)
	here.cylinder(thick + 0.02, 0.035, Vector3(x, GLASS_TOP - 0.17, z), trim, 14)
	here.cylinder(thick + 0.035, 0.05, Vector3(x, GLASS_TOP - 0.06, z), trim, 14)
	# (fine dark lines under its mouldings and where it meets the wall: in the shade they are all that draws it)
	var line: Material = w.material("plain", Color("a9afae"))
	for y: float in [GLASS_TOP - 0.2, GLASS_TOP - 0.1]:
		here.cylinder(thick + 0.006, 0.018, Vector3(x, y, z), line, 14)
	for edge: float in [-thick - 0.012, thick + 0.012]:
		here.block(x + edge - 0.01, x + edge + 0.01, 0.46, GLASS_TOP - 0.05, z - 0.012, z + 0.004, line)
	var half := thick + 0.05
	for row: Array in [[GLASS_TOP + 0.15, half - 0.03], [GLASS_TOP + 0.432, half - 0.03], [GLASS_TOP + 0.812, half + 0.03]]:
		here.block(x - row[1], x + row[1], row[0], row[0] + 0.018, z - row[1], z + row[1], line)
	here.block(x - half, x + half, GLASS_TOP - 0.03, GLASS_TOP + 0.15, z - half, z + half, trim)
	here.block(x - half + 0.04, x + half - 0.04, GLASS_TOP + 0.15, GLASS_TOP + 0.45, z - half + 0.04, z + half - 0.04, white)
	here.block(x - half + 0.01, x + half - 0.01, GLASS_TOP + 0.45, GLASS_TOP + 0.53, z - half + 0.01, z + half - 0.01, trim)
	here.taper(Vector2(x, z), GLASS_TOP + 0.53, GLASS_TOP + 0.83, half - 0.05, half + 0.035, white)
	here.block(x - half - 0.05, x + half + 0.05, GLASS_TOP + 0.83, GLASS_TOP + 0.89, z - half - 0.05, z + half + 0.05, trim)
	here.block(x - half - 0.02, x + half + 0.02, GLASS_TOP + 0.89, BEAM_TOP - 0.03, z - half - 0.02, z + half + 0.02, white)
	here.block(x - half - 0.07, x + half + 0.07, BEAM_TOP - 0.03, BEAM_TOP + 0.02, z - half - 0.07, z + half + 0.07, trim)

## A foot of mouldings round x0..x1, z0..z1: a broad plinth, a hollow, a round, two fillets.
func _foot(here: Kit, x0: float, x1: float, z0: float, z1: float) -> void:
	for row: Array in [[0.0, 0.2, 0.14, trim], [0.2, 0.25, 0.09, white], [0.25, 0.33, 0.115, trim], [0.33, 0.39, 0.06, white], [0.39, 0.44, 0.03, trim]]:
		here.block(x0 - row[2], x1 + row[2], row[0], row[1], z0 - row[2], z1 + row[2], row[3])

## The pointed relief between two brackets.
func _peak(here: Kit, x: float, z: float) -> void:
	here.prism(PackedVector2Array([Vector2(x - 0.15, GLASS_TOP + 0.2), Vector2(x + 0.15, GLASS_TOP + 0.2), Vector2(x, GLASS_TOP + 0.76)]), 0.03, Vector3(0, 0, z), trim)

## A beam's mouldings from a to b, its frieze's face at z: the lip over the glass, two fine lines, the cornice.
func _beam(here: Kit, a: float, b: float, z: float, back: float) -> void:
	here.block(a, b, GLASS_TOP, BEAM_TOP - 0.02, back, z, white)
	for row: Array in [[GLASS_TOP - 0.02, GLASS_TOP + 0.13, 0.1], [GLASS_TOP + 0.13, GLASS_TOP + 0.17, 0.13], [GLASS_TOP + 0.17, GLASS_TOP + 0.22, 0.05], [GLASS_TOP + 0.77, GLASS_TOP + 0.81, 0.04],
			[GLASS_TOP + 0.81, GLASS_TOP + 0.87, 0.1], [GLASS_TOP + 0.87, BEAM_TOP - 0.05, 0.07], [BEAM_TOP - 0.05, BEAM_TOP, 0.14]]:
		here.block(a, b, row[0], row[1], back, z + row[2], trim)
	var line: Material = w.material("plain", Color("b4b8b6"))
	for y: float in [GLASS_TOP + 0.2, GLASS_TOP + 0.755]:
		here.block(a, b, y, y + 0.018, back, z + 0.053, line)

## The corner pillars, the glass between white posts, the beam over it, and what carries on up behind the fins.
func _front() -> void:
	# (in a frame that faces west: x runs south, z out towards the parking)
	var here := Kit.new(w, -PI / 2.0, kit.frame.origin)
	var line: Material = w.material("stucco", Color("c9cbc8"))
	var dark: Material = w.material("plain", Color("4a4f52"))
	for side: float in [-1.0, 1.0]:
		var a := minf(side * GLASS, side * FRONT)
		var b := maxf(side * GLASS, side * FRONT)
		# A corner pillar: half-round pilasters up its edges, two on the front and one round the corner.
		here.block(a + 0.1, b - 0.1, 0.4, BEAM_TOP - 0.02, -1.13, -0.06, white)
		_foot(here, a + 0.07, b - 0.07, -1.17, 0.07)
		for p: Vector2 in [Vector2(a + 0.22, -0.05), Vector2(b - 0.22, -0.05), Vector2(side * (FRONT - 0.12), -0.98)]:
			_order(here, p.x, p.y)
		for x: float in [a + 0.41, b - 0.45]: # the edges of its sunk middle
			here.block(x, x + 0.04, 0.44, GLASS_TOP - 0.03, -0.06, -0.035, trim)
		here.block(a + 0.1, b - 0.1, GLASS_TOP + 0.02, GLASS_TOP + 0.09, -1.13, -0.02, trim)
		here.block(a + 0.1, b - 0.1, GLASS_TOP + 0.83, GLASS_TOP + 0.89, -1.16, 0.0, trim)
		here.block(a + 0.02, b - 0.02, BEAM_TOP - 0.05, BEAM_TOP + 0.01, -1.2, 0.05, trim)
		_peak(here, (a + b) / 2.0, -0.05)
		# The piers that carry on through the fins to the roof, a joint down them, a small camera on the ledge.
		here.block(a + 0.12, b - 0.12, BEAM_TOP, 9.6, -1.1, -0.02, white)
		here.block(a + 0.13, a + 0.15, BEAM_TOP, 5.9, -0.02, -0.014, line)
		here.block(side * 11.75 - 0.05, side * 11.75 + 0.05, BEAM_TOP + 0.01, BEAM_TOP + 0.12, 0.0, 0.2, dark)
	_beam(here, -GLASS - 0.02, GLASS + 0.02, -0.12, -0.7)
	here.block(-GLASS - 0.12, GLASS + 0.12, BEAM_TOP, 9.6, -0.6, -0.22, white)
	# The joints between the wall's boards and the frieze's, a pipe along the top of the wall, a small loudspeaker.
	for x: float in [-8.1, -5.4, -2.7, 0.0, 2.7, 5.4, 8.1]:
		here.block(x - 0.01, x + 0.01, GLASS_TOP + 0.22, GLASS_TOP + 0.77, -0.12, -0.114, line)
		here.block(x - 0.01, x + 0.01, BEAM_TOP, 7.0, -0.22, -0.214, line)
	here.bar(Vector3(-GLASS, 5.42, -0.18), Vector3(GLASS, 5.42, -0.18), 0.022, w.material("plain", Color("d7d9d6")))
	here.piece(Vector3(0.18, 0.14, 0.12), Vector3(0.02, BEAM_TOP + 0.09, -0.1), w.material("plain", Color("b5b9b8")))
	# The brass plaque on the south pillar.
	here.block(11.27, 11.63, 1.3, 1.8, -0.06, -0.03, w.material("plain", Color("3a2c19")))
	here.picture(Vector3(11.45, 1.55, -0.026), Vector2(0.32, 0.46), _plaque())
	# Glass: posts clad in pale green glass, joints between frameless panes, over the doors a pane of its own.
	var joint: Material = w.material("plain", Color("dfe9e4"))
	var clad: Material = w.material("plain", Color("d3e4dc"))
	var seam: Material = w.material("plain", Color("93aaa2"))
	for z: float in POSTS:
		for side: float in [-1.0, 1.0]:
			kit.block(0.2, 0.5, 0.0, GLASS_TOP, side * z - 0.13, side * z + 0.13, clad)
			for edge: float in [-0.135, 0.135]:
				kit.block(0.185, 0.21, 0.0, GLASS_TOP, side * z + edge - 0.014, side * z + edge + 0.014, joint)
			for y: float in [0.62, 1.86, 3.05]:
				kit.block(0.194, 0.5, y, y + 0.018, side * z - 0.134, side * z + 0.134, seam)
			kit.block(0.17, 0.53, 0.0, 0.05, side * z - 0.16, side * z + 0.16, steel)
	var panes := []
	var runs := [[-GLASS, -7.4, 3], [-4.95, -1.2, 3], [1.2, 4.95, 3], [7.4, GLASS, 3]]
	for run: Array in runs:
		var step: float = (run[1] - run[0]) / run[2]
		for k: int in run[2]:
			var a: float = run[0] + step * k
			panes.append([Vector3(GLASS_X, 0.02, a), Vector3(GLASS_X, 0.02, a + step), Vector3(GLASS_X, GLASS_TOP, a + step), Vector3(GLASS_X, GLASS_TOP, a)])
			if k > 0:
				kit.block(GLASS_X - 0.02, GLASS_X + 0.02, 0.0, GLASS_TOP, a - 0.012, a + 0.012, joint)
				# (a fin of glass stiffens each joint from behind)
				panes.append([Vector3(GLASS_X + 0.02, 0.02, a), Vector3(GLASS_X + 0.3, 0.02, a), Vector3(GLASS_X + 0.3, GLASS_TOP, a), Vector3(GLASS_X + 0.02, GLASS_TOP, a)])
	for door: Array in FRONT_DOORS:
		panes.append([Vector3(GLASS_X, 2.94, door[0]), Vector3(GLASS_X, 2.94, door[1]), Vector3(GLASS_X, GLASS_TOP, door[1]), Vector3(GLASS_X, GLASS_TOP, door[0])])
		kit.block(GLASS_X - 0.03, GLASS_X + 0.03, 2.87, 2.92, door[0], door[1], steel)
		for z: float in [door[0] + 0.1, door[1] - 0.1]: # the steel shoes the leaves hang in
			kit.block(GLASS_X - 0.05, GLASS_X + 0.05, 2.8, 3.0, z - 0.1, z + 0.1, bright)
	kit.panes(panes, kit.clear_glass(), kit.clear_glass(Color("f3f8f7"), 0.2), 11)
	kit.block(GLASS_X - 0.03, GLASS_X + 0.03, -0.01, 0.03, -GLASS, GLASS, steel)
	_mirrored_hall(here)

## The plaque's face: a cross, some lines nobody reads from here.
func _plaque() -> Image:
	var image := Image.create(16, 23, false, Image.FORMAT_RGBA8)
	image.fill(Color("a9803c"))
	image.fill_rect(Rect2i(1, 1, 14, 21), Color("8a6630"))
	image.fill_rect(Rect2i(7, 3, 2, 6), Color("e3c27a"))
	image.fill_rect(Rect2i(5, 4, 6, 2), Color("e3c27a"))
	for row in 5:
		var wide: int = [10, 8, 11, 9, 6][row]
		image.fill_rect(Rect2i(8 - wide / 2, 11 + row * 2, wide, 1), Color("d2ae66"))
	return image

## What the glass front gives back by day: the white building across the road (PGN, a storey's band under a row of dark
## windows, again and again), bent a little from pane to pane. Drawn faintly before the glass; the doors carry theirs.
func _mirrored_hall(here: Kit) -> void:
	var texels: float = w.SPRITE_TEXELS
	var wide := roundi(GLASS * 2.0 * texels)
	var tall := roundi(GLASS_TOP * texels)
	var image := Image.create(wide, tall, false, Image.FORMAT_RGBA8)
	var random := RandomNumberGenerator.new()
	random.seed = 90311
	var band := Color(0.95, 0.95, 0.9, 0.3)
	var shade := Color(0.05, 0.08, 0.1, 0.34)
	var bent := 0.0
	var lean := 0.0
	for x in wide:
		if x % roundi(1.18 * texels) == 0: # another pane: it stands a hair askew
			bent = random.randf_range(-7.0, 7.0)
			lean = random.randf_range(-0.05, 0.05)
		var from_middle := float(x) / wide - 0.5
		var shift := bent + lean * fmod(x, 1.18 * texels) + 2.0 * sin(x * 0.045) + 46.0 * from_middle * from_middle
		image.fill_rect(Rect2i(x, 0, 1, tall), Color(0.62, 0.76, 0.86, 0.16))
		for storey in 4:
			var y := roundi(storey * 44.0 + shift - 8.0)
			image.fill_rect(Rect2i(x, y, 1, 23), band)
			image.fill_rect(Rect2i(x, y + 23, 1, 21), shade)
			if (x + storey * 7) % 17 < 2: # the uprights between its windows
				image.fill_rect(Rect2i(x, y + 23, 1, 21), Color(0.8, 0.84, 0.84, 0.2))
			image.fill_rect(Rect2i(x, y + 34, 1, 1), Color(0.8, 0.84, 0.84, 0.2))
		image.fill_rect(Rect2i(x, tall - roundi(18.0 + 5.0 * sin(x * 0.02) + 4.0 * sin(x * 0.11)), 1, 40), Color(0.1, 0.17, 0.1, 0.3)) # hedges
	image.generate_mipmaps()
	mirrored = w.material("plain").duplicate()
	mirrored.albedo_texture = ImageTexture.create_from_image(image)
	mirrored.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for part: Array in [[-GLASS, -7.1, 0.03, GLASS_TOP], [-5.25, -0.9, 0.03, GLASS_TOP], [0.9, 5.25, 0.03, GLASS_TOP], [7.1, GLASS, 0.03, GLASS_TOP],
			[-7.1, -5.25, 2.95, GLASS_TOP], [-0.9, 0.9, 2.95, GLASS_TOP], [5.25, 7.1, 2.95, GLASS_TOP]]:
		_mirror(tool, Vector3(part[0], part[2], 0.02 - GLASS_X), Vector3(part[1], part[3], 0.02 - GLASS_X), Vector2(part[0], part[1]))
	var picture := here.mesh(w.commit(tool), Vector3.ZERO, mirrored)
	picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.by_day.append(picture)

## One upright piece of the mirrored picture from a corner to the other, showing it from `across.x` to `across.y` (z).
func _mirror(tool: SurfaceTool, a: Vector3, b: Vector3, across: Vector2) -> void:
	tool.set_normal(Vector3.BACK)
	for corner: Vector2 in [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 1), Vector2(1, 0), Vector2(0, 0)]:
		tool.set_uv(Vector2((lerpf(across.x, across.y, corner.x) + GLASS) / (GLASS * 2.0), 1.0 - lerpf(a.y, b.y, corner.y) / GLASS_TOP))
		tool.add_vertex(Vector3(lerpf(a.x, b.x, corner.x), lerpf(a.y, b.y, corner.y), lerpf(a.z, b.z, corner.x)))

## The three fins under the roof's front: thin blades of sheet, each lower one reaching further out, lit from below at
## night; seams across them, a lip along their edge, the black that rain leaves on them.
func _fins() -> void:
	var glowing: Material = _warm_under()
	var seam: Material = w.material("plain", Color("c6cac9"))
	var lip: Material = w.material("plain", Color("f4f4ee"))
	for f in FINS.size():
		var fin: Array = FINS[f]
		var at := func(u: float, v: float, down: float) -> Vector3:
			var t := sin((u * 2.0 - 1.0) * PI / 2.0)
			var a := absf(t)
			var x: float = fin[0] + (fin[2] - fin[0]) * pow(a, 2.31)
			var y: float = fin[1] + (fin[3] - fin[1]) * a * a
			var back: float = (fin[2] - x) * v
			return Vector3(x + back, y + 0.17 * back - down, fin[4] * t)
		kit.surface(56, 4, func(u: float, v: float) -> Vector3: return at.call(u, v, 0.0), Vector3.UP, white)
		kit.surface(56, 4, func(u: float, v: float) -> Vector3: return at.call(u, v, FIN_THICK), Vector3.DOWN, glowing)
		kit.surface(56, 1, func(u: float, v: float) -> Vector3: return at.call(u, 0.0, FIN_THICK * v), Vector3.LEFT, trim)
		var edge := PackedVector3Array()
		var inner := PackedVector3Array()
		var foot := PackedVector3Array()
		var root := PackedVector3Array()
		for k in range(1, 56):
			var u := k / 56.0
			edge.append(at.call(u, 0.0, 0.0))
			foot.append(at.call(u, 0.0, FIN_THICK))
			var depth: float = fin[2] - edge[-1].x
			inner.append(at.call(u, minf(1.0, 0.75 / maxf(depth, 0.01)), 0.0))
			root.append(at.call(u, minf(1.0, 3.4 / maxf(depth, 0.01)), 0.0))
		kit.sweep(PackedVector3Array(Array(edge).map(func(p: Vector3) -> Vector3: return p + Vector3(0.035, 0.03, 0))), 0.07, 0.05, lip)
		marks.append([edge, inner, 0.7, Kit.Stain.BLOTCHES])
		marks.append([edge, root, 0.4, Kit.Stain.RUNS, 3.2])
		marks.append([edge, foot, 0.45, Kit.Stain.RUNS, 0.2])
		var z: float = -fin[4] + 1.6
		while z < fin[4] - 1.0:
			var u := asin(z / fin[4]) / PI + 0.5
			var deep: float = fin[2] - (at.call(u, 0.0, 0.0) as Vector3).x
			if deep > 0.5:
				var across := PackedVector3Array([at.call(u, 0.02, -0.018), at.call(u, minf(0.98, 3.6 / deep), -0.018)])
				kit.sweep(across, 0.03, 0.02, seam)
			z += 1.72
		# Short posts hold the next one up.
		if f > 0:
			for side: float in [-1.0, 1.0]:
				for far: float in [3.4, 8.6]:
					var p: Vector3 = at.call(asin(far / fin[4]) / PI + 0.5, 0.42, 0.0)
					kit.block(p.x - 0.05, p.x + 0.05, p.y, p.y + 1.1, side * far - 0.05, side * far + 0.05, w.material("plain", Color("dfe2e0")))
	_trusses()

## Under the lowest fin: steel brackets slanting up from the wall to its edge, a rib from each to the fin over it every
## half metre, two rails along them, and a pipe with a row of round spot lamps.
func _trusses() -> void:
	var fin: Array = FINS[2]
	var frame: Material = w.material("plain", Color("aeb3b2"))
	var edge_x := func(z: float) -> float: return fin[0] + (fin[2] - fin[0]) * pow(absf(z) / fin[4], 2.31)
	var under_y := func(x: float, z: float) -> float:
		return fin[1] + (fin[3] - fin[1]) * z * z / (fin[4] * fin[4]) + 0.17 * (x - float(edge_x.call(z))) - FIN_THICK
	var rails := [PackedVector3Array(), PackedVector3Array()]
	for k in 8:
		var z := (k - 3.5) * 2.75
		var x0: float = float(edge_x.call(z)) + 0.4
		var tip := Vector3(x0, under_y.call(x0, z), z)
		var wall := Vector3(0.2, 5.3, z)
		kit.bar(wall, tip, 0.035, frame)
		for q in range(0, 9):
			var p := wall.lerp(tip, q / 9.0)
			kit.bar(p, Vector3(p.x, under_y.call(p.x, z), z), 0.014, frame)
		for r in 2:
			var p := wall.lerp(tip, [0.45, 0.8][r])
			rails[r].append(p)
	for line: PackedVector3Array in rails:
		for i in line.size() - 1:
			kit.bar(line[i], line[i + 1], 0.02, frame)
	var before := Vector3.INF
	for k in 13:
		var z := (k - 6.0) * 1.62
		var x: float = float(edge_x.call(z)) + 0.95
		var pipe := Vector3(x, float(under_y.call(x, z)) - 0.1, z)
		if before != Vector3.INF:
			kit.bar(before, pipe, 0.02, frame)
		kit.spot_lamp(pipe - Vector3(0, 0.17, 0), Vector3(-0.35, -1.0, 0.0) if k % 2 else Vector3(0.5, -1.0, 0.0))
		before = pipe

## A white soffit that takes on the lamps' warm light after dark.
var _warm: StandardMaterial3D
func _warm_under() -> StandardMaterial3D:
	if _warm == null:
		_warm = under.duplicate()
		_warm.next_pass = null
		_warm.emission_enabled = true
		_warm.emission = Color("ffca85")
		_warm.emission_energy_multiplier = 0.0
		w.glows.append([_warm, 0.0, 0.42])
	return _warm

## The roof: a white shell of sheets with rain's grey on it, a lip along its edge, seams from its ridge down to the edge,
## a slightly domed soffit.
func _roof() -> void:
	var edge := Kit.smooth(PackedVector2Array(ROOF), 2, Vector2(ROOF[1].x, -ROOF[1].y))
	var n := edge.size() - 1
	var rims := PackedFloat32Array()
	var crowns := PackedFloat32Array()
	for p in edge:
		rims.append(curve(RIM, p.x))
		crowns.append(curve(CROWN, p.x))
	var shell := func(i: int, across: float) -> float: return lerpf(rims[i], crowns[i], 1.0 - across * across)
	kit.surface(n, 24, func(u: float, v: float) -> Vector3:
		var i := roundi(u * n)
		var c := v * 2.0 - 1.0
		return Vector3(edge[i].x, shell.call(i, c), edge[i].y * c), Vector3.UP, w.worn("stucco", Color("ffffff")))
	kit.surface(n, 12, func(u: float, v: float) -> Vector3:
		var i := roundi(u * n)
		var c := v * 2.0 - 1.0
		return Vector3(edge[i].x, minf(float(shell.call(i, c)) - 0.1, rims[i] - ROOF_THICK + 0.4 * (1.0 - c * c) * minf(1.0, edge[i].y / 8.0)), edge[i].y * c), Vector3.DOWN, _warm_under())
	var seam: Material = w.material("plain", Color("c3c6c3"))
	var lip: Material = w.material("plain", Color("f4f4ee"))
	var ridge := PackedVector3Array()
	for i in n + 1:
		if edge[i].x > 24.6 and edge[i].x < 30.4:
			continue # (the cross's frame stands there)
		ridge.append(Vector3(edge[i].x, crowns[i] + 0.04, 0.0))
	for side: float in [-1.0, 1.0]:
		kit.surface(n, 1, func(u: float, v: float) -> Vector3:
			var i := roundi(u * n)
			return Vector3(edge[i].x, rims[i] - ROOF_THICK * v, edge[i].y * side), Vector3(-0.1, 0, side), trim)
		# The lip round its edge, the black along it and running over it.
		var line := PackedVector3Array()
		var low := PackedVector3Array()
		var inner := PackedVector3Array()
		var far := PackedVector3Array()
		for i in range(1, n + 1):
			line.append(Vector3(edge[i].x, rims[i] + 0.035, edge[i].y * side))
			low.append(Vector3(edge[i].x, rims[i] - ROOF_THICK, edge[i].y * side))
			var from_edge := func(metres: float) -> Vector3:
				var c := maxf(0.05, 1.0 - metres / maxf(edge[i].y, 1.0))
				return Vector3(edge[i].x, float(shell.call(i, c)) + 0.004, edge[i].y * c * side)
			inner.append(from_edge.call(1.5))
			far.append(from_edge.call(5.2))
		kit.sweep(line, 0.09, 0.05, lip)
		marks.append([line, inner, 0.6, Kit.Stain.BLOTCHES])
		marks.append([line, far, 0.36, Kit.Stain.RUNS, 5.0])
		marks.append([line, low, 0.5, Kit.Stain.RUNS, 0.3])
		# Its seams.
		for i in range(2, n, 2):
			if edge[i].x > 24.6 and edge[i].x < 30.4:
				continue
			var across := PackedVector3Array()
			for q in 9:
				var c := lerpf(0.02, 0.985, q / 8.0)
				across.append(Vector3(edge[i].x, float(shell.call(i, c)) + 0.022, edge[i].y * c * side))
			kit.sweep(across, 0.045, 0.03, seam)
	# One long seam down each side, halfway, and the capping along the ridge.
	for c: float in [-0.52, 0.52]:
		var along := PackedVector3Array()
		for i in range(3, n + 1):
			along.append(Vector3(edge[i].x, float(shell.call(i, c)) + 0.02, edge[i].y * c))
		kit.sweep(along, 0.04, 0.03, seam)
	var before := PackedVector3Array()
	for p in ridge:
		if not before.is_empty() and p.x - before[-1].x > 3.0:
			kit.sweep(before, 0.3, 0.05, lip)
			before = PackedVector3Array()
		before.append(p)
	kit.sweep(before, 0.3, 0.05, lip)
	# The straight end at the back, on the Formation Center's wall.
	kit.surface(1, 24, func(u: float, v: float) -> Vector3:
		var c := v * 2.0 - 1.0
		return Vector3(BACK, lerpf(shell.call(n, c), rims[n] - ROOF_THICK, u), edge[n].y * c), Vector3.RIGHT, trim)

## A side wall's storey of glass, its bays `first` to before `last` of four, between paired pilasters, a beam over them.
func _side(side: float, first: int, last: int) -> void:
	var here := _facing(side)
	var joint: Material = w.material("plain", Color("dfe9e4"))
	var from := first * BAY + (0.62 if first else 0.6)
	var to := last * BAY + (0.1 if last == BAYS else 0.62)
	var span := func(a: float, b: float, y0: float, y1: float, z0: float, z1: float, made: Material) -> void:
		here.block(side * a, side * b, y0, y1, z0, z1, made)
	var panes := []
	for k in range(first, last):
		var a := k * BAY + (0.62 if k else 0.75)
		var b := (k + 1) * BAY - 0.62
		var door := side_door(k)
		# The bay's glass: a pane either side of the doors, one over them.
		for part: Array in [[a, door.x, 0.02, GLASS_TOP], [door.y, b, 0.02, GLASS_TOP], [door.x, door.y, SIDE_DOOR_TOP + 0.08, GLASS_TOP]]:
			panes.append([Vector3(side * part[0], part[2], -0.12), Vector3(side * part[1], part[2], -0.12), Vector3(side * part[1], part[3], -0.12), Vector3(side * part[0], part[3], -0.12)])
		for x: float in [door.x, door.y]:
			span.call(x - 0.025, x + 0.025, 0.0, GLASS_TOP, -0.16, -0.08, joint)
			span.call(x - 0.012, x + 0.012, 0.0, GLASS_TOP, -0.36, -0.16, joint)
		span.call(door.x, door.y, SIDE_DOOR_TOP + 0.01, SIDE_DOOR_TOP + 0.06, -0.15, -0.09, steel)
		for x: float in [door.x + 0.12, door.y - 0.12]:
			span.call(x - 0.1, x + 0.1, SIDE_DOOR_TOP - 0.06, SIDE_DOOR_TOP + 0.13, -0.175, -0.065, bright)
		span.call(a, b, -0.01, 0.03, -0.15, -0.09, steel)
		span.call(a - 0.02, b + 0.02, GLASS_TOP - 0.09, GLASS_TOP, -0.17, -0.07, trim)
		_pair(here, side, (k + 1) * BAY, k == BAYS - 1)
	here.panes(panes, here.clear_glass(), here.clear_glass(Color("f3f8f7"), 0.2), 21 + int(side) + first)
	_beam(here, minf(side * from, side * to), maxf(side * from, side * to), 0.06, -0.3)

## What a side's glass gives back by day: the trees before it and the sky between them, drawn faintly, a bay at a time.
func _mirrored_trees(side: float) -> void:
	if greenery == null:
		var random := RandomNumberGenerator.new()
		random.seed = 90377
		var image := Image.create(256, 160, false, Image.FORMAT_RGBA8)
		image.fill(Color(0.55, 0.74, 0.84, 0.17))
		for i in 9: # stems
			var x := random.randi_range(0, 250)
			for y in range(40, 160):
				image.fill_rect(Rect2i(x + roundi(3.0 * sin(y * 0.05 + i)), y, random.randi_range(2, 5) if i % 3 else 2, 1), Color(0.12, 0.13, 0.1, 0.34))
		for i in 700: # leaves, in clouds
			var cloud := Vector2((i % 7) * 40.0 + 10.0, 52.0 + 26.0 * sin((i % 7) * 2.1))
			var p := cloud + Vector2(random.randfn(0.0, 20.0), random.randfn(0.0, 17.0))
			var tone: Color = [Color(0.16, 0.3, 0.12, 0.25), Color(0.28, 0.45, 0.17, 0.24), Color(0.5, 0.66, 0.26, 0.2)][i % 3]
			image.fill_rect(Rect2i(posmod(roundi(p.x), 252), clampi(roundi(p.y), 0, 156), random.randi_range(2, 5), random.randi_range(1, 4)), tone)
		image.fill_rect(Rect2i(0, 139, 256, 21), Color(0.3, 0.36, 0.17, 0.28)) # the lawn
		image.generate_mipmaps()
		greenery = w.material("plain").duplicate()
		greenery.albedo_texture = ImageTexture.create_from_image(image)
		greenery.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var here := _facing(side)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_normal(Vector3.BACK)
	for k in BAYS:
		var door := side_door(k)
		for part: Array in [[k * BAY + (0.62 if k else 0.75), door.x, 0.03], [door.y, (k + 1) * BAY - 0.62, 0.03], [door.x, door.y, SIDE_DOOR_TOP + 0.08]]:
			var a := minf(side * part[0], side * part[1])
			var b := maxf(side * part[0], side * part[1])
			for corner: Vector2 in [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 1), Vector2(1, 0), Vector2(0, 0)]:
				var at := Vector3(lerpf(a, b, corner.x), lerpf(part[2], GLASS_TOP - 0.09, corner.y), -0.1)
				tool.set_uv(Vector2(at.x / 5.5 + k * 0.23, 1.0 - at.y / 3.45))
				tool.add_vertex(at)
	var picture := here.mesh(w.commit(tool), Vector3.ZERO, greenery)
	picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.by_day.append(picture)

## The white wall over a side's beam, a bay at a time, in each a panel gilt long ago in a pointed arch: two mouldings round
## it one in the other, two pale mullions over it.
func _upper_side(side: float) -> void:
	var here := _facing(side)
	var gold: Material = w.material("gilded", Color("ffffff"))
	var gilt: Material = w.material("plain", Color("f0eadb"))
	var shade: Material = w.material("plain", Color("b6b5aa"))
	var tops := [9.45, 9.4, 9.6, 10.0, 10.8]
	_mirrored_trees(side)
	for k in BAYS:
		var a := k * BAY if k else 0.6
		var b := (k + 1) * BAY + (0.1 if k == BAYS - 1 else 0.0)
		var middle := (k + 0.5) * BAY + (0.0 if k else 0.1)
		var arch := Kit.gothic(ARCH.x, ARCH.y, BEAM_TOP + 0.1, middle)
		var shape := PackedVector2Array([Vector2(a, BEAM_TOP), Vector2(middle - ARCH.x, BEAM_TOP)])
		shape.append_array(arch)
		shape.append_array([Vector2(middle + ARCH.x, BEAM_TOP), Vector2(b, BEAM_TOP), Vector2(b, tops[k + 1]), Vector2(a, tops[k])])
		here.prism(_mirrored(shape, side), 0.3, Vector3(0, 0, -0.15), white)
		# Its mouldings: [how far out from the arch it begins and ends, how proud of the wall, of what].
		for row: Array in [[0.0, 0.1, 0.05, trim], [0.1, 0.13, 0.02, shade], [0.13, 0.26, 0.1, trim], [0.26, 0.285, 0.015, shade]]:
			var ring := Kit.gothic(ARCH.x + row[1], ARCH.y + row[1] * 1.35, BEAM_TOP, middle)
			var inner := Kit.gothic(ARCH.x + row[0], ARCH.y + row[0] * 1.35, BEAM_TOP, middle) if row[0] > 0.0 else arch.duplicate()
			inner.reverse()
			ring.append_array(inner)
			here.prism(_mirrored(ring, side), row[2], Vector3(0, 0, row[2] / 2.0), row[3])
		# The panel, set back.
		var panel := PackedVector2Array([Vector2(middle - ARCH.x, BEAM_TOP - 0.02), Vector2(middle + ARCH.x, BEAM_TOP - 0.02)])
		var over := arch.duplicate()
		over.reverse()
		panel.append_array(over)
		here.prism(_mirrored(panel, side), 0.06, Vector3(0, 0, -0.24), gold)
		var radius := (ARCH.x * ARCH.x + ARCH.y * ARCH.y) / (2.0 * ARCH.x)
		for way: float in [-1.0, 1.0]:
			for off: Array in [[0.0, 0.07, gilt], [0.055, 0.03, shade], [0.17, 0.07, gilt], [0.225, 0.03, shade]]:
				var line := PackedVector3Array()
				for q in 13:
					var t := q / 12.0 * 0.92
					var p := Vector2(middle + way * (radius - radius * cos(t) + off[0] - 0.08), BEAM_TOP + 0.02 + radius * sin(t))
					if absf(p.x - middle) < ARCH.x - 0.3 and _under_arch(p - Vector2(middle, BEAM_TOP + 0.1)):
						line.append(Vector3(side * p.x, p.y, -0.185))
				if line.size() > 1:
					_ribbon(here, line, off[1], off[2])
		# What the rain leaves: runs from under the roof and off the arch's crown, grime along the panel's sill.
		_mark(here, [Vector3(side * a, tops[k], 0.0), Vector3(side * b, tops[k + 1], 0.0)], Vector3(0, -3.4, 0), 0.62, Kit.Stain.RUNS, 3.2)
		_mark(here, [Vector3(side * (middle - ARCH.x), BEAM_TOP, -0.2), Vector3(side * (middle + ARCH.x), BEAM_TOP, -0.2)], Vector3(0, 0.55, 0), 0.5, Kit.Stain.BLOTCHES)
	var length := BAY * BAYS
	_mark(here, [Vector3(side * 0.6, BEAM_TOP - 0.05, 0.13), Vector3(side * length, BEAM_TOP - 0.05, 0.13)], Vector3(0, -0.6, 0), 0.4, Kit.Stain.RUNS, 0.55)
	_mark(here, [Vector3(side * 0.6, BEAM_TOP + 0.002, 0.2), Vector3(side * length, BEAM_TOP + 0.002, 0.2)], Vector3(0, 0, -0.2), 0.7, Kit.Stain.BLOTCHES)

static func _under_arch(p: Vector2) -> bool:
	var radius := (ARCH.x * ARCH.x + ARCH.y * ARCH.y) / (2.0 * ARCH.x)
	return p.y >= 0.0 and Vector2(absf(p.x), p.y).distance_to(Vector2(ARCH.x - radius, 0.0) * 1.0) < radius - 0.05

static func _mirrored(shape: PackedVector2Array, side: float) -> PackedVector2Array:
	if side > 0.0:
		return shape
	var other := PackedVector2Array()
	for p in shape:
		other.append(Vector2(-p.x, p.y))
	return other

## A thin flat bar along a line on a wall (x, y), `wide` across, 3 cm proud.
func _ribbon(here: Kit, line: PackedVector3Array, wide: float, made: Material) -> void:
	for i in line.size() - 1:
		var way := line[i + 1] - line[i]
		var flat := Basis(Vector3.BACK, atan2(way.y, way.x))
		var bar := BoxMesh.new()
		bar.size = Vector3(way.length() + 0.012, wide, 0.03)
		here.mesh(bar, (line[i] + line[i + 1]) / 2.0, made, flat)

## The boxes for the air conditioners' outdoor units: white walls streaked by the rain, a sloping lid of glass in a white
## frame, the units' fans behind an opening low in the outer wall. The stairs between the boxes.
func _boxes(side: float) -> void:
	var here := _facing(side)
	var wall: Material = w.material("stucco", Color("f7f5ec"))
	var dark: Material = w.material("plain", Color("1c2022"))
	var grey: Material = w.material("plain", Color("dfe3e1"))
	var fan: Material = w.material("plain", Color("33393c"))
	var wire: Material = w.material("plain", Color("9ba3a4"))
	var flat_on := Basis(Vector3.RIGHT, PI / 2.0)
	var lids := []
	for n in BOXES.size():
		var box: Array = BOXES[n]
		var spot := func(e: float, t: float, up := 0.0) -> Vector3:
			var along := lerpf(lerpf(box[0], box[2], t), lerpf(box[1], box[3], t), e)
			return Vector3(side * along, lerpf(BOX_TOP.x, BOX_TOP.y, t) + up, lerpf(TERRACE, BOX_OUT, t))
		for edge: Array in [[0, 0, 1, 0], [1, 0, 1, 1], [1, 1, 0, 1], [0, 1, 0, 0]]:
			here.sweep(PackedVector3Array([spot.call(edge[0], edge[1]), spot.call(edge[2], edge[3])]), 0.18, 1.75, wall)
		here.slab(_mirrored(PackedVector2Array([Vector2(box[0], TERRACE), Vector2(box[1], TERRACE), Vector2(box[3], BOX_OUT), Vector2(box[2], BOX_OUT)]), side), LAWN - 0.1, LAWN + 0.05, w.material("concrete", Color("8b8a82")))
		lids.append([spot.call(0.0, 0.0, 0.03), spot.call(1.0, 0.0, 0.03), spot.call(1.0, 1.0, 0.03), spot.call(0.0, 1.0, 0.03)])
		# The lid's frame.
		for bar: Array in [[0.0, 0.0, 1.0, 0.0, 0.2], [0.0, 1.0, 1.0, 1.0, 0.2], [0.0, 0.0, 0.0, 1.0, 0.2], [1.0, 0.0, 1.0, 1.0, 0.2], [0.5, 0.0, 0.5, 1.0, 0.07],
				[0.0, 0.33, 1.0, 0.33, 0.05], [0.0, 0.66, 1.0, 0.66, 0.05]]:
			here.sweep(PackedVector3Array([spot.call(bar[0], bar[1], 0.055), spot.call(bar[2], bar[3], 0.055)]), bar[4], 0.05, trim)
		# The units under the glass, side by side, with their pipes back to the wall.
		var count := 2 if n else 3
		for q in count:
			var middle: Vector3 = spot.call((q + 0.5) / count, 0.6)
			here.block(middle.x - 0.42, middle.x + 0.42, LAWN + 0.05, LAWN + 1.22, middle.z - 0.18, middle.z + 0.18, grey)
			here.bar(Vector3(middle.x + 0.3, LAWN + 0.9, middle.z - 0.18), Vector3(middle.x + 0.3, LAWN + 0.9, TERRACE + 0.1), 0.03, w.material("plain", Color("4b5052")))
		# The opening: dark, a white frame round it, in it the units' grey fronts and round fans behind their wires.
		var a: Vector3 = spot.call(0.17, 1.0)
		var b: Vector3 = spot.call(0.83, 1.0)
		var from := minf(a.x, b.x)
		var to := maxf(a.x, b.x)
		var foot := LAWN + 0.14
		var head := -0.28
		here.block(from, to, foot, head, BOX_OUT + 0.08, BOX_OUT + 0.1, dark)
		var each := (to - from) / count
		for q in count:
			var x := from + (q + 0.5) * each
			var half := minf(0.41, each / 2.0 - 0.04)
			here.block(x - half, x + half, foot + 0.03, head - 0.05, BOX_OUT + 0.1, BOX_OUT + 0.112, grey)
			var hub := Vector3(x - half * 0.16, (foot + head) / 2.0, BOX_OUT + 0.118)
			here.cylinder(half * 0.76, 0.014, hub, fan, 18, -1.0, flat_on)
			here.cylinder(half * 0.2, 0.026, hub, wire, 10, -1.0, flat_on)
			for k in 4:
				var y := hub.y + (k - 1.5) * half * 0.38
				var reach := sqrt(maxf(0.0, pow(half * 0.76, 2.0) - pow(y - hub.y, 2.0)))
				here.block(hub.x - reach, hub.x + reach, y - 0.007, y + 0.007, hub.z + 0.006, hub.z + 0.016, wire)
			here.block(hub.x - 0.007, hub.x + 0.007, hub.y - half * 0.76, hub.y + half * 0.76, hub.z + 0.006, hub.z + 0.016, wire)
			for k in 3: # the slots at its side
				here.block(x + half * 0.74, x + half * 0.92, foot + 0.2 + k * 0.12, foot + 0.24 + k * 0.12, BOX_OUT + 0.112, BOX_OUT + 0.118, fan)
		for x: float in [from, to]:
			here.block(x - 0.05, x + 0.05, foot - 0.06, head + 0.06, BOX_OUT + 0.08, BOX_OUT + 0.16, trim)
		here.block(from - 0.05, to + 0.05, head, head + 0.07, BOX_OUT + 0.08, BOX_OUT + 0.16, trim)
		here.block(from - 0.09, to + 0.09, head + 0.07, head + 0.1, BOX_OUT + 0.08, BOX_OUT + 0.19, trim)
		# The rain's marks on its walls, damp at their foot.
		var outer_a: Vector3 = spot.call(0.0, 1.0)
		var outer_b: Vector3 = spot.call(1.0, 1.0)
		_mark(here, [outer_a + Vector3(0, 0, 0.09), outer_b + Vector3(0, 0, 0.09)], Vector3(0, -1.3, 0), 0.62, Kit.Stain.RUNS, 1.1)
		_mark(here, [Vector3(outer_a.x, LAWN + 0.6, BOX_OUT + 0.095), Vector3(outer_b.x, LAWN + 0.6, BOX_OUT + 0.095)], Vector3(0, -0.6, 0), 0.75, Kit.Stain.DAMP, 0.45)
		for e: float in [0.0, 1.0]:
			var low: Vector3 = spot.call(e, 1.0)
			var high: Vector3 = spot.call(e, 0.0)
			var out := Vector3(side * (0.095 if e > 0.5 else -0.095), 0, 0)
			_mark(here, [high + out, low + out], Vector3(0, -1.35, 0), 0.5, Kit.Stain.RUNS, 0.9)
		for t: float in [0.0, 0.33, 0.66]:
			_mark(here, [spot.call(0.0, t, 0.06), spot.call(1.0, t, 0.06)], (spot.call(0.0, t + 0.33, 0.06) as Vector3) - spot.call(0.0, t, 0.06), 0.4, Kit.Stain.BLOTCHES)
	here.panes(lids, here.clear_glass(Color("a9c4cc"), 0.34), here.clear_glass(Color("f3f8f7"), 0.3), 31 + int(side))
	# A grey switch box on the second one's flank, its pipe up to the terrace.
	var flank: float = side * (float(BOXES[1][0]) - 0.16)
	here.piece(Vector3(0.14, 0.62, 0.46), Vector3(flank, LAWN + 0.62, 5.9), w.material("plain", Color("b9beb2")))
	here.piece(Vector3(0.15, 0.04, 0.5), Vector3(flank, LAWN + 0.95, 5.9), w.material("plain", Color("989e94")))
	here.bar(Vector3(flank, LAWN + 0.95, 5.8), Vector3(flank, 0.2, 5.8), 0.02, w.material("plain", Color("8b908c")))
	# The stairs down to the lawn: seven risers, each tread's edge over a darker one, as at the front.
	var tread: Material = w.worn("washed", Color("d8bd9b"))
	var nose: Material = w.material("washed", Color("c99a6c"))
	var riser: Material = w.material("washed", Color("78604a"))
	var gap: Material = w.material("plain", Color("6a4c33"))
	for stair: Array in STAIRS:
		var a: float = stair[0] + 0.1
		var b: float = stair[1] - 0.1
		for k in range(0, 7):
			var y := -STAIR_RISE * k
			var z := TERRACE + STAIR_GOING * k
			var back := z - STAIR_GOING - 0.02 if k else TERRACE - 0.3
			here.block(side * a, side * b, y - 0.012, y + (0.004 if k == 0 else 0.0), back, z + 0.028, tread)
			here.block(side * a, side * b, y - 0.08, y - 0.012, back, z + 0.03, nose)
			here.block(side * a, side * b, LAWN - 0.1, y - 0.08, back, z + (-0.015 if k else 0.008), riser)
			for x: float in ([0.34, 0.67] if k % 2 else [0.2, 0.52, 0.85]):
				var there := lerpf(a, b, x)
				here.block(side * there - 0.008, side * there + 0.008, y - 0.08, y + 0.005, z - 0.3, z + 0.034, gap)
			_mark(here, [Vector3(side * a, y + 0.004, back + 0.02), Vector3(side * b, y + 0.004, back + 0.02)], Vector3(0, 0, z - back), 0.5, Kit.Stain.BLOTCHES)
			_mark(here, [Vector3(side * a, y, z + 0.032), Vector3(side * b, y, z + 0.032)], Vector3(0, -0.08, 0), 0.6, Kit.Stain.BLOTCHES)

## A wing: the curved white wall in tall panels, its narrow bronze windows, the ledge round its foot black with rain, the
## wall across the back.
func _wing_wall(side: float) -> void:
	var line := wing()
	var n := line.size() - 1
	var top := func(p: Vector2) -> float: return curve(RIM, p.x) - 0.2
	var face := func(back: float) -> Callable:
		return func(u: float, v: float) -> Vector3:
			var p := line[roundi(u * n)]
			return Vector3(p.x + back, lerpf(LAWN - 0.1, top.call(p), v), p.y * side)
	kit.surface(n, 1, face.call(0.0), Vector3(-1, 0, side * 0.2), white)
	kit.surface(n, 1, face.call(WING_THICK), Vector3(1, 0, -side * 0.2), white)
	# Where the wall starts at the waist, its end closed.
	var first := line[0]
	kit.block(first.x, first.x + WING_THICK, LAWN, top.call(first), side * (first.y - 0.25), side * (first.y + 0.02), white)
	# The joints between its panels: three round it, one between every two windows.
	var joint: Material = w.material("plain", Color("c2c4c0"))
	for y: float in [2.75, 5.5, 8.6]:
		var round_it := PackedVector3Array()
		for p in line:
			round_it.append(Vector3(p.x - 0.004, y, p.y * side))
		kit.sweep(round_it, 0.02, 0.022, joint)
	for away: float in [10.1, 12.15, 14.0, 15.75, 17.35, 18.95]:
		var at: Array = wing_at(away)
		kit.block(at[0] - 0.012, at[0] + 0.03, LEDGE, float(top.call(Vector2(at[0], away))), away * side - 0.011, away * side + 0.011, joint)
	var crest := PackedVector3Array()
	var sole := PackedVector3Array()
	for p in line:
		crest.append(Vector3(p.x - 0.01, top.call(p), p.y * side))
		if p.y > 9.2:
			sole.append(Vector3(p.x - 0.01, LEDGE + 1.0, p.y * side))
	marks.append([crest, Vector3(0, -4.4, 0), 0.6, Kit.Stain.RUNS, 4.2])
	marks.append([sole, Vector3(0, -1.0, 0), 0.6, Kit.Stain.DAMP, 0.75])
	# The windows: bronze strips from low over the ledge to under the roof, in a white moulding, five panes high; the glass
	# brown, here and there a paler pane.
	var bronze: Material = w.material("plain", Color("6a4d27"))
	var pale: Material = w.material("plain", Color("8c6b3c"))
	var frame: Material = w.material("plain", Color("b08544"))
	var deep: Material = w.material("plain", Color("4a3318"))
	for i in WINDOWS.size():
		var away := WINDOWS[i]
		var at: Array = wing_at(away)
		var way: Vector2 = at[1]
		# (a frame with z out of the wall)
		var out := Vector2(-way.y, way.x)
		var here := Kit.new(w, atan2(out.x, out.y * side), kit.frame * Vector3(at[0], 0.0, away * side))
		here.block(-0.36, 0.36, WINDOW_Y.x, WINDOW_Y.y, -0.06, 0.03, bronze)
		for x: float in [-0.47, 0.47]:
			here.block(x - 0.05, x + 0.05, WINDOW_Y.x - 0.05, WINDOW_Y.y + 0.12, -0.06, 0.09, trim)
		here.block(-0.56, 0.56, WINDOW_Y.y + 0.07, WINDOW_Y.y + 0.17, -0.06, 0.13, trim)
		for x: float in [-0.38, 0.0, 0.38]:
			here.block(x - 0.03, x + 0.03, WINDOW_Y.x - 0.03, WINDOW_Y.y + 0.03, -0.06, 0.07, frame)
			here.block(x + 0.03, x + 0.045, WINDOW_Y.x, WINDOW_Y.y, 0.03, 0.045, deep)
		var step := (WINDOW_Y.y - WINDOW_Y.x) / 6.0
		for k in 7:
			var y := WINDOW_Y.x + step * k
			here.block(-0.38, 0.38, y - 0.025, y + 0.025, -0.06, 0.06, frame)
			here.block(-0.36, 0.36, y - 0.045, y - 0.025, 0.03, 0.045, deep)
			for half: float in [-1.0, 1.0]:
				if k < 6 and (k * 5 + i * 3 + int(half)) % 4 == 0:
					here.block(minf(half * 0.05, half * 0.34), maxf(half * 0.05, half * 0.34), y + 0.04, y + step - 0.06, 0.03, 0.034, pale)
		here.block(-0.6, 0.6, WINDOW_Y.x - 0.14, WINDOW_Y.x - 0.04, -0.06, 0.16, trim)
		here.block(-0.55, 0.55, WINDOW_Y.x - 0.17, WINDOW_Y.x - 0.14, -0.06, 0.1, joint)
		_mark(here, [Vector3(-0.56, WINDOW_Y.y + 0.07, 0.1), Vector3(0.56, WINDOW_Y.y + 0.07, 0.1)], Vector3(0, -1.5, 0), 0.4, Kit.Stain.RUNS, 1.4)
	# The ledge.
	var foot := PackedVector2Array()
	for p in line:
		if p.y > 9.2:
			foot.append(p)
	var outer := Kit.aside(foot, -LEDGE_WIDE)
	var shape := PackedVector2Array()
	for p in foot:
		shape.append(Vector2(p.x + 0.1, p.y * side))
	for i in outer.size():
		shape.append(Vector2(outer[outer.size() - 1 - i].x, outer[outer.size() - 1 - i].y * side))
	kit.slab(shape, LAWN - 0.1, LEDGE - 0.1, white, w.material("stucco", Color("e9e6da")))
	var lip := PackedVector3Array()
	var under_lip := PackedVector3Array()
	var on_it := PackedVector3Array()
	var by_wall_line := PackedVector3Array()
	for i in outer.size():
		var p := outer[i]
		lip.append(Vector3(p.x, LEDGE, p.y * side))
		under_lip.append(Vector3(p.x - 0.01, LEDGE - 0.14, p.y * side))
		on_it.append(Vector3(p.x, LEDGE + 0.004, p.y * side))
		by_wall_line.append(Vector3(foot[i].x, LEDGE - 0.09, foot[i].y * side))
	kit.sweep(lip, 0.34, 0.14, trim)
	marks.append([lip, Vector3(0, -0.14, 0), 0.7, Kit.Stain.RUNS, 0.3])
	marks.append([under_lip, Vector3(0, LAWN - LEDGE + 0.14, 0), 0.95, Kit.Stain.RUNS, 1.5])
	marks.append([under_lip, Vector3(0, LAWN - LEDGE + 0.14, 0), 0.9, Kit.Stain.DAMP, 0.6])
	marks.append([on_it, by_wall_line, 0.6, Kit.Stain.BLOTCHES])
	# Stubs of pipe let the water off it.
	for i in range(3, outer.size() - 2, 6):
		var p := outer[i]
		var way := (outer[i + 1] - outer[i - 1]).normalized()
		var spout := Vector3(p.x, -0.12, p.y * side)
		kit.bar(spout, spout + Vector3(-absf(way.y), -0.02, absf(way.x) * side) * 0.2, 0.035, w.material("plain", Color("8f948f")))
	# The back, on the Formation Center.
	kit.block(BACK, BACK + 0.25, LAWN - 0.1, 11.75, side * 7.4, side * 19.7, white)
	kit.block(BACK + 0.2, BACK + 1.35, LAWN - 0.1, 11.55, side * 7.4, side * 7.5, white)
	if side > 0.0: # (a shallow bay behind the altar, with its own flat roof)
		kit.block(BACK + 1.2, BACK + 1.35, LAWN - 0.1, 11.55, -7.4, 7.4, white)
		kit.block(BACK - 0.05, BACK + 1.4, 11.5, 11.7, -7.5, 7.5, white)

## The gold cross on its white steel frame, lit after dark.
func _cross() -> void:
	var x: float = CROSS["x"]
	var gold: StandardMaterial3D = w.glow(Color("dda02f"), 0.06, 1.15)
	var frame: Material = w.material("plain", Color("eef0ee"))
	var levels: Array[float] = [CROSS["frame"] - 0.4, 12.75, 13.65, 14.55]
	var leg := func(y: float, i: int) -> Vector3:
		var half := 1.2 - 0.78 * (y - 11.9) / 2.65
		return Vector3(x + half * (1.0 if i % 4 in [1, 2] else -1.0), y, half * (1.0 if i % 4 >= 2 else -1.0))
	for i in 4:
		kit.bar(leg.call(levels[0], i), leg.call(levels[3], i), 0.075, frame)
		for j in 3:
			kit.bar(leg.call(levels[j], i), leg.call(levels[j + 1], i + 1), 0.045, frame)
			kit.bar(leg.call(levels[j], i + 1), leg.call(levels[j + 1], i), 0.045, frame)
			kit.bar(leg.call(levels[j + 1], i), leg.call(levels[j + 1], i + 1), 0.045, frame)
	# Each arm is widest at the crossing, a ridge down its faces.
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var middle := Vector3(x, CROSS["arms"], 0)
	for arm: Array in [[Vector3(x, CROSS["foot"], 0), 0.55, 0.3], [Vector3(x, CROSS["top"], 0), 0.55, 0.3],
			[Vector3(x, CROSS["arms"], -CROSS["span"]), 0.45, 0.3], [Vector3(x, CROSS["arms"], CROSS["span"]), 0.45, 0.3]]:
		var end: Vector3 = arm[0]
		var across := (end - middle).normalized().cross(Vector3.RIGHT)
		var ring := func(at: Vector3, wide: float) -> Array:
			return [at + Vector3.LEFT * 0.3, at + across * wide, at + Vector3.RIGHT * 0.3, at - across * wide]
		var a: Array = ring.call(middle, arm[1])
		var b: Array = ring.call(end, arm[2])
		for k in 4:
			var m := (k + 1) % 4
			kit.facet(tool, [a[k], a[m], b[m], b[k]], ((a[k] as Vector3) + a[m]) / 2.0 - middle)
		kit.facet(tool, b, end - middle)
	kit.mesh(w.commit(tool), Vector3.ZERO, gold).name = "ChapelCross"
	for side: float in [-1.0, 1.0]:
		kit.block(x - 0.7, x - 0.3, 13.7, 14.0, side * 1.25 - 0.2, side * 1.25 + 0.2, w.material("plain", Color("565b5d"))) # its floodlights

## After dark: the hall's light on the terrace, lamps under the fins and along the sides.
func _lamps() -> void:
	for z: float in [-7.6, 0.0, 7.6]:
		kit.omni(Vector3(-3.0, 4.7, z), 5.6 if z == 0.0 else 4.6, 11.0, Color("ffd596"))
	for side: float in [-1.0, 1.0]:
		for along: float in [4.5, 13.5]:
			var p := beside(along, 2.6, side)
			kit.omni(Vector3(p.x, 3.9, p.y), 1.7, 9.0, Color("ffcf90"))
	kit.omni(Vector3(CROSS["x"] - 2.4, 16.2, 0.0), 1.6, 7.0, Color("ffc56e"))

# --- The doors --------------------------------------------------------------------------------

## Every door: two leaves of glass on pivots, each named for aps.gd to swing: its closed turn and the way it opens
## are kept on it.
func _doors() -> void:
	kit.grouped(FRONT_LEAVES, func() -> void:
		for door: Array in FRONT_DOORS:
			var half: float = (door[1] - door[0]) / 2.0 - 0.012
			for way: float in [-1.0, 1.0]:
				var hinge := kit.frame * Vector3(GLASS_X, 0.0, door[0] if way < 0.0 else door[1])
				# (closed, a leaf runs along z towards the middle; it opens in, to the hall)
				_leaf(hinge, half, 2.84, PI / 2.0 * way, -way, door[0] if way < 0.0 else door[1] - half))
	kit.grouped(SIDE_LEAVES, func() -> void:
		for side: float in [-1.0, 1.0]:
			var here := _facing(side)
			var pair := func(k: int) -> void:
				var door := side_door(k)
				var half := (door.y - door.x) / 2.0 - 0.012
				for end: float in [-1.0, 1.0]:
					var hinge := here.frame * Vector3(side * (door.x if end < 0.0 else door.y), 0.0, -0.12)
					var along := here.frame.basis * Vector3(-end * side, 0, 0)
					_leaf(hinge, half, SIDE_DOOR_TOP - 0.02, atan2(-along.z, along.x), -end * side)
			for k in BAYS - 1:
				pair.call(k)
			kit.grouped(END_SOUTH if side > 0.0 else END_NORTH, pair.bind(BAYS - 1)))

## One leaf from its hinge along its own x: the frameless pane, steel shoes at its corners, a lock at its foot, a long pull
## either side of it. A front one carries its piece of the mirrored building (from `mirror_z` on).
func _leaf(hinge: Vector3, wide: float, tall: float, shut: float, opens: float, mirror_z := NAN) -> void:
	w._flush()
	var saved: Node3D = w.root
	var pivot := Node3D.new()
	pivot.name = "ChapelLeaf%d" % leaves
	leaves += 1
	pivot.position = hinge
	pivot.rotation.y = shut
	pivot.set_meta("shut", shut)
	pivot.set_meta("opens", opens)
	pivot.set_meta("wide", wide)
	saved.add_child(pivot)
	w.root = pivot
	var plain := Kit.new(w)
	plain.panes([[Vector3(0.01, 0.05, 0), Vector3(wide, 0.05, 0), Vector3(wide, tall, 0), Vector3(0.01, tall, 0)]], plain.clear_glass(Color("c9dcdc"), 0.2), plain.clear_glass(Color("f3f8f7"), 0.2), 40 + leaves)
	var rim: Material = w.material("plain", Color("dfe9e4"))
	for x: float in [0.012, wide - 0.008]: # the panes' green edges
		plain.block(x - 0.008, x + 0.008, 0.05, tall, -0.008, 0.008, rim)
	plain.block(0.0, 0.2, tall - 0.1, tall, -0.03, 0.03, bright)
	plain.block(0.0, 0.2, 0.02, 0.12, -0.03, 0.03, bright)
	plain.block(wide - 0.17, wide, 0.02, 0.12, -0.03, 0.03, bright)
	plain.block(wide - 0.1, wide - 0.07, 0.055, 0.085, -0.036, 0.036, w.material("plain", Color("4a4f52")))
	for z: float in [-0.07, 0.07]:
		plain.block(wide - 0.14, wide - 0.1, 0.5, 2.05, z - 0.018, z + 0.018, bright)
		for y: float in [0.68, 1.86]:
			plain.block(wide - 0.135, wide - 0.105, y - 0.015, y + 0.015, minf(z, 0.0), maxf(z, 0.0), steel)
	if not is_nan(mirror_z):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		var turned := shut > 0.0 # (its own z then points into the hall: the picture goes on its other face)
		_mirror(tool, Vector3(-wide if turned else 0.0, 0.05, 0.02), Vector3(0.0 if turned else wide, tall, 0.02), Vector2(mirror_z, mirror_z + wide))
		var picture := plain.mesh(w.commit(tool), Vector3.ZERO, mirrored, Basis(Vector3.UP, PI if turned else 0.0))
		picture.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w.by_day.append(picture)
	w._flush()
	w.root = saved
