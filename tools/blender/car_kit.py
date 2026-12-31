# What every parked car is built from (fortuner.py uses it): the body as one smooth surface given by a function, parts
# laid on that surface, wheels, plates, and the model written out for the game.
#
# A car's own axes: s along it from the front axle back (the nose is negative), y out from its middle line, z up from the
# ground. Metres. Only the side y >= 0 is described; both() mirrors it.
#
# The body is a function f(points) that is negative inside. shell() wraps a fine net round it; patch() lays a part with a
# drawn outline on it (a window, a lamp), ribbon() a line (a door's gap), each seen from one of the VIEWS. So a lamp's
# outline is drawn as it looks in a photo, and it still bends with the body.
#
# Five materials, for few draws in the game (cars.gd makes them there): Paint (the car's own colour), Glass, Chrome, Gloss
# and Trim; all carry colours on their corners: the shading and dust of the Paint, how dark a Glass is tinted (alpha).
import bpy
import math
import os
import sys
import numpy as np
from mathutils import Vector
from mathutils.geometry import delaunay_2d_cdt

MATERIALS = ["Paint", "Glass", "Chrome", "Gloss", "Trim"]
BLACK = (0.035, 0.037, 0.04)
RUBBER = (0.045, 0.045, 0.048)
DARK = (0.012, 0.012, 0.014)
WHITE = (1.0, 1.0, 1.0)
DEGREE = 0.012  # (about the metres one degree of a corner() view spans on the body)


# --- Curves and smooth joints ----------------------------------------------------------------------------------------

def curve(*points):
    """A smooth line through (x, y) points that never overshoots them, level beyond its ends."""
    xs = np.array([p[0] for p in points], float)
    ys = np.array([p[1] for p in points], float)
    step = np.diff(xs)
    slope = np.diff(ys) / step
    m = np.zeros(len(xs))
    m[0], m[-1] = slope[0], slope[-1]
    for i in range(1, len(xs) - 1):
        if slope[i - 1] * slope[i] > 0:
            a, b = 2 * step[i] + step[i - 1], step[i] + 2 * step[i - 1]
            m[i] = (a + b) / (a / slope[i - 1] + b / slope[i])

    def at(x):
        x = np.clip(np.asarray(x, float), xs[0], xs[-1])
        i = np.clip(np.searchsorted(xs, x) - 1, 0, len(step) - 1)
        t = (x - xs[i]) / step[i]
        return ((1 + 2 * t) * (1 - t) ** 2 * ys[i] + t * (1 - t) ** 2 * step[i] * m[i]
                + t * t * (3 - 2 * t) * ys[i + 1] + t * t * (t - 1) * step[i] * m[i + 1])
    return at


def smax(a, b, k):
    """The greater of the two, their meeting edge rounded over about k."""
    h = np.maximum(k - np.abs(a - b), 0.0) / k
    return np.maximum(a, b) + h * h * k * 0.25


def smin(a, b, k):
    return -smax(-a, -b, k)


def step(a, b, x):
    t = np.minimum(np.maximum((x - a) / (b - a), 0.0), 1.0)
    return t * t * (3 - 2 * t)


def bump(x, middle, half):
    return np.exp(-((x - middle) / half) ** 2)


def convex(points, a, b):
    """How far (a, b) lies outside a convex outline (negative inside)."""
    points = np.array(points, float)
    if np.sum(points[:, 0] * np.roll(points[:, 1], -1) - np.roll(points[:, 0], -1) * points[:, 1]) < 0:
        points = points[::-1]
    out = np.full(np.shape(a), -1e9)
    for p, q in zip(points, np.roll(points, -1, axis=0)):
        d = (q - p) / np.linalg.norm(q - p)
        out = np.maximum(out, (a - p[0]) * d[1] - (b - p[1]) * d[0])
    return out


def gap_to(points, a, b):
    """How far (a, b) lies from any outline, negative inside."""
    points = np.array(points, float)
    best, odd = np.full(np.shape(a), 1e9), np.zeros(np.shape(a), bool)
    for p, q in zip(points, np.roll(points, -1, 0)):
        d = q - p
        t = np.clip(((a - p[0]) * d[0] + (b - p[1]) * d[1]) / max(d @ d, 1e-12), 0, 1)
        best = np.minimum(best, np.hypot(a - p[0] - d[0] * t, b - p[1] - d[1] * t))
        if p[1] != q[1]:
            odd ^= ((p[1] > b) != (q[1] > b)) & (a < p[0] + (b - p[1]) * d[0] / d[1])
    return np.where(odd, -best, best)


# --- On the surface --------------------------------------------------------------------------------------------------

def hit(f, origin, way, far=1.6, steps=70):
    """Where rays from inside the body first come out of it."""
    origin, way = np.asarray(origin, float), np.asarray(way, float)
    lo, hi = np.zeros(len(origin)), np.full(len(origin), far)
    open_ = np.ones(len(origin), bool)
    for t in np.linspace(0, far, steps)[1:]:
        left = np.flatnonzero(open_)  # (only the rays still inside)
        if not len(left):
            break
        out = left[f(origin[left] + way[left] * t) > 0]
        hi[out], lo[out] = t, t - far / (steps - 1)
        open_[out] = False
    for _ in range(18):
        mid = (lo + hi) / 2
        out = f(origin + way * mid[:, None]) > 0
        hi, lo = np.where(out, mid, hi), np.where(out, lo, mid)
    return origin + way * ((lo + hi) / 2)[:, None]


def normals(f, p, e=0.004):
    n = np.stack([f(p + np.eye(3)[i] * e) - f(p - np.eye(3)[i] * e) for i in range(3)], axis=1)
    return n / np.maximum(np.linalg.norm(n, axis=1), 1e-9)[:, None]


# From where an outline is seen: its (a, b) to a ray from inside the car.
def side(a, b):
    return np.stack([a, 0 * a, b], 1), np.array([0.0, 1.0, 0.0])


def front(a, b):
    return np.stack([0 * a, a, b], 1), np.array([-1.0, 0.0, 0.0])


def rear(a, b):
    return np.stack([0 * a + 2.9, a, b], 1), np.array([1.0, 0.0, 0.0])


def top(a, b):
    return np.stack([a, b, 0 * a + 0.75], 1), np.array([0.0, 0.0, 1.0])


def corner(s, y, turn):
    """A view on a corner, for lamps that wrap round it: rays from the upright line at (s, y), `turn` degrees from the
    nose (0) round to the side (90) and the tail (180). An outline's a is then such an angle too (spread())."""
    def at(a, b):
        r = np.radians(a)
        return np.stack([0 * a + s, 0 * a + y, b], 1), np.stack([-np.cos(r), np.sin(r), 0 * a], 1)
    at.turn = turn
    at.gap = lambda outline, p: gap_to(np.array(outline) * [DEGREE, 1.0], np.degrees(np.arctan2(np.abs(p[:, 1]) - y, -(p[:, 0] - s))) * DEGREE, p[:, 2])
    at.spread = lambda points: [(math.degrees(math.atan2(p[1] - y, -(p[0] - s))), p[2]) for p in points]
    return at


# --- The model -------------------------------------------------------------------------------------------------------

class Car:
    def __init__(self, name, middle):
        self.name, self.middle = name, middle  # (middle: s of the car's middle, the model's origin)
        self.parts = []  # (material, corners (T, 3, 3), normals (T, 3, 3), colours (T, 3, 4))
        self.spent = {}  # (triangles by the line of the car's script that made them: CAR_COUNT=1 prints the dearest)
        self.tint = None  # (points -> the Paint's shade there: dust low down, dark in the corners)

    def add(self, material, verts, faces, colour=WHITE, normal=None, crease=38.0, both=False):
        """Faces of any size on verts; their normals from the surface when given, else smooth up to `crease` degrees. The
        colour is one for all or one per vertex; a fourth number is how solid a Glass is."""
        verts = np.asarray(verts, float)
        tris = np.array([(f[0], f[i], f[i + 1]) for f in faces for i in range(1, len(f) - 1)], int)
        if not len(tris):
            return
        if os.environ.get("CAR_COUNT"):
            at = sys._getframe(1)
            while at.f_back and at.f_back.f_code.co_filename != __file__ and "car_kit" in at.f_code.co_filename or "car_kit" in at.f_code.co_filename:
                at = at.f_back
            self.spent[at.f_lineno] = self.spent.get(at.f_lineno, 0) + len(tris) * (2 if both else 1)
        c = verts[tris]
        flat = np.cross(c[:, 1] - c[:, 0], c[:, 2] - c[:, 0])
        big = np.linalg.norm(flat, axis=1) > 1e-10
        tris, c, flat = tris[big], c[big], flat[big]
        if normal is not None:
            n = np.asarray(normal, float)[tris]
        else:
            n = _creased(verts, tris, flat, crease)
        colour = np.asarray(colour, float)
        col = colour[tris] if colour.ndim == 2 else np.tile(colour, (len(tris), 3, 1))
        if col.shape[2] == 3:
            col = np.concatenate([col, np.ones(col.shape[:2] + (1,))], 2)
        if material == "Paint" and self.tint is not None:
            col = col.copy()
            col[..., :3] *= self.tint(c.reshape(-1, 3)).reshape(-1, 3, 3)
        self.parts.append((material, c, n, col))
        if both:
            flip = np.array([1.0, -1.0, 1.0])
            self.parts.append((material, (c * flip)[:, ::-1], (n * flip)[:, ::-1], col[:, ::-1]))

    def patch(self, material, f, view, outline, lift=0.005, deep=0.012, colour=WHITE, round_=0, grid=0.06, both=True, holes=(), bulge=None, behind=False):
        """A part lying on the body: `outline` as seen from `view`, `lift` over the surface, its edge `deep` down into it.
        `holes` are outlines left open; `bulge` (height, over how far) swells it from its edge to its middle. `behind` draws its
        back too, a little further in (the windows' frames, seen from inside through the other windows)."""
        scale = DEGREE if hasattr(view, "turn") else 1.0  # (degrees to about metres, so that the net's cells are square)
        line = _line(np.array(outline, float) * [scale, 1.0], round_, grid * 0.5)
        n = len(line)
        loops = [_line(np.array(hole, float) * [scale, 1.0], round_, grid * 0.5) for hole in holes]
        lo, hi = line.min(0), line.max(0)
        inner = [(a, b) for a in np.arange(lo[0] + grid / 2, hi[0], grid) for b in np.arange(lo[1] + grid / 2, hi[1], grid)]
        inner = [p for p in inner if _inside(p, line) and _gap(p, line) > grid * 0.35 and all(not _inside(p, h) and _gap(p, h) > grid * 0.35 for h in loops)]
        flat, edges = list(map(tuple, line)), []
        for h in loops:
            edges += [(len(flat) + i, len(flat) + (i + 1) % len(h)) for i in range(len(h))]
            flat += list(map(tuple, h))
        found = delaunay_2d_cdt([Vector(p) for p in flat + inner], edges, [list(range(n))], 1, 1e-6)
        at = np.array([(p.x, p.y) for p in found[0]])
        tris = [t for t in found[2] if not any(_inside(at[list(t)].mean(0), h) for h in loops)]
        if bulge:
            lift = lift + bulge[0] * np.sqrt(np.clip(np.array([_gap(p, line) for p in at]) / bulge[1], 0, 1))[:, None]
        at = at / [scale, 1.0]
        origin, way = view(at[:, 0], at[:, 1])
        way = np.broadcast_to(way, origin.shape)
        on = hit(f, origin, way)
        out = normals(f, on)
        up = on + out * lift
        faces = [_facing(t, up, way) for t in tris]
        self.add(material, up, faces, colour, None if bulge else out, both=both, crease=70.0)
        if behind:
            self.add(material, up - out * 0.012, [tuple(t[::-1]) for t in faces], colour, -out, both=both)
        if deep > 0:
            edges = {}
            for t in faces:
                for i in range(len(t)):
                    edges[(t[i], t[(i + 1) % len(t)])] = True
            rim = [e for e in edges if (e[1], e[0]) not in edges]
            down = up - out * deep
            if behind:  # (only the holes' edges go in as far as the lining; the outer one ends at the back)
                ends = np.array([_gap(p * [scale, 1.0], line) < 1e-4 for p in at])
                down[ends] = (up - out * 0.012)[ends]
            verts, quads = [], []
            for a, b in rim:
                k = len(verts)
                verts += [up[b], up[a], down[a], down[b]]
                quads.append((k, k + 1, k + 2, k + 3))
            self.add(material, verts, quads, colour, crease=0.0, both=both)

    def ribbon(self, material, f, view, line, wide, lift=0.004, colour=DARK, round_=6, both=True, closed=False):
        """A line drawn on the body `wide` across: a gap between panels, a bright strip."""
        line = _line(np.array(line, float), round_, 0.05, closed)
        nxt, prv = np.roll(line, -1, 0), np.roll(line, 1, 0)
        if not closed:
            nxt[-1], prv[0] = 2 * line[-1] - line[-2], 2 * line[0] - line[1]
        d = nxt - prv
        d /= np.maximum(np.linalg.norm(d, axis=1), 1e-9)[:, None]
        aside = np.stack([-d[:, 1], d[:, 0]], 1) * wide / 2
        both_sides = np.concatenate([line - aside, line + aside])
        origin, way = view(both_sides[:, 0], both_sides[:, 1])
        way = np.broadcast_to(way, origin.shape)
        on = hit(f, origin, way)
        out = normals(f, on)
        up = on + out * lift
        n = len(line)
        quads = [_facing((i, (i + 1) % n, n + (i + 1) % n, n + i), up, way) for i in range(n if closed else n - 1)]
        self.add(material, up, quads, colour, out, both=both)

    def strip(self, material, f, view, one, two, lift=0.004, height=0.01, deep=0.02, colour=WHITE, parts=16, across=6, both=True):
        """A band between two lines on the body that run side by side, swelling by `height` between them: a chrome trim."""
        scale = np.array([DEGREE if hasattr(view, "turn") else 1.0, 1.0])
        lines = []
        for points in (one, two):
            line = _line(np.array(points, float) * scale, 6, 0.05, False)
            far = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(line, axis=0), axis=1))])
            even = np.linspace(0, far[-1], parts)
            lines.append(np.stack([np.interp(even, far, line[:, 0]), np.interp(even, far, line[:, 1])], 1))
        t = np.linspace(0, 1, across)
        at = (lines[0][:, None] * (1 - t)[None, :, None] + lines[1][:, None] * t[None, :, None]).reshape(-1, 2) / scale
        origin, way = view(at[:, 0], at[:, 1])
        on = hit(f, origin, np.broadcast_to(way, origin.shape))
        out = normals(f, on)
        up = on + out * np.tile(lift + height * np.sin(math.pi * t) ** 0.7, parts)[:, None]
        rings = []
        for k in range(parts):
            i, j = k * across, (k + 1) * across - 1
            rings.append(np.concatenate([[on[i] - out[i] * deep], up[i:j + 1], [on[j] - out[j] * deep]]))
        self.loft(material, rings, colour, both=both, crease=50.0)

    def groove(self, f, view, line, wide=0.009, flank=0.012, lift=0.0055, round_=6, both=True, closed=False, deep=DARK):
        """A gap between two panels: a dark line, the paint rounding over and darkening into it on both sides."""
        line = _line(np.array(line, float), round_, 0.05, closed)
        nxt, prv = np.roll(line, -1, 0), np.roll(line, 1, 0)
        if not closed:
            nxt[-1], prv[0] = 2 * line[-1] - line[-2], 2 * line[0] - line[1]
        d = nxt - prv
        d /= np.maximum(np.linalg.norm(d, axis=1), 1e-9)[:, None]
        aside = np.stack([-d[:, 1], d[:, 0]], 1)
        n, h = len(line), wide / 2
        whole = np.concatenate([line + aside * t for t in (-h - flank, -h, h, h + flank)])
        origin, way = view(whole[:, 0], whole[:, 1])
        way = np.broadcast_to(way, origin.shape)
        on = hit(f, origin, way)
        out = normals(f, on)
        up = on + out * np.repeat([lift * 0.4, lift, lift, lift * 0.4], n)[:, None]
        middle = (on[n:2 * n] + on[2 * n:3 * n]) / 2
        tilt = np.concatenate([np.zeros((n, 3)), middle - on[n:2 * n], middle - on[2 * n:3 * n], np.zeros((n, 3))])
        size = np.linalg.norm(tilt, axis=1)[:, None]
        bent = out + np.where(size > 0, tilt / np.maximum(size, 1e-9), 0) * 1.1
        bent /= np.linalg.norm(bent, axis=1)[:, None]
        shade = np.repeat([1.0, 0.42, 0.42, 1.0], n)[:, None] * np.ones(3)
        for k, material, colour, norm in ((0, "Paint", shade, bent), (1, "Trim", deep, out), (2, "Paint", shade, bent)):
            quads = [_facing((k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i), up, way) for i in range(n if closed else n - 1)]
            self.add(material, up, quads, colour, norm, both=both)

    def dish(self, material, f, view, outline, inner, depth, colour=WHITE, both=False):
        """A flat hollow: its floor, the outline `inner`, `depth` under the body, and slopes up to `outline` (as many corners)."""
        self.patch(material, f, view, inner, -depth, 0.0, colour, both=both)
        rings = []
        for points, low in ((outline, 0.0025), (inner, -depth)):
            points = np.array(points, float)
            line = np.concatenate([points[i] + (points[(i + 1) % len(points)] - points[i]) * np.linspace(0, 1, 8, endpoint=False)[:, None] for i in range(len(points))])
            origin, way = view(line[:, 0], line[:, 1])
            way = np.broadcast_to(way, origin.shape)
            on = hit(f, origin, way)
            rings.append(on + normals(f, on) * low)
        n = len(rings[0])
        verts = np.concatenate(rings)
        self.add(material, verts, [_facing((i, (i + 1) % n, n + (i + 1) % n, n + i), verts, np.concatenate([way, way])) for i in range(n)], colour, crease=25.0, both=both)

    def rim(self, material, f, view, outline, wide, lift=0.003, deep=0.05, colour=WHITE, both=True, inside=None, pocket=False):
        """The crisp edge of an opening: a strip `wide` round the outline, on the body, its inner side going `deep` in
        (`inside`: that side's own (material, colour)). A `pocket` closes on a floor: a patch() as deep under the body."""
        scale = np.array([DEGREE if hasattr(view, "turn") else 1.0, 1.0])
        line = _line(np.array(outline, float) * scale, 0, 0.03)
        if np.sum(line[:, 0] * np.roll(line[:, 1], -1) - np.roll(line[:, 0], -1) * line[:, 1]) < 0:
            line = line[::-1]
        a, b = line - np.roll(line, 1, 0), np.roll(line, -1, 0) - line
        a, b = a / np.linalg.norm(a, axis=1)[:, None], b / np.linalg.norm(b, axis=1)[:, None]
        out = np.stack([a[:, 1] + b[:, 1], -a[:, 0] - b[:, 0]], 1)
        out /= np.maximum((out ** 2).sum(1) / 2.0, 0.5)[:, None]  # (mitred at the corners)
        across = (0.0, 0.25, 0.5, 0.75, 1.0)
        if callable(wide):  # (its own width at each point of the outline)
            origin, way = view(*(line / scale).T)
            wide = wide(hit(f, origin, np.broadcast_to(way, origin.shape)))[:, None]
        whole = np.concatenate([line + out * wide * t for t in across]) / scale
        origin, way = view(whole[:, 0], whole[:, 1])
        way = np.broadcast_to(way, origin.shape)
        on = hit(f, origin, way)
        up = normals(f, on)
        n = len(line)
        flat = on + up * np.repeat([lift] * (len(across) - 1) + [-0.002], n)[:, None]
        self.add(material, flat, [_facing((k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i), flat, way) for k in range(len(across) - 1) for i in range(n)], colour, up, both=both)
        down = np.concatenate([flat[:n], on[:n] - up[:n] * deep if pocket else flat[:n] - way[:n] * deep])
        origin, aim = view(*((line - out * 0.01) / scale).T)
        inward = hit(f, origin, np.broadcast_to(aim, origin.shape)) - on[:n]
        own = inside or (material, colour)
        self.add(own[0], down, [_facing((i, (i + 1) % n, n + (i + 1) % n, n + i), down, np.concatenate([inward, inward])) for i in range(n)], own[1], crease=25.0, both=both)

    # --- Things beside the body ---

    def box(self, material, at, size, colour=WHITE, bevel=0.0, both=False, turn=None):
        """A box round `at` (s, y, z), its edges taken off by `bevel`; `turn` moves its corners (about the middle) first."""
        x, y, z = np.array(size) / 2.0
        b = min(bevel, x * 0.9, y * 0.9, z * 0.9)
        rings = []
        for h, inset in ((-z, b), (-z + b, 0.0), (z - b, 0.0), (z, b)) if b > 0 else ((-z, 0.0), (z, 0.0)):
            u, v = x - inset, y - inset
            c = b if b > 0 else 0.0
            ring = [(-u + c, -v, h), (u - c, -v, h), (u, -v + c, h), (u, v - c, h), (u - c, v, h), (-u + c, v, h), (-u, v - c, h), (-u, -v + c, h)] if b > 0 else [(-u, -v, h), (u, -v, h), (u, v, h), (-u, v, h)]
            rings.append(np.array(ring))
        self.loft(material, [np.array(at) + (r if turn is None else r @ np.array(turn).T) for r in rings], colour, both=both, crease=30.0)

    def loft(self, material, rings, colour=WHITE, closed=True, caps=True, both=False, crease=38.0):
        """A skin over rings of as many points each, turning left round the way they go."""
        n = len(rings[0])
        verts = np.concatenate(rings)
        faces = []
        for k in range(len(rings) - 1):
            for i in range(n if closed else n - 1):
                j = (i + 1) % n
                faces.append((k * n + i, k * n + j, (k + 1) * n + j, (k + 1) * n + i))
        if caps:
            faces.append(tuple(range(n))[::-1])
            faces.append(tuple(range((len(rings) - 1) * n, len(rings) * n)))
        if closed and caps:  # (a solid: its faces turn outwards whichever way its rings run)
            every = np.concatenate([np.asarray(r, float) for r in rings])
            every = every - every.mean(0)
            if sum(np.dot(every[p[0]], np.cross(every[p[k]], every[p[k + 1]])) for p in faces for k in range(1, len(p) - 1)) < 0:
                faces = [tuple(p[::-1]) for p in faces]
        self.add(material, verts, faces, colour, both=both, crease=crease)

    def tube(self, material, line, radius, colour=WHITE, sides=8, both=False, flat=1.0, caps=True):
        """A round bar along points; `flat` presses its height; `radius` one for all or one a point."""
        line = np.array(line, float)
        r = np.broadcast_to(np.asarray(radius, float), (len(line),))
        d = np.gradient(line, axis=0)
        d /= np.linalg.norm(d, axis=1)[:, None]
        rings = []
        for p, w, k in zip(line, d, r):
            u = np.cross(w, (0, 0, 1)) if abs(w[2]) < 0.95 else np.cross(w, (0, 1, 0))
            u /= np.linalg.norm(u)
            v = np.cross(u, w)
            rings.append(np.array([p + (u * math.cos(a) + v * math.sin(a) * flat) * k for a in np.linspace(0, 2 * math.pi, sides, endpoint=False)])[::-1])
        self.loft(material, rings, colour, caps=caps, both=both, crease=50.0)

    def lathe(self, material, profile, at, colour=WHITE, parts=32, both=False, crease=32.0, wave=None):
        """A body of revolution about a line across the car through `at`: `profile` is (radius, out) pairs."""
        rings = []
        for r, out in profile:
            a = np.linspace(0, 2 * math.pi, parts, endpoint=False)
            rr = r if wave is None else r - wave(r, out, np.arange(parts))
            rings.append(np.stack([at[0] + rr * np.cos(a), np.full(parts, at[1] + out), at[2] + rr * np.sin(a)], 1))
        self.loft(material, rings, colour, caps=False, both=both, crease=crease)

    def lathe_on(self, material, at, out, across, up, profile, parts=24, colour=WHITE):
        """A body of revolution facing `out`: `profile` is (radius, out) pairs from its outer edge in."""
        a = np.linspace(0, 2 * math.pi, parts, endpoint=False)
        rings = [np.array([at + across * r * math.cos(t) + up * r * math.sin(t) + out * h for t in a]) for r, h in profile]
        if np.dot(np.cross(across, up), out) < 0:
            rings = [r[::-1] for r in rings]
        self.loft(material, rings, colour, caps=False, crease=50.0)

    def text(self, material, words, at, tall, colour, out, across, up=(0, 0, 1), deep=0.004, wide=1.0, slant=0.0, narrow=1.0, fine=1):
        """Raised letters: their middle at `at`, facing `out`, reading along `across`."""
        data = bpy.data.curves.new("words", "FONT")
        data.body, data.align_x, data.align_y, data.size = words, "CENTER", "CENTER", tall * 1.42
        data.resolution_u, data.extrude, data.shear, data.space_character = fine, deep / 2, slant, wide
        thing = bpy.data.objects.new("words", data)
        bpy.context.scene.collection.objects.link(thing)
        bpy.context.view_layer.update()
        mesh = thing.to_mesh()
        across, up, out = (np.array(v, float) for v in (across, up, out))
        verts = np.array([np.array(at) + across * v.co.x * narrow + up * v.co.y + out * v.co.z for v in mesh.vertices])
        faces = [tuple(p.vertices) for p in mesh.polygons]
        if np.dot(np.cross(across, up), out) < 0:
            faces = [f[::-1] for f in faces]
        faces = [f for f in faces if np.dot(np.cross(verts[f[1]] - verts[f[0]], verts[f[2]] - verts[f[0]]), out) > -1e-12]  # (not their backs)
        self.add(material, verts, faces, colour, crease=20.0)
        bpy.data.objects.remove(thing)

    def shell(self, f, core, cell, zones, detail, limit=14000, drop=None, lining=None, fan=26):
        """The body: a net with cells of about `cell` round it, from rays out of the box `core` (s0, s1, y1, z0, z1). `zones`
        gives each face's (material, colour) from its middle, `detail` where the surface's own normals do not hold."""
        # (`drop`: where it is left open, by points and how much less than that a corner may lie in it; `lining`: how far inside it a second skin faces in, and its colour;
        # `fan`: cells round an edge)
        s0, s1, y1, z0, z1 = core
        axis = {}
        for name, a, b in (("s", s0, s1), ("y", 0.0, y1), ("z", z0, z1)):
            n = max(2, int((b - a) / cell))
            mids = [(v, 0.0) for v in np.linspace(a, b, n + 1)]
            ends = [math.tan(math.radians(45) * i / fan) for i in range(1, fan + 1)]
            axis[name] = ([] if name == "y" else [(a, -t) for t in ends[::-1]]) + mids + [(b, t) for t in ends]
        grid = {}
        origin, way, quads = [], [], []

        def vert(i, j, k):
            key = (i, j, k)
            if key not in grid:
                grid[key] = len(origin)
                a, b, c = axis["s"][i], axis["y"][j], axis["z"][k]
                origin.append((a[0], b[0], c[0]))
                way.append((a[1], b[1], c[1]))
            return grid[key]
        ns, ny, nz = len(axis["s"]) - 1, len(axis["y"]) - 1, len(axis["z"]) - 1
        for i in range(ns):
            for k in range(nz):
                quads.append((vert(i, ny, k), vert(i, ny, k + 1), vert(i + 1, ny, k + 1), vert(i + 1, ny, k)))
            for j in range(ny):
                quads.append((vert(i, j, nz), vert(i + 1, j, nz), vert(i + 1, j + 1, nz), vert(i, j + 1, nz)))
                quads.append((vert(i, j, 0), vert(i, j + 1, 0), vert(i + 1, j + 1, 0), vert(i + 1, j, 0)))
        for j in range(ny):
            for k in range(nz):
                quads.append((vert(0, j, k), vert(0, j, k + 1), vert(0, j + 1, k + 1), vert(0, j + 1, k)))
                quads.append((vert(ns, j, k), vert(ns, j + 1, k), vert(ns, j + 1, k + 1), vert(ns, j, k + 1)))
        way = np.array(way)
        way /= np.linalg.norm(way, axis=1)[:, None]
        verts = hit(f, np.array(origin), way, far=2.4, steps=140)
        if drop is not None:
            out = drop(verts[np.array(quads)].mean(1), 0.0) | drop(verts, 0.02)[np.array(quads)].any(1)
            edge = set(np.array(quads)[out].ravel())
            quads = [q for q, o in zip(quads, out) if not o]
            kept = {v for q in quads if any(v in edge for v in q) for v in q}  # (the net along its openings stays as it is)
        mesh = bpy.data.meshes.new("shell")
        mesh.from_pydata([tuple(v) for v in verts], [], quads)
        thing = bpy.data.objects.new("shell", mesh)
        bpy.context.scene.collection.objects.link(thing)
        made = thing.modifiers.new("fewer", "DECIMATE")
        if drop is not None:
            thing.vertex_groups.new(name="free").add([v for v in range(len(verts)) if v not in kept], 1.0, "REPLACE")
            made.vertex_group = "free"
        made.ratio = min(1.0, limit / (2.0 * len(quads)))
        bpy.context.view_layer.update()
        less = thing.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh()
        verts = np.array([v.co[:] for v in less.vertices])
        for _ in range(3):  # (fewer faces leave the corners a little off the surface: back onto it)
            off = f(verts)
            near = (np.abs(off) < 0.04) & ~detail(verts)
            verts[near] -= normals(f, verts[near]) * off[near][:, None]
        verts[np.abs(verts[:, 1]) < 0.004, 1] = 0.0
        faces = [tuple(p.vertices) for p in less.polygons]
        bpy.data.objects.remove(thing)
        mids = np.array([verts[list(p)].mean(0) for p in faces])
        ins = f(mids)
        smooth = normals(f, verts, 0.009)
        if lining:
            self.add("Trim", verts - smooth * lining[0], [p[::-1] for p in faces], lining[1], -smooth, both=True)
        zoned = zones(mids)
        for key in sorted(set(zoned)):
            own = [p for p, z in zip(faces, zoned) if z == key]
            crisp = detail(np.array([verts[list(p)].mean(0) for p in own]))
            for part, given in (([p for p, c in zip(own, crisp) if not c], smooth), ([p for p, c in zip(own, crisp) if c], None)):
                if part:
                    self.add(key[0], verts, part, key[1:], given, both=True)
        ins = np.where(detail(mids), 0.0, ins)
        worst = np.argsort(-ins)[:3]
        if ins[worst[0]] > 0.015:  # (too few faces left for it: a roof folds up)
            raise SystemExit("Error: the net stands %.0f mm off the body at %s: give it a higher limit" % (ins[worst[0]] * 1000, mids[worst[0]].round(2)))
        return len(faces), [(round(float(ins[w]) * 1000, 1), mids[w].round(2).tolist()) for w in worst]  # (mm outside, where)

    # --- Writing it out ---

    def finish(self, glb, blend):
        corners, norms, colours, slots = [], [], [], []
        for material, c, n, colour in self.parts:
            corners.append(c)
            norms.append(n)
            colours.append(colour)
            slots += [MATERIALS.index(material)] * len(c)
        c, n, col = np.concatenate(corners), np.concatenate(norms), np.concatenate(colours)
        # The game's car faces -z: here that is +y (glTF turns y up).
        turned = lambda v, move: np.stack([v[..., 1], -(v[..., 0] - move), v[..., 2]], -1)
        c, n = turned(c, self.middle), turned(n, 0.0)
        flat, back = np.unique(np.round(c.reshape(-1, 3), 5), axis=0, return_inverse=True)
        faces = back.reshape(-1, 3)
        keep = (faces[:, 0] != faces[:, 1]) & (faces[:, 1] != faces[:, 2]) & (faces[:, 0] != faces[:, 2])
        faces, n, col, slots = faces[keep], n[keep], col[keep], np.array(slots)[keep]
        first = np.sort(np.unique(np.sort(faces, axis=1), axis=0, return_index=True)[1])  # (no face twice)
        faces, n, col, slots = faces[first], n[first], col[first], slots[first]
        mesh = bpy.data.meshes.new(self.name)
        mesh.vertices.add(len(flat))
        mesh.vertices.foreach_set("co", flat.ravel())
        mesh.loops.add(len(faces) * 3)
        mesh.loops.foreach_set("vertex_index", faces.ravel())
        mesh.polygons.add(len(faces))
        mesh.polygons.foreach_set("loop_start", np.arange(len(faces)) * 3)
        mesh.update(calc_edges=True)
        looks = {"Paint": (0.0, 0.25), "Glass": (0.0, 0.06), "Chrome": (1.0, 0.12), "Gloss": (0.0, 0.15), "Trim": (0.0, 0.8)}
        for name in MATERIALS:
            made = bpy.data.materials.new(name)
            made.use_nodes = True
            shader = made.node_tree.nodes["Principled BSDF"]
            shader.inputs["Metallic"].default_value, shader.inputs["Roughness"].default_value = looks[name]
            drawn = made.node_tree.nodes.new("ShaderNodeVertexColor")
            drawn.layer_name = "Col"
            made.node_tree.links.new(drawn.outputs["Color"], shader.inputs["Base Color"])
            if name == "Glass":
                made.node_tree.links.new(drawn.outputs["Alpha"], shader.inputs["Alpha"])
                made.surface_render_method = "BLENDED"
            mesh.materials.append(made)
        mesh.polygons.foreach_set("material_index", slots)
        layer = mesh.color_attributes.new("Col", "FLOAT_COLOR", "CORNER")
        layer.data.foreach_set("color", col.reshape(-1, 4).ravel())
        mesh.color_attributes.active_color = layer
        mesh.polygons.foreach_set("use_smooth", np.ones(len(faces), bool))
        n = n.reshape(-1, 3)
        n /= np.maximum(np.linalg.norm(n, axis=1), 1e-9)[:, None]
        mesh.normals_split_custom_set([tuple(v) for v in n])
        thing = bpy.data.objects.new(self.name, mesh)
        bpy.context.scene.collection.objects.link(thing)
        print("%s: %d triangles" % (self.name, len(faces)), {m: int((slots == i).sum()) for i, m in enumerate(MATERIALS)})
        if self.spent:
            print("triangles by line:", sorted(self.spent.items(), key=lambda k: -k[1])[:22])
        for path in (glb, blend):
            os.makedirs(os.path.dirname(path), exist_ok=True)
        bpy.ops.export_scene.gltf(filepath=glb, export_format="GLB", export_yup=True, export_apply=False, export_normals=True,
                                  export_tangents=False, export_vertex_color="ACTIVE", export_active_vertex_color_when_no_material=True)
        bpy.ops.wm.save_as_mainfile(filepath=blend, compress=True)
        return thing


# --- Small helpers ---------------------------------------------------------------------------------------------------

def _creased(verts, tris, flat, crease):
    unit = flat / np.maximum(np.linalg.norm(flat, axis=1), 1e-12)[:, None]
    if crease <= 0:
        return np.repeat(unit[:, None], 3, 1)
    round_at = {}
    keys = [tuple(k) for k in np.round(verts, 4)]
    for i, t in enumerate(tris):
        for v in t:
            round_at.setdefault(keys[v], []).append(i)
    limit = math.cos(math.radians(crease))
    out = np.zeros((len(tris), 3, 3))
    for i, t in enumerate(tris):
        for j, v in enumerate(t):
            near = round_at[keys[v]]
            use = [k for k in near if unit[k] @ unit[i] >= limit]
            out[i, j] = flat[use].sum(0)
    return out / np.maximum(np.linalg.norm(out, axis=2), 1e-12)[..., None]


def _line(points, round_, apart, closed=True):
    """A closed or open outline, its corners rounded into curves by `round_` steps (0: as drawn), no two points further apart."""
    n = len(points)
    line = []
    for i in range(n if closed else n - 1):
        a, b = points[i], points[(i + 1) % n]
        if round_:
            p = points[(i - 1) % n] if closed or i > 0 else 2 * a - b
            q = points[(i + 2) % n] if closed or i < n - 2 else 2 * b - a
            for t in np.linspace(0, 1, round_, endpoint=False):
                line.append(0.5 * (2 * a + (b - p) * t + (2 * p - 5 * a + 4 * b - q) * t * t + (3 * a - p - 3 * b + q) * t ** 3))
        else:
            for t in np.linspace(0, 1, max(1, int(np.linalg.norm(b - a) / apart)), endpoint=False):
                line.append(a + (b - a) * t)
    if not closed:
        line.append(points[-1])
    return np.array(line)


def _inside(p, line):
    a, b = line, np.roll(line, -1, 0)
    cross = (a[:, 1] > p[1]) != (b[:, 1] > p[1])
    with np.errstate(divide="ignore", invalid="ignore"):
        x = a[:, 0] + (p[1] - a[:, 1]) * (b[:, 0] - a[:, 0]) / (b[:, 1] - a[:, 1])
    return bool(np.sum(cross & (p[0] < x)) % 2)


def _gap(p, line):
    a, d = line, np.roll(line, -1, 0) - line
    t = np.clip(((p - a) * d).sum(1) / np.maximum((d * d).sum(1), 1e-12), 0, 1)
    return float(np.min(np.linalg.norm(a + d * t[:, None] - p, axis=1)))


def _facing(face, verts, way):
    a, b, c = verts[face[0]], verts[face[1]], verts[face[2]]
    return tuple(face) if np.dot(np.cross(b - a, c - a), way[face[0]]) > 0 else tuple(face)[::-1]


# --- Parts all cars have ---------------------------------------------------------------------------------------------

def tyre(car, s, y, z, radius, wide, rim, words=""):
    """A tyre whose outer side stands at y: bulging walls with raised rings and `words` round them, blocks on its tread."""
    half = wide / 2
    middle = y - half
    parts = 72

    def notch(r, out, i):  # (blocks: the shoulders' turn by turn with the ones between the grooves)
        row = 0 if abs(out) > 0.36 * wide else 1 if abs(out) > 0.13 * wide else 2
        return np.where(((i + row) % 3 == 0) & (r > radius - 0.021), 0.007, 0.0)
    wall = [(rim, half - 0.035), (rim + 0.01, half - 0.013), (rim + 0.022, half - 0.006), (rim + 0.05, half - 0.001), (radius - 0.075, half), (radius - 0.05, half - 0.004), (radius - 0.02, half - 0.014), (radius - 0.004, half - 0.03)]
    if radius - 0.075 < rim + 0.052:  # (a low wall: the same rings closer together)
        wall[2:6] = [(rim + (radius - rim) * k, half - o) for k, o in ((0.17, 0.006), (0.38, 0.001), (0.55, 0.0), (0.74, 0.003))]
    tread = []
    for x in (0.25 * wide, 0.0, -0.25 * wide):
        tread += [(radius, x + 0.009), (radius - 0.01, x + 0.006), (radius - 0.01, x - 0.006), (radius, x - 0.009)]
    whole = wall + tread + [(radius - 0.004, -half + 0.03), (radius - 0.05, -half), (rim, -half + 0.03)]
    car.lathe("Trim", whole, (s, middle, z), RUBBER, parts, both=True, crease=30.0, wave=notch)
    for r, thick in ((radius - 0.05, 0.004), (rim + 0.024, 0.003)):
        car.lathe("Trim", [(r + thick, half - 0.006), (r + thick, half + 0.002), (r - thick, half + 0.002), (r - thick, half - 0.006)][::-1], (s, middle, z), (0.07, 0.07, 0.074), 56, both=True)
    r = (rim + 0.03 + radius - 0.055) / 2
    for side in (1, -1):
        for start, text in words:
            for k, letter in enumerate(text):
                a = math.radians(start - k * 9.5)
                if letter != " ":
                    aim = np.array([-math.cos(a) * side, 0.0, math.sin(a)])  # (read from outside, turning with the clock)
                    car.text("Trim", letter, np.array([s, side * (y + 0.0005), z]) + aim * (r - 0.013), 0.036, (0.13, 0.13, 0.135), (0, side, 0), (-math.sin(a) * side, 0, -math.cos(a)), aim, deep=0.002, wide=1.0)


def slab(car, material, at, u, v, w, colour=WHITE, both=False):
    """A block round `at` with half sides u, v and w (vectors)."""
    at, u, v, w = (np.array(k, float) for k in (at, u, v, w))
    car.loft(material, [np.array([at - u - v, at + u - v, at + u + v, at - u + v]) + w * h for h in (-1, 1)], colour, both=both, crease=20.0)


# --- Inside ----------------------------------------------------------------------------------------------------------

def cushion(car, at, size, colour, lean=0.0, both=False, sides=12, power=0.5):
    """A soft block, tipped back by `lean` degrees."""
    c, q = math.cos(math.radians(lean)), math.sin(math.radians(lean))
    soft = lambda v: np.sign(v) * np.abs(v) ** power
    a = np.linspace(0, 2 * math.pi, sides, endpoint=False) + math.pi / sides
    rings = []
    for h in (-86, -60, -25, 25, 60, 86):
        grow, up = soft(math.cos(math.radians(h))), soft(math.sin(math.radians(h)))
        x, y, z = soft(np.cos(a)) * grow * size[0] / 2, soft(np.sin(a)) * grow * size[1] / 2, np.full(sides, up * size[2] / 2)
        rings.append(np.array(at) + np.stack([x * c + z * q, y, z * c - x * q], 1))
    car.loft("Trim", rings, colour, both=both, crease=70.0)


def seat(car, s, y, z, wide, colour, dark, tall=0.6, heads=(0.0,), lean=18.0, ribs=4):
    """A seat whose back meets its cushion at (s, z): for each place, of which `heads` gives the middles across, a back of
    padded `ribs` with seams between them, a cushion in two parts and a headrest on its posts; bolsters at both ends."""
    c, q = math.cos(math.radians(lean)), math.sin(math.radians(lean))
    up = lambda h, out=0.0: (s + h * q + out, h * c + z)
    each = (wide - 0.12) / len(heads)
    a, b = up(tall / 2, 0.055)
    cushion(car, (a, y, b), (0.11, wide - 0.02, tall), dark, lean, power=0.35)
    for h in heads:
        for k in range(ribs):
            a, b = up(tall * (k + 0.5) / ribs, 0.02)
            cushion(car, (a, y + h, b), (0.13, each - 0.012, tall / ribs - 0.004), colour, lean, sides=10)
        for at, long, high in ((-0.135, 0.25, 0.16), (-0.385, 0.24, 0.17)):
            cushion(car, (s + at, y + h, z - 0.02), (long, each - 0.012, high), colour, sides=10)
        a, b = up(tall + 0.1, 0.02)
        cushion(car, (a, y + h, b), (0.11, 0.25, 0.17), colour, lean)
        for e in (-0.05, 0.05):
            low, high = up(tall - 0.03, 0.03), up(tall + 0.06, 0.03)
            car.tube("Chrome", [(low[0], y + h + e, low[1]), (high[0], y + h + e, high[1])], 0.006, (0.2, 0.2, 0.21), 5)
    for e in (-1, 1):
        a, b = up(tall * 0.45, -0.02)
        cushion(car, (a, y + e * (wide / 2 - 0.04), b), (0.18, 0.09, tall * 0.88), colour, lean)
        cushion(car, (s - 0.25, y + e * (wide / 2 - 0.04), z + 0.02), (0.5, 0.09, 0.14), colour)


def steering(car, at, radius, tilt, colour):
    """A steering wheel facing the driver, tipped up by `tilt` degrees."""
    t = math.radians(tilt)
    out, up, across = np.array([math.cos(t), 0, math.sin(t)]), np.array([-math.sin(t), 0, math.cos(t)]), np.array([0, 1.0, 0])
    at = np.array(at, float)
    oval_ring(car, "Trim", at, out, across, up, radius * 2, radius * 2, 0.034, 0.022, colour, 26)
    oval_ring(car, "Trim", at, -out, across, up, radius * 2, radius * 2, 0.034, 0.012, colour, 26)
    slab(car, "Trim", at - out * 0.005, across * 0.065, up * 0.05, out * 0.022, colour)
    for a, b in ((-1, 0.1), (1, 0.1), (0, -1)):
        way = across * a + up * b
        way /= np.linalg.norm(way)
        slab(car, "Gloss", at + way * radius * 0.62 - out * 0.004, way * radius * 0.36, np.cross(way, out) * 0.017, out * 0.007, (0.32, 0.33, 0.34))
    car.tube("Trim", [at - out * 0.26, at], 0.035, DARK, 8)


def tub(car, top, z0, floor, wall, sill=None):
    """The cabin's inside below the windows: a floor and walls, all facing in. `top` is the walls' upper edge along one
    side, (s, y, z) from front to back; it must stay under the windows, or it shows in them. `sill`: the same line out at the windows, which it joins."""
    top = np.array(top, float)
    n = len(top)
    low = top * [1, 0.97, 0] + [0, 0, z0]
    flip = np.array([1.0, -1.0, 1.0])
    ring = np.concatenate([top, (top * flip)[::-1], low, (low * flip)[::-1]])
    faces = [(k, k + 1, 2 * n + k + 1, 2 * n + k) for k in range(2 * n - 1)] + [(2 * n - 1, 0, 2 * n, 4 * n - 1)]
    middle = ring.mean(0)
    car.add("Trim", ring, [_facing(f, ring, middle - ring) for f in faces], wall, crease=20.0)
    car.add("Trim", ring, [_facing((2 * n + k, 2 * n + k + 1, 4 * n - 2 - k, 4 * n - 1 - k), ring, np.tile([0.0, 0.0, 1.0], (4 * n, 1))) for k in range(n - 1)], floor)
    if sill is not None:
        sill = np.array(sill, float)
        ring = np.concatenate([top, (top * flip)[::-1], sill, (sill * flip)[::-1]])
        car.add("Trim", ring, [_facing((k, k + 1, 2 * n + k + 1, 2 * n + k), ring, np.tile([0.0, 0.0, 1.0], (4 * n, 1))) for k in range(2 * n - 1)], wall, crease=20.0)


def disc(s, y, z, r, n=20, stretch=1.0, turn=0.0):
    a = np.linspace(0, 2 * math.pi, n, endpoint=False)
    return np.stack([s + r * np.cos(a + turn), np.full(n, y), z + r * stretch * np.sin(a + turn)], 1)


def oval_ring(car, material, at, out, across, up, wide, tall, thick, deep, colour=WHITE, parts=28):
    """A flat oval ring with a rounded face: an emblem's lines, a lamp's rim."""
    at, out, across, up = (np.array(v, float) for v in (at, out, across, up))
    rings = []
    for grow, h in ((0.5, 0.0), (0.42, deep), (-0.42, deep), (-0.5, 0.0)):
        a = np.linspace(0, 2 * math.pi, parts, endpoint=False)
        rings.append(np.array([at + across * (wide / 2 + thick * grow) * math.cos(t) + up * (tall / 2 + thick * grow) * math.sin(t) + out * h for t in a]))
    if np.dot(np.cross(across, up), out) < 0:
        rings = [r[::-1] for r in rings]
    car.loft(material, rings, colour, caps=False, crease=50.0)


def oval(car, material, at, out, across, up, wide, tall, bulge, colour=WHITE, parts=24, both=False):
    """A filled oval, domed by `bulge`."""
    at, out, across, up = (np.array(v, float) for v in (at, out, across, up))
    a = np.linspace(0, 2 * math.pi, parts, endpoint=False)
    rings = []
    for k in (1.0, 0.75, 0.45, 0.02):
        ring = np.array([at + (across * wide / 2 * math.cos(t) + up * tall / 2 * math.sin(t)) * k + out * bulge * (1 - k * k) for t in a])
        rings.append(ring if np.dot(np.cross(across, up), out) > 0 else ring[::-1])
    car.loft(material, rings, colour, caps=False, both=both, crease=60.0)


def plate(car, at, out, across, words, tilt=0.0):
    """A Philippine number plate, 39 by 14 cm: white, black letters, in a dark frame."""
    at, out, across = (np.array(v, float) for v in (at, out, across))
    up = np.array([0.0, 0.0, 1.0]) + out * tilt
    up /= np.linalg.norm(up)
    for wide, tall, deep, colour, back in ((0.42, 0.168, 0.012, BLACK, 0.0), (0.39, 0.14, 0.004, (0.82, 0.83, 0.82), 0.012)):
        corners = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
        if np.dot(np.cross(across, up), out) < 0:
            corners = corners[::-1]
        rings = [np.array([at + across * a * wide / 2 + up * b * tall / 2 + out * h for a, b in corners]) for h in (back, back + deep)]
        car.loft("Trim", rings, colour, crease=20.0)
    face = at + out * 0.0165
    car.text("Trim", words, face - up * 0.006, 0.088, (0.02, 0.02, 0.025), out, across, up, deep=0.002, narrow=0.62, wide=1.08, fine=3)
    car.text("Trim", "PILIPINAS", face + up * 0.056, 0.013, (0.05, 0.06, 0.16), out, across, up, deep=0.001, wide=1.3)
