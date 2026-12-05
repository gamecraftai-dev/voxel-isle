#!/usr/bin/env python3
"""Builds the retroactive Module 1 and Module 2 evidence packs (report only)."""
import os, re, shutil, subprocess, glob, zipfile
DATE = "2026-12-05"
CAP = "Linux software renderer (llvmpipe), Godot 4.7.2 Mobile - not a phone"

def qa(n):
    for f in glob.glob(f"/downloads/QA_ADDENDUM_M{n}-*.md"):
        return open(f).read()
    return ""

def clip(src, dst, label, ss=None, t=None):
    vf = ("drawbox=x=0:y=0:w=iw:h=34:color=black@0.65:t=fill,"
          f"drawtext=text='{label.replace(':', ' -')}':fontcolor=white:fontsize=18:x=10:y=8")
    cmd = ["ffmpeg", "-y", "-loglevel", "error"]
    if ss is not None: cmd += ["-ss", str(ss)]
    if t is not None: cmd += ["-t", str(t)]
    cmd += ["-i", src, "-vf", vf, "-c:v", "libx264", "-preset", "slow", "-crf", "30", "-pix_fmt", "yuv420p", "-an", "-movflags", "+faststart", dst]
    subprocess.run(cmd, check=True)

def pack(n, name):
    out = f"/downloads/evidence/MODULE-{n}"
    shutil.rmtree(out, ignore_errors=True)
    os.makedirs(out)
    return out

# ---------------- Module 2 ----------------
out = pack(2, "m2")
rows = []
m2shots = [("01_walk", "4.3", "walk-over-flat-floor", "Walking on the test arena floor"),
           ("02_sprint", "4.3", "sprint", "Sprinting (stamina drains)"),
           ("03_jump", "4.3", "jump", "Jump apex (about 1.37 blocks)"),
           ("04_swim", "5.9", "swim-surface", "Swimming at the surface (edge case)"),
           ("05_dive", "7.3", "dive-underwater", "Diving underwater (edge case)"),
           ("06_crouch", "4.3", "crouch-low-tunnel", "Crouching in the low tunnel (edge case)")]
for f, sec, d, cap in m2shots:
    p = f"/tmp/shots/m2/{f}.png"
    if os.path.exists(p):
        n = f"MODULE-2_{sec}_{d}_{DATE}.png"
        shutil.copy(p, f"{out}/{n}")
        rows.append(f"| {n} | {sec} | {cap} | {CAP} |")
for f in glob.glob("/downloads/MODULE-2_*.png"):
    n = re.sub(r"-[0-9a-f]{8}\.png$", ".png", os.path.basename(f))
    shutil.copy(f, f"{out}/{n}")
    rows.append(f"| {n} | 4.3 | Real device Samsung Galaxy S23, Android 15 (TestMu lab), build v0.3.0 which contains M2 | Real device |")
vids = []
clipsrc = "/tmp/evidence/m2/clip_all.avi"
if os.path.exists(clipsrc):
    dur = float(subprocess.check_output(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", clipsrc]).decode())
    half = dur / 2
    a = f"MODULE-2_4.3_main-loop-walk-sprint-jump_{DATE}.mp4"
    b = f"MODULE-2_5.9_edge-cases-swim-dive-crouch_{DATE}.mp4"
    clip(clipsrc, f"{out}/{a}", "MODULE 2 main loop. " + CAP, 0, half)
    clip(clipsrc, f"{out}/{b}", "MODULE 2 edge cases: swim, dive, crouch. " + CAP, half, dur - half)
    vids = [a, b]
rep = f"""# MODULE 2 REPORT: Player controller (GDD 18.2 Module 2)
Date: {DATE}. Built as v0.2.0 (commit 368b357). Pack type: report only. RETROACTIVE: the module was finished before this reporting format. Screens and videos were re-run on {DATE} from the same code; one caveat: the walk speed in the videos is the current 2.0 blocks/s (it was 3.5 in v0.2.0, lowered in Module 3), because the clips run on today's code.

## 1. Visual evidence
| File | GDD | Caption | Source |
|---|---|---|---|
""" + "\n".join(rows) + f"""

Videos: {', '.join(vids) if vids else 'NOT DELIVERED (render failed)'}. The caption bar in the first frame names the renderer. Not delivered: a real-device video (the lab session was too short and was not recorded).

## 2. Feature status by GDD section
| GDD | Item | Status | Evidence |
|---|---|---|---|
| 4.3 | Joystick walk, camera relative | DONE | 58 headless checks; real device (QA) |
| 4.3 | Sprint (1.6x, drains stamina), crouch (0.5x), one jump | DONE (Linux) | headless checks; buttons seen on device, not individually pressed there |
| 5.9 | Wade (under 2 blocks), swim, dive, rise, hop out | DONE (Linux) | headless checks and screenshots; not on a device yet |
| 7.1, 7.2 | Touch layout, left-handed mirror, button and joystick size | DONE (Linux, layout seen on device) | layout checks on 4 aspect ratios |
| 7.5 | No overlap of joystick and action cluster | DONE | layout check |
| 7.8 | Third-person camera, pull-in when blocked, pinch zoom 2-14, first-person | DONE (Linux) | headless checks |
| 7.5/7.3 | Multi-touch (joystick + attack + jump + sprint) | PARTIAL | tested by simulated touch events only; not on hardware |
| 4.4 | Animations | NOT STARTED | placeholder model slides; Quaternius clips are not integrated |
| 14.1 | EN/AR button labels | PARTIAL | 5 labels in strings.csv; Arabic font arrives with M13 |
| 7.6 | Haptics | NOT STARTED | not in this module |

## 3. Errors and warnings log
Linux runs: no script errors, no warnings except the missing audio device on the Linux box (ALSA, environment, not blocking). Real device: no FATAL, no AndroidRuntime, no ANR (count 0). aapt2 themed_icon warning: count 1 at build, not blocking.

## 4. Performance
Not measured for M2 on its own. Linux software-render numbers for the cumulative game are in the Module 3 report (labeled there). No real-phone FPS exists yet.

## 5. Testing coverage
tests/test_m2.gd: 58 of 58 checks pass (speeds, jump, step and wall, crouch tunnel, ceiling, terminal velocity, swim, dive, wade, hop out, stamina, camera, zoom, collision pull-in, first person, sensitivity, multi-touch, dead zone, pinch, layout, mirror). Screenshot run under software Vulkan. Real device: QA session 1 on the Galaxy S23 (joystick, camera follow, rotation, logs). Not covered on a device: multi-touch, swim/dive, sprint/crouch/jump buttons, haptics, 32-bit ARM runtime.

## 6. Issues
| ID | Severity | State | Description |
|---|---|---|---|
| I-1 | Major | Fixed after v0.3.0 (not verified on device) | Game did not start in landscape; now sensor landscape |
| I-2 | Minor | Open | No animation clips, placeholder model slides |
| I-3 | Minor | Open | Underwater view has no fog; water box not visible from inside (Module 10) |
| I-4 | Minor | Open | Arabic labels use the default font until Module 13 |
| I-5 | Minor | Open | Manifest warning themed_icon.xml |

## 7. Asset changes and licenses
No third-party assets in M2. The player is a placeholder blocky model built from boxes. Touch control icons are drawn in code. Fonts: default engine font.

## 8. Scope changes
None in M2. Choices inside the GDD: sprint stamina drain 15 per second and swim drain 3 per second (the GDD says only "drains" and "slowly"); stamina regeneration 12 per second after 1 second is from the GDD. Later owner-approved amendments are in docs/GDD_AMENDMENTS.md.

## 9. Next module plan
Module 3 (done, see its report), then Module 4: block placing and breaking, hotbar, build mode.

## QA addendum for Module 2 (as received)
{qa(2)}
"""
open(f"{out}/MODULE-2_REPORT_{DATE}.md", "w").write(rep)

# ---------------- Module 1 ----------------
out = pack(1, "m1")
rep1 = f"""# MODULE 1 REPORT: Project setup and Android export (GDD 18.2 Module 1)
Date: {DATE}. Built as v0.1.0. Pack type: report only. RETROACTIVE: written after the fact from the repository and QA's APK analysis.

## 1. Visual evidence
Module 1 has no gameplay. It delivered a blank test scene with an English/Arabic switch, the export setup and the license registry.
Not delivered: screenshots (5 required) and videos (2 required). Reason: the module produces no player-facing screens beyond a one-line text scene, and the build that showed it (v0.1.0) was never run on a device or recorded. Marked INCOMPLETE per your spec 2.2. Real-device evidence of the cumulative game is in the Module 3 pack.

## 2. Feature status by GDD section
| GDD | Item | Status | Evidence |
|---|---|---|---|
| 17.1 | Godot latest stable 4.x (4.7.2), GDScript 2.0, Mobile renderer | DONE | docs/MODULE1_DECISIONS.md; release page checked |
| 17.6 | Android export, arm64-v8a and armeabi-v7a | DONE | QA verified inside the APK |
| 17.6 | No permissions, offline | DONE | QA: zero permissions declared |
| 17.6 | Signed release APK, same key for all builds | DONE | apksigner verify passes (v2 and v3), cert SHA-256 834265f7e2dff62196e191b5bb13d4573a05e21eaa4ae9944cfdc985567a1ed2 |
| 23.2 | Asset size policy and distribution decision | DONE | APK 52 MB; plan in MODULE1_DECISIONS.md |
| 20, 21 | License registry (ASSETS.md) | DONE | file in repo root |
| 14.1 | Blank test scene, EN/AR switch | PARTIAL | boots on device (via later builds); v0.1.0 itself not run on a device |
| 23 | Open questions, defaults applied | DONE | list in MODULE1_DECISIONS.md |

## 3. Errors and warnings log
aapt2: themed_icon resource has no file, count 1 at every build, not blocking (default icon is used).

## 4. Performance
Not measured. No emulator exists; no device run of v0.1.0.

## 5. Testing coverage
Static APK analysis by QA (hash, signature, ABIs, SDK levels, permissions, size). Hash of the downloaded release file matched its .sha256 file. Not covered: v0.1.0 on a device.

## 6. Issues
| ID | Severity | State | Description |
|---|---|---|---|
| I-1 | Minor | Open | Manifest warning: themed_icon.xml missing; cosmetic on Android 13+ themed icons |

## 7. Asset changes and licenses
None beyond the registry file itself. Engine: Godot 4.7.2 (MIT).

## 8. Scope changes
Section 23 defaults applied as the GDD allows. Amendments approved later: docs/GDD_AMENDMENTS.md (A1, A2).

## 9. Next module plan
Module 2 and Module 3 (both done, see their reports), then Module 4.

## QA addendum for Module 1 (as received)
{qa(1)}
"""
open(f"{out}/MODULE-1_REPORT_{DATE}.md", "w").write(rep1)
for n in (1, 2):
    d = f"/downloads/evidence/MODULE-{n}"
    z = f"/downloads/evidence/MODULE-{n}_evidence_pack_{DATE}.zip"
    if os.path.exists(z): os.remove(z)
    with zipfile.ZipFile(z, "w", zipfile.ZIP_DEFLATED) as zf:
        for f in sorted(os.listdir(d)):
            zf.write(f"{d}/{f}", f"MODULE-{n}/{f}")
    print(z, os.path.getsize(z), os.listdir(d))
