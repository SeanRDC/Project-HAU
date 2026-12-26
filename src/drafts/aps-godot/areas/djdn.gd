extends RefCounted
## The Don Juan D. Nepomuceno Building, the Main Building (DJDN), on its plan plot, from the
## photos in assets/MAIN BUILDINGS DJDN/ (the front, the portico, the lobby; the courtyard as it
## was before the works, from INSIDE DJN BUILDING.jpg and CLOSER VIEW INSIDE DJN.jpg).
##
## The front faces west onto the drive from the angel fountain to the car gate: two storeys of
## cream wall over a plinth, a string course and a dentil cornice under a plain parapet, each
## wing with one single window at its outer end and four pairs, in white frames, on both floors;
## in the middle the pavilion, a little proud of the wings, with the portico in front of it (four
## white Ionic columns, HOLY ANGEL UNIVERSITY on the entablature, the seal in the pediment, five
## terrazzo steps up to the porch) and three pedimented doors into the lobby; the dark cross on the
## pavilion north of the portico; a balustrade round the pavilion's roof terrace; low roofs behind
## the parapets. The front is symmetric about the portico (the drone shot).
##
## Built straight in world coordinates (the plot is square to x). Sizes are from the photos
## (people, steps, doors and the window rhythm for scale), not surveyed. The north face above the
## Student Center's roof, the south and the east faces are not in the photos: the front's
## vocabulary without the portico.

const Kit := preload("res://campus_kit.gd")
const StudentCenter := preload("res://areas/student_center.gd")

## The front: the wings' face, the wall with the doors at the back of the porch, the face of the pavilion's two
## sides (they stand 2.5 m proud of the wings, the porch between them), the porch's edge at the steps; the
## portico's middle line.
const FRONT := -156.2
const PAVILION_FACE := -156.8
const PAVILION_FRONT := -158.72
const PORCH := -160.7
const CENTRE_Z := 107.7
## The plot's other edges (the Student Center's back wall is on NORTH).
const NORTH := 88.4
const SOUTH := 127.0
const EAST := -90.1
## The pavilion's width (z), the porch's between its sides, and the steps'.
const PAVILION := Vector2(102.2, 113.2)
const PORCH_Z := Vector2(103.4, 112.0)
const STEPS_Z := Vector2(103.0, 112.4)
const STEPS_FOOT := -162.5
const STEP_COUNT := 5
## The four columns (z) on one line (x), and the three doors between them.
const COLUMN_X := -159.0
const COLUMNS: Array[float] = [103.8, 106.4, 109.0, 111.6]
const DOORS: Array[float] = [105.1, 107.7, 110.3]
const DOOR_W := 1.5
const DOOR_H := 3.0
## Levels: the drive's walks, the porch, lobby, corridors and galleries (five steps up), the
## courtyard's tiles, the stage, the upper floor; the cornice's top and the parapet's.
const WALK_Y := -0.04
const FLOOR_Y := 0.9
const YARD_Y := 0.45
const STAGE_Y := 1.35
const UPPER_Y := 5.3
const CORNICE := 10.2
const PARAPET := 10.9
## The portico's beam: its underside and the top of its cornice (it runs on round the pavilion); the pediment's
## point; the top of the plain attic behind it.
const BEAM := 7.55
const BEAM_TOP := 9.1
const APEX := 10.95
const ATTIC := 11.7
## Inside the plan: the front block's courtyard side, the corridor along it, the north and south
## wings' rooms and galleries, the theatre's front.
const BACK := -146.0
const CORRIDOR := -149.0
const NORTH_ROOMS := 94.4
const NORTH_WING := 97.4
const SOUTH_WING := 118.0
const SOUTH_ROOMS := 121.0
const THEATRE_X := -103.0
## The Student Center's courtyard gate leads south through the north wing here (x).
const PASSAGE := Vector2(-107.1, -104.1)
const PASSAGE_TOP := 3.9
## The building's node (the checks find it).
const BUILT_NAME := "DjdnBuilding"
## The colours, from the photos in daylight: the warm cream-yellow walls, the white trim, the
## plinth a shade deeper, the steps' pink-grey terrazzo, the cross's dark blue.
const WALL := Color("eed9a9")
const TRIM := Color("f4f1e8")
const PLINTH := Color("dcc48e")
const TERRAZZO := Color("d6c9c4")
const CROSS := Color("2c3550")
const ROOF := Color("b9bcb8")

## The grounds in front (x): the drive, one way along the front from the angel fountain's apron to
## the car gate on the fence line; the parking bays along the wings (empty: no cars); the garden
## between them and the front. At the portico the bays give way to the forecourt up to the steps.
const DRIVE := Vector2(-172.1, -166.75)
const DRIVE_Y := -0.19
const PARKING := Vector2(-166.75, -161.75)
## No kerb between the drive and the bays or the forecourt: their edge slopes up from the one level to the
## other over this strip (x).
const RAMP := Vector2(-166.9, -166.3)
const GARDEN := Vector2(-161.75, FRONT)
## Along z: the north run of bays (from the Student Center's brick apron's hedge), the forecourt
## in front of the portico, the south run on to the fence.
const NORTH_BAYS := Vector2(88.9, 101.4)
const FORECOURT := Vector2(101.4, 114.0)
const BAY := 2.5
## The zebra from the brick apron's west end across the drive to the flag circle's steps (z),
## through a gap in the apron's hedge (StudentCenter.HEDGE_GAP).
const ZEBRA := Vector2(85.8, 88.2)
## The fence on the street (Holy Angel Avenue), from the side gate's west end to the building's
## south-west corner: the plan's Side Gate 1 strip's street edge, 25.6 degrees off x.
const FENCE_A := Vector2(-207.6, 102.3)
const FENCE_SLOPE := 16.3 / 34.1
## Facing the front from the drive the camera stands over the flag circle: everything west of
## this line (through the ground) is cut away.
const CUT_X := -172.7
## The swan-neck lamps: two in the garden, one at each corner of the forecourt; and the old lanterns on posts:
## two in the garden, one either side of the terrace.
const LAMPS: Array[Vector2] = [Vector2(-161.3, 90.6), Vector2(-166.05, 101.8), Vector2(-166.05, 113.6), Vector2(-161.3, 122.6)]
const LANTERNS: Array[Vector2] = [Vector2(-161.3, 97.6), Vector2(-161.0, 101.75), Vector2(-161.0, 113.65), Vector2(-161.3, 118.0)]
## The garden: its lawn's level, the low fence's line (x), and the urns on their pedestals.
const LAWN_Y := 0.06
const PICKETS := -160.72
const URNS: Array[Vector2] = [Vector2(-159.7, 93.2), Vector2(-159.7, 98.6), Vector2(-159.7, 116.8), Vector2(-159.7, 121.6)]

## The fence line's z at x (the street edge of the plan's Side Gate 1 strip, carried on east).
static func fence_z(x: float) -> float:
	return FENCE_A.y + (x - FENCE_A.x) * FENCE_SLOPE

## The drive, the bays, the forecourt and the zebra's end in the brick apron's hedge.
static func on_grounds(x: float, z: float) -> bool:
	if z > fence_z(x) - 0.45:
		return false
	if x >= DRIVE.x and x <= DRIVE.y:
		return z >= 70.0
	if x > DRIVE.y and x < -166.0:
		return z >= ZEBRA.x and z <= ZEBRA.y # the gap in the brick apron's hedge
	if x > DRIVE.y and z >= FORECOURT.x and z <= FORECOURT.y:
		return x <= STEPS_FOOT
	return x > DRIVE.y and x <= PARKING.y and z >= NORTH_BAYS.x

## The steps and the porch, up to the pavilion's doors.
static func on_steps(x: float, z: float) -> bool:
	if x > STEPS_FOOT and x <= PORCH and z >= STEPS_Z.x + 0.05 and z <= STEPS_Z.y - 0.05:
		return true
	var side := STEPS_Z if x < PAVILION_FRONT - 0.3 else PORCH_Z
	return x > PORCH and x < PAVILION_FACE and z >= side.x and z <= side.y

static func walkable(x: float, z: float) -> bool:
	return on_grounds(x, z) or on_steps(x, z) or inside(x, z)

static func blocked(x: float, z: float, level := NAN) -> bool:
	if not walkable(x, z):
		return false
	if inside(x, z):
		return _blocked_inside(x, z, level)
	for at in LAMPS:
		if absf(x - at.x) < 0.25 and absf(z - at.y) < 0.25:
			return true
	if x > PORCH:
		for column in COLUMNS:
			if Vector2(x, z).distance_to(Vector2(COLUMN_X, column)) < 0.55:
				return true
	return false

static func floor_height(x: float, z: float, level := NAN) -> float:
	if inside(x, z):
		return floor_at(x, z, level)
	if on_steps(x, z):
		if x > PORCH:
			return FLOOR_Y
		var step := clampi(floori((x - STEPS_FOOT) / ((PORCH - STEPS_FOOT) / STEP_COUNT)), 0, STEP_COUNT - 1)
		return WALK_Y + (FLOOR_Y - WALK_Y) / STEP_COUNT * (step + 1)
	if not on_grounds(x, z):
		return NAN
	if x <= RAMP.x:
		return DRIVE_Y
	if z >= NORTH_BAYS.x:
		return lerpf(DRIVE_Y, WALK_Y, clampf((x - RAMP.x) / (RAMP.y - RAMP.x), 0.0, 1.0))
	if x <= DRIVE.y + 0.12 and z >= 76.0:
		return 0.0 # the kerb of the brick apron
	return WALK_Y

# --- Inside: where one may walk, and the floors ------------------------------------------------
#
# The ground floor (FLOOR_Y): the lobby in the pavilion, the corridor along the front block's
# courtyard side, the open galleries along the north and south wings; the courtyard's tiles a few
# steps lower (YARD_Y), the stage up its curved steps (STAGE_Y). Floors are levels, as in the gym:
# floors() lists every floor at a point, the walker takes the highest it can step onto (0.5 m up at
# most) and may not step off more than 0.6 m (see "Storeys" in docs/godot-art-style.md).

## The lobby (double height, in the pavilion), the corridor behind it, the two ground galleries,
## the courtyard's open floor.
const LOBBY := Rect2(FRONT, PAVILION.x, CORRIDOR - FRONT, PAVILION.y - PAVILION.x)
const HALL := Rect2(CORRIDOR, NORTH_ROOMS, BACK - CORRIDOR, SOUTH_ROOMS - NORTH_ROOMS)
const GALLERY_N := Rect2(BACK, NORTH_ROOMS, THEATRE_X - BACK, NORTH_WING - NORTH_ROOMS)
const GALLERY_S := Rect2(BACK, SOUTH_WING, THEATRE_X - BACK, SOUTH_ROOMS - SOUTH_WING)
const YARD := Rect2(BACK, NORTH_WING, THEATRE_X - BACK, SOUTH_WING - NORTH_WING)
## The back arcade between the corridor and the courtyard: its columns' z on x BACK, and the two
## steps down to the tiles in front of it (x, from BACK).
const ARCADE: Array[float] = [97.9, 101.3, 104.7, 110.7, 114.1, 117.5]
const STEP_DOWN := 0.8
## The bust of Juan D. Nepomuceno on its pedestal, the glass case beside it, the display boards.
const BUST := Vector2(-151.6, CENTRE_Z)
const CASE := Rect2(-151.95, 109.0, 0.7, 1.0)
const BOARDS: Array[Rect2] = [Rect2(-154.4, 103.75, 4.0, 0.2), Rect2(-155.6, 112.85, 2.6, 0.2)]
## Inside, the camera faces east (the front's quarter turn) in a cutaway: the zoom closes in to
## INSIDE_WIDTH and the near plane stands CUT_AHEAD in front of the student (never short of the
## front wall's inside face, so walking in through a door the wall falls away at once).
const INSIDE_WIDTH := 18.0
const CUT_AHEAD := 3.0
const CEILING_BAND := 12.3
## The cutaway's focus stands this high over the student's floor (the lobby is double height, so
## higher than a corridor's 1.35), and its top band closes at the ceiling this far behind them.
const FOCUS_LIFT := 2.2
## Wider (the courtyard), the focus rises so the floor's cut edge stays this far above the frame's
## foot: the student sits low and the frame shows the theatre's front, not the dark band.
const BELOW_FLOOR := 2.86

## The focus's height over the floor for a framing shown_width wide (16:9).
static func focus_lift(shown_width: float) -> float:
	return maxf(FOCUS_LIFT, shown_width * 9.0 / 32.0 - BELOW_FLOOR)
const BAND_BACK := 6.0
## The inside's daylight fill (on at every hour while the student is in).
const LIGHTS_GROUP := "DjdnLights"
## The cutaway's fade groups (aps.gd fades them out, keeping their shadows, while hidden() says):
## the front's face, porch, portico and garden, which stand between the camera and anyone inside; the
## front block's rooms either side of the lobby and their roofs, which stand between the camera
## and the corridor, the galleries and the courtyard behind them; and the courtyard's glass roof
## (ROOF_GROUP, with the courtyard below).
const FRONT_GROUP := "DjdnFront"
const ROOMS_GROUP := "DjdnFrontRooms"
## The north wing's rooms west of the passage from the Student Center's gate and over it: in the
## passage they stand between the camera and the student.
const WING_GROUP := "DjdnNorthWingWest"
## In it, the wing solid (seen from inside the building) and with Cafe Juan's room open (from everywhere else).
const WING_SOLID := "DjdnNorthWingSolid"
const WING_OPEN := "DjdnNorthWingOpen"
## Past the arcade the cutaway opens out to YARD_WIDTH, so the courtyard and the theatre's front read.
const YARD_WIDTH := 30.0

## The cutaway's widest framing here: INSIDE_WIDTH in the lobby, the corridor and the passage,
## easing out to YARD_WIDTH over the arcade's steps.
static func width_cap(x: float, z: float) -> float:
	var yard := smoothstep(BACK - 0.5, BACK + 2.5, x) * smoothstep(NORTH_ROOMS - 1.5, NORTH_ROOMS + 0.5, z)
	return lerpf(INSIDE_WIDTH, YARD_WIDTH, yard)

# --- The courtyard --------------------------------------------------------------------------
#
# From INSIDE DJN BUILDING.jpg and CLOSER VIEW INSIDE DJN.jpg (before the works): red tiles with
# grey bands and a grey ring before the stage; the stage in front of the theatre, its terrazzo
# steps curving round its west side; the lattice masts wrapped in vines holding up the glass roof;
# two trees in round planters by the lobby; bins and potted plants by the galleries.

## The stage: a slab of a circle (centre far east, so its front curves gently) cut square at its
## ends, up three terrazzo steps of STAGE_TREAD all round its west side (Rect2: its plan box).
const STAGE := Rect2(-110.0, 100.0, 7.0, 15.4)
const STAGE_CENTRE := Vector2(-90.0, CENTRE_Z)
const STAGE_R := 20.0
const STAGE_HALF := 7.7
const STAGE_TREAD := 0.4
const STAGE_STEPS := 3
## The grey ring set in the tiles before the stage, and the grey bands across the tiles.
const RING := Vector2(-118.0, CENTRE_Z)
const RING_R := 4.0
const BANDS_X: Array[float] = [-137.4, -128.8]
const BANDS_Z: Array[float] = [101.6, 113.8]
## The lattice masts holding up the glass roof (wrapped in vines), and the two trees.
const MASTS: Array[Vector2] = [Vector2(-134.0, 99.2), Vector2(-125.0, 99.2), Vector2(-116.0, 99.2),
	Vector2(-134.0, 116.2), Vector2(-125.0, 116.2), Vector2(-116.0, 116.2)]
const TREES: Array[Vector2] = [Vector2(-141.0, 100.5), Vector2(-141.0, 115.3)]
const PLANTER_R := 1.1
## The bins (green, blue, yellow) and the potted plants along the galleries' steps.
const BINS: Array[Rect2] = [Rect2(-131.8, 98.35, 1.5, 0.5), Rect2(-122.6, 116.95, 1.5, 0.5)]
const POTS: Array[Vector2] = [Vector2(-136.2, 98.6), Vector2(-128.6, 98.6), Vector2(-108.4, 98.6),
	Vector2(-138.2, 116.8), Vector2(-142.6, 116.8), Vector2(-118.6, 116.8)]
## The gallery posts along the courtyard edge, every POST_STEP from POST_FROM (none in the passage).
const POST_FROM := -144.3
const POST_STEP := 3.4
## The passage from the Student Center's courtyard gate south through the north wing: from the
## arcade's floor (StudentCenter.FLOOR_Y) at the gate up a ramp to the gallery.
const GATE_PASSAGE := Rect2(PASSAGE.x, 87.8, PASSAGE.y - PASSAGE.x, NORTH_ROOMS - 87.8)
const ARCADE_FLOOR := 0.12
## The glass roof over the courtyard: its group (faded while inside, like the Student Center's).
const GLASS_Y := 12.0
const ROOF_GROUP := "DjdnGlassRoof"

# --- Upstairs -------------------------------------------------------------------------------
#
# The ring upstairs at UPPER_Y: both upper galleries, the front block's upper corridor over the
# arcade, and the lobby's mezzanine (its west arm along the front wall, its south arm along the
# south wall) round the double-height void. Three stairs: the lobby's along its north wall rising
# west to the mezzanine, and one in front of each gallery in the courtyard rising east to a landing
# through a gap in the gallery's parapet. Stairs are solid floors (nothing walks under them).

## Each stair: [x at its foot, x at its top, z0, z1, the foot's floor, the top's], rising along x.
const STAIRS: Array = [
	[-149.4, -155.9, PAVILION.x + 0.02, PAVILION.x + 1.2, FLOOR_Y, UPPER_Y],
	[-143.9, -137.2, 98.25, 99.35, YARD_Y, UPPER_Y],
	[-114.4, -107.7, 116.3, 117.4, YARD_Y, UPPER_Y]]
const RISER := 0.2
## The courtyard stairs' landings, from their top step across to the gallery's edge (solid).
const LANDINGS: Array[Rect2] = [Rect2(-137.2, NORTH_WING - 0.01, 1.6, 99.35 - NORTH_WING + 0.01),
	Rect2(-107.7, 116.3, 1.6, SOUTH_WING - 116.3 + 0.01)]
## The floors upstairs: the north and south upper galleries, the front corridor, the mezzanine's
## west and south arms.
const MEZZANINE := 1.6
const UPPER: Array[Rect2] = [
	Rect2(CORRIDOR, NORTH_ROOMS, THEATRE_X - CORRIDOR, NORTH_WING - NORTH_ROOMS),
	Rect2(CORRIDOR, SOUTH_WING, THEATRE_X - CORRIDOR, SOUTH_ROOMS - SOUTH_WING),
	Rect2(CORRIDOR, NORTH_ROOMS, BACK - CORRIDOR, SOUTH_ROOMS - NORTH_ROOMS),
	Rect2(FRONT, PAVILION.x, MEZZANINE, PAVILION.y - PAVILION.x),
	Rect2(FRONT, PAVILION.y - 1.4, CORRIDOR - FRONT, 1.4)]
## The galleries' fade groups: each upper floor (slab, parapet, rail, posts) fades while the
## student is under it, each roof while the student is anywhere in that gallery (from the camera,
## low and west, they stand in front of the student).
const UPPER_N := "DjdnGalleryUpperN"
const UPPER_S := "DjdnGalleryUpperS"
const ROOF_N := "DjdnGalleryRoofN"
const ROOF_S := "DjdnGalleryRoofS"

## The floor a stair's tread has at x, z (NAN off the stair).
static func stair_at(stair: Array, x: float, z: float) -> float:
	var foot: float = stair[0]
	var top: float = stair[1]
	if z < stair[2] or z > stair[3] or x < minf(foot, top) or x > maxf(foot, top):
		return NAN
	var rise: float = stair[5] - stair[4]
	var steps := roundi(rise / RISER)
	var t := clampf((x - foot) / (top - foot), 0.0, 1.0)
	return stair[4] + rise * mini(steps, floori(t * steps) + 1) / steps

## Whether a point is in a landing's gap in a parapet (x along the gallery's edge).
static func in_landing_gap(x: float) -> bool:
	for landing in LANDINGS:
		if x > landing.position.x + 0.05 and x < landing.end.x - 0.05:
			return true
	return false

## How far outside the stage's edge a point is (negative on it): the circle and the square ends.
static func stage_distance(x: float, z: float) -> float:
	return maxf(Vector2(x, z).distance_to(STAGE_CENTRE) - STAGE_R, absf(z - CENTRE_Z) - STAGE_HALF)

## The posts' x along both galleries.
static func gallery_posts() -> Array[float]:
	var at: Array[float] = []
	var x := POST_FROM
	while x < THEATRE_X - 0.8:
		if x < PASSAGE.x - 0.3 or x > PASSAGE.y + 0.3:
			at.append(x)
		x += POST_STEP
	return at

## Whether the front block's rooms show as a flat dark section (from the lobby, where they stand
## either side and the near plane slices them on a slant: their outside faces would show).
static func sectioned(x: float, z: float) -> bool:
	return inside(x, z) and not hidden(ROOMS_GROUP, x, z)

## Whether a fade group is in the way of a student at x, z, standing at level.
static func hidden(group: String, x: float, z: float, level := NAN) -> bool:
	if not inside(x, z):
		return false
	var north := z > NORTH_ROOMS - 0.5 and z < NORTH_WING + 0.3 and x > CORRIDOR
	var south := z > SOUTH_WING - 0.3 and z < SOUTH_ROOMS + 0.5 and x > CORRIDOR
	var below := is_nan(level) or level < UPPER_Y - 1.0
	if group == ROOF_N:
		return north
	if group == ROOF_S:
		return south
	if group == UPPER_N:
		return north and below
	if group == UPPER_S:
		return south and below
	if group == ROOMS_GROUP:
		return x > CORRIDOR - 0.5
	if group == WING_GROUP:
		return x > PASSAGE.x - 0.5 and x < PASSAGE.y + 0.5 and z < NORTH_ROOMS + 0.5
	return group == FRONT_GROUP or group == ROOF_GROUP

static func in_door(x: float, z: float) -> bool:
	if x < PAVILION_FACE - 0.01 or x > FRONT + 0.01:
		return false
	for door in DOORS:
		if absf(z - door) < DOOR_W / 2.0 - 0.12:
			return true
	return false

## Anywhere inside one may stand, on any storey.
static func inside(x: float, z: float) -> bool:
	if GATE_PASSAGE.has_point(Vector2(x, z)):
		return true
	if x < PAVILION_FACE - 0.01 or x > THEATRE_X or z < NORTH_ROOMS - 0.01 or z > SOUTH_ROOMS + 0.01:
		return false
	var p := Vector2(x, z)
	return LOBBY.has_point(p) or HALL.has_point(p) or GALLERY_N.has_point(p) or GALLERY_S.has_point(p) \
		or YARD.has_point(p) or in_door(x, z)

## The ground's height here: the floor's, or the courtyard's tiles with their steps.
static func ground_at(x: float, z: float) -> float:
	if z < NORTH_ROOMS and GATE_PASSAGE.has_point(Vector2(x, z)):
		# The ramp up from the gate (through the Student Center's back wall, still its floor).
		return lerpf(ARCADE_FLOOR, FLOOR_Y, clampf((z - NORTH) / (NORTH_ROOMS - NORTH), 0.0, 1.0))
	if not YARD.has_point(Vector2(x, z)) or x < BACK:
		return FLOOR_Y
	var stage := stage_distance(x, z)
	if stage < STAGE_TREAD * STAGE_STEPS:
		var rise := (STAGE_Y - YARD_Y) / STAGE_STEPS
		return STAGE_Y - rise * ceilf(maxf(stage, 0.0) / STAGE_TREAD) if stage > 0.0 else STAGE_Y
	var h := YARD_Y
	# Two steps down from the arcade and from the ground galleries' edges.
	var step := (FLOOR_Y - YARD_Y) / 2.0
	if x < BACK + STEP_DOWN or z < NORTH_WING + STEP_DOWN or z > SOUTH_WING - STEP_DOWN:
		var into := minf(x - BACK, minf(z - NORTH_WING, SOUTH_WING - z))
		h = FLOOR_Y - step * (1.0 + floorf(clampf(into / (STEP_DOWN / 2.0), 0.0, 1.0)))
	return h

## Every floor at a point: [height, solid] (a solid floor fills down to the ground below it).
static func floors(x: float, z: float) -> Array:
	var list := [[ground_at(x, z), false]]
	for stair in STAIRS:
		var h := stair_at(stair, x, z)
		if not is_nan(h):
			list.append([h, true])
	var p := Vector2(x, z)
	for landing in LANDINGS:
		if landing.has_point(p):
			list.append([UPPER_Y, true])
	for upper in UPPER:
		if upper.has_point(p):
			list.append([UPPER_Y, false])
			break
	return list

## The floor a walker at height level stands on here: the highest it can step onto (0.5 m up at
## most); without a level, the ground's.
static func floor_at(x: float, z: float, level := NAN) -> float:
	var from := ground_at(x, z) if is_nan(level) else level
	var best := -INF
	var lowest := INF
	for entry in floors(x, z):
		var h: float = entry[0]
		lowest = minf(lowest, h)
		if h <= from + 0.5 and h > best:
			best = h
	return best if best > -INF else lowest

static func _blocked_inside(x: float, z: float, level := NAN) -> bool:
	var at := floor_at(x, z, level)
	if not is_nan(level) and at < level - 0.6:
		return true # no stepping off an upper floor or the stage
	for entry in floors(x, z):
		if entry[1] and entry[0] > at + 0.5:
			return true # the side of a stair
	var p := Vector2(x, z)
	if at > UPPER_Y - 0.1 and x > BACK - 0.2:
		# The galleries' parapets and the arcade's (open at the landings).
		if (absf(z - NORTH_WING) < 0.22 or absf(z - SOUTH_WING) < 0.22) and not in_landing_gap(x):
			return true
		if absf(x - BACK) < 0.22 and z > NORTH_WING and z < SOUTH_WING:
			return true
	if at < UPPER_Y - 1.0:
		if p.distance_to(BUST) < 0.55 or CASE.grow(0.2).has_point(p):
			return true
		for board in BOARDS:
			if board.grow(0.2).has_point(p):
				return true
		for column in ARCADE:
			if p.distance_to(Vector2(BACK, column)) < 0.42:
				return true
		if x > THEATRE_X - 0.3:
			return true # the theatre's front
		for at_tree in TREES:
			if p.distance_to(at_tree) < PLANTER_R + 0.2:
				return true
		for mast in MASTS:
			if p.distance_to(mast) < 0.45:
				return true
		for bin in BINS:
			if bin.grow(0.2).has_point(p):
				return true
		for pot in POTS:
			if p.distance_to(pot) < 0.5:
				return true
		for post in gallery_posts():
			for edge in [NORTH_WING - 0.15, SOUTH_WING + 0.15]:
				if p.distance_to(Vector2(post, edge)) < 0.3:
					return true
	return false

## How far the camera is in the inside's cutaway: 1 inside, rising across the porch's last 0.8 m
## in front of a door.
static func inside_for(x: float, z: float) -> float:
	if inside(x, z):
		return 1.0
	if x > PAVILION_FACE - 0.8 and x <= PAVILION_FACE:
		for door in DOORS:
			if absf(z - door) < DOOR_W / 2.0 + 0.2:
				return smoothstep(PAVILION_FACE - 0.8, PAVILION_FACE, x)
	return 0.0

## The cutaway's near plane: how far in front of the student it stands (towards the camera, west),
## never short of the wall behind them: the front wall's inside face in front of the lobby, the
## front block's rooms' back wall along the corridor north and south of it.
static func cut_ahead(x: float, z: float) -> float:
	var wall := FRONT if z > PAVILION.x and z < PAVILION.y else CORRIDOR
	if z < NORTH_ROOMS and GATE_PASSAGE.has_point(Vector2(x, z)):
		wall = PASSAGE.x # the passage's west wall
	return clampf(x - (wall + 0.08), 0.15, CUT_AHEAD)

## Facing east at the building, from its grounds or inside it (the chapel's and MGN's views,
## which would otherwise take these spots, yield to this).
static func view_for(x: float, z: float) -> float:
	return maxf(front_for(x, z), inside_for(x, z))

## How far the camera faces the front from the grounds (east, a quarter turn): 1 on the drive,
## the bays, the forecourt and the steps south of the fountain's apron, eased in across its edge.
## aps.gd multiplies it by what the boulevard's view leaves (that covers the fountain's apron and
## the Student Center's brick apron).
static func front_for(x: float, z: float) -> float:
	var along := smoothstep(79.0, 82.0, z) * (1.0 - smoothstep(130.0, 132.0, z))
	var across := smoothstep(DRIVE.x - 2.5, DRIVE.x - 1.0, x) * (1.0 - smoothstep(PAVILION_FACE + 0.2, FRONT + 0.4, x))
	return along * across

## The front's windows (z), the same on both floors: on each wing one single window at its outer
## end and four pairs towards the pavilion, mirrored about the portico.
static func front_windows() -> Array[float]:
	var north: Array[float] = [89.7]
	for pair in [92.6, 95.3, 98.0, 100.7]:
		north.append(pair - 0.6)
		north.append(pair + 0.6)
	var all: Array[float] = []
	for z in north:
		all.append(z)
		all.append(2.0 * CENTRE_Z - z)
	all.sort()
	return all

var w: RefCounted
var kit: Kit
var _lit: StandardMaterial3D
## The front's fade group (the lobby's side of the front wall goes in it too).
var _front_node: Node3D

func build(world_builder: RefCounted) -> void:
	w = world_builder
	kit = Kit.new(w)
	w._flush()
	var saved: Node3D = w.root
	var building := Node3D.new()
	building.name = BUILT_NAME
	saved.add_child(building)
	var front := _group(building, FRONT_GROUP)
	_front_node = front
	w.root = front
	_front()
	_pavilion()
	_porch()
	_portico()
	_steps()
	w._flush()
	w.root = _group(building, ROOMS_GROUP)
	_front_rooms()
	w._flush()
	w.root = building
	_masses()
	_other_faces()
	_roofs()
	_floors()
	_lobby()
	_arcade()
	_yard_floor()
	_stage()
	_theatre_front()
	_galleries()
	_passage()
	_masts()
	_yard_props()
	_stairs()
	_mezzanine()
	w._flush()
	w.root = _group(building, ROOF_GROUP)
	_glass_roof()
	w._flush()
	w.root = saved
	_inside_lights(saved)
	_drive()
	_parking()
	_lamps()
	w._flush()
	# The garden goes with the front: from inside, its palms and shrubs stand in front of the lobby.
	w.root = front
	_garden()
	w._flush()
	w.root = saved

# --- Helpers ------------------------------------------------------------------------------

## A named node under parent for a fade group.
func _group(parent: Node3D, group: String) -> Node3D:
	var node := Node3D.new()
	node.name = group
	parent.add_child(node)
	return node

## A box from x0..x1, y0..y1, z0..z1 (any order).
func _block(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, made: Material) -> void:
	w.box(Vector3(absf(x1 - x0), absf(y1 - y0), absf(z1 - z0)), Vector3((x0 + x1) / 2.0, (y0 + y1) / 2.0, (z0 + z1) / 2.0), made)

func _cylinder(top: float, bottom: float, height: float, at: Vector3, made: Material, segments := 14) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.radial_segments = segments
	mesh.rings = 1
	return w._mesh(mesh, at, made)

## A framed window on a wall at `at` (the wall's surface), set out so no part of it sits inside
## the wall: inside, where the cutaway's near plane slices a wing, its section would show it.
func _window(at: Vector3, width: float, height: float, normal: Vector3, lit := false, mullions := 1, frame := TRIM) -> void:
	w.framed_window(at + normal * 0.04, width, height, normal, lit, mullions, frame)

## A sign facing west (the drive): Label3D faces +z, turned a quarter to face -x.
func _west_label(text: String, at: Vector3, width: float, height: float, ink: Color) -> Label3D:
	var label: Label3D = w.panel(text, at, width, height, ink)
	label.rotation.y = -PI / 2.0
	label.double_sided = false
	return label

## A triangular prism: a pediment's tympanum, its base from z0 to z1 at y0 rising to `apex` in
## the middle, from x0 (its face) back to x1.
func _gable(x0: float, x1: float, z0: float, z1: float, y0: float, apex: float, made: Material) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mid := (z0 + z1) / 2.0
	var front := [Vector3(x0, y0, z0), Vector3(x0, y0, z1), Vector3(x0, apex, mid)]
	var back := [Vector3(x1, y0, z0), Vector3(x1, y0, z1), Vector3(x1, apex, mid)]
	var faces := [[front[0], front[2], front[1]], [back[0], back[1], back[2]],
		[front[0], back[0], back[2]], [front[0], back[2], front[2]],
		[front[1], front[2], back[2]], [front[1], back[2], back[1]],
		[front[0], front[1], back[1]], [front[0], back[1], back[0]]]
	var middle := Vector3((x0 + x1) / 2.0, (y0 * 2.0 + apex) / 3.0, mid)
	for face in faces:
		var normal: Vector3 = (face[1] - face[0]).cross(face[2] - face[0]).normalized()
		if normal.dot((face[0] + face[1] + face[2]) / 3.0 - middle) < 0.0:
			normal = -normal
		# Both windings, so the outward side shows whichever way the engine culls.
		for order in [[0, 1, 2], [0, 2, 1]]:
			for k in order:
				tool.set_normal(normal)
				tool.add_vertex(face[k])
	w._mesh(w.commit(tool), Vector3.ZERO, made)

# --- The masses -----------------------------------------------------------------------------

## The front block's rooms either side of the lobby, solid to the cornice, and their roofs: one
## slope each from the front up towards the courtyard. (Sectioned: from the lobby the cutaway's
## near plane slices through them, and they read as solid.)
func _front_rooms() -> void:
	var wall: Material = w.sectioned("stucco", WALL)
	_block(FRONT, CORRIDOR, 0.0, CORNICE, NORTH, PAVILION.x, wall)
	_block(FRONT, CORRIDOR, 0.0, CORNICE, PAVILION.y, SOUTH, wall)
	var sheet: Material = w.material("ribbed", ROOF)
	var pitch := 0.16
	var depth := CORRIDOR - FRONT + 3.0
	var rise := depth * tan(pitch)
	for span in [Vector2(NORTH, PAVILION.x), Vector2(PAVILION.y, SOUTH)]:
		# (turned a quarter so the box's z runs east; a negative tilt lifts its east end)
		w.box(Vector3(span.y - span.x, 0.12, depth / cos(pitch)), Vector3((FRONT + CORRIDOR + 3.0) / 2.0, CORNICE + rise / 2.0 + 0.1, (span.x + span.y) / 2.0), sheet, PI / 2.0, -pitch)

## The other closed parts as solid blocks to the cornice: the rooms of the north and south wings
## (the north wing open at the Student Center gate's passage on the ground floor), and the theatre
## block, taller.
func _masses() -> void:
	# (sectioned: inside, the cutaway's near plane slices through these rooms; they read as solid)
	var wall: Material = w.sectioned("stucco", WALL)
	# The north wing's rooms (above the Student Center's back wall on its north face); those west
	# of the passage in their own fade group.
	w._flush()
	var building: Node3D = w.root
	w.root = _group(building, WING_GROUP)
	# Cafe Juan's room stands open behind its glass (areas/student_center.gd builds what is in it); while the
	# camera is inside the building, whose cut would slice that hole open, aps.gd shows the solid wing.
	var wing: Node3D = w.root
	w.root = _group(wing, WING_SOLID)
	_block(CORRIDOR, PASSAGE.x, 0.0, CORNICE, NORTH, NORTH_ROOMS, wall)
	w._flush()
	w.root = _group(wing, WING_OPEN)
	_block(CORRIDOR, PASSAGE.x, StudentCenter.CAFE_TOP, CORNICE, NORTH, NORTH_ROOMS, wall)
	_block(CORRIDOR, PASSAGE.x, 0.0, StudentCenter.CAFE_TOP, StudentCenter.CAFE_BACK, NORTH_ROOMS, wall)
	_block(CORRIDOR, StudentCenter.CAFE.x, 0.0, StudentCenter.CAFE_TOP, NORTH, StudentCenter.CAFE_BACK, wall)
	_block(StudentCenter.CAFE_DOOR.y, PASSAGE.x, 0.0, StudentCenter.CAFE_TOP, NORTH, StudentCenter.CAFE_BACK, wall)
	w._flush()
	w.root = wing
	_block(PASSAGE.x, PASSAGE.y, PASSAGE_TOP, CORNICE, NORTH, NORTH_ROOMS, wall)
	w._flush()
	w.root = building
	_block(PASSAGE.y, THEATRE_X, 0.0, CORNICE, NORTH, NORTH_ROOMS, wall)
	_block(CORRIDOR, THEATRE_X, 0.0, CORNICE, SOUTH_ROOMS, SOUTH, wall)
	# The theatre: its front on the courtyard at THEATRE_X, its back on the lawn by MGN.
	_block(THEATRE_X, EAST, 0.0, 12.4, NORTH, SOUTH, wall)

# --- The front ------------------------------------------------------------------------------

## A kit in a wall's own frame, x along it and z out from it: the west face at `at` (its x is the world's z),
## the south face at `at` (its x the world's), the north one (its x the world's, negative).
func _west(at: float) -> Kit:
	return Kit.new(w, -PI / 2.0, Vector3(at, 0, 0))

func _south(at: float) -> Kit:
	return Kit.new(w, 0.0, Vector3(0, 0, at))

func _north(at: float) -> Kit:
	return Kit.new(w, PI, Vector3(0, 0, at))

## The windows' glass on each floor (y), standing on the white band under them.
const LOW_GLASS := Vector2(2.06, 4.2)
const HIGH_GLASS := Vector2(6.52, 8.36)

## The mouldings that run round the whole building ("20261019_152823.jpg"), from the ground up: the plinth,
## the band the lower windows stand on, a thin one over their heads, the cornice between the floors on its
## spaced blocks, the band under the upper windows, the three-stepped architrave, a plain frieze, and the
## dentil cornice under the roof's edge. `from` leaves out what is under it (the north face stands behind the
## Student Center's roof).
func _bands(on: Kit, a: float, b: float, wrap: Vector2, from := 0.0) -> void:
	var trim: Material = w.material("stucco", TRIM)
	var plain: Material = w.material("plain", TRIM)
	var shade: Material = w.material("plain", TRIM.darkened(0.16))
	var lead: Material = w.material("plain", Color("b9b8b2"))
	var rows := []
	for row in [[0.0, 0.72, 0.07, w.material("stucco", PLINTH)], [0.72, 0.8, 0.11, plain],
			[1.82, 1.99, 0.09, trim], [1.99, 2.06, 0.16, plain], [4.46, 4.55, 0.05, plain],
			[4.94, 5.02, 0.08, plain], [5.02, 5.15, 0.1, shade], [5.15, 5.23, 0.34, plain], [5.23, 5.42, 0.42, trim], [5.42, 5.49, 0.49, plain],
			[6.14, 6.44, 0.09, trim], [6.44, 6.52, 0.17, plain],
			[9.16, 9.29, 0.05, trim], [9.29, 9.43, 0.09, trim], [9.43, 9.56, 0.15, plain],
			[10.18, 10.27, 0.1, plain], [10.27, 10.45, 0.12, shade], [10.45, 10.54, 0.34, plain], [10.54, 10.8, 0.5, trim], [10.8, 10.9, 0.58, plain], [10.9, PARAPET + 0.06, 0.62, lead]]:
		if row[0] >= from:
			rows.append(row)
	on.mouldings(a, b, rows, wrap)
	on.dentils(a, b, 10.45, Vector3(0.11, 0.17, 0.26), 0.2, plain)
	on.dentils(a, b, 5.15, Vector3(0.17, 0.12, 0.28), 0.56, plain)
	# Rain has run down from the ledges, here and there.
	var random := RandomNumberGenerator.new()
	random.seed = 7100 + roundi(absf(a) * 10.0)
	var x := a + 0.8
	while x < b - 0.8:
		for ledge in [6.14, 9.16, 4.94]:
			if ledge >= from and random.randf() < 0.4:
				w.streak(on.frame * Vector3(x, ledge, 0.0), random.randf_range(0.5, 1.1), on.frame.basis.z.snapped(Vector3.ONE), random.randf_range(0.4, 0.62))
		x += 1.7

## A pair of tall sash windows in one white surround, a cream pier between them (or a single one): dark
## brown frames, four dark panes each, in some a pale curtain behind the glass; a few are lit at night.
func _sashes(on: Kit, at: float, glass: Vector2, pair := true) -> void:
	var trim: Material = w.material("plain", TRIM)
	var frame: Material = w.material("plain", Color("2c2522"))
	var half := (0.59 if pair else 0.0) + 0.42
	for side in [-1.0, 1.0]:
		on.block(at + side * half, at + side * (half + 0.13), glass.x, glass.y + 0.13, 0.0, 0.1, trim)
	on.block(at - half, at + half, glass.y, glass.y + 0.13, 0.0, 0.1, trim)
	on.block(at - half - 0.17, at + half + 0.17, glass.y + 0.13, glass.y + 0.18, 0.0, 0.15, trim)
	if pair:
		on.block(at - 0.17, at + 0.17, glass.x, glass.y, 0.0, 0.07, w.material("stucco", WALL))
	for off in ([-0.59, 0.59] if pair else [0.0]):
		var middle: float = at + off
		var pick := posmod(roundi(middle * 7.3) + roundi(glass.x * 5.0), 9)
		var pane: Material = _lit_glass() if pick == 4 else w.material("glass", Color("8794a8") if pick % 3 == 0 else Color("4e5a6e"))
		on.block(middle - 0.42, middle + 0.42, glass.x, glass.y, 0.0, 0.025, frame)
		var bar := lerpf(glass.x, glass.y, 0.46)
		for column in [[-0.35, -0.025], [0.025, 0.35]]:
			on.block(middle + column[0], middle + column[1], glass.x + 0.07, bar - 0.025, 0.0, 0.033, pane)
			on.block(middle + column[0], middle + column[1], bar + 0.025, glass.y - 0.07, 0.0, 0.033, pane)

## Dark glass like the rest by day, warm at night.
func _lit_glass() -> StandardMaterial3D:
	if _lit == null:
		_lit = w.material("glass", Color("4e5a6e")).duplicate() as StandardMaterial3D
		_lit.emission_enabled = true
		_lit.emission = Color("ffc281")
		_lit.emission_energy_multiplier = 0.0
		w.glows.append([_lit, 0.0, 1.2])
	return _lit

## The wings' faces either side of the pavilion: the building's mouldings, and on both floors one single
## window at the outer end and four pairs.
func _front() -> void:
	var on := _west(FRONT)
	for span in [Vector2(NORTH, PAVILION.x), Vector2(PAVILION.y, SOUTH)]:
		_bands(on, span.x, span.y, Vector2(1.0 if span.x == NORTH else 0.0, 1.0 if span.y == SOUTH else 0.0))
		on.block(span.x, span.y, CORNICE, PARAPET, -0.25, 0.0, w.material("stucco", WALL))
	for glass in [LOW_GLASS, HIGH_GLASS]:
		for z in [92.6, 95.3, 98.0, 100.7]:
			_sashes(on, z, glass)
			_sashes(on, 2.0 * CENTRE_Z - z, glass)
		for z in [89.7, 2.0 * CENTRE_Z - 89.7]:
			_sashes(on, z, glass, false)

# --- The pavilion and the portico -------------------------------------------------------------

## The cream of the frieze and the pediment, and the yellower wall inside the porch.
const FRIEZE := Color("f3e3bd")
const PORCH_WALL := Color("f4d8a8")

## The portico's beam and cornice along one face: the three-stepped architrave, the plain frieze, dentils under
## the cornice.
func _entablature(on: Kit, a: float, b: float, wrap: Vector2) -> void:
	var trim: Material = w.material("stucco", TRIM)
	var plain: Material = w.material("plain", TRIM)
	on.mouldings(a, b, [[BEAM, BEAM + 0.13, 0.04, trim], [BEAM + 0.13, BEAM + 0.26, 0.08, trim], [BEAM + 0.26, BEAM + 0.38, 0.14, plain],
		[8.44, 8.52, 0.08, plain], [8.52, 8.7, 0.1, w.material("plain", TRIM.darkened(0.16))], [8.7, 8.78, 0.3, plain], [8.78, 9.0, 0.42, trim], [9.0, BEAM_TOP, 0.5, plain]], wrap)
	on.dentils(a, b, 8.7, Vector3(0.1, 0.16, 0.23), 0.19, plain)

## The pavilion ("20261019_152823.jpg"): its two sides stand well forward of the wings with the porch between
## them; the portico's cornice runs on round them, and above it stands the attic, plain and streaked by the
## rain. On its north side, towards the parking, a tall cross of glass blocks. (The south side is not in the
## photos: the same, as the front is symmetric.)
func _pavilion() -> void:
	var wall: Material = w.material("stucco", WALL)
	var trim: Material = w.material("stucco", TRIM)
	var plain: Material = w.material("plain", TRIM)
	var attic: Material = w.material("stucco", Color("ead9b8"))
	var lead: Material = w.material("plain", Color("b9b8b2"))
	for side in [Vector2(PAVILION.x, PORCH_Z.x - 0.04), Vector2(PORCH_Z.y + 0.04, PAVILION.y)]:
		_block(PAVILION_FRONT, FRONT, 0.0, BEAM, side.x, side.y, wall)
	_block(PAVILION_FRONT, FRONT, BEAM, BEAM_TOP, PAVILION.x, PAVILION.y, wall)
	_block(PAVILION_FRONT, FRONT, BEAM_TOP, ATTIC, PAVILION.x, PAVILION.y, attic)
	var west := _west(PAVILION_FRONT)
	var north := _north(PAVILION.x)
	var south := _south(PAVILION.y)
	for face in [[west, PAVILION.x, PAVILION.y, Vector2.ONE], [north, -FRONT, -PAVILION_FRONT, Vector2(0, 1)], [south, PAVILION_FRONT, FRONT, Vector2(1, 0)]]:
		var on: Kit = face[0]
		_entablature(on, face[1], face[2], face[3])
		on.mouldings(face[1], face[2], [[11.22, 11.34, 0.05, trim], [11.34, 11.56, 0.1, trim], [11.56, ATTIC, 0.17, plain], [ATTIC, ATTIC + 0.06, 0.22, lead]], face[3])
		var x: float = face[1] + 0.5
		var k := 0
		while x < face[2] - 0.3:
			w.streak(on.frame * Vector3(x, 11.22, 0.0), 0.95, on.frame.basis.z.snapped(Vector3.ONE), [1.5, 0.8, 1.15][k % 3])
			x += 1.3
			k += 1
	for face in [[west, PAVILION.x, PORCH_Z.x - 0.04, Vector2(1, 0)], [west, PORCH_Z.y + 0.04, PAVILION.y, Vector2(0, 1)], [north, -FRONT, -PAVILION_FRONT, Vector2(0, 1)], [south, PAVILION_FRONT, FRONT, Vector2(1, 0)]]:
		(face[0] as Kit).mouldings(face[1], face[2], [[0.0, 0.72, 0.07, w.material("stucco", PLINTH)], [0.72, 0.8, 0.11, plain]], face[3])
	_block(FRONT, CORRIDOR, 10.3, 10.6, PAVILION.x, PAVILION.y, w.material("concrete", Color("cfccc2")))
	_cross(north, 157.5)
	_cross(south, -157.5)
	# The iron rail of the roof terrace behind the attic (the drone shot).
	for y in [ATTIC + 0.16, ATTIC + 0.5, ATTIC + 0.88]:
		kit.bar(Vector3(FRONT - 0.25, y, PAVILION.x + 0.7), Vector3(FRONT - 0.25, y, PAVILION.y - 0.7), 0.018)
	for k in 49:
		var z := lerpf(PAVILION.x + 0.7, PAVILION.y - 0.7, k / 48.0)
		kit.bar(Vector3(FRONT - 0.25, ATTIC, z), Vector3(FRONT - 0.25, ATTIC + 0.9, z), 0.028 if k % 6 == 0 else 0.012)

## A cross of glass blocks 20 cm square in blues and browns set in a wall round x `at`: the shaft, its arms near
## the top, a single block in each corner.
func _cross(on: Kit, at: float) -> void:
	var tones: Array[Color] = [Color("2b4a80"), Color("365d97"), Color("22365f"), Color("5a4a44"), Color("4a78a4"), Color("2b4a80"), Color("7d8792")]
	var lay := func(x: float, y: float, k: int) -> void:
		on.block(at + x - 0.094, at + x + 0.094, y - 0.094, y + 0.094, 0.0, 0.02, w.material("plain", tones[posmod(k * 5 + 2, 7)]))
	var joints: Material = w.material("plain", Color("c9bb94"))
	on.block(at - 0.11, at + 0.11, 4.18, 7.02, 0.0, 0.012, joints)
	on.block(at - 0.71, at + 0.71, 6.18, 6.42, 0.0, 0.012, joints)
	for k in 14:
		lay.call(0.0, 6.9 - k * 0.2, k)
	for k in [-3, -2, -1, 1, 2, 3]:
		lay.call(k * 0.2, 6.3, k + 20)
	for x in [-0.45, 0.45]:
		for y in [6.88, 4.5]:
			lay.call(x, y, roundi(x * 10.0 + y))

## The porch between the pavilion's sides ("20261019_152839.jpg" to "...152847.jpg"): the terrazzo floor, the
## yellow wall with the three doors between flat white Ionic pilasters, two plaques on the middle ones, the
## white boards on the side walls, the ceiling with an iron lantern in each bay.
func _porch() -> void:
	var wall: Material = w.material("stucco", PORCH_WALL)
	var plain: Material = w.material("plain", TRIM)
	var white: Material = w.material("plain", Color("f5f3ec"))
	var floor_tone: Material = w.material("washed", Color("d9d3de"))
	_block(PORCH, PAVILION_FRONT - 0.3, 0.0, FLOOR_Y, STEPS_Z.x, STEPS_Z.y, floor_tone)
	_block(PAVILION_FRONT - 0.3, PAVILION_FACE, 0.0, FLOOR_Y, PORCH_Z.x - 0.04, PORCH_Z.y + 0.04, floor_tone)
	var joint: Material = w.material("plain", Color("7d7780"))
	for x in [-157.6, -158.5, -159.4, -160.2]:
		var side := STEPS_Z if x < PAVILION_FRONT - 0.3 else PORCH_Z
		_block(x - 0.008, x + 0.008, FLOOR_Y, FLOOR_Y + 0.003, side.x, side.y, joint)
	for k in 10:
		var z := STEPS_Z.x + (STEPS_Z.y - STEPS_Z.x) * (k + 0.5) / 10.0
		_block(PORCH, PAVILION_FACE, FLOOR_Y, FLOOR_Y + 0.003, z - 0.008, z + 0.008, joint)
	# The wall, in pieces round the doors, and its side walls' skins.
	var edges := [PORCH_Z.x - 0.04]
	for z in DOORS:
		edges.append(z - DOOR_W / 2.0)
		edges.append(z + DOOR_W / 2.0)
	edges.append(PORCH_Z.y + 0.04)
	for i in range(0, edges.size(), 2):
		_block(PAVILION_FACE, FRONT, 0.0, BEAM, edges[i], edges[i + 1], wall)
	for z in DOORS:
		_block(PAVILION_FACE, FRONT, FLOOR_Y + DOOR_H, BEAM, z - DOOR_W / 2.0, z + DOOR_W / 2.0, wall)
	for side in [[PORCH_Z.x - 0.04, 1.0], [PORCH_Z.y + 0.04, -1.0]]:
		var z: float = side[0]
		var into: float = side[1]
		_block(PAVILION_FRONT + 0.34, PAVILION_FACE, FLOOR_Y, BEAM, z, z + into * 0.012, wall)
		# (the cream corner by the column, with its own small head and foot)
		_block(PAVILION_FRONT - 0.04, PAVILION_FRONT + 0.34, FLOOR_Y, BEAM, z - into * 0.3, z + into * 0.03, w.material("stucco", WALL))
		_block(PAVILION_FRONT - 0.09, PAVILION_FRONT + 0.39, BEAM - 0.2, BEAM - 0.08, z - into * 0.3, z + into * 0.07, plain)
		_block(PAVILION_FRONT - 0.09, PAVILION_FRONT + 0.39, FLOOR_Y, FLOOR_Y + 0.22, z - into * 0.3, z + into * 0.07, plain)
		_board(z + into * 0.012, into)
	var on := _west(PAVILION_FACE)
	for z in COLUMNS:
		on.block(z - 0.3, z + 0.3, FLOOR_Y + 0.4, BEAM - 0.1, 0.0, 0.1, white)
		on.mouldings(z - 0.3, z + 0.3, [[FLOOR_Y, FLOOR_Y + 0.12, 0.19, white], [FLOOR_Y + 0.12, FLOOR_Y + 0.24, 0.17, white], [FLOOR_Y + 0.24, FLOOR_Y + 0.3, 0.13, white], [FLOOR_Y + 0.3, FLOOR_Y + 0.4, 0.15, white]], Vector2(0.55, 0.55))
		kit.ionic_head(Vector3(PAVILION_FACE - 0.07, BEAM - 0.08, z), 0.58, 0.16, white, -PI / 2.0)
	for z in DOORS:
		_door(on, z)
	# The building's brass plaque and Juan Nepomuceno's steel one.
	for plaque in [[COLUMNS[1], Color("c2a243"), Color("e4cd7c")], [COLUMNS[2], Color("a9a49c"), Color("dcd6cb")]]:
		var z: float = plaque[0]
		var line: Material = w.material("plain", (plaque[1] as Color).darkened(0.45))
		on.block(z - 0.235, z + 0.235, 2.5, 3.14, 0.1, 0.118, w.material("plain", plaque[1]))
		on.block(z - 0.215, z + 0.215, 2.52, 3.12, 0.1, 0.122, w.material("plain", plaque[2]))
		on.block(z - 0.12, z + 0.12, 2.92, 3.09, 0.1, 0.126, line)
		for k in 6:
			on.block(z - 0.17 + 0.02 * (k % 2), z + 0.17 - 0.02 * (k % 2), 2.84 - k * 0.05, 2.852 - k * 0.05, 0.1, 0.126, line)
	# The ceiling, its cornice, and the lanterns.
	_block(PORCH + 1.3, PAVILION_FACE, BEAM - 0.08, BEAM, PORCH_Z.x - 0.04, PORCH_Z.y + 0.04, w.material("stucco", Color("f1ecdc")))
	on.mouldings(PORCH_Z.x, PORCH_Z.y, [[BEAM - 0.2, BEAM - 0.08, 0.09, plain]])
	var black: Material = w.material("plain", Color("1f1f1f"))
	for z in DOORS:
		kit.cylinder(0.1, 0.05, Vector3(-157.75, BEAM - 0.1, z), black, 10)
		w.rod(Vector3(-157.75, BEAM - 0.1, z), Vector3(-157.75, 6.95, z), 0.018, Color("1f1f1f"))
		for k in 3: # (the scrolled arms over it)
			var out := Vector3(cos(TAU * k / 3.0), 0, sin(TAU * k / 3.0))
			w.rod(Vector3(-157.75, 6.98, z), Vector3(-157.75, 7.12, z) + out * 0.2, 0.02, Color("1f1f1f"))
			w.rod(Vector3(-157.75, 7.12, z) + out * 0.2, Vector3(-157.75, 6.86, z) + out * 0.24, 0.02, Color("1f1f1f"))
		kit.cylinder(0.24, 0.1, Vector3(-157.75, 6.84, z), black, 6, 0.08)
		kit.cylinder(0.14, 0.44, Vector3(-157.75, 6.57, z), w.glow(Color("f2cc92"), 0.12, 2.2), 6, 0.2)
		for k in 6:
			var out := Vector3(cos(TAU * k / 6.0), 0, sin(TAU * k / 6.0))
			w.rod(Vector3(-157.75, 6.35, z) + out * 0.15, Vector3(-157.75, 6.79, z) + out * 0.21, 0.016, Color("1f1f1f"))
		kit.cylinder(0.05, 0.1, Vector3(-157.75, 6.3, z), black, 6, 0.16)
	for z in [DOORS[0], DOORS[2]]:
		kit.omni(Vector3(-157.9, 6.1, z), 1.5, 7.0)

## One of the lobby's doors: a white architrave with ears standing on small blocks, a cream reveal inside it, a
## sunk panel between two fluted brackets, dentils, and a pediment with a smaller one in it; the brown doors
## folded back in the opening.
func _door(on: Kit, z: float) -> void:
	var plain: Material = w.material("plain", TRIM)
	var cream: Material = w.material("stucco", FRIEZE)
	var shade: Material = w.material("plain", TRIM.darkened(0.2))
	var brown: Material = w.material("plain", Color("4a2a28"))
	var dark: Material = w.material("plain", Color("331c1c"))
	var half := DOOR_W / 2.0
	var head := FLOOR_Y + DOOR_H
	for side in [-1.0, 1.0]:
		on.block(z + side * half, z + side * (half + 0.13), FLOOR_Y, head + 0.13, 0.0, 0.04, cream)
		on.block(z + side * (half + 0.13), z + side * (half + 0.27), FLOOR_Y, head + 0.13, 0.0, 0.09, plain)
		on.block(z + side * (half + 0.22), z + side * (half + 0.34), head - 0.55, head + 0.3, 0.0, 0.1, plain)
		on.block(z + side * (half + 0.1), z + side * (half + 0.3), FLOOR_Y, FLOOR_Y + 0.32, 0.0, 0.13, plain)
		# The bracket: a fluted block, curling out at its head.
		var mid: float = z + side * (half + 0.13)
		on.block(mid - 0.09, mid + 0.09, head + 0.3, head + 0.68, 0.0, 0.12, plain)
		on.block(mid - 0.1, mid + 0.1, head + 0.52, head + 0.68, 0.0, 0.2, plain)
		for flute in [-0.045, 0.0, 0.045]:
			on.block(mid + flute - 0.01, mid + flute + 0.01, head + 0.32, head + 0.52, 0.0, 0.124, shade)
		on.block(mid - 0.15, mid + 0.15, head + 0.68, head + 0.98, 0.0, 0.25, plain)
		# The folded leaves, their panels.
		var jamb: float = z + side * (half - 0.055)
		_block(PAVILION_FACE + 0.02, FRONT, FLOOR_Y, head - 0.05, jamb - 0.055, jamb + 0.055, brown)
		_block(PAVILION_FACE + 0.012, PAVILION_FACE + 0.02, FLOOR_Y + 0.02, head - 0.06, jamb - 0.008, jamb + 0.008, dark)
		_block(PAVILION_FACE + 0.012, PAVILION_FACE + 0.02, FLOOR_Y + 0.9, FLOOR_Y + 0.93, jamb - 0.055, jamb + 0.055, dark)
		_block(PAVILION_FACE + 0.012, PAVILION_FACE + 0.02, FLOOR_Y + 2.1, FLOOR_Y + 2.13, jamb - 0.055, jamb + 0.055, dark)
	_block(PAVILION_FACE + 0.02, FRONT, head - 0.07, head, z - half, z + half, brown)
	on.block(z - half - 0.13, z + half + 0.13, head, head + 0.13, 0.0, 0.04, cream)
	on.block(z - half - 0.34, z + half + 0.34, head + 0.13, head + 0.3, 0.0, 0.1, plain)
	# The panel, the dentils and the cornice between the brackets.
	on.block(z - half - 0.02, z + half + 0.02, head + 0.36, head + 0.62, 0.0, 0.05, plain)
	on.block(z - half + 0.02, z + half - 0.02, head + 0.39, head + 0.59, 0.0, 0.055, cream)
	on.block(z - half, z + half, head + 0.68, head + 0.78, 0.0, 0.08, plain)
	on.block(z - half, z + half, head + 0.78, head + 0.9, 0.0, 0.09, shade)
	on.dentils(z - half - 0.26, z + half + 0.26, head + 0.9, Vector3(0.055, 0.11, 0.275), 0.1, plain)
	on.block(z - half - 0.36, z + half + 0.36, head + 0.9, head + 1.02, 0.0, 0.32, plain)
	var wide := half + 0.4
	_pediment(on, z, wide, head + 1.02, 0.5, 0.3, 0.09, cream, plain)
	_pediment(on, z, wide * 0.52, head + 1.04, 0.24, 0.16, 0.05, cream, plain)

## A pediment on a face round x `at`: a triangle of `field` `half` wide each way and `rise` high, under two raking
## mouldings `thick` deep that stand `out`.
func _pediment(on: Kit, at: float, half: float, y: float, rise: float, out: float, thick: float, field: Material, trim: Material) -> void:
	on.prism(PackedVector2Array([Vector2(-half, y), Vector2(half, y), Vector2(0, y + rise)]), out * 0.4, Vector3(at, 0, out * 0.2), field)
	var drop := thick / cos(atan2(rise, half))
	for side in [-1.0, 1.0]:
		on.prism(PackedVector2Array([Vector2(side * (half + thick), y - 0.004), Vector2(side * (half + thick), y + thick * 0.55), Vector2(0, y + rise + drop), Vector2(0, y + rise - 0.01), Vector2(side * (half - thick * 0.4), y - 0.004)]),
			out, Vector3(at, 0, out / 2.0), trim)

## The white board on one of the porch's side walls (z, the way it faces): the quality policy on the north one,
## the mission and vision in four panels on the south one.
func _board(z: float, into: float) -> void:
	var white: Material = w.material("plain", Color("eceae4"))
	var ink: Material = w.material("plain", Color("7f7f86"))
	var x := -157.75
	_block(x - 0.72, x + 0.72, 2.25, 3.4, z, z + into * 0.03, w.material("plain", Color("a9a8a4")))
	_block(x - 0.7, x + 0.7, 2.27, 3.38, z, z + into * 0.036, white)
	for column in ([0.0] if into > 0.0 else [-0.34, 0.34]):
		var half := 0.56 if into > 0.0 else 0.27
		for k in 8:
			var wide: float = half * (0.45 if k in [0, 4] and into < 0.0 or k == 0 else [1.0, 0.86, 0.94][k % 3])
			var tall := 0.05 if k == 0 or k == 4 and into < 0.0 else 0.018
			_block(x + column - wide, x + column + wide, 3.24 - k * 0.12 - tall, 3.24 - k * 0.12, z, z + into * 0.04, ink)

## The portico: four white Ionic columns, the beam with HOLY ANGEL UNIVERSITY in dark letters, the pediment
## with the seal between dentilled rakes.
func _portico() -> void:
	var white: Material = w.material("plain", Color("f8f7f2"))
	var plain: Material = w.material("plain", TRIM)
	var frieze: Material = w.material("stucco", FRIEZE)
	for z in COLUMNS:
		kit.ionic(Vector3(COLUMN_X, FLOOR_Y, z), BEAM, 0.4, white, -PI / 2.0)
	var face := COLUMN_X - 0.42
	var span := Vector2(COLUMNS[0] - 0.62, COLUMNS[3] + 0.62)
	_block(face, PAVILION_FRONT, BEAM, BEAM_TOP, span.x, span.y, frieze)
	var on := _west(face)
	_entablature(on, span.x, span.y, Vector2.ONE)
	_entablature(_north(span.x), -PAVILION_FRONT + 0.14, -face, Vector2(0, 1))
	_entablature(_south(span.y), face, PAVILION_FRONT - 0.14, Vector2(1, 0))
	var name_board := _west_label("HOLY ANGEL UNIVERSITY", Vector3(face - 0.03, 8.18, CENTRE_Z), 7.6, 0.7, Color("2b2320"))
	name_board.outline_size = 9
	name_board.outline_modulate = Color("2b2320")
	# The pediment: its field set back, dentils climbing under the rakes, the cornice's own depth over it.
	var half := (span.y - span.x) / 2.0 + 0.36
	var rise := APEX - BEAM_TOP - 0.24
	on.prism(PackedVector2Array([Vector2(-half, BEAM_TOP), Vector2(half, BEAM_TOP), Vector2(0, BEAM_TOP + rise)]), 0.5, Vector3(CENTRE_Z, 0, -0.2), frieze)
	var lean := atan2(rise, half)
	for side in [-1.0, 1.0]:
		for strip in [[0.0, 0.2, 0.5], [-0.09, 0.09, 0.36], [-0.27, 0.05, 0.14]]: # [lower edge from the rake's line, thick, out]
			var low: float = strip[0]
			var high: float = low + strip[1]
			var foot := half + 0.14 if low >= 0.0 else half - 0.5
			var line := func(x: float, up: float) -> Vector2: return Vector2(side * x, BEAM_TOP + rise * (1.0 - x / half) + up / cos(lean))
			on.prism(PackedVector2Array([line.call(foot, low), line.call(foot, high), line.call(0.0, high), line.call(0.0, low)]), strip[2] + 0.3, Vector3(CENTRE_Z, 0, (strip[2] - 0.3) / 2.0), plain)
		var count := 20
		for k in count:
			var x := lerpf(0.35, half - 0.75, float(k) / (count - 1))
			var at := Vector3(CENTRE_Z + side * x, BEAM_TOP + rise * (1.0 - x / half) - 0.155 / cos(lean), 0.12)
			on.mesh(_dentil(), at, plain, Basis(Vector3.BACK, -side * lean))
	# (the roof behind the rakes, back to the attic)
	var slope := (half + 0.14) / cos(lean)
	for side in [-1.0, 1.0]:
		var depth := absf(PAVILION_FRONT - face) + 0.3
		var middle := Vector3(CENTRE_Z + side * (half + 0.14) / 2.0, BEAM_TOP + rise * (1.0 - (half + 0.14) / 2.0 / half) + 0.16, -depth / 2.0 + 0.2)
		var sheet := BoxMesh.new()
		sheet.size = Vector3(slope, 0.05, depth)
		on.mesh(sheet, middle, w.material("plain", Color("b9b8b2")), Basis(Vector3.BACK, -side * lean))
	_seal(on, Vector3(CENTRE_Z, BEAM_TOP + rise * 0.42, 0.05))

func _dentil() -> BoxMesh:
	var shape := BoxMesh.new()
	shape.size = Vector3(0.1, 0.11, 0.16)
	return shape

## The university's seal in the pediment: a dark ring with its pale lettering, the angel in relief in it.
func _seal(on: Kit, at: Vector3) -> void:
	var facing := Basis(Vector3.RIGHT, PI / 2.0)
	var dark: Material = w.material("plain", Color("4a4541"))
	var pale: Material = w.material("plain", Color("cfc8b8"))
	on.cylinder(0.46, 0.06, at, dark, 28, -1.0, facing)
	on.cylinder(0.4, 0.075, at, w.material("plain", Color("6b645c")), 28, -1.0, facing)
	on.cylinder(0.3, 0.085, at, dark, 24, -1.0, facing)
	for k in 22:
		var a := TAU * k / 22.0
		on.piece(Vector3(0.035, 0.035, 0.09), at + Vector3(cos(a) * 0.35, sin(a) * 0.35, 0.0), pale)
	# (the angel: a robe, a head, two raised wings)
	on.piece(Vector3(0.12, 0.26, 0.11), at + Vector3(0, -0.07, 0), pale)
	on.piece(Vector3(0.09, 0.09, 0.115), at + Vector3(0, 0.12, 0), pale)
	for side in [-1.0, 1.0]:
		on.piece(Vector3(0.07, 0.24, 0.1), at + Vector3(side * 0.12, 0.06, 0), pale)
		on.piece(Vector3(0.05, 0.14, 0.1), at + Vector3(side * 0.18, 0.12, 0), pale)

## The five terrazzo steps ("20261019_152841.jpg"): pale violet-grey treads over rosy risers gone black in
## places, a dark ribbed strip on each edge, one crack running up through all of them; and the terrace's two
## sides: a wall under a balustrade of pierced white panels from the pavilion to its front pier, urns of spiky
## plants on it, then two lower blocks beside the steps, a clipped conifer on each (the drone shot).
func _steps() -> void:
	var tread: Material = w.material("washed", Color("d9d3de"))
	var riser: Material = w.material("washed", Color("a49a9c"))
	var nosing: Material = w.material("plain", Color("4c4640"))
	var brass: Material = w.material("plain", Color("8d7f5e"))
	var crack: Material = w.material("plain", Color("544c4c"))
	var rise := (FLOOR_Y - WALK_Y) / STEP_COUNT
	var going := (PORCH - STEPS_FOOT) / STEP_COUNT
	var random := RandomNumberGenerator.new()
	random.seed = 7210
	var split := 109.75
	for i in STEP_COUNT:
		var top := WALK_Y + rise * (i + 1)
		var x0 := STEPS_FOOT + going * i
		_block(x0, PORCH, top - rise - 0.02, top - 0.02, STEPS_Z.x, STEPS_Z.y, riser)
		_block(x0 - 0.012, minf(x0 + going + 0.02, PORCH + 0.02), top - 0.02, top, STEPS_Z.x, STEPS_Z.y, tread)
		_block(x0 - 0.02, x0 + 0.045, top - 0.035, top + 0.004, STEPS_Z.x, STEPS_Z.y, nosing)
		_block(x0 + 0.005, x0 + 0.014, top + 0.003, top + 0.006, STEPS_Z.x, STEPS_Z.y, brass)
		_block(x0 + 0.075, x0 + 0.088, top, top + 0.003, STEPS_Z.x, STEPS_Z.y, nosing)
		for k in 6:
			var wide := (STEPS_Z.y - STEPS_Z.x) / 6.0
			if random.randf() < 0.75:
				w.streak(Vector3(x0 + 0.008, top - 0.035, STEPS_Z.x + wide * (k + 0.5)), wide - 0.12, Vector3.LEFT, rise * random.randf_range(0.55, 0.95))
		var next := split + random.randf_range(-0.09, 0.09)
		_block(x0 - 0.006, x0 + 0.01, top - rise, top - 0.03, split - 0.012, split + 0.012, crack)
		kit.strip(PackedVector2Array([Vector2(x0 + 0.05, split), Vector2(x0 + going * 0.5, (split + next) / 2.0 + 0.04), Vector2(x0 + going, next)]), 0.022, top + 0.005, crack)
		split = next
	kit.strip(PackedVector2Array([Vector2(PORCH, split), Vector2(PORCH + 0.6, split + 0.15), Vector2(PORCH + 1.1, split + 0.1)]), 0.02, FLOOR_Y + 0.004, crack)
	var wall: Material = w.material("stucco", Color("eee0bd"))
	var white: Material = w.material("stucco", Color("efece2"))
	var stone: Material = w.material("stucco", Color("e6d9b4"))
	var plain: Material = w.material("plain", TRIM)
	var spikes := []
	var conifers := []
	for side in [STEPS_Z.x - 0.33, STEPS_Z.y + 0.33]:
		var z: float = side
		_block(PORCH, PAVILION_FRONT, 0.0, FLOOR_Y, z - 0.33, z + 0.33, wall)
		_block(PORCH - 0.04, PAVILION_FRONT, FLOOR_Y - 0.08, FLOOR_Y, z - 0.37, z + 0.37, plain)
		kit.pierced_rail(Vector2(PAVILION_FRONT, z), Vector2(PORCH + 0.52, z), FLOOR_Y, 0.82, wall, w.material("plain", Color("f7f5ee")))
		_block(PORCH - 0.02, PORCH + 0.52, FLOOR_Y, FLOOR_Y + 0.84, z - 0.27, z + 0.27, wall)
		_block(PORCH - 0.08, PORCH + 0.58, FLOOR_Y + 0.84, FLOOR_Y + 0.93, z - 0.33, z + 0.33, plain)
		kit.vase_urn(Vector3(PAVILION_FRONT - 0.32, FLOOR_Y + 0.82, z), 0.56, stone)
		spikes.append([Vector3(PAVILION_FRONT - 0.32, FLOOR_Y + 1.32, z), 0.62])
		# The lower blocks and their conifers.
		var x1 := PORCH - 0.02
		for block in [[0.85, 0.72], [1.1, 0.4]]:
			var x0: float = x1 - block[0]
			_block(x0, x1, -0.2, block[1], z - 0.36, z + 0.36, white)
			_block(x0 - 0.04, x1, block[1], block[1] + 0.07, z - 0.4, z + 0.4, plain)
			var at := Vector3((x0 + x1) / 2.0, block[1] + 0.07, z)
			kit.cylinder(0.24, 0.3, at + Vector3(0, 0.15, 0), w.material("plain", Color("e9e5da")), 14, 0.29)
			conifers.append([at + Vector3(0, 0.26, 0), 1.55, 0.36])
			x1 = x0
	w._flush()
	kit.cones(conifers, 7220)
	w._strap_bed(spikes, 1.2, 1.1, 7221)

# --- The other faces and the roofs ----------------------------------------------------------

## The north face above the Student Center's roof, the south face on the street side and the
## theatre's east end: the front's string course, cornice and white-framed pairs.
func _other_faces() -> void:
	var trim: Material = w.material("stucco", TRIM)
	# North (above the arcade's roof slab at ~3.64) and south faces of the wings.
	var north := _north(NORTH)
	_bands(north, -THEATRE_X, -FRONT, Vector2(0.0, 1.0), 4.0)
	north.block(-THEATRE_X, -FRONT, CORNICE, PARAPET, -0.25, 0.0, w.material("stucco", WALL))
	var south := _south(SOUTH)
	_bands(south, FRONT, THEATRE_X, Vector2(1.0, 0.0))
	south.block(FRONT, THEATRE_X, CORNICE, PARAPET, -0.25, 0.0, w.material("stucco", WALL))
	var along := FRONT + 2.4
	while along < THEATRE_X - 1.5:
		_sashes(north, -along, HIGH_GLASS)
		_sashes(south, along, HIGH_GLASS)
		_sashes(south, along, LOW_GLASS)
		along += 3.4
	# The theatre block: high windows and a band on its north, south and east faces.
	var hall: Material = w.material("stucco", TRIM.darkened(0.03))
	_block(THEATRE_X, EAST - 0.1, 12.4, 12.7, NORTH - 0.1, SOUTH + 0.1, hall)
	for z in [NORTH, SOUTH]:
		var normal := Vector3(0, 0, -1) if z == NORTH else Vector3(0, 0, 1)
		var x := THEATRE_X + 2.2
		while x < EAST - 1.5:
			_window(Vector3(x, 8.6, z), 1.1, 2.4, normal, false, 1, TRIM)
			x += 3.2
	for z in range(0, 5):
		_window(Vector3(EAST, 8.6, NORTH + 5.0 + z * 7.2), 1.1, 2.4, Vector3(1, 0, 0), false, 1, TRIM)
	_block(EAST, EAST + 0.06, 0.0, FLOOR_Y, NORTH, SOUTH, w.material("stucco", PLINTH))
	_block(EAST, EAST + 0.1, 4.9, 5.25, NORTH, SOUTH, trim)

## The roofs behind the parapets: low slopes of pale sheet from the outer walls up to a ridge
## over the rooms (the drone shot), and over the theatre a low gable. The courtyard's glass roof
## is built with the courtyard.
func _roofs() -> void:
	var sheet: Material = w.material("ribbed", ROOF)
	var pitch := 0.16
	# (the front block's are with its rooms, in _front_rooms)
	# The wings: one slope each from the outer wall up over the rooms.
	var wing_depth := NORTH_ROOMS - NORTH + 0.4
	var wing_rise := wing_depth * tan(pitch)
	w.box(Vector3(THEATRE_X - CORRIDOR, 0.12, wing_depth / cos(pitch)), Vector3((CORRIDOR + THEATRE_X) / 2.0, CORNICE + wing_rise / 2.0 + 0.1, (NORTH + NORTH_ROOMS + 0.4) / 2.0), sheet, 0.0, -pitch)
	w.box(Vector3(THEATRE_X - CORRIDOR, 0.12, wing_depth / cos(pitch)), Vector3((CORRIDOR + THEATRE_X) / 2.0, CORNICE + wing_rise / 2.0 + 0.1, (SOUTH + SOUTH_ROOMS - 0.4) / 2.0), sheet, 0.0, pitch)
	# The theatre: a low gable along x.
	var half := (SOUTH - NORTH) / 2.0 + 0.3
	var gable_pitch := 0.12
	for side in [-1.0, 1.0]:
		w.box(Vector3(EAST - THEATRE_X + 0.4, 0.14, half / cos(gable_pitch)), Vector3((THEATRE_X + EAST) / 2.0, 12.7 + half * tan(gable_pitch) / 2.0, CENTRE_Z + side * half / 2.0), sheet, 0.0, side * gable_pitch)

# --- The grounds ------------------------------------------------------------------------------

## The drive ("20261019_152817.jpg"): old brushed concrete in big slabs from the fountain's apron to the car
## gate, cracked and patched; the brick apron's kerb and the side gate's; the yellow zebra from the apron's
## hedge gap to the flag circle's steps, worn thin, and a white one by the gate.
func _drive() -> void:
	var concrete: Material = w.worn("broomed", Color("f1efe9"))
	var cast: Material = w.material("concrete", Color("d3cfc3"))
	var joint: Material = w.material("plain", Color("6d6a62"))
	var south_x := fence_z(DRIVE.x)
	var south_y := fence_z(DRIVE.y)
	# (its north end follows the edge of the fountain's round apron, MiddleRoad.APRON round FOUNTAIN: the
	# two lie at one level)
	var outline := PackedVector2Array([Vector2(DRIVE.y, south_y), Vector2(DRIVE.x, south_x)])
	for i in 13:
		var x := lerpf(DRIVE.x, DRIVE.y, i / 12.0)
		outline.append(Vector2(x, 64.6 + sqrt(11.5 * 11.5 - (x + 165.6) * (x + 165.6))))
	var tri := PackedVector2Array()
	for i in Geometry2D.triangulate_polygon(outline):
		tri.append(outline[i])
	w._ground(tri, DRIVE_Y, concrete)
	# Slabs 4.5 m long, two to the width, their edges broken in places.
	var middle := (DRIVE.x + DRIVE.y) / 2.0 + 0.3
	var z := 79.0
	while z < south_y - 1.0:
		kit.block(DRIVE.x + 0.05, DRIVE.y - 0.15, DRIVE_Y, DRIVE_Y + 0.004, z - 0.013, z + 0.013, joint)
		z += 4.5
	kit.block(middle - 0.013, middle + 0.013, DRIVE_Y, DRIVE_Y + 0.004, 77.5, south_y - 0.8, joint)
	kit.long_crack(Vector2(DRIVE.x + 1.3, 78.0), Vector2(DRIVE.x + 1.7, 108.0), 0.6, 7301, DRIVE_Y)
	kit.long_crack(Vector2(DRIVE.y - 1.2, 98.0), Vector2(DRIVE.y - 1.6, south_y - 2.0), 0.55, 7302, DRIVE_Y)
	# An old patch, its cut edges open ("20261019_152932.jpg").
	var patch := PackedVector2Array([Vector2(-170.9, 95.2), Vector2(-169.7, 95.0), Vector2(-169.5, 96.6), Vector2(-170.6, 97.0), Vector2(-170.9, 95.2)])
	w._ground(PackedVector2Array([patch[0], patch[1], patch[2], patch[0], patch[2], patch[3]]), DRIVE_Y + 0.003, w.worn("broomed", Color("d8d4ca")))
	kit.strip(patch, 0.035, DRIVE_Y + 0.006, w.material("plain", Color("4b4943")))
	# The kerbs: the brick apron's (open at the zebra, yellow either side of it) and, low, the side gate's lawns'.
	var paint: Material = w.material("paint", Color("f2b632"))
	var white: Material = w.material("paint", Color("f1eee4"))
	kit.kerb(Vector2(DRIVE.y, 76.0), Vector2(DRIVE.y, ZEBRA.x), DRIVE_Y - 0.02, 0.0, 0.13, false, cast)
	kit.kerb(Vector2(DRIVE.y, ZEBRA.x - 0.7), Vector2(DRIVE.y, ZEBRA.x), DRIVE_Y - 0.02, 0.0, 0.13, false, paint, 0.005)
	kit.kerb(Vector2(DRIVE.y, ZEBRA.y), Vector2(DRIVE.y, NORTH_BAYS.x), DRIVE_Y - 0.02, 0.0, 0.13, false, paint)
	kit.kerb(Vector2(DRIVE.x - 0.04, 74.2), Vector2(DRIVE.x - 0.04, south_x - 0.4), DRIVE_Y - 0.02, -0.02, 0.08, true, cast)
	z = 78.0
	while z < ZEBRA.x - 1.0:
		kit.block(DRIVE.y - 0.133, DRIVE.y + 0.133, DRIVE_Y, 0.004, z - 0.009, z + 0.009, joint)
		z += 2.4
	var yellow_stripes := PackedVector2Array()
	var white_stripes := PackedVector2Array()
	var x := DRIVE.x + 0.3
	while x < DRIVE.y - 0.25:
		yellow_stripes.append_array(_quad(x, x + 0.17, ZEBRA.x + 0.1, ZEBRA.y - 0.1))
		x += 0.41
	x = DRIVE.x + 0.35
	while x < DRIVE.y - 0.4:
		white_stripes.append_array(_quad(x, x + 0.34, 115.3, 117.1))
		x += 0.72
	w._ground(yellow_stripes, DRIVE_Y + 0.008, paint)
	w._ground(white_stripes, DRIVE_Y + 0.008, white)

static func _quad(x0: float, x1: float, z0: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z0), Vector2(x1, z1), Vector2(x0, z1)])

## The edge between the drive and what lies along it, sloping up from one to the other, from z0 to z1.
func _rise(z0: float, z1: float, made: Material) -> void:
	kit.prism(PackedVector2Array([Vector2(RAMP.x, DRIVE_Y - 0.05), Vector2(RAMP.y, DRIVE_Y - 0.05), Vector2(RAMP.y, WALK_Y), Vector2(RAMP.x, DRIVE_Y + 0.004)]), z1 - z0, Vector3(0, 0, (z0 + z1) / 2.0), made)

## The parking along the wings ("20261019_152823.jpg"): small dark pavers with grass coming up between them,
## broad bands of dark setts round every bay, two blocks of yellow concrete at its head for the wheels, long
## worn; empty (no cars: Sean, 2026-11-20). And the forecourt before the steps: brushed concrete with a strip of
## pebble wash across it and an iron-edged manhole ("20261019_152839.jpg", the drone shot).
func _parking() -> void:
	var turf: Material = w.worn("turfstone", Color("f4f2ea"))
	var setts: Material = w.worn("setts", Color("f0efec"))
	var stop: Material = w.worn("plain", Color("dfab35"))
	var south_end := fence_z(PARKING.x) - 0.45
	for run in [Vector2(NORTH_BAYS.x, NORTH_BAYS.y), Vector2(FORECOURT.y, south_end)]:
		_rise(run.x, run.y, setts)
		_block(RAMP.y, PARKING.y, -0.2, WALK_Y, run.x, run.y, turf)
		_block(RAMP.y, RAMP.y + 0.3, -0.2, WALK_Y + 0.003, run.x, run.y, setts)
		_block(PARKING.y - 0.32, PARKING.y, -0.2, WALK_Y + 0.003, run.x, run.y, setts)
		var z: float = run.x
		while z < run.y - 0.2:
			_block(RAMP.y + 0.3, PARKING.y - 0.32, -0.2, WALK_Y + 0.003, z, minf(z + 0.42, run.y), setts)
			if z + BAY < run.y:
				for wheel in [0.98, 2.0]:
					kit.prism(PackedVector2Array([Vector2(-0.11, 0.0), Vector2(0.11, 0.0), Vector2(0.075, 0.14), Vector2(-0.075, 0.14)]), 0.72, Vector3(PARKING.y - 0.75, WALK_Y, z + wheel), stop)
			z += BAY
	# The south run narrows with the fence: a triangle of setts fills its end.
	var slope := PackedVector2Array([Vector2(DRIVE.y, south_end), Vector2(PARKING.y, south_end),
		Vector2(PARKING.y, fence_z(PARKING.y) - 0.45)])
	w._ground(slope, WALK_Y + 0.002, setts)
	var concrete: Material = w.worn("broomed", Color("fbf8f1"))
	var pebbles: Material = w.worn("washed", Color("d6c4a8"))
	var joint: Material = w.material("plain", Color("6d6a62"))
	_rise(FORECOURT.x, FORECOURT.y, concrete)
	_block(RAMP.y, STEPS_FOOT + 0.02, -0.2, WALK_Y, FORECOURT.x, FORECOURT.y, concrete)
	_block(-164.35, -163.85, -0.2, WALK_Y + 0.003, FORECOURT.x, FORECOURT.y, pebbles)
	for x in [-164.36, -163.84]:
		_block(x - 0.012, x + 0.012, WALK_Y, WALK_Y + 0.005, FORECOURT.x, FORECOURT.y, joint)
	for z in [104.4, 107.6, 110.9]:
		_block(RAMP.y, STEPS_FOOT, WALK_Y, WALK_Y + 0.004, z - 0.01, z + 0.01, joint)
	kit.long_crack(Vector2(STEPS_FOOT - 0.1, 109.6), Vector2(RAMP.y + 0.2, 111.9), 0.3, 7310, WALK_Y + 0.002)
	# The manhole's plate in its frame.
	_block(-165.55, -164.75, WALK_Y, WALK_Y + 0.006, 102.7, 103.5, w.material("plain", Color("45443f")))
	_block(-165.5, -164.8, WALK_Y, WALK_Y + 0.009, 102.75, 103.45, w.worn("broomed", Color("cfccc3")))
	# Grass in the joints, thicker towards the bays' heads.
	var spots: Array[Vector3] = Kit.scatter(Rect2(RAMP.y + 0.4, NORTH_BAYS.x, PARKING.y - RAMP.y - 0.8, south_end - NORTH_BAYS.x), WALK_Y, 0.6, 7311, func(p: Vector2) -> bool:
		if p.y > FORECOURT.x - 0.2 and p.y < FORECOURT.y + 0.5:
			return false
		var from: float = NORTH_BAYS.x if p.y < FORECOURT.x else FORECOURT.y
		return fposmod(p.y - from, BAY) > 0.5 and fposmod(p.y * 7.13 + p.x * 3.7, 1.0) < 0.25 + 0.5 * (p.x - RAMP.y) / (PARKING.y - RAMP.y))
	kit.tufts(spots, 7312, 2, Vector2(0.24, 0.42))
	var random := RandomNumberGenerator.new()
	random.seed = 7313
	var leaves: Array[Vector3] = []
	for i in 210:
		var z := random.randf_range(NORTH_BAYS.x, 121.0)
		var x := PARKING.y - absf(random.randfn(0.0, 0.5)) - 0.1 if i % 3 else random.randf_range(DRIVE.x + 0.2, PARKING.y - 0.2)
		if on_grounds(x, z) and not blocked(x, z):
			leaves.append(Vector3(x, floor_height(x, z) + 0.016, z))
	w._litter(leaves, 7314)

## The garden along both wings ("20261019_152823.jpg", the drone shot): a dark old kerb, a strip of grass with
## bollard lights, spider lilies and two white benches, the low cream picket fence; behind it the lawn, urns of
## spiky plants on pedestals, and along the wall's foot a bed of clipped balls, red ti plants and red-tipped
## bushes with young palms standing in it; floodlights in the grass that light the walls at night.
func _garden() -> void:
	var lawn: Material = w.worn("lawn", Color("dcebb4"))
	var old_kerb: Material = w.material("concrete", Color("a8a499"))
	var paint: Material = w.material("plain", Color("efe6c4"))
	var stone: Material = w.material("stucco", Color("e6d9b4"))
	var soil: Material = w.material("dirt", Color("8a765b"))
	var greens := []
	var bright := []
	var reds := []
	var ti := []
	var lilies := []
	var spikes := []
	var covers: Array[Vector3] = []
	var tufts: Array[Vector3] = []
	var random := RandomNumberGenerator.new()
	random.seed = 7400
	for run in [Vector2(NORTH + 0.25, PAVILION.x), Vector2(PAVILION.y, SOUTH - 0.3)]:
		var north: bool = run.x < CENTRE_Z
		var kerb_from: float = NORTH_BAYS.x - 0.3 if north else FORECOURT.y
		var kerb_to: float = FORECOURT.x if north else fence_z(GARDEN.x) - 0.35
		# (each lawn as far as the avenue's fence, which cuts the south one off slantwise)
		var edge := PackedVector2Array([Vector2(GARDEN.x + 0.1, kerb_from), Vector2(FRONT, run.x), Vector2(FRONT, minf(run.y, fence_z(FRONT) - 0.2)), Vector2(GARDEN.x + 0.1, kerb_to)])
		w._ground(PackedVector2Array([edge[0], edge[1], edge[2], edge[0], edge[2], edge[3]]), LAWN_Y, lawn)
		kit.kerb(Vector2(GARDEN.x, kerb_from), Vector2(GARDEN.x, kerb_to), -0.21, LAWN_Y + 0.04, 0.1, false, old_kerb)
		# (the corner by the steps: the lawn comes forward beside them to the forecourt)
		var side := Vector2(FORECOURT.x, STEPS_Z.x - 0.7) if north else Vector2(STEPS_Z.y + 0.7, FORECOURT.y)
		_block(STEPS_FOOT, GARDEN.x + 0.12, -0.2, LAWN_Y, side.x, side.y, lawn)
		kit.kerb(Vector2(STEPS_FOOT, side.x), Vector2(STEPS_FOOT, side.y), -0.21, LAWN_Y + 0.04, 0.1, false, old_kerb)
		var close: float = side.x if north else side.y
		kit.kerb(Vector2(STEPS_FOOT, close), Vector2(GARDEN.x, close), -0.21, LAWN_Y + 0.04, 0.1, not north, old_kerb)
		var fence_from: float = kerb_from + 0.1 if north else PAVILION.y + 0.75
		var fence_to: float = PAVILION.x - 0.75 if north else fence_z(PICKETS) - 0.45
		kit.picket_fence(Vector2(PICKETS, fence_from), Vector2(PICKETS, fence_to), LAWN_Y, 0.6, paint, stone)
		# The bed, its front edge waving in and out.
		var bed_to: float = minf(run.y, SOUTH - 0.6)
		var line := PackedVector2Array()
		var steps := 24
		for k in steps + 1:
			var z := lerpf(run.x, bed_to, float(k) / steps)
			line.append(Vector2(FRONT - 1.75 - 0.22 * sin(z * 1.9), z))
		var earth := PackedVector2Array()
		for k in steps:
			earth.append_array([line[k], line[k + 1], Vector2(FRONT, line[k + 1].y), line[k], Vector2(FRONT, line[k + 1].y), Vector2(FRONT, line[k].y)])
		w._ground(earth, LAWN_Y + 0.012, soil)
		var z: float = run.x + 0.55
		var k := 0
		while z < bed_to - 0.4:
			var front := FRONT - 1.42 - 0.2 * sin(z * 1.9)
			# Along the edge clipped balls, green and yellow-green; behind them the taller reds.
			var radius := random.randf_range(0.26, 0.38)
			(bright if k % 4 == 1 else greens).append([Vector3(front, LAWN_Y + radius * 0.72, z), radius])
			if k % 3 == 0:
				for j in 3:
					ti.append([Vector3(FRONT - 0.75 + random.randf_range(-0.2, 0.15), LAWN_Y, z + 0.3 * j - 0.2), random.randf_range(0.8, 1.15)])
			elif k % 3 == 1:
				var tall := random.randf_range(0.42, 0.54)
				(reds if k % 2 else greens).append([Vector3(FRONT - 0.62, LAWN_Y + tall * 0.95, z), tall])
			else:
				reds.append([Vector3(FRONT - 0.66, LAWN_Y + 0.42, z), 0.44])
			for j in 3:
				covers.append(Vector3(front - 0.32 + random.randf_range(-0.1, 0.1), LAWN_Y, z + j * 0.26))
			z += 0.8
			k += 1
		# On the strip before the fence: bollards, clumps of spider lilies, grass at the kerb's foot.
		z = kerb_from + 1.0
		while z < kerb_to - 0.6:
			tufts.append(Vector3(random.randf_range(GARDEN.x + 0.2, PICKETS + 0.25), LAWN_Y, z))
			tufts.append(Vector3(random.randf_range(PICKETS + 0.3, FRONT - 2.2), LAWN_Y, z))
			tufts.append(Vector3(GARDEN.x + 0.17, LAWN_Y, z + random.randf_range(-0.2, 0.2)))
			z += 0.34
	for at in [94.4, 100.2, 115.4, 120.2]:
		kit.bollard(Vector3(-161.35, LAWN_Y, at))
	for at in [96.2, 99.1, 114.9, 116.4, 121.2]:
		for j in 5:
			var a := TAU * j / 5.0
			lilies.append([Vector3(PICKETS - 0.42 + cos(a) * 0.16, LAWN_Y, float(at) + sin(a) * 0.36), 0.8 + 0.08 * (j % 3)])
	for at in URNS:
		_block(at.x - 0.27, at.x + 0.27, LAWN_Y - 0.1, LAWN_Y + 0.12, at.y - 0.27, at.y + 0.27, stone)
		_block(at.x - 0.2, at.x + 0.2, LAWN_Y + 0.12, LAWN_Y + 0.5, at.y - 0.2, at.y + 0.2, stone)
		_block(at.x - 0.25, at.x + 0.25, LAWN_Y + 0.5, LAWN_Y + 0.57, at.y - 0.25, at.y + 0.25, stone)
		kit.vase_urn(Vector3(at.x, LAWN_Y + 0.57, at.y), 0.66, stone)
		spikes.append([Vector3(at.x, LAWN_Y + 1.14, at.y), 0.85])
	for z in [92.2, 95.2]:
		_garden_bench(Vector3(-161.2, LAWN_Y, z))
	w._flush()
	kit.balls(greens, 7401)
	kit.balls(bright, 7402, Kit.LIME)
	kit.balls(reds, 7403, Kit.RED_TIPS)
	kit.ground_cover(covers, 7404, Kit.COVER_GREENS, 0.36)
	kit.tufts(tufts, 7405, 0, Vector2(0.3, 0.55))
	var copper: Array[Color] = [Color("341a1a"), Color("54262a"), Color("773534"), Color("8a3f38"), Color("9c4f44")]
	w._strap_bed(ti, 1.0, 1.15, 7406, copper)
	w._strap_bed(lilies, 1.15, 0.95, 7407)
	w._strap_bed(spikes, 1.2, 1.1, 7408)
	var palms := []
	for palm in [[91.2, 1.75], [95.0, 2.2], [99.4, 1.9], [115.7, 2.0], [119.4, 1.7], [123.2, 2.1]]:
		palms.append([Vector3(FRONT - 2.25, LAWN_Y, palm[0]), palm[1]])
	kit.young_palms(palms, 7409)
	# The young tree by the terrace.
	w._spreading_tree(Vector3(-159.75, LAWN_Y, 100.35), 3.9, 7410, w.SUNNY_GREENS)
	# Floodlights in the lawn, turned up at the walls.
	var black: Material = w.material("plain", Color("2a2c2e"))
	for z in [94.9, 100.9, 114.5, 120.5]:
		var at := Vector3(FRONT - 2.75, LAWN_Y, z)
		kit.piece(Vector3(0.16, 0.2, 0.26), at + Vector3(0, 0.12, 0), black, 0.0, 0.0)
		kit.piece(Vector3(0.03, 0.15, 0.21), at + Vector3(0.085, 0.13, 0), w.glow(Color("ffe2ac"), 0.05, 3.5))
		var light := SpotLight3D.new()
		light.light_color = Color("ffcf8a")
		light.light_energy = 5.0
		light.spot_range = 12.5
		light.spot_angle = 56.0
		light.spot_attenuation = 0.7
		light.rotation = Vector3(deg_to_rad(56.0), -PI / 2.0, 0)
		w._lamp(light, at + Vector3(-0.2, 0.3, 0))

## A white slatted garden bench facing the drive.
func _garden_bench(at: Vector3) -> void:
	var white: Material = w.material("plain", Color("f1f0ea"))
	for k in 4:
		kit.piece(Vector3(0.085, 0.03, 1.3), at + Vector3(-0.17 + k * 0.105, 0.43, 0), white)
	for k in 3:
		kit.piece(Vector3(0.025, 0.085, 1.3), at + Vector3(0.23 + k * 0.02, 0.56 + k * 0.125, 0), white)
	for end in [-0.58, 0.58]:
		kit.piece(Vector3(0.05, 0.43, 0.05), at + Vector3(-0.17, 0.215, end), white)
		kit.piece(Vector3(0.05, 0.88, 0.05), at + Vector3(0.24, 0.44, end), white)
		kit.piece(Vector3(0.45, 0.04, 0.05), at + Vector3(0.03, 0.63, end), white)
		kit.piece(Vector3(0.04, 0.2, 0.04), at + Vector3(-0.17, 0.53, end), white)

## The swan-neck lamps along the drive and in the garden, their necks turned a little along it, and the old
## square lanterns on posts by the terrace and in the garden.
func _lamps() -> void:
	for i in LAMPS.size():
		var at := LAMPS[i]
		var foot := WALK_Y if on_grounds(at.x, at.y) else LAWN_Y
		kit.swan_lamp(Vector3(at.x, foot, at.y), Vector3(-0.55, 0, 0.835 if at.y < CENTRE_Z else -0.835), 4.4, 4.0, 9.0)
	for i in LANTERNS.size():
		var at := LANTERNS[i]
		kit.lantern_post(Vector3(at.x, LAWN_Y, at.y), 3.2, 1.6, 7.0 if i in [1, 2] else 0.0)

# --- The lobby and the arcade -------------------------------------------------------------------

## The floors: the lobby's marble (large beige tiles, as in the photos) through the doors and
## across the corridor in front of it, the corridor's and the galleries' red tiles, and the
## courtyard's red tiles a little lower with the two steps down along its edges.
func _floors() -> void:
	var marble: Material = w.material("slab", Color("e9dcc6"))
	var red: Material = w.material("floor", Color("d8836a"))
	_block(FRONT, BACK, FLOOR_Y - 0.4, FLOOR_Y, PAVILION.x, PAVILION.y, marble)
	for z in DOORS:
		_block(PAVILION_FACE - 0.02, FRONT, FLOOR_Y - 0.4, FLOOR_Y, z - DOOR_W / 2.0, z + DOOR_W / 2.0, marble)
	_block(CORRIDOR, BACK, FLOOR_Y - 0.4, FLOOR_Y, NORTH_ROOMS, PAVILION.x, red)
	_block(CORRIDOR, BACK, FLOOR_Y - 0.4, FLOOR_Y, PAVILION.y, SOUTH_ROOMS, red)
	_block(BACK, THEATRE_X, FLOOR_Y - 0.4, FLOOR_Y, NORTH_ROOMS, NORTH_WING, red)
	_block(BACK, THEATRE_X, FLOOR_Y - 0.4, FLOOR_Y, SOUTH_WING, SOUTH_ROOMS, red)
	_block(BACK, THEATRE_X, YARD_Y - 0.3, YARD_Y, NORTH_WING, SOUTH_WING, red)
	var step := (FLOOR_Y - YARD_Y) / 2.0
	var edge: Material = w.material("concrete", Color("b7aea4"))
	_block(BACK, BACK + STEP_DOWN / 2.0, YARD_Y, FLOOR_Y - step, NORTH_WING, SOUTH_WING, red)
	_block(BACK + STEP_DOWN / 2.0, THEATRE_X, YARD_Y, FLOOR_Y - step - 0.004, NORTH_WING, NORTH_WING + STEP_DOWN / 2.0, red)
	_block(BACK + STEP_DOWN / 2.0, THEATRE_X, YARD_Y, FLOOR_Y - step - 0.004, SOUTH_WING - STEP_DOWN / 2.0, SOUTH_WING, red)
	# Grey concrete nosings on every step's edge, as in the courtyard photos.
	_block(BACK - 0.03, BACK + 0.05, FLOOR_Y - 0.06, FLOOR_Y + 0.004, NORTH_WING, SOUTH_WING, edge)
	_block(BACK + STEP_DOWN / 2.0 - 0.03, BACK + STEP_DOWN / 2.0 + 0.05, FLOOR_Y - step - 0.06, FLOOR_Y - step + 0.004, NORTH_WING + STEP_DOWN / 2.0, SOUTH_WING - STEP_DOWN / 2.0, edge)
	for z in [NORTH_WING, SOUTH_WING]:
		var out := 1.0 if z == NORTH_WING else -1.0
		_block(BACK, THEATRE_X, FLOOR_Y - 0.06, FLOOR_Y + 0.004, z - out * 0.03, z + out * 0.05, edge)
		_block(BACK + STEP_DOWN / 2.0, THEATRE_X, FLOOR_Y - step - 0.06, FLOOR_Y - step + 0.002, z + out * (STEP_DOWN / 2.0 - 0.03), z + out * (STEP_DOWN / 2.0 + 0.05), edge)

## The lobby: the front wall's inside, with the tall pale wood door leaves folded back between
## the doors and an iron lantern on each, a beam over them; maroon skirting on the side walls;
## the bust of Juan D. Nepomuceno on its travertine pedestal with the gold plaque, the glass case
## beside it, the display boards; the corridor's ceiling over its back.
func _lobby() -> void:
	var wood: Material = w.material("wood", Color("e2b47e"))
	var dark_wood: Material = w.material("plain", Color("4a2f22"))
	var cream: Material = w.material("stucco", Color("f1e6c6"))
	var maroon: Material = w.material("plain", Color("6e2a26"))
	var iron: Material = w.material("plain", Color("1d1d1d"))
	# The front wall's inside goes with the front's fade group: facing east from inside, it stands
	# behind the student, in front of the cut's slant near the floor.
	w._flush()
	var building: Node3D = w.root
	w.root = _front_node
	var edges := [PAVILION.x]
	for z in DOORS:
		edges.append(z - DOOR_W / 2.0)
		edges.append(z + DOOR_W / 2.0)
	edges.append(PAVILION.y)
	for i in range(0, edges.size(), 2):
		var z0: float = edges[i]
		var z1: float = edges[i + 1]
		_block(FRONT, FRONT + 0.07, FLOOR_Y, FLOOR_Y + 3.4, z0, z1, wood)
		_block(FRONT, FRONT + 0.09, FLOOR_Y, FLOOR_Y + 0.16, z0, z1, dark_wood)
		# The leaves' joints, and a lantern on each run of panels.
		var joints := maxi(1, roundi((z1 - z0) / 0.55))
		for k in range(1, joints):
			_block(FRONT + 0.07, FRONT + 0.085, FLOOR_Y + 0.16, FLOOR_Y + 3.4, z0 + (z1 - z0) * k / joints - 0.01, z0 + (z1 - z0) * k / joints + 0.01, dark_wood)
		var mid := (z0 + z1) / 2.0
		_block(FRONT + 0.07, FRONT + 0.32, FLOOR_Y + 1.95, FLOOR_Y + 2.45, mid - 0.13, mid + 0.13, iron)
		_block(FRONT + 0.1, FRONT + 0.3, FLOOR_Y + 2.0, FLOOR_Y + 2.38, mid - 0.09, mid + 0.09, w.glow(Color("f2d8a4"), 0.25, 1.6))
	for z in DOORS:
		_block(FRONT, FRONT + 0.12, FLOOR_Y, FLOOR_Y + DOOR_H, z - DOOR_W / 2.0, z - DOOR_W / 2.0 + 0.1, dark_wood)
		_block(FRONT, FRONT + 0.12, FLOOR_Y, FLOOR_Y + DOOR_H, z + DOOR_W / 2.0 - 0.1, z + DOOR_W / 2.0, dark_wood)
	_block(FRONT, FRONT + 0.55, FLOOR_Y + 3.4, FLOOR_Y + 3.95, PAVILION.x, PAVILION.y, cream)
	w._flush()
	w.root = building
	# Maroon skirting along the lobby's side walls and the corridor's room walls.
	for z in [PAVILION.x, PAVILION.y]:
		var out := 1.0 if z == PAVILION.x else -1.0
		_block(FRONT, CORRIDOR, FLOOR_Y, FLOOR_Y + 0.15, z, z + out * 0.03, maroon)
	for span in [Vector2(NORTH_ROOMS, PAVILION.x), Vector2(PAVILION.y, SOUTH_ROOMS)]:
		_block(CORRIDOR, CORRIDOR + 0.03, FLOOR_Y, FLOOR_Y + 0.15, span.x, span.y, maroon)
	# The corridor's ceiling: the upper floor's slab over it, white underneath.
	_block(CORRIDOR, BACK + 0.25, UPPER_Y - 0.32, UPPER_Y, NORTH_ROOMS, SOUTH_ROOMS, w.material("stucco", Color("f4f1e8")))
	# The bust: a travertine pedestal with a dark wood cap and the gold plaque, the bronze bust.
	var travertine: Material = w.material("stone", Color("e7cfae"))
	var bronze: Material = w.material("plain", Color("3d3a33"))
	_block(BUST.x - 0.31, BUST.x + 0.31, FLOOR_Y, FLOOR_Y + 1.25, BUST.y - 0.31, BUST.y + 0.31, travertine)
	_block(BUST.x - 0.36, BUST.x + 0.36, FLOOR_Y + 1.25, FLOOR_Y + 1.33, BUST.y - 0.36, BUST.y + 0.36, dark_wood)
	_block(BUST.x - 0.33, BUST.x - 0.31, FLOOR_Y + 0.75, FLOOR_Y + 1.1, BUST.y - 0.2, BUST.y + 0.2, w.glow(Color("c9a64a"), 0.0, 0.0))
	_block(BUST.x - 0.2, BUST.x + 0.2, FLOOR_Y + 1.33, FLOOR_Y + 1.45, BUST.y - 0.22, BUST.y + 0.22, bronze)
	_block(BUST.x - 0.16, BUST.x + 0.16, FLOOR_Y + 1.45, FLOOR_Y + 1.72, BUST.y - 0.3, BUST.y + 0.3, bronze)
	var head := SphereMesh.new()
	head.radius = 0.15
	head.height = 0.36
	head.radial_segments = 12
	head.rings = 6
	w._mesh(head, Vector3(BUST.x, FLOOR_Y + 1.9, BUST.y), bronze)
	# The glass case beside it, on a dark base, with a model in green inside.
	_block(CASE.position.x, CASE.end.x, FLOOR_Y, FLOOR_Y + 0.85, CASE.position.y, CASE.end.y, dark_wood)
	_block(CASE.position.x + 0.05, CASE.end.x - 0.05, FLOOR_Y + 0.85, FLOOR_Y + 0.92, CASE.position.y + 0.05, CASE.end.y - 0.05, w.material("plain", Color("4f7a3e")))
	_block(CASE.position.x, CASE.end.x, FLOOR_Y + 0.85, FLOOR_Y + 1.35, CASE.position.y, CASE.end.y, w.material("glass", Color("cfe0dc")))
	# The display boards: a dark green base and a printed panel of photos and text.
	var board_base: Material = w.material("plain", Color("23392f"))
	var print: Material = w.material("plain", Color("e8e4dc"))
	for board in BOARDS:
		_block(board.position.x, board.end.x, FLOOR_Y, FLOOR_Y + 0.95, board.position.y, board.end.y, board_base)
		_block(board.position.x, board.end.x, FLOOR_Y + 0.95, FLOOR_Y + 2.45, board.position.y + 0.05, board.end.y - 0.05, print)
		_block(board.position.x - 0.03, board.end.x + 0.03, FLOOR_Y + 2.45, FLOOR_Y + 2.52, board.position.y, board.end.y, board_base)
	var title: Label3D = w.panel("HOW HOLY ANGEL U. GOT ITS NAME", Vector3(-152.4, FLOOR_Y + 2.25, BOARDS[0].end.y + 0.01), 3.4, 0.22, Color("2a2a2a"))
	title.double_sided = false
	var other: Label3D = w.panel("FR. PEDRO P. SANTOS", Vector3(-154.3, FLOOR_Y + 2.25, BOARDS[1].position.y - 0.01), 2.2, 0.22, Color("2a2a2a"))
	other.rotation.y = PI
	other.double_sided = false

## The back arcade onto the courtyard: yellow marbled columns on dark bases under a beam with a
## curved haunch either side of each (the arches in the photos), wide open on the lobby's axis, and
## the iron lantern hanging in the middle.
func _arcade() -> void:
	var marbled: Material = w.material("stucco", Color("dcb94e"))
	var dark: Material = w.material("plain", Color("26231f"))
	var cream: Material = w.material("stucco", Color("f1e6c6"))
	for z in ARCADE:
		_cylinder(0.3, 0.3, 0.3, Vector3(BACK, FLOOR_Y + 0.15, z), dark, 14)
		_cylinder(0.2, 0.22, 3.25, Vector3(BACK, FLOOR_Y + 0.3 + 1.625, z), marbled, 14)
		_block(BACK - 0.3, BACK + 0.3, FLOOR_Y + 3.55, FLOOR_Y + 3.7, z - 0.3, z + 0.3, cream)
	_block(BACK - 0.3, BACK + 0.3, FLOOR_Y + 3.7, UPPER_Y - 0.3, NORTH_WING, SOUTH_WING, cream)
	# The haunches: stepped quarter-curves from each column's head along the beam.
	var bays := [[NORTH_WING, ARCADE[0]]]
	for i in ARCADE.size() - 1:
		if ARCADE[i + 1] - ARCADE[i] < 4.0:
			bays.append([ARCADE[i], ARCADE[i + 1]])
	bays.append([ARCADE[-1], SOUTH_WING])
	for bay in bays:
		var z0: float = bay[0]
		var z1: float = bay[1]
		for k in 3:
			var reach: float = [0.75, 0.45, 0.22][k]
			var drop: float = [0.18, 0.42, 0.7][k]
			_block(BACK - 0.26, BACK + 0.26, FLOOR_Y + 3.7 - drop, FLOOR_Y + 3.7, z0, z0 + reach, cream)
			_block(BACK - 0.26, BACK + 0.26, FLOOR_Y + 3.7 - drop, FLOOR_Y + 3.7, z1 - reach, z1, cream)
	# The lantern hanging on its chain in the open middle.
	w.rod(Vector3(BACK - 0.9, UPPER_Y - 0.32, CENTRE_Z), Vector3(BACK - 0.9, FLOOR_Y + 3.2, CENTRE_Z), 0.015, Color("1d1d1d"))
	_block(BACK - 1.12, BACK - 0.68, FLOOR_Y + 2.45, FLOOR_Y + 3.2, CENTRE_Z - 0.22, CENTRE_Z + 0.22, w.material("plain", Color("1d1d1d")))
	_block(BACK - 1.06, BACK - 0.74, FLOOR_Y + 2.52, FLOOR_Y + 3.1, CENTRE_Z - 0.16, CENTRE_Z + 0.16, w.glow(Color("f2d8a4"), 0.25, 1.8))

## The inside's daylight fill, on at every hour while the student is inside (the gym's way); the
## lamps above are the night's.
func _inside_lights(parent: Node3D) -> void:
	var lights := Node3D.new()
	lights.name = LIGHTS_GROUP
	lights.visible = false
	parent.add_child(lights)
	var spots: Array[Vector3] = [Vector3(-152.6, 4.6, CENTRE_Z), Vector3(-152.6, 8.6, CENTRE_Z)]
	var z := NORTH_ROOMS + 2.0
	while z < SOUTH_ROOMS:
		spots.append(Vector3(-147.5, 3.9, z))
		z += 6.0
	# The lamps hung under the courtyard's glass roof (the dusk photo), wider and softer.
	var yard: Array[Vector3] = [Vector3(-136.0, 7.5, 103.5), Vector3(-136.0, 7.5, 111.9), Vector3(-120.0, 7.5, 103.5), Vector3(-120.0, 7.5, 111.9)]
	for at in yard:
		var lamp := OmniLight3D.new()
		lamp.light_color = Color("ffe9c8")
		lamp.light_energy = 0.7
		lamp.omni_range = 13.0
		lamp.omni_attenuation = 1.1
		lamp.position = at
		lights.add_child(lamp)
	for at in spots:
		var light := OmniLight3D.new()
		light.light_color = Color("fff1dc")
		light.light_energy = 0.8
		light.omni_range = 8.0
		light.omni_attenuation = 1.2
		light.position = at
		lights.add_child(light)

# --- The courtyard ------------------------------------------------------------------------------

## A flat-topped prism from y0 to y1 over a convex outline (xz, either winding): its top and its
## sides (the bottom is never seen).
func _prism(outline: PackedVector2Array, y0: float, y1: float, made: Material) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centre := Vector2.ZERO
	for p in outline:
		centre += p
	centre /= outline.size()
	var n := outline.size()
	for i in n:
		var a := outline[i]
		var b := outline[(i + 1) % n]
		# Each triangle and quad is wound to face out (up for the top), whatever the outline's order.
		var outward := Vector3(b.y - a.y, 0.0, a.x - b.x).normalized()
		if outward.dot(Vector3((a.x + b.x) / 2.0 - centre.x, 0.0, (a.y + b.y) / 2.0 - centre.y)) < 0.0:
			outward = -outward
		var top: Array[Vector3] = [Vector3(centre.x, y1, centre.y), Vector3(a.x, y1, a.y), Vector3(b.x, y1, b.y)]
		if (top[1] - top[0]).cross(top[2] - top[0]).y > 0.0:
			top = [top[0], top[2], top[1]]
		for v in top:
			tool.set_normal(Vector3.UP)
			tool.add_vertex(v)
		var quad: Array[Vector3] = [Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y)]
		if (quad[1] - quad[0]).cross(quad[2] - quad[0]).dot(outward) > 0.0:
			quad = [quad[1], quad[0], quad[3], quad[2]]
		for k in [0, 1, 2, 0, 2, 3]:
			tool.set_normal(outward)
			tool.add_vertex(quad[k])
	w._mesh(w.commit(tool), Vector3.ZERO, made)

## The stage's outline grown by `grow` (its steps): the curved front, square ends, the theatre.
func _stage_outline(grow: float) -> PackedVector2Array:
	var r := STAGE_R + grow
	var half := STAGE_HALF + grow
	var points := PackedVector2Array()
	points.append(Vector2(THEATRE_X, CENTRE_Z - half))
	var segments := 24
	for i in segments + 1:
		var z := CENTRE_Z - half + 2.0 * half * i / segments
		points.append(Vector2(STAGE_CENTRE.x - sqrt(r * r - (z - CENTRE_Z) * (z - CENTRE_Z)), z))
	points.append(Vector2(THEATRE_X, CENTRE_Z + half))
	return points

## The tiles' grey bands and the ring before the stage, a few millimetres proud.
func _yard_floor() -> void:
	var grey: Material = w.material("concrete", Color("9c968e"))
	var y := YARD_Y + 0.006
	for z in BANDS_Z:
		var east := STAGE_CENTRE.x - sqrt(pow(STAGE_R + STAGE_TREAD * STAGE_STEPS, 2.0) - pow(z - CENTRE_Z, 2.0))
		w.box(Vector3(east - BACK - STEP_DOWN, 0.012, 0.3), Vector3((BACK + STEP_DOWN + east) / 2.0, y, z), grey)
	for x in BANDS_X:
		w.box(Vector3(0.3, 0.012, SOUTH_WING - NORTH_WING - 2.0 * STEP_DOWN), Vector3(x, y, CENTRE_Z), grey)
	var segments := 48
	for i in segments:
		var a := TAU * (i + 0.5) / segments
		var length := TAU * RING_R / segments + 0.02
		w.box(Vector3(0.35, 0.012, length), Vector3(RING.x + cos(a) * RING_R, y + 0.001, RING.y + sin(a) * RING_R), grey, -a)

## The stage: pale terrazzo, its top and the two steps below it curving round its front, a grey
## nosing on each edge.
func _stage() -> void:
	var terrazzo: Material = w.material("concrete", Color("cfcac2"))
	var rise := (STAGE_Y - YARD_Y) / STAGE_STEPS
	for k in STAGE_STEPS:
		# k 0 the stage itself, then the steps outwards.
		_prism(_stage_outline(STAGE_TREAD * k), YARD_Y - 0.05, STAGE_Y - rise * k, terrazzo)
	var nosing: Material = w.material("plain", Color("8d8984"))
	for k in STAGE_STEPS:
		var outline := _stage_outline(STAGE_TREAD * k)
		var top := STAGE_Y - rise * k
		for i in range(1, outline.size() - 2):
			var a := outline[i]
			var b := outline[i + 1]
			var mid := (a + b) / 2.0
			w.box(Vector3(0.06, 0.04, a.distance_to(b) + 0.01), Vector3(mid.x - 0.02, top - 0.015, mid.y), nosing, atan2(b.x - a.x, b.y - a.y))

## The theatre's front over the stage: three tall arches of dark glass between grey marbled
## columns, the ornate door in the middle one, a cornice, the frieze with LAUS DEO SEMPER between
## 1933 and 1953, and the dark green swags with their tassels.
func _theatre_front() -> void:
	var x := THEATRE_X
	var glass: Material = w.material("glass", Color("2a3036"))
	var trim: Material = w.material("stucco", TRIM)
	var marble: Material = w.material("stone", Color("bdbab3"))
	var dark: Material = w.material("plain", Color("26231f"))
	var arch_w := 4.2
	var spring := STAGE_Y + 3.6
	for z in [CENTRE_Z - 5.0, CENTRE_Z, CENTRE_Z + 5.0]:
		_block(x - 0.02, x + 0.01, STAGE_Y, spring, z - arch_w / 2.0, z + arch_w / 2.0, glass)
		var head := _cylinder(arch_w / 2.0, arch_w / 2.0, 0.03, Vector3(x - 0.005, spring, z), glass, 20)
		head.rotation = Vector3(0, 0, PI / 2.0)
		# The arch's white surround: jambs and a ring of blocks round its head.
		for side in [-1.0, 1.0]:
			_block(x - 0.08, x + 0.01, STAGE_Y, spring, z + side * (arch_w / 2.0), z + side * (arch_w / 2.0 + 0.18), trim)
		for i in 9:
			var a := PI * (i + 0.5) / 9.0
			w.box(Vector3(0.08, 0.2, 0.48), Vector3(x - 0.04, spring + sin(a) * (arch_w / 2.0 + 0.09), z - cos(a) * (arch_w / 2.0 + 0.09)), trim, 0.0, -(PI / 2.0 - a))
		# Mullions in the glass.
		for k in [-1.0, 1.0]:
			_block(x - 0.05, x + 0.01, STAGE_Y, spring + arch_w / 2.0 * 0.8, z + k * arch_w / 6.0 - 0.03, z + k * arch_w / 6.0 + 0.03, dark)
		_block(x - 0.05, x + 0.01, STAGE_Y + 2.6, STAGE_Y + 2.66, z - arch_w / 2.0, z + arch_w / 2.0, dark)
	# The ornate door in the middle arch: a grey stone surround with a small pediment, dark leaves.
	_block(x - 0.12, x + 0.01, STAGE_Y, STAGE_Y + 2.7, CENTRE_Z - 1.15, CENTRE_Z + 1.15, marble)
	_block(x - 0.14, x + 0.01, STAGE_Y, STAGE_Y + 2.45, CENTRE_Z - 0.85, CENTRE_Z + 0.85, w.material("plain", Color("3b2a22")))
	_gable(x - 0.16, x + 0.01, CENTRE_Z - 1.3, CENTRE_Z + 1.3, STAGE_Y + 2.7, STAGE_Y + 3.25, marble)
	# The grey marbled columns between and beside the arches, with dark bases and white capitals.
	for z in [CENTRE_Z - 7.6, CENTRE_Z - 2.5, CENTRE_Z + 2.5, CENTRE_Z + 7.6]:
		_cylinder(0.34, 0.34, 0.35, Vector3(x - 0.4, STAGE_Y + 0.175, z), dark, 14)
		_cylinder(0.25, 0.27, 5.0, Vector3(x - 0.4, STAGE_Y + 0.35 + 2.5, z), marble, 14)
		_block(x - 0.75, x - 0.05, STAGE_Y + 5.35, STAGE_Y + 5.55, z - 0.35, z + 0.35, trim)
	# The cornice over the arches and the frieze.
	_block(x - 0.45, x + 0.01, STAGE_Y + 5.55, STAGE_Y + 5.85, STAGE.position.y - 0.3, STAGE.end.y + 0.3, trim)
	_block(x - 0.3, x + 0.01, STAGE_Y + 5.85, STAGE_Y + 6.0, STAGE.position.y - 0.2, STAGE.end.y + 0.2, trim)
	_block(x - 0.08, x + 0.01, STAGE_Y + 6.0, STAGE_Y + 8.9, STAGE.position.y - 0.6, STAGE.end.y + 0.6, w.material("stucco", Color("f1e9cf")))
	_block(x - 0.35, x + 0.01, STAGE_Y + 8.9, STAGE_Y + 9.2, STAGE.position.y - 0.7, STAGE.end.y + 0.7, trim)
	var ink := Color("2b2620")
	_west_label("LAUS DEO SEMPER", Vector3(x - 0.1, STAGE_Y + 6.9, CENTRE_Z), 6.4, 0.75, ink)
	_west_label("1933", Vector3(x - 0.1, STAGE_Y + 6.75, CENTRE_Z - 6.2), 1.6, 0.6, ink)
	_west_label("1953", Vector3(x - 0.1, STAGE_Y + 6.75, CENTRE_Z + 6.2), 1.6, 0.6, ink)
	# The swags: dark green rope hanging in festoons along the frieze's top, a tassel at each knot.
	var rope := Color("2f4d34")
	var knots: Array[float] = [CENTRE_Z - 7.6, CENTRE_Z - 3.8, CENTRE_Z, CENTRE_Z + 3.8, CENTRE_Z + 7.6]
	var top := STAGE_Y + 8.6
	for i in knots.size() - 1:
		var z0: float = knots[i]
		var z1: float = knots[i + 1]
		var previous := Vector3(x - 0.14, top, z0)
		for k in range(1, 9):
			var t := k / 8.0
			var at := Vector3(x - 0.14, top - 0.75 * 4.0 * t * (1.0 - t), lerpf(z0, z1, t))
			w.rod(previous, at, 0.06, rope)
			previous = at
	for z in knots:
		w.rod(Vector3(x - 0.14, top, z), Vector3(x - 0.14, top - 1.1, z), 0.07, rope)
		w.box(Vector3(0.14, 0.3, 0.14), Vector3(x - 0.14, top - 1.25, z), w.material("plain", rope))

## The galleries along the north and south wings on both floors: square white posts at the
## courtyard edge, the upper floor's slab with its low parapet and iron rail, the white
## corrugated roofs sloping down to the courtyard, and on the rooms' walls teal doors, windows and
## breeze-block panels.
func _galleries() -> void:
	var white: Material = w.material("stucco", Color("f2eee3"))
	var slab: Material = w.material("stucco", Color("ece6d6"))
	var red: Material = w.material("floor", Color("d8836a"))
	var sheet: Material = w.material("ribbed", Color("e6e5df"))
	var iron := Color("2a2b2c")
	var teal: Material = w.material("plain", Color("2f7d7b"))
	var breeze: Material = w.material("stucco", Color("eee6cf"))
	var hole: Material = w.material("plain", Color("4b4237"))
	var building: Node3D = w.root
	for side in [-1.0, 1.0]:
		# side -1: the north gallery (rooms at NORTH_ROOMS, edge at NORTH_WING); 1: the south.
		var rooms: float = NORTH_ROOMS if side < 0.0 else SOUTH_ROOMS
		var edge: float = NORTH_WING if side < 0.0 else SOUTH_WING
		var inward: float = -side # from the rooms towards the courtyard
		var post_z := edge - inward * 0.15
		var x1 := THEATRE_X
		for post in gallery_posts():
			_block(post - 0.13, post + 0.13, FLOOR_Y, UPPER_Y - 0.5, post_z - 0.13, post_z + 0.13, white)
		# The upper floor, in its fade group: slab (red tiles on top, white beneath), its edge beam,
		# the low parapet with the iron rail along it (open at the stair's landing), the posts.
		w._flush()
		w.root = _group(building, UPPER_N if side < 0.0 else UPPER_S)
		_block(CORRIDOR, x1, UPPER_Y - 0.32, UPPER_Y - 0.01, rooms, edge, slab)
		_block(CORRIDOR, x1, UPPER_Y - 0.01, UPPER_Y, rooms, edge, red)
		_block(BACK, x1, UPPER_Y - 0.5, UPPER_Y, edge - inward * 0.02, edge + inward * 0.12, white)
		var landing: Rect2 = LANDINGS[0] if side < 0.0 else LANDINGS[1]
		for run in [Vector2(BACK, landing.position.x), Vector2(landing.end.x, x1)]:
			_block(run.x, run.y, UPPER_Y, UPPER_Y + 0.75, edge - inward * 0.14, edge + inward * 0.02, white)
			w.rod(Vector3(run.x, UPPER_Y + 1.05, edge - inward * 0.06), Vector3(run.y, UPPER_Y + 1.05, edge - inward * 0.06), 0.03, iron)
			var x: float = run.x + 0.3
			while x < run.y - 0.1:
				w.rod(Vector3(x, UPPER_Y + 0.75, edge - inward * 0.06), Vector3(x, UPPER_Y + 1.05, edge - inward * 0.06), 0.015, iron)
				x += 0.6
		for post in gallery_posts():
			_block(post - 0.1, post + 0.1, UPPER_Y + 0.75, 8.7, post_z - 0.1, post_z + 0.1, white)
		# The roof over the upper gallery, in its own: white corrugated sheet from the rooms' wall
		# down past the edge.
		w._flush()
		w.root = _group(building, ROOF_N if side < 0.0 else ROOF_S)
		var reach := absf(edge - rooms) + 0.9
		var drop := 1.0
		var tilt := atan2(drop, reach)
		w.box(Vector3(x1 - BACK + 0.4, 0.08, reach / cos(tilt) + 0.1), Vector3((BACK + x1) / 2.0, 9.25 - drop / 2.0, rooms + inward * reach / 2.0), sheet, 0.0, -inward * tilt)
		_block(BACK - 0.2, x1, 8.55, 8.75, edge + inward * 0.85, edge + inward * 0.95, white)
		w._flush()
		w.root = building
		# The rooms' wall: on each floor, every other bay a teal door, a window and a breeze-block panel.
		var normal := Vector3(0, 0, inward)
		var face := rooms + inward * 0.005
		var bay := CORRIDOR + 2.2
		while bay < x1 - 1.2:
			for floor_y in [FLOOR_Y, UPPER_Y]:
				if floor_y == FLOOR_Y and bay > PASSAGE.x - 1.6 and bay < PASSAGE.y + 1.6:
					continue
				_block(bay - 0.5, bay + 0.5, floor_y, floor_y + 2.15, face, face + inward * 0.04, teal)
				_block(bay - 0.6, bay + 0.6, floor_y + 2.15, floor_y + 2.25, face, face + inward * 0.06, white)
				_window(Vector3(bay + 1.45, floor_y + 1.6, rooms), 1.0, 1.1, normal, false, 1, TRIM)
				_block(bay - 1.55, bay - 0.85, floor_y + 1.2, floor_y + 2.1, face, face + inward * 0.03, breeze)
				for i in 3:
					for j in 3:
						var hx := bay - 1.43 + i * 0.22
						var hy: float = floor_y + 1.33 + j * 0.28
						_block(hx - 0.06, hx + 0.06, hy - 0.08, hy + 0.08, face + inward * 0.03, face + inward * 0.035, hole)
			bay += POST_STEP * 2.0
	# The upper corridor along the front block's back over the arcade: its parapet and rail.
	_block(BACK - 0.14, BACK + 0.02, UPPER_Y, UPPER_Y + 0.75, NORTH_WING, SOUTH_WING, white)
	w.rod(Vector3(BACK - 0.06, UPPER_Y + 1.05, NORTH_WING), Vector3(BACK - 0.06, UPPER_Y + 1.05, SOUTH_WING), 0.03, iron)

## The passage from the Student Center's courtyard gate: the ramp up through the north wing, red
## tiles, an iron handrail along its east wall.
func _passage() -> void:
	var red: Material = w.material("floor", Color("d8836a"))
	var length := NORTH_ROOMS - NORTH
	var rise := FLOOR_Y - ARCADE_FLOOR
	var tilt := atan2(rise, length)
	var width := PASSAGE.y - PASSAGE.x
	var mid := (PASSAGE.x + PASSAGE.y) / 2.0
	w.box(Vector3(width, 0.3, length / cos(tilt)), Vector3(mid, (ARCADE_FLOOR + FLOOR_Y) / 2.0 - 0.15, (NORTH + NORTH_ROOMS) / 2.0), red, 0.0, -tilt)
	_block(PASSAGE.x, PASSAGE.y, ARCADE_FLOOR - 0.3, ARCADE_FLOOR, GATE_PASSAGE.position.y, NORTH, red)
	var rail_x := PASSAGE.y - 0.12
	var iron := Color("2a2b2c")
	w.rod(Vector3(rail_x, ARCADE_FLOOR + 0.9, NORTH + 0.3), Vector3(rail_x, FLOOR_Y + 0.9, NORTH_ROOMS - 0.2), 0.03, iron)
	for t in [0.05, 0.5, 0.95]:
		var z := lerpf(NORTH + 0.3, NORTH_ROOMS - 0.2, t)
		var y := lerpf(ARCADE_FLOOR, FLOOR_Y, (z - NORTH) / length)
		w.rod(Vector3(rail_x, y + 0.9, z), Vector3(rail_x + 0.1, y + 0.9, z), 0.02, iron)

## The lattice masts from the tiles up to the glass roof: four corner tubes, a zigzag of braces on
## each face, and vines climbing them.
func _masts() -> void:
	var steel := Color("6d7377")
	var colours: Array[Color] = [Color("27412a"), Color("2f5331"), Color("3e6a3b"), Color("557f45"), Color("6e9552")]
	var seed_value := 4100
	for mast in MASTS:
		var h := 0.2
		var corners: Array[Vector2] = [Vector2(-h, -h), Vector2(h, -h), Vector2(h, h), Vector2(-h, h)]
		for c in corners:
			w.rod(Vector3(mast.x + c.x, YARD_Y, mast.y + c.y), Vector3(mast.x + c.x, GLASS_Y - 0.6, mast.y + c.y), 0.035, steel)
		var y := YARD_Y + 0.3
		var k := 0
		while y < GLASS_Y - 1.4:
			for i in 4:
				var a: Vector2 = corners[i]
				var b: Vector2 = corners[(i + 1) % 4]
				var lo: Vector2 = a if k % 2 == 0 else b
				var hi: Vector2 = b if k % 2 == 0 else a
				w.rod(Vector3(mast.x + lo.x, y, mast.y + lo.y), Vector3(mast.x + hi.x, y + 0.8, mast.y + hi.y), 0.018, steel)
			y += 0.8
			k += 1
		_block(mast.x - 0.32, mast.x + 0.32, YARD_Y, YARD_Y + 0.2, mast.y - 0.32, mast.y + 0.32, w.material("concrete", Color("a9a49c")))
		# The vines: narrow leaf cards up the mast, more of them higher up.
		var random := RandomNumberGenerator.new()
		random.seed = seed_value
		var vine: Material = w._leaf_material(seed_value, Vector3(mast.x, 7.0, mast.y), colours, true)
		var card: ArrayMesh = w._cards(0.9, 2.4, -1.2, 2)
		var vy := YARD_Y + 2.2
		while vy < GLASS_Y - 0.6:
			var leaf: MeshInstance3D = w._mesh(card, Vector3(mast.x + random.randf_range(-0.25, 0.25), vy, mast.y + random.randf_range(-0.25, 0.25)), vine, random.randf() * PI)
			leaf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
			vy += random.randf_range(0.9, 1.5)
		seed_value += 7

## The trees in their round planters by the lobby's arcade, the bins and the potted plants.
func _yard_props() -> void:
	var planter: Material = w.material("concrete", Color("8f8a83"))
	var seed_value := 4300
	for at in TREES:
		_cylinder(PLANTER_R, PLANTER_R, 0.5, Vector3(at.x, YARD_Y + 0.25, at.y), planter, 20)
		_cylinder(PLANTER_R - 0.12, PLANTER_R - 0.12, 0.02, Vector3(at.x, YARD_Y + 0.5, at.y), w.material("dirt", Color("5b4636")), 20)
		w._tree(Vector3(at.x, YARD_Y + 0.5, at.y), 7.2, seed_value)
		w._shrub(Vector3(at.x + 0.5, YARD_Y + 0.5, at.y - 0.3), 0.7, seed_value + 1)
		seed_value += 11
	var colours: Array[Color] = [Color("2f6b3c"), Color("2e4f8f"), Color("d9b52f")]
	for bin in BINS:
		for i in 3:
			var x := bin.position.x + 0.25 + i * 0.5
			_block(x - 0.21, x + 0.21, YARD_Y, YARD_Y + 0.85, bin.position.y + 0.04, bin.end.y - 0.04, w.material("plain", colours[i]))
			_block(x - 0.23, x + 0.23, YARD_Y + 0.85, YARD_Y + 0.92, bin.position.y + 0.02, bin.end.y - 0.02, w.material("plain", colours[i].darkened(0.25)))
	var terracotta: Material = w.material("plain", Color("9c5e44"))
	for at in POTS:
		_cylinder(0.3, 0.22, 0.5, Vector3(at.x, YARD_Y + 0.25, at.y), terracotta, 10)
		w._shrub(Vector3(at.x, YARD_Y + 0.45, at.y), 0.8, seed_value)
		seed_value += 5

## The glass roof over the courtyard on its steel trusses (spanning north to south), purlins along
## it, the glass (casting no shadow: the light comes through; the steel's lattice shadow stays),
## and the vines spilling over its west edge.
func _glass_roof() -> void:
	var steel: Material = w.material("plain", Color("7a8084"))
	var z0 := NORTH_WING - 0.6
	var z1 := SOUTH_WING + 0.6
	var x0 := BACK - 0.4
	var x1 := THEATRE_X
	var x := x0 + 0.1
	while x < x1:
		_block(x - 0.07, x + 0.07, GLASS_Y - 0.08, GLASS_Y + 0.06, z0, z1, steel)
		_block(x - 0.05, x + 0.05, GLASS_Y - 0.7, GLASS_Y - 0.6, z0 + 0.6, z1 - 0.6, steel)
		var z := z0 + 0.6
		var up := true
		while z < z1 - 1.0:
			w.rod(Vector3(x, GLASS_Y - 0.65 if up else GLASS_Y, z), Vector3(x, GLASS_Y if up else GLASS_Y - 0.65, z + 1.0), 0.025, Color("7a8084"))
			z += 1.0
			up = not up
		x += 4.5
	var purlin := z0
	while purlin <= z1 + 0.01:
		_block(x0, x1, GLASS_Y + 0.06, GLASS_Y + 0.14, purlin - 0.04, purlin + 0.04, steel)
		purlin += 1.7
	var panel := BoxMesh.new()
	panel.size = Vector3(x1 - x0, 0.02, z1 - z0)
	var glass: MeshInstance3D = w._mesh(panel, Vector3((x0 + x1) / 2.0, GLASS_Y + 0.16, (z0 + z1) / 2.0), w.material("glass", Color("c6d9e0")))
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The vines along the west edge, over the upper corridor (seen from the front over the roofs).
	var colours: Array[Color] = [Color("27412a"), Color("2f5331"), Color("3e6a3b"), Color("557f45"), Color("6e9552")]
	var vine: Material = w._leaf_material(4500, Vector3(x0, GLASS_Y - 1.5, CENTRE_Z), colours, true)
	var random := RandomNumberGenerator.new()
	random.seed = 4500
	var vz := z0 + 0.4
	while vz < z1:
		var length := random.randf_range(1.6, 3.4)
		var card: ArrayMesh = w._cards(1.1, length, -length, 2)
		var leaf: MeshInstance3D = w._mesh(card, Vector3(x0 + random.randf_range(0.0, 0.6), GLASS_Y + 0.1, vz), vine, random.randf() * PI)
		leaf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		vz += random.randf_range(0.9, 1.6)

# --- Upstairs -----------------------------------------------------------------------------------

## A sloped iron handrail at `height` over a stair's nosings along z, with a baluster every few
## steps, from its foot to its top.
func _stair_rail(stair: Array, z: float, height: float) -> void:
	var iron := Color("2a2b2c")
	var foot: float = stair[0]
	var top: float = stair[1]
	var y0: float = stair[4]
	var y1: float = stair[5]
	w.rod(Vector3(foot, y0 + height, z), Vector3(top, y1 + height, z), 0.03, iron)
	var steps := roundi((y1 - y0) / RISER)
	for k in range(0, steps + 1, 3):
		var t := float(k) / steps
		var x := lerpf(foot, top, t)
		var y := lerpf(y0, y1, t)
		w.rod(Vector3(x, y, z), Vector3(x, y + height, z), 0.015, iron)

## The three stairs: a solid block under each tread with a dark nosing, the rails; the courtyard
## stairs' landings across to the galleries, railed on their open sides.
func _stairs() -> void:
	var marble: Material = w.material("slab", Color("e9dcc6"))
	var terrazzo: Material = w.material("concrete", Color("cdc7be"))
	var red: Material = w.material("floor", Color("d8836a"))
	var white: Material = w.material("stucco", Color("f2eee3"))
	var nosing: Material = w.material("plain", Color("6f655f"))
	for i in STAIRS.size():
		var stair: Array = STAIRS[i]
		var foot: float = stair[0]
		var top: float = stair[1]
		var z0: float = stair[2]
		var z1: float = stair[3]
		var y0: float = stair[4]
		var y1: float = stair[5]
		var made: Material = marble if i == 0 else terrazzo
		var steps := roundi((y1 - y0) / RISER)
		var run := (top - foot) / steps
		for k in steps:
			var h := y0 + (y1 - y0) * (k + 1) / steps
			var xa := foot + run * k
			var xb := foot + run * (k + 1)
			_block(xa, xb, y0 - 0.05, h, z0, z1, made)
			_block(xa - 0.02 * signf(run), xa + 0.05 * signf(run), h - 0.03, h + 0.004, z0, z1, nosing)
		if i == 0:
			# The lobby's: against the north wall, its rail on the open (south) side.
			_stair_rail(stair, z1 - 0.05, 0.95)
		else:
			# The courtyard's: white side walls up to the rail's height along both sides.
			for z in [z0, z1]:
				_stair_rail(stair, z + (0.05 if z == z0 else -0.05), 0.95)
	for landing in LANDINGS:
		_block(landing.position.x, landing.end.x, YARD_Y - 0.05, UPPER_Y - 0.01, landing.position.y, landing.end.y, white)
		_block(landing.position.x, landing.end.x, UPPER_Y - 0.01, UPPER_Y, landing.position.y, landing.end.y, red)
		# Rails on its open sides: east, and the courtyard side beyond the stair.
		var iron := Color("2a2b2c")
		var x1 := landing.end.x - 0.05
		w.rod(Vector3(x1, UPPER_Y + 1.0, landing.position.y), Vector3(x1, UPPER_Y + 1.0, landing.end.y), 0.03, iron)
		for z in [landing.position.y + 0.1, (landing.position.y + landing.end.y) / 2.0, landing.end.y - 0.1]:
			w.rod(Vector3(x1, UPPER_Y, z), Vector3(x1, UPPER_Y + 1.0, z), 0.015, iron)
		var outer := landing.end.y - 0.05 if landing.position.y < CENTRE_Z else landing.position.y + 0.05
		w.rod(Vector3(landing.position.x, UPPER_Y + 1.0, outer), Vector3(x1, UPPER_Y + 1.0, outer), 0.03, iron)

## The lobby's mezzanine round the double-height void: its west arm along the front wall and its
## south arm along the south wall, marble on top and white beneath, an iron railing of balusters
## and a scroll band (the photos) along its edge to the void.
func _mezzanine() -> void:
	var marble: Material = w.material("slab", Color("e9dcc6"))
	var white: Material = w.material("stucco", Color("f4f1e8"))
	var west: Rect2 = UPPER[3]
	var south: Rect2 = UPPER[4]
	for arm in [west, south]:
		_block(arm.position.x, arm.end.x, UPPER_Y - 0.32, UPPER_Y - 0.01, arm.position.y, arm.end.y, white)
		_block(arm.position.x, arm.end.x, UPPER_Y - 0.01, UPPER_Y, arm.position.y, arm.end.y, marble)
	var iron := Color("1d1d1d")
	var edge_x := west.end.x - 0.05
	var edge_z := south.position.y + 0.05
	var lines := [[Vector3(edge_x, 0.0, STAIRS[0][3]), Vector3(edge_x, 0.0, edge_z)],
		[Vector3(edge_x, 0.0, edge_z), Vector3(CORRIDOR, 0.0, edge_z)]]
	for line in lines:
		var a: Vector3 = line[0]
		var b: Vector3 = line[1]
		for h in [UPPER_Y + 1.0, UPPER_Y + 0.88, UPPER_Y + 0.12]:
			w.rod(Vector3(a.x, h, a.z), Vector3(b.x, h, b.z), 0.025 if h > UPPER_Y + 0.95 else 0.012, iron)
		var length := a.distance_to(b)
		var count := maxi(2, floori(length / 0.14))
		for k in count + 1:
			var at := a.lerp(b, float(k) / count)
			w.rod(Vector3(at.x, UPPER_Y + 0.12, at.z), Vector3(at.x, UPPER_Y + 0.88, at.z), 0.008, iron)
