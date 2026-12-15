import bpy
import math
import sys

bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)

def material(name, color, metallic=0.0):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*color, 1)
    m.use_nodes = True
    p = m.node_tree.nodes.get('Principled BSDF')
    p.inputs['Base Color'].default_value = (*color, 1)
    p.inputs['Metallic'].default_value = metallic
    p.inputs['Roughness'].default_value = 0.52
    return m

stone = material('Basalt', (0.055, 0.095, 0.16))
trim = material('Brass', (0.85, 0.48, 0.12), 0.55)
light = material('Turquoise enamel', (0.05, 0.72, 0.66), 0.18)
parts = []

def block(loc, dims, mat, angle=0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    obj = bpy.context.object
    obj.dimensions = dims
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.rotation_euler[1] = angle
    obj.data.materials.append(mat)
    bevel = obj.modifiers.new('Rounded edges', 'BEVEL')
    bevel.width = 0.09
    bevel.segments = 2
    bpy.ops.object.modifier_apply(modifier=bevel.name)
    parts.append(obj)

# The opening faces along Blender Y, which becomes Godot -Z.
for x in (-2.0, 2.0):
    block((x, 0, 0.2), (1.0, 1.3, 0.4), stone)
    block((x, 0, 1.75), (0.65, 0.9, 3.1), stone)
    for z in (0.65, 2.8):
        block((x, 0, z), (0.78, 1.0, 0.16), trim)
for i in range(9):
    a = math.pi * i / 8
    x = 2 * math.cos(a)
    z = 2.8 + 1.65 * math.sin(a)
    block((x, 0, z), (0.72, 1.0, 0.65), trim if i == 4 else stone, -a + math.pi / 2)
block((0, -0.55, 4.45), (0.4, 0.15, 0.4), light, math.pi / 4)

# Join by material to keep the exported model light to draw.
groups = [(mat, [o for o in parts if o.data.materials[0] == mat]) for mat in (stone, trim, light)]
for mat, group in groups:
    bpy.ops.object.select_all(action='DESELECT')
    for o in group:
        o.select_set(True)
    bpy.context.view_layer.objects.active = group[0]
    bpy.ops.object.join()
    bpy.context.object.name = mat.name

args = sys.argv[sys.argv.index('--') + 1:]
out = args[0]
bpy.ops.wm.save_as_mainfile(filepath=args[1] if len(args) > 1 else out.rsplit('.', 1)[0] + '.blend')
if len(args) < 3 or args[2] != 'source-only':
    bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', export_apply=True)
