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
# and Trim; the last two carry their colours on their corners.
import bpy
import math
import os
import numpy as np
from mathutils import Vector
from mathutils.geometry import delaunay_2d_cdt

MATERIALS = ["Paint", "Glass", "Chrome", "Gloss", "Trim"]
BLACK = (0.035, 0.037, 0.04)
RUBBER = (0.045, 0.045, 0.048)
DARK = (0.012, 0.012, 0.014)
WHITE = (1.0, 1.0, 1.0)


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
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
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


# --- On the surface --------------------------------------------------------------------------------------------------

def hit(f, origin, way, far=1.6, steps=70):
    """Where rays from inside the body first come out of it."""
    origin, way = np.asarray(origin, float), np.asarray(way, float)
    lo, hi = np.zeros(len(origin)), np.full(len(origin), far)
    open_ = np.ones(len(origin), bool)
    for t in np.linspace(0, far, steps)[1:]:
        out = open_ & (f(origin + way * t) > 0)
        hi[out], lo[out] = t, t - far / (steps - 1)
        open_ &= ~out
        if not open_.any():
            break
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
    at.spread = lambda points: [(math.degrees(math.atan2(p[1] - y, -(p[0] - s))), p[2]) for p in points]
    return at


# --- The model -------------------------------------------------------------------------------------------------------

class Car:
    def __init__(self, name, middle):
        self.name, self.middle = name, middle  # (middle: s of the car's middle, the model's origin)
        self.parts = []  # (material, corners (T, 3, 3), normals (T, 3, 3), colour)

    def add(self, material, verts, faces, colour=WHITE, normal=None, crease=38.0, both=False):
        """Faces of any size on verts; their normals from the surface when given, else smooth up to `crease` degrees."""
        verts = np.asarray(verts, float)
        tris = np.array([(f[0], f[i], f[i + 1]) for f in faces for i in range(1, len(f) - 1)], int)
        if not len(tris):
            return
        c = verts[tris]
        flat = np.cross(c[:, 1] - c[:, 0], c[:, 2] - c[:, 0])
        big = np.linalg.norm(flat, axis=1) > 1e-10
        tris, c, flat = tris[big], c[big], flat[big]
        if normal is not None:
            n = np.asarray(normal, float)[tris]
        else:
            n = _creased(verts, tris, flat, crease)
        self.parts.append((material, c, n, colour))
        if both:
            flip = np.array([1.0, -1.0, 1.0])
            self.parts.append((material, (c * flip)[:, ::-1], (n * flip)[:, ::-1], colour))

    def patch(self, material, f, view, outline, lift=0.005, deep=0.012, colour=WHITE, round_=0, grid=0.06, both=True):
        """A part lying on the body: `outline` as seen from `view`, `lift` over the surface, its edge `deep` down into it."""
        angular = hasattr(view, "turn")
        scale = 0.012 if angular else 1.0  # (degrees to about metres, so that the net's cells are square)
        line = _line(np.array(outline, float) * [scale, 1.0], round_, grid * 0.5)
        n = len(line)
        lo, hi = line.min(0), line.max(0)
        inner = [(a, b) for a in np.arange(lo[0] + grid / 2, hi[0], grid) for b in np.arange(lo[1] + grid / 2, hi[1], grid)]
        inner = [p for p in inner if _inside(p, line) and _gap(p, line) > grid * 0.35]
        flat = [Vector(p) for p in list(map(tuple, line)) + inner]
        found = delaunay_2d_cdt(flat, [], [list(range(n))], 1, 1e-6)
        at = np.array([(p.x, p.y) for p in found[0]]) / [scale, 1.0]
        origin, way = view(at[:, 0], at[:, 1])
        way = np.broadcast_to(way, origin.shape)
        on = hit(f, origin, way)
        out = normals(f, on)
        up = on + out * lift
        faces = [_facing(t, up, way) for t in found[2]]
        self.add(material, up, faces, colour, out, both=both)
        if deep > 0:
            edges = {}
            for t in faces:
                for i in range(len(t)):
                    edges[(t[i], t[(i + 1) % len(t)])] = True
            rim = [e for e in edges if (e[1], e[0]) not in edges]
            down = up - out * deep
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

    def rim(self, material, f, view, outline, wide, lift=0.003, deep=0.05, colour=WHITE, both=True):
        """The crisp edge of an opening: a strip `wide` round the outline, on the body, its inner side going `deep` in."""
        line = _line(np.array(outline, float), 0, 0.03)
        if np.sum(line[:, 0] * np.roll(line[:, 1], -1) - np.roll(line[:, 0], -1) * line[:, 1]) < 0:
            line = line[::-1]
        a, b = line - np.roll(line, 1, 0), np.roll(line, -1, 0) - line
        a, b = a / np.linalg.norm(a, axis=1)[:, None], b / np.linalg.norm(b, axis=1)[:, None]
        out = np.stack([a[:, 1] + b[:, 1], -a[:, 0] - b[:, 0]], 1)
        out /= np.maximum((out ** 2).sum(1) / 2.0, 0.5)[:, None]  # (mitred at the corners)
        across = (0.0, 0.25, 0.5, 0.75, 1.0)
        whole = np.concatenate([line + out * wide * t for t in across])
        origin, way = view(whole[:, 0], whole[:, 1])
        way = np.broadcast_to(way, origin.shape)
        on = hit(f, origin, way)
        up = normals(f, on)
        n = len(line)
        flat = on + up * np.repeat([lift] * (len(across) - 1) + [-0.002], n)[:, None]
        self.add(material, flat, [_facing((k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i), flat, way) for k in range(len(across) - 1) for i in range(n)], colour, up, both=both)
        down = np.concatenate([flat[:n], flat[:n] - way[:n] * deep])
        self.add(material, down, [_facing((i, (i + 1) % n, n + (i + 1) % n, n + i), down, flat[:n].mean(0) - down) for i in range(n)], colour, crease=25.0, both=both)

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

    def shell(self, f, core, cell, zones, detail, limit=14000):
        """The body: a net with cells of about `cell` round it, from rays out of the box `core` (s0, s1, y1, z0, z1). `zones`
        gives each face's (material, colour) from its middle, `detail` where the surface's own normals do not hold."""
        s0, s1, y1, z0, z1 = core
        fan = 26  # (cells round an edge)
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
        mesh = bpy.data.meshes.new("shell")
        mesh.from_pydata([tuple(v) for v in verts], [], quads)
        thing = bpy.data.objects.new("shell", mesh)
        bpy.context.scene.collection.objects.link(thing)
        made = thing.modifiers.new("fewer", "DECIMATE")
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
        smooth = normals(f, verts)
        for key in sorted({z for z in zones(mids)}):
            own = [p for p, z in zip(faces, zones(mids)) if z == key]
            crisp = detail(np.array([verts[list(p)].mean(0) for p in own]))
            for part, given in (([p for p, c in zip(own, crisp) if not c], smooth), ([p for p, c in zip(own, crisp) if c], None)):
                if part:
                    self.add(key[0], verts, part, key[1:], given, both=True)
        ins = np.where(detail(mids), 0.0, ins)
        worst = np.argsort(-ins)[:3]
        return len(faces), [(round(float(ins[w]) * 1000, 1), mids[w].round(2).tolist()) for w in worst]  # (mm outside, where)

    # --- Writing it out ---

    def finish(self, glb, blend):
        corners, norms, colours, slots = [], [], [], []
        for material, c, n, colour in self.parts:
            corners.append(c)
            norms.append(n)
            colours.append(np.tile(np.array(tuple(colour) + (1.0,)), (len(c), 3, 1)))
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
        looks = {"Paint": ((0.85, 0.85, 0.84), 0.0, 0.25), "Glass": ((0.03, 0.04, 0.045), 0.0, 0.06), "Chrome": ((0.8, 0.82, 0.84), 1.0, 0.12),
                 "Gloss": (None, 0.0, 0.15), "Trim": (None, 0.0, 0.8)}
        for name in MATERIALS:
            made = bpy.data.materials.new(name)
            made.use_nodes = True
            shader = made.node_tree.nodes["Principled BSDF"]
            tint, metal, rough = looks[name]
            shader.inputs["Metallic"].default_value, shader.inputs["Roughness"].default_value = metal, rough
            if tint:
                shader.inputs["Base Color"].default_value = tint + (1.0,)
            else:
                drawn = made.node_tree.nodes.new("ShaderNodeVertexColor")
                drawn.layer_name = "Col"
                made.node_tree.links.new(drawn.outputs["Color"], shader.inputs["Base Color"])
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

def tyre(car, s, y, z, radius, wide, rim):
    """A tyre whose outer side stands at y: its bulging walls, shoulders with blocks, a tread with grooves round it."""
    half = wide / 2
    middle = y - half
    parts = 44
    notch = lambda r, out, i: np.where((i % 2 == 0) & (r > radius - 0.012), 0.004, 0.0)
    wall = [(rim, half - 0.035), (rim + 0.012, half - 0.012), (rim + 0.05, half - 0.001), (radius - 0.075, half), (radius - 0.045, half - 0.006), (radius - 0.02, half - 0.016), (radius - 0.004, half - 0.032)]
    tread = []
    for x in (0.24 * wide, 0.0, -0.24 * wide):
        tread += [(radius, x + 0.009), (radius - 0.011, x + 0.006), (radius - 0.011, x - 0.006), (radius, x - 0.009)]
    whole = wall + tread + [(radius - 0.004, -half + 0.03), (radius - 0.05, -half), (rim, -half + 0.03)]
    car.lathe("Trim", whole, (s, middle, z), RUBBER, parts, both=True, crease=30.0, wave=notch)
    # A raised ring and the maker's letters, as a paler line on the wall.
    car.lathe("Trim", [(radius - 0.052, half - 0.001), (radius - 0.052, half + 0.0025), (radius - 0.06, half + 0.0025), (radius - 0.06, half - 0.001)][::-1], (s, middle, z), (0.075, 0.075, 0.08), 48, both=True)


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
