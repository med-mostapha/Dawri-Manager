"""Draw the Dawri Manager launcher icon layers with photocraft-cli.

Pitchside M3: pitch-green background, white trophy with a football cut out
of the cup (the ball shows the green behind it), gold base.
"""
import json
import math
import subprocess
import sys
from pathlib import Path

OUT = Path(__file__).parent
SIZE = 1024
GREEN_DARK = "#006B2A"   # primary
GREEN_LIGHT = "#15863A"  # primaryContainer
GOLD = "#F7BD48"         # tertiaryFixedDim / leader gold
WHITE = "#FFFFFF"

K = 0.5523  # bezier circle constant


def circle_knots(cx, cy, r):
    k = K * r
    return [
        {"anchor": [cx, cy - r], "in": [cx - k, cy - r], "out": [cx + k, cy - r], "smooth": True},
        {"anchor": [cx + r, cy], "in": [cx + r, cy - k], "out": [cx + r, cy + k], "smooth": True},
        {"anchor": [cx, cy + r], "in": [cx + k, cy + r], "out": [cx - k, cy + r], "smooth": True},
        {"anchor": [cx - r, cy], "in": [cx - r, cy + k], "out": [cx - r, cy - k], "smooth": True},
    ]


def pentagon_knots(cx, cy, r):
    return [
        [cx + r * math.sin(2 * math.pi * i / 5), cy - r * math.cos(2 * math.pi * i / 5)]
        for i in range(5)
    ]


def trophy(base_fill):
    """Shape layers of the trophy, centred in the 1024 canvas (safe zone)."""
    ball_cx, ball_cy, ball_r = 512, 392, 74
    cup = {
        "kind": "path",
        "name": "cup",
        "fill": WHITE,
        "path": {
            "fillRule": "nonzero",
            "subpaths": [
                {   # the bowl
                    "closed": True,
                    "op": "combine",
                    "knots": [
                        {"anchor": [342, 250], "in": [342, 250], "out": [342, 250]},
                        {"anchor": [682, 250], "in": [682, 250], "out": [682, 470]},
                        {"anchor": [512, 616], "in": [640, 616], "out": [384, 616], "smooth": True},
                        {"anchor": [342, 250], "in": [342, 470], "out": [342, 250]},
                    ],
                },
                {   # football hole
                    "closed": True,
                    "op": "subtract",
                    "knots": circle_knots(ball_cx, ball_cy, ball_r),
                },
                {   # the ball's centre pentagon
                    "closed": True,
                    "op": "combine",
                    "knots": pentagon_knots(ball_cx, ball_cy, 30),
                },
            ],
        },
    }
    ring = {"width": 36, "color": WHITE, "align": "center"}
    return [
        # handles first, so the bowl covers their inner half
        {"kind": "ellipse", "name": "handle left", "rect": [262, 282, 150, 190], "fill": None, "stroke": ring},
        {"kind": "ellipse", "name": "handle right", "rect": [612, 282, 150, 190], "fill": None, "stroke": ring},
        cup,
        {"kind": "roundedRect", "name": "rim", "rect": [322, 226, 380, 48], "radii": 24, "fill": WHITE},
        {"kind": "rect", "name": "stem", "rect": [484, 600, 56, 104], "fill": WHITE},
        {"kind": "roundedRect", "name": "neck", "rect": [446, 694, 132, 30], "radii": 15, "fill": WHITE},
        {"kind": "roundedRect", "name": "base", "rect": [386, 724, 252, 70], "radii": 18, "fill": base_fill},
    ]


GRADIENT = {"gradient": {"stops": [[0, GREEN_LIGHT], [1, GREEN_DARK]], "angle": -45, "style": "linear"}}

LAYERS = {
    # Android 5-7 (legacy): rounded square + trophy
    "icon": [{"kind": "roundedRect", "name": "background", "rect": [0, 0, SIZE, SIZE], "radii": 225, "fill": GRADIENT}]
    + trophy(GOLD),
    # Adaptive layers (Android 8+): the launcher applies its own mask
    "icon_background": [{"kind": "rect", "name": "background", "rect": [0, 0, SIZE, SIZE], "fill": GRADIENT}],
    "icon_foreground": trophy(GOLD),
    # Android 13 themed icon: only the alpha is used
    "icon_monochrome": trophy(WHITE),
}


def build(name, shapes):
    cmd = [
        "photocraft-cli", "run",
        "--new", json.dumps({"width": SIZE, "height": SIZE, "background": "transparent", "name": name}),
    ]
    for shape in shapes:
        cmd += ["--cmd", "shape.create", "--params", json.dumps(shape)]
    source = OUT / f"{name}.pcraft"
    cmd += ["--out", str(source)]
    result = subprocess.run(cmd, capture_output=True, text=True)
    if result.returncode != 0:
        sys.exit(f"{name}: {result.stderr or result.stdout}")
    png = OUT / f"{name}.png"
    conv = subprocess.run(["photocraft-cli", "convert", str(source), str(png)], capture_output=True, text=True)
    if conv.returncode != 0:
        sys.exit(f"{name} convert: {conv.stderr or conv.stdout}")
    print("wrote", png.name)


if __name__ == "__main__":
    for name, shapes in LAYERS.items():
        build(name, shapes)
