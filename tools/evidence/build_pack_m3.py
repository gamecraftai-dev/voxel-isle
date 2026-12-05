#!/usr/bin/env python3
"""Builds the Module 3 evidence pack (report only: screenshots, videos, markdown). No APK, no source."""
import json, os, re, shutil, subprocess, collections, glob
DATE = "2026-12-05"
SRC = "/tmp/evidence/m3"
OUT = "/downloads/evidence/MODULE-3"
shutil.rmtree(OUT, ignore_errors=True)
os.makedirs(OUT)
CAP = "Linux software renderer (llvmpipe), 1280x720, Godot 4.7.2 Mobile - not a phone"

def card(text):
    return text.replace(":", "\\:").replace("'", "")

def clip(name, avi, label):
    dst = f"{OUT}/{name}"
    vf = ("drawbox=x=0:y=0:w=iw:h=34:color=black@0.65:t=fill,"
          f"drawtext=text='{card(label)}':fontcolor=white:fontsize=18:x=10:y=8")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", avi, "-vf", vf, "-c:v", "libx264", "-preset", "slow",
                    "-crf", "30", "-pix_fmt", "yuv420p", "-an", "-movflags", "+faststart", dst], check=True)

shots = [
    ("main_beach.png", "2.2", "spawn-beach-render", "Spawn on the west beach, streamed terrain, touch controls"),
    ("main_sprint.png", "2.3", "sprint-chunk-streaming", "Sprinting along the shore while chunks stream in"),
    ("main_jump.png", "2.2", "jump-over-terrain-steps", "Jump on stepped terrain (auto-step and jump both work)"),
    ("main_hillside.png", "2.2", "hillside-and-ocean-horizon", "Hillside and ocean horizon, distance fog"),
    ("edge_shore.png", "5.9", "edge-walk-to-shore", "Edge case start: walking toward the sea"),
    ("edge_wade.png", "5.9", "edge-wading-shallows", "Edge case: in the water, 12 s into the clip (movement mode not shown on screen; swim rules are proven by the 58 headless checks)"),
    ("edge_swim.png", "5.9", "edge-swimming-deep-water", "Edge case: farther into the sea, 20 s into the clip. Water is a placeholder tint, so the sea floor shows through (issue I-4)"),
]
lines = []
for f, sec, desc, cap in shots:
    p = f"{SRC}/shots/{f}"
    if os.path.exists(p):
        n = f"MODULE-3_{sec}_{desc}_{DATE}.png"
        shutil.copy(p, f"{OUT}/{n}")
        lines.append(f"| {n} | {sec} | {cap} | {CAP} |")
if os.path.exists(f"{SRC}/clip_main.avi"):
    clip(f"MODULE-3_2.2_main-loop-walk-sprint-jump_{DATE}.mp4", f"{SRC}/clip_main.avi", "MODULE 3 main loop: walk, sprint, jump. " + CAP)
if os.path.exists(f"{SRC}/clip_edge.avi"):
    clip(f"MODULE-3_5.9_edge-case-walk-into-sea_{DATE}.mp4", f"{SRC}/clip_edge.avi", "MODULE 3 edge case: walk into the sea. " + CAP)
for f in glob.glob("/downloads/MODULE-3_2.2_*qa*") + ["/downloads/MODULE-3_2.2_terrain-render-launch-portrait_2026-12-05-f2601852.png",
        "/downloads/MODULE-3_2.2_terrain-landscape-after-rotation_2026-12-05-d5df31e3.png"]:
    if os.path.exists(f):
        n = re.sub(r"-[0-9a-f]{8}\.png$", ".png", os.path.basename(f))
        shutil.copy(f, f"{OUT}/{n}")
        lines.append(f"| {n} | 2.2 | Real device: Samsung Galaxy S23, Android 15 (TestMu cloud lab) | Real device, build v0.3.0 |")
m = json.load(open(f"{SRC}/metrics.json"))
shutil.copy(f"{SRC}/metrics.json", f"{OUT}/MODULE-3_perf_samples_{DATE}.json")
# Error and warning log: count identical lines from every Linux run log.
cnt = collections.Counter()
for lf in glob.glob(f"{SRC}/*.log"):
    for ln in open(lf, errors="replace"):
        ln = ln.strip()
        if re.match(r"^(WARNING|ERROR|SCRIPT ERROR)", ln):
            cnt[re.sub(r"\d+\.\d+", "N", ln)] += 1
err_rows = "\n".join(f"| {k} | {v} | {'No (environment: no audio device on the Linux box)' if ('audio' in k or 'status < 0' in k) else 'CHECK'} |" for k, v in cnt.items()) or "| none | 0 | n/a |"
tests = open(f"{SRC}/tests.txt").read() if os.path.exists(f"{SRC}/tests.txt") else ""
qa = open("/downloads/QA_ADDENDUM_M3-130a07f0.md").read() if os.path.exists("/downloads/QA_ADDENDUM_M3-130a07f0.md") else ""
rep = f"""# MODULE 3 REPORT: Voxel terrain (GDD 18.2 Module 3)
Date: {DATE}. Build: v0.3.0 (commit 794eaef) plus later commits that only change docs and orientation. Pack type: report only (no APK, no source).
Status of this pack: the module was built before this reporting format existed, so this pack is RETROACTIVE. Evidence was re-recorded from the same code on {DATE}; real-device evidence is from QA's TestMu session on the v0.3.0 APK.

## 1. Visual evidence
Screens are labeled with module, GDD section and caption. Linux media come from scripted runs; see section 5 for what that proves.
| File | GDD section | Caption | Source |
|---|---|---|---|
""" + "\n".join(lines) + f"""

Videos (each under 60 s, caption bar in the first frame names the renderer):
- MODULE-3_2.2_main-loop-walk-sprint-jump_{DATE}.mp4: main loop on the real terrain.
- MODULE-3_5.9_edge-case-walk-into-sea_{DATE}.mp4: edge case, walking from the beach into the sea. The on-screen swim state is not visible (no HUD yet); swim and wade behaviour is proven by the headless tests.
Not delivered: no screen video from a real device for M3 (QA's lab session is capped near 3 minutes and was not recorded). Recording is step 1 of QA's later sessions.

## 2. Feature status by GDD section (DONE / PARTIAL / NOT STARTED)
| GDD | Item | Status | Evidence |
|---|---|---|---|
| 2.2 | Island about 3072 blocks, peak 280 | DONE | peak 280 at (-844, 20) checked by test; land path along the centre line about 2966 blocks |
| 2.2 | Walking crossing 25-35 min | PARTIAL | Estimated: 24.7 min flat at walk 2.0 blocks/s, 26-33 min with slope slowdown. Not a full human playthrough |
| 2.3 | Seeded terrain, same island every run | DONE | determinism test |
| 11.1 | Chunks 16x16 columns | DONE | test_m3 |
| 11.1 | Render distance 2 to 6 chunks (Settings) | PARTIAL | Fixed at 14 chunks, not yet 2-6 and not a setting. See issue I-1 |
| 11.1 | LOD meshes beyond render distance | PARTIAL | Far columns use no collision. Merged far meshes not built. Issue I-1 |
| 11.2 | Trees | NOT STARTED | Part of vegetation in a later module. (QA's device screens show tree-like shapes only if present; the Linux scene has no trees) |
| 11.4 | Texture atlas | NOT STARTED | Vertex colors only. Poly Haven textures received, import planned with M4 |
| 5.9 | Water surface | PARTIAL | Placeholder tint box, no waves. Water rules are Module 10 |
| 17 | Worker thread for terrain generation | DONE | thread streaming test |
| 7.8 | Landscape start | PARTIAL | Fix committed after v0.3.0 (sensor landscape), not verified on a device yet |

## 3. Errors and warnings log
Linux runs (headless tests, 5-minute evidence run, two clip runs). Nothing is suppressed.
| Message (numbers normalised) | Count | Blocking |
|---|---|---|
{err_rows}
Real device (QA, logcat, Galaxy S23): no FATAL, no AndroidRuntime, no ANR, count 0. aapt2 themed_icon warning: count 1 at build time, not blocking.

## 4. Performance (labeled)
LINUX SOFTWARE-RENDER NUMBERS. NOT an emulator and NOT a phone. They only show change from one module to the next.
- Run: {m['seconds']:.0f} s walking over the island, 960x540, renderer {m['renderer']}.
- FPS: average {m['avg_fps']:.1f}, minimum {m['min_fps']:.0f}.
- Peak engine memory (Godot static memory): {m['peak_static_mem_mb']:.0f} MB.
- Draw calls per frame, peak: {m['max_draw_calls']:.0f}. GDD 17 budget is under 150 on mid-range. THIS EXCEEDS THE BUDGET (issue I-1).
- Chunk meshing: worst chunk 1343 quads, about 0.8 ms each.
- Real phone: no FPS or memory numbers exist. First real numbers will come from the owner's phone.
Raw per-second samples: MODULE-3_perf_samples_{DATE}.json.

## 5. Testing coverage
- Linux headless: tests/test_m2.gd (58 checks pass), tests/test_m3.gd (terrain determinism, peak, land fraction, mesh winding, collision, streaming load and unload), tests/test_m3_walk.gd (walk over terrain without falling through).
- Linux software render: scripted clips and screenshots above.
- Real device (QA, Galaxy S23, Android 15, about 3 minutes): install, launch, terrain render, joystick movement, camera follow, rotation, clean logcat.
- Not covered: multi-touch on device, swim and dive on device, 30-minute soak (impossible in the lab; owner's phone is the first real soak), a full human crossing of the island.
Test output (Linux headless):
```
{tests}
```

## 6. Issues
| ID | Severity | State | Description |
|---|---|---|---|
| I-1 | Major | Open, fix in M4 | Draw calls peak 220 (budget 150); view radius 14 chunks instead of 2-6; no merged far LOD |
| I-2 | Major | Fixed after v0.3.0, not verified on device | Game launched in portrait; now sensor landscape |
| I-3 | Minor | Open | 4% of terrain steps are higher than 1 block (2-4 block cliffs on mountain sides) |
| I-4 | Minor | Open | Water is a placeholder tint; the camera view while swimming looks wrong (Module 10) |
| I-5 | Minor | Open | Manifest warning: themed_icon.xml missing (no launcher themed icon yet) |
| I-6 | Minor | Open | Terrain uses flat vertex colors, no textures |
Fixed in this module: walk speed lowered from 3.5 to 2.0 (crossing time), peak raised from 237 to 280, auto-step added.

## 7. Asset changes and licenses
No new third-party assets used in the M3 build. Received but not yet imported: Poly Haven textures, fonts (Noto Sans Arabic, Cairo; OFL), Quaternius and Kenney packs, audio packs. Licenses are logged in ASSETS.md in the repository and will be merged when each asset enters the project.

## 8. Scope changes
Changes since the GDD v5.0, all approved by the owner in writing (see docs/GDD_AMENDMENTS.md): A1 four quality tiers (Low, Normal, Medium, Ultra) with Ultra-only full shadows and water reflection; A2 no extra skins or customization beyond GDD 4.1 and 8.2. Design choice inside the GDD: walk speed 2.0 blocks/s. Nothing else outside the GDD.

## 9. Next module plan (Module 4: block placement and breaking, hotbar, build mode)
1. Fix I-1 first: render distance setting (2-6), merged far meshes, draw calls under 150 on Medium.
2. Block edit layer with per-chunk saves, tap to select, hold to break, build mode with ghost preview, 8-slot hotbar.
3. Block list from GDD 11.3 and texture atlas (max 1024x1024).
4. Tests, evidence run and pack in the same format.

## QA addendum for Module 3 (as received)
{qa}
"""
open(f"{OUT}/MODULE-3_REPORT_{DATE}.md", "w").write(rep)
print("built", OUT, os.listdir(OUT))
