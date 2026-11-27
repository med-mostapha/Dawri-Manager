"""Draw the Dawri Manager splash images with photocraft-cli.

Same trophy as the launcher icon (docs/design/launcher_icon/make_icons.py),
on the pitch-green splash background.

- splash_logo.png      1152x1152, transparent, trophy inside the central
                       768px circle (Android 12+ crops to that circle).
- splash_branding.png  800x320, transparent: app name in Arabic + English.
"""
import copy
import importlib.util
import json
import subprocess
import sys
from pathlib import Path

OUT = Path(__file__).parent
ICON_SCRIPT = Path(sys.argv[1])  # path to make_icons.py

spec = importlib.util.spec_from_file_location("make_icons", ICON_SCRIPT)
icons = importlib.util.module_from_spec(spec)
spec.loader.exec_module(icons)

LOGO = 1152
SHIFT = (LOGO - icons.SIZE) / 2  # centre the 1024 trophy in 1152


def shifted(shape, d):
    """The same shape moved by (d, d)."""
    s = copy.deepcopy(shape)

    def move(p):
        return [p[0] + d, p[1] + d]

    if "rect" in s:
        x, y, w, h = s["rect"]
        s["rect"] = [x + d, y + d, w, h]
    if s.get("kind") == "path":
        for sub in s["path"]["subpaths"]:
            new = []
            for k in sub["knots"]:
                if isinstance(k, dict):
                    k = dict(k, anchor=move(k["anchor"]), **{
                        key: move(k[key]) for key in ("in", "out") if key in k
                    })
                else:
                    k = move(k)
                new.append(k)
            sub["knots"] = new
    return s


def run(name, width, height, cmds):
    args = [
        "photocraft-cli", "run",
        "--new", json.dumps({"width": width, "height": height, "background": "transparent", "name": name}),
    ]
    for cmd_id, params in cmds:
        args += ["--cmd", cmd_id, "--params", json.dumps(params)]
    source = OUT / f"{name}.pcraft"
    args += ["--out", str(source)]
    r = subprocess.run(args, capture_output=True, text=True)
    if r.returncode != 0:
        sys.exit(f"{name}: {r.stderr or r.stdout}")
    r = subprocess.run(["photocraft-cli", "convert", str(source), str(OUT / f"{name}.png")],
                       capture_output=True, text=True)
    if r.returncode != 0:
        sys.exit(f"{name} convert: {r.stderr or r.stdout}")
    print("wrote", f"{name}.png")


if __name__ == "__main__":
    logo_shapes = [shifted(s, SHIFT) for s in icons.trophy(icons.GOLD)]
    run("splash_logo", LOGO, LOGO, [("shape.create", s) for s in logo_shapes])

    run("splash_branding", 800, 320, [
        ("type.create", {
            "x": 400, "y": 168, "text": "مدير الدوري", "align": "center",
            "font": "Noto Kufi Arabic", "fontStyle": "Bold", "size": 96,
            "color": icons.WHITE, "name": "name ar",
        }),
        ("type.create", {
            "x": 400, "y": 262, "text": "Dawri Manager", "align": "center",
            "font": "Noto Sans", "fontStyle": "Bold", "size": 56,
            "color": icons.GOLD, "tracking": 40, "name": "name en",
        }),
    ])
