"""Genere les sprites 16 bits du jeu EVAL'ARCADE avec Blender 5.3 en headless.

Usage :
  & 'P:\Downloads\blender-5.3.0-windows-x64\blender-5.3.0-windows-x64\blender.exe' `
    -b -P 'tools\blender\generate_sprites.py' -- --out 'assets\sprites'

Principe : petits personnages low-poly (cubes), rendu orthographique Workbench
en 32x48 (professeurs) et 16x24 (eleves), fond transparent, couleurs flat.
Le resultat est affine par le filtre NEAREST de Godot pour un rendu 16 bits.
Tous les assets sont originaux et generes par ce script.
"""

import argparse
import math
import os
import sys

import bpy

PALETTES = [
    # (peau, chemise, pantalon, cheveux)
    ((0.98, 0.82, 0.66, 1), (0.18, 0.83, 0.75, 1), (0.16, 0.20, 0.38, 1), (0.20, 0.13, 0.10, 1)),
    ((0.86, 0.65, 0.47, 1), (1.00, 0.62, 0.20, 1), (0.22, 0.16, 0.32, 1), (0.10, 0.08, 0.09, 1)),
    ((0.72, 0.50, 0.34, 1), (0.55, 0.75, 0.95, 1), (0.14, 0.18, 0.34, 1), (0.12, 0.08, 0.08, 1)),
    ((0.55, 0.36, 0.24, 1), (0.95, 0.35, 0.55, 1), (0.20, 0.15, 0.30, 1), (0.08, 0.06, 0.07, 1)),
    ((0.95, 0.76, 0.58, 1), (0.60, 0.85, 0.35, 1), (0.18, 0.22, 0.40, 1), (0.75, 0.48, 0.18, 1)),
    ((0.80, 0.58, 0.40, 1), (0.75, 0.48, 0.95, 1), (0.15, 0.19, 0.36, 1), (0.14, 0.10, 0.08, 1)),
    ((0.65, 0.44, 0.30, 1), (0.30, 0.72, 0.95, 1), (0.22, 0.17, 0.33, 1), (0.07, 0.06, 0.08, 1)),
    ((0.90, 0.70, 0.52, 1), (1.00, 0.82, 0.25, 1), (0.17, 0.21, 0.38, 1), (0.35, 0.20, 0.10, 1)),
]

DARK = (0.05, 0.05, 0.09, 1)
HAIR_F = (0.16, 0.09, 0.12, 1)
HAIR_M = (0.10, 0.08, 0.09, 1)


def reset_scene():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for block in (bpy.data.meshes, bpy.data.materials, bpy.data.cameras):
        for item in list(block):
            if item.users == 0:
                block.remove(item)


def setup_render(width, height):
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.render.resolution_x = width
    scene.render.resolution_y = height
    scene.render.resolution_percentage = 100
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.image_settings.color_depth = "8"
    scene.render.image_settings.compression = 15
    scene.view_settings.view_transform = "Standard"
    scene.display.shading.light = "FLAT"
    scene.display.shading.color_type = "OBJECT"
    scene.display.shading.show_shadows = False
    for attr in ("show_cavity", "show_object_outline", "show_specular_highlight"):
        if hasattr(scene.display.shading, attr):
            setattr(scene.display.shading, attr, False)
    return scene


def setup_camera(scene, ortho=2.35):
    cam_data = bpy.data.cameras.new("SpriteCamera")
    cam_data.type = "ORTHO"
    cam_data.ortho_scale = ortho
    cam = bpy.data.objects.new("SpriteCamera", cam_data)
    scene.collection.objects.link(cam)
    cam.location = (0.0, -6.0, 1.05)
    cam.rotation_euler = (math.radians(90.0), 0.0, 0.0)
    scene.camera = cam


def cube(name, loc, size, color):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=loc)
    obj = bpy.context.object
    obj.name = name
    obj.scale = size
    obj.color = color
    return obj


def build_character(kind, variant, frame, scale=1.0):
    """kind = 'teacher_m' | 'teacher_f' | 'student'."""
    skin, shirt, pants, hair = PALETTES[variant % len(PALETTES)]
    if kind == "teacher_m":
        shirt, pants, hair = (0.16, 0.32, 0.75, 1), (0.12, 0.16, 0.30, 1), HAIR_M
    elif kind == "teacher_f":
        shirt, pants, hair = (0.92, 0.22, 0.58, 1), (0.20, 0.14, 0.36, 1), HAIR_F

    s = scale
    def P(x, y, z):
        return (x * s, y * s, (z - 1.05) * s + 1.05)
    def S(x, y, z):
        return (x * s, y * s, z * s)

    # Jambes et chaussures
    for side in (-1, 1):
        cube("jambe_%s" % side, P(side * 0.145, 0.0, 0.40), S(0.17, 0.22, 0.60), pants)
        cube("chaussure_%s" % side, P(side * 0.145, -0.045, 0.08), S(0.20, 0.30, 0.14), DARK)

    # Torse
    cube("torse", P(0.0, 0.0, 1.06), S(0.56, 0.30, 0.66), shirt)

    # Bras (leger balancier entre les deux frames)
    swing = 0.22 if frame == 1 else -0.10
    for side in (-1, 1):
        arm = cube("bras_%s" % side, P(side * 0.36, -0.01, 1.08), S(0.15, 0.20, 0.54), shirt)
        arm.rotation_euler.x = swing * side
        cube("main_%s" % side, P(side * 0.37, -0.02, 0.80), S(0.13, 0.16, 0.14), skin)

    # Tete, cheveux, yeux
    cube("tete", P(0.0, 0.0, 1.66), S(0.42, 0.34, 0.42), skin)
    if kind == "teacher_f" or variant in (0, 2, 4, 6):
        cube("cheveux", P(0.0, 0.01, 1.88), S(0.46, 0.37, 0.16), hair)
        cube("chignon", P(0.0, 0.20, 1.72), S(0.20, 0.18, 0.28), hair)
        cube("meche_g", P(-0.21, -0.02, 1.70), S(0.09, 0.34, 0.42), hair)
        cube("meche_d", P(0.21, -0.02, 1.70), S(0.09, 0.34, 0.42), hair)
    else:
        cube("cheveux", P(0.0, 0.01, 1.86), S(0.45, 0.36, 0.13), hair)
    for side in (-1, 1):
        cube("oeil_%s" % side, P(side * 0.10, -0.175, 1.68), S(0.055, 0.025, 0.055), DARK)

    # Accessoire professeur : un livre a la main
    if kind.startswith("teacher"):
        cube("livre", P(0.40, -0.13, 1.00), S(0.20, 0.07, 0.26), (0.98, 0.86, 0.30, 1))
        cube("cravate" if kind == "teacher_m" else "collier", P(0.0, -0.16, 1.13),
             S(0.07, 0.03, 0.30) if kind == "teacher_m" else S(0.22, 0.03, 0.05),
             (0.95, 0.30, 0.35, 1) if kind == "teacher_m" else (0.98, 0.85, 0.35, 1))


def render_to(path):
    bpy.context.scene.render.filepath = path
    bpy.ops.render.render(write_still=True)
    print("SPRITE ->", path)


def main():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", default="assets/sprites")
    parser.add_argument("--ortho", type=float, default=2.35)
    args = parser.parse_args(argv)

    out = os.path.abspath(args.out)
    os.makedirs(out, exist_ok=True)

    reset_scene()
    setup_camera_setup = setup_render(32, 48)
    setup_camera(setup_camera_setup, args.ortho)

    for gender in ("teacher_m", "teacher_f"):
        for frame in (0, 1):
            reset_scene()
            setup_camera(setup_render(32, 48), args.ortho)
            build_character(gender, 0, frame, 1.0)
            render_to(os.path.join(out, "%s_%d.png" % (gender, frame)))

    for variant in range(8):
        reset_scene()
        setup_camera(setup_render(16, 24), args.ortho)
        build_character("student", variant, 0, 0.92)
        render_to(os.path.join(out, "student_%d.png" % variant))

    print("TERMINE : %d sprites dans %s" % (2 * 2 + 8, out))


if __name__ == "__main__":
    main()
