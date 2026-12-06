#!/usr/bin/env python3
"""Assembles the CORRECTED Module 4 delivery (owner directive 2026-12-06) and runs build_delivery.py.
Linux videos are copied from the first M4 pack byte-for-byte (their raw AVIs were deleted)."""
import collections, csv, glob, json, os, re, shutil, subprocess
DATE = "2026-12-06"
F = "/tmp/evidence/m4/final"
FIX = "/tmp/evidence/m4/fix"
OLD = glob.glob("/tmp/chk/VOXEL-ISLE_DELIVERY_MODULE-04_2026-12-06/media/videos")[0]
W = "/tmp/evidence/m4c/work"
shutil.rmtree(W, ignore_errors=True)
os.makedirs(W)
m0 = json.load(open(f"{F}/metrics.json"))
m1 = json.load(open(f"{FIX}/metrics.json"))
for tag, m in (("v0.4.0", m0), ("v0.4.1", m1)):
    json.dump(m, open(f"{W}/perf_samples_{tag}.json", "w"))
    with open(f"{W}/perf_samples_{tag}.csv", "w", newline="") as fh:
        w = csv.writer(fh)
        keys = list(m["samples"][0].keys())
        w.writerow(keys)
        for s in m["samples"]:
            w.writerow([s[k] for k in keys])
def row(tag, m):
    return f"| {tag} | {m['avg_fps']:.1f} | {m['min_fps']:.0f} | {m['peak_static_mem_mb']:.1f} MB | {m['max_draw_calls']:.0f} |"
open(f"{W}/perf_summary.md", "w").write(f"""# Performance summary, Module 4 corrected delivery
ALL NUMBERS BELOW ARE LINUX SOFTWARE-RENDER (llvmpipe, 960x540, 300 s walk). NOT A PHONE, NOT AN EMULATOR.
| Build | Avg FPS | Min FPS | Peak engine memory | Peak draw calls (GDD budget under 150) |
|---|---|---|---|---|
{row('v0.4.0', m0)}
{row('v0.4.1', m1)}
Real device FPS: none exists. Real device memory: none exists. Nothing is estimated.
Raw per-second samples: perf_samples_v0.4.0.* and perf_samples_v0.4.1.* (JSON and CSV).
""")
cnt = collections.Counter()
for lf in glob.glob(f"{F}/*.log") + [f"{FIX}/run.log"]:
    for ln in open(lf, errors="replace"):
        ln = ln.strip()
        if re.match(r"^(WARNING|ERROR|SCRIPT ERROR)", ln):
            cnt[re.sub(r"\d+\.\d+", "N", ln)] += 1
rows = "\n".join(f"| engine | n/a | {k} | {v} | {'No (Linux test box: no audio device, no vsync, limited disk for movie capture)' if ('audio' in k or 'status < 0' in k or 'V-Sync' in k or 'disk' in k) else 'CHECK'} |" for k, v in cnt.items()) or "| none | | | 0 | |"
open(f"{W}/errors.md", "w").write(f"""# Godot errors and warnings, Module 4 corrected
Linux sessions only (v0.4.0 runs and the v0.4.1 5-minute run). Nothing is suppressed.
| Script | Function | Message (numbers normalised) | Count | Blocks gameplay |
|---|---|---|---|---|
{rows}
Real device: NO Godot-level log was exported. Real-device error count is unknown, not zero.
""")
tests = open(f"{F}/tests.txt").read() if os.path.exists(f"{F}/tests.txt") else ""
open(f"{W}/testing.md", "w").write(f"""# Testing coverage, Module 4 corrected
## Lead developer (Linux, headless and software render)
Tested: edit layer, voxel ray, hotbar, break and place on a live world, floating collapse, Module 2 and 3 suites, scripted clips, two 5-minute walks (v0.4.0 and v0.4.1).
Not tested: touch input on Linux (tests call the same code directly), phone performance, 30-minute soak, ETC2/ASTC atlas on device.
## QA (real device, Galaxy S23, Android 15, TestMu)
Session 2 (v0.4.0): launch landscape, textures on Mobile renderer, hold-to-break, hotbar, axe swing, shoreline wade.
Session 4 (v0.4.1): two INTERACT placements (placed-block still and 25 s clip), two shoreline frames at about 15 blocks.
NOT tested on a device: Arabic locale, swim (lab blocked drag input), stripe close-up, FPS and memory, Godot-level errors.
Placement is device-tested only for the INTERACT button method. The tap-on-block method does not exist (CR-08 pending).
## Headless output (v0.4.0 run)
```
{tests}
```
""")
open(f"{W}/QA_CORRECTION_NOTE.md", "w").write("""# Correction note to the QA addendum (written by the lead developer, relayed facts from QA)
- The device edge-case clip (MODULE-4_5.9_edge-case-water-entry, v0.4.0) is 17.5 s of video. The addendum said 32 s: that was the container length (an audio track ran longer). The pack copy was not shortened.
- QA session 4 (v0.4.1, Galaxy S23, TestMu test RMAL-AND-3469274-1796527065943680529UYF) results as relayed by the QA agent: two INTERACT placements, hotbar slot 1 went 10 to 8; water-edge stripes NOT reproducible at about 15 blocks distance; a close-up was not possible (lab movement input blocked), so this is NOT a fix confirmation.
- Still owed by QA: swim video 30 s or more, stripe close-up, Arabic locale, Godot log, FPS and memory.
- The QA addendum file in this folder is QA's original text for session 2, unedited. QA will issue its own corrected addendum.
""")
shutil.copy("docs/CHANGE_REQUESTS.md", f"{W}/CHANGE-REQUESTS.md")
shutil.copy("CHANGELOG.md", f"{W}/CHANGELOG.md")
files = subprocess.run(["git", "diff", "--name-only", "794eaef", "HEAD"], capture_output=True, text=True).stdout
open(f"{W}/CHANGED-FILES.txt", "w").write(files)
shutil.copy("ASSETS.md", f"{W}/ASSETS.md")
content = [p for p in glob.glob("assets/**/*", recursive=True) if os.path.isfile(p) and not p.endswith((".import", ".uid"))]
sz = sum(os.path.getsize(p) for p in content)
listing = "\n".join(f"- {p}: {os.path.getsize(p):,} bytes" for p in sorted(content))
open(f"{W}/asset_note.md", "w").write(f"""# Asset note, Module 4 corrected (generated from the same file list as ASSETS.md)
New since v0.3.0: atlas.png (merged from 10 CC0 Poly Haven textures), terrain_atlas.gdshader (own work), axe01 and hammer01 models (Squareish Design, CC0) with their small material PNGs.
Removed: none. Replaced: none. Changed in v0.4.1: none.
Shipped asset content files (excluding .import and .uid):
{listing}
Total: {sz:,} bytes ({sz/1024:.1f} KB). v0.3.0 had no files in assets/, so the delta is +{sz:,} bytes. ASSETS.md carries the same total and the full license entries.
""")
spec = {"name": "MODULE-04-CORRECTED", "date": DATE, "status": "Partially ready", "blocking": 0, "version": "v0.4.0 (code 4) and correction build v0.4.1 (code 5)", "modules": [4],
        "screenshots": [], "videos": [], "prebuilt_videos": [], "performance": [], "logs": [], "assets": [], "changes": [], "testing": [], "reports": [], "missing": []}
def add(k, n, src, note):
    spec[k].append({"name": n, "src": src, "note": note})
LX = "Linux software-render llvmpipe, Mobile renderer, v0.4.0 (not a phone). "
for f, sec, desc, cap in [("build_aim.png", "4.7", "aim-ghost-hotbar-crosshair", "Aiming, ghost box, hotbar, crosshair"),
                          ("build_breaking.png", "4.7", "hold-to-break-progress", "Hold ATTACK, progress bar"),
                          ("build_placed.png", "4.7", "place-block-from-hotbar", "A block placed"),
                          ("build_tower.png", "11.5", "textured-blocks-and-tower", "Textured terrain and a tower"),
                          ("build_broken.png", "11.5", "block-broken-hole", "Hole after breaking a block")]:
    p = f"{F}/build/{f}"
    if os.path.exists(p):
        spec["screenshots"].append({"module": 4, "section": sec, "desc": desc + "-linux", "caption": LX + cap, "src": p, "note": "Linux software-render, v0.4.0. " + cap})
for f in sorted(glob.glob("/downloads/MODULE-4_*GalaxyS23*.png")):
    n = re.sub(r"-[0-9a-f]{8}\.png$", ".png", os.path.basename(f))
    ver = "v0.4.1" if "v0.4.1" in n else "v0.4.0"
    dst = f"{W}/{n}"
    shutil.copy(f, dst)
    parts = n.split("_")
    spec["screenshots"].append({"module": 4, "section": parts[1], "desc": parts[2] + "-device-" + ver.replace(".", ""), "caption": f"Real device Galaxy S23, Android 15, Mobile renderer, {ver} (TestMu lab)", "src": dst, "note": f"REAL DEVICE (QA), {ver}. {parts[2]}"})
for f in sorted(glob.glob("/downloads/MODULE-4_*GalaxyS23*.mp4")):
    n = re.sub(r"-[0-9a-f]{8}\.mp4$", ".mp4", os.path.basename(f))
    ver = "v0.4.1" if "v0.4.1" in n else "v0.4.0"
    dst = f"{W}/{n}"
    shutil.copy(f, dst)
    parts = n.split("_")
    dur = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=duration", "-of", "csv=p=0", dst], capture_output=True, text=True).stdout.strip()
    spec["videos"].append({"module": 4, "section": parts[1], "desc": parts[2] + "-device-" + ver.replace(".", ""), "caption": f"Real device Galaxy S23, Android 15, Mobile renderer, {ver} (TestMu lab)", "src": dst, "note": f"REAL DEVICE (QA), {ver}, {float(dur):.1f} s of video. " + ("Weak: wade only." if "water" in n else "")})
for fn, sec, desc, cap in [("MODULE-04_4.7_main-loop-linux-break-place_2026-12-06.mp4", "4.7", "main-loop-linux-break-place", "break and place"),
                           ("MODULE-04_2.2_walk-sprint-jump-linux_2026-12-06.mp4", "2.2", "walk-sprint-jump-linux", "walk, sprint, jump"),
                           ("MODULE-04_5.9_edge-walk-into-sea-linux_2026-12-06.mp4", "5.9", "edge-walk-into-sea-linux", "edge case, walk into the sea")]:
    spec["prebuilt_videos"].append({"module": 4, "section": sec, "desc": desc, "src": f"{OLD}/{fn}", "note": f"Linux software-render, v0.4.0 (not a phone): {cap}. Same file as in the first M4 pack"})
for t in ("v0.4.0", "v0.4.1"):
    add("performance", f"perf_samples_{t}.json", f"{W}/perf_samples_{t}.json", f"Raw per-second samples {t} (Linux software-render)")
    add("performance", f"perf_samples_{t}.csv", f"{W}/perf_samples_{t}.csv", f"Same samples as CSV, {t}")
add("performance", "perf_summary.md", f"{W}/perf_summary.md", "Summary with real-device vs Linux labels")
add("logs", "errors.md", f"{W}/errors.md", "Unique errors and warnings per script, counts, blocking")
for f in glob.glob(f"{F}/*.log"):
    add("logs", "raw_v0.4.0_" + os.path.basename(f), f, "Raw Godot output of one Linux session (v0.4.0)")
add("logs", "raw_v0.4.1_metrics_run.log", f"{FIX}/run.log", "Raw Godot output of the v0.4.1 Linux 5-minute run")
add("assets", "ASSETS.md", f"{W}/ASSETS.md", "Complete current asset register")
add("assets", "asset_note.md", f"{W}/asset_note.md", "New, removed, replaced assets and totals, matches ASSETS.md")
add("changes", "CHANGELOG.md", f"{W}/CHANGELOG.md", "Corrected changelog (I-1 open)")
add("changes", "CHANGED-FILES.txt", f"{W}/CHANGED-FILES.txt", "Every changed file since Module 3 start")
add("changes", "CHANGE-REQUESTS.md", f"{W}/CHANGE-REQUESTS.md", "CR-01 to CR-08 with approval status; CR-08 PENDING")
add("testing", "testing.md", f"{W}/testing.md", "Coverage per role, with what is NOT tested on device")
add("testing", "QA_ADDENDUM_M4.md", "/downloads/QA_ADDENDUM_M4-26836796.md", "QA's session 2 addendum, as received, unedited")
add("testing", "QA_CORRECTION_NOTE.md", f"{W}/QA_CORRECTION_NOTE.md", "Corrections to the addendum and session 4 results")
add("reports", f"MODULE-04_REPORT_{DATE}.md", f"{W}/report.md", "Corrected Module 4 report")
spec["missing"] = [
 {"item": "Real-device swim video of 30 s or more (shoreline, full swim, return)", "reason": "QA session 4: lab blocked drag/joystick input, so no swim", "planned": "target 2026-12-07, TestMu session 5 or Samsung Remote Test Lab; depends on lab access"},
 {"item": "Water-edge close-up on v0.4.1 (to confirm or reject the I-10 fix)", "reason": "same input problem", "planned": "target 2026-12-07, same route"},
 {"item": "Arabic locale check on device with screenshot", "reason": "not done yet, no session time", "planned": "target 2026-12-07, same route"},
 {"item": "Godot-level device log (ERROR and WARNING filtered)", "reason": "not exported by QA yet; QA only filtered FATAL/AndroidRuntime", "planned": "target 2026-12-07, QA session 5 or Samsung lab"},
 {"item": "Real-device FPS and memory figures", "reason": "no meter in the TestMu lab; none exist, none estimated", "planned": "Samsung Remote Test Lab or Firebase Test Lab if they provide them; else the owner's phone"},
 {"item": "Tree screenshot (requirement 3.6)", "reason": "No trees exist in the build (GDD 11.2 not started)", "planned": "when trees are built"}]
m = m0
r = open("tools/evidence/m4c_report_template.md").read()
for k, v in {"{{DATE}}": DATE, "{{AVG}}": f"{m0['avg_fps']:.1f}", "{{MIN}}": f"{m0['min_fps']:.0f}", "{{MEM}}": f"{m0['peak_static_mem_mb']:.1f}", "{{DC}}": f"{m0['max_draw_calls']:.0f}",
             "{{AVG2}}": f"{m1['avg_fps']:.1f}", "{{MIN2}}": f"{m1['min_fps']:.0f}", "{{MEM2}}": f"{m1['peak_static_mem_mb']:.1f}", "{{DC2}}": f"{m1['max_draw_calls']:.0f}",
             "{{ERRS}}": open(f"{W}/errors.md").read()}.items():
    r = r.replace(k, v)
open(f"{W}/report.md", "w").write(r)
json.dump(spec, open(f"{W}/spec.json", "w"), indent=1)
subprocess.run(["python3", "tools/evidence/build_delivery.py", f"{W}/spec.json"], check=True)
