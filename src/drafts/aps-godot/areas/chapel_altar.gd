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
const Figures := preload("res://areas/chapel_figures.gd")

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
var shades: SurfaceTool
var lights: SurfaceTool
var shafts: SurfaceTool
## The statues, and every small thing that has colours of its own.
var carved: Figures

## Builds it in `on`'s frame, the chapel's; `crown` is the height of the vault's middle over the wall, `spring` its foot,
## `half` half its width there.
func build(on: Kit, crown: float, spring: float, half: float) -> void:
	prepare(on, Kit.new(on.w, -PI / 2.0, on.frame * Vector3(WALL, 0.0, 0.0)))
	lines = _new_tool()
	shades = _new_tool()
	lights = _new_tool()
	shafts = _new_tool()
	carved = Figures.new(face)
	_wall(crown, spring, half)
	_screen_base()
	_screen_storeys()
	_screen_towers()
	for side: float in [-1.0, 1.0]:
		_side_altar(side)
	face.mesh(w.commit(lines), Vector3.ZERO, gold)
	face.mesh(w.commit(shades), Vector3.ZERO, w.material("plain", Color("2c130b")))
	face.mesh(w.commit(lights), Vector3.ZERO, w.glow(Color("f6da8a"), 0.2, 0.42))
	face.mesh(w.commit(shafts), Vector3.ZERO, wood)
	_platform()
	_table()
	_desk()
	_chairs()
	carved.done()

## The materials, and the frame its figures stand in (z the way they face).
func prepare(on: Kit, facing: Kit) -> void:
	kit = on
	w = on.w
	face = facing
	white = w.material("plain", Color("f6f3ee"))
	wood = w.material("plain", Color("65321e"))
	deep = w.material("plain", Color("3b1b12"))
	gold = w.glow(Color("cd9839"), 0.13, 0.32)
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

## A flat gilt line `wide` across, through points (x, y) on a face at z: its own shadow under it and light along its upper
## edge, so that it reads as carved (not when `plain`, on a white wall).
func _trace(line: PackedVector2Array, wide: float, z: float, plain := false) -> void:
	_ribbon(lines, line, wide, z, Vector2.ZERO)
	if not plain:
		_ribbon(shades, line, wide, z - 0.003, Vector2(0.013, -0.015))
		if wide > 0.019:
			_ribbon(lights, line, wide * 0.36, z + 0.003, Vector2(-0.2, 0.26) * wide)

func _ribbon(tool: SurfaceTool, line: PackedVector2Array, wide: float, z: float, off: Vector2) -> void:
	for i in line.size() - 1:
		var a := line[i] + off
		var b := line[i + 1] + off
		var way := (b - a).normalized()
		var side := way.orthogonal() * wide / 2.0
		var on := way * wide * 0.3
		face.facet(tool, [_on(a - on + side, z), _on(a - on - side, z), _on(b + on - side, z), _on(b + on + side, z)], Vector3.BACK)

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
		for k in 11:
			var t := k / 10.0
			# (bulging like the arch at first, then swept in to the tip)
			line.append(Vector2(x + way * half * (1.0 - t) * (1.0 + 0.55 * sin(PI * minf(t * 1.35, 1.0)) * (1.0 - t)), lerpf(foot, top, pow(t, 0.92))))
		for k in 10:
			face.bar(_on(line[k], z), _on(line[k + 1], z), 0.02, gold)
			carved.quad(_on(line[k] + Vector2(-0.006, 0.012), z + 0.024), _on(line[k + 1] + Vector2(-0.006, 0.012), z + 0.024), _on(line[k + 1] + Vector2(-0.004, 0.026), z + 0.024), _on(line[k] + Vector2(-0.004, 0.026), z + 0.024), Vector3.BACK, Figures.GILT.lightened(0.45))
			if k > 0:
				_crocket(_on(line[k], z), (line[k + 1] - line[k]).normalized(), way, 0.075 if k % 2 else 0.05)
	_flower(Vector3(x, top + 0.05, z), 0.1)

## A leaf curling off a gable's edge (which runs along `along`), to the side `way`.
func _crocket(at: Vector3, along: Vector2, way: float, size: float) -> void:
	var out := Vector2(along.y, -along.x) * (1.0 if along.y * way > 0.0 else -1.0)
	var p := func(o: float, u: float) -> Vector3: return at + _on(out * o * size + along * u * size, 0.012)
	carved.quad(p.call(0.0, -0.5), p.call(0.75, -0.3), p.call(1.1, 0.35), p.call(0.0, 0.35), Vector3.BACK, Figures.GILT)
	carved.quad(p.call(0.55, 0.0), p.call(1.1, 0.35), p.call(0.95, 0.75), p.call(0.45, 0.4), Vector3.BACK, Figures.GILT.lightened(0.3))

## What every gable and spire ends in: a stem with a knot, four gilt leaves and a bud.
func _flower(at: Vector3, size: float) -> void:
	var light := Figures.GILT.lightened(0.25)
	carved.box(at, Vector3(size * 0.22, size * 1.7, size * 0.22), Figures.GILT)
	carved.box(at - Vector3(0, size * 0.45, 0), Vector3(size * 0.55, size * 0.18, size * 0.4), Figures.OLD_GILT)
	for way: float in [-1.0, 1.0]:
		carved.quad(at + Vector3(0, -size * 0.12, size * 0.2), at + Vector3(way * size * 0.7, size * 0.1, size * 0.2), at + Vector3(way * size * 0.62, size * 0.42, size * 0.2), at + Vector3(0, size * 0.22, size * 0.2), Vector3.BACK, light if way < 0.0 else Figures.GILT)
	carved.ball(at + Vector3(0, size * 0.78, 0), Vector3(0.24, 0.34, 0.24) * size, Figures.one(light), 6, 4)

## A capital round a shaft: a ring, a crown of leaves opening upwards, a square slab.
func _capital(x: float, y: float, z: float, radius: float) -> void:
	carved.box(Vector3(x, y - 0.045, z), Vector3(radius * 2.5, 0.022, radius * 2.5), Figures.OLD_GILT)
	for k in 3:
		var off := (k - 1) * radius * 1.05
		carved.quad(Vector3(x + off * 0.6 - radius * 0.42, y - 0.035, z + radius * 1.15), Vector3(x + off * 0.6 + radius * 0.42, y - 0.035, z + radius * 1.15), Vector3(x + off * 1.35 + radius * 0.52, y + 0.03, z + radius * 1.7), Vector3(x + off * 1.35 - radius * 0.52, y + 0.03, z + radius * 1.7), Vector3.BACK, Figures.GILT.lightened(0.3 if k == 0 else 0.1) if k < 2 else Figures.GILT.darkened(0.12))
	carved.box(Vector3(x, y + 0.045, z), Vector3(radius * 3.6, 0.03, radius * 3.2), Figures.GILT)

## A twisted column: a slim wooden shaft with a gold band wound up it, a gilt vine's leaves in the band's hollows, capitals
## at its ends and one a third of the way down.
func _twisted(x: float, z: float, y0: float, y1: float, radius := 0.036) -> void:
	var turns := maxi(2, roundi((y1 - y0) / 0.17))
	var out := func(k: float, r: float, y: float) -> Vector3: return Vector3(x + cos(TAU * k) * r, y, z + sin(TAU * k) * r)
	for k in 8:
		var a: float = k / 8.0
		var b := (k + 1) / 8.0
		face.facet(shafts, [out.call(a, radius, y0), out.call(b, radius, y0), out.call(b, radius, y1), out.call(a, radius, y1)], (out.call((a + b) / 2.0, 1.0, 0.0) as Vector3) - Vector3(x, 0, z))
	var band := 0.075
	for k in turns * 8:
		var a := k / 8.0
		var b := (k + 1) / 8.0
		if sin(TAU * (a + b) / 2.0) < -0.3:
			continue # (never seen, against the wood)
		var ya := lerpf(y0, y1 - band, a / turns)
		var yb := lerpf(y0, y1 - band, b / turns)
		var facing := (out.call((a + b) / 2.0, 1.0, 0.0) as Vector3) - Vector3(x, 0, z)
		face.facet(lines, [out.call(a, radius + 0.012, ya), out.call(b, radius + 0.012, yb), out.call(b, radius + 0.012, yb + band), out.call(a, radius + 0.012, ya + band)], facing)
		face.facet(lights, [out.call(a, radius + 0.015, ya + band * 0.66), out.call(b, radius + 0.015, yb + band * 0.66), out.call(b, radius + 0.015, yb + band), out.call(a, radius + 0.015, ya + band)], facing)
	for y: float in [y0, lerpf(y0, y1, 0.68), y1]:
		_capital(x, y, z, radius)

## A pinnacle: a square shaft with a blind arch on its face, a steep little spire with leaves up its edges.
func _pinnacle(x: float, z: float, y0: float, y1: float, half: float, shaft := 0.38, gilt := false) -> void:
	var neck := lerpf(y0, y1, shaft)
	if shaft > 0.0:
		face.block(x - half, x + half, y0, neck, z - half, z + half, wood)
		_trace(_lancet(x, half * 0.6, y0 + 0.03, neck - 0.03, 2), 0.018, z + half + 0.006)
		face.block(x - half * 1.25, x + half * 1.25, neck - 0.03, neck + 0.015, z - half * 1.25, z + half * 1.25, gold)
	face.taper(Vector2(x, z), neck, y1 - 0.06, half * 1.05, 0.012, gold if gilt else wood)
	if not gilt and half > 0.05:
		for way: float in [-1.0, 1.0]:
			carved.quad(Vector3(x + way * half * 0.86, neck, z + half * 1.07), Vector3(x + way * half * 1.04, neck, z + half * 1.07), Vector3(x + way * 0.012, y1 - 0.06, z + 0.016), Vector3(x, y1 - 0.06, z + 0.016), Vector3.BACK, Figures.GILT if way > 0.0 else Figures.GILT.lightened(0.25))
	var steps := maxi(3, roundi((y1 - neck) / 0.13))
	for k in steps:
		var t := (k + 0.4) / (steps + 0.4)
		var r := half * 1.05 * (1.0 - t) + 0.012
		for way: float in [-1.0, 1.0]:
			_crocket(Vector3(x + way * r, lerpf(neck, y1, t), z + r), Vector2(-way * 0.18, 1.0).normalized(), way, lerpf(0.07, 0.045, t))
		if gilt: # (tiles down the spire)
			carved.box(Vector3(x, lerpf(neck, y1, t) - 0.03, z + r * 0.98), Vector3(r * 1.5, 0.014, 0.012), Figures.OLD_GILT)
	_flower(Vector3(x, y1 - 0.02, z), 0.085)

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
	_trace(outer, 0.05, 0.045, true)
	_trace(arch, 0.035, 0.045, true)
	var bronze: Material = w.material("plain", Color("8d6f33"))
	for s: float in [-1.0, 1.0]:
		for k in range(8, 13):
			var a := arch[k].lerp(outer[k], 0.5)
			var b := arch[k + 1].lerp(outer[k + 1], 0.5)
			face.bar(Vector3(s * a.x, a.y, 0.04), Vector3(s * b.x, b.y, 0.04), 0.07, bronze)
		_painted_angel(Vector3(s * 3.14, 4.84, 0.06), s * 0.08, Color("4f7a78") if s < 0.0 else Color("5f7a45"), Color("c99a3f"), false)
		_painted_angel(Vector3(s * 2.84, 6.02, 0.06), s * 0.6, Color("b33a2b"), Color("e6d3a2"), true)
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

## An angel painted on the band: 40 by 66 texels, robe, wings, a face in its halo, a scroll or a lily in its hands; `spin`
## turned with the arch.
func _painted_angel(foot: Vector3, spin: float, robe: Color, over: Color, flying: bool) -> void:
	var image := Image.create(44, 66, true, Image.FORMAT_RGBA8)
	var fill := func(points: Array, tone: Color, pleat: float) -> void:
		var shape := PackedVector2Array(points)
		for y in 66:
			for x in 44:
				var p := Vector2(x + 0.5, y + 0.5)
				if not Geometry2D.is_point_in_polygon(p, shape):
					continue
				var wave := sin(x * pleat + y * 0.12)
				var edge := not Geometry2D.is_point_in_polygon(p + Vector2(1.1, 0.6), shape)
				image.set_pixel(x, y, tone.darkened(0.42) if edge else (tone.lightened(0.24) if wave > 0.45 else (tone.darkened(0.2) if wave < -0.5 else tone)))
	var feather := Color("f0e6cf")
	for way: float in [-1.0, 1.0]:
		var lift := 0.0 if flying else 6.0
		fill.call([Vector2(22 + way * 4, 20), Vector2(22 + way * 13, 5 + lift), Vector2(22 + way * 20, 6 + lift), Vector2(22 + way * 20, 24 + lift), Vector2(22 + way * 14, 40 + lift), Vector2(22 + way * 6, 32)], feather, 1.5)
		for k in 5: # the feathers' tips, red and blue like the painter's
			image.fill_rect(Rect2i(int(22 + way * (19 - k * 2.6)) - 1, int(24 + lift + k * 3.2), 2, 3), Color("b2503c") if k % 2 else Color("6f86a6"))
	fill.call([Vector2(16, 24), Vector2(28, 24), Vector2(30, 44), Vector2(34 if flying else 31, 62), Vector2(26, 65), Vector2(14, 64), Vector2(12, 60), Vector2(15, 42)], robe, 1.15)
	fill.call([Vector2(15, 24), Vector2(21, 24), Vector2(31, 46), Vector2(30, 54), Vector2(24, 46), Vector2(16, 34)], over, 0.9)
	fill.call([Vector2(13, 26), Vector2(17, 25), Vector2(24, 36), Vector2(22, 40), Vector2(12, 34)], robe.lightened(0.12), 0.7) # sleeves
	fill.call([Vector2(27, 25), Vector2(31, 26), Vector2(32, 34), Vector2(23, 40), Vector2(22, 36)], robe.lightened(0.05), 0.7)
	image.fill_rect(Rect2i(21, 36, 3, 3), Color("dcae8a"))
	for x in range(13, 32): # gold at the hem
		for y in range(60, 64):
			if image.get_pixel(x, y).a > 0.0 and y == 61:
				image.set_pixel(x, y, Color("d9a83f"))
	if flying:
		fill.call([Vector2(6, 44), Vector2(24, 36), Vector2(26, 40), Vector2(8, 49)], Color("f6ecd0"), 0.3) # a scroll
		for k in 5:
			image.set_pixel(10 + k * 3, 45 - k, Color("6b4a30"))
	else:
		for k in 22: # a lily's stem
			image.set_pixel(24 + k / 5, 38 - k, Color("5c7c43"))
		image.fill_rect(Rect2i(27, 14, 4, 4), Color("fbf7ea"))
	for y in range(4, 26):
		for x in range(12, 33):
			var p := Vector2(x + 0.5, y + 0.5) - Vector2(22, 16)
			var far := p.length()
			if far > 7.6 and far < 9.2:
				image.set_pixel(x, y, Color("d9a83f"))
			elif far <= 6.6 and (p.y < -1.6 or absf(p.x) > 4.2):
				image.set_pixel(x, y, Color("6a4427") if (x + y) % 3 else Color("85592f"))
			elif Vector2(p.x, p.y * 0.9).length() < 5.2:
				image.set_pixel(x, y, Color("e3b691") if p.x < 2.0 else Color("c99572"))
	for spot: Array in [[19, 16, "3a2418"], [24, 16, "3a2418"], [21, 20, "b0574a"], [22, 20, "b0574a"], [18, 19, "d98f78"], [25, 19, "c87f68"]]:
		image.set_pixel(spot[0], spot[1], Color(spot[2]))
	var size := Vector2(0.76, 1.14)
	var made := face.picture(foot, size, image)
	made.transform.basis = made.transform.basis * Basis(Vector3.BACK, spin)
	made.position = face.frame * (foot + Basis(Vector3.BACK, spin) * Vector3(0, size.y / 2.0, 0))
	var paint := made.material_override as StandardMaterial3D
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	paint.alpha_scissor_threshold = 0.5
	made.name = "PaintedAngel"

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
	for k in 44: # little leaves along the shelf's edge
		carved.box(Vector3(-2.15 + k * 0.1, 1.125, 0.264), Vector3(0.05, 0.035, 0.012), Figures.GILT if k % 2 else Figures.OLD_GILT)
	for s: float in [-1.0, 1.0]:
		# A wide arch of three lights under an ogee, blind arches over it, a small saint in a niche at either end.
		_trace(_lancet(s * 1.33, 0.38, 0.24, 0.9, 6), 0.035, 0.207)
		_arcade(s * 0.99, s * 1.67, 0.24, 0.68, 3, 0.207, 0.028)
		_ring(Vector2(s * 1.33, 0.75), 0.06, 0.02, 0.208)
		_arcade(s * 0.92, s * 1.74, 0.86, 1.05, 8, 0.207, 0.018)
		for x: float in [0.8, 1.9]:
			face.prism(_lancet(s * x, 0.125, 0.24, 1.03), 0.012, Vector3(0, 0, 0.2), deep)
			_trace(_lancet(s * x, 0.13, 0.24, 1.04), 0.026, 0.21)
			var who: String = {0.8: "bishop", 1.9: "heart"}[x] if s < 0.0 else {0.8: "carpenter", 1.9: "maiden"}[x]
			carved.saint(Vector3(s * x, 0.25, 0.26), 0.62, who)
	_tabernacle()

## The tabernacle on the shelf in the middle: a gold house on two steps, a sun with the host on its doors between
## little columns, a gable, three spires, a gilt angel kneeling to either side.
func _tabernacle() -> void:
	face.block(-0.46, 0.46, SHELF, 1.27, -0.06, 0.4, gold)
	face.block(-0.4, 0.4, 1.27, 1.32, -0.06, 0.36, gold)
	face.block(-0.27, 0.27, 1.32, 1.76, 0.0, 0.3, gold)
	carved.box(Vector3(0, 1.54, 0.302), Vector3(0.36, 0.38, 0.01), Color("5d3414"))
	carved.box(Vector3(0, 1.54, 0.309), Vector3(0.012, 0.38, 0.006), Figures.GILT)
	carved.sun(Vector3(0, 1.55, 0.316), 0.06, 0.15, 16)
	carved.ball(Vector3(0, 1.55, 0.312), Vector3(0.048, 0.048, 0.012), Figures.one(Color("fdf6e0")), 10, 5)
	carved.box(Vector3(0, 1.55, 0.327), Vector3(0.012, 0.055, 0.004), Color("c08a2e"))
	carved.box(Vector3(0, 1.557, 0.327), Vector3(0.038, 0.012, 0.004), Color("c08a2e"))
	for way: float in [-1.0, 1.0]:
		face.cylinder(0.022, 0.4, Vector3(way * 0.225, 1.54, 0.32), gold, 8)
		_capital(way * 0.225, 1.74, 0.32, 0.024)
		_capital(way * 0.225, 1.37, 0.32, 0.024)
		carved.gilt_angel(Vector3(way * 0.56, SHELF, 0.16), 0.4)
	_ogee(0.0, 0.25, 1.77, 2.02, 0.29)
	_pinnacle(0.0, 0.16, 1.76, 2.42, 0.12, 0.3, true)
	for s: float in [-1.0, 1.0]:
		_pinnacle(s * 0.35, 0.18, 1.32, 2.06, 0.055, 0.5, true)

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
	carved.saint(Vector3(-NICHE_X, 1.5, -0.26), 1.4, "friar")
	carved.saint(Vector3(NICHE_X, 1.5, -0.26), 1.4, "nun")
	carved.saint(Vector3(-NICHE_X, 4.12, -0.26), 1.22, "abbot")
	carved.saint(Vector3(NICHE_X, 4.12, -0.26), 1.22, "preacher")
	# The middle: a deep arch edged with gold beads for the Guardian Angel, over it another for the crucifix.
	_put(1.0, -0.54, 0.54, SHELF, 2.06, -0.52, -0.1, wood)
	face.block(-0.54, 0.54, 2.06, 2.12, -0.52, -0.04, gold)
	for s: float in [-1.0, 1.0]:
		_arcade(s * 0.3, s * 0.52, 1.3, 2.0, 1, -0.093, 0.025, true)
	_niche(0.0, 0.5, 2.12, 2.12, 3.5, 0.74, 4.46, false)
	_beads(_lancet(0.0, 0.52, 2.2, 4.26, 10), 0.0)
	carved.guardian(Vector3(0.0, 2.12, -0.24))
	face.block(-0.54, 0.54, 4.46, 4.54, -0.52, 0.05, gold)
	for s: float in [-1.0, 1.0]:
		face.piece(Vector3(0.3, 0.05, 0.04), Vector3(s * 0.2, 4.4, 0.02), gold, 0.0, 0.0)
		_put(s, 0.44, 0.54, 4.54, 6.62, -0.52, -0.02, wood)
		_put(s, 0.47, 0.5, 4.54, 6.62, -0.02, 0.0, gold)
	face.block(-0.44, 0.44, 4.54, 7.2, -0.7, -0.52, deep)
	_niche(0.0, 0.44, 4.54, 4.54, 6.08, 0.56, 6.72, false)
	_beads(_lancet(0.0, 0.45, 4.62, 6.66, 9), 0.0)
	carved.crucifix(Vector3(0.0, 4.54, -0.3), 1.96)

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
		_lantern(s * 1.28, TOP + 0.02, [6.2, 6.78, 7.46], 0.24)
	_ogee(0.0, 0.46, 6.5, 7.12, 0.03)
	face.block(-0.4, 0.4, 6.7, 7.16, -0.52, -0.06, wood)
	for s: float in [-1.0, 1.0]:
		_pinnacle(s * 0.48, -0.1, 6.62, 7.5, 0.055)
	_lantern(0.0, 6.9, [6.98, 7.32, 7.84], 0.24)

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
	_pinnacle(x, z, heights[1] + 0.02, heights[2], slim * 0.74, 0.0)
	for way: float in [-1.0, 1.0]:
		_pinnacle(x + way * (half + 0.01), z + half * 0.4, heights[0] + 0.05, lerpf(heights[1], heights[2], 0.12), 0.032, 0.55)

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
	for j in 9:
		for i in 7:
			if (i + j) % 2 == 0 and Vector2((i - 3) * 0.17, j * 0.2 - 1.2).length() < 0.72 or j < 6 and (i + j) % 2 == 0:
				var p := Vector3(x + (i - 3) * 0.17, 1.72 + j * 0.2, 0.044)
				carved.box(p, Vector3(0.014, 0.05, 0.004), Color("b98338"))
				carved.box(p, Vector3(0.05, 0.014, 0.004), Color("b98338"))
	carved.saint(Vector3(x, 1.57, 0.24), 1.42, "mother" if s < 0.0 else "father")
	var pinks := [Color("c86a9c"), Color("e3a3c4"), Color("fbf4ee"), Color("a94f86")]
	for way: float in [-1.0, 1.0]:
		carved.posy(Vector3(x + way * 0.45, 1.57, 0.26), Vector2(0.2, 0.2), pinks, 21 + int(way) + int(s) * 3, 40)
		for k in 2:
			var cup := Vector3(x + way * (0.92 + k * 0.17), 1.19, 0.5)
			carved.box(cup + Vector3(0, 0.02, 0), Vector3(0.09, 0.04, 0.09), Figures.OLD_GILT)
			carved.limb(cup + Vector3(0, 0.04, 0), cup + Vector3(0, 0.2 + k * -0.05, 0), 0.03, 0.028, Color("f7f1de"), Color("f7f1de"))
			face.cylinder(0.014, 0.05, cup + Vector3(0, 0.225 + k * -0.05, 0), w.glow(Color("ffd37a"), 1.6, 2.6), 6, 0.002)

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
		kit.slab(oval, top - float(STAGE["rise"]) - 0.01, top, marble, black if k % 2 == 0 else marble)
		if k == int(STAGE["steps"]) - 1: # (what the cut into a side room shows of its inside)
			var dark := StandardMaterial3D.new()
			dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			dark.albedo_color = Color(0.075, 0.068, 0.062) # (aps.gd CUT_COLOR)
			kit.flat(oval, kit.frame.origin.y + 0.014, dark)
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

## The altar table: a gold front beaten into seven panels, wheat, vines and lilies on six and the lamb on the middle one;
## over it the green cloth with its fringe and five gold crosses, white linen edged with lace on top, on that candles, a
## crucifix, the chalice and the book.
func _table() -> void:
	var front := Kit.new(w, -PI / 2.0, kit.frame * Vector3(TABLE.position.x + 0.1, STAGE_TOP, 0.0))
	var on := Figures.new(front)
	var half := TABLE.size.y / 2.0
	var back := -(TABLE.size.x - 0.2)
	front.block(-half + 0.04, half - 0.04, 0.0, 0.1, back - 0.04, 0.06, gold)
	front.block(-half + 0.08, half - 0.08, 0.1, 0.84, back, 0.0, gold)
	for k in 32:
		on.box(Vector3((k - 15.5) * 0.086, 0.052, 0.063), Vector3(0.05, 0.05, 0.012), Figures.GILT if k % 2 else Figures.OLD_GILT)
	front.picture(Vector3(0, 0.4, 0.008), Vector2(2.68, 0.6), _relief()).name = "AltarRelief"
	# The cloths.
	front.block(-half, half, 0.84, 0.92, back - 0.08, 0.09, marble)
	front.picture(Vector3(0, 0.77, 0.102), Vector2(half * 2.0 + 0.02, 0.27), _altar_cloth()).name = "AltarCloth"
	var green: Material = w.material("plain", Color("14603f"))
	for way: float in [-1.0, 1.0]:
		front.block(way * half, way * (half + 0.015), 0.2, 0.9, back - 0.06, 0.1, green)
	for k in 57: # lace
		on.box(Vector3((k - 28) * 0.05, 0.9 - (0.012 if k % 2 else 0.0), 0.107), Vector3(0.036, 0.05 if k % 2 else 0.03, 0.006), Color("fbf8f0"))
	var flame: Material = w.glow(Color("ffd37a"), 1.6, 2.6)
	for x: float in [-1.24, -1.06, -0.88, 0.88, 1.06, 1.24]:
		var tall := 0.3 - absf(absf(x) - 1.06) * 0.3
		on.box(Vector3(x, 0.935, -0.3), Vector3(0.1, 0.03, 0.1), Figures.OLD_GILT)
		on.ball(Vector3(x, 0.975, -0.3), Vector3(0.026, 0.035, 0.026), Figures.one(Figures.GILT.lightened(0.2)), 8, 5)
		on.box(Vector3(x, 1.015, -0.3), Vector3(0.075, 0.016, 0.075), Figures.GILT)
		on.limb(Vector3(x, 1.02, -0.3), Vector3(x, 1.02 + tall, -0.3), 0.021, 0.019, Color("f7f1de"), Color("f7f1de"))
		front.cylinder(0.014, 0.055, Vector3(x, 1.055 + tall, -0.3), flame, 6, 0.002)
	on.box(Vector3(-0.42, 0.94, -0.42), Vector3(0.14, 0.04, 0.1), Figures.OLD_GILT)
	on._cross(Vector3(-0.42, 1.14, -0.42), 0.4)
	on.limb(Vector3(0.0, 0.92, -0.3), Vector3(0.0, 0.98, -0.3), 0.045, 0.012, Figures.GILT) # the chalice, its paten and veil
	on.ball(Vector3(0.0, 0.995, -0.3), Vector3(0.022, 0.02, 0.022), Figures.one(Figures.GILT.lightened(0.3)), 8, 4)
	on.limb(Vector3(0.0, 1.0, -0.3), Vector3(0.0, 1.07, -0.3), 0.02, 0.05, Figures.GILT.lightened(0.1))
	on.box(Vector3(0.0, 1.077, -0.3), Vector3(0.12, 0.012, 0.12), Color("f8f4e8"))
	on.box(Vector3(0.32, 1.0, -0.4), Vector3(0.36, 0.03, 0.28), Color("7b2a22"), Basis(Vector3.RIGHT, 0.5))
	on.box(Vector3(0.32, 1.02, -0.395), Vector3(0.32, 0.02, 0.24), Color("f8f1de"), Basis(Vector3.RIGHT, 0.5))
	for line in 5:
		on.box(Vector3(0.32 + (0.08 if line % 2 else -0.08), 1.075 - line * 0.02, -0.42 + line * 0.035), Vector3(0.11, 0.008, 0.008), Color("8d7a66"))
	on.limb(Vector3(0.62, 0.92, -0.2), Vector3(0.54, 1.14, -0.24), 0.008, 0.006, Color("202122")) # a microphone
	on.ball(Vector3(0.535, 1.155, -0.24), Vector3(0.018, 0.02, 0.018), Figures.one(Color("202122")), 6, 4)
	on.done()
	# White and yellow flowers at its feet, by the desk and across from it.
	for k in FLOWERS.size():
		var pot := FLOWERS[k]
		var spots := Kit.scatter(Rect2(pot.x - pot.z, pot.y - pot.z, pot.z * 2.0, pot.z * 2.0), 0.0, 0.13, 40 + k, func(q: Vector2) -> bool: return q.distance_to(Vector2(pot.x, pot.y)) < pot.z)
		var up: Array[Vector3] = []
		for spot in spots:
			up.append(Vector3(spot.x, STAGE_TOP + 0.1 + 0.3 * (1.0 - Vector2(spot.x, spot.z).distance_to(Vector2(pot.x, pot.y)) / pot.z), spot.z))
		kit.ground_cover(up, 50 + k, [Color("31551f"), Color("3f6a2e"), Color("4d7a35"), Color("6b9440"), Color("8fb452")], 0.3)
		var bunch := Figures.new(Kit.new(w, -PI / 2.0, kit.frame * Vector3(pot.x - pot.z * 0.55, STAGE_TOP + 0.02, pot.y)))
		bunch.posy(Vector3.ZERO, Vector2(pot.z * 1.05, 0.46), [Color("fbf6e6"), Color("f3cf3f"), Color("f7e08a"), Color("fbf6e6"), Color("e9a53a")], 60 + k, 46)
		bunch.done()

## The table's gold front, 160 by 36 texels: a frame of beads, in each panel leaves and ears beaten out of the metal.
static func _relief() -> Image:
	var image := Image.create(160, 36, true, Image.FORMAT_RGBA8)
	var random := RandomNumberGenerator.new()
	random.seed = 77
	var ground := Color("8f6420")
	var body := Color("c99a3e")
	var light := Color("f4d988")
	for y in 36:
		for x in 160:
			image.set_pixel(x, y, ground.darkened(random.randf() * 0.2))
	var put := func(x: float, y: float, tone: Color) -> void:
		if x >= 0 and y >= 0 and x < 160 and y < 36:
			image.set_pixel(int(x), int(y), tone)
	var stroke := func(a: Vector2, b: Vector2, tone: Color) -> void:
		var steps := int(maxf(absf(b.x - a.x), absf(b.y - a.y))) + 1
		for k in steps + 1:
			var p := a.lerp(b, float(k) / steps)
			put.call(p.x + 1, p.y + 1, Color("5b3b12"))
			put.call(p.x, p.y, tone)
	var edges := [2, 22, 42, 62, 98, 118, 138, 158]
	for k in 7:
		var x0: int = edges[k]
		var x1: int = edges[k + 1]
		image.fill_rect(Rect2i(x0, 1, x1 - x0, 1), light)
		image.fill_rect(Rect2i(x0, 33, x1 - x0, 1), body)
		image.fill_rect(Rect2i(x0, 1, 1, 33), light)
		image.fill_rect(Rect2i(x1 - 1, 1, 1, 33), body)
		for x in range(x0 + 2, x1 - 2, 2):
			put.call(x, 3, body)
			put.call(x, 31, body)
		var middle := (x0 + x1) / 2.0
		if k == 3: # the lamb with its banner on the book, rays about it
			for q in 20:
				var way := Vector2.from_angle(TAU * q / 20.0)
				stroke.call(Vector2(middle, 17) + way * Vector2(9, 8), Vector2(middle, 17) + way * Vector2(16, 13), body if q % 2 else light)
			for y in range(8, 27):
				for x in range(int(middle) - 10, int(middle) + 11):
					var p := Vector2(x + 0.5 - middle, y + 0.5 - 18)
					if Vector2(p.x / 7.5, p.y / 3.8).length() < 1.0 or Vector2((p.x + 6.5) / 3.2, (p.y + 4.0) / 2.6).length() < 1.0:
						put.call(x, y, light if (x + y) % 3 else body)
			for leg: float in [-5.0, -2.0, 3.0, 6.0]:
				stroke.call(Vector2(middle + leg, 21), Vector2(middle + leg, 25), light)
			stroke.call(Vector2(middle + 2, 6), Vector2(middle + 5, 24), light)
			image.fill_rect(Rect2i(int(middle) + 3, 6, 7, 5), Color("f4e3b0"))
			image.fill_rect(Rect2i(int(middle) + 6, 6, 1, 5), Color("a4542c"))
			image.fill_rect(Rect2i(int(middle) + 3, 8, 7, 1), Color("a4542c"))
			image.fill_rect(Rect2i(int(middle) - 10, 26, 21, 3), body)
			image.fill_rect(Rect2i(int(middle) - 10, 26, 21, 1), light)
			continue
		var kind := [0, 1, 2, 9, 2, 1, 0][k] as int
		for q in 5: # stems from one foot, with ears of wheat, grapes or lilies
			var lean := (q - 2) * 3.4
			var tip := Vector2(middle + lean, 9.0 + absf(q - 2) * 2.6)
			stroke.call(Vector2(middle + lean * 0.12, 30), tip, body)
			for z in 4:
				var p := Vector2(middle + lean * 0.12, 30).lerp(tip, 0.35 + z * 0.17)
				put.call(p.x - 1, p.y, light)
				put.call(p.x + 2, p.y - 1, body.lightened(0.15))
			if kind == 0:
				for z in 4:
					put.call(tip.x - 1, tip.y + z * 2 - 2, light)
					put.call(tip.x + 1, tip.y + z * 2 - 1, light)
			elif kind == 1:
				for z in 6:
					put.call(tip.x + z % 3 - 1, tip.y + z / 2, light if z % 2 else Color("e0b45a"))
			else:
				image.fill_rect(Rect2i(int(tip.x) - 1, int(tip.y) - 2, 3, 2), light)
				put.call(tip.x - 2, tip.y - 3, light)
				put.call(tip.x + 2, tip.y - 3, light)
		stroke.call(Vector2(middle - 5, 27), Vector2(middle + 5, 27), light)
	return image

## The green cloth's front, 172 by 16 texels: folds, five crosses, two gold lines and a fringe.
static func _altar_cloth() -> Image:
	var image := Image.create(172, 16, true, Image.FORMAT_RGBA8)
	var green := Color("17683f")
	for y in 16:
		for x in 172:
			var fold := sin(x * 0.33 + sin(x * 0.07) * 2.0)
			image.set_pixel(x, y, green.lightened(0.1) if fold > 0.75 else (green.darkened(0.2) if fold < -0.8 else green))
	for k in 5:
		var at := Vector2i(86 + (k - 2) * 34, 6)
		for d in range(-4, 5): # arms that broaden outwards
			var broad := 1 if absi(d) > 2 else 0
			for e in range(-broad, broad + 1):
				image.set_pixel(at.x + d, at.y + e, Color("f0cd70") if e <= 0 else Color("c08f35"))
				image.set_pixel(at.x + e, at.y + d, Color("f0cd70") if e <= 0 else Color("c08f35"))
		image.set_pixel(at.x, at.y, Color("a4342c"))
	for x in 172:
		image.set_pixel(x, 12, Color("e2b550"))
		image.set_pixel(x, 14, Color("d3a141") if x % 2 else Color("8d6a26"))
		image.set_pixel(x, 15, Color("e2b550") if x % 2 else Color("6c521f"))
	return image

## The reading desk: dark wood swelling out to its top on a gilt foot of leaves, on its front four cream roundels with the
## evangelists' heads in gilt rings, gold arches down its sides, a red ribbon in the open book.
func _desk() -> void:
	var middle := DESK.get_center()
	var front := Kit.new(w, -PI / 2.0, kit.frame * Vector3(middle.x, STAGE_TOP, middle.y))
	var on := Figures.new(front)
	var dark: Material = w.material("plain", Color("3d2318"))
	front.block(-0.36, 0.36, 0.0, 0.08, -0.3, 0.3, gold)
	front.block(-0.31, 0.31, 0.08, 0.18, -0.25, 0.25, dark)
	for k in 9:
		on.quad(Vector3((k - 4) * 0.074 - 0.03, 0.082, 0.262), Vector3((k - 4) * 0.074 + 0.03, 0.082, 0.262), Vector3((k - 4) * 0.074 + 0.012, 0.17, 0.262), Vector3((k - 4) * 0.074 - 0.012, 0.17, 0.262), Vector3.BACK, Figures.GILT if k % 2 else Figures.GILT.lightened(0.3))
	for k in 6: # (each course a little wider than the one below)
		var t := k / 5.0
		var out := 0.24 + 0.12 * t * t
		front.block(-out, out, 0.18 + k * 0.125, 0.306 + k * 0.125, -out * 0.8, out * 0.8, dark)
		for way: float in [-1.0, 1.0]:
			front.block(way * (out - 0.03), way * (out + 0.005), 0.18 + k * 0.125, 0.306 + k * 0.125, out * 0.8 - 0.03, out * 0.8 + 0.006, gold)
			on.box(Vector3(way * (out - 0.014), 0.24 + k * 0.125, out * 0.8 + 0.01), Vector3(0.028, 0.05, 0.012), Figures.GILT.lightened(0.35))
	for x: float in [-0.115, 0.115]:
		for y: float in [0.42, 0.68]:
			var z := 0.262 if y < 0.5 else 0.29
			front.cylinder(0.1, 0.02, Vector3(x, y, z), gold, 16, -1.0, Basis(Vector3.RIGHT, PI / 2.0))
			front.cylinder(0.082, 0.026, Vector3(x, y, z), w.material("plain", Color("e7d6ad")), 16, -1.0, Basis(Vector3.RIGHT, PI / 2.0))
			on.ball(Vector3(x, y + 0.022, z + 0.014), Vector3(0.024, 0.03, 0.012), Figures.one(Color("a88d5e")), 8, 5)
			on.ball(Vector3(x, y - 0.035, z + 0.012), Vector3(0.05, 0.03, 0.01), Figures.one(Color("b99e6d")), 8, 4)
			on.box(Vector3(x + 0.045, y + 0.01, z + 0.014), Vector3(0.018, 0.04, 0.004), Color("caa65c"))
	front.block(-0.45, 0.45, 0.93, 1.0, -0.34, 0.34, wood)
	front.block(-0.46, 0.46, 0.95, 0.98, -0.35, 0.35, gold)
	front.piece(Vector3(0.52, 0.03, 0.4), Vector3(0, 1.14, 0.02), wood, 0.0, 0.5)
	front.piece(Vector3(0.42, 0.02, 0.3), Vector3(0, 1.165, 0.01), marble, 0.0, 0.5)
	on.box(Vector3(0.06, 1.05, 0.2), Vector3(0.02, 0.16, 0.012), Color("b3302a"))
	on.limb(Vector3(0.18, 1.0, -0.1), Vector3(0.12, 1.4, -0.16), 0.008, 0.007, Color("202122"))
	on.ball(Vector3(0.115, 1.42, -0.16), Vector3(0.02, 0.026, 0.02), Figures.one(Color("202122")), 6, 4)
	on.done()

## Red velvet chairs in gold frames: the priest's with a higher back between two others behind the table, one more to the
## south by a small white table; a sanctuary lamp on the south panel, the tall candle by the screen, a stand of candles, a
## standing fan in the niche's shadow.
func _chairs() -> void:
	var red: Material = w.material("plain", Color("a3262a"))
	var chair := func(x: float, z: float, back: float) -> void:
		var at := Kit.new(w, -PI / 2.0, kit.frame * Vector3(x, STAGE_TOP, z))
		var on := Figures.new(at)
		for way: float in [-1.0, 1.0]:
			at.block(way * 0.27, way * 0.32, 0.0, back, -0.06, 0.0, gold)
			at.block(way * 0.27, way * 0.32, 0.0, 0.66, 0.44, 0.5, gold)
			at.block(way * 0.26, way * 0.33, 0.62, 0.68, 0.0, 0.5, gold)
			on.ball(Vector3(way * 0.295, back + 0.02, -0.03), Vector3(0.034, 0.05, 0.034), Figures.one(Figures.GILT.lightened(0.2)), 8, 5)
			on.ball(Vector3(way * 0.295, 0.655, 0.5), Vector3(0.04, 0.04, 0.03), Figures.one(Figures.GILT.lightened(0.2)), 8, 5)
			for k in 4: # beads down the back's frame
				on.box(Vector3(way * 0.295, lerpf(0.72, back - 0.06, k / 3.0), 0.004), Vector3(0.03, 0.035, 0.012), Figures.GILT.lightened(0.35))
		at.block(-0.28, 0.28, 0.36, 0.42, 0.0, 0.52, gold)
		at.block(-0.27, 0.27, 0.42, 0.5, 0.0, 0.5, red)
		at.block(-0.27, 0.27, 0.56, back - 0.04, -0.04, 0.02, red)
		at.prism(PackedVector2Array([Vector2(-0.32, back - 0.04), Vector2(-0.24, back + 0.05), Vector2(-0.12, back + 0.08), Vector2(0, back + 0.17), Vector2(0.12, back + 0.08), Vector2(0.24, back + 0.05), Vector2(0.32, back - 0.04)]), 0.06, Vector3(0, 0, -0.02), gold)
		on.box(Vector3(0, back + 0.05, 0.016), Vector3(0.022, 0.13, 0.012), Color("fff0b8")) # a cross on its crest
		on.box(Vector3(0, back + 0.07, 0.016), Vector3(0.08, 0.022, 0.012), Color("fff0b8"))
		var rows := roundi((back - 0.62) / 0.11)
		for j in rows: # buttons in the velvet
			for i in 4 if j % 2 else 3:
				var p := Vector3((i - (1.5 if j % 2 else 1.0)) * 0.13, 0.63 + j * 0.11, 0.022)
				on.box(p, Vector3(0.02, 0.02, 0.006), Color("6f1519"))
				on.box(p + Vector3(-0.02, 0.026, 0.0), Vector3(0.03, 0.012, 0.004), Color("c4474a"))
		on.box(Vector3(0, 0.352, 0.53), Vector3(0.5, 0.03, 0.01), Figures.GILT.lightened(0.3))
		on.done()
	for z: float in [-0.95, 0.0, 0.95]:
		chair.call(30.8, z, 1.24 if z == 0.0 else 1.0)
	chair.call(SIDE_CHAIR.end.x, SIDE_CHAIR.get_center().y, 1.0)
	# The side table under white linen: a picture in a gilt frame, cruets, a bell.
	var at := SIDE_TABLE.get_center()
	kit.block(SIDE_TABLE.position.x, SIDE_TABLE.end.x, 0.0, 0.8, SIDE_TABLE.position.y, SIDE_TABLE.end.y, marble)
	kit.block(SIDE_TABLE.position.x - 0.02, SIDE_TABLE.end.x + 0.02, 0.78, 0.82, SIDE_TABLE.position.y - 0.02, SIDE_TABLE.end.y + 0.02, w.material("plain", Color("e6e0d2")))
	var side := Figures.new(Kit.new(w, -PI / 2.0, kit.frame * Vector3(SIDE_TABLE.position.x, 0.0, at.y)))
	var broad := SIDE_TABLE.size.y
	for k in 13: # the linen's folds, lace along its foot
		var x := (k - 6) / 13.0 * broad
		side.box(Vector3(x, 0.4, 0.004), Vector3(0.016, 0.74, 0.008), Color("d9d3c6") if k % 2 else Color("fffdf6"))
		side.box(Vector3(x, 0.05, 0.008), Vector3(0.05, 0.04, 0.008), Color("fffdf6") if k % 2 else Color("cfc8b8"))
	var stand_at := Vector3(0.0, 0.82, -SIDE_TABLE.size.x * 0.5)
	side.box(stand_at + Vector3(0.12, 0.19, 0.0), Vector3(0.3, 0.38, 0.03), Figures.GILT)
	side.box(stand_at + Vector3(0.12, 0.19, 0.012), Vector3(0.23, 0.31, 0.02), Color("3f5f8c"))
	side.box(stand_at + Vector3(0.12, 0.16, 0.024), Vector3(0.12, 0.2, 0.006), Color("b5392e"))
	side.ball(stand_at + Vector3(0.12, 0.285, 0.026), Vector3(0.034, 0.04, 0.008), Figures.one(Figures.SKIN), 8, 5)
	for k in 2:
		side.limb(stand_at + Vector3(-0.16 - k * 0.12, 0.0, 0.05), stand_at + Vector3(-0.16 - k * 0.12, 0.11, 0.05), 0.034, 0.02, [Color("7f1f2a"), Color("dfe9ea")][k])
		side.ball(stand_at + Vector3(-0.16 - k * 0.12, 0.13, 0.05), Vector3.ONE * 0.018, Figures.one(Figures.GILT), 6, 4)
	side.done()
	# The sanctuary lamp on its bracket: a gold cup on three chains with a red glass, drops hanging under it.
	var hang := Vector3(3.32, 3.02, 0.36)
	for run: Array in [[Vector3(3.32, 3.5, 0.13), Vector3(3.32, 3.78, 0.24)], [Vector3(3.32, 3.78, 0.24), Vector3(3.32, 3.8, 0.36)]]:
		carved.limb(run[0], run[1], 0.018, 0.016, Figures.GILT)
	carved.ball(Vector3(3.32, 3.8, 0.37), Vector3.ONE * 0.03, Figures.one(Figures.GILT.lightened(0.2)), 8, 5)
	for k in 3:
		var way := Vector3(cos(TAU * k / 3.0 + 0.5), 0, sin(TAU * k / 3.0 + 0.5)) * 0.12
		for q in 9: # the chains' links
			carved.box((hang + way).lerp(Vector3(3.32, 3.76, 0.36), q / 9.0) + Vector3(0, 0.03, 0), Vector3(0.014, 0.045, 0.014), Figures.GILT if q % 2 else Figures.OLD_GILT)
	face.cylinder(0.04, 0.16, hang - Vector3(0, 0.08, 0), gold, 12, 0.13)
	face.cylinder(0.14, 0.03, hang + Vector3(0, 0.005, 0), gold, 12)
	face.cylinder(0.06, 0.15, hang + Vector3(0, 0.09, 0), w.glow(Color("d8322a"), 1.3, 2.4), 10, 0.07)
	for k in 5:
		carved.box(hang + Vector3((k - 2) * 0.05, -0.19 - 0.03 * (2 - absi(k - 2)), 0.05), Vector3(0.016, 0.06, 0.016), Color("f6e7bf") if k % 2 else Figures.GILT)
	carved.ball(hang - Vector3(0, 0.28, 0), Vector3(0.025, 0.04, 0.025), Figures.one(Figures.GILT.lightened(0.2)), 8, 5)
	# The Easter candle in its tall gold stand.
	var stand := Vector3(-2.62, STAGE_TOP - 0.48, 0.42)
	face.cylinder(0.17, 0.05, stand + Vector3(0, 0.03, 0), gold, 14)
	face.cylinder(0.035, 1.1, stand + Vector3(0, 0.58, 0), gold, 10)
	for y: float in [0.25, 0.6, 0.95]:
		carved.ball(stand + Vector3(0, y, 0), Vector3(0.06, 0.035, 0.06), Figures.one(Figures.GILT.lightened(0.25)), 8, 5)
	face.cylinder(0.05, 0.1, stand + Vector3(0, 1.17, 0), gold, 12, 0.11)
	face.cylinder(0.04, 0.95, stand + Vector3(0, 1.68, 0), w.material("plain", Color("f6f0dd")), 10)
	carved.box(stand + Vector3(0, 1.75, 0.041), Vector3(0.016, 0.24, 0.008), Color("b5392e"))
	carved.box(stand + Vector3(0, 1.79, 0.041), Vector3(0.062, 0.016, 0.02), Color("b5392e"))
	face.cylinder(0.016, 0.07, stand + Vector3(0, 2.19, 0), w.glow(Color("ffd37a"), 1.6, 2.6), 6, 0.002)
	# Candles on a gilt stand of two tiers by the south panel, and the fan by the north one.
	var tree := Vector3(2.62, STAGE_TOP - 0.48, 0.4)
	face.cylinder(0.16, 0.05, tree + Vector3(0, 0.03, 0), gold, 14)
	carved.limb(tree, tree + Vector3(0, 1.5, 0), 0.024, 0.018, Figures.GILT)
	var fire: Material = w.glow(Color("ffd37a"), 1.6, 2.6)
	for q: Array in [[0.0, 1.5], [-0.14, 1.42], [0.14, 1.42], [-0.28, 1.32], [0.28, 1.32]]:
		var cup := tree + Vector3(q[0], q[1], 0.0)
		carved.limb(tree + Vector3(0, float(q[1]) - 0.2, 0), cup, 0.012, 0.012, Figures.GILT)
		carved.box(cup + Vector3(0, 0.01, 0), Vector3(0.07, 0.02, 0.07), Figures.GILT.lightened(0.2))
		carved.limb(cup, cup + Vector3(0, 0.17, 0), 0.016, 0.015, Color("f7f1de"), Color("f7f1de"))
		face.cylinder(0.012, 0.05, cup + Vector3(0, 0.2, 0), fire, 6, 0.002)
	_fan(Vector3(-3.0, 0.0, 0.5))

## A standing fan: a round foot, its pole, the blades behind their wire guard.
func _fan(foot: Vector3) -> void:
	var grey := Color("3f454a")
	carved.limb(foot, foot + Vector3(0, 0.05, 0), 0.2, 0.16, grey, grey, 14)
	carved.limb(foot + Vector3(0, 0.05, 0), foot + Vector3(0, 1.15, 0), 0.02, 0.016, Color("c9cdcf"))
	var hub := foot + Vector3(0, 1.32, 0.06)
	carved.box(hub - Vector3(0, 0, 0.1), Vector3(0.12, 0.14, 0.14), grey)
	for k in 4:
		var a := TAU * k / 4.0 + 0.4
		var way := Vector3(cos(a), sin(a), 0.0)
		var across := Vector3(-sin(a), cos(a), 0.0) * 0.07
		carved.quad(hub + way * 0.04 - across * 0.4, hub + way * 0.04 + across * 0.6, hub + way * 0.2 + across * 1.2, hub + way * 0.19 - across * 0.6, Vector3.BACK, Color("9fb2bd"))
	for ring: float in [0.08, 0.16, 0.235]:
		for k in 16:
			var a := Vector2.from_angle(TAU * k / 16.0) * ring
			var b := Vector2.from_angle(TAU * (k + 1) / 16.0) * ring
			var thin := 0.93 if ring < 0.2 else 0.9
			carved.quad(hub + _on(a, 0.06), hub + _on(b, 0.06), hub + _on(b * thin, 0.06), hub + _on(a * thin, 0.06), Vector3.BACK, Color("dfe3e4") if ring > 0.2 else Color("aab0b3"))
	carved.ball(hub + Vector3(0, 0, 0.07), Vector3(0.035, 0.035, 0.015), Figures.one(Color("e8ebec")), 8, 4)
