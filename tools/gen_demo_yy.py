"""Writes the demo's .yy files and GMPinchScreens.yyp by hand (never gm-cli resourcetool): python tools/gen_demo_yy.py"""
import os, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
G = os.path.join(ROOT, 'source', 'GMPinchScreens_gml')
sys.path.insert(0, os.path.join(ROOT, 'tools'))
from demo_templates import *

# event file -> (number, type)
EV = {"Create_0": (0, 0), "Step_0": (0, 3), "Draw_0": (0, 8), "Draw_64": (64, 8), "Draw_75": (75, 8), "Other_68": (68, 7), "CleanUp_0": (0, 12)}
d = os.path.join(G, 'objects', 'obj_gps_app')
write(os.path.join(d, 'obj_gps_app.yy'), object_yy('obj_gps_app', [EV[f[:-4]] for f in sorted(os.listdir(d)) if f.endswith('.gml')], None))
SCRIPTS = ["GMPinchScreens_tools", "scr_gps_demo", "scr_gps_tests", "scr_gps_stage", "scr_gps_train", "scr_gps_dragon", "scr_gps_hockey"]
SHADERS = ["shd_gps_table", "shd_gps_stage", "shd_gps_glass", "shd_gps_post", "shd_gps_blur", "shd_gps_spark"]
for s in SCRIPTS:
    write(os.path.join(G, 'scripts', s, s + '.yy'), script_yy(s))
write(os.path.join(G, 'rooms', 'rm_gps_demo', 'rm_gps_demo.yy'), room_yy('rm_gps_demo', ['obj_gps_app']))

for s in SHADERS:
    write(os.path.join(G, 'shaders', s, s + '.yy'), script_yy(s).replace('GMScript', 'GMShader').replace('"$GMShader":"v1"', '"$GMShader":""').replace('  "isCompatibility":false,\n  "isDnD":false,\n', '').replace('"resourceVersion":"2.0",\n}', '"resourceVersion":"2.0",\n  "type":1,\n}'))

res = [("ExtensionCore", "extensions/ExtensionCore/ExtensionCore.yy"), ("GMPinchScreens", "extensions/GMPinchScreens/GMPinchScreens.yy")]
res += [(s, f"scripts/{s}/{s}.yy") for s in ["ExtensionCore_api", "ExtensionCore_exports", "GMPinchScreens_API"] + SCRIPTS]
res += [(s, f"shaders/{s}/{s}.yy") for s in SHADERS]
res += [("obj_gps_app", "objects/obj_gps_app/obj_gps_app.yy"), ("rm_gps_demo", "rooms/rm_gps_demo/rm_gps_demo.yy")]
write(os.path.join(G, 'GMPinchScreens.yyp'), project_yy('GMPinchScreens', res, ['rm_gps_demo']))
print('ok', len(res), 'resources')
