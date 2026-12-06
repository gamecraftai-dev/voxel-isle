#!/usr/bin/env python3
"""Builds a VOXEL-ISLE_DELIVERY zip per the owner's Delivery Package Specification (sections 2-5).
Usage: build_delivery.py SPEC.json
SPEC keys: name (e.g. MODULE-04), date, status, blocking, version, modules[], screenshots[], videos[],
performance[], logs[], assets[], changes[], testing[], reports[], missing[] (item, reason, planned).
Each media entry: {src, section, desc, caption} ; videos also {device_label}. Files are copied, never edited,
except that a caption bar / first-frame label is burned into a COPY. Refuses APK/AAB/keys/source."""
import hashlib, json, os, shutil, subprocess, sys, zipfile
BAD = (".apk", ".aab", ".keystore", ".jks", ".gd", ".godot", ".tscn", ".gradle", ".p12", ".pem")
spec = json.load(open(sys.argv[1]))
NAME = f"VOXEL-ISLE_DELIVERY_{spec['name']}_{spec['date']}"
OUT = f"/downloads/delivery/{NAME}"
shutil.rmtree(OUT, ignore_errors=True)
for d in ("reports", "media/screenshots", "media/videos", "performance", "logs", "assets", "changes", "testing"):
    os.makedirs(f"{OUT}/{d}")
index = []

def esc(t):
    return t.replace("\\", "\\\\").replace(":", "\\:").replace("'", "")

def bar(label):
    return ("drawbox=x=0:y=0:w=iw:h=36:color=black@0.7:t=fill,"
            f"drawtext=text='{esc(label)}':fontcolor=white:fontsize=18:x=10:y=9")

def num(m):
    return str(m).zfill(2)

for i, s in enumerate(spec.get("screenshots", [])):
    n = f"MODULE-{num(s['module'])}_{s['section']}_{s['desc']}_{spec['date']}.png"
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", s["src"], "-vf", bar(s["caption"]), "-frames:v", "1", f"{OUT}/media/screenshots/{n}"], check=True)
    index.append((f"media/screenshots/{n}", s.get("note", s["caption"])))
for s in spec.get("videos", []):
    n = f"MODULE-{num(s['module'])}_{s['section']}_{s['desc']}_{spec['date']}.mp4"
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", s["src"], "-t", "60", "-vf", bar(s["caption"]), "-c:v", "libx264", "-preset", "slow", "-crf", "30", "-pix_fmt", "yuv420p", "-an", "-movflags", "+faststart", f"{OUT}/media/videos/{n}"], check=True)
    index.append((f"media/videos/{n}", s.get("note", s["caption"])))
for s in spec.get("prebuilt_videos", []):  # already captioned earlier; copied byte-for-byte (evidence is never edited)
    n = f"MODULE-{num(s['module'])}_{s['section']}_{s['desc']}_{spec['date']}.mp4"
    shutil.copy(s["src"], f"{OUT}/media/videos/{n}")
    index.append((f"media/videos/{n}", s["note"]))
for key, folder in (("performance", "performance"), ("logs", "logs"), ("assets", "assets"), ("changes", "changes"), ("testing", "testing"), ("reports", "reports")):
    for e in spec.get(key, []):
        dst = f"{folder}/{e['name']}"
        shutil.copy(e["src"], f"{OUT}/{dst}")
        index.append((dst, e["note"]))
need = {"reports": "report", "performance": "performance data", "logs": "log", "assets": "ASSETS.md", "changes": "changes files", "testing": "testing"}
for k in need:
    if not spec.get(k):
        spec.setdefault("missing", []).append({"item": need[k], "reason": "not supplied to builder", "planned": "next delivery"})
shots = len(spec.get("screenshots", [])); vids = len(spec.get("videos", [])) + len(spec.get("prebuilt_videos", []))
mods = max(1, len(spec["modules"]))
if shots < 5 * mods:
    spec.setdefault("missing", []).append({"item": f"screenshots ({shots} of {5*mods})", "reason": "fewer than 5 per module", "planned": "re-record"})
if vids < 2 * mods:
    spec.setdefault("missing", []).append({"item": f"videos ({vids} of {2*mods})", "reason": "fewer than 2 per module", "planned": "re-record"})
miss = "\n".join(f"- {m['item']}: {m['reason']}. Planned: {m['planned']}." for m in spec.get("missing", [])) or "None."
idx = "\n".join(f"- `{p}`: {d}" for p, d in sorted(index))
open(f"{OUT}/README.md", "w").write(f"""# {NAME}
Delivered: {', '.join('Module ' + str(m) for m in spec['modules'])}. Build under test: {spec['version']}.
Overall status: {spec['status']}
Blocking issues: {spec['blocking']}
(This package does not say any module is approved. Only the owner can approve.)

## Missing items
{miss}

## Index
- `MANIFEST.txt`: path, size in bytes and SHA-256 for every file in this package (does not list itself).
{idx}
""")
rows = []
for root, _, files in os.walk(OUT):
    for f in files:
        p = os.path.join(root, f)
        rel = os.path.relpath(p, OUT)
        if rel.lower().endswith(BAD) or "key" in f.lower():
            sys.exit(f"REFUSED excluded file: {rel}")
        rows.append((rel, os.path.getsize(p), hashlib.sha256(open(p, "rb").read()).hexdigest()))
rows.sort()
open(f"{OUT}/MANIFEST.txt", "w").write("".join(f"{r}  {s}  {h}\n" for r, s, h in rows if r != "MANIFEST.txt"))
Z = f"/downloads/delivery/{NAME}.zip"
if os.path.exists(Z):
    os.remove(Z)
with zipfile.ZipFile(Z, "w", zipfile.ZIP_DEFLATED) as z:
    for root, _, files in os.walk(OUT):
        for f in sorted(files):
            p = os.path.join(root, f)
            z.write(p, f"{NAME}/{os.path.relpath(p, OUT)}")
# verify: re-hash from the zip
with zipfile.ZipFile(Z) as z:
    top = {n.split("/")[0] for n in z.namelist()}
    assert top == {NAME}, top
    listed = [l.rsplit("  ", 2) for l in z.read(f"{NAME}/MANIFEST.txt").decode().splitlines()]
    for rel, size, h in listed:
        b = z.read(f"{NAME}/{rel}")
        assert len(b) == int(size) and hashlib.sha256(b).hexdigest() == h, rel
    assert len(listed) == len(z.namelist()) - 1
print("OK", Z, os.path.getsize(Z), "files", len(listed))
