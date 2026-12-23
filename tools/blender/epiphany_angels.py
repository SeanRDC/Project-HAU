# Builds the eight stone angels of the Epiphany (areas/epiphany.gd) as sculpted models, in place of
# the cones and planks the game drew before. Poses from the photos in assets/epiphany of angels/
# (153054, 153055, 153057) and assets/images/other references/ ("epiphany begin, facing the campus",
# "epiphany end going to gate"), named by row and place, gate to campus:
#   N1 a staff before it and an open palm held out, its mantle blown to the side
#   N2 both hands lifted to its mouth, a cloth falling from them, slender, its weight on one leg
#   N3 gathering flowers in its arms, its skirt billowing
#   N4 one finger pointing up, a mantle over the shoulder, the other hand at the drapery on its hip
#   S1 an arm stretched out, a lantern hanging from the hand on its chain
#   S2 a pilgrim in a short tunic over a long robe, both hands on the staff before it
#   S3 an arm flung up, a short tunic, bare shins, its wings spread wide
#   S4 not readable in any photo: a made-up pose (hands crossed on the breast) until it is
#
# Every part (lofted drapery with folds, limbs, curls, one leaf per feather) is a closed mesh; a voxel
# remesh melts them into one carved piece, decimated to a game budget. The weathering is baked in the
# vertex colours (dark in the hollows and down from ledges, lichen grey on top).
#
#   blender --background --factory-startup --python tools/blender/epiphany_angels.py [-- --preview <dir> --only N1,N3]
# writes src/drafts/aps-godot/models/epiphany_angels.glb and assets/drafts/3d/epiphany_angels.blend
# (not with --only); --preview renders them in a row from the front and three-quarters into <dir>.
import bpy, bmesh, math, os, random, sys
from mathutils import Vector, Matrix, noise

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
GLB = os.path.join(ROOT, "src", "drafts", "aps-godot", "models", "epiphany_angels.glb")
BLEND = os.path.join(ROOT, "assets", "drafts", "3d", "epiphany_angels.blend")
ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
PREVIEW = os.path.abspath(ARGS[ARGS.index("--preview") + 1]) if "--preview" in ARGS else None
ONLY = ARGS[ARGS.index("--only") + 1].split(",") if "--only" in ARGS else None

# Blender: z up, a figure faces -y (+z in the game), z 0 the pedestal's top. Metres; the figure's own
# right hand is at -x (on the left seen from the road). About 2.15 m to the crown, as beside the
# 1.95 m pedestals in 153055.
VOXEL = 0.012
BUDGET = 14000
# The carved stone's tones as seen (sRGB; written to the model linear): clean, in the hollows, on top.
STONE = Vector((0.80, 0.775, 0.715))
GRIME = Vector((0.33, 0.32, 0.285))
LICHEN = Vector((0.58, 0.57, 0.51))

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version = 0
scene = bpy.context.scene


class Figure:
    """One statue's parts, all closed meshes in one list of points and faces."""

    def __init__(self, name, seed):
        self.name = name
        self.points, self.faces = [], []
        self.random = random.Random(seed)

    def grid(self, rings):
        """Closed skin over rings of points (equal counts), capped at both ends."""
        first, n = len(self.points), len(rings[0])
        for ring in rings:
            self.points.extend(ring)
        for r in range(len(rings) - 1):
            a, b = first + r * n, first + (r + 1) * n
            self.faces.extend((a + i, a + (i + 1) % n, b + (i + 1) % n, b + i) for i in range(n))
        self.faces.append(tuple(range(first + n - 1, first - 1, -1)))
        self.faces.append(tuple(range(first + (len(rings) - 1) * n, first + len(rings) * n)))

    def blob(self, at, size, turn=None, segments=14):
        at, turn, rows = Vector(at), turn or Matrix.Identity(3), max(5, segments // 2)
        rings = []
        for r in range(rows + 1):
            lat = math.pi * (r + 0.12) / (rows + 0.24) - math.pi / 2
            rings.append([at + turn @ Vector((math.cos(lat) * math.cos(a) * size[0], math.cos(lat) * math.sin(a) * size[1], math.sin(lat) * size[2]))
                          for a in (math.tau * k / segments for k in range(segments))])
        self.grid(rings)

    def tube(self, points, radii, flat=1.0, across=None, segments=12):
        """A limb or roll of cloth through the points; `flat` squeezes it along its second axis,
        `across` is the direction its broad side runs."""
        points = [Vector(p) for p in points]
        rings = []
        for i, p in enumerate(points):
            along = (points[min(i + 1, len(points) - 1)] - points[max(i - 1, 0)]).normalized()
            u = Vector(across) if across else along.orthogonal()
            u = (u - along * u.dot(along)).normalized()
            v = along.cross(u)
            r = radii[i] if isinstance(radii, (list, tuple)) else radii
            rings.append([p + (u * math.cos(a) + v * math.sin(a) * flat) * r for a in (math.tau * k / segments for k in range(segments))])
        self.grid(rings)
        for end, r in ((points[0], rings[0]), (points[-1], rings[-1])):
            size = (r[0] - end).length
            if flat > 0.7:
                self.blob(end, (size, size, size), segments=10)

    def curve(self, points, radii, steps=8, **more):
        """tube() along a smooth curve through the points."""
        p = [Vector(q) for q in points]
        p = [p[0] * 2 - p[1]] + p + [p[-1] * 2 - p[-2]]
        r = radii if isinstance(radii, (list, tuple)) else [radii] * len(points)
        out, sizes = [], []
        for i in range(1, len(p) - 2):
            for k in range(steps):
                t = k / steps
                out.append(0.5 * ((2 * p[i]) + (p[i + 1] - p[i - 1]) * t + (2 * p[i - 1] - 5 * p[i] + 4 * p[i + 1] - p[i + 2]) * t * t
                                  + (3 * p[i] - p[i - 1] - 3 * p[i + 1] + p[i + 2]) * t ** 3))
                sizes.append(r[i - 1] + (r[i] - r[i - 1]) * t)
        out.append(p[-2])
        sizes.append(r[-1])
        self.tube(out, sizes, **more)

    def cloth(self, rows, folds=11, depth=0.16, twist=0.6, phase=0.0, billow=None, steps=30, segments=96):
        """Drapery round the body: `rows` from the hem up, (z, x, y, half width, half depth, fold
        depth 0..1). The folds are sharp ridges with round hollows, wandering as they fall.
        `billow` (angle, spread, reach, z of its middle, height) blows it out to one side."""
        rings = []
        for s in range(steps + 1):
            t = s / steps * (len(rows) - 1)
            i = min(int(t), len(rows) - 2)
            f = t - i
            f = f * f * (3 - 2 * f)
            z, x, y, rx, ry, d = (a + (b - a) * f for a, b in zip(rows[i], rows[i + 1]))
            ring = []
            for k in range(segments):
                a = math.tau * k / segments
                wander = 0.5 * math.sin(a * 2 + z * 3.1 + phase) + 0.35 * math.sin(a * 3 - z * 4.7 + phase * 2)
                ridge = 1.0 - abs(math.sin((a * folds + twist * z * 3 + phase) / 2 + wander)) ** 0.6
                second = 1.0 - abs(math.sin(a * folds * 0.85 + wander * 2 + phase * 3)) ** 0.7
                r = 1.0 + depth * d * (ridge * 1.9 + second * 0.6 - 0.75)
                out = 0.0
                if billow:
                    angle, spread, reach, middle, height = billow
                    off = math.atan2(math.sin(a - angle), math.cos(a - angle)) / spread
                    out = reach * math.exp(-off * off) * math.exp(-((z - middle) / height) ** 2) * (1.0 + 0.25 * math.sin(z * 19 + a * 5))
                ring.append(Vector((x + math.cos(a) * (rx * r + out), y + math.sin(a) * (ry * r + out * 0.8), z + 0.03 * d * math.sin(a * folds / 2 + phase))))
            rings.append(ring)
        self.grid(rings)

    def feather(self, base, along, length, width, normal, bend=0.0, thick=0.017):
        """A long leaf: broad to its middle, a round tip, a raised quill, bending towards `normal`."""
        along, normal = along.normalized(), normal.normalized()
        across = along.cross(normal).normalized()
        normal = across.cross(along).normalized()
        rings = []
        for k in range(9):
            t = k / 8
            w = width * (0.55 + 0.45 * math.sin(min(t * 1.5, 1.0) * math.pi / 2)) * (1.0 if t < 0.72 else math.sqrt(max(0.0, 1.0 - ((t - 0.72) / 0.29) ** 2)))
            mid = base + along * (length * t) + normal * (bend * t * t)
            w = max(w, 0.004)
            rings.append([mid + across * (math.cos(a) * w) + normal * (math.sin(a) * thick * (1.0 if math.sin(a) < 0 else 1.0 + 0.7 * (abs(math.cos(a)) < 0.4)))
                          for a in (math.tau * j / 10 for j in range(10))])
        self.grid(rings)

    def wing(self, side, root, lift=0.0, spread=1.0, sweep=0.35, length=1.0):
        """A wing from the shoulder blade: its arm rises and rounds over at the height of the crown,
        the long feathers fall from it to the hip, scaled coverts over their roots (153055, 153057).
        `side` -1 its right; `sweep` turns it back; `lift` raises the tips."""
        root = Vector(root)
        out = Vector((side * math.cos(sweep), math.sin(sweep), 0.0))
        front = Vector((side * math.sin(sweep), -math.cos(sweep), 0.0))
        up = Vector((0, 0, 1))
        at = lambda u, v, w=0.0: root + out * (u * spread) + up * v + front * w

        def on(line, t):
            t = max(0.0, min(1.0, t)) * (len(line) - 1)
            i = min(int(t), len(line) - 2)
            f = t - i
            f = f * f * (3 - 2 * f) * 0.4 + f * 0.6
            return line[i][0] + (line[i + 1][0] - line[i][0]) * f, line[i][1] + (line[i + 1][1] - line[i][1]) * f

        # The arm over the top, and the line the feathers' tips end on: from the ribs down and out to
        # the wing's point at the hip.
        arm = [(0.0, 0.02), (0.07, 0.28), (0.19, 0.48), (0.35, 0.565), (0.50, 0.52), (0.60, 0.37), (0.645, 0.16)]
        tips = [(0.06, -0.16), (0.17, -0.30), (0.33, -0.44), (0.50, -0.58), (0.65, -0.71), (0.76, -0.80), (0.83, -0.80)]
        tips = [(u + lift * 0.25 * i / 6, (v + lift * 0.55 * i / 6) * length) for i, (u, v) in enumerate(tips)]
        self.curve([at(u, v, 0.015) for u, v in arm], [0.075, 0.075, 0.07, 0.062, 0.056, 0.046, 0.03], steps=5)
        # Four layers, the longest behind: the flight feathers, two rows over them, the coverts.
        for layer, (count, size, wide, forward) in enumerate(((13, 1.0, 0.05, -0.03), (12, 0.66, 0.045, -0.002), (11, 0.42, 0.042, 0.022), (10, 0.22, 0.04, 0.042))):
            for k in range(count):
                t = (k + 0.35 * (layer % 2)) / (count - 1)
                u, v = on(arm, 0.05 + 0.95 * t)
                e, g = on(tips, t)
                a, b = at(u, v - 0.01, forward), at(e, g, forward * 0.4)
                self.feather(a, b - a, (b - a).length * size, wide * (1.05 - 0.2 * t), front, bend=0.05 * size * math.sin(t * 3), thick=0.02)
        # Small round scales over the arm.
        for row in range(3):
            for k in range(11):
                u, v = on(arm, 0.08 + 0.88 * (k + 0.5 * (row % 2)) / 11)
                self.blob(at(u, v - 0.02 - row * 0.045, 0.066 - row * 0.004), (0.032, 0.02, 0.036), segments=8)

    def head(self, at, turn=0.0, nod=0.0, tilt=0.0, crown=False, long_hair=False):
        at = Vector(at)
        basis = Matrix.Rotation(turn, 3, "Z") @ Matrix.Rotation(tilt, 3, "Y") @ Matrix.Rotation(nod, 3, "X")
        p = lambda x, y, z: at + basis @ Vector((x, y, z)) * 1.08
        self.blob(p(0, 0, 0.02), (0.098, 0.115, 0.13), basis)
        self.blob(p(0, -0.035, -0.055), (0.066, 0.07, 0.066), basis)  # jaw
        self.blob(p(0, -0.102, -0.09), (0.024, 0.02, 0.018), basis, 8)  # chin
        self.tube([p(0, -0.098, 0.035), p(0, -0.122, -0.022)], [0.012, 0.02], segments=8)  # nose
        self.tube([p(-0.055, -0.092, 0.042), p(0, -0.106, 0.05), p(0.055, -0.092, 0.042)], 0.014, segments=8)  # brows
        self.tube([p(-0.024, -0.103, -0.052), p(0.024, -0.103, -0.052)], 0.010, segments=8)  # lips
        # Curls: a cap of them, deeper at the nape, clear of the face.
        for k in range(120):
            z = 1 - 2 * (k + 0.5) / 120
            a = k * 2.39996
            x, y = math.sqrt(1 - z * z) * math.cos(a), math.sqrt(1 - z * z) * math.sin(a)
            if y < -0.30 and z < 0.62 or z < -0.62:
                continue
            size = self.random.uniform(0.026, 0.042)
            self.blob(p(x * 0.108, y * 0.12 + 0.012, z * 0.135 + 0.032), (size, size, size * 0.9), basis, 7)
        if long_hair:
            for side in (-1, 1):
                for k in range(3):
                    self.curve([p(side * (0.085 + k * 0.012), 0.02 + k * 0.03, 0.0), p(side * (0.12 + k * 0.01), 0.03 + k * 0.03, -0.09),
                                p(side * (0.105 + k * 0.014), 0.04 + k * 0.03, -0.18)], [0.032, 0.032, 0.018], steps=5, segments=8)
        if crown:
            for k in range(11):
                a = math.tau * k / 11
                self.feather(p(math.cos(a) * 0.105, math.sin(a) * 0.115, 0.075), basis @ Vector((math.cos(a) * 0.6, math.sin(a) * 0.6, 1)), 0.075, 0.026,
                             basis @ Vector((math.cos(a), math.sin(a), 0)), thick=0.012)
        self.tube([p(0, 0.015, -0.07), p(0, 0.03, -0.2)], [0.056, 0.07], segments=12)

    def arm(self, shoulder, elbow, wrist, sleeve=1.0, hand=None, fingers="open"):
        """An arm with its sleeve (to `sleeve` of the way down the forearm: 0 to the elbow)."""
        s, e, w = Vector(shoulder), Vector(elbow), Vector(wrist)
        self.tube([s, e, w], [0.062, 0.05, 0.034], segments=12)
        cuff = e.lerp(w, sleeve)
        self.curve([s, s.lerp(e, 0.55), e, cuff], [0.088, 0.086, 0.082, 0.085], steps=6)
        for k in range(4):  # rolls of cloth across the upper arm, and the cuff's drop
            c = s.lerp(e, 0.25 + k * 0.22)
            d = (e - s).normalized()
            o = d.orthogonal()
            self.blob(c + o * 0.02 * (-1) ** k, (0.092, 0.092, 0.022), d.to_track_quat("Z", "X").to_matrix(), 10)
        self.blob(cuff + Vector((0, 0, -0.03)), (0.052, 0.052, 0.085), segments=10)
        d = (Vector(hand) - w).normalized() if hand else (w - e).normalized()
        palm = w + d * 0.06
        side = d.cross(Vector((0, 0, 1)))
        side = side.normalized() if side.length > 0.2 else Vector((1, 0, 0))
        self.tube([w, palm], [0.032, 0.036], segments=10)
        if fingers == "fist":
            self.blob(palm + d * 0.01, (0.046, 0.046, 0.05), segments=10)
        else:
            for k in range(4):
                b = palm + side * (k - 1.5) * 0.019 + d * 0.02
                if fingers == "point" and k != 1:
                    self.tube([b, b + d * 0.02 + Vector((0, -0.03, 0))], [0.013, 0.013], segments=8)
                else:
                    self.tube([b, b + d * (0.1 if fingers == "point" else 0.075)], [0.0135, 0.010], segments=8)
            self.tube([palm - side * 0.03, palm - side * 0.055 + d * 0.045], [0.014, 0.011], segments=8)
        return palm

    def foot(self, at, turn=0.0):
        d = Vector((math.sin(turn), -math.cos(turn), 0))
        a = Vector(at)
        self.tube([a + Vector((0, 0, 0.12)), a + Vector((0, 0, 0.04)), a + d * 0.1 + Vector((0, 0, 0.03)), a + d * 0.18 + Vector((0, 0, 0.022))],
                  [0.042, 0.046, 0.04, 0.03], segments=10)

    def rock(self, scroll=False):
        """The rough base it stands on, over the pedestal."""
        for k in range(26):
            a = self.random.uniform(0, math.tau)
            d = math.sqrt(self.random.random())
            r = self.random.uniform(0.09, 0.16)
            self.blob((math.cos(a) * d * 0.38, math.sin(a) * d * 0.30, 0.0), (r * 1.3, r * 1.1, r * 0.75), segments=8)
        self.blob((0, 0, 0.0), (0.44, 0.36, 0.09))
        if scroll:
            self.curve([(-0.28, -0.26, 0.1), (-0.05, -0.33, 0.14), (0.2, -0.28, 0.1), (0.33, -0.12, 0.14)], [0.05, 0.065, 0.06, 0.045])

    def torso(self, hip, chest, turn=0.0, sash=1):
        """Hips to shoulders under a crossed bodice; returns the shoulders' and the neck's places."""
        hip, chest = Vector(hip), Vector(chest)
        c, s = math.cos(turn), math.sin(turn)
        across = Vector((c, s, 0))
        ahead = Vector((s, -c, 0))
        waist = hip.lerp(chest, 0.45)
        self.tube([hip, waist, chest, chest + Vector((0, 0, 0.13))], [0.175, 0.145, 0.185, 0.12], flat=0.74, across=across, segments=20)
        self.tube([chest + Vector((0, 0, 0.12)) - across * 0.17, chest + Vector((0, 0, 0.15)), chest + Vector((0, 0, 0.12)) + across * 0.17], [0.082, 0.088, 0.082])
        # Folds gathered from the shoulders to the girdle, and the girdle's rolls.
        for k in range(9):
            t = (k - 4) / 4
            top = chest + across * (t * 0.15) + ahead * (0.115 - abs(t) * 0.045) + Vector((0, 0, 0.1))
            low = waist + across * (t * 0.085) + ahead * 0.105
            mid = top.lerp(low, 0.5) + ahead * 0.035
            self.curve([top, mid, low], [0.018, 0.022, 0.014], steps=5, segments=8)
        for k in range(3):
            z = Vector((0, 0, -0.035 * k))
            ring = [waist + z + across * math.cos(a) * 0.158 + ahead * math.sin(a) * 0.122 for a in (math.tau * j / 16 for j in range(17))]
            self.tube(ring, 0.022, segments=8)
        if sash:
            a = chest + across * (0.17 * sash) + Vector((0, 0, 0.13))
            for k in range(4):
                o = Vector((0, 0, -0.035 * k)) + across * (-0.02 * k * sash)
                self.curve([a + o, chest + ahead * (0.155 + 0.008 * (k % 2)) + across * 0.03 * sash + o, waist - across * (0.14 * sash) + ahead * 0.09 + o], [0.03, 0.03, 0.026], steps=6, segments=8)
        return chest + Vector((0, 0, 0.115)) - across * 0.205, chest + Vector((0, 0, 0.115)) + across * 0.205, chest + Vector((0, 0, 0.25))

    def ribbon(self, points, width=0.13, thick=0.035, across=(0, 0.25, 1), rolls=3):
        """A blown length of mantle: parallel rolls of cloth along a curve."""
        across = Vector(across).normalized()
        n = len(points)
        for k in range(rolls):
            o = across * width * ((k + 0.5) / rolls - 0.5) * 2
            taper = [0.45 + 0.55 * math.sin(math.pi * min(1.0, (i + 0.7) / (n + 0.2))) for i in range(n)]
            self.curve([Vector(p) + o * taper[i] + Vector((0, 0.012 * (-1) ** (i + k), 0)) for i, p in enumerate(points)],
                       [width / rolls * 1.25 * q for q in taper], steps=7, flat=0.55, across=across, segments=10)

    def staff(self, foot, top, knob=False):
        self.tube([foot, top], [0.024, 0.022], segments=10)
        if knob:
            self.blob(top, (0.045, 0.045, 0.045), segments=10)

    def flowers(self, at, reach=0.13, count=9):
        at = Vector(at)
        for k in range(count):
            d = Vector((self.random.uniform(-1, 0.6), self.random.uniform(-1, 0.2), self.random.uniform(-0.2, 1))).normalized()
            c = at + d * reach * self.random.uniform(0.65, 1.1)
            for j in range(6):
                a = math.tau * j / 6
                o = d.orthogonal().normalized()
                q = d.cross(o)
                self.feather(c - d * 0.02, (o * math.cos(a) + q * math.sin(a)) + d * 0.7, 0.062, 0.017, d, thick=0.010)
            self.tube([at - Vector((0, 0, 0.05)), c], [0.012, 0.010], segments=6)

    # --- To one carved piece -------------------------------------------------------------------------

    def carve(self):
        data = bpy.data.meshes.new(self.name)
        data.from_pydata(self.points, [], self.faces)
        bm = bmesh.new()
        bm.from_mesh(data)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        bm.to_mesh(data)
        bm.free()
        obj = bpy.data.objects.new(self.name, data)
        scene.collection.objects.link(obj)
        bpy.context.view_layer.objects.active = obj
        for other in scene.collection.objects:
            other.select_set(other == obj)
        melt = obj.modifiers.new("Melt", "REMESH")
        melt.mode = "VOXEL"
        melt.voxel_size = VOXEL
        soft = obj.modifiers.new("Soft", "SMOOTH")
        soft.factor = 0.3
        soft.iterations = 1
        bpy.ops.object.modifier_apply(modifier="Melt")
        bpy.ops.object.modifier_apply(modifier="Soft")
        cut = obj.modifiers.new("Budget", "DECIMATE")
        cut.ratio = min(1.0, BUDGET / max(1, sum(len(p.vertices) - 2 for p in obj.data.polygons)))
        bpy.ops.object.modifier_apply(modifier="Budget")
        # Nothing hangs under the pedestal's top.
        for v in obj.data.vertices:
            v.co.z = max(v.co.z, -0.02)
        obj.data.polygons.foreach_set("use_smooth", [True] * len(obj.data.polygons))
        self.weather(obj.data)
        return obj

    def weather(self, data):
        """Vertex colours: grime in the hollows, streaks down, lichen on what faces the sky."""
        bm = bmesh.new()
        bm.from_mesh(data)
        bm.verts.ensure_lookup_table()
        bm.normal_update()
        # How far each point lies under the surface smoothed over a few centimetres: the hollows of the
        # folds and between the feathers.
        around = [[e.other_vert(v).index for e in v.link_edges] for v in bm.verts]
        place = [v.co.copy() for v in bm.verts]
        for _ in range(7):
            place = [p.lerp(sum((place[j] for j in around[i]), Vector()) / max(1, len(around[i])), 0.6) for i, p in enumerate(place)]
        hollow = [(place[v.index] - v.co).dot(v.normal) / 0.012 for v in bm.verts]
        layer = data.color_attributes.new("Weather", "FLOAT_COLOR", "POINT")
        for v in bm.verts:
            p = v.co
            seed = Vector((hash(self.name) % 1, len(self.name) * 3.1, ord(self.name[0]) + ord(self.name[1]) * 1.7))
            blotch = noise.noise(p * 3.2 + seed) * 0.5 + 0.5
            streak = noise.noise(Vector((p.x * 13, p.y * 13, p.z * 1.6)) + seed) * 0.5 + 0.5
            grime = min(1.0, max(0.0, hollow[v.index] + 0.12)) * 0.85
            grime += max(0.0, streak - 0.5) * 1.7 * (1.0 - max(0.0, v.normal.z)) + max(0.0, 0.3 - p.z) * 1.0 + max(0.0, blotch - 0.6) * 0.7
            grime += max(0.0, -v.normal.z) * 0.25
            sky = max(0.0, v.normal.z - 0.35) * (0.4 + 0.9 * blotch)
            tone = STONE * (0.94 + 0.12 * blotch)
            tone = tone.lerp(LICHEN, min(0.85, sky))
            tone = tone.lerp(GRIME, min(0.8, max(0.0, grime)))
            layer.data[v.index].color = (*(((c + 0.055) / 1.055) ** 2.4 for c in tone), 1.0)
        data.color_attributes.active_color_index = 0
        data.color_attributes.render_color_index = 0
        bm.free()


LEFT, RIGHT = 1, -1  # its own sides


def n1(f):
    f.rock()
    f.cloth([(0.05, 0.02, 0.0, 0.31, 0.25, 1.0), (0.4, 0.01, 0.0, 0.27, 0.22, 1.0), (0.8, -0.01, 0.0, 0.235, 0.19, 0.8), (1.12, -0.02, 0.0, 0.185, 0.145, 0.4)],
            folds=12, billow=(-0.15, 0.55, 0.2, 0.42, 0.3), phase=1.3)
    f.cloth([(0.72, -0.01, 0.0, 0.285, 0.235, 1.0), (0.95, -0.02, 0.0, 0.25, 0.2, 0.9), (1.14, -0.02, 0.0, 0.19, 0.15, 0.3)], folds=10, phase=0.4, twist=1.6)
    r, l, neck = f.torso((-0.02, 0, 1.12), (0.0, 0.0, 1.52), turn=-0.12, sash=LEFT)
    f.head(neck + Vector((-0.02, -0.03, 0.17)), turn=-0.5, nod=0.22, tilt=-0.08)
    f.arm(r, r + Vector((-0.2, -0.12, -0.13)), r + Vector((-0.43, -0.25, -0.02)), sleeve=0.35, hand=r + Vector((-0.6, -0.33, 0.05)))
    f.arm(l, l + Vector((0.08, -0.12, -0.27)), Vector((0.05, -0.31, 1.28)), sleeve=0.6, fingers="fist")
    f.staff((0.0, -0.36, 0.04), (0.0, -0.345, 2.12), knob=True)
    f.ribbon([(0.1, -0.12, 1.14), (0.3, -0.1, 1.05), (0.42, -0.02, 0.86), (0.36, 0.02, 0.66), (0.5, 0.03, 0.5), (0.72, 0.0, 0.5)], width=0.15)
    f.ribbon([(0.18, 0.08, 1.6), (0.32, 0.12, 1.3), (0.36, 0.12, 1.0), (0.46, 0.1, 0.75)], width=0.11, rolls=2, across=(1, 0.3, 0))
    f.foot((-0.12, -0.2, 0.06), -0.3)
    f.wing(RIGHT, (-0.07, 0.13, 1.6), sweep=0.55)
    f.wing(LEFT, (0.07, 0.13, 1.6), sweep=0.3)


def n2(f):
    f.rock()
    # Slender, its hips swung over the standing leg, the other leg eased across, the cloth thin on both.
    f.cloth([(0.05, 0.12, 0.0, 0.2, 0.17, 0.8), (0.35, 0.08, 0.0, 0.18, 0.155, 0.7), (0.65, 0.02, 0.0, 0.185, 0.155, 0.6), (0.95, -0.03, 0.0, 0.2, 0.16, 0.5), (1.18, -0.02, 0.0, 0.165, 0.13, 0.3)],
            folds=8, depth=0.13, phase=2.2, twist=2.4)
    f.curve([(-0.1, -0.03, 1.05), (-0.13, -0.14, 0.62), (-0.02, -0.1, 0.12)], [0.115, 0.085, 0.052])
    f.curve([(0.05, 0.0, 1.05), (0.1, -0.03, 0.6), (0.17, 0.02, 0.1)], [0.12, 0.09, 0.06])
    r, l, neck = f.torso((-0.03, 0, 1.12), (-0.02, 0.01, 1.52), turn=-0.3, sash=0)
    f.head(neck + Vector((-0.05, -0.05, 0.155)), turn=-0.55, nod=0.3, tilt=-0.1)
    mouth = neck + Vector((-0.17, -0.2, 0.08))
    f.arm(r, r + Vector((-0.09, -0.17, -0.2)), mouth + Vector((-0.02, -0.02, -0.05)), sleeve=0.2, hand=mouth + Vector((0.02, 0.0, 0.05)), fingers="fist")
    f.arm(l, l + Vector((-0.05, -0.24, -0.2)), mouth + Vector((0.05, -0.03, -0.07)), sleeve=0.3, hand=mouth + Vector((0.0, 0.0, 0.04)), fingers="fist")
    f.ribbon([mouth + Vector((0, -0.02, -0.02)), mouth + Vector((-0.03, -0.03, -0.22)), mouth + Vector((0.0, -0.01, -0.45)), mouth + Vector((0.02, 0.02, -0.66))], width=0.1, across=(1, -0.3, 0), rolls=3)
    f.ribbon([(-0.2, -0.05, 1.06), (-0.03, -0.17, 1.12), (0.16, -0.08, 1.08), (0.2, 0.06, 0.95)], width=0.07, rolls=2)
    f.foot((-0.02, -0.09, 0.05), -0.35)
    f.foot((0.18, 0.0, 0.05), 0.35)
    f.wing(RIGHT, (-0.07, 0.13, 1.56), sweep=0.75, length=0.98)
    f.wing(LEFT, (0.06, 0.14, 1.56), sweep=0.35, spread=0.9)


def n3(f):
    f.rock(scroll=True)
    f.cloth([(0.1, 0.03, 0.02, 0.27, 0.23, 1.0), (0.38, 0.04, 0.01, 0.29, 0.24, 1.0), (0.75, 0.0, 0.0, 0.25, 0.21, 0.9), (1.1, -0.02, 0.0, 0.185, 0.15, 0.4)],
            folds=10, depth=0.2, billow=(0.1, 0.7, 0.24, 0.48, 0.24), phase=0.2, twist=2.8)
    f.curve([(-0.08, -0.04, 1.02), (-0.16, -0.17, 0.62), (-0.1, -0.12, 0.2)], [0.13, 0.11, 0.07])
    f.cloth([(0.86, 0.0, 0.0, 0.29, 0.24, 1.0), (1.02, -0.01, 0.0, 0.26, 0.21, 1.0), (1.18, -0.01, 0.0, 0.18, 0.145, 0.4)], folds=9, depth=0.24, phase=2.0, twist=5.0, billow=(0.2, 0.6, 0.1, 0.95, 0.12))
    r, l, neck = f.torso((-0.02, 0, 1.13), (0.0, 0.0, 1.53), turn=-0.25, sash=RIGHT)
    f.head(neck + Vector((-0.04, -0.04, 0.165)), turn=-0.6, nod=0.36, tilt=-0.18)
    bunch = r + Vector((-0.16, -0.19, 0.04))
    f.arm(r, r + Vector((-0.15, -0.09, -0.24)), bunch + Vector((0.02, 0.02, -0.13)), sleeve=0.4, hand=bunch, fingers="fist")
    f.arm(l, l + Vector((0.1, -0.13, -0.25)), Vector((-0.02, -0.29, 1.35)), sleeve=0.8, hand=(-0.15, -0.3, 1.4))
    f.flowers(bunch + Vector((0, 0, 0.03)), reach=0.13, count=9)
    f.flowers((-0.12, -0.27, 1.43), reach=0.11, count=7)
    f.ribbon([(0.24, -0.02, 1.5), (0.3, -0.1, 1.3), (0.2, -0.2, 1.18), (0.0, -0.24, 1.14), (-0.2, -0.16, 1.2)], width=0.11)
    f.foot((-0.09, -0.2, 0.12), -0.2)
    f.foot((0.14, -0.14, 0.08), 0.5)
    f.wing(RIGHT, (-0.07, 0.13, 1.6), sweep=0.6, spread=0.9)
    f.wing(LEFT, (0.07, 0.13, 1.6), sweep=0.25)


def n4(f):
    f.rock()
    f.cloth([(0.04, 0.05, 0.02, 0.27, 0.22, 1.0), (0.35, 0.03, 0.01, 0.235, 0.19, 1.0), (0.75, 0.0, 0.0, 0.215, 0.175, 0.9), (1.14, -0.01, 0.0, 0.175, 0.14, 0.4)],
            folds=11, depth=0.19, twist=0.3, phase=0.9, billow=(0.25, 0.5, 0.14, 0.12, 0.22))
    f.curve([(-0.09, -0.02, 1.0), (-0.14, -0.13, 0.6), (-0.13, -0.06, 0.18)], [0.12, 0.1, 0.07])
    # The mantle: off the left shoulder, across the back and the hip, a long tail to the rock.
    f.ribbon([(0.22, -0.02, 1.68), (0.29, -0.04, 1.45), (0.27, -0.12, 1.2), (0.1, -0.22, 1.07), (-0.13, -0.19, 1.06)], width=0.13)
    f.ribbon([(0.26, 0.05, 1.6), (0.31, 0.08, 1.2), (0.27, 0.1, 0.8), (0.28, 0.08, 0.4), (0.38, 0.04, 0.08)], width=0.13, across=(1, -0.4, 0), rolls=3)
    f.ribbon([(-0.02, -0.21, 1.08), (0.03, -0.24, 0.85), (0.05, -0.23, 0.55), (0.1, -0.22, 0.25)], width=0.08, across=(1, 0, 0), rolls=2)
    r, l, neck = f.torso((-0.01, 0, 1.13), (0.0, 0.0, 1.53), turn=-0.1, sash=LEFT)
    f.head(neck + Vector((-0.01, -0.03, 0.17)), turn=-0.25, nod=0.12, tilt=0.05, crown=True, long_hair=True)
    f.arm(r, r + Vector((-0.19, -0.12, -0.15)), r + Vector((-0.27, -0.2, 0.14)), sleeve=0.05, hand=r + Vector((-0.28, -0.21, 0.4)), fingers="point")
    f.arm(l, l + Vector((0.08, -0.12, -0.28)), Vector((0.02, -0.26, 1.13)), sleeve=0.7, hand=(-0.12, -0.28, 1.1))
    f.foot((-0.13, -0.16, 0.05), -0.25)
    f.wing(RIGHT, (-0.07, 0.14, 1.6), sweep=0.8, spread=0.85)
    f.wing(LEFT, (0.07, 0.13, 1.62), sweep=0.25, length=1.08)


def s1(f):
    f.rock()
    f.cloth([(0.06, 0.03, 0.03, 0.25, 0.22, 1.0), (0.4, 0.02, 0.02, 0.235, 0.2, 1.0), (0.8, 0.0, 0.0, 0.23, 0.185, 0.9), (1.13, -0.01, 0.0, 0.18, 0.145, 0.4)],
            folds=10, depth=0.2, twist=2.0, phase=2.7, billow=(1.35, 0.7, 0.22, 0.55, 0.25))
    f.curve([(-0.07, -0.05, 1.0), (-0.12, -0.2, 0.62), (-0.08, -0.12, 0.12)], [0.12, 0.09, 0.052])
    f.cloth([(0.66, 0.0, 0.02, 0.27, 0.23, 1.0), (0.92, 0.0, 0.0, 0.24, 0.195, 1.0), (1.15, -0.01, 0.0, 0.18, 0.145, 0.3)], folds=8, depth=0.2, phase=0.5, twist=3.5)
    r, l, neck = f.torso((-0.01, 0, 1.13), (0.0, -0.02, 1.53), turn=0.15, sash=RIGHT)
    f.head(neck + Vector((-0.02, -0.05, 0.16)), turn=-0.2, nod=0.15)
    palm = f.arm(r, r + Vector((-0.12, -0.24, -0.06)), r + Vector((-0.17, -0.5, 0.1)), sleeve=0.1, hand=r + Vector((-0.18, -0.68, 0.14)))
    f.arm(l, l + Vector((0.06, -0.16, -0.25)), Vector((0.03, -0.27, 1.42)), sleeve=0.6, hand=(-0.1, -0.3, 1.45))
    # The lantern on its chain.
    drop = palm + Vector((0, -0.04, -0.03))
    f.tube([drop, drop - Vector((0, 0, 0.62))], [0.011, 0.011], segments=8)
    low = drop - Vector((0, 0, 0.62))
    f.tube([low, low - Vector((0, 0, 0.05)), low - Vector((0, 0, 0.07)), low - Vector((0, 0, 0.2)), low - Vector((0, 0, 0.23))], [0.02, 0.07, 0.055, 0.055, 0.075], segments=8)
    f.ribbon([(0.1, 0.16, 1.2), (0.2, 0.26, 0.98), (0.26, 0.36, 0.8), (0.24, 0.48, 0.72)], width=0.12, across=(0.6, 0, 1))
    f.foot((-0.08, -0.13, 0.05), -0.1)
    f.foot((0.12, 0.0, 0.05), 0.4)
    f.wing(RIGHT, (-0.07, 0.13, 1.6), sweep=0.7)
    f.wing(LEFT, (0.07, 0.13, 1.6), sweep=0.7)


def s2(f):
    f.rock()
    f.cloth([(0.04, 0.0, 0.0, 0.28, 0.23, 1.0), (0.45, 0.0, 0.0, 0.255, 0.21, 1.0), (0.85, 0.0, 0.0, 0.23, 0.19, 0.7), (1.05, 0.0, 0.0, 0.2, 0.16, 0.4)], folds=15, depth=0.15, twist=0.1, phase=0.6)
    f.cloth([(0.8, 0.0, 0.0, 0.3, 0.245, 1.0), (0.98, 0.0, 0.0, 0.255, 0.21, 0.9), (1.18, 0.0, 0.0, 0.18, 0.145, 0.3)], folds=16, depth=0.16, twist=0.1, phase=1.7)
    f.cloth([(1.38, 0.0, 0.01, 0.3, 0.225, 1.0), (1.52, 0.0, 0.01, 0.27, 0.2, 0.8), (1.7, 0.0, 0.01, 0.13, 0.12, 0.2)], folds=13, depth=0.14, phase=0.3)
    r, l, neck = f.torso((0, 0, 1.13), (0.0, 0.0, 1.53), sash=0)
    f.head(neck + Vector((0, -0.03, 0.17)), turn=0.3, nod=0.05, long_hair=True)
    f.arm(r, r + Vector((-0.1, -0.12, -0.27)), Vector((-0.03, -0.31, 1.42)), sleeve=0.7, fingers="fist")
    f.arm(l, l + Vector((0.12, -0.08, -0.29)), Vector((0.05, -0.29, 1.2)), sleeve=0.7, fingers="fist")
    f.staff((0.01, -0.36, 0.04), (0.01, -0.35, 2.02), knob=True)
    f.blob((0.17, -0.31, 0.12), (0.075, 0.075, 0.09))  # the water jar at its feet
    f.tube([(0.17, -0.31, 0.19), (0.17, -0.31, 0.27)], [0.035, 0.05], segments=10)
    f.foot((-0.1, -0.2, 0.05), -0.2)
    f.wing(RIGHT, (-0.07, 0.14, 1.6), sweep=0.45, spread=1.05)
    f.wing(LEFT, (0.07, 0.14, 1.6), sweep=0.45, spread=1.05)


def s3(f):
    f.rock()
    for side, knee, ankle in ((-1, (-0.13, -0.09, 0.6), (-0.14, -0.02, 0.1)), (1, (0.13, -0.02, 0.6), (0.17, 0.05, 0.1))):
        f.curve([(side * 0.08, 0.0, 1.0), knee, ankle], [0.115, 0.075, 0.05])
        shin = Vector(knee).lerp(Vector(ankle), 0.35)
        f.tube([shin, Vector(knee).lerp(Vector(ankle), 0.9)], [0.082, 0.062], segments=14)
        f.blob(shin, (0.092, 0.092, 0.03), segments=12)
        f.foot(Vector(ankle) - Vector((0, 0, 0.05)), side * 0.35)
    f.cloth([(0.66, 0.0, 0.0, 0.29, 0.235, 1.0), (0.9, 0.0, 0.0, 0.245, 0.2, 0.9), (1.15, 0.0, 0.0, 0.18, 0.145, 0.3)], folds=12, depth=0.2, phase=1.1, twist=0.8, billow=(0.3, 0.6, 0.08, 0.72, 0.14))
    r, l, neck = f.torso((0, 0, 1.13), (0.0, 0.0, 1.53), turn=0.1, sash=RIGHT)
    f.head(neck + Vector((-0.01, -0.02, 0.17)), turn=-0.3, nod=-0.12)
    f.arm(r, r + Vector((-0.17, -0.05, 0.17)), r + Vector((-0.29, -0.1, 0.47)), sleeve=0.0, hand=r + Vector((-0.33, -0.12, 0.7)))
    f.arm(l, l + Vector((0.15, -0.05, -0.25)), l + Vector((0.12, -0.24, -0.42)), sleeve=0.1, fingers="fist")
    f.ribbon([(0.2, 0.06, 1.62), (0.3, 0.16, 1.3), (0.3, 0.2, 0.9), (0.42, 0.2, 0.55)], width=0.15, across=(1, -0.3, 0))
    f.ribbon([(-0.1, 0.14, 1.6), (-0.12, 0.2, 1.2), (-0.1, 0.22, 0.8), (-0.02, 0.22, 0.45)], width=0.15, across=(1, 0.2, 0))
    f.wing(RIGHT, (-0.07, 0.15, 1.58), sweep=0.35, spread=1.15, lift=0.55)
    f.wing(LEFT, (0.07, 0.15, 1.58), sweep=0.35, spread=1.15, lift=0.55)


def s4(f):
    f.rock()
    f.cloth([(0.04, -0.02, 0.0, 0.28, 0.235, 1.0), (0.4, -0.01, 0.0, 0.245, 0.2, 1.0), (0.8, 0.0, 0.0, 0.22, 0.18, 0.9), (1.14, 0.0, 0.0, 0.178, 0.142, 0.4)],
            folds=11, depth=0.19, twist=0.9, phase=3.3, billow=(2.8, 0.55, 0.14, 0.25, 0.25))
    f.curve([(0.09, -0.02, 1.0), (0.14, -0.14, 0.6), (0.1, -0.08, 0.15)], [0.12, 0.1, 0.07])
    f.ribbon([(-0.22, 0.0, 1.66), (-0.28, -0.06, 1.4), (-0.24, -0.14, 1.15), (-0.05, -0.22, 1.02), (0.18, -0.16, 1.05)], width=0.12)
    f.ribbon([(-0.24, 0.06, 1.55), (-0.3, 0.09, 1.1), (-0.28, 0.08, 0.6), (-0.38, 0.04, 0.12)], width=0.13, across=(1, 0.4, 0))
    r, l, neck = f.torso((0, 0, 1.13), (0.0, 0.0, 1.53), turn=0.1, sash=RIGHT)
    f.head(neck + Vector((0.02, -0.05, 0.16)), turn=0.35, nod=0.38, long_hair=True)
    f.arm(r, r + Vector((-0.07, -0.13, -0.26)), Vector((0.02, -0.235, 1.53)), sleeve=0.6, hand=(0.13, -0.21, 1.6))
    f.arm(l, l + Vector((0.07, -0.13, -0.26)), Vector((-0.02, -0.265, 1.5)), sleeve=0.6, hand=(-0.13, -0.23, 1.58))
    f.foot((0.1, -0.18, 0.05), 0.2)
    f.wing(RIGHT, (-0.07, 0.14, 1.6), sweep=0.4)
    f.wing(LEFT, (0.07, 0.14, 1.6), sweep=0.5)


FIGURES = {"N1": n1, "N2": n2, "N3": n3, "N4": n4, "S1": s1, "S2": s2, "S3": s3, "S4": s4}

stone = bpy.data.materials.new("stone")
stone.use_nodes = True
nodes = stone.node_tree
paint = nodes.nodes.new("ShaderNodeVertexColor")
paint.layer_name = "Weather"
nodes.links.new(paint.outputs["Color"], nodes.nodes["Principled BSDF"].inputs["Base Color"])
nodes.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.95

made = []
for index, (name, build) in enumerate(FIGURES.items()):
    if ONLY and name not in ONLY:
        continue
    figure = Figure("Angel" + name, 1933 + index)
    build(figure)
    obj = figure.carve()
    obj.data.materials.append(stone)
    made.append(obj)
    points = [v.co for v in obj.data.vertices]
    print("%s: %d triangles, %.2f m tall, %.2f m across" % (obj.name, sum(len(p.vertices) - 2 for p in obj.data.polygons),
          max(p.z for p in points), max(p.x for p in points) - min(p.x for p in points)))

if not ONLY:
    os.makedirs(os.path.dirname(GLB), exist_ok=True)
    os.makedirs(os.path.dirname(BLEND), exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=GLB, export_format="GLB", export_yup=True, export_apply=True, export_vertex_color="ACTIVE", export_texcoords=False)
    bpy.ops.wm.save_as_mainfile(filepath=BLEND, compress=True)

if PREVIEW:
    os.makedirs(PREVIEW, exist_ok=True)
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.display.shading.light = "STUDIO"
    scene.display.shading.color_type = "VERTEX"
    scene.display.shading.show_cavity = False
    scene.display.shading.show_shadows = True
    scene.view_settings.view_transform = "Standard"
    columns = min(4, len(made))
    rows = math.ceil(len(made) / columns)
    scene.render.resolution_x, scene.render.resolution_y = 480 * columns, 560 * rows
    data = bpy.data.cameras.new("Preview")
    data.type = "ORTHO"
    cam = bpy.data.objects.new("Preview", data)
    scene.collection.objects.link(cam)
    scene.camera = cam
    data.ortho_scale = max(480 * columns, 560 * rows) / 560 * 2.6
    for view, turn in (("front", 0.0), ("left", 0.8), ("side", math.pi / 2)):
        for i, obj in enumerate(made):
            obj.rotation_euler.z = turn
            obj.location = ((i % columns - (columns - 1) / 2) * 2.6 * 480 / 560, 0, -(i // columns) * 2.6)
        cam.location = (0, -12, 1.1 - (rows - 1) * 1.3)
        cam.rotation_euler = (math.pi / 2, 0, 0)
        scene.render.filepath = os.path.join(PREVIEW, "angels_%s.png" % view)
        bpy.ops.render.render(write_still=True)
