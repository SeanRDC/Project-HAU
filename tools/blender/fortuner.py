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
BACK = curve((1.12, 3.68), (1.25, 3.676), (1.35, 3.66), (1.55, 3.55), (1.7, 3.44), (1.78, 3.37))


def nose(y, z):
    return NOSE_AT(z) + BUMPER(y) + (LAMPS(y) - BUMPER(y)) * step(0.72, 1.0, z)


def lower(p):
    """The body below the windows, without its openings."""
    s, y, z = p[:, 0], np.abs(p[:, 1]), p[:, 2]
    belt = BELT(s)
    swell = 0.017 * bump(s, 0.0, 0.5) * bump(z, 0.85, 0.24) + 0.02 * bump(s, BASE, 0.55) * bump(z, 0.88, 0.26)
    flank = y - (WIDE(s) + FALL(z - belt) + swell - 0.022 * step(2.3, 2.6, s) * step(-0.12, 0.0, z - belt))
    edge = 0.47 + 0.11 * step(-0.85, 0.45, s)
    ridge = 0.017 * step(edge - 0.035, edge + 0.035, y) * (1 - step(edge + 0.07, edge + 0.24, y))
    lid = z - (HOOD(s) + (belt + 0.012 - HOOD(s)) * np.maximum(CROSS(y), step(0.7, 0.95, s)) + ridge * step(0.8, 0.6, s))
    lean = (nose(y + 0.01, z) - nose(y - 0.01, z)) / 0.02
    ahead = (nose(y, z) - s) / np.sqrt(1 + lean ** 2)
    lean = (TAIL_ROUND(y + 0.01) - TAIL_ROUND(y - 0.01)) / 0.02
    behind = (s - TAIL_AT(z) + TAIL_ROUND(y) + 0.032 * step(0.0, 0.05, -convex(HOLLOW, y, z))) / np.sqrt(1 + lean ** 2)
    f = smax(flank, lid, 0.035)
    f = smax(f, ahead, 0.045)
    f = smax(f, behind, 0.05)
    return smax(f, (0.455 + 0.05 * step(-0.3, -0.9, s) + 0.045 * step(3.1, 3.8, s)) - z, 0.03)


def cabin(p):
    s, y, z = p[:, 0], np.abs(p[:, 1]), p[:, 2]
    flank = (y - CABIN(z) + 0.05 * step(1.4, 0.3, s) + 0.055 * step(2.5, 3.6, s)) * 0.93
    f = smax(flank, z - ROOF(s) + 0.02 * (y / 0.55) ** 2, 0.07)
    f = smax(f, (SCREEN(z) + 0.17 * (y / 0.65) ** 2 - s) * 0.55, 0.04)
    f = smax(f, (s - BACK(z) + 0.085 * (y / 0.65) ** 2) * 0.8, 0.06)
    return smax(f, 1.12 - z, 0.02)


GRILLE = [(-0.54, 1.03), (0.54, 1.03), (0.455, 0.8), (-0.455, 0.8)]
INTAKE = [(-0.53, 0.69), (0.53, 0.69), (0.43, 0.572), (-0.43, 0.572)]
FOG = [(0.68, 0.752), (0.835, 0.775), (0.842, 0.57), (0.795, 0.515), (0.755, 0.53)]
ROOM = 0.022  # (the net's openings are cut this much wider, with its coarse edge; rim() draws the true one)
wells = lambda s, z: np.minimum(np.hypot(s, z - WHEEL), np.hypot(s - BASE, z - WHEEL)) - ARCH


def openings(p):
    """Negative inside an opening: the wheels', the grille, the air intake."""
    s, y, z = p[:, 0], np.abs(p[:, 1]), p[:, 2]
    well = np.maximum(wells(s, z), 0.56 - y)
    ahead = s - nose(y, z)
    holes = np.minimum(np.maximum(convex(GRILLE, y, z) - ROOM, ahead - 0.07), np.maximum(convex(INTAKE, y, z) - ROOM, ahead - 0.08))
    return np.minimum(well, holes)


def body(p):
    return np.maximum(lower(p), -openings(p))


def zones(p):
    dark = (openings(p) < 0.012) & (lower(p) < -0.014)
    return [("Trim",) + BLACK if d or q[2] < 0.468 else ("Paint",) + WHITE for d, q in zip(dark, p)]


print(car.shell(body, (-0.55, 3.3, 0.5, 0.62, 0.86), 0.022, zones, lambda p: openings(p) < 0.03, 8500))
print(car.shell(cabin, (1.35, 2.9, 0.32, 1.3, 1.52), 0.03, lambda p: [("Paint",) + WHITE] * len(p), lambda p: np.zeros(len(p), bool), 2400))

inside = lambda s0: (lambda a, b: (np.stack([0 * a + s0, a, b], 1), np.array([-1.0, 0.0, 0.0])))
screen = inside(1.7)
for hole in (GRILLE, INTAKE):
    car.rim("Paint", lower, front, hole, 0.075, deep=0.06, both=False)
roof = lambda a, b: (np.stack([a, b, 0 * a + 1.4], 1), np.array([0.0, 0.0, 1.0]))
left = lambda a, b: (np.stack([a, 0 * a, b], 1), np.array([0.0, -1.0, 0.0]))


def on(f, view, a, b, lift=0.0):
    """The point of the body under (a, b) of a view, and which way it faces there."""
    o, d = view(np.array([a], float), np.array([b], float))
    p = hit(f, o, np.broadcast_to(d, o.shape))
    n = normals(f, p)[0]
    return p[0] + n * lift, n


# --- Glass -----------------------------------------------------------------------------------------------------------
# Black frames first (pillars and the painted edges of the glass), then the panes on them, all tinted dark as most are.
FRAME = (0.018, 0.018, 0.02)
car.patch("Gloss", cabin, screen, [(-0.69, 1.32), (-0.4, 1.297), (0, 1.29), (0.4, 1.297), (0.69, 1.32), (0.635, 1.45), (0.565, 1.63), (0.535, 1.688), (0.3, 1.706), (0, 1.71), (-0.3, 1.706), (-0.535, 1.688), (-0.565, 1.63), (-0.635, 1.45)], 0.004, colour=FRAME, both=False)
car.patch("Glass", cabin, screen, [(-0.655, 1.348), (-0.4, 1.328), (0, 1.322), (0.4, 1.328), (0.655, 1.348), (0.608, 1.46), (0.54, 1.625), (0.51, 1.675), (0.3, 1.69), (0, 1.694), (-0.3, 1.69), (-0.51, 1.675), (-0.54, 1.625), (-0.608, 1.46)], 0.008, both=False)
car.patch("Gloss", cabin, side, [(0.74, 1.19), (0.865, 1.36), (1.02, 1.53), (1.14, 1.62), (1.3, 1.668), (1.6, 1.688), (2.25, 1.692), (2.9, 1.672), (3.32, 1.64), (3.475, 1.365), (3.0, 1.375), (2.62, 1.38), (2.42, 1.32), (2.24, 1.275), (1.55, 1.23)], 0.004, colour=FRAME)
PANES = [[(0.86, 1.215), (0.91, 1.36), (1.06, 1.52), (1.17, 1.605), (1.3, 1.643), (1.475, 1.654), (1.445, 1.24)],
         [(1.645, 1.258), (1.665, 1.665), (2.215, 1.668), (2.215, 1.288)],
         [(2.265, 1.3), (2.265, 1.63), (2.475, 1.372), (2.4, 1.332)],
         [(2.62, 1.4), (2.345, 1.672), (2.9, 1.655), (3.215, 1.63), (3.385, 1.378), (3.0, 1.393)]]
for pane in PANES:
    car.patch("Glass", cabin, side, pane, 0.008)
car.patch("Gloss", cabin, rear, [(-0.74, 1.35), (0.74, 1.35), (0.635, 1.68), (-0.635, 1.68)], 0.004, colour=FRAME, both=False)
car.patch("Glass", cabin, rear, [(-0.665, 1.375), (0.665, 1.375), (0.575, 1.672), (-0.575, 1.672)], 0.008, both=False)
# (the pillar between the last side window and the back one is black too)
car.patch("Gloss", cabin, corner(3.0, 0.3, 135), [(100, 1.372), (120, 1.364), (145, 1.358), (168, 1.356), (168, 1.655), (145, 1.65), (120, 1.645), (102, 1.64)], 0.005, colour=FRAME, grid=0.035)
# The smoked rain visors over the doors' windows, fitted to most cars there.
car.patch("Gloss", cabin, side, [(0.85, 1.35), (1.0, 1.52), (1.13, 1.622), (1.3, 1.666), (1.5, 1.676), (1.5, 1.613), (1.31, 1.598), (1.18, 1.548), (1.03, 1.44)], 0.024, 0.02, (0.03, 0.03, 0.034))
car.patch("Gloss", cabin, side, [(1.62, 1.68), (2.24, 1.683), (2.27, 1.63), (1.62, 1.62)], 0.024, 0.02, (0.03, 0.03, 0.034))
# Heating wires across the back window, a sticker inside the windscreen, the mirror's foot.
for z in (1.43, 1.47, 1.51, 1.55, 1.59, 1.63):
    half = 0.66 - (z - 1.375) * 0.3
    car.ribbon("Gloss", cabin, rear, [(-half, z), (0, z), (half, z)], 0.004, 0.0095, (0.09, 0.06, 0.05), both=False)
car.patch("Trim", cabin, screen, [(-0.6, 1.365), (-0.52, 1.36), (-0.51, 1.395), (-0.59, 1.4)], 0.0095, 0.0, (0.75, 0.76, 0.7), both=False)
# Dark seats and the wheel, seen faintly through the windscreen.
for y in (-0.36, 0.36):
    car.patch("Glass", cabin, screen, [(y - 0.17, 1.36), (y - 0.15, 1.5), (y - 0.08, 1.54), (y - 0.08, 1.6), (y + 0.08, 1.6), (y + 0.08, 1.54), (y + 0.15, 1.5), (y + 0.17, 1.36)], 0.0088, 0.0, both=False)

# --- Chrome along the windows, the doors' gaps -----------------------------------------------------------------------
BELT_LINE = [(0.8, 1.196), (1.2, 1.216), (1.55, 1.236), (2.0, 1.262), (2.24, 1.28), (2.36, 1.308), (2.5, 1.358), (2.62, 1.385), (2.8, 1.387), (3.1, 1.377), (3.44, 1.352)]
car.ribbon("Chrome", smooth_both := (lambda p: smin(lower(p), cabin(p), 0.02)), side, BELT_LINE, 0.019, 0.012, WHITE)
car.ribbon("Chrome", smooth_both, rear, [(-0.735, 1.352), (0, 1.36), (0.735, 1.352)], 0.02, 0.01, WHITE, both=False)
GAP = 0.02  # (wider than on the real car: thinner ones break up into dots at the game's pixel size)
car.ribbon("Trim", lower, side, [(0.475, 1.185), (0.468, 1.0), (0.478, 0.75), (0.52, 0.55), (0.6, 0.49)], GAP)
car.ribbon("Trim", lower, side, [(1.545, 1.232), (1.545, 0.9), (1.56, 0.6), (1.57, 0.49)], GAP)
car.ribbon("Trim", lower, side, [(2.645, 1.38), (2.655, 1.15), (2.65, 0.895)], GAP, round_=0)
car.ribbon("Trim", lower, side, [(0.6, 0.49), (1.4, 0.487), (2.2, 0.49)], GAP, round_=0)
car.ribbon("Trim", lower, left, [(2.93, 1.215), (3.1, 1.215), (3.12, 1.19), (3.12, 1.06), (3.1, 1.035), (2.95, 1.035), (2.92, 1.06), (2.91, 1.19)], 0.015, closed=True, both=False)
# The bonnet's edge from the grille over the lamps to the windscreen's corner.
car.ribbon("Trim", lower, top, [(-0.78, 0.6), (-0.58, 0.72), (-0.3, 0.795), (0.1, 0.8), (0.42, 0.775), (0.58, 0.735)], GAP)
# The bumpers' joints with the wings: from the lamps to the arches.
car.ribbon("Trim", lower, side, [(-0.56, 0.945), (-0.47, 0.86), (-0.4, 0.76)], 0.016)
car.ribbon("Trim", lower, side, [(3.6, 1.05), (3.45, 0.95), (3.33, 0.87), (3.24, 0.72)], 0.016)
# The tailgate.
car.ribbon("Trim", lower, rear, [(0.715, 1.345), (0.725, 1.2), (0.72, 1.04), (0.69, 0.9), (0.62, 0.79), (0.54, 0.757)], GAP)
car.ribbon("Trim", lower, rear, [(-0.54, 0.757), (0, 0.748), (0.54, 0.757)], GAP, both=False)

# --- The front -------------------------------------------------------------------------------------------------------
face = inside(0.0)
half_at = lambda z: 0.41 + (z - 0.69) * 0.33
for z in np.arange(0.835, 1.03, 0.024):  # fine black slats behind the bars
    car.patch("Trim", lower, face, [(-half_at(z), z - 0.004), (half_at(z), z - 0.004), (half_at(z), z + 0.004), (-half_at(z), z + 0.004)], -0.03, 0.03, (0.05, 0.05, 0.055), grid=0.12, both=False)
for z in (0.592, 0.612, 0.632, 0.652, 0.672):
    half = 0.44 + (z - 0.58) * 0.8
    car.patch("Trim", lower, face, [(-half, z - 0.005), (half, z - 0.005), (half, z + 0.005), (-half, z + 0.005)], -0.02, 0.04, (0.06, 0.06, 0.065), grid=0.12, both=False)
for z, thick, hump in ((0.985, 0.012, 0.012), (0.908, 0.014, 0.014), (0.822, 0.019, 0.01)):  # the three chrome bars, swelling towards their ends
    h = half_at(z) + 0.02
    car.patch("Chrome", lower, face, [(h, z + thick), (0.14, z + thick * 0.75), (0.14, z - thick * 0.4), (0.22, z - thick * 0.6), (0.3, z - thick - hump), (h - 0.01, z - thick - hump * 0.4)], 0.006, 0.05, grid=0.05)
car.patch("Chrome", lower, face, [(-0.16, 0.838), (0.16, 0.838), (0.16, 0.808), (-0.16, 0.808)], 0.006, 0.05, grid=0.05, both=False)
car.patch("Chrome", lower, face, [(0.515, 1.036), (0.612, 1.045), (0.58, 0.95), (0.508, 0.712), (0.425, 0.712), (0.455, 0.82)], 0.022, 0.05, grid=0.04)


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

# The headlamps, wrapped round the corner: dark inside, a chrome lid along the top, a row of small lights, the projector.
eye = corner(-0.15, 0.25, 55)
car.patch("Gloss", lower, eye, eye.spread([(-0.8, 0.592, 1.048), (-0.66, 0.705, 1.075), (-0.45, 0.8, 1.098), (-0.2, 0.868, 1.118), (-0.33, 0.85, 1.04), (-0.46, 0.815, 0.962), (-0.56, 0.775, 0.93), (-0.66, 0.72, 0.932), (-0.71, 0.68, 0.962), (-0.82, 0.575, 0.966)]), 0.006, 0.02, (0.07, 0.075, 0.08), grid=0.035)
car.patch("Chrome", lower, eye, eye.spread([(-0.8, 0.59, 1.052), (-0.66, 0.705, 1.08), (-0.45, 0.8, 1.103), (-0.2, 0.868, 1.121), (-0.3, 0.85, 1.088), (-0.46, 0.8, 1.074), (-0.66, 0.705, 1.052), (-0.8, 0.59, 1.028)]), 0.011, 0.01, grid=0.03)
for k in range(6):
    t = k / 5.0
    a = eye.spread([(-0.795 + 0.17 * t, 0.605 + 0.125 * t, 1.012 + 0.014 * t)])[0]
    car.patch("Gloss", lower, eye, [(a[0] - 1.35, a[1] - 0.013), (a[0] + 1.0, a[1] - 0.013), (a[0] + 1.35, a[1] + 0.013), (a[0] - 1.0, a[1] + 0.013)], 0.013, 0.008, (0.86, 0.9, 0.95), grid=0.03)
car.patch("Gloss", lower, eye, eye.spread([(-0.8, 0.6, 0.99), (-0.7, 0.69, 0.995), (-0.69, 0.69, 0.977), (-0.8, 0.6, 0.973)]), 0.011, 0.006, (0.7, 0.72, 0.74), grid=0.03)
for a, z, r, lens in ((0.0, 1.005, 0.047, 0.036), (-12.5, 1.0, 0.026, 0.018)):
    a += eye.spread([(-0.57, 0.77, 1.0)])[0][0]
    p, n = on(lower, eye, a, z, 0.008)
    across = np.cross((0, 0, 1), n)
    across /= np.linalg.norm(across)
    up = np.cross(n, across)
    for flip in (np.array([1.0, 1.0, 1.0]), np.array([1.0, -1.0, 1.0])):
        oval_ring(car, "Chrome", p * flip, n * flip, across * flip, up * flip, r * 2, r * 2, 0.014, 0.012, parts=20)
        oval(car, "Gloss", p * flip, n * flip, across * flip, up * flip, lens * 2, lens * 2, 0.014, (0.3, 0.36, 0.42), parts=16)
car.patch("Gloss", lower, eye, eye.spread([(-0.46, 0.812, 1.056), (-0.32, 0.853, 1.076), (-0.36, 0.845, 1.045), (-0.46, 0.812, 1.01)]), 0.011, 0.006, (0.42, 0.43, 0.45), grid=0.03)
car.patch("Gloss", lower, eye, eye.spread([(-0.44, 0.82, 0.998), (-0.38, 0.838, 1.026), (-0.41, 0.83, 0.985)]), 0.011, 0.006, (0.5, 0.2, 0.04), grid=0.03)

# The fog lamps in their dark corners, the chrome hooks round them.
hook = [(0.684, 0.684), (0.728, 0.678), (0.752, 0.62), (0.79, 0.57), (0.824, 0.58), (0.836, 0.62), (0.85, 0.585), (0.836, 0.53), (0.797, 0.497), (0.752, 0.51), (0.712, 0.58)]
car.patch("Gloss", lower, face, FOG, 0.004, 0.02, (0.02, 0.02, 0.022), grid=0.04)
car.patch("Chrome", lower, face, hook, 0.012, 0.05, grid=0.03)
car.ribbon("Chrome", lower, face, [(0.672, 0.752), (0.75, 0.772), (0.825, 0.784), (0.846, 0.75), (0.848, 0.62)], 0.012, 0.01, WHITE)
p, n = on(lower, face, 0.775, 0.69, 0.022)
for flip in (np.array([1.0, 1.0, 1.0]), np.array([1.0, -1.0, 1.0])):
    aim = np.array([-0.9, 0.42, 0.0]) * flip
    across = np.array([-0.42, -0.9, 0.0]) * flip
    oval_ring(car, "Chrome", p * flip, aim, across, (0, 0, 1), 0.085, 0.085, 0.014, 0.014, parts=18)
    oval(car, "Gloss", p * flip, aim, across, (0, 0, 1), 0.08, 0.08, 0.012, (0.55, 0.6, 0.64), parts=16)
# The black lip under the bumper.
car.patch("Trim", lower, face, [(-0.7, 0.51), (0.7, 0.51), (0.66, 0.478), (-0.66, 0.478)], 0.006, 0.03, BLACK, grid=0.1, both=False)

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
car.box("Gloss", (0.588, 0.99, 1.258), (0.012, 0.13, 0.014), (0.75, 0.42, 0.12), 0.004, both=True)
car.loft("Glass", [np.stack([np.full(16, s), 0.98 + 0.088 * k * np.cos(np.linspace(0, 2 * math.pi, 16, endpoint=False)), 1.275 + 0.066 * k * np.sin(np.linspace(0, 2 * math.pi, 16, endpoint=False))], 1) for s, k in ((0.745, 1.0), (0.766, 0.97))], both=True)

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
car.patch("Gloss", lower, back, back.spread([(3.757, 0.334, 1.19), (3.745, 0.55, 1.222), (3.71, 0.7, 1.243), (3.62, 0.8, 1.258), (3.4, 0.865, 1.27), (3.14, 0.893, 1.268), (3.26, 0.885, 1.205), (3.4, 0.875, 1.135), (3.5, 0.86, 1.09), (3.6, 0.82, 1.062), (3.69, 0.73, 1.058), (3.73, 0.62, 1.108), (3.75, 0.46, 1.158)]), 0.011, 0.03, DEEP, grid=0.035)
car.patch("Gloss", lower, back, back.spread([(3.755, 0.37, 1.194), (3.745, 0.55, 1.214), (3.71, 0.7, 1.234), (3.62, 0.8, 1.249), (3.4, 0.865, 1.26), (3.18, 0.893, 1.261), (3.3, 0.882, 1.226), (3.5, 0.86, 1.205), (3.63, 0.79, 1.195), (3.72, 0.68, 1.19), (3.75, 0.5, 1.186)]), 0.015, 0.008, RED, grid=0.035)
car.patch("Gloss", lower, back, back.spread([(3.4, 0.872, 1.165), (3.52, 0.852, 1.168), (3.63, 0.79, 1.165), (3.72, 0.68, 1.16), (3.735, 0.62, 1.145), (3.66, 0.76, 1.142), (3.52, 0.852, 1.14), (3.42, 0.872, 1.14)]), 0.015, 0.008, RED, grid=0.035)
car.patch("Gloss", lower, back, back.spread([(3.49, 0.86, 1.112), (3.6, 0.82, 1.12), (3.68, 0.74, 1.118), (3.685, 0.735, 1.075), (3.6, 0.82, 1.075)]), 0.015, 0.008, (0.4, 0.4, 0.41), grid=0.03)
for lift in (0.0,):  # the bright threads of light in them
    car.ribbon("Gloss", lower, back, back.spread([(3.75, 0.45, 1.201), (3.71, 0.7, 1.217), (3.62, 0.8, 1.226), (3.4, 0.865, 1.236), (3.27, 0.885, 1.24)]), 0.007, 0.0175, (0.85, 0.09, 0.07), round_=3)
car.patch("Chrome", lower, rear, [(-0.6, 1.118), (-0.5, 1.15), (-0.345, 1.182), (0, 1.188), (0.345, 1.182), (0.5, 1.15), (0.6, 1.118), (0.42, 1.124), (0, 1.128), (-0.42, 1.124)], 0.016, 0.03, both=False)
for k, letter in enumerate("FORTUNER"):
    y = (k - 3.5) * 0.082
    q, n = on(lower, rear, y, 1.158, 0.0195)
    n[1] = 0.0
    car.text("Gloss", letter, q, 0.031, (0.05, 0.05, 0.055), n, (0, 1, 0), np.cross(n, (0, 1, 0)), deep=0.005, slant=0.15)
p, n = on(lower, rear, 0.0, 1.262, 0.004)
badge(p, (0.97, 0, 0.24), (0, 1, 0), 0.142)
# The number plate in the tailgate's hollow, its lamp over it.
p, _ = on(lower, rear, 0.0, 1.02, 0.003)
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

ALLOY, POCKET = (0.56, 0.57, 0.59), (0.045, 0.046, 0.05)
for s in (0.0, BASE):
    tyre(car, s, 0.905, WHEEL, WHEEL, 0.262, 0.234)
    hub = (s, 0.905, WHEEL)
    car.lathe("Trim", [(0.225, -0.2), (0.218, -0.06), (0.222, -0.04)], hub, POCKET, 40, both=True)
    car.lathe("Gloss", [(0.222, -0.04), (0.234, -0.026), (0.24, -0.02), (0.238, -0.036)], hub, ALLOY, 40, both=True)
    car.lathe("Trim", [(0.001, -0.085), (0.16, -0.085), (0.162, -0.1), (0.224, -0.1)], hub, (0.05, 0.05, 0.053), 32, both=True)
    car.lathe("Trim", [(0.234, -0.215), (0.12, -0.19), (0.001, -0.19)], hub, DARK, 24, both=True)  # (the wheel seen from under the car)
    car.box("Trim", (s + 0.13, 0.81, WHEEL + 0.04), (0.07, 0.05, 0.15), (0.09, 0.09, 0.1), 0.01, both=True)
    for k in range(6):  # six pairs of spokes: dark sides, a cut bright face
        for lean in (-1, 1):
            face_, back_ = [], []
            for r, wide, out in ((0.045, 0.034, -0.03), (0.09, 0.034, -0.022), (0.16, 0.038, -0.024), (0.226, 0.05, -0.03)):
                a = math.radians(k * 60 + 90) + lean * (math.radians(8.0) + math.radians(5.5) * (r / 0.226))
                r_, t_ = np.array([math.cos(a), 0, math.sin(a)]), np.array([-math.sin(a), 0, math.cos(a)])
                middle = np.array(hub) + r_ * r
                for ring, w, o0, o1 in ((face_, wide * 0.5, out - 0.008, out), (back_, wide * 0.5 + 0.005, out - 0.045, out - 0.004)):
                    ring.append(np.array([middle - t_ * w + np.array([0, o0, 0]), middle + t_ * w + np.array([0, o0, 0]), middle + t_ * w * 0.92 + np.array([0, o1, 0]), middle - t_ * w * 0.92 + np.array([0, o1, 0])]))
            car.loft("Trim", back_, POCKET, both=True, crease=30.0)
            car.loft("Gloss", face_, ALLOY, both=True, crease=30.0)
    car.lathe("Gloss", [(0.066, -0.04), (0.064, -0.022), (0.05, -0.014), (0.046, -0.004), (0.03, 0.002), (0.001, 0.004)][::-1], hub, (0.6, 0.61, 0.63), 24, both=True)
    for k in range(6):
        a = math.radians(k * 60 + 60)
        car.lathe("Trim", [(0.01, -0.03), (0.01, -0.008), (0.001, -0.004)][::-1], (s + 0.082 * math.cos(a), 0.905, WHEEL + 0.082 * math.sin(a)), (0.3, 0.3, 0.31), 6, both=True)

car.finish(os.path.join(ROOT, "src", "drafts", "aps-godot", "models", "car_fortuner.glb"), os.path.join(ROOT, "assets", "drafts", "3d", "car_fortuner.blend"))
