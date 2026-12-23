extends RefCounted
## Rotonda 2, the fountain plaza in front of SFJ (from "FOUNTAIN IN FRONT OF SFJ.png", "SFJ
## BUILDING AND FOUNTAIN.jpg", "SFJ AND FOUNTAIN SIDE VIEW.jpg" and 153048): a round drive on the
## plan's plot, between the road by the Epiphany (west) and the flag circle (east).
##
## From the rim in: a ring of pale ochre washed stone in cut lengths; a wide band of worn grey
## concrete; the disc of pale washed aggregate with a six-point star of wide white cobble bands across
## it, and in each gap between its points a dark ring cut off at the disc's edge. In the middle a low
## kerb round a mat of leafy ground cover, small black bollard lights at its edge; the pool in a rim of
## wide pale slabs with open joints that hang over deep teal water; a low ribbed bowl and eight frothy
## jets round it. Swan-neck lamps stand at the rim. An apron of the same concrete joins it to the road
## by the Epiphany; the flag circle's west flight comes down to it on the other side. Built from the
## campus kit (campus_kit.gd).

const Kit := preload("res://campus_kit.gd")

## The middle (the plan's plot), the rim, the inner disc, the lawn and the pool (radii).
const CENTER := Vector2(-196.6, 84.3)
const RIM := 9.6
const DISC := 7.5
const LAWN := 4.3
const POOL := 2.9
## The star's points' radius; the dark rings (their centres' radius, radius).
const STAR := 7.15
const ARC_AT := 5.6
const ARC_R := 2.25
## Levels: the drive (the roads' level), the lawn's top, the water.
const DRIVE_Y := -0.19
const LAWN_Y := 0.07
const WATER_Y := 0.1
## The apron west to the road by the Epiphany (x from its kerb to the middle, z), and east to the
## flag circle's west flight.
const APRON_W := Rect2(-207.05, 76.0, 10.45, 16.6)
const APRON_E := Rect2(-187.8, 85.6, 3.0, 2.6)
## Bollard lights round the lawn's edge (count), the tall lamps at the rim (angles: atan2(z, x)).
const BOLLARDS := 8
const LAMPS: Array[float] = [0.55, 1.9, 2.75, -2.2]
## The jets: how many, and their ring.
const JETS := 8
const JETS_R := 1.45
const BUILT_NAME := "Rotonda2"
## Facing north at SFJ from the drive, everything nearer than this (z, past the rim) is cut away.
const CUT_Z := 94.6
## North of the drive nothing is built until SFJ is: the ground goes into the haze from here to here (z).
const HAZE_NORTH: Array[float] = [68.0, 57.0]

static func walkable(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	if p.distance_to(CENTER) <= RIM:
		return true
	return APRON_W.has_point(p) or APRON_E.has_point(p)

static func blocked(x: float, z: float) -> bool:
	if not walkable(x, z):
		return false
	var p := Vector2(x, z)
	var r := p.distance_to(CENTER)
	if r < LAWN + 0.2:
		return true # the lawn and the fountain
	for i in BOLLARDS:
		if p.distance_to(_bollard(i)) < 0.25:
			return true
	return false

static func floor_height(x: float, z: float) -> float:
	return DRIVE_Y if walkable(x, z) else NAN

static func _bollard(i: int) -> Vector2:
	var a := TAU * (i + 0.5) / BOLLARDS
	return CENTER + Vector2(cos(a), sin(a)) * (LAWN + 0.24)

## 0..1: how far the drive's north view and its cut apply.
static func view_for(x: float, z: float) -> float:
	var p := Vector2(x, z)
	var round_part := 1.0 - smoothstep(RIM - 0.4, RIM + 0.8, p.distance_to(CENTER))
	var apron := 1.0 if APRON_E.grow(0.4).has_point(p) else 0.0
	return maxf(round_part, apron)

## The line across the ground (z) nearer than which everything is cut away, facing north.
static func cut_z(_x: float, z: float) -> float:
	return maxf(CUT_Z, z + 0.45)

# --- Building ---------------------------------------------------------------------------------

var w: RefCounted
var kit: Kit

func build(world_builder: RefCounted) -> void:
	w = world_builder
	kit = Kit.new(w)
	kit.grouped(BUILT_NAME, func() -> void:
		_drive()
		_star()
		_lights()
		_garden()
		_pool())

func _on(angle: float, radius: float, y: float) -> Vector3:
	return Vector3(CENTER.x + cos(angle) * radius, y, CENTER.y + sin(angle) * radius)

## The drive: a bed under it all and the aprons; the ochre ring at the rim with its joints, the grey
## band with its expansion joints and cracks, the pale disc.
func _drive() -> void:
	var bed: Material = w.worn("concrete", Color("b3afa6"))
	kit.cylinder(RIM + 0.05, 0.3, Vector3(CENTER.x, DRIVE_Y - 0.15, CENTER.y), bed, 64)
	for apron: Rect2 in [APRON_W, APRON_E]:
		kit.block(apron.position.x, apron.end.x, DRIVE_Y - 0.3, DRIVE_Y, apron.position.y, apron.end.y, bed)
	var rim := RIM - 0.62
	kit.ground_ring(CENTER, rim, RIM + 0.04, DRIVE_Y + 0.004, w.worn("washed", Color("fff2dc")))
	kit.ground_ring(CENTER, DISC, rim, DRIVE_Y + 0.003, w.worn("concrete", Color("9b9a98")))
	kit.ground_ring(CENTER, LAWN, DISC, DRIVE_Y + 0.004, w.worn("washed", Color("f2f6ff")))
	var joint: Material = w.material("plain", Color("6d6860"))
	for r in [rim, DISC]:
		kit.strip(Kit.arc(CENTER, r), 0.035, DRIVE_Y + 0.006, joint)
	for i in 44: # the rim's cut lengths, and every fourth one runs on across the grey band
		var a := TAU * i / 44.0
		var from := DISC if i % 4 == 0 else rim
		kit.piece(Vector3(RIM - from, 0.004, 0.022), _on(a, (from + RIM) / 2.0, DRIVE_Y + 0.005), joint, -a)
	for crack in [[Vector2(7.9, 2.2), 1.2, 5, 11], [Vector2(-3.4, 7.6), 3.4, 6, 12], [Vector2(-8.3, -2.6), -1.3, 5, 13], [Vector2(4.6, 6.9), 2.6, 4, 14]]:
		kit.crack(CENTER + crack[0], crack[1], crack[2], crack[3], DRIVE_Y + 0.003, Rect2(CENTER - Vector2(RIM, RIM), Vector2(RIM, RIM) * 2.0))
	w._litter(_leaves(), 8101)

## A few fallen leaves on the drive, more along the kerb of the lawn.
func _leaves() -> Array[Vector3]:
	var random := RandomNumberGenerator.new()
	random.seed = 8102
	var places: Array[Vector3] = []
	for i in 46:
		var r := LAWN + 0.1 + pow(random.randf(), 1.8) * 4.8
		places.append(_on(random.randf() * TAU, r, DRIVE_Y + 0.012))
	return places

## The dark rings in the gaps between the star's points, cut off at the disc's edge and the lawn's; over
## them the six-point star: two triangles of white cobble bands, their points on the disc's edge.
func _star() -> void:
	var dark: Material = w.worn("washed", Color("7f7a75"))
	for k in 6:
		var middle := CENTER + Vector2.from_angle(TAU * k / 6.0) * ARC_AT
		var run := PackedVector2Array()
		for p in Kit.arc(middle, ARC_R, TAU * k / 6.0, TAU * k / 6.0 + TAU):
			var r := p.distance_to(CENTER)
			if r < DISC - 0.1 and r > LAWN + 0.1:
				run.append(p)
			elif run.size() > 1:
				kit.strip(run, 0.36, DRIVE_Y + 0.007, dark)
				run = PackedVector2Array()
			else:
				run.clear()
		if run.size() > 1:
			kit.strip(run, 0.36, DRIVE_Y + 0.007, dark)
	var bands := []
	for start in [PI / 2.0, -PI / 2.0]:
		for k in 3:
			var a := CENTER + Vector2.from_angle(start + TAU * k / 3.0) * STAR
			var b := CENTER + Vector2.from_angle(start + TAU * (k + 1) / 3.0) * STAR
			# (the band stops at the lawn's kerb where it would cross it)
			var half := a.distance_to(b) / 2.0
			var near := ((a + b) / 2.0).distance_to(CENTER)
			var hidden := sqrt(maxf(0.0, pow(LAWN + 0.12, 2.0) - near * near)) / (half * 2.0)
			if hidden > 0.0:
				bands.append([PackedVector2Array([a, a.lerp(b, 0.5 - hidden)]), 3])
				bands.append([PackedVector2Array([a.lerp(b, 0.5 + hidden), b]), 3])
			else:
				bands.append([PackedVector2Array([a, b]), 3])
	kit.cobbles(bands, DRIVE_Y + 0.008, 8110)

func _lights() -> void:
	for i in BOLLARDS:
		var at := _bollard(i)
		kit.bollard(Vector3(at.x, DRIVE_Y, at.y), 0.6)
	for a in LAMPS:
		kit.swan_lamp(_on(a, RIM + 0.35, DRIVE_Y), Vector3(-cos(a), 0, -sin(a)), 4.4, 4.0, 10.0)

## The mat of ground cover round the pool in its low kerb, a few leaves fallen on it.
func _garden() -> void:
	var kerb: Array[Vector3] = [Vector3(DRIVE_Y - 0.05, LAWN, 0), Vector3(LAWN_Y - 0.02, LAWN, 0), Vector3(LAWN_Y, LAWN - 0.02, 0), Vector3(LAWN_Y, LAWN - 0.13, 0), Vector3(LAWN_Y - 0.12, LAWN - 0.13, 0)]
	kit.turned(Vector3(CENTER.x, 0.0, CENTER.y), kerb, w.material("concrete", Color("c9c6be")), 0, 72)
	kit.ground_ring(CENTER, POOL - 0.1, LAWN - 0.13, LAWN_Y - 0.05, w.material("dirt", Color("4d4a33")))
	var area := Rect2(CENTER - Vector2(LAWN, LAWN), Vector2(LAWN, LAWN) * 2.0)
	kit.ground_cover(Kit.scatter(area, LAWN_Y - 0.07, 0.25, 8120, func(p: Vector2) -> bool:
		var r := p.distance_to(CENTER)
		return r > POOL + 0.12 and r < LAWN - 0.24), 8121)
	var random := RandomNumberGenerator.new()
	random.seed = 8122
	var fallen: Array[Vector3] = []
	for i in 34:
		fallen.append(_on(random.randf() * TAU, random.randf_range(POOL + 0.2, LAWN - 0.3), LAWN_Y + 0.17))
	w._litter(fallen, 8123)

## The pool: its dark wall, the water, the slabs of the rim hanging over it, the ribbed stone bowl in the
## middle and the eight jets, a pale light in it at night.
func _pool() -> void:
	var inner := POOL - 0.72
	kit.cylinder(POOL - 0.02, 0.2, Vector3(CENTER.x, WATER_Y - 0.1, CENTER.y), w.material("plain", Color("20383a")), 48)
	var feet: Array = []
	var churn: Array[Vector3] = []
	for i in JETS:
		var a := TAU * (i + 0.5) / JETS
		var foot := _on(a, JETS_R, WATER_Y)
		feet.append([foot, 1.22 + 0.16 * sin(i * 2.4)])
		churn.append(Vector3(foot.x, foot.z, 0.3))
	churn.append(Vector3(CENTER.x, CENTER.y, 0.62))
	var sheet := CylinderMesh.new()
	sheet.top_radius = POOL - 0.1
	sheet.bottom_radius = POOL - 0.1
	sheet.height = 0.02
	sheet.radial_segments = 48
	sheet.rings = 1
	kit.water(sheet, Vector3(CENTER.x, WATER_Y, CENTER.y), churn)
	kit.rim_slabs(Vector3(CENTER.x, WATER_Y + 0.1, CENTER.y), inner, POOL + 0.06, 22, 0.05, 0.075, w.worn("washed", Color("dfe6ea")))
	var stone: Material = w.material("concrete", Color("c9cdcb"))
	var ring: Array[Vector3] = [Vector3(-0.05, 0.4, 0), Vector3(0.1, 0.42, 0), Vector3(0.14, 0.56, 1), Vector3(0.3, 0.62, 1), Vector3(0.34, 0.64, 0), Vector3(0.4, 0.64, 0), Vector3(0.42, 0.61, 0), Vector3(0.42, 0.48, 0), Vector3(0.34, 0.45, 0)]
	kit.turned(Vector3(CENTER.x, WATER_Y, CENTER.y), ring, stone, 26, 52)
	kit.cylinder(0.46, 0.02, Vector3(CENTER.x, WATER_Y + 0.35, CENTER.y), w.material("plain", Color("2d5a5a")), 24)
	kit.jets(feet)
	kit.omni(Vector3(CENTER.x, WATER_Y + 1.0, CENTER.y), 1.6, 5.5, Color("bfe6ea"))
