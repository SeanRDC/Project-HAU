extends RefCounted
## The chapel's inside, from Sean's photos (assets/CHAPEL: "images (4)", "(5)", "(8)", "(9)", "(10)") and the drawing
## measured off them that Sean approved (2026-12-31).
##
## A white aisle between black edges runs up to the altar through two blocks of dark pews. Over the beams along
## the sides stands a pointed yellow window to every bay, in a gold rib; over the altar a blue vault full of gold stars, gold
## ribs up to a round tracery. Under that a round platform of four steps carries the altar table, and in a deep pointed niche stands the
## carved screen with its saints, a smaller altar on either side. Two white panelled rooms open to left and right.
##
## Everything is in chapel metres (chapel.gd). The view inside (aps.gd) is the game's own 2.5D: turned a little, looking
## down on the floor, the roof and the near side cut away as on an architect's model. So over the beams only the yellow
## windows stand (_windows), over the altar half of the starred vault. Those (ONLY) only that view draws; what stands at its
## true height (GROUP) is drawn from outside too, through the glass.

const Kit := preload("res://campus_kit.gd")
const Chapel := preload("res://areas/chapel.gd")
const Altar := preload("res://areas/chapel_altar.gd")
const Figures := preload("res://areas/chapel_figures.gd")

const GROUP := "ChapelInside"
const ONLY := "ChapelOnlyInside"
const LIGHTS := "ChapelInsideLights"
const WINDOW_LIGHT := "ChapelWindowLight"
## Each side's windows and lamps. The view is turned a little, so it sees one side wall well and the other edge on, and
## what stands high on that one hangs before the altar: those fade (hidden).
const NORTH := "ChapelHighNorth"
const SOUTH := "ChapelHighSouth"
## That wall's last bay (Chapel.END_NORTH, END_SOUTH) would hide the side altar behind it: from OPEN_FROM (x, halfway up the
## aisle) it fades too, and only its foot is left on the floor.
const FOOT_NORTH := "ChapelFootNorth"
const FOOT_SOUTH := "ChapelFootSouth"
const OPEN_FROM := 12.0
const FADES: Array[String] = [NORTH, SOUTH, Chapel.END_NORTH, Chapel.END_SOUTH, FOOT_NORTH, FOOT_SOUTH]
## The camera's layers in here (aps.gd): LAYER for what the view inside shares with the one outside, LAYER_ONLY for
## what it alone shows.
const LAYER := 8
const LAYER_ONLY := 16

## The view: how steeply it looks down, from how far, the width it glides to and the widest it goes.
const PITCH := 20.0
const DISTANCE := 60.0
const WIDTH := 32.0
const CAP := 42.0
## The frame's lower edge lies on the terrace this far before the glass (x), and the student stands at least this
## much of the frame's height over it.
const FRAME_FROM := -2.6
const FRAME_FEET := 0.25
## and never less than this, though the floor ends before it.
const FRAME_LEAST := 0.13
## Along a side wall, where its last bay begins: past the pillars before it.
const END_AT := Chapel.BAY * (Chapel.BAYS - 1) + 0.62
## In a side room everything before this line (x, on its floor) is cut away: the hall's own side wall would stand in front.
const ROOM_CUT := 24.4

## The pews: the first row's back, from row to row, how many, and where a row starts by the aisle.
const PEW := {"first": 3.0, "step": 1.05, "rows": 18, "inner": 1.3}
const AISLE := Vector2(0.92, 1.27) ## the white, and the outside of its black edges
## The vault: where it springs, its middle line's height over the altar's wall; half a window's width under it, its height.
const SPRING := 4.8
const ALTAR_CROWN := 8.4
const PANE := Vector2(2.45, 3.0)
## The starred vault: from, to (x), half its width at either end. Before `cut` it is cut away; what stands climbs from the
## altar's wall towards the view (`climb`), or a view that looks down would see nothing of its underside.
const STAR := {"from": 23.74, "to": 32.43, "near": 6.35, "far": 6.6, "cut": 26.5, "climb": 0.74}
const MEDAL := Vector2(28.14, 1.38) ## the round tracery in it: its middle, its radius
## The bowl lamps, a pair to a bay: x, how far from the middle line, their rims' height.
## (The pair before the altar is left out with the vault it hangs from, or it would hang before the side altars.)
const LAMPS := [[3.4, 7.0, 6.4], [9.2, 5.9, 6.4], [14.74, 4.95, 6.4]]
const LAMP_CUT := 8.2 ## (their rods are cut off here with the vault)
## The side rooms: their back wall (x), their far end (from the middle line), their height and that of the panelling.
const ROOM := {"wall": 32.2, "end": 17.2, "top": 9.2, "panel": 4.7}
## Their chairs: the first row (from the middle line), how many rows, from row to row, and the way through them (x).
const CHAIR_ROWS := Vector3(9.7, 6, 1.05)
const CHAIR_WAY := 28.75
## The Guardian Angel's stand in the south room; the saints on stands by the hall's pillars [along the wall, side].
const ANGEL := Vector2(31.3, 8.35)
const SAINTS := [[6.01, -1.0], [18.03, -1.0], [6.01, 1.0], [18.03, 1.0]]
## The television on an arm at each side's last pillar: x, from and to (off the middle line), its foot and top.
const TV := [23.2, 6.14, 6.84, 2.24, 2.66]

# --- Its shape --------------------------------------------------------------------------------

## The starred vault's middle line over the altar.
static func canopy(x: float) -> float:
	return ALTAR_CROWN + (float(STAR["to"]) - x) * float(STAR["climb"])

## How high the arch stands at `t` of its half width, 0 to 1.
static func arch(t: float) -> float:
	return pow(maxf(0.0, 1.0 - t * t), 0.72)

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

## How far into a side room a spot is: 0 before the altar, 1 in the room's opening, from where the end of the hall's side wall
## would stand before a student there: the further back they are the sooner, the more the view is turned (`orbit`) that way.
static func room_for(x: float, z: float, orbit: float) -> float:
	var p := Chapel.to_chapel(x, z)
	if p.x < 23.4 or not Chapel.in_hall(p):
		return 0.0
	var from := 5.35 - maxf(0.0, tan(orbit * signf(p.y)) * (p.x - 23.7))
	return smoothstep(from, from + 0.4, absf(p.y))

## Whether that part of a side wall is left out: the view, turned `orbit` from straight up the aisle, sees that wall edge on,
## the student at `x` along the hall (-INF outside it, where the walls stand whole).
static func hidden(group: String, orbit: float, x: float) -> bool:
	var edge_on := orbit > 0.0 if group in [SOUTH, Chapel.END_SOUTH, FOOT_SOUTH] else orbit <= 0.0
	if group == NORTH or group == SOUTH:
		return edge_on
	var open := edge_on and x > OPEN_FROM
	return not open if group == FOOT_NORTH or group == FOOT_SOUTH else open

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
		for side: float in [-1.0, 1.0]:
			_side(side, 0, Chapel.BAYS - 1)
			kit.grouped(Chapel.END_SOUTH if side > 0.0 else Chapel.END_NORTH, func() -> void:
				_side(side, Chapel.BAYS - 1, Chapel.BAYS)
				_television(side))
		Altar.new().build(kit, ALTAR_CROWN, SPRING - 0.05, STAR["far"])
		_saints()
		kit.grouped(ONLY, func() -> void:
			_threshold()
			_sheen()
			for side: float in [-1.0, 1.0]:
				_daylight(side, 1.6, END_AT)
				_room(side)
				kit.grouped(Chapel.END_SOUTH if side > 0.0 else Chapel.END_NORTH, func() -> void: _daylight(side, END_AT, Chapel.BAY * Chapel.BAYS - 0.9))
				kit.grouped(FOOT_SOUTH if side > 0.0 else FOOT_NORTH, func() -> void: _foot(side))
			_stars()
			_medallion()
			for side: float in [-1.0, 1.0]:
				kit.grouped(SOUTH if side > 0.0 else NORTH, func() -> void:
					_windows(side)
					_lamps(side)))
		_lights()
		# (what is left of the vault would shade the hall it is cut away from)
		w._flush()
		for thing: GeometryInstance3D in (w.root.get_node(ONLY) as Node).find_children("*", "GeometryInstance3D", true, false):
			thing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)

## A material that shines by itself, brighter by day or by night, its own colour under other light `tone`.
func _shining(tone: Color, light: Color, day: float, night: float) -> StandardMaterial3D:
	var made := (w.material("plain", tone) as StandardMaterial3D).duplicate() as StandardMaterial3D
	made.emission_enabled = true
	made.emission = light
	made.emission_energy_multiplier = day
	w.glows.append([made, day, night])
	return made

# --- The hall ---------------------------------------------------------------------------------

## Cream tiles up to the glass, the white aisle's large tiles between black edges with a cream line along them.
func _floor() -> void:
	var outline := PackedVector2Array([Chapel.beside(-0.3, -0.1, -1.0), Chapel.beside(-0.3, -0.1), Chapel.beside(24.0, -0.1), Vector2(24.1, 7.4), Vector2(32.5, 7.4), Vector2(32.5, 3.1), Vector2(33.4, 3.1),
		Vector2(33.4, -3.1), Vector2(32.5, -3.1), Vector2(32.5, -7.4), Vector2(24.1, -7.4), Chapel.beside(24.0, -0.1, -1.0)])
	kit.flat(outline, Chapel.FLOOR + 0.008, w.material("floor", Color(1.12, 1.13, 1.1)))
	var marble: Material = w.material("plain", Color("f7f4ec"))
	kit.block(0.7, 23.2, -0.02, 0.024, -AISLE.x, AISLE.x, marble)
	for side: float in [-1.0, 1.0]:
		kit.block(0.7, 23.2, -0.02, 0.022, side * AISLE.x, side * AISLE.y, w.material("plain", Color("1d1e21")))
		kit.block(0.7, 23.2, -0.02, 0.03, side * AISLE.y, side * (AISLE.y + 0.035), w.material("plain", Color("d9c8a4")))
	var tiles := Figures.new(kit)
	var flat := func(x0: float, x1: float, z0: float, z1: float, y: float, tone: Color) -> void:
		tiles.quad(Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1), Vector3.UP, tone)
	var random := RandomNumberGenerator.new()
	random.seed = 91
	var x := 0.7
	while x < 23.1:
		var to := minf(x + 1.22, 23.2)
		for lane in 3:
			var z := (lane - 1.5) * AISLE.x * 2.0 / 3.0
			flat.call(x + 0.02, to - 0.02, z + 0.012, z + AISLE.x * 2.0 / 3.0 - 0.012, 0.027, Color("f7f4ec").darkened(random.randf_range(0.0, 0.035)))
		flat.call(to - 0.025, to + 0.025, -AISLE.x, AISLE.x, 0.0265, Color("cfc7b6"))
		for side: float in [-1.0, 1.0]:
			flat.call(to - 0.03, to + 0.03, side * AISLE.x, side * AISLE.y, 0.025, Color("4a4d52"))
			flat.call(x + 0.1, x + 0.5, side * (AISLE.x + 0.06), side * (AISLE.x + 0.15), 0.0245, Color("3a3d42"))
		x = to
	for z: float in [-AISLE.x / 3.0, AISLE.x / 3.0]:
		flat.call(0.7, 23.2, z - 0.01, z + 0.01, 0.0285, Color("d6cfbf"))
	tiles.done()

## The polished aisle's reflections, in one sheet: gold and red below the altar, fading towards the doors.
func _sheen() -> void:
	var image := Image.create(48, 64, true, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 48:
			var u := absf(x - 23.5) / 24.0
			var near := pow(1.0 - y / 63.0, 1.7) # (its top lies at the altar)
			var tone := Color("e2ab4c") if u < 0.34 else (Color("b5542f") if u < 0.6 else Color("e9d6ac"))
			var streak := 0.72 + 0.28 * sin(x * 1.9 + sin(y * 0.4))
			image.set_pixel(x, y, Color(tone, near * streak * (0.4 if u < 0.62 else 0.22)))
	image.generate_mipmaps()
	var made := StandardMaterial3D.new()
	made.albedo_texture = ImageTexture.create_from_image(image)
	made.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	made.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	made.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool.set_normal(Vector3.UP)
	for corner: Vector2 in [Vector2(0, 0), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0), Vector2(0, 1), Vector2(1, 1)]:
		tool.set_uv(corner)
		tool.add_vertex(Vector3(lerpf(23.2, 5.0, corner.y), 0.034, lerpf(-AISLE.y, AISLE.y, corner.x)))
	made.cull_mode = BaseMaterial3D.CULL_DISABLED
	var sheet := kit.mesh(w.commit(tool), Vector3.ZERO, made)
	sheet.name = "ChapelSheen"
	sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## A pew's end, seen from the side: (back, up), a carved point over the back, sloping down to the seat's front.
const PEW_END: Array[Vector2] = [Vector2(-0.1, 0), Vector2(-0.1, 0.84), Vector2(-0.06, 1.0), Vector2(0.03, 1.13), Vector2(0.12, 1.0), Vector2(0.17, 0.82),
	Vector2(0.19, 0.64), Vector2(0.36, 0.6), Vector2(0.5, 0.57), Vector2(0.53, 0.5), Vector2(0.52, 0)]

func _pews() -> void:
	var wood: Material = w.material("plain", Color("33231e"))
	var rail: Material = w.material("plain", Color("5b3e31"))
	var seat: Material = w.material("plain", Color("4a332a"))
	var small := Figures.new(kit)
	var random := RandomNumberGenerator.new()
	random.seed = 1807
	var covers: Array[Color] = [Color("8a2f2a"), Color("d8ccb0"), Color("3b4a66"), Color("d8ccb0"), Color("7a2b2a"), Color("4c5a44")]
	for row: int in PEW["rows"]:
		var x: float = PEW["first"] + PEW["step"] * row
		var inner: float = PEW["inner"]
		var end := pew_end(x)
		for side: float in [-1.0, 1.0]:
			kit.block(x, x + 0.05, 0.12, 0.86, side * inner, side * end, wood)
			kit.block(x - 0.03, x + 0.08, 0.85, 0.91, side * inner, side * end, rail)
			kit.block(x + 0.05, x + 0.46, 0.4, 0.45, side * inner, side * end, seat)
			kit.block(x + 0.3, x + 0.34, 0.0, 0.4, side * inner, side * end, wood)
			for z: float in [inner + 0.045, end - 0.045]:
				kit.prism(PackedVector2Array(PEW_END), 0.09, Vector3(x, 0, side * z), wood)
				# (the point's worn edge, a gilt bead on it)
				small.box(Vector3(x - 0.104, 0.44, side * z), Vector3(0.01, 0.8, 0.03), Color("5b4236"))
				small.box(Vector3(x - 0.035, 1.075, side * z), Vector3(0.12, 0.022, 0.09), Color("6d4c3c"), Basis(Vector3.BACK, 0.96))
			# Light along the rail's edge, a shelf under it with hymn books standing in it.
			small.box(Vector3(x - 0.033, 0.902, side * (inner + end) / 2.0), Vector3(0.012, 0.018, end - inner - 0.2), Color("93705a"))
			kit.block(x - 0.12, x, 0.66, 0.68, side * (inner + 0.1), side * (end - 0.1), wood)
			small.box(Vector3(x - 0.122, 0.735, side * (inner + end) / 2.0), Vector3(0.012, 0.03, end - inner - 0.2), Color("5a4033"))
			var z := inner + random.randf_range(0.2, 2.0)
			while z < end - 0.35:
				var tall := random.randf_range(0.15, 0.2)
				small.box(Vector3(x - 0.065, 0.68 + tall / 2.0, side * z), Vector3(0.04, tall, random.randf_range(0.11, 0.16)), covers[random.randi_range(0, covers.size() - 1)], Basis(Vector3.RIGHT, random.randf_range(-0.12, 0.12)))
				z += random.randf_range(0.18, 0.26) if random.randf() < 0.45 else random.randf_range(1.4, 3.4)
			# The padded kneeler folded down behind it.
			kit.block(x - 0.36, x - 0.18, 0.13, 0.2, side * (inner + 0.15), side * (end - 0.15), w.material("plain", Color("6b2a26")))
			# The gilt emblem on the end by the aisle.
			var face := side * (inner - 0.006)
			kit.block(x + 0.012, x + 0.048, 0.66, 0.94, face - 0.008, face + 0.008, gold)
			kit.block(x - 0.035, x + 0.095, 0.8, 0.84, face - 0.008, face + 0.008, gold)
			if row == 0: # the last row's back, seen whole: panels between stiles, a skirting, the varnish's light
				var count := roundi((end - inner) / 1.05)
				for k in count:
					var z0 := lerpf(inner + 0.1, end - 0.1, float(k) / count)
					var z1 := lerpf(inner + 0.1, end - 0.1, (k + 1.0) / count)
					for bar: Array in [[z0 + 0.06, z1 - 0.06, 0.58, 0.6, "21150f"], [z0 + 0.06, z1 - 0.06, 0.24, 0.26, "5a4033"], [z0 + 0.06, z0 + 0.08, 0.24, 0.6, "21150f"], [z1 - 0.08, z1 - 0.06, 0.24, 0.6, "5a4033"]]:
						small.box(Vector3(x - 0.004, (float(bar[2]) + float(bar[3])) / 2.0, side * (float(bar[0]) + float(bar[1])) / 2.0), Vector3(0.012, float(bar[3]) - float(bar[2]), float(bar[1]) - float(bar[0])), Color(bar[4]))
					small.box(Vector3(x - 0.003, 0.5, side * (z0 + z1) / 2.0), Vector3(0.008, 0.03, (z1 - z0) * 0.6), Color("493128"))
					small.box(Vector3(x - 0.003, 0.45, side * (z0 * 0.6 + z1 * 0.4)), Vector3(0.008, 0.015, (z1 - z0) * 0.35), Color("402b23"))
				small.box(Vector3(x - 0.004, 0.15, side * (inner + end) / 2.0), Vector3(0.014, 0.05, end - inner - 0.1), Color("4a332a"))
	small.done()

## A side wall's inner face: the pierced frieze between mouldings on the beam, a white air conditioner under it in every
## bay, on the pillars a small gilt angel and a black loudspeaker. Its bays `first` to before `last`.
func _side(side: float, first: int, last: int) -> void:
	var here := _facing(kit, side)
	var small := Figures.new(here)
	var from := END_AT if first else 0.5
	var to := Chapel.BAY * Chapel.BAYS + 0.1 if last == Chapel.BAYS else END_AT
	var span := func(a: float, b: float, y0: float, y1: float, z0: float, z1: float, made: Material) -> void:
		here.block(side * a, side * b, y0, y1, z0, z1, made)
	span.call(from, to, 3.6, 3.68, -0.4, -0.3, trim)
	span.call(from, to, 3.68, 3.76, -0.36, -0.3, trim)
	span.call(from, to, 4.5, 4.58, -0.38, -0.3, trim)
	span.call(from, to, 4.58, 4.7, -0.46, -0.3, trim)
	span.call(from, to, 4.7, 4.82, -0.56, -0.3, trim)
	var body: Material = w.material("plain", Color("f1f3f1"))
	var frieze := SurfaceTool.new()
	frieze.begin(Mesh.PRIMITIVE_TRIANGLES)
	frieze.set_normal(Vector3.FORWARD)
	for k in range(first, last):
		var a := k * Chapel.BAY + 0.62
		var b := (k + 1) * Chapel.BAY - 0.62
		var corners: Array[Vector2] = [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]
		if side > 0.0: # (or it would be seen from behind)
			corners.reverse()
		for corner in corners:
			frieze.set_uv(corner)
			frieze.add_vertex(Vector3(side * lerpf(a, b, corner.x), lerpf(4.48, 3.78, corner.y), -0.318))
		for x: float in [a, b]:
			span.call(x - 0.04, x + 0.04, 3.76, 4.5, -0.36, -0.3, trim)
		for x in int((b - a) / 0.16): # small teeth under the cornice
			small.box(Vector3(side * (a + 0.08 + x * 0.16), 4.545, -0.4), Vector3(0.08, 0.05, 0.05), Color("fbf8f0"))
		# (the unit hangs under the frieze in the half towards the altar, blowing out along the wall)
		var unit := lerpf(a, b, 0.66)
		span.call(unit - 1.0, unit + 1.0, 3.4, 3.62, -0.95, -0.42, body)
		span.call(unit - 0.9, unit + 0.9, 3.38, 3.4, -0.9, -0.5, dark)
		small.box(Vector3(side * unit, 3.43, -0.953), Vector3(1.8, 0.03, 0.008), Color("3b4145"))
		small.box(Vector3(side * unit, 3.47, -0.953), Vector3(1.8, 0.012, 0.008), Color("b9c0c2"))
		small.box(Vector3(side * unit, 3.605, -0.953), Vector3(2.0, 0.03, 0.008), Color("d5dada"))
		small.box(Vector3(side * (unit + 0.8), 3.54, -0.955), Vector3(0.16, 0.04, 0.008), Color("6e8fa8"))
		for way: float in [-0.8, 0.8]:
			small.limb(Vector3(side * (unit + way), 3.62, -0.7), Vector3(side * (unit + way), 3.8, -0.4), 0.012, 0.012, Color("c9cccb"))
		# (between two bays: the pillars' inner faces are at -0.3, their mouldings to -0.4)
		var c := (k + 1) * Chapel.BAY + (-0.31 if k == Chapel.BAYS - 1 else 0.0)
		span.call(c - 0.1, c + 0.1, 1.93, 2.26, -0.52, -0.36, dark)
		for y: float in [2.02, 2.15]: # its two cones
			small.box(Vector3(side * c, y, -0.524), Vector3(0.11, 0.09, 0.008), Color("55514e"))
			small.box(Vector3(side * c, y, -0.53), Vector3(0.045, 0.04, 0.008), Color("8d8883"))
		var angel := here.frame * Vector3(side * c, 2.52, -0.42)
		var carver := Figures.new(Kit.new(w, here.turn + PI + side * 0.95, angel)) # (half turned to the doors)
		carver.box(Vector3(0, -0.03, 0), Vector3(0.2, 0.05, 0.12), Figures.OLD_GILT)
		carver.gilt_angel(Vector3.ZERO, 0.58)
		carver.done()
	small.done()
	var paper: StandardMaterial3D = w.material("plain").duplicate()
	paper.albedo_texture = _frieze()
	here.mesh(w.commit(frieze), Vector3.ZERO, paper).name = "ChapelFrieze"

## The television on its arm: the slide shown at mass.
func _television(side: float) -> void:
	kit.block(TV[0], TV[0] + 0.05, TV[3], TV[4], side * TV[1], side * TV[2], dark)
	var screen := Image.create(40, 24, true, Image.FORMAT_RGBA8)
	for y in 24:
		for x in 40:
			var wave := sin(x * 0.16 + y * 0.26) + sin(x * 0.06 - y * 0.36 + 1.0)
			screen.set_pixel(x, y, Color("173a94").lerp(Color("6db0f4"), clampf(wave * 0.4 + 0.35, 0.0, 1.0)))
	screen.fill_rect(Rect2i(19, 5, 2, 13), Color("fdf3d0"))
	screen.fill_rect(Rect2i(15, 9, 10, 2), Color("fdf3d0"))
	var shown := kit.picture(Vector3(TV[0] - 0.01, (TV[3] + TV[4]) / 2.0, side * (TV[1] + TV[2]) / 2.0), Vector2(TV[2] - TV[1] - 0.06, TV[4] - TV[3] - 0.06), screen, -PI / 2.0)
	shown.name = "ChapelScreen"
	var light := shown.material_override as StandardMaterial3D
	light.emission_enabled = true
	light.emission_texture = light.albedo_texture
	light.emission_energy_multiplier = 0.55
	kit.bar(Vector3(TV[0] + 0.05, (TV[3] + TV[4]) / 2.0, side * (TV[2] - 0.3)), Vector3(23.65, (TV[3] + TV[4]) / 2.0, side * 6.7), 0.03, dark)

static var _pierced: ImageTexture

## A bay of the frieze, 160 by 28 texels: white plaster, black slots along it, between them two vines that wind through
## each other with a round eye in every loop.
static func _frieze() -> ImageTexture:
	if _pierced == null:
		var image := Image.create(160, 28, true, Image.FORMAT_RGBA8)
		var plaster := Color("f6f2e8")
		var hole := Color("4d4943")
		for y in 28:
			for x in 160:
				var tone := plaster
				if (y == 2 or y == 25) and x > 4 and x < 155:
					tone = hole
				elif y > 4 and y < 23 and x > 5 and x < 154:
					tone = hole
					var a := 13.5 + sin(x * PI / 11.0) * 6.6
					var b := 13.5 - sin(x * PI / 11.0) * 6.6
					var eye := Vector2(fposmod(x, 11.0) - 5.5, y - 13.5).length()
					if absf(y - a) < 1.6 or absf(y - b) < 1.6 or eye < 1.8 or (eye > 2.9 and eye < 3.8 and absf(y - 13.5) < 3.4):
						tone = plaster
					if absf(y - a + 2.0) < 0.5 or absf(y - b + 2.0) < 0.5:
						tone = Color("cfc8ba")
				image.set_pixel(x, y, tone)
		image.generate_mipmaps()
		_pierced = ImageTexture.create_from_image(image)
	return _pierced

## Saints as tall as a child on wooden stands before the pillars, turned to the pews and the doors.
func _saints() -> void:
	for i in SAINTS.size():
		var side: float = SAINTS[i][1]
		var p := Chapel.beside(SAINTS[i][0], -0.95, side)
		var at := Kit.new(w, atan2(-1.0, -side * 0.7), kit.frame * Vector3(p.x, 0.0, p.y))
		at.block(-0.24, 0.24, 0.0, 0.08, -0.24, 0.24, dark)
		at.block(-0.19, 0.19, 0.08, 0.86, -0.19, 0.19, w.material("plain", Color("5a3b2a")))
		at.block(-0.25, 0.25, 0.86, 0.93, -0.25, 0.25, w.material("plain", Color("6d4a34")))
		var carver := Figures.new(at)
		carver.saint(Vector3(0, 0.93, 0), 1.1, ["heart", "abbot", "carpenter", "maiden"][i], false)
		carver.done()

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
		_blind_arches(on, a, b)
	var amber := _shining(Color("f0b862"), Color("ffc066"), 0.7, 1.4)
	var small := Figures.new(kit)
	bowl_lamp(kit, small, Vector3(28.6, 6.4, side * 11.6), LAMP_CUT, amber)
	_vents(side)
	# The chairs: varnished frames, cane seats, three slats in the back.
	for row in int(CHAIR_ROWS.y):
		var z := CHAIR_ROWS.x + row * CHAIR_ROWS.z
		var x := 31.35
		while x > _chairs_from(z):
			if absf(x - CHAIR_WAY) > 0.6:
				_chair(small, Vector3(x, 0.0, side * z), side)
			x -= 0.58
	small.done()
	if side > 0.0:
		var stand := Kit.new(w, -PI / 2.0, kit.frame * Vector3(ANGEL.x, 0.0, ANGEL.y))
		stand.block(-0.42, 0.42, 0.0, 0.08, -0.3, 0.3, dark)
		stand.block(-0.36, 0.36, 0.08, 0.72, -0.25, 0.25, w.material("plain", Color("6b4530")))
		stand.block(-0.44, 0.44, 0.72, 0.8, -0.32, 0.32, w.material("plain", Color("85583c")))
		var carver := Figures.new(stand)
		carver.guardian(Vector3(0, 0.8, 0), 1.5, true, Color("b7ab98"), Color("6f6455"))
		for way: float in [-1.0, 1.0]: # flowers before the stand, a basket
			carver.posy(Vector3(way * 0.55, 0.0, 0.2), Vector2(0.3, 0.5), [Color("f3cf3f"), Color("fbf6e6"), Color("c98fc0"), Color("f0b53c")], 90 + int(way), 60)
		for y: float in [0.16, 0.62]:
			carver.box(Vector3(0, y, 0.254), Vector3(0.62, 0.02, 0.01), Figures.GILT)
		carver.box(Vector3(0, 0.39, 0.254), Vector3(0.02, 0.26, 0.01), Figures.GILT)
		carver.box(Vector3(0, 0.44, 0.254), Vector3(0.14, 0.02, 0.01), Figures.GILT)
		carver.done()

## Blind tracery on a wall from a to b: slim shafts in pairs, tall pointed arches springing from every other one so that
## they cross each other at their heads, a smaller arch within; raised white plaster, in shade underneath.
func _blind_arches(on: Kit, a: float, b: float) -> void:
	var count := maxi(1, roundi(absf(b - a) / 0.62))
	var step := (b - a) / count
	var made := Figures.new(on)
	var draw := func(line: PackedVector2Array, wide: float) -> void:
		for i in line.size() - 1:
			var p := line[i]
			var q := line[i + 1]
			var across := (q - p).normalized().orthogonal() * wide / 2.0
			for pass_of: Array in [[Vector2(0.02, -0.018), 0.004, Color("aaa292")], [Vector2.ZERO, 0.012, Color("f4efe5")], [Vector2(-0.008, 0.008), 0.016, Color("fffdf8")]]:
				var off: Vector2 = pass_of[0]
				var z: float = pass_of[1]
				var thin := 0.4 if z > 0.015 else 1.0
				made.quad(Vector3(p.x + off.x - across.x * thin, p.y + off.y - across.y * thin, z), Vector3(p.x + off.x + across.x * thin, p.y + off.y + across.y * thin, z), Vector3(q.x + off.x + across.x * thin, q.y + off.y + across.y * thin, z), Vector3(q.x + off.x - across.x * thin, q.y + off.y - across.y * thin, z), Vector3.BACK, pass_of[2])
	for k in count + 1:
		var x := a + k * step
		draw.call(PackedVector2Array([Vector2(x, 0.2), Vector2(x, 3.62)]), 0.035)
		made.box(Vector3(x, 3.62, 0.02), Vector3(0.11, 0.05, 0.05), Color("fffdf8"))
		made.box(Vector3(x, 0.24, 0.02), Vector3(0.12, 0.09, 0.05), Color("f4efe5"))
	for k in range(-1, count):
		# (two steps wide: each crosses its neighbours; the last ones run into the corner)
		var arc := Kit.gothic(absf(step), 0.92, 3.64, a + (k + 1) * step, 7)
		var kept := PackedVector2Array()
		for p in arc:
			if p.x >= minf(a, b) - 0.01 and p.x <= maxf(a, b) + 0.01:
				kept.append(p)
		if kept.size() > 1:
			draw.call(kept, 0.032)
	for k in count:
		draw.call(Altar._lancet(a + (k + 0.5) * step, absf(step) * 0.34, 0.24, 3.3, 5), 0.022)
	# Small leaves along the moulding over them.
	for k in count * 4:
		made.box(Vector3(a + (k + 0.5) * step / 4.0, float(ROOM["panel"]) + 0.05, 0.094), Vector3(0.07, 0.045, 0.01), Color("fffdf8") if k % 2 else Color("d8d1c2"))
	made.done()

## What hangs on a side room's upper wall: the air's grilles and two loudspeakers.
func _vents(side: float) -> void:
	var back: float = ROOM["wall"]
	var on := Figures.new(Kit.new(w, -PI / 2.0, kit.frame * Vector3(back, 0.0, 0.0)))
	for z: float in [9.4, 14.4]:
		on.box(Vector3(side * z, 7.7, 0.03), Vector3(1.1, 0.5, 0.05), Color("dcd8cf"))
		for k in 6:
			on.box(Vector3(side * z, 7.52 + k * 0.07, 0.06), Vector3(1.0, 0.025, 0.02), Color("a7a399"))
			on.box(Vector3(side * z, 7.545 + k * 0.07, 0.065), Vector3(1.0, 0.018, 0.02), Color("fbf9f2"))
	for z: float in [8.4, 16.2]:
		on.box(Vector3(side * z, 6.0, 0.1), Vector3(0.24, 0.36, 0.2), Color("f3f1ea"))
		on.box(Vector3(side * z, 5.95, 0.203), Vector3(0.18, 0.2, 0.01), Color("8f8c86"))
		on.box(Vector3(side * z, 6.12, 0.203), Vector3(0.07, 0.07, 0.01), Color("8f8c86"))
	on.done()

func _chair(on: Figures, at: Vector3, side: float) -> void:
	var frame := Color("4b2f22")
	var light := Color("7d5540")
	var box := func(x: float, y: float, z: float, size: Vector3, tone: Color) -> void:
		on.box(at + Vector3(x, y, side * z), size, tone)
	box.call(0.0, 0.43, 0.21, Vector3(0.44, 0.045, 0.42), Color("b48a55")) # cane
	box.call(0.0, 0.43, 0.005, Vector3(0.46, 0.055, 0.03), light)
	for x: float in [-0.215, 0.215]:
		box.call(x, 0.43, 0.21, Vector3(0.035, 0.055, 0.44), light)
		box.call(x, 0.21, 0.02, Vector3(0.035, 0.42, 0.035), frame)
		box.call(x, 0.46, 0.44, Vector3(0.038, 0.94, 0.038), frame)
		box.call(x, 0.16, 0.23, Vector3(0.022, 0.03, 0.42), frame)
	box.call(0.0, 0.9, 0.44, Vector3(0.46, 0.09, 0.03), light)
	box.call(0.0, 0.62, 0.44, Vector3(0.42, 0.04, 0.025), frame)
	for x: float in [-0.12, 0.0, 0.12]:
		box.call(x, 0.75, 0.44, Vector3(0.05, 0.24, 0.018), frame)

## The terrace's edge before the glass, where the hall is cut open towards the camera, and its two corner piers.
func _threshold() -> void:
	kit.flat(PackedVector2Array([Vector2(-6.4, -11.4), Vector2(-6.4, 11.4), Vector2(0.7, 11.4), Vector2(0.7, -11.4)]), Chapel.FLOOR, w.material("travertine", Color("f3e2c6")))
	kit.block(Chapel.GLASS_X - 0.06, Chapel.GLASS_X + 0.06, 0.0, 0.03, -Chapel.GLASS, Chapel.GLASS, w.material("plain", Color("aeb3b3")))
	for side: float in [-1.0, 1.0]:
		kit.block(0.3, 1.0, 0.0, SPRING, side * 10.95, side * 11.95, trim)
		kit.block(0.24, 1.06, 0.0, 0.34, side * 10.88, side * 12.0, trim)
		kit.block(0.27, 1.03, 0.34, 0.42, side * 10.91, side * 11.98, trim)
		for course: Array in [[SPRING - 0.62, 0.05, 0.05], [SPRING - 0.5, 0.07, 0.08], [SPRING - 0.36, 0.1, 0.13], [SPRING - 0.2, 0.2, 0.17]]:
			kit.block(0.3 - float(course[2]), 1.0, course[0], float(course[0]) + float(course[1]), side * (10.95 - float(course[2])), side * (11.95 + float(course[2]) * 0.4), trim)
		var lines := Figures.new(Kit.new(w, -PI / 2.0, kit.frame * Vector3(0.3, 0.0, 0.0)))
		for run: Array in [[11.1, 11.8, 3.95, 3.985, "b5afa2"], [11.1, 11.8, 0.6, 0.635, "fffdf6"], [11.1, 11.135, 0.6, 3.985, "b5afa2"], [11.765, 11.8, 0.6, 3.985, "fffdf6"], [11.17, 11.73, 3.89, 3.91, "fffdf6"], [11.17, 11.73, 0.69, 0.71, "bfb9ac"]]:
			lines.box(Vector3(side * (float(run[0]) + float(run[1])) / 2.0, (float(run[2]) + float(run[3])) / 2.0, 0.004), Vector3(float(run[1]) - float(run[0]), float(run[3]) - float(run[2]), 0.012), Color(run[4]))
		lines._cross(Vector3(side * 11.45, 2.6, 0.03), 0.62)
		lines.done()

## What is left of a side wall's last bay where it is cut away: its foot, open at the door.
func _foot(side: float) -> void:
	var here := _facing(kit, side)
	var door := Chapel.side_door(Chapel.BAYS - 1)
	for part: Array in [[END_AT, door.x], [door.y, Chapel.BAY * Chapel.BAYS + 0.1]]:
		here.block(side * part[0], side * part[1], 0.0, 0.24, -0.3, 0.0, trim)

## The daylight outside a side's glass, from a to b along it: pale sky over the lawn's green.
func _daylight(side: float, a: float, b: float) -> void:
	var here := _facing(kit, side)
	var sky := _shining(Color("2f3d46"), Color("eaf3f1"), 0.92, 0.03)
	var green := _shining(Color("252b22"), Color("b4c39a"), 0.6, 0.02)
	for band: Array in [[1.0, 3.7, sky], [-0.1, 1.0, green]]: # (nothing of them shows from behind)
		here.surface(1, 1, func(u: float, v: float) -> Vector3: return Vector3(side * lerpf(a, b, u), lerpf(band[0], band[1], v), 0.35), Vector3.FORWARD, band[2])

## What stands on a side wall where the vault is cut away: over every bay a yellow window in its pointed arch, pale plaster
## round it and a gold rib within, leaded in squares; between them the feet of the vault's ribs, cut off flat.
func _windows(side: float) -> void:
	var here := _facing(kit, side)
	var pane := _shining(Color("d9b765"), Color("ffe08a"), 0.95, 0.12)
	var lead: Material = w.material("plain", Color("a9823c"))
	var foot := SPRING + 0.02
	var line_at := func(half: float, rise: float, middle: float, out: float) -> PackedVector3Array:
		var line := PackedVector3Array([Vector3(middle - half - 0.03, foot, out)]) # (a sweep turns over on a plumb line)
		for p in Kit.gothic(half, rise, foot + 0.35, middle, 12):
			line.append(Vector3(p.x, p.y, out))
		line.append(Vector3(middle + half + 0.03, foot, out))
		return line
	for k in Chapel.BAYS:
		var middle := side * (k + 0.5) * Chapel.BAY
		var edge: PackedVector3Array = line_at.call(PANE.x - 0.1, PANE.y - 0.45, middle, -0.12)
		var count := edge.size() - 1
		here.surface(count, 1, func(u: float, v: float) -> Vector3:
			var p := edge[roundi(u * count)]
			return Vector3(p.x, lerpf(foot, p.y, v), p.z), Vector3.FORWARD, pane)
		here.sweep(line_at.call(PANE.x + 0.12, PANE.y - 0.18, middle, -0.12), 0.62, 0.2, trim)
		here.sweep(line_at.call(PANE.x - 0.06, PANE.y - 0.4, middle, -0.2), 0.34, 0.12, w.material("plain", Color("c08a3a")))
		var tall := func(x: float) -> float: # (the arch's height over the wall at x from its middle)
			for i in range(1, edge.size()):
				if edge[i].x >= middle + x:
					return lerpf(edge[i - 1].y, edge[i].y, inverse_lerp(edge[i - 1].x, edge[i].x, middle + x))
			return foot
		for x: float in [-1.6, -0.8, 0.0, 0.8, 1.6]:
			here.bar(Vector3(middle + x, foot, -0.15), Vector3(middle + x, tall.call(x), -0.15), 0.05 if absf(x) == 0.8 else 0.03, lead)
		for y: float in [0.75, 1.5, 2.2]:
			var x := PANE.x - 0.1
			while x > 0.1 and float(tall.call(-x)) < foot + y:
				x -= 0.06
			here.bar(Vector3(middle - x, foot + y, -0.15), Vector3(middle + x, foot + y, -0.15), 0.045 if y == 1.5 else 0.03, lead)
	for k in Chapel.BAYS + 1:
		var x := side * clampf(k * Chapel.BAY, 0.75, Chapel.BAY * Chapel.BAYS - 0.2)
		here.block(x - 0.3, x + 0.3, foot, foot + 0.62, -0.52, 0.12, trim)
		here.block(x - 0.36, x + 0.36, foot + 0.62, foot + 0.72, -0.58, 0.18, trim)
		here.block(x - 0.13, x + 0.13, foot, foot + 0.6, -0.6, -0.5, w.material("plain", Color("c08a3a")))

## The blue vault over the altar: four cells, each a pointed fall from the middle to one side, small gold stars in rows all
## over, gold ribs between the cells and round the edges; cut open towards the view along a pale edge at STAR's `cut`.
func _stars() -> void:
	var blue := _shining(Color("2b4a96"), Color("2b47a0"), 0.15, 0.09)
	var middle := (float(STAR["from"]) + float(STAR["to"])) / 2.0
	var half := (float(STAR["to"]) - float(STAR["from"])) / 2.0
	var wide := func(x: float) -> float: return lerpf(STAR["near"], STAR["far"], (x - float(STAR["from"])) / (2.0 * half))
	# (a from the middle to the cell's outer edge, b across it; cells 0 and 1 to the doors and the altar, 2 and 3 to the sides)
	var cell := func(q: int, a: float, b: float) -> Vector3:
		var u := (a if q == 1 else -a) if q < 2 else a * b
		var v := a * b if q < 2 else (a if q == 3 else -a)
		var x := middle + u * half
		var rise := canopy(x) - SPRING - (0.0 if q < 2 else 0.35 * a * a)
		return Vector3(x, SPRING - 0.05 + rise * arch(v if q < 2 else u), v * float(wide.call(x)))
	var open := (middle - float(STAR["cut"])) / half # (as far before the middle as it stands)
	var random := RandomNumberGenerator.new()
	random.seed = 15
	var stars := SurfaceTool.new()
	stars.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q in 4:
		kit.surface(14, 28, func(u: float, v: float) -> Vector3:
			var a := u * open if q == 0 else u
			return cell.call(q, a, lerpf(maxf(-1.0, -open / maxf(a, 0.001)), 1.0, v) if q > 1 else v * 2.0 - 1.0), Vector3.DOWN, blue)
		var rows := 5 if q < 2 else 10
		for i in rows:
			var a := (i + 0.75) / (rows + 0.35)
			var across_it := 2.0 * a * (6.6 if q < 2 else half)
			var count := maxi(1, roundi(across_it / (0.86 if q < 2 else 0.62)))
			for k in count:
				var b := (k + (0.5 if i % 2 else 0.25) + random.randf_range(-0.08, 0.08)) / count * 1.88 - 0.94
				var at: Vector3 = cell.call(q, a, b)
				if Vector2(at.x - MEDAL.x, at.z).length() < MEDAL.y + 0.3 or at.x < float(STAR["cut"]) + 0.15:
					continue
				var along: Vector3 = (cell.call(q, a + 0.01, b) - at).normalized()
				var over: Vector3 = (cell.call(q, a, b + 0.01) - at).normalized()
				var normal := along.cross(over).normalized()
				if normal.y > 0.0:
					normal = -normal
				# (turned towards the view, or the slant would flatten a star to a dash)
				_star(stars, at + normal * 0.09, (normal + Vector3(-1.3, 0.1, 0.0)).normalized(), 0.12 if random.randf() < 0.7 else 0.09, random.randf() * 0.8)
	kit.mesh(w.commit(stars), Vector3.ZERO, _shining(Color("e9c45f"), Color("ffd873"), 0.45, 0.5)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The ribs: from the four corners up to the tracery, round the four edges.
	for way: float in [-1.0, 1.0]:
		for side: float in [-1.0, 1.0]:
			var line := PackedVector3Array()
			for i in 17:
				var a := lerpf(1.0 if way > 0.0 else open, 0.2, i / 16.0)
				line.append(cell.call(0 if way < 0.0 else 1, a, side) - Vector3(0, 0.03, 0))
			_rib(line, 0.25)
	for q in range(1, 4):
		var edge := PackedVector3Array()
		for i in 41:
			edge.append(cell.call(q, 1.0, lerpf(-1.0 if q == 1 else -open, 1.0, i / 40.0)) - Vector3(0, 0.02, 0))
		_rib(edge, 0.27 if q < 2 else 0.2)
	var cut := PackedVector3Array()
	for i in 49:
		var v := i / 24.0 - 1.0
		cut.append((cell.call(0, open, v / open) if absf(v) < open else cell.call(3 if v > 0.0 else 2, absf(v), -open / absf(v))) + Vector3(-0.06, 0.12, 0))
	kit.sweep(cut, 0.3, 0.24, trim)

## A rib: a broad gold band with darker edges, a lighter one along its middle.
func _rib(line: PackedVector3Array, wide: float) -> void:
	kit.sweep(line, wide, 0.12, w.material("plain", Color("8f5f27")))
	var inner := PackedVector3Array()
	for p in line:
		inner.append(p - Vector3(0, 0.035, 0))
	kit.sweep(inner, wide * 0.62, 0.12, w.material("plain", Color("c8923f")))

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
## round it.
func _medallion() -> void:
	var at := Vector3(MEDAL.x, canopy(MEDAL.x) - 0.32, 0.0)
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
	var tilt := atan(float(STAR["climb"])) + deg_to_rad(8.0)
	var out := Vector3(-sin(tilt), -cos(tilt), 0.0)
	var right := Vector3.BACK
	kit.mesh(quad, at, made, Basis(right, out.cross(right), out)).name = "ChapelTracery"
	var lens: Material = _shining(Color("fff6dd"), Color("fff3d6"), 1.4, 2.4)
	for k in 8:
		var a := TAU * (k + 0.5) / 8.0
		var p := Vector2(MEDAL.x + cos(a) * (MEDAL.y + 0.3), sin(a) * (MEDAL.y + 0.3))
		kit.mesh(_ball(0.07), Vector3(p.x, SPRING - 0.05 + (canopy(p.x) - SPRING) * arch(p.y / 6.4) - 0.08, p.y), lens)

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
		var image := Image.create(192, 192, true, Image.FORMAT_RGBA8)
		for y in 192:
			for x in 192:
				image.set_pixel(x, y, _tracery_tone(Vector2(x + 0.5, y + 0.5) / 96.0 - Vector2.ONE))
		for y in range(190, 1, -1): # every opening's upper edge in shade
			for x in 192:
				var tone := image.get_pixel(x, y)
				if tone.a > 0.0 and tone.v < 0.8 and image.get_pixel(x, y - 2).v > 0.9:
					image.set_pixel(x, y, tone.darkened(0.35))
		image.generate_mipmaps()
		_rose = ImageTexture.create_from_image(image)
	return _rose

## One spot of the round tracery, from the photo of it: six four-leaved openings, between them pairs of slots that bend
## outwards and a small three-leaved one at the rim, a round eye with twelve petals; the lit vault behind it green and gold.
static func _tracery_tone(p: Vector2) -> Color:
	var r := p.length()
	var cream := Color("f7ecd2")
	if r > 0.995:
		return Color(0, 0, 0, 0)
	if r > 0.955:
		return Color("c1924a")
	if r > 0.93:
		return Color("8a6430")
	var sixth := TAU / 6.0
	var a := fposmod(p.angle() + sixth / 2.0, sixth) - sixth / 2.0
	var b := fposmod(p.angle(), sixth) - sixth / 2.0
	var q := Vector2(cos(a), sin(a)) * r
	var s := Vector2(cos(b), sin(b)) * r
	var leaf := Color("a39a4a").lerp(Color("5fa37e"), clampf(1.25 - r * 1.3, 0.0, 1.0))
	if r < 0.13:
		return Color("3fae86")
	if r < 0.175:
		return cream
	if r < 0.35:
		return leaf if absf(a) < 0.2 * (1.0 - absf(r - 0.26) * 6.0) or absf(b) < 0.2 * (1.0 - absf(r - 0.26) * 6.0) else cream
	for lobe: Array in [[Vector2(0.79, 0), 0.095], [Vector2(0.68, 0.115), 0.092], [Vector2(0.68, -0.115), 0.092], [Vector2(0.62, 0), 0.08], [Vector2(0.53, 0), 0.05], [Vector2(0.46, 0), 0.026]]:
		if q.distance_to(lobe[0]) < float(lobe[1]):
			return leaf
	for lobe: Array in [[Vector2(0.87, 0), 0.036], [Vector2(0.82, 0.036), 0.034], [Vector2(0.82, -0.036), 0.034]]:
		if s.distance_to(lobe[0]) < float(lobe[1]):
			return leaf
	var away := 0.036 + 0.105 * smoothstep(0.52, 0.86, s.x)
	if s.x > 0.38 and s.x < 0.86 and absf(absf(s.y) - away) < 0.021 + 0.012 * sin((s.x - 0.38) * 6.5):
		return leaf
	return cream

## A side's bowl lamps, their iron and lead in one mesh.
func _lamps(side: float) -> void:
	var amber := _shining(Color("f0b862"), Color("ffc066"), 0.7, 1.4)
	var iron := Figures.new(kit)
	for lamp: Array in LAMPS:
		bowl_lamp(kit, iron, Vector3(lamp[0], lamp[2], side * float(lamp[1])), LAMP_CUT, amber)
	iron.done()

## A lamp as in the photos: an eight-sided bowl of amber glass in lead, a band of small crosses round its rim, an arc and a
## stem in every pane, a drop under it, eight rods up to one hook.
static func bowl_lamp(on: Kit, lead: Figures, at: Vector3, ceiling: float, amber: Material) -> void:
	var iron := Color("3a2a1e")
	var worn := Color("7a5a38")
	on.cylinder(0.1, 0.34, at - Vector3(0, 0.3, 0), amber, 8, 0.47)
	on.cylinder(0.47, 0.15, at - Vector3(0, 0.055, 0), amber, 8, 0.52)
	var point := func(k: float, radius: float, y: float) -> Vector3: # (a cylinder's corners start on its z axis)
		var i := floorf(k)
		var p := Vector2(sin(TAU * i / 8.0), cos(TAU * i / 8.0)).lerp(Vector2(sin(TAU * (i + 1.0) / 8.0), cos(TAU * (i + 1.0) / 8.0)), k - i)
		return at + Vector3(p.x * radius, y, p.y * radius)
	var bowl := func(k: float, t: float) -> Vector3: return point.call(k, lerpf(0.108, 0.478, t), lerpf(-0.47, -0.13, t))
	for k in 8:
		for band: Array in [[0.53, 0.02, 0.016, iron], [0.485, -0.13, 0.014, iron]]:
			lead.limb(point.call(k, band[0], band[1]), point.call(k + 0.999, band[0], band[1]), band[2], band[2], band[3], band[3], 4)
		lead.limb(bowl.call(k, 0.0), bowl.call(k, 1.0), 0.014, 0.014, iron, iron, 4)
		for q in 3: # the rim's crosses
			for way: Array in [[0.0, 1.0], [1.0, 0.0]]:
				lead.limb(point.call(k + (q + float(way[0])) / 3.001, 0.492, -0.125), point.call(k + (q + float(way[1])) / 3.001, 0.532, 0.015), 0.006, 0.006, iron, iron, 3)
		for q in 6: # the arc in the pane, and its stem
			var t0 := q / 6.0
			var t1 := (q + 1) / 6.0
			lead.limb(bowl.call(k + 0.14 + 0.72 * t0, 0.98 - 0.78 * sin(PI * t0)), bowl.call(k + 0.14 + 0.72 * t1, 0.98 - 0.78 * sin(PI * t1)), 0.007, 0.007, worn, worn, 3)
		lead.limb(bowl.call(k + 0.5, 0.0), bowl.call(k + 0.5, 0.2), 0.007, 0.007, worn, worn, 3)
		lead.limb(point.call(k, 0.53, 0.02), at + Vector3(0, 1.1, 0), 0.009, 0.007, iron, iron, 3)
	lead.ball(at - Vector3(0, 0.5, 0), Vector3(0.1, 0.05, 0.1), Figures.one(iron), 8, 4)
	lead.ball(at - Vector3(0, 0.58, 0), Vector3(0.03, 0.07, 0.03), Figures.one(worn), 6, 5)
	lead.ball(at + Vector3(0, 1.12, 0), Vector3(0.045, 0.06, 0.045), Figures.one(iron), 6, 4)
	lead.limb(at + Vector3(0, 1.1, 0), Vector3(at.x, ceiling, at.z), 0.013, 0.013, iron, iron, 5)

## The windows' light at an hour of aps.gd's PRESETS: the day's own, softened by the glass; after dark the lamps'.
static func by_hour(light: Light3D, preset: Dictionary) -> void:
	light.light_color = Color("ffcf98") if preset["lamps"] else Color(String(preset["sun"])).lerp(Color("fff6e6"), 0.5)
	light.light_energy = 0.55 if preset["lamps"] else 0.35 + 0.5 * float(preset["energy"])

## The light in here: warm, from the lamps and the tracery's; and one that slants in from the high windows on the north
## side and casts the shadows (by_hour). Only while the student is inside (aps.gd). After dark the hall shines out through the
## glass as well.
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
	windows.name = WINDOW_LIGHT
	windows.shadow_enabled = true
	windows.shadow_blur = 0.55
	windows.shadow_bias = 0.03
	windows.shadow_normal_bias = 0.6
	windows.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	windows.directional_shadow_max_distance = DISTANCE + 60.0
	windows.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	windows.basis = Basis.looking_at(Vector3(0.42, -0.74, 0.5))
	group.add_child(windows)
	for side: float in [-1.0, 1.0]:
		for x: float in [4.0, 14.0]:
			kit.omni(Vector3(x, 3.3, side * (6.2 if x < 9.0 else 4.6)), 4.2, 12.0, Color("ffc67c"))
