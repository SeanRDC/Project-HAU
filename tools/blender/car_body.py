# What the cars after the Fortuner share, on top of car_kit.py: a body and a cabin from a dozen curves, windows with a cabin
# behind them, pockets for lamps and grilles, wheels, mirrors, handles, plates. A car's own script gives the curves and draws
# its face, its tail and its wheels. Axes as in car_kit.py: s back from the front axle, y out from the middle, z up.
import math
import os
import numpy as np
import bpy
from car_kit import *
import car_kit

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
FRAME, TINTED, DIM = (0.018, 0.018, 0.02), (0.012, 0.018, 0.02), (0.02, 0.021, 0.024)
BOTH = (np.array([1.0, 1.0, 1.0]), np.array([1.0, -1.0, 1.0]))
ZERO = curve((0, 0), (1, 0))
face = lambda a, b: (np.stack([0 * a, a, b], 1), np.array([-1.0, 0.0, 0.0]))
roof = lambda a, b: (np.stack([a, b, 0 * a + 1.1], 1), np.array([0.0, 0.0, 1.0]))
left = lambda a, b: (np.stack([a, 0 * a, b], 1), np.array([0.0, -1.0, 0.0]))


def table(f):
    """A curve looked up in a table, half a millimetre apart: the body is asked for its shape many thousand times."""
    x = np.linspace(-1.5, 5.0, 13001)
    known = np.asarray(f(x), float)
    return lambda at: np.interp(at, x, known)


def leaning(low, high, deep=0.35):
    """A view square on a leaning window: from (s, z) `low` to `high` on its middle line; an outline's b runs up along it."""
    low, high = np.array(low, float), np.array(high, float)
    up = (high - low) / np.linalg.norm(high - low)
    out = np.array([-up[1], up[0]]) if up[0] > 0 else np.array([up[1], -up[0]])  # (outwards: ahead or behind, and up)
    start = low - out * deep

    def at(a, b):
        return np.stack([start[0] + up[0] * b, a, start[1] + up[1] * b], 1), np.array([out[0], 0.0, out[1]])
    at.flat = lambda p: (p[:, 1], (p[:, 0] - low[0]) * up[0] + (p[:, 2] - low[1]) * up[1])
    at.out = np.array([out[0], 0.0, out[1]])
    return at


class Body:
    # Curves every car gives: WIDE BELT (of s), FALL (of the height over the belt), HOOD (of s: bonnet, then the boot's lid),
    # CROSS (of y: how the lid falls to the belt), NOSE_AT TAIL_AT (of z), BUMPER LAMPS TAIL_ROUND (of y), CABIN SCREEN BACK
    # (of z), ROOF TAPER (of s).
    SILL = staticmethod(curve((0, 0.2), (3, 0.2)))
    swells = ()          # (s, z, how far along, how far up, how much): bulges, over the wheels mostly
    creases = ()         # (line z of s, depth, over how far up, s in from-to, s out from-to, +1 draws in above it, -1 below)
    facets = staticmethod(lambda y, z: 0.0)
    dents = staticmethod(lambda y, z: 0.0)   # (the same for the tail)
    lamp_z = (0.55, 0.85)                    # (where the nose turns from the bumper's plan to the lamps')
    cowl, deck = (0.62, 0.85), (9.0, 9.1)    # (s where the bonnet ends; where the boot's lid begins)
    ridge = None                             # (y at the nose, y at the windscreen, height): the bonnet's two folds
    bows = (0.17, 0.12)                      # (how far the windscreen and the back window curve round)
    blend = (9.0, 9.1, 0.1)                  # (from which s the cabin flows into the body, and how softly)
    low = 0.8                                # (the cabin's hidden lower end)
    round_ = (0.035, 0.045, 0.05, 0.03)      # (edges: lid, nose, tail, underneath)
    top_round = 0.07
    well_in = 0.54
    dusty = 0.42

    def __init__(self, name, nose, tail, base, wheel, arch, **given):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.context.preferences.filepaths.save_version = 0
        self.id, self.ends, self.base, self.wheel, self.arch = name.lower(), (nose, tail), base, wheel, arch
        self.__dict__.update({k: table(g) if k.isupper() else g for k, g in given.items()})
        self.SILL = given.get("SILL") and self.SILL or table(Body.SILL)
        self.car = Car(name, (nose + tail) / 2)
        self.car.tint = self.shade
        self.pockets, self.edges, self.panes = [], [], []
        self.wide_open = 0.018  # (how much wider than drawn the net's wheel openings are: arches() draws their edge)
        self.sheets = [None, None]  # (the windscreen and the back window: their view and outline)

    # --- The shape ---

    def nose(self, y, z):
        return self.NOSE_AT(z) + self.BUMPER(y) + (self.LAMPS(y) - self.BUMPER(y)) * step(*self.lamp_z, z) + self.facets(y, z)

    def lower(self, p):
        """The body below the windows, without its openings."""
        s, y, z = p[:, 0], np.abs(p[:, 1]), p[:, 2]
        belt = self.BELT(s)
        flank = y - (self.WIDE(s) + self.FALL(z - belt))
        for s0, z0, ds, dz, much in self.swells:
            flank = flank - much * bump(s, s0, ds) * bump(z, z0, dz)
        for line, deep, over, a, b, way in self.creases:
            flank = flank + deep * step(-over / 2, over / 2, (z - line(s)) * way) * step(a[0], a[1], s) * step(b[1], b[0], s) * (1.0 if way > 0 else step(0.24, 0.36, z))
        lid = self.HOOD(s)
        mix = np.maximum(self.CROSS(y), step(*self.cowl, s) * step(self.deck[1], self.deck[0], s))
        lid = lid + (belt + 0.01 - lid) * mix
        if self.ridge:
            edge = self.ridge[0] + (self.ridge[1] - self.ridge[0]) * step(-0.8, 0.35, s)
            lid = lid + self.ridge[2] * step(edge - 0.02, edge + 0.02, y) * (1 - step(edge + 0.06, edge + 0.22, y)) * step(self.cowl[1], self.cowl[0], s)
        lean = (self.nose(y + 0.01, z) - self.nose(y - 0.01, z)) / 0.02
        ahead = (self.nose(y, z) - s) / np.sqrt(1 + lean ** 2)
        lean = (self.TAIL_ROUND(y + 0.01) - self.TAIL_ROUND(y - 0.01)) / 0.02
        behind = (s - self.TAIL_AT(z) + self.TAIL_ROUND(y) + self.dents(y, z)) / np.sqrt(1 + lean ** 2)
        f = smax(flank, z - lid, self.round_[0])
        f = smax(f, ahead, self.round_[1])
        f = smax(f, behind, self.round_[2])
        return smax(f, self.SILL(s) - z, self.round_[3])

    def cabin(self, p):
        s, y, z = p[:, 0], np.abs(p[:, 1]), p[:, 2]
        flank = (y - self.CABIN(z) + self.TAPER(s)) * 0.93
        f = smax(flank, z - self.ROOF(s) + 0.02 * (y / 0.55) ** 2, self.top_round)
        for curve_, bow, way, soft in ((self.SCREEN, self.bows[0], -1.0, 0.04), (self.BACK, -self.bows[1], 1.0, 0.05)):
            slope = (curve_(z + 0.02) - curve_(z - 0.02)) / 0.04
            f = smax(f, (s - curve_(z) - bow * (y / 0.65) ** 2) * way / np.sqrt(1 + slope ** 2), soft)
        return smax(f, self.low - z, 0.02)

    def skin(self, p):
        """Both together: a hard line between them along the windows, one flowing surface behind."""
        a, b, s = self.lower(p), self.cabin(p), p[:, 0]
        return np.where(s < self.blend[0], np.minimum(a, b), smin(a, b, 0.002 + self.blend[2] * step(*self.blend[:2], s)))

    def wells(self, s, z):
        return np.minimum(np.hypot(s, z - self.wheel), np.hypot(s - self.base, z - self.wheel)) - self.arch

    def openings(self, p):
        return np.maximum(self.wells(p[:, 0], p[:, 2]) - self.wide_open, self.well_in - np.abs(p[:, 1]))

    def arches(self, wide=0.074, colour=WHITE, material="Paint", lift=0.004):
        """The crisp edge round each wheel opening, folded in at its inner side."""
        for middle in (0.0, self.base):
            low = float(self.SILL(middle)) + 0.004 - self.wheel
            ends = [math.asin(max(-0.95, low / self.arch)), math.pi - math.asin(max(-0.95, low / self.arch))]
            a = np.linspace(*ends, 45)
            rows = [(wide, -0.003), (wide * 0.8, lift * 0.6), (wide * 0.45, lift), (wide * 0.15, lift), (0.004, lift * 0.7), (0.0, -0.002)]
            verts, norms = [], []
            for out, up in rows:
                p, n = self.spread(side, np.stack([middle + (self.arch + out) * np.cos(a), np.maximum(self.wheel + (self.arch + out) * np.sin(a), low + self.wheel)], 1))
                verts.append(p + n * up)
                norms.append(n)
            inside = verts[-1] * [1.0, 0.0, 1.0] + np.array([0.0, 1.0, 0.0]) * (verts[-1][:, 1:2] - 0.07)
            n, count = len(a), len(rows)
            verts, norms = np.concatenate(verts), np.concatenate(norms)
            quads = [car_kit._facing((k * n + i, k * n + i + 1, (k + 1) * n + i + 1, (k + 1) * n + i), verts, norms) for k in range(count - 1) for i in range(n - 1)]
            self.car.add(material, verts, quads, colour, norms, both=True)
            fold = np.concatenate([verts[-n:], inside])
            way = np.concatenate([np.stack([-np.cos(a), 0 * a, -np.sin(a)], 1)] * 2)
            self.car.add("Trim", fold, [car_kit._facing((i, i + 1, n + i + 1, n + i), fold, way) for i in range(n - 1)], BLACK, both=True)

    def shade(self, p):
        """The paint is not one flat colour: dust from the road low down, darker round the wheels."""
        s, y, z = p[:, 0], np.abs(p[:, 1]), p[:, 2]
        dust = self.dusty * step(0.62, 0.2, z) ** 1.5
        round_ = 0.3 * np.exp(-np.maximum(self.wells(s, z), 0.0) / 0.045) * (y > 0.6)
        return (1 - dust[:, None] * (1 - np.array([0.74, 0.63, 0.5]))) * (1 - round_)[:, None]

    # --- Points on it ---

    def on(self, view, a, b, lift=0.0):
        """The point of the car under (a, b) of a view, and which way it faces there."""
        o, d = view(np.array([a], float), np.array([b], float))
        p = hit(self.skin, o, np.broadcast_to(d, o.shape))
        n = normals(self.skin, p)[0]
        return p[0] + n * lift, n

    def spread(self, view, points):
        """on() for many points at once."""
        points = np.array(points, float)
        o, d = view(points[:, 0], points[:, 1])
        p = hit(self.skin, o, np.broadcast_to(d, o.shape))
        return p, normals(self.skin, p)

    def F(self, *points):
        """Points given as seen from the front (y, z); S from the side (s, z), R from behind (y, z)."""
        return list(self.spread(face, points)[0])

    def S(self, *points):
        return list(self.spread(side, points)[0])

    def R(self, *points):
        return list(self.spread(rear, points)[0])

    # --- Pockets ---

    def pocket(self, view, outline, depth, wall=DIM, floor=DIM, both=True, wide=0.045, edge_colour=WHITE, grid=0.04):
        """A sunk place in the body (a lamp's, a grille's): the net is left open there, its edge, walls and a floor drawn."""
        self.pockets.append((view, outline))
        self.edges.append((len(self.pockets) - 1, wide, depth + 0.003, both, edge_colour, ("Gloss", wall), True))
        self.car.patch("Gloss", self.skin, view, outline, -depth, 0.0, floor, grid=grid, both=both)

    def recess(self, view, outline, inner, depth, wide=0.028, both=False):
        """A hollow in the paint itself: for the number plate."""
        self.pockets.append((view, outline))
        self.edges.append((len(self.pockets) - 1, wide, 0.004, both, WHITE, None, False))
        self.car.dish("Paint", self.skin, view, outline, inner, depth, both=both)

    def rims(self):
        """The painted edges round all of them, narrower where another one is near."""
        for k, wide, deep, both, colour, inside, sunk in self.edges:
            room = lambda p: np.clip(np.min([self.gap_of(other, p) for j, other in enumerate(self.pockets) if j != k] + [np.full(len(p), 1.0)], axis=0) - 0.003, 0.003, wide)
            self.car.rim("Paint", self.skin, *self.pockets[k], room, deep=deep, both=both, colour=colour, inside=inside, pocket=sunk)

    def gap_of(self, pocket, p):
        """How far from a pocket, negative in it."""
        view, outline = pocket
        if hasattr(view, "gap"):
            return np.where((p[:, 0] < 0.3) if view.turn < 90 else (p[:, 0] > self.base - 0.1), view.gap(outline, p), 1e9)
        if view is top:  # (a pickup's bed)
            return np.where((p[:, 2] > 1.0) & (p[:, 0] > 1.9), gap_to(outline, p[:, 0], p[:, 1]), 1e9)
        ahead = view(np.zeros(1), np.zeros(1))[1][0] < 0
        middle = np.abs(p[:, 1]) if min(a for a, _ in outline) >= 0 else p[:, 1]
        return np.where((p[:, 0] < -0.3) if ahead else (p[:, 0] > self.base + 0.3), gap_to(outline, middle, p[:, 2]), 1e9)

    def gap(self, p):
        """How far from the nearest pocket, negative in it."""
        return np.min([self.gap_of(pocket, p) for pocket in self.pockets], axis=0)

    # --- The windows ---

    def side_at(self, sheet, z, inset=0.0):
        """How far out the windscreen (0) or the back window (1) meets the cabin's side at a height, less `inset`."""
        curve_, bow = (self.SCREEN, self.bows[0]) if sheet == 0 else (self.BACK, -self.bows[1])
        y = 0.6
        for _ in range(8):
            y = float(self.CABIN(z)) - float(self.TAPER(float(curve_(z)) + bow * (y / 0.65) ** 2))
        return y - inset

    def pane_at(self, sheet, y, z):
        """The place (across, up along it) in that window's own view of its point at y and height z."""
        curve_, bow = (self.SCREEN, self.bows[0]) if sheet == 0 else (self.BACK, -self.bows[1])
        a, b = self.sheets[sheet][0].flat(np.array([[float(curve_(z)) + bow * (y / 0.65) ** 2, y, z]]))
        return float(a[0]), float(b[0])

    def glass(self, front, back, panes, frame, solid, front_edge=0.05, back_edge=0.05, dip=(0.012, 0.01), back_dip=(0.01, 0.01), back_frame=0.028, black=FRAME, clear=0.42, back_solid=0.7, wires=True, bare=()):
        """`front` and `back`: the windscreen's and back window's (lower z, upper z) at their corners, `dip` how much further they
        reach in the middle; `panes` the side windows and `frame` the black round them (or a list of such frames), as seen from the side; `solid` how
        dark each pane is; `bare` places all under the black where the paint's net is left out."""
        car = self.car
        for sheet, (curve_, (z0, z1), edge, dips) in enumerate(((self.SCREEN, front, front_edge, dip), (self.BACK, back, back_edge, back_dip))):
            view = leaning((float(curve_(z0)), z0), (float(curve_(z1)), z1))
            self.sheets[sheet] = (view, None)

            def across(z, inset, more, n=9):
                y = self.side_at(sheet, z, inset)
                return [self.pane_at(sheet, a, z + more * (1 - (a / y) ** 2)) for a in np.linspace(-y, y, n)]

            def ring(grow):
                low, high = z0 - grow * 0.55, z1 + grow * 0.55
                right = [self.pane_at(sheet, self.side_at(sheet, z, edge - grow), z) for z in np.linspace(low, high, 6)[1:-1]]
                return across(low, edge - grow, -dips[0]) + right + across(high, edge - grow, dips[1])[::-1] + [(-a, b) for a, b in right[::-1]]
            pane, round_ = ring(0.0), ring(back_frame if sheet else 0.03)
            self.sheets[sheet] = (view, pane)
            car.patch("Gloss", self.skin, view, round_, 0.006, 0.013, black, both=False, holes=[pane], behind=True)
            car.patch("Glass", self.skin, view, pane, 0.008, 0.0, TINTED + (back_solid if sheet else clear,), both=False)
            if sheet == 0:  # (the darker band along the windscreen's top)
                car.patch("Glass", self.skin, view, across(z1 - 0.035, edge + 0.005, dips[1]) + across(z1 - 0.002, edge + 0.005, dips[1])[::-1], 0.0085, 0.0, (0.01, 0.02, 0.05, 0.55), both=False)
            elif wires:
                for z in np.arange(z0 + 0.04, z1 - 0.02, 0.03 if z1 - z0 < 0.4 else 0.04):
                    car.ribbon("Gloss", self.skin, view, across(z, edge + 0.03, 0.0, 5), 0.004, 0.0095, (0.09, 0.06, 0.05), both=False)
        self.panes = list(panes) + list(bare)
        for one in frame if np.ndim(frame[0]) == 2 or isinstance(frame[0][0], (tuple, list)) else [frame]:
            low, high = min(s for s, _ in one), max(s for s, _ in one)
            car.patch("Gloss", self.skin, side, one, 0.006, 0.013, black, holes=[pane for pane in panes if low < sum(s for s, _ in pane) / len(pane) < high], behind=True)
        for pane, dark in zip(panes, solid):
            car.patch("Glass", self.skin, side, pane, 0.008, 0.0, TINTED + (dark,))

    def scuttle(self, z, ahead=0.09, half=0.68, lift=0.005):
        """The black tray between the bonnet and the windscreen, whose foot is at height z."""
        foot = lambda y: float(self.SCREEN(z)) + self.bows[0] * (y / 0.65) ** 2
        ys = np.linspace(-half, half, 9)
        self.car.patch("Trim", self.skin, top, [(foot(y) - ahead * (1 - 0.5 * (y / half) ** 2), y) for y in ys] + [(foot(y) + 0.02, y) for y in ys[::-1]], lift, 0.015, BLACK, grid=0.1, both=False, behind=True)

    def windows(self, p):
        """How far from the nearest pane, negative on it."""
        s, y, z = p[:, 0], np.abs(p[:, 1]), p[:, 2]
        gap = np.full(len(p), 1e9)
        for (view, pane), here in zip(self.sheets, (s < 1.6, s > 1.9)):
            a, b = view.flat(p)
            facing = np.abs(normals(self.cabin, p) @ view.out) > 0.75
            gap = np.where(here & facing, gap_to(pane, a, b), gap)
        for pane in self.panes:
            gap = np.minimum(gap, np.where(y > 0.5, gap_to(pane, s, z), 1e9))
        return gap

    def pass_(self, y=-0.52, z=1.03, wide=0.075):
        """The campus pass inside the windscreen: maroon and gold."""
        a, b = self.pane_at(0, y, z)
        for x0, y0, x1, y1, lift, colour in ((0, 0, wide, wide * 0.5, 0.0095, (0.3, 0.02, 0.045)), (0.012, 0.01, wide - 0.012, wide * 0.5 - 0.01, 0.0105, (0.8, 0.55, 0.12))):
            self.car.patch("Trim", self.skin, self.sheets[0][0], [(a + x0, b + y0), (a + x1, b + y0), (a + x1, b + y1), (a + x0, b + y1)], lift, 0.0, colour, both=False)

    def inside(self, sills, shift, rows, seat_colour, seam, panel=(0.04, 0.041, 0.044), trim=None, shelf=None, mirror=None, hang=(0.3, 0.11, 0.04), half=0.72, floor=0.42, foot_z=0.95):
        """What shows through the glass. `foot_z`: the windscreen's foot; `sills`: (s, z) just under the windows from front to back; `shift`: how far the dashboard
        lies from the Fortuner's (s, z); `rows`: seat()'s arguments; `shelf`: (s, z) from and to, behind the last seats."""
        car = self.car
        ds, dz = shift
        line = lambda inset, up, on_: [(s + on_ * (s > sills[-1][0] - 0.02), float(self.CABIN(z)) - float(self.TAPER(s)) - inset, z + up) for s, z in sills]
        tub(car, line(0.05, 0, 0), floor, (0.03, 0.029, 0.028), (0.06, 0.057, 0.053), line(0.014, 0.012, 0.08))
        section = [(0.6, 1.19), (0.78, 1.232), (0.95, 1.215), (1.03, 1.15), (1.02, 1.02), (0.96, 0.9), (0.6, 0.9)]
        car.loft("Trim", [np.array([(a + ds, y, b + dz) for a, b in section]) for y in (-half, half)], panel, crease=50.0)
        z1 = foot_z
        foot = lambda y: float(self.SCREEN(z1)) + self.bows[0] * (y / 0.65) ** 2 + 0.02
        car.loft("Trim", [np.array([(foot(y), y, z1 - 0.005), (max(0.8 + ds, foot(y) + 0.03), y, 1.23 + dz), (max(0.8 + ds, foot(y) + 0.03), y, 1.13 + dz), (foot(y), y, 1.13 + dz)]) for y in np.linspace(-half + 0.08, half - 0.08, 11)], panel, crease=50.0)
        car.box("Trim", (0.985 + ds, 0, 1.045 + dz), (0.09, half * 1.9, 0.045), trim or seat_colour, 0.012)
        cushion(car, (0.93 + ds, -0.36, 1.225 + dz), (0.26, 0.4, 0.12), panel)
        slab(car, "Trim", (1.022 + ds, 0, 1.15 + dz), (0.012, 0, 0.0), (0, 0.128, 0), (0, 0, 0.08), panel)
        slab(car, "Gloss", (1.045 + ds, 0, 1.15 + dz), (0.012, 0, 0.0), (0, 0.115, 0), (0, 0, 0.068), (0.02, 0.022, 0.028))
        for y in (-half + 0.08, -0.18, 0.18, half - 0.08):
            slab(car, "Gloss", (1.035 + ds, y, 1.108 + dz), (0.012, 0, 0), (0, 0.035, 0), (0, 0, 0.034), (0.3, 0.31, 0.32))
            slab(car, "Trim", (1.04 + ds, y, 1.108 + dz), (0.012, 0, 0), (0, 0.027, 0), (0, 0, 0.026), DARK)
        steering(car, (1.2 + ds, -0.36, 1.12 + dz), 0.18, 24.0, (0.035, 0.034, 0.034))
        first = rows[0]
        car.box("Trim", (first[0] - 0.43, 0, first[2] - 0.06), (0.95, 0.2, 0.3), panel, 0.03)
        cushion(car, (first[0] - 0.15, 0, first[2] + 0.12), (0.34, 0.19, 0.1), seat_colour)
        car.tube("Gloss", [(first[0] - 0.62, 0, first[2] + 0.08), (first[0] - 0.6, 0, first[2] + 0.2)], [0.012, 0.024], (0.1, 0.1, 0.1), 8)
        for row in rows:
            for y in ((-row[1], row[1]) if row[1] else (0,)):
                seat(car, row[0], y, *row[2:4], seat_colour, seam, *row[4:])
        if shelf:
            (s0, z0), (s1, z1_) = shelf
            car.loft("Trim", [np.array([(s0, y, z0), (s1, y, z1_), (s1, y, z1_ - 0.02), (s0, y, z0 - 0.02)])[::-1] for y in (-0.6, 0.6)], panel, crease=40.0)
            for y in (-0.42, 0.42):
                cushion(car, (s0 + (s1 - s0) * 0.5, y, z0 + (z1_ - z0) * 0.5 + 0.008), (0.17, 0.24, 0.03), (0.02, 0.02, 0.02))
        if mirror:
            s, z = mirror
            slab(car, "Trim", (s, 0, z), (0.012, 0, 0.004), (0, 0.115, 0), (-0.01, 0, 0.031), panel)
            slab(car, "Chrome", (s + 0.014, 0, z), (0.002, 0, 0.0), (0, 0.105, 0), (-0.01, 0, 0.025))
            if hang:
                beads = [(s + 0.01, 0.036 * math.sin(t), z - 0.085 + 0.06 * math.cos(t)) for t in np.linspace(0.3, 2 * math.pi - 0.3, 13)]
                car.tube("Trim", beads, 0.006, hang, 5)
                slab(car, "Trim", (s + 0.01, 0, z - 0.17), (0.004, 0, 0), (0, 0.006, 0), (0, 0, 0.026), hang)
                slab(car, "Trim", (s + 0.01, 0, z - 0.162), (0.004, 0, 0), (0, 0.016, 0), (0, 0, 0.006), hang)

    # --- Parts on the body ---

    def lens(self, view, a, z, lift, r, ring, bulge, glass, parts=24, aim=None, colour=WHITE):
        """A round lens in a chrome ring, on both sides."""
        car = self.car
        p, n = self.on(view, a, z, lift)
        n = n if aim is None else np.array(aim) / np.linalg.norm(aim)
        across = np.cross((0, 0, 1), n)
        across /= np.linalg.norm(across)
        up = np.cross(n, across)
        for flip in BOTH:
            car.lathe_on("Chrome", p * flip, n * flip, across * flip, up * flip, [(r + ring, -0.03), (r + ring, 0.004), (r + ring * 0.6, 0.009), (r, 0.004), (r, -0.02)], parts, colour)
            oval(car, "Gloss", p * flip, n * flip, across * flip, up * flip, r * 2, r * 2, bulge, glass, parts)
            oval(car, "Gloss", p * flip + (n * (bulge * 0.72 + 0.001) + across * r * 0.3 + up * r * 0.34) * flip, n * flip, across * flip, up * flip, r * 0.42, r * 0.3, 0.002, (0.75, 0.82, 0.9), 10)

    def bar(self, material, points, tall, thick=0.014, lift=0.0, colour=WHITE, both=False, view=face, back=0.03, parts=25):
        """A rounded bar on the car along a line of a view, `tall` high (a number, or one at each point)."""
        points = np.array(points, float)
        far = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(points, axis=0), axis=1))])
        tall = np.full(len(points), tall) if np.isscalar(tall) else np.array(tall, float)
        rings = []
        at = np.linspace(0, far[-1], parts)
        ps, ns = self.spread(view, np.stack([np.interp(at, far, points[:, 0]), np.interp(at, far, points[:, 1])], 1))
        for p, n, h in zip(ps + ns * lift, ns, np.interp(at, far, tall)):
            up = np.array([0, 0, 1.0]) - n * n[2]
            up /= np.linalg.norm(up)
            rings.append(np.array([p + up * h * u + n * out for u, out in ((-0.5, -back), (-0.5, thick * 0.35), (-0.3, thick), (0.3, thick), (0.5, thick * 0.35), (0.5, -back))]))
        self.car.loft(material, rings, colour, both=both, crease=28.0)

    def toyota(self, at, out, across, wide, back=None):
        """The maker's sign: three ovals."""
        car = self.car
        at, out, across = np.array(at, float), np.array(out, float) / np.linalg.norm(out), np.array(across, float)
        up = np.cross(out, across)
        up *= np.sign(up[2])
        k = wide / 0.26
        if back:
            oval(car, "Gloss", at - out * 0.004, out, across, up, wide * 1.01, wide * 0.7, 0.003, back)
        oval_ring(car, "Chrome", at, out, across, up, 0.26 * k, 0.178 * k, 0.024 * k, 0.014 * max(k, 0.5))
        oval_ring(car, "Chrome", at + up * 0.036 * k, out, across, up, 0.17 * k, 0.07 * k, 0.018 * k, 0.012 * max(k, 0.5))
        oval_ring(car, "Chrome", at + up * 0.004 * k, out, across, up, 0.066 * k, 0.155 * k, 0.018 * k, 0.012 * max(k, 0.5))

    def honda(self, at, out, across, wide):
        """The maker's sign: an H in a frame wider at its top."""
        car = self.car
        at, out, across = np.array(at, float), np.array(out, float) / np.linalg.norm(out), np.array(across, float)
        up = np.cross(out, across)
        up *= np.sign(up[2])
        h, w, t = wide * 0.41, wide * 0.5, wide * 0.075
        spot = lambda x, y, o: at + across * x + up * y + out * o
        shape = lambda k: [(math.copysign(abs(math.cos(a)) ** 0.42, math.cos(a)) * (w - k) * (0.9 + 0.1 * math.sin(a)), math.copysign(abs(math.sin(a)) ** 0.42, math.sin(a)) * (h - k)) for a in np.linspace(0, 2 * math.pi, 28, endpoint=False)]
        rings = [np.array([spot(x, y, o) for x, y in shape(k)]) for k, o in ((0.0, -0.004), (0.0, 0.005), (t * 0.3, 0.008), (t * 0.75, 0.008), (t, 0.004), (t, -0.004))]
        if np.dot(np.cross(across, up), out) < 0:
            rings = [r[::-1] for r in rings]
        car.loft("Chrome", rings, caps=False, crease=40.0)
        bar_ = lambda line: car.loft("Chrome", [np.array([spot(x + dx, y, o) for dx, o in ((-t * 0.75, 0.0), (-t * 0.55, 0.0075), (t * 0.55, 0.0075), (t * 0.75, 0.0))]) for x, y in line], crease=30.0)
        for e in (-1, 1):  # (its legs lean out at the ends and pinch in at the bar)
            bar_([(e * w * 0.62, -h * 0.98), (e * w * 0.5, -h * 0.45), (e * w * 0.47, 0.0), (e * w * 0.53, h * 0.45), (e * w * 0.74, h * 0.98)])
        car.loft("Chrome", [np.array([spot(x, y + dy, o) for dy, o in ((-t * 0.8, 0.0), (-t * 0.6, 0.0072), (t * 0.6, 0.0072), (t * 0.8, 0.0))]) for x, y in ((-w * 0.45, -h * 0.02), (0, -h * 0.05), (w * 0.45, -h * 0.02))], crease=30.0)

    def word(self, text, y, z, tall, apart, colour=WHITE, material="Chrome", slant=0.0, wide=1.0, lift=0.004):
        """Raised letters on the back, their middle at (y, z)."""
        for k, letter in enumerate(text):
            if letter != " ":
                q, n = self.on(rear, y + (k - (len(text) - 1) / 2) * apart, z, lift)
                across = np.cross((0, 0, 1), n)
                across /= np.linalg.norm(across)
                self.car.text(material, letter, q, tall, colour, n, across, np.cross(n, across), deep=0.005, slant=slant, wide=wide)

    def handles(self, spots, long=0.2, chrome=True, cup=True):
        """The doors' handles: (s, z) of each one's front end."""
        for s0, z in spots:
            if cup:
                self.car.patch("Gloss", self.skin, side, [(s0 + 0.03, z - 0.024), (s0 + long * 0.72, z - 0.023), (s0 + long * 0.8, z), (s0 + long * 0.7, z + 0.026), (s0 + 0.045, z + 0.026), (s0 + 0.02, z)], 0.002, 0.0, (0.05, 0.05, 0.055), grid=0.05)
            line = [self.on(side, s0 + long * t, z + 0.004 * math.sin(math.pi * t), 0.01 + 0.026 * math.sin(math.pi * min(1.0, max(0.0, t * 1.1 - 0.05))) ** 0.5)[0] for t in np.linspace(0, 1, 9)]
            self.car.tube("Chrome" if chrome else "Paint", line, [0.007, 0.013, 0.015, 0.015, 0.015, 0.015, 0.015, 0.013, 0.007], sides=8, both=True)

    def mirrors(self, at, foot, k=0.92, material="Paint", strip=True, colour=WHITE, tall=1.0, thick=1.0):
        """The door mirrors: a shell with its middle at `at`, on a black foot from `foot`, the glass behind, a lamp's strip.
        `tall`, `thick`: a van's stand upright and are flatter."""
        car = self.car

        def ring(y, s, z, ds, dz):
            a = np.linspace(0, 2 * math.pi, 16, endpoint=False)
            c, q = np.cos(a), np.sin(a)
            return np.stack([s + ds * np.sign(c) * np.abs(c) ** 0.7, np.full(16, y), z + dz * np.sign(q) * np.abs(q) ** 0.75], 1)
        s0, y0, z0 = at
        rows = [(y0 + (y - 0.98) * k, s0 + (s - 0.668) * k, z0 + (z - 1.276) * k * tall, ds * k * thick, dz * k * tall) for y, s, z, ds, dz in
                ((0.868, 0.675, 1.262, 0.03, 0.035), (0.885, 0.672, 1.266, 0.066, 0.064), (0.92, 0.668, 1.272, 0.083, 0.08), (0.98, 0.668, 1.276, 0.09, 0.086), (1.04, 0.675, 1.278, 0.084, 0.082), (1.08, 0.688, 1.277, 0.066, 0.068), (1.098, 0.7, 1.275, 0.034, 0.038))]
        car.loft(material, [ring(*r)[::-1] for r in rows], colour, both=True, crease=60.0)
        car.loft("Gloss", [ring(y, s + 0.004, z - dz * 0.62, ds * 1.02, dz * 0.42)[::-1] for y, s, z, ds, dz in rows], (0.03, 0.03, 0.033), both=True, crease=60.0)
        end = np.array([y0 - 0.05 * k, s0 + 0.007, z0 - 0.055 * k])
        start = np.array([foot[1], foot[0], foot[2]])
        car.loft("Gloss", [ring(*(start + (end - start) * t), ds, dz)[::-1] for t, ds, dz in ((0.0, 0.055, 0.02), (0.55, 0.055, 0.022), (1.0, 0.04, 0.019))], (0.025, 0.025, 0.028), both=True, crease=60.0)
        if strip:
            car.tube("Gloss", [(s0 + (s - 0.668) * k, y0 + (y - 0.98) * k, z0 + (z - 1.276) * k) for s, y, z in ((0.592, 0.9, 1.254), (0.583, 0.93, 1.256), (0.577, 0.98, 1.258), (0.582, 1.02, 1.259), (0.598, 1.055, 1.259))], 0.0065, (0.75, 0.42, 0.12), 6, both=True)
        a = np.linspace(0, 2 * math.pi, 16, endpoint=False)
        car.loft("Gloss", [np.stack([np.full(16, s0 + s * k), y0 + 0.088 * k * g * np.cos(a), z0 + 0.066 * k * tall * g * np.sin(a)], 1) for s, g in ((0.077 * thick, 1.0), (0.077 * thick + 0.021, 0.97))], (0.16, 0.19, 0.22), both=True)

    def wipers(self, *lines, back=None):
        """Each from (y, z) to (y, z) on the windscreen; `back` one on the back window."""
        for sheet, line in [(0, l) for l in lines] + ([(1, back)] if back else []):
            (y0, z0), (y1, z1) = line
            pts = [self.on(self.sheets[sheet][0], *self.pane_at(sheet, y0 + (y1 - y0) * t, z0 + (z1 - z0) * t), 0.022)[0] for t in np.linspace(0, 1, 7)]
            self.car.tube("Trim", pts, 0.0075, BLACK, 6)
            self.car.tube("Trim", [pts[0] - (0, 0, 0.012), pts[0] + (0, 0, 0.004), (pts[2] + pts[3]) / 2 + (0, 0, 0.012)], [0.016, 0.013, 0.007], BLACK, 6)

    def fin(self, s, tall=0.055):
        """The aerial on the roof."""
        at, _ = self.on(roof, s, 0.0)
        ring = lambda t: [(-0.08 + t * 0.07, 0), (-0.03 + 0.045 * t, 0.019 * (1 - t * 0.8)), (0.07 - 0.02 * t, 0.012 * (1 - t * 0.8)), (0.07 - 0.02 * t, -0.012 * (1 - t * 0.8)), (-0.03 + 0.045 * t, -0.019 * (1 - t * 0.8))]
        self.car.loft("Paint", [np.array([(at[0] + a, b, at[2] - 0.006 - 0.1 * max(0.0, a) + (tall + 0.006) * t ** 1.3) for a, b in ring(t)])[::-1] for t in (0.0, 0.35, 0.7, 1.0)], crease=50.0)

    def plates(self, words, front, back, lift=0.004):
        """Both number plates: (z, how far in or out) of their middles."""
        at, n = self.on(face, 0.0, front[0], front[1])
        plate(self.car, at, (-1, 0, 0), (0, -1, 0), words)
        at, n = self.on(rear, 0.0, back[0], back[1])
        plate(self.car, at, (1, 0, 0), (0, 1, 0), words, *back[2:])

    def underside(self, z=0.2, half=0.5, pipe=None):
        car, (n, t) = self.car, self.ends
        car.box("Trim", ((n + t) / 2, 0, z + 0.05), (t - n - 0.55, half * 2, 0.12), DARK, 0.03)
        for s in (0.0, self.base):
            car.tube("Trim", [(s, -0.62, self.wheel), (s, 0.0, self.wheel), (s, 0.62, self.wheel)], 0.04, DARK, 10)
        if pipe:
            s, y, h = pipe
            car.tube("Trim", [(s - 1.0, y, h - 0.02), (s - 0.35, y, h), (s - 0.05, y, h)], 0.024, (0.1, 0.1, 0.1), 10)
            car.tube("Chrome", [(s - 0.06, y, h), (s, y, h)], 0.026, WHITE, 12)

    # --- Wheels ---

    def wheels(self, y, wide, rim, words, design, nuts=5, nut_turn=0.0, bright=(0.62, 0.63, 0.65), dark=(0.04, 0.041, 0.045), cap=(0.66, 0.67, 0.69), sign=None, dish=0.0):
        """All four. `design`: groups of (how many round the wheel, first one's angle, [spokes]); a spoke is (from (out, aside),
        to (out, aside), width there and there, its colour or None for `bright`), all as parts of the rim's radius."""
        car, k = self.car, rim / 0.234
        turned = lambda t, along, aside: ((along * math.cos(t) - aside * math.sin(t)) * rim, (along * math.sin(t) + aside * math.cos(t)) * rim)
        for s in (0.0, self.base):
            tyre(car, s, y, self.wheel, self.wheel, wide, rim, words)
            hub = (s, y, self.wheel)
            car.lathe("Gloss", [(rim * 0.962, -wide * 0.78), (rim * 0.927, -0.06), (rim * 0.936, -0.03)], hub, dark, 44, both=True)
            car.lathe("Gloss", [(rim * 0.936, -0.03), (rim * 0.949, -0.022), (rim * 1.008, -0.018), (rim * 1.03, -0.02), (rim * 1.021, -0.036)], hub, bright, 44, both=True)
            car.lathe("Gloss", [(0.001, -0.085), (0.075 * k, -0.085), (0.078 * k, -0.098), (0.158 * k, -0.098), (0.16 * k, -0.112)], hub, (0.2, 0.2, 0.205), 32, both=True)
            car.lathe("Trim", [(0.16 * k, -0.112), (rim * 0.957, -0.112)], hub, DARK, 32, both=True)
            car.lathe("Trim", [(rim, -wide * 0.82), (rim * 0.5, -wide * 0.72), (0.001, -wide * 0.72)], hub, DARK, 24, both=True)
            car.box("Gloss", (s + 0.135 * k, y - 0.083, self.wheel + 0.045 * k), (0.07 * k, 0.05, 0.16 * k), (0.14, 0.14, 0.15), 0.01, both=True)
            for count, start, spokes in design:
                for j in range(count):
                    t = math.radians(start + 360.0 / count * j)
                    for a, b, w0, w1, colour in spokes:
                        self._spoke(hub, turned(t, *a), turned(t, *b), w0 * rim, w1 * rim, colour or bright, dark, dish)
            car.lathe("Gloss", [(0.001, 0.0035), (0.026 * k, 0.001), (0.036 * k, -0.006), (0.04 * k, -0.016), (0.056 * k, -0.02 - dish), (0.064 * k, -0.05)], hub, cap, 28, both=True)
            for flip in BOTH:
                p = np.array([s, y + 0.0035, self.wheel]) * flip
                if sign:
                    sign(p, (0, flip[1], 0), (-flip[1], 0, 0), 0.042 * k)
            for j in range(nuts):
                t = math.radians(j * 360.0 / nuts + nut_turn)
                at = (s - 0.062 * k * math.cos(t), y, self.wheel + 0.062 * k * math.sin(t))
                car.lathe("Trim", [(0.001, -0.022), (0.012, -0.022), (0.012, -0.05)], at, DARK, 10, both=True)
                car.lathe("Chrome", [(0.001, -0.004), (0.006, -0.006), (0.0085, -0.011), (0.0085, -0.022)], at, WHITE, 6, both=True)

    def _spoke(self, hub, a, b, w0, w1, colour, dark, dish):
        a, b = np.array(a, float), np.array(b, float)
        along = (b - a) / np.linalg.norm(b - a)
        aside = np.array([-along[1], along[0]])
        faces, sides = [], []
        for t in (0.0, 0.35, 0.7, 1.0):
            m, w = a + (b - a) * t, (w0 + (w1 - w0) * t) / 2
            out = -0.028 - dish * (1 - t) + 0.012 * math.sin(math.pi * (0.25 + 0.6 * t))
            for ring, grow, o0, o1 in ((faces, 0.0, out - 0.006, out), (sides, 0.004, out - 0.05, out - 0.0035)):
                ring.append(np.array([(hub[0] - q[0], hub[1] + o, hub[2] + q[1]) for q, o in ((m - aside * (w + grow), o0), (m + aside * (w + grow), o0), (m + aside * (w + grow - 0.002), o1), (m - aside * (w + grow - 0.002), o1))]))
        self.car.loft("Gloss", sides, dark, both=True, crease=30.0)
        self.car.loft("Gloss", faces, colour, both=True, crease=30.0)

    # --- The nets, and writing it out ---

    def finish(self, core, top_core, cells=(0.02, 0.021), limits=(12500, 3800), black_below=0.0, lining=(0.36, 0.34, 0.31), fans=(32, 36)):
        self.arches()
        self.rims()
        flows = lambda p: p[:, 0] >= self.blend[0]
        below = lambda p: np.maximum(np.where(flows(p), self.skin(p), self.lower(p)), -self.openings(p))
        above = lambda p: np.maximum(np.where(flows(p), self.skin(p), self.cabin(p)), self.low - p[:, 2])
        keep = lambda p: 0.012 + 0.03 * flows(p)

        def cut(p, less=0.0):
            under = self.lower(p)
            hidden = self.cabin(p) < np.where(flows(p), under, np.minimum(under, 0.0)) - keep(p) - less
            return (hidden & (p[:, 2] > self.low)) | (self.gap(p) < 0.016 - less) | (self.windows(p) < 0.017 - less)

        def cut_top(p, less=0.0):
            over = self.cabin(p)
            return (self.lower(p) < np.where(flows(p), over, np.minimum(over, 0.0)) - keep(p) - less) | (self.windows(p) < 0.017 - less) | (self.gap(p) < 0.016 - less) | (p[:, 2] < self.low + 0.03)

        def zones(p):
            dark = (self.openings(p) < 0.012) & (self.lower(p) < -0.014)
            return [("Trim",) + BLACK if d or q[2] < black_below else ("Paint",) + WHITE for d, q in zip(dark, p)]
        print(self.car.shell(below, core, cells[0], zones, lambda p: self.openings(p) < 0.03, limits[0], cut, fan=fans[0]))
        print(self.car.shell(above, top_core, cells[1], lambda p: [("Paint",) + WHITE] * len(p), lambda p: np.zeros(len(p), bool), limits[1], cut_top, (0.022, lining), fans[1]))
        self.car.finish(os.path.join(ROOT, "src", "drafts", "aps-godot", "models", "car_%s.glb" % self.id), os.path.join(ROOT, "assets", "drafts", "3d", "car_%s.blend" % self.id))
