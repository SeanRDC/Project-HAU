extends RefCounted
## The chapel's inside, from Sean's photos (assets/CHAPEL: "images (4)", "(5)", "(8)", "(9)", "(10)") and the drawing
## measured off them that Sean approved (2026-12-31).
##
## A white aisle between black edges runs up to the altar through two blocks of dark pews. Over them a cream vault
## springs from the beams along the sides; at every bay a pointed side vault runs in from a yellow window, edged with
## brown-gold ribs. Before the altar it gives way to a blue vault full of gold stars, four gold ribs up to a round
## tracery. Under that a round platform of four steps carries the altar table, and in a deep pointed niche stands the
## carved screen with its saints, a smaller altar on either side. Two white panelled rooms open to left and right.
##
## Everything is in chapel metres (chapel.gd). The view inside (aps.gd) faces the altar, low, over the doors. A view
## that looks down, however little, never sees a level ceiling from below: so its ceilings and lamps (ONLY) are a stage
## set that climbs towards the doors, as they do in a photo taken from the aisle. What stands at its true height
## (GROUP) is drawn from outside too, through the glass.

const Kit := preload("res://campus_kit.gd")
const Chapel := preload("res://areas/chapel.gd")
const Altar := preload("res://areas/chapel_altar.gd")

const GROUP := "ChapelInside"
const ONLY := "ChapelOnlyInside"
const LIGHTS := "ChapelInsideLights"
## The camera's layers in here (aps.gd): LAYER for what the view inside shares with the one outside, LAYER_ONLY for
## what it alone shows.
const LAYER := 8
const LAYER_ONLY := 16

## The view: how steeply it looks down, from how far, the width it glides to and the widest it goes.
const PITCH := 6.5
const DISTANCE := 60.0
const WIDTH := 26.0
const CAP := 32.0
## The frame's lower edge lies on the terrace this far before the glass (x), and the student stands at least this
## much of the frame's height over it.
const FRAME_FROM := -5.2
const FRAME_FEET := 0.3
## In a side room everything before this line (x) is cut away: the hall's own side wall would stand in front.
const ROOM_CUT := 24.4

## The pews: the first row's back, from row to row, how many, and where a row starts by the aisle.
const PEW := {"first": 3.0, "step": 1.05, "rows": 18, "inner": 1.3}
const AISLE := Vector2(0.92, 1.27) ## the white, and the outside of its black edges
## The vault: where it springs, its middle line's height at the doors, before the altar and over the altar's wall.
const SPRING := 4.8
const CROWNS := [[0.6, 15.6], [23.74, 11.5], [32.43, 8.4]]
const RIB_TIP := 1.2 ## a bay's two ribs meet this far from the middle line
const RIB_FOOT := 2.55 ## and start this far either side of its middle
## The starred vault: from, to (x), half its width at either end.
const STAR := {"from": 23.74, "to": 32.43, "near": 6.35, "far": 6.6}
const MEDAL := Vector2(28.14, 1.38) ## the round tracery in it: its middle, its radius
## The bowl lamps, a pair to a bay: x, how far from the middle line, their rims' height.
const LAMPS := [[3.4, 7.0, 10.5], [9.2, 5.9, 9.75], [14.74, 4.95, 8.8], [20.7, 4.1, 7.5]]
## The side rooms: their back wall (x), their far end (from the middle line), their height and that of the panelling.
const ROOM := {"wall": 32.2, "end": 17.2, "top": 9.2, "panel": 4.7}
## Their chairs: the first row (from the middle line), how many rows, from row to row, and the way through them (x).
const CHAIR_ROWS := Vector3(9.7, 6, 1.05)
const CHAIR_WAY := 28.75
## The Guardian Angel's stand in the south room; the saints on stands by the hall's pillars [along the wall, side].
const ANGEL := Vector2(31.3, 8.35)
const SAINTS := [[6.01, -1.0], [18.03, -1.0], [6.01, 1.0], [18.03, 1.0]]
## The television on an arm at each side's last pillar: x, from and to (off the middle line), its foot and top.
const TV := [23.2, 6.2, 7.05, 2.2, 2.72]

# --- Its shape --------------------------------------------------------------------------------

## The vault's foot on a side wall, from the middle line.
static func wall(x: float) -> float:
	return Chapel.SIDE.y - 0.222 * (x - Chapel.SIDE.x) - 0.5

static func crown(x: float) -> float:
	for i in CROWNS.size() - 1:
		if x <= CROWNS[i + 1][0]:
			return lerpf(CROWNS[i][1], CROWNS[i + 1][1], clampf((x - CROWNS[i][0]) / (CROWNS[i + 1][0] - CROWNS[i][0]), 0.0, 1.0))
	return CROWNS[CROWNS.size() - 1][1]

## How high the arch stands at `t` of its half width, 0 to 1.
static func arch(t: float) -> float:
	return pow(maxf(0.0, 1.0 - t * t), 0.72)

static func vault(x: float, z: float) -> float:
	return SPRING + (crown(x) - SPRING) * arch(z / wall(x))

static func bay_middle(k: int) -> float:
	return Chapel.SIDE.x + (k + 0.5) * Chapel.BAY * Chapel.COS

static func pew_end(x: float) -> float:
	return 8.8 - 0.235 * (x - 2.0)

static func _facing(kit: Kit, side: float) -> Kit:
	return Kit.new(kit.w, Chapel.TILT if side > 0.0 else PI - Chapel.TILT, kit.frame * Vector3(Chapel.SIDE.x, 0.0, side * Chapel.SIDE.y))

# --- Walking ----------------------------------------------------------------------------------

static func floor_height(x: float, z: float) -> float:
	var p := Chapel.to_chapel(x, z)
	return Chapel.FLOOR + Altar.platform(p) if Chapel.in_hall(p) else NAN

## The two blocks of pews, and the altar with what stands before it.
static func blocked(x: float, z: float) -> bool:
	var p := Chapel.to_chapel(x, z)
	if not Chapel.in_hall(p):
		return false
	var away := absf(p.y)
	var last: float = PEW["first"] + PEW["step"] * (PEW["rows"] - 1)
	return (p.x > float(PEW["first"]) - 0.3 and p.x < last + 0.72 and away > float(PEW["inner"]) - 0.1 and away < pew_end(p.x) + 0.25) or Altar.blocked(p) or room_blocked(p) \
		or SAINTS.any(func(place: Array) -> bool: return p.distance_to(Chapel.beside(place[0], -0.95, place[1])) < 0.5)

## In a side room: its walls, the two blocks of chairs with a way between them, the angel's stand.
static func room_blocked(p: Vector2) -> bool:
	var away := absf(p.y)
	if p.x < 23.4 or away < 7.0:
		return false
	if away > ROOM["end"] - 0.3 or p.x > ROOM["wall"] - 0.3 or (p.distance_to(ANGEL) < 0.55):
		return true
	if away < CHAIR_ROWS.x - 0.3 or away > CHAIR_ROWS.x + (CHAIR_ROWS.y - 1.0) * CHAIR_ROWS.z + 0.75:
		return false
	return p.x > _chairs_from(away) - 0.35 and absf(p.x - CHAIR_WAY) > 0.42

static func _chairs_from(away: float) -> float:
	return maxf(25.2, float(Chapel.wing_at(minf(away + 0.6, ROOM["end"]))[0]) + 1.3)

## How far into a side room a spot is: 0 before the altar, 1 past the room's opening.
static func room_for(x: float, z: float) -> float:
	var p := Chapel.to_chapel(x, z)
	return smoothstep(6.9, 7.9, absf(p.y)) if p.x > 23.4 and Chapel.in_hall(p) else 0.0

# --- Building it ------------------------------------------------------------------------------

var w: RefCounted
var kit: Kit
var white: Material
var trim: Material
var gold: Material
var dark: Material

func build(world: RefCounted) -> void:
	w = world
	kit = Kit.new(w, 0.0, Vector3(Chapel.ORIGIN.x, Chapel.FLOOR, Chapel.ORIGIN.y))
	white = w.material("plain", Color("f6f3ee"))
	trim = w.material("plain", Color("f3efe4"))
	gold = w.glow(Color("d9a441"), 0.12, 0.3)
	dark = w.material("plain", Color("2a2523"))
	kit.grouped(GROUP, func() -> void:
		_floor()
		_pews()
		w._flush()
		var pews: int = w.root.get_child_count()
		for side: float in [-1.0, 1.0]:
			_side(side)
		Altar.new().build(kit, CROWNS[2][1], SPRING - 0.05, STAR["far"])
		_saints()
		kit.grouped(ONLY, func() -> void:
			_threshold()
			for side: float in [-1.0, 1.0]:
				_daylight(side)
				_side_vaults(side)
				_room(side)
			_crown()
			_stars()
			_medallion()
			_lamps())
		_lights()
		# (under a roof: the sun that comes in through the glass finds the pews, the rest needs no shadow)
		w._flush()
		for part: Node in w.root.get_children().slice(pews):
			for thing in [part] + part.find_children("*", "GeometryInstance3D", true, false):
				if thing is GeometryInstance3D:
					(thing as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)

## A material that shines by itself, brighter by day or by night, its own colour under other light `tone`.
func _shining(tone: Color, light: Color, day: float, night: float) -> StandardMaterial3D:
	var made := (w.material("plain", tone) as StandardMaterial3D).duplicate() as StandardMaterial3D
	made.emission_enabled = true
	made.emission = light
	made.emission_energy_multiplier = day
	w.glows.append([made, day, night])
	return made

# --- The hall ---------------------------------------------------------------------------------

## Cream tiles up to the glass, the white aisle between its black edges.
func _floor() -> void:
	var outline := PackedVector2Array([Chapel.beside(-0.3, -0.1, -1.0), Chapel.beside(-0.3, -0.1), Chapel.beside(24.0, -0.1), Vector2(24.1, 7.4), Vector2(32.5, 7.4),
		Vector2(32.5, -7.4), Vector2(24.1, -7.4), Chapel.beside(24.0, -0.1, -1.0)])
	kit.flat(outline, Chapel.FLOOR + 0.008, w.material("floor", Color(1.12, 1.13, 1.1)))
	var marble: Material = w.material("plain", Color("f7f4ec"))
	var joint: Material = w.material("plain", Color("dcd6c9"))
	kit.block(0.7, 23.2, -0.02, 0.024, -AISLE.x, AISLE.x, marble)
	for z: float in [-0.31, 0.31]:
		kit.block(0.7, 23.2, 0.0, 0.03, z - 0.012, z + 0.012, joint)
	for side: float in [-1.0, 1.0]:
		kit.block(0.7, 23.2, -0.02, 0.022, side * AISLE.x, side * AISLE.y, w.material("plain", Color("24272b")))

## A pew's end, seen from the side: (back, up), a pointed top over the back, sloping down to the seat's front.
const PEW_END: Array[Vector2] = [Vector2(-0.1, 0), Vector2(-0.1, 0.78), Vector2(-0.05, 0.93), Vector2(0.03, 1.02), Vector2(0.11, 0.93), Vector2(0.16, 0.78),
	Vector2(0.18, 0.62), Vector2(0.5, 0.56), Vector2(0.52, 0)]

func _pews() -> void:
	var wood: Material = w.material("plain", Color("3b2822"))
	var rail: Material = w.material("plain", Color("634537"))
	var seat: Material = w.material("plain", Color("4a332a"))
	for row: int in PEW["rows"]:
		var x: float = PEW["first"] + PEW["step"] * row
		var inner: float = PEW["inner"]
		var end := pew_end(x)
		for side: float in [-1.0, 1.0]:
			kit.block(x, x + 0.05, 0.12, 0.86, side * inner, side * end, wood)
			kit.block(x - 0.025, x + 0.075, 0.84, 0.91, side * inner, side * end, rail)
			kit.block(x + 0.05, x + 0.46, 0.4, 0.45, side * inner, side * end, seat)
			kit.block(x + 0.3, x + 0.34, 0.0, 0.4, side * inner, side * end, wood)
			for z: float in [inner + 0.035, end - 0.035]:
				kit.prism(PackedVector2Array(PEW_END), 0.07, Vector3(x, 0, side * z), wood)
			# The gold cross on the end by the aisle.
			var face := side * (inner - 0.008)
			kit.block(x + 0.012, x + 0.048, 0.62, 0.86, face - 0.008, face + 0.008, gold)
			kit.block(x - 0.035, x + 0.095, 0.745, 0.78, face - 0.008, face + 0.008, gold)

## A side wall's inner face: the pierced frieze between two mouldings on the beam, a white air conditioner under it in
## every bay, on the pillars a small gilt angel and a black loudspeaker.
func _side(side: float) -> void:
	var here := _facing(kit, side)
	var length := Chapel.BAY * Chapel.BAYS
	var span := func(a: float, b: float, y0: float, y1: float, z0: float, z1: float, made: Material) -> void:
		here.block(side * a, side * b, y0, y1, z0, z1, made)
	span.call(0.5, length + 0.1, 3.6, 3.68, -0.4, -0.3, trim)
	span.call(0.5, length + 0.1, 3.68, 3.76, -0.36, -0.3, trim)
	span.call(0.5, length + 0.1, 4.5, 4.58, -0.38, -0.3, trim)
	span.call(0.5, length + 0.1, 4.58, 4.7, -0.46, -0.3, trim)
	span.call(0.5, length + 0.1, 4.7, 4.82, -0.56, -0.3, trim)
	var shade: Material = w.material("plain", Color("b9b8ae"))
	var body: Material = w.material("plain", Color("eceeec"))
	for k in Chapel.BAYS:
		var a := k * Chapel.BAY + 0.62
		var b := (k + 1) * Chapel.BAY - 0.62
		span.call(a, b, 3.8, 4.46, -0.315, -0.3, shade)
		var count := 11
		for i in count:
			var x0 := lerpf(a, b, float(i) / count)
			var x1 := lerpf(a, b, (i + 1.0) / count)
			here.bar(Vector3(side * x0, 3.8, -0.33), Vector3(side * x1, 4.46, -0.33), 0.022, trim)
			here.bar(Vector3(side * x1, 3.8, -0.33), Vector3(side * x0, 4.46, -0.33), 0.022, trim)
		# (the unit hangs under the frieze in the half towards the altar, blowing out along the wall)
		var unit := lerpf(a, b, 0.7)
		span.call(unit - 0.8, unit + 0.8, 3.4, 3.62, -0.95, -0.42, body)
		span.call(unit - 0.7, unit + 0.7, 3.38, 3.4, -0.9, -0.5, dark)
		# (between two bays: the pillars' inner faces are at -0.3, their mouldings to -0.4)
		var c := (k + 1) * Chapel.BAY + (-0.31 if k == Chapel.BAYS - 1 else 0.0)
		span.call(c - 0.09, c + 0.09, 1.95, 2.24, -0.5, -0.36, dark)
		var angel := here.frame * Vector3(side * c, 2.86, -0.4)
		_gilt_angel(Kit.new(w, here.turn + PI, angel))
	var screen := _shining(Color("1c2740"), Color("3f78d8"), 0.7, 0.8)
	kit.block(TV[0], TV[0] + 0.05, TV[3], TV[4], side * TV[1], side * TV[2], dark)
	kit.block(TV[0] - 0.008, TV[0], TV[3] + 0.03, TV[4] - 0.03, side * (TV[1] + 0.03), side * (TV[2] - 0.03), screen)
	kit.block(TV[0] - 0.012, TV[0] - 0.008, TV[3] + 0.03, TV[3] + 0.2, side * (TV[1] + 0.03), side * (TV[2] - 0.03), _shining(Color("3a5a86"), Color("bcd6f4"), 0.6, 0.7))
	kit.bar(Vector3(TV[0] + 0.05, (TV[3] + TV[4]) / 2.0, side * (TV[2] - 0.3)), Vector3(23.65, (TV[3] + TV[4]) / 2.0, side * 6.7), 0.03, dark)

## A small gilt angel on a wall: robe, head, two wings.
func _gilt_angel(at: Kit) -> void:
	at.form(Vector3.ZERO, [[0.0, 0.07, 0.04, 0.0], [0.16, 0.05, 0.04, 0.0], [0.32, 0.075, 0.045, 0.0], [0.38, 0.03, 0.03, 0.0]], gold, 0.0, 8)
	var head := SphereMesh.new()
	head.radius = 0.045
	head.height = 0.09
	head.radial_segments = 8
	head.rings = 4
	at.mesh(head, Vector3(0, 0.43, 0.01), gold)
	for way: float in [-1.0, 1.0]:
		at.prism(PackedVector2Array([Vector2(way * 0.03, 0.2), Vector2(way * 0.2, 0.36), Vector2(way * 0.17, 0.5), Vector2(way * 0.04, 0.34)]), 0.02, Vector3(0, 0, -0.03), gold)

## Saints as tall as a child on wooden stands before the pillars, turned to the pews and the doors.
func _saints() -> void:
	var looks := [[Color("efe6d6"), Color("a8322c"), Color("d9b65a"), "book", false], [Color("e9dcc0"), Color("8a6a42"), Color("c9a24a"), "cross", false],
		[Color("eae3d2"), Color("7d5a38"), Color("b98a3c"), "child", false], [Color("f1ece0"), Color("3c5f9c"), Color("e0d3ae"), "cross", true]]
	for i in SAINTS.size():
		var side: float = SAINTS[i][1]
		var p := Chapel.beside(SAINTS[i][0], -0.95, side)
		var at := Kit.new(w, atan2(-1.0, -side * 0.7), kit.frame * Vector3(p.x, 0.0, p.y))
		at.block(-0.24, 0.24, 0.0, 0.08, -0.24, 0.24, dark)
		at.block(-0.19, 0.19, 0.08, 0.86, -0.19, 0.19, w.material("plain", Color("5a3b2a")))
		at.block(-0.25, 0.25, 0.86, 0.93, -0.25, 0.25, w.material("plain", Color("6d4a34")))
		var carver := Altar.new()
		carver.prepare(kit, at)
		carver.saint(Vector3(0, 0.93, 0), 1.05, looks[i][0], looks[i][1], looks[i][2], looks[i][3], looks[i][4])

# --- What only the view inside shows ------------------------------------------------------------

## A side room: white walls panelled with tall pointed arches, rows of chairs turned to the altar, a bowl lamp. Its
## round wall with the windows is on the camera's side: only its foot is left standing. In the south room the Guardian
## Angel from the photos of a mass.
func _room(side: float) -> void:
	var back: float = ROOM["wall"]
	var end: float = ROOM["end"]
	var panel: float = ROOM["panel"]
	var top: float = ROOM["top"]
	var line := PackedVector2Array()
	for p in Chapel.wing():
		if p.y > 7.0 and p.y < end:
			line.append(Vector2(p.x + 0.3, p.y * side))
	var last := Vector2(float(Chapel.wing_at(end)[0]) + 0.3, end * side)
	line.append(last)
	var outline := PackedVector2Array([Vector2(24.0, 6.9 * side)])
	outline.append_array(line)
	outline.append_array([Vector2(back + 0.05, end * side), Vector2(back + 0.05, 7.35 * side), Vector2(24.0, 7.35 * side)])
	kit.flat(outline, Chapel.FLOOR + 0.004, w.material("floor", Color(1.12, 1.13, 1.1)))
	var foot := PackedVector3Array()
	for p in line:
		foot.append(Vector3(p.x - 0.1, 0.24, p.y))
	kit.sweep(foot, 0.3, 0.3, trim)
	# The walls: panelled below, plain above, a moulding between.
	var shade: Material = w.material("plain", Color("c9c4ba"))
	var east := Kit.new(w, -PI / 2.0, kit.frame * Vector3(back, 0.0, 0.0))
	var south := Kit.new(w, PI if side > 0.0 else 0.0, kit.frame * Vector3(0.0, 0.0, end * side))
	east.block(side * 5.2, side * (end + 0.1), panel, top, -0.32, -0.27, white) # (behind the altar wall's shoulder)
	for wall_of: Array in [[east, side * 7.35, side * end, side * 0.62], [south, (-1.0 if side > 0.0 else 1.0) * last.x, (-1.0 if side > 0.0 else 1.0) * back, 0.0]]:
		var on: Kit = wall_of[0]
		var a: float = wall_of[1]
		var b: float = wall_of[2]
		on.block(a, b, 0.0, top, -0.1, 0.0, white)
		on.block(a, b, 0.0, 0.16, 0.0, 0.05, trim)
		on.block(a, b, panel, panel + 0.1, 0.0, 0.09, trim)
		on.block(a, b, panel - 0.07, panel, 0.0, 0.05, shade)
		var count := maxi(1, roundi(absf(b - a) / 0.6))
		var step := (b - a) / count
		for k in count:
			# (tall arches that cross each other at their heads)
			var x := a + (k + 0.5) * step
			for run: PackedVector2Array in [Altar._lancet(x, absf(step) / 2.0, 0.2, 4.45, 5), Altar._lancet(x, absf(step) * 0.3, 0.2, 3.9, 4)]:
				for i in run.size() - 1:
					on.bar(Vector3(run[i].x, run[i].y, 0.006), Vector3(run[i + 1].x, run[i + 1].y, 0.006), 0.014, shade)
	# Its ceiling, climbing to the view like the hall's.
	kit.surface(1, 1, func(u: float, v: float) -> Vector3:
		return Vector3(lerpf(back, 24.0, u), lerpf(top, top + 2.6, u), side * lerpf(7.0, end + 0.1, v)), Vector3.DOWN, _shining(Color("eae5da"), Color("fff0d8"), 0.34, 0.2))
	var amber := _shining(Color("f0c26a"), Color("ffcf7a"), 0.75, 1.5)
	bowl_lamp(kit, Vector3(28.6, 6.4, side * 11.6), 10.1, amber, w.material("plain", Color("332a22")))
	# The chairs.
	var seat: Material = w.material("plain", Color("5a3a2b"))
	var frame: Material = w.material("plain", Color("2c2825"))
	for row in int(CHAIR_ROWS.y):
		var z := CHAIR_ROWS.x + row * CHAIR_ROWS.z
		var x := 31.35
		while x > _chairs_from(z):
			if absf(x - CHAIR_WAY) > 0.6:
				kit.block(x - 0.22, x + 0.22, 0.42, 0.47, side * z, side * (z + 0.42), seat)
				kit.block(x - 0.22, x + 0.22, 0.6, 0.92, side * (z + 0.42), side * (z + 0.46), seat)
				for leg: Array in [[-0.2, 0.02, 0.42], [0.2, 0.02, 0.42], [-0.2, 0.43, 0.9], [0.2, 0.43, 0.9]]:
					kit.block(x + leg[0] - 0.015, x + leg[0] + 0.015, 0.0, leg[2], side * (z + leg[1] - 0.015), side * (z + leg[1] + 0.015), frame)
			x -= 0.58
	if side > 0.0:
		var carver := Altar.new()
		var stand := Kit.new(w, -PI / 2.0, kit.frame * Vector3(ANGEL.x, 0.0, ANGEL.y))
		stand.block(-0.42, 0.42, 0.0, 0.08, -0.3, 0.3, dark)
		stand.block(-0.36, 0.36, 0.08, 0.72, -0.25, 0.25, w.material("plain", Color("6b4530")))
		stand.block(-0.44, 0.44, 0.72, 0.8, -0.32, 0.32, w.material("plain", Color("85583c")))
		carver.prepare(kit, stand)
		carver.guardian(Vector3(0, 0.8, 0))

## The terrace's edge before the glass, where the hall is cut open towards the camera, and its two corner piers.
func _threshold() -> void:
	kit.flat(PackedVector2Array([Vector2(-6.4, -11.4), Vector2(-6.4, 11.4), Vector2(0.7, 11.4), Vector2(0.7, -11.4)]), Chapel.FLOOR, w.material("travertine", Color("f3e2c6")))
	kit.block(Chapel.GLASS_X - 0.06, Chapel.GLASS_X + 0.06, 0.0, 0.03, -Chapel.GLASS, Chapel.GLASS, w.material("plain", Color("aeb3b3")))
	for side: float in [-1.0, 1.0]:
		kit.block(0.3, 1.0, 0.0, SPRING, side * 10.95, side * 11.95, trim)
		kit.block(0.24, 1.06, 0.0, 0.34, side * 10.88, side * 12.0, trim)

## The daylight outside a side's glass: pale sky over the lawn's green.
func _daylight(side: float) -> void:
	var here := _facing(kit, side)
	var sky := _shining(Color("2f3d46"), Color("eaf3f1"), 0.92, 0.03)
	var green := _shining(Color("252b22"), Color("b4c39a"), 0.6, 0.02)
	var length := Chapel.BAY * Chapel.BAYS
	here.block(side * 0.8, side * length, 1.0, 3.7, 0.5, 0.52, sky)
	here.block(side * 0.8, side * length, -0.1, 1.0, 0.5, 0.52, green)

## The pointed side vaults over a side's windows, the ribs along their edges, the vault between them.
func _side_vaults(side: float) -> void:
	var cool: Material = w.material("plain", Color("eef1f0"))
	var web := _shining(Color("f7e2ae"), Color("ffd98c"), 0.24, 0.08)
	var pane := _shining(Color("d9b765"), Color("ffe08a"), 0.95, 0.12)
	var rib: Material = w.material("plain", Color("b9853e"))
	var lead: Material = w.material("plain", Color("b28c46"))
	var on := func(x: float, v: float) -> Vector3:
		var z := lerpf(wall(x), RIB_TIP, v)
		return Vector3(x, vault(x, z), z * side)
	var radius := (2.4 * 2.4 + 3.62 * 3.62) / (2.0 * 2.4)
	var point := func(t: float) -> float: return radius * sin(acos(1.0 - 2.4 * (1.0 - absf(t)) / radius)) / 3.62
	for k in Chapel.BAYS:
		var middle := bay_middle(k)
		var top := SPRING + 3.7 * (1.0 + 0.3 * ((crown(middle) - SPRING) / 3.6 - 1.0))
		kit.surface(20, 14, func(u: float, v: float) -> Vector3:
			var t := u * 2.0 - 1.0
			var x := middle + t * RIB_FOOT * (1.0 - v)
			var edge: Vector3 = on.call(middle + (-1.0 if t < 0.0 else 1.0) * RIB_FOOT * (1.0 - v), v)
			return Vector3(x, lerpf(edge.y, lerpf(top, vault(middle, RIB_TIP), v), point.call(t)), lerpf(wall(x), RIB_TIP, v) * side), Vector3.DOWN, web)
		for way: float in [-1.0, 1.0]:
			var line := PackedVector3Array()
			for i in 23:
				var p: Vector3 = on.call(middle + way * RIB_FOOT * (1.0 - i / 22.0), i / 22.0)
				line.append(p - Vector3(0, 0.02, 0))
			kit.sweep(line, 0.26, 0.17, rib)
		# The window in the wall: yellow glass, two mullions and a transom.
		var glass := func(t: float, v: float, out: float) -> Vector3:
			var x := middle + t * RIB_FOOT
			return Vector3(x, lerpf(SPRING - 0.02, SPRING + (top - SPRING) * float(point.call(t)), v), (wall(x) + out) * side)
		kit.surface(20, 1, func(u: float, v: float) -> Vector3: return glass.call(u * 2.0 - 1.0, v, 0.02), Vector3(0, 0, -side), pane)
		for t: float in [-0.36, 0.36]:
			kit.bar(glass.call(t, 0.0, -0.03), glass.call(t, 1.0, -0.03), 0.035, lead)
		for v: float in [0.32, 0.64]:
			kit.bar(glass.call(-0.8, v, -0.03), glass.call(0.8, v, -0.03), 0.028, lead)
	for k in Chapel.BAYS + 1:
		kit.surface(6, 16, func(u: float, v: float) -> Vector3:
			var a := bay_middle(k - 1) + RIB_FOOT * (1.0 - v) if k else 0.6
			var b := bay_middle(k) - RIB_FOOT * (1.0 - v) if k < Chapel.BAYS else float(STAR["from"])
			return on.call(lerpf(a, b, u), v), Vector3.DOWN, cool)

## The vault's middle, the thick edge where the view cuts it open, and round that the dark the gym's hall has too, over
## what the first bay's windows reach past it.
func _crown() -> void:
	var night := StandardMaterial3D.new()
	night.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	night.albedo_color = Color(0.075, 0.068, 0.062) # (aps.gd CUT_COLOR)
	night.disable_fog = true
	var rim := func(u: float) -> Vector2:
		var t := sin((u * 2.0 - 1.0) * PI / 2.0)
		return Vector2((wall(0.6) + 0.4) * t, SPRING + (crown(0.6) - SPRING + 0.4) * arch(t))
	var around := kit.surface(48, 1, func(u: float, v: float) -> Vector3:
		var p: Vector2 = rim.call(u)
		return Vector3(0.54, lerpf(p.y, 26.0, v), p.x), Vector3.LEFT, night)
	around.name = "ChapelDark"
	around.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for side: float in [-1.0, 1.0]:
		for part: Array in [[0.2, -1.0, 12.0, 30.0], [0.55, SPRING - 0.1, 11.4, 12.2]]: # (past the corner pier, and over it)
			var beyond := kit.surface(1, 1, func(u: float, v: float) -> Vector3:
				return Vector3(part[0], lerpf(part[1], 26.0, v), side * lerpf(part[2], part[3], u)), Vector3.LEFT, night)
			beyond.name = "ChapelDarkSide"
			beyond.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	kit.surface(24, 8, func(u: float, v: float) -> Vector3:
		var x := lerpf(0.6, STAR["from"], u)
		var z := RIB_TIP * (v * 2.0 - 1.0)
		return Vector3(x, vault(x, z), z), Vector3.DOWN, w.material("plain", Color("eef1f0")))
	kit.surface(48, 1, func(u: float, v: float) -> Vector3:
		var t := sin((u * 2.0 - 1.0) * PI / 2.0)
		var half := wall(0.6)
		return Vector3(0.58, SPRING + (crown(0.6) - SPRING + 0.45 * v) * arch(t), (half + 0.45 * v) * t), Vector3.LEFT, trim)

## The blue vault over the altar: four cells, each a pointed fall from the middle to one side, gold stars all over,
## gold ribs between the cells and round the edges.
func _stars() -> void:
	var blue := _shining(Color("31509f"), Color("3450ac"), 0.16, 0.1)
	var gilt: Material = w.material("plain", Color("c89a45"))
	var middle := (float(STAR["from"]) + float(STAR["to"])) / 2.0
	var half := (float(STAR["to"]) - float(STAR["from"])) / 2.0
	var wide := func(x: float) -> float: return lerpf(STAR["near"], STAR["far"], (x - float(STAR["from"])) / (2.0 * half))
	# (a from the middle to the cell's outer edge, b across it; cells 0 and 1 to the doors and the altar, 2 and 3 to the sides)
	var cell := func(q: int, a: float, b: float) -> Vector3:
		var u := (a if q == 1 else -a) if q < 2 else a * b
		var v := a * b if q < 2 else (a if q == 3 else -a)
		var x := middle + u * half
		var rise := crown(x) - SPRING - (0.0 if q < 2 else 0.35 * a * a)
		return Vector3(x, SPRING - 0.05 + rise * arch(v if q < 2 else u), v * float(wide.call(x)))
	var random := RandomNumberGenerator.new()
	random.seed = 15
	var stars := SurfaceTool.new()
	stars.begin(Mesh.PRIMITIVE_TRIANGLES)
	var placed: Array[Vector3] = []
	for q in 4:
		kit.surface(14, 28, func(u: float, v: float) -> Vector3: return cell.call(q, u, v * 2.0 - 1.0), Vector3.DOWN, blue)
		for i in 900:
			var a := sqrt(random.randf_range(0.03, 0.97))
			var b := random.randf_range(-0.96, 0.96)
			var at: Vector3 = cell.call(q, a, b)
			if Vector2(at.x - MEDAL.x, at.z).length() < MEDAL.y + 0.35 or placed.any(func(other: Vector3) -> bool: return other.distance_to(at) < 0.72):
				continue
			placed.append(at)
			var along: Vector3 = (cell.call(q, a + 0.01, b) - at).normalized()
			var across: Vector3 = (cell.call(q, a, b + 0.01) - at).normalized()
			var normal := along.cross(across).normalized()
			if normal.y > 0.0:
				normal = -normal
			# (turned towards the view, or the slant would flatten a star to a dash)
			_star(stars, at + normal * 0.09, (normal + Vector3(-1.3, 0.1, 0.0)).normalized(), 0.14 if random.randf() < 0.7 else 0.11, random.randf() * 0.8)
	kit.mesh(w.commit(stars), Vector3.ZERO, _shining(Color("e9c45f"), Color("ffd873"), 0.45, 0.5)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The ribs: from the four corners up to the tracery, round the four edges.
	for way: float in [-1.0, 1.0]:
		for side: float in [-1.0, 1.0]:
			var line := PackedVector3Array()
			for i in 17:
				var a := lerpf(1.0, 0.2, i / 16.0)
				line.append(cell.call(0 if way < 0.0 else 1, a, side) - Vector3(0, 0.03, 0))
			kit.sweep(line, 0.26, 0.16, gilt)
	for q in 4:
		var edge := PackedVector3Array()
		for i in 41:
			edge.append(cell.call(q, 1.0, i / 20.0 - 1.0) - Vector3(0, 0.02, 0))
		kit.sweep(edge, 0.28 if q < 2 else 0.2, 0.16, gilt)

## One star of eight points facing `out`: four long, four short.
static func _star(tool: SurfaceTool, at: Vector3, out: Vector3, size: float, spin: float) -> void:
	var right := out.cross(Vector3.UP).normalized()
	var up := right.cross(out).normalized()
	tool.set_normal(out)
	var tip := func(angle: float, far: float) -> Vector3: return at + (right * cos(angle) + up * sin(angle)) * far
	for k in 8:
		var a := spin + TAU * k / 8.0
		var far := size if k % 2 == 0 else size * 0.68
		for p: Vector3 in [at, tip.call(a - 0.39, size * 0.24), tip.call(a, far), at, tip.call(a, far), tip.call(a + 0.39, size * 0.24)]:
			tool.add_vertex(p)

## The round tracery where the ribs meet: cream stone cut into foils and slim lights with green behind them, small lamps
## round it, and the white strip of the air duct from the hall's vault.
func _medallion() -> void:
	var slope := (float(CROWNS[1][1]) - float(CROWNS[2][1])) / (float(STAR["to"]) - float(STAR["from"]))
	var at := Vector3(MEDAL.x, crown(MEDAL.x) - 0.32, 0.0)
	var made := StandardMaterial3D.new()
	made.albedo_texture = _tracery()
	made.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	made.alpha_scissor_threshold = 0.4
	made.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT
	made.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	made.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	made.emission_enabled = true
	made.emission_texture = made.albedo_texture
	made.emission_energy_multiplier = 0.25
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * MEDAL.y * 2.0
	# (a little steeper than the vault, so that its pattern shows)
	var tilt := atan(slope) + deg_to_rad(8.0)
	var out := Vector3(-sin(tilt), -cos(tilt), 0.0)
	var right := Vector3.BACK
	kit.mesh(quad, at, made, Basis(right, out.cross(right), out)).name = "ChapelTracery"
	var lens: Material = _shining(Color("fff6dd"), Color("fff3d6"), 1.4, 2.4)
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		var p := Vector2(MEDAL.x + cos(a) * (MEDAL.y + 0.3), sin(a) * (MEDAL.y + 0.3))
		kit.mesh(_ball(0.07), Vector3(p.x, SPRING - 0.05 + (crown(p.x) - SPRING) * arch(p.y / 6.4) - 0.08, p.y), lens)
	var duct: Material = w.material("plain", Color("f3f2ec"))
	var line := PackedVector3Array()
	for i in 5:
		var x := lerpf(float(STAR["from"]) + 0.15, MEDAL.x - MEDAL.y * 0.9, i / 4.0)
		line.append(Vector3(x, crown(x) - 0.08, 0.0))
	kit.sweep(line, 0.3, 0.05, duct)

static func _ball(radius: float, segments := 10) -> SphereMesh:
	var ball := SphereMesh.new()
	ball.radius = radius
	ball.height = radius * 2.0
	ball.radial_segments = segments
	ball.rings = maxi(3, segments / 2)
	return ball

static var _rose: ImageTexture

static func _tracery() -> ImageTexture:
	if _rose == null:
		var image := Image.create(128, 128, true, Image.FORMAT_RGBA8)
		for y in 128:
			for x in 128:
				image.set_pixel(x, y, _tracery_tone(Vector2(x + 0.5, y + 0.5) / 64.0 - Vector2.ONE))
		image.generate_mipmaps()
		_rose = ImageTexture.create_from_image(image)
	return _rose

static func _tracery_tone(p: Vector2) -> Color:
	var r := p.length()
	var cream := Color("f6e6c6")
	if r > 0.995:
		return Color(0, 0, 0, 0)
	if r > 0.94:
		return Color("b98a45")
	var eighth := TAU / 8.0
	var turn := roundi(p.angle() / eighth)
	var a := p.angle() - turn * eighth
	var q := Vector2(cos(a), sin(a)) * r # (turned to the nearest foil)
	if r < 0.24: # the jade eye in its ring
		return Color("36b089") if r < 0.13 else cream if r < 0.18 else Color("5f9a74")
	for lobe: Vector2 in [Vector2(0.6, 0), Vector2(0.76, 0), Vector2(0.69, 0.1), Vector2(0.69, -0.1)]:
		if q.distance_to(lobe) < 0.088:
			return Color("7f8a50") if turn % 2 == 0 else Color("4f9683")
	# slim lights between the ribs that run out from the eye, a small dark one between two foils
	if r > 0.28 and r < 0.52 and absf(absf(q.y) - 0.05) < 0.026:
		return Color("9a7a45")
	var b := fposmod(p.angle(), eighth) - eighth / 2.0
	if (Vector2(cos(b), sin(b)) * r).distance_to(Vector2(0.83, 0)) < 0.05:
		return Color("8a4a3a")
	return cream

## The bowl lamps: eight panes of amber glass in a dark frame, four chains to a hook, one more up to the vault.
func _lamps() -> void:
	var amber := _shining(Color("f0c26a"), Color("ffcf7a"), 0.75, 1.5)
	var iron: Material = w.material("plain", Color("332a22"))
	for lamp: Array in LAMPS:
		for side: float in [-1.0, 1.0]:
			var at := Vector3(lamp[0], lamp[2], side * float(lamp[1]))
			bowl_lamp(kit, at, vault(at.x, at.z), amber, iron)

static func bowl_lamp(on: Kit, at: Vector3, ceiling: float, amber: Material, iron: Material) -> void:
	on.cylinder(0.1, 0.44, at - Vector3(0, 0.3, 0), amber, 8, 0.5)
	on.cylinder(0.53, 0.09, at - Vector3(0, 0.045, 0), iron, 8, 0.56)
	on.cylinder(0.05, 0.12, at - Vector3(0, 0.56, 0), iron, 8, 0.1)
	for k in 8:
		# (a cylinder's corners start on its z axis)
		var way := Vector3(sin(TAU * k / 8.0), 0, cos(TAU * k / 8.0))
		on.bar(at + way * 0.105 - Vector3(0, 0.52, 0), at + way * 0.505 - Vector3(0, 0.08, 0), 0.014, iron)
	var hook := at + Vector3(0, 1.05, 0)
	for k in 4:
		var way := Vector3(sin(TAU * k / 4.0 + 0.4), 0, cos(TAU * k / 4.0 + 0.4))
		on.bar(at + way * 0.52, hook, 0.013, iron)
	on.bar(hook, Vector3(at.x, ceiling, at.z), 0.016, iron)

## The light in here: warm, from the lamps and the tracery's; by day the windows' too, from over the doors. Only while
## the student is inside (aps.gd). After dark the hall shines out through the glass as well.
func _lights() -> void:
	var group := Node3D.new()
	group.name = LIGHTS
	w.root.add_child(group)
	var put := func(at: Vector3, energy: float, reach: float, color := Color("ffdfae")) -> void:
		var light := OmniLight3D.new()
		light.light_color = color
		light.light_energy = energy
		light.omni_range = reach
		light.omni_attenuation = 1.1
		light.position = kit.frame * at
		group.add_child(light)
	for side: float in [-1.0, 1.0]:
		put.call(Vector3(4.5, 7.5, side * 5.0), 1.8, 12.0)
		put.call(Vector3(12.0, 7.0, side * 4.2), 1.8, 11.0)
		put.call(Vector3(19.0, 6.4, side * 3.4), 1.7, 10.0)
		put.call(Vector3(29.4, 4.8, side * 2.2), 1.5, 7.0)
		put.call(Vector3(29.4, 4.4, side * 5.2), 1.4, 6.0)
		put.call(Vector3(27.6, 5.0, side * 11.8), 2.2, 11.0, Color("fff0d6"))
	put.call(Vector3(26.4, 6.2, 0.0), 2.0, 10.0, Color("fff0d6"))
	var windows := DirectionalLight3D.new()
	windows.name = "ChapelWindowLight"
	windows.light_color = Color("fff1d8")
	windows.light_energy = 0.62
	windows.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	windows.basis = Basis.looking_at(Vector3(0.82, -0.52, 0.18))
	group.add_child(windows)
	for side: float in [-1.0, 1.0]:
		for x: float in [4.0, 14.0]:
			kit.omni(Vector3(x, 3.3, side * (6.2 if x < 9.0 else 4.6)), 4.2, 12.0, Color("ffc67c"))
