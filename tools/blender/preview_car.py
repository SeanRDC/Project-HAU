# Renders a car model (.blend) in its colours under a plain sky, to check it before taking it into Godot.
#   blender --background assets/drafts/3d/car_fortuner.blend --python tools/blender/preview_car.py -- <out dir> [view ...] [--paint r,g,b]
import bpy, math, os, sys
from mathutils import Vector

args = sys.argv[sys.argv.index("--") + 1:]
paint = args[args.index("--paint") + 1] if "--paint" in args else None
names = [a for a in args[1:] if a not in ("--paint", paint)]
VIEWS = {"front34": (38, 16, 5.6, (0, 0.3, 0.8)), "rear34": (142, 16, 5.6, (0, -0.3, 0.8)), "side": (90, 3, 5.3, (0, 0, 0.9)), "left": (-90, 3, 5.3, (0, 0, 0.9)),
         "front": (0, 4, 2.7, (0, 0, 0.9)), "rear": (180, 4, 2.7, (0, 0, 0.9)), "top": (20, 60, 5.6, (0, 0, 0.8)),
         "face": (24, 10, 1.9, (0.3, 2.2, 0.85)), "lamp": (150, 10, 1.9, (0.3, -2.2, 0.95)), "tail": (150, 12, 0.75, (0.55, -2.4, 1.13)), "nose": (30, 12, 0.9, (0.6, 2.3, 0.75)), "wheel": (80, 5, 1.4, (0.9, 1.45, 0.5)),
         "tyre": (35, 12, 1.5, (0.8, 1.45, 0.5)), "mirror": (160, 15, 1.2, (0.9, 0.75, 1.2)), "under": (40, -25, 5.6, (0, 0, 0.6))}
scene = bpy.context.scene
scene.render.engine = "BLENDER_EEVEE"
scene.eevee.taa_render_samples = 24
scene.render.resolution_x, scene.render.resolution_y = 960, 640
scene.view_settings.view_transform = "Standard"
world = bpy.data.worlds.new("World")
scene.world = world
world.use_nodes = True
nodes, links = world.node_tree.nodes, world.node_tree.links
way, split, ramp = nodes.new("ShaderNodeTexCoord"), nodes.new("ShaderNodeSeparateXYZ"), nodes.new("ShaderNodeValToRGB")
links.new(way.outputs["Generated"], split.inputs[0])
links.new(split.outputs["Z"], ramp.inputs[0])
links.new(ramp.outputs[0], nodes["Background"].inputs[0])
ramp.color_ramp.elements[0].position, ramp.color_ramp.elements[0].color = 0.0, (0.16, 0.15, 0.13, 1)
ramp.color_ramp.elements[1].position, ramp.color_ramp.elements[1].color = 0.6, (0.25, 0.42, 0.75, 1)
band = ramp.color_ramp.elements.new(0.03)
band.color = (0.75, 0.8, 0.85, 1)
nodes["Background"].inputs[1].default_value = 0.9
sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN"))
sun.data.energy, sun.data.angle = 3.0, 0.02
sun.rotation_euler = (math.radians(48), 0, math.radians(35))
scene.collection.objects.link(sun)
bpy.ops.mesh.primitive_plane_add(size=40)
ground = bpy.data.materials.new("Ground")
ground.use_nodes = True
ground.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.3, 0.29, 0.27, 1)
floor = bpy.context.object
floor.data.materials.append(ground)
if paint:
    bpy.data.materials["Paint"].node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = tuple(float(v) for v in paint.split(",")) + (1.0,)
for made in bpy.data.materials:  # faces seen from behind, which the game does not draw, show in magenta
    nodes, links = made.node_tree.nodes, made.node_tree.links
    out = next(n for n in nodes if n.type == "OUTPUT_MATERIAL")
    side, wrong, mix = nodes.new("ShaderNodeNewGeometry"), nodes.new("ShaderNodeEmission"), nodes.new("ShaderNodeMixShader")
    wrong.inputs[0].default_value = (1, 0, 1, 1)
    links.new(side.outputs["Backfacing"], mix.inputs[0])
    links.new(out.inputs[0].links[0].from_socket, mix.inputs[1])
    links.new(wrong.outputs[0], mix.inputs[2])
    links.new(mix.outputs[0], out.inputs[0])
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
cam.data.type = "ORTHO"
scene.collection.objects.link(cam)
scene.camera = cam
os.makedirs(args[0], exist_ok=True)
for name in names or VIEWS:
    turn, up, wide, target = VIEWS[name]
    a, b = math.radians(turn), math.radians(up)
    away = Vector((math.sin(a) * math.cos(b), math.cos(a) * math.cos(b), math.sin(b)))
    cam.data.ortho_scale = wide
    floor.hide_render = up < 0
    cam.location = Vector(target) + away * 12
    cam.rotation_euler = (-away).to_track_quat("-Z", "Y").to_euler()
    scene.render.filepath = os.path.join(args[0], name + ".png")
    bpy.ops.render.render(write_still=True)
