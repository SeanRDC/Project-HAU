# The Toyota Fortuner parked on campus (cars.gd): the second generation, sold in the Philippines from 2016, one of the
# commonest cars there. Drawn from its measurements (4.795 m long, 1.855 wide, 2.745 between the axles, tyres 265/60 R18)
# and from photos of it seen square from the side, the front and the back. car_kit.py explains the axes and the parts.
#
#   blender --background --factory-startup --python tools/blender/fortuner.py
# writes src/drafts/aps-godot/models/car_fortuner.glb and assets/drafts/3d/car_fortuner.blend; preview_car.py renders it.
import bpy
import math
import os
import sys
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from car_kit import *

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version = 0

BASE = 2.745            # between the axles
WHEEL = 0.383           # the tyres' radius
ARCH = 0.452            # the wheel openings'
NOSE, TAIL = -0.945, 3.85
car = Car("Fortuner", (NOSE + TAIL) / 2)

# --- The body's shape ------------------------------------------------------------------------------------------------
# Below the windows: half its width along it, how that falls away with the height over the belt line and towards the
# sill, the belt line itself with its kick up behind the rear door, the bonnet's middle line, the nose and the tail.
WIDE = curve((-0.95, 0.85), (-0.6, 0.875), (-0.2, 0.893), (0.4, 0.9), (1.5, 0.907), (2.5, 0.905), (3.1, 0.895), (3.5, 0.872), (3.85, 0.835))
BELT = curve((-0.9, 1.0), (-0.5, 1.095), (0.0, 1.165), (0.5, 1.2), (1.55, 1.24), (2.24, 1.283), (2.42, 1.33), (2.62, 1.39), (3.0, 1.383), (3.45, 1.355), (3.8, 1.33))
FALL = curve((-0.8, -0.034), (-0.7, -0.018), (-0.62, -0.002), (-0.52, -0.006), (-0.4, 0.0), (-0.28, -0.004), (-0.18, -0.012), (-0.15, -0.018), (-0.12, -0.033), (-0.06, -0.054), (0.0, -0.09), (0.05, -0.16))
HOOD = curve((-0.95, 1.0), (-0.86, 1.05), (-0.6, 1.135), (-0.25, 1.202), (0.22, 1.248), (0.45, 1.272), (0.62, 1.28))
CROSS = curve((0.0, 0.0), (0.35, 0.03), (0.55, 0.16), (0.7, 0.45), (0.8, 0.8), (0.88, 1.0))
NOSE_AT = curve((0.4, -0.84), (0.47, -0.895), (0.55, -0.94), (0.62, -0.945), (0.675, -0.925), (0.7, -0.905), (0.79, -0.91), (0.83, -0.905), (0.95, -0.885), (1.03, -0.86), (1.08, -0.82))
BUMPER = curve((0.0, 0.0), (0.3, 0.01), (0.5, 0.032), (0.65, 0.08), (0.75, 0.145), (0.82, 0.225), (0.88, 0.36), (0.95, 0.65))
LAMPS = curve((0.0, 0.0), (0.3, 0.015), (0.5, 0.05), (0.6, 0.09), (0.7, 0.19), (0.78, 0.34), (0.86, 0.62), (0.95, 1.05))
TAIL_AT = curve((0.45, 3.76), (0.52, 3.82), (0.6, 3.85), (0.68, 3.845), (0.725, 3.83), (0.765, 3.785), (0.95, 3.768), (1.1, 3.757), (1.22, 3.738), (1.36, 3.685), (1.45, 3.64))
HOLLOW = [(-0.43, 1.128), (0.43, 1.128), (0.315, 0.892), (-0.315, 0.892)]  # (for the number plate, in the tailgate)
TAIL_ROUND = curve((0.0, 0.0), (0.4, 0.015), (0.6, 0.05), (0.72, 0.1), (0.8, 0.17), (0.87, 0.3), (0.95, 0.55))
# The cabin: half its width by height, the windscreen, roof and back window on the middle line.
CABIN = curve((1.12, 0.853), (1.24, 0.82), (1.32, 0.792), (1.5, 0.724), (1.65, 0.658), (1.72, 0.618), (1.8, 0.57))
SCREEN = curve((1.12, 0.2), (1.29, 0.45), (1.474, 0.727), (1.65, 1.01), (1.717, 1.17), (1.77, 1.42))
ROOF = curve((0.9, 1.68), (1.24, 1.735), (1.6, 1.765), (2.1, 1.777), (2.8, 1.766), (3.3, 1.737), (3.6, 1.712))
BACK = curve((1.12, 3.6), (1.25, 3.61), (1.35, 3.655), (1.55, 3.55), (1.7, 3.44), (1.78, 3.37))


GRILLE = [(-0.54, 1.03), (0.54, 1.03), (0.455, 0.8), (-0.455, 0.8)]
INTAKE = [(-0.53, 0.69), (0.53, 0.69), (0.43, 0.572), (-0.43, 0.572)]
# The two sharp lines along the side: the shoulder from the headlamp's tip back to the rear lamp, and the one low on the
# doors, under which they draw in.
SHOULDER = curve((-0.4, 1.07), (0.1, 1.108), (0.5, 1.128), (1.5, 1.168), (2.4, 1.212), (3.1, 1.262), (3.6, 1.27))
LOW = curve((0.4, 0.6), (1.4, 0.625), (2.3, 0.69))


def nose(y, z):
    # (the bumper's facets slant in to the air intake)
    facet = 0.034 * np.clip(1 - np.maximum(convex(INTAKE, y, z), 0) / 0.11, 0, 1) * step(0.7, 0.683, z)
    return NOSE_AT(z) + BUMPER(y) + (LAMPS(y) - BUMPER(y)) * step(0.72, 1.0, z) + facet


def lower(p):
    """The body below the windows, without its openings."""
    s, y, z = p[:, 0], np.abs(p[:, 1]), p[:, 2]
    belt = BELT(s)
    swell = 0.017 * bump(s, 0.0, 0.5) * bump(z, 0.85, 0.24) + 0.02 * bump(s, BASE, 0.55) * bump(z, 0.88, 0.26)
    flank = y - (WIDE(s) + FALL(z - belt) + swell - 0.022 * step(2.3, 2.6, s) * step(-0.12, 0.0, z - belt))
    flank += 0.011 * step(-0.004, 0.016, z - SHOULDER(s)) * step(-0.35, 0.2, s)
    flank += 0.013 * step(0.018, -0.032, z - LOW(s)) * step(0.47, 0.57, z) * step(0.5, 0.85, s) * step(2.34, 1.75, s)
    flank += 0.014 * step(0.755, 0.72, z) * step(3.62, 3.3, s) * step(3.1, 3.3, s) - 0.012 * step(0.76, 0.725, z) * step(3.2, 3.45, s)
    edge = 0.47 + 0.11 * step(-0.85, 0.45, s)
    ridge = 0.018 * step(edge - 0.018, edge + 0.018, y) * (1 - step(edge + 0.07, edge + 0.24, y))
    lid = z - (HOOD(s) + (belt + 0.012 - HOOD(s)) * np.maximum(CROSS(y), step(0.7, 0.95, s)) + ridge * step(0.8, 0.6, s))
    lean = (nose(y + 0.01, z) - nose(y - 0.01, z)) / 0.02
    ahead = (nose(y, z) - s) / np.sqrt(1 + lean ** 2)
    lean = (TAIL_ROUND(y + 0.01) - TAIL_ROUND(y - 0.01)) / 0.02
    behind = (s - TAIL_AT(z) + TAIL_ROUND(y)) / np.sqrt(1 + lean ** 2)
    f = smax(flank, lid, 0.035)
    f = smax(f, ahead, 0.045)
    f = smax(f, behind, 0.05)
    return smax(f, (0.455 + 0.03 * step(-0.3, -0.9, s) + 0.045 * step(3.1, 3.8, s)) - z, 0.03)


def cabin(p):
    s, y, z = p[:, 0], np.abs(p[:, 1]), p[:, 2]
    flank = (y - CABIN(z) + 0.05 * step(1.4, 0.3, s) + 0.055 * step(2.5, 3.6, s)) * 0.93
    flank += 0.09 * step(1.33, 1.24, z) * step(3.1, 3.4, s)  # (clear of the rear lamps' pockets)
    f = smax(flank, z - ROOF(s) + 0.02 * (y / 0.55) ** 2, 0.07)
    f = smax(f, (SCREEN(z) + 0.17 * (y / 0.65) ** 2 - s) * 0.55, 0.04)
    f = smax(f, (s - BACK(z) + 0.085 * (y / 0.65) ** 2) * 0.8, 0.06)
    return smax(f, 1.12 - z, 0.02)


# The lamps' outlines, on the corners they wrap round; the fog lamps' pockets from the front.
eye, back = corner(-0.15, 0.25, 55), corner(3.1, 0.2, 135)
HEAD_TOP = [(-0.8, 0.592, 1.048), (-0.66, 0.705, 1.075), (-0.45, 0.8, 1.098), (-0.2, 0.868, 1.118)]
HEAD = eye.spread(HEAD_TOP + [(-0.27, 0.86, 1.075), (-0.36, 0.843, 1.012), (-0.45, 0.818, 0.962), (-0.53, 0.788, 0.934), (-0.63, 0.735, 0.928), (-0.655, 0.72, 0.945), (-0.70, 0.685, 0.965), (-0.82, 0.575, 0.968)])
TAIL_ARC = [(3.49, 0.862, 1.096), (3.56, 0.843, 1.122), (3.64, 0.785, 1.138), (3.70, 0.70, 1.14)]
REAR = back.spread([(3.757, 0.334, 1.19), (3.75, 0.40, 1.212), (3.745, 0.55, 1.226), (3.71, 0.7, 1.245), (3.62, 0.8, 1.258), (3.4, 0.865, 1.27), (3.17, 0.893, 1.272), (3.14, 0.893, 1.262),
                    (3.26, 0.885, 1.205), (3.4, 0.875, 1.135), (3.5, 0.86, 1.086), (3.6, 0.82, 1.06), (3.69, 0.73, 1.056), (3.705, 0.7, 1.062), (3.718, 0.66, 1.102), (3.745, 0.5, 1.147)])
FOG = [(0.655, 0.745), (0.75, 0.765), (0.832, 0.772), (0.849, 0.745), (0.851, 0.61), (0.838, 0.55), (0.797, 0.518), (0.752, 0.535), (0.7, 0.605), (0.668, 0.69)]
face = lambda a, b: (np.stack([0 * a, a, b], 1), np.array([-1.0, 0.0, 0.0]))


def on(f, view, a, b, lift=0.0):
    """The point of the body under (a, b) of a view, and which way it faces there."""
    o, d = view(np.array([a], float), np.array([b], float))
    p = hit(f, o, np.broadcast_to(d, o.shape))
    n = normals(f, p)[0]
    return p[0] + n * lift, n


# (they sit where the bumper turns: drawn from the front, laid from a corner)
cheek = corner(-0.35, 0.45, 40)
turn = lambda points: cheek.spread([on(lower, face, a, b)[0] for a, b in points])
FOG = turn(FOG)
ROOM = 0.022  # (the net's openings are cut this much wider, with its coarse edge; rim() draws the true one)
wells = lambda s, z: np.minimum(np.hypot(s, z - WHEEL), np.hypot(s - BASE, z - WHEEL)) - ARCH

# The windows: the side ones seen from the side, the windscreen and the back window from the front.
PANES = [[(0.86, 1.215), (0.91, 1.36), (1.06, 1.52), (1.17, 1.605), (1.3, 1.643), (1.475, 1.654), (1.445, 1.24)],
         [(1.645, 1.258), (1.665, 1.665), (2.215, 1.668), (2.215, 1.288)],
         [(2.265, 1.3), (2.265, 1.63), (2.475, 1.372), (2.4, 1.332)],
         [(2.62, 1.4), (2.345, 1.672), (2.9, 1.655), (3.215, 1.63), (3.385, 1.378), (3.0, 1.393)]]
FRONT_PANE = [(-0.655, 1.348), (-0.4, 1.328), (0, 1.322), (0.4, 1.328), (0.655, 1.348), (0.608, 1.46), (0.54, 1.625), (0.51, 1.675), (0.3, 1.69), (0, 1.694), (-0.3, 1.69), (-0.51, 1.675), (-0.54, 1.625), (-0.608, 1.46)]
BACK_PANE = [(-0.665, 1.375), (0.665, 1.375), (0.575, 1.672), (-0.575, 1.672)]


def openings(p):
    """Negative inside an opening: the wheels', the grille, the air intake."""
    s, y, z = p[:, 0], np.abs(p[:, 1]), p[:, 2]
    well = np.maximum(wells(s, z), 0.56 - y)
    ahead = s - nose(y, z)
    holes = np.minimum(np.maximum(convex(GRILLE, y, z) - ROOM, ahead - 0.07), np.maximum(convex(INTAKE, y, z) - ROOM, ahead - 0.08))
    return np.minimum(well, holes)


def cut_out(p, less=0.0):
    """Where the body's net is left open: under the cabin, over the lamps' pockets and the number plate's hollow."""
    s, y, z = p[:, 0], np.abs(p[:, 1]), p[:, 2]
    gap = np.where(s < -0.4, cheek.gap(FOG, p), 1e9)
    gap = np.minimum(gap, np.where(s < 0.0, eye.gap(HEAD, p), 1e9))
    gap = np.minimum(gap, np.where(s > 3.0, back.gap(REAR, p), 1e9))
    gap = np.minimum(gap, np.where(s > 3.5, convex(HOLLOW, y, z), 1e9))
    return ((cabin(p) < -0.012 - less) & (z > 1.05)) | (gap < 0.016 - less)


def body(p):
    return np.maximum(lower(p), -openings(p))


def zones(p):
    dark = (openings(p) < 0.012) & (lower(p) < -0.014)
    return [("Trim",) + BLACK if d or q[2] < 0.468 else ("Paint",) + WHITE for d, q in zip(dark, p)]


def windows(p):
    """How far from the nearest pane, negative on it."""
    s, y, z = p[:, 0], np.abs(p[:, 1]), p[:, 2]
    gap = np.where(s < 1.5, gap_to(FRONT_PANE, p[:, 1], z), np.where(s > 3.2, gap_to(BACK_PANE, p[:, 1], z), 1e9))
    for pane in PANES:
        gap = np.minimum(gap, np.where(y > 0.56, gap_to(pane, s, z), 1e9))
    return gap


def shade(p):
    """The paint is not one flat white: dust from the road low down, darker round the wheels."""
    s, y, z = p[:, 0], np.abs(p[:, 1]), p[:, 2]
    dust = 0.42 * step(0.86, 0.46, z) ** 1.5
    round_ = 0.3 * np.exp(-np.maximum(wells(s, z), 0.0) / 0.05) * (y > 0.6)
    return (1 - dust[:, None] * (1 - np.array([0.74, 0.63, 0.5]))) * (1 - round_)[:, None]


car.tint = shade
LINING = (0.36, 0.34, 0.31)
print(car.shell(body, (-0.55, 3.3, 0.5, 0.62, 0.86), 0.02, zones, lambda p: openings(p) < 0.03, 12500, cut_out, fan=32))
print(car.shell(cabin, (1.35, 2.9, 0.32, 1.3, 1.52), 0.021, lambda p: [("Paint",) + WHITE] * len(p), lambda p: np.zeros(len(p), bool), 3600, lambda p, less: (lower(p) < -0.012 - less) | (windows(p) < 0.012 - less), (0.022, LINING), 36))

inside = lambda s0: (lambda a, b: (np.stack([0 * a + s0, a, b], 1), np.array([-1.0, 0.0, 0.0])))
screen = inside(1.7)
roof = lambda a, b: (np.stack([a, b, 0 * a + 1.4], 1), np.array([0.0, 0.0, 1.0]))
left = lambda a, b: (np.stack([a, 0 * a, b], 1), np.array([0.0, -1.0, 0.0]))
for hole, wide in ((GRILLE, 0.065), (INTAKE, 0.075)):
    car.rim("Paint", lower, front, hole, wide, deep=0.06, both=False, inside=("Trim", BLACK))
car.rim("Paint", lower, cheek, FOG, 0.045, deep=0.071, inside=("Gloss", (0.03, 0.03, 0.033)), pocket=True)
car.rim("Paint", lower, eye, HEAD, 0.055, deep=0.058, inside=("Gloss", (0.05, 0.052, 0.056)), pocket=True)
car.rim("Paint", lower, back, REAR, 0.055, deep=0.039, inside=("Gloss", (0.04, 0.012, 0.014)), pocket=True)


# --- Glass -----------------------------------------------------------------------------------------------------------
# Black frames first (pillars and the painted edges of the glass), then the panes on them, all tinted dark as most are.
FRAME = (0.018, 0.018, 0.02)
car.patch("Gloss", cabin, screen, [(-0.69, 1.32), (-0.4, 1.297), (0, 1.29), (0.4, 1.297), (0.69, 1.32), (0.635, 1.45), (0.565, 1.63), (0.535, 1.7), (0.3, 1.717), (0, 1.721), (-0.3, 1.717), (-0.535, 1.7), (-0.565, 1.63), (-0.635, 1.45)], 0.006, 0.032, colour=FRAME, both=False, holes=[FRONT_PANE], behind=True)
car.patch("Gloss", cabin, side, [(0.74, 1.19), (0.865, 1.36), (1.02, 1.53), (1.14, 1.62), (1.3, 1.668), (1.6, 1.688), (2.25, 1.692), (2.9, 1.672), (3.32, 1.64), (3.475, 1.365), (3.0, 1.375), (2.62, 1.38), (2.42, 1.32), (2.24, 1.275), (1.55, 1.23)], 0.006, 0.032, colour=FRAME, holes=PANES, behind=True)
car.patch("Gloss", cabin, rear, [(-0.74, 1.35), (0.74, 1.35), (0.63, 1.695), (-0.63, 1.695)], 0.006, 0.032, colour=FRAME, both=False, holes=[BACK_PANE], behind=True)
TINTED = (0.012, 0.018, 0.02)
car.patch("Glass", cabin, screen, FRONT_PANE, 0.008, 0.0, TINTED + (0.42,), both=False)
car.patch("Glass", cabin, screen, [(-0.52, 1.655), (0.52, 1.655), (0.505, 1.677), (0.3, 1.689), (0, 1.693), (-0.3, 1.689), (-0.505, 1.677)], 0.0085, 0.0, (0.01, 0.02, 0.05, 0.6), both=False)  # (the darker band along its top)
for pane, solid in zip(PANES, (0.55, 0.62, 0.62, 0.74)):
    car.patch("Glass", cabin, side, pane, 0.008, 0.0, TINTED + (solid,))
car.patch("Glass", cabin, rear, BACK_PANE, 0.008, 0.0, TINTED + (0.7,), both=False)
# (the pillar between the last side window and the back one is black too)
car.patch("Gloss", cabin, corner(3.0, 0.3, 135), [(100, 1.372), (120, 1.364), (145, 1.358), (168, 1.356), (168, 1.655), (145, 1.65), (120, 1.645), (102, 1.64)], 0.005, colour=FRAME, grid=0.035)
# The smoked rain visors over the doors' windows, fitted to most cars there.
car.patch("Gloss", cabin, side, [(0.85, 1.35), (1.0, 1.52), (1.13, 1.622), (1.3, 1.666), (1.5, 1.676), (1.5, 1.613), (1.31, 1.598), (1.18, 1.548), (1.03, 1.44)], 0.024, 0.012, (0.02, 0.022, 0.026), behind=True)
car.patch("Gloss", cabin, side, [(1.62, 1.68), (2.24, 1.683), (2.27, 1.63), (1.62, 1.62)], 0.024, 0.012, (0.02, 0.022, 0.026), behind=True)
# Heating wires across the back window, a sticker inside the windscreen, the mirror's foot.
for z in (1.43, 1.47, 1.51, 1.55, 1.59, 1.63):
    half = 0.66 - (z - 1.375) * 0.3
    car.ribbon("Gloss", cabin, rear, [(-half, z), (0, z), (half, z)], 0.004, 0.0095, (0.09, 0.06, 0.05), both=False)
car.patch("Trim", cabin, screen, [(-0.6, 1.365), (-0.52, 1.36), (-0.51, 1.395), (-0.59, 1.4)], 0.0095, 0.0, (0.3, 0.02, 0.045), both=False)  # (the campus pass: maroon and gold)
car.patch("Trim", cabin, screen, [(-0.587, 1.375), (-0.525, 1.371), (-0.521, 1.385), (-0.583, 1.389)], 0.0105, 0.0, (0.8, 0.55, 0.12), both=False)

# --- Inside, seen through the glass ----------------------------------------------------------------------------------
LEATHER, SEAM, PANEL = (0.23, 0.115, 0.06), (0.045, 0.038, 0.034), (0.04, 0.041, 0.044)
SILLS = np.array([(0.7, 1.16), (0.95, 1.2), (1.55, 1.235), (2.24, 1.275), (2.44, 1.33), (2.62, 1.38), (3.1, 1.37), (3.5, 1.345)])
sill = lambda inset, up, on_: [(s_ + on_ * (s_ > 3.4), float(CABIN(z_)) - inset - (0.06 if up == 0 else 0.03) * float(step(2.5, 3.6, s_)), z_ + up) for s_, z_ in SILLS]
tub(car, sill(0.045, 0, 0), 0.86, (0.03, 0.029, 0.028), (0.07, 0.062, 0.055), sill(0.012, 0.012, 0.11))
section = [(0.6, 1.19), (0.78, 1.232), (0.95, 1.215), (1.03, 1.15), (1.02, 1.02), (0.96, 0.9), (0.6, 0.9)]
car.loft("Trim", [np.array([(a, y, b) for a, b in section]) for y in (-0.79, 0.79)], PANEL, crease=50.0)
# (the shelf from it to the foot of the windscreen)
foot = lambda y: float(SCREEN(1.27)) + 0.17 * (y / 0.65) ** 2 + 0.012
car.loft("Trim", [np.array([(foot(y), y, 1.272), (0.8, y, 1.23), (0.8, y, 1.16), (foot(y), y, 1.16)]) for y in np.linspace(-0.7, 0.7, 11)], PANEL, crease=50.0)
car.box("Trim", (0.985, 0, 1.045), (0.09, 1.5, 0.045), LEATHER, 0.012)  # (a leather band across it)
cushion(car, (0.93, -0.37, 1.225), (0.26, 0.42, 0.13), PANEL)
slab(car, "Trim", (1.022, 0, 1.16), (0.012, 0, 0.0), (0, 0.138, 0), (0, 0, 0.087), PANEL)
slab(car, "Gloss", (1.045, 0, 1.16), (0.012, 0, 0.0), (0, 0.125, 0), (0, 0, 0.075), (0.02, 0.022, 0.028))
slab(car, "Chrome", (1.04, 0, 1.16), (0.008, 0, 0.0), (0, 0.134, 0), (0, 0, 0.083))
for y in (-0.68, -0.19, 0.19, 0.68):
    slab(car, "Gloss", (1.035, y, 1.108), (0.012, 0, 0), (0, 0.035, 0), (0, 0, 0.034), (0.3, 0.31, 0.32))
    slab(car, "Trim", (1.04, y, 1.108), (0.012, 0, 0), (0, 0.027, 0), (0, 0, 0.026), DARK)
steering(car, (1.2, -0.37, 1.13), 0.185, 24.0, (0.035, 0.034, 0.034))
car.box("Trim", (1.5, 0, 0.82), (0.95, 0.24, 0.36), PANEL, 0.03)
cushion(car, (1.78, 0, 1.02), (0.36, 0.22, 0.1), LEATHER)
car.tube("Gloss", [(1.3, 0, 0.98), (1.32, 0, 1.12)], [0.012, 0.024], (0.1, 0.1, 0.1), 8)
for y in (-0.38, 0.38):
    seat(car, 1.93, y, 0.86, 0.5, LEATHER, SEAM)
seat(car, 2.78, 0, 0.9, 1.3, LEATHER, SEAM, 0.52, (-0.4, 0.0, 0.4), 22.0, 3)
seat(car, 3.36, 0, 0.98, 1.1, LEATHER, SEAM, 0.36, (-0.25, 0.25), 14.0, 2)
for y in (-0.79, 0.79):  # (armrests on the doors)
    for s0 in (1.2, 2.1):
        cushion(car, (s0, y * 0.95, 1.06), (0.5, 0.09, 0.07), LEATHER)
# The mirror under the roof, and what hangs from many there: a rosary.
slab(car, "Trim", (0.99, 0, 1.6), (0.012, 0, 0.004), (0, 0.125, 0), (-0.01, 0, 0.035), PANEL)
slab(car, "Chrome", (1.004, 0, 1.6), (0.002, 0, 0.0), (0, 0.115, 0), (-0.01, 0, 0.028))
beads = [(1.0, 0.045 * math.sin(t) * (1.0 if t < 3.2 else 1.0), 1.5 + 0.075 * math.cos(t)) for t in np.linspace(0.3, 2 * math.pi - 0.3, 13)]
car.tube("Trim", beads, 0.006, (0.3, 0.11, 0.04), 5)
slab(car, "Trim", (1.0, 0, 1.392), (0.004, 0, 0), (0, 0.006, 0), (0, 0, 0.03), (0.3, 0.11, 0.04))
slab(car, "Trim", (1.0, 0, 1.402), (0.004, 0, 0), (0, 0.018, 0), (0, 0, 0.006), (0.3, 0.11, 0.04))

# --- Chrome along the windows, the doors' gaps -----------------------------------------------------------------------
BELT_LINE = [(0.8, 1.196), (1.2, 1.216), (1.55, 1.236), (2.0, 1.262), (2.24, 1.28), (2.36, 1.308), (2.5, 1.358), (2.62, 1.385), (2.8, 1.387), (3.1, 1.377), (3.44, 1.352)]
car.ribbon("Chrome", smooth_both := (lambda p: smin(lower(p), cabin(p), 0.02)), side, BELT_LINE, 0.019, 0.012, WHITE)
car.ribbon("Chrome", smooth_both, rear, [(-0.735, 1.352), (0, 1.36), (0.735, 1.352)], 0.02, 0.01, WHITE, both=False)
car.groove(lower, side, [(0.475, 1.185), (0.468, 1.0), (0.478, 0.75), (0.52, 0.55), (0.6, 0.49)])
car.groove(lower, side, [(1.545, 1.232), (1.545, 0.9), (1.56, 0.6), (1.57, 0.49)])
car.groove(lower, side, [(2.645, 1.38), (2.655, 1.15), (2.65, 0.895)], round_=0)
car.groove(lower, side, [(0.6, 0.49), (1.4, 0.487), (2.2, 0.49)], round_=0)
car.groove(lower, left, [(2.93, 1.215), (3.1, 1.215), (3.12, 1.19), (3.12, 1.06), (3.1, 1.035), (2.95, 1.035), (2.92, 1.06), (2.91, 1.19)], 0.006, 0.009, closed=True, both=False)
# The bonnet's edge from the grille over the lamps to the windscreen's corner.
car.groove(lower, top, [(-0.81, 0.535), (-0.67, 0.65), (-0.47, 0.75), (-0.25, 0.795), (0.1, 0.8), (0.42, 0.775), (0.58, 0.735)])
# The bumpers' joints with the wings: from the lamps to the arches.
car.groove(lower, side, [(-0.56, 0.93), (-0.47, 0.86), (-0.4, 0.76)], 0.006, 0.009)
car.groove(lower, side, [(3.6, 1.05), (3.45, 0.95), (3.33, 0.87), (3.24, 0.72)], 0.006, 0.009)
# The tailgate.
car.groove(lower, rear, [(0.715, 1.335), (0.725, 1.27), (0.727, 1.245)], lift=0.009, round_=0)
car.groove(lower, rear, [(0.72, 1.052), (0.712, 0.92), (0.675, 0.845), (0.605, 0.772)], lift=0.007, round_=3)
car.groove(lower, rear, [(-0.6, 0.768), (0, 0.757), (0.6, 0.768)], both=False)

# --- The front -------------------------------------------------------------------------------------------------------
half_at = lambda z: 0.41 + (z - 0.69) * 0.33
for z in np.arange(0.835, 1.03, 0.024):  # fine black slats behind the bars
    car.patch("Trim", lower, face, [(-half_at(z), z - 0.004), (half_at(z), z - 0.004), (half_at(z), z + 0.004), (-half_at(z), z + 0.004)], -0.03, 0.03, (0.05, 0.05, 0.055), grid=0.12, both=False)
for z in (0.592, 0.612, 0.632, 0.652, 0.672):
    half = 0.44 + (z - 0.58) * 0.8
    car.patch("Trim", lower, face, [(-half, z - 0.005), (half, z - 0.005), (half, z + 0.005), (-half, z + 0.005)], -0.02, 0.04, (0.06, 0.06, 0.065), grid=0.12, both=False)


def bar(low, thin, thick, y0, y1, both, bow=0.01):
    """A chrome bar of the grille from y0 out to y1: level below, its top stepping up to a wing towards the chrome leg."""
    rings = []
    for y in np.linspace(y0, y1, 15 if both else 25):
        e = abs(y) / max(abs(y0), y1)
        z0 = low + bow * (e - 0.5)
        tall = thin + (thick - thin) * step(0.52, 0.72, e)
        ring = []
        for back_, h in ((0.05, 0.0), (0.0, 0.0), (-0.008, 0.35), (-0.004, 0.75), (0.012, 1.0), (0.05, 1.0)):
            z = z0 + tall * h
            ring.append((float(nose(np.array(abs(y)), np.array(z))) + back_ - 0.002, y, z))
        rings.append(np.array(ring))
    car.loft("Chrome", rings, both=both, crease=28.0)


bar(0.958, 0.017, 0.04, 0.1, half_at(0.97) + 0.03, True)
bar(0.877, 0.018, 0.042, 0.1, half_at(0.89) + 0.03, True)
bar(0.806, 0.02, 0.044, -half_at(0.82) - 0.03, half_at(0.82) + 0.03, False, 0.006)
car.ribbon("Trim", lower, face, [(-0.47, 0.8), (0, 0.798), (0.47, 0.8)], 0.006, 0.006, BLACK, both=False)
car.strip("Chrome", lower, face, [(0.515, 1.036), (0.485, 0.93), (0.455, 0.82), (0.425, 0.708)], [(0.612, 1.045), (0.58, 0.95), (0.545, 0.83), (0.508, 0.708)], 0.014, 0.012, 0.05)


def badge(at, out, across, wide):
    """The maker's sign: three ovals."""
    at, out, across = np.array(at), np.array(out) / np.linalg.norm(out), np.array(across, float)
    up = np.cross(out, across)
    up *= np.sign(up[2])
    k = wide / 0.26
    oval_ring(car, "Chrome", at, out, across, up, 0.26 * k, 0.178 * k, 0.024 * k, 0.014)
    oval_ring(car, "Chrome", at + up * 0.036 * k, out, across, up, 0.17 * k, 0.07 * k, 0.018 * k, 0.012)
    oval_ring(car, "Chrome", at + up * 0.004 * k, out, across, up, 0.066 * k, 0.155 * k, 0.018 * k, 0.012)


at, _ = on(lower, face, 0.0, 0.922, 0.012)
oval(car, "Gloss", at - np.array([0.002, 0, 0]), (-0.985, 0, 0.17), (0, -1, 0), (0.17, 0, 0.985), 0.262, 0.182, 0.004, (0.02, 0.02, 0.022))
badge(at + np.array([-0.006, 0, 0]), (-0.985, 0, 0.17), (0, -1, 0), 0.26)
at, _ = on(lower, face, 0.0, 0.545, 0.004)
plate(car, at, (-1, 0, 0), (0, -1, 0), "HAU 1933")

# The headlamps: a pocket under a clear cover. In it a chrome reflector towards the tip, the projector and a smaller lens in
# chrome rings, a row of five round lights over a ribbed strip with the indicator, all over a dark floor.
car.patch("Gloss", lower, eye, HEAD, -0.055, 0.0, (0.022, 0.023, 0.026), grid=0.035)
car.patch("Chrome", lower, eye, eye.spread([(-0.64, 0.72, 1.066), (-0.45, 0.8, 1.09), (-0.23, 0.862, 1.109), (-0.3, 0.855, 1.07), (-0.38, 0.838, 1.02), (-0.46, 0.815, 0.985), (-0.49, 0.803, 1.04), (-0.56, 0.772, 1.057)]), -0.03, 0.02, (0.8, 0.82, 0.84), grid=0.03, bulge=(0.012, 0.03))
car.ribbon("Gloss", lower, eye, eye.spread([(-0.44, 0.812, 1.066), (-0.35, 0.843, 1.06), (-0.29, 0.856, 1.082)]), 0.008, -0.012, (0.3, 0.31, 0.33))
car.patch("Chrome", lower, eye, eye.spread([(-0.81, 0.585, 1.0), (-0.72, 0.665, 1.004), (-0.645, 0.725, 1.002), (-0.64, 0.728, 0.982), (-0.72, 0.665, 0.974), (-0.815, 0.58, 0.974)]), -0.022, 0.02, (0.75, 0.77, 0.8), grid=0.03)
for t in np.linspace(0.04, 0.96, 12):  # (the strip's ribs)
    a, z = eye.spread([(-0.81 + 0.165 * t, 0.585 + 0.14 * t, 0.987)])[0]
    car.patch("Gloss", lower, eye, [(a - 0.28, z - 0.011), (a + 0.28, z - 0.011), (a + 0.28, z + 0.011), (a - 0.28, z + 0.011)], -0.017, 0.006, (0.5, 0.2, 0.035) if 0.55 < t < 0.75 else (0.1, 0.105, 0.11), grid=0.03)
BOTH = (np.array([1.0, 1.0, 1.0]), np.array([1.0, -1.0, 1.0]))


def lens(view, a, z, lift, r, ring, bulge, glass, parts=24, aim=None):
    """A round lens in a chrome ring, on both sides."""
    p, n = on(lower, view, a, z, lift)
    n = n if aim is None else np.array(aim) / np.linalg.norm(aim)
    across = np.cross((0, 0, 1), n)
    across /= np.linalg.norm(across)
    up = np.cross(n, across)
    for flip in BOTH:
        car.lathe_on("Chrome", p * flip, n * flip, across * flip, up * flip, [(r + ring, -0.03), (r + ring, 0.004), (r + ring * 0.6, 0.009), (r, 0.004), (r, -0.02)], parts)
        oval(car, "Gloss", p * flip, n * flip, across * flip, up * flip, r * 2, r * 2, bulge, glass, parts)
        oval(car, "Gloss", p * flip + (n * (bulge * 0.72 + 0.001) + across * r * 0.3 + up * r * 0.34) * flip, n * flip, across * flip, up * flip, r * 0.42, r * 0.3, 0.002, (0.75, 0.82, 0.9), 10)


ahead_ = (-0.8, 0.6, 0.06)
lens(eye, eye.spread([(-0.565, 0.772, 1.0)])[0][0], 1.004, -0.024, 0.039, 0.012, 0.02, (0.05, 0.07, 0.1), 28, ahead_)
lens(eye, eye.spread([(-0.655, 0.716, 1.0)])[0][0], 0.997, -0.024, 0.017, 0.007, 0.012, (0.1, 0.13, 0.16), 18, ahead_)
for t in np.linspace(0, 1, 5):
    a, z = eye.spread([(-0.69 - 0.1 * t, 0.695 - 0.092 * t, 1.031 - 0.007 * t)])[0]
    lens(eye, a, z, -0.018, 0.0105, 0.004, 0.007, (0.62, 0.68, 0.75), 12, ahead_)
car.patch("Glass", lower, eye, HEAD, 0.0035, 0.0, (0.7, 0.78, 0.85, 0.12), grid=0.035)
# The chrome line along their top, from the grille's leg to the tip.
car.patch("Chrome", lower, eye, eye.spread([(s_, y_, z_ + 0.006) for s_, y_, z_ in [(-0.85, 0.53, 1.03)] + HEAD_TOP] + [(s_, y_, z_ + 0.006 + h) for (s_, y_, z_), h in zip(HEAD_TOP[::-1] + [(-0.85, 0.53, 1.03)], (0.002, 0.017, 0.02, 0.014, 0.006))]), 0.008, 0.01, grid=0.03)

# The fog lamps deep in their pockets, a chrome line round them, the big chrome hook swelling round the lower inner side.
car.patch("Gloss", lower, cheek, FOG, -0.068, 0.0, (0.016, 0.016, 0.018), grid=0.04)
car.ribbon("Chrome", lower, cheek, FOG, 0.011, 0.0065, WHITE, round_=3, closed=True)
car.strip("Chrome", lower, cheek, turn([(0.85, 0.65), (0.847, 0.59), (0.832, 0.548), (0.797, 0.523), (0.753, 0.54), (0.704, 0.607), (0.675, 0.69), (0.668, 0.735)]),
          turn([(0.846, 0.655), (0.832, 0.625), (0.812, 0.604), (0.786, 0.6), (0.76, 0.62), (0.737, 0.655), (0.718, 0.705), (0.705, 0.74)]), 0.0, 0.017, 0.055, parts=26, across=8)
lens(cheek, *turn([(0.785, 0.692)])[0], -0.03, 0.036, 0.009, 0.014, (0.5, 0.55, 0.58), 20, (-0.92, 0.38, 0.0))
# The black lip under the bumper.
car.patch("Trim", lower, face, [(-0.76, 0.496), (-0.6, 0.511), (0.6, 0.511), (0.76, 0.496), (0.6, 0.488), (-0.6, 0.488)], 0.006, 0.03, BLACK, grid=0.1, both=False)

# --- Along the side --------------------------------------------------------------------------------------------------
for middle in (0.0, BASE):  # the black arches over the wheels
    a = np.radians(np.linspace(-9, 189, 34))
    outer = [(middle + 0.523 * math.cos(t) * (1.0 + 0.03 * max(0.0, -math.sin(t) * 4)), WHEEL + 0.515 * math.sin(t)) for t in a]
    inner = [(middle + 0.444 * math.cos(t), WHEEL + 0.444 * math.sin(t)) for t in a[::-1]]
    keep = [(s, max(z, 0.47)) for s, z in outer + inner]
    clean = [keep[0]] + [q for p, q in zip(keep, keep[1:]) if math.dist(p, q) > 0.004]
    car.patch("Trim", lower, side, clean, 0.016, 0.06, (0.06, 0.062, 0.066), grid=0.06)
car.ribbon("Trim", lower, side, [(0.47, 0.475), (1.4, 0.47), (2.27, 0.475)], 0.03, 0.006, BLACK, round_=0)
for s0, z in ((1.255, 1.083), (2.3, 1.13)):  # the chrome door handles on their dark cups
    p, _ = on(lower, side, s0 + 0.13, z, 0.0)
    car.patch("Gloss", lower, side, [(s0 + 0.045, z - 0.028), (s0 + 0.2, z - 0.026), (s0 + 0.215, z), (s0 + 0.19, z + 0.03), (s0 + 0.06, z + 0.03), (s0 + 0.03, z)], 0.002, 0.0, (0.05, 0.05, 0.055), grid=0.05)
    line = [on(lower, side, s0 + 0.27 * t, z + 0.004 * math.sin(math.pi * t), 0.012 + 0.03 * math.sin(math.pi * min(1.0, max(0.0, t * 1.1 - 0.05))) ** 0.5)[0] for t in np.linspace(0, 1, 9)]
    car.tube("Chrome", line, [0.008, 0.015, 0.017, 0.017, 0.017, 0.017, 0.017, 0.015, 0.008], sides=8, both=True)

# The mirrors: a painted shell on a black foot, the glass behind, the lamp's strip in front.
def shell_ring(y, s, z, ds, dz):
    a = np.linspace(0, 2 * math.pi, 16, endpoint=False)
    c, q = np.cos(a), np.sin(a)
    return np.stack([s + ds * np.sign(c) * np.abs(c) ** 0.7, np.full(16, y), z + dz * np.sign(q) * np.abs(q) ** 0.75], 1)


RINGS = [(0.868, 0.675, 1.262, 0.03, 0.035), (0.885, 0.672, 1.266, 0.066, 0.064), (0.92, 0.668, 1.272, 0.083, 0.08), (0.98, 0.668, 1.276, 0.09, 0.086), (1.04, 0.675, 1.278, 0.084, 0.082), (1.08, 0.688, 1.277, 0.066, 0.068), (1.098, 0.7, 1.275, 0.034, 0.038)]
car.loft("Paint", [shell_ring(*r)[::-1] for r in RINGS], both=True, crease=60.0)
car.loft("Gloss", [shell_ring(y, s + 0.004, z - dz * 0.62, ds * 1.02, dz * 0.42)[::-1] for y, s, z, ds, dz in RINGS], (0.03, 0.03, 0.033), both=True, crease=60.0)
car.loft("Trim", [shell_ring(0.79, 0.7, 1.205, 0.075, 0.022)[::-1], shell_ring(0.87, 0.685, 1.212, 0.065, 0.024)[::-1], shell_ring(0.93, 0.675, 1.222, 0.045, 0.02)[::-1]], BLACK, both=True, crease=60.0)
car.tube("Gloss", [(0.592, 0.9, 1.254), (0.583, 0.93, 1.256), (0.577, 0.98, 1.258), (0.582, 1.02, 1.259), (0.598, 1.055, 1.259)], 0.007, (0.75, 0.42, 0.12), 6, both=True)
car.loft("Gloss", [np.stack([np.full(16, s), 0.98 + 0.088 * k * np.cos(np.linspace(0, 2 * math.pi, 16, endpoint=False)), 1.275 + 0.066 * k * np.sin(np.linspace(0, 2 * math.pi, 16, endpoint=False))], 1) for s, k in ((0.745, 1.0), (0.766, 0.97))], (0.16, 0.19, 0.22), both=True)

# The side steps: silver with a black tread in ribs, on brackets.
def step_ring(s, y0, y1, z0, z1):
    return np.array([(s, y0, z0), (s, y1 - 0.02, z0), (s, y1, z0 + 0.015), (s, y1, z1 - 0.012), (s, y1 - 0.012, z1), (s, y0, z1)])


STEP = [(0.44, 0.835), (0.5, 0.905), (0.6, 0.95), (0.8, 0.962), (1.9, 0.962), (2.1, 0.95), (2.21, 0.905), (2.27, 0.835)]
car.loft("Gloss", [step_ring(s, 0.76, y, 0.305, 0.36) for s, y in STEP], (0.36, 0.37, 0.38), both=True, crease=40.0)
car.loft("Trim", [step_ring(s, 0.765, y - 0.035, 0.345, 0.366) for s, y in STEP], BLACK, both=True, crease=40.0)
for k in range(5):
    y = 0.79 + k * 0.028
    car.box("Trim", (1.355, y, 0.3685), (1.45 - 0.05 * k, 0.012, 0.008), (0.085, 0.085, 0.09), 0.002, both=True)
for s in (0.75, 1.36, 1.95):
    car.box("Trim", (s, 0.7, 0.36), (0.07, 0.2, 0.05), DARK, both=True)

# The rails on the roof, the fin, the mud flaps.
rail = [on(cabin, roof, s, y, h)[0] for s, y, h in ((1.18, 0.565, 0.0), (1.27, 0.566, 0.022), (1.42, 0.568, 0.04), (1.8, 0.57, 0.046), (2.3, 0.57, 0.046), (2.8, 0.565, 0.044), (3.0, 0.56, 0.036), (3.14, 0.555, 0.018), (3.2, 0.552, 0.0))]
car.tube("Gloss", rail, [0.012, 0.018, 0.019, 0.019, 0.019, 0.019, 0.018, 0.016, 0.01], (0.42, 0.43, 0.44), 8, both=True, flat=0.8)
for a, b in (((1.24, 0.612), (3.24, 0.592)),):  # the roof's two long gutters
    car.ribbon("Trim", cabin, roof, [a, (1.8, 0.622), (2.6, 0.618), b], 0.012, 0.003, (0.03, 0.03, 0.03))
at, _ = on(cabin, roof, 3.02, 0.0)
car.loft("Paint", [np.array([(at[0] - 0.09 + t * 0.075, 0, at[2] - 0.004 + 0.062 * t ** 1.3 + 0), (at[0] - 0.03 + 0.05 * t, 0.02 * (1 - t * 0.8), at[2] - 0.004 + 0.062 * t ** 1.3), (at[0] + 0.075 - 0.02 * t, 0.012 * (1 - t * 0.8), at[2] - 0.004 + 0.062 * t ** 1.3), (at[0] + 0.075 - 0.02 * t, -0.012 * (1 - t * 0.8), at[2] - 0.004 + 0.062 * t ** 1.3), (at[0] - 0.03 + 0.05 * t, -0.02 * (1 - t * 0.8), at[2] - 0.004 + 0.062 * t ** 1.3)])[::-1] for t in (0.0, 0.35, 0.7, 1.0)], crease=50.0)
for s, low in ((0.452, 0.27), (BASE + 0.462, 0.25)):
    car.box("Trim", (s, 0.79, (low + 0.52) / 2), (0.014, 0.25, 0.52 - low), BLACK, 0.004, both=True)

# --- The back --------------------------------------------------------------------------------------------------------
back = corner(3.1, 0.2, 135)
RED, DEEP = (0.42, 0.008, 0.012), (0.2, 0.004, 0.008)
UPPER = back.spread([(3.757, 0.334, 1.19), (3.75, 0.40, 1.212), (3.745, 0.55, 1.226), (3.71, 0.7, 1.245), (3.62, 0.8, 1.258), (3.4, 0.865, 1.27), (3.17, 0.893, 1.272), (3.14, 0.893, 1.262), (3.26, 0.885, 1.205), (3.4, 0.875, 1.135)] + TAIL_ARC + [(3.745, 0.5, 1.147)])
CORNER = back.spread(TAIL_ARC + [(3.718, 0.66, 1.102), (3.705, 0.7, 1.062), (3.69, 0.73, 1.056), (3.6, 0.82, 1.06), (3.5, 0.86, 1.086)])
car.patch("Gloss", lower, back, REAR, -0.036, 0.0, (0.05, 0.004, 0.006), grid=0.035)
# Under the red glass: three stepped shelves with a bright thread along each; in the corner below a chrome bowl under clear glass.
for z0, z1, dark in ((1.214, 1.25, 0.3), (1.176, 1.206, 0.22), (1.142, 1.168, 0.3)):
    k = (1.26 - z0) / 0.2
    car.patch("Gloss", lower, back, back.spread([(3.752, 0.42 + 0.02 * k, z0 - 0.006), (3.71, 0.7, z0 + 0.002), (3.62, 0.8, z0 + 0.006), (3.4, 0.868, z0 + 0.008), (3.24 + 0.22 * k, 0.887 - 0.02 * k, z0 + 0.01),
                                                 (3.2 + 0.2 * k, 0.89 - 0.02 * k, z1), (3.4, 0.868, z1), (3.62, 0.8, z1 - 0.004), (3.71, 0.7, z1 - 0.01), (3.752, 0.42 + 0.02 * k, z1 - 0.022)]), -0.02, 0.014, (dark, 0.008, 0.01), grid=0.04)
    car.ribbon("Gloss", lower, back, back.spread([(3.752, 0.45, z0 + 0.004), (3.71, 0.7, z0 + 0.014), (3.62, 0.8, z0 + 0.019), (3.4, 0.868, z0 + 0.021), (3.27 + 0.2 * k, 0.884 - 0.02 * k, z0 + 0.021)]), 0.007, -0.015, (1.0, 0.16, 0.12), round_=3)
car.patch("Chrome", lower, back, back.spread([(3.53, 0.852, 1.098), (3.6, 0.82, 1.118), (3.665, 0.76, 1.122), (3.67, 0.755, 1.078), (3.6, 0.82, 1.074)]), -0.022, 0.012, (0.7, 0.7, 0.72), grid=0.02, bulge=(-0.008, 0.02))
car.patch("Glass", lower, back, UPPER, 0.0035, 0.0, (0.42, 0.006, 0.01, 0.52), grid=0.035)
car.patch("Glass", lower, back, CORNER, 0.0035, 0.0, (0.3, 0.3, 0.32, 0.22), grid=0.03)
car.ribbon("Trim", lower, rear, [(0.727, 1.247), (0.722, 1.15), (0.72, 1.052)], 0.009, 0.006, BLACK, round_=0)
car.strip("Chrome", lower, rear, [(-0.6, 1.113), (-0.42, 1.122), (0, 1.127), (0.42, 1.122), (0.6, 1.113)], [(-0.6, 1.12), (-0.48, 1.156), (-0.345, 1.183), (0, 1.189), (0.345, 1.183), (0.48, 1.156), (0.6, 1.12)], 0.006, 0.011, 0.03, parts=36, both=False)
for k, letter in enumerate("FORTUNER"):
    y = (k - 3.5) * 0.082
    q, n = on(lower, rear, y, 1.158, 0.0195)
    n[1] = 0.0
    car.text("Gloss", letter, q, 0.031, (0.05, 0.05, 0.055), n, (0, 1, 0), np.cross(n, (0, 1, 0)), deep=0.005, slant=0.15)
p, n = on(lower, rear, 0.0, 1.262, 0.004)
badge(p, (0.97, 0, 0.24), (0, 1, 0), 0.142)
p, n = on(lower, rear, 0.53, 0.985, 0.007)
car.text("Chrome", "2.4 V", p, 0.032, WHITE, n, (0, 1, 0), np.cross(n, (0, 1, 0)), deep=0.005, slant=0.2, wide=1.1)
# The number plate in the tailgate's hollow , its lamp over it.
car.rim("Paint", lower, rear, HOLLOW, 0.04, deep=0.004, both=False)
car.dish("Paint", lower, rear, HOLLOW, [(-0.385, 1.11), (0.385, 1.11), (0.285, 0.922), (-0.285, 0.922)], 0.034)
p, _ = on(lower, rear, 0.0, 1.02, -0.03)
plate(car, p, (1, 0, 0), (0, 1, 0), "HAU 1933")
car.box("Gloss", (p[0] + 0.02, 0, 1.115), (0.03, 0.4, 0.014), (0.03, 0.03, 0.032), 0.004)
car.patch("Gloss", lower, rear, [(0.6, 0.6), (0.79, 0.612), (0.795, 0.57), (0.67, 0.558)], 0.008, 0.02, (0.4, 0.01, 0.012), grid=0.04)
car.ribbon("Paint", lower, rear, [(-0.78, 0.685), (-0.5, 0.692), (0, 0.695), (0.5, 0.692), (0.78, 0.685)], 0.02, 0.007, WHITE, both=False)
for y in (0.28, 0.6):
    q, n = on(lower, rear, y, 0.655, 0.001)
    for flip in (1, -1):
        oval(car, "Trim", (q[0], y * flip, 0.655), (1, 0, 0), (0, 1, 0), (0, 0, 1), 0.026, 0.026, 0.003, (0.1, 0.1, 0.1), parts=12)
car.patch("Trim", lower, rear, [(-0.76, 0.53), (-0.56, 0.562), (0, 0.566), (0.56, 0.562), (0.76, 0.53), (0.72, 0.512), (0, 0.512), (-0.72, 0.512)], 0.009, 0.04, BLACK, grid=0.08, both=False)

# The spoiler: a wing that carries the roof on over the back window, its ends turned down; the third stop lamp under it.
rings = []
for y in (-0.655, -0.64, -0.6, -0.5, -0.3, 0.0, 0.3, 0.5, 0.6, 0.64, 0.655):
    e = abs(y) / 0.655
    tip = 3.585 - 0.03 * e ** 2 - 0.09 * max(0.0, e - 0.9) * 10 * 0.6
    drop = 0.018 * e ** 2 + 0.05 * max(0.0, e - 0.88) * 8
    z = 1.716 - drop
    rings.append(np.array([(3.24, y, float(ROOF(3.24)) - 0.02 * (y / 0.55) ** 2 - 0.004 - 0.02 * (e > 0.99)), (3.42, y, z + 0.018), (tip - 0.012, y, z), (tip, y, z - 0.012), (tip - 0.016, y, z - 0.022), (3.44, y, z - 0.034 - 0.02 * max(0.0, e - 0.85) * 6), (3.3, y, z - 0.03)]))
car.loft("Paint", [r[::-1] for r in rings], crease=34.0)
car.box("Gloss", (3.566, 0, 1.69), (0.03, 0.26, 0.014), (0.35, 0.03, 0.03), 0.004)

# The wipers.
arm = [on(cabin, rear, y, z, h)[0] for y, z, h in ((0.03, 1.405, 0.025), (-0.05, 1.412, 0.035), (-0.2, 1.425, 0.032), (-0.4, 1.432, 0.02))]
car.tube("Trim", arm, [0.022, 0.016, 0.012, 0.008], BLACK, 8)
for a, b in (((-0.62, 1.305), (0.0, 1.352)), ((0.05, 1.3), (0.6, 1.36))):
    line = [on(cabin, screen, a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, 0.022)[0] for t in np.linspace(0, 1, 7)]
    car.tube("Trim", line, 0.008, BLACK, 6)
car.patch("Trim", lower, top, [(0.53, -0.62), (0.42, -0.35), (0.385, 0.0), (0.42, 0.35), (0.53, 0.62), (0.7, 0.66), (0.6, 0.35), (0.55, 0.0), (0.6, -0.35), (0.7, -0.66)], 0.006, 0.02, BLACK, grid=0.1, both=False)

# --- Under it and the wheels -----------------------------------------------------------------------------------------
car.box("Trim", (1.35, 0, 0.4), (3.9, 1.1, 0.16), DARK, 0.03)
car.box("Trim", (0.15, 0, 0.3), (1.0, 0.62, 0.12), DARK, 0.03)
for y in (-0.42, 0.42):
    car.box("Trim", (1.4, y, 0.31), (3.7, 0.09, 0.12), DARK, 0.01)
for s in (0.0, BASE):
    car.tube("Trim", [(s, -0.7, WHEEL), (s, 0.0, WHEEL), (s, 0.7, WHEEL)], 0.045, DARK, 10)
car.tube("Trim", [(BASE - 0.12, 0.0, WHEEL), (BASE, 0, WHEEL), (BASE + 0.12, 0, WHEEL)], [0.09, 0.14, 0.08], DARK, 12)
car.tube("Trim", [(2.5, 0.42, 0.33), (3.2, 0.44, 0.35), (3.62, 0.45, 0.37)], 0.026, (0.1, 0.1, 0.1), 10)
car.tube("Chrome", [(3.62, 0.45, 0.368), (3.68, 0.45, 0.372)], 0.029, WHITE, 12)

# The alloys: three pairs of broad spokes with a sunk panel between them, and three pairs of thin ones between those; their
# faces cut bright, everything behind dark.
ALLOY, POCKET = (0.62, 0.63, 0.65), (0.04, 0.041, 0.045)


def spoke(hub, a, b, w0, w1):
    """One spoke, both sides of the car: from a to b in the wheel's plane (as seen from outside), w0 to w1 wide."""
    a, b = np.array(a, float), np.array(b, float)
    along = (b - a) / np.linalg.norm(b - a)
    aside = np.array([-along[1], along[0]])
    faces, sides = [], []
    for t in (0.0, 0.35, 0.7, 1.0):
        m, w = a + (b - a) * t, (w0 + (w1 - w0) * t) / 2
        out = -0.03 + 0.012 * math.sin(math.pi * (0.25 + 0.6 * t))
        for ring, grow, o0, o1 in ((faces, 0.0, out - 0.006, out), (sides, 0.004, out - 0.05, out - 0.0035)):
            ring.append(np.array([(hub[0] - q[0], hub[1] + o, hub[2] + q[1]) for q, o in ((m - aside * (w + grow), o0), (m + aside * (w + grow), o0), (m + aside * (w + grow - 0.002), o1), (m - aside * (w + grow - 0.002), o1))]))
    car.loft("Gloss", sides, POCKET, both=True, crease=30.0)
    car.loft("Gloss", faces, ALLOY, both=True, crease=30.0)


for s in (0.0, BASE):
    tyre(car, s, 0.905, WHEEL, WHEEL, 0.262, 0.234, [(118, "265/60 R18"), (292, "HOLY ANGEL")])
    hub = (s, 0.905, WHEEL)
    car.lathe("Gloss", [(0.225, -0.2), (0.217, -0.06), (0.219, -0.03)], hub, POCKET, 44, both=True)
    car.lathe("Gloss", [(0.219, -0.03), (0.222, -0.022), (0.236, -0.018), (0.241, -0.02), (0.239, -0.036)], hub, ALLOY, 44, both=True)
    # Behind the spokes: the brake disc with its bell and holes, the caliper; the wheel's back as seen from under the car.
    car.lathe("Gloss", [(0.001, -0.085), (0.075, -0.085), (0.078, -0.098), (0.158, -0.098), (0.16, -0.112)], hub, (0.2, 0.2, 0.205), 32, both=True)
    car.lathe("Trim", [(0.16, -0.112), (0.224, -0.112)], hub, DARK, 32, both=True)
    car.lathe("Trim", [(0.234, -0.215), (0.12, -0.19), (0.001, -0.19)], hub, DARK, 24, both=True)
    for k in range(18):
        t = math.radians(k * 20)
        car.lathe("Trim", [(0.005, -0.0975), (0.001, -0.0972)], (s + 0.118 * math.cos(t), 0.905, WHEEL + 0.118 * math.sin(t)), DARK, 6, both=True)
    car.box("Gloss", (s + 0.135, 0.822, WHEEL + 0.045), (0.07, 0.05, 0.16), (0.14, 0.14, 0.15), 0.01, both=True)
    turned = lambda t, along, aside=0.0: (along * math.cos(t) - aside * math.sin(t), along * math.sin(t) + aside * math.cos(t))
    for k in range(3):
        t = math.radians(113 + 120 * k)
        for e in (-1, 1):
            spoke(hub, turned(t, 0.055, e * 0.03), turned(t, 0.209, e * 0.082), 0.036, 0.047)
        panel = [turned(t, 0.075, -0.02), turned(t, 0.215, -0.062), turned(t, 0.215, 0.062), turned(t, 0.075, 0.02)]
        car.loft("Gloss", [np.array([(s - a, 0.905 + o, WHEEL + b) for a, b in panel]) for o in (-0.07, -0.05)], (0.085, 0.087, 0.092), both=True, crease=30.0)
        t += math.radians(60)
        for e in (-1, 1):
            spoke(hub, turned(t, 0.052, e * 0.017), turned(t, 0.221, e * 0.025), 0.02, 0.026)
    car.lathe("Gloss", [(0.001, 0.0045), (0.028, 0.002), (0.042, -0.005), (0.046, -0.016), (0.06, -0.02), (0.066, -0.05)], hub, (0.66, 0.67, 0.69), 28, both=True)
    for flip in BOTH:
        p = np.array([s, 0.9085, WHEEL]) * flip
        oval_ring(car, "Chrome", p, (0, flip[1], 0), (-1, 0, 0), (0, 0, 1), 0.044, 0.03, 0.004, 0.003, parts=16)
        oval_ring(car, "Chrome", p, (0, flip[1], 0), (-1, 0, 0), (0, 0, 1), 0.012, 0.026, 0.003, 0.003, parts=12)
    for k in range(6):
        t = math.radians(k * 60 + 53)
        at = (s - 0.07 * math.cos(t), 0.905, WHEEL + 0.07 * math.sin(t))
        car.lathe("Trim", [(0.001, -0.022), (0.0135, -0.022), (0.0135, -0.05)], at, DARK, 10, both=True)
        car.lathe("Chrome", [(0.001, -0.004), (0.007, -0.006), (0.0095, -0.011), (0.0095, -0.022)], at, WHITE, 6, both=True)

car.finish(os.path.join(ROOT, "src", "drafts", "aps-godot", "models", "car_fortuner.glb"), os.path.join(ROOT, "assets", "drafts", "3d", "car_fortuner.blend"))
