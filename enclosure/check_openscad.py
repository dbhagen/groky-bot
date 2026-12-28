#!/usr/bin/env python3
"""Render every option in groky.scad and check the parts.

    pip install manifold3d trimesh numpy
    python check_openscad.py [--openscad PATH] [--write DIR]

Checks that each part is one closed solid, that the 4 inch parts still match the
published Rev 11 STLs, that the weights clear the inside of every body, and that
combinations that don't fit are refused. --write saves cleaned STLs. Exit code 1
means a check failed.
"""
import argparse, itertools, math, os, shutil, subprocess, sys, tempfile
import numpy as np
import trimesh
from manifold3d import Manifold, Mesh

HERE = os.path.dirname(os.path.abspath(__file__))
SCAD = os.path.join(HERE, "groky.scad")
MATCH_MM3 = 50.0     # allowed difference from a published STL; the dome's facets differ
TOUCH_MM3 = 0.05
TILT = math.radians(12)
FOOT_DROP = {"lcd_4c": 62.6, "lcd_3_4c": 57.6}

ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
ap.add_argument("--openscad", default=os.environ.get("OPENSCAD") or shutil.which("openscad") or "openscad")
ap.add_argument("--write", metavar="DIR")
args = ap.parse_args()
failures = 0


def report(ok, text):
    global failures
    failures += not ok
    print(("ok    " if ok else "FAIL  ") + text, flush=True)


def load(path):
    t = trimesh.load(path)
    t.merge_vertices()
    return Manifold(Mesh(np.asarray(t.vertices, np.float32), np.asarray(t.faces, np.uint32)))


def render(**options):
    """Returns (solid, log). solid is None if OpenSCAD reported any problem.

    OpenSCAD can hit a geometry error, drop the shape and still exit 0, so the
    log decides, not the exit code.
    """
    with tempfile.TemporaryDirectory() as tmp:
        out = os.path.join(tmp, "part.stl")
        cmd = [args.openscad, SCAD, "-o", out, "--export-format=binstl", "--backend=manifold"]
        for k, v in options.items():
            cmd += ["-D", f'{k}="{v}"' if isinstance(v, str) else f"{k}={str(v).lower()}"]
        r = subprocess.run(cmd, capture_output=True, text=True)
        log = r.stdout + r.stderr
        if r.returncode or "ERROR" in log or "WARNING" in log or not os.path.exists(out):
            return None, log
        return load(out), log


def check(name, **options):
    m, log = render(**options)
    if m is None:
        report(False, f"{name}: OpenSCAD reported a problem\n{log}")
        return None
    n = len(m.decompose())
    report(m.volume() > 0 and n == 1, f"{name}: {n} solid, {m.volume() / 1000:.1f} cm3")
    if args.write:
        os.makedirs(args.write, exist_ok=True)
        g = m.to_mesh()
        trimesh.Trimesh(g.vert_properties[:, :3], g.tri_verts).export(os.path.join(args.write, name + ".stl"))
    return m


def corner(m):
    b = m.bounding_box()
    return m.translate((-b[0], -b[1], -b[2]))


def matches(m, stl):
    a, b = corner(load(os.path.join(HERE, "stl", stl))), corner(m)
    d = (a - b).volume() + (b - a).volume()
    report(d < MATCH_MM3, f"    differs from {stl} by {d:.1f} mm3 of {a.volume():.0f}")


def to_desk(m, display):
    c, s = math.cos(TILT), math.sin(TILT)
    return m.transform([[1, 0, 0, 0], [0, s, -c, 0], [0, c, s, FOOT_DROP[display]]])


weights = {}
for base in ("flat", "foam"):
    for p in ("washer_tray", "dense_block_left", "dense_block_right"):
        check(f"{p}_{base}", part=p, base=base)
        weights[base, p] = render(part=p, base=base, print_pose=False)[0]

for display, speaker, sensor, base in itertools.product(
        ("lcd_4c", "lcd_3_4c"), ("kit", "dayton"), ("none", "qwiic", "header"), ("flat", "foam")):
    o = dict(display=display, speaker=speaker, light_sensor=sensor, base=base)
    name = "body_" + "_".join(o.values())
    if speaker == "dayton" and (display == "lcd_3_4c" or sensor == "header"):
        report(render(part="body", **o)[0] is None, f"{name}: refused, it does not fit")
        continue
    m = check(name, part="body", **o)
    if m is None:
        continue
    if (display, sensor, base) == ("lcd_4c", "qwiic", "flat"):
        matches(m, f"groky_rev11_body_{speaker}.stl")
    if sensor == "none":
        desk = to_desk(render(part="body", print_pose=False, **o)[0], display)
        for p in ("washer_tray", "dense_block_left", "dense_block_right"):
            hit = (weights[base, p].translate((0, 0, 0.02)) ^ desk).volume()
            report(hit < TOUCH_MM3, f"    {p} overlaps the body by {hit:.3f} mm3")

for t in (2, 4):
    check(f"body_foam_{t}mm", part="body", foam_thickness=t)
    check(f"washer_tray_foam_{t}mm", part="washer_tray", foam_thickness=t)
for od, hole, thick, n in ((18, 5.5, 0.8, 1), (18, 5.5, 0.8, 18), (25.4, 8.4, 1.5, 10), (32, 14, 3, 5)):
    check(f"washer_tray_{od}x{hole}x{thick}x{n}", part="washer_tray", washer_od=od, washer_id=hole, washer_thickness=thick, washers_per_post=n)
report(render(part="washer_tray", washer_thickness=3, washers_per_post=6)[0] is None, "18 mm washer stack: refused, too tall")

for display in FOOT_DROP:
    for p in ("front_ring", "gasket"):
        m = check(f"{p}_{display}", part=p, display=display)
        if m and display == "lcd_4c":
            matches(m, f"groky_rev11_{p}.stl")
for p, stl in (("speaker_cup", "groky_rev11_dayton_cup.stl"), ("speaker_seal", "groky_rev11_dayton_seal.stl")):
    m = check(p, part=p, speaker="dayton")
    if m:
        matches(m, stl)
check("washer_cap", part="washer_cap")
check("foam_template", part="foam_template")

print("all checks passed" if not failures else f"{failures} checks failed")
sys.exit(bool(failures))
