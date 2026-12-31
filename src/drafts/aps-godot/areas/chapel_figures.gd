extends RefCounted
## The chapel's statues, from Sean's photos (assets/CHAPEL: "images (4)", "(5)", "(8)", "(9)", "5686285810..."): saints in
## habits stiff with gold thread, their heads in gilt suns, the Guardian Angel with the child, the crucifix, and the
## flowers at their feet.
##
## Everything one of these builds is one mesh with its colours on its corners, so that a robe can carry its embroidery
## and a face its eyes at about one pixel each without a texture or a draw of their own. Call `done` when all is made.

const Kit := preload("res://campus_kit.gd")

const SKIN := Color("d9a27c")
const GILT := Color("e0b04a")
const OLD_GILT := Color("96691f")
const BROWN := Color("4a2f1d")
## Gold thread: down a habit's middle panel (four stitches wide), and strewn over the rest of it.
const VINE: Array[String] = [".##.", "#..#", ".##.", "...#", ".##.", "#...", ".##.", "...."]
const SPRIG: Array[String] = ["..#...", ".#.#..", "..#...", "......", ".....#", "#...#.", ".....#", "......"]

## The saints' clothes: robe, the panel down its front, thread, mantle (none without one), what is on the head, and in
## the hands.
const LOOKS := {
	"friar": {"robe": Color("2b2523"), "panel": Color("2b2523"), "thread": GILT, "mantle": Color("1f1b1a"), "hair": Color("3b2618"), "holds": "book", "tonsure": true},
	"nun": {"robe": Color("2a2422"), "panel": Color("3a302a"), "thread": GILT, "mantle": Color("1d1a19"), "veil": Color("231f1e"), "wimple": Color("ece2cf"), "holds": "cross"},
	"preacher": {"robe": Color("352a24"), "panel": Color("4b3a2c"), "thread": GILT, "mantle": Color("241e1b"), "hair": Color("4a3020"), "holds": "beads", "tonsure": true},
	"bishop": {"robe": Color("e9dfc7"), "panel": Color("a57a33"), "thread": Color("c4923a"), "mantle": Color("8d2f28"), "hair": Color("6d5a4a"), "beard": true, "mitre": true, "holds": "staff"},
	"mother": {"robe": Color("eee8da"), "panel": Color("f6f1e6"), "thread": Color("cba049"), "mantle": Color("2c4a8c"), "veil": Color("2c4a8c"), "wimple": Color("f1ead9"), "crown": true, "holds": "child", "bell": true},
	"father": {"robe": Color("cf9c36"), "panel": Color("3a322c"), "thread": Color("f0d38a"), "mantle": Color("b27a28"), "hair": Color("4a2f1d"), "beard": true, "holds": "lily"},
	"heart": {"robe": Color("efe6d6"), "panel": Color("f4ecdc"), "thread": Color("d2a64c"), "mantle": Color("a8322c"), "hair": Color("5d3a21"), "beard": true, "long": true, "holds": "heart"},
	"abbot": {"robe": Color("eadfc6"), "panel": Color("7e5b36"), "thread": Color("c4923a"), "mantle": Color("7a5432"), "hair": Color("5a3b26"), "beard": true, "holds": "cross"},
	"carpenter": {"robe": Color("e6dac0"), "panel": Color("e6dac0"), "thread": Color("b98a3c"), "mantle": Color("7d5a38"), "hair": Color("4a2f1d"), "beard": true, "holds": "child"},
	"maiden": {"robe": Color("f0ebdf"), "panel": Color("f6f2e8"), "thread": Color("cdaa60"), "mantle": Color("4168aa"), "veil": Color("4168aa"), "wimple": Color("f3ede0"), "holds": "beads"},
}

var kit: Kit
var tool := SurfaceTool.new()

func _init(on: Kit) -> void:
	kit = on
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)

## Puts what was made into the world.
func done() -> void:
	kit.mesh(kit.w.commit(tool), Vector3.ZERO, kit._tinted()).name = "ChapelFigures"

# --- The chisel -------------------------------------------------------------------------------------

func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, out: Vector3, tone: Color) -> void:
	var normal := (c - a).cross(b - a)
	if normal.length_squared() < 1e-14:
		normal = (d - a).cross(c - a)
	normal = normal.normalized()
	tool.set_color(tone)
	var back := normal.dot(out) < 0.0
	tool.set_normal(-normal if back else normal)
	if a != b and b != c: # (a corner given twice makes a triangle, not a quad)
		for p: Vector3 in ([a, c, b] if back else [a, b, c]):
			tool.add_vertex(p)
	if c != d and d != a:
		for p: Vector3 in ([a, d, c] if back else [a, c, d]):
			tool.add_vertex(p)

## A flat outline (x, y) facing z at `at`, seen from both sides when `thick` is given.
func leaf(points: PackedVector2Array, at: Transform3D, tone: Color, back := false) -> void:
	var flat := Geometry2D.triangulate_polygon(points)
	var out := at.basis.z.normalized()
	tool.set_color(tone)
	for i in range(0, flat.size(), 3):
		var tri: Array[Vector3] = []
		for k in 3:
			tri.append(at * Vector3(points[flat[i + k]].x, points[flat[i + k]].y, 0.0))
		if (tri[2] - tri[0]).cross(tri[1] - tri[0]).dot(out) < 0.0:
			tri.reverse()
		tool.set_normal(out)
		for p in tri:
			tool.add_vertex(p)
		if back:
			tri.reverse()
			tool.set_normal(-out)
			for p in tri:
				tool.add_vertex(p)

func box(middle: Vector3, size: Vector3, tone: Color, turn := Basis.IDENTITY) -> void:
	var h := size / 2.0
	for axis in 3:
		for way: float in [-1.0, 1.0]:
			var n := Vector3.ZERO
			n[axis] = way
			var u := Vector3.ZERO
			u[(axis + 1) % 3] = 1.0
			var v := n.cross(u)
			var p := func(s: float, t: float) -> Vector3: return middle + turn * ((n + u * s + v * t) * h)
			quad(p.call(-1, -1), p.call(1, -1), p.call(1, 1), p.call(-1, 1), turn * n, tone)

## Rings of [height, half its width, half its depth, how far forward] smoothly joined, `sides` round (from angle `from` to
## `to`, 0 in front) and `rows` up, in `pleats` folds that open to the hem, as deep there as `loose` of its width.
## `tone` gives a patch's colour from (round -1 to 1, up 0 to 1).
func shell(at: Transform3D, rings: Array, tone: Callable, sides := 28, rows := 34, pleats := 0.0, loose := 0.0, from := -PI, to := PI) -> void:
	var low: float = rings[0][0]
	var high: float = rings[rings.size() - 1][0]
	var before := PackedVector3Array()
	var before_out := PackedVector3Array()
	for j in rows + 1:
		var y := lerpf(low, high, float(j) / rows)
		var k := 0
		while k < rings.size() - 2 and y > float(rings[k + 1][0]):
			k += 1
		var t := smoothstep(0.0, 1.0, inverse_lerp(rings[k][0], rings[k + 1][0], y))
		var wide := lerpf(rings[k][1], rings[k + 1][1], t)
		var deep := lerpf(rings[k][2], rings[k + 1][2], t)
		var forward := lerpf(rings[k][3], rings[k + 1][3], t)
		var open := loose * pow(1.0 - float(j) / rows, 0.8)
		var row := PackedVector3Array()
		var row_out := PackedVector3Array()
		for i in sides + 1:
			var a := lerpf(from, to, float(i) / sides)
			var r := 1.0 + open * sin(a * pleats + 0.8 * sin(a * 2.0 + float(j) / rows * 2.0))
			row.append(at * Vector3(sin(a) * wide * r, y, cos(a) * deep * r + forward))
			row_out.append(at.basis * Vector3(sin(a), 0.0, cos(a)))
		if j > 0:
			for i in sides:
				quad(before[i], before[i + 1], row[i + 1], row[i], before_out[i] + before_out[i + 1], tone.call(lerpf(from, to, (i + 0.5) / sides) / PI, (j - 0.5) / rows))
		before = row
		before_out = row_out

static func one(color: Color) -> Callable:
	return func(_u: float, _v: float) -> Color: return color

## A round limb from a to b, a sleeve that opens to `rb`; its end closed with `end`.
func limb(a: Vector3, b: Vector3, ra: float, rb: float, tone: Color, end := Color(0, 0, 0, 0), sides := 8) -> void:
	var way := (b - a).normalized()
	var u := way.cross(Vector3.RIGHT if absf(way.x) < 0.8 else Vector3.UP).normalized()
	var v := way.cross(u)
	for k in sides:
		var p := u * cos(TAU * k / sides) + v * sin(TAU * k / sides)
		var q := u * cos(TAU * (k + 1) / sides) + v * sin(TAU * (k + 1) / sides)
		quad(a + p * ra, a + q * ra, b + q * rb, b + p * rb, p + q, tone)
		if end != tone:
			quad(b, b + p * rb, b + q * rb, b, way, tone.darkened(0.45) if end.a == 0.0 else end)

func ball(at: Vector3, size: Vector3, tone: Callable, sides := 10, rows := 6, turn := Basis.IDENTITY) -> void:
	for j in rows:
		var v0 := -PI / 2.0 + PI * j / rows
		var v1 := -PI / 2.0 + PI * (j + 1) / rows
		for i in sides:
			var a0 := -PI + TAU * i / sides
			var a1 := -PI + TAU * (i + 1) / sides
			var p := func(a: float, v: float) -> Vector3: return turn * Vector3(sin(a) * cos(v), sin(v), cos(a) * cos(v))
			var middle: Vector3 = p.call((a0 + a1) / 2.0, (v0 + v1) / 2.0)
			quad(at + (p.call(a0, v0) as Vector3) * size, at + (p.call(a1, v0) as Vector3) * size, at + (p.call(a1, v1) as Vector3) * size, at + (p.call(a0, v1) as Vector3) * size, middle, tone.call((a0 + a1) / 2.0, sin((v0 + v1) / 2.0)))

# --- Heads, suns, cloth ----------------------------------------------------------------------------------

## A head `size` high: a face with brows, eyes, a mouth, cheeks, a nose standing out, a beard where he has one, hair cut
## round it.
func head(at: Transform3D, size: float, hair: Color, beard := false, skin := SKIN) -> void:
	var tone := func(a: float, up: float) -> Color:
		var side := absf(a)
		if up > 0.62 - side * 0.12 or side > 1.45 + up * 0.2:
			return hair
		if up > 0.24 and up < 0.4 and side > 0.2 and side < 0.85:
			return hair.lerp(skin, 0.25)
		if up > -0.02 and up <= 0.24 and side > 0.2 and side < 0.72:
			return Color("231612")
		if up < -0.4 and up > -0.6 and side < 0.36:
			return Color("a3483c")
		if beard and (up < -0.3 or (side > 0.95 and up < 0.1)):
			return hair.lightened(0.06)
		if up < 0.0 and up > -0.4 and side > 0.4 and side < 0.95:
			return skin.lerp(Color("cf6f58"), 0.35)
		return skin
	ball(at.origin, Vector3(0.4, 0.5, 0.44) * size, tone, 20, 12, at.basis)
	box(at * Vector3(0, -0.04 * size, 0.45 * size), Vector3(0.09, 0.2, 0.1) * size, skin.lightened(0.12), at.basis)
	if beard:
		ball(at * Vector3(0, -0.46 * size, 0.2 * size), Vector3(0.27, 0.24, 0.2) * size, one(hair), 10, 5, at.basis)

## A gilt sun behind a head: a ring, long rays and short ones.
func sun(at: Vector3, inner: float, outer: float, count := 18) -> void:
	for k in 24:
		var a := Vector2.from_angle(TAU * k / 24.0)
		var b := Vector2.from_angle(TAU * (k + 1) / 24.0)
		quad(at + _flat(a * inner * 0.8), at + _flat(b * inner * 0.8), at + _flat(b * inner), at + _flat(a * inner), Vector3.BACK, GILT if k % 2 else GILT.lightened(0.2))
	for k in count:
		var far := outer if k % 2 == 0 else lerpf(inner, outer, 0.62)
		var a := TAU * k / count + PI / 2.0
		var way := Vector2.from_angle(a)
		var side := way.orthogonal() * inner * 0.13
		quad(at + _flat(way * inner - side), at + _flat(way * inner + side), at + _flat(way * far + side * 0.35), at + _flat(way * far - side * 0.35), Vector3.BACK, GILT.lightened(0.12) if k % 2 == 0 else GILT.darkened(0.12))

static func _flat(p: Vector2) -> Vector3:
	return Vector3(p.x, p.y, 0.0)

## The pattern on a habit: gold at the hem in two bands, down either edge of the panel, a vine up the panel and sprigs
## over the rest; the folds' hollows a little darker.
static func habit(robe: Color, panel: Color, thread: Color, rich := true) -> Callable:
	return func(u: float, v: float) -> Color:
		var i := floori((u + 1.0) * 14.0)
		var j := floori(v * 38.0)
		var from_middle := i - 14 if i >= 14 else 13 - i
		if j == 0 or j == 3:
			return thread
		if j < 3:
			return thread.darkened(0.25) if (i + j) % 2 else robe
		if from_middle == 2 and j < 34:
			return thread
		if from_middle < 2 and j < 34:
			return thread.darkened(0.08) if VINE[j % 8][i - 12] == "#" else panel
		if rich and SPRIG[j % 8][i % 6] == "#" and j < 33:
			return robe.lerp(thread, 0.72)
		return robe if i % 3 else robe.darkened(0.14)

## A mantle's cloth: gold along its hem and its two front edges.
static func cloak(cloth: Color, thread: Color, edge: float) -> Callable:
	return func(u: float, v: float) -> Color:
		if absf(u) < edge + 0.06 or v < 0.03 or (v > 0.07 and v < 0.1):
			return thread
		var i := floori((u + 1.0) * 14.0)
		var j := floori(v * 30.0)
		return cloth.lerp(thread, 0.5) if (i % 4 == 1 and j % 5 == 2) else (cloth if i % 3 else cloth.darkened(0.16))

# --- The saints ---------------------------------------------------------------------------------------

## A saint of LOOKS `tall` to the crown of the head, facing z at `foot` on a small gilt base; in a `niche` without a back.
func saint(foot: Vector3, tall: float, who: String, niche := true) -> void:
	var look: Dictionary = LOOKS[who]
	var at := Transform3D(Basis.IDENTITY, foot)
	box(foot + Vector3(0, tall * 0.02, 0), Vector3(tall * 0.4, tall * 0.04, tall * 0.3), OLD_GILT)
	box(foot + Vector3(0, tall * 0.05, 0), Vector3(tall * 0.36, tall * 0.025, tall * 0.27), GILT)
	at.origin.y += tall * 0.06
	var t := tall * 0.94
	var robe: Color = look["robe"]
	var thread: Color = look["thread"]
	var mantle: Color = look["mantle"]
	var bell := 1.45 if look.has("bell") else 1.0
	shell(at, [[0.0, 0.155 * t * bell, 0.12 * t, 0.0], [0.3 * t, 0.13 * t * (1.0 + (bell - 1.0) * 0.7), 0.1 * t, 0.0], [0.56 * t, 0.112 * t, 0.085 * t, 0.0], [0.7 * t, 0.135 * t, 0.085 * t, 0.0], [0.79 * t, 0.115 * t, 0.07 * t, 0.0], [0.835 * t, 0.045 * t, 0.045 * t, 0.0]],
		habit(robe, look["panel"], thread), 12, 38 if tall > 0.9 else 20, 9.0, 0.1, -PI * 6.0 / 14.0, PI * 6.0 / 14.0) # (the mantle covers the rest)
	var edge := 0.3
	var round_to := 0.72 if niche else 1.0
	for side: float in [-1.0, 1.0]:
		shell(at.translated(Vector3(0, 0, -0.012 * t)), [[0.02 * t, 0.2 * t * bell, 0.13 * t, 0.0], [0.4 * t, 0.17 * t * (1.0 + (bell - 1.0) * 0.5), 0.12 * t, 0.0], [0.68 * t, 0.162 * t, 0.1 * t, 0.0], [0.79 * t, 0.135 * t, 0.085 * t, 0.0], [0.845 * t, 0.055 * t, 0.055 * t, 0.0]],
			cloak(mantle, thread, edge), 7 if niche else 11, 30 if tall > 0.9 else 16, 10.0, 0.09, side * edge * PI, side * round_to * PI)
	# What the head wears, and its sun.
	var face := at.translated(Vector3(0, 0.915 * t, 0.012 * t))
	var size := 0.155 * t
	sun(face.origin - Vector3(0, 0, 0.06 * t), 0.115 * t, 0.2 * t)
	var hair: Color = look.get("hair", BROWN)
	if look.has("veil"):
		var veil: Color = look["veil"]
		ball(face * Vector3(0, 0.05 * size, -0.12 * size), Vector3(0.56, 0.62, 0.5) * size, one(veil), 14, 8)
		for side: float in [-1.0, 1.0]:
			shell(face, [[-1.25 * size, 0.98 * size, 0.62 * size, -0.12 * size], [-0.6 * size, 0.66 * size, 0.56 * size, -0.1 * size], [0.1 * size, 0.56 * size, 0.5 * size, -0.06 * size], [0.5 * size, 0.3 * size, 0.34 * size, -0.04 * size]], cloak(veil, thread, 0.24), 7, 10, 0.0, 0.0, side * 0.24 * PI, side * PI)
		var wimple: Color = look["wimple"]
		head(face, size, wimple, false, SKIN.lightened(0.08))
		box(face * Vector3(0, -0.62 * size, 0.24 * size), Vector3(0.62, 0.34, 0.3) * size, wimple)
	else:
		head(face, size, hair, look.has("beard"))
		if look.has("long"):
			for side: float in [-1.0, 1.0]:
				limb(face * Vector3(side * 0.36 * size, 0.2 * size, -0.05 * size), face * Vector3(side * 0.46 * size, -0.78 * size, 0.1 * size), 0.14 * size, 0.1 * size, hair)
		if look.has("tonsure"):
			ball(face * Vector3(0, 0.34 * size, -0.02 * size), Vector3(0.26, 0.2, 0.28) * size, one(SKIN), 10, 5)
	if look.has("mitre"):
		leaf(PackedVector2Array([Vector2(-0.4, 0.34), Vector2(-0.46, 0.78), Vector2(0, 1.42), Vector2(0.46, 0.78), Vector2(0.4, 0.34)]), face.translated_local(Vector3(0, 0, 0.3 * size)).scaled_local(Vector3.ONE * size), Color("f2ead6"))
		box(face * Vector3(0, 0.42 * size, 0.32 * size), Vector3(0.82, 0.12, 0.03) * size, GILT)
		box(face * Vector3(0, 0.86 * size, 0.32 * size), Vector3(0.1, 0.8, 0.03) * size, GILT)
	if look.has("crown"):
		for k in 5:
			box(face * Vector3((k - 2) * 0.2 * size, (0.68 + 0.1 * (k % 2)) * size, 0.24 * size), Vector3(0.09, 0.3 + 0.14 * (k % 2), 0.05) * size, GILT.lightened(0.1))
		box(face * Vector3(0, 0.55 * size, 0.24 * size), Vector3(1.0, 0.13, 0.1) * size, GILT)
	# The arms in wide sleeves, bent to what they hold.
	var holds: String = look["holds"]
	for side: float in [-1.0, 1.0]:
		var shoulder := at * Vector3(side * 0.12 * t, 0.755 * t, 0.0)
		var elbow := at * Vector3(side * 0.18 * t, 0.575 * t, 0.045 * t)
		var hand := at * Vector3(side * 0.075 * t, 0.63 * t, 0.15 * t)
		if holds == "beads":
			elbow = at * Vector3(side * 0.2 * t, 0.62 * t, 0.05 * t)
			hand = at * Vector3(side * 0.215 * t, 0.77 * t, 0.12 * t)
		elif holds == "staff" and side < 0.0:
			hand = at * Vector3(-0.2 * t, 0.68 * t, 0.12 * t)
		var sleeve: Color = mantle if holds == "beads" else robe
		limb(shoulder, elbow, 0.046 * t, 0.045 * t, sleeve)
		limb(elbow, hand, 0.045 * t, 0.055 * t, sleeve)
		limb(elbow.lerp(hand, 0.86), hand + (hand - elbow) * 0.03, 0.058 * t, 0.06 * t, thread)
		ball(hand + (hand - elbow).normalized() * 0.03 * t, Vector3(0.026, 0.034, 0.026) * t, one(SKIN), 6, 4)
	match holds:
		"book":
			var turn := Basis(Vector3.UP, 0.3)
			box(at * Vector3(0.08 * t, 0.665 * t, 0.185 * t), Vector3(0.15, 0.2, 0.03) * t, Color("6d1f1c"), turn)
			box(at * Vector3(0.08 * t, 0.665 * t, 0.2 * t), Vector3(0.12, 0.17, 0.02) * t, Color("f0e3c0"), turn)
			for k in 3:
				box(at * Vector3(0.083 * t, (0.62 + k * 0.045) * t, 0.213 * t), Vector3(0.09, 0.012, 0.004) * t, Color("8b6a45"), turn)
			_cross(at * Vector3(-0.08 * t, 0.71 * t, 0.17 * t), 0.22 * t)
		"cross":
			_cross(at * Vector3(-0.05 * t, 0.735 * t, 0.17 * t), 0.36 * t)
			box(at * Vector3(0.085 * t, 0.64 * t, 0.18 * t), Vector3(0.1, 0.14, 0.03) * t, Color("6d1f1c"), Basis(Vector3.UP, 0.3))
		"beads":
			for k in 13: # a rosary from hand to hand
				var x := (k - 6) / 6.0
				ball(at * Vector3(x * 0.2 * t, (0.57 + 0.2 * x * x) * t, 0.16 * t), Vector3.ONE * 0.012 * t, one(GILT if k % 3 else Color("7b3a22")), 5, 3)
			_cross(at * Vector3(0, 0.5 * t, 0.165 * t), 0.1 * t)
		"lily":
			limb(at * Vector3(0.07 * t, 0.5 * t, 0.17 * t), at * Vector3(0.13 * t, 0.95 * t, 0.14 * t), 0.008 * t, 0.008 * t, Color("56763a"))
			for spot: Vector3 in [Vector3(0.13, 0.97, 0.15), Vector3(0.09, 0.92, 0.16), Vector3(0.165, 0.9, 0.15), Vector3(0.12, 0.86, 0.17)]:
				ball(at * (spot * t), Vector3(0.03, 0.028, 0.025) * t, one(Color("fbf7ea")), 6, 4)
			_child(at * Vector3(-0.09 * t, 0.6 * t, 0.15 * t), 0.36 * t, Color("f1e8d2"))
		"staff":
			limb(at * Vector3(-0.22 * t, 0.0, 0.13 * t), at * Vector3(-0.22 * t, 0.98 * t, 0.13 * t), 0.012 * t, 0.012 * t, GILT)
			for k in 9:
				var a := -0.6 + k * 0.62
				var b := a + 0.62
				var r := 0.065 * (1.0 - k * 0.085)
				limb(at * (Vector3(-0.17 - cos(a) * r, 0.99 + sin(a) * r, 0.13) * t), at * (Vector3(-0.17 - cos(b) * r, 0.99 + sin(b) * r, 0.13) * t), 0.012 * t, 0.012 * t, GILT, GILT, 5)
			box(at * Vector3(0.08 * t, 0.66 * t, 0.19 * t), Vector3(0.12, 0.16, 0.04) * t, Color("7a2620"), Basis(Vector3.UP, 0.3))
		"heart":
			ball(at * Vector3(0, 0.69 * t, 0.1 * t), Vector3(0.03, 0.036, 0.02) * t, one(Color("c23028")), 8, 5)
			sun(at * Vector3(0, 0.69 * t, 0.112 * t), 0.035 * t, 0.07 * t, 12)
		"child":
			_child(at * Vector3(0.1 * t, 0.6 * t, 0.15 * t), 0.36 * t, Color("f4ecd8"))

func _cross(middle: Vector3, tall: float) -> void:
	box(middle, Vector3(0.075, 1.0, 0.075) * tall, Color("5a3420"))
	box(middle + Vector3(0, tall * 0.2, 0), Vector3(0.52, 0.075, 0.075) * tall, Color("5a3420"))
	box(middle + Vector3(0, tall * 0.08, tall * 0.05), Vector3(0.05, 0.5, 0.05) * tall, GILT)
	box(middle + Vector3(0, tall * 0.21, tall * 0.05), Vector3(0.34, 0.05, 0.05) * tall, GILT)

func _child(foot: Vector3, tall: float, robe: Color) -> void:
	var at := Transform3D(Basis.IDENTITY, foot)
	shell(at, [[0.0, 0.17 * tall, 0.13 * tall, 0.0], [0.5 * tall, 0.13 * tall, 0.1 * tall, 0.0], [0.7 * tall, 0.06 * tall, 0.06 * tall, 0.0]], func(u: float, v: float) -> Color: return GILT if v < 0.12 or absf(u) < 0.08 else robe, 12, 8)
	head(at.translated(Vector3(0, 0.84 * tall, 0.02 * tall)), 0.34 * tall, BROWN)
	sun(foot + Vector3(0, 0.84 * tall, -0.08 * tall), 0.2 * tall, 0.32 * tall, 12)
	for side: float in [-1.0, 1.0]:
		limb(at * Vector3(side * 0.1 * tall, 0.6 * tall, 0.04 * tall), at * Vector3(side * 0.2 * tall, 0.72 * tall, 0.16 * tall), 0.045 * tall, 0.04 * tall, robe, SKIN, 6)

## A little angel, all gilt: robe, wings, folded hands.
func gilt_angel(foot: Vector3, tall: float) -> void:
	var at := Transform3D(Basis.IDENTITY, foot)
	shell(at, [[0.0, 0.17 * tall, 0.12 * tall, 0.0], [0.5 * tall, 0.11 * tall, 0.09 * tall, 0.0], [0.72 * tall, 0.13 * tall, 0.08 * tall, 0.0], [0.82 * tall, 0.045 * tall, 0.045 * tall, 0.0]], func(u: float, _v: float) -> Color: return GILT if floori(absf(u) * 14.0) % 2 else OLD_GILT.lerp(GILT, 0.4), 14, 6, 6.0, 0.12)
	ball(foot + Vector3(0, 0.91 * tall, 0.01 * tall), Vector3(0.075, 0.09, 0.08) * tall, one(GILT.lightened(0.15)), 8, 5)
	limb(foot + Vector3(0, 0.6 * tall, 0.06 * tall), foot + Vector3(0, 0.7 * tall, 0.13 * tall), 0.05 * tall, 0.02 * tall, GILT.lightened(0.1))
	for side: float in [-1.0, 1.0]:
		for k in 4:
			var tip := Vector2(side * (0.3 - k * 0.03), 0.98 - k * 0.17) * tall
			var root := Vector2(side * 0.06, 0.74 - k * 0.07) * tall
			var across := (tip - root).normalized().orthogonal() * 0.045 * tall
			leaf(PackedVector2Array([root - across * 0.6, root + across * 0.6, tip + across * 0.8, tip * 1.02, tip - across]), Transform3D(Basis.IDENTITY, foot + Vector3(0, 0, -0.03 * tall + k * 0.004)), GILT if k % 2 else GILT.darkened(0.2))

# --- The Guardian Angel --------------------------------------------------------------------------------

## A wing spreading to `side` from `root`: long feathers from the wrist down, two rows of short ones over them.
func wing(root: Transform3D, side: float, tall: float, light: Color, shade: Color) -> void:
	var wrist := Vector2(side * 0.25, 0.42) * tall
	for row: Array in [[11, 0.0, 1.0, 0.0], [9, 0.25, 0.62, 0.008], [7, 0.45, 0.4, 0.016]]:
		var count: int = row[0]
		for k in count:
			var t := float(k) / (count - 1)
			# (out from the shoulder over the wrist to the wing's tip)
			var from := Vector2(side * 0.03 * tall, 0.1 * tall).lerp(wrist, minf(t * 1.25, 1.0))
			var long := lerpf(0.34, 0.6, sin(t * PI * 0.62)) * float(row[2]) * tall
			var past := maxf(0.0, t - 0.8) * 5.0
			var way := Vector2(side * (lerpf(0.04, 0.27, t) + past * 0.3), -1.0 + past * 0.45).normalized()
			var across := way.orthogonal() * 0.043 * tall
			var tip := from + way * long
			var tone := light.lerp(shade, 0.55 * float(row[1])) if k % 2 else light.lerp(shade, 0.35)
			var place := root.translated_local(Vector3(0, 0, float(row[3]) + k * 0.0012))
			leaf(PackedVector2Array([from - across, from + across, tip - way * 0.05 * tall + across, tip, tip - way * 0.05 * tall - across]), place, tone, true)
			leaf(PackedVector2Array([from - across * 0.16, from + across * 0.16, tip - way * 0.04 * tall + across * 0.1, tip - way * 0.04 * tall - across * 0.1]), place.translated_local(Vector3(0, 0, 0.003)), shade)
	# The arm of the wing, a thick edge of down from the shoulder over the wrist.
	var bend := [Vector2(side * 0.03, 0.08), Vector2(side * 0.12, 0.3), Vector2(side * 0.21, 0.43), Vector2(side * 0.28, 0.42), Vector2(side * 0.32, 0.32)]
	for i in bend.size() - 1:
		limb(root * (_flat(bend[i]) * tall + Vector3(0, 0, 0.02)), root * (_flat(bend[i + 1]) * tall + Vector3(0, 0, 0.02)), 0.034 * tall, 0.03 * tall, light.lightened(0.08), light)

## The Guardian Angel in a red tunic of gold scales over an armour skirt, wings high, a hand over the child in blue, both on
## a grey cloud with cherubs' faces in it; yellow flowers before it.
func guardian(foot: Vector3, tall := 1.36, flowers := true, feathers := Color("e9e8e4"), quills := Color("8d949b")) -> void:
	var s := tall / 1.36
	var cloud := Color("7b7f84")
	for lump: Array in [[-0.27, 0.08, 0.15], [-0.1, 0.12, 0.19], [0.12, 0.1, 0.19], [0.31, 0.07, 0.14], [0.02, 0.05, 0.22], [-0.2, 0.17, 0.12], [0.22, 0.16, 0.12]]:
		ball(foot + Vector3(lump[0], lump[1], 0.0) * s, Vector3(1.0, 0.7, 0.85) * float(lump[2]) * s, func(a: float, up: float) -> Color: return cloud.lerp(Color("c9ced2"), clampf(up * 0.7 + 0.25 * sin(a * 5.0), 0.0, 1.0)), 12, 7)
	for x: float in [-0.2, 0.06, 0.27]: # cherubs, a face between two small wings
		var at := Transform3D(Basis.IDENTITY, foot + Vector3(x, 0.1, 0.165) * s)
		head(at, 0.1 * s, Color("8a6a44"))
		for way: float in [-1.0, 1.0]:
			leaf(PackedVector2Array([Vector2(way * 0.03, -0.02), Vector2(way * 0.12, 0.05), Vector2(way * 0.1, -0.03), Vector2(way * 0.05, -0.06)]), at.scaled_local(Vector3.ONE * s), Color("e8e6de"))
	var at := Transform3D(Basis.IDENTITY, foot + Vector3(-0.1, 0.22, 0.02) * s)
	var t := 1.3 * s
	for side: float in [-1.0, 1.0]:
		wing(at.translated(Vector3(side * 0.02, 0.66 * t, -0.13 * s)), side, t, feathers, quills)
		# Legs in gilt greaves and sandals.
		limb(at * Vector3(side * 0.05 * t, 0.3 * t, 0), at * Vector3(side * 0.055 * t, 0.17 * t, 0.01 * t), 0.042 * t, 0.036 * t, SKIN)
		limb(at * Vector3(side * 0.055 * t, 0.17 * t, 0.01 * t), at * Vector3(side * 0.055 * t, 0.03 * t, 0.0), 0.04 * t, 0.028 * t, GILT)
		box(at * Vector3(side * 0.06 * t, 0.015 * t, 0.03 * t), Vector3(0.05, 0.03, 0.11) * t, OLD_GILT)
	# The skirt of the tunic, strips of gilt armour over it, the breast in scales, the belt, a gold collar.
	shell(at, [[0.26 * t, 0.155 * t, 0.12 * t, 0.0], [0.38 * t, 0.135 * t, 0.105 * t, 0.0], [0.5 * t, 0.1 * t, 0.08 * t, 0.0]], func(u: float, v: float) -> Color:
		var i := floori((u + 1.0) * 14.0)
		if v < 0.1:
			return GILT
		return (OLD_GILT if floori(v * 9.0) % 3 == 1 else GILT.darkened(0.12)) if i % 2 else Color("8e2a20"), 28, 9, 9.0, 0.08)
	shell(at, [[0.48 * t, 0.1 * t, 0.08 * t, 0.0], [0.62 * t, 0.125 * t, 0.09 * t, 0.0], [0.72 * t, 0.13 * t, 0.085 * t, 0.0], [0.79 * t, 0.1 * t, 0.07 * t, 0.0], [0.84 * t, 0.042 * t, 0.042 * t, 0.0]], func(u: float, v: float) -> Color:
		var i := floori((u + 1.0) * 14.0)
		var j := floori(v * 14.0)
		if j == 0 or j >= 12:
			return GILT
		return Color("e2703f") if (i + j) % 3 == 0 else (Color("8e2a20") if (i + j) % 3 == 1 else Color("bf3d2b")), 28, 14)
	box(at * Vector3(0, 0.66 * t, 0.088 * t), Vector3(0.07, 0.09, 0.02) * t, GILT.lightened(0.15))
	# A blue scarf flying over the shoulder and round the hip.
	for run: Array in [[Vector3(-0.12, 0.78, 0.03), Vector3(0.0, 0.62, 0.105)], [Vector3(0.0, 0.62, 0.105), Vector3(0.12, 0.5, 0.05)], [Vector3(0.12, 0.5, 0.05), Vector3(0.24, 0.4, -0.04)]]:
		limb(at * ((run[0] as Vector3) * t), at * ((run[1] as Vector3) * t), 0.022 * t, 0.024 * t, Color("35588e"), Color("35588e"), 6)
	var face := at.translated(Vector3(0, 0.915 * t, 0.01 * t))
	head(face, 0.16 * t, Color("5b381f"))
	for side: float in [-1.0, 1.0]:
		ball(face * Vector3(side * 0.06 * t, -0.03 * t, -0.03 * t), Vector3(0.035, 0.07, 0.035) * t, one(Color("5b381f")), 7, 5)
	sun(face.origin - Vector3(0, 0, 0.07 * t), 0.11 * t, 0.17 * t, 20)
	# One hand raised to heaven, the other over the child.
	limb(at * Vector3(-0.12 * t, 0.77 * t, 0.0), at * Vector3(-0.2 * t, 0.86 * t, 0.06 * t), 0.045 * t, 0.034 * t, Color("bf3d2b"), GILT)
	limb(at * Vector3(-0.2 * t, 0.86 * t, 0.06 * t), at * Vector3(-0.19 * t, 1.04 * t, 0.09 * t), 0.03 * t, 0.022 * t, SKIN, SKIN)
	ball(at * Vector3(-0.19 * t, 1.07 * t, 0.09 * t), Vector3(0.022, 0.036, 0.02) * t, one(SKIN), 6, 4)
	limb(at * Vector3(0.12 * t, 0.77 * t, 0.0), at * Vector3(0.22 * t, 0.66 * t, 0.07 * t), 0.045 * t, 0.034 * t, Color("bf3d2b"), GILT)
	limb(at * Vector3(0.22 * t, 0.66 * t, 0.07 * t), at * Vector3(0.28 * t, 0.62 * t, 0.12 * t), 0.03 * t, 0.024 * t, SKIN, SKIN)
	var child := Transform3D(Basis.IDENTITY, foot + Vector3(0.29, 0.2, 0.09) * s)
	var c := 0.78 * s
	shell(child, [[0.0, 0.17 * c, 0.13 * c, 0.0], [0.4 * c, 0.13 * c, 0.1 * c, 0.0], [0.7 * c, 0.135 * c, 0.09 * c, 0.0], [0.8 * c, 0.05 * c, 0.05 * c, 0.0]], habit(Color("4d7fb4"), Color("6f9cc9"), Color("e6d5a0"), true), 28, 38, 7.0, 0.1)
	head(child.translated(Vector3(0, 0.905 * c, 0.01 * c)), 0.21 * c, BROWN)
	for side: float in [-1.0, 1.0]: # (praying)
		limb(child * Vector3(side * 0.12 * c, 0.7 * c, 0.02 * c), child * Vector3(side * 0.13 * c, 0.54 * c, 0.1 * c), 0.045 * c, 0.045 * c, Color("4d7fb4"))
		limb(child * Vector3(side * 0.13 * c, 0.54 * c, 0.1 * c), child * Vector3(side * 0.02 * c, 0.64 * c, 0.17 * c), 0.045 * c, 0.035 * c, Color("4d7fb4"), SKIN)
	ball(child * Vector3(0, 0.68 * c, 0.18 * c), Vector3(0.03, 0.055, 0.025) * c, one(SKIN), 6, 4)
	if flowers:
		for x: float in [-0.34, 0.34]:
			posy(foot + Vector3(x, 0.02, 0.2) * s, Vector2(0.17, 0.17) * s, [Color("f2cd2f"), Color("ffdf5a"), Color("e3b01f")], 11 + int(x * 10.0))

# --- The crucifix ----------------------------------------------------------------------------------------

## The crucifix from its foot, `tall` to the top of the cross.
func crucifix(foot: Vector3, tall: float) -> void:
	var beam := Color("3a2017")
	var skin := Color("e0b08c")
	var z := foot.z
	var u := tall / 1.96
	var arm := foot.y + 1.37 * u
	box(foot + Vector3(0, tall / 2.0, 0), Vector3(0.1 * u, tall, 0.06), beam)
	box(Vector3(foot.x, arm, z), Vector3(0.86 * u, 0.1 * u, 0.06), beam)
	for edge: float in [-1.0, 1.0]: # gilt edges, trefoils at the ends
		box(foot + Vector3(edge * 0.045 * u, tall / 2.0, 0.032), Vector3(0.016, tall, 0.01), OLD_GILT)
		ball(Vector3(foot.x + edge * 0.44 * u, arm, z), Vector3(0.05, 0.05, 0.03) * u, one(GILT), 8, 5)
	ball(foot + Vector3(0, tall, 0), Vector3(0.05, 0.05, 0.03) * u, one(GILT), 8, 5)
	sun(Vector3(foot.x, foot.y + 1.45 * u, z + 0.036), 0.13 * u, 0.3 * u, 24)
	box(foot + Vector3(0, 1.79 * u, 0.045), Vector3(0.2, 0.09, 0.012) * u, Color("f0e3c2"))
	for k in 4: # INRI
		box(foot + Vector3((k - 1.5) * 0.044 * u, 1.79 * u, 0.053), Vector3(0.016, 0.05, 0.004) * u, Color("6b2a1c"))
	var at := Transform3D(Basis.IDENTITY, Vector3(foot.x, foot.y, z + 0.09))
	var ribs := func(a: float, v: float) -> Color:
		var j := floori(v * 26.0)
		if j in [17, 19, 21] and absf(a) < 0.3 and absf(a) > 0.05:
			return skin.darkened(0.22)
		return skin.darkened(0.14) if absf(a) < 0.04 and j > 13 else skin
	for side: float in [-1.0, 1.0]: # the legs, one foot over the other
		limb(at * (Vector3(side * 0.055, 0.68, 0.02) * u), at * (Vector3(side * 0.035, 0.44, 0.07) * u), 0.062 * u, 0.046 * u, skin)
		limb(at * (Vector3(side * 0.035, 0.44, 0.07) * u), at * (Vector3(side * 0.012, 0.2, 0.02) * u), 0.046 * u, 0.03 * u, skin)
		box(at * (Vector3(side * 0.012, 0.15, 0.04) * u), Vector3(0.045, 0.1, 0.05) * u, skin)
		limb(at * (Vector3(side * 0.1, 1.24, 0.0) * u), at * (Vector3(side * 0.24, 1.31, 0.0) * u), 0.042 * u, 0.034 * u, skin)
		limb(at * (Vector3(side * 0.24, 1.31, 0.0) * u), at * (Vector3(side * 0.39, 1.38, -0.03) * u), 0.034 * u, 0.024 * u, skin)
		ball(at * (Vector3(side * 0.4, 1.39, -0.02) * u), Vector3(0.028, 0.03, 0.02) * u, one(Color("a8392c")), 6, 4)
	shell(at, [[0.66 * u, 0.11 * u, 0.075 * u, 0.01], [0.9 * u, 0.09 * u, 0.065 * u, 0.0], [1.14 * u, 0.13 * u, 0.075 * u, 0.0], [1.24 * u, 0.125 * u, 0.065 * u, 0.0], [1.3 * u, 0.045 * u, 0.045 * u, 0.01]], ribs, 24, 26)
	# The loincloth, knotted on one hip and hanging there.
	shell(at, [[0.6 * u, 0.125 * u, 0.09 * u, 0.012], [0.74 * u, 0.122 * u, 0.088 * u, 0.008], [0.8 * u, 0.108 * u, 0.078 * u, 0.004]], func(a: float, v: float) -> Color: return GILT if v < 0.13 else (Color("f3ecd9") if floori(absf(a) * 16.0) % 2 else Color("d9cfb6")), 24, 7, 9.0, 0.08)
	limb(at * (Vector3(0.12, 0.76, 0.05) * u), at * (Vector3(0.17, 0.5, 0.04) * u), 0.03 * u, 0.045 * u, Color("f3ecd9"))
	box(at * (Vector3(0.075, 1.07, 0.072) * u), Vector3(0.012, 0.04, 0.01) * u, Color("a8392c"))
	var hung := Transform3D(Basis(Vector3.BACK, -0.28) * Basis(Vector3.RIGHT, 0.22), at * (Vector3(0.025, 1.4, 0.04) * u))
	head(hung, 0.185 * u, Color("4a2d1b"), true, skin)
	for side: float in [-1.0, 1.0]:
		limb(hung * (Vector3(side * 0.07, 0.03, -0.01) * u), hung * (Vector3(side * 0.085, -0.14, 0.02) * u), 0.03 * u, 0.02 * u, Color("4a2d1b"))
	for k in 10: # the crown of thorns
		var a := TAU * k / 10.0
		box(hung * (Vector3(sin(a) * 0.078, 0.052, cos(a) * 0.085) * u), Vector3(0.05, 0.022, 0.02) * u, Color("5f4a26"), Basis(Vector3.UP, a) * Basis(Vector3.BACK, 0.5 if k % 2 else -0.5))

# --- Flowers -------------------------------------------------------------------------------------------------

## A bunch of flowers `size` (half its width, its height) from its foot: leaves below, blossoms of `tones` over them.
func posy(foot: Vector3, size: Vector2, tones: Array, seed_value: int, count := 34) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	for k in count / 2:
		var a := random.randf() * PI
		var from := foot + Vector3(cos(a) * size.x * 0.5, size.y * 0.2, random.randf_range(0.0, size.x * 0.5))
		var way := Vector2(cos(a), 0.35 + sin(a) * 0.8) * random.randf_range(0.6, 1.0)
		var tip := from + Vector3(way.x * size.x * 0.75, way.y * size.y * 0.8, 0.02)
		var across := Vector3(-way.y, way.x, 0.0).normalized() * 0.018
		quad(from, from.lerp(tip, 0.5) + across, tip, from.lerp(tip, 0.5) - across, Vector3.BACK, [Color("33551f"), Color("4c7a33"), Color("6d9a42")][k % 3])
	for k in count:
		var a := random.randf() * TAU
		var r := sqrt(random.randf())
		var p := Vector3(cos(a) * r * size.x, size.y * (0.45 + 0.55 * (1.0 - r * r) * random.randf_range(0.7, 1.0)) + sin(a) * 0.02, size.x * 0.3 + absf(sin(a)) * r * size.x * 0.5)
		var tone: Color = tones[random.randi_range(0, tones.size() - 1)]
		var petal := random.randf_range(0.024, 0.036)
		ball(foot + p, Vector3(petal, petal, petal * 0.7), func(_a: float, up: float) -> Color: return tone if up < 0.3 else tone.lightened(0.18), 5, 3)
