import random
import sys
import re
import zipfile
from pathlib import Path

rng = random.Random(217)
lines = [
    '[gd_scene format=3]',
    '[ext_resource type="PackedScene" path="res://assets/kenney/platformer-kit/tree.glb" id="tree"]',
    '[ext_resource type="PackedScene" path="res://assets/kenney/platformer-kit/tree-pine.glb" id="pine"]',
]
def color(c):
    return 'Color(%s, %s, %s, 1)' % c

for name, c in {
    'earth': (0.25, 0.32, 0.17),
    'hill': (0.28, 0.39, 0.25),
    'far': (0.35, 0.43, 0.34),
    'stone': (0.48, 0.33, 0.20),
    'cap': (0.63, 0.45, 0.25),
    'inlay': (0.27, 0.23, 0.16),
}.items():
    lines += [f'[sub_resource type="StandardMaterial3D" id="{name}"]',
              f'albedo_color = {color(c)}', 'roughness = 0.95']
lines += [
    '[sub_resource type="BoxMesh" id="floor"]',
    'material = SubResource("earth")', 'size = Vector3(260, 1, 1200)',
    '[sub_resource type="SphereMesh" id="hillmesh"]',
    'material = SubResource("hill")', 'radius = 0.5', 'height = 1.0',
    'radial_segments = 9', 'rings = 4',
    '[sub_resource type="SphereMesh" id="farmesh"]',
    'material = SubResource("far")', 'radius = 0.5', 'height = 1.0',
    'radial_segments = 8', 'rings = 3',
    '[sub_resource type="BoxMesh" id="column"]',
    'material = SubResource("stone")', 'size = Vector3(1, 1, 1)',
    '[sub_resource type="BoxMesh" id="capital"]',
    'material = SubResource("cap")', 'size = Vector3(1, 1, 1)',
    '[sub_resource type="BoxMesh" id="insetmesh"]',
    'material = SubResource("inlay")', 'size = Vector3(1, 1, 1)',
    '[sub_resource type="BoxMesh" id="foundation"]',
    'material = SubResource("stone")', 'size = Vector3(4.14, 7.5, 4.14)',
    '[node name="TempleLandscape" type="Node3D"]',
]
def mesh(name, resource, pos, scale=(1, 1, 1), yaw=0):
    lines.extend([f'[node name="{name}" type="MeshInstance3D" parent="."]',
        f'position = Vector3({pos[0]:.3f}, {pos[1]:.3f}, {pos[2]:.3f})',
        f'scale = Vector3({scale[0]:.3f}, {scale[1]:.3f}, {scale[2]:.3f})',
        f'rotation = Vector3(0, {yaw:.3f}, 0)',
        f'mesh = SubResource("{resource}")', 'cast_shadow = 0'])

# Solo scenografia, sotto il percorso e fuori dalla zona di gioco.
mesh('ForestFloor', 'floor', (0, -10.0, -530))
# Fasce e rilievi sul lato interno delle pareti del vestibolo.
for side in (-1, 1):
    tag = 'West' if side < 0 else 'East'
    for i, z in enumerate((-176, -170.5, -165, -159.5, -154)):
        mesh(f'{tag}Pilaster{i}', 'column', (side * 8.82, 5, z), (0.45, 9.0, 0.65))
        for j, y in enumerate((0.6, 9.4)):
            mesh(f'{tag}Moulding{i}_{j}', 'capital', (side * 8.72, y, z), (0.65, 0.55, 1.15))
    for i, y in enumerate((0.15, 9.85)):
        mesh(f'{tag}Frieze{i}', 'capital', (side * 8.78, y, -165), (0.5, 0.3, 25))
    for i, z in enumerate((-173.25, -167.75, -162.25, -156.75)):
        mesh(f'{tag}Relief{i}', 'capital', (side * 8.92, 5.2, z), (0.22, 2.3, 2.3))
        mesh(f'{tag}Inset{i}', 'insetmesh', (side * 8.76, 5.2, z), (0.2, 1.7, 1.7))
        mesh(f'{tag}Seal{i}', 'capital', (side * 8.60, 5.2, z), (0.16, 0.75, 0.75))
# Il corridoio originale ha una parete continua sul lato X negativo.
for i, z in enumerate(range(-205, -266, -10)):
    mesh(f'CorridorPilaster{i}', 'column', (-4.55, 6, z - 4.7), (0.5, 11, 0.65))
    for j, y in enumerate((0.6, 11.4)):
        mesh(f'CorridorTrim{i}_{j}', 'capital', (-4.43, y, z - 4.7), (0.7, 0.5, 1.2))
    mesh(f'CorridorFrame{i}', 'capital', (-4.57, 6, z), (0.35, 3.4, 3.4))
    mesh(f'CorridorInset{i}', 'insetmesh', (-4.34, 6, z), (0.2, 2.7, 2.7))
    mesh(f'CorridorSeal{i}', 'capital', (-4.18, 6, z), (0.2, 1.1, 1.1))
    for j, y in enumerate((0.2, 10.1)):
        mesh(f'CorridorBand{i}_{j}', 'capital', (-4.55, y, z), (0.4, 0.25, 10))
if len(sys.argv) > 2:
    with zipfile.ZipFile(sys.argv[2]) as archive:
        original = archive.read('level_10.tscn').decode('utf-8-sig').replace('\r', '')
    for i, block in enumerate(re.split(r'(?m)(?=^\[node )', original)):
        if not re.match(r'^\[node name="[^"]+" parent="(?:Jungle|Temple)" instance=', block):
            continue
        match = re.search(r'transform = Transform3D\(([^)]+)\)', block)
        if not match:
            continue
        values = [float(v.strip()) for v in match.group(1).split(',')]
        if len(values) == 12 and abs(values[10] + 2.0) < 0.05:
            mesh(f'Foundation{i}', 'foundation', (values[9], -5.75, values[11]))
for side in (-1, 1):
    tag = 'West' if side < 0 else 'East'
    for i, z in enumerate(range(20, -1100, -32)):
        mesh(f'{tag}Far{i}', 'farmesh',
             (side * rng.uniform(85, 110), -10, z),
             (rng.uniform(34, 55), rng.uniform(28, 48), rng.uniform(40, 65)))
        mesh(f'{tag}Hill{i}', 'hillmesh',
             (side * rng.uniform(49, 65), -10, z + rng.uniform(-5, 5)),
             (rng.uniform(23, 38), rng.uniform(16, 29), rng.uniform(28, 46)))
    for i, z in enumerate(range(-30, -1080, -18)):
        tree = 'tree' if i % 3 else 'pine'
        x = side * rng.uniform(29, 42)
        size = rng.uniform(3.0, 5.2)
        lines += [f'[node name="{tag}Tree{i}" parent="." instance=ExtResource("{tree}")]',
                  f'position = Vector3({x:.3f}, -9.5, {z})',
                  f'rotation = Vector3(0, {rng.uniform(0, 6.28):.3f}, 0)',
                  f'scale = Vector3({size:.3f}, {size:.3f}, {size:.3f})']
    for i, z in enumerate(range(-175, -1050, -56)):
        x = side * 26
        h = rng.uniform(9, 15)
        mesh(f'{tag}Pillar{i}', 'column', (x, -9.5 + h / 2, z), (2.5, h, 2.5))
        mesh(f'{tag}Base{i}', 'capital', (x, -8.7, z), (4.1, 1.6, 4.1))
        mesh(f'{tag}Cap{i}', 'capital', (x, -9.5 + h, z), (3.8, 0.9, 3.8))

Path(sys.argv[1]).write_text('\n\n'.join(lines) + '\n', encoding='utf-8')
