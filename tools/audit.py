#!/usr/bin/env python3
"""Static audit for Tigey's Adventure. Standard library only - no installs needed.

Run:  python3 tools/audit.py
Exits 1 and lists every problem found. Each check guards a class of bug:
compiling is not the same as being wired up.
"""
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


# 1. main scene + every res:// reference exists --------------------------------
proj = read("project.godot")
m = re.search(r'run/main_scene="res://([^"]+)"', proj)
if not m or not os.path.exists(os.path.join(ROOT, m.group(1))):
    fail("project.godot main_scene is missing or points to a file that does not exist")
for rel in gd_files() + ["project.godot", "scenes/main.tscn"]:
    for ref in re.findall(r'res://([A-Za-z0-9_./-]+)', read(rel)):
        if not os.path.exists(os.path.join(ROOT, ref)):
            fail(f"{rel}: references res://{ref} which does not exist")

# 2. sprite sheets: frame constants in GDScript match the art generator and the PNG size --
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
    ("assets/bunny.png", 24, "BUNNY_FRAMES", gd_const(bunny, "FRAME_COUNT"), "bunny.gd FRAME_COUNT"),
    ("assets/fx.png", 16, "FX_FRAMES", gd_const(fx, "FX_FRAME_COUNT"), "fx.gd FX_FRAME_COUNT"),
    ("assets/tiles.png", 16, "TILE_ORDER", gd_const(main, "TILE_COUNT"), "main.gd TILE_COUNT"),
    ("assets/ellie.png", 28, "ELLIE_FRAMES", gd_const(player, "FRAME_COUNT"), "player.gd FRAME_COUNT (shared by Ellie)"),
    ("assets/bear.png", 48, "BEAR_FRAMES", gd_const(bear_gd, "FRAME_COUNT"), "bear.gd FRAME_COUNT"),
    ("assets/jessica.png", 24, "JESSICA_FRAMES", gd_const(main, "JESSICA_FRAME_COUNT"), "main.gd JESSICA_FRAME_COUNT"),
    ("assets/rock.png", 16, "ROCK_FRAMES", gd_const(rock_gd, "ROCK_FRAME_COUNT"), "rock.gd ROCK_FRAME_COUNT"),
    ("assets/boulder.png", 32, "BOULDER_FRAMES", gd_const(rock_gd, "BOULDER_FRAME_COUNT"), "rock.gd BOULDER_FRAME_COUNT"),
]
if art.get("TIGEY_FRAMES") != [f.replace("spit", "punch") for f in art.get("ELLIE_FRAMES", [])]:
    fail("TIGEY_FRAMES and ELLIE_FRAMES must have the same layout (player.gd uses one set of frame indices)")
for png, fw, listname, gd_val, gd_name in sheets:
    frames = art.get(listname)
    if frames is None:
        fail(f"tools/make_art.py: {listname} not found")
        continue
    if gd_val is None or int(gd_val) != len(frames):
        fail(f"{gd_name} = {gd_val} but tools/make_art.py {listname} has {len(frames)} frames")
    w, _ = png_size(png)
    if w != fw * len(frames):
        fail(f"{png} is {w}px wide, expected {fw * len(frames)} ({len(frames)} x {fw}px) - rerun tools/make_art.py")
# no sprite frame may touch its own edge (clipped ears/fists), except the bottom row where feet stand
def _png_pixels(rel):
    import zlib
    data = open(os.path.join(ROOT, rel), "rb").read()
    pos, idat, w, h, ctype = 8, b"", 0, 0, 0
    while pos < len(data):
        ln, typ = struct.unpack(">I4s", data[pos:pos + 8])
        chunk = data[pos + 8:pos + 8 + ln]
        if typ == b"IHDR":
            w, h, depth, ctype = struct.unpack(">IIBB", chunk[:10])
        elif typ == b"IDAT":
            idat += chunk
        pos += 12 + ln
    if ctype != 6:
        return None, w, h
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
    if not any(png.endswith(n) for n in ("tigey.png", "ellie.png", "bunny.png", "bear.png", "jessica.png")):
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

# every frame index used in a script must be inside its sheet
for rel, src, listname in (("scripts/player.gd", player, "TIGEY_FRAMES"), ("scripts/bunny.gd", bunny, "BUNNY_FRAMES"),
                           ("scripts/bear.gd", bear_gd, "BEAR_FRAMES"), ("scripts/main.gd", main, "JESSICA_FRAMES")):
    count = len(art.get(listname, []))
    pattern = r"^const (J_\w+)\s*:?=\s*(.+)$" if listname == "JESSICA_FRAMES" else r"^const (F_\w+)\s*:?=\s*(.+)$"
    for name, val in re.findall(pattern, src, re.M):
        for n in re.findall(r"\d+", val):
            if int(n) >= count:
                fail(f"{rel}: {name} uses frame {n} but the sheet only has {count} frames")
if len(art.get("SPEAKER_FRAMES", [])) != int(gd_const(main, "SPEAKER_FRAME_COUNT") or 0):
    fail("main.gd SPEAKER_FRAME_COUNT does not match make_art.py SPEAKER_FRAMES")
if png_size("assets/speaker.png")[0] != 16 * len(art.get("SPEAKER_FRAMES", [])):
    fail("assets/speaker.png width does not match SPEAKER_FRAMES - rerun tools/make_art.py")
if not os.path.exists(os.path.join(ROOT, "web", "ios_audio.js")):
    fail("web/ios_audio.js is missing (iPhone audio unlock)")
elif 'src=\\"ios_audio.js\\"' not in read("export_presets.cfg"):
    fail("export_presets.cfg head_include does not load ios_audio.js")
elif "tools/stamp_web_build.sh" not in read(".github/workflows/build-web.yml"):
    fail("CI workflow does not run tools/stamp_web_build.sh (phones would keep showing a cached old build)")
elif "cp web/*.js build/web/" not in read(".github/workflows/build-web.yml"):
    fail("CI workflow does not copy web/*.js next to index.html")
if "version_check.js" not in read("tools/stamp_web_build.sh") or not os.path.exists(os.path.join(ROOT, "web", "version_check.js")):
    fail("one-link auto-update not wired: web/version_check.js + stamp_web_build.sh must load it and write version.txt")
overlay_src = read("scripts/overlay.gd")
shop_ids = re.findall(r'\{"id": "(\w+)"', overlay_src)
if shop_ids != art.get("SHOP_ICONS"):
    fail(f"overlay.gd ITEMS order {shop_ids} must match make_art.py SHOP_ICONS {art.get('SHOP_ICONS')} (icon frames)")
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
    fail("on_player_died must call wipe_run() - bones and upgrades reset on death")
if '"RESTART LEVEL"' not in overlay_src or "restart_level()" not in overlay_src:
    fail("pause menu is missing RESTART LEVEL wired to main.restart_level()")
js = read("web/ios_audio.js")
if "tigeyOnVisibility" not in js or "tigeyOnVisibility" not in main:
    fail("pause-on-exit not wired: ios_audio.js must call window.tigeyOnVisibility and main.gd must register it")
if art.get("FONT_ORDER") != (gd_const(font, "ORDER") or "").strip('"'):
    fail("pixel_font.gd ORDER does not match tools/make_art.py FONT_ORDER")
buttons = art.get("BUTTON_ORDER", [])
gd_buttons = re.findall(r'"(\w+)"', gd_const(main, "BUTTON_ACTIONS") or "")
expected = {"left": "move_left", "right": "move_right", "jump": "jump", "attack": "attack", "swap": "swap"}
if [expected.get(b, b) for b in buttons] != gd_buttons:
    fail(f"main.gd BUTTON_ACTIONS {gd_buttons} does not match make_art.py BUTTON_ORDER {buttons}")

# 3. level text ------------------------------------------------------------------
lv = re.search(r"const LEVEL := \[(.*?)\]", main, re.S)
rows = re.findall(r'"([^"]*)"', lv.group(1)) if lv else []
if len(rows) != 9:
    fail(f"LEVEL should have 9 rows (144px tall screen), has {len(rows)}")
joined = "".join(rows)
for ch in sorted(set(joined) - set(".#=PbrBcoTJft")):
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
            fail(f"LEVEL: {ch} is at column {pos[0]}, left of the boss arena (ARENA_COL {col})")
    if "c" not in "".join(r[col:] for r in rows):
        fail("boss arena has no buddy crate (c) - a lost buddy could never come back for the boss")
    if "o" not in "".join(r[col:] for r in rows):
        fail("boss arena has no barrels (o) to throw at Big Teddy")
if "static var boss_checkpoint" not in main or "boss_checkpoint = true" not in main or "boss_checkpoint = false" not in main:
    fail("boss checkpoint is not wired: needs static var boss_checkpoint, set on arena lock, cleared when Jessica is freed")

# 4. input actions used anywhere are registered --------------------------------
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

# 5. every main.<method>() call from actor scripts exists in main.gd ----------------
GODOT_NODE_BUILTINS = {"get_children", "get_child", "get_tree", "add_child", "remove_child", "queue_free",
                       "get_viewport", "position", "global_position", "get", "set", "has_method", "is_inside_tree"}
main_funcs = set(re.findall(r"^func (\w+)\(", main, re.M))
main_props = set(re.findall(r"^(?:static var|var|const) (\w+)", main, re.M))
for rel in gd_files():
    if rel.endswith("main.gd"):
        continue
    for name in re.findall(r"\bmain\.(\w+)", read(rel)):
        if name == "gd" or name in GODOT_NODE_BUILTINS:
            continue   # "main.gd" in a comment, or a built-in Godot Node method/property
        if name not in main_funcs and name not in main_props:
            fail(f"{rel}: calls main.{name} but main.gd has no such function/variable")

# 5b. every play_sfx("name") has a sound loaded in main.gd SFX, and every SFX file exists
sfx_block = re.search(r"const SFX := \{(.*?)\n\}", main, re.S)
sfx_names = set(re.findall(r'"(\w+)": preload', sfx_block.group(1))) if sfx_block else set()
if not sfx_block:
    fail("main.gd: const SFX dictionary missing")
for rel in gd_files():
    for name in re.findall(r'play_sfx\("(\w+)"', read(rel)):
        if name not in sfx_names and name != "win":
            fail(f"{rel}: play_sfx(\"{name}\") but main.gd SFX has no '{name}' sound")
    if re.search(r'play_sfx\((?!")', read(rel).replace("func play_sfx(", "")):
        fail(f"{rel}: play_sfx() called with a non-literal name - the audit can't check it")
for name in sfx_names:
    if not os.path.exists(os.path.join(ROOT, "audio", "sfx", name + ".ogg")):
        fail(f"main.gd SFX '{name}' has no audio/sfx/{name}.ogg")

# 5c. every play_voice("name") has a clip in main.gd VOICES and the file exists
vblock = re.search(r"const VOICES := \{(.*?)\n\}", main, re.S)
vnames = dict(re.findall(r'"(\w+)": preload\("res://([^"]+)"\)', vblock.group(1))) if vblock else {}
if not vblock:
    fail("main.gd: const VOICES dictionary missing")
for rel in gd_files():
    for name in re.findall(r'play_voice\("(\w+)"', read(rel)):
        if name not in vnames:
            fail(f"{rel}: play_voice(\"{name}\") but main.gd VOICES has no '{name}'")
for name in vnames:
    if f'play_voice("{name}"' not in "".join(read(r) for r in gd_files()):
        fail(f"voice '{name}' is loaded but never played")

# 6. export preset name matches the CI workflow ---------------------------------
presets = re.findall(r'^name="([^"]+)"', read("export_presets.cfg"), re.M)
wf_path = ".github/workflows/build-web.yml"
if os.path.exists(os.path.join(ROOT, wf_path)):
    for name in re.findall(r'--export-release "([^"]+)"', read(wf_path)):
        if name not in presets:
            fail(f"{wf_path} exports preset '{name}' but export_presets.cfg only has {presets}")
else:
    fail(f"{wf_path} is missing")
if "variant/thread_support=false" not in read("export_presets.cfg"):
    fail("Web export must keep variant/thread_support=false (threaded builds fail on GitHub Pages / iPhone)")

# 7. Windows batch files must use CRLF line endings --------------------------------
for d, _, files in os.walk(ROOT):
    if ".git" in d or ".godot" in d:
        continue
    for f in files:
        if f.lower().endswith(".bat"):
            data = open(os.path.join(d, f), "rb").read()
            if re.search(rb"(?<!\r)\n", data):
                fail(f"{os.path.relpath(os.path.join(d, f), ROOT)} has LF-only line endings (cmd.exe needs CRLF)")

if problems:
    print(f"AUDIT FAILED - {len(problems)} problem(s):")
    for p in problems:
        print("  -", p)
    sys.exit(1)
print("AUDIT PASSED")
