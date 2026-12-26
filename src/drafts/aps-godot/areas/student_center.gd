extends RefCounted
## The Student Center, on its plan plot: the long open arcade along the Main Building's
## (DJDN's) north face, between the boulevard's south covered walkway and the building,
## from the photos in assets/images/buildings/student center/.
##
## Across it, from the boulevard to the Main Building: a red tiled planter full of lady palms with a steel
## rail on its inner edge, open where the boulevard's crossings come in; slim cream posts with their drain
## pipes, holding a flat roof (a ceiling of white 60 cm tiles, fans, light panels) that is broken by an arched
## one on trusses over Cafe Juan's door; the floor of small terracotta tiles in chains of circles; the study
## desks; and the back wall, the Main Building's ground floor. Going west along it from the courtyard gate:
## Cafe Juan's steps and carved sign, its three bays of glass with the room behind them, stacked chairs, the
## pigeonholes and the closet, the grilled office windows, the teal screen, the BDO machine.
##
## The west end opens onto a herringbone-brick apron (iron chairs, a shade tree, the vine arch) that joins the
## angel fountain's round apron and ends at the Main Building's garden fence. The east end stops with the
## Main Building, where a small lawn fills the gap to MGN.
##
## Built from the campus kit, straight in world coordinates, as the boulevard is (the plot is square to x).
## Sizes are approximate, from the photos (60 cm ceiling tiles, monobloc chairs, a 3.2 m boulevard bay), not
## surveyed. East of the courtyard gate there are no photos: a guess, like the wall west of the cafe.

const Kit := preload("res://campus_kit.gd")

## The arcade's ends: its west end on the plot's edge, its east end with the Main
## Building's (the plot runs on to MGN; the last 5 m are lawn).
const WEST := -156.2
const EAST := -89.6
## Across (world z): the plot's boulevard edge (the boulevard's FACE_S), the planter, the
## posts' line, the walkable floor's inner edge, the back wall's face and the plot's back.
const FACE := 79.9
const PLANTER := Vector2(79.9, 80.6)
const POST_Z := 80.75
const INNER := 81.45
const WALL := 88.0
const BACK := 88.4
## The floor (one low step up from the boulevard's tiles) and the ceiling: the cutaway's.
const FLOOR_Y := 0.12
const CEILING := 3.3
## The arcade's middle line, and how far in front of it the camera's near plane cuts when
## inside: at 81.3 at the student's chest, so the posts, rail and planter all fall away
## (at the floor the leaning plane is still past the posts) and the walk behind them stays.
const MIDDLE := (INNER + WALL) / 2.0
const CUT_OFFSET := MIDDLE - 81.3
## Openings in the planter, lined up with the boulevard's crossings (MiddleRoad.CROSSINGS):
## the courtyard gate's, and the two further west.
const OPENINGS: Array[Vector2] = [Vector2(-107.5, -104.5), Vector2(-131.5, -128.5), Vector2(-146.5, -143.5)]
## Under the roof the camera's dark band closes this far behind the middle line: at the
## back wall, so the whole wall shows up to the ceiling (the roof fades out, so nothing
## stands over the floor in front of it).
const BAND_BACK := WALL - MIDDLE
## The roof's node (aps.gd fades it while the student is inside) and the inside lights'.
const ROOF_GROUP := "StudentCenterRoof"
## What stands along the open side (posts, rail, palms, the bench's back), faded with the roof: the near plane
## leans, so it would leave their feet standing along the bottom of the view.
const FRONT_GROUP := "StudentCenterFront"
const LIGHTS_GROUP := "StudentCenterLights"
## Cafe Juan's room (hidden, and the wing it is in closed, while the camera is inside the Main Building).
const CAFE_GROUP := "StudentCenterCafe"
## The posts: a pair every two boulevard bays, from the east end.
const POST_STEP := 6.4
## Along the back wall (west, east): Cafe Juan's three bays of glass and its way in, the courtyard gate. The
## cafe's room goes back to CAFE_BACK, up to CAFE_TOP, in the Main Building's north wing (areas/djdn.gd).
const CAFE := Vector2(-131.9, -119.9)
const CAFE_DOOR := Vector2(-119.5, -115.1)
const CAFE_SILL := 0.62
const CAFE_BACK := 91.6
const CAFE_TOP := 3.62
const COURTYARD := Vector2(-107.1, -104.1)
## The red dado's top, and the pattern's edges between the floor's plain red borders (z).
const DADO := 0.86
const BORDER := Vector2(81.2, 87.55)
## The roof: its eave (z), its sheets' level at the eave and at the wall; the vault over Cafe Juan's door
## (x from, to), the level it springs from and its rise.
const EAVE := 79.5
const ROOF_FRONT := 3.62
const ROOF_BACK := 3.95
const VAULT := Vector2(-121.4, -112.9)
const VAULT_FOOT := 3.62
const VAULT_RISE := 1.55
## The study tables: runs along the back wall (x east..west), their middle line, the chairs'.
const TABLE_RUNS: Array[Vector2] = [Vector2(-93.0, -102.6), Vector2(-108.4, -112.0), Vector2(-126.4, -148.0)]
const TABLE_Z := 86.6
const CHAIR_Z := 85.82
const TABLE := 1.2
## At the rail: the sink, and the west end's red bench. The iron tables.
const SINK := Rect2(-138.3, 81.52, 1.5, 0.62)
const BENCH := Rect2(-155.3, 81.5, 4.6, 0.46)
const IRON_TABLES: Array[Vector2] = [Vector2(-154.15, 83.9), Vector2(-151.85, 85.25), Vector2(-149.55, 83.65)]
## Cafe Juan's potted arecas along the foot of its first bay, and the potted lady palms further on.
const PALM_POTS: Array[Vector2] = [Vector2(-120.1, 87.55), Vector2(-120.95, 87.6), Vector2(-121.8, 87.55), Vector2(-122.65, 87.6), Vector2(-123.5, 87.6)]
const WALL_POTS: Array[Vector2] = [Vector2(-125.6, 87.7), Vector2(-141.6, 87.65), Vector2(-149.2, 87.6), Vector2(-108.0, 87.7), Vector2(-103.3, 87.7)]
## The bench on the brick, against the hedge.
const BRICK_BENCH := Rect2(-165.0, 87.55, 1.9, 0.5)
## Props on the floor (rects, x0, z0, size): the pots, the desks' back row, the chair stacks, the pigeonholes,
## the closet, the teal seats, the screen, the BDO machine, the dispenser, the iron tables, the drinking
## fountain, the lockers; on the brick the bench and the two chairs.
const PROPS: Array[Rect2] = [Rect2(-123.8, 87.3, 4.0, 0.5), Rect2(-131.9, 87.0, 5.6, 0.9), Rect2(-135.0, 87.4, 2.2, 0.5),
	Rect2(-139.0, 87.6, 2.6, 0.4), Rect2(-141.2, 87.15, 1.9, 0.8), Rect2(-146.6, 87.4, 2.6, 0.5), Rect2(-151.4, 87.5, 1.7, 0.4),
	Rect2(-154.5, 86.95, 1.4, 1.0), Rect2(-155.75, 87.45, 0.5, 0.5),
	Rect2(-154.9, 83.5, 1.5, 0.8), Rect2(-152.6, 84.85, 1.5, 0.8), Rect2(-150.3, 83.25, 1.5, 0.8),
	SINK, BENCH, Rect2(-133.45, 81.5, 0.45, 0.45), Rect2(-100.25, 87.45, 1.4, 0.5),
	BRICK_BENCH, Rect2(-158.3, 86.9, 0.4, 0.4), Rect2(-159.8, 86.55, 0.4, 0.4)]
## The brick apron past the west end: its outer edge, and where it meets the fountain's apron.
const BRICK_WEST := -166.0
const BRICK_SOUTH := 74.5
const BRICK_BACK := 88.2
## The gap in the apron's west hedge (z) where the zebra crosses the Main Building's drive to the
## flag circle (areas/djdn.gd).
const HEDGE_GAP := Vector2(85.8, 88.2)
const FOUNTAIN := Vector2(-165.6, 64.6)
const APRON := 11.5
const WALKS_END := -157.5
const BRICK_Y := -0.04
## The ring of courses laid in the brick, and the garden's fence along its south side: its line (z) and the
## urns on it (x, from the building west).
const RING := Vector2(-160.2, 82.2)
const FENCE_Z := 88.5
const FENCE_URNS: Array[float] = [-157.35, -158.95, -160.55, -162.15]
## The vine arch where the brick meets the fountain's circle: its two feet (x) and its line (z).
const ARCH := Vector2(-161.3, -158.4)
const ARCH_Z := 75.4
## What aps.gd fades out of the way (roof_hidden says when), besides the arcade's roof.
const ARCH_GROUP := "StudentCenterArch"
const FADES: Array[String] = [ARCH_GROUP]
const ARCH_GREENS: Array[Color] = [Color("2a4220"), Color("41632a"), Color("5f8536"), Color("84a848"), Color("adc766")]
## A shade tree on the brick apron, and one on the lawn at the east end.
const TREE_WEST := Vector2(-162.4, 84.6)
const TREE_EAST := Vector2(-87.0, 84.4)

static func in_opening(x: float) -> bool:
	for opening in OPENINGS:
		if x >= opening.x and x <= opening.y:
			return true
	return false

## Under the arcade's roof (x along it, z from the planter to the back wall).
static func in_arcade(x: float, z: float) -> bool:
	return x >= WEST and x <= EAST - 0.25 and z >= FACE and z <= WALL - 0.2

## The brick apron: west of the arcade, and down beside the walks' west end to the fountain's
## round apron (that part of it is the boulevard's).
static func on_brick(x: float, z: float) -> bool:
	if x < BRICK_WEST or x >= WEST or z > BRICK_BACK:
		return false
	if z >= FACE:
		return true
	return x < WALKS_END and z >= BRICK_SOUTH and Vector2(x, z).distance_to(FOUNTAIN) > APRON

static func walkable(x: float, z: float) -> bool:
	return in_arcade(x, z) or on_brick(x, z)

static func blocked(x: float, z: float) -> bool:
	if not walkable(x, z):
		return false
	if in_arcade(x, z) and z < INNER and not in_opening(x):
		return true # the planter and its rail
	if absf(x - TREE_WEST.x) < 0.7 and absf(z - TREE_WEST.y) < 0.7:
		return true
	for run in TABLE_RUNS:
		if x <= run.x + 0.1 and x >= run.y - 0.1 and z > CHAIR_Z - 0.32 and z < TABLE_Z + 0.4:
			return true
	for prop in PROPS:
		if prop.grow(0.2).has_point(Vector2(x, z)):
			return true
	return absf(z - ARCH_Z) < 0.4 and (absf(x - ARCH.x) < 0.25 or absf(x - ARCH.y) < 0.25)

## The space the rain stays out of (Atmosphere.shelter): under the arcade's roof, to 1.4 m over its vault (the roof
## fades, and drops still over it would show before the wall; they also fall 0.6 m into the space before they
## go), and back through Cafe Juan's room.
static func roofed() -> AABB:
	return AABB(Vector3(WEST, -0.5, EAVE), Vector3(EAST - WEST, VAULT_FOOT + VAULT_RISE + 1.9, CAFE_BACK - EAVE))

## Whether a fade group stands between the camera and a student at x, z: the arch, seen from the fountain
## (as high as it is, it covers the 8 m behind it).
static func roof_hidden(_group: String, x: float, z: float) -> bool:
	return x > ARCH.x - 2.6 and x < ARCH.y + 2.6 and z > ARCH_Z - 0.6 and z < ARCH_Z + 8.4

static func floor_height(x: float, z: float) -> float:
	if in_arcade(x, z):
		return FLOOR_Y
	if on_brick(x, z):
		return BRICK_Y
	return NAN

## How far the camera's boulevard view (facing south) stays on: across the arcade and the
## brick apron, where the boulevard's own view_for has stopped.
static func view_for(x: float, z: float) -> float:
	return smoothstep(BRICK_WEST - 1.5, BRICK_WEST, x) * (1.0 - smoothstep(EAST + 0.2, EAST + 1.2, x)) \
		* smoothstep(FACE - 0.6, FACE, z) * (1.0 - smoothstep(BACK, BACK + 0.5, z))

## 1 under the arcade's roof, past the planter's line; it rises across the opening's last
## metre and the roof's ends, so walking in glides the camera into the cutaway.
static func covered_for(x: float, z: float) -> float:
	var along := smoothstep(WEST - 0.4, WEST + 0.4, x) * (1.0 - smoothstep(EAST - 0.8, EAST, x))
	return along * smoothstep(FACE + 0.4, INNER - 0.1, z) * (1.0 - smoothstep(WALL, WALL + 0.3, z))

## The posts' x: every POST_STEP from the east end, none in an opening.
static func posts() -> Array[float]:
	var at: Array[float] = []
	var x := EAST - 0.5
	while x > WEST + 0.3:
		if not in_opening(x - 0.3) and not in_opening(x + 0.3):
			at.append(x)
		x -= POST_STEP
	at.append(WEST + 0.25)
	return at

## The runs of x from east to west along the planter that are not openings.
static func runs(east: float, west: float) -> Array:
	var made := []
	var x0 := east
	for opening in OPENINGS:
		if x0 - opening.y > 0.2:
			made.append([x0, opening.y])
		x0 = opening.x
	if x0 - west > 0.2:
		made.append([x0, west])
	return made

var w: RefCounted
var kit: Kit

func build(world_builder: RefCounted) -> void:
	w = world_builder
	w._flush()
	kit = Kit.new(w)
	_floor()
	_planter()
	_back_wall()
	_cafe_front()
	_courtyard_gate()
	_offices()
	_along_the_wall()
	_desks()
	_west_end()
	_by_the_rail()
	_brick()
	_garden_edge()
	w._flush()
	_planting()
	w._flush()
	# What stands between the camera and the student, each in a node of its own: aps.gd fades the roof while
	# the student is under it (its shadow stays), the arch while they are behind it.
	kit.grouped(ARCH_GROUP, _vine_arch)
	kit.grouped(CAFE_GROUP, _cafe_room)
	kit.grouped(ROOF_GROUP, _roof)
	kit.grouped(FRONT_GROUP, _front)
	# Daylight fill under the roof, on at every hour while the student is in (the gym's
	# inside lights' way); the night lamps are the roof's own.
	var lights := Node3D.new()
	lights.name = LIGHTS_GROUP
	lights.visible = false
	w.root.add_child(lights)
	var x := EAST - 3.2
	while x > WEST:
		var light := OmniLight3D.new()
		light.light_color = Color("fff1dc")
		light.light_energy = 0.95
		light.omni_range = 7.0
		light.omni_attenuation = 1.2
		light.position = Vector3(x, 2.6, MIDDLE)
		lights.add_child(light)
		x -= POST_STEP
	# Cafe Juan's lamps, lit all day in its dark room.
	for at in [-129.6, -125.9, -122.2, -117.2]:
		var light := OmniLight3D.new()
		light.light_color = Color("ffb566")
		light.light_energy = 1.5
		light.omni_range = 3.9
		light.position = Vector3(at, 2.35, 89.9)
		lights.add_child(light)

# --- Helpers ------------------------------------------------------------------------------

func _plain(color: String) -> Material:
	return w.material("plain", Color(color))

## A sign facing the arcade (towards -z, the boulevard), text on a board.
func _sign(text: String, at: Vector3, size: Vector2, board: Color, ink: Color) -> void:
	w.box(Vector3(size.x, size.y, 0.05), at, w.material("plain", board))
	var label: Label3D = w.panel(text, at + Vector3(0, 0, -0.035), size.x * 0.9, size.y * 0.8, ink)
	label.rotation.y = PI
	label.double_sided = false

# --- The floor, the planter and the rail -----------------------------------------------------

## The terracotta floor: its chains of circles between plain red borders, and at each opening the step's
## two strips of ribbed granite with a red one between them.
func _floor() -> void:
	var red: Material = w.worn("floor", Color("b0513f"))
	kit.block(WEST, EAST, FLOOR_Y - 0.3, FLOOR_Y, BORDER.x, BORDER.y, w.worn("circles"))
	kit.block(WEST, EAST, FLOOR_Y - 0.3, FLOOR_Y, FACE + 0.02, BORDER.x, red)
	kit.block(WEST, EAST, FLOOR_Y - 0.3, FLOOR_Y, BORDER.y, WALL, red)
	kit.block(WEST - 0.02, WEST + 0.35, FLOOR_Y - 0.2, FLOOR_Y + 0.004, BORDER.x, BORDER.y, red)
	var granite: Material = w.worn("washed", Color("85827e"))
	for opening in OPENINGS:
		kit.block(opening.x, opening.y, FLOOR_Y - 0.25, FLOOR_Y + 0.005, FACE, FACE + 0.2, granite)
		kit.block(opening.x, opening.y, FLOOR_Y - 0.25, FLOOR_Y + 0.005, FACE + 0.32, FACE + 0.52, granite)
	kit.block(WEST - 0.14, WEST - 0.02, -0.2, FLOOR_Y + 0.005, INNER, WALL, granite)

## The planter along the open side: 60 cm red tiles with joints under a darker coping, soil on top, broken at
## each opening (the lady palms are planted in _planting).
func _planter() -> void:
	var tiles: Array[Material] = [w.material("stucco", Color("b4553f")), w.material("stucco", Color("aa4d39")), w.material("stucco", Color("bd5f48"))]
	var joint: Material = w.material("stucco", Color("7c3527"))
	var coping: Material = w.worn("plain", Color("9c4635"))
	var soil: Material = w.material("dirt", Color("6d5c46"))
	var mid := (PLANTER.x + PLANTER.y) / 2.0
	var k := 0
	for run in runs(EAST, WEST):
		var x0: float = run[0]
		var x1: float = run[1]
		kit.block(x1 + 0.01, x0 - 0.01, 0.0, 0.7, PLANTER.x + 0.01, PLANTER.y - 0.01, joint)
		var count := maxi(1, roundi((x0 - x1) / 0.6))
		var wide := (x0 - x1) / count
		for i in count:
			kit.piece(Vector3(snappedf(wide - 0.012, 0.001), 0.688, PLANTER.y - PLANTER.x), Vector3(x0 - wide * (i + 0.5), 0.35, mid), tiles[(i * 5 + k) % 3])
		kit.block(x1 - 0.02, x0 + 0.02, 0.7, 0.75, PLANTER.x - 0.03, PLANTER.y + 0.03, coping)
		kit.block(x1 + 0.09, x0 - 0.09, 0.74, 0.765, PLANTER.x + 0.08, PLANTER.y - 0.08, soil)
		k += 1

## Everything along the open side that fades with the roof.
func _front() -> void:
	_rail()
	_posts()
	var red: Material = w.material("floor", Color("b0513f"))
	kit.block(BENCH.position.x, BENCH.end.x, FLOOR_Y, FLOOR_Y + 0.92, BENCH.position.y - 0.1, BENCH.position.y, red)
	kit.block(BENCH.position.x - 0.02, BENCH.end.x + 0.02, FLOOR_Y + 0.92, FLOOR_Y + 0.96, BENCH.position.y - 0.12, BENCH.position.y + 0.02, w.worn("plain", Color("a5523c")))
	w._flush()
	var random := RandomNumberGenerator.new()
	random.seed = 2600
	var ladies := []
	for run in runs(EAST, WEST):
		var x: float = run[0] - 0.35
		while x > run[1] + 0.25:
			ladies.append([Vector3(x, 0.75, (PLANTER.x + PLANTER.y) / 2.0 + random.randf_range(-0.1, 0.1)), random.randf_range(0.75, 1.15)])
			x -= random.randf_range(0.5, 0.64)
	kit.lady_palms(ladies, 2601)

## The rail on the planter's inner edge, in lengths of about 3.2 m that nearly meet: black steel posts in
## pairs at the joins, two black rails, a stainless top rail with round ends.
func _rail() -> void:
	var black: Material = _plain("26282a")
	var steel: Material = w.material("metal", Color("e6e9e8"))
	var z := PLANTER.y + 0.09
	for run in runs(EAST, WEST):
		var x0: float = run[0] - 0.08
		var x1: float = run[1] + 0.08
		var lengths := maxi(1, roundi((x0 - x1) / 3.2))
		var long := (x0 - x1) / lengths
		for i in lengths:
			var a := x0 - long * i - 0.05
			var b := x0 - long * (i + 1) + 0.05
			for x in [a - 0.08, (a + b) / 2.0, b + 0.08]:
				kit.piece(Vector3(0.05, 1.0, 0.05), Vector3(x, FLOOR_Y + 0.5, z), black)
			for y in [0.4, 0.7]:
				kit.piece(Vector3(snappedf(a - b - 0.16, 0.01), 0.035, 0.035), Vector3((a + b) / 2.0, FLOOR_Y + y, z), black)
			kit.cylinder(0.038, a - b, Vector3((a + b) / 2.0, FLOOR_Y + 1.03, z), steel, 8, -1.0, Basis(Vector3.BACK, PI / 2.0))

# --- The posts and the roof -------------------------------------------------------------------

## A drain pipe down a post: round, with its couplings and straps, and the elbow out to the gutter.
func _pipe(x: float, z: float, radius: float, made: Material) -> void:
	kit.cylinder(radius, CEILING - 0.3 - FLOOR_Y, Vector3(x, (CEILING - 0.3 + FLOOR_Y) / 2.0, z), made, 8)
	for y in [0.45, 1.6, CEILING - 0.36]:
		kit.cylinder(radius * 1.25, 0.1, Vector3(x, y, z), made, 8)
	kit.cylinder(radius, 1.05, Vector3(x, CEILING - 0.27, z - 0.5), made, 8, -1.0, Basis(Vector3.RIGHT, PI / 2.0))
	kit.cylinder(radius * 1.25, 0.1, Vector3(x, CEILING - 0.27, z - 0.78), made, 8, -1.0, Basis(Vector3.RIGHT, PI / 2.0))
	kit.piece(Vector3(radius * 2.6, 0.04, radius * 2.6), Vector3(x, 1.95, z), _plain("3b3d3e"))

## The slim cream steel posts on the planter's line, bolted to concrete stubs, each with its cream drain; by
## the openings an orange one.
func _posts() -> void:
	var cream: Material = _plain("ece2c6")
	var web: Material = _plain("cfc3a2")
	var stub: Material = w.material("concrete", Color("d9d3c2"))
	var pipe: Material = _plain("e9dfc3")
	var orange: Material = _plain("d4712c")
	var height := CEILING - FLOOR_Y
	for x in posts():
		kit.piece(Vector3(0.3, 0.3, 0.34), Vector3(x, FLOOR_Y + 0.15, POST_Z), stub)
		kit.piece(Vector3(0.22, 0.03, 0.26), Vector3(x, FLOOR_Y + 0.315, POST_Z), web)
		for side in [-1.0, 1.0]:
			kit.piece(Vector3(0.035, height - 0.3, 0.2), Vector3(x + side * 0.075, FLOOR_Y + 0.3 + (height - 0.3) / 2.0, POST_Z), cream)
		kit.piece(Vector3(0.12, height - 0.3, 0.13), Vector3(x, FLOOR_Y + 0.3 + (height - 0.3) / 2.0, POST_Z), web)
		var by_opening := in_opening(x - 1.8) or in_opening(x + 1.8)
		_pipe(x + 0.2, POST_Z, 0.05, pipe)
		if by_opening:
			_pipe(x - 0.21, POST_Z - 0.03, 0.062, orange)

## The roof, in two lengths either side of the vault over Cafe Juan's door: a ceiling of white 60 cm tiles in
## its grid with old light panels, bare concrete under the eave, blue-grey beams across; over it long pale
## sheets with leaves on them, a gutter along the open side.
func _roof() -> void:
	var tiles: Material = w.material("slab", Color("f4efe6"))
	var eave: Material = w.material("concrete", Color("d8d2c4"))
	var fascia: Material = w.material("stucco", Color("eee7d2"))
	var gutter: Material = _plain("d5cfbd")
	var beam: Material = _plain("56646b")
	var sheets: Array[Material] = [w.material("whitesheet"), w.material("whitesheet", Color("f3f0ea")), w.material("whitesheet", Color("fbf6ea"))]
	var lean := atan2(ROOF_BACK - ROOF_FRONT, BACK - EAVE)
	var across := (BACK - EAVE) / cos(lean)
	for part: Vector2 in [Vector2(VAULT.y, EAST), Vector2(WEST, VAULT.x)]:
		kit.block(part.x, part.y, CEILING, CEILING + 0.05, PLANTER.y, WALL, tiles)
		kit.block(part.x, part.y, CEILING + 0.02, CEILING + 0.14, EAVE, PLANTER.y, eave)
		kit.block(part.x, part.y, CEILING + 0.05, CEILING + 0.22, PLANTER.y, BACK, eave)
		kit.block(part.x - 0.05, part.y + 0.05, CEILING - 0.04, CEILING + 0.3, EAVE - 0.08, EAVE, fascia)
		kit.block(part.x - 0.08, part.y + 0.08, CEILING + 0.14, CEILING + 0.27, EAVE - 0.24, EAVE - 0.08, gutter)
		for end in [part.x, part.y]:
			kit.block(end - 0.05, end + 0.05, CEILING - 0.02, CEILING + 0.34, EAVE, BACK, fascia)
		var east: float = part.y + 0.12
		var n := 0
		while east > part.x:
			var west := maxf(east - 8.4, part.x - 0.12)
			if west - part.x < 2.0:
				west = part.x - 0.12
			w.box(Vector3(snappedf(east - west, 0.01), 0.035, across), Vector3((east + west) / 2.0, (ROOF_FRONT + ROOF_BACK) / 2.0 + (0.014 if n % 2 else 0.0), (EAVE + BACK) / 2.0), sheets[n % 3], 0.0, -lean)
			east = west
			n += 1
	for x in [-99.0, -135.2, -148.9]:
		kit.block(x - 0.16, x + 0.16, CEILING - 0.34, CEILING, PLANTER.y, WALL, beam)
	_vault()
	# The TV hung under the west beam, facing east down the arcade.
	kit.block(-148.72, -148.66, CEILING - 0.6, CEILING - 0.3, 83.7, 83.76, beam)
	kit.block(-148.74, -148.64, CEILING - 1.2, CEILING - 0.58, 83.2, 84.25, _plain("1c1d1f"))
	# The fans and the light panels, one of each every two bays.
	var hub: Material = _plain("f1efe8")
	var panel: Material = w.glow(Color("fff3dc"), 0.18, 2.4)
	var x := EAST - 3.4
	var k := 0
	while x > WEST + 1.0:
		if x < VAULT.x - 0.8 or x > VAULT.y + 0.8:
			var fan := Vector3(x, CEILING, 83.6)
			kit.cylinder(0.07, 0.08, fan + Vector3(0, -0.04, 0), hub, 10)
			kit.cylinder(0.018, 0.4, fan + Vector3(0, -0.22, 0), hub, 6)
			kit.cylinder(0.13, 0.13, fan + Vector3(0, -0.47, 0), hub, 12, 0.09)
			for i in 3:
				var a := i * TAU / 3.0 + k * 0.7
				kit.piece(Vector3(0.6, 0.015, 0.13), fan + Vector3(cos(a) * 0.42, -0.45, -sin(a) * 0.42), hub, a)
			kit.piece(Vector3(1.17, 0.03, 0.57), Vector3(x + 1.6, CEILING - 0.005, 85.8), panel)
			if k % 2 == 0:
				w._omni(Vector3(x + 1.6, CEILING - 0.4, 84.8), Color("ffd49a"), 1.1, 6.0)
		x -= POST_STEP
		k += 1
	var random := RandomNumberGenerator.new()
	random.seed = 2950
	var fallen: Array[Vector3] = []
	for i in 190:
		var at := Vector2(random.randf_range(WEST + 0.3, EAST - 0.3), EAVE + 0.15 + (BACK - EAVE - 0.3) * pow(random.randf(), 1.8))
		if at.x < VAULT.x - 0.3 or at.x > VAULT.y + 0.3:
			fallen.append(Vector3(at.x, lerpf(ROOF_FRONT, ROOF_BACK, (at.y - EAVE) / (BACK - EAVE)) + 0.04, at.y))
	w._litter(fallen, 2951)

## The arched sheets on steel trusses over the way in to Cafe Juan, and the black corrugated boards that
## close the two flat ceilings beside it.
func _vault() -> void:
	var sheet: Material = w.material("whitesheet", Color("dfe5e4"))
	var steel := Color("6d7270")
	var middle := (VAULT.x + VAULT.y) / 2.0
	var half := (VAULT.y - VAULT.x) / 2.0 + 0.15
	var point := func(t: float) -> Vector3:
		return Vector3(middle - cos(PI * t) * half, VAULT_FOOT + sin(PI * t) * VAULT_RISE, 0.0)
	var pieces := 14
	for i in pieces:
		var a: Vector3 = point.call(float(i) / pieces)
		var b: Vector3 = point.call(float(i + 1) / pieces)
		var at := (a + b) / 2.0
		w.box(Vector3(BACK - EAVE + 0.3, 0.035, a.distance_to(b) + 0.03), Vector3(at.x, at.y + 0.1, (BACK + EAVE) / 2.0 - 0.15), sheet, PI / 2.0, -atan2(b.y - a.y, b.x - a.x))
	for z in [EAVE + 0.05, 82.3, 85.0, 87.7]:
		for i in 10:
			var a: Vector3 = point.call(i / 10.0) + Vector3(0, 0, z)
			var b: Vector3 = point.call((i + 1) / 10.0) + Vector3(0, 0, z)
			w.rod(a, b, 0.035, steel)
			var low := Vector3(lerpf(VAULT.x, VAULT.y, clampf((i + 0.5) / 10.0, 0.0, 1.0)), VAULT_FOOT + 0.02, z)
			w.rod(low, a, 0.018, steel)
			w.rod(low, b, 0.018, steel)
		w.rod(Vector3(VAULT.x, VAULT_FOOT + 0.02, z), Vector3(VAULT.y, VAULT_FOOT + 0.02, z), 0.03, steel)
	var board: Material = w.material("ribbed", Color("3a3f42"))
	for x in [VAULT.x + 0.08, VAULT.y - 0.08]:
		kit.block(x - 0.03, x + 0.03, CEILING - 0.12, VAULT_FOOT + 0.12, EAVE, WALL, board)

# --- The back wall --------------------------------------------------------------------------

## The Main Building's ground floor, seen from the arcade: old cream paint over a red tiled dado, shallow
## piers, a moulding under the ceiling; open at Cafe Juan's glass and door and at the courtyard gate.
func _back_wall() -> void:
	var cream: Material = w.material("stucco", Color("f3e2b2"))
	var pier: Material = w.material("stucco", Color("f7e9c0"))
	var dado: Material = w.material("floor", Color("a94a3a"))
	var cap: Material = w.material("stucco", Color("8a3a2c"))
	var top := CEILING + 0.34
	for part: Vector2 in [Vector2(COURTYARD.y, EAST), Vector2(CAFE_DOOR.y, COURTYARD.x), Vector2(WEST, CAFE.x)]:
		kit.block(part.x, part.y, 0.0, top, WALL, BACK, cream)
		kit.block(part.x, part.y, FLOOR_Y, DADO, WALL - 0.03, WALL, dado)
		kit.block(part.x, part.y, DADO, DADO + 0.04, WALL - 0.045, WALL, cap)
		kit.block(part.x, part.y, CEILING - 0.16, CEILING - 0.1, WALL - 0.04, WALL, pier)
	for x in [-90.0, -95.2, -99.7, -103.6, -107.7, -111.6, -114.7, -132.3, -136.0, -141.4, -149.2, -152.6, -155.9]:
		kit.block(x - 0.2, x + 0.2, DADO + 0.04, CEILING, WALL - 0.09, WALL, pier)
		kit.block(x - 0.2, x + 0.2, FLOOR_Y, DADO + 0.04, WALL - 0.11, WALL, dado)
	# Over the openings the wall carries on above their heads.
	kit.block(COURTYARD.x, COURTYARD.y, 2.75, top, WALL, BACK, cream)
	kit.block(CAFE.x, CAFE_DOOR.y, CEILING - 0.1, top, WALL, BACK, cream)

## Cafe Juan's glass: three bays between cream piers over the red dado, each a white frame with a row of
## small panes over three tall ones. You see the room through it (_cafe_room).
func _cafe_front() -> void:
	var white: Material = _plain("f3f2ec")
	var pier: Material = w.material("stucco", Color("f7e3a8"))
	var dado: Material = w.material("floor", Color("a94a3a"))
	kit.block(CAFE.x, CAFE.y, 0.0, CAFE_SILL, WALL, BACK, dado)
	var pane: StandardMaterial3D = w.material("plain", Color(0.72, 0.82, 0.84, 0.13)).duplicate()
	pane.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var streak: StandardMaterial3D = pane.duplicate()
	streak.albedo_color = Color(0.92, 0.96, 0.95, 0.13)
	var bay := (CAFE.y - CAFE.x) / 3.0
	for i in 4:
		var x := CAFE.x + bay * i
		kit.block(x - 0.27, x + 0.27, CAFE_SILL, CEILING, WALL - 0.06, BACK, pier)
		kit.block(x - 0.27, x + 0.27, FLOOR_Y, CAFE_SILL, WALL - 0.08, WALL, dado)
	for i in 3:
		var a := CAFE.x + bay * i + 0.27
		var b := CAFE.x + bay * (i + 1) - 0.27
		var head := CEILING - 0.1
		var transom := head - 0.55
		for k in 4:
			var x := lerpf(a + 0.035, b - 0.035, k / 3.0)
			kit.block(x - 0.035, x + 0.035, CAFE_SILL, head, WALL + 0.02, WALL + 0.1, white)
		for y in [CAFE_SILL + 0.035, transom, head - 0.03]:
			kit.block(a, b, y - 0.035, y + 0.035, WALL + 0.015, WALL + 0.105, white)
		kit.block(a - 0.04, b + 0.04, CAFE_SILL - 0.05, CAFE_SILL, WALL - 0.07, WALL + 0.1, white)
		kit.block(a, b, CAFE_SILL, head, WALL + 0.055, WALL + 0.06, pane)
		# The boulevard's light lying across the panes.
		for k in 3:
			var x := lerpf(a, b, (k + 0.45) / 3.0)
			for sheen: Vector3 in [Vector3(-0.1, 0.17, 1.62), Vector3(0.17, 0.05, 1.62)]: # (from the middle, how wide, how tall)
				var slant := PackedVector2Array([Vector2(sheen.x - 0.28, 0.0), Vector2(sheen.x - 0.28 + sheen.y, 0.0), Vector2(sheen.x + 0.28 + sheen.y, sheen.z), Vector2(sheen.x + 0.28, sheen.z)])
				kit.prism(slant, 0.004, Vector3(x, CAFE_SILL + 0.08, WALL + 0.05), streak)

## The room behind the glass, three metres of it, in the Main Building's north wing (Djdn._masses leaves it
## open): plank floor, dark walls with a lit shelf, tall tables with steel stools, lamps of bare bulbs. Then the
## way in: two concrete steps, black slatted gates standing open, slats overhead, the counter, a grey wall and
## the pale stone one, and the carved sign hanging in front.
func _cafe_room() -> void:
	var dark: Material = _plain("2b2826")
	var grey: Material = w.material("stucco", Color("7d7e7f"))
	var planks: Material = w.material("wood", Color("b08a66"))
	var split := CAFE.y + 0.1
	kit.block(CAFE.x, split, 0.0, FLOOR_Y + 0.05, BACK, CAFE_BACK, w.material("wood", Color("b48a68")))
	kit.block(CAFE.x, split, 0.0, CEILING + 0.2, CAFE_BACK - 0.08, CAFE_BACK - 0.01, planks)
	kit.block(CAFE.x, CAFE_DOOR.y, CEILING + 0.02, CEILING + 0.25, BACK, CAFE_BACK, dark)
	kit.block(CAFE.x - 0.02, CAFE.x + 0.1, 0.0, CEILING + 0.1, BACK, CAFE_BACK, grey)
	kit.block(split - 0.1, split, 0.0, CEILING + 0.1, BACK + 0.9, CAFE_BACK, grey)
	# The back wall: a lit shelf of cups and jars, framed pictures, a chalk board.
	var warm: Material = w.glow(Color("e8a355"), 0.45, 1.5)
	kit.block(CAFE.x + 0.6, split - 0.7, 2.44, 2.5, CAFE_BACK - 0.16, CAFE_BACK - 0.08, warm)
	kit.block(CAFE.x + 0.5, split - 0.6, 2.05, 2.1, CAFE_BACK - 0.34, CAFE_BACK - 0.08, _plain("4b3a2e"))
	var jars: Array[String] = ["d8d2c2", "a4573c", "5f7a52", "c99a4b", "8c8f92"]
	for k in 24:
		var tall := 0.12 + 0.05 * (k * 7 % 4)
		kit.piece(Vector3(0.12, tall, 0.12), Vector3(CAFE.x + 0.8 + k * 0.45, 2.1 + tall / 2.0, CAFE_BACK - 0.22), _plain(jars[k * 3 % 5]))
	for k in 5:
		var x := CAFE.x + 1.5 + k * 2.3
		kit.piece(Vector3(0.95, 0.62, 0.04), Vector3(x, 1.45, CAFE_BACK - 0.1), _plain("c9b48c" if k % 2 else "1f2422"))
		kit.piece(Vector3(0.8, 0.48, 0.02), Vector3(x, 1.45, CAFE_BACK - 0.13), _plain("7b8f7a" if k % 2 else "39423e"))
	var top: Material = _plain("ddd6c6")
	var steel: Material = w.material("metal", Color("d5dadc"))
	for k in 5:
		var x := CAFE.x + 1.35 + k * 2.35
		var at := Vector3(x, FLOOR_Y + 0.05, 89.25 + 0.75 * (k % 2))
		kit.piece(Vector3(1.25, 0.05, 0.62), at + Vector3(0, 0.98, 0), top)
		for side in [-0.52, 0.52]:
			kit.piece(Vector3(0.05, 0.96, 0.5), at + Vector3(side, 0.48, 0), steel)
		for side in [-0.36, 0.36]:
			for z in [-0.5, 0.5]:
				kit.cylinder(0.15, 0.04, at + Vector3(side, 0.68, z), steel, 8)
				kit.cylinder(0.16, 0.66, at + Vector3(side, 0.33, z), _plain("8d9496"), 6, 0.09)
	var brass := Color("8a6a36")
	var bulb: Material = w.glow(Color("ffcf78"), 1.7, 3.2)
	for k in 4:
		var hub := Vector3(CAFE.x + 1.6 + k * 2.95, 2.55, 89.5 + 0.4 * (k % 2))
		w.rod(hub, Vector3(hub.x, CEILING + 0.02, hub.z), 0.014, brass)
		for i in 7:
			var a := TAU * i / 7.0 + k
			var tip := hub + Vector3(cos(a) * 0.42, 0.1 * sin(a * 2.0), sin(a) * 0.36)
			w.rod(hub, tip, 0.01, brass)
			kit.piece(Vector3(0.075, 0.09, 0.075), tip, bulb)
		if k % 2 == 0:
			w._omni(hub + Vector3(0.8, -0.35, -0.2), Color("ffb765"), 1.5, 4.5)
	# The way in.
	var east := CAFE_DOOR.y
	var west := split
	var step: Material = w.worn("washed", Color("cfc6b4"))
	kit.block(west - 0.1, east + 0.12, FLOOR_Y - 0.1, FLOOR_Y + 0.13, WALL - 0.42, WALL, step)
	kit.block(west, east, 0.0, FLOOR_Y + 0.26, WALL, BACK, step)
	kit.block(west, east, 0.0, FLOOR_Y + 0.255, BACK, CAFE_BACK, w.worn("slate", Color("b9bcc0"))) # (plain slate goes wet in the rain)
	kit.block(west, east, 0.0, CEILING + 0.1, CAFE_BACK - 0.08, CAFE_BACK - 0.01, w.material("ledge", Color("e9e4d8")))
	kit.block(west, west + 1.5, 0.0, CEILING + 0.1, CAFE_BACK - 0.5, CAFE_BACK - 0.08, grey)
	kit.block(west + 0.45, west + 1.15, FLOOR_Y + 0.25, 2.35, CAFE_BACK - 0.53, CAFE_BACK - 0.49, dark)
	kit.block(west + 1.3, west + 3.0, FLOOR_Y + 0.25, 1.3, 90.1, 90.6, w.material("wood", Color("5b2f28")))
	kit.block(west + 1.24, west + 3.06, 1.3, 1.36, 90.04, 90.66, dark)
	for z in 9:
		kit.block(west, east, CEILING - 0.42, CEILING - 0.35, BACK + 0.1 + z * 0.34, BACK + 0.2 + z * 0.34, dark)
	kit.block(west, east, CEILING - 0.04, CEILING, BACK, CAFE_BACK, w.glow(Color("cfdcdd"), 0.35, 0.05))
	var slats: Material = _plain("2f2c2b")
	for gate: Vector2 in [Vector2(east - 1.0, east - 0.12), Vector2(east - 1.95, east - 1.07), Vector2(west + 0.15, west + 0.95)]:
		var count := roundi((gate.y - gate.x) / 0.11)
		for k in count:
			kit.piece(Vector3(0.075, 1.0, 0.03), Vector3(gate.x + 0.055 + k * 0.11, FLOOR_Y + 0.8, WALL + 0.12), slats)
		for y in [0.4, 1.24]:
			kit.block(gate.x, gate.y, FLOOR_Y + y, FLOOR_Y + y + 0.05, WALL + 0.13, WALL + 0.17, slats)
	for x in [west + 0.06, east - 0.06]:
		kit.block(x - 0.07, x + 0.07, 0.0, CEILING - 0.1, WALL - 0.02, BACK, dark)
	_carved_sign(Vector3((west + east) / 2.0 + 0.15, CEILING - 0.74, WALL - 0.28))
	w._omni(Vector3((west + east) / 2.0, 2.5, WALL + 0.9), Color("ffc27c"), 1.2, 4.2)

## The carved terracotta sign: a board with a round medallion in its middle standing over its top edge, the
## seal's rings, leaves cut either side, the name across it.
func _carved_sign(at: Vector3) -> void:
	var clay: Material = w.material("stucco", Color("a85a3e"))
	var deep: Material = _plain("7d3d29")
	var lit: Material = _plain("c9785a")
	var facing := Basis(Vector3.RIGHT, PI / 2.0)
	kit.piece(Vector3(2.5, 0.62, 0.07), at, clay)
	kit.cylinder(0.47, 0.085, at + Vector3(0, 0.08, 0), clay, 24, -1.0, facing)
	kit.cylinder(0.41, 0.095, at + Vector3(0, 0.08, 0), deep, 24, -1.0, facing)
	kit.cylinder(0.37, 0.105, at + Vector3(0, 0.08, 0), clay, 24, -1.0, facing)
	kit.piece(Vector3(0.3, 0.09, 0.02), at + Vector3(0, 0.17, -0.06), lit)
	kit.piece(Vector3(0.18, 0.12, 0.02), at + Vector3(0, 0.26, -0.06), lit)
	for side in [-1.0, 1.0]:
		w.rod(at + Vector3(side * 0.95, 0.3, 0), at + Vector3(side * 0.95, 0.75, 0), 0.012, Color("2c2a28"))
		for k in 6:
			kit.piece(Vector3(0.11, 0.045, 0.02), at + Vector3(side * (0.58 + k * 0.1), 0.19 + 0.03 * (k % 2), -0.04), lit if k % 2 else deep)
	var label: Label3D = w.panel("CAFE JUAN", at + Vector3(0, -0.12, -0.075), 2.2, 0.48, Color("f3dcc0"))
	label.rotation.y = PI
	label.double_sided = false

## The courtyard gate: an opening through to the Main Building's passage and courtyard
## (Djdn.GATE_PASSAGE), the iron gate folded back against both jambs, the sign over it.
func _courtyard_gate() -> void:
	var x := (COURTYARD.x + COURTYARD.y) / 2.0
	var half := (COURTYARD.y - COURTYARD.x) / 2.0
	kit.block(COURTYARD.x, COURTYARD.y, FLOOR_Y - 0.1, FLOOR_Y + 0.012, WALL, BACK, w.worn("washed", Color("cfc6b4")))
	var jamb: Material = w.material("stucco", Color("e6d29d"))
	for side in [-1.0, 1.0]:
		kit.block(x + side * half, x + side * (half - 0.16), 0.0, 2.75, WALL - 0.05, BACK + 0.03, jamb)
		var inner: float = x + side * (half - 0.2)
		for k in 6:
			kit.bar(Vector3(inner - side * k * 0.1, FLOOR_Y + 0.05, WALL + 0.12), Vector3(inner - side * k * 0.1, FLOOR_Y + 2.3, WALL + 0.12), 0.012)
		for y in [0.12, 1.1, 2.2]:
			kit.bar(Vector3(inner, FLOOR_Y + y, WALL + 0.12), Vector3(inner - side * 0.5, FLOOR_Y + y, WALL + 0.12), 0.018)
	kit.block(COURTYARD.x - 0.1, COURTYARD.y + 0.1, 2.75, 2.83, WALL - 0.07, WALL, jamb)
	_sign("COURTYARD", Vector3(x, 3.03, WALL - 0.04), Vector2(2.3, 0.34), Color("efe3c4"), Color("5d3f30"))

## An office window: a dark timber frame, dark glass, and the folding steel grille over it.
func _grilled(x: float, width: float) -> void:
	w.framed_window(Vector3(x, 1.95, WALL), width, 1.45, Vector3(0, 0, -1), false, 2, Color("3a2f29"))
	var steel: Material = _plain("6c6761")
	var count := roundi(width / 0.17)
	for k in count + 1:
		kit.piece(Vector3(0.02, 1.44, 0.02), Vector3(x - width / 2.0 + width * k / count, 1.95, WALL - 0.16), steel)
	for y in [1.35, 1.95, 2.55]:
		kit.piece(Vector3(width, 0.03, 0.025), Vector3(x, y, WALL - 0.165), steel)

## An air conditioner in the wall: its box on a bracket, the louvres, the drip under it.
func _aircon(at: Vector3) -> void:
	kit.piece(Vector3(0.66, 0.42, 0.34), at + Vector3(0, 0, -0.17), _plain("ddd6c2"))
	kit.piece(Vector3(0.58, 0.34, 0.02), at + Vector3(0, 0, -0.345), _plain("4a4c4c"))
	for k in 5:
		kit.piece(Vector3(0.58, 0.02, 0.02), at + Vector3(0, -0.13 + k * 0.065, -0.36), _plain("b9b3a1"))
	w.streak(at + Vector3(0, -0.22, -0.004), 0.6, Vector3(0, 0, -1), 0.9)

## East of Cafe Juan's door: the offices either side of the courtyard gate (their front is not in the photos;
## built like the ones to the west), a notice board, lockers.
func _offices() -> void:
	for x in [-92.6, -97.45, -101.65, -110.0]:
		_grilled(x, 2.3 if x > -100.0 else 2.0)
	_aircon(Vector3(-94.4, 2.75, WALL))
	_aircon(Vector3(-112.9, 2.7, WALL))
	kit.piece(Vector3(1.15, 0.8, 0.05), Vector3(-113.2, 1.62, WALL - 0.03), w.material("wood", Color("b49a74")))
	kit.piece(Vector3(1.02, 0.67, 0.02), Vector3(-113.2, 1.62, WALL - 0.06), _plain("5d7f6a"))
	for k in 5:
		kit.piece(Vector3(0.17, 0.23, 0.01), Vector3(-113.58 + k * 0.19, 1.6 + 0.09 * (k % 2), WALL - 0.075), _plain(["f1eee2", "e8d9a0", "f1eee2", "d9b0a4", "f1eee2"][k]))
	var grey: Material = w.material("metal", Color("d9dcd6"))
	kit.block(-100.25, -98.85, FLOOR_Y, FLOOR_Y + 1.75, 87.45, 87.95, grey)
	for k in 4:
		kit.block(-100.23 + k * 0.35, -99.92 + k * 0.35, FLOOR_Y + 0.08, FLOOR_Y + 1.7, 87.435, 87.46, _plain("b4b9b6"))
		kit.block(-100.0 + k * 0.35, -99.96 + k * 0.35, FLOOR_Y + 0.85, FLOOR_Y + 0.97, 87.42, 87.44, _plain("4d5152"))

## West of Cafe Juan's glass, from the photos: stacks of black chairs, the red fire cabinet, glass-block vents
## over the pigeonholes, the cream closet, three grilled windows with a row of teal seats under them, the
## teal folding screen, the meter and its conduits.
func _along_the_wall() -> void:
	var black: Material = _plain("202226")
	for k in 4:
		var x := -133.05 - k * 0.55
		var count := 9 + (k * 5) % 4
		for i in count:
			kit.piece(Vector3(0.45, 0.035, 0.44), Vector3(x, FLOOR_Y + 0.42 + i * 0.075, 87.66), black)
			kit.piece(Vector3(0.42, 0.045, 0.03), Vector3(x, FLOOR_Y + 0.74 + i * 0.075, 87.86), black)
		for side in [-0.19, 0.19]:
			kit.piece(Vector3(0.035, 0.42, 0.4), Vector3(x + side, FLOOR_Y + 0.21, 87.66), black)
	kit.piece(Vector3(0.42, 0.85, 0.16), Vector3(-135.45, 1.75, WALL - 0.08), _plain("a92c2a"))
	kit.piece(Vector3(0.32, 0.6, 0.02), Vector3(-135.45, 1.8, WALL - 0.17), _plain("5a6a70"))
	var block: Material = _plain("aebfc0")
	for x in [-137.1, -138.6]:
		kit.piece(Vector3(1.1, 0.46, 0.03), Vector3(x, 2.65, WALL - 0.01), _plain("ddd3b4"))
		for i in 5:
			for j in 2:
				kit.piece(Vector3(0.19, 0.19, 0.03), Vector3(x - 0.42 + i * 0.21, 2.545 + j * 0.21, WALL - 0.03), block)
	# The pigeonholes.
	kit.block(-139.0, -136.4, FLOOR_Y, FLOOR_Y + 1.3, 87.62, 87.96, w.material("metal", Color("e3e4de")))
	for i in 8:
		for j in 4:
			kit.piece(Vector3(0.27, 0.25, 0.02), Vector3(-138.79 + i * 0.311, FLOOR_Y + 0.2 + j * 0.31, 87.615), _plain("6f7472"))
	# The closet, its louvred door.
	var cream: Material = w.material("stucco", Color("f1e3ba"))
	kit.block(-141.15, -139.3, FLOOR_Y, 2.35, 87.15, WALL, cream)
	kit.block(-140.75, -139.85, FLOOR_Y, 2.1, 87.12, 87.16, _plain("6b5140"))
	for k in 16:
		kit.block(-140.67, -139.93, FLOOR_Y + 0.18 + k * 0.11, FLOOR_Y + 0.23 + k * 0.11, 87.095, 87.125, _plain("8a6b54"))
	for x in [-142.75, -145.3, -147.85]:
		_grilled(x, 2.05)
	var teal: Material = _plain("4f7f86")
	kit.block(-146.6, -144.0, FLOOR_Y + 0.33, FLOOR_Y + 0.37, 87.55, 87.6, _plain("3a3d3e"))
	for k in 5:
		var x := -146.34 + k * 0.52
		kit.piece(Vector3(0.44, 0.04, 0.4), Vector3(x, FLOOR_Y + 0.42, 87.58), teal)
		kit.piece(Vector3(0.42, 0.34, 0.035), Vector3(x, FLOOR_Y + 0.65, 87.78), teal)
	for x in [-146.4, -144.2]:
		kit.piece(Vector3(0.05, 0.36, 0.42), Vector3(x, FLOOR_Y + 0.18, 87.6), _plain("3a3d3e"))
	for k in 3:
		kit.piece(Vector3(0.62, 1.75, 0.035), Vector3(-150.0 - k * 0.55, FLOOR_Y + 0.93, 87.68 + 0.09 * (k % 2)), w.material("plain", Color("4b8d90") if k % 2 else Color("437f84")), 0.32 if k % 2 else -0.32)
	kit.piece(Vector3(0.26, 0.36, 0.16), Vector3(-152.15, 2.3, WALL - 0.08), _plain("9aa09f"))
	kit.cylinder(0.09, 0.08, Vector3(-152.15, 2.36, WALL - 0.19), _plain("c9d2d2"), 10, -1.0, Basis(Vector3.RIGHT, PI / 2.0))
	for dx in [-0.07, 0.06]:
		w.rod(Vector3(-152.15 + dx, 2.5, WALL - 0.05), Vector3(-152.15 + dx, CEILING, WALL - 0.05), 0.016, Color("cfc8b2"))
	w.rod(Vector3(-152.1, 2.95, WALL - 0.04), Vector3(-142.0, 2.95, WALL - 0.04), 0.014, Color("d8cfb2"))

# --- Furniture --------------------------------------------------------------------------------

## The study desks: old cream tables with a board along their backs and scroll-cut boards between the places,
## in front of Cafe Juan's glass a second row back to back with the first. White monobloc chairs, a yellow
## one, and what students leave lying on the desks.
func _desks() -> void:
	var cream: Material = _plain("ebe4cf")
	var edge: Material = _plain("d8cfb5")
	var scroll := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.5, 0.0), Vector2(0.5, 0.08), Vector2(0.42, 0.13), Vector2(0.34, 0.14), Vector2(0.27, 0.2), Vector2(0.22, 0.31), Vector2(0.12, 0.36), Vector2(0.0, 0.36)])
	var top := FLOOR_Y + 0.74
	var k := 0
	for run in TABLE_RUNS:
		var x: float = run.x - TABLE / 2.0
		while x - TABLE / 2.0 >= run.y - 0.01:
			var sides := [-1.0, 1.0] if x < CAFE.y and x > CAFE.x + 0.5 else [-1.0]
			kit.piece(Vector3(TABLE - 0.02, 0.4, 0.03), Vector3(x, top + 0.2, TABLE_Z), cream)
			for side: float in sides:
				var z := TABLE_Z + side * 0.31
				kit.piece(Vector3(TABLE - 0.02, 0.035, 0.58), Vector3(x, top, z), cream)
				kit.piece(Vector3(TABLE - 0.1, 0.08, 0.02), Vector3(x, top - 0.055, z + side * 0.25), edge)
				for dx in [-0.52, 0.52]:
					kit.piece(Vector3(0.06, 0.72, 0.06), Vector3(x + dx, FLOOR_Y + 0.36, z + side * 0.22), cream)
					kit.piece(Vector3(0.04, 0.05, 0.44), Vector3(x + dx, FLOOR_Y + 0.17, z), edge)
				kit.prism(scroll, 0.03, Vector3(x - TABLE / 2.0, top + 0.02, TABLE_Z), cream, PI / 2.0 if side < 0.0 else -PI / 2.0)
				if posmod(k * 7 + int(side), 9) < 7:
					var chair: float = CHAIR_Z if side < 0.0 else 87.42
					_monobloc(Vector3(x + fmod(k * 0.13, 0.2) - 0.1, FLOOR_Y, chair), -side, _plain("d9b45a") if k == 19 else _plain("efeee8"))
			_left_behind(Vector3(x, top + 0.02, TABLE_Z - 0.3), k)
			x -= TABLE
			k += 1

## What is left on the desks, one letter a desk from the east end: a bag, a laptop, paper on a book, a tumbler.
const LEFT := "b-lt--p-b--tl-p--bt-l--pb-l-t"

func _left_behind(at: Vector3, k: int) -> void:
	var off := fmod(k * 0.37, 0.44) - 0.22
	var turn := fmod(k * 0.71, 0.6) - 0.3
	match LEFT[k % LEFT.length()]:
		"b":
			kit.piece(Vector3(0.32, 0.36, 0.2), at + Vector3(off, 0.18, 0.12), _plain(["23252b", "5b2230", "2c3f57"][k % 3]), turn)
			kit.piece(Vector3(0.22, 0.16, 0.05), at + Vector3(off, 0.13, 0.12) + Vector3(-sin(turn), 0, -cos(turn)) * 0.12, _plain(["30333b", "6d2c3b", "38506d"][k % 3]), turn)
		"l":
			kit.piece(Vector3(0.34, 0.015, 0.24), at + Vector3(off, 0.01, -0.02), _plain("a9adb0"))
			kit.piece(Vector3(0.34, 0.22, 0.012), at + Vector3(off, 0.12, 0.13), _plain("3c4148"))
		"p":
			kit.piece(Vector3(0.21, 0.008, 0.29), at + Vector3(off + 0.3, 0.004, -0.05), _plain("fbfaf4"), turn)
			kit.piece(Vector3(0.19, 0.03, 0.26), at + Vector3(off, 0.015, 0.0), _plain(["3f6a8c", "8a5a3a"][k % 2]), -turn)
		"t":
			kit.cylinder(0.04, 0.2, at + Vector3(off, 0.1, 0.12), _plain(["dc9aa6", "7fa9b5"][k % 2]), 8)

## A monobloc chair at `at`, its sitter looking along z by `way` (1 or -1).
func _monobloc(at: Vector3, way: float, made: Material) -> void:
	kit.piece(Vector3(0.43, 0.035, 0.42), at + Vector3(0, 0.44, 0), made)
	for x in [-0.19, 0.19]:
		kit.piece(Vector3(0.05, 0.44, 0.05), at + Vector3(x, 0.22, 0.18 * way), made)
		kit.piece(Vector3(0.05, 0.86, 0.045), at + Vector3(x, 0.43, -0.2 * way), made)
		kit.piece(Vector3(0.045, 0.03, 0.38), at + Vector3(x * 1.1, 0.65, -0.01 * way), made)
		kit.piece(Vector3(0.04, 0.2, 0.05), at + Vector3(x * 1.1, 0.55, 0.16 * way), made)
	kit.piece(Vector3(0.36, 0.09, 0.04), at + Vector3(0, 0.86, -0.21 * way), made)
	for x in [-0.1, 0.0, 0.1]:
		kit.piece(Vector3(0.055, 0.36, 0.02), at + Vector3(x, 0.64, -0.2 * way), made)

## An iron ice-cream-parlour chair, its back two loops of iron, its sitter looking along `way`.
func _iron_chair(at: Vector3, way: Vector2) -> void:
	var back := Vector3(-way.x, 0.0, -way.y).normalized()
	var side := Vector3(back.z, 0.0, -back.x)
	kit.cylinder(0.2, 0.035, at + Vector3(0, 0.46, 0), _plain("e3dbc6"), 14)
	kit.cylinder(0.212, 0.02, at + Vector3(0, 0.44, 0), _plain("1f2022"), 14)
	for a in [side, -side]:
		for b in [back, -back]:
			kit.rod(at + (a + b) * 0.19, at + (a + b) * 0.12 + Vector3(0, 0.44, 0), 0.011, Kit.IRON)
		kit.rod(at + back * 0.17 + a * 0.13 + Vector3(0, 0.45, 0), at + back * 0.21 + a * 0.18 + Vector3(0, 0.8, 0), 0.011, Kit.IRON)
		kit.ring(at + back * 0.21 + a * 0.09 + Vector3(0, 0.82, 0), back, 0.075, 0.097, 10)

## The arcade's west end, from the photos: the BDO machine and the water dispenser under its notices, the
## iron tables and chairs, and the red built-in bench with its high back along the planter.
func _west_end() -> void:
	var blue: Material = _plain("21397f")
	var steel: Material = w.material("metal", Color("d3d8da"))
	kit.block(-154.5, -153.1, FLOOR_Y, FLOOR_Y + 2.15, 87.2, 87.98, blue)
	kit.block(-154.35, -153.25, FLOOR_Y + 0.05, FLOOR_Y + 1.62, 86.98, 87.2, steel)
	kit.block(-154.2, -153.4, FLOOR_Y + 1.08, FLOOR_Y + 1.5, 86.96, 86.99, w.glow(Color("8fc0dc"), 0.45, 1.3))
	kit.block(-154.15, -153.75, FLOOR_Y + 0.88, FLOOR_Y + 0.93, 86.84, 87.0, _plain("50575b"))
	kit.block(-153.65, -153.45, FLOOR_Y + 0.86, FLOOR_Y + 0.98, 86.95, 86.99, _plain("24282b"))
	kit.block(-154.35, -153.25, FLOOR_Y + 0.05, FLOOR_Y + 0.6, 86.97, 86.99, _plain("b4babd"))
	_sign("BDO", Vector3(-153.8, FLOOR_Y + 1.89, 87.17), Vector2(1.36, 0.44), Color("21397f"), Color("f6f2dc"))
	kit.piece(Vector3(0.09, 0.2, 0.01), Vector3(-153.32, FLOOR_Y + 1.89, 87.14), _plain("f0b62c"))
	# The dispenser and its notices.
	kit.block(-155.72, -155.28, FLOOR_Y, FLOOR_Y + 1.1, 87.5, 87.94, _plain("e9e8e2"))
	kit.block(-155.66, -155.34, FLOOR_Y + 0.72, FLOOR_Y + 1.0, 87.48, 87.51, _plain("8f989b"))
	for k in 2:
		kit.piece(Vector3(0.34, 0.44, 0.015), Vector3(-155.3, 2.35 - k * 0.5, WALL - 0.02), _plain("f6f4ee"))
		kit.piece(Vector3(0.3, 0.1, 0.01), Vector3(-155.3, 2.49 - k * 0.5, WALL - 0.03), _plain("bb3a34" if k == 0 else "2f62a4"))
		for dx in [-0.08, 0.08]:
			kit.piece(Vector3(0.1, 0.1, 0.01), Vector3(-155.3 + dx, 2.32 - k * 0.5, WALL - 0.03), _plain("bb3a34" if k == 0 else "2f62a4"))
	_aircon(Vector3(-155.1, 2.85, WALL))
	for i in IRON_TABLES.size():
		var at := IRON_TABLES[i]
		var foot := Vector3(at.x, FLOOR_Y, at.y)
		kit.cylinder(0.38, 0.03, foot + Vector3(0, 0.74, 0), _plain("4b443d"), 18)
		kit.cylinder(0.395, 0.018, foot + Vector3(0, 0.725, 0), _plain("1f2022"), 18)
		for k in 3:
			var a := TAU * k / 3.0 + i
			var out := Vector3(cos(a), 0, sin(a))
			kit.rod(foot + out * 0.27, foot + out * 0.05 + Vector3(0, 0.36, 0), 0.013, Kit.IRON)
			kit.rod(foot + out * 0.05 + Vector3(0, 0.36, 0), foot + out * 0.24 + Vector3(0, 0.72, 0), 0.013, Kit.IRON)
		for side in [-1.0, 1.0]:
			_iron_chair(foot + Vector3(side * 0.6, 0, side * 0.12), Vector2(-side, -side * 0.2))
	var red: Material = w.material("floor", Color("b0513f"))
	var seat: Material = w.worn("plain", Color("a5523c"))
	kit.block(BENCH.position.x, BENCH.end.x, FLOOR_Y + 0.4, FLOOR_Y + 0.46, BENCH.position.y, BENCH.end.y, seat)
	for k in 4:
		var x := lerpf(BENCH.position.x + 0.15, BENCH.end.x - 0.15, k / 3.0)
		kit.block(x - 0.15, x + 0.15, FLOOR_Y, FLOOR_Y + 0.4, BENCH.position.y, BENCH.end.y - 0.06, red)

## By the rail: the steel drinking fountain at the end of Cafe Juan's glass, and the long steel sink with its
## splashback and two bent taps.
func _by_the_rail() -> void:
	var steel: Material = w.material("metal", Color("dfe3e2"))
	var dark: Material = _plain("6e7678")
	kit.block(-133.45, -133.0, FLOOR_Y, FLOOR_Y + 1.02, 81.52, 81.97, steel)
	kit.block(-133.47, -132.98, FLOOR_Y + 1.02, FLOOR_Y + 1.06, 81.5, 81.99, _plain("aab0b0"))
	for k in 5:
		kit.block(-133.38, -133.07, FLOOR_Y + 0.12 + k * 0.05, FLOOR_Y + 0.14 + k * 0.05, 81.965, 81.98, dark)
	kit.rod(Vector3(-133.3, FLOOR_Y + 1.05, 81.65), Vector3(-133.3, FLOOR_Y + 1.18, 81.75), 0.014, Color("dfe3e2"))
	var a := SINK.position.x
	var b := SINK.end.x
	var z0 := SINK.position.y
	var z1 := SINK.end.y
	for side in [[a, b, z0, z0 + 0.05], [a, b, z1 - 0.05, z1], [a, a + 0.05, z0, z1], [b - 0.05, b, z0, z1]]:
		kit.block(side[0], side[1], FLOOR_Y + 0.6, FLOOR_Y + 0.88, side[2], side[3], steel)
	kit.block(a + 0.05, b - 0.05, FLOOR_Y + 0.6, FLOOR_Y + 0.64, z0 + 0.05, z1 - 0.05, dark)
	kit.block(a, b, FLOOR_Y + 0.88, FLOOR_Y + 1.12, z0, z0 + 0.025, steel)
	for x in [a + 0.06, b - 0.06]:
		for z in [z0 + 0.06, z1 - 0.06]:
			kit.block(x - 0.022, x + 0.022, FLOOR_Y, FLOOR_Y + 0.6, z - 0.022, z + 0.022, _plain("7b4a3a"))
	for t in [0.3, 0.7]:
		var x := lerpf(a, b, t)
		kit.rod(Vector3(x, FLOOR_Y + 0.9, z0 + 0.05), Vector3(x, FLOOR_Y + 1.08, z0 + 0.09), 0.014, Color("eef1f0"))
		kit.rod(Vector3(x, FLOOR_Y + 1.08, z0 + 0.09), Vector3(x, FLOOR_Y + 1.0, z0 + 0.24), 0.014, Color("eef1f0"))

# --- Outside the ends -------------------------------------------------------------------------

## The brick apron past the west end, down beside the walks' end to the fountain's apron: old herringbone
## gone dark, a great ring of courses laid through it, a kerb where it meets the fountain's circle, leaves
## and moss in the joints, the shade tree in its round bed.
func _brick() -> void:
	var brick: Material = w.worn("herringbone", Color("ffdfcd"))
	var course: Material = w.worn("setts", Color("d3b4a2"))
	var line: Material = _plain("38322d")
	kit.block(BRICK_WEST, WEST - 0.14, -0.2, BRICK_Y, FACE, BRICK_BACK, brick)
	var outline := PackedVector2Array([Vector2(BRICK_WEST, BRICK_SOUTH), Vector2(WALKS_END, BRICK_SOUTH), Vector2(WALKS_END, FACE), Vector2(BRICK_WEST, FACE)])
	var circle := PackedVector2Array()
	for i in 64:
		circle.append(FOUNTAIN + Vector2.from_angle(i * TAU / 64.0) * APRON)
	for part in Geometry2D.clip_polygons(outline, circle):
		var triangles := PackedVector2Array()
		for index in Geometry2D.triangulate_polygon(part):
			triangles.append(part[index])
		w._ground(triangles, BRICK_Y, brick)
	for ring: Vector2 in [Vector2(2.9, 3.7), Vector2(0.0, 0.55)]:
		kit.ground_ring(RING, ring.x, ring.y, BRICK_Y + 0.006, course)
		for r in [ring.x, ring.y]:
			if r > 0.0:
				kit.ground_ring(RING, r - 0.03, r + 0.03, BRICK_Y + 0.012, line)
	var kerb: Material = w.material("concrete", Color("c2beb2"))
	for i in 64:
		var a := (i + 0.5) * TAU / 64.0
		var at := FOUNTAIN + Vector2.from_angle(a) * (APRON + 0.1)
		if at.x > BRICK_WEST and at.x < WALKS_END and at.y > BRICK_SOUTH:
			kit.piece(Vector3(TAU * APRON / 64.0 + 0.03, 0.17, 0.2), Vector3(at.x, -0.105, at.y), kerb, -a - PI / 2.0)
	var foot := Vector3(TREE_WEST.x, BRICK_Y, TREE_WEST.y)
	kit.cylinder(0.56, 0.12, foot + Vector3(0, 0.05, 0), w.material("dirt", Color("7d6c54")), 18)
	kit.rim_slabs(foot + Vector3(0, 0.15, 0), 0.5, 0.72, 12, 0.02, 0.17, w.worn("washed", Color("c9b8a6")))
	for i in 2:
		_iron_chair(Vector3(-158.1 - i * 1.5, BRICK_Y, 87.1 - i * 0.35), Vector2(-0.6 + i * 1.2, -1.0))
	# The gardener's hose by the wall.
	for k in 4:
		var hose := TorusMesh.new()
		hose.inner_radius = 0.24 + 0.05 * (k % 3)
		hose.outer_radius = hose.inner_radius + 0.035
		hose.rings = 16
		hose.ring_segments = 4
		kit.mesh(hose, Vector3(-156.95 + 0.05 * k, BRICK_Y + 0.02 + 0.03 * k, 87.6 - 0.04 * k), _plain("3a9a90"))
	var random := RandomNumberGenerator.new()
	random.seed = 2960
	var fallen: Array[Vector3] = []
	for i in 210:
		var near := TREE_WEST + Vector2(random.randfn(0.0, 2.6), random.randfn(0.0, 2.6))
		if i % 3 == 0:
			near = Vector2(random.randf_range(BRICK_WEST + 0.2, WEST - 0.3), random.randf_range(BRICK_SOUTH + 0.2, BRICK_BACK - 0.1))
		if on_brick(near.x, near.y) and near.distance_to(TREE_WEST) > 0.8:
			fallen.append(Vector3(near.x, BRICK_Y + 0.015, near.y))
	w._litter(fallen, 2961)

## The apron's south side against the Main Building's garden and bays: urns on pedestals with the low picket
## fence between them, then the clipped hedge with the pink bench in front of it.
func _garden_edge() -> void:
	var stone: Material = w.material("stucco", Color("e6d9b4"))
	var paint: Material = _plain("efe6c4")
	for i in FENCE_URNS.size():
		var x := FENCE_URNS[i]
		kit.block(x - 0.27, x + 0.27, -0.1, 0.14, FENCE_Z - 0.27, FENCE_Z + 0.27, stone)
		kit.block(x - 0.21, x + 0.21, 0.14, 0.62, FENCE_Z - 0.21, FENCE_Z + 0.21, stone)
		kit.block(x - 0.26, x + 0.26, 0.62, 0.7, FENCE_Z - 0.26, FENCE_Z + 0.26, stone)
		kit.vase_urn(Vector3(x, 0.7, FENCE_Z), 0.6, stone)
		if i > 0:
			kit.picket_fence(Vector2(FENCE_URNS[i - 1] - 0.22, FENCE_Z), Vector2(x + 0.22, FENCE_Z), 0.02, 0.58, paint, stone)
	kit.slab_bench(Vector3(BRICK_BENCH.get_center().x, BRICK_Y, BRICK_BENCH.get_center().y), true, BRICK_BENCH.size.x, Color("e9bdb0"), Color("d9a99c"))

## The arecas and lady palms in their pots, the hedges round the apron and across
## the east end, plants in the urns, moss at the brick's edges, and the two shade trees.
func _planting() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 2610
	var ladies := []
	var clay: Material = w.material("stucco", Color("c4785a"))
	var white: Material = _plain("e9e6dc")
	var arecas := []
	for at in PALM_POTS:
		kit.bowl_pot(Vector3(at.x, FLOOR_Y, at.y), 0.2, clay)
		arecas.append([Vector3(at.x, FLOOR_Y + 0.2, at.y), 1.45 + 0.2 * sin(at.x * 5.0)])
	kit.clump_palms(arecas, 2650)
	for at in WALL_POTS:
		kit.bowl_pot(Vector3(at.x, FLOOR_Y, at.y), 0.17, white)
		ladies.append([Vector3(at.x, FLOOR_Y + 0.17, at.y), 1.05])
	kit.lady_palms(ladies, 2602)
	kit.hedges([[Vector2(BRICK_WEST - 0.4, BRICK_SOUTH + 0.5), Vector2(BRICK_WEST - 0.4, HEDGE_GAP.x - 0.45), 0.7, 0.85, -0.08],
		[Vector2(BRICK_WEST + 0.3, FENCE_Z + 0.05), Vector2(FENCE_URNS[FENCE_URNS.size() - 1] - 0.65, FENCE_Z + 0.05), 0.62, 0.95, -0.05]], 2700)
	kit.hedges([[Vector2(EAST + 0.35, PLANTER.y + 0.3), Vector2(EAST + 0.35, WALL - 0.4), 0.6, 0.85, 0.0]], 2800)
	var spikes := []
	for x in FENCE_URNS:
		spikes.append([Vector3(x, 1.24, FENCE_Z), 0.7])
	w._strap_bed(spikes, 1.1, 1.0, 2810)
	var ti := []
	for k in 4:
		ti.append([Vector3(-156.75 + 0.2 * (k % 2), 0.0, 88.55 + k * 0.12), 0.9 + 0.1 * (k % 3)])
	w._strap_bed(ti, 0.95, 1.35, 2811, Kit.TI_REDS)
	var moss: Array[Vector3] = []
	for i in 60:
		moss.append(Vector3(random.randf_range(BRICK_WEST + 0.1, WEST - 0.4), BRICK_Y, BRICK_BACK - random.randf_range(0.02, 0.22)))
		if i % 2:
			moss.append(Vector3(BRICK_WEST + random.randf_range(0.03, 0.25), BRICK_Y, random.randf_range(BRICK_SOUTH + 1.0, HEDGE_GAP.x - 0.2)))
	kit.tufts(moss, 2812, 2, Vector2(0.25, 0.5))
	w._spreading_tree(Vector3(TREE_WEST.x, 0.05, TREE_WEST.y), 8.2, 2900, w.SHADE_GREENS)
	w._spreading_tree(Vector3(TREE_EAST.x, -0.2, TREE_EAST.y), 7.8, 2901, w.SUNNY_GREENS)

## The iron arch where the brick meets the fountain's circle, all but hidden under its vine.
func _vine_arch() -> void:
	var middle := (ARCH.x + ARCH.y) / 2.0
	var half := (ARCH.y - ARCH.x) / 2.0
	for z in [ARCH_Z - 0.28, ARCH_Z + 0.28]:
		for x in [ARCH.x, ARCH.y]:
			kit.bar(Vector3(x, -0.05, z), Vector3(x, 1.9, z), 0.02)
		for i in 10:
			var a := PI * i / 10.0
			var b := PI * (i + 1) / 10.0
			kit.rod(Vector3(middle + cos(a) * half, 1.9 + sin(a) * 0.95, z), Vector3(middle + cos(b) * half, 1.9 + sin(b) * 0.95, z), 0.02, Kit.IRON)
	for x in [ARCH.x, ARCH.y]:
		for k in 6:
			kit.bar(Vector3(x, 0.25 + k * 0.32, ARCH_Z - 0.28), Vector3(x, 0.25 + k * 0.32, ARCH_Z + 0.28), 0.012)
	var random := RandomNumberGenerator.new()
	random.seed = 2970
	var vines := []
	for i in 25:
		var a := PI * i / 24.0
		vines.append([Vector3(middle + cos(a) * (half + random.randf_range(-0.05, 0.18)), 1.95 + sin(a) * 1.1 + random.randf_range(-0.08, 0.12), ARCH_Z + random.randf_range(-0.25, 0.25)), random.randf_range(0.34, 0.5)])
	for k in 7:
		vines.append([Vector3(ARCH.x - 0.1 + random.randf_range(-0.12, 0.12), 0.3 + k * 0.24, ARCH_Z + random.randf_range(-0.12, 0.12)), random.randf_range(0.27, 0.36)])
	for k in 3:
		vines.append([Vector3(ARCH.y + random.randf_range(-0.05, 0.12), 1.75 - k * 0.3, ARCH_Z), 0.3 - k * 0.04])
	kit.balls(vines, 2971, ARCH_GREENS)
