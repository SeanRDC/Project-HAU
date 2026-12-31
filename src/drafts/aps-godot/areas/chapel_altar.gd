extends RefCounted
## The chapel's altar, from Sean's photos (assets/CHAPEL: "images (4)", "(5)", "(8)", "(9)") and the approved drawing.
##
## In a deep pointed niche of the white wall stands the carved screen: red-brown wood under gilt tracery, two storeys
## of saints between pairs of twisted gold columns, in the middle the Guardian Angel with a child and the crucifix over
## them, three towers with spires on top. A white band with painted angels runs round the niche's arch, a tall panel of
## the same wood stands either side of it, and past those a smaller altar with one saint each. Before it all lies the
## round platform: four white steps, two of them faced in black with gold lilies, and on it the table with its gold
## relief and green cloth, the reading desk and the red chairs.
##
## Its saints also stand by the hall's pillars and in the south room (chapel_inside.gd).
##
## In chapel metres (chapel.gd). The carving is laid out on a frame of its own that faces the hall: x runs south from the
## middle line, z out from the wall.

const Kit := preload("res://campus_kit.gd")

## The altar's wall (x), and its niche: half its width, its arch's foot and rise, how deep it is.
const WALL := 32.43
const NICHE := {"half": 3.02, "foot": 4.8, "rise": 3.2, "deep": 0.9}
## Half the wall's width to the pillars at its ends, and the vault's profile on it.
const WALL_HALF := 7.4
const SIDE_ALTAR := 5.04 ## (its middle, from the middle line)
## The platform: its middle (x), half its top, how much each step goes out and up.
const STAGE := {"x": 28.41, "half": Vector2(3.47, 3.19), "tread": 0.36, "rise": 0.12, "steps": 4}
const STAGE_TOP := 0.48
## What stands on it, as (x, z) areas: the table, the reading desk, the three chairs, one more by the side table.
const TABLE := Rect2(27.3, -1.42, 0.88, 2.84)
const DESK := Rect2(27.2, -2.86, 0.72, 0.92)
const CHAIRS := Rect2(30.15, -1.3, 0.75, 2.6)
const SIDE_CHAIR := Rect2(30.1, 1.75, 0.65, 0.62)
const SIDE_TABLE := Rect2(30.6, 3.55, 0.55, 0.95)
const FLOWERS: Array[Vector3] = [Vector3(27.05, -1.75, 0.36), Vector3(27.0, 1.72, 0.4)] ## x, z, how wide

# --- Walking ----------------------------------------------------------------------------------

## How high the platform's step under p is, 0 off it.
static func platform(p: Vector2) -> float:
	for k: int in STAGE["steps"]:
		var half: Vector2 = STAGE["half"] + Vector2.ONE * float(STAGE["tread"]) * k
		if pow((p.x - float(STAGE["x"])) / half.x, 2.0) + pow(p.y / half.y, 2.0) <= 1.0:
			return float(STAGE["rise"]) * (int(STAGE["steps"]) - k)
	return 0.0

static func blocked(p: Vector2) -> bool:
	if p.x < 26.5:
		return false
	var away := absf(p.y)
	if p.x > WALL - 0.5 and away < WALL_HALF + 0.2:
		return true # the screen and the wall
	if p.x > WALL - 0.98 and absf(away - SIDE_ALTAR) < 1.4:
		return true # the side altars
	if p.x > 31.5 and away > 6.45 and away < 7.65:
		return true # the pillars at the wall's ends
	for thing: Rect2 in [TABLE.grow(0.2), DESK.grow(0.18), CHAIRS.grow(0.15), SIDE_CHAIR.grow(0.15), SIDE_TABLE.grow(0.18)]:
		if thing.has_point(p):
			return true
	return FLOWERS.any(func(pot: Vector3) -> bool: return p.distance_to(Vector2(pot.x, pot.y)) < pot.z + 0.12)

# --- Building it ------------------------------------------------------------------------------

var w: RefCounted
var kit: Kit
var face: Kit
var white: Material
var wood: Material
var deep: Material
var gold: Material
var pale: Material
var marble: Material
## The gilt tracery, drawn as flat lines on the wood, all in one mesh, and the twisted columns' gold and wood.
var lines: SurfaceTool
var shafts: SurfaceTool

## Builds it in `on`'s frame, the chapel's; `crown` is the height of the vault's middle over the wall, `spring` its foot,
## `half` half its width there.
func build(on: Kit, crown: float, spring: float, half: float) -> void:
	prepare(on, Kit.new(on.w, -PI / 2.0, on.frame * Vector3(WALL, 0.0, 0.0)))
	lines = _new_tool()
	shafts = _new_tool()
	_wall(crown, spring, half)
	_screen_base()
	_screen_storeys()
	_screen_towers()
	for side: float in [-1.0, 1.0]:
		_side_altar(side)
	face.mesh(w.commit(lines), Vector3.ZERO, gold)
	face.mesh(w.commit(shafts), Vector3.ZERO, wood)
	_platform()
	_table()
	_desk()
	_chairs()

## The materials, and the frame its figures stand in (z the way they face).
func prepare(on: Kit, facing: Kit) -> void:
	kit = on
	w = on.w
	face = facing
	white = w.material("plain", Color("f6f3ee"))
	wood = w.material("plain", Color("76381d"))
	deep = w.material("plain", Color("4b2214"))
	gold = w.glow(Color("dda63c"), 0.14, 0.32)
	pale = w.material("plain", Color("f0dfb4"))
	marble = w.material("plain", Color("f4f1ea"))

static func _new_tool() -> SurfaceTool:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	return tool

## A box on the face from x0 to x1 on one side of the middle line (`s` -1 north, 1 south).
func _put(s: float, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, made: Material) -> void:
	face.block(s * x0, s * x1, y0, y1, z0, z1, made)

# --- Tracery ------------------------------------------------------------------------------------

## A flat gilt line `wide` across, through points (x, y) on a face at z.
func _trace(line: PackedVector2Array, wide: float, z: float) -> void:
	for i in line.size() - 1:
		var a := line[i]
		var b := line[i + 1]
		var way := (b - a).normalized()
		var side := way.orthogonal() * wide / 2.0
		var on := way * wide * 0.3
		face.facet(lines, [_on(a - on + side, z), _on(a - on - side, z), _on(b + on - side, z), _on(b + on + side, z)], Vector3.BACK)

static func _on(p: Vector2, z: float) -> Vector3:
	return Vector3(p.x, p.y, z)

## A pointed arch's outline standing on its two shafts.
static func _lancet(x: float, half: float, foot: float, top: float, steps := 4) -> PackedVector2Array:
	var rise := minf(half * 1.75, (top - foot) * 0.75)
	var line := PackedVector2Array([Vector2(x - half, foot)])
	line.append_array(Kit.gothic(half, rise, top - rise, x, steps))
	line.append(Vector2(x + half, foot))
	return line

## `count` blind arches side by side from a to b; with `cusps`, a small arch and a bar inside each.
func _arcade(a: float, b: float, foot: float, top: float, count: int, z: float, wide := 0.02, cusps := false) -> void:
	var step := (b - a) / count
	for k in count:
		var x := a + (k + 0.5) * step
		var half := absf(step) / 2.0 - wide * 0.4
		_trace(_lancet(x, half, foot, top, 3), wide, z)
		if cusps:
			_trace(PackedVector2Array([Vector2(x, foot), Vector2(x, top - half * 1.5)]), wide * 0.8, z)
			_trace(PackedVector2Array([Vector2(x - half, lerpf(foot, top, 0.45)), Vector2(x + half, lerpf(foot, top, 0.45))]), wide * 0.8, z)

func _ring(at: Vector2, radius: float, wide: float, z: float) -> void:
	var line := PackedVector2Array()
	for k in 9:
		line.append(at + Vector2.from_angle(TAU * k / 8.0) * radius)
	_trace(line, wide, z)

## An ogee gable over an arch: out from its feet, in, and up to a tip, gilt leaves climbing it and a flower on top.
func _ogee(x: float, half: float, foot: float, top: float, z: float) -> void:
	for way: float in [-1.0, 1.0]:
		var line := PackedVector2Array()
		for k in 9:
			var t := k / 8.0
			# (bulging like the arch at first, then swept in to the tip)
			line.append(Vector2(x + way * half * (1.0 - t) * (1.0 + 0.55 * sin(PI * minf(t * 1.35, 1.0)) * (1.0 - t)), lerpf(foot, top, pow(t, 0.92))))
		for k in 8:
			face.bar(_on(line[k], z), _on(line[k + 1], z), 0.022, gold)
			if k > 0 and k % 2 == 1:
				face.piece(Vector3.ONE * 0.06, _on(line[k] + Vector2(way * 0.045, 0.03), z), gold, 0.0, PI / 4.0)
	_flower(Vector3(x, top + 0.05, z), 0.09)

## A gilt cross-shaped flower, what every gable and spire ends in.
func _flower(at: Vector3, size: float) -> void:
	face.piece(Vector3(0.03, size * 1.7, 0.03), at, gold)
	face.piece(Vector3(size, 0.035, 0.035), at + Vector3(0, size * 0.1, 0), gold)
	face.piece(Vector3.ONE * size * 0.45, at + Vector3(0, size * 0.62, 0), gold, 0.0, PI / 4.0)

## A twisted column: a slim wooden shaft with a gold band wound up it, gold rings at its ends.
func _twisted(x: float, z: float, y0: float, y1: float, radius := 0.036) -> void:
	var turns := maxi(2, roundi((y1 - y0) / 0.17))
	var out := func(k: float, r: float, y: float) -> Vector3: return Vector3(x + cos(TAU * k) * r, y, z + sin(TAU * k) * r)
	for k in 8:
		var a: float = k / 8.0
		var b := (k + 1) / 8.0
		face.facet(shafts, [out.call(a, radius, y0), out.call(b, radius, y0), out.call(b, radius, y1), out.call(a, radius, y1)], (out.call((a + b) / 2.0, 1.0, 0.0) as Vector3) - Vector3(x, 0, z))
	var band := 0.085
	for k in turns * 8:
		var a := k / 8.0
		var b := (k + 1) / 8.0
		if sin(TAU * (a + b) / 2.0) < -0.3:
			continue # (never seen, against the wood)
		var ya := lerpf(y0, y1 - band, a / turns)
		var yb := lerpf(y0, y1 - band, b / turns)
		face.facet(lines, [out.call(a, radius + 0.012, ya), out.call(b, radius + 0.012, yb), out.call(b, radius + 0.012, yb + band), out.call(a, radius + 0.012, ya + band)], (out.call((a + b) / 2.0, 1.0, 0.0) as Vector3) - Vector3(x, 0, z))
	for y: float in [y0, y1]:
		face.block(x - radius * 1.5, x + radius * 1.5, y - 0.05, y + 0.05, z - radius * 1.5, z + radius * 1.5, gold)

## A pinnacle: a square shaft with a blind arch on its face, a steep little spire with leaves up its edges.
func _pinnacle(x: float, z: float, y0: float, y1: float, half: float, shaft := 0.38, gilt := false) -> void:
	var neck := lerpf(y0, y1, shaft)
	if shaft > 0.0:
		face.block(x - half, x + half, y0, neck, z - half, z + half, wood)
		_trace(_lancet(x, half * 0.6, y0 + 0.03, neck - 0.03, 2), 0.018, z + half + 0.006)
		face.block(x - half * 1.25, x + half * 1.25, neck - 0.03, neck + 0.015, z - half * 1.25, z + half * 1.25, gold)
	face.taper(Vector2(x, z), neck, y1 - 0.06, half * 1.05, 0.012, gold if gilt else wood)
	for k in 3:
		var t := (k + 0.6) / 3.6
		var r := half * 1.05 * (1.0 - t) + 0.012
		for way: float in [-1.0, 1.0]:
			face.piece(Vector3.ONE * 0.05, Vector3(x + way * r, lerpf(neck, y1, t), z + r), gold, PI / 4.0, PI / 4.0)
	_flower(Vector3(x, y1 - 0.03, z), 0.07)

# --- The wall -----------------------------------------------------------------------------------

func _wall(crown: float, spring: float, half: float) -> void:
	var arch := Kit.gothic(NICHE["half"], NICHE["rise"], NICHE["foot"], 0.0, 14)
	for s: float in [-1.0, 1.0]:
		var shape := PackedVector2Array([Vector2(s * float(NICHE["half"]), 0.0), Vector2(s * WALL_HALF, 0.0), Vector2(s * WALL_HALF, spring), Vector2(s * half, spring)])
		for k in range(1, 21):
			var t := cos(PI / 2.0 * k / 20.0)
			shape.append(Vector2(s * half * t, spring + (crown - spring) * pow(1.0 - t * t, 0.72)))
		for k in range(14, 29): # the niche's arch, from its point down to its foot
			shape.append(Vector2(s * absf(arch[k].x), arch[k].y))
		face.prism(shape, 0.12, Vector3(0, 0, -0.06), white)
	# The niche: its sides and arch, its back.
	var lilac: Material = w.material("plain", Color("e9e1e6"))
	var round := PackedVector2Array([Vector2(-float(NICHE["half"]), 0.0)])
	round.append_array(arch)
	round.append(Vector2(NICHE["half"], 0.0))
	var last := round.size() - 1
	for i in last:
		var a := round[i]
		var b := round[i + 1]
		var tool := _new_tool()
		face.facet(tool, [_on(a, -0.1), _on(b, -0.1), _on(b, -float(NICHE["deep"])), _on(a, -float(NICHE["deep"]))], _on(Vector2(0, 3.0) - (a + b) / 2.0, 0.0))
		face.mesh(w.commit(tool), Vector3.ZERO, lilac)
	face.prism(round, 0.05, Vector3(0, 0, -float(NICHE["deep"]) + 0.02), lilac)
	# The white band round the arch, gold lines along it, bronze up to its point, two painted angels a side.
	var outer := Kit.gothic(3.42, 3.46, NICHE["foot"], 0.0, 14)
	face.surface(28, 1, func(u: float, v: float) -> Vector3:
		var k := roundi(u * 28.0)
		return _on(arch[k].lerp(outer[k], v), 0.035), Vector3.BACK, marble)
	_trace(outer, 0.05, 0.045)
	_trace(arch, 0.035, 0.045)
	var bronze: Material = w.material("plain", Color("8d6f33"))
	for s: float in [-1.0, 1.0]:
		for k in range(8, 13):
			var a := arch[k].lerp(outer[k], 0.5)
			var b := arch[k + 1].lerp(outer[k + 1], 0.5)
			face.bar(Vector3(s * a.x, a.y, 0.04), Vector3(s * b.x, b.y, 0.04), 0.07, bronze)
		_painted_angel(Vector3(s * 3.12, 4.86, 0.05), 0.0, Color("55704a"))
		_painted_angel(Vector3(s * 2.78, 6.12, 0.05), s * 0.62, Color("b2402c"))
		# The tall panels of the screen's wood: gold round them, two arcs crossing at their heads, a gold capital.
		_put(s, 3.06, 3.58, 0.0, 4.5, 0.0, 0.12, wood)
		_put(s, 3.0, 3.64, 4.5, 4.62, 0.0, 0.17, gold)
		_put(s, 2.96, 3.68, 4.62, 4.8, 0.0, 0.21, pale)
		for x: float in [3.09, 3.55]:
			_put(s, x - 0.03, x + 0.03, 0.0, 4.5, 0.12, 0.14, gold)
		for way: float in [-1.0, 1.0]:
			var arc := PackedVector2Array()
			for k in 8:
				var t := k / 7.0
				arc.append(Vector2(s * (3.32 + way * lerpf(0.21, -0.21, t * t)), 3.55 + 0.9 * sin(t * PI / 2.0)))
			_trace(arc, 0.035, 0.128)
		_trace(_lancet(s * 3.32, 0.12, 3.2, 3.98), 0.03, 0.128)
		# The white pillars at the wall's ends.
		_put(s, 6.7, 7.4, 0.0, 4.35, -0.1, 0.68, white)
		_put(s, 6.62, 7.46, 0.0, 0.3, -0.1, 0.76, white)
		_put(s, 6.64, 7.46, 4.35, 4.5, -0.1, 0.74, white)
		_put(s, 6.56, 7.5, 4.5, 4.78, -0.1, 0.82, white)

## An angel painted on the band: a robe, wings, a face, `spin` turned with the arch.
func _painted_angel(foot: Vector3, spin: float, robe: Color) -> void:
	var turn := Basis(Vector3.BACK, spin)
	var flat := func(points: Array, out: float, made: Material) -> void:
		var shape := PackedVector2Array()
		for p: Vector2 in points:
			var q := turn * Vector3(p.x, p.y, 0.0)
			shape.append(Vector2(q.x, q.y))
		face.prism(shape, 0.012, foot + Vector3(0, 0, out), made)
	var wing: Material = w.material("plain", Color("e8ddc4"))
	for way: float in [-1.0, 1.0]:
		flat.call([Vector2(way * 0.05, 0.42), Vector2(way * 0.19, 0.72), Vector2(way * 0.17, 0.35), Vector2(way * 0.08, 0.2)], 0.0, wing)
	var cloth: Material = w.material("plain", robe)
	flat.call([Vector2(-0.12, 0.0), Vector2(0.12, 0.0), Vector2(0.1, 0.35), Vector2(0.11, 0.6), Vector2(0.04, 0.68), Vector2(-0.04, 0.68), Vector2(-0.11, 0.6), Vector2(-0.09, 0.35)], 0.012, cloth)
	flat.call([Vector2(-0.03, 0.02), Vector2(0.05, 0.02), Vector2(0.04, 0.5), Vector2(-0.02, 0.5)], 0.02, w.material("plain", robe.lightened(0.28)))
	var around := []
	var hair := []
	for k in 8:
		around.append(Vector2(0, 0.755) + Vector2.from_angle(TAU * k / 8.0) * 0.07)
		hair.append(Vector2(0, 0.775) + Vector2.from_angle(TAU * k / 8.0) * 0.085)
	flat.call(hair, 0.012, w.material("plain", Color("5b3a22")))
	flat.call(around, 0.02, w.material("plain", Color("dcae8a")))

# --- The carved screen ------------------------------------------------------------------------------

## Its storeys, the middles of the side niches, half their width, and the columns' places (x).
const SHELF := 1.22
const CORNICE := 3.84
const TOP := 5.86
const NICHE_X := 1.33
const NICHE_HALF := 0.33
const PIERS := [[0.54, 1.0], [1.66, 2.04]]
const COLUMNS: Array[float] = [0.61, 0.94, 1.72, 1.98]

func _screen_base() -> void:
	face.block(-2.2, 2.2, 0.0, 0.14, -0.7, 0.27, deep)
	face.block(-2.12, 2.12, 0.14, 1.08, -0.7, 0.2, wood)
	face.block(-2.16, 2.16, 0.14, 0.2, -0.7, 0.235, gold)
	face.block(-2.18, 2.18, 1.08, SHELF, -0.7, 0.26, wood)
	face.block(-2.2, 2.2, 1.17, 1.21, 0.24, 0.285, gold)
	for s: float in [-1.0, 1.0]:
		# A wide arch of three lights under an ogee, blind arches over it, a small gilt angel at either end.
		_trace(_lancet(s * 1.33, 0.38, 0.24, 0.9, 6), 0.035, 0.207)
		_arcade(s * 0.99, s * 1.67, 0.24, 0.68, 3, 0.207, 0.028)
		_arcade(s * 0.92, s * 1.74, 0.86, 1.05, 8, 0.207, 0.018)
		for x: float in [0.8, 1.9]:
			_trace(_lancet(s * x, 0.13, 0.24, 1.04), 0.022, 0.207)
			_gilt_figure(Vector3(s * x, 0.26, 0.24), 0.6)
	# The tabernacle on the shelf in the middle: a gold house with two doors under three spires.
	face.block(-0.42, 0.42, SHELF, 1.32, -0.06, 0.36, gold)
	face.block(-0.27, 0.27, 1.32, 1.72, 0.0, 0.3, gold)
	_trace(_lancet(-0.12, 0.09, 1.36, 1.68, 3), 0.02, 0.306)
	_trace(_lancet(0.12, 0.09, 1.36, 1.68, 3), 0.02, 0.306)
	for x: float in [-0.12, 0.12]:
		face.block(x - 0.07, x + 0.07, 1.36, 1.56, 0.3, 0.304, deep)
	_pinnacle(0.0, 0.16, 1.72, 2.36, 0.12, 0.3, true)
	for s: float in [-1.0, 1.0]:
		_pinnacle(s * 0.35, 0.18, 1.32, 2.02, 0.055, 0.5, true)

func _screen_storeys() -> void:
	face.block(-2.02, 2.02, SHELF, TOP, -0.7, -0.52, deep)
	for s: float in [-1.0, 1.0]:
		for pier: Array in PIERS:
			_put(s, pier[0], pier[1], SHELF, TOP, -0.52, -0.02, wood)
			var a: float = pier[0] + 0.12
			var b: float = pier[1] - 0.12
			# Between the columns: a tall narrow arch with knots of tracery; over their capitals, pairs of small ones.
			_trace(_lancet(s * (a + b) / 2.0, (b - a) / 2.0, 1.32, 2.86, 3), 0.02, -0.013)
			_trace(PackedVector2Array([Vector2(s * (a + b) / 2.0, 1.32), Vector2(s * (a + b) / 2.0, 2.7)]), 0.022, -0.013)
			for y: float in [1.86, 2.5]:
				_ring(Vector2(s * (a + b) / 2.0, y), 0.055, 0.02, -0.012)
			_arcade(s * (pier[0] + 0.03), s * (pier[1] - 0.03), 3.02, 3.4, 2, -0.013, 0.02)
			_arcade(s * (pier[0] + 0.03), s * (pier[1] - 0.03), 3.42, 3.74, 3, -0.013, 0.02)
			# Upstairs plain gold shafts, tied by two bands of knots.
			for k in 4:
				var x := lerpf(pier[0] + 0.04, pier[1] - 0.04, k / 3.0)
				_put(s, x - 0.014, x + 0.014, 4.02, TOP, -0.02, 0.025 if k in [0, 3] else 0.01, gold if k in [0, 3] else wood)
			for y: float in [4.78, 5.3]:
				_put(s, pier[0] - 0.02, pier[1] + 0.02, y - 0.03, y + 0.03, -0.02, 0.05, gold)
			_arcade(s * (pier[0] + 0.05), s * (pier[1] - 0.05), 4.06, 4.72, 2, -0.013, 0.022)
			_arcade(s * (pier[0] + 0.05), s * (pier[1] - 0.05), 4.86, 5.24, 2, -0.013, 0.022)
			_arcade(s * (pier[0] + 0.05), s * (pier[1] - 0.05), 5.36, 5.78, 2, -0.013, 0.022)
			_put(s, pier[0] - 0.03, pier[1] + 0.03, TOP - 0.05, TOP + 0.02, -0.52, 0.05, gold)
		for x in COLUMNS:
			_twisted(s * x, 0.05, SHELF + 0.08, 2.92)
			_put(s, x - 0.03, x + 0.03, 2.96, CORNICE, -0.02, 0.05, wood)
			_put(s, x - 0.014, x + 0.014, 3.0, CORNICE, 0.05, 0.058, gold)
		# The side niches, one over the other: a gold foot, a pointed arch under a gable, blind arches either side of it.
		_niche(s * NICHE_X, NICHE_HALF, SHELF, 1.5, 2.92, 0.42, CORNICE)
		_ogee(s * NICHE_X, 0.39, 2.94, 3.62, 0.02)
		for way: float in [-1.0, 1.0]:
			_arcade(s * NICHE_X + way * 0.33, s * NICHE_X + way * 0.13, 3.36, 3.76, 2, -0.013, 0.018)
		_niche(s * NICHE_X, NICHE_HALF, CORNICE + 0.14, 4.12, 5.3, 0.4, TOP)
		_trace(_lancet(s * NICHE_X, 0.35, 5.02, 5.74, 6), 0.045, -0.01)
		for x: float in [-0.17, 0.17]:
			_ring(Vector2(s * NICHE_X + x, 5.42), 0.1, 0.028, -0.008)
		# The cornice between the storeys: a gold cresting of little arches.
		_put(s, 0.56, 2.08, CORNICE, 3.92, -0.52, 0.09, wood)
		_put(s, 0.55, 2.1, 3.92, 3.97, -0.52, 0.12, gold)
		_arcade(s * 0.58, s * 2.06, 3.78, 3.92, 13, 0.096, 0.02)
	saint(Vector3(-NICHE_X, 1.5, -0.24), 1.36, Color("3a2b22"), Color("26201d"), Color("e9d9b8"), "book")
	saint(Vector3(NICHE_X, 1.5, -0.24), 1.36, Color("4a3322"), Color("b98a3c"), Color("2d2621"), "book")
	saint(Vector3(-NICHE_X, 4.12, -0.24), 1.18, Color("e8dfc8"), Color("4b4238"), Color("c9a24a"), "cross")
	saint(Vector3(NICHE_X, 4.12, -0.24), 1.18, Color("5b4028"), Color("7a5a36"), Color("cfa64e"), "child")
	# The middle: a deep arch edged with gold beads for the Guardian Angel, over it another for the crucifix.
	_put(1.0, -0.54, 0.54, SHELF, 2.06, -0.52, -0.1, wood)
	face.block(-0.54, 0.54, 2.06, 2.12, -0.52, -0.04, gold)
	for s: float in [-1.0, 1.0]:
		_arcade(s * 0.3, s * 0.52, 1.3, 2.0, 1, -0.093, 0.025, true)
	_niche(0.0, 0.5, 2.12, 2.12, 3.5, 0.74, 4.46, false)
	_beads(_lancet(0.0, 0.52, 2.2, 4.26, 10), 0.0)
	guardian(Vector3(0.0, 2.12, -0.24))
	face.block(-0.54, 0.54, 4.46, 4.54, -0.52, 0.05, gold)
	for s: float in [-1.0, 1.0]:
		face.piece(Vector3(0.3, 0.05, 0.04), Vector3(s * 0.2, 4.4, 0.02), gold, 0.0, 0.0)
		_put(s, 0.44, 0.54, 4.54, 6.62, -0.52, -0.02, wood)
		_put(s, 0.47, 0.5, 4.54, 6.62, -0.02, 0.0, gold)
	face.block(-0.44, 0.44, 4.54, 7.2, -0.7, -0.52, deep)
	_niche(0.0, 0.44, 4.54, 4.54, 6.08, 0.56, 6.72, false)
	_beads(_lancet(0.0, 0.45, 4.62, 6.66, 9), 0.0)
	_crucifix(Vector3(0.0, 4.54, -0.3))

## A niche's front: the wood over its arch (`foot` and `rise` high) up to `top`, and with `plinth` a gold foot from `floor_y` to `stand`.
func _niche(x: float, half: float, floor_y: float, stand: float, foot: float, rise: float, top: float, plinth := true) -> void:
	var shape := PackedVector2Array([Vector2(x - half - 0.02, foot), Vector2(x - half - 0.02, top), Vector2(x + half + 0.02, top), Vector2(x + half + 0.02, foot)])
	var arch := Kit.gothic(half, rise, foot, x, 8)
	for k in arch.size():
		shape.append(arch[arch.size() - 1 - k])
	face.prism(shape, 0.12, Vector3(0, 0, -0.08), wood)
	_trace(arch, 0.035, -0.012)
	if plinth:
		face.block(x - half, x + half, floor_y, stand - 0.05, -0.52, -0.08, wood)
		face.block(x - half - 0.01, x + half + 0.01, stand - 0.05, stand, -0.52, -0.04, gold)
		_arcade(x - half, x + half, floor_y + 0.02, stand - 0.06, 5, -0.073, 0.025)

## Gold beads along a line on the face.
func _beads(line: PackedVector2Array, z: float) -> void:
	var far := 0.0
	for i in line.size() - 1:
		var a := line[i]
		var b := line[i + 1]
		var long := a.distance_to(b)
		while far < long:
			face.piece(Vector3.ONE * 0.05, _on(a.lerp(b, far / long), z), gold, 0.0, PI / 4.0)
			far += 0.095
		far -= long

## The towers over the storeys: pinnacles on the piers, over each side niche an open lantern with a spire, over the
## crucifix the tallest.
func _screen_towers() -> void:
	for s: float in [-1.0, 1.0]:
		_pinnacle(s * 1.86, -0.12, TOP + 0.02, 7.06, 0.085)
		_pinnacle(s * 0.68, -0.12, TOP + 0.02, 7.02, 0.08)
		_lantern(s * 1.28, TOP + 0.02, [6.24, 6.94, 7.72], 0.24)
	_ogee(0.0, 0.46, 6.5, 7.12, 0.03)
	face.block(-0.4, 0.4, 6.7, 7.16, -0.52, -0.06, wood)
	for s: float in [-1.0, 1.0]:
		_pinnacle(s * 0.48, -0.1, 6.62, 7.5, 0.055)
	_lantern(0.0, 6.9, [7.0, 7.5, 8.26], 0.26)

## An open lantern from `foot` with a spire: a storey with a flower of tracery, one of three slim arches, the spire, thin
## pinnacles at its corners.
func _lantern(x: float, foot: float, heights: Array, half: float) -> void:
	var z := -0.16
	face.block(x - half, x + half, foot, heights[0], z - half * 0.8, z + half * 0.5, wood)
	var front := z + half * 0.5 + 0.007
	_arcade(x - half, x + half, foot + 0.03, heights[0], 2, front, 0.03)
	_ring(Vector2(x, foot + 0.13), 0.07, 0.025, front)
	face.block(x - half - 0.03, x + half + 0.03, heights[0], heights[0] + 0.05, z - half * 0.8, z + half * 0.62, gold)
	var slim := half * 0.74
	face.block(x - slim, x + slim, heights[0] + 0.05, heights[1], z - slim, z + slim * 0.5, deep)
	_arcade(x - slim, x + slim, heights[0] + 0.07, heights[1], 3, z + slim * 0.5 + 0.007, 0.03)
	face.block(x - slim - 0.02, x + slim + 0.02, heights[1] - 0.03, heights[1] + 0.02, z - slim, z + slim * 0.62, gold)
	_pinnacle(x, z, heights[1] + 0.02, heights[2], slim * 0.86, 0.0)
	for way: float in [-1.0, 1.0]:
		_pinnacle(x + way * (half + 0.01), z + half * 0.4, heights[0] + 0.05, lerpf(heights[1], heights[2], 0.12), 0.032, 0.55)

# --- The figures ------------------------------------------------------------------------------------

func _ball(at: Vector3, radius: float, made: Material, squash := Vector3.ONE) -> void:
	var ball := SphereMesh.new()
	ball.radius = radius
	ball.height = radius * 2.0
	ball.radial_segments = 10
	ball.rings = 5
	face.mesh(ball, at, made, Basis.from_scale(squash))

const SKIN := Color("d9a27c")

## A robed figure's body: rings of (height, half width, half depth, forward) for one `tall`.
static func _robe(tall: float, wide := 1.0, deep_by := 1.0) -> Array:
	var rings := []
	for ring: Array in [[0.0, 0.15, 0.11, 0.0], [0.05, 0.155, 0.115, 0.0], [0.35, 0.12, 0.095, 0.0], [0.56, 0.115, 0.085, 0.0], [0.7, 0.14, 0.085, 0.0], [0.78, 0.125, 0.075, 0.0], [0.825, 0.045, 0.045, 0.0]]:
		rings.append([ring[0] * tall, ring[1] * tall * wide, ring[2] * tall * deep_by, ring[3]])
	return rings

## A gilt figure of an angel, hands together, for the screen's foot.
func _gilt_figure(foot: Vector3, tall: float) -> void:
	face.form(foot, _robe(tall, 0.9), gold, 0.0, 8)
	_ball(foot + Vector3(0, tall * 0.9, 0), tall * 0.075, gold)
	for way: float in [-1.0, 1.0]:
		face.prism(PackedVector2Array([Vector2(way * 0.06, 0.45) * tall, Vector2(way * 0.27, 0.78) * tall, Vector2(way * 0.24, 0.95) * tall, Vector2(way * 0.08, 0.72) * tall]), 0.02, foot + Vector3(0, 0, -0.03), gold)

## A saint: a robe with a panel down its front, a mantle behind the shoulders (over the head when `veiled`), a gold halo;
## `holds` a book, a cross or a child.
func saint(foot: Vector3, tall: float, robe: Color, mantle: Color, panel: Color, holds: String, veiled := false) -> void:
	var cloth: Material = w.material("plain", robe)
	var over: Material = w.material("plain", mantle)
	var skin: Material = w.material("plain", SKIN)
	face.form(foot, _robe(tall), cloth, 0.0, 12)
	face.form(foot + Vector3(0, tall * 0.02, -tall * 0.035), _robe(tall * 0.99, 1.2, 0.9), over, 0.0, 12)
	face.block(foot.x - tall * 0.05, foot.x + tall * 0.05, foot.y + tall * 0.04, foot.y + tall * 0.68, foot.z, foot.z + tall * 0.118, w.material("plain", panel))
	for k in 4:
		face.block(foot.x - tall * 0.045, foot.x + tall * 0.045, foot.y + tall * (0.1 + 0.14 * k), foot.y + tall * (0.125 + 0.14 * k), foot.z, foot.z + tall * 0.124, gold)
	var head := foot + Vector3(0, tall * 0.905, 0)
	face.cylinder(tall * 0.15, 0.015, head + Vector3(0, 0.0, -tall * 0.07), gold, 16, -1.0, Basis(Vector3.RIGHT, PI / 2.0))
	face.cylinder(tall * 0.105, 0.018, head + Vector3(0, 0.0, -tall * 0.066), deep, 16, -1.0, Basis(Vector3.RIGHT, PI / 2.0))
	if veiled: # (the mantle drawn over the hair, down onto the shoulders)
		face.form(head - Vector3(0, tall * 0.17, tall * 0.03), [[0.0, tall * 0.135, tall * 0.08, 0.0], [tall * 0.12, tall * 0.092, tall * 0.075, 0.0], [tall * 0.2, tall * 0.086, tall * 0.075, 0.0], [tall * 0.255, tall * 0.045, tall * 0.045, 0.0]], over, 0.0, 12)
	else:
		_ball(head + Vector3(0, tall * 0.012, -tall * 0.014), tall * 0.076, w.material("plain", Color("3d291c")))
	_ball(head + Vector3(0, 0, tall * 0.02 if veiled else 0.0), tall * 0.066, skin, Vector3(0.88, 1.08, 1.0))
	# The arms, bent to what they hold.
	for way: float in [-1.0, 1.0]:
		var elbow := foot + Vector3(way * tall * 0.165, tall * 0.56, tall * 0.03)
		var hand := foot + Vector3(way * tall * 0.07, tall * 0.62, tall * 0.13)
		face.bar(foot + Vector3(way * tall * 0.125, tall * 0.74, 0), elbow, tall * 0.036, cloth)
		face.bar(elbow, hand, tall * 0.034, cloth)
		_ball(hand, tall * 0.03, skin)
	if holds == "book":
		face.piece(Vector3(0.15, 0.2, 0.05) * tall, foot + Vector3(tall * 0.07, tall * 0.64, tall * 0.16), pale, 0.3)
	elif holds == "cross":
		face.piece(Vector3(0.018, 0.34, 0.018) * tall, foot + Vector3(-tall * 0.07, tall * 0.7, tall * 0.15), wood)
		face.piece(Vector3(0.13, 0.018, 0.018) * tall, foot + Vector3(-tall * 0.07, tall * 0.8, tall * 0.15), wood)
	else:
		var child := foot + Vector3(tall * 0.1, tall * 0.62, tall * 0.13)
		face.form(child, _robe(tall * 0.3), pale, 0.0, 8)
		_ball(child + Vector3(0, tall * 0.275, 0), tall * 0.036, skin)

## The Guardian Angel in a red tunic over gold, wings spread, a hand on the child beside, on a grey rock over yellow
## flowers.
func guardian(foot: Vector3) -> void:
	var rock: Material = w.material("plain", Color("5d5f5f"))
	for lump: Array in [[-0.18, 0.1, 0.2], [0.14, 0.08, 0.19], [0.3, 0.05, 0.14], [-0.02, 0.12, 0.18]]:
		_ball(foot + Vector3(lump[0], lump[1], 0.02), lump[2], rock, Vector3(1.0, 0.62, 0.8))
	var random := RandomNumberGenerator.new()
	random.seed = 8
	var petals: Array[Material] = [w.material("plain", Color("f1d34a")), w.material("plain", Color("fbf4dc")), w.material("plain", Color("5f8a3c"))]
	for k in 26:
		_ball(foot + Vector3(random.randf_range(-0.44, 0.44), random.randf_range(0.0, 0.1), random.randf_range(0.16, 0.24)), 0.035, petals[k % 3])
	var at := foot + Vector3(-0.12, 0.22, 0.0)
	var tall := 1.36
	var red: Material = w.material("plain", Color("b8402f"))
	var skin: Material = w.material("plain", SKIN)
	var feather: Material = w.material("plain", Color("e9e4d8"))
	var shade: Material = w.material("plain", Color("bdb8ae"))
	for way: float in [-1.0, 1.0]:
		var span := 0.3 if way < 0.0 else 0.26
		face.prism(PackedVector2Array([Vector2(way * 0.04, 0.92), Vector2(way * span * 0.7, 1.24), Vector2(way * span, 1.12), Vector2(way * span * 0.98, 0.72), Vector2(way * span * 0.66, 0.34), Vector2(way * 0.1, 0.62)]), 0.04, at + Vector3(0, 0, -0.12), feather)
		for k in 3:
			face.bar(at + Vector3(way * span * 0.94, 0.98 - k * 0.17, -0.095), at + Vector3(way * 0.09, 0.8 - k * 0.09, -0.095), 0.014, shade)
		# legs, bare below the tunic
		face.bar(at + Vector3(way * 0.06, 0.0, 0.0), at + Vector3(way * 0.06, tall * 0.4, 0.0), 0.05, skin)
	face.form(at + Vector3(0, tall * 0.3, 0), [[0.0, 0.17, 0.12, 0.0], [0.05, 0.175, 0.125, 0.0], [0.28, 0.12, 0.1, 0.0], [0.5, 0.16, 0.105, 0.0], [0.62, 0.14, 0.09, 0.0], [0.69, 0.05, 0.05, 0.0]], red, 0.0, 12)
	face.block(at.x - 0.17, at.x + 0.17, at.y + tall * 0.3, at.y + tall * 0.34, at.z - 0.1, at.z + 0.132, gold)
	face.block(at.x - 0.12, at.x + 0.12, at.y + tall * 0.5, at.y + tall * 0.54, at.z - 0.08, at.z + 0.112, gold)
	face.block(at.x - 0.05, at.x + 0.05, at.y + tall * 0.54, at.y + tall * 0.72, at.z, at.z + 0.108, gold)
	_ball(at + Vector3(0, tall * 0.915, -0.02), 0.11, w.material("plain", Color("6b4423")))
	_ball(at + Vector3(0, tall * 0.9, 0.01), 0.09, skin, Vector3(0.88, 1.08, 1.0))
	face.bar(at + Vector3(-0.16, tall * 0.72, 0), at + Vector3(-0.24, tall * 0.98, 0.1), 0.04, skin) # (one arm up)
	face.bar(at + Vector3(0.15, tall * 0.72, 0), at + Vector3(0.33, tall * 0.6, 0.08), 0.04, skin)
	var child := foot + Vector3(0.28, 0.16, 0.08)
	face.form(child, _robe(0.82), w.material("plain", Color("6f86a6")), 0.0, 10)
	_ball(child + Vector3(0, 0.755, -0.01), 0.075, w.material("plain", Color("4a2f1d")))
	_ball(child + Vector3(0, 0.745, 0.015), 0.062, skin)

func _crucifix(foot: Vector3) -> void:
	var beam: Material = w.material("plain", Color("3c2016"))
	var skin: Material = w.material("plain", Color("dfae88"))
	face.block(-0.05, 0.05, foot.y, 6.5, foot.z - 0.03, foot.z + 0.03, beam)
	face.block(-0.42, 0.42, 5.86, 5.96, foot.z - 0.03, foot.z + 0.03, beam)
	face.block(-0.09, 0.09, 6.3, 6.4, foot.z + 0.03, foot.z + 0.045, pale)
	var z := foot.z + 0.09
	face.form(Vector3(0, 4.74, z), [[0.0, 0.05, 0.04, 0.0], [0.3, 0.075, 0.055, 0.02], [0.55, 0.095, 0.065, 0.01], [0.72, 0.085, 0.06, 0.0], [0.95, 0.125, 0.07, 0.0], [1.1, 0.12, 0.06, 0.0], [1.15, 0.04, 0.04, 0.0]], skin, 0.0, 10)
	face.form(Vector3(0, 5.24, z), [[0.0, 0.1, 0.07, 0.0], [0.2, 0.108, 0.078, 0.0], [0.24, 0.09, 0.065, 0.0]], pale, 0.0, 10)
	for way: float in [-1.0, 1.0]:
		face.bar(Vector3(way * 0.09, 5.8, z), Vector3(way * 0.38, 5.94, foot.z + 0.05), 0.032, skin)
	_ball(Vector3(0.03, 5.98, z + 0.03), 0.082, w.material("plain", Color("4a2d1b")))
	_ball(Vector3(0.03, 5.96, z + 0.055), 0.066, skin)
	for k in 8: # gold rays round the head
		var way := Vector2.from_angle(TAU * k / 8.0 + 0.2)
		face.bar(Vector3(way.x * 0.1, 5.98 + way.y * 0.1, foot.z + 0.05), Vector3(way.x * 0.2, 5.98 + way.y * 0.2, foot.z + 0.05), 0.016, gold)

# --- The side altars ----------------------------------------------------------------------------------

## A smaller altar: a table with a gallery on it, one saint in a plain arched niche between two piers of stacked gilt
## arches, a row of gables, three lights and a steep spire over it.
func _side_altar(s: float) -> void:
	var x := s * SIDE_ALTAR
	var box := func(half: float, y0: float, y1: float, z1: float, made: Material) -> void:
		face.block(x - half, x + half, y0, y1, -0.02, z1, made)
	box.call(1.2, 0.0, 0.14, 0.72, deep)
	box.call(1.14, 0.14, 1.08, 0.66, wood)
	box.call(1.17, 0.14, 0.2, 0.69, gold)
	box.call(1.2, 1.08, 1.18, 0.72, wood)
	box.call(1.22, 1.14, 1.19, 0.74, gold)
	_arcade(x - 1.1, x + 1.1, 0.26, 1.0, 9, 0.667, 0.03, true)
	box.call(0.8, 1.18, 1.52, 0.42, wood)
	box.call(0.82, 1.52, 1.57, 0.45, gold)
	_arcade(x - 0.78, x + 0.78, 1.21, 1.5, 12, 0.427, 0.026)
	box.call(0.72, 1.57, 3.7, 0.04, w.material("plain", Color("7c4426"))) # the niche's back
	for way: float in [-1.0, 1.0]:
		var p := x + way * 0.9
		face.block(p - 0.19, p + 0.19, 1.18, 3.58, -0.02, 0.3, wood)
		for k in 5:
			var y := 1.2 + k * 0.475
			_arcade(p - 0.17, p + 0.17, y + 0.04, y + 0.43, 2, 0.307, 0.03, true)
			face.block(p - 0.2, p + 0.2, y + 0.445, y + 0.475, -0.02, 0.32, gold if k == 4 else wood)
		_pinnacle(p, 0.13, 3.58, 4.38, 0.15, 0.0, true)
		_pinnacle(x + way * 0.62, 0.16, 3.94, 5.3, 0.03, 0.7)
	# The niche's arch, its spandrels, the row of gables over it.
	_niche_front(x, 0.7, 3.02, 0.5, 3.92, 0.24)
	for k in 3:
		_ogee(x + (k - 1) * 0.44, 0.2, 3.46, 3.9, 0.27)
	box.call(0.68, 3.92, 4.0, 0.29, gold)
	box.call(0.6, 4.0, 4.24, 0.25, wood)
	for k in 5:
		_ring(Vector2(x + (k - 2) * 0.23, 4.12), 0.085, 0.028, 0.257)
	box.call(0.62, 4.24, 4.29, 0.28, gold)
	box.call(0.54, 4.29, 4.78, 0.22, deep)
	_arcade(x - 0.52, x + 0.52, 4.31, 4.76, 3, 0.227, 0.034, true)
	box.call(0.56, 4.78, 4.82, 0.25, gold)
	# The spire: a steep gable with gold edges, smaller ones inside it, leaves up its sides.
	face.prism(PackedVector2Array([Vector2(x - 0.5, 4.82), Vector2(x, 5.82), Vector2(x + 0.5, 4.82)]), 0.2, Vector3(0, 0, 0.08), wood)
	for inner: float in [1.0, 0.66, 0.36]:
		_trace(PackedVector2Array([Vector2(x - 0.48 * inner, 4.86), Vector2(x, 4.86 + 0.94 * inner), Vector2(x + 0.48 * inner, 4.86)]), 0.04, 0.187)
	for way: float in [-1.0, 1.0]:
		for k in 5:
			var t := (k + 0.5) / 5.5
			face.piece(Vector3.ONE * 0.07, Vector3(x + way * (0.52 * (1.0 - t) + 0.03), lerpf(4.84, 5.82, t), 0.1), gold, 0.0, PI / 4.0)
	_flower(Vector3(x, 5.9, 0.1), 0.13)
	# North Our Lady in white and blue, south a bearded saint in gold and black.
	if s < 0.0:
		saint(Vector3(x, 1.57, 0.24), 1.34, Color("ece6d6"), Color("2f4a86"), Color("cfc09a"), "child", true)
	else:
		saint(Vector3(x, 1.57, 0.24), 1.34, Color("d8a93f"), Color("c08a2c"), Color("3a3430"), "cross")

## The wood over an arch, standing off the wall, with a broad gold edge.
func _niche_front(x: float, half: float, foot: float, rise: float, top: float, z: float) -> void:
	var arch := Kit.gothic(half - 0.04, rise, foot, x, 8)
	var shape := PackedVector2Array([Vector2(x - half, foot), Vector2(x - half, top), Vector2(x + half, top), Vector2(x + half, foot)])
	for k in arch.size():
		shape.append(arch[arch.size() - 1 - k])
	face.prism(shape, 0.12, Vector3(0, 0, z - 0.06), wood)
	_trace(_lancet_on(arch, 1.6), 0.07, z + 0.007)

## An arch carried down to `foot` on both sides.
static func _lancet_on(arch: PackedVector2Array, foot: float) -> PackedVector2Array:
	var line := PackedVector2Array([Vector2(arch[0].x, foot)])
	line.append_array(arch)
	line.append(Vector2(arch[arch.size() - 1].x, foot))
	return line

# --- The platform and what stands on it ------------------------------------------------------------

func _platform() -> void:
	var black: Material = w.material("plain", Color("1f2023"))
	var lilies := _new_tool()
	for k in range(int(STAGE["steps"]) - 1, -1, -1):
		var half: Vector2 = STAGE["half"] + Vector2.ONE * float(STAGE["tread"]) * k
		var oval := PackedVector2Array()
		for i in 72:
			var a := TAU * i / 72.0
			oval.append(Vector2(float(STAGE["x"]) + cos(a) * half.x, sin(a) * half.y))
		var top := float(STAGE["rise"]) * (int(STAGE["steps"]) - k)
		kit.slab(oval, 0.0, top, marble, black if k % 2 == 0 else marble)
		# (a white lip along every step's edge, over the black)
		var lip := PackedVector3Array()
		for i in 73:
			var a := TAU * i / 72.0
			lip.append(Vector3(float(STAGE["x"]) + cos(a) * (half.x + 0.004), top + 0.004, sin(a) * (half.y + 0.004)))
		kit.sweep(lip, 0.03, 0.022, marble, true)
		if k % 2 == 0:
			for i in 44:
				var a := TAU * (i + 0.5) / 44.0
				var out := Vector3(cos(a) / half.x, 0.0, sin(a) / half.y).normalized()
				var at := Vector3(float(STAGE["x"]) + cos(a) * half.x, top - float(STAGE["rise"]) * 0.55, sin(a) * half.y) + out * 0.008
				_lily(lilies, at, out, 0.085)
	kit.mesh(w.commit(lilies), Vector3.ZERO, gold)

## A gold lily: three petals tied by a bar.
func _lily(tool: SurfaceTool, at: Vector3, out: Vector3, size: float) -> void:
	var right := Vector3.UP.cross(out).normalized()
	var p := func(x: float, y: float) -> Vector3: return at + right * x * size + Vector3.UP * y * size
	kit.facet(tool, [p.call(0, 0.55), p.call(0.17, 0.1), p.call(0, -0.5), p.call(-0.17, 0.1)], out)
	for way: float in [-1.0, 1.0]:
		kit.facet(tool, [p.call(way * 0.16, -0.12), p.call(way * 0.34, 0.34), p.call(way * 0.58, 0.16), p.call(way * 0.42, -0.02)], out)
	kit.facet(tool, [p.call(-0.36, -0.2), p.call(-0.36, -0.08), p.call(0.36, -0.08), p.call(0.36, -0.2)], out)

## The altar table: a gold front of seven panels, sheaves of leaves on the six, a round picture on the middle one; over
## it the green cloth with five gold crosses and a white one on top, candles, the book.
func _table() -> void:
	var front := Kit.new(w, -PI / 2.0, kit.frame * Vector3(TABLE.position.x + 0.1, STAGE_TOP, 0.0))
	var half := TABLE.size.y / 2.0
	var back := -(TABLE.size.x - 0.2)
	front.block(-half + 0.04, half - 0.04, 0.0, 0.1, back - 0.04, 0.06, gold)
	front.block(-half + 0.08, half - 0.08, 0.1, 0.84, back, 0.0, gold)
	var leaf := _new_tool()
	for k in 7:
		if k == 3:
			continue
		var x := (k - 3) * 0.33 + (0.13 if k > 3 else -0.13)
		front.block(x - 0.14, x + 0.14, 0.3, 0.68, 0.0, 0.008, deep)
		for q in 7:
			var a := PI / 2.0 + (q - 3) * 0.3
			var tip := Vector3(x + cos(a) * 0.3 * 0.62, 0.3 + sin(a) * 0.34, 0.014)
			var root := Vector3(x + (q - 3) * -0.006, 0.28, 0.014)
			var side := Vector3(-sin(a), cos(a), 0.0) * 0.012
			front.facet(leaf, [root - side, root + side, tip + side * 1.6, tip - side * 1.6], Vector3.BACK)
	front.mesh(w.commit(leaf), Vector3.ZERO, w.glow(Color("f0c659"), 0.2, 0.4))
	front.cylinder(0.17, 0.02, Vector3(0, 0.44, 0.01), w.material("plain", Color("a8762a")), 18, -1.0, Basis(Vector3.RIGHT, PI / 2.0))
	front.cylinder(0.135, 0.024, Vector3(0, 0.44, 0.012), w.glow(Color("f0c659"), 0.2, 0.4), 18, -1.0, Basis(Vector3.RIGHT, PI / 2.0))
	front.block(-0.07, 0.07, 0.4, 0.46, 0.012, 0.03, pale)
	# The cloths.
	var green: Material = w.material("plain", Color("14603f"))
	front.block(-half, half, 0.84, 0.92, back - 0.08, 0.09, marble)
	front.block(-half - 0.01, half + 0.01, 0.66, 0.9, 0.085, 0.1, green)
	front.block(-half - 0.01, half + 0.01, 0.64, 0.665, 0.085, 0.108, gold)
	for way: float in [-1.0, 1.0]:
		front.block(way * half, way * (half + 0.015), 0.2, 0.9, back - 0.06, 0.1, green)
	for k in 5:
		var x := (k - 2) * 0.55
		front.block(x - 0.018, x + 0.018, 0.72, 0.85, 0.1, 0.108, gold)
		front.block(x - 0.055, x + 0.055, 0.768, 0.802, 0.1, 0.108, gold)
	var wax: Material = w.material("plain", Color("f6f0dd"))
	var flame: Material = w.glow(Color("ffd37a"), 1.6, 2.6)
	for x: float in [-1.2, -1.04, 1.04, 1.2]:
		front.cylinder(0.045, 0.05, Vector3(x, 0.945, -0.3), gold, 10)
		front.cylinder(0.018, 0.24, Vector3(x, 1.08, -0.3), wax, 8)
		front.cylinder(0.014, 0.05, Vector3(x, 1.225, -0.3), flame, 6, 0.002)
	front.piece(Vector3(0.34, 0.03, 0.26), Vector3(0.28, 1.0, -0.4), w.material("plain", Color("7b2a22")), 0.0, -0.5)
	# White and yellow flowers at its feet, by the desk and across from it.
	for k in FLOWERS.size():
		var pot := FLOWERS[k]
		var spots := Kit.scatter(Rect2(pot.x - pot.z, pot.y - pot.z, pot.z * 2.0, pot.z * 2.0), 0.0, 0.13, 40 + k, func(q: Vector2) -> bool: return q.distance_to(Vector2(pot.x, pot.y)) < pot.z)
		var up: Array[Vector3] = []
		for spot in spots:
			up.append(Vector3(spot.x, STAGE_TOP + 0.1 + 0.3 * (1.0 - Vector2(spot.x, spot.z).distance_to(Vector2(pot.x, pot.y)) / pot.z), spot.z))
		kit.ground_cover(up, 50 + k, [Color("31551f"), Color("3f6a2e"), Color("4d7a35"), Color("6b9440"), Color("8fb452")], 0.3)
		var random := RandomNumberGenerator.new()
		random.seed = 60 + k
		for i in up.size():
			if random.randf() < 0.62:
				kit.piece(Vector3.ONE * random.randf_range(0.06, 0.1), up[i] + Vector3(-0.05, 0.09, random.randf_range(-0.05, 0.05)), [w.material("plain", Color("fbf6e6")), w.material("plain", Color("f3cf3f")), w.material("plain", Color("f7e08a"))][i % 3], random.randf() * PI, PI / 4.0)

## The reading desk: dark wood swelling out to its top, four cream roundels on its front, gold arches down its sides.
func _desk() -> void:
	var middle := DESK.get_center()
	var front := Kit.new(w, -PI / 2.0, kit.frame * Vector3(middle.x, STAGE_TOP, middle.y))
	var dark: Material = w.material("plain", Color("3d2318"))
	front.block(-0.34, 0.34, 0.0, 0.1, -0.28, 0.28, gold)
	front.block(-0.3, 0.3, 0.1, 0.18, -0.24, 0.24, dark)
	for k in 6: # (each course a little wider than the one below)
		var t := k / 5.0
		var out := 0.24 + 0.12 * t * t
		front.block(-out, out, 0.18 + k * 0.125, 0.306 + k * 0.125, -out * 0.8, out * 0.8, dark)
		for way: float in [-1.0, 1.0]:
			front.block(way * (out - 0.03), way * (out + 0.005), 0.18 + k * 0.125, 0.306 + k * 0.125, out * 0.8 - 0.03, out * 0.8 + 0.006, gold)
	for x: float in [-0.11, 0.11]:
		for y: float in [0.42, 0.68]:
			front.cylinder(0.092, 0.02, Vector3(x, y, 0.262), pale, 14, -1.0, Basis(Vector3.RIGHT, PI / 2.0))
			front.cylinder(0.05, 0.026, Vector3(x, y, 0.264), w.material("plain", Color("cdb98c")), 10, -1.0, Basis(Vector3.RIGHT, PI / 2.0))
	front.block(-0.45, 0.45, 0.93, 1.0, -0.34, 0.34, wood)
	front.block(-0.46, 0.46, 0.95, 0.98, -0.35, 0.35, gold)
	front.piece(Vector3(0.52, 0.03, 0.4), Vector3(0, 1.14, 0.02), wood, 0.0, 0.5)
	front.piece(Vector3(0.42, 0.02, 0.3), Vector3(0, 1.165, 0.01), marble, 0.0, 0.5)
	front.bar(Vector3(0.16, 1.0, -0.1), Vector3(0.1, 1.36, -0.16), 0.008, w.material("plain", Color("202122")))

## Red velvet chairs in gold frames: the priest's with a higher back between two others behind the table, one more to the
## south by a small white table; a sanctuary lamp on the south panel, the tall candle by the screen.
func _chairs() -> void:
	var red: Material = w.material("plain", Color("a3262a"))
	var chair := func(x: float, z: float, back: float) -> void:
		var at := Kit.new(w, -PI / 2.0, kit.frame * Vector3(x, STAGE_TOP, z))
		for way: float in [-1.0, 1.0]:
			at.block(way * 0.27, way * 0.32, 0.0, back, -0.06, 0.0, gold)
			at.block(way * 0.27, way * 0.32, 0.0, 0.66, 0.44, 0.5, gold)
			at.block(way * 0.26, way * 0.33, 0.62, 0.68, 0.0, 0.5, gold)
		at.block(-0.28, 0.28, 0.36, 0.42, 0.0, 0.52, gold)
		at.block(-0.27, 0.27, 0.42, 0.5, 0.0, 0.5, red)
		at.block(-0.27, 0.27, 0.56, back - 0.04, -0.04, 0.02, red)
		at.prism(PackedVector2Array([Vector2(-0.32, back - 0.04), Vector2(-0.2, back + 0.08), Vector2(0, back + 0.15), Vector2(0.2, back + 0.08), Vector2(0.32, back - 0.04)]), 0.06, Vector3(0, 0, -0.02), gold)
	for z: float in [-0.95, 0.0, 0.95]:
		chair.call(30.8, z, 1.24 if z == 0.0 else 1.0)
	chair.call(SIDE_CHAIR.end.x, SIDE_CHAIR.get_center().y, 1.0)
	var at := SIDE_TABLE.get_center()
	kit.block(SIDE_TABLE.position.x, SIDE_TABLE.end.x, 0.0, 0.8, SIDE_TABLE.position.y, SIDE_TABLE.end.y, marble)
	kit.block(SIDE_TABLE.position.x - 0.02, SIDE_TABLE.end.x + 0.02, 0.78, 0.82, SIDE_TABLE.position.y - 0.02, SIDE_TABLE.end.y + 0.02, w.material("plain", Color("e6e0d2")))
	kit.piece(Vector3(0.04, 0.34, 0.28), Vector3(at.x, 1.0, at.y), wood, 0.0, 0.0)
	kit.piece(Vector3(0.045, 0.26, 0.2), Vector3(at.x - 0.004, 1.0, at.y), w.material("plain", Color("dfc493")))
	# The sanctuary lamp: a gold cup on three chains with a red glass.
	var hang := Vector3(3.32, 3.1, 0.34)
	face.bar(Vector3(3.32, 3.72, 0.12), Vector3(3.32, 3.76, 0.34), 0.018, gold)
	for k in 3:
		var way := Vector3(cos(TAU * k / 3.0), 0, sin(TAU * k / 3.0)) * 0.085
		face.bar(hang + way, Vector3(3.32, 3.74, 0.34), 0.009, gold)
	face.cylinder(0.03, 0.2, hang - Vector3(0, 0.06, 0), gold, 10, 0.1)
	face.cylinder(0.05, 0.12, hang + Vector3(0, 0.08, 0), w.glow(Color("d8322a"), 1.2, 2.2), 10, 0.055)
	face.cylinder(0.05, 0.1, hang - Vector3(0, 0.2, 0), gold, 8, 0.02)
	# The Easter candle in its tall gold stand.
	var stand := Vector3(-2.62, STAGE_TOP - 0.48, 0.42)
	face.cylinder(0.17, 0.05, stand + Vector3(0, 0.03, 0), gold, 14)
	face.cylinder(0.035, 1.1, stand + Vector3(0, 0.58, 0), gold, 10)
	face.cylinder(0.05, 0.1, stand + Vector3(0, 1.17, 0), gold, 12, 0.11)
	face.cylinder(0.04, 0.95, stand + Vector3(0, 1.68, 0), w.material("plain", Color("f6f0dd")), 10)
