extends RefCounted
## The campus kit: the parts the polished campus is built from, so every area looks like one place.
## They were worked out from the photos at the Epiphany of Angels and are the standard for all further
## work (docs/godot-art-style.md, "The campus standard"): use them instead of making another pillar,
## fence, lamp, hedge, palm or fountain, and put a new part here when a second area could use it.
## Materials, ground wear and the trees are in world.gd (material, worn, _spreading_tree, _bush,
## _strap_bed, _litter).
##
## A kit can stand in a turned frame: Kit.new(w) works in world metres; Kit.new(w, turn, origin) takes
## everything in a frame turned by `turn` round the vertical at `origin` (the side gate's, square to the
## avenue's fence).

## Clipped hedges and small trees, darkest first: green, red at the tips, yellow-green, white on top.
const RED_TIPS: Array[Color] = [Color("2b4220"), Color("47622c"), Color("6f8038"), Color("b0623a"), Color("d88a5c")]
const LIME: Array[Color] = [Color("55651f"), Color("7f8d26"), Color("a9b02e"), Color("cbca3e"), Color("e6e468")]
const WHITE_TOPS: Array[Color] = [Color("3f5a30"), Color("6b8550"), Color("a3b486"), Color("dbe0cb"), Color("f6f5ec")]
const HEDGE_GREENS: Array[Color] = [Color("1f3a1f"), Color("2f542a"), Color("457536"), Color("629444"), Color("88b558")]
const COVER_GREENS: Array[Color] = [Color("27431d"), Color("3a6227"), Color("527f31"), Color("739c3d"), Color("9ab84f")]
const PALM_GREENS: Array[Color] = [Color("1d3420"), Color("2b4d2a"), Color("40693a"), Color("5f8a48"), Color("8fae5e")]
## Areca palms' yellow-greens; ti plants' reds; bougainvillea's bracts and its thin leaves.
const ARECA_GREENS: Array[Color] = [Color("3c5a22"), Color("587c2b"), Color("7a9d35"), Color("a2bd48"), Color("cbd76c")]
## Foxtail palms gone yellow in the sun (the walk south of the chapel).
const FOX_GREENS: Array[Color] = [Color("4a5a24"), Color("6c7d2c"), Color("93a03a"), Color("bdbd52"), Color("dcd47c")]
const TI_REDS: Array[Color] = [Color("2f1420"), Color("4c1c2b"), Color("6f2638"), Color("94364c"), Color("b9606c")]
const PINKS: Array[Color] = [Color("7a1f4c"), Color("a82a6a"), Color("cf3f88"), Color("e465a4"), Color("f3a0c6")]
const CONIFERS: Array[Color] = [Color("16281c"), Color("213a26"), Color("305031"), Color("45693d"), Color("668a4e")]
const LADY_GREENS: Array[Color] = [Color("16281b"), Color("213d25"), Color("30562f"), Color("47733b"), Color("6c944c")]
const VINE_GREENS: Array[Color] = [Color("3b5526"), Color("56752f"), Color("78963b"), Color("9cb54e"), Color("c0cf74")]
const IVY_GREENS: Array[Color] = [Color("1c3820"), Color("2c562c"), Color("447637"), Color("659645"), Color("97bb5c")]
## Laid cobbles: mostly pale, a few greyer ones.
const COBBLES: Array[Color] = [Color("efeae0"), Color("e5dfd3"), Color("dad3c6"), Color("ece2d2"), Color("cfc8bb"), Color("b9b4ab")]
const IRON := Color("1f2022")

## The areas built before the standard, in their old look until they are redone. The game's checks hold
## every other file in areas/ to it (`off_standard`): take an area off this list when it is redone, never
## add one.
const BEFORE_STANDARD: Array[String] = ["aero", "beside_aps", "court", "formation",
	"hallway", "mgn", "pgn", "plots", "sh", "sjh"]
## world.gd's plants from before it, and what to use now.
const OLD_PARTS := {"_tree": "_spreading_tree or royal_palms", "_shrub": "_bush, hedges or clipped_tree", "_palm": "royal_palms or young_palms", "_cards": "tufts or ground_cover"}

const WATER_SHADER := preload("res://shaders/water.gdshader")
const STREAM_SHADER := preload("res://shaders/stream.gdshader")
const SPRAY_SHADER := preload("res://shaders/spray.gdshader")
const FLAG_SHADER := preload("res://shaders/flag.gdshader")
const STAIN_SHADER := preload("res://shaders/stains.gdshader")

var w: RefCounted
var frame: Transform3D
var turn: float

## What breaks the campus standard, one line each (none: all is well): an area that does not build from
## this kit or still plants the old plants, and a name in BEFORE_STANDARD that no longer belongs there.
static func off_standard(folder := "res://areas") -> Array[String]:
	var wrong: Array[String] = []
	var names := []
	for file in DirAccess.get_files_at(folder):
		if file.get_extension() != "gd":
			continue
		var area := file.get_basename()
		names.append(area)
		var code := FileAccess.get_file_as_string(folder.path_join(file))
		var faults: Array[String] = []
		if not code.contains("res://campus_kit.gd"):
			faults.append("%s: build it from campus_kit.gd" % area)
		for part: String in OLD_PARTS:
			if code.contains("." + part + "("):
				faults.append("%s: %s() is the old look, use %s" % [area, part, OLD_PARTS[part]])
		if not area in BEFORE_STANDARD:
			wrong.append_array(faults)
		elif faults.is_empty():
			wrong.append("%s: it meets the standard, take it off BEFORE_STANDARD" % area)
	for area in BEFORE_STANDARD:
		if not area in names:
			wrong.append("%s: no such area, take it off BEFORE_STANDARD" % area)
	return wrong

func _init(world_builder: RefCounted, turned_by := 0.0, origin := Vector3.ZERO) -> void:
	w = world_builder
	turn = turned_by
	frame = Transform3D(Basis(Vector3.UP, turned_by), origin)

## Builds with everything `make` adds under one named node: a fade group, or a part the checks look for.
func grouped(node_name: String, make: Callable) -> Node3D:
	w._flush()
	var saved: Node3D = w.root
	var group := Node3D.new()
	group.name = node_name
	saved.add_child(group)
	w.root = group
	make.call()
	w._flush()
	w.root = saved
	return group

# --- Plain shapes in the frame ----------------------------------------------------------------

## A box of `size` round `at`, turned about the vertical and tilted.
func piece(size: Vector3, at: Vector3, made: Material, spin := 0.0, tilt := 0.0) -> void:
	w.box(size, frame * at, made, turn + spin, tilt)

## A box from x0..x1, y0..y1, z0..z1.
func block(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, made: Material) -> void:
	piece(Vector3(absf(x1 - x0), absf(y1 - y0), absf(z1 - z0)), Vector3((x0 + x1) / 2.0, (y0 + y1) / 2.0, (z0 + z1) / 2.0), made)

func mesh(shape: Mesh, at: Vector3, made: Material, basis := Basis.IDENTITY) -> MeshInstance3D:
	var instance: MeshInstance3D = w._mesh(shape, Vector3.ZERO, made)
	instance.transform = frame * Transform3D(basis, at)
	return instance

func cylinder(radius: float, height: float, at: Vector3, made: Material, segments := 16, top := -1.0, basis := Basis.IDENTITY) -> MeshInstance3D:
	var shape := CylinderMesh.new()
	shape.top_radius = radius if top < 0.0 else top
	shape.bottom_radius = radius
	shape.height = height
	shape.radial_segments = segments
	shape.rings = 1
	return mesh(shape, at, made, basis)

func rod(from: Vector3, to: Vector3, radius: float, color: Color) -> void:
	w.rod(frame * from, frame * to, radius, color)

## A square block tapering from half width `low` to `high`: a moulding's slope, a post's weight.
func taper(at: Vector2, y0: float, y1: float, low: float, high: float, made: Material) -> void:
	cylinder(low * sqrt(2.0), y1 - y0, Vector3(at.x, (y0 + y1) / 2.0, at.y), made, 4, high * sqrt(2.0), Basis(Vector3.UP, PI / 4.0))

## A solid of one outline (x along, y up) `width` thick across z at `at`, turned by `spin`: a stair's
## cheek, a sloped coping.
func prism(outline: PackedVector2Array, width: float, at: Vector3, made: Material, spin := 0.0) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var put := func(a: Vector3, b: Vector3, c: Vector3, normal: Vector3) -> void:
		tool.set_normal(normal)
		for p in ([a, b, c] if (b - a).cross(c - a).dot(normal) < 0.0 else [a, c, b]):
			tool.add_vertex(p)
	var half := Vector3(0, 0, width / 2.0)
	var flat := Geometry2D.triangulate_polygon(outline)
	for i in range(0, flat.size(), 3):
		var tri := []
		for k in 3:
			var p := outline[flat[i + k]]
			tri.append(Vector3(p.x, p.y, 0))
		put.call(tri[0] + half, tri[1] + half, tri[2] + half, Vector3.BACK)
		put.call(tri[0] - half, tri[1] - half, tri[2] - half, Vector3.FORWARD)
	var turning := 1.0 if Geometry2D.is_polygon_clockwise(outline) else -1.0
	for i in outline.size():
		var a := Vector3(outline[i].x, outline[i].y, 0)
		var next := outline[(i + 1) % outline.size()]
		var b := Vector3(next.x, next.y, 0)
		var out := Vector3(-(b.y - a.y), b.x - a.x, 0).normalized() * turning
		put.call(a - half, b - half, b + half, out)
		put.call(a - half, b + half, a + half, out)
	mesh(w.commit(tool), at, made, Basis(Vector3.UP, spin))

## A turned shape: rings of (height, radius) from the foot up, `flutes` shallow grooves round it where
## the ring says so (its third value, 0..1).
func turned(at: Vector3, rings: Array[Vector3], made: Material, flutes := 0, sides := 24) -> MeshInstance3D:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var point := func(ring: Vector3, k: int) -> Vector3:
		var a := TAU * k / sides
		var r := ring.y * (1.0 - 0.09 * ring.z * (0.5 + 0.5 * cos(a * flutes)))
		return Vector3(cos(a) * r, ring.x, sin(a) * r)
	for i in rings.size() - 1:
		for k in sides:
			var a: Vector3 = point.call(rings[i], k)
			var b: Vector3 = point.call(rings[i], k + 1)
			var c: Vector3 = point.call(rings[i + 1], k + 1)
			var d: Vector3 = point.call(rings[i + 1], k)
			var normal := (d - a).cross(b - a)
			if normal.length_squared() < 1e-12:
				normal = (c - a).cross(b - a)
			tool.set_normal(normal.normalized())
			for p in [a, b, c, a, c, d]:
				tool.add_vertex(p)
	return mesh(w.commit(tool), at, made)

## A modelled shape: oval rings from the foot up, each [height, half its width, half its depth, how far forward]:
## a bust, a statue's robe. It faces z, turned by `spin`.
func form(at: Vector3, rings: Array, made: Material, spin := 0.0, sides := 14) -> MeshInstance3D:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var point := func(ring: Array, k: int) -> Vector3:
		var a := TAU * k / sides
		return Vector3(cos(a) * ring[1], ring[0], sin(a) * ring[2] + ring[3])
	for i in rings.size() - 1:
		for k in sides:
			var a: Vector3 = point.call(rings[i], k)
			var b: Vector3 = point.call(rings[i], k + 1)
			var c: Vector3 = point.call(rings[i + 1], k + 1)
			var d: Vector3 = point.call(rings[i + 1], k)
			var normal := (d - a).cross(b - a)
			if normal.length_squared() < 1e-12:
				normal = (c - a).cross(b - a)
			tool.set_normal(normal.normalized())
			for p in [a, b, c, a, c, d]:
				tool.add_vertex(p)
	return mesh(w.commit(tool), at, made, Basis(Vector3.UP, spin))

# --- Bent shapes ------------------------------------------------------------------------------

## A smooth line through every one of `points` (x, z), `parts` pieces between two of them: a kerb round a
## bend, a curved wall. `before` and `after` are where it would come from and go on to.
static func smooth(points: PackedVector2Array, parts := 5, before := Vector2.INF, after := Vector2.INF) -> PackedVector2Array:
	var line := PackedVector2Array()
	var last := points.size() - 1
	for i in last:
		var a := points[i - 1] if i > 0 else (points[0] if before == Vector2.INF else before)
		var d := points[i + 2] if i + 2 <= last else (points[last] if after == Vector2.INF else after)
		for k in parts:
			line.append(points[i].cubic_interpolate(points[i + 1], a, d, float(k) / parts))
	line.append(points[last])
	return line

## The line moved sideways by `by` metres, to the left of its way when looking down on it (x right, z down):
## the other edge of a walk.
static func aside(line: PackedVector2Array, by: float) -> PackedVector2Array:
	var other := PackedVector2Array()
	for i in line.size():
		var way := (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
		other.append(line[i] + Vector2(way.y, -way.x) * by)
	return other

## The outline of a pointed arch (x along, y up) from its left foot over the tip to its right foot: `half` wide
## either side of `middle`, `rise` high over y `foot`.
static func gothic(half: float, rise: float, foot: float, middle := 0.0, steps := 12) -> PackedVector2Array:
	var radius := (half * half + rise * rise) / (2.0 * half)
	var sweep_by := asin(rise / radius) if rise >= half else PI - asin(rise / radius)
	var line := PackedVector2Array()
	for k in steps * 2 + 1:
		var t := sweep_by * (1.0 - absf(float(k) / steps - 1.0))
		var in_from := radius - radius * cos(t)
		line.append(Vector2(middle + (in_from - half if k <= steps else half - in_from), foot + radius * sin(t)))
	return line

## A bent surface: `at` gives its point for (u, v), both 0 to 1, over `nu` by `nv` pieces; smoothly lit, seen
## from the side `out` points to at its middle (from either side with `both`). A roof's shell and its soffit,
## a curved wall, a vault.
func surface(nu: int, nv: int, at: Callable, out: Vector3, made: Material, both := false) -> MeshInstance3D:
	var row := nv + 1
	var points := PackedVector3Array()
	for i in nu + 1:
		for j in row:
			points.append(at.call(float(i) / nu, float(j) / nv))
	var normals := PackedVector3Array()
	for i in nu + 1:
		for j in row:
			var along := points[mini(i + 1, nu) * row + j] - points[maxi(i - 1, 0) * row + j]
			var across := points[i * row + mini(j + 1, nv)] - points[i * row + maxi(j - 1, 0)]
			normals.append(along.cross(across).normalized())
	for i in points.size(): # (where the surface runs to a point, its neighbour's)
		if normals[i] == Vector3.ZERO:
			normals[i] = normals[i + row] if i + row < normals.size() and normals[i + row] != Vector3.ZERO else normals[maxi(i - row, 0)]
	var faces := normals[(nu / 2) * row + nv / 2].dot(out) >= 0.0
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side: bool in ([faces, not faces] if both else [faces]):
		for i in nu:
			for j in nv:
				var a := i * row + j
				for k: int in ([a, a + row + 1, a + row, a, a + 1, a + row + 1] if side else [a, a + row, a + row + 1, a, a + row + 1, a + 1]):
					tool.set_normal(normals[k] if side else -normals[k])
					tool.add_vertex(points[k])
	return mesh(w.commit(tool), Vector3.ZERO, made)

## A bar `wide` and `thick` along a line of points in space, hanging under it: a kerb or a coping round a bend, a
## vault's rib, a bent rail. `closed` joins its ends.
func sweep(line: PackedVector3Array, wide: float, thick: float, made: Material, closed := false) -> MeshInstance3D:
	var last := line.size() - 1
	var rings := []
	var across := Vector3.RIGHT
	for i in line.size():
		var before := line[last - 1] if closed and i == 0 else line[maxi(i - 1, 0)]
		var after := line[1] if closed and i == last else line[mini(i + 1, last)]
		var way := (after - before).normalized()
		var side := way.cross(Vector3.UP)
		if side.length() > 0.05:
			across = side.normalized()
		var down := way.cross(across)
		var half := across * wide / 2.0
		rings.append([line[i] - half, line[i] + half, line[i] + half + down * thick, line[i] - half + down * thick])
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in last:
		var a: Array = rings[i]
		var b: Array = rings[i + 1]
		var middle: Vector3 = ((a[0] as Vector3) + a[2] + b[0] + b[2]) / 4.0
		for k in 4:
			var n := (k + 1) % 4
			facet(tool, [a[k], b[k], b[n], a[n]], ((a[k] as Vector3) + b[n]) / 2.0 - middle)
	if not closed:
		for end in [0, last]:
			facet(tool, rings[end], line[end] - line[1 if end == 0 else last - 1])
	return mesh(w.commit(tool), Vector3.ZERO, made)

## A solid standing on an outline on the ground (x, z), from y0 to y1, its top in `made` and its sides in `sides`
## (the same when not given): a raised floor, a step, a low wall.
func slab(outline: PackedVector2Array, y0: float, y1: float, made: Material, sides: Material = null) -> void:
	var top := SurfaceTool.new()
	top.begin(Mesh.PRIMITIVE_TRIANGLES)
	top.set_normal(Vector3.UP)
	var flat := Geometry2D.triangulate_polygon(outline)
	for i in range(0, flat.size(), 3):
		var a := outline[flat[i]]
		var b := outline[flat[i + 1]]
		var c := outline[flat[i + 2]]
		for p: Vector2 in ([a, b, c] if (b - a).cross(c - a) > 0.0 else [a, c, b]):
			top.add_vertex(Vector3(p.x, y1, p.y))
	mesh(w.commit(top), Vector3.ZERO, made)
	var wall := SurfaceTool.new()
	wall.begin(Mesh.PRIMITIVE_TRIANGLES)
	var turning := -1.0 if Geometry2D.is_polygon_clockwise(outline) else 1.0
	for i in outline.size():
		var a := outline[i]
		var b := outline[(i + 1) % outline.size()]
		if a.distance_squared_to(b) < 1e-8:
			continue
		facet(wall, [Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y)], Vector3(b.y - a.y, 0, a.x - b.x) * turning)
	mesh(w.commit(wall), Vector3.ZERO, made if sides == null else sides)

## Glass one sees through, for panes with a room behind them: `strength` is how much of itself it shows. Put it on
## thin blocks and let it cast no shadow (panes()).
func clear_glass(tint := Color("c9dcdc"), strength := 0.16) -> StandardMaterial3D:
	var key := "clear:%s:%s" % [tint.to_html(), strength]
	if not w._materials.has(key):
		var made: StandardMaterial3D = w.material("plain", Color(tint, strength)).duplicate()
		made.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		w._materials[key] = made
	return w._materials[key]

## Panes of see-through glass, each [corner, corner, corner, corner] of a flat pane, in one mesh that casts no
## shadow and shows from both sides, with a few slanting glints of the sky on them.
func panes(corners: Array, glass: Material, glint: Material = null, seed_value := 1) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var shine := SurfaceTool.new()
	shine.begin(Mesh.PRIMITIVE_TRIANGLES)
	var shone := false
	for pane: Array in corners:
		var a: Vector3 = pane[0]
		var along: Vector3 = pane[1] - a
		var up: Vector3 = pane[3] - a
		var out := along.cross(up).normalized()
		for side: Vector3 in [out, -out]:
			facet(tool, pane, side)
		if glint == null:
			continue
		var wide := along.length()
		var tall := up.length()
		for k in 2:
			var x := random.randf_range(0.1, 0.72) * wide
			var band := (0.07 if k else 0.2) * random.randf_range(0.8, 1.25)
			var y0 := random.randf_range(0.08, 0.3) * tall
			var y1 := random.randf_range(0.7, 0.95) * tall
			var lean := (y1 - y0) * 0.3
			if x + band + lean > wide - 0.05:
				continue
			var at := func(px: float, py: float) -> Vector3: return a + along * (px / wide) + up * (py / tall)
			shone = true
			for side: Vector3 in [out, -out]:
				var lift := side * 0.012
				facet(shine, [at.call(x, y0) + lift, at.call(x + band, y0) + lift, at.call(x + band + lean, y1) + lift, at.call(x + lean, y1) + lift], side)
	mesh(w.commit(tool), Vector3.ZERO, glass).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if glint != null and shone:
		mesh(w.commit(shine), Vector3.ZERO, glint).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

# --- Ground -----------------------------------------------------------------------------------

## A flat strip along a line on the ground (x, z), `width` wide, at y.
func strip(line: PackedVector2Array, width: float, y: float, made: Material) -> void:
	var triangles := PackedVector2Array()
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	for i in line.size():
		var way := (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
		if i > 0 and i < line.size() - 1 or line[0].distance_to(line[line.size() - 1]) > 0.01:
			pass
		else: # a closed line meets itself
			way = (line[1] - line[line.size() - 2]).normalized()
		var across := Vector2(-way.y, way.x) * width / 2.0
		left.append(line[i] - across)
		right.append(line[i] + across)
	for i in line.size() - 1:
		triangles.append_array([left[i], right[i], right[i + 1], left[i], right[i + 1], left[i + 1]])
	ground(triangles, y, made)

## A flat ground surface from triangles in the frame (x, z).
func ground(triangles: PackedVector2Array, y: float, made: Material) -> void:
	var placed := PackedVector2Array()
	for p in triangles:
		var at := frame * Vector3(p.x, 0.0, p.y)
		placed.append(Vector2(at.x, at.z))
	w._ground(placed, y, made)

## A flat piece of ground inside an outline (x, z), at y.
func flat(outline: PackedVector2Array, y: float, made: Material) -> void:
	var triangles := PackedVector2Array()
	for k in Geometry2D.triangulate_polygon(outline):
		triangles.append(outline[k])
	ground(triangles, y, made)

## A flat ring on the ground round `middle` from r0 to r1 at y (angles as atan2(z, x)).
func ground_ring(middle: Vector2, r0: float, r1: float, y: float, made: Material, from := 0.0, to := TAU) -> void:
	var triangles := PackedVector2Array()
	var steps := maxi(4, ceili(absf(to - from) * maxf(r1, 1.0) * 2.2))
	for i in steps:
		var a := Vector2.from_angle(lerpf(from, to, float(i) / steps))
		var b := Vector2.from_angle(lerpf(from, to, float(i + 1) / steps))
		triangles.append_array([middle + a * r0, middle + a * r1, middle + b * r1, middle + a * r0, middle + b * r1, middle + b * r0])
	ground(triangles, y, made)

## A pool's rim of cut stone: `count` wedge slabs in a ring from r0 to r1, `thick`, their tops at
## `middle`.y, open joints `gap` wide between them.
func rim_slabs(middle: Vector3, r0: float, r1: float, count: int, gap: float, thick: float, made: Material) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var quad := func(a: Vector3, b: Vector3, c: Vector3, d: Vector3, normal: Vector3) -> void:
		tool.set_normal(normal)
		var order := [a, b, c, a, c, d] if (b - a).cross(c - a).dot(normal) < 0.0 else [a, c, b, a, d, c]
		for p in order:
			tool.add_vertex(p)
	var parts := 3
	for i in count:
		var line := [] # [inner, outer] along the slab
		for k in parts + 1:
			var a := TAU * (i + float(k) / parts) / count
			var pair := []
			for r in [r0, r1]:
				var inset: float = (gap / 2.0 / r) * (1.0 - 2.0 * float(k) / parts)
				pair.append(Vector3(cos(a + inset), 0, sin(a + inset)) * r)
			line.append(pair)
		var down := Vector3(0, -thick, 0)
		for k in parts:
			var p: Array = line[k]
			var q: Array = line[k + 1]
			quad.call(p[0], p[1], q[1], q[0], Vector3.UP)
			quad.call(p[1], q[1], q[1] + down, p[1] + down, ((p[1] as Vector3) + q[1]).normalized())
			quad.call(p[0], q[0], q[0] + down, p[0] + down, -((p[0] as Vector3) + q[0]).normalized())
		for end in [0, parts]:
			var e: Array = line[end]
			var out: Vector3 = (e[1] as Vector3).cross(Vector3.UP).normalized() * (1.0 if end == 0 else -1.0)
			if out.dot((line[parts - end][1] as Vector3) - e[1]) > 0.0:
				out = -out
			quad.call(e[0], e[1], e[1] + down, e[0] + down, out)
	mesh(w.commit(tool), middle, made)
	var dark: Material = w.material("plain", Color("3c4344"))
	for i in count:
		var a := TAU * i / count
		piece(Vector3(r1 - r0 + 0.004, thick, gap * 0.8), middle + Vector3(cos(a) * (r0 + r1) / 2.0, -thick / 2.0 + 0.003, sin(a) * (r0 + r1) / 2.0), dark, -a)

## An arc's points round `middle`, angles as atan2(z, x).
static func arc(middle: Vector2, radius: float, from := 0.0, to := TAU) -> PackedVector2Array:
	var steps := maxi(8, ceili(absf(to - from) * maxf(radius, 1.0) * 2.2))
	var line := PackedVector2Array()
	for i in steps + 1:
		var a := lerpf(from, to, float(i) / steps)
		line.append(middle + Vector2(cos(a), sin(a)) * radius)
	return line

## Rows of laid cobbles following lines on the ground, each [line, rows]: rough pale setts about 18 cm
## across, every one its own size, turn and tone, on a bed of pale mortar. One draw for all of them.
func cobbles(lines: Array, y: float, seed_value: int, size := 0.18) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var placed: Array[Transform3D] = []
	var bed: Material = w.worn("washed", Color("e9e2d6"))
	var level := y
	for entry in lines:
		var line: PackedVector2Array = entry[0]
		var rows: int = entry[1]
		strip(line, rows * size + 0.03, level + 0.004, bed)
		for row in rows:
			var off := (row - (rows - 1) / 2.0) * size
			var next := size * (0.5 if row % 2 == 0 else 0.95)
			var gone := 0.0
			for i in line.size() - 1:
				var length := line[i].distance_to(line[i + 1])
				var way := (line[i + 1] - line[i]) / maxf(length, 0.0001)
				while next < gone + length:
					var at := line[i] + way * (next - gone) + Vector2(-way.y, way.x) * (off + random.randf_range(-0.008, 0.008))
					var long := size * random.randf_range(0.82, 1.06)
					var basis := Basis(Vector3.UP, atan2(-way.y, way.x) + random.randf_range(-0.07, 0.07)).scaled_local(Vector3(long - 0.022, random.randf_range(0.022, 0.034), size - 0.022))
					placed.append(frame * Transform3D(basis, Vector3(at.x, level, at.y)))
					next += long
				gone += length
		level += 0.0012 # (where two lines cross, the later one lies on top)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	# A sett: its top a little smaller than its foot, no underside.
	var top := [Vector3(-0.42, 1, -0.42), Vector3(0.42, 1, -0.42), Vector3(0.42, 1, 0.42), Vector3(-0.42, 1, 0.42)]
	var foot := [Vector3(-0.5, 0, -0.5), Vector3(0.5, 0, -0.5), Vector3(0.5, 0, 0.5), Vector3(-0.5, 0, 0.5)]
	tool.set_normal(Vector3.UP)
	for k in [0, 1, 2, 0, 2, 3]:
		tool.add_vertex(top[k])
	for i in 4:
		var j := (i + 1) % 4
		var out: Vector3 = (foot[i] + foot[j]) * Vector3(1, 0, 1)
		tool.set_normal((out.normalized() + Vector3.UP * 0.4).normalized())
		for p in [foot[i], foot[j], top[j], foot[i], top[j], top[i]]:
			tool.add_vertex(p)
	var made: StandardMaterial3D = w.worn("plain", Color("fffdf8")).duplicate()
	made.vertex_color_use_as_albedo = true
	made.vertex_color_is_srgb = true
	made.cull_mode = BaseMaterial3D.CULL_DISABLED
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = w.commit(tool)
	multi.instance_count = placed.size()
	for i in placed.size():
		multi.set_instance_transform(i, placed[i])
		var tone: Color = COBBLES[mini(random.randi_range(0, 6), 4)] if random.randf() > 0.06 else COBBLES[5]
		multi.set_instance_color(i, tone.darkened(random.randf_range(0.0, 0.07)))
	var laid := MultiMeshInstance3D.new()
	laid.multimesh = multi
	laid.material_override = made
	laid.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.root.add_child(laid)

## A hairline crack over paving at y from `at` heading `way` (radians from x towards z), turning a little
## at each of its steps, kept inside `bounds`.
func crack(at: Vector2, way: float, steps: int, seed_value: int, y: float, bounds: Rect2) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var dark: Material = w.material("plain", Color("5a564f"))
	for k in steps:
		way += random.randf_range(-0.7, 0.7)
		var length := random.randf_range(0.22, 0.5)
		var to := at + Vector2(cos(way), sin(way)) * length
		if to.x < bounds.position.x or to.x > bounds.end.x or to.y < bounds.position.y or to.y > bounds.end.y:
			return
		piece(Vector3(length + 0.02, 0.004, 0.022 if k % 3 else 0.034), Vector3((at.x + to.x) / 2.0, y + 0.003, (at.y + to.y) / 2.0), dark, -way)
		at = to

## A long crack wandering about the line from a to b (x, z), as down the middle of a poured lane, a few
## short ones running off it: one mesh.
func long_crack(a: Vector2, b: Vector2, wander: float, seed_value: int, y: float) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var dark: Material = w.material("plain", Color("5a564f"))
	var steps := maxi(3, roundi(a.distance_to(b) / 0.42))
	var across := (b - a).normalized().orthogonal()
	var line := PackedVector2Array()
	var off := 0.0
	for k in steps + 1:
		off = clampf(off * 0.94 + random.randf_range(-0.13, 0.13), -wander, wander)
		line.append(a.lerp(b, float(k) / steps) + across * off)
	strip(line, 0.026, y + 0.004, dark)
	for k in range(4, steps - 4, 9):
		var side := 1.0 if random.randf() < 0.5 else -1.0
		var run := PackedVector2Array([line[k]])
		for j in random.randi_range(2, 5):
			run.append(run[j] + across * side * random.randf_range(0.12, 0.3) + (b - a).normalized() * random.randf_range(-0.05, 0.28))
		strip(run, 0.02, y + 0.004, dark)

## A cast concrete kerb from a to b (x, z), 2 x `half` wide, y `foot` to `top`, its edge on the road's side
## taken off; the road is on the left going from a to b, or on the right. `grown` stands it proud of
## another one: paint on its ends.
func kerb(a: Vector2, b: Vector2, foot: float, top: float, half: float, road_on_left: bool, made: Material, grown := 0.0) -> void:
	var s := 1.0 if road_on_left else -1.0
	var h := half + grown
	var y1 := top + grown
	var outline := PackedVector2Array([Vector2(-h * s, foot), Vector2(h * s, foot), Vector2(h * s, y1 - 0.045), Vector2((h - 0.035) * s, y1), Vector2(-h * s, y1)])
	prism(outline, a.distance_to(b), Vector3((a.x + b.x) / 2.0, 0.0, (a.y + b.y) / 2.0), made, atan2(b.x - a.x, b.y - a.y))

## A painted arrow lying on the ground, 0.8 m long, pointing along `way` (radians from north to west).
func arrow(at: Vector3, way: float, paint: Material) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_normal(Vector3.UP)
	for p in [Vector3(-0.07, 0, 0.4), Vector3(-0.07, 0, -0.05), Vector3(0.07, 0, -0.05), Vector3(-0.07, 0, 0.4), Vector3(0.07, 0, -0.05), Vector3(0.07, 0, 0.4),
			Vector3(-0.2, 0, -0.05), Vector3(0, 0, -0.4), Vector3(0.2, 0, -0.05)]:
		tool.add_vertex(p)
	mesh(w.commit(tool), at, paint, Basis(Vector3.UP, way))

## Short grass (or low clover) standing out of a lawn at `spots`, one draw.
func tufts(spots: Array[Vector3], seed_value: int, kind := 0, size := Vector2(0.35, 0.62)) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	var card: Vector2 = w.TUFT_CARDS[kind]
	multi.mesh = w._cards(card.x, card.y, 0.0, 2)
	multi.instance_count = spots.size()
	for i in spots.size():
		var grown := random.randf_range(size.x, size.y)
		multi.set_instance_transform(i, frame * Transform3D(Basis(Vector3.UP, random.randf() * PI).scaled(Vector3(grown, grown * random.randf_range(0.7, 1.1), grown)), spots[i]))
	var grass := MultiMeshInstance3D.new()
	grass.multimesh = multi
	grass.material_override = w._grass_material(kind)
	grass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.root.add_child(grass)

const BARE_SHADER := preload("res://shaders/bare_ground.gdshader")

## Ground worn through another in soft ragged patches, each [middle (x, z), size, turn]: earth where many feet and
## little sun come, drifts of drier grass. `kind` and `tint` as for World.material; all of one call lie at one
## height `y` (world), at least 5 mm over what they lie on, in one draw.
func bare_ground(places: Array, y: float, kind := "dirt", tint := Color("ffffff"), strength := 1.0) -> void:
	var made := ShaderMaterial.new()
	made.shader = BARE_SHADER
	made.set_shader_parameter("ground", w._texture(kind))
	made.set_shader_parameter("metres", w.TILE_METRES[kind])
	made.set_shader_parameter("tint", tint)
	made.set_shader_parameter("strength", strength)
	made.set_shader_parameter("clouds", _random_values())
	var sheet := PlaneMesh.new()
	sheet.size = Vector2.ONE
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = sheet
	multi.instance_count = places.size()
	for i in places.size():
		var at: Vector2 = places[i][0]
		var size: Vector2 = places[i][1]
		multi.set_instance_transform(i, Transform3D(Basis(Vector3.UP, places[i][2]) * Basis.from_scale(Vector3(size.x, 1.0, size.y)), Vector3(at.x, y, at.y)))
	var patches := MultiMeshInstance3D.new()
	patches.multimesh = multi
	patches.material_override = made
	patches.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.root.add_child(patches)

static var _values: ImageTexture

static func _random_values() -> ImageTexture:
	if _values == null:
		var random := RandomNumberGenerator.new()
		random.seed = 128
		var bytes := PackedByteArray()
		for i in 128 * 128:
			bytes.append(random.randi_range(0, 255))
		_values = ImageTexture.create_from_image(Image.create_from_data(128, 128, false, Image.FORMAT_R8, bytes))
	return _values

# --- Iron -------------------------------------------------------------------------------------

## A square bar of iron from a to b: at a pixel or two wide it looks like a round one, for a tenth of its
## triangles (a gate and its fences have about two thousand).
func bar(a: Vector3, b: Vector3, half: float, made: Material = null) -> void:
	var way := b - a
	if made == null:
		made = w.material("plain", IRON)
	if Vector2(way.x, way.z).length() < 0.001:
		piece(Vector3(half * 1.8, snappedf(way.length(), 0.02), half * 1.8), (a + b) / 2.0, made)
	else:
		piece(Vector3(half * 1.8, half * 1.8, snappedf(way.length() + half, 0.01)), (a + b) / 2.0, made, atan2(way.x, way.z), -asin(way.normalized().y))

## A steel pipe railing from a to b (their feet, on a slope too): `bars` rails evenly up to `height`, posts
## about `step` apart.
func pipe_rail(a: Vector3, b: Vector3, height: float, bars: int, made: Material, step := 1.45, half := 0.022) -> void:
	var count := maxi(1, roundi(a.distance_to(b) / step))
	for k in count + 1:
		var foot := a.lerp(b, float(k) / count)
		bar(foot, foot + Vector3(0, height, 0), half, made)
	for k in bars:
		var up := Vector3(0, height * (k + 1.0) / bars, 0)
		bar(a + up, b + up, half if k == bars - 1 else half * 0.75, made)

## A grille of upright bars between two rails from a to b (their feet).
func grille(a: Vector3, b: Vector3, height: float, made: Material, step := 0.13) -> void:
	var count := maxi(1, roundi(a.distance_to(b) / step))
	for k in count + 1:
		var foot := a.lerp(b, float(k) / count)
		bar(foot, foot + Vector3(0, height, 0), 0.014, made)
	for y in [0.02, height]:
		bar(a + Vector3(0, y, 0), b + Vector3(0, y, 0), 0.026, made)

## An accordion gate folded or half drawn from a to b (their feet): crossed flats between uprights.
func scissor_gate(a: Vector3, b: Vector3, height: float, made: Material, folds := 5) -> void:
	for k in folds + 1:
		var foot := a.lerp(b, float(k) / folds)
		bar(foot, foot + Vector3(0, height, 0), 0.016, made)
		if k == folds:
			break
		var next := a.lerp(b, float(k + 1) / folds)
		var rows := maxi(2, roundi(height / 0.55))
		for row in rows:
			var y0 := height * row / rows
			var y1 := height * (row + 1) / rows
			bar(foot + Vector3(0, y0, 0), next + Vector3(0, y1, 0), 0.01, made)
			bar(foot + Vector3(0, y1, 0), next + Vector3(0, y0, 0), 0.01, made)

## A fence's iron along a line on the ground from a to b (x, z), from y0 up: rails, bars with spear tips
## and a band of rings under the top, `top` high.
func iron_line(a: Vector2, b: Vector2, y0: float, top: float, step := 0.13) -> void:
	var length := a.distance_to(b)
	var way := atan2(b.x - a.x, b.y - a.y)
	var bars := maxi(2, roundi(length / step))
	for k in bars + 1:
		var at := a.lerp(b, float(k) / bars)
		bar(Vector3(at.x, y0, at.y), Vector3(at.x, top, at.y), 0.012)
		piece(Vector3(0.03, 0.09, 0.05), Vector3(at.x, top + 0.03, at.y), w.material("plain", IRON), way)
	for y in [y0 + 0.15, y0 + 0.9, top - 0.35, top - 0.05]:
		bar(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), 0.02)
	var normal := Vector3(b.y - a.y, 0, a.x - b.x).normalized()
	var d := 0.15
	while d < length - 0.1:
		var at := a.lerp(b, d / length)
		ring(Vector3(at.x, top - 0.6, at.y), normal, 0.07, 0.09, 8)
		d += 0.26

## An iron ring facing along `normal`.
func ring(at: Vector3, normal: Vector3, inner: float, outer: float, rings := 8) -> void:
	var shape := TorusMesh.new()
	shape.inner_radius = inner
	shape.outer_radius = outer
	shape.rings = rings
	shape.ring_segments = 3
	mesh(shape, at, w.material("plain", IRON), Basis(Quaternion(Vector3.UP, normal)))

## Iron whose top follows a curve, along the ground from a to b (x, z): `top` gives the height at 0..1
## along it. Two curved rails with rings between them, spear tips over the upper one, straight rails
## across the bars, closer bars at the foot, a strong frame round it. `band` puts a second row of
## rings between two rails at that height.
func curved_iron(a: Vector2, b: Vector2, y0: float, top: Callable, step := 0.13, band := 0.0) -> void:
	var black: Material = w.material("plain", IRON)
	var length := a.distance_to(b)
	var way := atan2(b.x - a.x, b.y - a.y)
	var normal := Vector3(b.y - a.y, 0, a.x - b.x).normalized()
	var on := func(t: float, y: float) -> Vector3:
		var p := a.lerp(b, t)
		return Vector3(p.x, y, p.y)
	var bars := maxi(2, roundi(length / step))
	for k in bars + 1:
		var t := float(k) / bars
		var high: float = top.call(t)
		bar(on.call(t, y0), on.call(t, high + 0.1), 0.012)
		# The spear: a leaf-shaped point over a collar.
		piece(Vector3(0.03, 0.03, 0.045), on.call(t, high + 0.1), black, way)
		bar(on.call(t, high + 0.12), on.call(t, high + 0.24), 0.014)
		if k < bars:
			bar(on.call(t + 0.5 / bars, y0), on.call(t + 0.5 / bars, y0 + 0.62), 0.01)
	var pieces := maxi(6, roundi(length / 0.16))
	for k in pieces:
		var t0 := float(k) / pieces
		var t1 := float(k + 1) / pieces
		for drop in [0.0, 0.26]:
			bar(on.call(t0, float(top.call(t0)) - drop), on.call(t1, float(top.call(t1)) - drop), 0.026)
	var rings := maxi(2, roundi(length / 0.24))
	for k in rings:
		var t := (k + 0.5) / rings
		for y in ([float(top.call(t)) - 0.13, band] if band > 0.0 else [float(top.call(t)) - 0.13]):
			ring(on.call(t, y), normal, 0.075, 0.1, 10)
	var rails := [Vector2(y0 + 0.05, 0.05), Vector2(y0 + 0.62, 0.03), Vector2(y0 + 1.12, 0.045), Vector2(minf(top.call(0.0), top.call(1.0)) - 0.5, 0.028)]
	if band > 0.0:
		rails = [Vector2(y0 + 0.05, 0.05), Vector2(y0 + 0.62, 0.03), Vector2(band - 0.13, 0.025), Vector2(band + 0.13, 0.025)]
	for rail: Vector2 in rails:
		piece(Vector3(0.044, rail.y * 2.0, length), on.call(0.5, rail.x), black, way)
	for t in [0.0, 1.0]:
		var high: float = float(top.call(t)) + 0.08 - y0
		piece(Vector3(0.08, high, 0.08), on.call(t, y0 - 0.04 + high / 2.0), black, way)

## A plain cream pier of a fence standing on y `foot`: a plinth, the shaft, a capital and a cap.
func pier(at: Vector2, half: float, foot: float, height: float, plinth := 0.37) -> void:
	var stone: Material = w.material("stucco", Color("ece0bf"))
	var trim: Material = w.material("plain", Color("f1e9d2"))
	block(at.x - half - 0.08, at.x + half + 0.08, foot - 0.1, plinth, at.y - half - 0.08, at.y + half + 0.08, trim)
	block(at.x - half, at.x + half, plinth, height - 0.35, at.y - half, at.y + half, stone)
	block(at.x - half - 0.07, at.x + half + 0.07, height - 0.35, height - 0.2, at.y - half - 0.07, at.y + half + 0.07, trim)
	block(at.x - half - 0.12, at.x + half + 0.12, height - 0.2, height, at.y - half - 0.12, at.y + half + 0.12, stone)

## A hanging chain from a to b, sagging `sag` in the middle, its links in two rusty tones.
func chain(a: Vector3, b: Vector3, sag: float) -> void:
	var before := a
	for k in range(1, 11):
		var t := k / 10.0
		var next := a.lerp(b, t) + Vector3(0, -sag * 4.0 * t * (1.0 - t), 0)
		rod(before, next, 0.013, Color("6f5645") if k % 2 else Color("4b3d35"))
		before = next

# --- Covered walks ----------------------------------------------------------------------------

## A covered walk's cream pillar standing at `foot`: thick to waist height under a moulding, slimmer
## above it, in each of its `faces` a tall sunk panel with a carved plaque (`carved` and `ground` its
## tones).
func walk_pillar(foot: Vector3, ceiling: float, faces: Array, size := 0.25, carved := Color("94705c"), sunk := Color("664a3d")) -> void:
	var cream: Material = w.material("stucco", Color("f3ead2"))
	var trim: Material = w.material("plain", Color("f1e9d2"))
	var shade: Material = w.material("plain", Color("cdbf9f"))
	var brown: Material = w.material("plain", carved)
	var dark: Material = w.material("plain", sunk)
	var x := foot.x
	var z := foot.z
	var waist := foot.y + 1.02
	block(x - size - 0.05, x + size + 0.05, foot.y, waist, z - size - 0.05, z + size + 0.05, cream)
	block(x - size - 0.09, x + size + 0.09, foot.y, foot.y + 0.14, z - size - 0.09, z + size + 0.09, trim)
	block(x - size - 0.09, x + size + 0.09, waist, waist + 0.07, z - size - 0.09, z + size + 0.09, trim)
	block(x - size, x + size, waist + 0.07, ceiling, z - size, z + size, cream)
	block(x - size - 0.05, x + size + 0.05, ceiling - 0.12, ceiling, z - size - 0.05, z + size + 0.05, trim)
	var y0 := waist + 0.28
	var y1 := ceiling - 0.32
	for way: Vector2 in faces:
		# The panel's frame, the plaque in it, and on the plaque three carved lozenges.
		var out := Vector3(way.x, 0, way.y)
		var side := PI / 2.0 if absf(way.x) > 0.5 else 0.0
		var face := Vector3(x, (y0 + y1) / 2.0, z) + out * size
		piece(Vector3(0.3, y1 - y0, 0.014), face, shade, side)
		piece(Vector3(0.235, y1 - y0 - 0.07, 0.03), face, dark, side)
		for k in 3:
			var y := lerpf(y0, y1, (k + 0.5) / 3.0)
			piece(Vector3(0.19, (y1 - y0) / 3.0 - 0.09, 0.044), Vector3(face.x, y, face.z), brown, side)
			piece(Vector3(0.08, (y1 - y0) / 3.0 - 0.2, 0.056), Vector3(face.x, y, face.z), dark, side)
			piece(Vector3(0.13, 0.05, 0.062), Vector3(face.x, y, face.z), brown, side)

## A roof slope of old sheets from its low edge (z `low`, y `eave`) to its high one (z `high`, y `ridge`),
## x0 to x1; a dark board along its eave with the rafters' ends under it, boards up both ends.
func slope(x0: float, x1: float, low: float, eave: float, high: float, ridge: float, sheet: Material, board: Material) -> void:
	var run := high - low
	var length := Vector2(run, ridge - eave).length()
	var tilt := -atan2(ridge - eave, run) if run > 0.0 else atan2(ridge - eave, -run)
	var mid := Vector3((x0 + x1) / 2.0, (eave + ridge) / 2.0, (low + high) / 2.0)
	if is_zero_approx(turn):
		piece(Vector3(x1 - x0, 0.045, length), mid + Vector3(0, 0.16, 0), sheet, 0.0, tilt)
	else: # (world-mapped, the sheets' ribs would not run down a turned slope)
		roof_face([Vector3(x0, eave + 0.183, low), Vector3(x1, eave + 0.183, low), Vector3(x1, ridge + 0.183, high), Vector3(x0, ridge + 0.183, high)], sheet)
	piece(Vector3(x1 - x0 - 0.1, 0.05, length - 0.06), mid + Vector3(0, 0.11, 0), board, 0.0, tilt)
	for x in [x0 + 0.03, x1 - 0.03]:
		piece(Vector3(0.06, 0.2, length), Vector3(x, mid.y + 0.08, mid.z), board, 0.0, tilt)
	block(x0, x1, eave - 0.03, eave + 0.16, minf(low, low + signf(run) * 0.05), maxf(low, low + signf(run) * 0.05), board)
	var x := x0 + 0.3
	while x < x1:
		piece(Vector3(0.07, 0.11, 0.5), Vector3(x, eave + 0.02 + 0.25 * absf((ridge - eave) / run), low + signf(run) * 0.3), board, 0.0, tilt)
		x += 0.6

## One flat face of a roof, its corners from the eave's two ends up (three or four), its covering laid
## in courses along the eave (mapped to the face, not to the world, so it follows a slope or a turned
## frame).
func roof_face(corners: Array, covering: Material) -> void:
	var a: Vector3 = corners[0]
	var along := ((corners[1] as Vector3) - a).normalized()
	var normal := along.cross((corners[2] as Vector3) - a).normalized()
	if normal.y < 0.0:
		normal = -normal
	var up := normal.cross(along).normalized()
	if up.y < 0.0:
		up = -up
	var kind: String = covering.resource_name
	var metres: float = w.TILE_METRES.get(kind, 2.4)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_normal(normal)
	for i in range(1, corners.size() - 1):
		var tri := [corners[0], corners[i], corners[i + 1]]
		if ((tri[1] as Vector3) - tri[0]).cross((tri[2] as Vector3) - tri[0]).dot(normal) > 0.0:
			tri = [corners[0], corners[i + 1], corners[i]] # (Godot's front faces run clockwise)
		for p: Vector3 in tri:
			tool.set_uv(Vector2((p - a).dot(along), -(p - a).dot(up)) / metres)
			tool.add_vertex(p)
	mesh(w.commit(tool), Vector3.ZERO, _laid(covering, kind)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED

## A roof covering's material mapped by the mesh's own UVs.
func _laid(covering: Material, kind: String) -> Material:
	var key := "laid:%s" % covering.get_instance_id()
	if not w._materials.has(key):
		var made := covering.duplicate() as StandardMaterial3D
		made.uv1_triplanar = false
		made.uv1_world_triplanar = false
		made.uv1_scale = Vector3.ONE
		w._materials[key] = made
	return w._materials[key]

## A material for a roof's faces: `kind` "sheet" (old painted sheets) or "clay" (clay tiles).
func covering(kind: String, tint: Color) -> Material:
	var key := "roof:%s:%s" % [kind, tint.to_html()]
	if not w._materials.has(key):
		var made := (w.material(kind, tint) as StandardMaterial3D).duplicate() as StandardMaterial3D
		made.resource_name = kind
		w._materials[key] = made
	return w._materials[key]

## A hipped roof over a rectangle (x, z), its eaves at `eave`, `rise` high; a tile cap along its ridge
## and hips where `caps` gives a material, its soffit under it.
func hip_roof(area: Rect2, eave: float, rise: float, made: Material, caps: Material = null) -> void:
	var lo := area.position
	var hi := area.end
	var half := minf(area.size.x, area.size.y) / 2.0
	var along_x := area.size.x >= area.size.y
	var ra := Vector3(lo.x + half, eave + rise, (lo.y + hi.y) / 2.0) if along_x else Vector3((lo.x + hi.x) / 2.0, eave + rise, lo.y + half)
	var rb := Vector3(hi.x - half, eave + rise, (lo.y + hi.y) / 2.0) if along_x else Vector3((lo.x + hi.x) / 2.0, eave + rise, hi.y - half)
	var c0 := Vector3(lo.x, eave, lo.y)
	var c1 := Vector3(hi.x, eave, lo.y)
	var c2 := Vector3(hi.x, eave, hi.y)
	var c3 := Vector3(lo.x, eave, hi.y)
	var faces := [[c0, c1, rb, ra], [c1, c2, rb], [c2, c3, ra, rb], [c3, c0, ra]] if along_x else [[c0, c1, ra], [c1, c2, rb, ra], [c2, c3, rb], [c3, c0, ra, rb]]
	for face in faces:
		roof_face(face, made)
	if caps:
		for hip in ([[c0, ra], [c3, ra], [c1, rb], [c2, rb], [ra, rb]] if along_x else [[c0, ra], [c1, ra], [c2, rb], [c3, rb], [ra, rb]]):
			var a: Vector3 = hip[0]
			var way: Vector3 = hip[1] - a
			var count := ceili(way.length() / 0.34)
			for k in count:
				piece(Vector3(0.2, 0.09, way.length() / count - 0.02), a + way * (k + 0.5) / count + Vector3(0, 0.03, 0), caps, atan2(way.x, way.z), -asin(way.normalized().y))
	block(lo.x + 0.35, hi.x - 0.35, eave - 0.06, eave, lo.y + 0.35, hi.y - 0.35, w.material("stucco", Color("efe7d2")))

# --- Walls ------------------------------------------------------------------------------------
#
# For a wall, make a kit in its own frame: Kit.new(w, turn, a point on its face), x along it and z out from it
# (turn 0 for a face to the south, -PI / 2 to the west, PI to the north, PI / 2 to the east).

## Mouldings along a wall from a to b, each row [y0, y1, how far it stands out, made]. `wrap` carries them on
## round the corner at a (its x) and at b (its y), each by its own depth, to meet the next face's.
func mouldings(a: float, b: float, rows: Array, wrap := Vector2.ZERO) -> void:
	for row in rows:
		var out: float = row[2]
		block(a - wrap.x * out, b + wrap.y * out, row[0], row[1], -0.02, out, row[3])

## Coated metal panels over a wall or a fascia: a block with open joints about `step` apart up its face (z1),
## and one along it at `waist` when given.
func clad(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, made: Material, step := 1.9, waist := NAN) -> void:
	block(x0, x1, y0, y1, z0, z1, made)
	var joint: Material = w.material("plain", Color("7b8186"))
	var count := maxi(1, roundi(absf(x1 - x0) / step))
	for k in range(1, count):
		var x := lerpf(x0, x1, float(k) / count)
		block(x - 0.012, x + 0.012, y0, y1, z1 - 0.01, z1 + 0.004, joint)
	if not is_nan(waist):
		block(x0, x1, waist - 0.012, waist + 0.012, z1 - 0.01, z1 + 0.004, joint)

## A box canopy hung on a wall, middle at x: panels round its face from y0 to y1, its underside drawn in by
## `draw_in` over `under` below that, ribbed.
func box_canopy(x: float, half: float, depth: float, y0: float, y1: float, under: float, made: Material, draw_in := 0.5, step := 1.9) -> void:
	clad(x - half, x + half, y0, y1, 0.0, depth, made, step)
	var joint: Material = w.material("plain", Color("7b8186"))
	for side in [-1.0, 1.0]:
		for k in range(1, maxi(1, roundi(depth / step))):
			var z := depth * k / maxi(1, roundi(depth / step))
			block(x + side * half, x + side * (half + 0.004), y0, y1, z - 0.012, z + 0.012, joint)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var low := y0 - under
	var a := [Vector3(x - half, y0, 0), Vector3(x - half, y0, depth), Vector3(x + half, y0, depth), Vector3(x + half, y0, 0)]
	var b := [Vector3(x - half + draw_in, low, 0), Vector3(x - half + draw_in, low, depth - draw_in), Vector3(x + half - draw_in, low, depth - draw_in), Vector3(x + half - draw_in, low, 0)]
	for k in 3:
		facet(tool, [a[k], a[k + 1], b[k + 1], b[k]], ((a[k] + a[k + 1]) / 2.0 - Vector3(x, y0, depth / 2.0)).normalized() + Vector3(0, -0.6, 0))
	facet(tool, [b[0], b[1], b[2], b[3]], Vector3.DOWN)
	mesh(w.commit(tool), Vector3.ZERO, w.material("cladding", Color("a3a8ac")))
	var rib: Material = w.material("plain", Color("7f8488"))
	var z := 0.15
	while z < depth - draw_in:
		block(x - half + draw_in, x + half - draw_in, low - 0.012, low, z - 0.012, z + 0.012, rib)
		z += 0.2

## A flat four-sided face into `tool`, wound and lit to face `out`.
func facet(tool: SurfaceTool, corners: Array, out: Vector3) -> void:
	var normal: Vector3 = (corners[2] - corners[0]).cross(corners[1] - corners[0]).normalized()
	var order := [0, 1, 2, 0, 2, 3]
	if normal.dot(out) < 0.0:
		normal = -normal
		order = [0, 2, 1, 0, 3, 2]
	tool.set_normal(normal)
	for k in order:
		tool.add_vertex(corners[k])

## A grid of awning windows on a wall (z the wall's face): glass, frames, upright fins standing out past the
## frame when `fins` is given, and about `open` of the panes pushed out at the foot.
func awning_grid(x: float, y: float, width: float, height: float, cols: int, rows: int, glass: Material, seed_value: int, open := 0.15, fins := 0.0, z := 0.0) -> void:
	var frame_made: Material = w.material("plain", Color("f1efe7"))
	piece(Vector3(width, height, 0.03), Vector3(x, y, z + 0.03), glass)
	for k in cols + 1:
		var at := x - width / 2.0 + k * width / cols
		piece(Vector3(0.05, height + 0.06 + (0.3 if fins > 0.0 else 0.0), 0.07 + fins), Vector3(at, y, z + 0.035 + fins / 2.0), frame_made)
	for r in rows + 1:
		piece(Vector3(width + 0.05, 0.05, 0.07), Vector3(x, y - height / 2.0 + r * height / rows, z + 0.06), frame_made)
	var random := RandomNumberGenerator.new()
	random.seed = 9100 + seed_value
	var pane: Material = w.material("glass", Color("b4c2c8"))
	var pw := width / cols - 0.07
	var ph := height / rows - 0.07
	for k in cols:
		var column := random.randf() < open # often a whole column is worked by one stay
		for r in rows:
			if not column and random.randf() > open * 0.5:
				continue
			var lean := random.randf_range(0.3, 0.55)
			var top := y - height / 2.0 + (r + 1) * height / rows - 0.035
			var px := x - width / 2.0 + (k + 0.5) * width / cols
			var at := Vector3(px, top - ph / 2.0 * cos(lean), z + 0.09 + ph / 2.0 * sin(lean))
			piece(Vector3(pw, ph, 0.02), at, pane, 0.0, -lean)
			for side in [-1.0, 1.0]:
				piece(Vector3(0.04, ph, 0.035), at + Vector3(side * (pw / 2.0 - 0.02), 0, 0), frame_made, 0.0, -lean)
			piece(Vector3(pw, 0.04, 0.035), at + Vector3(0, -ph / 2.0 * cos(lean) + 0.02, ph / 2.0 * sin(lean)), frame_made, 0.0, -lean)

## A mural of leaning bands over a wall: `area` in the wall's own (u, v), `place` (u, v) -> Vector3 and `out`
## u -> the way it faces, so a curved wall takes it too (in `slices`). `bands` is [[width, its paint], ...] over
## and over from `origin` (so a wall painted in two pieces lines up); they lean `lean` metres along for
## every metre up.
func mural(area: Rect2, place: Callable, out: Callable, bands: Array, lean: float, slices := 1, origin := Vector2(INF, INF)) -> void:
	var tools := {}
	if origin.x == INF:
		origin = area.position
	var low := lean * (area.position.y - origin.y) # how far the bands have leant at the area's foot and top
	var high := lean * (area.end.y - origin.y)
	var period := 0.0
	for band in bands:
		period += band[0]
	var first := origin.x + floorf((area.position.x - maxf(low, high) - origin.x) / period) * period
	for s in slices:
		var u0 := lerpf(area.position.x, area.end.x, float(s) / slices)
		var u1 := lerpf(area.position.x, area.end.x, float(s + 1) / slices)
		var rect := PackedVector2Array([Vector2(u0, area.position.y), Vector2(u1, area.position.y), Vector2(u1, area.end.y), Vector2(u0, area.end.y)])
		var way: Vector3 = out.call((u0 + u1) / 2.0)
		var u := first
		var k := 0
		while u < area.end.x - minf(low, high):
			var width: float = bands[k % bands.size()][0]
			var paint: Material = bands[k % bands.size()][1]
			k += 1
			var band := PackedVector2Array([Vector2(u + low, area.position.y), Vector2(u + width + low, area.position.y), Vector2(u + width + high, area.end.y), Vector2(u + high, area.end.y)])
			u += width
			for shape in Geometry2D.intersect_polygons(band, rect):
				if not tools.has(paint):
					tools[paint] = SurfaceTool.new()
					tools[paint].begin(Mesh.PRIMITIVE_TRIANGLES)
				var tool: SurfaceTool = tools[paint]
				tool.set_normal(way)
				for i in range(1, shape.size() - 1):
					var p: Array = [place.call(shape[0]), place.call(shape[i]), place.call(shape[i + 1])]
					if (p[2] - p[0]).cross(p[1] - p[0]).dot(way) < 0.0:
						p = [p[0], p[2], p[1]]
					for corner in p:
						tool.add_vertex(corner)
	for paint in tools:
		mesh(w.commit(tools[paint]), Vector3.ZERO, paint)

## The university's seal: a dark shield (`field`) edged in gold, the white angel with spread wings, the
## book on its breast. Painted once a field colour, at the sprites' density.
static var _shields := {}
static func shield(field := Color("3a302b")) -> ImageTexture:
	if _shields.has(field):
		return _shields[field]
	var size := Vector2i(88, 104)
	var image := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	for py in size.y:
		for px in size.x:
			var u := (px + 0.5) / size.x * 2.0 - 1.0
			var v := (py + 0.5) / size.y
			var tone := _shield_tone(u, v, field)
			if tone.a > 0.0:
				image.set_pixel(px, py, tone)
	image.generate_mipmaps()
	_shields[field] = ImageTexture.create_from_image(image)
	return _shields[field]

## The seal's colour at u (-1 to 1 across) and v (0 the top, 1 the point); clear outside it.
static func _shield_tone(u: float, v: float, field: Color) -> Color:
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

## The seal standing off a wall, `height` tall, its middle at `at`.
func seal(at: Vector3, height: float, field := Color("3a302b")) -> void:
	var made := StandardMaterial3D.new()
	made.albedo_texture = shield(field)
	made.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	made.alpha_scissor_threshold = 0.4
	made.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT
	made.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	made.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	var quad := QuadMesh.new()
	quad.size = Vector2(height * 88.0 / 104.0, height)
	mesh(quad, at, made).name = "Seal"

## A white plastic chair, facing `spin` (0 out of the wall); `stack` of them set in one another.
func plastic_chair(at: Vector3, spin := 0.0, stack := 1) -> void:
	var kit = get_script().new(w, turn + spin, frame * at)
	var white: Material = w.material("plain", Color("e6e5df"))
	for x in [-0.19, 0.19]:
		for z in [-0.18, 0.18]:
			kit.bar(Vector3(x * 1.1, 0, z * 1.15), Vector3(x, 0.43, z), 0.018, white)
	for k in stack:
		var up := k * 0.1
		kit.block(-0.22, 0.22, 0.42 + up, 0.455 + up, -0.21, 0.21, white)
		for x in [-0.19, 0.19]: # the arms
			kit.bar(Vector3(x, 0.63 + up, -0.22), Vector3(x, 0.63 + up, 0.18), 0.018, white)
		for x in [-0.14, -0.047, 0.047, 0.14]: # the slatted back
			kit.piece(Vector3(0.06, 0.4, 0.022), Vector3(x, 0.66 + up, -0.23), white, 0.0, -0.15)
		kit.piece(Vector3(0.42, 0.06, 0.03), Vector3(0, 0.87 + up, -0.262), white, 0.0, -0.15)

## Dentils under a cornice from a to b: blocks of `size` (wide, tall, out), their tops at `top`, about `step`
## from one to the next.
func dentils(a: float, b: float, top: float, size: Vector3, step: float, made: Material) -> void:
	var count := maxi(1, roundi((b - a) / step))
	for k in count:
		var x := lerpf(a, b, (k + 0.5) / count)
		block(x - size.x / 2.0, x + size.x / 2.0, top - size.y, top, -0.02, size.z, made)

## An Ionic column on its square plinth, from its floor at `at` to the beam at `top`: a turned base, a smooth
## shaft drawn in a little towards its head with the drums' joints showing, and the capital's two scrolls to the
## front and the back (`turn_out`: the way it faces, as a wall's turn). `radius` is the shaft's at its foot.
func ionic(at: Vector3, top: float, radius: float, made: Material, turn_out := 0.0) -> void:
	var tall := top - at.y
	var r := radius
	piece(Vector3(r * 2.7, 0.14, r * 2.7), at + Vector3(0, 0.07, 0), made, turn_out)
	var rings: Array[Vector3] = [Vector3(0.14, r * 1.27, 0), Vector3(0.18, r * 1.33, 0), Vector3(0.24, r * 1.33, 0), Vector3(0.28, r * 1.26, 0), Vector3(0.3, r * 1.14, 0),
		Vector3(0.36, r * 1.12, 0), Vector3(0.39, r * 1.2, 0), Vector3(0.44, r * 1.2, 0), Vector3(0.47, r * 1.1, 0), Vector3(0.53, r, 0)]
	for k in 6:
		var t := (k + 1) / 6.0
		rings.append(Vector3(lerpf(0.53, tall - 0.42, t), r * (1.0 - 0.15 * pow(t, 1.7)), 0))
	var neck := r * 0.85
	rings.append_array([Vector3(tall - 0.4, neck * 1.09, 0), Vector3(tall - 0.36, neck * 1.09, 0), Vector3(tall - 0.34, neck, 0), Vector3(tall - 0.26, neck * 1.05, 0), Vector3(tall - 0.18, neck * 1.24, 0)])
	turned(at, rings, made, 0, 20)
	var joint: Material = w.material("plain", Color("b3b1a8"))
	for t in [0.36, 0.72]:
		cylinder(r * (1.0 - 0.15 * pow(t, 1.7)) + 0.004, 0.016, at + Vector3(0, lerpf(0.53, tall - 0.42, t), 0), joint, 20)
	ionic_head(at + Vector3(0, tall, 0), neck * 2.0, neck * 2.0, made, turn_out)

## The capital by itself, its top at `at`, for a shaft `wide` across and `deep`: the scrolls and their cushion
## under a thin square slab. (On a pilaster too.) `eyes` is the scrolls' darker ring.
func ionic_head(at: Vector3, wide: float, deep: float, made: Material, turn_out := 0.0, eyes := Color("c9c6ba")) -> void:
	var facing := Basis(Vector3.UP, turn_out)
	var eye: Material = w.material("plain", eyes)
	piece(Vector3(wide * 1.42, 0.07, deep * 1.36), at + Vector3(0, -0.035, 0), made, turn_out)
	piece(Vector3(wide * 1.2, 0.13, deep * 1.2), at + Vector3(0, -0.135, 0), made, turn_out)
	for side in [-1.0, 1.0]:
		var middle := at + facing * Vector3(side * wide * 0.6, -0.2, 0)
		var along := facing * Basis(Vector3.RIGHT, PI / 2.0)
		cylinder(0.135, deep * 1.26, middle, made, 14, -1.0, along)
		cylinder(0.1, deep * 1.26 + 0.02, middle, eye, 12, -1.0, along)
		cylinder(0.075, deep * 1.26 + 0.045, middle, made, 12, -1.0, along)

## A balustrade's pierced panels from a to b (x, z) on a wall whose top is at y: square white panels, each cut
## through in eight petals, between narrow piers, under a moulded rail; `tall` from y to the rail's top.
func pierced_rail(a: Vector2, b: Vector2, y: float, tall: float, wall: Material, panel: Material) -> void:
	var length := a.distance_to(b)
	var way := atan2(-(b.y - a.y), b.x - a.x)
	var along := (b - a).normalized()
	var put := func(l0: float, l1: float, y0: float, y1: float, half: float, made: Material) -> void:
		var mid := a + along * (l0 + l1) / 2.0
		piece(Vector3(l1 - l0, y1 - y0, half * 2.0), Vector3(mid.x, y + (y0 + y1) / 2.0, mid.y), made, way)
	put.call(0.0, length, 0.0, 0.1, 0.15, wall)
	put.call(0.0, length, tall - 0.2, tall - 0.12, 0.13, wall)
	put.call(-0.02, length + 0.02, tall - 0.12, tall - 0.05, 0.18, wall)
	put.call(-0.04, length + 0.04, tall - 0.05, tall, 0.22, wall)
	var side := tall - 0.3
	var count := maxi(1, roundi(length / (side + 0.12)))
	var bay := length / count
	var dark: Material = w.material("plain", Color("5a5344"))
	for k in count + 1:
		put.call(maxf(0.0, bay * k - 0.06), minf(length, bay * k + 0.06), 0.1, tall - 0.2, 0.12, wall)
	for k in count:
		var middle := bay * (k + 0.5)
		var half := bay / 2.0 - 0.06
		put.call(middle - half, middle + half, 0.1, tall - 0.2, 0.05, panel)
		# (the eight cuts: dark slits standing a hair proud of both faces)
		var at := a + along * middle
		for petal in 4:
			var lean := PI / 8.0 + PI / 4.0 * petal
			for end in [-1.0, 1.0]:
				var out: Vector2 = Vector2.from_angle(lean) * side * 0.31 * float(end)
				var cut := frame * Transform3D(Basis(Vector3.UP, way) * Basis(Vector3.BACK, lean), Vector3(at.x, 0, at.y) + Vector3(along.x * out.x, y + 0.1 + side / 2.0 + out.y, along.y * out.x))
				var shape := BoxMesh.new()
				shape.size = Vector3(side * 0.34, side * 0.13, 0.108)
				w._mesh(shape, Vector3.ZERO, dark).transform = cut

## The wall over an opening from a to b, up to `top`: a flattened arch that springs at `spring` and rises `rise`
## round corners `corner` wide (half the opening: a full arch), from z0 to z1.
func arch(a: float, b: float, spring: float, top: float, rise: float, corner: float, z0: float, z1: float, made: Material) -> void:
	var outline := PackedVector2Array([Vector2(a, top), Vector2(b, top)])
	for side in 2:
		for k in 10:
			var t := (k if side == 0 else 9 - k) / 9.0 * PI / 2.0
			var into := corner * (1.0 - cos(t))
			var p := Vector2(b - into if side == 0 else a + into, spring + rise * sin(t))
			if p.distance_to(outline[outline.size() - 1]) > 0.002:
				outline.append(p)
	prism(outline, absf(z1 - z0), Vector3(0, 0, (z0 + z1) / 2.0), made)

## Raised serif capitals on a wall, their middle at x `at`, standing on y, `tall` high (small letters are capitals
## at four fifths), `out` thick. Only the letters in GLYPHS. For a sign carved or cast on a building; use
## world.gd's panel() for printed ones.
func letters(text: String, at: float, y: float, tall: float, out: float, made: Material, bold := 1.0) -> void:
	var x := 0.0
	var placed := []
	for c in text:
		if c == " ":
			x += tall * 0.42
			continue
		var size := tall if c == c.to_upper() else tall * 0.8
		var glyph: Array = GLYPHS[c.to_upper()]
		placed.append([glyph, x, size])
		x += (glyph[0] + 0.17) * size
	x -= tall * 0.15
	for letter in placed:
		var glyph: Array = letter[0]
		var size: float = letter[2]
		for stroke: Array in glyph[1]:
			var line := PackedVector2Array()
			for k in range(1, stroke.size(), 2):
				line.append(Vector2(at - x / 2.0 + letter[1] + stroke[k] * size, y + stroke[k + 1] * size))
			for shape in Geometry2D.offset_polyline(line, stroke[0] * bold * size / 2.0, Geometry2D.JOIN_MITER, Geometry2D.END_BUTT):
				prism(shape, out, Vector3(0, 0, out / 2.0), made)

## Letters for letters(): [width, its strokes], each stroke [thickness, x, y, x, y, ...] in letter heights.
const GLYPHS := {
	"C": [0.58, [[0.1, 0.5, 0.84, 0.4, 0.95, 0.28, 0.97, 0.14, 0.85, 0.08, 0.5, 0.14, 0.15, 0.28, 0.03, 0.42, 0.05, 0.52, 0.17], [0.05, 0.52, 0.7, 0.52, 0.99]]],
	"G": [0.64, [[0.1, 0.5, 0.84, 0.4, 0.95, 0.28, 0.97, 0.14, 0.85, 0.08, 0.5, 0.14, 0.15, 0.28, 0.03, 0.42, 0.05, 0.5, 0.12], [0.05, 0.52, 0.7, 0.52, 0.99], [0.11, 0.52, 0.0, 0.52, 0.42], [0.04, 0.38, 0.42, 0.64, 0.42]]],
	"H": [0.7, [[0.11, 0.13, 0.0, 0.13, 1.0], [0.11, 0.57, 0.0, 0.57, 1.0], [0.05, 0.13, 0.51, 0.57, 0.51], [0.04, 0.0, 0.02, 0.26, 0.02], [0.04, 0.0, 0.98, 0.26, 0.98], [0.04, 0.44, 0.02, 0.7, 0.02], [0.04, 0.44, 0.98, 0.7, 0.98]]],
	"I": [0.28, [[0.11, 0.14, 0.0, 0.14, 1.0], [0.04, 0.0, 0.02, 0.28, 0.02], [0.04, 0.0, 0.98, 0.28, 0.98]]],
	"N": [0.7, [[0.05, 0.12, 0.0, 0.12, 1.0], [0.05, 0.6, 0.0, 0.6, 1.0], [0.11, 0.13, 0.97, 0.59, 0.03], [0.04, 0.0, 0.02, 0.24, 0.02], [0.04, 0.0, 0.98, 0.17, 0.98], [0.04, 0.48, 0.98, 0.72, 0.98]]],
	"T": [0.58, [[0.11, 0.29, 0.0, 0.29, 1.0], [0.05, 0.0, 0.975, 0.58, 0.975], [0.04, 0.02, 0.78, 0.02, 1.0], [0.04, 0.56, 0.78, 0.56, 1.0], [0.04, 0.16, 0.02, 0.42, 0.02]]],
	"V": [0.64, [[0.11, 0.1, 1.0, 0.33, 0.0], [0.05, 0.56, 1.0, 0.35, 0.0], [0.04, 0.0, 0.98, 0.22, 0.98], [0.04, 0.46, 0.98, 0.66, 0.98]]],
	"W": [0.92, [[0.1, 0.1, 1.0, 0.27, 0.0], [0.05, 0.28, 0.0, 0.46, 0.96], [0.1, 0.44, 1.0, 0.63, 0.0], [0.05, 0.64, 0.0, 0.83, 1.0], [0.04, 0.0, 0.98, 0.2, 0.98], [0.04, 0.74, 0.98, 0.92, 0.98]]],
	"Y": [0.64, [[0.11, 0.32, 0.0, 0.32, 0.46], [0.1, 0.1, 1.0, 0.32, 0.44], [0.05, 0.55, 1.0, 0.33, 0.44], [0.04, 0.0, 0.98, 0.22, 0.98], [0.04, 0.44, 0.98, 0.66, 0.98], [0.04, 0.19, 0.02, 0.45, 0.02]]],
	"A": [0.62, [[0.05, 0.08, 0.0, 0.3, 1.0], [0.11, 0.54, 0.0, 0.31, 1.0], [0.05, 0.16, 0.36, 0.46, 0.36], [0.04, 0.0, 0.02, 0.17, 0.02], [0.04, 0.42, 0.02, 0.64, 0.02]]],
	"D": [0.6, [[0.11, 0.13, 0.0, 0.13, 1.0], [0.05, 0.0, 0.025, 0.3, 0.025, 0.42, 0.08], [0.05, 0.0, 0.975, 0.3, 0.975, 0.42, 0.92], [0.1, 0.38, 0.06, 0.5, 0.2, 0.54, 0.5, 0.5, 0.8, 0.38, 0.94]]],
	"E": [0.5, [[0.11, 0.13, 0.0, 0.13, 1.0], [0.05, 0.0, 0.025, 0.48, 0.025], [0.05, 0.0, 0.975, 0.46, 0.975], [0.05, 0.13, 0.52, 0.38, 0.52], [0.04, 0.47, 0.0, 0.47, 0.2], [0.04, 0.45, 0.82, 0.45, 1.0], [0.04, 0.38, 0.43, 0.38, 0.61]]],
	"L": [0.5, [[0.11, 0.13, 0.0, 0.13, 1.0], [0.05, 0.0, 0.025, 0.48, 0.025], [0.05, 0.0, 0.975, 0.26, 0.975], [0.04, 0.47, 0.0, 0.47, 0.22]]],
	"M": [0.8, [[0.05, 0.1, 0.0, 0.12, 1.0], [0.11, 0.68, 0.0, 0.66, 1.0], [0.1, 0.13, 1.0, 0.38, 0.1], [0.05, 0.38, 0.1, 0.64, 1.0], [0.04, 0.0, 0.02, 0.2, 0.02], [0.04, 0.57, 0.02, 0.8, 0.02], [0.04, 0.02, 0.98, 0.16, 0.98], [0.04, 0.62, 0.98, 0.78, 0.98]]],
	"O": [0.62, [[0.1, 0.31, 0.03, 0.15, 0.14, 0.08, 0.5, 0.15, 0.86, 0.31, 0.97], [0.1, 0.31, 0.03, 0.47, 0.14, 0.54, 0.5, 0.47, 0.86, 0.31, 0.97]]],
	"P": [0.54, [[0.11, 0.13, 0.0, 0.13, 1.0], [0.04, 0.0, 0.02, 0.27, 0.02], [0.05, 0.0, 0.975, 0.32, 0.975], [0.09, 0.3, 0.96, 0.43, 0.88, 0.47, 0.72, 0.43, 0.56, 0.3, 0.48], [0.05, 0.13, 0.465, 0.32, 0.465]]],
	"R": [0.6, [[0.11, 0.13, 0.0, 0.13, 1.0], [0.04, 0.0, 0.02, 0.27, 0.02], [0.05, 0.0, 0.975, 0.32, 0.975], [0.09, 0.3, 0.96, 0.42, 0.88, 0.46, 0.74, 0.42, 0.6, 0.3, 0.52], [0.05, 0.13, 0.5, 0.32, 0.5], [0.1, 0.28, 0.52, 0.52, 0.02], [0.04, 0.46, 0.02, 0.62, 0.02]]],
	"S": [0.48, [[0.05, 0.42, 0.72, 0.42, 0.98], [0.05, 0.05, 0.02, 0.05, 0.3], [0.08, 0.41, 0.85, 0.32, 0.95, 0.2, 0.96, 0.09, 0.88, 0.07, 0.74, 0.16, 0.6], [0.11, 0.12, 0.63, 0.34, 0.4], [0.08, 0.31, 0.44, 0.41, 0.3, 0.39, 0.13, 0.28, 0.04, 0.15, 0.05, 0.06, 0.16]]],
	"U": [0.64, [[0.11, 0.13, 1.0, 0.13, 0.28, 0.2, 0.1, 0.33, 0.04], [0.05, 0.33, 0.04, 0.46, 0.1, 0.52, 0.28, 0.52, 1.0], [0.04, 0.0, 0.98, 0.26, 0.98], [0.04, 0.42, 0.98, 0.62, 0.98]]],
	"1": [0.34, [[0.11, 0.18, 0.0, 0.18, 1.0], [0.04, 0.03, 0.02, 0.33, 0.02], [0.05, 0.03, 0.84, 0.17, 0.97]]],
	"3": [0.46, [[0.08, 0.06, 0.84, 0.14, 0.95, 0.27, 0.96, 0.37, 0.86, 0.36, 0.68, 0.2, 0.55], [0.1, 0.2, 0.56, 0.36, 0.46, 0.4, 0.28, 0.34, 0.1, 0.2, 0.03, 0.05, 0.14]]],
	"5": [0.46, [[0.08, 0.1, 0.96, 0.4, 0.96], [0.05, 0.1, 1.0, 0.08, 0.52], [0.1, 0.08, 0.55, 0.22, 0.62, 0.36, 0.52, 0.4, 0.32, 0.34, 0.12, 0.2, 0.03, 0.05, 0.12]]],
	"9": [0.48, [[0.09, 0.38, 0.74, 0.3, 0.93, 0.18, 0.95, 0.08, 0.84, 0.08, 0.62, 0.17, 0.5, 0.3, 0.53, 0.38, 0.66], [0.1, 0.39, 0.78, 0.37, 0.4, 0.27, 0.12, 0.1, 0.02]]]}

## A garland of dark leaves hanging from a to b, `sag` deep in the middle: short cuffs of leaves, each coming out
## of the next, in two tones.
func garland(a: Vector3, b: Vector3, sag: float, thick: float, tones: Array[Color]) -> void:
	var count := maxi(6, roundi(a.distance_to(b) / 0.2))
	var before := a
	for k in range(1, count + 1):
		var t := float(k) / count
		var at := a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
		rod(before, at + (at - before) * 0.3, thick, tones[k % tones.size()])
		before = at

## An iron balustrade in the Main Building's pattern along its foot from a to b (it may climb), `height` to its
## handrail: pairs of uprights tied by short bars, and between them drops that end in a ring. `rail` is the
## handrail's own material, `size` its width and depth.
func patterned_rail(a: Vector3, b: Vector3, height: float, rail: Material, size := Vector2(0.075, 0.055)) -> void:
	var way := b - a
	var run := Vector2(way.x, way.z).length()
	var normal := Vector3(way.z, 0, -way.x).normalized()
	var point := func(d: float, h: float) -> Vector3: return a + way * (d / run) + Vector3(0, h, 0)
	for h in [0.1, height - 0.07]:
		bar(point.call(0.0, h), point.call(run, h), 0.013)
	piece(Vector3(size.x, size.y, way.length() + 0.04), (a + b) / 2.0 + Vector3(0, height, 0), rail, atan2(way.x, way.z), -asin(way.normalized().y))
	var count := maxi(1, roundi(run / 0.68))
	var step := run / count
	for k in count:
		var d := step * k
		for u in [0.0, 0.18, 0.5, 0.68]:
			bar(point.call(d + u * step, 0.1), point.call(d + u * step, height - 0.07), 0.011)
		for h in [0.36, 0.43, 0.5]:
			bar(point.call(d, height * h), point.call(d + 0.18 * step, height * h), 0.01)
		for h in [0.66, 0.73]:
			bar(point.call(d + 0.5 * step, height * h), point.call(d + 0.68 * step, height * h), 0.01)
		for drop in [[0.34, 0.5], [0.84, 0.36]]:
			bar(point.call(d + drop[0] * step, height * drop[1]), point.call(d + drop[0] * step, height - 0.07), 0.01)
			ring(point.call(d + drop[0] * step, height * drop[1] - 0.045), normal, 0.03, 0.05, 8)
	bar(point.call(run, 0.0), point.call(run, height), 0.016)

# --- Street furniture -------------------------------------------------------------------------

## A plain bench of washed stone at `at` (its floor), its length along x or z: a thick slab on two blocks.
func slab_bench(at: Vector3, along_x := false, length := 1.9, stone := Color("d9d3c8"), legs := Color("b3aea3")) -> void:
	var slab: Material = w.worn("washed", stone)
	var under: Material = w.material("concrete", legs)
	var put := func(l0: float, l1: float, y0: float, y1: float, half: float, made: Material) -> void:
		if along_x:
			block(at.x + l0, at.x + l1, at.y + y0, at.y + y1, at.z - half, at.z + half, made)
		else:
			block(at.x - half, at.x + half, at.y + y0, at.y + y1, at.z + l0, at.z + l1, made)
	put.call(-length / 2.0, length / 2.0, 0.37, 0.5, 0.25, slab)
	put.call(-length / 2.0 + 0.03, length / 2.0 - 0.03, 0.34, 0.37, 0.21, under)
	for end in [-1.0, 1.0]:
		var middle: float = end * (length / 2.0 - 0.27)
		put.call(middle - 0.13, middle + 0.13, -0.03, 0.34, 0.18, under)

## A wide stone bowl on a turned foot, `size` across its rim, shallow gadroons round its belly, earth in it
## at half its size over `at`.
func bowl_urn(at: Vector3, size: float, made: Material) -> void:
	var rings: Array[Vector3] = []
	for ring: Vector3 in [Vector3(0.0, 0.3, 0), Vector3(0.055, 0.3, 0), Vector3(0.07, 0.265, 0), Vector3(0.1, 0.25, 0), Vector3(0.125, 0.16, 0), Vector3(0.17, 0.115, 0),
			Vector3(0.215, 0.11, 0), Vector3(0.235, 0.15, 0), Vector3(0.262, 0.15, 0), Vector3(0.29, 0.21, 0.9), Vector3(0.36, 0.35, 1), Vector3(0.44, 0.445, 0.6),
			Vector3(0.485, 0.475, 0), Vector3(0.51, 0.51, 0), Vector3(0.555, 0.515, 0), Vector3(0.57, 0.5, 0), Vector3(0.565, 0.455, 0), Vector3(0.49, 0.43, 0)]:
		rings.append(Vector3(ring.x * size, ring.y * size, ring.z))
	turned(at, rings, made, 18, 36)
	cylinder(0.44 * size, 0.02, at + Vector3(0, 0.5 * size, 0), w.material("dirt", Color("8a7558")), 18)

## A tall garden urn (a campana vase) on its square foot, `height` to its rolled rim, earth in it.
func vase_urn(at: Vector3, height: float, made: Material) -> void:
	piece(Vector3(0.56, 0.1, 0.56) * height, at + Vector3(0, 0.05 * height, 0), made)
	var rings: Array[Vector3] = []
	for ring: Vector3 in [Vector3(0.1, 0.25, 0), Vector3(0.14, 0.24, 0), Vector3(0.2, 0.13, 0), Vector3(0.26, 0.11, 0), Vector3(0.29, 0.15, 0), Vector3(0.32, 0.13, 0), Vector3(0.37, 0.25, 1),
			Vector3(0.46, 0.32, 0.8), Vector3(0.52, 0.33, 0), Vector3(0.55, 0.3, 0), Vector3(0.74, 0.29, 0), Vector3(0.86, 0.33, 0), Vector3(0.93, 0.42, 0), Vector3(0.98, 0.44, 0), Vector3(1.0, 0.41, 0), Vector3(0.94, 0.35, 0)]:
		rings.append(Vector3(ring.x * height, ring.y * height, ring.z))
	turned(at, rings, made, 12, 24)
	cylinder(0.34 * height, 0.02, at + Vector3(0, 0.92 * height, 0), w.material("dirt", Color("8a7558")), 14)

## An old street lantern on its post: a turned black post, on it a square lantern widening upwards, pale panes
## in black bars under a flat pointed roof. Its light (at night) reaches `reach` metres; 0 for none.
func lantern_post(at: Vector3, height := 3.3, energy := 1.5, reach := 7.0) -> void:
	var black: Material = w.material("plain", Color("222426"))
	piece(Vector3(0.36, 0.1, 0.36), at + Vector3(0, 0.05, 0), w.material("concrete", Color("a9a59b")))
	var post: Array[Vector3] = [Vector3(0.1, 0.13, 0), Vector3(0.2, 0.13, 0), Vector3(0.26, 0.09, 0), Vector3(0.62, 0.075, 0), Vector3(0.66, 0.1, 0), Vector3(0.72, 0.1, 0), Vector3(0.76, 0.055, 0),
		Vector3(height - 0.78, 0.04, 0), Vector3(height - 0.76, 0.07, 0), Vector3(height - 0.72, 0.07, 0), Vector3(height - 0.7, 0.04, 0), Vector3(height - 0.6, 0.05, 0)]
	turned(at, post, black, 0, 10)
	lantern(at + Vector3(0, height - 0.6, 0), 0.46, black)
	if reach > 0.0:
		omni(at + Vector3(0, height - 0.75, 0), energy, reach)

## The lantern itself, its foot at `at`, `tall` to its eaves.
func lantern(at: Vector3, tall: float, black: Material) -> void:
	var low := tall * 0.24
	var high := tall * 0.42
	var spot := Vector2(at.x, at.z)
	taper(spot, at.y, at.y + 0.04, low * 0.8, low * 1.15, black)
	taper(spot, at.y + 0.04, at.y + tall, low, high, w.glow(Color("f6e3b8"), 0.12, 2.4))
	for k in 4:
		var way := Vector3(1 if k in [0, 3] else -1, 0, 1 if k < 2 else -1)
		rod(at + way * low + Vector3(0, 0.04, 0), at + way * high + Vector3(0, tall, 0), 0.016, Color("222426"))
	taper(spot, at.y + tall, at.y + tall + 0.035, high * 1.3, high * 1.3, black)
	taper(spot, at.y + tall + 0.035, at.y + tall * 1.36, high * 1.24, 0.03, black)
	cylinder(0.02, 0.1, at + Vector3(0, tall * 1.36 + 0.04, 0), black, 6)

## A six-sided iron lantern hanging `drop` under a ceiling at `at`, scrolled arms over it. No light of its own.
func hung_lantern(at: Vector3, drop := 0.5) -> void:
	var tone := Color("1f1f1f")
	var black: Material = w.material("plain", tone)
	var low := at - Vector3(0, drop, 0)
	cylinder(0.1, 0.05, at, black, 10)
	rod(at, low, 0.018, tone)
	for k in 3: # (the scrolled arms over it)
		var out := Vector3(cos(TAU * k / 3.0), 0, sin(TAU * k / 3.0))
		rod(low + Vector3(0, 0.03, 0), low + Vector3(0, 0.17, 0) + out * 0.2, 0.02, tone)
		rod(low + Vector3(0, 0.17, 0) + out * 0.2, low + Vector3(0, -0.09, 0) + out * 0.24, 0.02, tone)
	cylinder(0.24, 0.1, low - Vector3(0, 0.11, 0), black, 6, 0.08)
	cylinder(0.14, 0.44, low - Vector3(0, 0.38, 0), w.glow(Color("f2cc92"), 0.12, 2.2), 6, 0.2)
	for k in 6:
		var out := Vector3(cos(TAU * k / 6.0), 0, sin(TAU * k / 6.0))
		rod(low + Vector3(0, -0.6, 0) + out * 0.15, low + Vector3(0, -0.16, 0) + out * 0.21, 0.016, tone)
	cylinder(0.05, 0.1, low - Vector3(0, 0.65, 0), black, 6, 0.16)

## A low garden fence along a line on the ground (x, z) at y: thin pointed pickets through one rail, a stouter
## post every couple of metres, on a low curb.
func picket_fence(a: Vector2, b: Vector2, y: float, height: float, paint: Material, curb: Material) -> void:
	var length := a.distance_to(b)
	var way := atan2(-(b.y - a.y), b.x - a.x)
	var mid := (a + b) / 2.0
	piece(Vector3(length, 0.16, 0.14), Vector3(mid.x, y + 0.06, mid.y), curb, way)
	piece(Vector3(length, 0.028, 0.02), Vector3(mid.x, y + height * 0.76, mid.y), paint, way)
	var count := maxi(1, roundi(length / 0.2))
	for k in count + 1:
		var at := a.lerp(b, float(k) / count)
		var stout := k % 11 == 0 or k == count
		var tall := height + (0.06 if stout else 0.0) - 0.12
		piece(Vector3(0.05, tall, 0.05) if stout else Vector3(0.024, tall, 0.024), Vector3(at.x, y + 0.12 + tall / 2.0, at.y), paint, way)
		if not stout:
			piece(Vector3(0.05, 0.03, 0.02), Vector3(at.x, y + height - 0.05, at.y), paint, way)

## A big round-bellied terracotta pot, `radius` to its rolled rim and 1.15 times that high, earth in it.
func bowl_pot(at: Vector3, radius: float, made: Material) -> void:
	var rings: Array[Vector3] = []
	for ring: Vector3 in [Vector3(0.0, 0.52, 0), Vector3(0.05, 0.56, 0), Vector3(0.35, 0.76, 0), Vector3(0.7, 0.89, 0), Vector3(0.94, 0.92, 0), Vector3(0.96, 0.99, 0),
			Vector3(1.04, 1.02, 0), Vector3(1.13, 1.0, 0), Vector3(1.15, 0.95, 0), Vector3(1.12, 0.88, 0), Vector3(0.95, 0.86, 0)]:
		rings.append(Vector3(ring.x * radius, ring.y * radius, 0))
	turned(at, rings, made, 0, 28)
	cylinder(0.87 * radius, 0.02, at + Vector3(0, radius * 0.97, 0), w.material("dirt", Color("8a7558")), 18)

const BRONZE := Color("5a3a2c")

## The boulevard's bronze lamppost: a stout fluted foot, a slim pole to a spear, two scrolled arms along
## x with a hexagonal lantern hanging from each, and a banner (`picture`, a drawn texture) on both sides
## of the pole. One light under it. `flame` is the lanterns' glow.
func scroll_lamp(at: Vector3, picture: Material, flame: Material) -> void:
	var bronze: Material = w.material("plain", BRONZE)
	piece(Vector3(0.44, 0.05, 0.44), at + Vector3(0, 0.02, 0), w.material("concrete", Color("b9b3a6")))
	var foot: Array[Vector3] = [Vector3(0.04, 0.19, 0), Vector3(0.1, 0.19, 0), Vector3(0.14, 0.15, 0), Vector3(0.2, 0.135, 0), Vector3(0.22, 0.13, 1.4), Vector3(1.08, 0.115, 1.4), Vector3(1.1, 0.12, 0),
		Vector3(1.13, 0.145, 0), Vector3(1.17, 0.145, 0), Vector3(1.2, 0.1, 0), Vector3(1.25, 0.12, 0), Vector3(1.32, 0.1, 0), Vector3(1.37, 0.062, 0)]
	turned(at, foot, bronze, 10, 30)
	if not w._materials.has("scroll_iron"):
		w._materials["scroll_iron"] = [_scroll_iron(), _lantern_glass()]
	mesh(w._materials["scroll_iron"][0], at, bronze)
	mesh(w._materials["scroll_iron"][1], at, flame)
	var white: Material = w.material("plain", Color("f1ede1"))
	for side in [-1.0, 1.0]:
		piece(Vector3(0.72, 1.32, 0.016), at + Vector3(0, 3.2, side * 0.085), white)
		var sheet := QuadMesh.new()
		sheet.size = Vector2(0.7, 1.3)
		mesh(sheet, at + Vector3(0, 3.2, side * 0.096), picture, Basis(Vector3.UP, 0.0 if side > 0.0 else PI))
	var light := SpotLight3D.new()
	light.light_color = Color("ffe2b0")
	light.light_energy = 3.2
	light.spot_range = 9.0
	light.spot_angle = 62.0
	light.spot_angle_attenuation = 0.8
	light.rotation = Vector3(-PI / 2.0, 0, 0)
	w._lamp(light, frame * (at + Vector3(0, 4.2, 0)))

const LANTERN := Vector2(0.78, 4.06)

## The lamppost's pole, spear, arms and lantern frames as one mesh, drawn once and used by them all.
func _scroll_iron() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dark := BRONZE.darkened(0.25)
	var part := func(a: Vector3, b: Vector3, low: float, high: float) -> void: _tube(tool, a, b, low, high, dark, BRONZE)
	part.call(Vector3(0, 1.35, 0), Vector3(0, 4.62, 0), 0.058, 0.046)
	for ring_at in [[1.75, 0.075], [2.5, 0.066], [3.9, 0.066], [4.6, 0.075]]:
		part.call(Vector3(0, ring_at[0] - 0.035, 0), Vector3(0, ring_at[0] + 0.035, 0), ring_at[1], ring_at[1])
	for step in [[4.64, 0.03, 4.72, 0.075], [4.72, 0.075, 4.8, 0.03], [4.8, 0.03, 4.86, 0.052], [4.86, 0.052, 5.08, 0.004]]: # the spear
		part.call(Vector3(0, step[0], 0), Vector3(0, step[2], 0), step[1], step[3])
	for y in [2.52, 3.88]: # the banner's rails
		for z in [-0.085, 0.085]:
			part.call(Vector3(-0.39, y, z), Vector3(0.39, y, z), 0.014, 0.014)
	for side in [-1.0, 1.0]:
		# The arm: a big curl up from the pole, over, and down to the hook; small curls inside it.
		for curl in [[Vector2(0.4, 4.36), 0.39, PI, -0.12 * PI, 0.022, 0.024, 14], [Vector2(0.62, 4.3), 0.16, -0.1 * PI, -1.35 * PI, 0.016, 0.011, 10], [Vector2(0.22, 4.3), 0.13, 0.9 * PI, -0.7 * PI, 0.014, 0.009, 10], [Vector2(0.17, 4.62), 0.09, -0.6 * PI, 1.0 * PI, 0.013, 0.008, 8]]:
			var middle: Vector2 = curl[0]
			var before := Vector3.ZERO
			for k in int(curl[6]) + 1:
				var t: float = float(k) / float(curl[6])
				var a: float = lerpf(curl[2], curl[3], t)
				var r: float = curl[1] * (1.0 if curl[6] == 14 else 1.0 - 0.6 * t)
				var next := Vector3(side * (middle.x + cos(a) * r), middle.y + sin(a) * r, 0)
				if k > 0:
					part.call(before, next, lerpf(curl[4], curl[5], t), lerpf(curl[4], curl[5], t))
				before = next
		var hang := Vector3(side * LANTERN.x, LANTERN.y, 0)
		part.call(hang + Vector3(0, 0.18, 0), hang + Vector3(0, 0.02, 0), 0.012, 0.012)
		for step in [[0.04, 0.02, 0.0, 0.045], [0.0, 0.045, -0.07, 0.12], [-0.07, 0.15, -0.09, 0.15], [-0.36, 0.085, -0.385, 0.085], [-0.385, 0.07, -0.44, 0.02], [-0.44, 0.02, -0.5, 0.006]]:
			part.call(hang + Vector3(0, step[0], 0), hang + Vector3(0, step[2], 0), step[1], step[3])
		for k in 6:
			var way := Vector3(cos(TAU * k / 6.0), 0, sin(TAU * k / 6.0))
			part.call(hang + way * 0.128 + Vector3(0, -0.08, 0), hang + way * 0.078 + Vector3(0, -0.37, 0), 0.011, 0.011)
	return w.commit(tool)

func _lantern_glass() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1.0, 1.0]:
		_tube(tool, Vector3(side * LANTERN.x, LANTERN.y - 0.36, 0), Vector3(side * LANTERN.x, LANTERN.y - 0.085, 0), 0.07, 0.116, Color.WHITE, Color.WHITE)
	return w.commit(tool)

## A tall steel flagpole on a tapered concrete foot, a cap ball and a cleat with its rope.
func steel_pole(at: Vector3, height: float) -> void:
	var steel: Material = w.material("plain", Color("cfd1cc"))
	taper(Vector2(at.x, at.z), at.y - 0.05, at.y + 0.46, 0.19, 0.12, w.material("concrete", Color("cfcabd")))
	cylinder(0.062, height * 0.5, at + Vector3(0, 0.44 + height * 0.25, 0), steel, 10, 0.055)
	cylinder(0.048, height * 0.5 - 0.44, at + Vector3(0, height * 0.75 + 0.22, 0), steel, 10, 0.034)
	cylinder(0.068, 0.07, at + Vector3(0, 0.44 + height * 0.5, 0), w.material("plain", Color("a9aca8")), 10)
	var cap := SphereMesh.new()
	cap.radius = 0.06
	cap.height = 0.12
	cap.radial_segments = 8
	cap.rings = 4
	mesh(cap, at + Vector3(0, height + 0.05, 0), w.material("plain", Color("b9bbb6")))
	piece(Vector3(0.03, 0.14, 0.04), at + Vector3(0.07, 1.35, 0), w.material("plain", Color("8b8e8a")))

const BIN_COLORS: Array[Color] = [Color("f0ae12"), Color("33449a"), Color("1f6e58")]

## Three tall bins side by side along x (yellow, blue, green), a round hole in each lid, standing in an
## iron frame.
func bins(at: Vector3) -> void:
	var hole: Material = w.material("plain", Color("1c1d1e"))
	for k in 3:
		var x := at.x + (k - 1) * 0.5
		var tone := BIN_COLORS[k]
		var body: Material = w.material("plain", tone)
		taper(Vector2(x, at.z), at.y + 0.05, at.y + 0.94, 0.2, 0.215, body)
		piece(Vector3(0.47, 0.11, 0.47), Vector3(x, at.y + 0.985, at.z), w.material("plain", tone.lightened(0.07)))
		cylinder(0.165, 0.014, Vector3(x, at.y + 1.045, at.z), w.material("plain", tone.darkened(0.25)), 14)
		cylinder(0.135, 0.016, Vector3(x, at.y + 1.05, at.z), hole, 14)
		for side in [-1.0, 1.0]: # the label
			piece(Vector3(0.2, 0.26, 0.012), Vector3(x, at.y + 0.68, at.z + side * 0.2125), w.material("plain", tone.lerp(Color("f3efe2"), 0.62)))
	for z in [-0.29, 0.29]:
		for x in [-0.8, 0.8]:
			bar(at + Vector3(x, 0.0, z), at + Vector3(x, 0.56, z), 0.02)
		for y in [0.04, 0.56]:
			bar(at + Vector3(-0.8, y, z), at + Vector3(0.8, y, z), 0.018)
	for x in [-0.8, 0.8]:
		for y in [0.04, 0.56]:
			bar(at + Vector3(x, y, -0.29), at + Vector3(x, y, 0.29), 0.018)

## Thin streams of water in arcs, each [from, to, height over the first]: threads that break into beads.
## One draw.
func streams(arcs: Array) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_normal(Vector3.UP)
	for i in arcs.size():
		var from: Vector3 = arcs[i][0]
		var to: Vector3 = arcs[i][1]
		var high: float = arcs[i][2]
		var side := (to - from).cross(Vector3.UP).normalized()
		var gone := 0.0
		var before := from
		for k in 14:
			var t0 := k / 14.0
			var t1 := (k + 1) / 14.0
			var next := from.lerp(to, t1) + Vector3(0, 4.0 * high * t1 * (1.0 - t1), 0)
			var long := before.distance_to(next)
			var lift := (next - before).cross(side).normalized()
			for wide in [side * 0.016, lift * 0.016]:
				for corner in [[before - wide, 0.0, gone, t0], [next + wide, 1.0, gone + long, t1], [before + wide, 1.0, gone, t0], [before - wide, 0.0, gone, t0], [next - wide, 0.0, gone + long, t1], [next + wide, 1.0, gone + long, t1]]:
					tool.set_uv(Vector2(corner[1], corner[2]))
					tool.set_color(Color(fmod(i * 0.381966, 1.0), corner[3], 0.0))
					tool.add_vertex(corner[0])
			gone += long
			before = next
	var made := ShaderMaterial.new()
	made.shader = STREAM_SHADER
	var threads := mesh(w.commit(tool), Vector3.ZERO, made)
	threads.name = "Streams"
	threads.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## A low black bollard light: a tapering post, the amber lens under its cap, lit at night (it glows; no
## light of its own, so a row of them costs nothing).
func bollard(at: Vector3, height := 0.72) -> void:
	var black: Material = w.material("plain", Color("26282a"))
	cylinder(0.12, 0.05, at + Vector3(0, 0.025, 0), black, 10)
	cylinder(0.1, height - 0.18, at + Vector3(0, (height - 0.18) / 2.0, 0), black, 10, 0.09)
	cylinder(0.078, 0.1, at + Vector3(0, height - 0.13, 0), w.glow(Color("f0cf86"), 0.12, 2.2), 10)
	for k in 4:
		var a := TAU * k / 4.0 + 0.4
		piece(Vector3(0.02, 0.1, 0.02), at + Vector3(cos(a) * 0.085, height - 0.13, sin(a) * 0.085), black)
	cylinder(0.105, 0.05, at + Vector3(0, height - 0.055, 0), black, 10, 0.085)
	cylinder(0.085, 0.03, at + Vector3(0, height - 0.015, 0), black, 10, 0.03)

## A square bollard lamp: a grey post, a pale lens under a flat cap, lit at night.
func square_bollard(at: Vector3, height := 0.9, body := Color("70777a")) -> void:
	var grey: Material = w.material("plain", body)
	piece(Vector3(0.26, 0.05, 0.26), at + Vector3(0, 0.005, 0), w.material("concrete", Color("cfccc2")))
	piece(Vector3(0.18, height - 0.26, 0.18), at + Vector3(0, (height - 0.26) / 2.0, 0), grey)
	piece(Vector3(0.155, 0.2, 0.155), at + Vector3(0, height - 0.16, 0), w.glow(Color("f2e2b4"), 0.14, 2.0))
	for x: float in [-0.08, 0.08]:
		for z: float in [-0.08, 0.08]:
			piece(Vector3(0.022, 0.21, 0.022), at + Vector3(x, height - 0.16, z), grey)
	piece(Vector3(0.21, 0.06, 0.21), at + Vector3(0, height - 0.03, 0), grey)

## A picnic shed with its middle on the ground at `at`: a hipped roof of green ribbed sheet with a deep ribbed fascia on
## four posts, braces under it, below it a table with a bench along each side.
func picnic_shed(at: Vector3, half := 1.55, eave := 2.25) -> void:
	var green: Material = w.material("plain", Color("2f7a55"))
	var dark: Material = w.material("plain", Color("23593f"))
	var pale: Material = w.material("plain", Color("4b9a70"))
	var rust: Material = w.material("plain", Color("7a5a3c"))
	var foot: Material = w.material("concrete", Color("c9c4b6"))
	var sheet := covering("ribbed", Color("4d9a72"))
	var top := at + Vector3(0, eave + 0.78, 0)
	for k in 4:
		var a := TAU * k / 4.0
		var spin := Basis(Vector3.UP, a)
		roof_face([at + spin * Vector3(-half, eave + 0.06, half), at + spin * Vector3(half, eave + 0.06, half), top], sheet)
		piece(Vector3(half * 2.0 + 0.04, 0.26, 0.05), at + spin * Vector3(0, eave - 0.04, half), green, a)
		piece(Vector3(half * 2.0 + 0.1, 0.05, 0.08), at + spin * Vector3(0, eave + 0.1, half), pale, a)
		piece(Vector3(half * 2.0 + 0.06, 0.025, 0.07), at + spin * Vector3(0, eave - 0.165, half), dark, a)
		# Its sheets' ribs, up the roof and down the fascia, the overlaps between them darker.
		var slope := Vector3(0, 0.72, -half).normalized()
		for q in range(-7, 8):
			var x := q * half / 7.6
			var run := (1.0 - absf(x) / half) * Vector2(0.72, half).length() - 0.04
			if run > 0.1:
				var from := at + spin * Vector3(x, eave + 0.085, half)
				bar(from, from + spin * slope * run, 0.016, pale if q % 3 else dark)
			piece(Vector3(0.03, 0.21, 0.02), at + spin * Vector3(x, eave - 0.035, half + 0.03), pale if q % 3 else dark, a)
		var way := top - (at + spin * Vector3(half, eave + 0.1, half))
		piece(Vector3(0.12, 0.05, way.length()), at + spin * Vector3(half, eave + 0.1, half) + way * 0.5 + Vector3(0, 0.03, 0), dark, atan2(way.x, way.z), -asin(way.normalized().y))
		var post := spin * Vector3(half - 0.2, 0, half - 0.2)
		piece(Vector3(0.085, eave, 0.085), at + post + Vector3(0, eave / 2.0, 0), green, a)
		piece(Vector3(0.092, 0.1, 0.092), at + post + Vector3(0, 0.12, 0), rust, a)
		piece(Vector3(0.24, 0.1, 0.24), at + post + Vector3(0, 0.02, 0), foot, a)
		# Braces from the post to the beam between two posts, and the beam.
		var next := Basis(Vector3.UP, a + PI / 2.0) * Vector3(half - 0.2, 0, half - 0.2)
		bar(at + post + Vector3(0, eave - 0.2, 0), at + next + Vector3(0, eave - 0.2, 0), 0.03, green)
		for end: Array in [[post, next], [next, post]]:
			var along: Vector3 = ((end[1] as Vector3) - end[0]).normalized()
			bar(at + end[0] + Vector3(0, eave - 0.62, 0), at + end[0] + along * 0.42 + Vector3(0, eave - 0.2, 0), 0.02, green)
		# A bench along this side of three planks, on two legs with a foot between them.
		for z: float in [0.72, 0.82, 0.92]:
			piece(Vector3(1.05, 0.045, 0.085), at + spin * Vector3(0, 0.45, z), green if z != 0.82 else pale, a)
		for x: float in [-0.4, 0.4]:
			piece(Vector3(0.05, 0.42, 0.05), at + spin * Vector3(x, 0.215, 0.82), dark, a)
			piece(Vector3(0.05, 0.04, 0.3), at + spin * Vector3(x, 0.03, 0.82), dark, a)
		piece(Vector3(0.8, 0.035, 0.035), at + spin * Vector3(0, 0.2, 0.82), dark, a)
		bar(at + Vector3(0, 0.18, 0), at + spin * Vector3(0, 0.2, 0.82), 0.02, dark)
	piece(Vector3(half * 2.0 - 0.1, 0.03, half * 2.0 - 0.1), at + Vector3(0, eave + 0.03, 0), dark)
	cylinder(0.07, 0.12, top + Vector3(0, 0.04, 0), pale, 8, 0.02)
	for q in 5:
		piece(Vector3(1.0, 0.045, 0.185), at + Vector3(0, 0.76, (q - 2) * 0.2), green if q % 2 else pale)
	piece(Vector3(0.12, 0.74, 0.12), at + Vector3(0, 0.37, 0), dark)
	piece(Vector3(0.6, 0.04, 0.6), at + Vector3(0, 0.02, 0), dark)

## A string of bulbs hung from a to b, `sag` deep in the middle: a thin wire, orange sockets about `step` apart, their
## bulbs lit at night.
func bulbs(a: Vector3, b: Vector3, sag: float, step := 0.75) -> void:
	var count := maxi(3, roundi(a.distance_to(b) / step))
	var socket: Material = w.material("plain", Color("d9742a"))
	var bulb: Material = w.glow(Color("ffe2a6"), 0.1, 2.6)
	var before := a
	for k in range(1, count + 1):
		var t := float(k) / count
		var at := a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
		bar(before, at, 0.011, w.material("plain", Color("2c2e2f")))
		if k < count:
			piece(Vector3(0.05, 0.08, 0.05), at - Vector3(0, 0.04, 0), socket)
			piece(Vector3(0.075, 0.09, 0.075), at - Vector3(0, 0.12, 0), bulb)
		before = at

## A banner hanging from a short bar on its own pole: the pole's foot at `at`, its bar `height` up and along
## `across`, the cloth `size` (across, down). `picture` is its face turned on its side (its rows run along
## `across`, its columns down from the bar); the wind plays with it (shaders/flag.gdshader).
func banner(at: Vector3, height: float, across: Vector3, size: Vector2, picture: Image) -> void:
	var steel: Material = w.material("plain", Color("c9cccb"))
	cylinder(0.034, height, at + Vector3(0, height / 2.0, 0), steel, 8)
	cylinder(0.11, 0.08, at + Vector3(0, 0.04, 0), w.material("concrete", Color("cfccc2")), 10)
	bar(at + Vector3(0, height, 0) - across * size.x / 2.0, at + Vector3(0, height, 0) + across * size.x / 2.0, 0.02, steel)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_normal(Vector3.BACK)
	for i in 14:
		for corner: Vector2 in [Vector2(0, 0), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0), Vector2(0, 1), Vector2(1, 1)]:
			var uv := Vector2((i + corner.x) / 14.0, corner.y)
			tool.set_uv(uv)
			tool.add_vertex(Vector3(uv.x * size.y, -uv.y * size.x, 0))
	var made := ShaderMaterial.new()
	made.shader = FLAG_SHADER
	made.set_shader_parameter("picture", ImageTexture.create_from_image(picture))
	made.set_shader_parameter("length_m", size.y)
	made.set_shader_parameter("hangs", 1.0)
	var out := Vector3.DOWN.cross(-across)
	var hung := mesh(w.commit(tool), at + Vector3(0, height - 0.03, 0) - across * size.x / 2.0 + out * 0.06, made, Basis(Vector3.DOWN, -across, out))
	hung.name = "Flag"
	hung.extra_cull_margin = 0.5
	hung.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED

# --- What the weather leaves, what is written -------------------------------------------------

## The kinds of stains(): black runs down from an edge, damp climbing up from a foot, blotches over a flat top.
enum Stain {RUNS, DAMP, BLOTCHES}

## Rain's marks on pale walls and roofs, many strips in one draw. Each is [a line of points along the edge, the way down
## from it (or the lower line, a point to each), its strength 0 to 1, its kind, how far it reaches (m; the strip's own
## depth when left out)]. The strips lie right on their wall: the shader lifts them (shaders/stains.gdshader).
func stains(strips: Array) -> void:
	var made := ShaderMaterial.new()
	made.shader = STAIN_SHADER
	made.set_shader_parameter("clouds", _random_values())
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_normal(Vector3.UP)
	for strip: Array in strips:
		var top: PackedVector3Array = strip[0]
		var low := PackedVector3Array()
		for i in top.size():
			low.append(top[i] + strip[1] if strip[1] is Vector3 else strip[1][i])
		var kind: int = strip[3]
		var reach: float = strip[4] if strip.size() > 4 else top[0].distance_to(low[0])
		tool.set_color(Color(strip[2], kind / 2.0, minf(reach / 8.0, 1.0)))
		var along := fposmod(top[0].x * 7.3 + top[0].z * 3.1 + top[0].y * 5.7, 97.0) # (so that no two begin alike)
		for i in top.size() - 1:
			var next := along + top[i].distance_to(top[i + 1])
			var a := top[i].distance_to(low[i])
			var b := top[i + 1].distance_to(low[i + 1])
			var corners := [[top[i], Vector2(along, 0)], [top[i + 1], Vector2(next, 0)], [low[i + 1], Vector2(next, b)], [low[i], Vector2(along, a)]]
			if kind == Stain.DAMP: # (measured from the foot up)
				corners = [[top[i], Vector2(along, a)], [top[i + 1], Vector2(next, b)], [low[i + 1], Vector2(next, 0)], [low[i], Vector2(along, 0)]]
			for k in [0, 1, 2, 0, 2, 3]:
				tool.set_uv(corners[k][1])
				tool.add_vertex(corners[k][0])
			along = next
	mesh(w.commit(tool), Vector3.ZERO, made).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## Small letters for a painted sign, five texels high: one row of the letter to a string.
const SMALL := {
	"A": ["010", "101", "111", "101", "101"], "B": ["110", "101", "110", "101", "110"], "C": ["011", "100", "100", "100", "011"],
	"D": ["110", "101", "101", "101", "110"], "E": ["111", "100", "110", "100", "111"], "F": ["111", "100", "110", "100", "100"],
	"G": ["0111", "1000", "1011", "1001", "0111"], "H": ["101", "101", "111", "101", "101"], "I": ["1", "1", "1", "1", "1"],
	"J": ["001", "001", "001", "101", "010"], "K": ["101", "101", "110", "101", "101"], "L": ["100", "100", "100", "100", "111"],
	"M": ["10001", "11011", "10101", "10001", "10001"], "N": ["1001", "1101", "1011", "1001", "1001"], "O": ["0110", "1001", "1001", "1001", "0110"],
	"P": ["110", "101", "110", "100", "100"], "R": ["110", "101", "110", "101", "101"], "S": ["011", "100", "010", "001", "110"],
	"T": ["111", "010", "010", "010", "010"], "U": ["101", "101", "101", "101", "111"], "V": ["101", "101", "101", "101", "010"],
	"W": ["10001", "10001", "10101", "11011", "10001"], "X": ["101", "101", "010", "101", "101"], "Y": ["101", "101", "010", "010", "010"],
	"Z": ["111", "001", "010", "100", "111"], "0": ["111", "101", "101", "101", "111"], "1": ["01", "11", "01", "01", "01"],
	"2": ["110", "001", "010", "100", "111"], "3": ["110", "001", "010", "001", "110"], "4": ["101", "101", "111", "001", "001"],
	"5": ["111", "100", "110", "001", "110"], "6": ["011", "100", "111", "101", "111"], "7": ["111", "001", "010", "010", "010"],
	"8": ["111", "101", "111", "101", "111"], "9": ["111", "101", "111", "001", "110"], "!": ["1", "1", "1", "0", "1"], ".": ["0", "0", "0", "0", "1"]}

## Writes `text` into a picture in the SMALL letters, its middle at `middle` (texels), each texel `big` wide.
static func write(image: Image, text: String, middle: Vector2i, ink: Color, big := 1) -> void:
	var wide := -1
	for c in text:
		wide += 3 if c == " " else (SMALL[c][0] as String).length() + 1
	var x := middle.x - wide * big / 2
	for c in text:
		if c == " ":
			x += 3 * big
			continue
		var rows: Array = SMALL[c]
		for row in 5:
			for column in (rows[row] as String).length():
				if rows[row][column] == "1":
					image.fill_rect(Rect2i(x + column * big, middle.y + (row * 2 - 5) * big / 2, big, big), ink)
		x += ((rows[0] as String).length() + 1) * big

## A flat picture on a wall or a board: `size` across and up, its middle at `at`, facing z, turned by `spin` and leaning
## back by `tilt`. world.gd's SPRITE_TEXELS texels to a metre look right. It shows from in front only.
func picture(at: Vector3, size: Vector2, image: Image, spin := 0.0, tilt := 0.0) -> MeshInstance3D:
	image.generate_mipmaps()
	var made: StandardMaterial3D = w.material("plain").duplicate()
	made.albedo_texture = ImageTexture.create_from_image(image)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_normal(Vector3.BACK)
	for corner: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
		tool.set_uv(corner)
		tool.add_vertex(Vector3((corner.x - 0.5) * size.x, (0.5 - corner.y) * size.y, 0))
	return mesh(w.commit(tool), at, made, Basis(Vector3.UP, spin) * Basis(Vector3.RIGHT, -tilt))

## A round spot lamp on a short yoke, looking along `aim`: a dark can, its lens lit at night.
func spot_lamp(at: Vector3, aim: Vector3, body := Color("b9bdbb")) -> void:
	var way := aim.normalized()
	var turned_to := Basis(Quaternion(Vector3.UP, way))
	bar(at + Vector3(0, 0.17, 0), at, 0.018, w.material("plain", Color("5d6365")))
	cylinder(0.085, 0.13, at, w.material("plain", body), 10, 0.075, turned_to)
	cylinder(0.075, 0.02, at + way * 0.07, w.glow(Color("fff0cf"), 0.12, 3.0), 10, -1.0, turned_to)

## A swan-neck lamp at `foot`, its bell hanging out along `out`: a black post on a stout foot with
## collars, the neck curling over, a bell-shaped shade with the lamp's pale dish under it, lit at night.
func swan_lamp(foot: Vector3, out: Vector3, height := 4.2, energy := 3.5, reach := 8.0) -> void:
	var tone := Color("2a2d30")
	var black: Material = w.material("plain", tone)
	block(foot.x - 0.17, foot.x + 0.17, foot.y - 0.03, foot.y + 0.06, foot.z - 0.17, foot.z + 0.17, w.material("concrete", Color("a9a59b")))
	cylinder(0.11, 0.3, foot + Vector3(0, 0.2, 0), black, 10, 0.075)
	cylinder(0.062, height * 0.5, foot + Vector3(0, 0.3 + height * 0.25, 0), black, 10)
	for collar in [0.36, 0.3 + height * 0.5]:
		cylinder(0.085, 0.07, foot + Vector3(0, collar, 0), black, 10)
	cylinder(0.046, height * 0.5 - 0.3, foot + Vector3(0, 0.3 + height * 0.75 - 0.15, 0), black, 10)
	var before := foot + Vector3(0, height, 0)
	for k in range(1, 10):
		var a := PI * 1.08 * k / 9.0
		var next := foot + Vector3(0, height, 0) + out * (0.36 - 0.36 * cos(a)) + Vector3(0, 0.36 * sin(a), 0)
		rod(before, next, 0.042, tone)
		before = next
	var bell: Array[Vector3] = [Vector3(0.0, 0.26, 0), Vector3(0.035, 0.265, 0), Vector3(0.09, 0.19, 0), Vector3(0.17, 0.135, 0), Vector3(0.25, 0.1, 0), Vector3(0.3, 0.06, 0), Vector3(0.36, 0.045, 0), Vector3(0.38, 0.0, 0)]
	turned(before + Vector3(0, -0.36, 0), bell, black, 0, 14)
	cylinder(0.215, 0.03, before + Vector3(0, -0.355, 0), w.glow(Color("fff0d2"), 0.1, 3.0), 14, 0.235)
	var light := SpotLight3D.new()
	light.light_color = Color("ffd194")
	light.light_energy = energy
	light.spot_range = reach
	light.spot_angle = 62.0
	light.spot_attenuation = 0.8
	light.rotation = Vector3(-PI / 2.0, 0, 0)
	w._lamp(light, frame * (before + Vector3(0, -0.42, 0)))

## A warm light at night.
func omni(at: Vector3, energy: float, reach: float, color := Color("ffd194")) -> void:
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = energy
	light.omni_range = reach
	light.omni_attenuation = 1.4
	w._lamp(light, frame * at)

## A flag on its pole, flying from `hoist` (its upper corner at the pole) along `way`, `picture` its
## face at the sprites' density: it waves with the wind (shaders/flag.gdshader).
func flag(hoist: Vector3, way: Vector3, length: float, height: float, picture: Image) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_normal(Vector3.BACK)
	for i in 20:
		for corner: Vector2 in [Vector2(0, 0), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0), Vector2(0, 1), Vector2(1, 1)]:
			var uv := Vector2((i + corner.x) / 20.0, corner.y)
			tool.set_uv(uv)
			tool.add_vertex(Vector3(uv.x * length, -uv.y * height, 0))
	var made := ShaderMaterial.new()
	made.shader = FLAG_SHADER
	made.set_shader_parameter("picture", ImageTexture.create_from_image(picture))
	made.set_shader_parameter("length_m", length)
	var flown := mesh(w.commit(tool), hoist, made, Basis(way, Vector3.UP, way.cross(Vector3.UP)))
	flown.name = "Flag"
	flown.extra_cull_margin = 0.5
	flown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED

# --- Plants -----------------------------------------------------------------------------------

## Clipped hedges, each [from, to (x, z), width, height, y of its foot]: small leaves close over a square
## body with rounded edges. One draw for a call's hedges of one colour.
func hedges(rows: Array, seed_value: int, colors: Array[Color] = HEDGE_GREENS) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var spots := []
	var body: Material = w.material("plain", colors[0].lerp(colors[1], 0.5))
	for row in rows:
		var a: Vector2 = row[0]
		var b: Vector2 = row[1]
		var wide: float = row[2]
		var high: float = row[3]
		var foot: float = row[4]
		var length := a.distance_to(b)
		var way := (b - a) / maxf(length, 0.001)
		var across := Vector2(-way.y, way.x)
		var mid := (a + b) / 2.0
		piece(Vector3(wide - 0.3, high - 0.14, length + wide - 0.3), Vector3(mid.x, foot + (high - 0.14) / 2.0, mid.y), body, atan2(way.x, way.y))
		var half := Vector2(wide / 2.0, (length + wide) / 2.0) # across, along
		var put := func(u: float, v: float, y: float, out: Vector3) -> void:
			var at := mid + across * u + way * v
			var normal := Vector3(across.x * out.x + way.x * out.z, out.y, across.y * out.x + way.y * out.z).normalized()
			var spot := Vector3(at.x, foot + y, at.y) - normal * (0.16 + random.randf_range(-0.03, 0.05))
			spots.append([frame * spot, random.randf_range(0.72, 0.95), frame * (spot - normal * 0.9)])
		# Over the top, and round the four sides, on a jittered grid.
		var step := 0.29
		for i in maxi(1, roundi(wide / step)):
			for j in maxi(1, roundi(half.y * 2.0 / step)):
				var u := lerpf(-half.x, half.x, (i + random.randf_range(0.25, 0.75)) / maxi(1, roundi(wide / step)))
				var v := lerpf(-half.y, half.y, (j + random.randf_range(0.25, 0.75)) / maxi(1, roundi(half.y * 2.0 / step)))
				var rim := Vector2(maxf(0.0, absf(u) - half.x + 0.2) * signf(u), maxf(0.0, absf(v) - half.y + 0.2) * signf(v)) * 3.0
				put.call(u, v, high, Vector3(rim.x, 1.0, rim.y))
		var layers := maxi(1, roundi(high / step))
		for k in layers:
			var y := (k + random.randf_range(0.3, 0.7)) * high / layers
			var bent := maxf(0.0, y - high + 0.2) * 2.0
			for j in maxi(1, roundi(half.y * 2.0 / step)):
				var v := lerpf(-half.y, half.y, (j + random.randf_range(0.25, 0.75)) / maxi(1, roundi(half.y * 2.0 / step)))
				put.call(-half.x, v, y, Vector3(-1.0, bent, 0.0))
				put.call(half.x, v, y, Vector3(1.0, bent, 0.0))
			for i in maxi(1, roundi(wide / step)):
				var u := lerpf(-half.x, half.x, (i + random.randf_range(0.25, 0.75)) / maxi(1, roundi(wide / step)))
				put.call(u, -half.y, y, Vector3(0.0, bent, -1.0))
				put.call(u, half.y, y, Vector3(0.0, bent, 1.0))
	w._clusters(spots, 0.5, w._sprig_material(colors, 0.5, 4, 3, 46, seed_value % 2), random)

## Low leafy ground cover at `spots` (their y the soil's): a dense mat of small leaves about 25 cm high,
## a few clusters standing higher. One draw.
func ground_cover(spots: Array[Vector3], seed_value: int, colors: Array[Color] = COVER_GREENS, size := 0.46) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var places := []
	for spot in spots:
		var at := frame * (spot + Vector3(0, random.randf_range(0.02, 0.09), 0))
		places.append([at, random.randf_range(0.8, 1.15), at - Vector3(random.randf_range(-0.6, 0.6), 1.0, random.randf_range(-0.6, 0.6))])
	w._clusters(places, size, w._sprig_material(colors, size, 4, 2, 54, 0), random)

## Points over a flat shape for ground_cover: about `apart` between them, jittered, where `inside`
## (called with Vector2(x, z)) says so.
static func scatter(area: Rect2, y: float, apart: float, seed_value: int, inside: Callable) -> Array[Vector3]:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var spots: Array[Vector3] = []
	for i in ceili(area.size.x / apart):
		for j in ceili(area.size.y / apart):
			var p := area.position + Vector2(i + random.randf(), j + random.randf()) * apart
			if inside.call(p):
				spots.append(Vector3(p.x, y, p.y))
	return spots

## A small tree clipped to a cushion on thin stems, `size` its head (width, height), its foot at `at`.
func clipped_tree(at: Vector3, stem: float, size: Vector2, seed_value: int, colors: Array[Color] = WHITE_TOPS) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	for k in 4:
		var a := TAU * k / 4.0 + random.randf()
		var knee := at + Vector3(cos(a) * 0.07, stem * 0.45, sin(a) * 0.07)
		rod(at + Vector3(cos(a) * 0.03, -0.05, sin(a) * 0.03), knee, 0.03, Color("6b5a49"))
		rod(knee, at + Vector3(cos(a) * size.x * 0.3, stem + size.y * 0.25, sin(a) * size.x * 0.3), 0.022, Color("6b5a49"))
	w._bush(frame * (at + Vector3(0, stem, 0)), Vector3(size.x, size.y, size.x), seed_value, colors)

## Bushes and small trees clipped to balls, each [middle, radius]: close leaves over a round body. A few of
## them on one stem, one over the other, make the boulevard's cloud-pruned trees. One draw.
func balls(places: Array, seed_value: int, colors: Array[Color] = HEDGE_GREENS) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var body: Material = w.material("plain", colors[0].lerp(colors[1], 0.5))
	var spots := []
	for place in places:
		var middle: Vector3 = place[0]
		var radius: float = place[1]
		var count := clampi(roundi(radius * radius * 205.0), 9, 120)
		for i in count:
			var y := 1.0 - 1.75 * (i + 0.5) / count
			var a := i * 2.39996 + random.randf_range(-0.25, 0.25)
			var flat := sqrt(maxf(0.0, 1.0 - y * y))
			var out := Vector3(cos(a) * flat, y, sin(a) * flat)
			spots.append([frame * (middle + out * (radius - 0.12 + random.randf_range(-0.03, 0.03))), random.randf_range(0.78, 1.0), frame * middle])
		var shape := SphereMesh.new()
		shape.radius = maxf(radius - 0.1, 0.08)
		shape.height = shape.radius * 2.0
		shape.radial_segments = 10
		shape.rings = 5
		mesh(shape, middle, body)
	w._clusters(spots, 0.4, w._sprig_material(colors, 0.4, 4, 3, 34, seed_value % 2), random)

## Conifers clipped to cones, each [foot, height, radius at the foot]. One draw.
func cones(places: Array, seed_value: int, colors: Array[Color] = CONIFERS) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var body: Material = w.material("plain", colors[0].lerp(colors[1], 0.5))
	var spots := []
	for place in places:
		var at: Vector3 = place[0]
		var height: float = place[1]
		var radius: float = place[2]
		var count := clampi(roundi(height * radius * 150.0), 24, 140)
		for i in count:
			var t := 1.0 - sqrt(1.0 - (i + 0.3) / count) # (even over the cone's skin)
			var a := i * 2.39996 + random.randf_range(-0.25, 0.25)
			var out := Vector3(cos(a), 0, sin(a)) * maxf(0.03, radius * (1.0 - t) * minf(1.0, 0.72 + t * 6.0) - 0.07)
			spots.append([frame * (at + out + Vector3(0, t * (height - 0.12) + 0.05, 0)), random.randf_range(0.75, 1.0) * lerpf(1.0, 0.72, t), frame * (at + Vector3(0, t * height - radius * 0.5, 0))])
		cylinder(maxf(radius - 0.08, 0.05), height * 0.94, at + Vector3(0, height * 0.47, 0), body, 10, 0.02)
	w._clusters(spots, 0.32, w._sprig_material(colors, 0.32, 3, 3, 30, seed_value % 2), random)

## Young palms, each [foot, height of the stem]: one slim ringed stem, a short green shaft, a crown of a few
## long arching fronds. Stems one mesh, fronds one draw.
func young_palms(places: Array, seed_value: int, colors: Array[Color] = PALM_GREENS) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var fronds: Array = []
	for place in places:
		var at: Vector3 = place[0]
		var height: float = place[1]
		var lean := Vector3(random.randf_range(-0.12, 0.12), 0, random.randf_range(-0.12, 0.12))
		var rings := maxi(3, roundi(height / 0.2))
		for k in rings:
			var low := at + lean * pow(float(k) / rings, 2.0) + Vector3(0, height * k / rings - 0.05, 0)
			var high := at + lean * pow(float(k + 1) / rings, 2.0) + Vector3(0, height * (k + 1) / rings - 0.05, 0)
			var thick := lerpf(0.13, 0.085, float(k) / rings)
			_tube(tool, low, high, thick * 1.1, thick * 0.94, Color("4a4138"), Color("8b8171"))
		var tip := at + lean + Vector3(0, height - 0.05, 0)
		var crown := tip + Vector3(0, 0.42, 0)
		_tube(tool, tip, crown, 0.11, 0.05, colors[3], colors[2])
		var count := 10
		for k in count:
			var t := float(k) / (count - 1)
			var tilt := lerpf(0.85, -0.3, pow(t, 0.8)) + random.randf_range(-0.12, 0.12)
			var basis := Basis(Vector3.UP, k * 2.39996 + random.randf_range(-0.25, 0.25)) * Basis(Vector3.RIGHT, -tilt) * Basis(Vector3.BACK, random.randf_range(-0.3, 0.3))
			fronds.append([frame * Transform3D(basis.scaled(Vector3.ONE * random.randf_range(0.46, 0.56)), crown - Vector3(0, 0.06, 0)), Vector3(0, -0.6, 0)])
	mesh(w.commit(tool), Vector3.ZERO, _tinted()).name = "PalmStems"
	_crowns(fronds, colors)

## A cloud-pruned tree about `height` tall: a crooked stem and three to five balls, the biggest lowest; its
## balls go to `into` for one call of balls().
func cloud_tree(at: Vector3, height: float, seed_value: int, into: Array) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var count := 3 + seed_value % 3
	var before := at
	for k in count:
		var t := (k + 0.5) / count
		var radius := height * lerpf(0.29, 0.17, t) * random.randf_range(0.92, 1.08)
		var a := random.randf() * TAU
		var off := height * (0.15 if k % 2 == 0 else 0.2) * (1.0 if k < count - 1 else 0.3)
		var middle := at + Vector3(cos(a) * off, lerpf(height * 0.27, height - radius, t * 1.12 - 0.06), sin(a) * off)
		rod(before, middle, 0.04 * (1.0 - t * 0.5), Color("5f5546"))
		into.append([middle, radius])
		before = Vector3(at.x, middle.y, at.z).lerp(middle, 0.4)

## Bougainvilleas, each [foot, size]: a few thin arching twigs, thin leaves along them and bright bracts at
## their ends, small leaves trailing over the edge of what they stand in. One draw for the leaves, one for
## the bracts.
func bougainvilleas(places: Array, seed_value: int) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var leaves := []
	var bracts := []
	for place in places:
		var at: Vector3 = place[0]
		var size: float = place[1]
		var heart := frame * (at + Vector3(0, size * 0.1, 0))
		var twigs := 7
		for k in twigs:
			var a := TAU * k / twigs + random.randf_range(-0.4, 0.4)
			var out := Vector3(cos(a), 0, sin(a)) * size
			var p1 := at + out * 0.12 + Vector3(0, size * random.randf_range(0.28, 0.42), 0)
			var p2 := p1 + out * random.randf_range(0.14, 0.26) + Vector3(0, size * random.randf_range(0.16, 0.42), 0)
			var p3 := p2 + out * random.randf_range(0.16, 0.3) + Vector3(0, size * random.randf_range(-0.2, 0.08), 0)
			var points: Array[Vector3] = [frame * at, frame * p1, frame * p2, frame * p3]
			var radii: Array[float] = [0.022 * size, 0.016 * size, 0.01 * size, 0.005 * size]
			w._limb(tool, points, radii, 5)
			for spot in [p1, p1.lerp(p2, 0.5), p2, p2.lerp(p3, 0.5)]:
				leaves.append([frame * (spot + Vector3(random.randf_range(-0.05, 0.05), 0.02, random.randf_range(-0.05, 0.05))), random.randf_range(0.6, 0.95), heart])
			if k % 3 < 2:
				for spot in [p2.lerp(p3, 0.35), p3]:
					bracts.append([frame * spot, random.randf_range(0.55, 0.95), heart])
		for k in 14:
			var a := TAU * k / 14.0 + random.randf_range(-0.2, 0.2)
			var out := Vector3(cos(a), 0, sin(a)) * size * random.randf_range(0.42, 0.54)
			leaves.append([frame * (at + out + Vector3(0, random.randf_range(-0.16, 0.05) * size, 0)), random.randf_range(0.6, 0.9), heart])
	mesh(w.commit(tool), Vector3.ZERO, w.material("plain", Color("6d5a45"))).transform = Transform3D.IDENTITY
	w._clusters(leaves, 0.36, w._sprig_material(VINE_GREENS, 0.36, 3, 3, 20), random)
	w._clusters(bracts, 0.34, w._sprig_material(PINKS, 0.34, 3, 3, 17, 1), random)

## Ivy hanging in curtains, each [from, to, shortest, longest]: strands of small leaves falling from a line in the
## air (a truss, a wall's top), long and short by turns, thinner towards their ends. One draw for all of them.
func ivy(rows: Array, seed_value: int, colors: Array[Color] = IVY_GREENS) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var spots := []
	for row in rows:
		var a: Vector3 = row[0]
		var b: Vector3 = row[1]
		var length := a.distance_to(b)
		var side := (b - a).cross(Vector3.UP).normalized()
		var strands := maxi(3, roundi(length / 0.33))
		var phase := random.randf() * TAU
		for s in strands:
			var t := (s + random.randf_range(0.2, 0.8)) / strands
			var wave := 0.5 + 0.5 * sin(t * length * 0.85 + phase)
			var hang := lerpf(row[2], row[3], clampf(wave * 0.7 + random.randf_range(-0.1, 0.4), 0.0, 1.0))
			var y := random.randf_range(0.0, 0.2)
			while y < hang:
				var thin := y / hang
				var off := random.randf_range(-0.26, 0.26) * (1.0 - thin * 0.6)
				var at := a.lerp(b, t) + side * off + Vector3(0, -y, 0) + (b - a).normalized() * random.randf_range(-0.12, 0.12)
				spots.append([frame * at, random.randf_range(0.78, 1.1) * (1.0 - 0.35 * thin), frame * (at - side * signf(off) * 0.7 - Vector3(0, 0.6, 0))])
				y += random.randf_range(0.3, 0.42)
	w._clusters(spots, 0.6, w._sprig_material(colors, 0.6, 5, 4, 44, 1), random)

## Lady palms (rhapis) for planters and pots, each [foot, height]: thin canes close together, fans of a few
## broad dark fingers all the way up them. Canes one mesh, fans one draw.
func lady_palms(places: Array, seed_value: int, colors: Array[Color] = LADY_GREENS) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var fans := []
	for place in places:
		var at: Vector3 = place[0]
		var height: float = place[1]
		for s in 4:
			var a := TAU * s / 4.0 + random.randf_range(-0.5, 0.5)
			var out := Vector3(cos(a), 0, sin(a))
			var tall := height * (random.randf_range(0.5, 0.7) if s % 2 else random.randf_range(0.78, 1.0))
			var foot := at + out * random.randf_range(0.03, 0.12)
			var tip := foot + out * tall * 0.16 + Vector3(0, tall - 0.12, 0)
			_tube(tool, foot, tip, 0.013, 0.01, Color("3f3a28"), Color("5d6b38"))
			for k in 3:
				var way := a + (k - 1) * 1.9 + random.randf_range(-0.4, 0.4)
				var leaf := foot.lerp(tip, 1.0 - 0.27 * k) + Vector3(cos(way), 0.0, sin(way)) * (0.05 + 0.1 * k)
				fans.append([frame * leaf, random.randf_range(0.8, 1.15), frame * (at + Vector3(0, height * 0.3, 0))])
	mesh(w.commit(tool), Vector3.ZERO, _tinted())
	w._clusters(fans, FAN, _fan_material(colors), random)

const FAN := 0.62 ## a lady palm's fan, across

## Four fans in one picture (2 x 2) for _clusters: seven to nine blunt fingers from one point, folded along
## the middle (a lit half and a dark one).
func _fan_material(colors: Array[Color]) -> ShaderMaterial:
	var key := "fan" + colors[2].to_html()
	if w._sprigs.has(key):
		return w._sprigs[key]
	var cell := roundi(FAN * w.SPRITE_TEXELS)
	var image := Image.create(cell * 2, cell * 2, false, Image.FORMAT_RGBA8)
	var random := RandomNumberGenerator.new()
	random.seed = 9120
	for fan in 4:
		var middle := (Vector2(fan % 2, fan / 2) + Vector2(0.5, 0.55)) * cell
		var fingers := 7 + fan % 3
		for i in fingers:
			var a := -PI / 2.0 + (float(i) / (fingers - 1) - 0.5) * 4.9 + random.randf_range(-0.1, 0.1)
			var way := Vector2.from_angle(a)
			var side := way.orthogonal()
			var long := cell * random.randf_range(0.36, 0.47)
			var tone := clampi(roundi(1.6 - way.y * 1.3 + random.randf_range(-0.6, 0.6)), 0, 3)
			for step in ceili(long * 2.0):
				var s := step / (long * 2.0)
				var half := 1.7 * clampf(sin(PI * (0.1 + s * 0.8)) * 1.3, 0.35, 1.0)
				for d in range(-4, 5):
					var off := d * 0.5
					if absf(off) > half:
						continue
					var p := Vector2i(middle + way * s * long + side * off + Vector2(0, s * s * 2.5))
					if p.x > fan % 2 * cell and p.x < (fan % 2 + 1) * cell - 1 and p.y > fan / 2 * cell and p.y < (fan / 2 + 1) * cell - 1:
						image.set_pixelv(p, colors[mini(tone + (1 if off * side.y < 0.0 else 0), 4)])
	image.generate_mipmaps()
	var made: ShaderMaterial = w._foliage(image, 7, Vector3.ZERO)
	made.set_shader_parameter("lumps", 0.8)
	made.set_shader_parameter("edge_fade", Vector2(0.5, 0.25))
	made.set_shader_parameter("sway", 0.02)
	w._sprigs[key] = made
	return made

## Clumps of slender palms (arecas, MacArthur palms), each [foot, height]: ringed stems leaning out of one
## foot, each under a few arching fronds of its own. Stems one mesh, fronds one draw.
func clump_palms(places: Array, seed_value: int, colors: Array[Color] = ARECA_GREENS, stem := Color("a7a045"), stems := 6) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var fronds: Array = []
	for place in places:
		var at: Vector3 = place[0]
		var height: float = place[1]
		for s in stems:
			var a := TAU * s / stems + random.randf_range(-0.35, 0.35)
			var out := Vector3(cos(a), 0, sin(a))
			var tall := height * (random.randf_range(0.22, 0.4) if s % 2 else random.randf_range(0.46, 0.6))
			var foot := at + out * random.randf_range(0.03, 0.09) * sqrt(height)
			var tip := foot + out * tall * random.randf_range(0.1, 0.24) + Vector3(0, tall, 0)
			var thick := 0.016 + height * 0.007
			var rings := maxi(2, roundi(tall / 0.24))
			for k in rings:
				_tube(tool, foot.lerp(tip, float(k) / rings), foot.lerp(tip, float(k + 1) / rings), thick * 1.12, thick * 0.92, stem.darkened(0.32), stem)
			var crown := tip + (tip - foot).normalized() * height * 0.09
			_tube(tool, tip, crown, thick * 1.35, thick * 0.6, colors[2], colors[3])
			var long := random.randf_range(0.115, 0.15) * height / (1.0 + height * 0.06) + 0.12
			for k in 6:
				var t := k / 5.0
				var tilt := lerpf(0.95, -0.4, pow(t, 0.85)) + random.randf_range(-0.12, 0.12)
				# (more of them out over the clump's side than back into its middle)
				var way := a + (k * 2.39996 if k % 2 == 0 else random.randf_range(-1.1, 1.1))
				var basis := Basis(Vector3.UP, PI / 2.0 - way) * Basis(Vector3.RIGHT, -tilt) * Basis(Vector3.BACK, random.randf_range(-0.4, 0.4))
				fronds.append([frame * Transform3D(basis.scaled(Vector3.ONE * long * random.randf_range(0.88, 1.12)), crown), Vector3(0, -height * 0.18, 0)])
	mesh(w.commit(tool), Vector3.ZERO, _tinted()).name = "PalmStems"
	_crowns(fronds, colors)

const FROND := Vector2(1.3, 3.7) ## a frond's drawn width and length

const BAMBOO_GREENS: Array[Color] = [Color("3d5a27"), Color("547431"), Color("6d8f39"), Color("8aa948"), Color("adc25c")]

## A clump of bamboo `radius` across at its foot, up to 9 m tall: culms that lean out, small-leaved sprays up their
## upper two thirds. As with the trees only a few large cards cast its shade (world.gd _shade_layers).
func bamboo(at: Vector3, radius: float, seed_value: int) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var straw: Array[Material] = [w.material("plain", Color("b8a95f")), w.material("plain", Color("a59b52")), w.material("plain", Color("8f9a4d"))]
	var spots := []
	for i in roundi(radius * 20.0):
		var a := random.randf() * TAU
		var r := sqrt(random.randf()) * radius
		var out := Vector3(cos(a), 0, sin(a))
		var foot := at + out * r
		var top := foot + Vector3(0, random.randf_range(6.5, 9.3), 0) + out * (0.4 + r / radius * 1.4) + Vector3(random.randf_range(-0.3, 0.3), 0, random.randf_range(-0.3, 0.3))
		bar(foot, top, 0.042, straw[i % 3])
		for k in 6:
			var t := 0.34 + k * 0.125 + random.randf_range(-0.05, 0.05)
			var spot := foot.lerp(top, t) + out * random.randf_range(0.1, 0.7) - Vector3(0, 0.05 * k, 0)
			spots.append([spot, random.randf_range(0.62, 1.05) * (1.0 - 0.1 * absf(k - 2.0)), at + Vector3(0, 4.6, 0)])
	w._clusters(spots, 1.3, w._sprig_material(BAMBOO_GREENS, 1.3, 11, 2, 96, seed_value % 3), random)
	var pads := []
	for k in 6:
		var a := TAU * k / 6.0 + random.randf_range(-0.4, 0.4)
		var y := 3.4 + 0.95 * k
		pads.append([at + Vector3(cos(a) * radius * 0.55, y, sin(a) * radius * 0.55), radius * 0.62 + 0.1 * y])
	w._shade_layers(pads, BAMBOO_GREENS, random)

## Royal palms, each [foot, height]: a straight ringed trunk, dark with moss below and pale above, wound
## round with white rope from knee height up (`rope`), the smooth green shaft of the crown, and long
## fronds that arch out and hang, their leaflets drawn one by one. All their crowns are one draw.
func royal_palms(places: Array, seed_value: int, rope := true) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var fronds: Array = [] # [transform, to the crown's middle]
	for i in places.size():
		var at: Vector3 = places[i][0]
		var height: float = places[i][1]
		var lean := Vector3(random.randf_range(-0.16, 0.16), 0, random.randf_range(-0.16, 0.16))
		var axis := func(y: float) -> Vector3: return at + lean * pow(y / height, 2.0) + Vector3(0, y, 0)
		var thick := func(y: float) -> float:
			return 0.175 + 0.13 * exp(-y * 2.2) + 0.025 * sin(PI * clampf(y / height, 0.0, 1.0)) - 0.05 * smoothstep(0.75, 1.0, y / height)
		var y := -0.1
		var shade := 0.0
		while y < height:
			var next := minf(y + random.randf_range(0.28, 0.5), height)
			shade = random.randf_range(-0.05, 0.05)
			var tone := Color("5b5146").lerp(Color("aaa295"), smoothstep(1.0, height * 0.62, y))
			_tube(tool, axis.call(y), axis.call(next), float(thick.call(y)) + 0.012, thick.call(next), tone.lightened(shade) if shade > 0.0 else tone.darkened(-shade), tone)
			y = next
		if rope:
			_rope(tool, axis, thick, 0.9, minf(4.6, height * 0.5), random.randf_range(0.25, 0.33))
		# The crown's shaft: smooth green, a little swollen at its foot.
		var shaft := 1.35
		var rings := [[0.0, 0.17, "7d8a55"], [0.22, 0.2, "6f8f4c"], [0.7, 0.175, "5f8742"], [shaft, 0.11, "4d7236"]]
		for k in rings.size() - 1:
			_tube(tool, axis.call(height + float(rings[k][0])), axis.call(height + float(rings[k + 1][0])), rings[k][1], rings[k + 1][1], Color(rings[k][2]), Color(rings[k + 1][2]))
		var crown: Vector3 = axis.call(height + shaft - 0.12)
		var count := 17
		for k in count:
			# From the upright spear in the middle out to the old fronds hanging by the shaft.
			var t := float(k) / (count - 1)
			var tilt := lerpf(0.72, -0.95, pow(t, 0.8)) + random.randf_range(-0.1, 0.1)
			var basis := Basis(Vector3.UP, k * 2.39996 + random.randf_range(-0.2, 0.2)) * Basis(Vector3.RIGHT, -tilt)
			basis = basis * Basis(Vector3.BACK, random.randf_range(-0.35, 0.35))
			fronds.append([frame * Transform3D(basis.scaled(Vector3.ONE * random.randf_range(0.86, 1.08) * clampf(height / 10.0, 0.7, 1.1)), crown), Vector3(0, -0.9, 0)])
	mesh(w.commit(tool), Vector3.ZERO, _tinted()).name = "PalmTrunks"
	_crowns(fronds, PALM_GREENS)

## A plain material in the mesh's own vertex colours.
func _tinted() -> StandardMaterial3D:
	if not w._materials.has("tinted"):
		var made: StandardMaterial3D = w.material("plain", Color.WHITE).duplicate()
		made.vertex_color_use_as_albedo = true
		made.vertex_color_is_srgb = true
		w._materials["tinted"] = made
	return w._materials["tinted"]

## Fronds, each [transform, to the crown's middle], as one draw.
func _crowns(fronds: Array, colors: Array[Color]) -> void:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_custom_data = true
	multi.mesh = _frond_mesh()
	multi.instance_count = fronds.size()
	for i in fronds.size():
		multi.set_instance_transform(i, fronds[i][0])
		var to: Vector3 = fronds[i][1]
		multi.set_instance_custom_data(i, Color(to.x, to.y, to.z, 1.0))
	var crowns := MultiMeshInstance3D.new()
	crowns.multimesh = multi
	crowns.material_override = _frond_material(colors)
	crowns.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	w.root.add_child(crowns)

## A tapering ring of eight faces between two points, coloured from foot to top.
static func _tube(tool: SurfaceTool, a: Vector3, b: Vector3, low: float, high: float, foot: Color, top: Color) -> void:
	for k in 8:
		var p := Vector3(cos(TAU * k / 8.0), 0, sin(TAU * k / 8.0))
		var q := Vector3(cos(TAU * (k + 1) / 8.0), 0, sin(TAU * (k + 1) / 8.0))
		for corner in [[a + p * low, p, foot], [a + q * low, q, foot], [b + q * high, q, top], [a + p * low, p, foot], [b + q * high, q, top], [b + p * high, p, top]]:
			tool.set_normal(corner[1])
			tool.set_color(corner[2])
			tool.add_vertex(corner[0])

## The white rope (its little lights) wound up a trunk from y0 to y1, `pitch` apart.
static func _rope(tool: SurfaceTool, axis: Callable, thick: Callable, y0: float, y1: float, pitch: float) -> void:
	var steps := ceili((y1 - y0) / pitch * 8.0)
	tool.set_color(Color("f1eee6"))
	for k in steps:
		var corners := []
		for end in 2:
			var y := y0 + (k + end) * pitch / 8.0
			var out := Vector3(cos(TAU * (k + end) / 8.0), 0, sin(TAU * (k + end) / 8.0))
			for lift in [0.0, 0.038]:
				corners.append([axis.call(y + lift) + out * (float(thick.call(y)) + 0.022), out])
		for i in [0, 2, 3, 0, 3, 1]:
			tool.set_normal(corners[i][1])
			tool.add_vertex(corners[i][0])

## A frond reaching out along z from its foot: it arches up, over and down, its two halves folded a
## little down from the midrib.
func _frond_mesh() -> ArrayMesh:
	if not w._cluster_meshes.has("frond"):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		var line: Array = [] # [point, up]
		var at := Vector3.ZERO
		var pieces := 8
		# The card is cut to the leaf: how far the leaflets reach at each cross line (0..1).
		_frond_material()
		var picture: Image = w._frond_picture
		var reach: Array[float] = []
		reach.resize(pieces + 1)
		reach.fill(0.06)
		for y in picture.get_height():
			for x in picture.get_width():
				if picture.get_pixel(x, y).a > 0.1:
					var off := absf((x + 0.5) / picture.get_width() - 0.5) * 2.0 + 0.03
					var j := (1.0 - (y + 0.5) / picture.get_height()) * pieces
					reach[floori(j)] = minf(maxf(reach[floori(j)], off), 1.0)
					reach[ceili(j)] = minf(maxf(reach[ceili(j)], off), 1.0)
		for i in pieces + 1:
			var t := float(i) / pieces
			var angle := lerpf(0.42, -1.35, t * t * 0.55 + t * 0.45)
			line.append([at, Vector3(0, cos(angle), -sin(angle))])
			at += Vector3(0, sin(angle), cos(angle)) * FROND.y / pieces
		for i in pieces:
			for side in [-1.0, 1.0]:
				var corner := func(j: int, outer: bool) -> Array:
					var up: Vector3 = line[j][1]
					var out: Vector3 = (Vector3(side, 0, 0) - up * 0.55).normalized() * FROND.x / 2.0 * reach[j]
					return [line[j][0] + (out if outer else Vector3.ZERO), Vector2(0.5 + side * (0.5 * reach[j] if outer else 0.0), 1.0 - float(j) / pieces), (up + Vector3(side * 0.5, 0, 0)).normalized()]
				var quad := [corner.call(i, false), corner.call(i, true), corner.call(i + 1, true), corner.call(i + 1, false)]
				for k in [0, 1, 2, 0, 2, 3]:
					tool.set_normal(quad[k][2])
					tool.set_uv(quad[k][1])
					tool.add_vertex(quad[k][0])
		w._cluster_meshes["frond"] = w.commit(tool)
	return w._cluster_meshes["frond"]

func _frond_material(colors: Array[Color] = PALM_GREENS) -> ShaderMaterial:
	var key := "frond" + colors[2].to_html()
	if w._sprigs.has(key):
		return w._sprigs[key]
	var wide := roundi(FROND.x * w.SPRITE_TEXELS)
	var tall := roundi(FROND.y * w.SPRITE_TEXELS)
	var image := Image.create(wide, tall, false, Image.FORMAT_RGBA8)
	var random := RandomNumberGenerator.new()
	random.seed = 9071
	# Leaflets in pairs from the foot (the image's bottom) up, two pixels thick with gaps between them,
	# longest a third of the way out, all swept towards the tip.
	var y := 10
	while y < tall - 3:
		var t := float(y) / tall
		var long := wide * 0.5 * clampf(sin(PI * pow(t, 0.62) * 0.94 + 0.06) * 1.18, 0.12, 1.0)
		for side in [-1, 1]:
			var reach := long * random.randf_range(0.82, 1.0)
			var tone := random.randi_range(1, 3)
			for step in roundi(reach):
				var s := step / reach
				var x: int = wide / 2 + side * step
				var up := y + roundi(step * 0.62 - s * s * reach * 0.12)
				var shade: Color = colors[clampi(tone + (1 if s > 0.6 else 0) - (1 if s < 0.2 else 0), 0, 4)]
				for thick in (2 if s < 0.8 else 1):
					var row := tall - 1 - up - thick
					if x >= 0 and x < wide and row >= 0:
						image.set_pixel(x, row, shade if thick == 0 else shade.darkened(0.18))
		y += random.randi_range(3, 4)
	for row in tall - 4:
		for dx in (2 if row < tall * 0.6 else 1):
			image.set_pixel(wide / 2 - dx, tall - 1 - row, Color("a8b56a") if row > 6 else Color("7f9a52"))
	w._frond_picture = image.duplicate()
	image.generate_mipmaps()
	var made: ShaderMaterial = w._foliage(image, 3, Vector3.ZERO)
	made.set_shader_parameter("roundness", 0.6)
	made.set_shader_parameter("edge_fade", Vector2(-1.0, -2.0)) # (a frond is a shape of its own: never faded)
	made.set_shader_parameter("sway", 0.07)
	w._sprigs[key] = made
	return made

# --- Water ------------------------------------------------------------------------------------

## A pool's water, `shape` its flat mesh at y: moving ripples in a few flat tones, churned white round
## each of its `jets` ((x, z) and radius) (shaders/water.gdshader).
func water(shape: Mesh, at: Vector3, jets: Array[Vector3] = [], deep := Color("1d4a4c"), light := Color("5fa39c")) -> void:
	var made := ShaderMaterial.new()
	made.shader = WATER_SHADER
	made.set_shader_parameter("deep", deep)
	made.set_shader_parameter("light", light)
	var churn := PackedVector3Array()
	for jet in jets:
		var placed := frame * Vector3(jet.x, 0, jet.y)
		churn.append(Vector3(placed.x, placed.z, jet.z))
	churn.resize(12)
	made.set_shader_parameter("churn", churn)
	made.set_shader_parameter("churns", jets.size())
	var pool := mesh(shape, at, made)
	pool.name = "Water"
	pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## Foaming jets of water, each [foot, height]: a ragged white column, wide at its foot, that keeps
## rising and falling, and the drops thrown off round it (shaders/spray.gdshader).
func jets(places: Array) -> void:
	for layer in 2:
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		var sides := 14
		# (height, radius) of a jet one metre high, wide at its foot and round-headed; the drops' layer
		# stands off from the column.
		var rings := []
		for i in 15:
			var s := i / 14.0
			rings.append(Vector2(s, (0.13 * exp(-s * 8.0) + 0.115 - 0.045 * s) * sqrt(maxf(0.0, 1.0 - pow(s, 7.0)))))
		for i in rings.size() - 1:
			for k in sides:
				for corner in [[i, k], [i + 1, k + 1], [i, k + 1], [i, k], [i + 1, k], [i + 1, k + 1]]:
					var ring_at: Vector2 = rings[corner[0]]
					var a: float = TAU * float(corner[1]) / sides
					var out := Vector3(cos(a), 0, sin(a))
					tool.set_normal(out)
					tool.set_uv(Vector2(float(corner[1]) / sides, ring_at.x))
					tool.add_vertex(out * (ring_at.y * (1.0 if layer == 0 else 1.75) + (0.0 if layer == 0 else 0.03)) + Vector3(0, ring_at.x * (1.0 if layer == 0 else 0.9), 0))
		var made := ShaderMaterial.new()
		made.shader = SPRAY_SHADER
		made.set_shader_parameter("drops", float(layer))
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.use_custom_data = true
		multi.mesh = w.commit(tool)
		multi.instance_count = places.size()
		for i in places.size():
			var high: float = places[i][1]
			multi.set_instance_transform(i, frame * Transform3D(Basis.from_scale(Vector3(sqrt(high), high, sqrt(high))), places[i][0]))
			multi.set_instance_custom_data(i, Color(i * 0.37, high, 0, 1))
		var spray := MultiMeshInstance3D.new()
		spray.name = "Jets%d" % layer
		spray.multimesh = multi
		spray.material_override = made
		spray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w.root.add_child(spray)
