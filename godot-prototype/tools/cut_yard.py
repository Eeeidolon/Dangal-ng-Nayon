"""Cuts the better training yards of one village from ../codex-art/from-codex/.

Writes art/village_map/yard0.png and yard0.json: for each better yard its pieces, laid out
like those in village0.json, and the ground they take. Run: python3 tools/cut_yard.py
"""
import json
import numpy as np
from PIL import Image
from cut_gear import SHEETS, column, grid, tone, box

OUT = "art/village_map/"; N = 0
targets = [p for p in json.load(open(OUT + "village%d.json" % N))["pieces"] if p["target"]]
old = np.array(Image.open(OUT + "pieces%d.png" % N).convert("RGBA"))

def small(hi, scale):
    x0, y0, x1, y1 = box(hi); hi = np.pad(hi, ((scale, scale * 2), (scale, scale * 2), (0, 0)))
    im = tone(grid(hi, scale, x0 + scale, y0 + scale, (-(-(y1 - y0) // scale), -(-(x1 - x0) // scale))))
    a, b, c, d = box(im); return im[b:d, a:c]

def feet(im): # the middle of what stands on the ground
    x = np.nonzero(im[-4:, :, 3].any(0))[0]; return (x.min() + x.max() + 1) / 2

sheet = Image.new("RGBA", (420, 190)); spot = [0]
def add(im, foot, line, target=-1, fade=0):
    """`foot` is the middle and the bottom of it, `line` where it stands before or behind others."""
    h, w = im.shape[:2]; at = [round(foot[0] - feet(im)), foot[1] - h]
    if w + spot[0] > 420: raise SystemExit("too wide")
    y = add.y; sheet.paste(Image.fromarray(im), (spot[0], y)); box_ = [spot[0], y, w, h]; spot[0] += w + 2
    return {"at": at, "from": box_, "depth": line, "fade": at[1] + h * fade if fade else 0, "tree": False, "target": target >= 0}
add.y = 0

yards = []
for level in (1, 2):
    pieces = []
    for k, p in enumerate(targets):
        x, y, w, h = p["from"]; was = old[y:y + h, x:x + w]; a, b, c, d = box(was)
        pieces.append(add(small(column("yard_targets", k, level), 8), (p["at"][0] + a + feet(was[b:d, a:c]), p["at"][1] + d), p["depth"], k))
        pieces[-1]["mid"] = p["at"][0] + w / 2 # whoever practises keeps their place
    yards.append({"pieces": pieces, "solid": []})
extras = np.array(Image.open(SHEETS + "yard_extras.png").convert("RGBA"))
rack, roof = small(extras[:, :632], 6), small(extras[:, 632:], 6)
add.y = 64; spot[0] = 0
stand = add(rack, (603, 452), 452); cover = add(roof, (603, 484), 480, fade=.62)
yards[0]["pieces"].append(stand); aside = {**stand, "at": [899, 384], "depth": 464} # not hidden by the roof
yards[1]["pieces"] += [aside, cover]
floor = [556, 438, 94, 16]; w = roof.shape[1]; left = cover["at"][0]
yards[0]["solid"] = [floor]; yards[1]["solid"] = [[899, 450, 94, 16], [left + 8, 466, 28, 18], [left + w - 36, 466, 28, 18]]
sheet.save(OUT + "yard%d.png" % N, optimize=True); json.dump(yards, open(OUT + "yard%d.json" % N, "w"), separators=(",", ":"), default=float)
print(yards)
