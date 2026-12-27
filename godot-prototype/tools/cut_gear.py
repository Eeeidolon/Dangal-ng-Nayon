"""Cuts better weapons, shields and armor from ../codex-art/from-codex/ for one village.

Every sheet has today's piece in its first column, so the tiers beside it are laid over that
one and get its joints: a hand closes on them where it always did. Armor is fitted to the
chest and arms of each fighter and becomes part of them. Writes art/<id>_gear.png and
art/gear.json. Run from this folder's parent: python3 tools/cut_gear.py
"""
import json, os
import numpy as np
import scipy.ndimage as nd
from PIL import Image

ART = "art/"; SHEETS = "../codex-art/from-codex/"; SIZES = json.load(open("../codex-art/templates/sizes.json"))
VILLAGE = "olive-rattan"; UP = 6; EDGE = 2; PAD = 8; INK = (13, 9, 10)
BIG = ("shield-b", "brawler-b", "heavy-a", "heavy-b")
PARTS = json.load(open(ART + "parts.json"))["parts"]
lum = lambda c: c[..., 0] * .3 + c[..., 1] * .59 + c[..., 2] * .11

def layer(who, name, kind):
    p = PARTS[who][name]; w, h = p["size"]; x, y = p[kind]
    return np.array(Image.open(ART + who + "_parts.png").convert("RGBA").crop((x, y, x + w, y + h)).resize((w // UP, h // UP), Image.NEAREST))

def whole(who, name):
    ink, fill = layer(who, name, "ink"), layer(who, name, "fill")
    return np.where(fill[..., 3:] > 0, fill, ink)

def steel():
    """The greys of today's blades, dark to light."""
    out = []
    for who in PARTS:
        if who.startswith(VILLAGE) and "weapon" in PARTS[who]:
            c = layer(who, "weapon", "fill"); c = c[c[..., 3] > 0][:, :3].astype(int)
            out.append(c[(c.max(1) - c.min(1) < 34) & (lum(c) > 50)])
    c = np.concatenate(out); return c[np.argsort(lum(c))]
STEEL = steel()

def tone(px):
    """New blades have a pink cast: give them the steel of the old ones."""
    c = px[..., :3].astype(int); metal = (c[..., 2] >= c[..., 1] - 12) & (lum(c) > 60) & (px[..., 3] > 0) & (c.max(-1) - c.min(-1) < 60)
    grey = lum(STEEL); at = np.clip(np.searchsorted(grey, lum(c[metal]) * .97), 0, len(STEEL) - 1)
    px = px.copy(); smooth = nd.uniform_filter1d(STEEL.astype(float), max(3, len(STEEL) // 40), axis=0, mode="nearest")
    px[metal, :3] = smooth[at].astype(np.uint8)
    return px

def column(sheet, row, col):
    s = SIZES[sheet]; im = np.array(Image.open(SHEETS + sheet + ".png").convert("RGBA"))
    H, W = im.shape[:2]; w = W // s["columns"]; h = H // s["rows"]
    return im[row * H // s["rows"]:row * H // s["rows"] + h, col * w:col * w + w]

def grid(hi, scale, ox, oy, shape):
    """One colour for each art pixel: the one most of its block has."""
    out = np.zeros((*shape, 4), np.uint8); H, W = hi.shape[:2]
    for y in range(shape[0]):
        for x in range(shape[1]):
            a, b = int(round(oy + y * scale)), int(round(ox + x * scale))
            if a < 0 or b < 0 or a + scale > H or b + scale > W: continue
            q = hi[a:a + scale, b:b + scale].reshape(-1, 4); on = q[q[:, 3] > 0]
            if len(on) * 2 > len(q):
                c = on[:, :3].astype(int); mid = np.median(c, 0)
                out[y, x] = (*on[np.abs(c - mid).sum(1).argmin(), :3], 255)
    return out

def bare(px, off=EDGE):
    """Without its own outline."""
    solid = px[..., 3] > 0; light = lum(px[..., :3].astype(float))
    out = px.copy(); shell = ~solid
    for k in range(off + 1): # its colour is black, while old wood is only dark
        shell |= nd.binary_dilation(shell, border_value=1) & (light < (34 if k < off else 18))
    out[shell] = 0
    lab, n = nd.label(out[..., 3] > 0, np.ones((3, 3)))
    if n > 1: # specks that hung on by the outline
        size = nd.sum_labels(np.ones_like(lab), lab, range(1, n + 1))
        for k in range(n):
            if size[k] < 5: out[lab == k + 1] = 0
    return out

def tier(sheet, col, who, name):
    """[fill at native size, joints] of a weapon or a shield."""
    s = SIZES[sheet]; old = whole(who, name); turned = s.get("turned", 0)
    if turned: old = np.rot90(old, turned // 90)
    ys, xs = np.nonzero(old[..., 3]); t, l, b, r = ys.min(), xs.min(), ys.max() + 1, xs.max() + 1
    hi, scale = column(sheet, 0, col), s["scale"]
    H, W = hi.shape[:2]; ox, oy = (W - (r - l) * scale) // 2, (H - (b - t) * scale) // 2
    # Lay it over today's by the end that is held, which is the lower one.
    want = np.zeros((H, W), bool); up = np.repeat(np.repeat(old[t:b, l:r, 3] > 0, scale, 0), scale, 1)
    want[oy:oy + up.shape[0], ox:ox + up.shape[1]] = up; have = hi[..., 3] > 0
    if name == "weapon" and "archer" not in who: want[:oy + int(up.shape[0] * .55)] = False
    rows = np.nonzero(want.any(1))[0]; best = (-1, 0, 0)
    for dy in range(-24, 25, 2):
        for dx in range(-90, 61, 2):
            seen = np.roll(have, (-dy, -dx), (0, 1))[rows[0]:rows[-1] + 1]; w = want[rows[0]:rows[-1] + 1]
            best = max(best, ((seen & w).sum() / (seen | w).sum() - (abs(dx) + abs(dy)) * 1e-5, dx, dy))
    out = grid(hi, scale, ox + best[1] - PAD * scale, oy + best[2] - PAD * scale, (b - t + 2 * PAD, r - l + 2 * PAD))
    big = np.zeros((old.shape[0] + 2 * PAD, old.shape[1] + 2 * PAD, 4), np.uint8)
    big[t:t + out.shape[0], l:l + out.shape[1]] = out
    print("%-24s %s %d fits %.2f, moved %d %d" % (who, name, col, *best))
    if turned: big = np.rot90(big, -(turned // 90))
    p = PARTS[who][name]
    return tone(bare(big)), [[v / UP + PAD for v in p[k]] for k in "ab"]

# --- Armor -------------------------------------------------------------------

def piece(size, row, col):
    s = SIZES["armor_" + size]; hi = column("armor_" + size, row, col); k = s["scale"]
    return tone(bare(grid(hi, k, 0, 0, (hi.shape[0] // k, hi.shape[1] // k))))

def warp(src, where, shape):
    """`where` gives for a point of the new picture the point of `src` it shows."""
    out = np.zeros((*shape, 4), np.uint8); yy, xx = np.mgrid[:shape[0], :shape[1]]
    at = where(np.stack([xx + .5, yy + .5], -1).astype(float)); x, y = np.floor(at[..., 0]).astype(int), np.floor(at[..., 1]).astype(int)
    ok = (x >= 0) & (y >= 0) & (x < src.shape[1]) & (y < src.shape[0]); out[ok] = src[y[ok], x[ok]]
    return out

def lay(body, armor, inside):
    """Armor on a body part, with a thin line round it where it lies on skin or cloth."""
    on = armor[..., 3] > 0
    if inside: on &= body[..., 3] > 0
    line = nd.binary_dilation(on) & ~on & (body[..., 3] > 0)
    out = body.copy(); out[line] = (*(np.array(INK) + (14, 8, 4)), 255); out[on] = armor[on]
    return out

def box(px): ys, xs = np.nonzero(px[..., 3]); return xs.min(), ys.min(), xs.max() + 1, ys.max() + 1

def chest(who, size, col):
    body = layer(who, "chest", "fill"); src = piece(size, 0, col)
    # The far side seen through the collar and the arm holes is where the body is.
    dark = (src[..., 3] > 0) & (lum(src[..., :3].astype(float)) < 58); lab, n = nd.label(nd.binary_opening(dark, np.ones((2, 2))))
    for k in range(1, n + 1):
        if (lab == k).sum() >= 14: src[nd.binary_dilation(lab == k) & dark] = 0
    x0, y0, x1, y1 = box(src); a0, b0, a1, b1 = box(body); f = PARTS[who]["chest"]
    top = b0 + (1 if size == "slim" else 0)
    m = lambda p: np.stack([(p[..., 0] - a0) / (a1 - a0) * (x1 - x0) + x0, (p[..., 1] - top) / (b1 - top) * (y1 - y0) + y0], -1)
    return lay(body, warp(src, m, body.shape[:2]), True)

def limb(who, name, size, row, col):
    body = layer(who, name, "fill"); p = PARTS[who][name]; pad = 6
    body = np.pad(body, ((pad, pad), (pad, pad), (0, 0))); a, b = (np.array(p[k]) / UP + pad for k in "ab")
    src = piece(size, row, col); x0, y0, x1, y1 = box(src); along = (b - a) / np.linalg.norm(b - a); side = np.array([-along[1], along[0]])
    yy, xx = np.nonzero(body[..., 3]); far = np.stack([xx + .5, yy + .5], -1) - a; t = far @ along; w = far @ side; long = np.linalg.norm(b - a)
    if row == 1: # a cap on the shoulder, open below
        near = (t > -4) & (t < 6); mid = (w[near].min() + w[near].max()) / 2; wide = (w[near].max() - w[near].min()) + 5
        c = np.array([(x0 + x1) / 2, y0]); k = (x1 - x0) / wide; start = t.min() - 1.5
        m = lambda q: np.stack([c[0] - ((q - a) @ side - mid) * k, c[1] + ((q - a) @ along - start) * k], -1)
    else: # round the forearm, and it ends before the fist
        ys, xs = np.nonzero(src[..., 3]); pts = np.stack([xs, ys], -1).astype(float); c = pts.mean(0)
        _, _, v = np.linalg.svd(pts - c, full_matrices=False); axis = v[0] * np.sign(v[0][1]); cross = np.array([-axis[1], axis[0]])
        u = (pts - c) @ axis; h = (pts - c) @ cross; half = np.percentile(np.abs(h), 96)
        stop = long - 5.0; start = max(t.min() + 1, -2.0); near = (t > start) & (t < stop)
        mid = (w[near].min() + w[near].max()) / 2; wide = (w[near].max() - w[near].min()) / 2 + .8
        m = lambda q: c + ((((q - a) @ along - start) / (stop - start))[..., None] * (u.max() - u.min()) + u.min()) * axis + (((q - a) @ side - mid) / wide * half)[..., None] * cross
    return lay(body, warp(src, m, body.shape[:2]), False), [list(a), list(b)]

# --- Everything on one picture -----------------------------------------------

def pack(parts):
    meta, layers = {}, []
    for key, (im, (a, b)) in parts.items():
        ys, xs = np.nonzero(im[..., 3]); t, l = ys.min() - 3, xs.min() - 3
        full = np.pad(im, ((3, 3), (3, 3), (0, 0)))[t + 3:ys.max() + 7, l + 3:xs.max() + 7]
        fill = full.repeat(UP, 0).repeat(UP, 1); edge = np.zeros_like(fill); edge[..., :3] = INK
        edge[..., 3] = np.where(nd.distance_transform_edt(fill[..., 3] == 0) <= EDGE * UP, 255, 0)
        meta[key] = {"size": [fill.shape[1], fill.shape[0]], "a": [(a[0] - l) * UP, (a[1] - t) * UP], "b": [(b[0] - l) * UP, (b[1] - t) * UP]}
        layers += [(key, "fill", fill), (key, "ink", edge)]
    x = y = row = 0; spots = []
    for key, kind, im in sorted(layers, key=lambda v: -v[2].shape[0]):
        h, w = im.shape[:2]
        if x + w > 2000: x, y, row = 0, y + row + 8, 0
        meta[key][kind] = [x, y]; spots.append((im, x, y)); x += w + 8; row = max(row, h)
    atlas = np.zeros((y + row, 2000, 4), np.uint8)
    for im, x, y in spots: atlas[y:y + im.shape[0], x:x + im.shape[1]] = im
    return meta, Image.fromarray(atlas).quantize(255, Image.Quantize.FASTOCTREE)

def one(who):
    kind = who[len(VILLAGE) + 1:]; size = "big" if kind in BIG else "slim"; parts = {}
    joints = lambda n: [[v / UP for v in PARTS[who][n][k]] for k in "ab"]
    for col in (1, 2, 3):
        for name in ("weapon", "shield"):
            if name in PARTS[who]: parts["%s%d" % (name, col)] = tier("%s_%s" % (kind, name), col, who, name)
        if "shield" in PARTS[who]: continue # their guard is the shield
        parts["chest%d" % col] = chest(who, size, col), joints("chest")
        parts["near_upper%d" % col] = limb(who, "near_upper", size, 1, col)
        parts["near_fore%d" % col] = limb(who, "near_fore", size, 2, col)
    meta, atlas = pack(parts); atlas.save(ART + who + "_gear.png", optimize=True)
    return meta

if __name__ == "__main__":
    from multiprocessing import Pool
    names = [w for w in PARTS if w.startswith(VILLAGE)]
    with Pool(4) as pool: made = pool.map(one, names)
    old = json.load(open(ART + "gear.json")) if os.path.exists(ART + "gear.json") else {}
    old.update(zip(names, made)); json.dump(old, open(ART + "gear.json", "w"), separators=(",", ":"), default=float)
