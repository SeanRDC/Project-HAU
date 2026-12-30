extends RefCounted
## The Immaculate Heart Gymnasium from outside, at its real size, on its plot in the
## team's plan (campus_plan.gd, "gym"): the surveyed OpenStreetMap outline, 41 x 69.5 m.
## Heights are estimated from the photos in assets/images/buildings/ih_gym immaculate
## heart/ and confirmed by Sean (about 12 m to the top of the fascia, 16.6 m to the ridge).
##
## The front is the long west side, on the parking apron: two storeys of cream
## wall with piers between twelve bays, a slatted band under a row of white
## awning-window grids, and a deep eave whose fascia carries HOLY ANGEL
## UNIVERSITY. The left entrance goes up steps under a grey box canopy past the
## grey stone-tile wall and three white fins; the right one is an open doorway
## under the seal and HOLY ANGEL UNIVERSITY GYM; between them a flat porch on steel
## posts runs along the wall, green tents before it. The north gable faces the
## covered court: grey metal panels round its edge, white panels, three tall louvred
## windows, a wide grey box canopy over the side entrance and its concrete ramp, a
## maroon band and charcoal stone walls. The back faces the alley by the annex: doors up
## small stoops, roll-up grilles, hose boxes, a blue-grey band and its own windows.
## The low gable roof is covered in solar panels, as on the satellite view.
##
## Built in its own frame under a turned pivot, like the canteen: local x runs
## along the front (world z = local x + SHIFT), local +z points out of the front
## (world -x), so window and sign helpers that face +z face the road. The east road
## (roads.gd) runs past the front, across a concrete apron with parking.
##
## The two front doorways and the side entrance are open: the inside is built by
## gym_interior.gd. The roof and the north wall are in their own groups so the
## camera can cut them away (they still cast their shadows) while the student is in.

const Interior := preload("res://areas/gym_interior.gd")
const Kit := preload("res://campus_kit.gd")

## World x of the front wall; local z = FRONT_X - world x.
const FRONT_X := 58.0
## World z of local x 0: the gym's north gable (local 71) lands on the plan's z 66.8.
const SHIFT := -4.2
## The gable ends, local x (world z = local x + SHIFT).
const NORTH := 71.0
const SOUTH := 140.5
const DEPTH := 41.0
## Local z of the ridge, halfway across.
const MIDDLE := -20.5
const BAYS := 12
## Heights in metres (approximate, from the photos).
const WALL_TOP := 10.4 # the soffit under the eave
const EAVE := 12.0 # top of the fascia, where the roof starts
const RIDGE := 16.6
const OVERHANG := 2.6
const GABLE_BASE := 12.3 # where each gable's triangle starts, under the roof
const GABLE_PEAK := 16.4
## Doors along the front (local x), and the raised walk in front of it.
const LEFT_DOOR := 79.7
const RIGHT_DOOR := 120.2
const STRIP := 4.0
const STRIP_END := 124.2
## The side entrance in the north gable (local z of its middle).
const SIDE_DOOR := -20.5
## The lane between the Covered Court and the north gable rises east past the side
## entrance (Sean's photos "Elevated road beside IH gym" and "Another angle for the elevated
## road"): flat at the apron's height to world x LANE_RISE.x, up a slope to LANE_RISE.y, then
## flat at LANE_TOP to the back; a low retaining wall shows along its court side. The
## railed ramp along the court stays as it was (areas/court.gd).
const APRON_Y := -0.185
const LANE_Z := 60.2
const LANE_RISE := Vector2(86.0, 97.0)
const LANE_TOP := 0.55
const LANE_END := 101.0
## The porch along the front (local x), how far out it reaches, and its posts' line.
const PORCH := Vector2(83.0, 118.0)
const PORCH_OUT := 1.95
const PORCH_POST := 1.72
## The tents and trees on the walk (local x, z).
const TENTS: Array[Vector2] = [Vector2(95.4, 2.9), Vector2(99.4, 2.9), Vector2(103.4, 2.9)]
const TREES: Array[Vector2] = [Vector2(90.4, 3.1), Vector2(107.4, 3.1)]
const PLANTERS: Array[Vector2] = [Vector2(92.4, 3.3), Vector2(105.6, 3.35), Vector2(88.2, 3.35)]
const TYRES := [[109.6, 2.7, 4], [110.85, 3.1, 3], [109.0, 3.5, 1]]
const BENCH := Vector2(74.2, 3.1)
const CREAM := Color("fff4dc")
const PANEL := Color("b4babf") # the grey metal panels
const MAROON := Color("7b464c")
const SPANDREL := Color("78838f")

var w # the World being built (world.gd)
var _lamp_glow: StandardMaterial3D
## The pivot's group nodes by name (see Interior.group_names()).
var groups := {}

static func bay() -> float:
	return (SOUTH - NORTH) / BAYS

static func gym_local(x: float, z: float) -> Vector2:
	return Vector2(z - SHIFT, FRONT_X - x)

## The open concrete round the gym, in world x/z: the apron between the east road
## and the front (up to the annex), and the lane between the Covered Court and the
## north gable, to the side entrance.
static func on_apron(x: float, z: float) -> bool:
	var p := gym_local(x, z)
	if x >= 44.0 and x <= FRONT_X and z >= 38.0 and p.x <= STRIP_END:
		return true
	return x >= 44.0 and x <= LANE_END and z >= LANE_Z and p.x <= NORTH

## The lane's height at world x: the apron's, then up the slope east of the side entrance.
static func lane_y(x: float) -> float:
	return lerpf(APRON_Y, LANE_TOP, smoothstep(LANE_RISE.x, LANE_RISE.y, x))

## Steps up to the two front doors: [local x, half width, risers].
static func _doors() -> Array:
	return [[LEFT_DOOR, 1.8, 4], [RIGHT_DOOR, 1.5, 3]]

## Things standing on the walk in front and in the alley: [local x, local z, radius].
static var _blocking := []
static func _blockers() -> Array:
	if not _blocking.is_empty():
		return _blocking
	var list := _blocking
	for tent in TENTS:
		list.append([tent.x, tent.y, 0.85])
		for dx in [-1.4, 1.4]:
			for dz in [-0.95, 0.95]:
				list.append([tent.x + dx, tent.y + dz, 0.12])
	for post in porch_posts():
		list.append([post, PORCH_POST, 0.12])
	for tree in TREES:
		list.append([tree.x, tree.y, 0.3])
	for planter in PLANTERS:
		list.append([planter.x, planter.y, 0.5])
	for stack in TYRES:
		list.append([stack[0], stack[1], 0.6])
	for dx in [-0.7, 0.0, 0.7]:
		list.append([BENCH.x + dx, BENCH.y, 0.35])
	return list

## The porch's posts (local x), about 2.9 m apart.
static func porch_posts() -> Array:
	var list := []
	for k in 13:
		list.append(lerpf(PORCH.x + 0.12, PORCH.y - 0.12, k / 12.0))
	return list

## The back's open doorways (bays 1 and 8, opposite the front's two): exits from the
## stairs down from the east stand, like the front entrances.
const BACK_DOORWAY_BAYS := [1, 8]
## Every doorway through the front and the back wall: [local x, width, top].
const OPENINGS := [[LEFT_DOOR, 2.3, 3.75], [RIGHT_DOOR, 1.7, 3.2]]

## Back doors with a stoop in the alley (local x), one to a bay except the roll-up
## grilles and the open doorways.
static var _back_doors := []
static func back_doors() -> Array:
	if not _back_doors.is_empty():
		return _back_doors
	var list := _back_doors
	for i in BAYS:
		if i != 2 and i != 7 and not BACK_DOORWAY_BAYS.has(i):
			list.append(NORTH + (i + 0.5) * bay() - 1.2)
	return list

## Inside the gym's walls (the doorways and the side entrance's reveals included).
static func inside(x: float, z: float) -> bool:
	var p := gym_local(x, z)
	return p.x > NORTH and p.x < SOUTH and p.y < 0.0 and p.y > -DEPTH

static func blocked(x: float, z: float, level := NAN) -> bool:
	var p := gym_local(x, z)
	if inside(x, z):
		return Interior.blocked(p.x, p.y, level)
	for item in _blockers():
		if p.distance_to(Vector2(item[0], item[1])) < item[2]:
			return true
	if p.y < -DEPTH and p.y > -DEPTH - 1.6:
		for door in back_doors():
			if absf(p.x - door) < 0.95:
				return true
	return false

## The gym's own raised ground (walk, steps, the slab under the side canopy, and
## every floor inside on the storey nearest level), or NAN.
static func floor_height(x: float, z: float, level := NAN) -> float:
	var p := gym_local(x, z)
	if inside(x, z):
		return Interior.floor_at(p.x, p.y, level)
	for door in _doors():
		var reach: float = 0.5 + (door[2] - 1) * 0.4
		if absf(p.x - door[0]) < door[1] and p.y >= 0.0 and p.y < reach:
			var step := 0 if p.y < 0.5 else 1 + int((p.y - 0.5) / 0.4)
			return 0.15 + 0.15 * (door[2] - step)
	if p.x >= NORTH and p.x <= STRIP_END and p.y >= 0.0 and p.y <= STRIP:
		return 0.15
	if p.x >= Interior.RAMP_FOOT and p.x < NORTH and absf(p.y - SIDE_DOOR) < Interior.RAMP_FLARE:
		return Interior.ramp_y(p.x, p.y)
	if on_apron(x, z):
		return lane_y(x) if z >= LANE_Z else APRON_Y
	return NAN

# --- Building -------------------------------------------------------------------

## A kit frame for each face, x along the wall and z out of it: the front's x is local x, the north
## gable's local z, the south one's minus local z, the back's minus local x.
var front
var north
var south
var back

func build(world) -> void:
	w = world
	w._flush()
	var pivot := Node3D.new()
	pivot.name = "IHGym"
	pivot.transform = Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(FRONT_X, 0, SHIFT))
	w.root.add_child(pivot)
	var saved: Node3D = w.root
	w.root = pivot
	for group in Interior.group_names():
		var node := Node3D.new()
		node.name = group
		pivot.add_child(node)
		groups[group] = node
	front = Kit.new(w)
	north = Kit.new(w, -PI / 2.0, Vector3(NORTH, 0, 0))
	south = Kit.new(w, PI / 2.0, Vector3(SOUTH, 0, 0))
	back = Kit.new(w, PI, Vector3(0, 0, -DEPTH))
	_shell()
	_into("FrontWall", _front_group)
	_into("BackWall", _back_group)
	_into("NorthWall", _north_group)
	_into("Roof", _roof_group)
	# What only shows from outside (the camera inside leaves it out, see Interior.INSIDE_LAYER).
	front.grouped(Interior.OUTDOORS + "Grounds", func() -> void:
		_door_steps()
		_walk()
		_porch()
		_props()
		_gable(south, 1.0, false)
		_ramp(Interior.RAMP_FOOT, NORTH, Interior.RAMP_FLARE))
	_into("Interior", func() -> void: _ramp(NORTH, Interior.VESTIBULE_END, 2.9))
	Interior.new().build(w, groups)
	w._flush()
	w.root = saved
	_apron()
	w._flush()

## The apron and the lane (world coordinates), poured in bays that have cracked: the lane flat to
## the foot of its rise, then in short tilted strips up the slope and flat along the top, with
## the retaining wall's face along its court side.
func _apron() -> void:
	var kit = Kit.new(w)
	var slab: Material = w.worn("broomed", Color("d3d2ca"))
	var gable_z := NORTH + SHIFT
	var dark: Material = w.material("plain", Color("6f6b62"))
	for area in [Rect2(44.0, 38.0, FRONT_X - 44.0, STRIP_END + SHIFT - 38.0), Rect2(FRONT_X, LANE_Z, LANE_RISE.x - FRONT_X, gable_z - LANE_Z)]:
		var r: Rect2 = area
		w.box(Vector3(r.size.x, 0.02, r.size.y), Vector3(r.get_center().x, APRON_Y - 0.01, r.get_center().y), slab)
	var y := APRON_Y + 0.002
	for z in range(42, 120, 6):
		kit.strip(PackedVector2Array([Vector2(44.0, z), Vector2(54.0 if z > 66 else 58.0, z)]), 0.03, y, dark)
	for x in range(48, 84, 6):
		var from := 38.0 if x < 54 else LANE_Z
		kit.strip(PackedVector2Array([Vector2(x, from), Vector2(x, 120.0 if x < 54 else gable_z)]), 0.03, y, dark)
	kit.long_crack(Vector2(46.4, 68.0), Vector2(47.2, 116.0), 0.7, 9301, APRON_Y)
	kit.long_crack(Vector2(52.6, 44.0), Vector2(51.4, 88.0), 0.6, 9302, APRON_Y)
	kit.long_crack(Vector2(59.0, 62.6), Vector2(85.0, 62.0), 0.5, 9303, APRON_Y)
	for k in 9:
		kit.crack(Vector2(46.0 + (k * 37) % 8, 70.0 + k * 5.3), k * 1.1, 6, 9310 + k, APRON_Y, Rect2(44.4, 40.0, 9.2, 80.0))
	var wide := gable_z - LANE_Z
	var mid := (LANE_Z + gable_z) / 2.0
	var wall: Material = w.material("concrete", Color("b9b8b0"))
	var step := 0.5
	var x := LANE_RISE.x
	while x < LANE_RISE.y - 0.01:
		var a := lane_y(x)
		var b := lane_y(x + step)
		var tilt := atan2(b - a, step)
		# Turned a quarter so the strip's length runs along x, then tilted up the slope.
		w.box(Vector3(wide, 0.2, step / cos(tilt) + 0.02), Vector3(x + step / 2.0, (a + b) / 2.0 - 0.1, mid), slab, PI / 2.0, -tilt)
		w.box(Vector3(step + 0.01, (a + b) / 2.0 - APRON_Y + 0.1, 0.2), Vector3(x + step / 2.0, (APRON_Y + (a + b) / 2.0) / 2.0 - 0.05, LANE_Z + 0.1), wall)
		x += step
	var flat := LANE_END - LANE_RISE.y
	w.box(Vector3(flat, LANE_TOP - APRON_Y + 0.2, wide), Vector3(LANE_RISE.y + flat / 2.0, (LANE_TOP + APRON_Y) / 2.0 - 0.1, mid), slab)
	# Weeds in the joint along the gable's foot, as in the photo of the lane.
	var weeds: Array[Vector3] = []
	var random := RandomNumberGenerator.new()
	random.seed = 9320
	for k in 40:
		var at := random.randf_range(FRONT_X + 1.0, LANE_RISE.x)
		if absf(at - (FRONT_X - SIDE_DOOR)) > Interior.RAMP_FLARE + 0.3:
			weeds.append(Vector3(at, APRON_Y, gable_z - random.randf_range(0.42, 0.6)))
	kit.tufts(weeds, 9321, 0, Vector2(0.25, 0.5))

func _cream() -> Material:
	return w.material("stucco", CREAM)

func _white() -> Material:
	return w.material("plain", Color("f1efe7"))

func _panel() -> Material:
	return w.material("cladding", PANEL)

func _stone() -> Material:
	return w.material("ashlar")

func _coping() -> Material:
	return w.material("plain", Color("2f2d2e"))

## The front wall above its stub and everything on the front (cut away when the camera
## inside looks east, from the front). What hangs on its outside never shows from inside.
func _front_group() -> void:
	_wall_band(-0.2, Interior.STUB, WALL_TOP, true)
	front.grouped(Interior.OUTDOORS + "Front", _front)

## The back wall above its stub and everything on the back (cut away when the camera
## inside looks west, from the back).
func _back_group() -> void:
	_wall_band(-DEPTH + 0.2, Interior.STUB, WALL_TOP, true)
	back.grouped(Interior.OUTDOORS + "Back", _back)

## The north gable above its stub, its panels and the side entrance's canopy.
func _north_group() -> void:
	_north_wall()
	north.grouped(Interior.OUTDOORS + "North", func() -> void:
		_gable(north, -1.0, true)
		_side_entrance())

## The eaves (with the fascia's lettering) and the roof with its solar panels.
func _roof_group() -> void:
	_eave(front)
	_eave(back)
	_fascia_name()
	_roof()

## Builds into one of the pivot's groups (flushing the boxes so far where they belong).
func _into(group: String, build_group: Callable) -> void:
	w._flush()
	var saved: Node3D = w.root
	w.root = groups[group]
	build_group.call()
	w._flush()
	w.root = saved

## The walls that always stand: the south gable up under the roof, and the stubs of
## the front, back and north walls that stay when the camera cuts the rest away.
## Front and back are open at their two doorways: a sill up to the hall floor.
func _shell() -> void:
	for face in [-0.2, -DEPTH + 0.2]:
		_wall_band(face, 0.0, Interior.STUB, false)
		for door in OPENINGS:
			w.box(Vector3(door[1], 0.75, 0.4), Vector3(door[0], 0.375, face), w.worn("broomed", Color("d6d4cb")))
	var gable: Material = w.material("stucco", Color("f7f6f1"))
	w.box(Vector3(0.4, GABLE_BASE, DEPTH), Vector3(SOUTH - 0.2, GABLE_BASE / 2.0, MIDDLE), gable)
	_triangle(SOUTH - 0.4, SOUTH, gable)
	for piece in _north_pieces():
		w.box(Vector3(0.4, Interior.STUB, piece[1] - piece[0]), Vector3(NORTH + 0.2, Interior.STUB / 2.0, (piece[0] + piece[1]) / 2.0), gable)

## A long wall (front or back, centred on local z face) from y0 to y1, open at the
## doorways; with lintels it closes over each doorway above its top.
func _wall_band(face: float, y0: float, y1: float, lintels: bool) -> void:
	var cream := _cream()
	var from := NORTH
	for door in OPENINGS:
		var left: float = door[0] - door[1] / 2.0
		w.box(Vector3(left - from, y1 - y0, 0.4), Vector3((from + left) / 2.0, (y0 + y1) / 2.0, face), cream)
		var top: float = maxf(door[2], y0)
		if lintels and top < y1:
			w.box(Vector3(door[1], y1 - top, 0.4), Vector3(door[0], (top + y1) / 2.0, face), cream)
		from = door[0] + door[1] / 2.0
	w.box(Vector3(SOUTH - from, y1 - y0, 0.4), Vector3((from + SOUTH) / 2.0, (y0 + y1) / 2.0, face), cream)

## The steps up from the walk to the two front doorways: poured, worn at the lip, the left flight
## spreading wider as it comes down, the right one's yellow paint nearly walked off, with a ramp beside it.
func _door_steps() -> void:
	var stone: Material = w.worn("broomed", Color("bfc4c6"))
	var lip: Material = w.material("plain", Color("dcdcd6"))
	var yellow: Material = w.material("plain", Color("cdb24a"))
	for door in _doors():
		var lx: float = door[0]
		var half: float = door[1]
		var risers: int = door[2]
		for step in risers:
			var top := 0.15 + 0.15 * (risers - step)
			var near := 0.0 if step == 0 else 0.5 + (step - 1) * 0.4
			var far := 0.5 + step * 0.4
			w.box(Vector3(half * 2.0, top + 0.2, far - near), Vector3(lx, (top - 0.2) / 2.0, (near + far) / 2.0), stone)
			if risers == 3:
				w.box(Vector3(half * 2.0 - 0.1, 0.12, 0.012), Vector3(lx, top - 0.075, far + 0.004), yellow)
			else:
				w.box(Vector3(half * 2.0, 0.03, 0.03), Vector3(lx, top - 0.014, far - 0.013), lip)
	# Right: the ramp down beside the steps, its cheek, and a handrail between them.
	var ramp := PackedVector2Array([Vector2(0.0, 0.15), Vector2(0.0, 0.6), Vector2(0.5, 0.6), Vector2(3.4, 0.16), Vector2(3.4, 0.15)])
	front.prism(ramp, 1.5, Vector3(RIGHT_DOOR + 2.4, 0, 0), w.worn("broomed", Color("d6d4cb")), -PI / 2.0)
	var steel: Material = w.material("plain", Color("565c60"))
	for z in [0.35, 1.6]:
		front.bar(Vector3(RIGHT_DOOR + 1.58, 0.15, z), Vector3(RIGHT_DOOR + 1.58, 1.5 - (z - 0.35) * 0.32, z), 0.022, steel)
	front.bar(Vector3(RIGHT_DOOR + 1.58, 1.5, 0.35), Vector3(RIGHT_DOOR + 1.58, 1.1, 1.6), 0.024, steel)
	# The hazard-striped block at the steps' left end, and the old hydrant.
	var black: Material = w.material("plain", Color("2b2a2a"))
	w.box(Vector3(0.7, 0.42, 0.5), Vector3(RIGHT_DOOR - 1.9, 0.36, 1.0), stone)
	front.mural(Rect2(RIGHT_DOOR - 2.25, 0.16, 0.7, 0.4), func(p: Vector2) -> Vector3: return Vector3(p.x, p.y, 1.256),
		func(_u: float) -> Vector3: return Vector3.BACK, [[0.12, yellow], [0.12, black]], 0.6)
	var red: Material = w.material("plain", Color("7a3230"))
	front.cylinder(0.11, 0.5, Vector3(RIGHT_DOOR - 2.75, 0.4, 0.9), red, 10)
	front.cylinder(0.13, 0.08, Vector3(RIGHT_DOOR - 2.75, 0.68, 0.9), red, 10, 0.07)
	front.cylinder(0.06, 0.36, Vector3(RIGHT_DOOR - 2.75, 0.5, 0.9), red, 8, -1.0, Basis(Vector3.FORWARD, PI / 2.0))

## The concrete ramp up to the side entrance (local x from x0 to x1, `half` either side of its middle),
## its sides let down to the lane: the same surface Interior.ramp_y() walks on.
func _ramp(x0: float, x1: float, half: float) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var along := maxi(4, roundi((x1 - x0) / 0.4))
	var across := maxi(6, roundi(half * 2.0 / 0.45))
	for i in along:
		for j in across:
			var corners := []
			for c in [[0, 0], [1, 0], [1, 1], [0, 1]]:
				var lx: float = lerpf(x0, x1, float(i + c[0]) / along)
				var lz: float = SIDE_DOOR - half + half * 2.0 * (j + c[1]) / across
				corners.append(Vector3(lx, Interior.ramp_y(lx, lz) + 0.006, lz))
			front.facet(tool, corners, Vector3.UP)
	var ramp: MeshInstance3D = front.mesh(w.commit(tool), Vector3.ZERO, w.worn("broomed", Color("c9c8c1")))
	ramp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## The north gable either side of the side entrance (local z ranges).
func _north_pieces() -> Array:
	return [[-DEPTH, SIDE_DOOR - 2.9], [SIDE_DOOR + 2.9, 0.0]]

## The north gable above its stub: open under the side canopy, solid above it.
func _north_wall() -> void:
	var gable: Material = w.material("stucco", Color("f7f6f1"))
	for piece in _north_pieces():
		var width: float = piece[1] - piece[0]
		w.box(Vector3(0.4, 4.7 - Interior.STUB, width), Vector3(NORTH + 0.2, (4.7 + Interior.STUB) / 2.0, (piece[0] + piece[1]) / 2.0), gable)
	w.box(Vector3(0.4, GABLE_BASE - 4.7, DEPTH), Vector3(NORTH + 0.2, (GABLE_BASE + 4.7) / 2.0, MIDDLE), gable)
	_triangle(NORTH, NORTH + 0.4, gable)

## The triangle of a gable wall, from lx0 to lx1, under the roof.
func _triangle(lx0: float, lx1: float, made: Material) -> void:
	front.prism(PackedVector2Array([Vector2(0.0, GABLE_BASE), Vector2(MIDDLE, GABLE_PEAK), Vector2(-DEPTH, GABLE_BASE)]), lx1 - lx0,
		Vector3((lx0 + lx1) / 2.0, 0, 0), made, -PI / 2.0)

# --- Front ----------------------------------------------------------------------

## The slatted band under the windows: louvres in a shallow frame.
func _slats(kit, x0: float, x1: float, y0: float, y1: float) -> void:
	kit.block(x0, x1, y0, y1, 0.0, 0.05, w.material("plain", Color("5f5a50")))
	var slat: Material = w.material("plain", Color("d8d1be"))
	var count := roundi((y1 - y0) / 0.17)
	for k in count:
		kit.piece(Vector3(x1 - x0, 0.14, 0.02), Vector3((x0 + x1) / 2.0, y0 + (k + 0.5) * (y1 - y0) / count, 0.1), slat, 0.0, 0.6)

func _front() -> void:
	var pier: Material = w.material("stucco", Color("fffaee"))
	var b := bay()
	_brackets(front, pier, NORTH)
	for i in range(1, BAYS + 1):
		var last := i == BAYS
		var lx := NORTH + i * b - (0.45 if last else 0.0)
		front.block(lx - (0.45 if last else 0.27), lx + (0.45 if last else 0.27), 0.0, WALL_TOP, 0.0, 0.35, pier)
	# The north corner stands in grey metal panels, as on the gable.
	front.clad(NORTH, NORTH + 1.15, 0.0, WALL_TOP, 0.0, 0.42, _panel(), 2.0)
	for y in range(1, 7):
		front.block(NORTH, NORTH + 1.15, y * 1.6 - 0.012, y * 1.6 + 0.012, 0.41, 0.424, w.material("plain", Color("7b8186")))
	for i in BAYS:
		if i == 8:
			continue # the plain bay over the right door carries the seal
		var x0 := NORTH + i * b + (1.15 if i == 0 else 0.29)
		var x1 := NORTH + (i + 1) * b - (0.95 if i == BAYS - 1 else 0.29)
		_slats(front, x0, x1, 4.95, 5.72)
		front.block(x0, x1, 5.76, 5.86, 0.0, 0.2, _white())
		var glass: Material = w.room_glass(posmod(i * 5 + 3, 4) == 0)
		front.awning_grid((x0 + x1) / 2.0, 7.66, x1 - x0 - 0.34, 3.44, 8, 4, glass, i, 0.75 if i < 2 else 0.22, 0.13)
		w.streak(Vector3((x0 + x1) / 2.0, 4.93, 0.07), (x1 - x0) * 0.7, Vector3.BACK)
		if i > 1:
			front.block(x0, x1, 3.75, 4.9, 0.0, 0.05, w.material("stucco", SPANDREL))
	_front_north()
	_front_middle()
	_front_right()

## The struts from each pier out to the fascia.
func _brackets(kit, made: Material, first: float) -> void:
	var outline := PackedVector2Array([Vector2(0.3, WALL_TOP - 1.05), Vector2(0.3, WALL_TOP), Vector2(OVERHANG - 0.12, WALL_TOP), Vector2(OVERHANG - 0.12, WALL_TOP - 0.3)])
	for i in BAYS + 1:
		var lx := first + i * bay()
		kit.prism(outline, 0.3, Vector3(clampf(lx, NORTH + 0.4, SOUTH - 0.4) if kit == front else -clampf(lx, NORTH + 0.4, SOUTH - 0.4), 0, 0), made, -PI / 2.0)

## The north end: the charcoal stone wall under a maroon band, three white fins, the left entrance.
func _front_north() -> void:
	var start := NORTH + 1.15
	var stop := LEFT_DOOR - 1.75
	front.block(start, stop, 0.0, 3.3, 0.0, 0.3, _stone())
	front.block(start, stop + 0.04, 3.3, 3.42, 0.0, 0.36, _coping())
	front.block(start, PORCH.x - 0.1, 3.42, 4.92, 0.0, 0.05, w.material("stucco", MAROON))
	for k in 6:
		w.streak(Vector3(start + 0.9 + k * 1.7, 4.88, 0.055), 1.0, Vector3.BACK)
	_fins(front, 74.9)
	for lx in [73.2, 77.2]:
		_sconce(front, lx, 2.5, 0.3)
	_front_door(LEFT_DOOR, 2.3, 4)
	front.box_canopy(LEFT_DOOR, 1.75, 1.9, 4.35, 5.15, 0.4, _panel(), 0.4, 1.2)
	# A louvred transom over the left entrance, as in the photo.
	_slats(front, LEFT_DOOR - 1.15, LEFT_DOOR + 1.15, 3.42, 3.92)
	w._omni(Vector3(LEFT_DOOR, 3.7, 1.0), Color("ffd79d"), 1.2, 6.0)
	_spot_light(front, LEFT_DOOR, 3.93, 0.8)

## Three white concrete fins standing out of a wall, stepping up.
func _fins(kit, x: float) -> void:
	for k in 3:
		kit.prism(PackedVector2Array([Vector2(0, -0.2), Vector2(0, 3.95), Vector2(0.62, 3.8), Vector2(0.95, -0.2)]), 0.2, Vector3(x + k * 0.46, 0, 0), w.material("stucco", Color("fbfaf4")), -PI / 2.0)

## An open doorway into the hall with its cream jambs (its steps are _door_steps()'s).
func _front_door(lx: float, width: float, risers: int) -> void:
	var landing := 0.15 + 0.15 * risers
	var height := 3.0 if risers > 3 else 2.6
	var jamb: Material = w.material("stucco", Color("fffaee"))
	for side: float in [-1.0, 1.0]:
		var at := lx + side * (width / 2.0 + 0.12)
		front.block(at - 0.13, at + 0.13, landing, landing + height + 0.1, 0.0, 0.2, jamb)
	front.block(lx - width / 2.0 - 0.25, lx + width / 2.0 + 0.25, landing + height, landing + height + 0.14, 0.0, 0.2, jamb)

## The cream wall behind the porch: awning windows, grey doors, a notice, vents, a conduit and lamps.
func _front_middle() -> void:
	var dark: Material = w.room_glass(false)
	for lx in [84.7, 90.4, 101.4, 104.8, 109.6, 116.3]:
		front.block(lx - 0.78, lx + 0.78, 1.42, 1.5, 0.0, 0.12, _white())
		front.awning_grid(lx, 2.18, 1.36, 1.3, 2, 2, dark, 40 + roundi(lx), 0.4)
	for lx in [93.6, 107.0, 112.0]:
		front.awning_grid(lx, 2.3, 0.62, 1.2, 1, 2, dark, 60 + roundi(lx), 0.4)
	for lx in [87.3, 97.6, 114.2]:
		_plain_door(front, lx)
	for lx in [89.0, 99.4, 111.0]: # vents, up under the porch
		front.block(lx - 0.2, lx + 0.2, 2.95, 3.25, 0.0, 0.03, w.material("plain", Color("34332f")))
	front.block(PORCH.x, PORCH.y, 3.3, 3.34, 0.0, 0.04, w.material("plain", Color("cfc8b4")))
	for lx in [95.5, 103.1]:
		front.block(lx - 0.02, lx + 0.02, 0.15, 3.3, 0.0, 0.04, w.material("plain", Color("cfc8b4")))
		_sconce(front, lx + 0.5, 2.75, 0.0)
	front.block(98.6, 99.5, 1.35, 1.95, 0.0, 0.03, w.material("plain", Color("3f6f9a")))
	front.block(98.66, 99.44, 1.41, 1.89, 0.03, 0.036, w.material("plain", Color("e9e5d8")))
	# By the left steps: a folded mattress and a plastic chair, as in the photo.
	front.piece(Vector3(1.0, 1.7, 0.2), Vector3(82.7, 1.0, 0.3), w.material("plain", Color("d5d3cc")), 0.0, -0.12)
	_chair(Vector3(83.6, 0.15, 0.7), 0.4)

## A white plastic chair at `at`, facing `turn` (0 out of the front).
func _chair(at: Vector3, turn: float) -> void:
	var kit = Kit.new(w, turn, at)
	var white: Material = w.material("plain", Color("ecebe5"))
	kit.block(-0.22, 0.22, 0.42, 0.46, -0.21, 0.21, white)
	kit.piece(Vector3(0.42, 0.44, 0.03), Vector3(0, 0.68, -0.23), white, 0.0, -0.15)
	for x in [-0.19, 0.19]:
		for z in [-0.18, 0.18]:
			kit.bar(Vector3(x * 1.1, 0, z * 1.15), Vector3(x, 0.43, z), 0.018, white)
		kit.bar(Vector3(x, 0.63, -0.22), Vector3(x, 0.63, 0.18), 0.018, white)

func _plain_door(kit, x: float, foot := 0.15, tone := Color("a9b0b4")) -> void:
	kit.block(x - 0.58, x + 0.58, foot, foot + 2.34, 0.0, 0.07, _white())
	kit.block(x - 0.49, x + 0.49, foot, foot + 2.24, 0.06, 0.085, w.material("plain", tone))
	kit.block(x - 0.36, x + 0.36, foot + 0.3, foot + 0.95, 0.084, 0.092, w.material("plain", tone.darkened(0.07)))
	kit.block(x - 0.36, x + 0.36, foot + 1.15, foot + 2.0, 0.084, 0.092, w.material("plain", tone.darkened(0.07)))
	kit.block(x + 0.35, x + 0.43, foot + 1.0, foot + 1.06, 0.085, 0.14, w.material("plain", Color("4a4a48")))

## The flat porch along the wall from the left entrance to the right one: metal panels round its edge,
## dark sheeting under it, grey steel posts and the rails between a few of them.
func _porch() -> void:
	front.block(PORCH.x, PORCH.y, 3.5, 3.72, 0.0, PORCH_OUT - 0.05, w.material("ribbed", Color("8d9396")))
	front.clad(PORCH.x, PORCH.y, 3.46, 3.76, PORCH_OUT - 0.06, PORCH_OUT, w.material("cladding", Color("d3d6d6")), 1.46)
	var steel: Material = w.material("plain", Color("9aa5ac"))
	front.block(PORCH.x, PORCH.y, 3.36, 3.48, PORCH_POST - 0.05, PORCH_POST + 0.05, steel)
	var posts := porch_posts()
	for lx in posts:
		front.cylinder(0.055, 3.25, Vector3(lx, 0.15 + 1.62, PORCH_POST), steel, 10)
		front.block(lx - 0.1, lx + 0.1, 0.15, 0.17, PORCH_POST - 0.1, PORCH_POST + 0.1, steel)
		front.block(lx - 0.03, lx + 0.03, 3.4, 3.5, 0.0, PORCH_OUT - 0.1, steel)
	for k in [10, 11]:
		front.pipe_rail(Vector3(posts[k], 0.15, PORCH_POST), Vector3(posts[k + 1], 0.15, PORCH_POST), 0.95, 2, steel, 3.0)

## The right entrance: an open doorway under the seal and HOLY ANGEL UNIVERSITY GYM, a small pale
## box canopy, a blue-grey door beside it.
func _front_right() -> void:
	_front_door(RIGHT_DOOR, 1.7, 3)
	front.box_canopy(RIGHT_DOOR, 1.7, 1.45, 4.1, 4.75, 0.25, w.material("cladding", Color("dedbd1")), 0.35, 1.2)
	_seal(front, Vector3(RIGHT_DOOR, 8.35, 0.07), 2.15)
	var dark: Material = w.material("plain", Color("4d4440"))
	front.letters("HOLY ANGEL", RIGHT_DOOR, 6.62, 0.36, 0.05, dark)
	front.letters("UNIVERSITY", RIGHT_DOOR, 6.12, 0.36, 0.05, w.material("plain", Color("c07a26")))
	front.grouped("GYM", func() -> void: front.letters("GYM", RIGHT_DOOR, 5.4, 0.56, 0.05, dark))
	_plain_door(front, 122.4, 0.62, Color("8ba9bd"))
	_sconce(front, 118.6, 3.15, 0.0)
	w._omni(Vector3(RIGHT_DOOR, 3.4, 0.9), Color("ffd79d"), 1.2, 6.0)
	_spot_light(front, RIGHT_DOOR, 3.83, 0.6)

## A white tube of a wall lamp, lit at night.
func _sconce(kit, x: float, y: float, face: float) -> void:
	if _lamp_glow == null:
		_lamp_glow = w.glow(Color("f6f1e1"), 0.0, 1.6)
	kit.block(x - 0.03, x + 0.03, y - 0.04, y + 0.04, face, face + 0.08, _white())
	kit.cylinder(0.06, 0.28, Vector3(x, y, face + 0.13), _lamp_glow, 10)

## A small round light in a canopy's underside.
func _spot_light(kit, x: float, y: float, z: float) -> void:
	if _lamp_glow == null:
		_lamp_glow = w.glow(Color("f6f1e1"), 0.0, 1.6)
	kit.cylinder(0.09, 0.14, Vector3(x, y - 0.07, z), _lamp_glow, 10)

## The university's seal as it hangs over the right entrance: a dark shield edged in gold, the white
## angel with spread wings, the book on its breast. Painted once at the sprites' density.
static var _shield: ImageTexture
static func shield() -> ImageTexture:
	if _shield != null:
		return _shield
	var size := Vector2i(88, 104)
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	for py in size.y:
		for px in size.x:
			var u := (px + 0.5) / size.x * 2.0 - 1.0
			var v := (py + 0.5) / size.y
			var tone := _shield_tone(u, v)
			if tone.a > 0.0:
				image.set_pixel(px, py, tone)
	image.generate_mipmaps()
	_shield = ImageTexture.create_from_image(image)
	return _shield

## The seal's colour at u (-1 to 1 across) and v (0 the top, 1 the point); clear outside it.
static func _shield_tone(u: float, v: float, field := Color("3a302b")) -> Color:
	var a := absf(u)
	var crown := 0.05 + 0.045 * cos(a * PI * 2.0) # the top edge dips between three points
	if v < crown:
		return Color(0, 0, 0, 0)
	var half := 0.97 - 0.05 * sin(clampf(v / 0.5, 0.0, 1.0) * PI) if v < 0.5 else 0.97 * pow(maxf(0.0, 1.0 - pow((v - 0.5) / 0.5, 1.9)), 0.62)
	var rim := minf(half - a, (v - crown) * 1.2)
	if rim < 0.0:
		return Color(0, 0, 0, 0)
	if rim < 0.05:
		return Color("2a2320")
	if rim < 0.1:
		return Color("c79a45")
	var gold := Color("d9b65a")
	var white := Color("f6f2e8")
	# the wings: feathers in arcs from the shoulders up and out, their tips falling
	var root := Vector2(0.12, 0.36)
	var d := Vector2(a, v * 1.18) - root
	var reach := d.length()
	var way := atan2(d.y, d.x)
	if way > -1.25 and way < 1.05 and reach < 0.66 - 0.12 * absf(way - 0.1) and a > 0.1:
		return Color("cfc8b8") if fposmod(way * 5.5 + reach * 1.5, 1.0) < 0.22 or absf(reach - 0.4) < 0.025 else white
	var head := Vector2(u, (v - 0.2) * 1.18).length()
	if head < 0.105:
		return Color("e9cfa8") if v > 0.185 else Color("a8793c")
	if absf(head - 0.16) < 0.018 and v < 0.2:
		return gold
	# the robe, down to the point
	if a < 0.13 + (v - 0.28) * 0.36 and v > 0.28 and v < 0.86:
		if a < 0.17 and v > 0.4 and v < 0.6: # the book
			return Color("7f8f2f") if (u * 1.2 + v) < 0.5 else Color("e0c33e")
		return Color("d8cdb8") if fposmod(a * 9.0, 1.0) < 0.16 else white
	return field.lerp(Color("8a7350"), clampf((v - 0.55) * 1.6, 0.0, 0.75))

func _seal(kit, at: Vector3, height: float) -> void:
	var made := StandardMaterial3D.new()
	made.albedo_texture = shield()
	made.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	made.alpha_scissor_threshold = 0.4
	made.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT
	made.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	made.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	var quad := QuadMesh.new()
	quad.size = Vector2(height * 88.0 / 104.0, height)
	kit.mesh(quad, at, made).name = "Seal"

# --- Eaves and roof ---------------------------------------------------------------

## The deep eave along a long side: a ribbed soffit, the pale fascia with its joints, stains and
## gutter, and its end caps.
func _eave(kit) -> void:
	var along := -1.0 if kit == back else 1.0
	var x0 := (NORTH - 0.6) * along
	var x1 := (SOUTH + 0.6) * along
	kit.block(x0, x1, WALL_TOP, WALL_TOP + 0.08, 0.0, OVERHANG, w.material("plain", Color("cfcbc0")))
	var rib: Material = w.material("plain", Color("aeaa9f"))
	var lx := NORTH - 0.4
	while lx < SOUTH + 0.5:
		kit.block(lx * along - 0.015, lx * along + 0.015, WALL_TOP - 0.02, WALL_TOP, 0.0, OVERHANG, rib)
		lx += 0.4
	kit.clad(minf(x0, x1), maxf(x0, x1), 10.4, EAVE, OVERHANG - 0.12, OVERHANG + 0.12, w.material("cladding", Color("f1eee6")), 2.9)
	kit.block(x0, x1, 10.36, 10.44, OVERHANG - 0.14, OVERHANG + 0.15, w.material("plain", Color("bdb8ac")))
	kit.block(x0, x1, EAVE - 0.05, EAVE + 0.06, OVERHANG - 0.12, OVERHANG + 0.2, w.material("plain", Color("c9c8c2")))
	for end in [NORTH - 0.5, SOUTH + 0.5]:
		kit.block(end * along - 0.1, end * along + 0.1, 10.36, EAVE, 0.0, OVERHANG, w.material("cladding", Color("f1eee6")))
	for k in 24:
		w.streak(kit.frame * Vector3((NORTH + 1.5 + k * 2.93) * along, EAVE - 0.06, OVERHANG + 0.125), 1.4, kit.frame.basis * Vector3.BACK)

## HOLY ANGEL UNIVERSITY in raised letters standing well apart on the front fascia, the seal before them.
func _fascia_name() -> void:
	var text := "HOLY ANGEL UNIVERSITY"
	var spacing := 1.45
	var start := 103.0 - (text.length() - 1) * spacing / 2.0
	var bronze: Material = w.material("plain", Color("6b2730"))
	front.grouped(text, func() -> void:
		for i in text.length():
			if text[i] != " ":
				front.frame.origin.z = OVERHANG + 0.12
				front.letters(text[i], start + i * spacing, 10.72, 0.98, 0.09, bronze)
				front.frame.origin.z = 0.0
		_seal(front, Vector3(start - 1.9, 11.2, OVERHANG + 0.15), 1.4))

## The low gable roof in ribbed sheets, a ridge cap, the solar panels in rows on their rails, and a mast.
func _roof() -> void:
	var middle := (NORTH + SOUTH) / 2.0
	var length := SOUTH - NORTH + 1.2
	var run := -MIDDLE + OVERHANG
	var rise := RIDGE - EAVE
	var slope := sqrt(run * run + rise * rise)
	var theta := atan2(rise, run)
	var sheet: Material = w.material("ribbed")
	for side: float in [1.0, -1.0]:
		w.box(Vector3(length, 0.25, slope), Vector3(middle, (EAVE + RIDGE) / 2.0, MIDDLE + side * run / 2.0), sheet, 0.0, side * theta)
	w.box(Vector3(length, 0.35, 1.0), Vector3(middle, RIDGE + 0.1, MIDDLE), w.material("plain", Color("8e9396")))
	var panel: Material = w.material("solar")
	var rail: Material = w.material("plain", Color("b9bfc2"))
	for side: float in [1.0, -1.0]:
		for row in 12:
			var s := 1.0 + row * 1.8 + 0.825
			var y := RIDGE - s * sin(theta) + cos(theta) * 0.32
			var lz := MIDDLE + side * (s * cos(theta) + sin(theta) * 0.32)
			w.box(Vector3(SOUTH - NORTH - 2.4, 0.04, 0.05), Vector3(middle, y - 0.06, lz), rail, 0.0, side * theta)
			var lx := NORTH + 1.5
			while lx < SOUTH - 1.0:
				w.box(Vector3(1.0, 0.05, 1.65), Vector3(lx, y, lz), panel, 0.0, side * theta)
				lx += 1.055
	front.rod(Vector3(NORTH + 6.0, 12.8, -2.0), Vector3(NORTH + 6.0, 17.4, -2.0), 0.05, Color("8d9396"))
	front.rod(Vector3(NORTH + 1.0, RIDGE, MIDDLE), Vector3(NORTH + 1.0, RIDGE + 3.2, MIDDLE), 0.04, Color("8d9396"))

# --- Gables -----------------------------------------------------------------------

## A gable end in its kit's frame, its corners at x 0 and way * DEPTH: grey metal panels round its
## edge, white panels between them, three tall louvred windows and the dark finned strips by them, a grey
## belt over the maroon band, charcoal stone below. The north one also has the side entrance.
func _gable(kit, way: float, entrance: bool) -> void:
	var at := func(u: float) -> float: return u * way # u: metres from the front corner
	var rise := (GABLE_PEAK - GABLE_BASE) / -MIDDLE
	var edge := PackedVector2Array([Vector2(0, -0.2), Vector2(0, GABLE_BASE), Vector2(-MIDDLE, GABLE_PEAK), Vector2(DEPTH, GABLE_BASE), Vector2(DEPTH, -0.2),
		Vector2(DEPTH - 1.15, -0.2), Vector2(DEPTH - 1.75, GABLE_BASE - 1.65), Vector2(-MIDDLE, GABLE_PEAK - 2.0), Vector2(1.75, GABLE_BASE - 1.65), Vector2(1.15, -0.2)])
	for k in edge.size():
		edge[k].x *= way
	kit.prism(edge, 0.3, Vector3(0, 0, 0.13), _panel())
	var joint: Material = w.material("plain", Color("7b8186"))
	for k in range(1, 21):
		var u := DEPTH * k / 21.0
		if u > 1.9 and u < DEPTH - 1.9:
			var top := _roof_line(-u)
			kit.block(at.call(u) - 0.012, at.call(u) + 0.012, top - 1.98, top - 0.02, 0.27, 0.284, joint)
	for y in range(1, 7):
		for u in [0.0, DEPTH - 1.45]:
			kit.block(at.call(u + 0.02), at.call(u + 1.2), y * 1.6 - 0.012, y * 1.6 + 0.012, 0.27, 0.284, joint)
	# The white panels' joints.
	var line: Material = w.material("plain", Color("c3bfb2"))
	for k in range(1, 15):
		var u := DEPTH * k / 15.0
		kit.block(at.call(u) - 0.014, at.call(u) + 0.014, 6.9, _roof_line(-u) - 1.95, 0.0, 0.02, line)
	for y in [8.9, 10.9]:
		var reach := maxf(1.7, (y + 2.0 - GABLE_BASE) / rise)
		kit.block(at.call(reach), at.call(DEPTH - reach), y - 0.014, y + 0.014, 0.0, 0.02, line)
	_louvre(kit, at.call(-SIDE_DOOR), 5.6, 6.95, 13.7, 5)
	# The south gable's side windows sit close to the middle, over the stage (see the
	# stage photos); the north ones are out over the balcony's ends.
	for u in ([8.2, 32.8] if entrance else [14.6, 26.4]):
		_louvre(kit, at.call(u), 3.2, 6.95, 11.15 if entrance else 12.2, 4)
	if entrance:
		for u in [5.35, DEPTH - 5.35]: # the dark strips with their standing-out blades
			var x: float = at.call(u)
			kit.block(x - 0.6, x + 0.6, 6.9, 10.95, 0.0, 0.1, w.material("plain", Color("44474c")))
			for k in 6:
				kit.block(x - 0.62, x + 0.62, 7.3 + k * 0.62, 7.42 + k * 0.62, 0.0, 0.42, w.material("plain", Color("565a60")))
	for u in [1.6, DEPTH - 4.55]:
		_slats(kit, minf(at.call(u), at.call(u + 2.95)), maxf(at.call(u), at.call(u + 2.95)), 5.75, 6.75)
	# The belt: a shallow canopy from strip to strip.
	var low := minf(at.call(4.7), at.call(DEPTH - 4.7))
	kit.clad(low, low + DEPTH - 9.4, 5.6, 6.8, 0.0, 0.95 if entrance else 0.2, _panel(), 2.1)
	kit.block(at.call(1.2), at.call(DEPTH - 1.2), 3.45, 5.7, 0.0, 0.06, w.material("stucco", MAROON))
	for k in 14:
		w.streak(kit.frame * Vector3(at.call(3.0 + k * 2.6), 5.55, 0.065), 1.5, kit.frame.basis * Vector3.BACK)
	if not entrance:
		kit.block(at.call(1.2), at.call(DEPTH - 1.2), -0.2, 3.3, 0.0, 0.25, _stone())
		kit.block(at.call(1.2), at.call(DEPTH - 1.2), 3.3, 3.45, 0.0, 0.32, _coping())

## The height of the roof line along a gable (local z).
static func _roof_line(lz: float) -> float:
	return GABLE_BASE + (GABLE_PEAK - GABLE_BASE) * (1.0 - absf(lz - MIDDLE) / -MIDDLE)

## A tall louvred window: dark behind close slats, white uprights running its whole height between
## broad pilasters, a head and a sill.
func _louvre(kit, x: float, width: float, y0: float, y1: float, panes: int) -> void:
	var white: Material = w.material("stucco", Color("fbfaf4"))
	kit.block(x - width / 2.0, x + width / 2.0, y0, y1, 0.0, 0.04, w.material("plain", Color("5a5e61")))
	var slat: Material = w.material("plain", Color("c9cbc8"))
	var y := y0 + 0.08
	while y < y1:
		kit.piece(Vector3(width, 0.1, 0.015), Vector3(x, y, 0.09), slat, 0.0, 0.65)
		y += 0.14
	for k in panes + 1:
		var at := x - width / 2.0 + k * width / panes
		kit.block(at - 0.06, at + 0.06, y0, y1, 0.0, 0.26, white)
	for side: float in [-1.0, 1.0]:
		var at := x + side * (width / 2.0 + 0.2)
		kit.block(at - 0.17, at + 0.17, y0 - 0.1, y1 + 0.25, 0.0, 0.32, white)
	kit.block(x - width / 2.0 - 0.4, x + width / 2.0 + 0.4, y1, y1 + 0.28, 0.0, 0.34, white)
	kit.block(x - width / 2.0 - 0.4, x + width / 2.0 + 0.4, y0 - 0.12, y0, 0.0, 0.36, white)

## The side entrance in the north gable: the wide opening, its grey box canopy, the charcoal stone walls
## either side under their coping, white fins, grey sheeting with a crate of a vent over it.
func _side_entrance() -> void:
	var left := SIDE_DOOR - 2.9
	var right := SIDE_DOOR + 2.9
	north.box_canopy(SIDE_DOOR, 6.0, 3.6, 5.6, 7.0, 0.62, _panel(), 0.85, 2.0)
	for dz in [-2.4, 2.4]:
		_spot_light(north, SIDE_DOOR + dz, 4.98, 1.6)
		w._omni(Vector3(NORTH - 1.8, 4.6, SIDE_DOOR + dz), Color("ffd79d"), 1.0, 6.5)
	for lz in [left - 1.0, right + 1.0]: # the flood lamps on the maroon
		north.block(lz - 0.14, lz + 0.14, 4.75, 4.95, 0.06, 0.26, w.material("plain", Color("d9cfb0")))
	var siding: Material = w.material("ribbed", Color("d9dcdd"))
	for side: float in [-1.0, 1.0]:
		# from the entrance out to the corner: stone, sheeting under a vent, stone, the fins, stone
		var u := func(d: float) -> float: return SIDE_DOOR + side * d
		for run in [[2.95, 10.4], [13.2, 19.35]]:
			north.block(u.call(run[0]), u.call(run[1]), -0.2, 3.3, 0.0, 0.3, _stone())
			north.block(u.call(run[0]), u.call(run[1]), 3.3, 3.45, 0.0, 0.38, _coping())
		north.block(u.call(10.4), u.call(13.2), -0.2, 3.45, 0.0, 0.08, siding)
		north.block(u.call(10.7), u.call(12.9), 3.6, 4.7, 0.0, 0.5, w.material("plain", Color("6f6248")))
		for k in 6:
			north.block(u.call(10.65), u.call(12.95), 3.62 + k * 0.19, 3.74 + k * 0.19, 0.44, 0.54, w.material("plain", Color("c8b48c")))
		_fins(north, u.call(15.6) - 0.46)
		for d in [5.0, 8.6, 14.2, 18.2]:
			_sconce(north, u.call(d), 2.55, 0.3)
	# The opening: a cream surround and its reveals.
	var surround: Material = w.material("stucco", Color("fffaee"))
	north.block(left - 0.28, right + 0.28, 4.7, 5.0, 0.0, 0.34, surround)
	for lz in [left - 0.14, right + 0.14]:
		north.block(lz - 0.14, lz + 0.14, -0.2, 4.7, 0.0, 0.34, surround)

# --- Back -----------------------------------------------------------------------

## The back, on the alley by the annex: a blue-grey band between cream piers under its windows, bundles
## of pipes along it, doors up small stoops, two roll-up grilles, red hose boxes and awning windows.
func _back() -> void:
	var b := bay()
	var pier: Material = w.material("stucco", Color("fffaee"))
	_brackets(back, pier, NORTH)
	for i in BAYS + 1:
		var lx := NORTH + i * b + (0.45 if i == 0 else (-0.45 if i == BAYS else 0.0))
		var half := 0.45 if i == 0 or i == BAYS else 0.27
		back.block(-lx - half, -lx + half, 0.0, WALL_TOP, 0.0, 0.35, pier)
	var stoop: Material = w.worn("broomed", Color("d6d4cb"))
	var pipe: Material = w.material("plain", Color("d8cfa9"))
	for y in [6.12, 6.24, 6.36, 6.48]:
		back.block(-SOUTH + 0.5, -NORTH - 0.5, y - 0.03, y + 0.03, 0.36, 0.43, pipe)
	for i in BAYS:
		var x := -(NORTH + (i + 0.5) * b)
		back.block(x - b / 2.0 + 0.3, x + b / 2.0 - 0.3, 3.9, 6.05, 0.0, 0.06, w.material("stucco", Color("aebfd0")))
		back.awning_grid(x, 8.05, b - 0.95, 2.7, 8, 3, w.room_glass(i % 5 == 2), 80 + i, 0.3, 0.13)
		w.streak(back.frame * Vector3(x, 3.88, 0.03), 2.4, back.frame.basis * Vector3.BACK)
		_sconce(back, x - 1.8, 5.4, 0.06)
		if BACK_DOORWAY_BAYS.has(i):
			# An open doorway like the front's: jambs, a grey box canopy and steps down
			# to the alley (the exits of the stairs from the east stand).
			var door: Array = OPENINGS[0] if i == 1 else OPENINGS[1]
			var width: float = door[1]
			for side: float in [-1.0, 1.0]:
				var at := x + side * (width / 2.0 + 0.12)
				back.block(at - 0.13, at + 0.13, 0.5, door[2] + 0.1, 0.0, 0.2, pier)
			back.box_canopy(x, width / 2.0 + 0.6, 1.5, door[2] + 0.55, door[2] + 1.15, 0.25, _panel(), 0.3, 1.2)
			for step in 4:
				var top := 0.6 - 0.15 * step
				back.block(x - width / 2.0 - 0.4, x + width / 2.0 + 0.4, -0.2, top, step * 0.4, (step + 1) * 0.4, stoop)
			continue
		if i == 2 or i == 7:
			# A folding grille, shut across a dark store room.
			back.block(x - 1.5, x + 1.5, 0.0, 2.8, 0.0, 0.04, w.material("plain", Color("2b2c30")))
			back.scissor_gate(Vector3(x - 1.5, 0.0, 0.1), Vector3(x + 1.5, 0.0, 0.1), 2.8, w.material("plain", Color("a9afb0")), 12)
			continue
		var door := x + 1.2
		_plain_door(back, door, 0.45, Color("b9b7a8"))
		back.block(door - 0.9, door + 0.9, -0.2, 0.45, 0.0, 1.2, stoop)
		back.block(door - 0.9, door + 0.9, -0.2, 0.15, 1.2, 1.6, stoop)
		back.awning_grid(x - 1.1, 2.0, 1.2, 1.3, 2, 2, w.room_glass(false), 120 + i, 0.6)
		if i % 3 == 0:
			back.block(x + 2.0, x + 2.45, 0.9, 2.0, 0.0, 0.16, w.material("plain", Color("a83a34")))
		if i % 4 == 1:
			back.cylinder(0.28, 0.85, Vector3(x - 2.2, 0.42, 0.5), w.material("plain", Color("2f527c")), 14)

# --- The walk in front and its things -------------------------------------------------

## The raised concrete walk along the front, its joints and cracks, its worn cast kerb with grass in
## the gutter.
func _walk() -> void:
	var slab: Material = w.worn("broomed", Color("d6d4cb"))
	front.block(NORTH, STRIP_END, -0.2, 0.15, 0.0, STRIP - 0.18, slab)
	var dark: Material = w.material("plain", Color("6f6b62"))
	var lx := NORTH + 2.9
	while lx < STRIP_END:
		front.strip(PackedVector2Array([Vector2(lx, 0.36), Vector2(lx, STRIP - 0.18)]), 0.025, 0.152, dark)
		lx += 2.9
	front.long_crack(Vector2(84.0, 2.4), Vector2(116.0, 2.2), 0.5, 9330, 0.15)
	var kerb: Material = w.material("concrete", Color("cfcdc3"))
	lx = NORTH
	while lx < STRIP_END - 0.1:
		front.kerb(Vector2(lx + 0.01, STRIP - 0.09), Vector2(minf(lx + 2.89, STRIP_END), STRIP - 0.09), -0.2, 0.15, 0.09, false, kerb)
		lx += 2.9
	front.block(NORTH, NORTH + 0.18, -0.2, 0.152, 0.42, STRIP - 0.18, kerb)
	var random := RandomNumberGenerator.new()
	random.seed = 9331
	var spots: Array[Vector3] = []
	for k in 70:
		spots.append(Vector3(random.randf_range(NORTH, STRIP_END), APRON_Y, STRIP + random.randf_range(0.02, 0.1)))
	front.tufts(spots, 9332, 0, Vector2(0.2, 0.5))
	var leaves: Array[Vector3] = []
	for tree in TREES:
		for k in 26:
			leaves.append(Vector3(tree.x + random.randfn(0.0, 1.4), 0.155, clampf(tree.y + random.randfn(0.0, 0.7), 2.0, STRIP - 0.2)))
	w._litter(leaves, 9333)

func _props() -> void:
	for at in TENTS:
		_tent(at)
	var random := RandomNumberGenerator.new()
	random.seed = 9340
	for i in PLANTERS.size():
		var at := PLANTERS[i]
		var mint: Material = w.material("plain", Color("b9d2ca"))
		front.cylinder(0.31, 0.62, Vector3(at.x, 0.46, at.y), mint, 14, 0.42)
		front.cylinder(0.46, 0.09, Vector3(at.x, 0.8, at.y), w.material("plain", Color("cde0d9")), 14)
		front.cylinder(0.4, 0.02, Vector3(at.x, 0.845, at.y), w.material("dirt", Color("5b4636")), 14)
		w._bush(Vector3(at.x, 0.8, at.y), Vector3(0.95, 0.9, 0.95), 9341 + i)
	for i in TREES.size():
		w._spreading_tree(Vector3(TREES[i].x, 0.15, TREES[i].y), 6.6 + 0.5 * i, 9350 + i * 3)
		front.ground_ring(TREES[i], 0.0, 0.55, 0.156, w.material("dirt", Color("7b6650")))
	var tyre := TorusMesh.new()
	tyre.inner_radius = 0.27
	tyre.outer_radius = 0.52
	tyre.rings = 18
	tyre.ring_segments = 8
	var rubber: Material = w.material("plain", Color("262628"))
	for stack in TYRES:
		for k in stack[2]:
			front.mesh(tyre, Vector3(stack[0] + random.randf_range(-0.04, 0.04), 0.27 + k * 0.235, stack[1] + random.randf_range(-0.04, 0.04)), rubber)
	front.mesh(tyre, Vector3(109.0, 0.66, 2.35), rubber, Basis(Vector3.RIGHT, 1.25))
	front.slab_bench(Vector3(BENCH.x, 0.15, BENCH.y), true, 2.1)
	for lx in [122.0, 123.5]:
		_barrier(Vector3(lx, 0.15, 3.35), 0.0)
	_barrier(Vector3(117.4, 0.15, 3.3), 0.5)
	# The red board propped by the left steps.
	front.piece(Vector3(0.55, 1.0, 0.05), Vector3(77.5, 0.62, 0.62), w.material("plain", Color("94403f")), 0.15, -0.32)

## A dark green canvas tent on steel posts over a picnic table, as along the gym's front: a hipped roof
## with a ridge, its valance hanging in scallops.
func _tent(at: Vector2) -> void:
	var canvas := w.material("plain", Color("2f5a41")).duplicate() as StandardMaterial3D
	canvas.cull_mode = BaseMaterial3D.CULL_DISABLED
	var half := Vector2(1.75, 1.2)
	var eave := 2.5
	var top := 3.12
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c := [Vector3(-half.x, eave, -half.y), Vector3(half.x, eave, -half.y), Vector3(half.x, eave, half.y), Vector3(-half.x, eave, half.y)]
	var r := [Vector3(-0.8, top, 0), Vector3(0.8, top, 0)]
	front.facet(tool, [c[3], c[2], r[1], r[0]], Vector3(0, 1, 1))
	front.facet(tool, [c[1], c[0], r[0], r[1]], Vector3(0, 1, -1))
	front.facet(tool, [c[0], c[3], r[0], r[0]], Vector3(-1, 1, 0))
	front.facet(tool, [c[2], c[1], r[1], r[1]], Vector3(1, 1, 0))
	front.mesh(w.commit(tool), Vector3(at.x, 0, at.y), canvas).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	var hem: Material = w.material("plain", Color("264a36"))
	for k in 14:
		var x := -half.x + (k + 0.5) * half.x * 2.0 / 14.0
		for z in [-half.y, half.y]:
			front.piece(Vector3(half.x * 2.0 / 14.0 + 0.005, 0.2 if k % 2 else 0.25, 0.02), Vector3(at.x + x, eave - (0.1 if k % 2 else 0.125), at.y + z), hem)
	for k in 10:
		var z := -half.y + (k + 0.5) * half.y * 2.0 / 10.0
		for x in [-half.x, half.x]:
			front.piece(Vector3(0.02, 0.2 if k % 2 else 0.25, half.y * 2.0 / 10.0 + 0.005), Vector3(at.x + x, eave - (0.1 if k % 2 else 0.125), at.y + z), hem)
	var steel: Material = w.material("plain", Color("4f5a55"))
	for dx in [-1.4, 1.4]:
		for dz in [-0.95, 0.95]:
			front.bar(Vector3(at.x + dx, 0.15, at.y + dz), Vector3(at.x + dx, eave + 0.05, at.y + dz), 0.028, steel)
			front.bar(Vector3(at.x + dx, 2.1, at.y + dz), Vector3(at.x + dx * 0.72, eave, at.y + dz), 0.018, steel)
	# The table and its benches: slatted tops on a steel frame.
	var green: Material = w.material("plain", Color("3f6e50"))
	var pale: Material = w.material("plain", Color("4d7f5e"))
	for k in 4:
		front.piece(Vector3(1.75, 0.045, 0.16), Vector3(at.x, 0.89, at.y - 0.27 + k * 0.18), pale if k % 2 else green)
	for side in [-1.0, 1.0]:
		for k in 2:
			front.piece(Vector3(1.75, 0.04, 0.13), Vector3(at.x, 0.6, at.y + side * (0.58 + k * 0.15)), pale if k % 2 else green)
		for dx in [-0.65, 0.65]:
			front.bar(Vector3(at.x + dx, 0.15, at.y + side * 0.62), Vector3(at.x + dx, 0.87, at.y + side * 0.1), 0.022, steel)
			front.bar(Vector3(at.x + dx, 0.56, at.y), Vector3(at.x + dx, 0.56, at.y + side * 0.74), 0.02, steel)

## A rusty wire-mesh barrier on its feet, turned by `turn`.
func _barrier(at: Vector3, turn: float) -> void:
	var kit = Kit.new(w, turn, at)
	var rust: Material = w.material("plain", Color("9a7a60"))
	var wire: Material = w.material("plain", Color("b59a80"))
	for y in [0.35, 1.25]:
		kit.bar(Vector3(-0.68, y, 0), Vector3(0.68, y, 0), 0.028, rust)
	for x in [-0.68, 0.68]:
		kit.bar(Vector3(x, 0.05, 0), Vector3(x, 1.28, 0), 0.028, rust)
		kit.bar(Vector3(x, 0.03, -0.3), Vector3(x, 0.03, 0.3), 0.025, rust)
		for z in [-0.28, 0.28]:
			kit.bar(Vector3(x, 0.04, z), Vector3(x, 0.55, 0), 0.016, rust)
	for k in 12:
		var x := -0.62 + k * 1.24 / 11.0
		kit.block(x - 0.008, x + 0.008, 0.35, 1.25, -0.008, 0.008, wire)
	for k in 7:
		var y := 0.46 + k * 0.115
		kit.block(-0.68, 0.68, y - 0.008, y + 0.008, -0.008, 0.008, wire)
