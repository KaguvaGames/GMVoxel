"""Writes the demo's .yy files and GMVoxel.yyp by hand (never gm-cli resourcetool): python tools/gen_demo_yy.py"""
import os, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
G = os.path.join(ROOT, 'source', 'GMVoxel_gml')
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

# event file -> (number, type)
EV = {"Create_0": (0, 0), "Step_0": (0, 3), "Draw_0": (0, 8), "Draw_64": (64, 8), "Draw_73": (73, 8), "Draw_75": (75, 8), "CleanUp_0": (0, 12)}
d = os.path.join(G, 'objects', 'obj_vx_app')
write(os.path.join(d, 'obj_vx_app.yy'), object_yy('obj_vx_app', [EV[f[:-4]] for f in sorted(os.listdir(d)) if f.endswith('.gml')], None))
SCRIPTS = ["scr_vx_demo", "scr_vx_show", "scr_vx_harbour", "scr_vx_story", "scr_vx_vox_tests", "scr_vx_tests", "scr_vx_bench"]
for s in SCRIPTS:
    write(os.path.join(G, 'scripts', s, s + '.yy'), script_yy(s))
write(os.path.join(G, 'shaders', 'shd_voxel', 'shd_voxel.yy'), shader_yy('shd_voxel', 'GMVoxel'))
SHOW = ['shd_vx_show', 'shd_vx_depth', 'shd_vx_sky', 'shd_vx_glow', 'shd_vx_harbour', 'shd_vx_sea', 'shd_vx_beam'] # the showcase
for s in SHOW:
    write(os.path.join(G, 'shaders', s, s + '.yy'), shader_yy(s, 'GMVoxel'))
write(os.path.join(G, 'rooms', 'rm_vx_demo', 'rm_vx_demo.yy'), room_yy('rm_vx_demo', ['obj_vx_app']))

write(os.path.join(G, 'scripts', 'GMVoxel_Vox', 'GMVoxel_Vox.yy'), script_yy('GMVoxel_Vox').replace('"parent":{"name":"Scripts","path":"folders/Demo/Scripts.yy",}', '"parent":{"name":"GMVoxel","path":"folders/GMVoxel.yy",}'))
write(os.path.join(G, 'shaders', 'shd_voxel_vox', 'shd_voxel_vox.yy'), shader_yy('shd_voxel_vox', 'GMVoxel'))
FILES = sorted(f for f in os.listdir(os.path.join(G, 'datafiles')) if f.endswith('.vox')) # made by tools/make_vox.py

res = [("ExtensionCore", "extensions/ExtensionCore/ExtensionCore.yy"), ("GMVoxel", "extensions/GMVoxel/GMVoxel.yy")]
res += [(s, f"scripts/{s}/{s}.yy") for s in ["ExtensionCore_api", "ExtensionCore_exports", "GMVoxel_API", "GMVoxel_Tools", "GMVoxel_Vox"] + SCRIPTS]
res += [(s, f"shaders/{s}/{s}.yy") for s in SHOW]
res += [("shd_voxel", "shaders/shd_voxel/shd_voxel.yy"), ("shd_voxel_vox", "shaders/shd_voxel_vox/shd_voxel_vox.yy"), ("spr_vx_tiles", "sprites/spr_vx_tiles/spr_vx_tiles.yy")]
res += [("obj_vx_app", "objects/obj_vx_app/obj_vx_app.yy"), ("rm_vx_demo", "rooms/rm_vx_demo/rm_vx_demo.yy")]
write(os.path.join(G, 'GMVoxel.yyp'), project_yy('GMVoxel', res, ['rm_vx_demo'], FILES))
print('ok', len(res), 'resources')
