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
var leaves := 0

func build(world: RefCounted) -> void:
	w = world
	kit = Kit.new(w, 0.0, Vector3(ORIGIN.x, FLOOR, ORIGIN.y))
	white = w.material("stucco", Color("ffffff"))
	trim = w.material("stucco", Color("fbf9f0"))
	under = w.material("stucco", Color("dfe0de"))
	steel = w.material("plain", Color("c3c8c9"))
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
			_lamps())
		kit.grouped(SIDES, func() -> void:
			for side: float in [-1.0, 1.0]:
				_side(side))
		kit.grouped(DOORS, _doors))

func _facing(side: float) -> Kit:
	return Kit.new(w, TILT if side > 0.0 else PI - TILT, kit.frame * Vector3(SIDE.x, 0.0, side * SIDE.y))

static func _at(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)

## The raised floor, the curved front steps, the low walls at their ends.
func _base() -> void:
	var tiles: Material = w.worn("travertine", Color("f3e2c6"))
	var face: Material = w.material("concrete", Color("d8d5cb"))
	kit.slab(floor_outline(), LAWN - 0.15, 0.0, tiles, face)
	var tread: Material = w.worn("washed", Color("e2bd92"))
	var nose: Material = w.material("washed", Color("cfa67a"))
	var riser: Material = w.material("washed", Color("7c6249"))
	for k in 7:
		var y := -RISE * k
		var edge := func(u: float) -> Vector2: return step_edge(k, u * 2.0 - 1.0)
		if k > 0:
			kit.surface(28, 1, func(u: float, v: float) -> Vector3:
				return _at(step_edge(k - 1, u * 2.0 - 1.0).lerp(edge.call(u), v) + Vector2(0.05 * (1.0 - v), 0), y), Vector3.UP, tread)
		# The tread's edge stands out a little over the darker riser.
		kit.surface(28, 1, func(u: float, v: float) -> Vector3: return _at(edge.call(u), y - 0.05 * v), Vector3.LEFT, nose)
		kit.surface(28, 1, func(u: float, v: float) -> Vector3: return _at((edge.call(u) as Vector2) + Vector2(0.03 * v, 0), y - 0.05), Vector3.DOWN, riser)
		kit.surface(28, 1, func(u: float, v: float) -> Vector3: return _at((edge.call(u) as Vector2) + Vector2(0.03, 0), lerpf(y - 0.05, y - RISE - 0.01, v)), Vector3.LEFT, riser)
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

## A pillar with mouldings, standing on y 0 in a frame: from x0 to x1 and z0 to z1 its shaft, up to `top`; a sunk
## panel up its two seen faces (z1, and x1 with `side_too`).
func _pillar(here: Kit, x0: float, x1: float, z0: float, z1: float, top: float, back := true) -> void:
	var behind := func(out: float) -> float: return z0 - out if back else z0
	for row: Array in [[0.0, 0.3, 0.1], [0.3, 0.37, 0.07], [0.37, 0.43, 0.035], [top - 0.34, top - 0.28, 0.035], [top - 0.2, top - 0.1, 0.06], [top - 0.1, top, 0.1]]:
		here.block(x0 - row[2], x1 + row[2], row[0], row[1], behind.call(row[2]), z1 + row[2], white if row[2] < 0.1 else trim)
	here.block(x0, x1, 0.43, top - 0.2, z0, z1, white)

## The corner pillars, the glass between white posts, the beam over it, and what carries on up behind the fins.
func _front() -> void:
	# (in a frame that faces west: x runs south, z out towards the parking)
	var here := Kit.new(w, -PI / 2.0, kit.frame.origin)
	for side: float in [-1.0, 1.0]:
		var a := minf(side * GLASS, side * FRONT)
		var b := maxf(side * GLASS, side * FRONT)
		_pillar(here, a + 0.08, b - 0.08, -1.17, 0.02, GLASS_TOP + 0.32)
		# Twin sunk panels up the shaft, as on the photos: raised fillets round them.
		for x: float in [a + 0.2, (a + b) / 2.0 - 0.02, b - 0.24]:
			here.block(x, x + 0.04, 0.62, GLASS_TOP - 0.14, 0.02, 0.045, trim)
		for y: float in [0.6, GLASS_TOP - 0.14]:
			here.block(a + 0.2, b - 0.2, y, y + 0.04, 0.02, 0.045, trim)
		here.block(a + 0.08, b - 0.08, GLASS_TOP + 0.32, BEAM_TOP - 0.28, -1.17, 0.02, white)
		here.block(a - 0.05, b + 0.05, BEAM_TOP - 0.28, BEAM_TOP - 0.16, -1.29, 0.1, white)
		here.block(a - 0.14, b + 0.14, BEAM_TOP - 0.16, BEAM_TOP, -1.38, 0.2, trim)
		# The piers that carry on through the fins to the roof.
		here.block(a + 0.12, b - 0.12, BEAM_TOP, 9.6, -1.1, -0.02, white)
	here.block(-GLASS, GLASS, GLASS_TOP, BEAM_TOP - 0.16, -0.7, -0.1, white)
	for row: Array in [[GLASS_TOP - 0.02, GLASS_TOP + 0.14, 0.06], [GLASS_TOP + 0.14, GLASS_TOP + 0.24, 0.02], [BEAM_TOP - 0.3, BEAM_TOP - 0.16, 0.0], [BEAM_TOP - 0.16, BEAM_TOP, 0.1]]:
		here.block(-GLASS, GLASS, row[0], row[1], -0.7, row[2] - 0.02, trim)
	here.block(-GLASS - 0.12, GLASS + 0.12, BEAM_TOP, 9.6, -0.6, -0.22, white)
	# The brass plaque on the south pillar.
	here.block(11.3, 11.62, 1.35, 1.8, 0.045, 0.07, w.material("plain", Color("a9803c")))
	here.block(11.35, 11.57, 1.42, 1.73, 0.07, 0.076, w.material("plain", Color("5e4522")))
	# Glass: white posts, joints between frameless panes, over the doors a pane of its own.
	var joint: Material = w.material("plain", Color("dfe9e4"))
	for z: float in POSTS:
		for side: float in [-1.0, 1.0]:
			kit.block(0.2, 0.5, 0.0, GLASS_TOP, side * z - 0.15, side * z + 0.15, trim)
			kit.block(0.16, 0.54, 0.0, 0.1, side * z - 0.19, side * z + 0.19, white)
	var panes := []
	var runs := [[-GLASS, -7.4, 3], [-4.95, -1.2, 3], [1.2, 4.95, 3], [7.4, GLASS, 3]]
	for run: Array in runs:
		var step: float = (run[1] - run[0]) / run[2]
		for k: int in run[2]:
			var a: float = run[0] + step * k
			panes.append([Vector3(GLASS_X, 0.02, a), Vector3(GLASS_X, 0.02, a + step), Vector3(GLASS_X, GLASS_TOP, a + step), Vector3(GLASS_X, GLASS_TOP, a)])
			if k > 0:
				kit.block(GLASS_X - 0.02, GLASS_X + 0.02, 0.0, GLASS_TOP, a - 0.012, a + 0.012, joint)
	for door: Array in FRONT_DOORS:
		panes.append([Vector3(GLASS_X, 2.94, door[0]), Vector3(GLASS_X, 2.94, door[1]), Vector3(GLASS_X, GLASS_TOP, door[1]), Vector3(GLASS_X, GLASS_TOP, door[0])])
		kit.block(GLASS_X - 0.05, GLASS_X + 0.05, 2.86, 2.94, door[0], door[1], steel)
	kit.panes(panes, kit.clear_glass(), kit.clear_glass(Color("f3f8f7"), 0.2), 11)
	kit.block(GLASS_X - 0.03, GLASS_X + 0.03, -0.01, 0.03, -GLASS, GLASS, steel)

## The three fins under the roof's front: thin blades, each lower one reaching further out, lit from below at night.
func _fins() -> void:
	var glowing: Material = _warm_under()
	for fin: Array in FINS:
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
	# Under the lowest: steel struts from the wall, and a row of small lamps.
	var dark: Material = w.material("plain", Color("4a4f52"))
	for z: float in [-9.2, -6.2, -3.2, 3.2, 6.2, 9.2]:
		var tip := Vector3(-4.0 + absf(z) * 0.12, 6.0, z)
		kit.bar(Vector3(0.2, 5.15, z), tip, 0.03, steel)
		kit.bar(Vector3(0.2, 6.35, z), tip, 0.024, steel)
	var lens: Material = w.glow(Color("fff0cf"), 0.1, 3.0)
	for k in 10:
		var z := (k - 4.5) * 2.05
		var x := -4.3 + 0.022 * z * z
		kit.cylinder(0.07, 0.16, Vector3(x, 5.82, z), dark, 8)
		kit.cylinder(0.055, 0.02, Vector3(x, 5.735, z), lens, 8)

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

## The roof: a white shell with rain's grey on it, its edge a thick white line, a slightly domed soffit.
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
	for side: float in [-1.0, 1.0]:
		kit.surface(n, 1, func(u: float, v: float) -> Vector3:
			var i := roundi(u * n)
			return Vector3(edge[i].x, rims[i] - ROOF_THICK * v, edge[i].y * side), Vector3(-0.1, 0, side), trim)
	# The straight end at the back, on the Formation Center's wall.
	kit.surface(1, 24, func(u: float, v: float) -> Vector3:
		var c := v * 2.0 - 1.0
		return Vector3(BACK, lerpf(shell.call(n, c), rims[n] - ROOF_THICK, u), edge[n].y * c), Vector3.RIGHT, trim)

## A side wall's storey of glass: four bays between double pillars, a beam over them.
func _side(side: float) -> void:
	var here := _facing(side)
	var joint: Material = w.material("plain", Color("dfe9e4"))
	var length := BAY * BAYS
	var span := func(a: float, b: float, y0: float, y1: float, z0: float, z1: float, made: Material) -> void:
		here.block(side * a, side * b, y0, y1, z0, z1, made)
	var panes := []
	for k in BAYS:
		var a := k * BAY + (0.62 if k else 0.75)
		var b := (k + 1) * BAY - 0.62
		var c := (k + 1) * BAY
		var door := side_door(k)
		# The bay's glass: a pane either side of the doors, one over them.
		for part: Array in [[a, door.x, 0.02, GLASS_TOP], [door.y, b, 0.02, GLASS_TOP], [door.x, door.y, SIDE_DOOR_TOP + 0.08, GLASS_TOP]]:
			panes.append([Vector3(side * part[0], part[2], -0.12), Vector3(side * part[1], part[2], -0.12), Vector3(side * part[1], part[3], -0.12), Vector3(side * part[0], part[3], -0.12)])
		for x: float in [door.x, door.y]:
			span.call(x - 0.03, x + 0.03, 0.0, GLASS_TOP, -0.17, -0.07, joint)
		span.call(door.x, door.y, SIDE_DOOR_TOP, SIDE_DOOR_TOP + 0.08, -0.17, -0.07, steel)
		span.call(a, b, -0.01, 0.03, -0.15, -0.09, steel)
		# The pillars between two bays, in pairs.
		for by: float in [-0.31, 0.31]:
			if k == BAYS - 1 and by > 0.0:
				continue
			_pillar(here, side * (c + by) - 0.2, side * (c + by) + 0.2, -0.3, 0.26, GLASS_TOP - 0.02)
			span.call(c + by - 0.24, c + by + 0.24, GLASS_TOP + 0.2, BEAM_TOP - 0.2, -0.2, 0.3, white)
			span.call(c + by - 0.3, c + by + 0.3, BEAM_TOP - 0.34, BEAM_TOP - 0.2, -0.2, 0.36, trim)
	here.panes(panes, here.clear_glass(), here.clear_glass(Color("f3f8f7"), 0.2), 21 + int(side))
	span.call(0.6, length + 0.1, GLASS_TOP - 0.02, BEAM_TOP - 0.2, -0.3, 0.14, white)
	span.call(0.6, length + 0.1, GLASS_TOP - 0.02, GLASS_TOP + 0.1, -0.3, 0.24, trim)
	span.call(0.6, length + 0.1, GLASS_TOP + 0.1, GLASS_TOP + 0.2, -0.3, 0.19, trim)
	span.call(0.6, length + 0.1, BEAM_TOP - 0.2, BEAM_TOP - 0.08, -0.3, 0.28, trim)
	span.call(0.6, length + 0.1, BEAM_TOP - 0.08, BEAM_TOP, -0.3, 0.38, trim)

## The white wall over a side's beam, a bay at a time, a gold panel in a pointed arch in each.
func _upper_side(side: float) -> void:
	var here := _facing(side)
	var gold: Material = w.material("stucco", Color("f0bc55"))
	var gilt: Material = w.material("plain", Color("e9e2cf"))
	var tops := [9.45, 9.4, 9.6, 10.0, 10.8]
	for k in BAYS:
		var a := k * BAY if k else 0.6
		var b := (k + 1) * BAY + (0.1 if k == BAYS - 1 else 0.0)
		var middle := (k + 0.5) * BAY + (0.0 if k else 0.1)
		var arch := Kit.gothic(ARCH.x, ARCH.y, BEAM_TOP + 0.1, middle)
		var shape := PackedVector2Array([Vector2(a, BEAM_TOP), Vector2(middle - ARCH.x, BEAM_TOP)])
		shape.append_array(arch)
		shape.append_array([Vector2(middle + ARCH.x, BEAM_TOP), Vector2(b, BEAM_TOP), Vector2(b, tops[k + 1]), Vector2(a, tops[k])])
		here.prism(_mirrored(shape, side), 0.3, Vector3(0, 0, -0.15), white)
		# Its moulded frame, proud of the wall.
		var ring := Kit.gothic(ARCH.x + 0.2, ARCH.y + 0.27, BEAM_TOP, middle)
		var inner := arch.duplicate()
		inner.reverse()
		ring.append_array(inner)
		here.prism(_mirrored(ring, side), 0.09, Vector3(0, 0, 0.045), trim)
		# The panel, set back: weathered gold, two pale mullions curving up to the opposite side of the arch.
		var panel := PackedVector2Array([Vector2(middle - ARCH.x, BEAM_TOP - 0.02), Vector2(middle + ARCH.x, BEAM_TOP - 0.02)])
		var over := arch.duplicate()
		over.reverse()
		panel.append_array(over)
		here.prism(_mirrored(panel, side), 0.06, Vector3(0, 0, -0.24), gold)
		var radius := (ARCH.x * ARCH.x + ARCH.y * ARCH.y) / (2.0 * ARCH.x)
		for way: float in [-1.0, 1.0]:
			for off: float in [0.0, 0.16]:
				var line := PackedVector3Array()
				for q in 13:
					var t := q / 12.0 * 0.92
					var p := Vector2(middle + way * (radius - radius * cos(t) + off - 0.08), BEAM_TOP + 0.02 + radius * sin(t))
					if absf(p.x - middle) < ARCH.x - 0.3 and _under_arch(p - Vector2(middle, BEAM_TOP + 0.1)):
						line.append(Vector3(side * p.x, p.y, -0.185))
				if line.size() > 1:
					_ribbon(here, line, 0.055, gilt)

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

## The boxes for the air conditioners' outdoor units: white walls, a sloping lid of glass in a white frame, the
## units inside with their fans to a slatted opening low in the outer wall. The stairs between the boxes.
func _boxes(side: float) -> void:
	var here := _facing(side)
	var wall: Material = w.material("stucco", Color("f7f5ec"))
	var dark: Material = w.material("plain", Color("24282a"))
	var grey: Material = w.material("plain", Color("dfe3e1"))
	var fan: Material = w.material("plain", Color("33393c"))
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
		# The units, side by side, their fans outwards.
		var count := 2 if n else 3
		for q in count:
			var middle: Vector3 = spot.call((q + 0.5) / count, 0.6)
			here.block(middle.x - 0.42, middle.x + 0.42, LAWN + 0.05, LAWN + 1.22, middle.z - 0.18, middle.z + 0.18, grey)
			here.cylinder(0.3, 0.03, Vector3(middle.x - 0.08, LAWN + 0.66, middle.z + 0.19), fan, 14, -1.0, Basis(Vector3.RIGHT, PI / 2.0))
			here.cylinder(0.07, 0.03, Vector3(middle.x - 0.08, LAWN + 0.66, middle.z + 0.205), grey, 8, -1.0, Basis(Vector3.RIGHT, PI / 2.0))
		# The slatted opening.
		var a: Vector3 = spot.call(0.17, 1.0)
		var b: Vector3 = spot.call(0.83, 1.0)
		here.block(a.x, b.x, LAWN + 0.16, -0.3, BOX_OUT + 0.08, BOX_OUT + 0.1, dark)
		var y := LAWN + 0.24
		while y < -0.34:
			here.block(a.x, b.x, y, y + 0.045, BOX_OUT + 0.09, BOX_OUT + 0.13, wall)
			y += 0.13
		for x: float in [a.x, b.x]:
			here.block(x - 0.04, x + 0.04, LAWN + 0.12, -0.26, BOX_OUT + 0.08, BOX_OUT + 0.14, trim)
	here.panes(lids, here.clear_glass(Color("a9c4cc"), 0.34), here.clear_glass(Color("f3f8f7"), 0.3), 31 + int(side))
	# The stairs down to the lawn: seven risers, each tread's edge over a darker one, as at the front.
	var tread: Material = w.worn("washed", Color("e2bd92"))
	var riser: Material = w.material("washed", Color("7c6249"))
	for stair: Array in STAIRS:
		var a: float = stair[0] + 0.1
		var b: float = stair[1] - 0.1
		here.block(side * a, side * b, -0.05, 0.004, TERRACE - 0.3, TERRACE + 0.03, tread)
		here.block(side * a, side * b, LAWN - 0.1, -0.05, TERRACE - 0.3, TERRACE, riser)
		for k in range(1, 7):
			var y := -STAIR_RISE * k
			var z := TERRACE + STAIR_GOING * k
			here.block(side * a, side * b, y - 0.05, y, z - STAIR_GOING - 0.02, z + 0.03, tread)
			here.block(side * a, side * b, LAWN - 0.1, y - 0.05, z - STAIR_GOING - 0.02, z, riser)

## A wing: the curved white wall, its narrow bronze windows, the ledge round its foot, the wall across the back.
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
	# The windows: bronze strips from low over the ledge to under the roof, in a thin sunk frame.
	var bronze: Material = w.material("plain", Color("7a5a2d"))
	var frame: Material = w.material("plain", Color("a27a3e"))
	for away: float in WINDOWS:
		var at: Array = wing_at(away)
		var way: Vector2 = at[1]
		# (a frame with z out of the wall)
		var out := Vector2(-way.y, way.x)
		var here := Kit.new(w, atan2(out.x, out.y * side), kit.frame * Vector3(at[0], 0.0, away * side))
		here.block(-0.36, 0.36, WINDOW_Y.x, WINDOW_Y.y, -0.06, 0.03, bronze)
		for x: float in [-0.38, 0.0, 0.38]:
			here.block(x - 0.035, x + 0.035, WINDOW_Y.x - 0.03, WINDOW_Y.y + 0.03, -0.06, 0.07, frame)
		var y := WINDOW_Y.x
		while y <= WINDOW_Y.y + 0.01:
			here.block(-0.38, 0.38, y - 0.03, y + 0.03, -0.06, 0.06, frame)
			y += (WINDOW_Y.y - WINDOW_Y.x) / 5.0
		here.block(-0.5, 0.5, WINDOW_Y.x - 0.12, WINDOW_Y.x - 0.03, -0.06, 0.12, trim)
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
	kit.slab(shape, LAWN - 0.1, LEDGE - 0.1, white, w.material("concrete", Color("d5d2c4")))
	var lip := PackedVector3Array()
	for p in outer:
		lip.append(Vector3(p.x, LEDGE, p.y * side))
	kit.sweep(lip, 0.34, 0.14, trim)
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
	for z: float in [-8.0, 0.0, 8.0]:
		kit.omni(Vector3(-3.4, 4.6, z), 2.6, 10.0, Color("ffcf90"))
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
				_leaf(hinge, half, 2.84, PI / 2.0 * way, -way))
	kit.grouped(SIDE_LEAVES, func() -> void:
		for side: float in [-1.0, 1.0]:
			var here := _facing(side)
			for k in BAYS:
				var door := side_door(k)
				var half := (door.y - door.x) / 2.0 - 0.012
				for end: float in [-1.0, 1.0]:
					var hinge := here.frame * Vector3(side * (door.x if end < 0.0 else door.y), 0.0, -0.12)
					var along := here.frame.basis * Vector3(-end * side, 0, 0)
					_leaf(hinge, half, SIDE_DOOR_TOP - 0.02, atan2(-along.z, along.x), -end * side))

## One leaf from its hinge along its own x: the pane, steel at its foot and head, a long pull either side of it.
func _leaf(hinge: Vector3, wide: float, tall: float, shut: float, opens: float) -> void:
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
	plain.block(0.0, wide, 0.03, 0.1, -0.022, 0.022, steel)
	plain.block(0.0, wide, tall - 0.06, tall, -0.022, 0.022, steel)
	for z: float in [-0.07, 0.07]:
		plain.block(wide - 0.14, wide - 0.1, 0.55, 1.95, z - 0.018, z + 0.018, w.material("plain", Color("e3e6e6")))
		for y: float in [0.7, 1.8]:
			plain.block(wide - 0.135, wide - 0.105, y - 0.015, y + 0.015, minf(z, 0.0), maxf(z, 0.0), steel)
	w._flush()
	w.root = saved
