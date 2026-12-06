#!/usr/bin/env python3
"""Assembles inputs for build_delivery.py for Module 4 and runs it. Reads the evidence in /tmp/evidence/m4/final and QA's files in /downloads."""
import collections, csv, glob, json, os, re, shutil, subprocess
DATE = "2026-12-06"
F = "/tmp/evidence/m4/final"
W = "/tmp/evidence/m4/work"
shutil.rmtree(W, ignore_errors=True)
os.makedirs(W)
m = json.load(open(f"{F}/metrics.json"))
LINUX = "Linux software-render (llvmpipe), 960x540, Godot 4.7.2 Mobile, v0.4.0 - NOT a phone"
DEV = "Real device: Samsung Galaxy S23, Android 15 (TestMu cloud lab), Mobile renderer, v0.4.0"
with open(f"{W}/perf_samples.csv", "w", newline="") as fh:
    w = csv.writer(fh)
    keys = list(m["samples"][0].keys())
    w.writerow(keys)
    for s in m["samples"]:
        w.writerow([s[k] for k in keys])
json.dump(m, open(f"{W}/perf_samples.json", "w"))
open(f"{W}/perf_summary.md", "w").write(f"""# Performance summary, Module 4 (v0.4.0)
| Measurement | Value | Where it was taken |
|---|---|---|
| Average FPS | {m['avg_fps']:.1f} | LINUX SOFTWARE-RENDER (llvmpipe). Not a phone, not an emulator |
| Minimum FPS | {m['min_fps']:.0f} | LINUX SOFTWARE-RENDER |
| Peak engine memory | {m['peak_static_mem_mb']:.0f} MB | LINUX SOFTWARE-RENDER (Godot static memory) |
| Peak draw calls | {m['max_draw_calls']:.0f} (GDD budget under 150) | LINUX SOFTWARE-RENDER |
| Session length | {m['seconds']:.0f} s walking over the island | LINUX SOFTWARE-RENDER |
| Real-device FPS | none | No on-device meter in the lab; capture is 10 fps. No figure is claimed |
| Real-device memory | none | Not measured |
Raw per-second samples: perf_samples.json and perf_samples.csv (same data). Software-render FPS only shows change between modules.
""")
cnt = collections.Counter()
for lf in glob.glob(f"{F}/*.log"):
    for ln in open(lf, errors="replace"):
        ln = ln.strip()
        if re.match(r"^(WARNING|ERROR|SCRIPT ERROR)", ln):
            cnt[re.sub(r"\d+\.\d+", "N", ln)] += 1
rows = "\n".join(f"| engine | n/a | {k} | {v} | {'No (Linux test box: no audio device, no vsync, limited disk for movie capture)' if ('audio' in k or 'status < 0' in k or 'V-Sync' in k or 'disk' in k) else 'CHECK'} |" for k, v in cnt.items()) or "| none | | | 0 | |"
open(f"{W}/errors.md", "w").write(f"""# Godot errors and warnings, Module 4
Linux sessions: 5-minute metrics run, three scripted clip runs, headless tests. Nothing is suppressed.
| Script | Function | Message (numbers normalised) | Count | Blocks gameplay |
|---|---|---|---|---|
{rows}
Real device (QA, Galaxy S23, session RMAL-AND-3469274-1796521562232392461FOT): logcat filtered for FATAL and AndroidRuntime: 0 entries. Godot-level errors on the device were not exported by the lab, so none are listed (not the same as proven zero).
""")
tests = open(f"{F}/tests.txt").read() if os.path.exists(f"{F}/tests.txt") else ""
open(f"{W}/testing.md", "w").write(f"""# Testing coverage, Module 4
## Lead developer (Linux, headless and software render)
Tested: terrain and edit layer (tests/test_m4_edits.gd), voxel ray, hotbar, break and place on a live world, floating collapse (tests/test_m4_interact.gd), earlier suites tests/test_m2.gd and tests/test_m3.gd for regressions, scripted clips and a 5-minute walk.
Not tested: touch input on Linux (tests drive the same code with direct calls), phone performance, 30-minute soak, atlas compression (ETC2/ASTC) on device.
## QA (real device, Galaxy S23, Android 15, 2 min 26 s session)
Tested: launch in landscape, textured terrain on the Mobile renderer, hold-to-break with progress bar, blocks into the hotbar, hotbar tap-select, axe swing, shoreline wade, no crash.
Not tested: Arabic locale (session time ran out, queued), a clear swim frame, a frame-rate figure, an isolated placed-block frame.
## Headless output
```
{tests}
```
""")
shutil.copy("docs/CHANGE_REQUESTS.md", f"{W}/CHANGE-REQUESTS.md")
shutil.copy("CHANGELOG.md", f"{W}/CHANGELOG.md")
files = subprocess.run(["git", "diff", "--name-only", "v0.3.0", "HEAD"], capture_output=True, text=True).stdout
if not files.strip():
    files = subprocess.run(["git", "diff", "--name-only", "794eaef", "HEAD"], capture_output=True, text=True).stdout
open(f"{W}/CHANGED-FILES.txt", "w").write(files)
shutil.copy("ASSETS.md", f"{W}/ASSETS.md")
sz = sum(os.path.getsize(p) for p in glob.glob("assets/**/*", recursive=True) if os.path.isfile(p))
open(f"{W}/asset_note.md", "w").write(f"""# Asset changes since the last delivery (none delivered before; since M3 build v0.3.0)
New: assets/textures/atlas.png (built from 10 CC0 Poly Haven textures), assets/shaders/terrain_atlas.gdshader (own work), assets/models/tools/axe01.gltf and hammer01.gltf (Squareish Design, CC0).
Removed: none. Replaced: none.
Total size of assets/ in the project: {sz/1024:.0f} KB. Change from v0.3.0: +{sz/1024:.0f} KB (v0.3.0 had no assets in the project folder). Fonts and audio packs are not imported yet.
Licenses: every entry is in ASSETS.md (GDD 21.2 fields).
""")
spec = {"name": "MODULE-04", "date": DATE, "status": "Partially ready", "blocking": 0, "version": "v0.4.0 (code 4)", "modules": [4],
        "screenshots": [], "videos": [], "performance": [], "logs": [], "assets": [], "changes": [], "testing": [], "reports": [], "missing": []}
def add(k, n, src, note):
    spec[k].append({"name": n, "src": src, "note": note})
for f, sec, desc, cap in [("build_aim.png", "4.7", "aim-ghost-hotbar-crosshair", "Aiming, ghost box, hotbar and crosshair"),
                          ("build_breaking.png", "4.7", "hold-to-break-progress", "Hold ATTACK, progress bar, axe raised"),
                          ("build_placed.png", "4.7", "place-block-from-hotbar", "A block placed from the hotbar"),
                          ("build_tower.png", "11.5", "textured-blocks-and-tower", "Textured terrain and a placed tower"),
                          ("build_broken.png", "11.5", "block-broken-hole", "The hole after breaking a block")]:
    p = f"{F}/build/{f}"
    if os.path.exists(p):
        spec["screenshots"].append({"module": 4, "section": sec, "desc": desc, "caption": "Linux software-render llvmpipe, Mobile renderer, v0.4.0 (not a phone). " + cap, "src": p, "note": "Linux software-render. " + cap})
for f in sorted(glob.glob("/downloads/MODULE-4_*GalaxyS23*.png")):
    n = re.sub(r"-[0-9a-f]{8}\.png$", ".png", os.path.basename(f))
    dst = f"{W}/{n}"
    shutil.copy(f, dst)
    sec, desc = n.split("_")[1], n.split("_")[2]
    spec["screenshots"].append({"module": 4, "section": sec, "desc": desc + "-device", "caption": "Real device Galaxy S23, Android 15, Mobile renderer, v0.4.0", "src": dst, "note": "REAL DEVICE (QA). " + desc})
for f, sec, desc, cap in [(f"{F}/clips/build.avi", "4.7", "main-loop-linux-break-place", "Linux software-render: break and place"),
                          (f"{F}/clips/main.avi", "2.2", "walk-sprint-jump-linux", "Linux software-render: walk, sprint, jump"),
                          (f"{F}/clips/edge.avi", "5.9", "edge-walk-into-sea-linux", "Linux software-render: edge case, walk into the sea")]:
    if os.path.exists(f):
        spec["videos"].append({"module": 4, "section": sec, "desc": desc, "caption": "Linux software-render llvmpipe, v0.4.0 (not a phone). " + cap, "src": f, "note": cap})
add("performance", "perf_samples.json", f"{W}/perf_samples.json", "Raw per-second samples (Linux software-render)")
add("performance", "perf_samples.csv", f"{W}/perf_samples.csv", "Same samples as CSV")
add("performance", "perf_summary.md", f"{W}/perf_summary.md", "Summary with real-device vs Linux labels")
add("logs", "errors.md", f"{W}/errors.md", "Unique errors and warnings per script, with counts and blocking")
for f in glob.glob(f"{F}/*.log"):
    add("logs", "raw_" + os.path.basename(f), f, "Raw Godot output of one Linux session")
add("assets", "ASSETS.md", f"{W}/ASSETS.md", "Complete asset register (GDD 21.2 fields)")
add("assets", "asset_note.md", f"{W}/asset_note.md", "New, removed, replaced assets and total size delta")
add("changes", "CHANGELOG.md", f"{W}/CHANGELOG.md", "Features added, fixed, removed, with GDD sections")
add("changes", "CHANGED-FILES.txt", f"{W}/CHANGED-FILES.txt", "Every changed file since v0.3.0")
add("changes", "CHANGE-REQUESTS.md", f"{W}/CHANGE-REQUESTS.md", "Every GDD deviation with approval status")
add("testing", "testing.md", f"{W}/testing.md", "Coverage per role and headless output")
qa = f"/downloads/QA_ADDENDUM_M4-26836796.md"
add("testing", "QA_ADDENDUM_M4.md", qa, "QA's own written record of the device session")
add("reports", f"MODULE-04_REPORT_{DATE}.md", f"{W}/report.md", "Module 4 report")
# real-device videos: copy with names stripped of hash
for f in sorted(glob.glob("/downloads/MODULE-4_*GalaxyS23*.mp4")):
    n = re.sub(r"-[0-9a-f]{8}\.mp4$", ".mp4", os.path.basename(f))
    dst = f"{W}/{n}"
    shutil.copy(f, dst)
    sec, desc = n.split("_")[1], n.split("_")[2]
    spec["videos"].insert(0, {"module": 4, "section": sec, "desc": desc + "-device", "caption": "Real device Galaxy S23, Android 15, Mobile renderer, v0.4.0 (TestMu lab)", "src": dst, "note": "REAL DEVICE (QA). " + ("Weak: only a shoreline wade, re-shoot planned." if "water" in n else "Main loop.")})
spec["missing"] = [{"item": "Clear real-device swim/water edge-case footage", "reason": "QA session cap (2 min 26 s); the clip shows a wade only", "planned": "QA session 3, re-shot with a new date (this clip stays in the pack)"},
                   {"item": "Real-device FPS and memory figures", "reason": "No FPS meter in the lab, capture is 10 fps", "planned": "Owner's phone is the first source of real numbers; no earlier date"},
                   {"item": "Arabic locale check on device", "reason": "Session time ran out", "planned": "QA session 3"}]
report = open("tools/evidence/m4_report_template.md").read()
report = report.replace("{{DATE}}", DATE).replace("{{AVG}}", f"{m['avg_fps']:.1f}").replace("{{MIN}}", f"{m['min_fps']:.0f}").replace("{{MEM}}", f"{m['peak_static_mem_mb']:.0f}").replace("{{DC}}", f"{m['max_draw_calls']:.0f}").replace("{{SECS}}", f"{m['seconds']:.0f}")
report = report.replace("{{ERRS}}", open(f"{W}/errors.md").read()).replace("{{QA}}", open(qa).read())
open(f"{W}/report.md", "w").write(report)
json.dump(spec, open(f"{W}/spec.json", "w"), indent=1)
subprocess.run(["python3", "tools/evidence/build_delivery.py", f"{W}/spec.json"], check=True)
