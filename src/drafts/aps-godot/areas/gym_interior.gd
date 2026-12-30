extends RefCounted
## Inside the Immaculate Heart Gymnasium, from the photos in assets/images/buildings/
## ih_gym immaculate heart/ and Sean's answers and marked-up screenshots: the main
## court down the middle of the hall, its lines filling the red surface (the HAU seal
## at centre court, HOLY ANGEL UNIVERSITY along the stage's end), a white practice court
## laid across the hall in front of the stage; steel bleachers upstairs on both long
## sides over striped parapet walls; the stage at the south end, its front curved,
## with the WELCOME ANGELITES banner, line-array speakers hung over it and a long
## stair up each side wall; the big striped end walls beside it curving round to the
## stage; and a balcony (the mezzanine) across the north end over the side entrance.
##
## Each stand has two stairs, one at each end, each beside an exit, as at the left
## entrance (the "entering from the left entrance" photo): from the doorway a
## corridor runs in, a stair climbs beside it behind a grille, away from the door
## and up to the stand's aisle by the court rail. On the west (front) side these are
## the left and right entrances; on the east side two open doorways in the back
## wall. Downstairs on the west: the equipment room on the left of the entry
## corridor, the lobby with columns, a wooden platform and grille gates onto the
## court, a corridor past closed rooms to the right entrance, and the backstage room.
## The east side mirrors it with a lobby, a corridor, closed rooms and a storage room.
##
## Everything is in the gym's local frame (see gym.gd): x runs north to south along
## the front (71 at the north gable, 140.5 at the south one), z from 0 at the front
## to -41 at the back. Floors are levels: the lobby (0.75) lies under the stands'
## deck (4.95), so floor_at() and blocked() take the height the walker is at now.
##
## The camera inside is a low 2.5D view in three zones (face_for): in the west half
## it faces the west stand, in the east half the east stand, on the stage the stage.
## Whatever would stand in front of it is cut away: the groups in cuts() fade out by
## hidden() (they keep casting shadows, so the hall stays shaded).

const Kit := preload("res://campus_kit.gd")

## Hall floor, the stands' deck and the stage top, in metres.
const FLOOR := 0.75
const DECK := 4.95
const STAGE_TOP := 1.95
## Walls that are cut away keep a stub this high, so rooms still read as a plan.
const STUB := 1.2
## Inner faces of the outer walls.
const N_IN := 71.4
const S_IN := 140.1
const W_IN := -0.4
const E_IN := -40.6
## The parapets' court faces, the balcony's front edge and the stage front.
const WEST := -11.0
const EAST := -30.0
const MEZZ := 77.5
const STAGE_X := 129.0
## The stage front bulges towards the court: STAGE_X in the middle, CURVE further
## back at the flanking walls, cut square at STAGE_CORNER where its side stairs land.
const CURVE := 2.4
const STAGE_CORNER := 131.0
## The bleacher rows run between the two stairs of each stand; flat deck beyond.
const ROWS_START := 84.0
const ROWS_END := 121.6
## The red surface (79 to RED_END) and the main court's lines on it: baselines at
## COURT_N and COURT_S, sidelines COURT_HALF either side of the hall's middle.
const RED_END := 121.0
const COURT_N := 80.5
const COURT_S := 119.5
const COURT_HALF := 7.5
## The other court (the practice court across the hall in front of the stage), past a strip of bare floor.
const PRACTICE := 122.0
const OTHER_END := 128.5
## The cross courts' hoops on both parapets, and the stands' aisles (local x).
const WALL_HOOPS := [98.4, 109.5]
const AISLES := [88.35, 97.05, 109.1, 117.8]
## The side entrance (the steps run from the gable at 71 to here) and its middle.
const VESTIBULE_END := 73.5
## The concrete ramp up to it from the lane: its foot (local x), and how far its let-down sides
## reach either side of the middle.
const RAMP_FOOT := 67.4
const RAMP_FLARE := 4.4
const LANE_Y := -0.185
## What only shows from outside goes in groups whose names start so.
const OUTDOORS := "Outdoors"
## The camera layers (aps.gd): the gym's own, which the view inside draws, and one for what only shows
## in there (the daylight in the doorways), in nodes named ONLY_INSIDE.
const LAYER := 2
const LAYER_ONLY := 4
const ONLY_INSIDE := "OnlyInside"
## From the student to the farthest thing the view inside shows.
const SPAN := 72.0
const SIDE_DOOR := -20.5
const NORTH := 71.0
const BAY := 69.5 / 12.0
## Stair: [x0, x1, z0, z1, axis, rising towards +1/-1 along it, risers, going].
## Every riser is 0.15 m from the hall floor.
const STAIRS := [
	[82.2, 83.8, -9.44, -1.6, "z", -1, 28, 0.28], # west stand, from the left entrance's corridor
	[121.8, 123.4, -9.44, -1.6, "z", -1, 28, 0.28], # west stand, from the right entrance's passage
	[82.2, 83.8, -39.4, -31.56, "z", 1, 28, 0.28], # east stand, from the north back doorway
	[121.8, 123.4, -39.4, -31.56, "z", 1, 28, 0.28], # east stand, from the south back doorway
	[127.8, STAGE_CORNER + 0.01, -12.6, -11.0, "x", 1, 8, 0.4], # up the west side wall onto the stage
	[127.8, STAGE_CORNER + 0.01, -30.0, -28.4, "x", 1, 8, 0.4], # up the east side wall onto the stage
	[136.2, 137.8, -10.6, -8.6, "z", -1, 8, 0.25], # backstage room up to the stage, west
	[136.2, 137.8, -32.4, -30.4, "z", 1, 8, 0.25], # backstage room up to the stage, east
]
## The openings in the stands' decks over their four stairs.
const HOLES := [[82.2, 83.8, -9.44, -1.6], [121.8, 123.4, -9.44, -1.6], [82.2, 83.8, -39.4, -31.56],
	[121.8, 123.4, -39.4, -31.56]]
## The exits: doorway centres along the front and the back wall (local x), as on the front.
const DOORWAYS := [[78.6, 80.8], [119.4, 121.0]]
## Walls: [x0, x1, z0, z1, from, to]: solid for a walker whose floor is in [from, to).
## LOW walls stand under the deck, ALL go up to the roof.
const LOW := 4.6
const WALLS := [
	# Equipment room: its wall on the entry corridor (a door at z -5.4..-6.6) and on the lobby.
	[77.5, 77.7, -5.4, -0.4, -1.0, LOW], [77.5, 77.7, -7.7, -6.6, -1.0, LOW], [71.4, 77.7, -7.7, -7.5, -1.0, LOW],
	# The grille between the entry corridor and the west stand's north stair (open at its
	# foot), the stair's wall on the lobby, and the lockers against the grille.
	[82.0, 82.2, -9.44, -1.6, -1.0, LOW], [83.8, 84.0, -9.44, -0.4, -1.0, LOW], [81.4, 82.0, -6.0, -3.0, -1.0, 3.0],
	# West rooms: on the lobby, along the corridor, between rooms, the right entrance's passage.
	[94.8, 95.0, -5.7, -0.4, -1.0, LOW], [95.0, 118.8, -5.7, -5.5, -1.0, LOW], [105.9, 106.1, -5.5, -0.4, -1.0, LOW],
	[118.6, 118.8, -5.5, -0.4, -1.0, LOW],
	# The grille between the passage and the south stair, and the stair's far wall.
	[121.6, 121.8, -9.44, -1.6, -1.0, LOW], [123.4, 123.6, -9.44, -0.4, -1.0, LOW],
	# West parapet, open at two doorways; the wall to the backstage room, open at its door.
	[95.0, 101.0, -11.0, -10.6, -1.0, LOW], [102.4, 125.4, -11.0, -10.6, -1.0, LOW], [126.8, 129.0, -11.0, -10.6, -1.0, LOW],
	[129.0, 129.4, -7.4, -0.4, -1.0, LOW], [129.0, 129.4, -10.6, -9.0, -1.0, LOW],
	# West flanking wall of the stage, open at the backstage door.
	[129.0, 136.2, -11.0, -10.6, -1.0, 99.0], [137.8, 140.1, -11.0, -10.6, -1.0, 99.0],
	# East parapet with four doorways; the closed north-east room.
	[77.5, 79.0, -30.4, -30.0, -1.0, LOW], [80.6, 88.0, -30.4, -30.0, -1.0, LOW], [89.4, 101.0, -30.4, -30.0, -1.0, LOW],
	[102.4, 125.4, -30.4, -30.0, -1.0, LOW], [126.8, 129.0, -30.4, -30.0, -1.0, LOW],
	[71.4, 77.5, -30.4, -30.0, -1.0, LOW], [77.5, 77.7, -40.6, -30.4, -1.0, LOW],
	# The east stairs' grilles and far walls.
	[82.0, 82.2, -39.4, -31.56, -1.0, LOW], [83.8, 84.0, -40.6, -31.56, -1.0, LOW],
	[121.6, 121.8, -39.4, -31.56, -1.0, LOW], [123.4, 123.6, -40.6, -31.56, -1.0, LOW],
	# East rooms along the back wall, and the wall to the east backstage room.
	[94.8, 95.0, -40.6, -35.2, -1.0, LOW], [95.0, 118.8, -35.2, -35.0, -1.0, LOW], [106.9, 107.1, -40.6, -35.2, -1.0, LOW],
	[118.6, 118.8, -40.6, -35.2, -1.0, LOW],
	[129.0, 129.4, -32.0, -30.4, -1.0, LOW], [129.0, 129.4, -40.6, -33.6, -1.0, LOW],
	# East flanking wall of the stage, open at the backstage door.
	[129.0, 136.2, -30.4, -30.0, -1.0, 99.0], [137.8, 140.1, -30.4, -30.0, -1.0, 99.0],
	# The side entrance's reveals, and the columns under the balcony and the lobby's deck.
	[71.0, 74.0, -17.65, -17.45, -1.0, LOW], [71.0, 74.0, -23.55, -23.35, -1.0, LOW],
	[76.95, 77.45, -13.75, -13.25, -1.0, LOW], [76.95, 77.45, -27.75, -27.25, -1.0, LOW],
	[77.25, 77.75, -11.05, -10.55, -1.0, LOW], [83.05, 83.55, -11.05, -10.55, -1.0, LOW],
	[88.85, 89.35, -11.05, -10.55, -1.0, LOW], [94.75, 95.25, -11.05, -10.55, -1.0, LOW],
	# The lobby's grille fence between the columns, open at its two gates.
	[77.8, 80.0, -10.85, -10.75, -1.0, 3.0], [81.2, 83.0, -10.85, -10.75, -1.0, 3.0], [83.6, 88.8, -10.85, -10.75, -1.0, 3.0],
	[91.6, 94.7, -10.85, -10.75, -1.0, 3.0],
	# Upstairs: the booth on the east stand.
	[101.0, 107.0, -40.6, -36.5, LOW, 99.0],
	# The LED screen on the stage, and the drum kit.
	[136.3, 136.9, -22.1, -18.9, 1.5, 3.0], [131.7, 133.5, -14.4, -12.4, 1.5, 3.0],
	# Equipment room racks along its outer and north walls.
	[71.75, 77.15, -1.3, -0.4, -1.0, 3.0], [71.4, 72.2, -7.4, -1.3, -1.0, 3.0],
	# Portable hoops behind each baseline; the angel trophy and chairs in the court's corner.
	[78.0, 80.3, -21.2, -19.8, -1.0, 3.0], [119.7, 121.9, -21.2, -19.8, -1.0, 3.0],
	[113.1, 120.2, -29.95, -28.8, -1.0, 3.0],
	# The water station, the practice net's posts, and the cases on wheels at the north end.
	[122.5, 123.2, -30.0, -29.4, -1.0, 3.0], [121.4, 121.9, -19.65, -19.15, -1.0, 3.0], [121.4, 121.9, -21.85, -21.35, -1.0, 3.0],
	[81.3, 85.4, -29.95, -29.0, -1.0, 3.0],
	# Lobby things, as in its photo: the red lift, the folded tables against the fence,
	# the bins, the wooden cabinet by the column, and the low wooden platform.
	[84.2, 85.4, -10.5, -9.6, -1.0, 3.0], [86.4, 88.4, -10.75, -10.4, -1.0, 3.0], [91.8, 93.6, -10.6, -10.1, -1.0, 3.0],
	[93.8, 94.7, -10.6, -9.4, -1.0, 3.0], [85.0, 90.5, -3.4, -0.6, -1.0, 3.0],
	# Lockers in the right entrance's passage and in the north back passage.
	[121.0, 121.6, -6.4, -4.0, -1.0, 3.0], [81.4, 82.0, -38.0, -35.0, -1.0, 3.0],
	# Backstage rooms: a table and racks (west), crates and cases (east).
	[132.5, 135.0, -6.2, -4.4, -1.0, 3.0], [138.6, 140.1, -9.0, -1.0, -1.0, 3.0], [131.0, 135.5, -40.6, -38.4, -1.0, 3.0],
]

var w # the World being built (world.gd)
var kit # campus_kit.gd in the gym's frame
var groups := {}
var _pending := {}

## The pivot's groups: the first two always show (InteriorLights only once inside);
## the rest are cut away by hidden(). Each bay of the roof structure is two groups,
## its west and east halves (Ceiling0W .. Ceiling11E).
static func group_names() -> Array:
	var names := ["Interior", "InteriorLights", "Roof", "NorthWall", "FrontWall", "BackWall", "Mezzanine",
		"WestStands", "WestWalls", "WestStairs", "EastStands", "EastWalls", "EastStairs", "StageBack", "SouthHoop"]
	for i in 12:
		names.append("Ceiling%dW" % i)
		names.append("Ceiling%dE" % i)
	return names

static func cuts() -> Array:
	return group_names().slice(2)

## Inside the walls (local), the doorways included.
static func inside(lx: float, lz: float) -> bool:
	return lx > NORTH and lx < 140.5 and lz < 0.0 and lz > -41.0

## Which way the camera faces inside, in quarter turns past the gym's front view:
## 0 east (the east half, L), 1 south (the stage, F), 2 west (the west half, R).
## Across the middle line it glides round through the stage's view.
static func face_for(lx: float, lz: float) -> float:
	var sides := 2.0 * smoothstep(SIDE_DOOR - 2.5, SIDE_DOOR + 2.5, lz)
	return lerpf(sides, 1.0, smoothstep(126.5, 128.5, lx))

## The zone a camera facing face (see face_for) is looking at: "L", "F" or "R".
static func side_for(face: float) -> String:
	return "L" if face < 0.6 else ("R" if face > 1.4 else "F")

## Whether a group is cut away for a student at local (lx, lz) standing at height y,
## with the camera looking at side ("L", "F" or "R").
static func hidden(group: String, lx: float, lz: float, y: float, side: String) -> bool:
	if not inside(lx, lz):
		return false
	var low := y < LOW - 0.1
	var under_west := low and lz > WEST - 0.2
	var under_east := low and lz < EAST + 0.2
	match group:
		"Roof", "NorthWall": # (the north wall's blank outside would show in the side views too)
			return true
		"FrontWall":
			return side == "L"
		"BackWall":
			return side == "R"
		"Mezzanine":
			return low and (side == "F" or lx < 85.0)
		"WestStands":
			# Seen from the court the deck stays over the lobby, as in its photo, until
			# the student is too deep under it to be seen beneath its edge.
			return side == "L" or (under_west and lz > -3.0)
		"WestWalls":
			return side == "L" or under_west
		"EastStands":
			return side == "R" or (under_east and lz < -38.0)
		"EastWalls":
			return side == "R" or under_east
		"WestStairs":
			return side == "L"
		"EastStairs":
			return side == "R"
		"StageBack":
			return lx > 135.8 and lz < -10.6 and lz > -30.4
		"SouthHoop": # it stands before the banner in the stage's view
			return y >= STAGE_TOP - 0.3 and lx >= STAGE_X - 0.3 and side == "F"
	if group.begins_with("Ceiling"):
		var half := group.right(1)
		if side == "L":
			return half == "W"
		if side == "R":
			return half == "E"
		# Facing the stage, a bay shows only beyond the student.
		var start := NORTH + int(group.trim_prefix("Ceiling").left(-1)) * BAY
		return start < lx + 1.5
	return false

## Where the camera closes in to a low side view: on the stage, the stands and the
## balcony (a student up there).
static func perched(lx: float, lz: float, y: float) -> bool:
	if not inside(lx, lz):
		return false
	return y >= LOW - 0.1 or (y >= STAGE_TOP - 0.3 and lx >= STAGE_X - 0.3)

## Where the curved stage front stands at local z.
static func stage_front(lz: float) -> float:
	return minf(STAGE_X + CURVE * pow((lz - SIDE_DOOR) / 9.5, 2.0), STAGE_CORNER)

## Where a stand's big end wall stands at local z: it curves from 129 at the outer
## wall round to the stage's corner (STAGE_CORNER) at the flanking wall.
static func end_wall(lz: float) -> float:
	var from := W_IN if lz > SIDE_DOOR else E_IN
	var t := clampf(absf(lz - from) / 10.6, 0.0, 1.0)
	return STAGE_CORNER - 2.0 * sqrt(1.0 - t * t)

# --- Floors and collision ------------------------------------------------------------

## The side entrance's ramp at a point, its sides let down to the lane past the doorway's width.
static func ramp_y(lx: float, lz: float) -> float:
	var up := clampf((lx - RAMP_FOOT) / (VESTIBULE_END - RAMP_FOOT), 0.0, 1.0)
	var side := 1.0 - clampf((absf(lz - SIDE_DOOR) - 2.9) / (RAMP_FLARE - 2.9), 0.0, 1.0)
	return lerpf(LANE_Y, FLOOR, up * side)

## The height of the stair at a point, or NAN off it.
static func _stair(stair: Array, lx: float, lz: float) -> float:
	if lx < stair[0] or lx > stair[1] or lz < stair[2] or lz > stair[3]:
		return NAN
	var low: float = stair[0] if stair[4] == "x" else stair[2]
	var high: float = stair[1] if stair[4] == "x" else stair[3]
	var along := lx if stair[4] == "x" else lz
	var t: float = along - low if stair[5] > 0 else high - along
	var risers: int = stair[6]
	return FLOOR + 0.15 * clampi(floori(t / float(stair[7])) + 1, 1, risers)

static func _in(rect: Array, lx: float, lz: float) -> bool:
	return lx >= rect[0] and lx <= rect[1] and lz >= rect[2] and lz <= rect[3]

## The stands' and balcony's walking surface (the deck or a bleacher row), or NAN.
static func deck_at(lx: float, lz: float) -> float:
	if lx < N_IN or lx > STAGE_CORNER:
		return NAN
	for hole in HOLES:
		if _in(hole, lx, lz):
			return NAN
	if lz > WEST and lz <= W_IN:
		if lx > end_wall(lz):
			return NAN
		if lx < ROWS_START or lx > ROWS_END or lz <= -9.4:
			return DECK # the flat ends and the aisle along the rail
		return DECK + 0.4 * mini(floori((lz + 9.4) / 0.9) + 1, 10)
	if lz >= EAST and lz <= WEST:
		return DECK if lx < MEZZ else NAN
	if lz < EAST and lz >= E_IN:
		if lx > end_wall(lz):
			return NAN
		if lx < ROWS_START or lx > ROWS_END or lz >= -32.0:
			return DECK
		return DECK + 0.4 * mini(floori((-32.0 - lz) / 0.9) + 1, 9)
	return NAN

## Every floor at a point: [height, solid] (solid floors fill down to the hall floor).
static func floors(lx: float, lz: float) -> Array:
	var ground := FLOOR
	if lx < VESTIBULE_END and absf(lz - SIDE_DOOR) < 2.9:
		ground = ramp_y(lx, lz)
	var list := [[ground, false]]
	for stair in STAIRS:
		var h := _stair(stair, lx, lz)
		if not is_nan(h):
			list.append([h, true])
	if lz >= -30.4 and lz <= -10.6 and lx >= stage_front(lz):
		list.append([STAGE_TOP, true])
	var deck := deck_at(lx, lz)
	if not is_nan(deck):
		list.append([deck, false])
	return list

## The floor a walker at height level stands on here: the highest one it can step
## onto (0.5 m up at most). Without a level, the hall floor's storey.
static func floor_at(lx: float, lz: float, level := NAN) -> float:
	var from := FLOOR if is_nan(level) else level
	var best := -INF
	var lowest := INF
	for entry in floors(lx, lz):
		var h: float = entry[0]
		lowest = minf(lowest, h)
		if h <= from + 0.5 and h > best:
			best = h
	return best if best > -INF else lowest

static func _in_doorway(lx: float) -> bool:
	for doorway in DOORWAYS:
		if lx > doorway[0] and lx < doorway[1]:
			return true
	return false

static func blocked(lx: float, lz: float, level := NAN) -> bool:
	var from := FLOOR if is_nan(level) else level
	var at := floor_at(lx, lz, from)
	if not is_nan(level) and at < from - 0.6:
		return true # no stepping off a deck, a row or the stage
	for entry in floors(lx, lz):
		if entry[1] and entry[0] > at + 0.5:
			return true # the side of a stair or of the stage
	# The outer walls, open at the doorways front and back and the side entrance.
	var ground := at < LOW
	if (lz > W_IN or lz < E_IN) and not (ground and _in_doorway(lx)):
		return true
	if lx > S_IN:
		return true
	if lx < N_IN and not (ground and absf(lz - SIDE_DOOR) < 2.85):
		return true
	for wall in WALLS:
		if lx >= wall[0] and lx <= wall[1] and lz >= wall[2] and lz <= wall[3] and at >= wall[4] and at < wall[5]:
			return true
	return false

## The height under the roof sheets at local z.
static func roof_under(lz: float) -> float:
	return 12.0 + 4.6 * (1.0 - absf(lz - SIDE_DOOR) / 23.1) - 0.25

# --- Building ---------------------------------------------------------------------------

func build(world, by_name: Dictionary) -> void:
	w = world
	groups = by_name
	kit = Kit.new(w)
	for group in group_names():
		_pending[group] = []
	_under("Interior", func() -> void:
		_floor()
		_court()
		_practice_floor())
	_west_ground()
	_east_ground()
	_stands("WestStands", 1.0)
	_stands("EastStands", -1.0)
	_mezzanine()
	_stairs()
	_stage()
	_end_walls()
	_side_walls()
	_under("Interior", _hall_things)
	_ceiling()
	_lights()
	_daylight()
	_emit()

## Queues a box for a group; _emit() builds each group's boxes under its node.
func _put(group: String, size: Vector3, at: Vector3, made: Material, turn := 0.0, tilt := 0.0) -> void:
	(_pending[group] as Array).append([size, at, made, turn, tilt])

## A box between two corners.
func _cube(group: String, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, made: Material) -> void:
	_put(group, Vector3(absf(x1 - x0), absf(y1 - y0), absf(z1 - z0)), Vector3((x0 + x1) / 2.0, (y0 + y1) / 2.0, (z0 + z1) / 2.0), made)

## A wall that the camera can cut away: its stub always shows, the rest is in group.
func _wall(group: String, x0: float, x1: float, z0: float, z1: float, top: float, made: Material, from := FLOOR) -> void:
	_cube("Interior", x0, x1, from - 0.05, STUB, z0, z1, made)
	_cube(group, x0, x1, STUB, top, z0, z1, made)

func _emit() -> void:
	for group in group_names():
		_under(group, func() -> void:
			for entry in _pending[group]:
				w.box(entry[0], entry[1], entry[2], entry[3], entry[4]))

## Builds straight into a group (the kit's parts, meshes, floors).
func _under(group: String, make: Callable) -> void:
	w._flush()
	var saved: Node3D = w.root
	w.root = groups[group]
	make.call()
	w._flush()
	w.root = saved

func _plain(hex: String) -> Material:
	return w.material("plain", Color(hex))

func _cream() -> Material:
	return w.material("stucco", Color("f7f4ea"))

func _steel() -> Material:
	return _plain("4d5558") # the stands' and stairs' rails

## Text lying in a plane turned by a basis (Label3D faces +z, reads along +x).
func _text(text: String, at: Vector3, height: float, ink: Color, basis := Basis.IDENTITY, lit := true) -> Label3D:
	var label := Label3D.new()
	label.name = text
	label.text = text
	label.font_size = 64
	label.outline_size = 0
	label.modulate = ink
	label.shaded = lit
	label.alpha_cut = Label3D.ALPHA_CUT_OPAQUE_PREPASS
	label.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	label.pixel_size = height * 0.62 / 64.0
	label.transform = Transform3D(basis, at)
	w.root.add_child(label)
	return label

# --- Floors ----------------------------------------------------------------------------------

## A flat patch of paint on the hall floor, `coat` coats up (3 mm each, so none of them flickers).
func _paint(shape: PackedVector2Array, coat: int, made: Material) -> void:
	var triangles := PackedVector2Array()
	for i in Geometry2D.triangulate_polygon(shape):
		triangles.append(shape[i])
	kit.ground(triangles, FLOOR + coat * 0.003, made)

func _patch(x0: float, x1: float, z0: float, z1: float, coat: int, made: Material) -> void:
	_paint(PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)]), coat, made)

func _line(points: PackedVector2Array, coat: int, made: Material, width := 0.075) -> void:
	kit.strip(points, width, FLOOR + coat * 0.003, made)

func _oblong(x0: float, x1: float, z0: float, z1: float, coat: int, made: Material, width := 0.075) -> void:
	_line(PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0)]), coat, made, width)
	_line(PackedVector2Array([Vector2(x0, z1), Vector2(x1, z1)]), coat, made, width)
	_line(PackedVector2Array([Vector2(x0, z0 - width / 2.0), Vector2(x0, z1 + width / 2.0)]), coat, made, width)
	_line(PackedVector2Array([Vector2(x1, z0 - width / 2.0), Vector2(x1, z1 + width / 2.0)]), coat, made, width)

## The dark grey-green epoxy floor of the whole ground storey, scuffed pale (the side entrance's
## ramp is gym.gd's).
func _floor() -> void:
	var epoxy: Material = w.worn("epoxy", Color("fbf6ea"))
	kit.block(VESTIBULE_END, S_IN, FLOOR - 0.3, FLOOR, E_IN, W_IN, epoxy)
	kit.block(N_IN, VESTIBULE_END, FLOOR - 0.3, FLOOR, -17.6, W_IN, epoxy)
	kit.block(N_IN, VESTIBULE_END, FLOOR - 0.3, FLOOR, E_IN, -23.4, epoxy)

## A frame lying on the floor, read by someone facing the stage: x to the west, y towards the stage.
func _flat_frame(lx: float, y: float, lz: float) -> Transform3D:
	return Transform3D(Basis(Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0)), Vector3(lx, y, lz))

## The main court, as in the photos: pale blue-grey inside the lines, terracotta round it and inside the
## three-point lines, yellow bands down both sides of each key, white lines, the volleyball court's in
## maroon, the cross courts' arcs in black, the seal on its yellow circle, and HOLY ANGEL UNIVERSITY
## along the baseline at the stage's end. Flat shapes of paint, so every line is crisp at any zoom.
func _court() -> void:
	kit.grouped("Court", func() -> void:
		var red: Material = w.worn("cladding", Color("ab5a48"))
		var pale: Material = w.worn("cladding", Color("9db0af"))
		var yellow: Material = w.material("cladding", Color("d9b848"))
		var white: Material = _plain("eeeee8")
		var maroon: Material = _plain("7a2b38")
		var black: Material = _plain("34363a")
		var middle := (COURT_N + COURT_S) / 2.0
		var half := (COURT_S - COURT_N) / 2.0
		var lz := SIDE_DOOR
		_patch(79.0, RED_END, lz - 8.5, lz + 8.5, 1, red)
		_patch(COURT_N, COURT_S, lz - COURT_HALF, lz + COURT_HALF, 2, pale)
		var corner := COURT_HALF - 0.9
		var basket := half - 1.575
		var key := half - 5.8
		var reach := sqrt(6.75 * 6.75 - corner * corner)
		for side: float in [-1.0, 1.0]:
			# From the middle of the court out to this end: `at` turns court metres into the hall's.
			var at := func(x: float, z: float) -> Vector2: return Vector2(middle + side * x, lz + z)
			var arc := PackedVector2Array()
			var from := atan2(corner, -reach)
			for k in 33:
				var a := lerpf(from, TAU - from, k / 32.0)
				arc.append(at.call(basket + cos(a) * 6.75, sin(a) * 6.75))
			var zone := PackedVector2Array([at.call(half, corner)])
			zone.append_array(arc)
			zone.append(at.call(half, -corner))
			_paint(zone, 3, red)
			_line(zone, 6, white)
			var throw := PackedVector2Array()
			for k in 21:
				var a := PI / 2.0 + PI * k / 20.0
				throw.append(at.call(key + cos(a) * 1.8, sin(a) * 1.8))
			_paint(throw, 4, pale)
			_line(throw, 6, white)
			for band in [[-2.45, -1.93], [1.93, 2.45]]:
				var a: Vector2 = at.call(key, band[0])
				var b: Vector2 = at.call(half, band[1])
				_patch(minf(a.x, b.x), maxf(a.x, b.x), a.y, b.y, 4, yellow)
			_line(PackedVector2Array([at.call(half, -2.45), at.call(key, -2.45), at.call(key, 2.45), at.call(half, 2.45)]), 6, white)
			# The no-charge arc under the basket, and the free-throw circle's dashes in the key.
			var charge := PackedVector2Array()
			for k in 15:
				var a := PI / 2.0 + PI * k / 14.0
				charge.append(at.call(basket + cos(a) * 1.25, sin(a) * 1.25))
			_line(charge, 6, white)
			for k in 5:
				var dash := PackedVector2Array()
				for i in 4:
					var a := -PI / 2.0 + PI * (k + 0.2 + i * 0.2) / 5.0
					dash.append(at.call(key + cos(a) * 1.8, sin(a) * 1.8))
				_line(dash, 6, white)
			for mark: float in [1.1, 2.2, 3.1]: # the rebounders' marks
				for z: float in [-2.45, 2.45]:
					_line(PackedVector2Array([at.call(half - 1.0 - mark, z), at.call(half - 1.0 - mark, z + signf(z) * 0.18)]), 6, white)
			_line(PackedVector2Array([at.call(3.0, -4.5), at.call(3.0, 4.5)]), 5, maroon, 0.06)
			# A cross court's arc and key on this side of the hall, before each pair of wall hoops.
			for hoop: float in WALL_HOOPS:
				var reach_in := PackedVector2Array()
				for k in 25:
					var a := PI * k / 24.0
					reach_in.append(Vector2(hoop + cos(a) * 4.7, lz + side * (COURT_HALF - sin(a) * 5.4)))
				_line(reach_in, 5, black, 0.055)
				var z := lz + side * COURT_HALF
				_line(PackedVector2Array([Vector2(hoop - 1.8, z), Vector2(hoop - 1.8, z - side * 4.2), Vector2(hoop + 1.8, z - side * 4.2), Vector2(hoop + 1.8, z)]), 5, black, 0.055)
		_oblong(middle - 9.0, middle + 9.0, lz - 4.5, lz + 4.5, 5, maroon, 0.06)
		_oblong(COURT_N, COURT_S, lz - COURT_HALF, lz + COURT_HALF, 6, white, 0.09)
		_line(PackedVector2Array([Vector2(middle, lz - COURT_HALF), Vector2(middle, lz + COURT_HALF)]), 6, white)
		kit.ground_ring(Vector2(middle, lz), 0.0, 1.8, FLOOR + 0.021, yellow)
		kit.ground_ring(Vector2(middle, lz), 1.76, 1.86, FLOOR + 0.024, white)
		var laid = Kit.new(w)
		laid.frame = _flat_frame(middle - 0.1, FLOOR + 0.027, lz)
		laid.seal(Vector3.ZERO, 2.9, Color("7a2532"))
		# The lettering on the strip past the baseline, read by someone facing the stage: HOLY ANGEL on
		# the east side of the hoop, UNIVERSITY on the west.
		laid.frame = _flat_frame(COURT_S + 0.26, FLOOR + 0.006, lz)
		laid.letters("HOLY ANGEL", -5.0, 0.0, 0.88, 0.004, _plain("4a2f33"), 1.25)
		laid.letters("UNIVERSITY", 5.0, 0.0, 0.88, 0.004, _plain("4a2f33"), 1.25))

## The other court: the white practice floor laid across the hall between the main court and the stage,
## scratched down to its boards, with yellow badminton lines along its length and the net's posts.
func _practice_floor() -> void:
	kit.grouped("OtherCourt", func() -> void:
		_patch(PRACTICE, OTHER_END, -28.2, -12.8, 1, w.worn("chipped"))
		var yellow: Material = _plain("d3b13c")
		var middle := (PRACTICE + OTHER_END) / 2.0
		var lz := SIDE_DOOR
		_oblong(middle - 3.05, middle + 3.05, lz - 6.7, lz + 6.7, 2, yellow, 0.06)
		for x: float in [-2.59, 2.59]:
			_line(PackedVector2Array([Vector2(middle + x, lz - 6.7), Vector2(middle + x, lz + 6.7)]), 2, yellow, 0.06)
		for z: float in [-5.94, -1.98, 1.98, 5.94]:
			_line(PackedVector2Array([Vector2(middle - 3.05, lz + z), Vector2(middle + 3.05, lz + z)]), 2, yellow, 0.06)
		for side: float in [-1.0, 1.0]:
			_line(PackedVector2Array([Vector2(middle, lz + side * 1.98), Vector2(middle, lz + side * 6.7)]), 2, yellow, 0.06)
			var foot := Vector3(PRACTICE - 0.35, FLOOR, lz + side * 1.1)
			kit.block(foot.x - 0.2, foot.x + 0.2, FLOOR, FLOOR + 0.12, foot.z - 0.16, foot.z + 0.16, _plain("8b8d8a"))
			kit.bar(foot, foot + Vector3(0, 1.5, 0), 0.03, _plain("33373b")))

# --- Downstairs, west and east -------------------------------------------------------------

## A stair beside an exit, as at the left entrance: the full-height grille on the corridor's side with its
## accordion gate folded back at the stair's foot (a local z), and the stair's far wall from wall_z0 to wall_z1.
func _stair_well(group: String, stair_group: String, stair: Array, grille_x: float, wall_x: float, foot: float, wall_z0: float, wall_z1: float) -> void:
	var z0: float = stair[2]
	var z1: float = stair[3]
	var pale := _plain("a9adab")
	_under(stair_group, func() -> void:
		kit.grille(Vector3(grille_x, FLOOR, z0), Vector3(grille_x, FLOOR, z1), 4.15, pale, 0.17)
		var back := signf((z0 + z1) / 2.0 - foot)
		kit.scissor_gate(Vector3(grille_x - 0.1, FLOOR, foot), Vector3(grille_x - 0.1, FLOOR, foot + back * 0.75), 2.5, pale, 6))
	_wall(group, wall_x, wall_x + 0.2, wall_z0, wall_z1, DECK - 0.1, _cream())

func _west_ground() -> void:
	var wall := _cream()
	# Equipment room, on the left as you come in at the left entrance: its wall on the entry corridor with a
	# door and a big grille window, a grille counter on the lobby, and the blue racks of balls and boxes.
	_wall("WestWalls", 77.5, 77.7, -5.4, W_IN, DECK - 0.1, wall)
	_wall("WestWalls", 77.5, 77.7, -7.7, -6.6, DECK - 0.1, wall)
	_cube("WestWalls", 77.5, 77.7, 3.3, DECK - 0.1, -6.6, -5.4, wall)
	_wall("WestWalls", N_IN, 77.7, -7.7, -7.5, DECK - 0.1, wall)
	# The deck over the lobby, as in its photo: an edge beam where there is no parapet, deep beams between
	# the column lines, and strip lights.
	_cube("WestStands", MEZZ, 95.0, DECK - 0.6, DECK - 0.1, WEST, WEST + 0.4, wall)
	for lx: float in [83.3, 89.1, 95.0]:
		_cube("WestStands", lx - 0.2, lx + 0.2, DECK - 0.75, DECK - 0.3, WEST, W_IN, wall)
	_stair_well("WestWalls", "WestStairs", STAIRS[0], 82.1, 83.8, -1.6, -9.44, W_IN)
	# Rooms along the front: closed doors on the corridor; a PE office and a locker room, seen from above
	# once the camera cuts their walls away.
	_wall("WestWalls", 94.8, 95.0, -5.7, W_IN, DECK - 0.1, wall)
	_wall("WestWalls", 95.0, 118.8, -5.7, -5.5, DECK - 0.1, wall)
	for lx: float in [105.9, 118.6]:
		_wall("WestWalls", lx, lx + 0.2, -5.5, W_IN, DECK - 0.1, wall)
	_stair_well("WestWalls", "WestStairs", STAIRS[1], 121.7, 123.4, -1.6, -9.44, W_IN)
	_parapet("WestWalls", [[95.0, 101.0], [102.4, 125.4], [126.8, 129.0]], -10.6, WEST, [[95.0, 101.0], [102.4, 118.6]])
	# The backstage room's wall, with its door.
	_wall("WestWalls", 129.0, 129.4, -7.4, W_IN, DECK - 0.1, wall)
	_wall("WestWalls", 129.0, 129.4, -10.6, -9.0, DECK - 0.1, wall)
	_cube("WestWalls", 129.0, 129.4, 3.3, DECK - 0.1, -9.0, -7.4, wall)
	_under("WestWalls", func() -> void:
		for lx: float in [100.0, 112.0]:
			_door(Vector3(lx, FLOOR, -5.7), PI))
	_under("Interior", func() -> void:
		var grey := _plain("b9bcb9")
		kit.grille(Vector3(77.75, 1.5, -4.7), Vector3(77.75, 1.5, -1.1), 1.8, grey)
		kit.grille(Vector3(72.1, 1.5, -7.75), Vector3(76.9, 1.5, -7.75), 1.4, grey)
		for z: float in [-6.58, -5.42]:
			kit.block(77.46, 77.74, FLOOR, 3.3, z - 0.035, z + 0.035, grey)
		# The notice board in a blue frame beside the window.
		kit.block(77.74, 77.78, 1.4, 2.6, -4.95, -4.2, _plain("5b8fb4"))
		kit.block(77.75, 77.8, 1.5, 2.5, -4.88, -4.27, _plain("e6e3d9"))
		for note in [[1.65, -4.72], [2.05, -4.45], [2.2, -4.76], [1.62, -4.42]]:
			kit.block(77.79, 77.81, note[0], note[0] + 0.24, note[1] - 0.08, note[1] + 0.1, _plain("c9d3d6"))
		_racks()
		_lockers(Vector3(81.98, FLOOR, -4.5), 3.0, -PI / 2.0)
		_drum(Vector3(81.6, FLOOR, -6.5), Color("8f9497"))
		_lobby()
		_desk(Vector3(100.5, FLOOR, -2.5))
		_lockers(Vector3(110.0, FLOOR, W_IN), 8.0, PI)
		_wood_bench(Vector3(112.5, FLOOR, -3.4), 7.0)
		# The right entrance's passage: a mat at the door, lockers against its stair's grille.
		kit.block(119.4, 121.0, FLOOR, FLOOR + 0.015, -1.6, W_IN, _plain("3b3d40"))
		_lockers(Vector3(121.58, FLOOR, -5.2), 2.4, -PI / 2.0)
		_backstage_west())

## The lobby: columns under the deck's edge, the grille fence with its two gates, the red lift, the folded
## table-tennis tables against the fence, the bins, the wooden cabinet and the low wooden platform.
func _lobby() -> void:
	for lx: float in [77.5, 83.3, 89.1, 95.0]:
		_column("WestStands", lx, -10.8)
	var pale := _plain("b4b8b5")
	for run in [[77.8, 80.0], [81.2, 83.0], [83.6, 88.8], [91.6, 94.7]]:
		kit.grille(Vector3(run[0], FLOOR, -10.8), Vector3(run[1], FLOOR, -10.8), 1.6, pale, 0.11)
	kit.scissor_gate(Vector3(89.45, FLOOR, -10.8), Vector3(90.1, FLOOR, -10.8), 1.6, pale, 5)
	# The scissor lift, folded down.
	var red := _plain("ad3f39")
	var dark := _plain("2c2d30")
	kit.block(84.15, 85.45, FLOOR + 0.12, FLOOR + 0.42, -10.45, -9.65, red)
	for x: float in [84.35, 85.25]:
		for z: float in [-10.4, -9.7]:
			kit.cylinder(0.12, 0.08, Vector3(x, FLOOR + 0.12, z), dark, 12, -1.0, Basis(Vector3.RIGHT, PI / 2.0))
	for k in 5:
		var y := FLOOR + 0.46 + k * 0.2
		for z: float in [-10.38, -9.72]:
			kit.bar(Vector3(84.25, y, z), Vector3(85.35, y + 0.18, z), 0.024, red)
			kit.bar(Vector3(85.35, y, z), Vector3(84.25, y + 0.18, z), 0.024, red)
	kit.block(84.15, 85.45, FLOOR + 1.48, FLOOR + 1.6, -10.45, -9.65, red)
	kit.pipe_rail(Vector3(84.18, FLOOR + 1.6, -10.42), Vector3(85.42, FLOOR + 1.6, -10.42), 0.95, 2, red, 0.62)
	kit.pipe_rail(Vector3(84.18, FLOOR + 1.6, -9.68), Vector3(85.42, FLOOR + 1.6, -9.68), 0.95, 2, red, 0.62)
	# The tables, folded up on their wheels.
	for k in 2:
		_table_tennis(Vector3(86.95 + k * 1.05, FLOOR, -10.42 + k * 0.06), 0.05 * k)
	var bins = Kit.new(w, 0.0, Vector3(92.6, FLOOR, -10.3))
	bins.bins(Vector3.ZERO)
	var wood := _plain("70513a")
	kit.block(93.8, 94.7, FLOOR, FLOOR + 1.1, -10.6, -9.4, wood)
	kit.block(93.76, 94.74, FLOOR + 1.1, FLOOR + 1.15, -10.64, -9.36, _plain("86664a"))
	for z: float in [-10.3, -9.7]:
		kit.block(93.78, 93.8, FLOOR + 0.12, FLOOR + 1.02, z - 0.27, z + 0.27, _plain("7c5b42"))
	# The platform: two steps of boards.
	for step in [[-3.4, -2.0, 0.25], [-2.0, -0.6, 0.5]]:
		kit.block(85.0, 90.5, FLOOR, FLOOR + step[2] - 0.03, step[0] + 0.02, step[1], _plain("4e392b"))
		var boards := 7
		for k in boards:
			var z: float = lerpf(step[0], step[1], (k + 0.5) / boards)
			kit.block(84.97, 90.53, FLOOR + step[2] - 0.03, FLOOR + step[2], z - 0.094, z + 0.094, _plain(["7b5b43", "72533d", "80604a"][k % 3]))
	for k in 3:
		kit.plastic_chair(Vector3(86.2 + k * 1.5, FLOOR + 0.5, -1.2), PI)

## A square column with a grey foot; above its stub it is cut away with the deck it carries (group).
func _column(group: String, lx: float, lz: float) -> void:
	_cube(group, lx - 0.25, lx + 0.25, STUB, DECK - 0.3, lz - 0.25, lz + 0.25, _cream())
	kit.block(lx - 0.25, lx + 0.25, FLOOR, STUB, lz - 0.25, lz + 0.25, _cream())
	kit.block(lx - 0.265, lx + 0.265, FLOOR, FLOOR + 0.5, lz - 0.265, lz + 0.265, _plain("8d9496"))

func _drum(at: Vector3, tone: Color) -> void:
	kit.cylinder(0.25, 0.85, at + Vector3(0, 0.425, 0), w.material("plain", tone), 14)
	for y: float in [0.3, 0.6, 0.84]:
		kit.cylinder(0.262, 0.03, at + Vector3(0, y, 0), w.material("plain", tone.darkened(0.15)), 14)

func _table_tennis(at: Vector3, turn: float) -> void:
	var here = Kit.new(w, turn, at)
	var steel := _plain("3a3f45")
	for side: float in [-1.0, 1.0]:
		here.piece(Vector3(0.98, 1.36, 0.035), Vector3(0, 0.86, side * 0.11), _plain("33588f"), 0.0, side * 0.09)
		here.piece(Vector3(0.03, 1.36, 0.04), Vector3(0, 0.86, side * 0.112), _plain("dfe3e4"), 0.0, side * 0.09)
		here.piece(Vector3(0.98, 0.03, 0.04), Vector3(0, 1.54, side * 0.05), _plain("dfe3e4"))
		here.bar(Vector3(side * 0.42, 0.06, -0.3), Vector3(side * 0.42, 0.06, 0.3), 0.022, steel)
		here.bar(Vector3(side * 0.42, 0.06, 0), Vector3(side * 0.42, 1.3, 0), 0.022, steel)
		for z: float in [-0.28, 0.28]:
			here.cylinder(0.05, 0.04, Vector3(side * 0.42, 0.05, z), _plain("1f2022"), 10, -1.0, Basis(Vector3.FORWARD, PI / 2.0))
	_text("JOOLA", at + Vector3(0, 1.0, 0.19), 0.3, Color("e9ecee"))

func _wood_bench(at: Vector3, length: float) -> void:
	for z: float in [-0.12, 0.04]:
		kit.block(at.x - length / 2.0, at.x + length / 2.0, at.y + 0.42, at.y + 0.46, at.z + z, at.z + z + 0.14, _plain("8a6b48"))
	var count := maxi(2, roundi(length / 1.6))
	for k in count:
		var x := at.x - length / 2.0 + 0.3 + k * (length - 0.6) / (count - 1)
		for z: float in [-0.1, 0.12]:
			kit.bar(Vector3(x, at.y, at.z + z), Vector3(x, at.y + 0.42, at.z + z), 0.022, _plain("5b6063"))

## The room behind the west side of the stage: a folding table, the costumes' rack, stacks of chairs.
func _backstage_west() -> void:
	kit.block(132.5, 135.0, FLOOR + 0.72, FLOOR + 0.76, -6.2, -4.4, _plain("d8d3c7"))
	for x: float in [132.65, 134.85]:
		kit.bar(Vector3(x, FLOOR, -6.0), Vector3(x, FLOOR + 0.72, -4.6), 0.018, _plain("6c6e70"))
		kit.bar(Vector3(x, FLOOR, -4.6), Vector3(x, FLOOR + 0.72, -6.0), 0.018, _plain("6c6e70"))
	kit.bar(Vector3(139.3, FLOOR + 1.62, -9.0), Vector3(139.3, FLOOR + 1.62, -1.0), 0.02, _plain("8a8f92"))
	for z: float in [-9.0, -5.0, -1.0]:
		kit.bar(Vector3(139.3, FLOOR, z), Vector3(139.3, FLOOR + 1.62, z), 0.02, _plain("8a8f92"))
	for k in 18:
		var tone := Color(["7a3340", "33496f", "b7974a", "d8d5cc", "4b6b56"][k % 5])
		var z := -8.7 + k * 0.42
		kit.piece(Vector3(0.62, 1.0 + 0.12 * (k % 3), 0.1), Vector3(139.3, FLOOR + 1.05, z), w.material("plain", tone))
		kit.bar(Vector3(139.05, FLOOR + 1.52, z), Vector3(139.55, FLOOR + 1.52, z), 0.01, _plain("b9bdbf"))
	kit.plastic_chair(Vector3(130.4, FLOOR, -2.0), PI / 2.0, 7)
	kit.plastic_chair(Vector3(130.4, FLOOR, -3.0), PI / 2.0, 5)
	kit.plastic_chair(Vector3(126.0, FLOOR, -1.2), PI, 6)

func _east_ground() -> void:
	var wall := _cream()
	_parapet("EastWalls", [[77.5, 79.0], [80.6, 88.0], [89.4, 101.0], [102.4, 125.4], [126.8, 129.0]], EAST, -30.4, [[89.4, 101.0], [102.4, 118.6]])
	# The closed north-east room (switchgear), its door on the back passage.
	_wall("EastWalls", N_IN, 77.5, -30.4, EAST, DECK - 0.1, wall)
	_wall("EastWalls", 77.5, 77.7, E_IN, -30.4, DECK - 0.1, wall)
	_stair_well("EastWalls", "EastStairs", STAIRS[2], 82.1, 83.8, -39.4, E_IN, -31.56)
	# The closed rooms along the back: a first-aid room and a store.
	_wall("EastWalls", 94.8, 95.0, E_IN, -35.2, DECK - 0.1, wall)
	_wall("EastWalls", 95.0, 118.8, -35.2, -35.0, DECK - 0.1, wall)
	for lx: float in [106.9, 118.6]:
		_wall("EastWalls", lx, lx + 0.2, E_IN, -35.2, DECK - 0.1, wall)
	_stair_well("EastWalls", "EastStairs", STAIRS[3], 121.7, 123.4, -39.4, E_IN, -31.56)
	# The wall to the east backstage room (its door at z -32..-33.6).
	_wall("EastWalls", 129.0, 129.4, -40.6, -33.6, DECK - 0.1, wall)
	_wall("EastWalls", 129.0, 129.4, -32.0, -30.4, DECK - 0.1, wall)
	_cube("EastWalls", 129.0, 129.4, 3.3, DECK - 0.1, -33.6, -32.0, wall)
	_under("EastWalls", func() -> void:
		for lx: float in [100.0, 112.0]:
			_door(Vector3(lx, FLOOR, -35.0), 0.0)
		_door(Vector3(77.7, FLOOR, -36.5), PI / 2.0))
	_under("EastStairs", func() -> void: _lockers(Vector3(81.98, FLOOR, -36.5), 3.0, -PI / 2.0))
	_under("Interior", func() -> void:
		for k in 4: # the switchgear
			kit.block(72.0 + k * 1.3, 73.1 + k * 1.3, FLOOR, FLOOR + 1.9, -40.6, -40.0, _plain("7d8288"))
			kit.block(72.1 + k * 1.3, 73.0 + k * 1.3, FLOOR + 0.2, FLOOR + 1.8, -40.0, -39.98, _plain("8b9095"))
			kit.block(72.8 + k * 1.3, 72.86 + k * 1.3, FLOOR + 0.9, FLOOR + 1.1, -39.98, -39.94, _plain("3a3d40"))
		for x in [[78.6, 80.8], [119.4, 121.0]]:
			kit.block(x[0], x[1], FLOOR, FLOOR + 0.015, E_IN, -39.4, _plain("3b3d40"))
		# The east lobby: a bench, stacked mats, bins.
		_wood_bench(Vector3(89.0, FLOOR, -39.6), 6.0)
		for k in 5:
			kit.piece(Vector3(3.0, 0.11, 2.3), Vector3(87.5 + 0.04 * (k % 2), FLOOR + 0.06 + k * 0.12, -36.4), _plain("3d5a8c" if k % 2 == 0 else "96453f"), 0.02 * (k % 3))
		# The first-aid room's cots and the store's blue drawers.
		for k in 2:
			kit.block(97.0 + k * 4.0, 99.0 + k * 4.0, FLOOR + 0.42, FLOOR + 0.58, -39.0, -38.1, _plain("dcdcd4"))
			kit.block(97.0 + k * 4.0, 97.45 + k * 4.0, FLOOR + 0.58, FLOOR + 0.68, -38.9, -38.2, _plain("eef0ee"))
			for x: float in [97.05, 98.95]:
				for z: float in [-38.95, -38.15]:
					kit.bar(Vector3(x + k * 4.0, FLOOR, z), Vector3(x + k * 4.0, FLOOR + 0.42, z), 0.018, _plain("9aa0a3"))
		for k in 3:
			for row in 4:
				kit.block(108.5 + k * 3.2, 111.2 + k * 3.2, FLOOR + row * 0.5 + 0.02, FLOOR + row * 0.5 + 0.48, -40.6, -40.0, _plain("48769f"))
				kit.block(109.6 + k * 3.2, 110.1 + k * 3.2, FLOOR + row * 0.5 + 0.3, FLOOR + row * 0.5 + 0.34, -40.0, -39.96, _plain("dadfe2"))
		# The east backstage room's cases and chairs.
		for k in 6:
			_case(Vector3(131.7 + (k % 3) * 1.5, FLOOR + (k / 3) * 0.85, -40.0), Vector3(1.3, 0.8, 1.0), k % 2 == 0)
		kit.plastic_chair(Vector3(139.0, FLOOR, -37.0), -PI / 2.0, 8)
		kit.plastic_chair(Vector3(139.0, FLOOR, -38.0), -PI / 2.0, 6))

## A road case on its wheels: a dark (or ply) box with steel edges.
func _case(at: Vector3, size: Vector3, dark: bool) -> void:
	var skin := _plain("2f3136" if dark else "6b573f")
	kit.block(at.x - size.x / 2.0, at.x + size.x / 2.0, at.y + 0.08, at.y + size.y, at.z - size.z / 2.0, at.z + size.z / 2.0, skin)
	var edge := _plain("9ba0a2")
	for y in [at.y + 0.1, at.y + size.y - 0.02]:
		for z: float in [-size.z / 2.0, size.z / 2.0]:
			kit.bar(Vector3(at.x - size.x / 2.0, y, at.z + z), Vector3(at.x + size.x / 2.0, y, at.z + z), 0.018, edge)
	for x: float in [-size.x / 2.0, size.x / 2.0]:
		for z: float in [-size.z / 2.0, size.z / 2.0]:
			kit.bar(Vector3(at.x + x, at.y + 0.08, at.z + z), Vector3(at.x + x, at.y + size.y, at.z + z), 0.018, edge)
			kit.cylinder(0.05, 0.06, Vector3(at.x + x * 0.85, at.y + 0.045, at.z + z * 0.8), _plain("1c1d1f"), 8, -1.0, Basis(Vector3.RIGHT, PI / 2.0))

## The mural's bands, as painted on the parapets and the walls beside the stage.
func _bands() -> Array:
	var beige: Material = w.material("cladding", Color("cfc3a8"))
	var red: Material = w.material("cladding", Color("a34048"))
	var yellow: Material = w.material("cladding", Color("d3b13e"))
	var grey: Material = w.material("cladding", Color("9b9f9e"))
	return [[1.7, beige], [1.05, red], [0.7, beige], [1.35, yellow], [1.0, grey], [1.5, w.material("cladding", Color("dccfae"))], [1.05, red], [0.55, beige],
		[1.5, yellow], [0.8, grey]]

## The panels beside the stage and by the north windows: a few broad bands, nearly level.
func _broad_bands() -> Array:
	var bands := []
	for band in [["c9b488", 0.35], ["a34048", 0.95], ["c2ad84", 1.35], ["9b9f9e", 0.5], ["c79f3c", 1.0], ["c9b488", 0.6], ["c79f3c", 1.15]]:
		bands.append([band[1] * 5.0, w.material("cladding", Color(band[0]))])
	return bands

## The parapet between the hall and the space under a stand: wall pieces (stub and upper part), lintels over
## the doorways and a cap; on its court side the mural along `painted`, its bands leaning up to the
## right, flaked white low down, in panels between the blue padded posts that carry the cross courts' hoops.
func _parapet(group: String, pieces: Array, z0: float, z1: float, painted: Array) -> void:
	var wall := _cream()
	var low := minf(z0, z1)
	var high := maxf(z0, z1)
	for run in pieces:
		_wall(group, run[0], run[1], low, high, DECK - 0.3, wall)
	for k in range(1, pieces.size()):
		_cube(group, pieces[k - 1][1], pieces[k][0], 3.4, DECK - 0.3, low, high, wall)
	_cube(group, pieces[0][0], pieces[-1][1], DECK - 0.3, DECK + 0.1, low - 0.05, high + 0.05, _plain("e6e3d8"))
	var west := group == "WestWalls"
	var face := WEST - 0.006 if west else EAST + 0.006
	var out := Vector3(0, 0, -1.0 if west else 1.0)
	var lean := -1.35 if west else 1.35 # up to the right, seen from the court
	var place := func(p: Vector2) -> Vector3: return Vector3(p.x, p.y, face)
	var facing := func(_u: float) -> Vector3: return out
	var origin := Vector2(95.0, FLOOR)
	for run in painted:
		for part in [["Interior", FLOOR, STUB], [group, STUB, DECK - 0.3]]:
			_under(part[0], func() -> void:
				kit.mural(Rect2(run[0], part[1], run[1] - run[0], part[2] - part[1]), place, facing, _bands(), lean, 1, origin))
	_under(group, func() -> void:
		_flakes(painted, face + out.z * 0.004, 77 if west else 78)
		for hoop: float in WALL_HOOPS:
			_wall_hoop(hoop, -1.0 if west else 1.0))

## White patches where the mural has flaked off, in ragged clusters low on the wall.
func _flakes(painted: Array, face: float, seed_value: int) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = seed_value
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for run in painted:
		var lx: float = run[0] + random.randf_range(0.8, 2.0)
		while lx < run[1] - 1.2:
			for k in random.randi_range(5, 11):
				var at := Vector2(lx + random.randfn(0.0, 0.42), random.randfn(1.85, 0.17))
				var size := Vector2(random.randf_range(0.05, 0.24), random.randf_range(0.04, 0.12))
				if at.x - size.x < run[0] or at.x + size.x > run[1] or at.y - size.y < STUB:
					continue
				var rim := []
				for i in 7:
					var a := TAU * i / 7.0
					var r := random.randf_range(0.65, 1.1)
					rim.append(Vector3(at.x + cos(a) * size.x * r, at.y + sin(a) * size.y * r, face))
				for i in range(1, 6):
					kit.facet(tool, [rim[0], rim[i], rim[i + 1], rim[i + 1]], Vector3(0, 0, signf(face - SIDE_DOOR) * -1.0))
			lx += random.randf_range(2.4, 5.2)
	kit.mesh(w.commit(tool), Vector3.ZERO, _plain("dcdcd6"))

## A cross court's hoop on the parapet: a post in a blue pad up the wall, the arm, a clear board with its
## white lines, the red rim and its net. `out` is +1 facing +z.
func _wall_hoop(lx: float, out: float) -> void:
	var here = Kit.new(w, 0.0 if out > 0.0 else PI, Vector3(lx, FLOOR, WEST if out < 0.0 else EAST))
	here.block(-0.16, 0.16, 0.0, 2.0, 0.0, 0.3, _plain("2c3a6b"))
	here.block(-0.17, 0.17, 0.96, 1.0, 0.0, 0.305, _plain("232f57"))
	here.block(-0.07, 0.07, 2.0, 3.5, 0.06, 0.2, _plain("d6d9d8"))
	here.bar(Vector3(0, 3.3, 0.2), Vector3(0, 3.3, 0.78), 0.05, _plain("d6d9d8"))
	here.bar(Vector3(0, 2.7, 0.2), Vector3(0, 3.2, 0.78), 0.035, _plain("d6d9d8"))
	_backboard(here, Vector3(0, 2.9, 0.8))

## A backboard, its rim and net; `at` its foot's middle, facing out of the kit's wall.
func _backboard(here, at: Vector3) -> void:
	var white := _plain("eef0ee")
	here.block(at.x - 0.9, at.x + 0.9, at.y, at.y + 1.05, at.z, at.z + 0.03, w.material("plain", Color("aebcc2")))
	for y: float in [0.02, 1.03]:
		here.block(at.x - 0.92, at.x + 0.92, at.y + y - 0.03, at.y + y + 0.03, at.z - 0.01, at.z + 0.045, white)
	for x: float in [-0.9, 0.9]:
		here.block(at.x + x - 0.03, at.x + x + 0.03, at.y, at.y + 1.05, at.z - 0.01, at.z + 0.045, white)
	for x: float in [-0.3, 0.3]:
		here.block(at.x + x - 0.025, at.x + x + 0.025, at.y + 0.16, at.y + 0.61, at.z + 0.03, at.z + 0.04, white)
	for y: float in [0.16, 0.61]:
		here.block(at.x - 0.325, at.x + 0.325, at.y + y - 0.025, at.y + y + 0.025, at.z + 0.03, at.z + 0.04, white)
	var rim := TorusMesh.new()
	rim.inner_radius = 0.215
	rim.outer_radius = 0.255
	rim.rings = 16
	rim.ring_segments = 5
	var hoop := at + Vector3(0, 0.15, 0.32)
	here.mesh(rim, hoop, _plain("c2452f"))
	here.block(at.x - 0.05, at.x + 0.05, at.y + 0.11, at.y + 0.17, at.z + 0.03, at.z + 0.1, _plain("c2452f"))
	var net := _plain("e4e6e4")
	for k in 8:
		var a := TAU * k / 8.0
		var b := a + TAU / 16.0
		here.bar(hoop + Vector3(cos(a) * 0.23, 0, sin(a) * 0.23), hoop + Vector3(cos(b) * 0.14, -0.4, sin(b) * 0.14), 0.007, net)
		here.bar(hoop + Vector3(cos(a) * 0.23, 0, sin(a) * 0.23), hoop + Vector3(cos(b - TAU / 8.0) * 0.14, -0.4, sin(b - TAU / 8.0) * 0.14), 0.007, net)

## A closed grey door in its frame, a room's plate over it, facing `turn` (0 to +z).
func _door(at: Vector3, turn: float) -> void:
	var here = Kit.new(w, turn, at)
	here.block(-0.6, 0.6, 0.0, 2.32, 0.0, 0.05, _plain("e9e7de"))
	here.block(-0.5, 0.5, 0.0, 2.22, 0.045, 0.07, _plain("9ba3a8"))
	for y in [[0.25, 0.95], [1.15, 2.0]]:
		here.block(-0.37, 0.37, y[0], y[1], 0.069, 0.078, _plain("8f979c"))
	here.block(0.36, 0.44, 1.0, 1.05, 0.07, 0.13, _plain("45474a"))
	here.block(-0.32, 0.32, 2.42, 2.62, 0.0, 0.03, _plain("3f5a7d"))

## A bank of grey-green steel lockers backed on a wall at `at` (its foot's middle), facing `turn`: doors three
## high with their vents and handles.
func _lockers(at: Vector3, length: float, turn: float) -> void:
	var here = Kit.new(w, turn, at)
	here.block(-length / 2.0, length / 2.0, 0.0, 1.85, 0.0, 0.5, _plain("868c87"))
	var columns := roundi(length / 0.4)
	var wide := length / columns
	for k in columns:
		var x := -length / 2.0 + (k + 0.5) * wide
		for row in 3:
			var y := 0.06 + row * 0.6
			here.block(x - wide / 2.0 + 0.012, x + wide / 2.0 - 0.012, y, y + 0.57, 0.5, 0.518, _plain("a2a8a1" if (k * 3 + row * 5) % 7 else "979d97"))
			for slot in 3:
				here.block(x - 0.09, x + 0.09, y + 0.42 + slot * 0.04, y + 0.432 + slot * 0.04, 0.518, 0.522, _plain("5e645f"))
			here.block(x + wide * 0.28, x + wide * 0.36, y + 0.24, y + 0.31, 0.518, 0.54, _plain("4e5350"))

## The equipment room's blue racks: three shelves of balls and boxes.
func _racks() -> void:
	var blue := _plain("4a7fa8")
	var ball := SphereMesh.new()
	ball.radius = 0.12
	ball.height = 0.24
	ball.radial_segments = 10
	ball.rings = 6
	var colours := ["b8693f", "e6e4da", "cfae48", "3f5b8c", "b8693f", "4f7f57"]
	for rack in [[Vector3(74.45, 0, -0.85), 5.4, true], [Vector3(71.8, 0, -4.35), 6.1, false]]:
		var here = Kit.new(w, 0.0 if rack[2] else PI / 2.0, rack[0] + Vector3(0, FLOOR, 0))
		var length: float = rack[1]
		for shelf: float in [0.25, 0.95, 1.65, 2.35]:
			here.block(-length / 2.0, length / 2.0, shelf - 0.02, shelf + 0.02, -0.4, 0.4, blue)
		for k in 5:
			for z: float in [-0.38, 0.38]:
				here.bar(Vector3(-length / 2.0 + k * length / 4.0, 0, z), Vector3(-length / 2.0 + k * length / 4.0, 2.4, z), 0.024, blue)
		var count := 0
		for shelf: float in [0.25, 0.95, 1.65]:
			for k in 10:
				var x := -length / 2.0 + 0.35 + k * (length - 0.7) / 9.0
				if (k + int(shelf * 10.0)) % 4 == 3:
					here.block(x - 0.22, x + 0.22, shelf + 0.02, shelf + 0.34, -0.24, 0.24, _plain("a98f6c"))
				else:
					for z: float in [-0.16, 0.14]:
						here.mesh(ball, Vector3(x, shelf + 0.14, z), _plain(colours[(count + k) % colours.size()]))
				count += 1

## A PE office desk with a chair, papers and a filing cabinet.
func _desk(at: Vector3) -> void:
	var here = Kit.new(w, 0.0, at)
	here.block(-0.85, 0.85, 0.72, 0.77, -0.42, 0.42, _plain("8f6f4c"))
	for x: float in [-0.78, 0.78]:
		here.block(x - 0.03, x + 0.03, 0.0, 0.72, -0.38, 0.38, _plain("6e5338"))
	here.block(-0.4, -0.1, 0.77, 0.79, -0.1, 0.2, _plain("e6e4db"))
	here.block(0.2, 0.62, 0.8, 1.1, -0.2, -0.16, _plain("2c2f33"))
	here.block(0.36, 0.46, 0.77, 0.82, -0.24, -0.1, _plain("2c2f33"))
	kit.plastic_chair(at + Vector3(0, 0, -0.85), 0.0)
	for row in 4:
		here.block(1.75, 2.25, row * 0.33 + 0.02, row * 0.33 + 0.32, 0.8, 1.4, _plain("8f969c"))
		here.block(1.92, 2.08, row * 0.33 + 0.2, row * 0.33 + 0.23, 0.77, 0.8, _plain("4a4e52"))

# --- The stands and the balcony --------------------------------------------------------------

## A slab over [x0, x1] x [z0, z1] at the deck, leaving the stair openings in holes: painted grey-green
## on top, white under.
func _slab(group: String, x0: float, x1: float, z0: float, z1: float, holes: Array) -> void:
	var runs := []
	var from := x0
	for hole in holes:
		runs.append([from, hole[0], z0, z1])
		runs.append([hole[0], hole[1], z0, hole[2]])
		runs.append([hole[0], hole[1], hole[3], z1])
		from = hole[1]
	runs.append([from, x1, z0, z1])
	for run in runs:
		if run[1] - run[0] > 0.01 and run[3] - run[2] > 0.01:
			_cube(group, run[0], run[1], DECK - 0.3, DECK - 0.02, run[2], run[3], w.material("stucco", Color("eceae1")))
			_cube(group, run[0], run[1], DECK - 0.02, DECK, run[2], run[3], w.worn("epoxy", Color("efebdf")))

## A stand: its deck slab (the ceiling of the rooms below) with its two stair openings, the bleacher rows on
## an open steel frame rising to the windows between the stairs, their yellow aisle steps, dark rails along
## the court and round the openings, and (east) the booth and the scoreboard. side is +1 for the west stand,
## -1 for the east one.
func _stands(group: String, side: float) -> void:
	var edge := WEST if side > 0.0 else EAST
	var wall := W_IN if side > 0.0 else E_IN
	var holes: Array = [HOLES[0], HOLES[1]] if side > 0.0 else [HOLES[2], HOLES[3]]
	_slab(group, N_IN, S_IN, minf(edge, wall), maxf(edge, wall), holes)
	var rows := 10 if side > 0.0 else 9
	var first := -9.4 if side > 0.0 else -32.0
	var seat := _plain("a3aca4")
	var foot := _plain("7d8781")
	var frame := _plain("596260")
	_under(group, func() -> void:
		# Each row: two seat planks at its front edge and three foot planks behind them, gaps between, nothing
		# in the risers, so the light of the windows behind comes through.
		for k in range(1, rows + 1):
			var h := DECK + 0.4 * k
			var a := first + side * (k - 1) * 0.9
			for plank in [[0.0, 0.17], [0.185, 0.355], [0.4, 0.56], [0.58, 0.74], [0.75, 0.9]]:
				var z0: float = a + side * plank[0]
				var z1: float = a + side * plank[1]
				if k == rows and absf(z1 - first) > absf(wall - first):
					break
				kit.block(ROWS_START, ROWS_END, h - 0.045, h, minf(z0, z1), maxf(z0, z1), seat if plank[0] < 0.3 else foot)
		# The frame: raking beams under the planks, posts down to the deck, braces.
		var bents := 14
		var run := (rows - 0.4) * 0.9
		var top := DECK + 0.4 * (rows - 0.4)
		for i in bents + 1:
			var lx := lerpf(ROWS_START + 0.1, ROWS_END - 0.1, float(i) / bents)
			kit.bar(Vector3(lx, DECK + 0.3, first), Vector3(lx, top, first + side * run), 0.05, frame)
			for k: int in [3, 6, 9]:
				if k < rows:
					var z := first + side * k * 0.9
					kit.bar(Vector3(lx, DECK, z), Vector3(lx, DECK + 0.4 * k + 0.1, z), 0.04, frame)
			for k in range(1, rows): # the brackets under each row
				var z := first + side * (k * 0.9 - 0.45)
				kit.bar(Vector3(lx, DECK + 0.4 * k - 0.06, z - side * 0.42), Vector3(lx, DECK + 0.4 * k - 0.06, z + side * 0.42), 0.022, frame)
			if i < bents and i % 3 == 1:
				var z := first + side * 5.4
				var next := lerpf(ROWS_START + 0.1, ROWS_END - 0.1, float(i + 1) / bents)
				kit.bar(Vector3(lx, DECK, z), Vector3(next, DECK + 2.4, z), 0.025, frame)
				kit.bar(Vector3(next, DECK, z), Vector3(lx, DECK + 2.4, z), 0.025, frame)
		# The aisles: a small step in front of every row, edged yellow.
		for mark: float in AISLES:
			for k in range(1, rows + 1):
				var a := first + side * (k - 1) * 0.9
				var h := DECK + 0.4 * k
				kit.block(mark - 0.5, mark + 0.5, h - 0.4 if k == 1 else h - 0.36, h - 0.2, minf(a, a - side * 0.3), maxf(a, a - side * 0.3), foot)
				kit.block(mark - 0.5, mark + 0.5, h - 0.205, h - 0.19, minf(a - side * 0.3, a - side * 0.2), maxf(a - side * 0.3, a - side * 0.2), _plain("d0ae42"))
				kit.block(mark - 0.5, mark + 0.5, h - 0.01, h + 0.008, minf(a, a + side * 0.09), maxf(a, a + side * 0.09), _plain("d0ae42"))
		# Rails: along the court, up the rows' ends, round each stair opening (open where the stair arrives).
		var steel := _steel()
		var rail_z := edge + side * 0.05
		kit.pipe_rail(Vector3(MEZZ, DECK, rail_z), Vector3(STAGE_X, DECK, rail_z), 1.04, 3, steel, 1.45, 0.026)
		for lx in [ROWS_START - 0.05, ROWS_END + 0.05]:
			kit.pipe_rail(Vector3(lx, DECK + 0.4, first), Vector3(lx, DECK + 0.4 * rows, first + side * (rows - 1) * 0.9), 0.95, 2, steel, 1.8, 0.024)
		for hole in holes:
			var deep: float = hole[3] if side > 0.0 else hole[2]
			for hx in [hole[0] - 0.05, hole[1] + 0.05]:
				kit.pipe_rail(Vector3(hx, DECK, hole[2]), Vector3(hx, DECK, hole[3]), 1.04, 2, steel, 1.6)
			kit.pipe_rail(Vector3(hole[0], DECK, deep), Vector3(hole[1], DECK, deep), 1.04, 2, steel, 1.6)
		if side < 0.0:
			_booth())

## The booth over the east stand: grey panels, a dark window along it, the black scoreboard hung above.
func _booth() -> void:
	var here = Kit.new(w, 0.0, Vector3(104.0, 0, -36.5))
	here.clad(-3.0, 3.0, 7.35, 10.4, -4.1, 0.0, w.material("cladding", Color("aeb3b4")), 1.5)
	here.block(-2.7, 2.7, 8.35, 9.6, 0.0, 0.03, w.room_glass(true))
	for k in 5:
		here.block(-2.72 + k * 1.36 - 0.03, -2.72 + k * 1.36 + 0.03, 8.3, 9.65, 0.02, 0.07, _plain("dfe1df"))
	for y: float in [8.3, 9.62]:
		here.block(-2.75, 2.75, y - 0.03, y + 0.03, 0.02, 0.09, _plain("dfe1df"))
	here.block(-3.2, 3.2, 10.4, 10.58, -4.2, 0.25, _plain("8f9596"))
	var black := _plain("1d1e21")
	here.block(-1.9, 1.9, 10.85, 12.5, 0.15, 0.45, black)
	for y: float in [10.85, 12.5]:
		here.block(-1.95, 1.95, y - 0.04, y + 0.04, 0.12, 0.48, _plain("55595c"))
	here.block(-0.02, 0.02, 11.45, 12.4, 0.45, 0.46, _plain("6b7073"))
	_text("HOME", Vector3(103.0, 12.2, -36.03), 0.3, Color("dcdcd6"))
	_text("GUEST", Vector3(105.0, 12.2, -36.03), 0.3, Color("dcdcd6"))
	_text("54", Vector3(103.0, 11.72, -36.03), 0.75, Color("e8873a"), Basis.IDENTITY, false)
	_text("48", Vector3(105.0, 11.72, -36.03), 0.75, Color("e8873a"), Basis.IDENTITY, false)
	_text("Q4  02:15", Vector3(104.0, 11.14, -36.03), 0.42, Color("d3523a"), Basis.IDENTITY, false)
	for x: float in [-1.4, 1.4]:
		here.bar(Vector3(x, 12.5, 0.3), Vector3(x, roof_under(-36.2), 0.3), 0.02, _plain("6f7472"))

## The balcony across the north end over the side entrance: its slab, front rail, columns and the chairs and
## stools left on it.
func _mezzanine() -> void:
	_slab("Mezzanine", N_IN, MEZZ, EAST, WEST, [])
	_cube("Mezzanine", MEZZ - 0.3, MEZZ, DECK - 0.6, DECK - 0.3, EAST, WEST, _cream())
	_under("Mezzanine", func() -> void:
		kit.pipe_rail(Vector3(MEZZ - 0.05, DECK, EAST), Vector3(MEZZ - 0.05, DECK, WEST), 1.04, 3, _steel(), 1.45, 0.026)
		for k in 7:
			kit.plastic_chair(Vector3(75.8, DECK, -13.0 - k * 1.1), PI / 2.0 + 0.1 * sin(k * 2.3))
		kit.cylinder(0.17, 0.55, Vector3(76.4, DECK + 0.28, -26.0), _plain("cfc19f"), 12, 0.13)
		kit.cylinder(0.17, 0.03, Vector3(76.4, DECK + 0.56, -26.0), _plain("dccfae"), 12))
	_under("Interior", func() -> void:
		for column in [-13.5, -27.5]:
			_column("Mezzanine", 77.2, column))

# --- Stairs, the stage ------------------------------------------------------------------------

## Every stair: dark treads with yellow edges, solid underneath, steel rails up both sides (the stage's wide
## concrete ones only on their open side).
func _stairs() -> void:
	for index in STAIRS.size():
		var stair: Array = STAIRS[index]
		var group := "WestStairs" if index < 2 else ("EastStairs" if index < 4 else "Interior")
		var up_stage := index == 4 or index == 5
		var tread: Material = w.material("concrete", Color("c9cac4")) if up_stage else w.material("epoxy", Color("b9c4c0"))
		var risers: int = stair[6]
		var going: float = stair[7]
		var along_x: bool = stair[4] == "x"
		var rising: int = stair[5]
		var nosing := _plain("cfae45")
		for k in risers:
			var top := FLOOR + 0.15 * (k + 1)
			var low: float = stair[0] if along_x else stair[2]
			var high: float = stair[1] if along_x else stair[3]
			var a := low + k * going if rising > 0 else high - (k + 1) * going
			var b := a + going
			var lip := a if rising > 0 else b
			if along_x:
				_cube(group, a, b, FLOOR - 0.05, top, stair[2], stair[3], tread)
				_cube(group, lip - 0.012, lip + 0.05, top - 0.03, top + 0.006, stair[2], stair[3], nosing)
			else:
				_cube(group, stair[0], stair[1], FLOOR - 0.05, top, a, b, tread)
				_cube(group, stair[0], stair[1], top - 0.03, top + 0.006, lip - (0.05 if rising < 0 else 0.012), lip + (0.012 if rising < 0 else 0.05), nosing)
		var rise := FLOOR + 0.15 * risers
		_under(group, func() -> void:
			for edge in 2:
				if up_stage and edge == (0 if index == 5 else 1):
					continue # against the wall
				var from: Vector3
				var to: Vector3
				if along_x:
					var z: float = stair[2] + 0.05 if edge == 0 else stair[3] - 0.05
					from = Vector3(stair[0], FLOOR + 0.1, z)
					to = Vector3(stair[1], rise, z)
				else:
					var x: float = stair[0] + 0.05 if edge == 0 else stair[1] - 0.05
					from = Vector3(x, FLOOR + 0.1, stair[2] if rising > 0 else stair[3])
					to = Vector3(x, rise, stair[3] if rising > 0 else stair[2])
				kit.pipe_rail(from, to, 0.95, 2, _steel(), 1.7, 0.024))

## The stage at the south end: the raised deck, white paint worn through to its boards, its front curving
## out towards the court, doors under it, the WELCOME ANGELITES banner round the curve, the drum kit,
## speakers, the line arrays hung over its front and the screen.
func _stage() -> void:
	_under("Interior", func() -> void:
		var edge := PackedVector2Array()
		for i in 61:
			var lz := lerpf(-30.4, -10.6, i / 60.0)
			edge.append(Vector2(stage_front(lz), lz))
		var deck := edge.duplicate()
		deck.append(Vector2(S_IN, -10.6))
		deck.append(Vector2(S_IN, -30.4))
		var triangles := PackedVector2Array()
		for i in Geometry2D.triangulate_polygon(deck):
			triangles.append(deck[i])
		kit.ground(triangles, STAGE_TOP, w.worn("chipped", Color("dcd8cd")))
		# The patch of brown boards where the paint is gone.
		for k in 8:
			kit.ground(PackedVector2Array([Vector2(131.6 + k * 0.42, -24.6 + 0.3 * (k % 3)), Vector2(132.0 + k * 0.42, -24.6 + 0.3 * (k % 3)), Vector2(132.0 + k * 0.42, -19.8 - 0.4 * (k % 2)),
				Vector2(131.6 + k * 0.42, -24.6 + 0.3 * (k % 3)), Vector2(132.0 + k * 0.42, -19.8 - 0.4 * (k % 2)), Vector2(131.6 + k * 0.42, -19.8 - 0.4 * (k % 2))]), STAGE_TOP + 0.004, _plain(["7f6149", "8a6b51", "76583f"][k % 3]))
		_round_front(edge, FLOOR - 0.05, STAGE_TOP - 0.12, 0.0, _cream())
		_round_front(edge, STAGE_TOP - 0.12, STAGE_TOP, 0.1, _plain("c9c5b9"))
		for i in edge.size() - 1: # the lip's top
			var a := edge[i]
			var b := edge[i + 1]
			kit.ground(PackedVector2Array([a, b, b - Vector2(0.1, 0), a, b - Vector2(0.1, 0), a - Vector2(0.1, 0)]), STAGE_TOP + 0.001, _plain("c9c5b9"))
		_banner()
		_stage_things())

## A strip of wall round the stage's front, from y0 to y1, standing `proud` of it.
func _round_front(edge: PackedVector2Array, y0: float, y1: float, proud: float, made: Material) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in edge.size() - 1:
		var a := edge[i] - Vector2(proud, 0)
		var b := edge[i + 1] - Vector2(proud, 0)
		var out := Vector3(-(b.y - a.y), 0, b.x - a.x).normalized()
		kit.facet(tool, [Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y)], out)
	kit.mesh(w.commit(tool), Vector3.ZERO, made)

## WELCOME ANGELITES in white slab letters on dark red, magenta at the ends, round the stage's front, and the
## doors under the stage either side of it.
func _banner() -> void:
	var place := func(p: Vector2) -> Vector3: return Vector3(stage_front(p.x) - 0.05, p.y, p.x)
	var out := func(u: float) -> Vector3: return Vector3(-1.0, 0, 2.0 * CURVE * (u - SIDE_DOOR) / (9.5 * 9.5)).normalized()
	var wine := _plain("5c2230")
	var dark := _plain("44202b")
	var pink := _plain("a55a8d")
	var foot := FLOOR + 0.08
	kit.mural(Rect2(-25.2, foot, 9.4, 0.98), place, out, [[1.6, wine], [0.5, dark], [0.9, _plain("702a37")], [0.35, dark]], 0.7, 20)
	for end in [[-26.4, 1.2], [-15.8, 1.2]]:
		kit.mural(Rect2(end[0], foot, end[1], 0.98), place, out, [[0.5, pink], [0.16, _plain("cfae5a")], [0.4, _plain("8a3f72")]], 0.7, 4)
	kit.grouped("WELCOME ANGELITES", func() -> void:
		var words := "WELCOME ANGELITES"
		var spacing := 0.6
		for i in words.length():
			if words[i] == " ":
				continue
			var lz := SIDE_DOOR - words.length() * spacing / 2.0 + (i + 0.5) * spacing
			var way: Vector3 = out.call(lz)
			var here = Kit.new(w, atan2(way.x, way.z), Vector3(stage_front(lz), foot, lz) + way * 0.055)
			here.letters(words[i], 0.0, 0.14, 0.7, 0.012, _plain("eeece4"), 1.6))
	for lz: float in [-13.9, -27.1]:
		var way: Vector3 = out.call(lz)
		var here = Kit.new(w, atan2(way.x, way.z), Vector3(stage_front(lz), FLOOR, lz))
		here.block(-0.5, 0.5, 0.0, 0.98, 0.0, 0.03, _plain("8f979b"))
		here.block(-0.44, 0.44, 0.04, 0.93, 0.03, 0.045, _plain("7c858a"))
		here.block(0.3, 0.37, 0.45, 0.5, 0.045, 0.09, _plain("3a3d40"))

## What stands on the stage and hangs over it.
func _stage_things() -> void:
	var shell := _plain("232428")
	var chrome := _plain("a8adb0")
	var floor_y := STAGE_TOP
	# The drum kit on a mat at the west front corner.
	kit.ground(PackedVector2Array([Vector2(131.6, -14.5), Vector2(133.7, -14.5), Vector2(133.7, -12.3), Vector2(131.6, -14.5), Vector2(133.7, -12.3), Vector2(131.6, -12.3)]), floor_y + 0.006, _plain("3b2d30"))
	kit.cylinder(0.3, 0.42, Vector3(132.4, floor_y + 0.31, -13.4), _plain("7b2c33"), 18, -1.0, Basis(Vector3.FORWARD, PI / 2.0))
	for x: float in [132.17, 132.63]:
		kit.cylinder(0.315, 0.03, Vector3(x, floor_y + 0.31, -13.4), chrome, 18, -1.0, Basis(Vector3.FORWARD, PI / 2.0))
	kit.cylinder(0.27, 0.012, Vector3(132.15, floor_y + 0.31, -13.4), _plain("e8e6dd"), 18, -1.0, Basis(Vector3.FORWARD, PI / 2.0))
	for drum in [[132.4, -13.15, 0.15, 0.78], [132.4, -13.65, 0.15, 0.78], [133.05, -14.05, 0.21, 0.42], [132.95, -12.75, 0.17, 0.55]]:
		kit.cylinder(drum[2], 0.2, Vector3(drum[0], floor_y + drum[3], drum[1]), _plain("7b2c33"), 14)
		kit.cylinder(drum[2] + 0.01, 0.02, Vector3(drum[0], floor_y + drum[3] + 0.1, drum[1]), _plain("e8e6dd"), 14)
	for cymbal in [[131.95, -14.1, 1.15], [132.0, -12.6, 1.2], [133.3, -12.5, 0.85]]:
		kit.cylinder(0.24, 0.012, Vector3(cymbal[0], floor_y + cymbal[2], cymbal[1]), _plain("bf9c4c"), 16, -1.0, Basis(Vector3.RIGHT, 0.14))
		kit.bar(Vector3(cymbal[0], floor_y, cymbal[1]), Vector3(cymbal[0], floor_y + cymbal[2], cymbal[1]), 0.012, chrome)
	kit.cylinder(0.16, 0.45, Vector3(133.4, floor_y + 0.23, -13.4), shell, 12)
	# A speaker on a tripod over its sub at each front corner.
	for lz: float in [-11.9, -29.1]:
		kit.block(131.7, 132.3, floor_y, floor_y + 0.62, lz - 0.32, lz + 0.32, shell)
		kit.block(131.685, 131.7, floor_y + 0.06, floor_y + 0.56, lz - 0.27, lz + 0.27, _plain("35373c"))
		kit.bar(Vector3(132.0, floor_y + 0.62, lz), Vector3(132.0, floor_y + 1.75, lz), 0.02, chrome)
		kit.block(131.78, 132.2, floor_y + 1.75, floor_y + 2.45, lz - 0.2, lz + 0.2, shell)
		kit.block(131.765, 131.78, floor_y + 1.8, floor_y + 2.4, lz - 0.16, lz + 0.16, _plain("35373c"))
	# The line arrays hung high over the stage's front, curving in as they come down.
	for lz: float in [-14.5, -26.5]:
		for k in 7:
			kit.piece(Vector3(0.62, 0.34, 1.0), Vector3(130.2 + k * k * 0.035, 11.0 - k * 0.36, lz), shell)
			kit.piece(Vector3(0.012, 0.27, 0.92), Vector3(129.89 + k * k * 0.035, 11.0 - k * 0.36, lz), _plain("3a3c41"))
		kit.block(129.9, 130.5, 11.2, 11.28, lz - 0.55, lz + 0.55, _plain("55595c"))
		for z: float in [-0.45, 0.45]:
			kit.bar(Vector3(130.2, 11.28, lz + z), Vector3(130.2, roof_under(lz) - 0.1, lz + z), 0.014, _plain("2a2b2e"))
	kit.plastic_chair(Vector3(137.6, floor_y, -27.4), -PI / 2.0, 7)
	kit.plastic_chair(Vector3(138.4, floor_y, -27.0), -PI / 2.0, 4)
	_case(Vector3(138.6, floor_y, -14.2), Vector3(1.2, 0.7, 1.0), true)
	# The screen on its stand, seen from the hall (hidden from backstage by hidden()).
	_under("StageBack", func() -> void:
		var here = Kit.new(w, -PI / 2.0, Vector3(136.6, STAGE_TOP, SIDE_DOOR))
		here.block(-1.55, 1.55, 0.95, 3.3, -0.07, 0.05, _plain("17181b"))
		here.block(-1.49, 1.49, 1.01, 3.24, 0.05, 0.056, _plain("262a31"))
		for x: float in [-1.0, 1.0]:
			here.bar(Vector3(x, 0.04, 0), Vector3(x, 1.0, 0), 0.03, _plain("4a4d51"))
			here.bar(Vector3(x, 0.04, -0.45), Vector3(x, 0.04, 0.45), 0.03, _plain("4a4d51"))
		here.bar(Vector3(-1.0, 0.45, 0), Vector3(1.0, 0.45, 0), 0.022, _plain("4a4d51")))

# --- The walls ---------------------------------------------------------------------------------

## Daylight behind a window seen from inside: bright by day, dark at night.
func _day_glass() -> Material:
	if _sky == null:
		_sky = w.material("plain", Color("3c4654")).duplicate() as StandardMaterial3D
		_sky.emission_enabled = true
		_sky.emission = Color("e3ebee")
		_sky.emission_energy_multiplier = 0.85
		w.glows.append([_sky, 0.85, 0.0])
	return _sky
var _sky: StandardMaterial3D

## The walls round the stage and the stands' ends: the flanking walls up to the roof (open at the backstage
## doors) with their brown rail, the big end walls above the stands curving round to the stage with their
## murals, the windows over the stage, the north end's windows and murals.
func _end_walls() -> void:
	var cream := _cream()
	var brown := _plain("6f5341")
	for flank in [["WestStands", -11.0, -10.6, -11.03], ["EastStands", -30.4, -30.0, -29.97]]:
		var group: String = flank[0]
		var top := roof_under(flank[1])
		_wall(group, STAGE_X, 136.2, flank[1], flank[2], top, cream, FLOOR)
		_wall(group, 137.8, S_IN, flank[1], flank[2], top, cream, FLOOR)
		_cube(group, 136.2, 137.8, STAGE_TOP + 2.4, top, flank[1], flank[2], cream)
		for run in [[131.2, 136.2], [137.8, S_IN]]:
			_cube(group, run[0], run[1], STAGE_TOP + 0.95, STAGE_TOP + 1.07, flank[3] - 0.03, flank[3] + 0.03, brown)
	for end in [["WestStands", -10.6, W_IN, -1.0], ["EastStands", E_IN, -30.4, 1.0]]:
		_under(end[0], func() -> void:
			var z0: float = end[1]
			var z1: float = end[2]
			var out := func(u: float) -> Vector3: return Vector3(-1.0, 0, (end_wall(u + 0.01) - end_wall(u - 0.01)) / 0.02).normalized()
			var tool := SurfaceTool.new()
			tool.begin(Mesh.PRIMITIVE_TRIANGLES)
			for i in 40:
				var a := lerpf(z0, z1, i / 40.0)
				var b := lerpf(z0, z1, (i + 1) / 40.0)
				kit.facet(tool, [Vector3(end_wall(a), DECK, a), Vector3(end_wall(b), DECK, b), Vector3(end_wall(b), roof_under(b), b), Vector3(end_wall(a), roof_under(a), a)], out.call((a + b) / 2.0))
			kit.mesh(w.commit(tool), Vector3.ZERO, cream)
			# Its bands rise towards the stage, so the two sides mirror each other.
			var from := -9.6 if end[0] == "WestStands" else -39.6
			kit.mural(Rect2(from, 6.1, 8.2, 5.3), func(p: Vector2) -> Vector3: return Vector3(end_wall(p.x) - 0.02, p.y, p.x), out, _broad_bands(), end[3] * 5.0, 32, Vector2(z0 if end[3] > 0.0 else z1, 6.1)))
	# The windows over the stage: the middle one tall under a gabled head, one either side.
	_under("Interior", func() -> void:
		var here = Kit.new(w, -PI / 2.0, Vector3(S_IN, 0, 0))
		_window(here, SIDE_DOOR, 4.0, 5.6, 9.5, 6, 2, true)
		_window(here, SIDE_DOOR + 3.7, 2.2, 5.6, 9.5, 3, 2, false)
		_window(here, SIDE_DOOR - 3.7, 2.2, 5.6, 9.5, 3, 2, false))
	# The north wall inside goes with the wall when it is cut away.
	_under("NorthWall", func() -> void:
		var here = Kit.new(w, PI / 2.0, Vector3(N_IN, 0, 0))
		_window(here, -SIDE_DOOR, 5.6, 7.4, 13.2, 6, 5, true)
		_window(here, 8.0, 3.4, 7.4, 11.0, 4, 4, false)
		_window(here, 33.0, 3.4, 7.4, 11.0, 4, 4, false)
		for run in [[10.8, 5.6, 1.35], [24.6, 5.6, -1.35]]:
			here.mural(Rect2(run[0], 6.4, run[1], 5.2), func(p: Vector2) -> Vector3: return Vector3(p.x, p.y, 0.012), func(_u: float) -> Vector3: return Vector3.BACK, _broad_bands(), run[2] * 3.7))

## A window on an end wall from inside: the daylight, white bars `cols` by `rows`, a frame and a sill; under a
## gabled head the panes run up into it.
func _window(here, x: float, width: float, y0: float, y1: float, cols: int, rows: int, gabled: bool) -> void:
	var white := _plain("eeece4")
	here.block(x - width / 2.0, x + width / 2.0, y0, y1, 0.0, 0.03, _day_glass())
	var peak := 0.9 if gabled else 0.0
	if gabled:
		here.prism(PackedVector2Array([Vector2(x - width / 2.0, y1), Vector2(x, y1 + peak), Vector2(x + width / 2.0, y1)]), 0.03, Vector3(0, 0, 0.015), _day_glass())
	for k in cols + 1:
		var at := x - width / 2.0 + k * width / cols
		var top := y1 + peak * (1.0 - absf(at - x) / (width / 2.0))
		here.block(at - 0.045, at + 0.045, y0, top, 0.02, 0.11, white)
	for r in rows + 1:
		var y := y0 + r * (y1 - y0) / rows
		here.block(x - width / 2.0, x + width / 2.0, y - 0.035, y + 0.035, 0.02, 0.09, white)
	if gabled:
		for side: float in [-1.0, 1.0]:
			here.bar(Vector3(x + side * width / 2.0, y1, 0.06), Vector3(x, y1 + peak, 0.06), 0.06, white)
	for side: float in [-1.0, 1.0]:
		here.block(x + side * (width / 2.0 + 0.1) - 0.11, x + side * (width / 2.0 + 0.1) + 0.11, y0 - 0.1, y1 + 0.05, 0.0, 0.14, white)
	here.block(x - width / 2.0 - 0.3, x + width / 2.0 + 0.3, y0 - 0.2, y0, 0.0, 0.2, white)

## The long walls inside, over the top rows of the stands: a grid of windows in every bay, behind both stands
## (they go with their wall when it is cut away). The daylight comes through the stands' open frames.
func _side_walls() -> void:
	for side in [["FrontWall", W_IN, PI], ["BackWall", E_IN, 0.0]]:
		_under(side[0], func() -> void:
			var way := -1.0 if side[2] > 0.0 else 1.0
			var here = Kit.new(w, side[2], Vector3(0, 0, side[1]))
			var white := _plain("dfded6")
			for i in 12:
				if i == 8 and way < 0.0:
					continue # the plain bay over the right door
				var x := (NORTH + (i + 0.5) * BAY) * way
				var half := BAY / 2.0 - 0.45
				here.block(x - half, x + half, 5.94, 10.3, 0.0, 0.03, _day_glass())
				for k in 9:
					var at := x - half + k * half / 4.0
					here.block(at - 0.035, at + 0.035, 5.94, 10.3, 0.02, 0.1, white)
				for r in 6:
					var y := 5.94 + r * 4.36 / 5.0
					here.block(x - half, x + half, y - 0.03, y + 0.03, 0.02, 0.08, white)
				if i < 11:
					here.block(x + BAY / 2.0 - 0.35, x + BAY / 2.0 + 0.35, DECK, 11.4, 0.0, 0.2, _cream()))

## The daylight seen through the open doorways from inside: sky over the ground outside.
func _daylight() -> void:
	var ground: StandardMaterial3D = w.glow(Color("b7b2a4"), 0.45, 0.0)
	for wall in [["FrontWall", 0.02], ["BackWall", -41.02]]:
		_under(wall[0], func() -> void:
			var z: float = wall[1]
			kit.grouped(ONLY_INSIDE, func() -> void:
				for door in [[79.7, 2.3, 3.75], [120.2, 1.7, 3.2]]:
					var x0: float = door[0] - door[1] / 2.0 - 0.1
					var x1: float = door[0] + door[1] / 2.0 + 0.1
					kit.block(x0, x1, FLOOR + 0.9, door[2] + 0.1, z - 0.01, z + 0.01, _day_glass())
					kit.block(x0, x1, 0.0, FLOOR + 0.9, z - 0.01, z + 0.01, ground)))
	_under("NorthWall", func() -> void:
		kit.grouped(ONLY_INSIDE, func() -> void:
			kit.block(NORTH - 0.03, NORTH - 0.01, 1.9, 4.75, SIDE_DOOR - 3.0, SIDE_DOOR + 3.0, _day_glass())
			kit.block(NORTH - 0.03, NORTH - 0.01, -0.2, 1.9, SIDE_DOOR - 3.0, SIDE_DOOR + 3.0, ground)))

# --- Things in the hall ---------------------------------------------------------------------

func _hall_things() -> void:
	# Portable hoops behind each baseline, facing the court.
	_hoop(COURT_N - 1.35, 1.0)
	_under("SouthHoop", func() -> void: _hoop(COURT_S + 1.3, -1.0))
	# The angel trophy in the main court's south-east corner: a red foot and drum, the white wings spread.
	var red := _plain("a83c39")
	var white := _plain("eceae2")
	var trophy = Kit.new(w, 0.0, Vector3(119.6, FLOOR, -29.3))
	trophy.cylinder(0.52, 0.1, Vector3(0, 0.05, 0), white, 20)
	trophy.cylinder(0.46, 0.24, Vector3(0, 0.22, 0), red, 20, 0.4)
	trophy.cylinder(0.34, 0.08, Vector3(0, 0.38, 0), white, 20)
	trophy.cylinder(0.17, 1.2, Vector3(0, 1.0, 0), red, 16, 0.24)
	trophy.cylinder(0.28, 0.1, Vector3(0, 1.63, 0), white, 16)
	trophy.cylinder(0.1, 0.45, Vector3(0, 1.88, 0), white, 12, 0.16)
	for side: float in [-1.0, 1.0]:
		for k in 5: # the feathers, longest at the top
			var reach := 0.75 - k * 0.09
			trophy.prism(PackedVector2Array([Vector2(side * 0.1, 1.72 - k * 0.12), Vector2(side * 0.14, 1.88 - k * 0.12), Vector2(side * reach, 2.42 - k * 0.2), Vector2(side * (reach + 0.05), 2.28 - k * 0.2)]), 0.045, Vector3(0, 0, -0.02 + k * 0.012), white)
	for k in 3:
		kit.plastic_chair(Vector3(117.4 + k * 0.6, FLOOR, -29.45), 0.0, 5 + k)
	for k in 5:
		kit.plastic_chair(Vector3(113.4 + k * 0.72, FLOOR, -29.5), 0.06 * sin(k * 3.1))
	# The water station by it, and the dark cases on wheels at the other end.
	kit.block(122.6, 123.1, FLOOR, FLOOR + 1.15, -29.95, -29.5, _plain("bcc9d0"))
	kit.block(122.6, 123.1, FLOOR + 0.5, FLOOR + 0.75, -29.5, -29.48, _plain("33434f"))
	kit.cylinder(0.16, 0.42, Vector3(122.85, FLOOR + 1.36, -29.72), _plain("7fa9c4"), 14)
	for k in 3:
		_case(Vector3(82.0 + k * 1.35, FLOOR, -29.5), Vector3(1.2, 0.95 if k != 1 else 0.7, 0.8), true)
	# Balls left on the floor, as in the photos.
	var ball := SphereMesh.new()
	ball.radius = 0.12
	ball.height = 0.24
	ball.radial_segments = 12
	ball.rings = 8
	kit.mesh(ball, Vector3(125.2, FLOOR + 0.12, -20.3), _plain("4c9158"))
	kit.mesh(ball, Vector3(106.4, FLOOR + 0.12, -28.6), _plain("b8693f"))
	kit.mesh(ball, Vector3(93.2, FLOOR + 0.12, -12.6), _plain("b8693f"))

## A portable hoop: the wedge of its blue padded foot behind the baseline, the white arms reaching over it to
## the board. dir is +1 at the north end (facing south); base is its foot's middle.
func _hoop(base: float, dir: float) -> void:
	var here = Kit.new(w, PI / 2.0 * dir, Vector3(base, FLOOR, SIDE_DOOR))
	var pad := _plain("2c3a6b")
	var white := _plain("e3e5e3")
	here.prism(PackedVector2Array([Vector2(-1.05, 0.08), Vector2(-1.05, 0.62), Vector2(0.45, 0.62), Vector2(1.05, 0.4), Vector2(1.05, 0.08)]), 1.3, Vector3.ZERO, pad, -PI / 2.0)
	here.block(-0.66, 0.66, 0.02, 0.1, -1.06, 1.06, _plain("26282c"))
	# its padded front
	here.block(-0.5, 0.5, 0.42, 1.75, 0.62, 0.95, pad)
	here.block(-0.51, 0.51, 1.05, 1.09, 0.61, 0.96, _plain("232f57"))
	for x: float in [-0.28, 0.28]:
		here.bar(Vector3(x, 0.6, -0.55), Vector3(x, 2.75, 0.55), 0.05, white)
		here.bar(Vector3(x, 0.6, 0.45), Vector3(x, 2.75, 0.55), 0.05, white)
		here.bar(Vector3(x, 2.75, 0.55), Vector3(x * 0.8, 3.45, 2.42), 0.05, white)
		here.bar(Vector3(x, 1.9, 0.12), Vector3(x * 0.8, 3.05, 2.42), 0.035, white)
	for spot in [Vector2(2.75, 0.55), Vector2(3.45, 2.42), Vector2(1.6, -0.04)]:
		here.bar(Vector3(-0.28, spot.x, spot.y), Vector3(0.28, spot.x, spot.y), 0.04, white)
	_backboard(here, Vector3(0, 2.9, 2.45))

# --- The roof structure -------------------------------------------------------------------

## The group of a piece of roof structure in bay i at local z: its bay's west or east half.
static func _bay(i: int, lz: float) -> String:
	return "Ceiling%d%s" % [i, "W" if lz > SIDE_DOOR else "E"]

## Steel trusses across every bay line, purlins between them, the acoustic baffles hanging upright in rows in
## red, yellow, beige and grey, the round high-bay lamps and two big fans. Each bay's west and east halves are
## their own groups.
func _ceiling() -> void:
	var steel := _plain("b9bebd")
	var lens: Material = w.glow(Color("fff6e4"), 1.7, 2.4)
	var hood := _plain("7d8386")
	var colours: Array[Material] = [_plain("a53a41"), _plain("cfae3f"), _plain("cdbd9c"), _plain("8f9493"), _plain("b9975f"), _plain("c9a23c"), _plain("d6c8a6")]
	var random := RandomNumberGenerator.new()
	random.seed = 1612
	var hung := {} # group -> [things to build there]
	for i in 12:
		var start := NORTH + i * BAY
		if i < 11:
			_truss(i, start + BAY, steel)
		var lz := W_IN - 1.0
		while lz > E_IN:
			_put(_bay(i, lz), Vector3(BAY, 0.12, 0.08), Vector3(start + BAY / 2.0, roof_under(lz) - 0.06, lz), steel)
			lz -= 2.4
		# The baffles: four heights in turn, so the rows behind show between those in front.
		var row := 0
		lz = -1.8
		while lz > -39.6:
			var drop: float = [0.55, 0.95, 0.7, 1.15][row % 4]
			for j in 3:
				if random.randf() > 0.1:
					var at := Vector3(start + 1.15 + j * 1.8 + (0.5 if row % 2 else 0.0), roof_under(lz) - drop, lz)
					_put(_bay(i, lz), Vector3(1.55, 0.58, 0.05), at, colours[random.randi_range(0, 6)])
			row += 1
			lz -= 1.15
		for lamp in [-6.5, -13.5, -20.4, -27.5, -34.5]:
			var at := Vector3(start + BAY / 2.0, roof_under(lamp) - 1.75, lamp)
			var group := _bay(i, lamp)
			if not hung.has(group):
				hung[group] = []
			hung[group].append(at)
		if i == 3 or i == 6:
			var y := roof_under(SIDE_DOOR) - 2.6
			var hub := Vector3(start + BAY / 2.0, y, SIDE_DOOR)
			for half: float in [-0.01, 0.01]: # (a blade belongs to the half it hangs in; the hub to both)
				var group := _bay(i, SIDE_DOOR + half)
				_put(group, Vector3(0.07, 2.6, 0.07), hub + Vector3(0, 1.3, 0), _plain("3b3e42"))
				_put(group, Vector3(0.5, 0.3, 0.5), hub, _plain("d3d4cf"))
			for k in 8:
				var a := k * PI / 4.0 + 0.2
				var blade := hub + Vector3(cos(a), 0, -sin(a)) * 1.95 - Vector3(0, 0.1, 0)
				_put(_bay(i, blade.z), Vector3(3.4, 0.035, 0.22), blade, _plain("c5c8c4"), a)
	for group in hung:
		_under(group, func() -> void:
			for at: Vector3 in hung[group]:
				kit.cylinder(0.3, 0.24, at, hood, 12, 0.14)
				kit.cylinder(0.27, 0.03, at - Vector3(0, 0.13, 0), lens, 12)
				kit.bar(at + Vector3(0, 0.12, 0), at + Vector3(0, 1.7, 0), 0.012, _plain("3b3e42")))

## A steel truss across the hall at lx (bay i's south line): top and bottom chords following the roof,
## zigzag web members between them.
func _truss(i: int, lx: float, steel: Material) -> void:
	var step := 40.2 / 24.0
	for k in 24:
		var a := W_IN - k * step
		var b := a - step
		var group := _bay(i, (a + b) / 2.0)
		for depth: float in [0.1, 1.4]:
			_member(group, lx, Vector2(a, roof_under(a) - depth), Vector2(b, roof_under(b) - depth), 0.13, steel)
		var up := k % 2 == 0
		_member(group, lx, Vector2(a, roof_under(a) - (1.4 if up else 0.1)), Vector2(b, roof_under(b) - (0.1 if up else 1.4)), 0.065, steel)
		_member(group, lx, Vector2(a, roof_under(a) - 0.1), Vector2(a, roof_under(a) - 1.4), 0.065, steel)

## A straight steel member in the plane x = lx, between two (z, y) points.
func _member(group: String, lx: float, from: Vector2, to: Vector2, thick: float, steel: Material) -> void:
	var d := to - from
	var length := d.length()
	var theta := atan2(-d.y, d.x)
	_put(group, Vector3(thick, thick, length), Vector3(lx, (from.y + to.y) / 2.0, (from.x + to.x) / 2.0), steel, 0.0, theta)

# --- Lights -------------------------------------------------------------------------------------

## The hall's lights, on at every hour once the student is inside (aps.gd shows the group then): high bays over
## the court and before the stands, lamps under the stands, in the rooms and backstage.
func _lights() -> void:
	for lx: float in [82.0, 97.0, 112.0, 126.0]:
		for lz: float in [-9.0, SIDE_DOOR, -32.0]:
			_light(Vector3(lx, 10.4, lz), 6.2, 18.0)
	_light(Vector3(135.0, 7.5, SIDE_DOOR), 3.4, 13.0)
	for spot in [Vector2(74.5, -4.0), Vector2(80.0, -4.5), Vector2(88.0, -6.0), Vector2(100.0, -8.2), Vector2(112.0, -8.2),
			Vector2(126.0, -6.0), Vector2(120.2, -3.0), Vector2(134.5, -5.5), Vector2(100.0, -3.0), Vector2(112.0, -3.0),
			Vector2(80.0, -36.0), Vector2(89.0, -35.5), Vector2(100.0, -32.7), Vector2(112.0, -32.7), Vector2(126.0, -35.0),
			Vector2(120.2, -38.0), Vector2(134.5, -35.5), Vector2(74.5, -15.0), Vector2(74.5, -26.0), Vector2(100.0, -38.0),
			Vector2(112.0, -38.0), Vector2(74.5, -35.5)]:
		_light(Vector3(spot.x, 4.1, spot.y), 1.8, 6.5)
	# Strip lights under the deck, as in the lobby photo.
	var tube: Material = w.glow(Color("f6f4ec"), 1.2, 1.6)
	for spot in [Vector2(80.0, -4.5), Vector2(86.2, -6.0), Vector2(92.0, -6.0), Vector2(100.0, -8.2), Vector2(112.0, -8.2),
			Vector2(126.0, -6.0)]:
		_put("WestStands", Vector3(1.2, 0.05, 0.16), Vector3(spot.x, DECK - 0.33, spot.y), tube)
	for spot in [Vector2(80.0, -36.0), Vector2(89.0, -35.5), Vector2(100.0, -32.7), Vector2(112.0, -32.7), Vector2(126.0, -35.0)]:
		_put("EastStands", Vector3(1.2, 0.05, 0.16), Vector3(spot.x, DECK - 0.33, spot.y), tube)

func _light(at: Vector3, energy: float, reach: float) -> void:
	var light := OmniLight3D.new()
	light.light_color = Color("fff3e0")
	light.light_energy = energy
	light.omni_range = reach
	light.omni_attenuation = 1.1
	light.shadow_enabled = false
	light.position = at
	(groups["InteriorLights"] as Node3D).add_child(light)
