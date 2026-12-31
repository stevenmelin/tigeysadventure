#!/usr/bin/env python3
"""Static audit for Tigey's Adventure. Standard library only - no installs needed."""
import ast
import os
import re
import struct
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
problems = []

def read(rel):
    with open(os.path.join(ROOT, rel), encoding="utf-8") as f:
        return f.read()

def fail(msg):
    problems.append(msg)

def png_size(rel):
    with open(os.path.join(ROOT, rel), "rb") as f:
        head = f.read(24)
    if head[:8] != b"\x89PNG\r\n\x1a\n":
        fail(f"{rel} is not a PNG")
        return (0, 0)
    return struct.unpack(">II", head[16:24])

def gd_files():
    out = []
    for d, _, files in os.walk(os.path.join(ROOT, "scripts")):
        out += [os.path.relpath(os.path.join(d, f), ROOT) for f in files if f.endswith(".gd")]
    return sorted(out)

def gd_const(src, name):
    m = re.search(rf"^const {name}\s*:?=\s*(.+)$", src, re.M)
    return m.group(1).split("#")[0].strip() if m else None

def art_lists():
    tree = ast.parse(read("tools/make_art.py"))
    vals = {}
    for node in tree.body:
        if isinstance(node, ast.Assign) and isinstance(node.targets[0], ast.Name):
            try:
                vals[node.targets[0].id] = ast.literal_eval(node.value)
            except Exception:
                pass
    return vals

proj = read("project.godot")
m = re.search(r'run/main_scene="res://([^"]+)"', proj)
if not m or not os.path.exists(os.path.join(ROOT, m.group(1))):
    fail("project.godot main_scene is missing or points to a file that does not exist")
for rel in gd_files() + ["project.godot", "scenes/main.tscn"]:
    for ref in re.findall(r'res://([A-Za-z0-9_./-]+)', read(rel)):
        if not os.path.exists(os.path.join(ROOT, ref)):
            fail(f"{rel}: references res://{ref} which does not exist")

art = art_lists()
player = read("scripts/player.gd")
bunny = read("scripts/bunny.gd")
fx = read("scripts/fx.gd")
bear_gd = read("scripts/bear.gd")
rock_gd = read("scripts/rock.gd")
main = read("scripts/main.gd")
font = read("scripts/pixel_font.gd")
sheets = [
    ("assets/tigey.png", 28, "TIGEY_FRAMES", gd_const(player, "FRAME_COUNT"), "player.gd FRAME_COUNT"),
    ("assets/tangle.png", 28, "TIGEY_FRAMES", gd_const(player, "FRAME_COUNT"), "player.gd FRAME_COUNT (Tangle)"),
    ("assets/dozey.png", 28, "TIGEY_FRAMES", gd_const(player, "FRAME_COUNT"), "player.gd FRAME_COUNT (Dozey)"),
    ("assets/ellie.png", 28, "ELLIE_FRAMES", gd_const(player, "FRAME_COUNT"), "player.gd FRAME_COUNT (Ellie)"),
    ("assets/pan.png", 28, "ELLIE_FRAMES", gd_const(player, "FRAME_COUNT"), "player.gd FRAME_COUNT (Pan)"),
    ("assets/bunny.png", 24, "BUNNY_FRAMES", gd_const(bunny, "FRAME_COUNT"), "bunny.gd FRAME_COUNT"),
    ("assets/fx.png", 16, "FX_FRAMES", gd_const(fx, "FX_FRAME_COUNT"), "fx.gd FX_FRAME_COUNT"),
    ("assets/tiles.png", 16, "TILE_ORDER", gd_const(main, "TILE_COUNT"), "main.gd TILE_COUNT"),
    ("assets/bear.png", 48, "BEAR_FRAMES", gd_const(bear_gd, "FRAME_COUNT"), "bear.gd FRAME_COUNT"),
    ("assets/rock.png", 16, "ROCK_FRAMES", gd_const(rock_gd, "ROCK_FRAME_COUNT"), "rock.gd ROCK_FRAME_COUNT"),
    ("assets/boulder.png", 32, "BOULDER_FRAMES", gd_const(rock_gd, "BOULDER_FRAME_COUNT"), "rock.gd BOULDER_FRAME_COUNT"),
]
if art.get("TIGEY_FRAMES") != [f.replace("spit", "punch") for f in art.get("ELLIE_FRAMES", [])]:
    fail("TIGEY_FRAMES and ELLIE_FRAMES must have the same layout")
for png, fw, listname, gd_val, gd_name in sheets:
    frames = art.get(listname)
    if frames is None:
        fail(f"tools/make_art.py: {listname} not found")
        continue
    if gd_val is None or int(gd_val) != len(frames):
        fail(f"{gd_name} = {gd_val} but tools/make_art.py {listname} has {len(frames)} frames")
    w, _ = png_size(png)
    if w != fw * len(frames):
        fail(f"{png} is {w}px wide, expected {fw * len(frames)} - rerun tools/make_art.py")

def _png_pixels(rel):
    import zlib
    data = open(os.path.join(ROOT, rel), "rb").read()
    pos, idat, w, h, ctype = 8, b"", 0, 0, 0
    while pos < len(data):
        ln, typ = struct.unpack(">I4s", data[pos:pos + 8])
        chunk = data[pos + 8:pos + 8 + ln]
        if typ == b"IHDR": w, h, depth, ctype = struct.unpack(">IIBB", chunk[:10])
        elif typ == b"IDAT": idat += chunk
        pos += 12 + ln
    if ctype != 6: return None, w, h
    raw, bpp, stride = zlib.decompress(idat), 4, w * 4
    rows, prev, i = [], bytearray(stride), 0
    for _ in range(h):
        f, line = raw[i], bytearray(raw[i + 1:i + 1 + stride]); i += 1 + stride
        for x in range(stride):
            a = line[x - bpp] if x >= bpp else 0
            b = prev[x]; c = prev[x - bpp] if x >= bpp else 0
            if f == 1: line[x] = (line[x] + a) & 255
            elif f == 2: line[x] = (line[x] + b) & 255
            elif f == 3: line[x] = (line[x] + (a + b) // 2) & 255
            elif f == 4:
                pp = a + b - c; pa, pb, pc = abs(pp - a), abs(pp - b), abs(pp - c)
                line[x] = (line[x] + (a if pa <= pb and pa <= pc else b if pb <= pc else c)) & 255
        rows.append(line); prev = line
    return rows, w, h

for png, fw, listname, _, _ in sheets:
    if not any(png.endswith(n) for n in ("tigey.png", "tangle.png", "dozey.png", "ellie.png", "pan.png", "bunny.png", "bear.png", "jessica.png")):
        continue
    rows, w, h = _png_pixels(png)
    if rows is None:
        fail(f"{png}: expected an RGBA PNG")
        continue
    for f in range(w // fw):
        alpha = lambda x, y: rows[y][(f * fw + x) * 4 + 3]
        edges = {"top": any(alpha(x, 0) for x in range(fw)),
                 "left": any(alpha(0, y) for y in range(h - 1)),
                 "right": any(alpha(fw - 1, y) for y in range(h - 1))}
        for side, hit in edges.items():
            if hit:
                fail(f"{png} frame {f} ({art[listname][f]}) touches the {side} edge - art is being clipped")

for rel, src, listname in (("scripts/player.gd", player, "TIGEY_FRAMES"), ("scripts/bunny.gd", bunny, "BUNNY_FRAMES"),
                           ("scripts/bear.gd", bear_gd, "BEAR_FRAMES")):
    count = len(art.get(listname, []))
    pattern = r"^const (J_\w+)\s*:?=\s*(.+)$" if listname == "JESSICA_FRAMES" else r"^const (F_\w+)\s*:?=\s*(.+)$"
    for name, val in re.findall(pattern, src, re.M):
        for n in re.findall(r"\d+", val):
            if int(n) >= count:
                fail(f"{rel}: {name} uses frame {n} but the sheet only has {count} frames")
if png_size("assets/speaker.png")[0] != 16 * len(art.get("SPEAKER_FRAMES", [])):
    fail("assets/speaker.png width does not match SPEAKER_FRAMES - rerun tools/make_art.py")
if not os.path.exists(os.path.join(ROOT, "web", "ios_audio.js")):
    fail("web/ios_audio.js is missing")
elif 'src=\\"ios_audio.js\\"' not in read("export_presets.cfg"):
    fail("export_presets.cfg head_include does not load ios_audio.js")
elif "tools/stamp_web_build.sh" not in read(".github/workflows/build-web.yml"):
    fail("CI workflow does not run tools/stamp_web_build.sh")
elif "cp web/*.js build/web/" not in read(".github/workflows/build-web.yml"):
    fail("CI workflow does not copy web/*.js next to index.html")
if "version_check.js" not in read("tools/stamp_web_build.sh") or not os.path.exists(os.path.join(ROOT, "web", "version_check.js")):
    fail("one-link auto-update not wired")
overlay_src = read("scripts/overlay.gd")
if "SHORT_RANGE" not in player or "LONG_RANGE" not in player:
    fail("player.gd must define SHORT_RANGE and LONG_RANGE rosters")
if 'mode == "select"' not in overlay_src or 'mode == "title"' not in overlay_src or 'mode == "map"' not in overlay_src:
    fail("overlay.gd is missing title, select, or map mode")
shop_ids = re.findall(r'\{"id": "(\w+)"', overlay_src)
if shop_ids != art.get("SHOP_ICONS"):
    fail(f"overlay.gd ITEMS order {shop_ids} must match make_art.py SHOP_ICONS {art.get('SHOP_ICONS')}")
main_ids = re.findall(r'"(\w+)"', gd_const(main, "UPGRADE_IDS") or "")
if sorted(shop_ids) != sorted(main_ids):
    fail(f"overlay.gd shop items {shop_ids} do not match main.gd UPGRADE_IDS {main_ids}")
for uid in main_ids:
    if f'has_upgrade("{uid}")' not in "".join(read(r) for r in gd_files()):
        fail(f"upgrade '{uid}' can be bought but nothing in the game checks has_upgrade(\"{uid}\")")
pick = read("scripts/pickups.gd")
if int(gd_const(pick, "ZAP_FRAME_COUNT") or 0) != len(art.get("ZAP_FRAMES", [])):
    fail("pickups.gd ZAP_FRAME_COUNT does not match make_art.py ZAP_FRAMES")
if "wipe_run()" not in main.split("func on_player_died")[1].split("\nfunc ")[0]:
    fail("on_player_died must call wipe_run()")
if '"RESTART LEVEL"' not in overlay_src or "restart_level()" not in overlay_src:
    fail("pause menu is missing RESTART LEVEL wired to main.restart_level()")
js = read("web/ios_audio.js")
if "tigeyOnVisibility" not in js or "tigeyOnVisibility" not in main:
    fail("pause-on-exit not wired")
gd_buttons = re.findall(r'"(\w+)"', gd_const(main, "BUTTON_ACTIONS") or "")
buttons = re.findall(r'"(\w+)"', gd_const(main, "BUTTON_ART") or "")
expected = {"left": "move_left", "right": "move_right", "up": "move_up", "down": "move_down", "a": "jump", "b": "attack", "x": "swap", "y": "stack", "start": "pause", "select": "swap"}
if len(buttons) != 10 or [expected.get(b, b) for b in buttons] != gd_buttons:
    fail(f"main.gd BUTTON_ACTIONS {gd_buttons} does not match BUTTON_ART {buttons}")
for _a in set(gd_buttons):
    if f'"{_a}": [KEY_' not in main or f'"{_a}": [JOY_' not in main:
        fail(f"action {_a} has no keyboard key or no controller button")
if 'src=\\"fullscreen.js\\"' not in read("export_presets.cfg") or "tigeyInsets" not in read("web/fullscreen.js") or "tigeyInsets" not in main:
    fail("sideways full screen is not wired (web/fullscreen.js)")
# memory on phones: iOS restarts the page when it grows too big
if "fix_web_audio.py build/web/index.js" not in read(".github/workflows/build-web.yml"):
    fail("CI does not apply tools/fix_web_audio.py (songs are copied on every unpause)")
for _f in ("main.gd", "overlay.gd", "shots.gd"):
    if len(re.findall(r"stream_paused = ", read("scripts/" + _f))) > (1 if _f == "main.gd" else 0):
        fail(f"{_f} sets stream_paused directly: use main.pause_music()")
if 'src=\\"crash_note.js\\"' not in read("export_presets.cfg") or "tigeyCrash" not in read("web/crash_note.js") or "tigeyAlive" not in main:
    fail("web/crash_note.js is not wired")
for _f in ("main.gd", "overlay.gd"):
    if "DEVICE_ID_EMULATION" not in read("scripts/"+_f):
        fail(f"{_f}: a tap on a touch screen would count twice (skip the emulated mouse click)")
if "cfg.save(slot_path(slot))" not in main or "use_slot(" not in read("scripts/overlay.gd") or '"CHANGE FILE":' not in read("scripts/overlay.gd"):
    fail("save files are not wired")
if '"resume", resume' not in main or "resume_run()" not in read("scripts/overlay.gd"):
    fail("checkpoints are not saved for CONTINUE")
if 'aspect="expand"' not in read("project.godot"):
    fail("project.godot must use stretch aspect expand, or black bars come back")

lv = re.search(r"const LEVEL := \[(.*?)\]", main, re.S)
rows = re.findall(r'"([^"]*)"', lv.group(1)) if lv else []
if len(rows) != 9:
    fail(f"LEVEL should have 9 rows, has {len(rows)}")
joined = "".join(rows)
for ch in sorted(set(joined) - set(".#=PbrBHcoTJft^FVS")):
    fail(f"LEVEL uses unknown character '{ch}'")
for ch, what in (("P", "hero start"), ("T", "Big Teddy boss"), ("J", "Jessica's cage")):
    if joined.count(ch) != 1:
        fail(f"LEVEL needs exactly one {ch} ({what}), has {joined.count(ch)}")
if "b" not in joined:
    fail("LEVEL has no bunny")
arena = re.search(r"const ARENA_COL := (\d+)", main)
if not arena:
    fail("main.gd ARENA_COL missing")
elif rows:
    col = int(arena.group(1))
    for ch in "TJ":
        pos = [r.find(ch) for r in rows if ch in r]
        if pos and pos[0] < col:
            fail(f"LEVEL: {ch} is at column {pos[0]}, left of ARENA_COL {col}")
    if "c" not in "".join(r[col:] for r in rows):
        fail("boss arena has no buddy crate (c)")
    if "o" not in "".join(r[col:] for r in rows):
        fail("boss arena has no barrels (o)")
if "static var boss_checkpoint" not in main or "boss_checkpoint = true" not in main or "boss_checkpoint = false" not in main:
    fail("boss checkpoint is not wired")

defined = set(re.findall(r'^\s*"(\w+)":\s*\[KEY_', main, re.M))
used = set()
for rel in gd_files():
    src = read(rel)
    used |= set(re.findall(r'(?:is_action_\w+|get_axis|action_press|action_release|_tap)\(\s*"(\w+)"', src))
    used |= set(re.findall(r'Input\.get_axis\("(\w+)",\s*"(\w+)"\)', src) and
                [a for pair in re.findall(r'Input\.get_axis\("(\w+)",\s*"(\w+)"\)', src) for a in pair])
for a in sorted(used - defined):
    fail(f"input action '{a}' is used but never registered in main.gd INPUT_KEYS")
for a in gd_buttons:
    if a not in defined:
        fail(f"touch button action '{a}' is not registered in main.gd INPUT_KEYS")

GODOT_NODE_BUILTINS = {"get_children", "get_child", "get_tree", "add_child", "remove_child", "queue_free",
                       "get_viewport", "position", "global_position", "get", "set", "has_method", "is_inside_tree", "set_process", "set_physics_process"}
main_funcs = set(re.findall(r"^func (\w+)\(", main, re.M))
main_props = set(re.findall(r"^(?:static var|var|const) (\w+)", main, re.M))
for rel in gd_files():
    if rel.endswith("main.gd"): continue
    for name in re.findall(r"\bmain\.(\w+)", read(rel)):
        if name == "gd" or name in GODOT_NODE_BUILTINS: continue
        if name not in main_funcs and name not in main_props:
            fail(f"{rel}: calls main.{name} but main.gd has no such function/variable")

sfx_block = re.search(r"const SFX := \{(.*?)\n\}", main, re.S)
sfx_names = set(re.findall(r'"(\w+)": preload', sfx_block.group(1))) if sfx_block else set()
if not sfx_block: fail("main.gd: const SFX dictionary missing")
for rel in gd_files():
    for name in re.findall(r'play_sfx\("(\w+)"', read(rel)):
        if name not in sfx_names and name != "win":
            fail(f"{rel}: play_sfx(\"{name}\") not in main.gd SFX")
    if re.search(r'play_sfx\((?!")', read(rel).replace("func play_sfx(", "")):
        fail(f"{rel}: play_sfx() called with a non-literal name")
for name in sfx_names:
    if not os.path.exists(os.path.join(ROOT, "audio", "sfx", name + ".ogg")):
        fail(f"main.gd SFX '{name}' has no audio/sfx/{name}.ogg")

presets = re.findall(r'^name="([^"]+)"', read("export_presets.cfg"), re.M)
wf_path = ".github/workflows/build-web.yml"
if os.path.exists(os.path.join(ROOT, wf_path)):
    for name in re.findall(r'--export-release "([^"]+)"', read(wf_path)):
        if name not in presets:
            fail(f"{wf_path} exports preset '{name}' not in export_presets.cfg")
else:
    fail(f"{wf_path} is missing")
if "variant/thread_support=false" not in read("export_presets.cfg"):
    fail("Web export must keep variant/thread_support=false")

# 'var x := main.foo()' cannot infer a type (main is an untyped Node) -> Parse Error in Godot 4.3
import re as _re
for _rel in gd_files():
    for _n, _line in enumerate(read(_rel).splitlines(), 1):
        if _re.search(r"var \w+ := main\.\w+\(", _line):
            fail(f"{_rel}:{_n}: use an explicit type ('var x: bool = main...') - ':=' can't infer from main.*()")
# Knitted level: every texture named in the generated tables must exist, textures must be cached
# (draw calls do not keep them alive -> white scenery), and private photos must stay out of the public repo.
import os as _os
_wd = read("scripts/woolly_data.gd")
_root = _os.path.join(_os.path.dirname(_os.path.abspath(__file__)), "..")
for _n in set(_re.findall(r'\["(world_\d+)"', _wd)) | set(_re.findall(r'^\t"(\w+)": \{', _wd, _re.M)) | {"bone", "poms", "felt", "block", "crate", "rock", "boulder", "stone", "barrel", "cage", "sign", "spikes", "fire", "fire_top", "vines", "leaves", "yarnball", "leafshot", "heart", "pillow", "cloudplat", "cloud0", "cloud1", "cloud2", "arch", "flag", "patch0", "patch1", "patch2", "sbutton", "bee", "pins", "water", "zap", "bubble", "flower0", "flower1", "flower2", "ui_logo", *["bd_"+k for k in "batty ghosty hatty snapper fizz shaggy robo shades spidey bolt bloom clock spike ring hill block arrow swings slide treehouse falls swingframe seat".split()], "ui_buddies", "ui_letters", "ui_map1", "ui_map2", "ui_pause", "ui_sound", "ui_mute", "ui_shield", "ui_left", "ui_right", "ui_up", "ui_down", "ui_a", "ui_b", "ui_x", "ui_y", "ui_start", "ui_select", "log", "bridge", "spot", "inch"} | {f"fl_{t}_{p}" for t in ("jungle", "rain", "snow", "pond", "ember", "cloud") for p in ("fill", "top", "cap", "side", "sider", "bottom", "ledge")} | {f"tree_{t}" for t in ("jungle", "rain", "snow", "pond", "ember", "cloud")} | {l + t for l in ("sky", "far", "mid") for t in ("", "_rain", "_snow", "_pond", "_ember", "_cloud")}:
    if not _os.path.exists(_os.path.join(_root, "assets/woolly", _n + ".png")):
        fail(f"assets/woolly/{_n}.png is missing")
for _w in ("tigey", "tangle", "dozey", "dino", "ellie", "pan", "froggy", "pinky", "bunny", "jessica", "teddy", "quackers", "map_tigey", "map_tangle", "map_dozey", "map_dino"):
    if f'\t"{_w}": {{' not in _wd:
        fail(f"woolly_data.gd has no animation table for {_w}")
for _w in ("tigey", "tangle", "dozey", "dino", "ellie", "pan", "froggy"):
    _row = _re.search(r'^\t"%s": \{.*?^\t\}' % _w, _wd, _re.M | _re.S)
    for _k in ("duck", "crawl", "low", "hold", "holdrun", "holdjump", "ride"):
        if not _row or f'"{_k}"' not in _row.group(0):
            fail(f"{_w} has no '{_k}' animation")
if "borrow" in _wd or "DRAFT" in _wd:
    fail("woolly_data.gd was packed with --draft placeholder frames")
if "_cache[n] = t" not in read("scripts/woolly.gd"):
    fail("woolly.gd: tex() must cache textures")
if "reference/" not in open(_os.path.join(_root, ".gitignore")).read():
    fail(".gitignore must keep reference/ (family photos) out of the public repo")
if problems:
    print(f"AUDIT FAILED - {len(problems)} problem(s):")
    for p in problems: print("  -", p)
    sys.exit(1)
print("AUDIT PASSED")
